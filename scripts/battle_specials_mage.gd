# REFACTOR battle-resolve — ONE OF THE FIVE FILES THE ARMS OF `_resolve_special` WERE MOVED INTO, BY CLASS POOL.
# THE MAGE's SPECIALS: each arm of `_resolve_special`'s old `match ab.special:` is its own function here, `_special_<name>`,
# reached through `SPECIAL_ARMS` (battle.gd) from `_resolve_special` (battle_cast.gd). Each arm's lines moved unchanged,
# two tabs shallower; a comment that stood between two arms heads the arm it stood above.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; the arms sit above `battle_cast.gd` because five of them
# call what only that file holds (`_corpse_explosion`, `_rally_forward`, `_blood_debt_payer`, `_live_block_chance`,
# `_other_spec_debuff`), and so the five files are one shelf.
extends "res://scripts/battle_specials_warrior.gd"


func _special_barrier(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var power := 50 if is_perfect else int(35 * mult)
	_sfx("parry", -8.0, 0.7)
	_apply_status(target, "barrier", 3, power)
	# Batch W: absorbs credit the caster in the contribution ledger.
	var ab_stat := target.get_status("barrier")
	if not ab_stat.is_empty():
		ab_stat["src"] = attacker.unit_name
	_message("%s shields %s (%d)" % [attacker.unit_name, target.unit_name, power])
	_log("%s: Arcane Barrier on %s — absorbs %d" % [attacker.unit_name,
		target.unit_name, power], "#70d878")


func _special_focus(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_apply_status(attacker, "focus", 2)
	if is_perfect:
		attacker.resource = mini(attacker.resource + 10, attacker.max_resource)
		attacker.float_text("+10 Mana", Color(0.5, 0.7, 1.0))
	attacker.refresh_bars()
	_message("%s focuses..." % attacker.unit_name)
	_log("%s: Focus — regenerating Mana" % attacker.unit_name, "#70d878")


func _special_ashes(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH BB §6 — the phoenix, armed rather than owned. The guard
	# itself is unit.gd's and is byte-untouched in what it DOES; this
	# cast is the only thing that switches it on, and `ashes_used`
	# (already in that guard) is what keeps it to once a battle.
	#
	# It writes the RETURN SHARE, not a chance: a boss pick plus a turn
	# plus 30 Mana buying a 33% roll is the shape AP spent a whole
	# section removing from the upgrade pool.
	attacker.ashes_return = ASHES_RETURN_PERFECT
	_sfx("heal", -6.0, 1.2)
	attacker.float_text("ASHES", Color(1.0, 0.6, 0.2), true)
	_message("%s wreathes themself in embers!" % attacker.unit_name)
	_log("%s: Ashes of Al'ar — the next lethal blow returns them at %d%% health" % [
		attacker.unit_name, attacker.ashes_return], "#e08850")


func _special_surge(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Lasts through one status tick so it covers exactly the next turn's attack.
	_apply_status(attacker, "surge", 2)
	_gain_resonance(attacker, 2)
	_message("%s surges with power!" % attacker.unit_name)
	_log("%s: Arcane Surge — +20%% attack next turn" % attacker.unit_name, "#70d878")


func _special_phoenix(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var sacrifice := int(attacker.hp * 0.15)
	var ph_before: int = attacker.hp
	attacker.hp = maxi(attacker.hp - sacrifice, 1)
	_book_self_cost(attacker, ph_before, ab.display_name)  # BATCH GF: the recap
	attacker.resource = attacker.max_resource
	attacker.refresh_bars()
	attacker.float_text("-%d" % sacrifice, Color(1.0, 0.4, 0.5))
	attacker.float_text("Mana restored!", Color(0.5, 0.7, 1.0))
	# NO EMPOWER (Batch AR). The vaulted def granted it, but since the
	# Holy Cleric's rework Empower is a SPECIFIC NAMED MECHANIC of her
	# Mercy system — an ability from another class handing it out was
	# a name collision, not a design. The clause is dropped, not
	# renamed: under Overburn a full Mana pool is already the relief
	# the drain denies him, and that is the whole ability.
	_sfx("heal", -6.0, 0.6)
	_message("%s burns with rebirth!" % attacker.unit_name)
	_log("%s: Phoenix Rebirth — sacrificed %d HP for full Mana" % [
		attacker.unit_name, sacrifice], "#70d878")


func _special_mana_shield(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("parry", -8.0, 1.2)
	_apply_status(attacker, "mana_shield", 3)
	_message("%s weaves a shield of mana" % attacker.unit_name)
	_log("%s: Mana Shield — damage feeds Mana" % attacker.unit_name, "#70d878")


# ---------- BATCH BO §5 — THE DRAFTED ABILITIES ----------
func _special_cinderfall(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: spending wide instead of deep. It is written on Wildfire's
	# model deliberately — same skim across every bank, same
	# Overburn-read-before-consumption rule, same refund door — so the
	# two abilities cannot drift about what "consuming Burn" means.
	# What differs is that this one HITS FIRST and only then skims,
	# which is why it carries base damage where Wildfire carries none.
	# LI — Overburn is the shared door's now (`_blow_spends`): the fire standing before any is skimmed.
	var cf_burn := _total_burn_turns()
	var cf_take := CINDERFALL_PERFECT_TAKE if is_perfect else CINDERFALL_TAKE
	var cf_binfo: Array = STATUS_INFO["burn"]
	var cf_total := 0
	var cf_turns := 0
	var cf_lit := 0
	for foe in enemies:
		if not _pickable(foe):
			continue
		# The wide hit: 20% of Attack on everything standing.
		var cf_raw := 0.01 * ab.damage * attacker.attack * mult \
			* randf_range(0.9, 1.1)
		cf_raw = _special_raw(attacker, ab, foe, cf_raw, cf_burn)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
		var cf_res := _blow_resist(attacker, foe, "fire")
		cf_raw *= 1.0 - cf_res
		var cf_final := maxi(int(round(cf_raw
			* (1.0 - _blow_armor(attacker, ab, foe)))), 1)
		# The skim: 2 turns of Burn torn out for that much AGAIN.
		var cf_st: Dictionary = foe.get_status("burn")
		var cf_left: int = maxi(int(cf_st.get("turns", 0)), 0)
		var cf_spent: int = mini(cf_take, cf_left)
		if cf_spent > 0:
			if cf_left - cf_spent <= 0:
				foe.remove_status("burn")
			else:
				foe.update_status("burn", cf_binfo[1], cf_binfo[3], -1,
					cf_left - cf_spent)
			cf_final *= CINDERFALL_SKIM_MULT
			cf_turns += cf_spent
		cf_final = _rootbound_precut(foe, cf_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var cf_pr := _special_bd(attacker, ab, foe, ab.pressure)
		var cf_hit: Dictionary = foe.take_hit(cf_final, cf_pr)
		_stat("dmg_hero_" + attacker.unit_name, cf_final)
		_stat_bd(attacker, cf_pr)
		await _special_landed(attacker, ab, foe, cf_hit, cf_pr)
		cf_total += cf_final
		foe.float_text("%d Cinderfall" % cf_final, Color(1.0, 0.5, 0.25))
		if cf_hit.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % foe.unit_name)
			_log("† %s dies" % foe.unit_name, "#e05050")
			_on_enemy_death(foe)
		elif cf_left <= 0:
			# BATCH IE §3b — what was not alight catches: the cinders set it Burning.
			_apply_status(foe, "burn", CINDERFALL_LIGHT_TURNS,
				int(round((CRIT_CHANCE + attacker.crit_bonus) * 100)),
				_dot_tick("burn", attacker), attacker)
			_note_debuff_applied(attacker, "burn")
			cf_lit += 1
	_sfx("bomb", -8.0, 0.9)
	_message("%s rains cinders across the field!" % attacker.unit_name)
	_log("%s: Cinderfall — %d damage across the field, %d turn%s of Burn skimmed, %d set Burning%s" % [
		attacker.unit_name, cf_total, cf_turns,
		"" if cf_turns == 1 else "s", cf_lit, " [PERFECT]" if is_perfect else ""],
		"#e08850")
	# The refund is the PASSIVE's, through the one door Detonation and
	# Wildfire already share — this ability carries no copy of it.
	_overburn_refund(attacker, cf_turns)


func _special_ember_debt(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH BS §4 — RE-AUTHORED, NOT REPLACED. Its whole second sentence
	# was an exemption from Overburn's Mana drain, and §2 deleted the
	# drain; without a bill there was nothing to be free of, and "8 turns
	# of Burn and no clause at all" is not an ability.
	# THE NEW AXIS: PAID BEFORE IT BURNS. Every other Burn payout in the
	# kit EMPTIES the bank — Detonation eats one stack, Wildfire and
	# Cinderfall skim the field — and this one collects Overburn's refund
	# up front while the fire stands its full term. It is the biggest
	# single-target Burn he can apply and the only card that is paid
	# without consuming anything.
	# IT GOES THROUGH `_overburn_refund`, THE ONE DOOR, which is AR's own
	# rule working: a FOURTH consumer arrived and inherited the refund
	# (Crucible doubles this too) with no second implementation.
	if target != null and not target.dead:
		var ed_turns := EMBER_DEBT_TURNS
		_apply_status(target, "burn", ed_turns, 0,
			_dot_tick("burn", attacker), attacker)
		_sfx("bomb", -9.0, 0.8)
		_message("%s writes a debt in fire on %s" % [attacker.unit_name,
			target.unit_name])
		_log("%s: Ember Debt — %s burns %s, and Overburn pays the debt up front" % [
			attacker.unit_name, target.unit_name, _laid_words(target, ed_turns)], "#e08850")
		_overburn_refund(attacker, ed_turns)


func _special_winters_toll(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: cashing in without releasing. It reads `hold_turns`, the
	# SAME charge Shatter is paid on — and that counter is already
	# governed at SHATTER_TURN_CAP by `_hold_sync`, so this adds no new
	# ungoverned accumulator. The hold is deliberately NOT touched: it
	# is not routed through `_hold_release`, so no release payoff fires
	# and the prison stands (the Cryoclasm precedent).
	var wt_hit := 0
	for held in _holds.duplicate():
		if held.dead:
			continue
		var wt_step := WINTERS_TOLL_PERFECT_PCT if is_perfect else ab.damage
		var wt_raw := 0.01 * wt_step * maxi(held.hold_turns, 1) \
			* attacker.attack * mult * randf_range(0.9, 1.1)
		wt_raw = _special_raw(attacker, ab, held, wt_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
		wt_raw *= 1.0 - _blow_resist(attacker, held, "frost")
		var wt_final := maxi(int(round(wt_raw
			* (1.0 - _blow_armor(attacker, ab, held)))), 1)
		wt_final = _rootbound_precut(held, wt_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var wt_pr := _special_bd(attacker, ab, held, ab.pressure)
		var wt_res: Dictionary = held.take_hit(wt_final, wt_pr)
		_stat("dmg_hero_" + attacker.unit_name, wt_final)
		await _special_landed(attacker, ab, held, wt_res, wt_pr)
		held.float_text("%d Winter's Toll" % wt_final, Color(0.65, 0.88, 1.0))
		_log("%s: Winter's Toll — %s has been held %d turn%s and pays %d; the ice holds" % [
			attacker.unit_name, held.unit_name, held.hold_turns,
			"" if held.hold_turns == 1 else "s", wt_final], "#7cc8f0")
		wt_hit += 1
		if wt_res.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % held.unit_name)
			_log("† %s dies" % held.unit_name, "#e05050")
			_on_enemy_death(held)
	if wt_hit == 0:
		_log("%s: Winter's Toll — he holds nothing" % attacker.unit_name,
			"#909090")
	else:
		_sfx("crit", -9.0, 0.8)
		_message("%s collects the interest" % attacker.unit_name)


func _special_rimebinding(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the hold as a template. One deep prison becomes the next.
	# Four stacks land it in the ice too — and BN's re-entrancy guard is
	# what makes that safe to write.
	if target != null and not target.dead:
		var rb_deepest := 0
		for held2 in _holds:
			rb_deepest = maxi(rb_deepest, held2.status_stacks("chilled"))
		if rb_deepest < 1:
			_log("%s: Rimebinding — he holds nothing to copy" % \
				attacker.unit_name, "#909090")
		else:
			var rb_n: int = rb_deepest + RIMEBINDING_BONUS_STACKS
			_message("%s copies the prison onto %s" % [attacker.unit_name,
				target.unit_name])
			_log("%s: Rimebinding — %d stack%s of Chilled onto %s" % [
				attacker.unit_name, rb_n, "" if rb_n == 1 else "s",
				target.unit_name],
				"#7cc8f0")
			for _rb_i in rb_n:
				if not target.dead:
					_apply_status(target, "chilled", 3, 0, 0, attacker)


func _special_null_field(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the ramp defends itself. THE STATUS CARRIES NO NUMBER — the
	# mitigation is computed at the strike-target block off the CURRENT
	# stack count, so a field cast at 2 stacks really is worth nothing
	# and really does deepen as he keeps casting. Stamping the value
	# here would freeze it at cast time and quietly delete the ability's
	# whole axis.
	_apply_status(attacker, "null_field", NULL_FIELD_TURNS)
	_sfx("parry", -8.0, 0.9)
	_message("%s folds the storm inward" % attacker.unit_name)
	_log("%s: Null Field — damage taken falls 5%% per Resonance stack (%d now: -%d%%)" % [
		attacker.unit_name, attacker.second_resource,
		mini(int(round(NULL_FIELD_PCT_PER_STACK * 100)) * attacker.second_resource, 95)], "#b070e0")


# ============ BATCH BQ: THE CLASS-WIDE TWELVE ============
# TEN OF THE TWELVE RESOLVE HERE. Magic Missiles and Chastise are
# ordinary attacks and need no case at all — which is the point of a
# class pool: half of it is tools, and the tools are what needs code.
func _special_magic_barrier(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the floor beneath all three Mage spines. IT REUSES THE
	# EXISTING `barrier` PIPELINE rather than authoring a second one —
	# the absorb, the Warded Robes rider and the prevented ledger all
	# already hang off that status, and a parallel barrier is how two
	# implementations start disagreeing about what a barrier does.
	# DELIBERATELY NOT `divine`: Faith is the Devout's engine, and a
	# Mage's ward feeding Conviction would be a spec mechanic leaking
	# out through a class card.
	var mb_pct := NEXUS_WARD_PCT
	var mb_power := maxi(int(round(attacker.max_hp * mb_pct)), 1)
	# BATCH HF — DETONATING WARD ARMS HERE. A ward cast over one that is
	# already armed and standing is the same ward, refreshed, and keeps
	# counting; any other cast starts the count at nothing, so a total
	# left by a barrier that went some other way is never paid out later.
	if attacker.rune_detonating_ward > 0.0:
		if not (attacker.ward_det_armed and attacker.has_status("barrier")):
			attacker.ward_det_absorbed = 0
		attacker.ward_det_armed = true
	# `add_status` already takes the MAX of power and turns on
	# re-application, so a fresh ward can never be worth less than the
	# one it replaces and this site needs no arithmetic of its own.
	_apply_status(attacker, "barrier", NEXUS_WARD_TURNS, mb_power)
	var mb_st := attacker.get_status("barrier")
	if not mb_st.is_empty():
		mb_st["src"] = attacker.unit_name
	_sfx("parry", -8.0, 0.9)
	attacker.float_text("BARRIER %d" % mb_power, Color(0.40, 0.85, 0.95))
	_message("%s raises a ward of raw magic" % attacker.unit_name)
	_log("%s: %s — absorbs %d (%d%% of maximum health) for %s" % [
		attacker.unit_name, ab.display_name, mb_power,
		int(round(mb_pct * 100)), _laid_words(attacker, NEXUS_WARD_TURNS)], "#70d878")


func _special_mirror_image(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: evasion rather than absorption. THE CHARGES LIVE IN THE
	# STATUS'S POWER (the Interpose precedent) and the status is
	# BATTLE-LONG, which is what makes them wait until spent instead of
	# ticking away — a Mirror Image cast into a lull is not wasted.
	#
	# RE-CASTING TAKES THE HIGHER COUNT RATHER THAN ADDING: three images
	# is what the card promises, and stacking two casts to six would
	# make the answer to "how do I survive this" a second copy of the
	# same button. `_stamp_mirror_chip` is the ONE place the number is
	# written, and the spend site calls the same function.
	var mi_n: int = maxi(MIRROR_IMAGE_IMAGES,
		attacker.status_power("mirror"))
	_apply_status(attacker, "mirror", -1, mi_n)
	_stamp_mirror_chip(attacker, mi_n)
	_sfx("parry", -8.0, 1.1)
	attacker.float_text("MIRROR IMAGE", Color(0.70, 0.75, 0.95))
	_message("%s steps behind his own reflections" % attacker.unit_name)
	_log("%s: Mirror Image — the next %d single-target attacks against him MISS" % [
		attacker.unit_name, mi_n], "#70d878")


func _special_mana_well(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: a read on the fight rather than a free button. The doubling
	# itself lives in `_mana_regen` — THE one place the drip's size is
	# decided, so what is doubled is the figure the drip ACTUALLY uses
	# (12 plus Evocation's 10 plus any rune), never a base it stopped
	# reading. Doubling a stale constant here would be the classic
	# silent no-op, and §6 names it as one of the five to check.
	var mw_turns := MANA_WELL_TURNS
	_apply_status(attacker, "mana_well", mw_turns)
	_sfx("heal", -9.0, 1.1)
	attacker.float_text("MANA WELL", Color(0.45, 0.65, 0.95))
	_message("%s opens the well" % attacker.unit_name)
	_log("%s: Mana Well — regeneration doubled to %d a turn for %s" % [
		attacker.unit_name, _mana_regen(attacker), _laid_words(attacker, mw_turns)], "#70d878")


func _special_dispel(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: utility nobody has. TWO HALVES, AIMED AT WHICHEVER SIDE IS
	# WEARING SOMETHING IT SHOULD NOT BE — the only ability in the game
	# whose target may be an ally OR an enemy, which is why the picker's
	# pool is widened for it rather than a third Target enum being added.
	#
	# THE ENEMY HALF IS THIN AND IT WAS MEASURED, NOT ASSUMED (§3 asked):
	# `shielded` WAS the ONLY beneficial status an enemy could carry (JK added a warband's Rally and Entrench) in this
	# game, applied by two of nineteen kinds (Orc Shieldmaster's
	# Shielding, the Hollow Crown's Regalia). So that half strips at most
	# ONE thing, usually nothing. Reported rather than dropped — the ally
	# half is a real answer on its own, and authoring enemy buffs is a
	# content decision that belongs to whoever wants one.
	#
	# BATCH CX §3 — THIS COMMENT WAS WRONG WHEN IT WAS WRITTEN, AND IS
	# TRUE ONLY AS OF CX. Regalia had never fired: nothing could select
	# it, so the enemy half was applied by ONE kind, not two, and this
	# note believed a source was live that was not. It is the exact trap
	# CU was written to avoid — a comment is not evidence. The count is
	# correct now because CX put Regalia into `_enemy_support_action`;
	# before that, "two of nineteen" should have read "one".
	var dp_n := DISPEL_COUNT
	if target != null and not target.dead:
		var dp_taken: Array = []
		if target.is_hero:
			for _dp_i in dp_n:
				var dp_name := target.dispel_one_debuff()
				if dp_name == "":
					break
				dp_taken.append(dp_name)
		else:
			for _dp_j in dp_n:
				var dp_buffs := _dispellable_buffs(target)
				if dp_buffs.is_empty():
					break
				var dp_s: Dictionary = dp_buffs[0]
				dp_taken.append(String(dp_s.get("label", dp_s.id)))
				target.remove_status(String(dp_s.id))
		if dp_taken.is_empty():
			_log("%s: Dispel — nothing on %s to unpick" % [
				attacker.unit_name, target.unit_name], "#909090")
		else:
			_sfx("parry", -9.0, 1.2)
			target.float_text("DISPELLED", Color(0.65, 0.80, 0.95))
			_message("%s unpicks the weave on %s" % [attacker.unit_name,
				target.unit_name])
			_log("%s: Dispel — %s loses %s" % [attacker.unit_name,
				target.unit_name, ", ".join(dp_taken)], "#70d878")


func _special_blink(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: tempo, not damage. It goes through `_tick_cooldowns`, THE one
	# implementation of "take N turns off this unit's cooldowns" — the
	# same door Follow-Through, Practised Hands, Frostbound Hours and
	# Crusade use since this batch extracted it. That is what
	# makes "every cooldown, including abilities gained this run" true
	# for free: the walk is over `u.cooldowns`, which is written by
	# casting, so a drafted ability is in it the moment it is cast.
	#
	# IT SKIPS ITS OWN, and that is Practised Hands' rule rather than a
	# special case: the cooldown is started BEFORE `_resolve_special`
	# runs, so without the skip Blink would refund a third of itself
	# every cast — and a self-refunding cooldown is not a cooldown.
	var bl_turns := BLINK_TURNS
	var bl_n := _tick_cooldowns(attacker, bl_turns, ab.display_name)
	_sfx("click", -8.0, 1.4)
	if bl_n <= 0:
		_log("%s: Blink — nothing of his is cooling down" % \
			attacker.unit_name, "#909090")
	else:
		attacker.float_text("BLINK", Color(0.75, 0.55, 0.95))
		_message("%s steps out of the moment" % attacker.unit_name)
		_log("%s: Blink — %d cooldown%s tick %d turn%s early" % [
			attacker.unit_name, bl_n, "" if bl_n == 1 else "s", bl_turns,
			"" if bl_turns == 1 else "s"], "#70d878")


# ============ BATCH BT: THE MAGE NINE ============
# SIX OF THE NINE RESOLVE HERE. Stoke, Arcane Bolt and Arcane Echo are
# ORDINARY ATTACKS and deliberately carry no `special` at all: a special
# is resolved INSTEAD of the strike loop, so an ability written as one
# would have to re-implement crit, variance, resists, armor, Overburn
# and the Resonance curve — and would then drift from every other
# attack in the game. Their clauses are name-keyed blocks inside
# `_resolve` instead (the Ice Lance / Pyroblast / Overpower pattern).
func _special_slow_burn(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: time, bought. THE MARKER RIDES THE ENEMY, NOT HIM — what is
	# being held is that enemy's own Burn clock, and `tick_statuses`
	# reads the marker on the unit whose statuses it is ticking.
	# It is applied to EVERY living enemy including those not yet
	# alight, which is not sloppiness: fire laid inside the window is
	# held too, so Slow Burn into Firestorm is a real line of play and
	# not merely Firestorm into Slow Burn.
	var sb_turns := SLOW_BURN_TURNS
	var sb_n := 0
	for foe in enemies:
		if not _pickable(foe):
			continue
		_apply_status(foe, "slow_burn", sb_turns, 0, 0, attacker)
		sb_n += 1
	_sfx("bomb", -10.0, 0.7)
	attacker.float_text("SLOW BURN", Color(1.0, 0.72, 0.35))
	_message("%s banks the fire" % attacker.unit_name)
	_log("%s: Slow Burn — Burn stops counting down on %d %s for %s (it still burns)" % [
		attacker.unit_name, sb_n, "enemy" if sb_n == 1 else "enemies",
		_laid_words(attacker, sb_turns)], "#e08850")


func _special_funeral_pyre(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: fire converted into survival. IT USES THE EXISTING BARRIER
	# DOOR — the one Magic Barrier and Divine Shield share — rather than
	# a third absorb: the absorb arithmetic, the Warded Robes rider and
	# the prevented ledger all already hang off that status.
	# DELIBERATELY NOT `divine`, for Magic Barrier's own reason: Faith
	# is the Devout's engine and a Mage's ward feeding Conviction would
	# be a spec mechanic leaking out through a Mage card.
	if target != null and not target.dead:
		var fp_st: Dictionary = target.get_status("burn")
		var fp_turns: int = maxi(int(fp_st.get("turns", 0)), 0)
		var fp_tick: int = int(fp_st.get("tick", 0))
		if fp_tick <= 0:
			fp_tick = DOT_STATUSES["burn"]
		# The damage that Burn WOULD have dealt: what is left on the
		# clock times what each tick is worth. Read before the consume,
		# because the consume is what makes it stop being true.
		var fp_would := fp_turns * fp_tick
		var fp_share := PYRE_SHARE_PERFECT
		var fp_power := int(round(fp_would * fp_share))
		# BATCH FK — THE RUNE OF THE ASHFALL LEAVES THE FIRE STANDING.
		# The shield is already computed from what the Burn WOULD have
		# dealt — read before the consume, because the consume is what
		# makes it stop being true — so the rune is exactly this one
		# refusal and no arithmetic of its own.
		#
		# **THE REFUND GOES WITH THE CONSUMPTION AND THAT IS THE PRICE.**
		# `_overburn_refund` is paid per turn CONSUMED; nothing is
		# consumed, so `fp_turns` is passed as zero below rather than
		# the call being removed — the passive's ONE door keeps its
		# five call sites and its rule ("a consuming cast is refunded")
		# stays true rather than acquiring an exception. What he buys
		# with the Mana is a board that still feeds Overburn.
		var fp_kept: bool = attacker.rune_ashfall > 0
		if not fp_kept:
			target.remove_status("burn")
		if fp_power > 0:
			# `add_status` already MAXES power and turns on
			# re-application, so a fresh pyre can never be worth less
			# than the ward it replaces and this site needs no
			# arithmetic of its own (Magic Barrier's note).
			_apply_status(attacker, "barrier", PYRE_SHIELD_TURNS, fp_power)
			var fp_bst := attacker.get_status("barrier")
			if not fp_bst.is_empty():
				fp_bst["src"] = attacker.unit_name
			attacker.float_text("BARRIER %d" % fp_power,
				Color(0.40, 0.85, 0.95))
		_sfx("parry", -8.0, 0.8)
		if fp_turns <= 0:
			# A LEGAL CAST THAT FINDS NOTHING: the gate only asks that
			# SOMETHING on the field is alight, so a player can aim this
			# at the wrong body. Say so rather than printing "a shield of
			# 0" as though that were the effect (the Stoke line's rule).
			_message("%s finds no fire to smother" % attacker.unit_name)
			_log("%s: Funeral Pyre finds no Burn on %s" % [
				attacker.unit_name, target.unit_name], "#909090")
		else:
			_message("%s wears the fire without smothering it" % attacker.unit_name \
				if fp_kept else "%s smothers the fire and wears it" % attacker.unit_name)
			_log("%s: Funeral Pyre — %d turn%s of Burn %s on %s (worth %d), a shield of %d" % [
				attacker.unit_name, fp_turns,
				"" if fp_turns == 1 else "s",
				"LEFT STANDING (Rune: the Ashfall)" if fp_kept else "consumed from",
				target.unit_name, fp_would,
				fp_power], "#70d878")
		# The refund is the PASSIVE's, through the ONE door every other
		# Burn consumer already shares (AR's rule; Crucible doubles it).
		# A FIFTH consumer arriving and inheriting it is that rule
		# working — test_batch_ar's pinned call-site count goes 4 -> 5.
		_overburn_refund(attacker, 0 if fp_kept else fp_turns)


func _special_killing_frost(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the accumulation pays on its own. His stacks have only ever
	# counted toward a freeze, so a fight where the freeze never lands
	# is a fight where his build did nothing.
	#
	# THE STACKS ARE APPLIED ONE `_apply_status` CALL AT A TIME rather
	# than by writing the pile directly, and that is load-bearing:
	# `add_status` clamps chilled at 4 and the branch in `_apply_status`
	# is where four stacks FLASH-FREEZE. Setting the number would skip
	# both, so an enemy driven to four by this card would sit there
	# un-frozen — the card's last line made false.
	#
	# NOTE the special's id matches a talent COUNTER's name
	# (`u.killing_frost`, the +15 on the held-enemy window). Different
	# namespaces and nothing reads across them; it is the label
	# collision reported in `Classes.draft_ability`, not a shared field.
	var kf_stacks := KILLING_FROST_STACKS_PERFECT if is_perfect \
		else KILLING_FROST_STACKS
	var kf_total := 0
	var kf_n := 0
	for foe in enemies:
		if not _pickable(foe) or not foe.has_status("chilled"):
			continue
		var kf_raw := 0.01 * ab.damage * attacker.attack * mult \
			* randf_range(0.9, 1.1)
		kf_raw = _special_raw(attacker, ab, foe, kf_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
		var kf_res := _blow_resist(attacker, foe, "frost")
		kf_raw *= 1.0 - kf_res
		var kf_final := maxi(int(round(kf_raw
			* (1.0 - _blow_armor(attacker, ab, foe)))), 1)
		kf_final = _rootbound_precut(foe, kf_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var kf_pr := _special_bd(attacker, ab, foe, ab.pressure)
		var kf_hit: Dictionary = foe.take_hit(kf_final, kf_pr)
		_stat("dmg_hero_" + attacker.unit_name, kf_final)
		_stat_bd(attacker, kf_pr)
		await _special_landed(attacker, ab, foe, kf_hit, kf_pr)
		kf_total += kf_final
		kf_n += 1
		foe.float_text("%d Killing Frost" % kf_final,
			Color(0.62, 0.85, 1.0))
		if kf_hit.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % foe.unit_name)
			_log("† %s dies" % foe.unit_name, "#e05050")
			_on_enemy_death(foe)
			continue
		for _i in kf_stacks:
			_apply_status(foe, "chilled", 3, 0, 0, attacker)
		_note_debuff_applied(attacker, "chilled")
	_sfx("break", -9.0, 1.2)
	_message("%s drives the cold home!" % attacker.unit_name)
	_log("%s: Killing Frost — %d damage across %d Chilled %s, +%d stacks each%s" % [
		attacker.unit_name, kf_total, kf_n,
		"enemy" if kf_n == 1 else "enemies", kf_stacks,
		" [PERFECT]" if is_perfect else ""], "#7cc8f0")


func _special_hoarfrost_armor(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: stacks built without spending a turn applying them, and the
	# only defence in his kit a boss cannot shrug (the other one is a
	# hold). Both halves live elsewhere and each says where the other
	# is: the 25% at the strike-target block, the retaliation in the
	# post-strike block beside Immolate's ignite.
	var hf_turns := HOARFROST_TURNS
	_apply_status(attacker, "rimeguard", hf_turns)
	_sfx("parry", -7.0, 1.3)
	attacker.float_text("HOARFROST", Color(0.62, 0.85, 1.0))
	_message("%s sheathes himself in ice" % attacker.unit_name)
	_log("%s: Hoarfrost Armor — -%d%% damage taken, and strikers gain %d Chilled (%s)" % [
		attacker.unit_name, int(HOARFROST_CUT * 100), HOARFROST_STACKS,
		_laid_words(attacker, hf_turns)], "#70d878")


func _special_inner_arcane(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the ramp's opening move and its panic button in one card.
	# IT COUNTS THE LIVING, so it is widest on turn one and shrinks as
	# the fight is won — the opposite shape to everything else he owns.
	# IT GOES THROUGH `_gain_resonance`, THE ONE DOOR, so Harmonic
	# Convergence's build-reads-the-build clause pays on it exactly as
	# it pays on every other gain rather than being carved out here.
	var ia_alive := enemies.filter(func(e): return not e.dead).size()
	var ia_low := attacker.hp * INNER_ARCANE_LOW_AT <= attacker.max_hp
	var ia_gain := ia_alive * (INNER_ARCANE_LOW_MULT if ia_low else 1) + INNER_ARCANE_BONUS
	_sfx("perfect", -8.0, 1.2)
	# LOG HONESTY, found by watching a smoke (Batch BC's Blessed Barrier
	# precedent): `_gain_resonance` REFUSES a unit that does not hold the
	# meter, so the line below reports the DELTA rather than the amount
	# asked for. Unreachable in a real draft — only an Arcanist is ever
	# offered this — but `DOD_SIM_ABILITIES` hands it to every hero, and a
	# Devout reading "+2 Resonance (now 0)" is a lie on the page whichever
	# way it got there.
	var ia_before := attacker.second_resource
	if ia_gain > 0:
		_gain_resonance(attacker, ia_gain)
	var ia_got := attacker.second_resource - ia_before
	_message("%s gathers the storm inward" % attacker.unit_name)
	_log("%s: Inner Arcane — %d %s standing%s: +%d Resonance (now %d)" % [
		attacker.unit_name, ia_alive,
		"enemy" if ia_alive == 1 else "enemies",
		", and he is below half health" if ia_low else "", ia_got,
		attacker.second_resource], "#b085e0")


# ========== BATCH CB: TRANCHE 3, THE MAGE NINE ==========
# SEVEN OF THE NINE RESOLVE HERE. COLD IRON and UNMAKING deliberately
# carry NO `special` (the BV five-of-nine pattern): both are ordinary
# strikes that need crits, armor, resists, Break and the parry roll, and
# `_resolve` sends anything holding a `special` down this function
# instead — so both key on `display_name` at the ordinary rider sites.
func _special_firedraw(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the bank CONSOLIDATED. Detonation pays 250% of ONE enemy's
	# remaining Burn, so a field of shallow fires is worth far less than
	# one deep one, and this is how the field becomes one deep one.
	#
	# THREE CLAUSES THAT COULD EACH SILENTLY DO NOTHING, and all three
	# are properties of the loop rather than of a guard bolted on:
	#   · IT TAKES UP TO 4 FROM EACH — `mini(take, left)`, so an enemy
	#     holding 2 gives 2 and is not left owing a debt;
	#   · IT NEVER TOUCHES THE TARGET'S OWN BURN — the `foe == target`
	#     skip, which is what makes this a consolidation rather than a
	#     no-op that moves a stack onto itself;
	#   · WITH ONE ENEMY ON THE FIELD IT MOVES NOTHING, which falls out
	#     of the same skip and is said in the log rather than printed as
	#     "0 turns" as though that were the effect (the Stoke line's
	#     rule).
	if target != null and not target.dead:
		var fd_take := FIREDRAW_TAKE_PERFECT
		var fd_binfo: Array = STATUS_INFO["burn"]
		var fd_moved := 0
		var fd_from := 0
		var fd_deep := 0
		for foe in enemies:
			if not _pickable(foe) or foe == target:
				continue
			var fd_st: Dictionary = foe.get_status("burn")
			var fd_left: int = maxi(int(fd_st.get("turns", 0)), 0)
			if fd_left <= 0:
				continue
			# BATCH DH §2 — THE DRAW RUNS DEEPER OUT OF A BODY ANOTHER
			# SPEC HAS ALREADY WORKED. `_other_spec_debuff` reads the
			# CURATED `DEBUFF_IDS` LIST — §0's rule, and the same list
			# Trapper and Overwhelm count — rather than a second
			# hand-rolled table that would drift away from it.
			#
			# IT IS A PROPERTY OF EACH SOURCE BODY, NOT OF THE TARGET,
			# which is what makes it a DRAW clause rather than a damage
			# one: a field the Cryomancer has chilled and the Occultist
			# has marked gives up its fire faster than a clean one.
			var fd_this := fd_take
			if _other_spec_debuff(foe):
				fd_this += FIREDRAW_DEEP_BONUS
				fd_deep += 1
			# BATCH FK — THE RUNE OF THE CHAIN FIRE takes the body's
			# whole fire instead of a fixed draught. It is written as
			# the `mini` falling away rather than as a large `fd_this`,
			# so the DEEP bonus above stays a real clause on an unruned
			# draw and becomes moot on a runed one rather than
			# double-counting into a cap that no longer binds.
			var fd_spent: int = fd_left if attacker.rune_chain_fire > 0 \
				else mini(fd_this, fd_left)
			if fd_left - fd_spent <= 0:
				foe.remove_status("burn")
			else:
				foe.update_status("burn", fd_binfo[1], fd_binfo[3], -1,
					fd_left - fd_spent)
			fd_moved += fd_spent
			fd_from += 1
		if fd_moved > 0:
			# It goes through `_apply_status`, which ADDS turns on a
			# re-application (unit.gd's burn branch) — so the fire lands
			# ON TOP of what the target already holds rather than
			# replacing it. NOTE it therefore also rides EMBERKEEP if he
			# is holding one: that is the two cards composing and is
			# documented at Emberkeep rather than carved out here.
			_apply_status(target, "burn", fd_moved, 0,
				_dot_tick("burn", attacker), attacker)
		_sfx("bomb", -9.0, 0.75)
		attacker.float_text("FIREDRAW", Color(1.0, 0.55, 0.25))
		if fd_moved <= 0:
			_message("%s finds no other fire to draw" % attacker.unit_name)
			_log("%s: Firedraw — no OTHER enemy is alight, so nothing moves" % \
				attacker.unit_name, "#909090")
		else:
			_message("%s draws the field's fire together" % attacker.unit_name)
			_log("%s: Firedraw — %d turn%s of Burn pulled from %d %s onto %s (%d gave up more, already worked by another spec)" % [
				attacker.unit_name, fd_moved,
				"" if fd_moved == 1 else "s", fd_from,
				"enemy" if fd_from == 1 else "enemies", target.unit_name,
				fd_deep], "#e08850")


func _special_pyre_wake(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the bank SCATTERED rather than cashed — the only card in the
	# game that converts DEPTH into WIDTH. A twelve-turn stack becomes
	# twelve small fires and 96% of Attack spread across the board.
	#
	# THE OVERBURN READ IS TAKEN BEFORE THE CONSUME, which is
	# Detonation's ordering rule since AG and Cinderfall's and Wildfire's
	# since: THIS cast is not paid for the turns it is about to destroy,
	# and every later one is correctly paid for what is left.
	if target != null and not target.dead:
		# LI — Overburn is the shared door's now (`_blow_spends`): the fire standing before this one is taken.
		var pw_burn := _total_burn_turns()
		var pw_st: Dictionary = target.get_status("burn")
		var pw_turns: int = maxi(int(pw_st.get("turns", 0)), 0)
		target.remove_status("burn")
		var pw_pct := PYRE_WAKE_PERFECT_PCT if is_perfect else ab.damage
		var pw_total := 0
		var pw_lit := 0
		for _pw_i in pw_turns:
			var pw_pool := enemies.filter(func(e): return _pickable(e))
			if pw_pool.is_empty():
				break
			var pw_mark: BattleUnit = pw_pool.pick_random()
			var pw_raw := 0.01 * pw_pct * attacker.attack * mult \
				* randf_range(0.9, 1.1)
			pw_raw = _special_raw(attacker, ab, pw_mark, pw_raw, pw_burn)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			var pw_res := _blow_resist(attacker, pw_mark, "fire")
			pw_raw *= 1.0 - pw_res
			var pw_final := maxi(int(round(pw_raw
				* (1.0 - _blow_armor(attacker, ab, pw_mark)))), 1)
			pw_final = _rootbound_precut(pw_mark, pw_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var pw_pr := _special_bd(attacker, ab, pw_mark, ab.pressure)
			var pw_hit: Dictionary = pw_mark.take_hit(pw_final, pw_pr)
			_stat("dmg_hero_" + attacker.unit_name, pw_final)
			await _special_landed(attacker, ab, pw_mark, pw_hit, pw_pr)
			pw_total += pw_final
			pw_mark.float_text("%d Pyre Wake" % pw_final,
				Color(1.0, 0.55, 0.25))
			if pw_hit.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % pw_mark.unit_name)
				_log("† %s dies" % pw_mark.unit_name, "#e05050")
				_on_enemy_death(pw_mark)
				continue
			# The fire is laid AFTER the blow, on a body still standing.
			_apply_status(pw_mark, "burn", PYRE_WAKE_TURNS, 0,
				_dot_tick("burn", attacker), attacker)
			pw_lit += 1
		_sfx("bomb", -8.0, 1.1)
		if pw_turns <= 0:
			# A LEGAL CAST THAT FINDS NOTHING — the gate only asks that
			# SOMETHING on the field is alight, so a player can aim this
			# at the wrong body. Funeral Pyre's rule, same words.
			_message("%s finds no pyre to scatter" % attacker.unit_name)
			_log("%s: Pyre Wake finds no Burn on %s" % [attacker.unit_name,
				target.unit_name], "#909090")
		else:
			_message("%s scatters the pyre across the field!" % \
				attacker.unit_name)
			_log("%s: Pyre Wake — %d turn%s consumed from %s becomes %d fire%s for %d damage%s" % [
				attacker.unit_name, pw_turns,
				"" if pw_turns == 1 else "s", target.unit_name, pw_lit,
				"" if pw_lit == 1 else "s", pw_total,
				" [PERFECT]" if is_perfect else ""], "#e08850")
		# The refund is the PASSIVE's, through the ONE door Detonation,
		# Wildfire, Cinderfall, Ember Debt and Funeral Pyre already
		# share. A SIXTH consumer arriving and inheriting it is AR's rule
		# still working — test_batch_ar's pinned call-site count goes
		# 5 -> 6.
		_overburn_refund(attacker, pw_turns)


func _special_emberkeep(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: THE MULTIPLIER ON GETTING FIRE. Everything else in his pool
	# is downstream of already having a bank; this is the only card that
	# changes how much arrives.
	#
	# THE WHOLE MECHANIC IS ONE CLAUSE AT `_apply_status`'s `eff_turns`
	# BLOCK, scoped to the SRC exactly as Permafrost is — so an enemy
	# Ashblade's burn, a rune's burn and a second applier's burn are all
	# correctly untouched, and every Burn HE applies rides it with no
	# per-ability list to keep up to date. THE CAST ITSELF ONLY OPENS THE
	# WINDOW.
	var ek_turns := EMBERKEEP_TURNS
	_apply_status(attacker, "emberkeep", ek_turns)
	_sfx("heal", -9.0, 0.8)
	attacker.float_text("EMBERKEEP", Color(1.0, 0.68, 0.30))
	_message("%s banks the heat" % attacker.unit_name)
	_log("%s: Emberkeep — for %s every Burn ANY HERO applies lands at DOUBLE duration (fire already burning is untouched)" % [
		attacker.unit_name, _laid_words(attacker, ek_turns)], "#e08850")


func _special_deep_winter(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the hold as a TEMPLATE, applied wide. Rimebinding copies the
	# prison to one enemy; this copies it to all of them.
	#
	# THE STACKS GO ON ONE `_apply_status` CALL AT A TIME, which is
	# KILLING FROST's rule and is load-bearing for the same reason:
	# `add_status` clamps chilled at 4 and the branch inside
	# `_apply_status` is where four stacks FLASH-FREEZE. Writing the pile
	# directly would skip both, so an enemy driven to four by this card
	# would sit there un-frozen — the card's own synergy line made false.
	# It also means BN's re-entrancy guard covers this card for free.
	var dw_deepest := 0
	for dw_held in _holds:
		if not dw_held.dead:
			dw_deepest = maxi(dw_deepest, dw_held.status_stacks("chilled"))
	if dw_deepest < 1:
		# STATED RATHER THAN LEFT TO FIZZLE (§3's instruction): the card
		# is a template with no template, and the log says which half is
		# missing rather than printing a silent nothing.
		_log("%s: Deep Winter — he holds nothing, so there is no prison to copy" % \
			attacker.unit_name, "#909090")
	else:
		# HALF, ROUNDED DOWN. The perfect rounds UP instead, which is
		# worth exactly one stack and only on an odd pile — a deliberate
		# small perfect on a card whose base effect is already wide.
		var dw_n: int = int(dw_deepest / DEEP_WINTER_DIVISOR)
		dw_n = int((dw_deepest + 1) / DEEP_WINTER_DIVISOR)
		if dw_n < 1:
			_log("%s: Deep Winter — the prison is only %d stack deep, so half of it is nothing" % [
				attacker.unit_name, dw_deepest], "#909090")
		else:
			var dw_hit := 0
			for foe in enemies:
				if not _pickable(foe):
					continue
				for _dw_i in dw_n:
					if not foe.dead:
						_apply_status(foe, "chilled", 3, 0, 0, attacker)
				dw_hit += 1
			_note_debuff_applied(attacker, "chilled")
			_sfx("break", -9.0, 0.9)
			_message("%s spreads the winter" % attacker.unit_name)
			_log("%s: Deep Winter — the prison stands %d deep, so %d %s gain %d stack%s of Chilled each" % [
				attacker.unit_name, dw_deepest, dw_hit,
				"enemy" if dw_hit == 1 else "enemies", dw_n,
				"" if dw_n == 1 else "s"], "#7cc8f0")


func _special_frostbind(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: TWO PRISONERS ON ONE CHAIN. It grants no second hold — it
	# gives him a second body that suffers with the first.
	#
	# THE SECOND TARGET IS THE PLAYER'S CLICK (`choose_two`, which has
	# existed since Shrapnel Charge). THE FALLBACK BELOW IS §3's RULE AND
	# IT IS WHERE THAT RULE ACTUALLY BITES: autoplay skips the clicks, so
	# without this the bot would bind a RANDOM partner. The deepest
	# Chilled pile is the right automatic answer for the same reason
	# Ordination's lowest-Faith ally is — the card wants the body already
	# closest to the threshold, because a pair that freezes together is
	# the whole point.
	var fb_first: BattleUnit = target
	var fb_second: BattleUnit = second_target
	if fb_first != null and (fb_second == null or fb_second.dead \
			or fb_second == fb_first):
		var fb_pool := enemies.filter(
			func(e): return _pickable(e) and e != fb_first)
		fb_second = null
		for fb_cand in fb_pool:
			if fb_second == null or fb_cand.status_stacks("chilled") \
					> fb_second.status_stacks("chilled"):
				fb_second = fb_cand
	if fb_first == null or fb_first.dead or fb_second == null \
			or fb_second.dead:
		_log("%s: Frostbind — there is no second body to chain to" % \
			attacker.unit_name, "#909090")
	else:
		var fb_turns := FROSTBIND_TURNS
		# THE BOND IS STORED ON BOTH ENDS AND READ FROM BOTH, so a
		# Cleansing Rite taking it off ONE partner breaks the chain
		# honestly rather than leaving a half-bond pointing at a body
		# that is no longer bound. `_frostbind_partner` is THE ONE answer
		# to "who is this chained to" and every reader goes through it.
		# THE BINDING IS THE CARD's OWN BOOKKEEPING, SO DOWNWIND LEAVES IT ALONE (HV §2c's ruling, the
		# designer's, answered in HX's brief: refused, not routed). A copy was a third body on a two-body
		# chain, bound to nobody. Held around both lays, as the snare's and the lock's are.
		_carry_withheld = true
		_apply_status(fb_first, "frostbind", fb_turns, 0, 0, attacker)
		_apply_status(fb_second, "frostbind", fb_turns, 0, 0, attacker)
		_carry_withheld = false
		var fb_st1 := fb_first.get_status("frostbind")
		if not fb_st1.is_empty():
			fb_st1["partner"] = fb_second.unit_name
		var fb_st2 := fb_second.get_status("frostbind")
		if not fb_st2.is_empty():
			fb_st2["partner"] = fb_first.unit_name
		_sfx("break", -9.0, 0.8)
		fb_first.float_text("BOUND", Color(0.55, 0.80, 1.0))
		fb_second.float_text("BOUND", Color(0.55, 0.80, 1.0))
		_message("%s chains two enemies together" % attacker.unit_name)
		_log("%s: Frostbind — %s and %s are bound for %s: Chilled lands on both, and %d%% of any blow is dealt to the other" % [
			attacker.unit_name, fb_first.unit_name, fb_second.unit_name,
			_laid_words(attacker, fb_turns), int(FROSTBIND_SHARE * 100)], "#7cc8f0")


func _special_resonant_field(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: THE CURVE ARMS THE PARTY — the cross-spec card his pool does
	# not have. At 12 stacks he is at +117%, so allies get +58%.
	#
	# THE STATUS CARRIES NO NUMBER, which is NULL FIELD's rule and the
	# whole card: the share is computed at the attacker block off his
	# CURRENT meter, so a field opened at 4 stacks really does deepen as
	# he keeps casting. Stamping the value here would freeze it at cast
	# time and quietly delete the axis.
	#
	# ALLIES ONLY, AND HE IS EXCLUDED DELIBERATELY: he already deals the
	# FULL bonus, and handing him half of it again would make the card a
	# self-multiplier on the curve it is supposed to be sharing.
	var rf_turns := RESONANT_FIELD_TURNS
	var rf_n := 0
	for ally in heroes:
		if ally.dead or ally == attacker or ally.is_companion:
			continue
		_apply_status(ally, "resonant_field", rf_turns, 0, 0, attacker)
		rf_n += 1
	_sfx("perfect", -9.0, 0.9)
	attacker.float_text("RESONANT FIELD", Color(0.80, 0.55, 1.0))
	var rf_share := int(round(attacker.resonance_dmg_bonus()
		* RESONANT_FIELD_SHARE * 100.0))
	_message("%s tunes the heroes to the storm" % attacker.unit_name)
	# LOG HONESTY, FOUND BY WATCHING A SMOKE — Inner Arcane's lesson one
	# tranche later, and it needed saying twice because the failure is the
	# same shape from the other end. `DOD_SIM_ABILITIES` hands every card to
	# every hero, so a Beastmaster can open a field; `_resonant_field_source`
	# then correctly finds no Arcanist behind it and every ally standing in
	# it is paid nothing. Announcing "3 allies deal +0%" is a buff that did
	# not happen, and a player who read it would learn the wrong rule.
	# Unreachable in a real draft (only an Arcanist is ever offered this).
	if attacker.second_resource_name != "Resonance":
		_log("%s: Resonant Field — he holds no Resonance, so there is nothing to share" % \
			attacker.unit_name, "#909090")
	else:
		_log("%s: Resonant Field — %d %s +%d%% for %s (half his own +%d%% at %d stacks, read LIVE)" % [
			attacker.unit_name, rf_n, "hero deals" if rf_n == 1 else "heroes deal", rf_share,
			_laid_words(attacker, rf_turns), int(round(attacker.resonance_dmg_bonus() * 100.0)),
			attacker.second_resource], "#b085e0")


func _special_threshold(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the late game bought early, at the cost of the ramp.
	#
	# IT SETS RATHER THAN GAINS, AND THAT IS WHY IT DOES NOT GO THROUGH
	# `_gain_resonance`: that door only ever ADDS (and Harmonic
	# Convergence multiplies what it adds), where this writes an absolute
	# number that can move DOWNWARD. Above 15 it is a real cost, which is
	# the card — an emergency, not an opener — and the log says so rather
	# than announcing a gain that did not happen.
	#
	# THE LOCKOUT IS ENFORCED AT `_gain_resonance`, THE ONE DOOR, so it
	# refuses EVERY source without naming any of them: the passive's own
	# +1 a cast, Kindled Mind, Inner Arcane, Cascade, Critical Mass,
	# Backlash, On the Edge and Singularity's crit and kill builds alike.
	# A list of sources here would go stale the first time a node was
	# added.
	if attacker.second_resource_name != "Resonance":
		# `DOD_SIM_ABILITIES` hands every card to every hero, so a Devout
		# can reach this branch in a smoke. Inner Arcane's log-honesty
		# lesson, one card later: say nothing happened rather than
		# announcing a meter he does not own.
		_log("%s: Threshold — he holds no Resonance to set" % \
			attacker.unit_name, "#909090")
	else:
		var th_before := attacker.second_resource
		attacker.second_resource = THRESHOLD_STACKS
		attacker.refresh_bars()
		var th_lock := THRESHOLD_LOCK_TURNS_PERFECT
		_apply_status(attacker, "threshold_lock", th_lock)
		_sfx("perfect", -8.0, 0.8)
		attacker.float_text("THRESHOLD", Color(0.65, 0.50, 0.90))
		_message("%s crosses the threshold" % attacker.unit_name)
		var th_verb := "climbs" if THRESHOLD_STACKS > th_before \
			else ("FALLS" if THRESHOLD_STACKS < th_before else "holds")
		_log("%s: Threshold — Resonance %s from %d to %d, and he can gain none for %s" % [
			attacker.unit_name, th_verb, th_before, THRESHOLD_STACKS,
			_laid_words(attacker, th_lock)], "#b085e0")


func _special_wildfire(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Batch AG: the wide payoff, and Batch AR's WIDE RELEASE VALVE —
	# Detonation empties one bank, this one skims them all. Every
	# burning enemy loses a turn of Burn (two on a perfect) and eats
	# 18% of Attack in fire for each turn taken; one with a single turn
	# left simply loses its Burn. The Overburn read is taken BEFORE any
	# of it is spent, so the cast that empties the field is still paid
	# for the field it emptied — only later turns see the ash.
	# LI — Overburn is the shared door's now (`_blow_spends`): the fire standing before any is spent.
	var wf_burn := _total_burn_turns()
	var wf_take := 2 if is_perfect else 1
	var wf_binfo: Array = STATUS_INFO["burn"]
	# Wildfire Spread: the unburnt catch BEFORE the drag begins, so
	# their fresh turn is in the field on this same cast — it starts
	# costing drain immediately and pays back only when something
	# eats it. That is the node, not a rounding of it.
	if attacker.wildfire_spread > 0:
		var wf_lit := 0
		for foe in enemies:
			if not _pickable(foe) or foe.has_status("burn"):
				continue
			_apply_status(foe, "burn", attacker.wildfire_spread, 0,
				_dot_tick("burn", attacker), attacker)
			wf_lit += 1
		if wf_lit > 0:
			_log("   → Talent: Wildfire Spread — %d fresh %s catches" % [
				wf_lit, "fire" if wf_lit == 1 else "fires"], "#b0a8e0")
	var wf_struck := 0
	var wf_total := 0
	var wf_turns := 0
	for foe in enemies:
		if not _pickable(foe) or not foe.has_status("burn"):
			continue
		var wf_st: Dictionary = foe.get_status("burn")
		var wf_left: int = maxi(int(wf_st.get("turns", 0)), 0)
		if wf_left <= 0:
			continue
		var wf_spent: int = mini(wf_take, wf_left)
		# Spend the fire first so the chip agrees with the hit.
		if wf_left - wf_spent <= 0:
			foe.remove_status("burn")
		else:
			foe.update_status("burn", wf_binfo[1], wf_binfo[3], -1,
				wf_left - wf_spent)
		var wf_raw := 0.18 * wf_spent * attacker.attack * mult \
			* randf_range(0.9, 1.1)
		wf_raw = _special_raw(attacker, ab, foe, wf_raw, wf_burn)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
		# Avatar of Flame burns through fire resistance here too, at the shared door.
		var wf_res := _blow_resist(attacker, foe, "fire")
		wf_raw *= 1.0 - wf_res
		var wf_final := maxi(int(round(wf_raw \
			* (1.0 - _blow_armor(attacker, ab, foe)))), 1)
		wf_final = _rootbound_precut(foe, wf_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var wf_pr := _special_bd(attacker, ab, foe, ab.pressure)
		var wf_hit: Dictionary = foe.take_hit(wf_final, wf_pr)
		_stat("dmg_hero_" + attacker.unit_name, wf_final)
		_stat_bd(attacker, wf_pr)
		await _special_landed(attacker, ab, foe, wf_hit, wf_pr)
		wf_struck += 1
		wf_total += wf_final
		wf_turns += wf_spent
		foe.float_text("%d Wildfire" % wf_final, Color(1.0, 0.55, 0.2))
		if wf_hit.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % foe.unit_name)
			_log("† %s dies" % foe.unit_name, "#e05050")
			_on_enemy_death(foe)
	if wf_struck == 0:
		_log("%s: Wildfire — nothing on the field is burning" % \
			attacker.unit_name, "#909090")
	else:
		_sfx("bomb", -8.0, 1.1)
		_message("%s drags the fire through them!" % attacker.unit_name)
		_log("%s: Wildfire — %d turn%s of Burn torn from %d %s for %d damage%s" % [
			attacker.unit_name, wf_turns, "" if wf_turns == 1 else "s",
			wf_struck, "enemy" if wf_struck == 1 else "enemies",
			wf_total, " [PERFECT]" if is_perfect else ""], "#e08850")
	# Overburn's refund, from the SAME helper Detonation calls: the
	# rule is a property of the PASSIVE, so neither ability carries
	# its own copy of it.
	_overburn_refund(attacker, wf_turns)


func _special_immolate(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH BS §3 — RE-SPECCED WITH ITS LANE, KEEPING ITS ID AND ITS
	# ABILITY SLOT. It loses BOTH Overburn clauses: the drain-doubling
	# went with the drain, and the "no damage cap" half went because the
	# cap is no longer this lane's business (§3 — it is Detonation's, and
	# it was dropped rather than rehomed). What remains is RETALIATION
	# plus MITIGATION, both pointing the same way, which is the AR
	# standard for this node read against a lane that now defends.
	_sfx("parry", -7.0, 1.1)
	_apply_status(attacker, "immolate", 4)
	_message("%s wraps himself in fire!" % attacker.unit_name)
	_log("%s: Immolate — -%d%% damage taken and attackers ignite (%s)" % [
		attacker.unit_name, int(IMMOLATE_CUT * 100),
		_laid_words(attacker, 4)],
		"#e08850")


func _special_backdraft(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Lights nothing new: it only deepens what is already alight, which
	# is what makes it a commitment rather than a spreader. The usable
	# gate keeps it dark with an empty field.
	var bd_turns := 3 if is_perfect else 2
	var bd_binfo: Array = STATUS_INFO["burn"]
	var bd_hit := 0
	for foe in enemies:
		if not _pickable(foe) or not foe.has_status("burn"):
			continue
		var bd_st: Dictionary = foe.get_status("burn")
		foe.update_status("burn", bd_binfo[1], bd_binfo[3], -1,
			maxi(int(bd_st.get("turns", 0)), 0) + bd_turns)
		foe.float_text("Burn +%d turns" % bd_turns, bd_binfo[2])
		bd_hit += 1
	_sfx("bomb", -8.0, 0.9)
	_message("%s feeds the fire air!" % attacker.unit_name)
	_log("%s: Backdraft — +%d turns of Burn on %d burning %s%s" % [
		attacker.unit_name, bd_turns, bd_hit,
		"enemy" if bd_hit == 1 else "enemies",
		" [PERFECT]" if is_perfect else ""], "#e08850")


func _special_rime(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("break", -9.0, 1.4)
	# Icy Resolve (talent): the hoarfrost roots deeper.
	var rime_turns := 4 + attacker.icy_resolve_ranks
	_apply_status(target, "rime", rime_turns)
	_apply_status(target, "frostbite", 2, 0, 0, attacker)
	_message("%s rimes %s!" % [attacker.unit_name, target.unit_name])
	_log("%s: Rime on %s — its chills will spread (%s)" % [
		attacker.unit_name, target.unit_name, _laid_words(target, rime_turns)], "#7cc8f0")


func _special_glacial_prison(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Deep Freeze row 4: the hold WITHOUT the build. It skips the four
	# stacks entirely, which is what makes the lane's opening move a
	# choice rather than a countdown. Everything after the freeze —
	# Glacial Economy, Bitter Cold, the limit eviction, the boss
	# carve-out — comes free, because it goes through _hold_freeze like
	# every other freeze in the game.
	_sfx("break", -9.0, 0.8)
	_message("%s seals %s in ice!" % [attacker.unit_name, target.unit_name])
	_log("%s: Glacial Prison reaches for %s" % [attacker.unit_name,
		target.unit_name], "#7cc8f0")
	if not target.has_status("chilled"):
		_apply_status(target, "chilled", 3, 0, 0, attacker)
		_note_debuff_applied(attacker, "chilled")
	_hold_freeze(target, attacker)
	# BATCH FK — THE RUNE OF THE GLASS PRISON. A SECOND body is sealed,
	# and both cells are glass: any damage shatters them.
	#
	# **IT RAISES `_hold_limit`, WHICH IS THE ONLY HONEST WAY TO DO IT.**
	# The limit is enforced by an eviction loop at the bottom of
	# `_hold_freeze` — seal a second enemy without moving the limit and
	# the first is evicted on the spot, which is exactly the Frostbind
	# defect BATCH CB found by driving the card rather than reading it.
	# `rune_glass_prison` is read by `_hold_limit` itself, so Second
	# Prison and Absolute Zero compose with it rather than colliding.
	#
	# **AND THE TRADEOFF IS REAL RATHER THAN COSMETIC**: `glass_hold` is
	# stamped on both bodies, and `take_hit` releasing on the first point
	# of damage is what a hold normally refuses — an ally's cleave, a
	# DoT tick or a stray AoE now spends the prison the Cryomancer paid
	# for. Half the depth is the `hold_turns` seed below.
	if attacker.rune_glass_prison > 0:
		target.glass_hold = true
		var gp_pool: Array = enemies.filter(
			func(e): return _pickable(e) and e != target and not _is_held(e))
		if gp_pool.is_empty():
			_log("   → Rune: the Glass Prison finds no second body to seal", "#909090")
		else:
			var gp_second: BattleUnit = gp_pool.pick_random()
			if not gp_second.has_status("chilled"):
				_apply_status(gp_second, "chilled", 3, 0, 0, attacker)
				_note_debuff_applied(attacker, "chilled")
			_hold_freeze(gp_second, attacker)
			gp_second.glass_hold = true
			_log(("   → Rune: the Glass Prison — %s is sealed as well, and BOTH cells are glass"
				if _is_held(gp_second) else "   → Rune: the Glass Prison — %s resists the seal") % \
				gp_second.unit_name, "#7cc8f0")


func _special_cryoclasm(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Thaw row 4: CONTROL AS A VERB — the lockdown relocates without
	# being spent. Deliberately NOT routed through _hold_release: a move
	# is not a release, so Shockwave and Honed Shards do not fire
	# and the hold he is paying for is still the hold he has.
	var cc_from: BattleUnit = null
	for cc_h in _holds:
		if not cc_h.dead:
			cc_from = cc_h      # the OLDEST living prison moves
			break
	if cc_from == null or cc_from == target or target.dead:
		_log("%s: Cryoclasm finds nothing to move" % attacker.unit_name, "#909090")
	else:
		var cc_stacks := cc_from.status_stacks("chilled")
		_sfx("break", -9.0, 1.1)
		_message("%s hurls the ice from %s onto %s!" % [attacker.unit_name,
			cc_from.unit_name, target.unit_name])
		_log("%s: Cryoclasm — the prison is hurled at %s (x%d Chilled travels)" % [
			attacker.unit_name, target.unit_name, cc_stacks], "#7cc8f0")
		_holds.erase(cc_from)
		cc_from.remove_status("frozen")
		cc_from.set_chilled_stacks(HOLD_RELEASE_STACKS)
		if is_inf(cc_from.next_time):
			cc_from.next_time = _clock + BASIC_DELAY * 100.0 \
				/ maxf(cc_from.effective_speed(), 0.1)
		if not target.has_status("chilled"):
			_apply_status(target, "chilled", 3, 0, 0, attacker)
			_note_debuff_applied(attacker, "chilled")
		target.set_chilled_stacks(cc_stacks)
		_hold_freeze(target, attacker)


func _special_stabilize(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Vents the Resonance stacks ABOVE the floor (2, raised by Still
	# Mind): Mana back and a damage-reduction ward per stack consumed.
	# A tactical valve, not a reset — the engine keeps running (Batch P).
	# Batch AT: MASTER OF MOMENTS IS GONE — free venting was the most
	# anti-escalation node in the game, and its id carries Perfect
	# Conversion now. Stabilize ALWAYS consumes, which is what makes
	# earning it a real decision rather than a free button.
	var st_floor := 2 + attacker.still_mind_ranks
	var st_stacks := attacker.second_resource - st_floor
	attacker.second_resource = st_floor
	var st_mana := 5 * st_stacks
	attacker.resource = mini(attacker.resource + st_mana, attacker.max_resource)
	var st_dr := 10 * st_stacks
	_sfx("heal", -7.0, 0.9)
	# BATCH CP §0 — THE CLAMP, two of three. See Battle Shout for the
	# rule. Venting two stacks after venting five must not replace a
	# -50% ward with a -20% one; the Mana and the 5% heal below are
	# paid either way, which is why the ward is the only thing this
	# guard protects.
	var st_had := attacker.status_power("stabilized")
	_apply_status(attacker, "stabilized", 2, st_dr)
	if st_dr >= st_had:
		attacker.update_status("stabilized", "-%d%%" % st_dr,
			"Stabilized: takes %d%% less damage\n(10%% per Resonance stack consumed)." % st_dr,
			st_dr)
	attacker.float_text("+%d Mana" % st_mana, Color(0.5, 0.7, 1.0))
	var st_heal := maxi(int(round(attacker.max_hp * 0.05)), 1)
	attacker.heal_amount(st_heal)
	attacker.float_text("+%d" % st_heal, Color(0.4, 0.9, 0.45))
	attacker.refresh_bars()
	_message("%s stabilizes!" % attacker.unit_name)
	_log("%s: Stabilize — %d stacks vented (%d remain): +%d Mana, -%d%% damage taken (%s)" % [
		attacker.unit_name, st_stacks, attacker.second_resource,
		st_mana, st_dr, _laid_words(attacker, 2)], "#b085e0")


func _special_overcharge(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# RE-SPECCED (Batch AT): raising a cap to 8 is meaningless once
	# there is no cap, so it COMPOUNDS THE RAMP instead — gain Resonance
	# equal to half the stacks he already holds (all of them on a
	# perfect). At ten stacks that is five; at twenty it is ten. Once
	# per battle — TWICE once the tree node has landed on an Overcharge
	# he already earned (Batch AU §1's authored fallback), which is why
	# this counts uses rather than setting a spent flag.
	attacker.overcharge_uses += 1
	attacker.overcharge_mult = 1.0
	var oc_gain := int(floor(attacker.second_resource * attacker.overcharge_mult))
	_sfx("perfect", -6.0, 0.8)
	# The chip means "no feeding left", not "has fed once" — with the
	# node's second use still owed it would otherwise be a lying chip.
	if not attacker.overcharge_ready():
		_apply_status(attacker, "overcharged", -1)
	if oc_gain > 0:
		_gain_resonance(attacker, oc_gain)
	attacker.refresh_bars()
	_message("%s OVERCHARGES!" % attacker.unit_name)
	_log("%s: Overcharge — the storm feeds on itself: +%d Resonance (now %d)" % [
		attacker.unit_name, oc_gain, attacker.second_resource], "#b085e0")
