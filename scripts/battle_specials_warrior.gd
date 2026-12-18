# REFACTOR battle-resolve — ONE OF THE FIVE FILES THE ARMS OF `_resolve_special` WERE MOVED INTO, BY CLASS POOL.
# THE WARRIOR's SPECIALS: each arm of `_resolve_special`'s old `match ab.special:` is its own function here, `_special_<name>`,
# reached through `SPECIAL_ARMS` (battle.gd) from `_resolve_special` (battle_cast.gd). Each arm's lines moved unchanged,
# two tabs shallower; a comment that stood between two arms heads the arm it stood above.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; the arms sit above `battle_cast.gd` because five of them
# call what only that file holds (`_corpse_explosion`, `_rally_forward`, `_blood_debt_payer`, `_live_block_chance`,
# `_other_spec_debuff`), and so the five files are one shelf.
extends "res://scripts/battle_cast.gd"


func _special_rally(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# BATCH CR §2 — 50 WAS THE PERFECT'S NUMBER AND IS BACK TO THE BASE'S.
	# Pre-fold this read `50 if is_perfect else int(30 * mult)`; CN took
	# the bar off, so the perfect became the base. The old BASE is the
	# ruling, not the old formula — with no bar there is no `mult` to
	# scale by, so 30 is flat and cannot come back as a grade curve.
	# The 20% -> 30% resource fold on the line below is ACCEPTED (CR §4,
	# the 33 magnitude folds) and is deliberately NOT reverted with it.
	var pressure_cut := 30
	var res_pct := 0.30
	_sfx("heal", -9.0, 0.7)
	_message("%s rallies every ally!" % attacker.unit_name)
	# BATCH DL §1 — THE PRESSURE CLAUSE READS `_hero_side()`, SO THE BEAST
	# SHEDS TOO. **THIS CARD CARRIES TWO CLAUSES OF DIFFERENT SHAPE UNDER
	# ONE WORD AND THAT IS WHY IT SURVIVED TWO SWEEPS** — DJ §2 read the
	# ability and DK §2 ruled on the ability, and both were looking at the
	# ally-worded RESOURCE half. The Pressure half said "the whole party",
	# which is neither of the two words, so nothing was sweeping for it.
	#
	# A companion HAS a Break meter — `pressure`, against its own
	# `stability` — so this is a payload it can plainly receive, and DK's
	# own Hold the Line is the precedent: Break relief already widened to
	# companions on that same meter. MEASURED on a live summoned bear:
	# 0 Pressure shed before, 30 after, against a hero's 30 either way.
	#
	# `dead` IS EXCLUDED and `_hero_side()` is the authored name for that
	# decision. The reason is Hold the Line's exactly: a corpse has no
	# meter running, and the loop already filtered `not he.dead`.
	for h in _hero_side():
		h.pressure = maxi(h.pressure - pressure_cut, 0)
		h.float_text("-%d Pressure" % pressure_cut, Color(0.8, 0.5, 1.0))
		h.refresh_bars()
	# AND THE RESOURCE CLAUSE DOES NOT MOVE — it walks the four, for
	# Rallying Cry's and War Stomp's reason: a companion carries no
	# resource bar to fill (`resource_name` is "", and `unit.gd` renders
	# its plate without one). **THE GUARD IS NEW AND IS NOT DECORATION**:
	# those two refuel loops both carry it and DK cited its presence as
	# the evidence for their ruling; this was the one of the three that
	# lacked it. `max_resource` is NOT 0 on a companion — it is
	# `unit.gd`'s default 100, never overridden at the summon — so a
	# widening of THIS loop would have paid a beast 30 points of a bar
	# that does not exist. The guard is what makes the recorded reason
	# true at the site rather than only in a comment.
	for h in heroes:
		if h.dead or h == attacker or h.resource_name == "":
			continue
		var gain := int(h.max_resource * res_pct)
		h.resource = mini(h.resource + gain, h.max_resource)
		h.float_text("+%d %s" % [gain, h.resource_name], Color(0.5, 0.8, 1.0))
		h.refresh_bars()
	_log("%s: Rallying Shout — allies -%d Pressure, heroes +%d%% resource (all but %s)" % [
		attacker.unit_name, pressure_cut, int(res_pct * 100), attacker.unit_name], "#70d878")


func _special_retaliate(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("parry", -7.0, 0.8)
	_apply_status(attacker, "retaliate", 4)
	_message("%s enters a retaliatory stance" % attacker.unit_name)
	_log("%s: Retaliation stance" % attacker.unit_name, "#70d878")


func _special_rampage(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	var total_bleed := 0
	for e in enemies:
		if not e.dead:
			total_bleed += e.bleed_buildup
	var pct := total_bleed / 10 + (10 if is_perfect else 0)
	_sfx("crit", -8.0, 0.7)
	_apply_status(attacker, "rampage", 2, pct)
	_message("%s scents the blood!" % attacker.unit_name)
	_log("%s: Rampage — +%d%% damage from the warband's wounds" % [
		attacker.unit_name, pct], "#70d878")


# ================= BATCH BP — THE WARRIOR DRAFT =================
func _special_blood_offering(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: buying the frenzy band on purpose. Blood Frenzy pays for
	# missing health and four Bloodletting nodes fire off a bleedout —
	# and he controls NEITHER. This is the one lever that lets him
	# choose when he arrives in his own power band.
	#
	# PERCENT OF **CURRENT** HEALTH, NOT MAXIMUM, AND THAT IS THE WHOLE
	# SAFETY ARGUMENT: 20% of what is left can never reach zero, and the
	# absolute cost SHRINKS as he drops, which is correct for a spec
	# that wants to live low rather than die low. The floor of 1 is
	# belt-and-braces on top of it (Dark Pact's idiom, one line), and it
	# is asserted rather than reasoned about.
	#
	# The health is removed DIRECTLY rather than through `take_hit`,
	# deliberately: this is a price he pays, not a wound anyone dealt.
	# Routing it through the damage path would feed Blood Price and
	# every on-damage rider with an event that had no attacker. The
	# recap's damage-taken ledger is booked on its own, as his own
	# cost, through `_book_self_cost` (BATCH GF — until GF it was
	# skipped with the riders, and the recap never saw the price).
	var bo_cost: int = maxi(int(round(attacker.hp * BLOOD_OFFERING_PCT)), 1)
	var bo_before: int = attacker.hp
	attacker.hp = maxi(attacker.hp - bo_cost, BLOOD_OFFERING_HP_FLOOR)
	_book_self_cost(attacker, bo_before, ab.display_name)
	var bo_rage := BLOOD_OFFERING_RAGE
	attacker.resource = mini(attacker.resource + bo_rage,
		attacker.max_resource)
	attacker.refresh_bars()
	_sfx("crit", -8.0, 0.7)
	attacker.float_text("-%d" % bo_cost, Color(0.9, 0.2, 0.25))
	attacker.float_text("+%d Rage" % bo_rage, Color(1.0, 0.5, 0.4))
	_message("%s opens a vein!" % attacker.unit_name)
	_log("%s: Blood Offering — spends %d health for %d Rage (now %d HP)" % [
		attacker.unit_name, bo_cost, bo_rage, attacker.hp], "#e05050")


func _special_gut_rip(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the bleedout stops being the enemy's clock. Bloodcraze, Scent
	# of Blood, Arterial Spray and Blood Tithe all hang off a bleedout
	# EVENT, and until now only the enemy's own accumulated buildup could
	# pull that trigger.
	#
	# IT FIRES THE **REAL** BLEEDOUT PATH AND THAT IS THE LOAD-BEARING
	# LINE OF THE ABILITY: `_add_bleed_with_burst` is topped up to 100
	# rather than a copy of the burst being written here, so every talent
	# that reads a bleedout sees this one, the Exsanguination capstone
	# and the Rune of Exsanguination still apply, Arterial Spray still
	# chains — and SLAUGHTERHOUSE still leaves the meter at 50 instead of
	# 0, which means a second Gut Rip four turns later has half a meter
	# waiting for it. A private burst here would have been the one thing
	# that made the ability do nothing for the lane it exists to serve.
	if target != null and not target.dead:
		# Read the meter BEFORE the burst empties it — the damage is paid
		# on what was CONSUMED, so it has to be captured first.
		var gr_had: int = target.bleed_buildup
		var gr_step := GUT_RIP_PERFECT_PCT if is_perfect else ab.damage
		_message("%s tears the wound wide!" % attacker.unit_name)
		_log("%s: Gut Rip — %s bleeds out on %d buildup%s" % [
			attacker.unit_name, target.unit_name, gr_had,
			" [PERFECT]" if is_perfect else ""], "#e05050")
		_add_bleed_with_burst(target, 100 - gr_had)
		if not target.dead:
			var gr_raw := 0.01 * gr_step * (gr_had / GUT_RIP_STEP) \
				* attacker.attack * mult * randf_range(0.9, 1.1)
			gr_raw = _special_raw(attacker, ab, target, gr_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			var gr_final := maxi(int(round(gr_raw
				* (1.0 - _blow_armor(attacker, ab, target)))), 1) if gr_had > 0 else 0
			gr_final = _rootbound_precut(target, gr_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var gr_pr := _special_bd(attacker, ab, target, ab.pressure)
			var gr_res: Dictionary = target.take_hit(gr_final, gr_pr)
			if gr_final > 0:
				_stat("dmg_hero_" + attacker.unit_name, gr_final)
				target.float_text("%d Gut Rip" % gr_final,
					Color(0.9, 0.25, 0.3))
			_stat_bd(attacker, gr_pr)
			_log("   → Gut Rip: %d buildup consumed, %d damage and %d BD" % [
				gr_had, gr_final, int(gr_res["bd"])], "#e07070")
			await _special_landed(attacker, ab, target, gr_res, gr_pr)
			if gr_res.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % target.unit_name)
				_log("† %s dies" % target.unit_name, "#e05050")
				_on_enemy_death(target)


# ============ BATCH BW — THE WARRIOR NINE, TRANCHE 2 ============
func _special_reckless_abandon(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the dump. Rage is a resource he accumulates and spends in
	# 20-to-35 point sips; nothing in the kit ever asked what a FULL BAR
	# is worth all at once. At 100 Rage this is +20% for three turns and
	# it costs him every ability he might have cast in that window.
	#
	# IT SCALES OFF WHAT WAS **ACTUALLY SPENT**, not off his maximum, and
	# that is the whole card: the number is read from the bar BEFORE it
	# is emptied, so a half-full Berserker buys half the buff and pays
	# half the price. A version reading `max_resource` would be a flat
	# +20% that costs nothing to time, which is a different (and worse)
	# ability wearing this one's text.
	#
	# THE BUFF RIDES BATTLE SHOUT'S OWN READ SITE, so there is ONE
	# implementation of "this unit deals N% more damage" (Warcry's rule
	# from BR, one card along) and the chip and the arithmetic cannot
	# disagree.
	var ra_spent: int = attacker.resource
	var ra_step := RECKLESS_PERFECT_PER_10 if is_perfect \
		else RECKLESS_PCT_PER_10
	var ra_pct := (ra_spent / RECKLESS_STEP) * ra_step
	var ra_turns := RECKLESS_TURNS
	attacker.resource = 0
	# BATCH CZ §1 — the whole bar left it, and the band is told. This
	# is the Berserker card the second term was written for: the one
	# that turns the resource into damage is now also the one that
	# turns it into the passive's floor.
	attacker.note_resource_spent(ra_spent)
	attacker.refresh_bars()
	# BATCH CQ §0 — THE CLAMP, five of five. Same defect, and this is
	# the one that bites hardest: the buff scales off the Rage
	# ACTUALLY SPENT, so the second cast in a window is nearly always
	# the weaker one — he dumps a full bar for +20%, rebuilds 30 Rage,
	# dumps again, and the all-in buff used to fall to +6%. The card is
	# one of CM's gated five, so it also keeps its bar. The bar is
	# zeroed and the float text fires either way; only the chip and the
	# power it carries are guarded.
	var ra_had: int = attacker.status_power("reckless_abandon")
	if ra_pct > 0:
		_apply_status(attacker, "reckless_abandon", ra_turns, ra_pct)
		if ra_pct >= ra_had:
			attacker.update_status("reckless_abandon", "+%d%%" % ra_pct,
				"Reckless Abandon: +%d%% damage for %d turns —\n%d Rage was spent to buy it, at %d%%\nper %d. There is nothing left to cast." % [
					ra_pct, ra_turns, ra_spent, ra_step, RECKLESS_STEP], ra_pct)
	_sfx("crit", -7.0, 0.7)
	attacker.float_text("-%d %s" % [ra_spent, attacker.resource_name],
		Color(1.0, 0.5, 0.4))
	_message("%s throws everything at it!" % attacker.unit_name)
	# THE LOG NAMES THE CASTER'S OWN RESOURCE AND ONLY ADVERTISES A
	# WINDOW IT ACTUALLY OPENED. Both halves were found by watching a
	# smoke run, and both teach a player the wrong rule: a hardcoded
	# "Rage" is BU's Fortified Spirit line through the same door, and
	# "5 Rage spent for +0% damage over 3 turns" announces a buff that
	# was never applied.
	if ra_pct > 0:
		_log("%s: Reckless Abandon — %d %s spent for +%d%% damage over %s%s" % [
			attacker.unit_name, ra_spent, attacker.resource_name, ra_pct,
			_laid_words(attacker, ra_turns), " [PERFECT]" if is_perfect else ""], "#e05050")
	else:
		_log("%s: Reckless Abandon — %d %s spent, which is not a full %d and buys NOTHING" % [
			attacker.unit_name, ra_spent, attacker.resource_name,
			RECKLESS_STEP], "#909090")


func _special_berserk(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the risk dial at maximum, and THE DRAWBACK IS THE PAYOFF —
	# Blood Frenzy scales his damage with missing health, so taking 30%
	# more drives him into his own power band. It is the only card in the
	# game whose downside feeds the passive of the hero holding it.
	#
	# TWO DIFFERENT CLOCKS, AND THEY ARE TWO DIFFERENT MECHANISMS ON
	# PURPOSE. The doubled strikes are CHARGES on `berserk_strikes` and
	# wait until spent; the 30% is an ordinary 3-turn status. Wiring the
	# strikes to a turn count instead would tick them away unspent on a
	# turn he could not reach anybody, which is exactly the failure
	# Feint's charges exist to avoid.
	var bk_charges := BERSERK_STRIKES
	attacker.berserk_strikes += bk_charges
	_stamp_berserk_chip(attacker)
	_apply_status(attacker, "berserk_risk", BERSERK_RISK_TURNS, BERSERK_RISK_PCT)
	attacker.update_status("berserk_risk", "+%d%%" % BERSERK_RISK_PCT,
		"Berserk: he takes %d%% MORE damage for\n%d turns. Blood Frenzy pays for missing\nhealth, so this is the way into his own\npower band." % [BERSERK_RISK_PCT, BERSERK_RISK_TURNS],
		BERSERK_RISK_PCT)
	_sfx("crit", -5.0, 0.7)
	attacker.float_text("BERSERK", Color(0.90, 0.25, 0.25), true)
	_message("%s lets it take him!" % attacker.unit_name)
	_log("%s: Berserk — his next %d STRIKES land twice (they wait until spent), and he takes %d%% more damage for %s" % [
		attacker.unit_name, attacker.berserk_strikes, BERSERK_RISK_PCT, _laid_words(attacker, BERSERK_RISK_TURNS)], "#e05050")


func _special_precision_strike(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the same blade, two intentions — and THE BRANCH BUYS WHAT THE
	# STANCE HE IS ARRIVING IN WANTS. Cast from Aggressive he lands in
	# Defensive, so it hands him defence (parry); cast from Defensive he
	# lands in Aggressive, so it hands him offence (armor bypass). That
	# is what makes the switch a feature rather than a tax: he is never
	# stranded, he always arrives holding something. THE STANCE IS READ
	# FIRST AND SWITCHED LAST, below, so the branch and the arrival can
	# never disagree.
	if target != null and not target.dead:
		# BATCH BW: `_eff_stance`, not `stance` — a Feigned Guard makes
		# his ABILITIES resolve from the other guard. The switch below
		# still moves his REAL stance, so a reader still flips.
		var ps_aggressive := _eff_stance(attacker) == "aggressive"
		var ps_turns := PRECISION_PERFECT_GRANT_TURNS if is_perfect else PRECISION_GRANT_TURNS
		var ps_hits := PRECISION_AGGRO_HITS if ps_aggressive else PRECISION_DEF_HITS
		var ps_pct := PRECISION_AGGRO_PCT if ps_aggressive \
			else PRECISION_DEF_PCT
		var ps_bd := PRECISION_AGGRO_BD if ps_aggressive \
			else PRECISION_DEF_BD
		# The GRANT lands before the strikes, so his own blow is the
		# first thing the new guard pays for — a bypass he cannot use on
		# the swing that found the seam would read as a bug.
		if ps_aggressive:
			_apply_status(attacker, "parry_up", ps_turns,
				PRECISION_PARRY_PCT)
		else:
			_apply_status(attacker, "open_guard", ps_turns)
		_message("%s finds the seam!" % attacker.unit_name)
		_log("%s: Precision Strike from the %s guard — %s%s" % [
			attacker.unit_name,
			"Aggressive" if ps_aggressive else "Defensive",
			("two cuts at %d%% and +%d%% parry for %s" % [
				ps_pct, PRECISION_PARRY_PCT, _laid_words(attacker, ps_turns)]) if ps_aggressive \
			else ("one cut at %d%% and his attacks ignore ALL armor for %s" % [
				ps_pct, _laid_words(attacker, ps_turns)]),
			" [PERFECT]" if is_perfect else ""], "#7cc8f0")
		for ps_i in ps_hits:
			if target.dead:
				break
			var ps_raw := 0.01 * ps_pct * attacker.attack * mult \
				* randf_range(0.9, 1.1)
			ps_raw = _special_raw(attacker, ab, target, ps_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			# The bypass is the shared armor door's (`_blow_armor`), the one every strike
			# reads, so the Defensive branch's own cut proves the clause.
			var ps_armor := _blow_armor(attacker, ab, target)
			var ps_final := maxi(int(round(ps_raw * (1.0 - ps_armor))), 1)
			ps_final = _rootbound_precut(target, ps_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var ps_pr := _special_bd(attacker, ab, target, ps_bd)
			var ps_res: Dictionary = target.take_hit(ps_final, ps_pr)
			_stat("dmg_hero_" + attacker.unit_name, ps_final)
			_stat_bd(attacker, ps_pr)
			target.float_text("%d" % ps_final, Color(0.65, 0.88, 1.0))
			await _special_landed(attacker, ab, target, ps_res, ps_pr)
			if ps_res.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % target.unit_name)
				_log("† %s dies" % target.unit_name, "#e05050")
				_on_enemy_death(target)
				break
		_swordmaster_switch(attacker)
		_log("   → Precision Strike: the guard changes — he comes up %s" % (
			"Aggressive" if attacker.stance == "aggressive" else "Defensive"),
			"#7cc8f0")


func _special_feint(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: their swing lands somewhere they did not intend. From the
	# front foot he tricks them into a friend; from the back foot into
	# themselves. Same arriving-stance principle as Precision Strike:
	# Aggressive (leaving for Defensive) buys the redirect he will want
	# while turtling; Defensive (leaving for Aggressive) buys charges
	# that answer the blows he is about to invite.
	# BATCH BW: `_eff_stance` for the same reason Precision Strike's
	# branch reads it — the ability resolves from the feigned guard, the
	# switch below still moves the real one.
	var ft_aggressive := _eff_stance(attacker) == "aggressive"
	if ft_aggressive:
		if target != null and not target.dead:
			var ft_pct := FEINT_PERFECT_PCT if is_perfect else FEINT_STRIKE_PCT
			var ft_raw := 0.01 * ft_pct * attacker.attack * mult \
				* randf_range(0.9, 1.1)
			ft_raw = _special_raw(attacker, ab, target, ft_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			var ft_final := maxi(int(round(ft_raw
				* (1.0 - _blow_armor(attacker, ab, target)))), 1)
			ft_final = _rootbound_precut(target, ft_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var ft_pr := _special_bd(attacker, ab, target, FEINT_BD)
			var ft_res: Dictionary = target.take_hit(ft_final, ft_pr)
			_stat("dmg_hero_" + attacker.unit_name, ft_final)
			_stat_bd(attacker, ft_pr)
			target.float_text("%d" % ft_final, Color(0.65, 0.88, 1.0))
			_message("%s sells an opening!" % attacker.unit_name)
			await _special_landed(attacker, ab, target, ft_res, ft_pr)
			if ft_res.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % target.unit_name)
				_log("† %s dies" % target.unit_name, "#e05050")
				_on_enemy_death(target)
			else:
				# BATTLE-LONG UNTIL SPENT, not a clock: "the next attack"
				# is a charge, so a Feint thrown into a lull is not
				# wasted and cannot be dodged by an enemy that simply
				# does not swing this turn. Deliberately NOT in
				# DEBUFF_IDS (see unit.gd) — it is a mark, and a
				# battle-long entry there would be cleansed first every
				# single time a mender stood.
				_apply_status(target, "feinted", -1, 0, 0, attacker)
				_log("%s: Feint — %s's next attack will land on one of its own%s" % [
					attacker.unit_name, target.unit_name,
					" [PERFECT]" if is_perfect else ""], "#7cc8f0")
	else:
		attacker.feint_guards += FEINT_GUARDS + (1 if is_perfect else 0)
		_stamp_feint_chip(attacker)
		_sfx("parry", -7.0, 0.9)
		attacker.float_text("FEINT", Color(0.45, 0.85, 1.0))
		_message("%s waits behind the blade" % attacker.unit_name)
		_log("%s: Feint — %d charges banked; each parries a blow outright and returns its damage%s" % [
			attacker.unit_name, attacker.feint_guards,
			" [PERFECT]" if is_perfect else ""], "#7cc8f0")
	_swordmaster_switch(attacker)
	_log("   → Feint: the guard changes — he comes up %s" % (
		"Aggressive" if attacker.stance == "aggressive" else "Defensive"),
		"#7cc8f0")


func _special_battle_poise(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: defence buys tempo. He is the only parry-STAT hero in the
	# game — 12% base plus Sword Mastery and High Guard — and every
	# point of it currently just makes hits smaller. THIS IS THE
	# CONNECTION HIS THREE LANES HAVE NEVER HAD: Poise feeding Blade and
	# Breaker.
	#
	# The card carries no number of its own beyond its duration; the
	# work happens at the PARRY ROLL, where Riposte, Deflection and
	# Waiting Guard all decide how often it fires.
	var bp_turns := BATTLE_POISE_TURNS
	_apply_status(attacker, "battle_poise", bp_turns)
	_sfx("parry", -7.0, 0.9)
	attacker.float_text("BATTLE POISE", Color(0.45, 0.88, 1.0))
	_message("%s settles into the guard" % attacker.unit_name)
	_log("%s: Battle Poise — for %s every attack he PARRIES takes a turn off all his other cooldowns, and once a turn buys a free Guard Change" % [
		attacker.unit_name, _laid_words(attacker, bp_turns)], "#7cc8f0")


func _special_feigned_guard(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the only card in the game that lets a build have BOTH HALVES
	# of its own toggle.
	#
	# **IT DOES NOT SWITCH THE STANCE AND MUST NOT BE BUILT TO** — there
	# is deliberately no `_swordmaster_switch` call in this branch, and
	# its absence is the whole distinction between a READER (branch and
	# flip) and a GATED card (require and stay). A future author adding
	# the switch here "for consistency with the other two stance cards"
	# would delete the ability.
	#
	# The gate-satisfying half is not written here at all: it lives in
	# `_eff_stance`, which `_ability_usable` reads. That is the site that
	# makes the card true, and it is a different site from this one.
	var fg_turns := FEIGNED_GUARD_TURNS
	_apply_status(attacker, "feigned_guard", fg_turns)
	var fg_shown := "Defensive" if attacker.stance == "aggressive" \
		else "Aggressive"
	var fg_real := "Aggressive" if attacker.stance == "aggressive" \
		else "Defensive"
	_sfx("parry", -7.0, 1.1)
	attacker.float_text("FEIGNED GUARD", Color(0.60, 0.80, 1.0))
	_message("%s shows them the wrong guard" % attacker.unit_name)
	_log("%s: Feigned Guard — for %s his abilities resolve as %s (and satisfy its requirement) while he still stands %s" % [
		attacker.unit_name, _laid_words(attacker, fg_turns), fg_shown, fg_real], "#7cc8f0")


func _special_covering_guard(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: his stat protecting someone else. THIS IS NOT REDIRECTION —
	# nothing moves to him, the attack simply STOPS, which is what Block
	# does and what nothing else in the game does.
	#
	# The status carries only the WARDER'S NAME; the number is looked up
	# LIVE at the block roll (`_live_block_chance`), so Shieldwall,
	# Heavy Plating's climb and Bulwark Line all feed it. A power stamped
	# here would have been a snapshot at cast time, which reads exactly
	# like the ability working while quietly being worse than the card.
	if target != null and not target.dead and target != attacker:
		var cg_turns := COVERING_GUARD_TURNS
		_apply_status(target, "covering_guard", cg_turns, 0, 0, attacker)
		_sfx("parry", -8.0, 0.7)
		target.float_text("COVERED", Color(0.70, 0.78, 0.95))
		_message("%s stands over %s" % [attacker.unit_name,
			target.unit_name])
		_log("%s: Covering Guard — his Block (%d%% right now) answers attacks on %s for %s" % [
			attacker.unit_name,
			int(round(_live_block_chance(attacker) * 100.0)),
			target.unit_name, _laid_words(target, cg_turns)], "#8c9cc8")


func _special_eye_of_storm(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: being outnumbered becomes the point. A party-wide defensive
	# cooldown that costs him everything, and it is self-balancing — a
	# bigger field is more mitigation as well as more incoming.
	#
	# THE MITIGATION READS THE NUMBER ACTUALLY TAUNTED, not the number
	# alive: an enemy that shrugged the taunt (nothing does today, but
	# `_apply_status` can refuse) must not pay him for cover it never
	# gave. It is bounded by MAX_FIELD rather than by a cap of its own —
	# six bodies is the most the board can hold.
	var es_idx := heroes.find(attacker)
	var es_turns := EYE_STORM_TURNS
	var es_n := 0
	if es_idx >= 0:
		for es_e in enemies:
			if not _pickable(es_e):
				continue
			_apply_status(es_e, "mocked", es_turns, es_idx, 0, attacker)
			if es_e.has_status("mocked") \
					and es_e.status_power("mocked") == es_idx:
				es_n += 1
		_note_debuff_applied(attacker, "mocked")
	if es_n > 0:
		# ONE PLACE DECIDES THE CUT. It was written three times here — the
		# apply, the chip and the chip's power — and the chip's power silently
		# WON, so a wrong figure in the apply could not be observed at all.
		# Found by this batch's own negative control; a local is the fix.
		var es_cut := es_n * EYE_STORM_CUT_PCT
		# BATCH CP §0 — THE CLAMP, three of three. See Battle Shout for
		# the rule. This one is the sharpest of the three because the
		# cut is read off the BOARD: casting into a field of two after
		# casting into a field of five is an ordinary tactical
		# sequence, not a misplay, and it used to cost him 3/5 of his
		# standing mitigation. The taunts above land either way.
		var es_had := attacker.status_power("eye_storm")
		_apply_status(attacker, "eye_storm", es_turns + 1, es_cut)
		if es_cut >= es_had:
			attacker.update_status("eye_storm", "-%d%%" % es_cut,
				"Eye of the Storm: %d enemies taunted,\nso he takes %d%% less damage while\nthe storm holds." % [
					es_n, es_cut], es_cut)
	_sfx("break", -7.0, 0.7)
	attacker.float_text("EYE OF THE STORM", Color(0.85, 0.80, 0.95), true)
	_message("%s takes the whole field!" % attacker.unit_name)
	_log("%s: Eye of the Storm — %d %s taunted for %s, and he takes %d%% less damage" % [
		attacker.unit_name, es_n, "enemy" if es_n == 1 else "enemies",
		_laid_words(attacker, es_turns), es_n * EYE_STORM_CUT_PCT], "#c8a0e0")


func _special_shield_slam(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: his bulk as a weapon. BP left him with two DEFENSIVE cards
	# and no offense at all; this is offense made out of the stat his
	# whole Plate lane already stacks.
	#
	# **IT READS `max_hp` LIVE, AT THE MOMENT OF THE CAST.** Heavy Plating
	# grows that maximum every time he blocks (Tenacity, +15 a block), so
	# a snapshot taken anywhere earlier would make the Plate lane
	# silently stop feeding the card — the class of bug that fails no
	# test and reads as the ability merely being weak.
	#
	# The base is the arm's own because it is not a percentage of Attack:
	# no Attack term ever touches it. Since LI the blow is paid the
	# shared door's terms (`_special_raw`), which multiply what lands and
	# add no Attack. Armor applies, and the Break rides `ab.pressure`
	# through the shared Break terms and the ordinary ledger.
	if target != null and not target.dead:
		var ss_pct := SHIELD_SLAM_PERFECT_PCT if is_perfect \
			else SHIELD_SLAM_PCT
		var ss_raw := attacker.max_hp * ss_pct * mult \
			* randf_range(0.9, 1.1)
		ss_raw = _special_raw(attacker, ab, target, ss_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
		var ss_final := maxi(int(round(ss_raw
			* (1.0 - _blow_armor(attacker, ab, target)))), 1)
		ss_final = _rootbound_precut(target, ss_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var ss_pr := _special_bd(attacker, ab, target, ab.pressure)
		var ss_res: Dictionary = target.take_hit(ss_final, ss_pr)
		_stat("dmg_hero_" + attacker.unit_name, ss_final)
		_stat_bd(attacker, ss_pr)
		target.float_text("%d" % ss_final, Color(0.75, 0.82, 0.95))
		_sfx("break", -5.0, 0.8)
		_message("%s puts the shield through them!" % attacker.unit_name)
		_log("%s: Shield Slam — %d damage (%d%% of his %d maximum health) and %d BD%s" % [
			attacker.unit_name, ss_final, int(round(ss_pct * 100.0)),
			attacker.max_hp, ss_pr,
			" [PERFECT]" if is_perfect else ""], "#8c9cc8")
		await _special_landed(attacker, ab, target, ss_res, ss_pr)
		if ss_res.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % target.unit_name)
			_log("† %s dies" % target.unit_name, "#e05050")
			_on_enemy_death(target)


func _special_vendetta(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: a permanent duel. Eye of the Storm taunts EVERYTHING for two
	# turns; this locks ONE thing forever, which is the opposite trade.
	#
	# **IT REUSES THE TAUNT SYSTEM AND WRITES NO PARALLEL ONE.** The lock
	# is an ordinary `mocked` status at -1 turns — exactly the shape The
	# Whole Room (Threat row 8) already installs — so `_choose_enemy_action`
	# narrows the enemy's target list with the code it has always used,
	# and Grudge the TALENT (+25% against a target his taunt binds) pays
	# on it for free.
	#
	# **THE LOCK RELEASES IF THE WARDEN FALLS, AND IT DOES SO FOR FREE
	# RATHER THAN BY A CLAUSE HERE**: that narrowing re-resolves the
	# taunter live and ignores a dead one, so a fallen Warden stops
	# holding anything the instant he drops. A release written into this
	# branch would be a second answer to the same question.
	if target != null and not target.dead and not target.is_hero:
		var vd_idx := heroes.find(attacker)
		if vd_idx >= 0:
			var vd_cut := VENDETTA_PERFECT_CUT
			var vd_pct := int(round(vd_cut * 100.0))
			# BATCH HV §2 — THE LOCK IS THE CARD'S OWN BOOKKEEPING, SO DOWNWIND LEAVES IT
			# ALONE (ruled): it binds ONE enemy to him for the fight, and a copy was a second.
			_carry_withheld = true
			_apply_status(target, "mocked", -1, vd_idx, 0, attacker)
			_carry_withheld = false
			_note_debuff_applied(attacker, "mocked")
			_apply_status(target, "vendetta", -1, vd_pct, 0, attacker)
			target.update_status("vendetta", "-%d%%" % vd_pct,
				"Vendetta: sworn to %s. It can attack\nnobody else for the rest of the battle,\nand he takes %d%% less damage from it." % [
					attacker.unit_name, vd_pct], vd_pct)
			_sfx("break", -7.0, 0.6)
			target.float_text("VENDETTA", Color(0.90, 0.45, 0.35))
			_message("%s makes it personal" % attacker.unit_name)
			_log("%s: Vendetta — %s can attack nobody but him for the rest of the battle, and he takes %d%% less from it" % [
				attacker.unit_name, target.unit_name, vd_pct], "#e08850")


func _special_aegis_wall(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: his signature stat feeds the party. BLOCK NEGATES AN ATTACK
	# ENTIRELY AND PAYS HIM NOTHING BEYOND THAT — this is the first thing
	# in the game that makes a block worth something to anyone else.
	#
	# The status carries only the duration; the SHARE and the maximum it
	# reads are both resolved at the BLOCK, so Heavy Plating's climb and
	# every point of maximum health Tenacity adds while the wall stands
	# feed a wall raised turns earlier. Covering Guard's rule, applied to
	# the other half of the same roll.
	var aw_turns := AEGIS_WALL_TURNS
	_apply_status(attacker, "aegis_wall", aw_turns)
	attacker.update_status("aegis_wall", "AW",
		"Aegis Wall: every attack he BLOCKS heals\nevery hero for %d%% of his maximum\nhealth (%d right now). A blow that gets\nTHROUGH pays nothing — only a block." % [
			int(round(AEGIS_WALL_PCT * 100.0)),
			maxi(int(round(attacker.max_hp * AEGIS_WALL_PCT)), 1)])
	_sfx("parry", -7.0, 0.6)
	attacker.float_text("AEGIS WALL", Color(0.70, 0.85, 0.95), true)
	_message("%s raises the wall for the heroes" % attacker.unit_name)
	_log("%s: Aegis Wall — for %s every attack he BLOCKS heals every hero %d%% of his maximum health (%d right now)" % [
		attacker.unit_name, _laid_words(attacker, aw_turns),
		int(round(AEGIS_WALL_PCT * 100.0)),
		maxi(int(round(attacker.max_hp * AEGIS_WALL_PCT)), 1)], "#8c9cc8")


# ====== BATCH CI: TRANCHE 3, THE WARRIOR NINE — EIGHT RESOLVE HERE ======
# BOIL OVER is the ninth and needs no case at all: it is an ordinary
# strike with two riders, so it keys on `display_name` at the raw-damage
# block and again after the strike loop, and keeps the whole attack
# pipeline (crit, armor, resist, Break, parry) that a `special` would
# have cost it. CB's Cold Iron and Unmaking made the same call.
func _special_unslaked(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the ratchet rate. **THE FIRST CARD IN THE GAME THAT READS
	# `frenzy_floor` AT ALL** — the half of Blood Frenzy nothing has ever
	# had a lever on. The window does not raise the floor itself; it
	# changes what the floor CAPTURES while it holds, which is why the
	# play pattern is the point: cast it, THEN dive.
	#
	# THE EFFECT LIVES IN `frenzy_bonus()` (unit.gd), the ONE place the
	# floor is decided, so every site that reads the bonus answers it —
	# the strike multiplier, the nameplate readout and the spec chip
	# alike. A branch written at any one of those would have been true
	# there and quietly false everywhere else.
	var un_turns := UNSLAKED_TURNS
	_apply_status(attacker, "unslaked", un_turns)
	attacker.update_status("unslaked", "Uk",
		"Unslaked: for %d more turn(s) Blood\nFrenzy's floor keeps the FULL bonus he\nreaches instead of half. It stands at\n+%d%% right now — dive and it keeps all\nof what you reach." % [
			un_turns, int(round(attacker.frenzy_floor * 100.0))])
	_sfx("crit", -6.0, 0.7)
	attacker.float_text("UNSLAKED", Color(0.90, 0.30, 0.35), true)
	_message("%s will not be slaked" % attacker.unit_name)
	_log("%s: Unslaked — for %s Blood Frenzy's floor captures the FULL bonus he reaches rather than half (it stands at +%d%%)" % [
		attacker.unit_name, _laid_words(attacker, un_turns),
		int(round(attacker.frenzy_floor * 100.0))], "#e05050")


func _special_spite(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: surviving the band he is paid for standing in. **MITIGATION,
	# NEVER HEALING, AND THAT IS THE WHOLE CARD (§1)** — a heal here would
	# take back the missing health Blood Frenzy is paying him for, so the
	# card would cancel itself. This keeps him exactly where he is.
	#
	# THE CAP RIDES THE STATUS POWER rather than a constant at the read
	# site, because the perfect moves it (30 -> 40) and a figure stamped
	# here could not be seen from there.
	var sp_turns := SPITE_TURNS
	var sp_cap := SPITE_PERFECT_CAP
	_apply_status(attacker, "spite", sp_turns, sp_cap)
	var sp_now := mini(int((1.0 - attacker.hp / float(attacker.max_hp))
		* 100.0 / SPITE_STEP_PCT) * SPITE_PER_5_MISSING, sp_cap)
	attacker.update_status("spite", "-%d%%" % sp_now,
		"Spite: %d%% less damage taken right now —\n%d%% for every %d%% of maximum health\nmissing, to a ceiling of %d%%. It is\nmitigation and never healing, so it\nkeeps him inside the frenzy band." % [
			sp_now, SPITE_PER_5_MISSING, int(SPITE_STEP_PCT), sp_cap], sp_cap)
	_sfx("parry", -7.0, 0.6)
	attacker.float_text("SPITE", Color(0.85, 0.40, 0.40), true)
	_message("%s keeps his feet out of spite" % attacker.unit_name)
	_log("%s: Spite — for %s he takes %d%% less damage per 5%% of maximum health missing, up to %d%% (it is %d%% right now)" % [
		attacker.unit_name, _laid_words(attacker, sp_turns), SPITE_PER_5_MISSING, sp_cap, sp_now], "#e05050")


func _special_anvil(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the sawtooth becomes a staircase. Heavy Plating's climb exists
	# as bad-luck protection and a BLOCK throws the whole of it away, so
	# the passive taxes him for the very thing the climb is meant to buy.
	#
	# **FLAGGED, NOT TUNED (§2)**: with the bonus free to reach its +40%
	# ceiling and STAY there, this is potentially the strongest card in
	# the batch. It ships as written and play prices it — BW's Berserk and
	# CH's Fault Line got the same treatment for the same reason.
	var an_turns := ANVIL_TURNS
	_apply_status(attacker, "anvil", an_turns)
	attacker.update_status("anvil", "Av",
		"Anvil: for %d more turn(s) BLOCKING does\nnot reset the Heavy Plating bonus (it\nstands at +%d%%). RECOMPENSE is paid\nnothing while this holds — there is no\nreset left to pay it." % [
			an_turns, int(round(attacker.plating_bonus * 100.0))])
	_sfx("parry", -6.0, 0.7)
	attacker.float_text("ANVIL", Color(0.75, 0.80, 0.90), true)
	_message("%s sets his feet" % attacker.unit_name)
	_log("%s: Anvil — for %s Blocking no longer resets the Heavy Plating climb (it stands at +%d%%)" % [
		attacker.unit_name, _laid_words(attacker, an_turns),
		int(round(attacker.plating_bonus * 100.0))], "#8c9cc8")


func _special_recompense(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: getting PAID for the cruelty instead of preventing it. The
	# deeper the climb was, the larger the payout — so the same term that
	# makes the sawtooth hurt is the term that makes this card good.
	#
	# **IT AND ANVIL ACTIVELY FIGHT EACH OTHER AND THAT IS INTENDED**, and
	# the description says so outright rather than leaving a Warden to
	# find out by holding both. See the block roll, where the ordering
	# makes it true without a special case.
	var rp_turns := RECOMPENSE_TURNS
	_apply_status(attacker, "recompense", rp_turns)
	attacker.update_status("recompense", "Rc",
		"Recompense: for %d more turn(s) every Heavy\nPlating reset returns %s equal to the\npercentage points it took. ANVIL prevents\nthose resets, so the two do not stack." % [
			rp_turns, attacker.resource_name])
	_sfx("crit", -8.0, 0.6)
	attacker.float_text("RECOMPENSE", Color(0.85, 0.80, 0.65), true)
	_message("%s will be paid for it" % attacker.unit_name)
	_log("%s: Recompense — for %s a Heavy Plating reset pays him %s equal to the percentage points lost" % [
		attacker.unit_name, _laid_words(attacker, rp_turns), attacker.resource_name], "#e0c060")


func _special_turn_the_blade(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the block pointed outward. A Block negates an attack entirely
	# and pays him nothing beyond that; Aegis Wall made it worth something
	# to the party, and this makes it cost something to the enemy.
	#
	# THE SHARE AND THE BLOW IT READS ARE BOTH RESOLVED AT THE BLOCK, not
	# here — Aegis Wall's and Covering Guard's rule — so a wall raised in
	# round one prices a round-four swing correctly.
	var tt_turns := TURN_THE_BLADE_TURNS
	_apply_status(attacker, "turn_the_blade", tt_turns)
	attacker.update_status("turn_the_blade", "TB",
		"Turn the Blade: for %d more turn(s) every\nattack he BLOCKS deals Break damage to\nthe attacker equal to %d%% of the damage\nthe block refused. A blow that gets\nTHROUGH pays nothing." % [
			tt_turns, int(round(TURN_THE_BLADE_SHARE * 100.0))])
	_sfx("break", -8.0, 0.7)
	attacker.float_text("TURN THE BLADE", Color(0.80, 0.55, 0.95), true)
	_message("%s turns the blade back" % attacker.unit_name)
	_log("%s: Turn the Blade — for %s every attack he BLOCKS deals Break damage back, worth %d%% of what the block refused" % [
		attacker.unit_name, _laid_words(attacker, tt_turns),
		int(round(TURN_THE_BLADE_SHARE * 100.0))], "#c890f0")


func _special_discipline(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: paying him for REFUSING to switch. His whole spec is built on
	# the pivot and nothing has ever rewarded standing still.
	#
	# **THE STREAK STARTS AT NOTHING ON THE CAST**, and climbs at the start
	# of each of his turns, so the card pays for turns he actually holds
	# the guard rather than for the turn he spent casting it. A re-cast
	# inside a standing window therefore RESTARTS the accumulation, which
	# is the honest reading of a fresh vow and is worth knowing before
	# pressing it twice.
	var di_turns := DISCIPLINE_TURNS
	var di_step := DISCIPLINE_PERFECT_STEP
	attacker.discipline_turns = 0
	_apply_status(attacker, "discipline", di_turns, di_step)
	_stamp_discipline_chip(attacker)
	_sfx("parry", -7.0, 0.7)
	attacker.float_text("DISCIPLINE", Color(0.50, 0.85, 1.0), true)
	_message("%s will not be moved" % attacker.unit_name)
	_log("%s: Discipline — for %s each consecutive turn held in the same guard strengthens that stance by %d%%, to a ceiling of %d%%. A Guard Change resets it" % [
		attacker.unit_name, _laid_words(attacker, di_turns), di_step, DISCIPLINE_CAP], "#7cc8f0")


func _special_answering_steel(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the parry stat finally buying something. He is the only
	# parry-STAT character in the game and every point of it has only ever
	# made hits smaller.
	#
	# **IT PAYS TEMPO AND NEVER DAMAGE (§3): RIPOSTE ALREADY GRANTS THE
	# COUNTER-ATTACK ON PARRY AND THIS MUST NOT DUPLICATE IT.** The payout
	# lives in the parry branch beside Battle Poise's; nothing in it
	# touches damage, so a hero holding both gets the counter AND the
	# tempo off one turned blade.
	var an2_turns := ANSWERING_TURNS
	var an2_pct := ANSWERING_PERFECT_PARRY
	_apply_status(attacker, "answering_steel", an2_turns, an2_pct)
	attacker.update_status("answering_steel", "+%d%%" % an2_pct,
		"Answering Steel: +%d%% parry for %d more\nturn(s), and every attack he PARRIES\ngrants %d %s and takes a turn off all\nhis other cooldowns. It pays tempo,\nnot damage." % [
			an2_pct, an2_turns, ANSWERING_RAGE, attacker.resource_name],
		an2_pct)
	_sfx("parry", -6.0, 0.8)
	attacker.float_text("ANSWERING STEEL", Color(0.55, 0.90, 1.0), true)
	_message("%s lets the blade answer" % attacker.unit_name)
	_log("%s: Answering Steel — for %s parry chance +%d%%, and every parry grants %d %s and takes a turn off every other cooldown" % [
		attacker.unit_name, _laid_words(attacker, an2_turns), an2_pct, ANSWERING_RAGE,
		attacker.resource_name], "#7cc8f0")


func _special_formless(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: being neither, and both. The stance is the spec's one binary
	# and every card in his pool sits on one side of it; this refuses the
	# question for three turns.
	#
	# TWO IMPLEMENTATION CALLS, BOTH DELIBERATE (§3) AND BOTH DECIDED
	# ELSEWHERE, WHICH IS THE POINT: he counts as BOTH stances for
	# stance-gated abilities and CANNOT Guard Change, and both are settled
	# at `_ability_usable` — the door BW's gated cards are refused at — so
	# the greyed button, the bot's pool and the cast agree by construction.
	# The stat halves ride SEASONED FIGHTER'S OWN TWO READ SITES rather
	# than a third, so the card cannot drift from the passive it quotes.
	#
	# `formless_pending` IS ARMED HERE AND PAID WHEN THE WINDOW LAPSES, in
	# the turn loop beside Vigor's and Vengeance's just-expired checks. A
	# recoil applied here with a longer duration would have been a second
	# clock that could drift out of step with the first.
	var fm_turns := FORMLESS_TURNS
	attacker.formless_pending = 1
	_apply_status(attacker, "formless", fm_turns)
	attacker.update_status("formless", "Fm",
		"Formless: for %d more turn(s) he deals\n+%d%% damage AND takes %d%% less, counts\nas BOTH stances for anything that\nrequires one, and cannot Guard Change.\nWhen it ends he pays both downsides for\n%d turns." % [
			fm_turns, int(round((FORMLESS_DEALT - 1.0) * 100.0)),
			int(round((1.0 - FORMLESS_TAKEN) * 100.0)),
			FORMLESS_RECOIL_TURNS])
	_sfx("crit", -8.0, 0.8)
	attacker.float_text("FORMLESS", Color(0.65, 0.95, 1.0), true)
	_message("%s holds no guard at all" % attacker.unit_name)
	_log("%s: Formless — for %s he deals +%d%% AND takes %d%% less, counts as BOTH stances, and cannot Guard Change" % [
		attacker.unit_name, _laid_words(attacker, fm_turns),
		int(round((FORMLESS_DEALT - 1.0) * 100.0)),
		int(round((1.0 - FORMLESS_TAKEN) * 100.0))], "#7cc8f0")


# ============ BATCH DR §4: THE TWO NEW SWORDMASTER CARDS ============
func _special_wheeling_cut(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the blade goes round, and the guard decides what he comes up
	# holding. **THE SWEEP ITSELF IS NOT HERE** — the card carries `aoe`
	# with real `damage` and `pressure` and is `Ability.STRIKES_FIRST`'s,
	# so `_resolve` runs the strike pipeline before this handler and it has
	# already hit every enemy by the time this runs, with the crit, the
	# armour read, the variance roll, Overwhelm, Off Balance and
	# Whetstone all applied. This handler only GRANTS and FLIPS, which
	# is why it is nine lines and not ninety.
	#
	# **THE ARRIVING-STANCE PRINCIPLE, AND IT IS THE THING THAT WOULD
	# MOST EASILY BE GOT BACKWARDS** (BP's rule, from the card that
	# established it): cast from AGGRESSIVE he lands in DEFENSIVE, so
	# the branch hands him DEFENCE; cast from DEFENSIVE he lands in
	# AGGRESSIVE, so it hands him OFFENCE. He is never stranded.
	#
	# `_eff_stance` and not `stance`, on Precision Strike's and Feint's
	# precedent: a FEIGNED GUARD changes which branch fires. THE STANCE
	# IS READ FIRST AND SWITCHED LAST, so the branch and the arrival can
	# never disagree.
	var wc_aggressive := _eff_stance(attacker) == "aggressive"
	# THE PERFECT IS BOTH GIFTS AT ONCE — the one bonus that could only
	# belong to this card, because the branch is the card. It does NOT
	# lengthen either window: a perfect buys the other half, not more of
	# the same half, which is Discipline's rule (a perfect arrives
	# sooner, it does not raise the ceiling) applied sideways.
	if wc_aggressive or is_perfect:
		_apply_status(attacker, "wheeling_guard", WHEELING_GRANT_TURNS,
			WHEELING_GUARD_PCT)
	if not wc_aggressive or is_perfect:
		_apply_status(attacker, "wheeling_edge", WHEELING_GRANT_TURNS,
			WHEELING_EDGE_PCT)
	_sfx("parry", -6.0, 0.85)
	attacker.float_text("WHEELING CUT", Color(0.65, 0.88, 1.0))
	_message("%s brings the blade all the way round" % attacker.unit_name)
	_log("%s: Wheeling Cut from the %s guard — %s for %s" % [
		attacker.unit_name,
		"Aggressive" if wc_aggressive else "Defensive",
		("he comes up covered, taking %d%% less damage" % WHEELING_GUARD_PCT) \
		if wc_aggressive \
		else ("he comes up on the front foot, dealing +%d%% damage" % WHEELING_EDGE_PCT),
		_laid_words(attacker, WHEELING_GRANT_TURNS)], "#7cc8f0")
	if is_perfect:
		_log("   → PERFECT: the wheel came round clean — he takes BOTH guards' gifts",
			"#70d878")
	# IT IS A READER, SO IT FLIPS. `_swordmaster_switch` is the ONE
	# pivot (Guard Change, Precision Strike, Feint — and now this), so
	# Pivot pays, the chip restamps and DISCIPLINE'S ACCUMULATION dies
	# here exactly as it does for the other three. A fourth copy of the
	# flip is how the four would start to disagree.
	_swordmaster_switch(attacker)
	_log("   → Wheeling Cut: the guard changes — he comes up %s" % (
		"Aggressive" if attacker.stance == "aggressive" else "Defensive"),
		"#7cc8f0")


func _special_counter_time(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: taking the turn instead of the blow. His pool could not take
	# an enemy's turn away at all — POMMEL STRIKE is his only Stun and it
	# is PROTECTED CORE, so his whole control for a run was one core
	# ability's one-turn rider.
	#
	# **IT IS GATED, NOT A READER** (BW's rule): refused outright in the
	# wrong guard at `_ability_usable`, and casting it moves nothing. It
	# does NOT call `_swordmaster_switch` and must not be built to — a
	# reader that flips plus a window that does not is the whole
	# distinction between the two card types.
	#
	# **THE BOSS RULE IS INHERITED, NOT RE-WRITTEN.** `stunned` is one of
	# the five ids `_apply_status`'s carve-out refuses on an unbroken
	# boss, and NOTHING HERE PASSES `force` — CR §1's standing rule, and
	# Pommel Strike's perfect is the one exception left in the game. The
	# refusal logs itself inside `_apply_status`, which is why there is
	# no boss branch here: a second test would be a second rule.
	if target != null and not target.dead:
		_apply_status(target, "stunned", COUNTER_TIME_TURNS, 0, 0, attacker)
		_note_debuff_applied(attacker, "stunned")
		_sfx("parry", -5.0, 0.7)
		_message("%s answers before the blow lands!" % attacker.unit_name)
		# HW §3 — the words say one turn: the turn loop strips a stun whole at the
		# first turn it costs, so the stun's length is not what the enemy loses.
		_log(("%s: Counter Time — %s loses its next turn" if target.has_status("stunned")
			else "%s: Counter Time — %s resists the stun") % [
			attacker.unit_name, target.unit_name], "#7cc8f0")


func _special_battle_trance(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: recovery that scales with the beating. THE ACCUMULATOR IS
	# ZEROED AT THE CAST as well as at every tick, so the first tick pays
	# for the damage taken since the trance began rather than for a wound
	# he was already carrying — "since his last turn", read strictly.
	var bt_turns := BATTLE_TRANCE_TURNS
	attacker.trance_taken = 0
	_apply_status(attacker, "battle_trance", bt_turns)
	_sfx("heal", -9.0, 0.7)
	attacker.float_text("BATTLE TRANCE", Color(0.90, 0.55, 0.40))
	_message("%s goes somewhere the pain cannot follow" % attacker.unit_name)
	_log("%s: Battle Trance — %s of 3%% of maximum health plus HALF the damage taken since his last turn" % [
		attacker.unit_name, _laid_words(attacker, bt_turns)], "#70d878")


func _special_rally_ally(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: giving away tempo — the ONLY ability in the game that hands
	# an ally a turn, and the only tempo tool a class with none can have.
	#
	# IT REUSES THE EXISTING INITIATIVE MACHINERY. Shockwave and
	# `Ability.delay_push` both write `next_time` to move a unit along
	# the timeline; this is that same hook aimed the other way, and
	# `_rally_forward` is the ONE place the arithmetic lives. There is no
	# second turn-order manipulator.
	if target != null and not target.dead and target != attacker:
		_rally_forward(attacker, target)
		if target.resource_name != "":
			var rl_gain := maxi(int(target.max_resource * RALLY_RESOURCE_PCT), 1)
			target.resource = mini(target.resource + rl_gain,
				target.max_resource)
			target.float_text("+%d %s" % [rl_gain, target.resource_name],
				Color(0.95, 0.80, 0.35))
			target.refresh_bars()
			_log("   → %s: %s regains %d %s" % [
				ab.display_name, target.unit_name, rl_gain, target.resource_name],
				"#e8c860")


func _special_warcry(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: the party buff the class lacks — nothing a Warrior does
	# currently improves anyone else's numbers.
	#
	# IT RIDES BATTLE SHOUT'S OWN READ SITE (the raw-damage block reads
	# `status_power`), so there is ONE implementation of "this unit deals
	# N% more damage" and the two cannot drift.
	#
	# CORRECTED TOWARD THE CODE AND REPORTED: §3 says "20% Attack".
	# `attack` is a raw stat read at dozens of sites — DoT snapshots,
	# companion strikes, poison ticks — and a temporary mutation of it
	# needs a revert path, which is the shape that produced this
	# project's ~127,000 max-HP runaway (Batch W). +20% damage dealt is
	# the same number where it is felt and it cannot leak past a battle.
	var wc_turns := WARCRY_TURNS
	var wc_n := 0
	for wc_h in heroes:
		if wc_h.dead:
			continue
		wc_n += 1
		_apply_status(wc_h, "warcry", wc_turns, WARCRY_PCT)
		wc_h.update_status("warcry", "+%d%%" % WARCRY_PCT,
			String(STATUS_INFO["warcry"][3]), WARCRY_PCT)
	_sfx("crit", -7.0, 0.8)
	attacker.float_text("WARCRY", Color(0.95, 0.60, 0.35), true)
	_message("%s puts the line on the front foot!" % attacker.unit_name)
	_log("%s: Warcry — %d %s deal %d%% more damage for %s" % [
		attacker.unit_name, wc_n, "hero" if wc_n == 1 else "heroes",
		WARCRY_PCT, _laid_words(attacker, wc_turns)], "#e8c860")


# BATCH CK §2 — WAS `iron_will`, WHICH WAS ALSO THE WARDEN TALENT'S
# STATUS ID. This match key and the self-target list above are the only
# two places the ability's `special` is read.
func _special_ironclad(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# AXIS: refusing to be stopped. Every Warrior spine dies to losing a
	# turn — a stunned Berserker is not bleeding anyone, a Broken Warden
	# is not blocking.
	#
	# THE BREAK HALF IS A CAP, NOT AN IMMUNITY, and the clamp lives in
	# `unit.take_hit` BELOW the meter write and ABOVE the threshold, so
	# it leaves him at 99. Read that block before touching this one.
	var ic_turns := IRONCLAD_TURNS
	_apply_status(attacker, "ironclad", ic_turns)
	_sfx("parry", -7.0, 0.7)
	attacker.float_text("IRONCLAD", Color(0.80, 0.80, 0.88))
	_message("%s sets his teeth" % attacker.unit_name)
	_log("%s: Ironclad — %s of no Stun, Freeze, Daze or Break, and %d%% less damage" % [
		attacker.unit_name, _laid_words(attacker, ic_turns), IRONCLAD_CUT_PCT], "#70d878")


func _special_blood_price(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Blood for fury: pays 7.5% of CURRENT health (the card runs no skill
	# check, so no grade moves it), clamped so the price can never kill him. Cost scales with what
	# he has — cheap opener, real gamble when low. This is how the
	# Berserker CHOOSES when Blood Frenzy wakes instead of waiting
	# for the enemy to decide it.
	var bp_cost := maxi(int(round(attacker.hp * 0.075)), 1)
	# BATCH FK — THE RUNE OF BLOOD DEBT SENDS THE BILL THE OTHER WAY.
	# The card's whole safety argument is that the price is a share of
	# his CURRENT health and cannot reach zero; the rune keeps the shape
	# and changes the payer, so the cost is a share of the PAYER's
	# current health, clamped the same way and by the same line.
	#
	# **AND THEIR MISSING HEALTH BECOMES HIS FRENZY STEPS, WHICH IS THE
	# HALF THAT NEEDS SAYING.** The health term of Blood Frenzy reads HIS
	# bar and the rune does not touch it — a Berserker who never bleeds
	# never enters his own band. So the payment is made into CZ's SECOND
	# term (`note_resource_spent`, in Rage-equivalent units) rather than
	# into a third term of its own: one band, two feeders, and the
	# `FRENZY_MAX_STEPS` clamp still holds the ceiling at +40%.
	#
	# `frenzy_bonus()` is still called for its ratchet, exactly as the
	# unruned cast calls it — the floor is banked at the moment of
	# payment either way (Batch A's rule).
	#
	# BATCH IK §1 — THE BILL GOES TO THE ENEMY WITH THE MOST HEALTH, BECAUSE THE CARD HAS NO
	# ENEMY TO NAME. Blood Price is a self-cast — `_player_turn`'s no-target list hands it the
	# Berserker, and so does the bot — so FK's read of `target` met the caster on every cast and
	# the rune never fired (IJ's census, N023). **The card's shape does not change**: no picker,
	# no enemy target. The game chooses, deterministically (`_blood_debt_payer`: no die), and
	# the payer's share is the same 7.5% of ITS current health FK wrote, so no magnitude moved.
	# **IT IS HIS DAMAGE, UNDER HIS FRAME** — `_resolve`'s entry set it on him, so it is his on
	# the recap, the Reaver counts a kill it lands, and the damage door's readers see him as the
	# dealer — **AND IT IS NOT A STRIKE**: `take_hit` takes the share as it stands, so no school
	# bonus, no Blood Price +25% and no armor touch it. The figure the float, the credit and the
	# line read is what the vow lets land (`_landed`, IC's rule), asked before the door.
	var bp_payer: BattleUnit = _blood_debt_payer() if attacker.rune_blood_debt > 0 else null
	var bp_debt: bool = bp_payer != null
	if bp_debt:
		var bd_cost := maxi(int(round(bp_payer.hp * 0.075)), 1)
		var bd_land := _landed(bp_payer, bd_cost)
		var bd_res: Dictionary = bp_payer.take_hit(bd_cost, 0)
		if bd_land > 0:
			bp_payer.float_text("-%d Blood Debt" % bd_land, Color(0.9, 0.15, 0.2))
			_stat("dmg_hero_" + _contrib_name(attacker), bd_land)
		# Rage-equivalent: their MISSING health as a share of their
		# maximum, priced at the same 5 Rage a step the passive uses, so
		# a target at half health is worth ten steps' worth of spend.
		var bd_missing: float = 1.0 - bp_payer.hp / float(maxi(bp_payer.max_hp, 1))
		var bd_steps := int(bd_missing * 100.0 / 5.0)
		attacker.note_resource_spent(bd_steps * BattleUnit.FRENZY_RAGE_PER_STEP)
		if bd_land > 0:
			_log("   → Rune: Blood Debt — %s pays %d, and %d%% missing is %d Frenzy step%s" % [
				bp_payer.unit_name, bd_land, int(round(bd_missing * 100.0)),
				bd_steps, "" if bd_steps == 1 else "s"], "#e05050")
		else:
			_log("   → Rune: Blood Debt — %s's bill is silenced by %s, and %d%% missing is %d Frenzy step%s" % [
				bp_payer.unit_name, _vow_name(), int(round(bd_missing * 100.0)),
				bd_steps, "" if bd_steps == 1 else "s"], "#e05050")
		# HIS KILL: `_die()` read his frame for the Reaver as the share landed, and the kill
		# hooks every hero's kill pays fire here, as they did for FK's branch.
		if bd_res["died"]:
			_stat("kills")
			_sfx("death", -4.0)
			_message("%s falls!" % bp_payer.unit_name)
			_log("† %s dies" % bp_payer.unit_name, "#e05050")
			_on_enemy_death(bp_payer)
	else:
		var bp_before: int = attacker.hp
		attacker.hp = maxi(attacker.hp - bp_cost, 1)
		_book_self_cost(attacker, bp_before, ab.display_name)  # BATCH GF: the recap
		attacker.float_text("-%d" % bp_cost, Color(1.0, 0.4, 0.5))
	# The self-cut banks its Frenzy floor immediately, like any hit
	# taken (Batch A rule: dives count even if healed away).
	if attacker.has_engine("bloodrage"):
		attacker.frenzy_bonus()
	_sfx("crit", -8.0, 0.7)
	attacker.resource = mini(attacker.resource + 30, attacker.max_resource)
	attacker.float_text("+30 Rage", Color(1.0, 0.5, 0.4))
	_apply_status(attacker, "blood_price", 2)
	# BATCH IK §1 — THE CHIP SAYS WHOSE BLOOD PAID. Its words are the status's own with the
	# payer's name for *his own*: the +25% is his either way (only the cost moves), and a chip
	# reading *paid in his own blood* over a debt an enemy paid would be the census's defect.
	if bp_debt:
		var bp_info: Array = STATUS_INFO["blood_price"]
		attacker.update_status("blood_price", String(bp_info[1]),
			String(bp_info[3]).replace("his own blood", "%s's blood" % bp_payer.unit_name))
	attacker.refresh_bars()
	_message("%s pays the Blood Price!" % attacker.unit_name)
	var bp_paid := ("%s pays the debt" % bp_payer.unit_name) if bp_debt \
		else ("bleeds %d HP" % bp_cost)
	_log("%s: Blood Price — %s for 30 Rage and +25%% damage (%s)" % [
		attacker.unit_name, bp_paid, _laid_words(attacker, 2)], "#e05050")


func _special_battle_shout(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Batch AG: a real warcry — a flat base for the WHOLE party, with
	# the enemy party's bloodloss on top. Companions don't hear it.
	# THE ONE read site for `battle_shout_node` (Batch AJ): 0 = he
	# earned the shout from a pick and never took the node, 1 = the
	# node granted it, 2 = the node upgraded an earned copy.
	var shout_base: int = [8, 12, 18][clampi(attacker.battle_shout_node, 0, 2)]
	var shout_turns: int = [2, 3, 4][clampi(attacker.battle_shout_node, 0, 2)]
	var shout_bleed := 0
	for e in enemies:
		if not e.dead:
			shout_bleed += e.bleed_buildup
	var shout_pct := shout_base + int(shout_bleed / 20.0)
	_sfx("crit", -8.0, 0.7)
	# The chip shows the damage gained at the moment of the shout.
	var shout_desc := "Battle Shout: +%d%% damage for %d turns\n(+%d%% base, plus 1%% per 20 of the %d\nblood buildup on the warband at\nthe time of the shout)." % [
		shout_pct, shout_turns, shout_base, shout_bleed]
	var shout_n := 0
	# BATCH DM §1 — THE GROUP CLAUSE IS HERO, AND FOR DIVINE WRATH'S
	# REASON EXACTLY: `battle_shout`'s power is read at `_resolve`'s
	# `raw *= 1.0 + status_power("battle_shout") / 100.0`, inside the
	# hero strike loop. `_companion_hit` never enters it, so a beast
	# wearing the chip would strike for the same number it strikes for
	# now. The chip's own tooltip already says "to every hero and no
	# companion"; the collection below is what makes that true.
	for h in heroes:
		if h.dead:
			continue
		# BATCH CP §0 — THE CLAMP, one of three. `_apply_status` MAXES
		# power (via `add_status`); the `update_status` under it
		# ASSIGNS, so a weaker shout used to drag the standing one
		# DOWN — worse than the waste CO was written to refuse. Read
		# what stands FIRST and write the chip only when this shout is
		# at least as strong. `status_power` returns -1 when nothing
		# stands, so a fresh shout always writes.
		#
		# THE CAST STILL PROCEEDS AND STILL PAYS: the +5 Rage below is
		# outside this branch, which is exactly why CO's refusal could
		# not reach this card and why the clamp is here instead.
		var shout_had: int = h.status_power("battle_shout")
		_apply_status(h, "battle_shout", shout_turns, shout_pct)
		if shout_pct >= shout_had:
			h.update_status("battle_shout", "+%d%%" % shout_pct,
				shout_desc, shout_pct)
		shout_n += 1
	# BATCH DM §1 — AND THE SECOND CLAUSE IS THE CASTER'S ALONE, WHICH
	# THE CARD DID NOT SAY. It read "A roar every hero answers: +12%
	# damage ... and 5 Rage" — the Rage sat inside the group clause's
	# colon-list and is paid to exactly one unit, on the line below.
	# **A CLAUSE CAN DISAGREE WITH ITS CARD BY SCOPE WITHOUT EITHER OF
	# THE TWO WORDS BEING WRONG**: "hero" is right for the damage and
	# there is no word at all for a payload that reaches ONE body. The
	# card now says "Refunds 5 Rage." as its own sentence — which is
	# Hold the Line's existing wording for this identical payload, so
	# the sibling card is the precedent rather than a new phrasing.
	# `check_co` and `check_cy` have both recorded it as "hands the
	# caster +5 Rage" since CO; the card was the only surface that
	# disagreed. IT IS OUTSIDE THE CLAMP BRANCH ABOVE and must stay
	# there — CP's note says so, and it is why CO's refusal cannot
	# reach this card.
	attacker.resource = mini(attacker.resource + 5, attacker.max_resource)
	attacker.float_text("+5 Rage", Color(1.0, 0.5, 0.4))
	attacker.refresh_bars()
	_message("%s roars with bloodlust!" % attacker.unit_name)
	_log("%s: Battle Shout — +%d%% damage for %s to %d %s" % [
		attacker.unit_name, shout_pct, _laid_words(attacker, shout_turns), shout_n,
		"hero" if shout_n == 1 else "heroes"], "#70d878")


func _special_guard_change(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The swap itself (Rage and cooldown already handled generically).
	# BATCH BP: the swap AND Pivot moved into `_swordmaster_switch`,
	# because Precision Strike and Feint switch the stance too and three
	# copies of the pivot would drift. Everything BELOW this line is
	# Guard Change's OWN payload and stays here — the pressure it lands,
	# Sunder Guard, No Quarter and the parry perfect are on its card and
	# on no other.
	#
	# BATCH FK — THE RUNE OF THE OPEN LINE REFUSES THE SWITCH ITSELF and
	# buys the thing the switch is for: one turn holding BOTH stances'
	# upsides and neither downside, which is the `formless` status the
	# Formless card already carries. It reuses that status rather than
	# authoring a fifth branch in the two stance blocks — the four there
	# are `formless / formless_recoil / aggressive / defensive` and a
	# fifth would be a second copy of the first.
	#
	# **AND IT PAYS NO RECOIL, WHICH IS THE DIFFERENCE FROM THE CARD.**
	# `formless_pending` is what arms `formless_recoil` when the window
	# lapses (the turn-start block); the rune never sets it, so the
	# window simply ends. That is the exchange: two ticks instead of the
	# card's four, and a guard he no longer gets to change.
	#
	# **THE DISCIPLINE ACCUMULATION SURVIVES**, because
	# `_swordmaster_switch` is what throws it away and this does not call
	# it. A Swordmaster holding this rune keeps building Discipline
	# through his Guard Changes, which is the clearest statement of what
	# the rune traded — and `_stance_satisfies` reads `formless` as BOTH
	# (a single string cannot, which is why that helper exists), so
	# Sever's aggressive gate still opens while the window holds.
	if attacker.rune_open_line > 0:
		_apply_status(attacker, "formless", 2)
		attacker.float_text("OPEN LINE", Color(0.65, 0.95, 1.0))
		_log("%s: Rune: the Open Line — no guard changes; he holds BOTH guards for %s" % [
			attacker.unit_name, BattleUnit.turns_words(int(attacker.get_status("formless").get("turns", 0)))], "#7cc8f0")
	else:
		_swordmaster_switch(attacker)
	# The pivot presses the opening he already made: 15 BD to the
	# un-Broken enemy nearest to Breaking (auto-picked — the ability
	# takes no target, keeping autoplay await-free). SUNDER GUARD
	# re-points that node at THIS site (Batch AK): 40 BD, and to
	# EVERY living enemy rather than the single mark.
	var gc_wide := attacker.guard_change_bd > 0
	var gc_bd: int = attacker.guard_change_bd if gc_wide else 15
	var gc_marks: Array = []
	if gc_wide:
		gc_marks = enemies.filter(func(e): return _pickable(e))
		if not gc_marks.is_empty():
			_log("   → Talent: Sunder Guard — the pivot sunders every guard (%d BD)" % \
				gc_bd, "#b0a8e0")
	else:
		var gc_mark: BattleUnit = null
		for e in enemies:
			if _pickable(e) and not e.broken \
					and (gc_mark == null or e.pressure > gc_mark.pressure):
				gc_mark = e
		if gc_mark != null:
			gc_marks = [gc_mark]
	var gc_bd_txt := ""
	for gc_hit in gc_marks:
		var gc_pr := _special_bd(attacker, ab, gc_hit, gc_bd)
		var gc_res: Dictionary = gc_hit.take_hit(0, gc_pr)
		_stat_bd(attacker, gc_pr)
		gc_hit.float_text("+%d BD" % int(gc_res["bd"]), Color(0.8, 0.35, 1.0))
		gc_bd_txt += "%s %d BD to %s" % [";" if gc_bd_txt == "" else ",",
			int(gc_res["bd"]), gc_hit.unit_name]
		# The Break moment is the shared door's (`_blow_broke`), No Quarter's refuel
		# with it — the swap that lands the final Break refunds its own Overpower.
		await _special_landed(attacker, ab, gc_hit, gc_res, gc_pr)
	# The perfect's parry spike. SWORDSMANSHIP (and the Still Wrist
	# rune, which pays into the same field) raises the GRANT itself
	# rather than adding a second number at the roll, so the chip's
	# live counter is exactly what _roll_parry reads.
	var gc_parry := 10 + int(round((attacker.swordsmanship_parry
		+ attacker.rune_swordsmanship_parry) * 100.0))
	if is_perfect:
		if attacker.swordsmanship_parry + attacker.rune_swordsmanship_parry > 0.0:
			_log("   → Talent: Swordsmanship — the perfect pivot buys +%d%% parry for %s" % [
				gc_parry, _laid_words(attacker, 2)], "#b0a8e0")
		_apply_status(attacker, "parry_up", 2, gc_parry)
		attacker.update_status("parry_up", "+%d%%" % gc_parry,
			"+%d%% parry chance." % gc_parry, gc_parry)
	# Read AFTER `_swordmaster_switch` above, so the line names the guard
	# he ARRIVED in rather than the one he left.
	var gc_label := "Aggressive" if attacker.stance == "aggressive" \
		else "Defensive"
	_message("%s shifts his guard — %s!" % [attacker.unit_name, gc_label])
	_log("%s: Guard Change — %s stance%s%s" % [attacker.unit_name,
		gc_label, gc_bd_txt,
		(" [PERFECT: +%d%% parry, %s]" % [gc_parry, _laid_words(attacker, 2)]) if is_perfect \
		else ""], "#70d878")


func _special_shield_block(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# Batch AB — Shieldwall is a STANCE, not a charge grant: it raises
	# his Block chance instead of bypassing the roll. He guarantees
	# safety for the line (Interpose) and gambles for himself. The
	# bonus rides the Heavy Plating slice of the roll, so the blocks
	# it buys wake Tenacity and Rally — the trade the ability is for.
	# Shield Mastery (the re-specced wd_shieldwall node) now buys
	# DURATION, the perfect cast included — 2 turns per rank.
	#
	# BATCH GM §3 — THE CAST READS THE RECAST TABLE, SO THE TWO ARE ONE
	# ANSWER BY CONSTRUCTION. EZ built the Split Shield into
	# `_recast_writes` and never into this handler: the table proposed
	# half a wall for him and half for an ally, while the cast laid the
	# whole wall on him and nothing on anybody — and the gate that drove
	# the table called it the cast's answer. Every write below is the
	# table's own entry for the body it lands on, so a rune that moves
	# the table moves the cast in the same line.
	var wall: Dictionary = _recast_writes(attacker, ab, attacker)[0]
	var wall_turns := int(wall["turns"])
	var wall_pct := int(wall["power"])
	_sfx("parry", -6.0, 0.5)
	_apply_status(attacker, "shieldwall", wall_turns, wall_pct,
		0, attacker)
	# Live-total chip, in Heavy Plating's house style. It prints what
	# STANDS after `add_status` took the larger power, and never assigns
	# a smaller one over it (CP §0's clamp).
	var wall_now := maxi(attacker.status_power("shieldwall"), wall_pct)
	attacker.update_status("shieldwall", "+%d%% Block" % wall_now,
		"Shieldwall: +%d%% Block chance for %d more turn(s).\nThese count as Heavy Plating blocks." % [
			wall_now, wall_turns], wall_now)
	attacker.refresh_bars()
	_message("%s sets the wall!" % attacker.unit_name)
	_log("%s: Shieldwall — +%d%% Block chance for %s" % [
		attacker.unit_name, wall_pct, _laid_words(attacker, wall_turns)], "#8c9cc8")
	# GM §3 — THE OTHER HALF, on the hero he set it in front of. The
	# picker only offers another living hero (`_split_shield_allies`), and
	# with nobody to offer it the target is himself and nothing is split
	# off. The ally's write is the table's entry for that ally.
	var split_to: BattleUnit = null
	if attacker.rune_split_shield > 0 and target != null \
			and target != attacker and not target.dead \
			and not target.is_companion:
		split_to = target
		for sw in _recast_writes(attacker, ab, target):
			var sw_id := String(sw["id"])
			var sw_turns := int(sw["turns"])
			var sw_pct := int(sw["power"])
			_apply_status(target, sw_id, sw_turns, sw_pct, 0, attacker)
			var sw_now := maxi(target.status_power(sw_id), sw_pct)
			target.update_status(sw_id, "+%d%% Block" % sw_now,
				"Split Shield: +%d%% Block chance for %d more turn(s)\n(half of the Warden's Shieldwall)." % [
					sw_now, sw_turns], sw_now)
			_log("   → Split Shield — the other half covers %s (+%d%% Block for %s)" % [
				target.unit_name, sw_pct, _laid_words(target, sw_turns)], "#8c9cc8")
		target.float_text("COVERED", Color(0.75, 0.8, 0.95))
		target.refresh_bars()
	# Bulwark Line (Batch AL): the stance covers the LINE as well.
	# The grant rides the same Heavy Plating slice of the block roll
	# the Warden's own stance does, and holds exactly as long — so
	# Shield Mastery lengthens the party's cover for free. He is
	# excluded: his own +25% is already up, and stacking a second
	# slice on the caster would make the node a self-buff.
	if attacker.bulwark_ally_block > 0:
		var bl_pct: int = attacker.bulwark_ally_block
		var bl_covered := 0
		for h in heroes:
			# GM §3 — the hero the split already covered holds the LARGER
			# of the two (EZ's `maxi` in the table), so this pass leaves
			# him alone rather than writing the smaller node figure over it.
			if h.dead or h.is_companion or h == attacker or h == split_to:
				continue
			_apply_status(h, "bulwark_line", wall_turns, bl_pct, 0, attacker)
			h.update_status("bulwark_line", "+%d%% Block" % bl_pct,
				"Bulwark Line: +%d%% Block chance for %d more turn(s)\n(the Warden's Shieldwall)." % [
					bl_pct, wall_turns], bl_pct)
			h.float_text("COVERED", Color(0.75, 0.8, 0.95))
			h.refresh_bars()
			bl_covered += 1
		if bl_covered > 0:
			_log("   → Talent: Bulwark Line — the wall covers %d all%s (+%d%% Block)" % [
				bl_covered, "y" if bl_covered == 1 else "ies", bl_pct],
				"#b0a8e0")


func _special_interpose(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# The tank verb the kit was missing: cover the whole line. Rides
	# the existing shield_charges status — it already counts down,
	# renders a chip, and outranks the block roll. Charges ADD to any
	# the ally is holding. Since Batch AB this is the ONLY source of
	# guaranteed charges, which is why the block log names it.
	_sfx("parry", -6.0, 0.5)
	# BATCH DO: Bulwark Line's INTERPOSE rider is gone with the clause
	# that promised it — Interpose is a `SPEC_POOLS` trophy. The
	# node's body is pointed at Shieldwall, which is PROTECTED CORE.
	var sw_grant := 1
	for h in heroes:
		if h.dead or h.is_companion:
			continue
		var sw_held := maxi(h.status_power("shield_charges"), 0) \
			if h.has_status("shield_charges") else 0
		var sw_total := sw_held + sw_grant
		_apply_status(h, "shield_charges", -1, sw_total, 0, attacker)
		h.update_status("shield_charges", "IP%d" % sw_total,
			"Interpose: the next %d attack(s) against\nthis unit are BLOCKED (one charge each)." % sw_total,
			sw_total)
		h.float_text("COVERED", Color(0.75, 0.8, 0.95))
	_message("%s covers the line!" % attacker.unit_name)
	_log("%s: Interpose — every hero gains a shield charge, the Warden included" % \
		attacker.unit_name, "#8c9cc8")


func _special_hold_the_line(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	# UPGRADED (Batch AL — the wd_hold_line capstone landing on a
	# Hold the Line he already earned from a pool pick): the Break
	# cut rises 50% -> 80% and the no-death window doubles. The cut
	# rides the status' power so unit.gd keeps ONE read site.
	# BATCH CV §1 — THE WINDOW IS 2 TURNS AND 3, AND THE TEXT NOW SAYS
	# SO. This comment used to translate them down to "one turn" and
	# "two turns" for the tick that runs before the hero acts; that
	# translation is the convention CV abolished. A duration is stated
	# as APPLIED, because the chip counts down the applied number.
	# BATCH DM §1 — AND CV §1's DURATION RULING REACHED THE NODE TEXT AND
	# NOT THE CARD. CV moved `wd_hold_line`'s no-death window 1/2 -> 2/3
	# and the comment below records it, but the `description` INSIDE
	# that node's own payload still said "for a turn" / "for two turns"
	# against the 2 and 3 applied here — `cr_rime`'s shape exactly, the
	# node and the description inside its payload disagreeing. Both card
	# lines now say the applied number. **NO CODE MOVED AND NO SWEEP WAS
	# OPENED**: this is CV's ruling reaching the one surface it missed on
	# a card this batch was already reading clause by clause.
	var hl_up := attacker.hold_line_upgraded > 0
	var hl_cut := 80 if hl_up else 50
	var hl_undying := 3 if hl_up else 2
	_sfx("heal", -5.0, 0.6)
	# BATCH DK §1 — `_hero_side()`, SO THE LINE COVERS THE BEAST. Both
	# halves land on one: `hold_bd`'s cut is read in `unit.take_hit`'s
	# Break block, and a companion HAS a Break meter (its Constitution is
	# the hunter's, inherited at summon) and is targetable — enemies pick
	# out of `_hero_side()`. Measured on a beast: a 40-BD blow banked 40
	# plain, 20 under the 50% cut and 8 under the upgraded 80%. `undying`
	# holds it at 1 HP through a lethal blow, same as a hero.
	#
	# `dead` IS EXCLUDED — the filter that was here is kept, by name. A
	# corpse has no meter running and cannot be held from a death it has
	# already taken. See the Rally site above for why a RECEIVE site takes
	# the living where Harvest's union does not.
	for h in _hero_side():
		_apply_status(h, "hold_bd", 2, hl_cut)
		h.update_status("hold_bd", "HL",
			"Takes %d%% less Break damage." % hl_cut, hl_cut)
		# BATCH BF §1: the Warden's THREAT lane is Break end to end and
		# none of it reached a contribution number. The cut is his.
		var hl_st: Dictionary = h.get_status("hold_bd")
		if not hl_st.is_empty():
			hl_st["src_name"] = attacker.unit_name
		# BATCH DM §2 — **THE SECOND GROUP CLAUSE, AND IT WAS THE ONE NO
		# PIN NAMED.** `check_dk`'s WIDENED entry pins the `hold_bd`
		# line above and stops there, so `undying` could have been moved
		# out of this loop onto bare `heroes` with that entry still
		# green — a pin that stays green while its subject moves, which
		# is the exact fault DL found on the other half of this same
		# card. It is `ally` for the same reason `hold_bd` is: it holds
		# a body at 1 HP through a lethal blow and a beast has a body.
		# Pinned by its own line in `check_dm` §1.
		_apply_status(h, "undying", hl_undying)
	# BATCH DM §1 — AND THE THIRD CLAUSE IS THE CASTER'S. "Refunds 5
	# Rage." is its own sentence on the card, outside "Embolden every
	# ally", and a refund returns to whoever paid the 30 — so the card
	# was already right here. **THIS IS THE WORDING BATTLE SHOUT NOW
	# BORROWS**, because the two cards carry the identical payload and
	# only this one said so.
	attacker.resource = mini(attacker.resource + 5, attacker.max_resource)
	attacker.float_text("+5 Rage", Color(1.0, 0.5, 0.4))
	attacker.refresh_bars()
	_message("%s HOLDS THE LINE!" % attacker.unit_name)
	_log("%s: Hold the Line — every ally takes %d%% less BD for %s and cannot die for %s%s" % [
		attacker.unit_name, hl_cut, _laid_words(attacker, 2), _laid_words(attacker, hl_undying),
		" [UPGRADED]" if hl_up else ""], "#70d878")
