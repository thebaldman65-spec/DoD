# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# A CAST RESOLVING: `_resolve` and `_resolve_special`, which call each other, and the helpers only they use.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_strike.gd"

# THE ROTFIEND's CORPSE EXPLOSION: an area blow on the heroes' side as the data writes it (its damage, Break and Black Rot,
# resolved as a plain copy — the Bloodcaller's pattern until KL), then the Rotfiend dies through the one death door, so the pool fills a
# kill's worth and a Raise can stand it back up (once a body, a fight), and then, of its living neighbours that can be picked
# (`_adjacent_enemies`, the ADJACENT keyword), the one with the lower share of its health is healed `CORPSE_EXPLOSION_HEAL_PCT` of its own maximum health,
# paid by Malice a point a point through `_warband_heal`, the one way Malice goes out to a heal (JJ §3).
func _corpse_explosion(u: BattleUnit, ab: Ability, target: BattleUnit, grade: String) -> void:
	_message("%s bursts!" % u.unit_name)
	var ce_copy: Ability = Ability.make({"display_name": ab.display_name, "damage": ab.damage, "pressure": ab.pressure,
		"dmg_type": ab.dmg_type, "anim": ab.anim, "delay": ab.delay, "aoe": true,
		"applies_status": ab.applies_status.duplicate(), "status_chance": ab.status_chance})
	await _resolve(u, ce_copy, target, grade)
	if u.dead or battle_over:
		return
	var nbrs: Array = _adjacent_enemies(u).filter(func(e): return _pickable(e))
	u.hp = 0
	u._die()
	u.refresh_bars()
	_log("† %s is spent in the blast" % u.unit_name, "#e05050")
	if nbrs.is_empty():
		_log("   → %s: no neighbour stands to take the rot's gift" % ab.display_name, "#909090")
		return
	var nb: BattleUnit = _lowest_hp(nbrs)
	var hp0 := nb.hp
	var got: int = _warband_heal(u, nb, ab.special, maxi(int(round(nb.max_hp * CORPSE_EXPLOSION_HEAL_PCT)), 1))
	if got > 0:
		nb.float_text("+%d" % got, Color(0.55, 0.5, 0.75))
	_log("   → %s: %s regains %d health — %d Malice" % [ab.display_name, nb.unit_name, maxi(nb.hp - hp0, 0),
		maxi(nb.hp - hp0, 0)], "#70d878")


# The brace's strike back: the body's basic attack at `BRACE_STRIKE_FRAC`, as a counter (no bar, and none drawn in turn).
func _kj_strike_back(body: BattleUnit, hero: BattleUnit) -> void:
	var basic := _cheapest_attack(body)
	if basic == null or not _pickable(hero):
		return
	var sb: Ability = Ability.make({"display_name": basic.display_name,
		"damage": maxi(int(round(basic.damage * BRACE_STRIKE_FRAC)), 1),
		"pressure": int(round(basic.pressure * BRACE_STRIKE_FRAC)), "dmg_type": basic.dmg_type,
		"anim": basic.anim, "delay": basic.delay})
	body.float_text("STRIKES BACK", Color(0.55, 0.75, 0.85))
	_log("%s strikes back from its stance" % body.unit_name, "#8cc8e0")
	await _wait(0.3)
	await _resolve(body, sb, hero, "good", true)


func _resolve(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String,
		is_counter := false) -> void:
	# REFACTOR battle-resolve — THE CAST IN STAGES, in the order it always ran; each is its own function below, its lines
	# moved unchanged. The locals two stages share live in one `ResolveCtx` (battle.gd) made HERE, so a counter or an echo
	# — a recursive `_resolve` — makes its own and shares nothing with the cast that drew it, as its locals did.
	var ctx := ResolveCtx.new()
	ctx.attacker = attacker
	ctx.ab = ab
	ctx.target = target
	ctx.grade = grade
	ctx.is_counter = is_counter
	if _resolve_target(ctx):
		return
	# BATCH LV — whose blow this is, and the Tarred bodies it has lit: this cast's own, the outer cast's put back after.
	var was_blow := _blow_by
	var was_lit := _tar_lit
	var was_answer := _blow_answers
	_blow_answers = is_counter and was_blow != null and was_blow.is_hero != attacker.is_hero
	_blow_by = attacker
	_tar_lit = []
	await _resolve_brace(ctx)
	_resolve_cost(ctx)
	await _resolve_approach(ctx)
	await _resolve_blow(ctx)
	await _mender_answers(ctx.bled_heroes)
	await _resolve_close(ctx)
	_blow_by = was_blow
	_tar_lit = was_lit
	_blow_answers = was_answer
	_brand_judges(attacker, ab, ctx.target, is_counter)
	# feat/event-duel — the Bloodied Worgen's and the Astral Sage's Essences: the action made again.
	await _essence_repeat(attacker, ab, target, grade, is_counter)


# REFACTOR battle-resolve — `_resolve`'s STAGE 1 OF 11, in the order the cast runs: the blow's aim: the pick door's
# backstop (a submerged body), the guard's redirect, the attribution frame. Its lines moved from `_resolve` unchanged;
# the locals it shares with another stage arrive from `ctx` and leave through it (`ResolveCtx`, battle.gd, one a call),
# and its one early `return` tells `_resolve` to stop.
func _resolve_target(ctx: ResolveCtx) -> bool:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var is_counter: bool = ctx.is_counter
	# BATCH JW §3 — THE PICK DOOR's BACKSTOP, AT THE BLOW's OWN DOOR: a single blow aimed at a body no pick may reach (a submerged
	# one) does not land — a counter, a riposte, a redirect, or any aim that did not ask `_pickable` first. An area or a scatter
	# drops it from its own targets (`strike_targets`, the shard pool), and a body's own self-cast is no pick.
	if target != null and target != attacker and not target.dead and target.has_status("submerged") \
			and not ab.aoe and ab.random_hits == 0:
		_log("%s: %s cannot reach %s — it is beneath the water" % [attacker.unit_name, ab.display_name, target.unit_name],
			"#909090")
		return true
	# BATCH KJ — THE GUARD TAKES THE BLOW (Shield Guard, Rootguard, Bog Guard): the first single blow the hero side aims at
	# another body of a guarding warband in each unit's turn lands on the guard instead (`_kj_guard_for`).
	if target != null and attacker.is_hero and not is_counter and not target.is_hero and not target.dead \
			and not ab.aoe and ab.random_hits == 0 and not ab.choose_two and not ab.choose_three \
			and (ab.damage > 0 or Ability.DAMAGE_SPECIALS.has(ab.special)):
		var kj_guard := _kj_guard_for(target)
		if kj_guard != null:
			_kj_guard_used[kj_guard] = true
			_log("   → Guarding: %s takes the blow meant for %s" % [kj_guard.unit_name, target.unit_name], "#9cb8e0")
			target = kj_guard
	# BATCH LV — HOLD THE BREACH: a single-target attack an enemy aims at another hero lands on the Warrior who holds it, at the
	# guard's own door and by its rule (the blow is moved before anything reads its target, and the log says so). An area, a
	# scatter, a counter and a move that deals no damage are not moved, and a blow at a companion is not aimed at a hero. Raising a
	# wind-up strikes nobody, so it keeps the hero it was raised at (KJ); its blow, a turn later, is moved if he still holds.
	if target != null and not attacker.is_hero and not is_counter and target.is_hero and not target.is_companion \
			and not target.dead and not ab.aoe and ab.random_hits == 0 and not ab.choose_two and not ab.choose_three \
			and ab.damage > 0 and ab.special != "windup":
		var breach := _breach_holder()
		if breach != null and breach != target:
			_log("   → Hold the Breach: %s takes the blow meant for %s" % [breach.unit_name, target.unit_name], "#9cb8e0")
			target = breach
	# BATCH BL §2 — THE ATTRIBUTION FRAME, set once at the top and covering
	# everything this cast does to anyone's health: the strike itself, its
	# splash and echoes, the reflect and retaliation it draws, and the recoil
	# and blood-price it costs the caster. One site rather than forty, and a
	# damage effect added inside `_resolve` later is attributed correctly
	# without knowing this ledger exists.
	_dmg_frame(attacker, ab.display_name)
	ctx.target = target
	return false


# REFACTOR battle-resolve — `_resolve`'s STAGE 2 OF 11, in the order the cast runs: the defensive check, once per
# incoming attack. Its lines moved from `_resolve` unchanged; the locals it shares with another stage arrive from `ctx`
# and leave through it (`ResolveCtx`, battle.gd, one a call).
func _resolve_brace(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var is_counter: bool = ctx.is_counter
	# BATCH CM §2 — THE DEFENSIVE CHECK, ONCE PER INCOMING ATTACK. It is run HERE,
	# above everything, because "once per attack, not per strike" is a statement
	# about THIS FUNCTION CALL: the strike loop three thousand lines below runs
	# once for a single blow and six times for a doubled three-strike, and a bar
	# inside it would ask for six presses on one enemy action. One call, one bar,
	# and `def_perfect` is an ordinary local, so the recursive calls this function
	# makes for counters and echoes each get their own — a nested attack cannot
	# inherit a brace that was pressed against a different blow.
	var def_perfect := await _defensive_brace(attacker, ab, target, is_counter)
	ctx.def_perfect = def_perfect


# REFACTOR battle-resolve — `_resolve`'s STAGE 3 OF 11, in the order the cast runs: the cost and the free-cast
# bookkeeping: what the cast pays, its waivers and cooldowns, the echo and volley it saves, the grade's multipliers. Its
# lines moved from `_resolve` unchanged; the locals it shares with another stage arrive from `ctx` and leave through it
# (`ResolveCtx`, battle.gd, one a call).
func _resolve_cost(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var grade: String = ctx.grade
	var is_counter: bool = ctx.is_counter
	var was_snap := attacker.snap_shot > attacker.snap_used \
		and ab.cost > 0 and not is_counter
	# BATCH BO §5 — TWIN HUNT's free cast is COUNTED OFF HERE, beside Snap
	# Shot's, and it is read BEFORE `_eff_cost` waives the price so the two
	# cannot disagree about whether this cast was the free one. It waives the
	# COST only: the cooldown still runs, unlike Snap Shot's.
	var was_free_ability := attacker.free_ability > 0 and ab.cost > 0 \
		and not is_counter and not was_snap
	# BATCH CZ §1 — BLOOD FRENZY'S SECOND TERM IS BOOKED HERE, off the BAR
	# rather than off `ab.cost`. This one line is where every ability in the
	# game pays, so measuring the difference catches the waivers (Snap Shot,
	# Twin Hunt), the discounts (`_eff_cost`), the refunds (`resource_gain`)
	# and the clamp at zero without knowing any of their names. It books the
	# NET, so a card that hands back what it took feeds the band nothing.
	var cz_res_before: int = attacker.resource
	# BATCH HF — CLARITY AND PROFLIGATE READ THIS LINE, BEFORE THE PRICE COMES OFF.
	# **A SPELL IS A CAST WITH A MANA PRICE** — the Mage's basic costs nothing and
	# is not one, so neither rune turns every free Magic Bolt into a bigger one —
	# and a counter is not a cast (this line's own `not is_counter`). Clarity asks
	# whether the bar stood FULL as the spell was cast, which only this line still
	# knows; Profligate's doubled price is `_eff_cost`'s, and its damage is here.
	var hf_spell: bool = ab.cost > 0 and attacker.resource_name == "Mana" \
		and not is_counter and attacker.is_hero
	var hf_clarity_mult := 1.0
	if hf_spell and attacker.rune_clarity > 0.0 \
			and cz_res_before >= attacker.max_resource:
		hf_clarity_mult = 1.0 + attacker.rune_clarity
		# BATCH IK §5 — THE LINE SAYS STRIKE, AND ONLY A SPELL THAT STRIKES PRINTS IT HERE: a spell
		# carrying a `special` is paid at its first blow and told there (`_special_raw`, LI), so a
		# handler that lands no blow prints nothing, and a heal is paid nothing and told nothing.
		if (ab.special == "" or Ability.STRIKES_FIRST.has(ab.special)) and ab.heal <= 0:
			_log("   → Rune: Clarity — %s casts at full Mana; its strikes land %d%% harder" % [
				attacker.unit_name, int(round(attacker.rune_clarity * 100.0))], "#8fc8e0")
	var hf_profligate_mult := 1.0
	if hf_spell and attacker.rune_profligate > 0.0:
		hf_profligate_mult = 1.0 + attacker.rune_profligate
	# BATCH IO §4 — THE PRICE THIS CAST PAID, read once off the door and kept, so a refund later
	# in the cast (Through and Through) gives back what was charged and never the list price.
	var io_paid := _eff_cost(attacker, ab, target)
	attacker.resource = clampi(attacker.resource - io_paid \
		+ ab.resource_gain, 0, attacker.max_resource)
	# BATCH FU — AND THE DOOR IS TOLD WHETHER THIS WAS A CAST, which is how
	# Channel counts a free cast as a floor value of Mana rather than zero.
	# `not is_counter` is this line's own definition of a cast — the Killing
	# Cold and the Overtone below read it the same way — so a retaliation books
	# what it always did, and a Rage bar is untouched because the floor names Mana.
	attacker.note_resource_spent(cz_res_before - attacker.resource, not is_counter)
	# BATCH IO §1 — THE LONG SILENCE BOOKS A USE HERE, at the line every cast pays at and by
	# its definition of a cast (`not is_counter`): a counter, a free retaliation or a riposte is
	# not a use. What it books is the name `BattleUnit.silenced` reads.
	if attacker.mod_silence and not is_counter:
		attacker.silence_spent[ab.display_name] = true
	# BATCH KJ — BRANDED (Rot Brand): each ability a Branded hero uses costs it `BRAND_PCT` of its maximum health, here at the
	# line every cast pays at and by its definition of a cast; the basic attack is no ability, and the price never fells.
	if attacker.is_hero and not attacker.is_companion and not is_counter and attacker.has_status("branded") \
			and not attacker.abilities.is_empty() and ab != attacker.abilities[0]:
		var br_cost := maxi(int(round(attacker.max_hp * BRAND_PCT)), 1)
		var br_before: int = attacker.hp
		attacker.hp = maxi(attacker.hp - br_cost, 1)
		_book_self_cost(attacker, br_before, ab.display_name)
		attacker.float_text("-%d" % (br_before - attacker.hp), Color(0.85, 0.45, 0.35))
		_log("   → Branded: %s pays %d health for %s" % [attacker.unit_name, br_before - attacker.hp,
			ab.display_name], "#d07858")
	# BATCH KT §1 — THE ROYAL EDICT (the Hollow Crown's question, the designer's *Heed the Edict*): while an Edict stands, each
	# ability a hero uses costs it `EDICT_PCT` of its maximum health, here beside Branded's and by the same definition of a cast;
	# the basic attack is no ability, a companion pays nothing, and the price never fells. A Branded hero pays both.
	if (attacker.is_hero and not attacker.is_companion and not is_counter and _edict_stands()
			and not attacker.abilities.is_empty() and ab != attacker.abilities[0]):
		var ed_cost := maxi(int(round(attacker.max_hp * EDICT_PCT)), 1)
		var ed_before: int = attacker.hp
		attacker.hp = maxi(attacker.hp - ed_cost, 1)
		_book_self_cost(attacker, ed_before, ab.display_name)
		if ed_before - attacker.hp > 0:
			attacker.float_text("-%d" % (ed_before - attacker.hp), Color(0.78, 0.66, 0.98))
			_log("   → Royal Edict: %s pays %d health for %s" % [attacker.unit_name, ed_before - attacker.hp,
				ab.display_name], "#b8a4f0")
	attacker.refresh_bars()
	# BATCH HZ §2 — BOIL OVER POURS OUT THE WHOLE BAR, HERE, beside the line every
	# price is paid at and for the same reason: the bar leaves before the strike, so
	# the band is told (`note_resource_spent` — Blood Frenzy's second term reads the
	# Rage that left) and the Berserker's multiplier reaches the dump as it reaches
	# every strike. It has no separate cost; the usability door holds it below its
	# floor (`Classes.rage_dump_min`). A gated Sloppy never reaches this line, so a
	# lost cast keeps the bar, as every gated card keeps its price.
	var bo_dump := Classes.is_rage_dump(ab) and not is_counter
	var bo_spent := 0
	if bo_dump:
		bo_spent = attacker.resource
		attacker.resource = 0
		attacker.note_resource_spent(bo_spent)
		if _readout != null:
			_readout.boil_over(attacker, bo_spent)
		attacker.refresh_bars()
		attacker.float_text("-%d %s" % [bo_spent, attacker.resource_name], Color(1.0, 0.5, 0.4))
		_log("   → Boil Over: %s pours out the whole bar — %d %s" % [attacker.unit_name, bo_spent,
			attacker.resource_name], "#e07050")
	# BATCH GH — WHAT A CAST PAID IS A PARTY LOSS THE MOMENT IT IS PAID. This is
	# the one line every cast pays at, so a quit inside the cast it bought cannot
	# hand the Mana back.
	if attacker.is_hero:
		_bank_party_losses()
	# BATCH FK — THE RUNE OF THE KILLING COLD, AND THE OVERTONE'S CAST COUNTER.
	# Both are "whenever he casts", and this is the one line every ability in
	# the game passes through — the same property CZ §1 books its second term
	# off, one clause up, and for the same reason: measuring HERE catches the
	# waivers, the discounts and the free copies without knowing any of their
	# names. `is_counter` is excluded so a retaliation is not a cast.
	if not is_counter:
		_killing_cold_cast(attacker)
		if attacker.rune_overtone > 0 \
				and attacker.second_resource_name == "Resonance":
			attacker.overtone_casts += 1
	# BATCH GO — ECHO COUNTS ITS CASTS HERE, AT THE LINE EVERY CAST PASSES, and on
	# the same definition of a cast the two riders above read (`not is_counter`):
	# a free copy, a riposte and a retaliation are not casts. A cast that deals
	# nothing still counts toward the third — "every third cast" — and echoes
	# nothing when its turn comes. **THE ECHO IS ARMED HERE AND FIRED AT THE END
	# OF THIS CALL**; while it is armed the damage door tallies what this cast
	# deals, enemy by enemy (`_rule_engines_on_damage`). The state is saved and
	# restored around the cast, so a nested resolve can never inherit it.
	var echo_now := false
	var echo_saved: Dictionary = _echo_state
	if not is_counter and attacker.is_hero and not attacker.is_companion \
			and attacker.has_engine("cast_echo"):
		attacker.echo_casts += 1
		echo_now = attacker.echo_casts % Classes.ECHO_EVERY == 0
		attacker.refresh_bars()
		if echo_now:
			_echo_state = {"caster": attacker, "label": ab.display_name, "tally": {}}
	# BATCH KB — VOLLEY COUNTS THIS CAST's ARROWS, TARGET BY TARGET, AND NOTHING CARRIES TO THE NEXT (the designer's
	# rule). Armed for a holder's damaging cast; a nested resolve (a free copy, a counter) is not this attack, so it
	# runs with the state empty and this call's tail puts it back. The strike loop and `_companion_hit` feed it.
	var volley_saved: Dictionary = _volley_state
	_volley_state = {}
	if not is_counter and attacker.is_hero and not attacker.is_companion \
			and attacker.has_engine("volley") \
			and (ab.damage > 0 or Ability.DAMAGE_SPECIALS.has(ab.special)):
		_volley_state = {"caster": attacker, "fired": {}, "landed": {}, "last": {}}
	# BATCH KB — THE AMBUSHER's OVERDRAW, READ ONCE FOR THIS CAST: the copies asked for, clamped by the card's caps,
	# and spent here so they reach nothing else this turn. Zero for anyone else and for every nested resolve.
	var od_n := _overdraw_count(attacker, ab, is_counter)
	if was_free_ability:
		attacker.free_ability -= 1
		_log("   → Twin Hunt: the companion's kill pays for this one (%d left)" % \
			attacker.free_ability, "#e0a050")
	if was_snap:
		# Snap Shot: free, and the cooldown never starts.
		attacker.snap_used += 1
		_log("   → Your First Casts of a Fight Are Free: no cost, no cooldown (%d of %d)" % [
			attacker.snap_used, attacker.snap_shot], "#b0a8e0")
	elif not is_counter and not debug_cooldowns_off:
		# Improvised (Survivalist): the opening abilities keep their cooldowns.
		# `improvised` holds HOW MANY and `improvised_used` is a COUNT rather
		# than a bool — the AZ `snap_used` shape, and the reason the two numbers
		# can never disagree about how many are still owed.
		if attacker.improvised > 0 and attacker.improvised_used < attacker.improvised \
				and ab.cooldown > 0:
			attacker.improvised_used += 1
			_log("   → Improvised: no cooldown on the opener (%d of %d)" % [
				attacker.improvised_used, attacker.improvised], "#b0a8e0")
		# Rapid Fire (capstone): a share of casts skip their cooldown. ADDITIVE —
		# the counter is the percentage itself (Batch AZ: 50).
		elif attacker.rapid_fire > 0 and ab.cooldown > 0 \
				and randf() < 0.01 * attacker.rapid_fire:
			_log("   → A Chance to Skip a Cooldown Entirely: the cooldown never starts", "#b0a8e0")
		# Fuse (Pyromancer talent): Detonation can reset its own cooldown.
		elif ab.display_name == "Detonation" and attacker.fuse_ranks > 0 \
				and randf() < 0.15 * attacker.fuse_ranks:
			_log("   → Talent: Fuse — Detonation's cooldown resets", "#b0a8e0")
		# TERMINAL VELOCITY (Batch AT): deep enough into Runaway Resonance, the
		# payoff nuke stops having a cooldown at all. The Overload lane's answer
		# to "what does the late game look like" — he just keeps pressing it.
		elif ab.display_name == "Death Ray" and attacker.terminal_velocity > 0 \
				and attacker.second_resource >= attacker.terminal_velocity:
			_log("   → Talent: Terminal Velocity — Death Ray has no cooldown", "#b0a8e0")
		else:
			attacker.start_cooldown(ab)
	var dmg_mult := Ability.GRADE_DMG_MULT[grade] as float
	var pr_mult := Ability.GRADE_BD_MULT[grade] as float
	# BATCH KL — Blood Tribute's Break, as its damage (the strike loop, beside Rally).
	if attacker != null and not attacker.is_hero and _kl_has_passive(attacker, "blood_tribute"):
		pr_mult *= 1.0 + BLOOD_TRIBUTE_PCT * _kl_fallen(attacker)
	var is_perfect := grade == "perfect"
	# Shatter perfect: the echo of the blast comes back sooner (4cd).
	if is_perfect and ab.display_name == "Shatter" and not debug_cooldowns_off:
		attacker.cooldowns[ab.display_name] = 5  # 4 + the same-turn tick
	# Hex of Ruin perfect: the curse costs no cooldown at all.
	if is_perfect and ab.display_name == "Hex of Ruin":
		attacker.cooldowns.erase(ab.display_name)
	# BATCH CN §3 — MASS HYSTERIA'S PERFECT WAS A SHORTER COOLDOWN AND IT IS NOW
	# JUST ITS COOLDOWN. The ability applies a status and deals nothing, so §2
	# took its bar and this was one of the two orphans that lived out here in
	# `_resolve` rather than in a special handler. Folded rather than deleted:
	# the 3 was part of what the card was worth.
	if ab.display_name == "Mass Hysteria" and not debug_cooldowns_off:
		attacker.cooldowns[ab.display_name] = 4  # 3 + the same-turn tick

	ctx.attacker = attacker
	ctx.hf_clarity_mult = hf_clarity_mult
	ctx.hf_profligate_mult = hf_profligate_mult
	ctx.io_paid = io_paid
	ctx.bo_dump = bo_dump
	ctx.bo_spent = bo_spent
	ctx.echo_now = echo_now
	ctx.echo_saved = echo_saved
	ctx.volley_saved = volley_saved
	ctx.od_n = od_n
	ctx.dmg_mult = dmg_mult
	ctx.pr_mult = pr_mult
	ctx.is_perfect = is_perfect


# REFACTOR battle-resolve — `_resolve`'s STAGE 4 OF 11, in the order the cast runs: the approach: the lunge, the
# animation, the caster's own bookkeeping before the blow. Its lines moved from `_resolve` unchanged; the locals it
# shares with another stage arrive from `ctx` and leave through it (`ResolveCtx`, battle.gd, one a call).
func _resolve_approach(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var grade: String = ctx.grade
	# Move toward the target so attacks visibly connect (specials stay put):
	# units with real locomotion art WALK to melee range; the rest do the
	# short abstract lunge.
	var lunge_origin := attacker.position
	var walked := false
	if not sim and ab.special == "" and target != attacker:
		if attacker.walks_to_target and ab.heal == 0 and target != null:
			walked = true
			var stand := target.position \
				+ (attacker.position - target.position).normalized() * 95.0
			await _walk_to(attacker, stand)
		else:
			var toward := (target.position - attacker.position).normalized()
			var lunge_dist := 90.0 if ab.heal == 0 else 40.0
			var lunge := create_tween()
			lunge.tween_property(attacker, "position", lunge_origin + toward * lunge_dist, 0.14) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	attacker.play_anim(ab.anim)
	if _uses_bow(attacker) and ab.damage > 0:
		_sfx("bow_attack", -8.0)
	await _wait(0.3)
	if attacker.is_hero:
		_stat("hero_actions")
		_stat("use_" + ab.display_name)
		# BATCH BJ §3a — the cast-shaped signature moments, at the one site
		# that already counts every hero cast. Passive-gated so a sibling spec
		# earning the ability from a pool never books another spec's row.
		match ab.display_name:
			"Detonation":
				if attacker.has_engine("overburn"):
					_sig("overburn")
			"Death Ray":
				if attacker.has_engine("resonance"):
					_sig("resonance")
			"Resurrection":
				if attacker.has_engine("mercy"):
					_sig("mercy")
			"Guard Change":
				if attacker.has_engine("seasoned"):
					_sig("seasoned")

	# faith_cost = the secondary-resource price (Mercy for the Holy Cleric).
	# Sanctified (talent): the spend can be refunded outright.
	if ab.faith_cost > 0:
		if _sanctified_refund(attacker):
			_log("   → Talent: Sanctified — the Mercy is not consumed", "#b0a8e0")
		else:
			attacker.second_resource = maxi(attacker.second_resource - ab.faith_cost, 0)
		attacker.refresh_bars()
	# Holy Light (talent): every perfect cast drips Mana back.
	if grade == "perfect" and attacker.holy_light_pct > 0 \
			and attacker.resource_name == "Mana":
		var hl_mana := maxi(int(round(attacker.max_resource
			* 0.01 * attacker.holy_light_pct)), 1)
		attacker.resource = mini(attacker.resource + hl_mana, attacker.max_resource)
		attacker.float_text("+%d Mana" % hl_mana, Color(0.5, 0.7, 1.0))
		_log("   → Talent: Holy Light — %s restores %d Mana" % [
			attacker.unit_name, hl_mana], "#b0a8e0")
		attacker.refresh_bars()

	ctx.attacker = attacker
	ctx.lunge_origin = lunge_origin
	ctx.walked = walked


# REFACTOR battle-resolve — `_resolve`'s STAGE 5 OF 11, in the order the cast runs: which blow this is: a special, a
# heal, a lone single strike, or the strike (the next five stages). Its lines moved from `_resolve` unchanged; the
# locals it shares with another stage arrive from `ctx` and leave through it (`ResolveCtx`, battle.gd, one a call).
func _resolve_blow(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var grade: String = ctx.grade
	var is_counter: bool = ctx.is_counter
	var def_perfect: bool = ctx.def_perfect
	var hf_clarity_mult: float = ctx.hf_clarity_mult
	var od_n: int = ctx.od_n
	var dmg_mult: float = ctx.dmg_mult
	var is_perfect: bool = ctx.is_perfect
	var grade_tag := {"perfect": " [PERFECT]", "good": "", "fail": " [Sloppy]"}[grade] as String
	if ab.special != "" and not Ability.STRIKES_FIRST.has(ab.special):
		# LI — THE SPECIAL PATH's CAST: what the strike branch holds as locals, a `special`'s blow reads
		# at the shared door (`_special_raw`, `_special_bd`); put back after, so a nested cast keeps its own.
		# PROFLIGATE STAYS OUT: its rune's own text says a Killing Frost *is paid nothing*, and a rune's text
		# is the designer's (`CLAUDE.md`'s ES block), so a card's own blow is not paid it (LI's sixth call).
		var sc_was: Dictionary = _special_cast
		_special_cast = {"is_counter": is_counter, "def_perfect": def_perfect,
			"clarity": hf_clarity_mult, "profligate": 1.0,
			"exhort": -1.0, "opening": -1.0, "blows": 0, "doubled": false}
		await _resolve_special(attacker, ab, target, grade, dmg_mult)
		if not is_counter and int(_special_cast["blows"]) > 0:
			_blow_resonance(attacker, ab, false, 0, is_perfect)
		_special_cast = sc_was
	elif ab.heal > 0:
		var amount := int(ab.heal * dmg_mult)
		_sfx("heal", -8.0)
		target.heal_amount(amount, target != attacker)
		_stat_heal(attacker, amount, target)
		target.float_text("+%d" % amount, Color(0.4, 0.9, 0.45))
		_message("%s heals %s for %d" % [attacker.unit_name, target.unit_name, amount])
		_log("%s: %s on %s heals %d%s" % [attacker.unit_name, ab.display_name,
			target.unit_name, amount, grade_tag], "#70d878")
		if is_perfect and ab.perfect_id == "ward":
			_apply_status(target, "ward", 3)
			# BATCH BF §1: the Break it refuses is the caster's work, so the
			# caster rides the status (the `renewal["ward"]` pattern).
			var wd_st := target.get_status("ward")
			if not wd_st.is_empty():
				wd_st["src_name"] = attacker.unit_name
	# BATCH BQ — MIRROR IMAGE spends a charge HERE, inside the miss branch's own
	# conditions rather than in a rule of its own. Those conditions are what the
	# game means by "a single-target attack", so an area attack, a multi-hit and
	# a random-hit scatter never reach this line and never spend an image —
	# which is the clause that keeps Mirror Image from being a strict upgrade of
	# Magic Barrier. The short-circuit order matters: an image is spent BEFORE
	# the dice are rolled, so a charge is never burnt on a blow that would have
	# missed anyway.
	#
	# BATCH IR §1g — EVERY TARGETING KIND THAT ROLLS ITS MISS PER STRIKE IS NAMED HERE, so it
	# never rolls one here first. `choose_three` was missing beside `choose_two`, so Cleave and
	# Hex of Ruin rolled a whole-cast miss on their first target and then a miss per strike —
	# two rolls on one blow. The kinds are `Ability`'s targeting fields (`aoe`, `multi_hits`,
	# `random_hits` and every `choose_*`), and `check_ir` §1g reads this guard against them.
	elif not is_counter and not ab.aoe and ab.multi_hits == 0 and ab.random_hits == 0 \
			and not ab.choose_two and not ab.choose_three and od_n == 0 \
			and (_mirror_dodge(attacker, target) \
				or randf() < _miss_chance(attacker, target)):
		_stat("attacks")
		_stat("attack_miss")
		_sfx("miss")
		target.float_text("MISS", Color(0.75, 0.75, 0.75))
		_message("%s misses!" % attacker.unit_name)
		_log("%s: %s on %s — MISS" % [attacker.unit_name, ab.display_name,
			target.unit_name], "#909090")
		await _wait(0.35)
		await _try_opportunist(target, attacker)
		_dmg_frame(attacker, ab.display_name)
	else:
		# REFACTOR battle-resolve — THE STRIKE, in five stages; what this stage set or changed goes ahead of them.
		ctx.grade_tag = grade_tag
		_resolve_strike_setup(ctx)
		await _resolve_strike_loop(ctx)
		_resolve_card_riders(ctx)
		_resolve_after_effects(ctx)
		await _resolve_engine_riders(ctx)
		return
	ctx.grade_tag = grade_tag


# REFACTOR battle-resolve — `_resolve`'s STAGE 6 OF 11, in the order the cast runs: the strike's set-up: its targets and
# the tallies the loop keeps. Its lines moved from `_resolve` unchanged, one tab shallower (they stood in the strike's
# `else:`); the locals it shares with another stage arrive from `ctx` and leave through it (`ResolveCtx`, battle.gd, one
# a call).
func _resolve_strike_setup(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var is_counter: bool = ctx.is_counter
	var od_n: int = ctx.od_n
	var is_perfect: bool = ctx.is_perfect
	var strike_targets: Array = [target]
	# BATCH FK — THE RUNE OF THE COLD SNAP widens Ice Lance to every Chilled
	# enemy. It is written HERE, in the target list, rather than by giving
	# the card `aoe` — the `aoe` flag also suppresses the miss roll and the
	# Mirror Image charge one branch up, and a rune that quietly made his
	# release unmissable would be a second effect nobody asked for.
	#
	# **THE STRUCK TARGET IS ALWAYS FIRST**, so the named release below still
	# names the enemy the player aimed at and Ice Lance's own always-crit
	# against Frozen reads the same body it always did. A held enemy carries
	# four Chilled by construction, so the aimed target is in the set anyway
	# — the `has_status` filter is for the OTHERS.
	if ab.display_name == "Ice Lance" and attacker.rune_cold_snap > 0 \
			and attacker.is_hero:
		for cs_e in enemies:
			if not _pickable(cs_e) or cs_e == target or not cs_e.has_status("chilled"):
				continue
			strike_targets.append(cs_e)
		if strike_targets.size() > 1:
			_log("Rune: the Cold Snap — the lance finds every chilled body (%d)" % \
				strike_targets.size(), "#7cc8f0")
	if ab.aoe:
		strike_targets = enemies.filter(func(t): return _pickable(t)) \
			if attacker.is_hero else _fm_aimable(_hero_side())
		# Shatter only detonates what he is HOLDING (Batch AS): the
		# capstone is the mass release, so its victims are the prisons.
		if ab.display_name == "Shatter":
			strike_targets = strike_targets.filter(func(t): return _is_held(t))
	elif ab.choose_two or ab.choose_three:
		var second: BattleUnit = second_target
		# BATCH JW §3 — THE SECOND BODY COMES FROM THE SIDE THE BLOW IS AIMED AT — the heroes' for a warband blow, the
		# pickable warband for a hero's (the Fen Lurker's Swipe is the first warband move to carry `choose_two`): it was read off
		# `enemies` whatever the attacker, and the battle var still holds the last hero's pick. A body off that side, or one no
		# pick may reach, is no second target.
		var two_side: Array = _hero_side() if _hero_side().has(target) else enemies.filter(func(e): return _pickable(e) and e != attacker)
		if second == null or second.dead or second == target or not two_side.has(second):
			# Autoplay (or a lone survivor): fall back to another live foe.
			var others := two_side.filter(func(e): return e != target)
			second = null if others.is_empty() else others.pick_random()
		# **BATCH IV §3 — THE FALLBACK's BODY IS WRITTEN BACK (DV11).** The on-hit package below reads
		# `second_target` and `third_target` — a Trapper's Shrapnel Charge poisons every body it chose —
		# and the bot skips the clicks, so the body chosen here for him was struck and never poisoned. The
		# pick was already legal; it was only local. A player's chosen body is this one already.
		second_target = second
		if second != null:
			strike_targets = [target, second]
		if ab.choose_three:
			var third: BattleUnit = third_target
			if third == null or not _pickable(third) or third == target or third == second:
				var rest := enemies.filter(
					func(e): return _pickable(e) and e != target and e != second)
				third = null if rest.is_empty() else rest.pick_random()
			third_target = third
			if third != null:
				strike_targets.append(third)
	var total_hits := strike_targets.size()
	if ab.random_hits > 0:
		total_hits = ab.random_hits + (PERFECT_EXTRA_HITS if is_perfect and ab.perfect_extra_hit else 0)
	elif ab.multi_hits > 0:
		total_hits = ab.multi_hits + (PERFECT_EXTRA_HITS if is_perfect and ab.perfect_extra_hit else 0)
	# Firestorm: 6-8 bolts from the sky. The perfect no longer adds a
	# bolt (Batch AH) — it aims the ones you already have.
	if ab.display_name == "Firestorm":
		total_hits = randi_range(6, 8)
	# Splintering Shards: Razor Ice ALWAYS finds a fourth victim, so one
	# cast is four stacks and four stacks is a freeze. The roll is gone
	# deliberately — a node that decides whether the spec's win condition
	# happens this turn must not be a coin flip.
	if ab.display_name == "Razor Ice" and attacker.splinter_ranks > 0:
		total_hits += 1
		_log("Talent: Splintering Shards — Razor Ice splinters again!", "#b0a8e0")
	# BATCH BW — BERSERK. EACH BANKED STRIKE LANDS TWICE, AND PER BR §1 THE
	# CHARGES COUNT **HITS, NOT CASTS** — so a three-hit Hack and Slash spends
	# all three in one cast and lands six, which is what makes the card very
	# large in a multi-hit kit and is stated on the card for that reason.
	#
	# IT IS DONE BY EXPANDING THE HIT COUNT rather than by re-entering the
	# strike body, so every doubled blow is an ORDINARY blow: it rolls its
	# own crit, its own miss, its own parry, and it carries his bleed
	# buildup — which is what feeds Gut Rip and Blood Debt.
	#
	# THE `strike_targets` EXPANSION IS THE PART THAT LOOKS OPTIONAL AND IS
	# NOT. The loop below reads `strike_targets[hit_i]` on the area / chosen-
	# pair branches, so raising `total_hits` without growing the list runs
	# the doubled strikes straight off its end. `multi_hits` and
	# `random_hits` re-pick their own target every iteration and need no
	# expansion, which is why the expansion is gated to the other branch.
	if attacker.berserk_strikes > 0 and not is_counter and ab.damage > 0:
		var bk_doubled: int = mini(total_hits, attacker.berserk_strikes)
		if bk_doubled > 0:
			attacker.berserk_strikes -= bk_doubled
			_stamp_berserk_chip(attacker)
			if ab.random_hits == 0 and ab.multi_hits == 0:
				var bk_expanded: Array = []
				for bk_i in strike_targets.size():
					bk_expanded.append(strike_targets[bk_i])
					if bk_i < bk_doubled:
						bk_expanded.append(strike_targets[bk_i])
				strike_targets = bk_expanded
			total_hits += bk_doubled
			_log("Berserk: %d strike%s land%s TWICE (%d left)" % [
				bk_doubled, "" if bk_doubled == 1 else "s",
				"s" if bk_doubled == 1 else "", attacker.berserk_strikes],
				"#e05050")
	# BATCH KB — THE AMBUSHER's COPIES: each a copy of the card's own arrow at the main target, an ordinary strike of
	# this loop with its own miss, Block, crit and roll. A multi-hit re-aims at `target` every iteration, so its count
	# grows alone; any other card's list grows with the target, Berserk's expansion's shape.
	if od_n > 0:
		if ab.multi_hits == 0 and ab.random_hits == 0:
			for od_i in od_n:
				strike_targets.append(target)
		total_hits += od_n
		_log("   → Rune of the Ambusher (core): %d more arrow%s at %s" % [od_n, "" if od_n == 1 else "s",
			target.unit_name], "#e0a050")
	# BATCH HF — SEEKING MISSILES: ONE EXTRA MISSILE FOR EACH ENEMY UNDER
	# ELEMENTAL WEAKNESS, COUNTED AS THE CAST BEGINS. **WHERE THEY GO: EACH
	# SEEKS THE ENEMY IT WAS COUNTED FOR** — spread, not piled on the target:
	# the rune pairs each missile with one weakened body, so that body is where
	# it flies, and with Unravel's weakness on every enemy the volley reaches
	# every enemy (the target, if weakened, takes its seeker as well as its
	# three). They fly AFTER the volley's own missiles, and a seeker whose
	# enemy has fallen by its launch falls back on the target; one with no
	# living body to reach is spent. Each is an ordinary strike of this loop —
	# its own crit, its own roll — so every rule that counts hits counts it.
	var seek_bodies: Array = []
	var seek_from := total_hits
	if ab.display_name == "Magic Missiles" and attacker.rune_seeking_missiles > 0.0 \
			and not is_counter and attacker.is_hero:
		seek_bodies = enemies.filter(
			func(e): return _pickable(e) and e.has_status("elem_weak"))
		if not seek_bodies.is_empty():
			total_hits += seek_bodies.size()
			_log("   → Rune: Seeking Missiles — %d more missile%s seek%s the weakened" % [
				seek_bodies.size(), "" if seek_bodies.size() == 1 else "s",
				"s" if seek_bodies.size() == 1 else ""], "#8fc8e0")
	# BATCH BV — CALIBRATING SHOT reads MISSING HEALTH BEFORE ITS OWN SHOT,
	# and that snapshot is the whole reason the number is taken here rather
	# than beside the other Sharpshooter riders below the loop. By the time
	# those run the target has already been hit, so a "fresh" enemy would be
	# missing exactly this shot's damage and the card's own promise — "a
	# fresh enemy pays nothing" — would be false by a few Focus every cast.
	var calib_missing := 0
	if ab.display_name == "Calibrating Shot" and target != null:
		calib_missing = maxi(target.max_hp - target.hp, 0)
	var total_dealt := 0
	var kj_braced: Array = []  # BATCH KJ — each Hunkered body a strike of this blow landed on (the brace strikes back)
	var enemies_struck := 0  # landed strikes (Magi's Wrath recoil fades per hit)
	var struck_before: BattleUnit = null  # last random-hit victim (Explosion)
	# Batch AH: victims already hit by THIS cast, for the two scatter
	# perfects that spread instead of adding a bolt. Per cast, so a
	# second Barrage next turn starts from a clean board.
	var _spread_struck := {}
	var any_crit := false
	# BATCH HC §5 — THE PITY METER IS SETTLED ONCE PER CAST (ruled), so the
	# loop only RECORDS whether a counted blow landed and whether any of them
	# critted, and `_note_pity` moves the meter once, after the loop.
	var pity_landed := false
	var pity_crit := false
	# Critical Mass's third-crit trips, counted here and PAID AFTER the
	# strike loop (Batch AT). It must not pay inside the loop: granting
	# Resonance mid-cast would let the compounding curve read the new stack
	# count on the very hit that earned it — the ordering trap AG fixed for
	# Detonation and AR for Pressure Cooker, arriving through a third door.
	var crit_mass_trips := 0
	# LI — the cast's two spends are the shared door's (`_blow_exhort`, `_blow_opening`): spent once a
	# cast, here for a strike and at the first blow for a `special` (`_special_raw`).
	var exhort_mult := _blow_exhort(attacker, ab, is_counter)
	var opening_mult := _blow_opening(attacker, ab, is_counter)
	# **BATCH FK — THE BOUND IS LIVE NOW, AND THE RUNE OF THE BUTCHER'S BILL
	# IS THE ONLY THING THAT MOVES IT MID-CAST.** `for hit_i in total_hits`
	# evaluates the range ONCE, so a strike added from inside the body — the
	# Butcher's Bill adds one when a Bleed lands — would have been counted
	# and never run. Berserk expands `total_hits` BEFORE the loop and needs
	# none of this; the Butcher's Bill cannot, because whether a bleed landed
	# is not known until the roll inside.
	#
	# **IT IS THE SAME LOOP.** `hit_i` runs 0..total_hits-1 exactly as it
	# did, the increment is at the TOP so a `continue` would still advance
	# (there are none at this level today), every `break` in the body means
	# what it meant, and `hit_i == total_hits - 1` at the crit site now reads
	# "the last hit INCLUDING an added one", which is the correct reading of
	# a strike that really is last.
	# The Butcher's Bill's per-cast latch (see its clause at the bleed site).
	var butchers_paid := false
	var hit_i := -1
	ctx.attacker = attacker
	ctx.strike_targets = strike_targets
	ctx.total_hits = total_hits
	ctx.seek_bodies = seek_bodies
	ctx.seek_from = seek_from
	ctx.calib_missing = calib_missing
	ctx.total_dealt = total_dealt
	ctx.kj_braced = kj_braced
	ctx.enemies_struck = enemies_struck
	ctx.struck_before = struck_before
	ctx._spread_struck = _spread_struck
	ctx.any_crit = any_crit
	ctx.pity_landed = pity_landed
	ctx.pity_crit = pity_crit
	ctx.crit_mass_trips = crit_mass_trips
	ctx.exhort_mult = exhort_mult
	ctx.opening_mult = opening_mult
	ctx.butchers_paid = butchers_paid
	ctx.hit_i = hit_i


# REFACTOR battle-resolve — `_resolve`'s STAGE 7 OF 11, in the order the cast runs: THE STRIKE LOOP: every strike of the
# blow, one pass a strike. Its lines moved from `_resolve` unchanged, one tab shallower (they stood in the strike's
# `else:`); the locals it shares with another stage arrive from `ctx` and leave through it (`ResolveCtx`, battle.gd, one
# a call).
func _resolve_strike_loop(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var is_counter: bool = ctx.is_counter
	var def_perfect: bool = ctx.def_perfect
	var hf_clarity_mult: float = ctx.hf_clarity_mult
	var hf_profligate_mult: float = ctx.hf_profligate_mult
	var io_paid: int = ctx.io_paid
	var bo_dump: bool = ctx.bo_dump
	var bo_spent: int = ctx.bo_spent
	var od_n: int = ctx.od_n
	var dmg_mult: float = ctx.dmg_mult
	var pr_mult: float = ctx.pr_mult
	var is_perfect: bool = ctx.is_perfect
	var grade_tag: String = ctx.grade_tag
	var strike_targets: Array = ctx.strike_targets
	var total_hits: int = ctx.total_hits
	var seek_bodies: Array = ctx.seek_bodies
	var seek_from: int = ctx.seek_from
	var total_dealt: int = ctx.total_dealt
	var kj_braced: Array = ctx.kj_braced
	var enemies_struck: int = ctx.enemies_struck
	var struck_before: BattleUnit = ctx.struck_before
	var _spread_struck: Dictionary = ctx._spread_struck
	var any_crit: bool = ctx.any_crit
	var pity_landed: bool = ctx.pity_landed
	var pity_crit: bool = ctx.pity_crit
	var crit_mass_trips: int = ctx.crit_mass_trips
	var exhort_mult: float = ctx.exhort_mult
	var opening_mult: float = ctx.opening_mult
	var butchers_paid: bool = ctx.butchers_paid
	var hit_i: int = ctx.hit_i
	while true:
		hit_i += 1
		if hit_i >= total_hits:
			break
		var strike_target: BattleUnit
		if ab.random_hits > 0:
			# Each shard picks a fresh living target at launch time.
			var live_pool: Array = enemies.filter(func(t): return _pickable(t)) \
				if attacker.is_hero else _fm_aimable(_hero_side())
			if live_pool.is_empty():
				break
			# Arcane Barrage hounds the weakest: every bolt picks among the
			# (up to) 3 living enemies with the lowest health.
			if ab.display_name == "Arcane Barrage" and live_pool.size() > 3:
				live_pool.sort_custom(func(a, b): return a.hp < b.hp)
				live_pool = live_pool.slice(0, 3)
			# Batch AH — the two scatter perfects buy AIM, not volume:
			# Firestorm spreads its bolts evenly across the living, and
			# Arcane Barrage never strikes the same enemy twice while an
			# unstruck one still stands. One mechanic, two framings: deal
			# the pool round-robin, refilling only once it empties.
			if is_perfect and not is_counter \
					and ab.display_name in ["Firestorm", "Arcane Barrage"]:
				var fresh: Array = live_pool.filter(
					func(t): return not _spread_struck.has(t))
				if fresh.is_empty():
					_spread_struck.clear()
					fresh = live_pool
				live_pool = fresh
			# Arcane Explosion: the two blasts land on DISTINCT enemies
			# whenever two still stand.
			if ab.display_name == "Arcane Explosion" and hit_i > 0 \
					and live_pool.size() > 1 and struck_before != null:
				live_pool = live_pool.filter(func(t): return t != struck_before)
			strike_target = live_pool.pick_random()
			_spread_struck[strike_target] = true
			struck_before = strike_target
		elif ab.multi_hits > 0 and hit_i >= seek_from and not seek_bodies.is_empty():
			# BATCH HF — a Seeking Missile: the weakened enemy it was counted
			# for, else the target, else nobody (the header above the loop).
			strike_target = seek_bodies[hit_i - seek_from]
			if strike_target.dead:
				strike_target = target
			if strike_target.dead:
				continue
		elif ab.multi_hits > 0:
			# Repeated strikes on the chosen target; stop if it falls.
			strike_target = target
			if strike_target.dead:
				# BATCH HF — unless Seeking Missiles still has missiles to fly:
				# the volley's own are spent on a fallen target and the seekers
				# go on to theirs.
				if not seek_bodies.is_empty() and hit_i < seek_from:
					hit_i = seek_from - 1
					continue
				break
		else:
			strike_target = strike_targets[hit_i]
			if strike_target.dead:
				continue
		# Multi-hit attacks roll miss/parry per strike: a blocked or missed
		# hit never stops the follow-up strikes.
		#
		# BATCH BR §1 — MIRROR IMAGE SPENDS ONE IMAGE PER HIT HERE, AND THE
		# GATE IS `multi_hits` ALONE. That is §1's rule (charges count HITS,
		# not casts) applied retroactively to BQ's card, and the narrow gate
		# is what keeps the card's own promise true: a multi-hit ability is
		# repeated strikes on ONE target, i.e. single-target, while an area
		# attack, a random scatter and a chosen pair are not and still spend
		# nothing. Short-circuit order matches the single-target branch —
		# the image is spent BEFORE the dice, so none is burnt on a blow
		# that would have missed anyway.
		#
		# REPORTED: this changes NOTHING IN PLAY TODAY. No enemy in
		# enemies.json carries a `multi_hits` or `random_hits` ability (they
		# have `aoe` and single strikes only) and heroes do not attack the
		# Mage, so the branch is unreachable — it is the rule made TRUE
		# rather than a behaviour change, and the day an enemy gains a
		# multi-hit blow it is already right.
		if not is_counter and (od_n > 0 or ab.multi_hits > 0 or ab.random_hits > 0
				or ab.choose_two or ab.choose_three):
			if (ab.multi_hits > 0 and _mirror_dodge(attacker, strike_target)) \
					or randf() < _miss_chance(attacker, strike_target):
				_volley_arrow(attacker, strike_target, false)
				_stat("attacks")
				_stat("attack_miss")
				_sfx("miss")
				strike_target.float_text("MISS", Color(0.75, 0.75, 0.75))
				_log("%s: %s on %s — MISS" % [attacker.unit_name, ab.display_name,
					strike_target.unit_name], "#909090")
				await _wait(0.45)
				await _try_opportunist(strike_target, attacker)
				_dmg_frame(attacker, ab.display_name)
				if attacker.dead:
					break
				continue
		# BATCH IC §1b — THE VOW IS ASKED ONCE A STRIKE, HERE, ABOVE THE COMPUTATION, under
		# the frame that credits this blow (the attacker's: `_resolve` sets it and every
		# site below that borrows it puts it back before the door). A blow it silences is a
		# zero blow from the one branch above the credit down — the credit, `total_dealt`,
		# the Ruin leech, the door, the float and the line all read the blow that landed —
		# so no reader below asks late. A site inside the swing that deals under another
		# frame (a retaliation, the ground's reflect) asks for itself (HY §1c).
		var silenced := _vow_silences(strike_target)
		# BATCH HF — GRUDGE'S FOE IS WHOEVER'S BLOW LAST REACHED HIM, recorded
		# at the door Opening and Momentum read "an enemy struck him" off — the
		# blow-met line just below, past both miss rolls and above the Block roll
		# — so a blocked or parried blow names its enemy and a miss does not. It
		# stands ABOVE that line's comment rather than between the call and the
		# Block roll, which `check_ft` §6c holds adjacent.
		if strike_target.is_hero and not attacker.is_hero \
				and strike_target.rune_grudge_struck > 0.0 \
				and strike_target.grudge_foe != attacker:
			strike_target.grudge_foe = attacker
			_log("   → Rune: Grudge — %s now holds a grudge against %s" % [
				strike_target.unit_name, attacker.unit_name], "#e0a050")
		# feat/avenger-core — PAYBACK, laid here for the same reasons, above every answer the blow can draw.
		if not attacker.is_hero:
			_avenger_mark(attacker, strike_target, ab, is_counter)
		# feat/butcher-core — and whether it opens a wound, read before the hit adds to one.
		var wound_opens := _wound_opens(attacker, ab, strike_target, is_counter)
		# BATCH FV §1 — MOMENTUM'S TAKEN HALF, SECOND DOOR: A BLOW MET. Every
		# blow past the miss rolls reaches this line and no missed blow does —
		# the single-target miss is the branch above this loop and the per-hit
		# miss `continue`s just above — so a blow the Block roll below stops, a
		# parry turns or a barrier eats whole is booked HERE, where the health
		# door in `unit._report_taken` cannot see it. It sits ABOVE the Block
		# roll because a blocked blow `continue`s out of this iteration.
		strike_target.note_blow_met()
		# BATCH KJ — FLANK's RECORD: a body of the warband that reaches a hero is booked on it until the hero's next turn.
		if not attacker.is_hero and strike_target.is_hero:
			_kj_note_struck(strike_target, attacker)
		# feat/event-duel — the Oakbound Knight's Essence stops the blow whole, as a Block does (`_essence_negate`).
		if await _essence_negate(attacker, strike_target, ab, is_counter):
			if attacker.dead:
				break
			continue
		# Block: negates 100% of the hit — damage, Break damage, and on-hit
		# effects. Sources (logged): Interpose charges (guaranteed), the
		# base Block stat, or Heavy Plating. Broken units cannot Block.
		if not is_counter and not strike_target.broken and not strike_target.dead \
				and not strike_target.is_companion:
			var block_source := ""
			# BATCH BP: resolved OUTSIDE the roll because the credit block
			# below needs it too — a Covering Guard block is the Warden's
			# work and has to book to him, exactly as an Interpose-covered
			# ally's block already does.
			var cg_warden := _covering_warden(strike_target)
			var charges := strike_target.get_status("shield_charges")
			if not charges.is_empty() and int(charges.get("power", 0)) > 0:
				block_source = "Interpose"
				charges["power"] = int(charges["power"]) - 1
				var charges_left := int(charges["power"])
				if charges_left <= 0:
					strike_target.remove_status("shield_charges")
				else:
					# The chip counts down the blocks still owed.
					strike_target.update_status("shield_charges",
						"IP%d" % charges_left,
						"Interpose: the next %d attack(s) against\nthis unit are BLOCKED (one charge each)." % charges_left)
			else:
				# One roll, attributed to whichever slice it landed in.
				# Heavy Plating v2: the passive's 15% plus the pity ramp —
				# +8% per unblocked hit, so blocks arrive on a cadence
				# instead of whenever the dice feel like it. Shieldwall
				# (Batch AB) and Bulwark Line (Batch AL) ride the SAME slice
				# on purpose: they raise the Block roll instead of bypassing
				# it, so the blocks they buy are real Block. Batch BP moved
				# the arithmetic into `_plating_slice` so Covering Guard
				# below cannot read a different number from this roll.
				var plating := _plating_slice(strike_target)
				var plate_label := "Heavy Plating"
				# Heavy Plating is the Warden's own passive, so on an ALLY
				# the Split Shield's share is the only thing in the slice —
				# hence its own label, which also keeps Tenacity and Rally
				# (they test for "Heavy Plating") from firing off a
				# teammate's block.
				if strike_target.has_status("bulwark_line") \
						and not strike_target.has_engine("heavy_plating"):
					plate_label = "Split Shield"
				# BATCH BP — COVERING GUARD. A THIRD SLICE, WITH THE WARDEN'S
				# LIVE BLOCK CHANCE IN IT. This is not redirection: nothing
				# moves to him, the blow simply stops — which is what Block
				# does and what nothing else in the game does. Read live
				# (`_live_block_chance`), so Shieldwall, Heavy Plating's
				# climb and the Split Shield's share all feed a ward laid turns ago.
				# ITS OWN LABEL for the same reason the Split Shield's share has one:
				# Tenacity and Rally must not fire off a covered ally's
				# block, and the log has to name what actually stopped it.
				var cover := 0.0
				if cg_warden != null:
					cover = _live_block_chance(cg_warden)
				var block_roll := randf()
				# BATCH EZ §2 — BARED PLATE. He can no longer Block, and it
				# is written as a REFUSAL OF THE ROLL rather than as a zeroed
				# `block_chance`, because the slice is assembled from four
				# sources (base, the passive's 15%, its climb, and both
				# stances) and zeroing one of them would leave Shieldwall
				# still buying blocks off a Warden whose card says he has
				# none. **THE COVERING GUARD SLICE IS DELIBERATELY LEFT
				# STANDING**: that third slice is another Warden's Block
				# chance doing its job on this body, and it is not his.
				# **BATCH HE §1 — THE PRICE ASKS HEAVY PLATING (ruled)**, as
				# the payout does: the rune is that engine's holder's at
				# every door and sits out without it (GX), and GW §3's
				# ruling is that no engine means no cost and no payout.
				var bared: bool = strike_target.rune_no_block > 0 \
					and strike_target.has_engine("heavy_plating")
				if bared:
					plating = 0.0
				if not bared and block_roll < strike_target.block_chance:
					block_source = "base Block"
				elif not bared and block_roll < strike_target.block_chance + plating:
					block_source = plate_label
				elif block_roll < (0.0 if bared else strike_target.block_chance) \
						+ plating + cover:
					block_source = "Covering Guard"
			if block_source != "":
				_volley_arrow(attacker, strike_target, false)
				_stat("attacks")
				_stat("attack_block")
				# BJ §3a: a landed BLOCK is the Warden's signature moment —
				# the identity Tenacity and Rally feed on. His own blocks
				# only; an Interpose-covered ally's block is his work too
				# and is credited to him below, so it books here as well.
				# BATCH BP: a Covering Guard block is his Block chance doing
				# his job on another body, so it books here for the same
				# reason an Interpose-covered ally's block does.
				if strike_target.has_engine("heavy_plating") \
						or (block_source == "Interpose"
						and String(charges.get("src_name", "")) != "") \
						or block_source == "Covering Guard":
					_sig("heavy_plating")
				# Batch W: what the blocked swing would have carried — the
				# nominal hit through the blocker's armor (variance, crits
				# and riders can't be known for a hit never rolled).
				# Interpose charges credit their stamped caster, so a
				# covered ally's block is the Warden's work. Batch AB:
				# Shieldwall is no longer its own mitigation site — the
				# stance's blocks land in this roll and are credited to
				# the blocker below. Counted once, never lost.
				if strike_target.is_hero and ab.damage > 0:
					var pv_owner := ""
					if block_source == "Interpose":
						pv_owner = String(charges.get("src_name", ""))
					elif block_source == "Covering Guard" and cg_warden != null:
						pv_owner = cg_warden.unit_name
					if pv_owner == "":
						pv_owner = strike_target.unit_name
					_prev(pv_owner, ab.damage * 0.01 * attacker.attack
						* (1.0 - strike_target.effective_armor()))
					# BATCH GO — A BLOCK KEEPS THE WHOLE BLOW OFF A BASTION, so it
					# banks the nominal blow BEFORE his armor (the armor's share is
					# kept off him too). Batch W's idiom otherwise: variance, crits
					# and riders cannot be known for a blow that was never rolled.
					if strike_target.has_engine("redoubt"):
						strike_target.redoubt_bank += ab.damage * 0.01 * attacker.attack
						strike_target.refresh_bars()
				# BATCH IR §1f — A BOW USER's BLOCKED SHOT PLAYS ITS OWN SOUND, which the
				# header of `_uses_bow` has promised since the three bow samples were
				# loaded: an arrow stopped on a shield, never a parry's ring. One
				# `_sfx` call either way, so the dice spent are the same.
				_sfx(_block_sfx(attacker), -4.0, 1.0 if _uses_bow(attacker) else 0.6)
				strike_target.float_text("BLOCK", Color(0.75, 0.8, 0.95))
				_log("%s BLOCKS %s's %s (%s)" % [strike_target.unit_name,
					attacker.unit_name, ab.display_name, block_source], "#8c9cc8")
				_mirror_guard_return(strike_target, attacker, ab, "block")
				# Any Block resets the Heavy Plating climb (the chip follows).
				#
				# BATCH CI — ANVIL AND RECOMPENSE ARE BOTH DECIDED HERE, AND THEY
				# ACTIVELY FIGHT EACH OTHER, WHICH IS INTENDED (§2). Anvil REFUSES
				# the reset; Recompense is PAID BY it. A Warden holding both gets
				# nothing from the second while the first is up — and that falls out
				# of the ordering rather than being a carve-out anybody has to
				# remember: with no reset there is nothing to pay for. THEY ARE TWO
				# ANSWERS TO THE SAME CRUELTY, NOT A STACK, and both cards say so on
				# their own text rather than leaving a player to discover it.
				if strike_target.has_engine("heavy_plating") \
						and strike_target.plating_bonus > 0.0:
					if strike_target.has_status("anvil"):
						_log("   → Anvil: the climb HOLDS at +%d%% — a block no longer resets it" % \
							int(round(strike_target.plating_bonus * 100.0)), "#8c9cc8")
					else:
						# READ BEFORE THE RESET, in percentage POINTS, which is the
						# unit the card advertises: "a reset from +32% pays 32 Rage".
						# After the write it would always be zero, which is the class
						# of mistake that reads exactly like the card doing nothing.
						var rc_points := int(round(strike_target.plating_bonus * 100.0))
						# BATCH EZ §2 — THE STANDING WALL HALVES INSTEAD OF
						# CLEARING. It sits INSIDE the Anvil `else`, not
						# beside it, and that is the whole ordering: Anvil
						# already refuses the reset entirely, so a Warden
						# holding both is not paid twice — the stronger
						# effect simply wins and the rune quietly does
						# nothing while the status stands. That is the Anvil
						# / Recompense shape this file already accepts.
						#
						# **RECOMPENSE IS PAID ON WHAT WAS ACTUALLY LOST**,
						# which is why `rc_points` is recomputed below rather
						# than left reading the pre-reset meter: a half reset
						# from +32% pays 16 Rage, not 32. Paying the full
						# meter for half a loss is the reading that makes the
						# pair strictly better than either.
						if strike_target.rune_standing_wall > 0:
							strike_target.plating_bonus *= 0.5
							rc_points -= int(round(
								strike_target.plating_bonus * 100.0))
						else:
							strike_target.plating_bonus = 0.0
						strike_target.refresh_bars()
						if strike_target.rune_standing_wall > 0:
							_log("   → Standing Wall: the climb HALVES to +%d%% rather than resetting" % \
								int(round(strike_target.plating_bonus * 100.0)),
								"#8c9cc8")
						else:
							_log("   → Heavy Plating: the climbing bonus resets", "#8c9cc8")
						if strike_target.has_status("recompense") and rc_points > 0 \
								and strike_target.max_resource > 0:
							var rc_before := strike_target.resource
							strike_target.resource = mini(strike_target.resource + rc_points,
								strike_target.max_resource)
							var rc_paid := strike_target.resource - rc_before
							strike_target.refresh_bars()
							strike_target.float_text("+%d %s" % [rc_paid,
								strike_target.resource_name], Color(1.0, 0.5, 0.4))
							# THE LOG NAMES THE BLOCKER'S OWN RESOURCE rather than a
							# hardcoded "Rage" (BU's Fortified Spirit lesson, and BW's
							# Reckless Abandon through the same door) — `DOD_SIM_ABILITIES`
							# hands every card to every hero, so a Cryomancer holding this
							# would otherwise be told he gained Rage.
							_log("   → Recompense: the %d points lost pay %s %d %s" % [
								rc_points, strike_target.unit_name, rc_paid,
								strike_target.resource_name], "#e0c060")
				# Unkillable: blocking mends the Warden — 8%/rank of the
				# pool he brought INTO the battle, not the one Tenacity
				# grows during it. Both talents trigger on the same Heavy
				# Plating block, so reading live max_hp made every block
				# enlarge the pool the next block healed from: a runaway
				# that reached ~127,000 max HP and 7,607 per mend, and a
				# battle neither side could ever end (Batch W, 08-02).
				# Same "true max" idiom the end-of-battle save sync uses.
				if strike_target.unkillable_ranks > 0:
					var unkill_base: int = strike_target.max_hp \
						- strike_target.tenacity_hp_gained
					var mend := maxi(int(unkill_base * 0.08
						* strike_target.unkillable_ranks), 1)
					strike_target.heal_amount(mend)
					strike_target.float_text("+%d" % mend, Color(0.4, 0.9, 0.45))
					_log("   → Talent: Unkillable — %s mends %d" % [
						strike_target.unit_name, mend], "#b0a8e0")
				# Richocet: the shield answer can ring the attacker's skull.
				if strike_target.ricochet_ranks > 0 and not attacker.dead \
						and randf() < 0.35 * strike_target.ricochet_ranks:
					_log("   → Talent: Richocet — the block staggers %s" % \
						attacker.unit_name, "#b0a8e0")
					_apply_status(attacker, "stunned", 1, 0, 0, strike_target)
				# Battered Not Broken: a Broken unit cannot Block at all,
				# so blocking works to hold that fate off.
				if strike_target.battered_ranks > 0 and strike_target.pressure > 0:
					var bnb := mini(30 * strike_target.battered_ranks,
						strike_target.pressure)
					strike_target.pressure -= bnb
					strike_target.refresh_bars()
					_log("   → Talent: Battered Not Broken — the block shrugs off %d Break" % bnb,
						"#b0a8e0")
				# Bruising Guard: the shield answers in Break damage — on
				# the most-attacked hero, a quiet party-wide Break engine.
				if strike_target.bruising_ranks > 0 and not attacker.dead \
						and not attacker.is_hero:
					var bg_bd := 30 * strike_target.bruising_ranks
					attacker.take_hit(0, bg_bd)
					_stat_bd(strike_target, bg_bd)
					attacker.float_text("+%d BD" % bg_bd, Color(0.8, 0.5, 1.0))
					_log("   → Talent: Bruising Guard — the block deals %d Break damage to %s" % [
						bg_bd, attacker.unit_name], "#b0a8e0")
				# BATCH BW — AEGIS WALL. **IT PAYS ON A BLOCK, NOT ON A HIT
				# TAKEN**, and that is the clause that could silently be
				# built wrong: this branch is only reached when the attack
				# was NEGATED, so a blow that got through pays nothing.
				# Sitting inside the block branch is what makes that true
				# rather than a condition anybody has to remember.
				#
				# **IT READS `max_hp` LIVE**, so Heavy Plating's climb and
				# every +15 Tenacity has added while the wall stands feed a
				# wall raised turns earlier — Covering Guard's own rule.
				# The Unkillable runaway two blocks below is the reason to
				# say this out loud AND the reason it is safe here: that one
				# was a permanent self-heal that made him unkillable, so
				# blocks accumulated without end; this is a 3-turn window on
				# a 5-turn cooldown that heals the PARTY.
				#
				# It fires off ANY block he makes, whatever the source —
				# Interpose's guaranteed charges included — because the card
				# says "every attack you block" and a source test would make
				# Interpose and Aegis Wall quietly refuse to combine.
				if strike_target.has_status("aegis_wall"):
					var aw_heal := maxi(int(round(
						strike_target.max_hp * AEGIS_WALL_PCT)), 1)
					var aw_n := 0
					for aw_h in heroes:
						if aw_h.dead:
							continue
						aw_h.heal_amount(aw_heal)
						_stat_heal(strike_target, aw_heal, aw_h)
						aw_h.float_text("+%d" % aw_heal, Color(0.7, 0.85, 0.95))
						aw_n += 1
					_log("   → Aegis Wall: the block mends %d %s for %d each (%d%% of his %d maximum)" % [
						aw_n, "hero" if aw_n == 1 else "heroes", aw_heal,
						int(round(AEGIS_WALL_PCT * 100.0)),
						strike_target.max_hp], "#8c9cc8")
				# BATCH CI — TURN THE BLADE. **IT PAYS ON A BLOCK, NOT ON A HIT
				# TAKEN**, and sitting inside this branch is what makes that true
				# rather than a condition somebody has to remember — Aegis Wall's own
				# argument, one card along. It fires off ANY block he makes, whatever
				# the source, for Aegis Wall's reason as well: the card says "every
				# attack you block", and a source test would make Interpose and this
				# quietly refuse to combine.
				#
				# THE NUMBER IT SCALES ON IS THE ONE BATCH W ALREADY DEFINED FOR
				# EXACTLY THIS QUESTION: the nominal blow through the blocker's armor,
				# i.e. "what the blocked swing would have carried". It cannot come from
				# `final` — the block zeroed that — and variance, crits and riders
				# cannot be known for a hit that was never rolled. The identical
				# expression is computed above for the prevented-damage ledger; it is
				# recomputed rather than shared because THAT one is gated on the
				# blocker being a HERO, and this pays whoever blocked.
				#
				# **IT IS BREAK RATHER THAN DAMAGE AND THAT IS THE CROSS-ROSTER POINT
				# (§2)**: this makes THREE specs across three classes generating Break
				# that the Occultist's BREAKING DARKNESS amplifies — the Warden here,
				# the Sharpshooter's FAULT LINE and the Occultist himself. Bruising
				# Guard pays flat Break on this same trigger and the two simply ADD;
				# neither is folded into the other, because one is a talent's number
				# and one is a card's.
				if strike_target.has_status("turn_the_blade") \
						and not attacker.dead and not attacker.is_hero \
						and ab.damage > 0:
					var tb_negated := ab.damage * 0.01 * attacker.attack \
						* (1.0 - strike_target.effective_armor())
					var tb_bd := maxi(int(round(tb_negated * TURN_THE_BLADE_SHARE)), 1)
					var tb_res: Dictionary = attacker.take_hit(0, tb_bd)
					_stat_bd(strike_target, tb_bd)
					attacker.float_text("+%d BD" % int(tb_res["bd"]),
						Color(0.8, 0.35, 1.0))
					_log("   → Turn the Blade: the block turns %d Break damage back onto %s" % [
						int(tb_res["bd"]), attacker.unit_name], "#c890f0")
					if tb_res["broke"]:
						_stat("breaks_on_enemies")
						_sfx("break", -3.0)
						_message("%s BREAKS!" % attacker.unit_name)
						_log("!! %s BREAKS" % attacker.unit_name, "#c070e0")
						await _break_impact()
				# Tenacity / Rally feed on Heavy Plating blocks alone.
				if block_source == "Heavy Plating":
					if strike_target.tenacity > 0:
						strike_target.max_hp += 15
						strike_target.tenacity_hp_gained += 15
						strike_target.refresh_bars()
						strike_target.float_text("+15 Max HP", Color(0.55, 0.9, 0.6))
						_log("   → Talent: Tenacity — %s toughens (+15 max HP)" % \
							strike_target.unit_name, "#b0a8e0")
					if strike_target.rally > 0:
						var rinfo: Array = STATUS_INFO["rally_heal"]
						# BATCH DK §1 — `_hero_side()`, SO THE BEAST IS RALLIED TOO.
						# The card says "every ALLY" and this walked bare `heroes`,
						# which holds none (DJ §1). +30% healing RECEIVED is a thing
						# a beast plainly takes: `heal_amount` reads `rally_heal` on
						# whoever holds it and asks nothing about what they are.
						# Measured on a beast: a 1000 heal became 1300.
						#
						# `dead` IS EXCLUDED, and `_hero_side()` is the name of that
						# decision rather than a fifth hand-rolled copy of it. The
						# guard was already here (`if not h.dead`); it is kept, not
						# dropped, because a corpse receives no healing to deepen.
						# HARVEST IS THE OPPOSITE CASE AND SPELLS ITS UNION OUT: it
						# asks who OPENED a wound, and a hero who has since fallen
						# still opened it. A site that asks who RECEIVES an effect
						# takes the living; a site that asks who DID something takes
						# the union. Both are `heroes + companions`; only one filters.
						for h in _hero_side():
							h.add_status("rally_heal", rinfo[0], rinfo[1],
								rinfo[2], 3, rinfo[3])
						_log("   → Talent: Rally — every ally is Rallied (+30%% healing, %s)" % _laid_words(attacker, 3),
							"#b0a8e0")
				await _wait(0.4)
				# Vengeful Guardian (capstone): the FIRST block each turn
				# is answered with a free Crushing Blow (the full ability —
				# Sundering and Elemental Weakness riders included).
				if strike_target.vengeful_guardian > 0 \
						and strike_target.vengeful_ready \
						and _pickable(attacker) and not attacker.is_hero:
					var vg_cb := _find_ability(strike_target, "Crushing Blow")
					if vg_cb != null:
						strike_target.vengeful_ready = false
						strike_target.float_text("VENGEFUL GUARDIAN",
							Color(0.4, 0.9, 1.0))
						_log("Capstone: Vengeful Guardian — %s answers the block with Crushing Blow" % \
							strike_target.unit_name, "#50c8e0")
						await _wait(0.4)
						await _resolve(strike_target, _free_copy(vg_cb),
							attacker, "good", true)
						_dmg_frame(attacker, ab.display_name)
						if attacker.dead:
							break
				continue
			elif strike_target.has_engine("heavy_plating") \
					and strike_target.plating_bonus < 0.40:
				# The hit got through — the plating learns: +8% Block per
				# unblocked attack (cap +40%). Bad-luck protection, not
				# choice: the on-block talents are guaranteed to fire on a
				# dependable cadence. The chip shows the live total.
				# Plate Discipline steepens the climb (+12%/rank), taking
				# the ramp to its +40% cap in two unblocked hits rather
				# than five.
				var wd_climb := 0.08 \
					+ 0.12 * strike_target.plate_discipline_ranks
				strike_target.plating_bonus = minf(
					strike_target.plating_bonus + wd_climb, 0.40)
				strike_target.refresh_bars()
				if strike_target.plate_discipline_ranks > 0:
					_log("   → Talent: Plate Discipline — the plating learns +%d%% per hit" % \
						int(round(wd_climb * 100.0)), "#b0a8e0")
				_log("   → Heavy Plating: %s's Block chance climbs to %d%%" % [
					strike_target.unit_name,
					int(round((strike_target.block_chance + 0.15
					+ strike_target.plating_bonus) * 100.0))], "#8c9cc8")
		# Parry: the strike still lands, but with 75% less damage and 75%
		# less Break damage. ONLY MELEE attacks can be parried — bows and
		# spells (is_ranged attackers) sail past the blade — unless the
		# defender knows Deflection. No automatic counter — that is the
		# separate Counter Attack effect. AoE cannot be parried; Broken
		# units cannot parry. The roll's source (reflexes / Sword
		# Mastery / Parry Up) is logged.
		var parry_source := ""
		if not is_counter and not ab.aoe \
				and (not attacker.is_ranged or strike_target.deflection > 0) \
				and not strike_target.broken \
				and not strike_target.dead and not strike_target.is_companion:
			parry_source = _roll_parry(strike_target)
		var parried := parry_source != ""
		# Untouchable: in the Defensive stance the parry is absolute —
		# the hit lands NOTHING (damage, floor-of-1, and BD all zeroed).
		# BATCH BP: a FEINT charge is absolute too, and for a reason of its
		# own — "its damage is dealt to the attacker INSTEAD" only reads as
		# a redirect if none of it also lands on him.
		var wall_parry: bool = parried \
			and ((strike_target.untouchable > 0
				and strike_target.stance == "defensive")
			or parry_source == "Feint")
		if parried:
			_stat("attack_parry")
			_sfx("parry", -4.0)
			strike_target.float_text("FEINT" if parry_source == "Feint" \
				else ("UNTOUCHABLE" if wall_parry else "PARRY"),
				Color(0.4, 0.9, 1.0))
			# BATCH BP — FEINT'S REFLECT. The charge is an ABSOLUTE parry
			# above, so the number cannot come from `final`, which is about
			# to be zeroed. It comes from the NOMINAL hit through his armor,
			# which is Batch W's own idiom for exactly this question ("what
			# the blocked swing would have carried" — variance, crits and
			# riders cannot be known for a hit that was never rolled). ONE
			# place, so it can never drift into reading a damage figure that
			# the parry itself deleted.
			_mirror_guard_return(strike_target, attacker, ab, "parry")
			if parry_source == "Feint" and ab.damage > 0 and not attacker.dead:
				var fr_dmg := maxi(int(round(ab.damage * 0.01 * attacker.attack
					* (1.0 - strike_target.effective_armor()))), 1)
				# BATCH HY §1c — THE RETURN IS THE FEINTER'S, so it deals under his
				# frame inside the attacker's swing, and the swing's frame comes
				# back after (GO's item: under the attacker's own frame the return
				# was self-inflicted by identity, and no rule engine saw it).
				var fr_was_src := _dmg_src
				var fr_was_label := _dmg_label
				var fr_was_name := _dmg_src_name
				_dmg_frame(strike_target, String(STATUS_INFO["feint_guard"][0]),
					strike_target.unit_name)
				if strike_target.is_hero:
					_prev(strike_target, float(fr_dmg))
					fr_dmg = _rootbound_precut(attacker, fr_dmg)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
					_stat("dmg_hero_" + _contrib_name(strike_target), fr_dmg)
				var fr_res: Dictionary = attacker.take_hit(fr_dmg, 0)
				attacker.float_text("-%d Feint" % fr_dmg, Color(0.45, 0.85, 1.0))
				_log("   → Feint: %s's own blow comes back on it for %d" % [
					attacker.unit_name, fr_dmg], "#7cc8f0")
				if fr_res.died:
					_stat("hero_deaths" if attacker.is_hero else "enemy_deaths")
					_sfx("death", -4.0)
					_message("%s falls!" % attacker.unit_name)
					_log("† %s dies" % attacker.unit_name, "#e05050")
					if not attacker.is_hero:
						_on_enemy_death(attacker)
				_dmg_frame(fr_was_src, fr_was_label, fr_was_name)
			# Deflection: only that talent lets a ranged attack be parried.
			if attacker.is_ranged:
				_log("   → Talent: Deflection — %s turns the shot aside" % \
					strike_target.unit_name, "#b0a8e0")
			# High Guard: a parry hardens the stance for 3 turns.
			if strike_target.high_guard > 0:
				_apply_status(strike_target, "high_guard", 3)
			# BATCH BW — BATTLE POISE. **PER PARRY, NOT PER TURN**, which is
			# what makes the Poise lane feed the other two: Riposte,
			# Deflection and Waiting Guard all raise how often he turns a
			# blade, and every one of those turns is now a turn off every
			# cooldown he holds.
			#
			# IT GOES THROUGH `_tick_cooldowns` — BQ's ONE implementation of
			# cooldown reduction, extracted from four hand-written copies —
			# rather than walking the dictionary a fifth time. The card is
			# SKIPPED from its own reduction the way Follow-Through skips
			# its ability: a defensive window that shortens its own recast
			# is a different (and unbounded) card.
			# BATCH CI — ANSWERING STEEL'S PAYOUT. **IT PAYS TEMPO AND NEVER
			# DAMAGE, WHICH IS THE WHOLE RULE (§3): THE RIPOSTE TALENT ALREADY
			# GRANTS A COUNTER-ATTACK ON PARRY AND THIS MUST NOT DUPLICATE IT.**
			# Riposte fires at its own site further down this same branch, so a
			# hero holding both gets the counter AND the tempo off one turned
			# blade, and the two stack cleanly — which is exactly what the card is
			# sold on. Nothing here touches damage.
			#
			# It fires off ANY parry, whatever produced it — a Waiting Guard, a
			# Feint charge, Sword Mastery, or its own slice — because the card says
			# "every attack you parry" and a source test would make it quietly
			# refuse to combine with the Poise lane it exists to serve.
			#
			# THE COOLDOWN HALF GOES THROUGH `_tick_cooldowns` (BQ's ONE
			# implementation of cooldown reduction) AND SKIPS ITSELF, for Battle
			# Poise's stated reason directly below: a defensive window that
			# shortens its own recast is a different and unbounded card. The two
			# cards are DELIBERATE STACKING PARTNERS rather than rivals — a single
			# parry held under both takes TWO turns off everything he holds.
			if strike_target.has_status("answering_steel"):
				if strike_target.max_resource > 0:
					var as_before := strike_target.resource
					strike_target.resource = mini(
						strike_target.resource + ANSWERING_RAGE,
						strike_target.max_resource)
					var as_paid := strike_target.resource - as_before
					if as_paid > 0:
						strike_target.refresh_bars()
						strike_target.float_text("+%d %s" % [as_paid,
							strike_target.resource_name], Color(1.0, 0.5, 0.4))
						_log("   → Answering Steel: the parry pays %s %d %s" % [
							strike_target.unit_name, as_paid,
							strike_target.resource_name], "#7cc8f0")
				var as_n := _tick_cooldowns(strike_target, ANSWERING_TICK,
					"Answering Steel")
				if as_n > 0:
					_log("   → Answering Steel: the parry takes a turn off %d cooldown%s" % [
						as_n, "" if as_n == 1 else "s"], "#7cc8f0")
			if strike_target.has_status("battle_poise"):
				var bp_n := _tick_cooldowns(strike_target, BATTLE_POISE_TICK,
					"Battle Poise")
				if bp_n > 0:
					_log("   → Battle Poise: the parry takes a turn off %d cooldown%s" % [
						bp_n, "" if bp_n == 1 else "s"], "#7cc8f0")
				# BATCH DR §3 — **THE DEFENSIVE GUARD FINALLY BUYS SOMETHING,
				# AND THAT IS WHAT ENDS DQ's FINDING 2.** The tick above is a
				# strict subset of ANSWERING STEEL's payload, so until this
				# line existed there was no board on which Battle Poise was
				# the better pick and the standing rule in `classes.gd` was
				# simply not being enforced. Answering Steel cannot have this
				# clause: it has no stance requirement to reward.
				#
				# **IT IS THE PIVOT AND NOT THE ABILITY** — `_swordmaster_switch`,
				# the one implementation of "flip it, restamp the chip, pay
				# Pivot". Guard Change's OWN payload (15 BD to the enemy
				# nearest Breaking, SUNDER GUARD's 40 BD to EVERY enemy, NO
				# QUARTER, the parry perfect) stays on that card, for the
				# reason `_swordmaster_switch`'s own header gives: those are
				# on its card and on no other. A Defensive Swordmaster
				# holding Sunder Guard and parrying twice a turn would
				# otherwise land 80 free Break damage across the field every
				# turn, which is a different and much larger card.
				#
				# **`_ability_usable` IS THE DOOR AND IT IS ASKED ABOUT THE
				# REAL ABILITY**, not re-implemented here. That one call is
				# what makes three separate promises true at once and keeps
				# them from ever disagreeing: FORMLESS refuses the pivot
				# (there is no stance to change), Guard Change's OWN 1-turn
				# cooldown is respected — the core card's comment says that
				# cooldown is what "stops spam", and a free pivot ignoring it
				# would delete the sentence — and its cost is checked even
				# though it is zero today.
				#
				# **AND IT STARTS THAT COOLDOWN.** Respecting a cooldown a
				# use does not pay into is respecting it exactly once.
				#
				# ONCE A TURN, and the flag is per-HIS-turn (cleared in
				# `_player_turn`) rather than per parry: a Waiting Guard
				# build parries on demand, and one free pivot a turn is the
				# clause the designer priced.
				#
				# THE PIVOT IS NOT FREE OF CONSEQUENCE: `_swordmaster_switch`
				# throws away DISCIPLINE'S ACCUMULATION. A Discipline build
				# wants this refused and gets that by not holding the card.
				if not strike_target.poise_pivot_used:
					var bp_gc := _find_ability(strike_target, "Guard Change")
					if bp_gc != null and _ability_usable(strike_target, bp_gc):
						strike_target.poise_pivot_used = true
						strike_target.start_cooldown(bp_gc)
						_log("   → Battle Poise: the parry buys a free GUARD CHANGE — no action spent",
							"#7cc8f0")
						_swordmaster_switch(strike_target)
		# Pommel Strike carries its own keen crit base (`POMMEL_STRIKE_CRIT`). A Broken target gives no crit chance since
		# feat/shared-mechanics (*Broken no longer gives +25% crit chance*, the designer's, 21 Dec).
		var crit_chance := (POMMEL_STRIKE_CRIT if ab.display_name == "Pommel Strike" else CRIT_CHANCE)
		# RUNAWAY RESONANCE, CLAUSE 3: +1% crit per stack, LINEAR and
		# deliberately so — one stable term a player can hold in their head
		# beside two that compound. The Rune of the Wide Current is the only
		# thing that deepens it now (arcane_mastery_ranks is rune-only).
		if attacker.second_resource_name == "Resonance":
			crit_chance += (0.01 + 0.01 * attacker.arcane_mastery_ranks) \
				* attacker.second_resource
		crit_chance += attacker.crit_bonus
		# BATCH LP §6 — PALE PREY (Hunter): the bled-white body is open to a crit — while someone here builds Bleed.
		if attacker.rune_pale_prey > 0 and strike_target.has_status("blood_loss") and _mech_builds.has("bleed"):
			crit_chance += 0.01 * attacker.rune_pale_prey
		# BATCH LV — HUNT BY FIRELIGHT (Hunter): a burning body is open to a crit, whoever lit it.
		if attacker.rune_hunt_by_firelight > 0 and strike_target.has_status("burn") and _mech_builds.has("burn"):
			crit_chance += 0.01 * attacker.rune_hunt_by_firelight
		# Pack Bond (Aguila): the eagle's eyes serve the whole party
		# (+10% crit, scaled by the bond tier — doubled/tripled/half).
		if attacker.is_hero and not attacker.is_companion:
			crit_chance += _party_crit_bonus()
		# Precision Strikes: exploits the opening Pommel Strike makes.
		# BATCH DO re-pointed it off Dazed / Crippled / Exposed, none of
		# which the Swordmaster can guarantee, onto STUNNED — which his
		# PROTECTED CORE applies. The text moved with the read site.
		if attacker.precision_ranks > 0 and strike_target.has_status("stunned"):
			crit_chance += 0.20 * attacker.precision_ranks
		# Seasoned Fighter (talent node): sharpens Overpower. BATCH DO cut
		# the Lunge half with the clause — Lunge is a draft card now, so
		# naming it made a guaranteed node pay a drawn one.
		if attacker.blade_crit_ranks > 0 \
				and ab.display_name == "Overpower":
			crit_chance += 0.15 * attacker.blade_crit_ranks
		# Killing Edge: the Aggressive guard hunts the opening.
		if attacker.killing_edge_ranks > 0 and attacker.stance == "aggressive":
			crit_chance += 0.15 * attacker.killing_edge_ranks
		# Super Nova: Detonation crits harder into the ash.
		if attacker.supernova_ranks > 0 and ab.display_name == "Detonation":
			crit_chance += 0.03 * attacker.supernova_ranks
		# Brittle Ice (talent): a HELD target is easier to strike true, and
		# it is party-wide. ADDITIVE — percentage points.
		if _is_held(strike_target):
			crit_chance += 0.01 * _max_hero_rank("frostbite_ranks",
				"rune_frostbite_ranks")
		# Sweeping Strikes perfect: the second swing cuts truer.
		if is_perfect and ab.display_name == "Sweeping Strikes" and hit_i == 1:
			crit_chance += 0.25
		# Lethal Aim (Sharpshooter): Focus steadies the hand — +0.5% crit
		# per point, BUT ONLY AS FAR AS THE CONVERSION POINT (Batch AZ §1).
		# Past it the same half-percent a point buys critical MULTIPLIER
		# instead, in the crit block below: chance cannot pass 100%, force
		# can go on forever. Tunnel Vision commits wholly to the worked mark.
		if attacker.has_engine("lethal_aim") \
				and attacker.second_resource_name == "Focus":
			crit_chance += attacker.focus_crit_chance()
			if attacker.tunnel_vision > 0:
				crit_chance += 0.01 * attacker.tunnel_vision \
					* (1.0 if strike_target == attacker.last_attack_target else -1.0)
		# BATCH HB §4 — THE SHARPSHOOTER'S PITY METER, read into the SAME total
		# the roll spends, so EW's surplus sees it like every other term. It is
		# outside the Focus test above on purpose: it is the engine's and not
		# the meter's, and a target switch that empties Focus leaves it whole.
		if attacker.has_engine("lethal_aim"):
			crit_chance += attacker.crit_pity
		var is_crit := randf() < crit_chance
		# Ice Lance: always crits against Frozen targets.
		if ab.display_name == "Ice Lance" and strike_target.has_status("frozen"):
			is_crit = true
		# White Heat: against a Burn grown 5+ turns tall (4+ at rank 2)
		# Detonation cannot glance — the setup guarantees the payoff.
		if ab.display_name == "Detonation" and attacker.white_heat_ranks > 0 \
				and strike_target.has_status("burn") \
				and int(strike_target.get_status("burn").get("turns", 0)) \
				>= (4 if attacker.white_heat_ranks >= 2 else 5):
			is_crit = true
		# Execute perfect: the killing stroke cannot glance.
		if is_perfect and ab.display_name == "Execute":
			is_crit = true
		# BATCH BM §2 — WHETSTONE (Swordmaster, Blade row 8). Five crit
		# nodes in the lane and every one pays per HIT; this reads the
		# VOLUME of crits a whole fight produces and pays its depth.
		# Applied here, after every source of `is_crit` has spoken, so
		# every crit the lane manufactures counts.
		if is_crit and attacker.whetstone > 0:
			attacker.attack += attacker.whetstone
			attacker.float_text("+%d Atk" % attacker.whetstone,
				Color(0.9, 0.8, 0.4))
		# Triple Shot perfect (Batch AH): the crit lottery still rolls,
		# but one arrow is paid up front — the LAST one, so a crit the
		# volley already rolled is never spent covering the guarantee.
		if is_perfect and ab.display_name == "Triple Shot" \
				and hit_i == total_hits - 1 and not any_crit:
			is_crit = true
		# Held Breath: the promised shot cannot glance either.
		if attacker.has_status("held_breath") and ab.damage > 0 and not is_counter:
			is_crit = true
		any_crit = any_crit or is_crit
		# BATCH HB §4 — THE PITY METER READS `is_crit` HERE, BELOW EVERY SOURCE
		# OF IT, so a forced crit resets it like a rolled one. **BATCH HC §5 —
		# IT IS RECORDED HERE AND MOVED ONCE, AFTER THE LOOP**: the designer
		# ruled per CAST, so an area attack or a multi-hit climbs it once.
		if _pity_counts(attacker, ab, wall_parry):
			pity_landed = true
			pity_crit = pity_crit or is_crit
		# Ability damage is a PERCENT of the attacker's current Attack.
		# **BATCH JN §0.2 — BUT BOIL OVER's IS FLAT: the bar it poured out** (`bo_spent`, taken at
		# the price line) at `Classes.BOIL_OVER_DMG_PER_RAGE` a point, read through `Classes.rage_dump_damage`
		# and never scaled by Attack; it draws the one variance roll every strike draws, in the same place, and no other.
		var raw := (Classes.rage_dump_damage(bo_spent) if bo_dump else float(ab.damage) * 0.01 * attacker.attack) \
			* randf_range(_volley_floor(attacker, strike_target), 1.1) * dmg_mult
		# BATCH GO — REDOUBT BANKS WHAT IS KEPT OFF THE BODY IT IS HELD ON.
		# **BATCH HL §3 — ONLY WHAT IS BLOCKED, PARRIED OR ABSORBED (ruled).** GO
		# banked every mitigation site that books through `_prev` from this line
		# to the armor read, and armor and resistance at their own line; the
		# designer ruled the bank to the three a guard does: the BLOCK (banked at
		# the block roll above, the nominal blow), the PARRY (here), and a
		# BARRIER'S ABSORB (`_on_barrier_prevented`). Armor, resistance, a stance
		# and every other cut bank nothing. The victim is named for the parry
		# alone and cleared at the armor read, as it always was.
		_redoubt_victim = strike_target \
			if strike_target.is_hero and strike_target.has_engine("redoubt") else null
		if parried:
			var pv_was := raw
			raw *= 0.0 if wall_parry else 0.25
			if strike_target.is_hero:
				_prev(strike_target, pv_was - raw)
			if _redoubt_victim != null and pv_was > raw:
				_redoubt_victim.redoubt_bank += pv_was - raw
		if is_crit:
			# LETHAL AIM: x2 base and the Sharpshooter's +0.5 on top of it (HB
			# §4, so x2.5), Executioner's Eye deepens it, Consistent
			# Aim takes half a multiplier back in exchange for chance — and
			# EVERY POINT OF FOCUS PAST THE CONVERSION POINT ADDS 0.5% MORE
			# (Batch AZ §1): x3 at 200 Focus, x3.5 at 300, and it never stops
			# paying. ONE implementation, on BattleUnit, so this site, the
			# nameplate and the sim instrument cannot read different numbers.
			var crit_mult := 1.5
			if attacker.has_engine("lethal_aim"):
				crit_mult = attacker.lethal_crit_mult()
			# Piercing Ice: the lance drives deeper on a crit. ADDITIVE —
			# the counter is percentage POINTS of critical damage.
			if ab.display_name == "Ice Lance":
				crit_mult += 0.01 * attacker.piercing_ice_ranks
			# BATCH EW — EVERYTHING THE ASSEMBLY BOUGHT PAST A CERTAINTY, PAID
			# AS FORCE. `crit_chance` is the whole total: the base, Resonance,
			# `crit_bonus`, Aguila's party boon, Precision Strikes, Seasoned
			# Fighter, Killing Edge, Super Nova, Brittle Ice, the Sweeping
			# Strikes rider, a Broken target's 25% and Lethal Aim's own
			# sub-split Focus. **IT IS READ AFTER ASSEMBLY AND IT IS THE SAME
			# VALUE THE ROLL SPENT** — one variable, so the two can never
			# disagree. The five forced-crit riders above (Ice Lance into
			# Frozen, White Heat, Execute, Triple Shot, Held Breath) collect it
			# too, deliberately: the surplus is a property of what the attacker
			# assembled, not of how this particular crit was won.
			crit_mult += _crit_excess_mult(crit_chance)
			raw *= crit_mult
			# CRITICAL MASS — TWO CLAUSES, ONE STREAK. The NODE builds
			# Resonance on every third crit (critical_mass_stacks, Batch
			# AT); the RUNE of the Wide Current still pays the OLD clause,
			# +20% damage and Mana (critical_mass_ranks, rune-only now, read
			# site deliberately kept per §4). Both ride the same counter, so
			# a hero holding both gets ONE third-crit proc paying both
			# halves rather than two counters drifting apart.
			if attacker.critical_mass_ranks > 0 \
					or attacker.critical_mass_stacks > 0:
				attacker.crit_streak += 1
				if attacker.crit_streak >= 3:
					attacker.crit_streak = 0
					crit_mass_trips += 1
					if attacker.critical_mass_ranks > 0:
						raw *= 1.0 + 0.20 * attacker.critical_mass_ranks
						var cm_mana := int(round(attacker.max_resource
							* 0.10 * attacker.critical_mass_ranks))
						attacker.resource = mini(attacker.resource + cm_mana,
							attacker.max_resource)
						attacker.float_text("+%d Mana" % cm_mana, Color(0.5, 0.7, 1.0))
						attacker.refresh_bars()
						_log("   → Rune: Critical Mass — +%d%% damage, +%d Mana" % [
							20 * attacker.critical_mass_ranks, cm_mana], "#b0a8e0")
		# LI — THE BLOW's GENERAL TERMS ARE THE SHARED DOOR's (`_blow_lead` and the four calls below, the
		# functions after `_resolve`): a `special`'s blow is paid the same lines at `_special_raw`.
		raw = _blow_lead(attacker, ab, strike_target, raw)
		# Suppressing Fire: every Barrage bolt bites harder than the last.
		# ADDITIVE — the counter is percentage POINTS of Attack per bolt.
		if ab.display_name == "Arcane Barrage" and attacker.suppressing_ranks > 0 \
				and hit_i > 0:
			raw += 0.01 * attacker.suppressing_ranks * hit_i * attacker.attack
		# Frostbolt / Razor Ice perfects: flat 25% of Attack instead.
		if is_perfect and ab.display_name in ["Frostbolt", "Razor Ice"]:
			raw = 0.25 * attacker.attack * randf_range(0.9, 1.1)
		# Hunter's Instinct: empowered Quick Shots bite deeper.
		if ab.display_name == "Quick Shot" and attacker.has_status("instinct"):
			raw += 0.10 * attacker.attack
		# Master's Aim: the basic shot is the craft.
		if ab.display_name == "Quick Shot" \
				and attacker.masters_aim_ranks + attacker.rune_masters_aim_ranks > 0:
			raw += 0.01 * (attacker.masters_aim_ranks
				+ attacker.rune_masters_aim_ranks) * attacker.attack
		# Empowered Frostbolt — NO NODE AND NO RUNE writes this (Batch AS):
		# unreachable but kept, the AR vault pattern.
		if ab.display_name == "Frostbolt" and attacker.emp_frostbolt_ranks > 0:
			raw += 0.02 * attacker.emp_frostbolt_ranks * attacker.attack
		# SHATTER: 10% of Attack PER TURN THE HELD ENEMY SPENT HELD, capped
		# at 12 (Batch AT §8 — it used to read Chilled stacks, which under an
		# indefinite hold are pinned at 4 for everyone and so made Shatter a
		# more expensive Ice Lance). `ab.damage` is the 10, so this multiplies
		# by the charge. The release still runs AFTER the whole strike loop
		# for the same reason it always did: releasing first would zero the
		# very counter the capstone is paid on (the ordering trap AG fixed for
		# Detonation, arriving through a third door).
		if ab.display_name == "Shatter":
			raw *= float(clampi(strike_target.hold_turns, 1, SHATTER_TURN_CAP))
		# Ice Lance: the stored cold detonates — +5% of Attack per Chilled
		# stack on the target, and Crystal Edge deepens the take. ADDITIVE:
		# the counter is percentage POINTS on top of the base 5.
		if ab.display_name == "Ice Lance" \
				and strike_target.status_stacks("chilled") > 0:
			raw += (0.05 + 0.01 * (attacker.crystal_edge_ranks
				+ attacker.rune_crystal_edge_ranks)) \
				* strike_target.status_stacks("chilled") * attacker.attack
		# Icy Veins — NO NODE AND NO RUNE writes this (Batch AS): kept, gated
		# and reported rather than deleted, the AR vault pattern.
		if ab.display_name == "Ice Lance" and attacker.icy_veins_charge > 0.0:
			raw *= 1.0 + attacker.icy_veins_charge
		if is_perfect and ab.display_name == "Explosive Shot":
			raw = 0.12 * attacker.attack * randf_range(0.9, 1.1)
		# Fireball perfect: the bolt hits at 25% of Attack instead of 20%.
		if is_perfect and ab.display_name == "Fireball":
			raw = 0.25 * attacker.attack * randf_range(0.9, 1.1)
		# Pyroblast (out of the vault, Batch AR): half again into a target
		# that is already alight. It consumes nothing — it just asks you
		# to have lit the fire first.
		if ab.display_name == "Pyroblast" and strike_target.has_status("burn"):
			raw *= 1.5
			_log("   → Pyroblast lands on burning flesh (+50%%)", "#e08850")
		# BATCH BT — ARCANE BOLT: 15% of Attack PER RESONANCE STACK, and the
		# perfect moves the per-stack rate rather than adding a flat lump.
		# THE STACKS ARE READ HERE AND HALVED AFTER THE STRIKE LOOP (§6's
		# "halving stacks AFTER, not before"), so the blow is paid on the
		# meter he actually walked in with. It rides the ordinary raw block
		# rather than a special precisely so the compounding Resonance
		# multiplier a dozen lines below still lands on it — spending the
		# meter and being paid by it in the same cast is the card.
		if ab.display_name == "Arcane Bolt" \
				and attacker.second_resource_name == "Resonance":
			if is_perfect:
				raw = ARCANE_BOLT_PERFECT_PCT * attacker.attack * randf_range(0.9, 1.1) * dmg_mult
			raw *= float(maxi(attacker.second_resource, 0))
		# BATCH CB — UNMAKING (Arcanist draft, tranche 3): 10% of Attack PER
		# Resonance stack, written on ARCANE BOLT's shape one clause above
		# and for its reason — it rides the ORDINARY raw block rather than a
		# `special`, so the compounding Resonance multiplier a dozen lines
		# below still lands on it, and so do crits, Break and the parry roll.
		#
		# IT SPENDS NOTHING, WHICH IS THE DISTINCTION FROM ARCANE BOLT. Bolt
		# HALVES the meter and is a change of slope; this READS the meter and
		# leaves it standing, so it is the payoff a deep Arcanist keeps
		# casting rather than a decision about his own ramp. Two cards
		# reading one meter with one shape would be one card with two prices
		# (BI's rule); these are a spender and a reader.
		#
		# ITS TWO BYPASSES ARE AT THEIR OWN SITES BELOW, because RESISTANCE
		# AND ARMOR ARE TWO SEPARATE DOORS in this file — §1 asked whether
		# there was one hook or two, and the answer is two.
		if ab.display_name == "Unmaking" \
				and attacker.second_resource_name == "Resonance":
			raw *= float(maxi(attacker.second_resource, 0))
		# BATCH CB — COLD IRON (Cryomancer draft, tranche 3): DOUBLE against
		# a FROZEN target, and it does NOT release the hold.
		#
		# THE NOT-RELEASING HALF IS THE WHOLE CARD, AND IT IS THE ABSENCE OF
		# A LINE RATHER THAN A FLAG: `_hold_release` is the one place a hold
		# ends and this ability never calls it, so the ice and the party-wide
		# +15% damage window both stand. ICE LANCE *IS* THE RELEASE, which is
		# why his best blow into his own prison has always ended it — see the
		# CB block in CLAUDE.md for why this does not outclass the Lance.
		#
		# IT READS `frozen`, NOT `_is_held`, DELIBERATELY: an ordinary
		# flash-freeze with no Cryomancer standing is still a frozen target
		# and the blow should still land double on it. The hold is the common
		# case, not the condition — and a card that quietly did nothing in a
		# party without a Cryomancer would be the passive-gated block BT and
		# BV both warn about.
		if ab.display_name == "Cold Iron" \
				and strike_target.has_status("frozen"):
			raw *= COLD_IRON_FROZEN_MULT
		# BATCH BV — HUNT (Survivalist draft): 15% of Attack PER DIFFERENT
		# harmful effect on the target, and the perfect moves the per-affliction
		# RATE rather than adding a flat lump (the Arcane Bolt shape one card
		# later). `ab.damage` is the 15, so this multiplies by the count.
		#
		# THE COUNT IS `_status_count`, WHICH IS TRAPPER'S OWN — the same function
		# his passive's +8%-per-status term reads. So DISTINCT-NOT-STACKS falls
		# out of sharing one implementation rather than being a second rule that
		# could drift: five Poison stacks are one affliction to the card and to
		# the passive alike. `broken` is excluded there and stays excluded here —
		# a Break meter is not an affliction, and counting it would pay the
		# Survivalist for the party's Break work.
		if ab.display_name == "Hunt":
			var hunt_n := _status_count(strike_target)
			if is_perfect:
				raw = HUNT_PERFECT_PCT * attacker.attack * randf_range(_volley_floor(attacker, strike_target), 1.1) * dmg_mult
			raw *= float(hunt_n)
			_log("   → Hunt reads %d different affliction%s on %s" % [
				hunt_n, "" if hunt_n == 1 else "s",
				strike_target.unit_name], "#9ad070")
		# BATCH JQ §3 — READ THE TELL (a Warrior's class card): `READ_THE_TELL_PCT` more for every turn of the cooldown
		# on the move the struck body has DECLARED — the first card that reads the warband's telegraph. A declared basic
		# cools nothing, and a body that has declared nothing — one the Cryomancer holds — gives nothing; a stunned, frozen or
		# Broken body keeps its declaration until its own turn, and pays on it. The action, never a spend riding beside it.
		# Hunt's shape: an ordinary blow, so the miss, the Block, the crit and the Break meet it as they meet every attack.
		if ab.display_name == "Read the Tell":
			var op_cool := _declared_cooldown(strike_target)
			if op_cool > 0:
				raw *= 1.0 + READ_THE_TELL_PCT * 0.01 * op_cool
				_log("   → Read the Tell: %s's declared %s cools %d — %d%% more" % [
					strike_target.unit_name, (strike_target.intent["ability"] as Ability).display_name, op_cool,
					READ_THE_TELL_PCT * op_cool], "#e0a050")
			else:
				_log("   → Read the Tell: %s has declared no cooling move" % strike_target.unit_name,
					"#909090")
		# Overburn reads the field as it stands BEFORE this strike eats any
		# of it — Detonation's own consumption must not shrink the bonus
		# the consuming cast is paid (Batch AG).
		var inferno_turns := _total_burn_turns()
		# DETONATION, the win condition (Batch AR): it consumes Burn and
		# adds 250% of its remaining damage (tick × turns left × 2.5) to
		# this hit before mitigation. Focused Flame takes that to 325%;
		# the Rune of the Blast Radius still carries its OWN +25% term, so
		# node and rune each pay their advertised number alone and stacked.
		# WHICH banks it empties widens with the tree: the target alone,
		# plus its two neighbours under Total Commitment, or every burning
		# enemy on the field under Cataclysm.
		var detonated := 0
		var det_turns := 0
		# Whether the STRUCK target's own Burn went in — captured here
		# because Pressure Cooker is read AFTER the consumption, and by
		# then has_status("burn") is false on the very target it means.
		# Same ordering trap Batch AG fixed for the passive.
		var det_target_burned := false
		if ab.display_name == "Detonation":
			var det_pool: Array = [strike_target]
			if attacker.cataclysm > 0:
				det_pool = enemies.filter(func(e): return _pickable(e))
			elif attacker.total_commitment > 0:
				det_pool = [strike_target] + _adjacent_enemies(strike_target)
			var det_mult: float = (2.5 + 0.75 * attacker.focused_flame) \
				* (1.0 + 0.25 * attacker.blast_radius_ranks)
			for det_t in det_pool:
				var det: Dictionary = det_t.get_status("burn")
				if det.is_empty():
					continue
				var det_left: int = maxi(int(det.turns), 0)
				if det_left <= 0:
					continue
				detonated += int(round(int(det.get("tick", 6)) \
					* det_left * det_mult))
				det_turns += det_left
				if det_t == strike_target:
					det_target_burned = true
				det_t.remove_status("burn")
			raw += detonated
			if det_pool.size() > 1 and det_turns > 0:
				_log("   → %s — the Burn of %d enemies goes into one hit" % [
					"Capstone: Cataclysm" if attacker.cataclysm > 0 \
						else "Talent: Total Commitment", det_pool.size()],
					"#b0a8e0")
		# Powershot (inverted, Batch 32): +2% damage per point of the
		# target's Break bar already FULL — the team breaks them, the
		# marksman ends them (+4% with Opportunist's Aim).
		if ab.display_name == "Powershot":
			# ADDITIVE: `opp_aim_step` is the INCREASE on the kit's own rate
			# (`POWERSHOT_PCT_PER_POINT`), so Opportunist's Aim raises the scaling by
			# adding to it rather than by setting a total (the `_step` house form).
			var ps_step := POWERSHOT_PCT_PER_POINT + attacker.opp_aim_step
			raw *= 1.0 + ps_step * clampf(
				strike_target.pressure / float(strike_target.stability), 0.0, 1.0)
			# BATCH HF — OPPORTUNIST: double damage to a stunned enemy, whoever
			# stunned it — Snare Trap's spring, Pommel Strike, Aper's third
			# charge. It reads the status, so a boss that refused the stun is
			# not stunned and is not doubled.
			if attacker.rune_opportunist_shot > 0.0 and strike_target.has_status("stunned"):
				raw *= 1.0 + attacker.rune_opportunist_shot
				_log("   → Rune: Opportunist — %s is stunned; Powershot cashes it in" % \
					strike_target.unit_name, "#b8e070")
		# One Shot (capstone): deep enough into the patience the perfect
		# moment arrives — Aimed Shot executes below 35% health (never
		# bosses; elites are fair game), doubles otherwise. THE THRESHOLD IS
		# A NUMBER NOW (Batch AZ): it used to read "at maximum Focus", and §1
		# left no maximum for it to name. `one_shot` is the GATE AND THE
		# MAGNITUDE in one field (AW's `judgement` precedent).
		var one_shot_exec := false
		if ab.display_name == "Aimed Shot" and attacker.one_shot > 0 \
				and attacker.second_resource_name == "Focus" \
				and attacker.second_resource >= attacker.one_shot:
			if strike_target.hp < strike_target.max_hp * 0.35 \
					and not strike_target.is_boss:
				one_shot_exec = true
				_log("%s: ONE SHOT — the moment arrives" % attacker.unit_name,
					"#e8c860")
			else:
				raw *= 2.0
				_log("%s: One Shot — double damage at full Focus" % \
					attacker.unit_name, "#e8c860")
			attacker.second_resource = _metronome_left(attacker)
			attacker.refresh_bars()
		# Coup de Grâce: cash out the patience — +1% of the target's
		# MISSING health per point of Focus spent. IT STILL CONSUMES ALL
		# FOCUS, but it READS at most COUP_FOCUS_CAP of it (Batch AZ §1):
		# with no ceiling on the meter this term is one of only two that read
		# Focus as a QUANTITY rather than a fraction, and at 400 Focus it
		# would be 400% of what is missing.
		if ab.display_name == "Coup de Grâce" \
				and attacker.second_resource_name == "Focus" \
				and attacker.second_resource > 0:
			var cdg_held := attacker.second_resource
			var cdg := mini(cdg_held, COUP_FOCUS_CAP)
			attacker.second_resource = _metronome_left(attacker)
			attacker.refresh_bars()
			raw += (strike_target.max_hp - strike_target.hp) * 0.01 * cdg
			if cdg_held > cdg:
				_log("   → Coup de Grâce: %d Focus spent, %d of it read" % [
					cdg_held, cdg], "#e0a050")
			else:
				_log("   → Coup de Grâce: %d Focus spent" % cdg, "#e0a050")
		raw = _blow_marks(attacker, strike_target, raw)
		# Overpower: exploits instability — +0.5 damage per point of Break.
		if ab.display_name == "Overpower":
			raw += 0.5 * strike_target.pressure
		raw = _blow_spends(attacker, strike_target, raw, exhort_mult, opening_mult,
				hf_clarity_mult, hf_profligate_mult, inferno_turns)
		# BATCH BM §2 — DEBT OF IRON, the SPEND half. Crushing Blow is
		# the one button he swings, so the bank pays out through it and
		# empties. Read before the multipliers below so the bank is a
		# flat addition to the swing rather than something they scale.
		if attacker.iron_debt > 0 and attacker.iron_bank > 0 \
				and ab.display_name == "Crushing Blow":
			var spent := int(round(attacker.iron_bank * attacker.iron_debt / 100.0))
			if spent > 0:
				raw += spent
				_log("   → Talent: Debt of Iron — %d banked points come due" % \
					spent, "#b0a8e0")
			attacker.iron_bank = 0
		raw = _blow_guard(attacker, ab, strike_target, raw, ab.dmg_type)
		# BATCH KE §1 — ROOTBOUND, ASKED ONCE A STRIKE ABOVE ITS FIGURE (IC §1b): while another body of its warband stands, the
		# blow is cut here, beside Shielded, so every reader below — the credit, `total_dealt`, the float, the line — reads what
		# lands; `rootbound_precut` (set at the door call) keeps the door from cutting it twice.
		var rb_cut: float = strike_target.rootbound if strike_target.rootbound > 0.0 \
			and _rootbound_holds(strike_target) else 0.0
		if rb_cut > 0.0:
			raw *= 1.0 - rb_cut
			_log("   → Rootbound: %s's warband stands (-%d%%)" % [strike_target.unit_name,
				int(round(rb_cut * 100.0))], "#8cc870")
		raw = _blow_ward(attacker, strike_target, raw, def_perfect)
		if debug_prints and attacker.second_resource_name == "Resonance":
			print("[DBG] %s attacks @%d stacks: base %d -> raw %.1f" % [
				attacker.unit_name, attacker.second_resource, ab.damage, raw])
		var resist := _blow_resist(attacker, strike_target, ab.dmg_type)
		# BATCH CB — UNMAKING IGNORES RESISTANCE OUTRIGHT, AND THIS IS THE
		# FIRST OF ITS TWO DOORS. §1 asked whether a combined
		# resistance-and-armor bypass already existed, on the strength of
		# BP's Precision Strike bypassing armor. IT DOES NOT: this file has
		# TWO SEPARATE SITES and nothing has ever crossed both. Neither
		# existing resist hook would have served either — `rune_resist_pierce`
		# THINS a resistance by a fraction rather than removing it.
		#
		# IT ZEROES RATHER THAN CLAMPING, so a WEAKNESS (a negative resist)
		# is destroyed along with a resistance. That is the honest reading of
		# "its resistances are ignored" and it costs the card real damage
		# against a vulnerable target. The alternative — `maxf(resist, 0.0)`,
		# keeping weaknesses — would make an ability sold on beating defence
		# ALSO the best card against no defence, which is a strictly-better
		# card wearing a bypass's clothes (BD §4's rule).
		if ab.display_name == "Unmaking":
			resist = 0.0
		# Mitigation is logged with its amounts: what the resist ate
		# (negative = a Weakness ADDED damage) and what armor blocked.
		var resist_cut := 0
		if resist != 0.0:
			resist_cut = int(round(raw * resist))
			raw *= 1.0 - resist
		var effective_armor := _blow_armor(attacker, ab, strike_target)
		if is_perfect and ab.display_name == "Arcane Rift":
			effective_armor = 0.0
		# Held Breath's promised shot ignores armor entirely; a One Shot execution
		# punches through everything. Through and Through and the Open Guard (Precision
		# Strike's Defensive branch) are `_blow_armor`'s, where a `special`'s blow reads them too.
		# BATCH CB — UNMAKING JOINS THEM, AND IT IS THE SECOND OF ITS TWO
		# DOORS. The resistance half is just above; nothing in this
		# file has ever crossed both, so an ability whose text promises
		# "resistances AND armor are ignored" has to be written at two
		# sites — which is the answer to §1's question and the reason it
		# was worth asking. IT BYPASSES RATHER THAN PENETRATES for BP's
		# reason, at `_blow_armor`: `pen` is a fraction OF the target's armor,
		# so a percentage clause reads "+100% of zero" against every
		# unarmoured enemy and silently does nothing.
		if attacker.has_status("held_breath") or one_shot_exec \
				or ab.display_name == "Unmaking":
			effective_armor = 0.0
		# The universal floor of 1 yields to Untouchable's absolute parry.
		var final := 0 if wall_parry \
			else maxi(int(round(raw * (1.0 - effective_armor))), 1)
		if one_shot_exec:
			final = maxi(strike_target.hp, final)
		# BATCH BO §5 — AEGIS REVERSAL's payoff, spent here rather than in
		# the raw block, and the position is the whole point: a Divine
		# Shield absorbs POST-MITIGATION damage one for one, so the offence
		# it becomes has to land the same way or "equal to whatever the
		# shield had left" would quietly be "equal to it, minus armor".
		# CONSUMED ON THE FIRST STRIKE — `raw` is recomputed per hit, so
		# without the zeroing a multi-hit ability would pay it three times.
		if attacker.aegis_bonus > 0 and ab.damage > 0 and not wall_parry:
			# BATCH KE §1 — spent on a Rootbound body, the bonus is cut as the blow was (`rb_cut`).
			if rb_cut > 0.0:
				attacker.aegis_bonus = maxi(int(round(attacker.aegis_bonus * (1.0 - rb_cut))), 1)
			final += attacker.aegis_bonus
			# BATCH IC §1b — a figure the vow will silence is not printed as landing.
			if silenced:
				_log("   → Aegis Reversal: the unspent shield is spent, and %s silences it" % \
					_vow_name(), "#e0c060")
			else:
				_log("   → Aegis Reversal: the unspent shield lands as %d bonus damage" % \
					attacker.aegis_bonus, "#e0c060")
			attacker.aegis_bonus = 0
		# BATCH GO — REDOUBT'S BANK IS SPENT HERE, ON AEGIS REVERSAL'S MODEL ONE
		# BLOCK UP AND FOR ITS REASON: what was banked is damage that did not
		# land, so it lands whole rather than through the target's armor, and it
		# is consumed on the first strike. Only the BASIC ATTACK spends it (slot
		# 0, the skill check's own definition), never a counter, never a blow an
		# absolute parry zeroed — and a miss never reaches this line, so it keeps
		# the bank.
		if attacker.is_hero and attacker.has_engine("redoubt") and not is_counter \
				and not wall_parry and ab == attacker.abilities[0] \
				and attacker.redoubt_bank >= 1.0:
			var rd_spent := int(round(attacker.redoubt_bank))
			# BATCH KE §1 — spent on a Rootbound body, the bank is cut as the blow was (`rb_cut`).
			if rb_cut > 0.0:
				rd_spent = maxi(int(round(rd_spent * (1.0 - rb_cut))), 1)
			final += rd_spent
			attacker.redoubt_bank = 0.0
			attacker.refresh_bars()
			_log("   → Rune of the Bastion (core): the bank lands — +%d damage (spent)" % \
				rd_spent, "#c8b870")
		# Armor's share, kept consistent with the displayed final number.
		var armor_cut := maxi(int(round(raw)) - final, 0)
		# BATCH GO banked armor and resistance here, the last two cuts between
		# the blow and the body. **BATCH HL §3 — NO LONGER (ruled): armor and
		# other mitigation bank nothing.** The parry's bank above is the one the
		# victim was named for; it is shown and cleared here, where it always was.
		if _redoubt_victim != null:
			_redoubt_victim.refresh_bars()
			_redoubt_victim = null
		# BATCH BM §2 — DEBT OF IRON (Warden, Plate row 8), the BANK half.
		# Seven rows prevent damage and prevention buys nothing; this
		# CONVERTS it into the one currency Plate cannot otherwise reach.
		# Banked from the ARMOR CUT specifically — the lane's own number —
		# so a Warden being ignored banks nothing and a Warden being
		# hammered banks a great deal, which is the trade the lane sells.
		if strike_target.is_hero and strike_target.iron_debt > 0 \
				and armor_cut > 0:
			strike_target.iron_bank += armor_cut

		var resonance_boosted: bool = attacker.second_resource_name == "Resonance" \
			and attacker.second_resource > 0
		var pr := int(round(ab.pressure * pr_mult * (1.5 if is_crit else 1.0)))
		# Arcane Cannon / Magi's Wrath: Break damage IS the banked Resonance
		# (5 / 2.5 BD per stack, in place of a flat pressure value). THIS IS
		# THE AXIS THE PER-STACK DAMAGE TERMS LEFT INTACT — Cannoneer moves
		# Cannon's rate 5 -> 9 and is ADDITIVE (the counter is the increase).
		if ab.display_name == "Arcane Cannon":
			pr = int(round((5.0 + attacker.cannoneer_ranks) \
				* attacker.second_resource * pr_mult \
				* (1.5 if is_crit else 1.0)))
		if ab.display_name == "Magi's Wrath":
			pr = int(round(2.5 * attacker.second_resource * pr_mult \
				* (1.5 if is_crit else 1.0)))
		if parried:
			# Untouchable's absolute parry turns the Break away too.
			pr = 0 if wall_parry else int(round(pr * 0.25))
		# Wildstrikes opts out: its perfect pays in Bleed, not BD (07-27).
		if is_perfect and (ab.perfect_id == "pressure" or ab.aoe) \
				and ab.display_name != "Wildstrikes":
			pr = int(pr * 1.5)
		if is_perfect and ab.display_name == "Crushing Blow":
			pr += CRUSHING_BLOW_PERFECT_BD
		if is_perfect and ab.display_name == "Shatterpoint":
			pr += 15
		if is_perfect and ab.display_name == "Ice Lance":
			pr = 20
		# Pressure Point: the Breaker lane loads his opening Break blow.
		if attacker.pressure_point_ranks > 0 \
				and ab.display_name == "Pommel Strike":
			pr += 30 * attacker.pressure_point_ranks
			_log("   → Talent: Pressure Point — +%d BD" % (
				30 * attacker.pressure_point_ranks), "#b0a8e0")
		# BATCH DO: Sunder Guard's SHATTERPOINT rider is gone with the
		# clause that promised it. Shatterpoint is a `SPEC_POOLS` trophy,
		# so the rider paid only a Swordmaster who had drawn one — the
		# node's Guard Change body (see the guard_change handler) is
		# PROTECTED CORE and is the whole node now.
		# Pressure Cooker: the trigger cracks the guard as well as the
		# flesh. It reads the CAPTURED flag, not the status, because
		# Detonation has already eaten the Burn by the time this runs.
		if det_target_burned and attacker.pressure_cooker > 0:
			pr += 25
			_log("   → Talent: Pressure Cooker — +25 BD", "#b0a8e0")
		pr = _blow_bd(attacker, ab, strike_target, pr, parried, def_perfect)
		_stat("attacks")
		_stat("attack_landed")
		if is_crit:
			_stat("attack_crit")
		# BATCH IC §1b — THE ONE BRANCH. A blow the vow silences lands nothing, so from
		# here down it is a zero blow: the credit and `total_dealt` (the card's and the
		# rune's lifesteal, Siphon and recoil after the loop) sum what landed, the Ruin
		# leech drinks off what landed, the door is handed what lands, and the float and
		# the line say SILENT with no figure. Break damage rides `pr` and is untouched.
		# `connected` is the blow reaching its body — not missed, blocked or parried to
		# nothing — which a hit-count rider reads (Anointing's Ruin, below): a silenced
		# hit still connects, and its Break still lands.
		var connected := final > 0
		var volley_share := _volley_arrow(attacker, strike_target, connected)  # BATCH KB — Volley's count
		var refused := silenced and final > 0
		if refused:
			if _readout != null:
				_readout.vow_refused(attacker, final)
			final = 0
		if attacker.is_hero:
			_stat("dmg_hero_" + attacker.unit_name, final)
		else:
			_stat("dmg_enemy", final)
		total_dealt += final
		enemies_struck += 1
		if final > 0 and not strike_target.is_hero and strike_target.has_status("hunkered") \
				and not kj_braced.has(strike_target):
			kj_braced.append(strike_target)
		# Wrath of the Old Gods: heroes striking a Ruined target drink
		# deep. BATCH AX §1 — THE DRAUGHT IS PER STACK (2% each, replacing
		# the flat 10%-while-any-Ruin), so it finally rewards the depth the
		# passive was ignoring. Soul Leech and Gluttony are its two dials.
		#
		# AND IT IS CAPPED AT 40% OF THE DAMAGE DEALT, whatever the stacks
		# and whatever the talents. The amplification above is allowed to
		# run away; this is not — per-stack lifesteal against stacks with
		# no ceiling would let the party heal more than it deals.
		if attacker.is_hero and not strike_target.is_hero and final > 0 \
				and strike_target.has_status("ruin") and not attacker.dead:
			var occ_leech := _living_occultist()
			if occ_leech != null:
				# BATCH EZ §1 — THE STANDING MARK RAISES THE CAP, 40% -> 60%,
				# and it raises the CAP rather than the per-stack rate on
				# ER's standing rule: the rune moves where the runaway guard
				# bites and leaves what a stack is worth alone. The guard is
				# still a guard — 0.60 is not 1.0 — so the party still
				# cannot out-heal its own damage on a long boss.
				var leech_cap: float = RUIN_LEECH_CAP \
					+ occ_leech.rune_ruin_leech_cap
				var leech_pct: float = minf(0.01
					* (2 + occ_leech.soul_leech_step + occ_leech.rune_soul_leech_step
						+ occ_leech.gluttony_ranks + occ_leech.rune_gluttony_ranks)
					* strike_target.status_stacks("ruin"), leech_cap)
				var rl_heal := maxi(int(round(final * leech_pct)), 1)
				var rl_got: int = attacker.heal_amount(rl_heal)
				attacker.float_text("+%d" % rl_got, Color(0.7, 0.4, 0.9))
				_stat_heal(occ_leech, rl_got, attacker)
				# The base draught stays silent (float text only); the
				# deepened one logs so the talent's work is auditable.
				if occ_leech.gluttony_ranks + occ_leech.rune_gluttony_ranks > 0:
					_log("   → Talent: Gluttony — %s drinks %d from the Ruined (%d%%)" % [
						attacker.unit_name, rl_got, int(round(leech_pct * 100))], "#b0a8e0")
				# Soul Glut (capstone): the siphon feeds every mouth at
				# the table — the whole party drinks the same draught.
				if occ_leech.soul_glut > 0:
					for sg_h in heroes.filter(func(he): return not he.dead and not he.is_companion):
						if sg_h == attacker:
							continue
						var sg_got: int = sg_h.heal_amount(rl_heal, sg_h != occ_leech)
						sg_h.float_text("+%d" % sg_got, Color(0.7, 0.4, 0.9))
						_stat_heal(occ_leech, sg_got, sg_h)
					_log("   → Talent: Soul Glut — every hero drinks (+%d each)" % \
						rl_heal, "#b0a8e0")
		# Madness plumbing (Batch L): an enemy striking its FELLOW feeds
		# the engine — the victim's wound festers into Ruin (Delirium)
		# and the party drinks a share of it (Cackling Mirror). Every
		# enemy-on-enemy strike is madness-driven (Psychosis / Bewitch /
		# Hysteria) by construction: no other enemy path attacks its own.
		if not attacker.is_hero and not strike_target.is_hero and final > 0:
			var mad_occ := _living_occultist()
			if mad_occ != null:
				if mad_occ.delirium_ranks > 0 and not strike_target.dead:
					_gain_ruin(strike_target, mad_occ.delirium_ranks)
					_log("   → Talent: Delirium — the betrayal marks %s (+%d Ruin)" % [
						strike_target.unit_name, mad_occ.delirium_ranks], "#b0a8e0")
				if mad_occ.cackling_ranks > 0:
					var ck_amt := maxi(int(round(final * 0.01 * mad_occ.cackling_ranks)), 1)
					for ck_h in heroes.filter(func(he): return not he.dead and not he.is_companion):
						var ck_got: int = ck_h.heal_amount(ck_amt, ck_h != mad_occ)
						ck_h.float_text("+%d" % ck_got, Color(0.7, 0.4, 0.9))
						_stat_heal(mad_occ, ck_got, ck_h)
					_log("   → Talent: Cackling Mirror — the heroes drink %d from the wound" % \
						ck_amt, "#b0a8e0")
		# Unity: the bound party splits incoming damage evenly (Pressure
		# still lands on the struck hero alone).
		if strike_target.is_hero and not strike_target.is_companion \
				and strike_target.has_status("unity"):
			var bound := heroes.filter(func(h): return not h.dead)
			# BATCH IR §1d — A SPLIT OF NOTHING IS NOTHING. A blow parried outright (a Feint
			# charge, Untouchable) or otherwise zeroed above lands 0, and the floor below billed
			# every bound hero 1 for it, the struck one too — where Sacred Resolve's words split
			# the damage RECEIVED and Feint's parry lands none. Tithe's shape, found by its
			# family's census (IR's report, §1d); the floor stays for a blow that lands any.
			# BATCH IS §3a — AND A SPLIT OF ANYTHING IS THAT THING, EXACTLY: the shares sum to the blow, the
			# remainder staying with the hero it struck (`_split_shares`). Each share rounded and floored at 1
			# billed four bound heroes 4 for a 1-damage blow.
			if bound.size() > 1 and final > 0:
				var ua_shares := _split_shares(final, bound, strike_target)
				_log("   → Unity splits %d damage across %d souls: %s" % [
					final, bound.size(), _shares_text(ua_shares)], "#e0d060")
				var ua_own := 0
				for ua_sh in ua_shares:
					var h: BattleUnit = ua_sh[0]
					var share: int = ua_sh[1]
					if h == strike_target:
						ua_own = share
						continue
					if share <= 0:
						continue
					var shared: Dictionary = h.take_hit(share, 0)
					h.float_text("-%d Unity" % share, Color(0.95, 0.85, 0.4))
					if shared.died:
						_stat("hero_deaths")
						_sfx("death", -4.0)
						_message("%s falls!" % h.unit_name)
						_log("† %s dies" % h.unit_name, "#e05050")
				final = ua_own
		# Steadfast (Warden talent): what would fell an ally, he takes on
		# himself — 60%/rank of a blow that would leave them below 20%
		# health is absorbed instead (Pressure still lands on the struck
		# hero alone, like Unity). The mini(..., final - 1) below is what
		# keeps the struck hero taking at least 1: at 60% the absorb is
		# now large enough that the clamp does real work.
		if final > 1 and strike_target.is_hero \
				and not strike_target.is_companion:
			var sf_w := _living_hero_with("steadfast_ranks")
			if sf_w != null and sf_w != strike_target \
					and strike_target.hp - final < int(strike_target.max_hp * 0.20):
				var sf_part := mini(maxi(int(round(
					final * 0.60 * sf_w.steadfast_ranks)), 1), final - 1)
				final -= sf_part
				var sf_res: Dictionary = sf_w.take_hit(sf_part, 0)
				sf_w.float_text("-%d Steadfast" % sf_part, Color(0.95, 0.85, 0.4))
				_log("   → Talent: Steadfast — %s absorbs %d of the blow meant for %s" % [
					sf_w.unit_name, sf_part, strike_target.unit_name], "#b0a8e0")
				if sf_res.died:
					_stat("hero_deaths")
					_sfx("death", -4.0)
					_message("%s falls!" % sf_w.unit_name)
					_log("† %s dies" % sf_w.unit_name, "#e05050")
		var hp_before := strike_target.hp
		var was_broken := strike_target.broken
		# BATCH BM §2 — two row-8 nodes are STAMPED ON THE VICTIM here,
		# immediately before the hit, because both convert an ATTACKER's
		# quantity into Break resistance and only this site knows who is
		# swinging. `take_hit` reads them off the unit it is called on.
		#   WINTER'S DEPTH (Cryomancer, Winter row 8) — per Chilled stack
		#   SUNDER SHOT (Sharpshooter, Penetration row 8) — per point of
		#     his armor penetration, which is the "armor and Break stop
		#     being separate problems" the direction asked for.
		strike_target.winters_depth = 0
		strike_target.sunder_shot = 0
		if attacker.is_hero and not strike_target.is_hero:
			var wd_cryo := _living_hero_with("winters_depth")
			if wd_cryo != null and strike_target.has_status("chilled"):
				strike_target.winters_depth = wd_cryo.winters_depth \
					* strike_target.status_stacks("chilled")
			if attacker.sunder_shot > 0:
				strike_target.sunder_shot = int(round(
					attacker.sunder_shot * attacker.pierce_bonus))
		# BATCH KE §1 — the blow was cut above (`rb_cut`): the door passes it once uncut.
		strike_target.rootbound_precut = rb_cut > 0.0
		var result: Dictionary = strike_target.take_hit(final, pr)
		if not attacker.is_hero and not is_counter:
			_mender_notes(ctx.bled_heroes, strike_target, int(result["lost"]))  # feat/mender-core
		_blow_spill(attacker, strike_target, pr)
		if attacker.is_hero and not strike_target.is_hero and pr > 0:
			_stat_bd(attacker, pr)
			_blow_communion(attacker, result, pr)
		if not sim and not result.died:
			strike_target.hit_react((strike_target.position - attacker.position).normalized())
		# Overpower: a blow into an already-Broken guard holds the wound
		# open — the target stays Broken one turn longer (window-extender;
		# a hit that CAUSES the Break doesn't also extend it).
		if ab.display_name == "Overpower" and was_broken \
				and attacker.is_hero and not strike_target.dead:
			strike_target.broken_extra_turns += 1
			strike_target.float_text("HELD BROKEN", Color(0.8, 0.4, 1.0))
			_log("   → Overpower holds %s Broken one turn longer" % \
				strike_target.unit_name, "#c070e0")
		# Sharpshooter on-crit riders: Perfect Form, Sundering Shot,
		# Exposed Nerve, Follow-Through, Through and Through's refund.
		# EVERY MAGNITUDE HERE LIVES IN ITS OWN COUNTER (Batch AZ), so a
		# tooltip, a rune and this site cannot disagree about what a node
		# pays: Perfect Form's Focus, Sundering Shot's Break, Follow-Through's
		# cooldown turns.
		if is_crit and attacker.is_hero and not is_counter:
			if attacker.perfect_form + attacker.rune_perfect_form > 0:
				_gain_focus(attacker, attacker.perfect_form + attacker.rune_perfect_form)
			if attacker.sundering_shot > 0 and not strike_target.dead:
				strike_target.take_hit(0, attacker.sundering_shot)
				_stat_bd(attacker, attacker.sundering_shot)
			if attacker.exposed_nerve > 0 and not strike_target.dead:
				_apply_status(strike_target, "exposed", 3, 0, 0, attacker)
			if attacker.follow_through > 0 and not attacker.cooldowns.is_empty():
				# BATCH BQ: one implementation (`_tick_cooldowns`). It used
				# to walk every entry including the ones already at zero,
				# which was a no-op then and is skipped now — no behaviour
				# moved, and the log line is unchanged.
				_tick_cooldowns(attacker, attacker.follow_through)
				_log("   → A Cooldown Ticks on a Crit: cooldowns tick %d" % \
					attacker.follow_through, "#b0a8e0")
			# BATCH IO §4 — the refund is the price this cast PAID (`io_paid`, the door's), not
			# the list: a list refund after a waived or discounted charge paid out more than it
			# took, and after Warded's dearer one gave back less. DORMANT IN PLAY — nothing writes
			# `through_and_through` since FX (its node went with the twelve trees).
			if attacker.through_and_through > 0 and ab.cost > 0:
				attacker.resource = mini(attacker.resource + io_paid,
					attacker.max_resource)
				attacker.refresh_bars()
			# BATCH BV — CROSSFIRE (Sharpshooter draft). IT SITS INSIDE THE
			# `is_crit` BLOCK, which is the whole card: the splash fires ONLY
			# on a critical hit, so past 100 Focus — where the meter stops
			# buying crit CHANCE and starts buying an uncapped MULTIPLIER —
			# the deeper his patience the wider a single blow lands.
			#
			# IT READS `final`, THE DAMAGE THIS HIT ACTUALLY DEALT, on the
			# `_arcane_arrow_splash` precedent (BR §1) — never the ability's
			# nominal damage, which would drift the moment the crit
			# multiplier, a resist or an armor read differed. "40% of that
			# crit's damage" is only true if the crit is what is measured.
			# And because it lives in the strike loop it counts HITS rather
			# than casts, which is the same standing rule.
			if attacker.has_status("crossfire") and not is_counter:
				await _crossfire_splash(attacker, strike_target, final)
		# Overkill: the excess of a killing blow carries onward, full value.
		if result.died and attacker.overkill > 0 and not strike_target.is_hero:
			var excess := final - hp_before
			if excess > 0:
				var ok_pool := enemies.filter(
					func(e): return _pickable(e) and e != strike_target)
				if not ok_pool.is_empty():
					var ok_t: BattleUnit = _lowest_hp(ok_pool)
					var ok_res: Dictionary = ok_t.take_hit(excess, 0)
					ok_t.float_text("%d Overkill" % excess, Color(0.95, 0.6, 0.3))
					_log("   → Overkill: %d carries to %s" % [excess,
						ok_t.unit_name], "#e0a050")
					if ok_res.died:
						_stat("enemy_deaths")
						_sfx("death", -4.0)
						_message("%s falls!" % ok_t.unit_name)
						_log("† %s dies" % ok_t.unit_name, "#e05050")
						_on_enemy_death(ok_t)
		# On the Edge (talent): surviving a blow at the brink feeds the storm.
		# BACKLASH (Batch AT): the Entropy lane's engine — being hit IS a
		# build action. It fires before On the Edge so a hit that crosses
		# the brink pays both, which is the lane working as designed.
		if strike_target.is_hero and not result.died \
				and strike_target.backlash_stacks > 0 \
				and strike_target.second_resource_name == "Resonance":
			_log("   → Talent: Backlash — %s turns the blow into Resonance" % \
				strike_target.unit_name, "#b0a8e0")
			_gain_resonance(strike_target, strike_target.backlash_stacks)
		# ON THE EDGE, and the ONE place the node and the rune are reconciled.
		# The node writes on_edge_threshold (a health PERCENTAGE, 35) and
		# on_edge_stacks (the payout, 4). The Rune of the Wide Current keeps
		# its own term `rune_on_edge_ranks` and reproduces the OLD formula
		# exactly — threshold 20 + 5/rank, one stack per rank — because a
		# threshold cannot be summed the way a magnitude can (35 + 25 = 60%
		# is not "both effects", it is a third effect neither one asked for).
		# THE THRESHOLD TAKES THE MAX; THE PAYOUT SUMS, so each half pays its
		# advertised number alone AND stacked (the AK/AL repair rule).
		var oe_rune_thr := (20.0 + 5.0 * strike_target.rune_on_edge_ranks) \
			if strike_target.rune_on_edge_ranks > 0 else 0.0
		var oe_thr := maxf(strike_target.on_edge_threshold, oe_rune_thr)
		var oe_gain := strike_target.on_edge_stacks + strike_target.rune_on_edge_ranks
		if strike_target.is_hero and not result.died and oe_gain > 0 \
				and strike_target.hp < strike_target.max_hp * 0.01 * oe_thr:
			_log("   → Talent: On the Edge — %s draws power from the brink" % \
				strike_target.unit_name, "#b0a8e0")
			_gain_resonance(strike_target, oe_gain)
		# BATCH IC §1c — SILENT STANDS ALONE: a refused blow floats no figure beside it.
		if refused:
			_sfx(_impact_sfx(attacker, ab))
			_float_silent(strike_target)
		elif is_crit:
			_sfx("crit", -3.0)
			strike_target.float_text("%d!" % final, Color(1.0, 0.45, 0.15), true)
			_shake()
		elif resonance_boosted:
			_sfx("hit", -5.0, 1.15)
			strike_target.float_text("%d" % final, Color(0.85, 0.55, 1.0))
		else:
			_sfx(_impact_sfx(attacker, ab))
			strike_target.float_text("%d" % final, Color(0.95, 0.85, 0.75))
		# Mitigation report: exact amounts eaten by resist and armor.
		var resist_tag := ""
		if resist_cut > 0:
			resist_tag = " (%s resist -%d)" % [ab.dmg_type, resist_cut]
		elif resist_cut < 0:
			# Weakness: the hit lands 25%+ harder — call it out loudly.
			resist_tag = " (WEAK! +%d)" % -resist_cut
			if not refused:
				strike_target.float_text("WEAK!", Color(1.0, 0.55, 0.15))
		if armor_cut > 0:
			resist_tag += " (armor -%d)" % armor_cut
		if parried:
			resist_tag += (" (parried — %s)" % ("FEINT" if parry_source == "Feint"
				else "UNTOUCHABLE")) if wall_parry \
				else " (parried -75%% — %s)" % parry_source
		# BATCH IC §1c — A BLOW THAT LANDED NOTHING PRINTS NO FIGURE: not the one computed,
		# and not a 0 — the line says the vow refused it, and what it did land, its Break.
		if refused:
			_log("%s: %s on %s — silenced by %s, +%d BD%s%s%s" % [attacker.unit_name,
				ab.display_name, strike_target.unit_name, _vow_name(),
				result.get("bd", pr), " CRIT" if is_crit else "",
				(" (parried -75%% — %s)" % parry_source) if parried else "", grade_tag],
				"#d8d2c4")
		else:
			_log("%s: %s on %s — %d %s dmg%s%s, +%d BD%s" % [attacker.unit_name,
				ab.display_name, strike_target.unit_name, final, ab.dmg_type,
				" CRIT" if is_crit else "", resist_tag, result.get("bd", pr), grade_tag],
				"#d8d2c4" if attacker.is_hero else "#e0a0a0")
		# Consecrated Ground: the holy footing bites back. Righteous
		# Fire deepens the reflect; Lifewell turns it into party
		# healing; Judgement adds Sunder + Break pressure on top.
		if strike_target.has_status("cons_ground") and not attacker.is_hero \
				and not attacker.dead and final > 0:
			var cg_dv := _living_devout()
			var cg_pct := 0.10
			if cg_dv != null and cg_dv.righteous_step + cg_dv.rune_righteous_step > 0:
				cg_pct += 0.01 * (cg_dv.righteous_step + cg_dv.rune_righteous_step)
			var reflect := maxi(int(round(final * cg_pct)), 1)
			# BATCH HY §1c — THE REFLECT IS THE GROUND'S, SO IT IS WHOEVER LAID IT
			# (DI: a status's effect is its applier's, by the `src_name` the status
			# door stamps). Under the attacker's own frame it slipped past the
			# layer's Vow of Silence (HF's item) and no rule engine saw it.
			var cg_src := String(strike_target.get_status("cons_ground").get("src_name", ""))
			var cg_was_src := _dmg_src
			var cg_was_label := _dmg_label
			var cg_was_name := _dmg_src_name
			_dmg_frame(_hero_named(cg_src) if cg_src != "" else null,
				String(STATUS_INFO["cons_ground"][0]), cg_src)
			# BATCH IA §1 — A FIGURE PRINTED OR PAID OFF A BLOW IS THE BLOW THAT
			# LANDED (HZ's ruling 6). Asked under the ground's own frame, the one the
			# door's gate reads: a reflect its layer's vow silences prints no line
			# and waters nothing, where both read the figure computed above it.
			reflect = _rootbound_precut(attacker, reflect)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var cg_landed := 0 if _vow_silences(attacker) else reflect
			if cg_landed > 0:
				_log("   → Consecrated Ground reflects %d to %s%s" % [
					cg_landed, attacker.unit_name,
					" (Righteous Fire)" if cg_pct > 0.10 else ""], "#c8b880")
			if attacker.take_tick_damage(reflect, "-%d Reflect" % reflect,
					Color(0.9, 0.82, 0.5)):
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % attacker.unit_name)
				_log("† %s dies" % attacker.unit_name, "#e05050")
			_dmg_frame(cg_was_src, cg_was_label, cg_was_name)
			# Lifewell: the reflected pain waters the party — the pain that landed.
			if cg_landed > 0 and cg_dv != null \
					and cg_dv.lifewell_ranks + cg_dv.rune_lifewell_ranks > 0:
				var well := maxi(int(round(cg_landed
					* 0.01 * (cg_dv.lifewell_ranks + cg_dv.rune_lifewell_ranks))), 1)
				for wh in heroes:
					if wh.dead or wh.is_companion:
						continue
					var well_got: int = wh.heal_amount(well, wh != cg_dv)
					wh.float_text("+%d" % well_got, Color(0.4, 0.9, 0.45))
					_devout_heal(cg_dv, well_got, "lifewell", wh)
				_log("   → Talent: Lifewell — the reflected pain mends the heroes for %d" % \
					well, "#b0a8e0")
			# Judgement: the ground passes sentence on the attacker.
			if cg_dv != null and cg_dv.judgement > 0 and not attacker.dead:
				_apply_status(attacker, "sunder", 2, 0, 0, cg_dv)
				var jd_bd := maxi(int(round(final * 0.01 * cg_dv.judgement)), 1)
				var jd_result: Dictionary = attacker.take_hit(0, jd_bd)
				_stat_bd(cg_dv, jd_bd)
				_log("   → Talent: Judgement — %s is Sundered and takes %d Break damage" % [
					attacker.unit_name, jd_result.get("bd", jd_bd)], "#b0a8e0")
				if jd_result.get("broke", false):
					_sfx("break", -4.0)
					_message("%s BREAKS!" % attacker.unit_name)
					_log("!! %s BREAKS (Judgement)" % attacker.unit_name, "#c070e0")
		# VAULTED — Echo passive (kept for future return):
		# if attacker.passive_id == "echo" and not result.died and randf() < 0.20:
		#     echo_dmg = max(int(final * 0.25), 1); strike again + "ECHO!" fanfare.
		# Umbral Sigil: the branded foe's pain echoes through its warband — half of what landed.
		_umbral_sigil_echo(strike_target, final)
		# Temporal Rift (talent): the crit tears a seam — an echo lashes out.
		# BATCH AT MADE IT CERTAIN, not a roll: temporal_ranks is the echo's
		# PERCENTAGE of the crit now, and the chance clause is gone. A coin
		# flip on top of a crit is variance stacked on variance, and the one
		# thing a compounding spec must not be is random.
		if is_crit and attacker.is_hero and attacker.temporal_ranks > 0:
			var rift_pool := enemies.filter(func(e): return _pickable(e))
			if not rift_pool.is_empty():
				var rift_t: BattleUnit = rift_pool.pick_random()
				var rift_dmg := maxi(int(round(final * 0.01
					* attacker.temporal_ranks)), 1)
				var rift_result: Dictionary = rift_t.take_hit(rift_dmg, 0)
				rift_t.float_text("-%d Rift" % rift_dmg, Color(0.7, 0.5, 1.0))
				_log("   → Talent: Temporal Rift — the crit echoes %d into %s" % [
					rift_dmg, rift_t.unit_name], "#b0a8e0")
				if rift_result.died:
					_stat("enemy_deaths")
					_sfx("death", -4.0)
					_message("%s falls!" % rift_t.unit_name)
					_log("† %s dies" % rift_t.unit_name, "#e05050")
		if ab.delay_push > 0.0:
			strike_target.next_time += ab.delay_push * 100.0 / strike_target.effective_speed()
		var status_chance := ab.status_chance
		if not result.died and not ab.applies_status.is_empty() \
				and randf() <= status_chance:
			var turns: int = ab.applies_status["turns"]
			if is_perfect and ab.perfect_id == "status_plus":
				turns = 4
			# BATCH HW §3 — one turn more on a Perfect (Charge's Daze: 2, and 3).
			elif is_perfect and ab.perfect_id == "status_one_more":
				turns += 1
			# Cinder Trail (Batch AR): the free bolt carries more fire —
			# and more drain. It lengthens FIREBALL'S OWN Burn now; the
			# old "embers onto a second enemy" reading survives on the
			# Rune of the Cinder Trail, below.
			if ab.display_name == "Fireball" and attacker.cinder_trail_ranks > 0:
				turns += attacker.cinder_trail_ranks
			var status_meta := 0
			if ab.applies_status["id"] == "burn":
				status_meta = int(round((CRIT_CHANCE + attacker.crit_bonus) * 100))
			# Umbral Mirror: an enemy's debuff can rebound onto itself
			# (and the reflection is the Occultist's work — it feeds Ruin).
			var mirror_r := _max_hero_rank("mirror_ranks")
			if not attacker.is_hero and strike_target.is_hero and mirror_r > 0 \
					and BattleUnit.DEBUFF_IDS.has(ab.applies_status["id"]) \
					and randf() < 0.01 * mirror_r:
				_log("   → Talent: Umbral Mirror — the %s rebounds onto %s" % [
					ab.applies_status["id"].capitalize(), attacker.unit_name],
					"#b0a8e0")
				_apply_status(attacker, ab.applies_status["id"], turns, status_meta,
					_dot_tick(ab.applies_status["id"], attacker))
				_gain_ruin(attacker, _old_gods_mark())
			else:
				# Pommel Strike's perfect (Batch AH) is the Stun landing on an
				# unbroken boss — reliability where it was a parry buff.
				var rb_depth := strike_target.sunder_depth()
				var ks_was_frozen := strike_target.has_status("frozen")
				_apply_status(strike_target, ab.applies_status["id"], turns, status_meta,
					_dot_tick(ab.applies_status["id"], attacker), attacker,
					is_perfect and ab.display_name == "Pommel Strike")
				# BATCH KS §1 — AND A MOVE THAT LAYS MORE THAN ONE STACK lays each through the same door (`Ability.status_stacks`,
				# Entomb's two), until one freezes the body: that freeze took the pile, and the landing ends.
				for _ks_i in maxi(ab.status_stacks - 1, 0):
					if strike_target.dead or (not ks_was_frozen and strike_target.has_status("frozen")):
						break
					_apply_status(strike_target, ab.applies_status["id"], turns, status_meta,
						_dot_tick(ab.applies_status["id"], attacker), attacker)
				_note_debuff_applied(attacker, ab.applies_status["id"])
				# BATCH HF — RENDING BLOWS: a Crushing Blow on an enemy that was
				# ALREADY Sundered deepens it, up to the rune's three. Read before
				# the Sunder above landed, so the first Crushing Blow lays one deep
				# and each after it one more; the power the armor line reads is the
				# depth (`unit.sunder_depth`), and the chip says it.
				if ab.display_name == "Crushing Blow" and attacker.rune_rending_blows > 0.0 \
						and rb_depth > 0 and strike_target.has_status("sunder"):
					var rb_to := mini(rb_depth + 1,
						maxi(int(round(attacker.rune_rending_blows)), 1))
					if rb_to > rb_depth:
						strike_target.update_status("sunder", "D%d" % rb_to,
							"-%d%% armor (Sundered %d deep)." % [
								mini(int(round(BattleUnit.SUNDER_STEP * 100.0)) * rb_to, 100),
								rb_to], rb_to)
						_log("   → Rune: Rending Blows — the Sunder on %s deepens to %d (%d%% of its armor gone)" % [
							strike_target.unit_name, rb_to,
							mini(int(round(BattleUnit.SUNDER_STEP * 100.0)) * rb_to, 100)],
							"#e0a050")
				# Deep Chill (Batch AS): Frostbolt lays TWO stacks, not one —
				# the free pump doubles, so the build is two casts instead of
				# four. The extra goes through the same door as the first, so
				# Rime, Frigid Grip and the freeze cascade all behave.
				if ab.display_name == "Frostbolt" and attacker.deep_chill_ranks > 0 \
						and not strike_target.dead:
					for _dc_i in attacker.deep_chill_ranks:
						if not strike_target.dead:
							_apply_status(strike_target, "chilled", 3, 0, 0, attacker)
				_blow_old_gods(attacker, ab, strike_target, ab.applies_status["id"])
				# BATCH EZ §1 — OPEN WOUND. Shadowrend marks EVERY enemy,
				# not the one it struck. **It runs beside the Wrath branch
				# rather than inside it** because the mark it lays on the
				# OTHER enemies is not a debuff any of them was dealt —
				# nothing struck them — so it cannot ride a condition
				# testing what this blow applied to this body.
				if attacker.rune_open_wound > 0 and attacker.is_hero \
						and ab.display_name == "Shadowrend":
					for ow_e in enemies:
						if not _pickable(ow_e) or ow_e == strike_target:
							continue
						_gain_ruin(ow_e, _old_gods_mark())
			# Empowered Hex: the curse can set the rot in.
			if ab.display_name == "Hex of Ruin" and attacker.emp_hex_ranks > 0 \
					and not strike_target.dead \
					and randf() < 0.01 * attacker.emp_hex_ranks:
				_apply_status(strike_target, "decay", 3, 0, 0, attacker)
				_gain_ruin(strike_target, _old_gods_mark())
				_log("   → Talent: Empowered Hex — Decay takes root in %s" % \
					strike_target.unit_name, "#b0a8e0")
		# Lunge: the stance decides the wound — Aggressive Exposes,
		# Defensive Cripples; Guard Change is how the player picks.
		# UPGRADED (the sm_lunge node landing on a Lunge he already
		# earned): both wounds, whatever guard he holds.
		#
		# BATCH DR §4 — **AND THE STANCE NOW DECIDES WHERE THE BREAK LANDS
		# TOO, WHICH IS THE CARD'S NEW AXIS.** His BREAKER lane is built
		# around a window — Punishment, Off Balance, Guard Breaker,
		# Overpressure and No Quarter all live inside it, and SEVER's
		# cooldown clears against a Broken target so it can be swung through
		# — and not one card in his draft pool opened it. This is that card.
		# The wound above is UNTOUCHED and both riders read the same
		# `_eff_stance`, so a Feigned Guard moves them together.
		if ab.display_name == "Lunge" and not strike_target.dead:
			# BATCH BW: `_eff_stance` — Lunge is an ABILITY whose branch reads
			# the stance, so a Feigned Guard changes which wound it leaves,
			# exactly as it changes Precision Strike's and Feint's branches.
			var lunge_aggr := _eff_stance(attacker) == "aggressive"
			var lunge_hits: Array = ["exposed", "cripple"] \
				if attacker.lunge_upgraded > 0 \
				else ["exposed" if lunge_aggr else "cripple"]
			for lunge_status in lunge_hits:
				_apply_status(strike_target, lunge_status, 3, 0, 0, attacker)
				_note_debuff_applied(attacker, lunge_status)
			# DEPTH: he commits, and all of it goes into the one guard.
			# `take_hit(0, bd)` is the house idiom for Break with no damage
			# — Guard Change's own 15, and Sunder Guard's 40, both land this
			# way — so Overpressure's overflow and the Break announcement
			# behave exactly as they do everywhere else.
			var lg_marks: Array = []
			if lunge_aggr:
				lg_marks = [strike_target]
			else:
				# BREADTH: he does not overreach, so the recovery leaves the
				# whole line off balance. EVERY OTHER enemy — the target
				# already took the cast's own `pressure`, and paying it
				# twice would make the Defensive branch the deeper one and
				# delete the trade the card is sold on.
				lg_marks = enemies.filter(func(e): \
					return _pickable(e) and e != strike_target)
			var lg_bd: int = LUNGE_DEPTH_BD if lunge_aggr else LUNGE_BREADTH_BD
			for lg_hit in lg_marks:
				var lg_res: Dictionary = lg_hit.take_hit(0, lg_bd)
				_stat_bd(attacker, lg_bd)
				lg_hit.float_text("+%d BD" % int(lg_res["bd"]),
					Color(0.8, 0.35, 1.0))
				if lg_res["broke"]:
					_stat("breaks_on_enemies")
					_sfx("break", -3.0)
					_message("%s BREAKS!" % lg_hit.unit_name)
					_log("!! %s BREAKS" % lg_hit.unit_name, "#c070e0")
					await _break_impact()
					_warrior_broke(attacker, lg_hit)
			if not lg_marks.is_empty():
				_log("   → Lunge from the %s guard — %s" % [
					"Aggressive" if lunge_aggr else "Defensive",
					("%d more Break into %s" % [lg_bd, strike_target.unit_name]) \
					if lunge_aggr else \
					("%d Break to %d other enem%s" % [lg_bd, lg_marks.size(),
						"y" if lg_marks.size() == 1 else "ies"])], "#7cc8f0")
		# BATCH BW — SEVER'S COOLDOWN CLEARS AGAINST A BROKEN TARGET, and it
		# is an ordinary attack rider for the same reason Blood Debt's mark
		# below is: it is a 40% strike and a `special` would cost it the
		# whole attack pipeline.
		#
		# `cooldowns.erase` IS THE HOUSE IDIOM for "no cooldown at all" (Hex
		# of Ruin's perfect uses it), and it is correct rather than setting
		# 0 — `start_cooldown` writes `cooldown + 1` because the counter
		# ticks at his next turn start, so a 0 left in the dictionary and an
		# absent key mean the same thing to `ability_ready` and the erase
		# says so plainly.
		#
		# READ **AFTER** THE BLOW LANDS, which is the whole window: a strike
		# that BREAKS the target clears its own cooldown, so the card opens
		# the window and then swings through it. The check is on `broken`
		# alone — Exposed, Crippled and the rest are not the Break window and
		# widening it here would make the Breaker lane's own clause generic.
		# BATCH FK — THE RUNE OF THE LONG BLADE widens the window from the
		# body he struck to the BOARD. The card's own clause is unchanged
		# and is still checked first; the rune only adds the second reading,
		# so a Swordmaster who breaks the thing he hits pays nothing extra
		# for holding it. The check stays on `broken` ALONE for the card's
		# stated reason — Exposed and Crippled are not the Break window.
		if ab.display_name == "Sever" and strike_target.broken:
			attacker.cooldowns.erase(ab.display_name)
			_log("   → Sever: %s is BROKEN, so the cut costs him no cooldown" % \
				strike_target.unit_name, "#7cc8f0")
		elif ab.display_name == "Sever" and attacker.rune_long_blade > 0:
			var lb_broken: BattleUnit = null
			for lb_e in enemies:
				if not lb_e.dead and lb_e.broken:
					lb_broken = lb_e
					break
			if lb_broken != null:
				attacker.cooldowns.erase(ab.display_name)
				_log("   → Rune: the Long Blade — %s is BROKEN somewhere on the field, so the cut costs him no cooldown" % \
					lb_broken.unit_name, "#7cc8f0")
		# BATCH BW — BLOOD DEBT lays its mark here rather than through a
		# `special`, for the BT Arcane Bolt reason: it is an ORDINARY 30%
		# strike and sending it down `_resolve_special` would hand-roll the
		# blow and lose the crit, the armor read, the Break, the parry roll
		# and every talent rider that reads a strike.
		#
		# BATTLE-LONG (-1 turns) AND **NOT** IN `DEBUFF_IDS` — it is a MARK,
		# and `feinted`/`quarry`/`covenant` are there for the same reason: a
		# battle-long entry in that list reads as 999 turns remaining, so a
		# mender's longest-first Cleansing Rite would take it EVERY time.
		#
		# The mark carries the Berserker so a second one cannot collect on
		# the first's debt, and it is applied on a LANDED hit — a missed or
		# blocked Blood Debt marks nothing, which is the ordinary rule for
		# every on-hit rider in this block.
		#
		# THE SHARE RIDES THE STATUS'S POWER AS PERCENTAGE **POINTS** (25, or
		# 35 on a perfect) — Eye of the Storm's idiom, and it is what lets
		# the bleedout site read one number instead of re-deriving whether
		# the cast that laid the mark was perfect turns ago.
		if ab.display_name == "Blood Debt" and not strike_target.dead \
				and not strike_target.is_hero:
			var bd_pct := int(round(100.0 * (BLOOD_DEBT_PERFECT_HEAL \
				if is_perfect else BLOOD_DEBT_HEAL)))
			# BATCH CQ §0 — THE CLAMP, four of five sites overall. The
			# identical apply-then-assign defect CP clamped on Battle
			# Shout, Stabilize and Eye of the Storm: `_apply_status` MAXES
			# the power, the `update_status` under it ASSIGNS, and the
			# bleedout site reads `status_power`. A PLAIN RE-MARK AT 25 ON
			# A STANDING PERFECT MARK OF 35 USED TO CUT THE DEBT BY TEN
			# POINTS, and re-marking is the ordinary thing to do — the mark
			# SURVIVES its own bleedout, so the wound gets re-opened and
			# re-marked as a matter of course. `status_power` returns -1
			# when nothing stands, so a fresh mark always writes. The mark
			# itself, its source and the log are outside the guard: the
			# cast still lands and still names the debt.
			var bd_had: int = strike_target.status_power("blood_debt")
			_apply_status(strike_target, "blood_debt", -1, bd_pct, 0, attacker)
			if bd_pct >= bd_had:
				strike_target.update_status("blood_debt", "BD!",
					"Blood Debt: every time this enemy BLEEDS\nOUT, %s heals %d%% of his maximum\nhealth. The mark SURVIVES the bleedout,\nso a re-opened wound pays again." % [
						attacker.unit_name, bd_pct], bd_pct)
			_log("   → Blood Debt: the debt is named on %s — every bleedout pays %s %d%% of maximum health%s" % [
				strike_target.unit_name, attacker.unit_name, bd_pct,
				" [PERFECT]" if is_perfect else ""], "#e05050")
		# Crushing Blow (Warden talents): resist shred + BD splash. The shred
		# reads a talent field nothing writes since FX, so it is dormant.
		if ab.display_name == "Crushing Blow" and not strike_target.dead \
				and attacker.elem_weak_ranks > 0:
			_apply_elem_weak(strike_target, 20 * attacker.elem_weak_ranks,
				3, attacker)
		# BATCH GN §2 — MAGIC BURST LAYS ELEMENTAL WEAKNESS after its blow
		# lands (a miss or a Block has already left this iteration), so its
		# own hit is not raised and the next non-physical one is.
		if ab.display_name == "Magic Burst" and not strike_target.dead:
			_apply_elem_weak(strike_target, ELEM_WEAK_PCT, ELEM_WEAK_TURNS,
				attacker)
		# BATCH HF — UNRAVEL: the weakness spreads to every enemy, not just the
		# target — the same weakness, through the same door, on each living
		# body, laid after the blow for the same reason (the Burst's own hit is
		# not raised by it). It spreads even when the target fell to the blow:
		# the Burst still went off.
		if ab.display_name == "Magic Burst" and attacker.rune_unravel > 0.0:
			var ur_n := 0
			for ur_e in enemies:
				if not _pickable(ur_e) or ur_e == strike_target:
					continue
				_apply_elem_weak(ur_e, ELEM_WEAK_PCT, ELEM_WEAK_TURNS, attacker)
				ur_n += 1
			if ur_n > 0:
				_log("   → Rune: Unravel — the weakness spreads to %d more %s" % [
					ur_n, "enemy" if ur_n == 1 else "enemies"], "#8fc8e0")
		if ab.display_name == "Crushing Blow" and attacker.sundering_ranks > 0 \
				and attacker.is_hero:
			var splash_bd := int(round(pr * 1.00 * attacker.sundering_ranks))
			if splash_bd > 0:
				var neighbors := _adjacent_enemies(strike_target)
				for foe in neighbors:
					var sd_res: Dictionary = foe.take_hit(0, splash_bd)
					_stat_bd(attacker, splash_bd)
					if bool(sd_res.get("broke", false)):
						_warrior_broke(attacker, foe)
					foe.float_text("+%d BD" % splash_bd, Color(0.8, 0.5, 1.0))
				if not neighbors.is_empty():
					_log("   → Talent: Sundering — %d BD to the %d foe%s Adjacent to %s" % [
						splash_bd, neighbors.size(),
						"" if neighbors.size() == 1 else "s",
						strike_target.unit_name], "#b0a8e0")
		# A bleed spec's perfect pays in RELIABILITY, not magnitude: the
		# 50% roll is waived for the cast. Wildstrikes since Batch AG (all
		# four targets take the full 35), Hack and Slash since AH (all
		# three strikes land their 25 instead of buying a fourth strike).
		var bleed_roll := ab.bleed_chance
		if is_perfect and ab.display_name in ["Wildstrikes", "Hack and Slash"]:
			bleed_roll = 1.0
		# The dead-target check STAYS OUTSIDE the roll. It guarded the
		# `randf()` before Batch AQ split this block, and a draw taken one
		# extra time shifts every later roll in the battle — the cheapest
		# possible way to make an unrelated probabilistic test flap.
		if not strike_target.dead:
			var bleed_amount := 0
			if ab.bleed_build > 0 and randf() <= bleed_roll:
				bleed_amount = ab.bleed_build + attacker.bleed_bonus
			# Bloodletting (Batch AQ): THE one read site for mod_bleed_add.
			# Every hit opens a wound, so it does NOT ride the ability's
			# own bleed roll — it is added alongside whatever that roll
			# gave. Gated on `damage`, because a hit that lands none is not
			# a wound. Bleedout still triggers at 100 by the existing rule,
			# inside _add_bleed_with_burst.
			if ab.damage > 0:
				bleed_amount += attacker.mod_bleed_add + _butcher_bleed(attacker, strike_target)
			bleed_amount += volley_share  # BATCH KB — Volley's share, one call with the card's own
			if wound_opens:
				# feat/butcher-core — the blow that opens a wound adds nothing to it; the bleedout spends it whole.
				_add_bleed_with_burst(strike_target, 0, [], attacker)
			elif bleed_amount > 0:
				_add_bleed_with_burst(strike_target, bleed_amount)
				# BATCH FK — THE RUNE OF THE BUTCHER'S BILL. The wound buys
				# the next swing: a Bleed landed by Hack and Slash rolls the
				# rune's own chance for an EXTRA strike, and the strike is
				# an ordinary one because it is an extra turn of THIS loop
				# rather than a hand-rolled blow — it takes its own crit,
				# its own miss, its own parry and its own bleed roll, which
				# is Berserk's stated rule arriving through the live bound.
				#
				# **IT CANNOT RUN AWAY**, and the bound is one added strike
				# a CAST rather than a fresh roll per added strike: without
				# the latch a bleeding strike that bleeds again would roll
				# again, and Hack and Slash at a 50% bleed roll would have a
				# real tail. One is the card.
				if attacker.rune_butchers_bill > 0 and not butchers_paid \
						and ab.display_name == "Hack and Slash" \
						and randf() <= 0.01 * attacker.rune_butchers_bill:
					butchers_paid = true
					total_hits += 1
					_log("   → Rune: the Butcher's Bill — the wound buys another swing", "#e05050")
		if ab.display_name == "Mocking Blow" and not strike_target.dead:
			var mocker_idx := heroes.find(attacker)
			if mocker_idx >= 0:
				var taunt_turns := MOCKING_BLOW_PERFECT_TURNS if is_perfect else MOCKING_BLOW_TURNS
				_apply_status(strike_target, "mocked", taunt_turns, mocker_idx,
					0, attacker)
				_note_debuff_applied(attacker, "mocked")
				# Provoke widens the net: +2 taunted foes per rank on top
				# of those the base ability already drags in.
				var others := enemies.filter(
					func(e): return _pickable(e) and e != strike_target)
				others.shuffle()
				var taunt_extra := mini(MOCKING_BLOW_EXTRA_TAUNTS + 2 * attacker.provoke_ranks,
					others.size())
				for oi in taunt_extra:
					_apply_status(others[oi], "mocked", taunt_turns, mocker_idx,
						0, attacker)
				if attacker.provoke_ranks > 0 and taunt_extra > 1:
					_log("   → Talent: Provoke — the taunt drags in %d more foes" % \
						taunt_extra, "#b0a8e0")
			# Tank and Spank: the taunt Empowers a random HERO — ALWAYS
			# since Batch AL. Mocking Blow is free and on his rotation
			# constantly, so a chance roll here read as noise rather than
			# tension; nothing was ever planned around it.
			#
			# BATCH DK §2 — BARE `heroes` IS DELIBERATE HERE, AND IT IS THE
			# ONE OF THE FIVE DK LOOKED AT THAT DID NOT WIDEN. The card said
			# "ally" and `CLAUDE.md` cited it as the proof the distinction
			# works; DJ §2 found it walks the four. The TEXT was corrected
			# rather than this collection, because Empower on a beast pays
			# NOTHING: a companion's blows go through `_companion_hit`,
			# which is its own damage path and reads none of the strike
			# loop's multiplier block (the `last_howl_dmg` comment below
			# states the same fact from the other side). MEASURED over 40
			# seeded blows with the chip standing: 34392 against 34392,
			# ratio exactly 1.0000. **DO NOT WIDEN THIS WITHOUT FIRST
			# GIVING `_companion_hit` AN `empower` READ** — widening alone
			# hangs a visible chip on a beast and changes no number, which
			# reads as working and is worse than the narrow word.
			if attacker.tank_spank_ranks > 0:
				var pals := heroes.filter(func(h): return not h.dead)
				if not pals.is_empty():
					var pal: BattleUnit = pals.pick_random()
					_log("   → Talent: Tank and Spank — the taunt Empowers %s" % \
						pal.unit_name, "#b0a8e0")
					_apply_status(pal, "empower", 2)
		# Shrapnel: the second debuff (Cripple rides applies_status above).
		if ab.display_name == "Shrapnel" and not strike_target.dead:
			_apply_status(strike_target, "slow", 4 if is_perfect else 3,
				0, 0, attacker)
		# Poisoned Arrow: layers several stacks at once.
		if ab.display_name == "Poisoned Arrow" and not strike_target.dead:
			for stack_i in (4 if is_perfect else 3):
				_apply_status(strike_target, "poison", 5, 0,
					_dot_tick("poison", attacker), attacker)
		# (Permafrost's old on-hit Frostbite clause left in Batch O — the
		# status lives on where it is CHOSEN: Rime applies it on cast.)
		# Trapper: striking the Survivalist risks a poisoned barb.
		# BATCH FK — TWO RUNES LAND ON THIS LINE. **THIN BLOOD** replaces the
		# quarter chance with certainty (and pays for it at the status door,
		# where his Poison stops dealing damage — HW §3: FK charged it in
		# `_apply_poison`, which the barb below never calls, so the barb the
		# rune buys bit in full); **THE SECOND BARB** cycles the affliction
		# instead of always Poisoning.
		#
		# **THE CYCLE IS STALKING HORSE'S OWN TABLE AND ITS OWN RULE**, which
		# is what the rune's text promises — `STALKING_HORSE_STATUSES`, so
		# EVERY id it can hand out is in `DEBUFF_IDS` by construction and
		# feeds Trapper's breadth term. A second hand-rolled list here would
		# drift from that one and the drift would be silent: an affliction
		# outside the curated list applies, logs, reads as working and pays
		# the multiplier nothing.
		#
		# **THE INDEX LIVES ON THE HUNTER**, for the reason the node's own
		# index does: a per-attacker counter would hand the same body the
		# same affliction twice, which is the opposite of what a breadth
		# passive wants. Its OWN counter and not `stalking_next`, so a
		# Survivalist holding both the card and the rune advances two cycles
		# rather than sharing one — the two are different sources and
		# sharing an index would make the pair narrower than either alone.
		if strike_target.has_engine("trapper") and not attacker.is_hero \
				and not attacker.dead \
				and (strike_target.rune_thin_blood > 0 or randf() < 0.25):
			if strike_target.rune_second_barb > 0:
				var sb_list: Array = STALKING_HORSE_STATUSES
				var sb_id := String(sb_list[strike_target.second_barb_next
					% sb_list.size()])
				strike_target.second_barb_next += 1
				if sb_id == "poison":
					_apply_poison(strike_target, attacker, 5)
				else:
					_apply_status(attacker, sb_id, 3, 0, 0, strike_target)
				_log("   → Rune: the Second Barb — %s takes %s" % [
					attacker.unit_name, String(STATUS_INFO[sb_id][0])], "#70d878")
			else:
				_apply_status(attacker, "poison", 5, 0,
					_dot_tick("poison", strike_target), strike_target)
		# BATCH CH — STALKING HORSE PAYS OUT HERE, BESIDE TRAPPER'S OWN BARB,
		# and the position IS the card: it fires when an attack actually LANDS
		# on him, not when one was declared at him. BL §1 declares an enemy's
		# intent a turn early and re-validates it at resolution, so a version
		# written at the draw would hand out afflictions for blows a stun, a
		# Break or a dead body cancelled.
		#
		# EACH ATTACKER TAKES A DIFFERENT ONE, and the cycle index lives on the
		# HUNTER rather than on the status, so a re-cast inside a standing
		# window does not restart at Poison and hand the same body the same
		# affliction twice — which is exactly the breadth the card is for.
		#
		# EVERY ID IN THE CYCLE IS IN `DEBUFF_IDS`, and that is load-bearing
		# rather than tidy: Trapper's breadth term counts that curated list
		# ONLY, so an affliction outside it would apply, log and read as working
		# while paying his multiplier nothing at all.
		#
		# THE POISON GOES THROUGH `_apply_poison`, so it is HIS poison — his
		# Attack, his Potent Toxins and the Venom lane's carriers all ride it. A
		# bare `_apply_status` here would wear the name and pay none of it,
		# which is Quartermaster's rule arriving through a second door.
		if strike_target.has_status("stalking_horse") \
				and not attacker.is_hero and not attacker.dead:
			var sh_list: Array = STALKING_HORSE_STATUSES
			var sh_id := String(sh_list[strike_target.stalking_next % sh_list.size()])
			strike_target.stalking_next += 1
			if sh_id == "poison":
				_apply_poison(strike_target, attacker, 4)
			else:
				_apply_status(attacker, sh_id, 3, 0, 0, strike_target)
			_log("   → Stalking Horse: %s took the bait — %s" % [
				attacker.unit_name, String(STATUS_INFO[sh_id][0])], "#70d878")
		# BATCH FK — THE RUNE OF THE MARTYR'S ACCRUAL FIRES HERE, beside
		# Trapper's barb and Immolate's ignition, because it is the same
		# kind of clause: something that happens to whoever struck him, read
		# at the site where a blow has actually LANDED.
		#
		# **A LANDED ATTACK, NOT ANY DAMAGE, AND THE NARROWING IS DELIBERATE.**
		# The rune's sentence is "he gains Mercy when he takes damage"; read
		# at `take_hit` it would also pay on every DoT tick, every recoil and
		# every bleedout, which on a five-affliction board is several stacks
		# a turn on a five-stack bar. Bounding it to a blow somebody threw
		# keeps the meter's rate comparable to the passive's own (an ally
		# falling below half) rather than an order of magnitude above it.
		if strike_target.rune_martyr > 0 and not attacker.is_hero \
				and not strike_target.dead:
			_on_martyr_struck(strike_target)
		# Immolate: whoever strikes the burning Pyromancer ignites — and
		# that fresh Burn feeds his own engine, drain and all.
		if strike_target.has_status("immolate") and not attacker.is_hero \
				and not attacker.dead:
			_apply_status(attacker, "burn", 3,
				int(round((CRIT_CHANCE + strike_target.crit_bonus) * 100)),
				_dot_tick("burn", strike_target), strike_target)
		# BATCH BT — HOARFROST ARMOR's retaliation half, beside Immolate's
		# for the reason it belongs there: same shape, other element, and
		# the pair is why the two cards are siblings rather than duplicates
		# (Immolate's fire feeds the Pyromancer's engine, this cold feeds
		# the Cryomancer's, and no Mage holds both spec pools).
		#
		# THE STACKS LAND ON THE ATTACKER, WHICH IS THE WHOLE CARD — a
		# version that chilled the target of HIS OWN casts would read as
		# working while being an entirely different ability. `src` is the
		# armoured hero, so four stacks reached this way become a real HOLD
		# under his Permafrost rather than a plain freeze; and one
		# `_apply_status` call per stack, because that is the branch where
		# four stacks flash-freeze.
		if strike_target.has_status("rimeguard") and not attacker.is_hero \
				and not attacker.dead:
			for _hf_i in HOARFROST_STACKS:
				if attacker.dead:
					break
				_apply_status(attacker, "chilled", 3, 0, 0, strike_target)
			_note_debuff_applied(strike_target, "chilled")
		# Spite (Warden talent): laying hands on him costs — attackers
		# take 30%/rank of the damage they dealt straight back.
		# CROSS-ROW (Batch AL): Spite and Bruising Guard used to be an
		# exclusive fork. In separate rows both are reachable, and taking
		# the second welds them into ONE Break engine — the reflect
		# carries Break equal to half its damage. `spite_break` is the
		# rider's only read site.
		if strike_target.spite_ranks > 0 and final > 0 \
				and not attacker.is_hero and not attacker.dead \
				and attacker != strike_target:
			var spite_dmg := maxi(int(round(
				final * 0.30 * strike_target.spite_ranks)), 1)
			var spite_bd := 0
			if strike_target.spite_break > 0:
				spite_bd = maxi(int(round(spite_dmg * 0.5)), 1)
			# BATCH HY §1c — the talent's return is his: his frame while it deals,
			# inside the attacker's swing, and the swing's back at this block's end.
			var sp_was_src := _dmg_src
			var sp_was_label := _dmg_label
			var sp_was_name := _dmg_src_name
			_dmg_frame(strike_target, "Spite", strike_target.unit_name)
			var spite_res: Dictionary = attacker.take_hit(spite_dmg, spite_bd)
			attacker.float_text("-%d Spite" % spite_dmg, Color(0.9, 0.55, 0.4))
			_log("   → Talent: Spite — %s takes %d damage back" % [
				attacker.unit_name, spite_dmg], "#b0a8e0")
			if spite_bd > 0:
				_stat_bd(strike_target, spite_bd)
				attacker.float_text("+%d BD" % spite_bd, Color(0.8, 0.5, 1.0))
				_log("   → Talent: Bruising Guard — the spite carries %d Break damage" % \
					spite_bd, "#b0a8e0")
			if spite_res.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % attacker.unit_name)
				_log("† %s dies" % attacker.unit_name, "#e05050")
				_on_enemy_death(attacker)
			_dmg_frame(sp_was_src, sp_was_label, sp_was_name)
		# Pyromancer fire package (Batch N kit, re-authored by AR).
		if detonated > 0:
			_log("   → Detonation consumes %d turn%s of Burn (+%d bonus damage)" % [
				det_turns, "" if det_turns == 1 else "s", detonated],
				"#e08850")
		# BATCH BM §2 — POWDER KEG (Pyromancer, Detonation row 8). It
		# reads an accumulated quantity ACROSS CASTS, which is an axis
		# the lane has never had: a share of each blast is banked and
		# rides the next one. (Cataclysm eats the field in ONE blast;
		# this eats time, so the shelf and the row argue rather than
		# repeat.) The bank is SPENT here and refilled below, in that
		# order, so a single Detonation can never pay itself.
		if attacker.powder_keg > 0 and ab.display_name == "Detonation":
			if attacker.keg_bank > 0:
				raw += attacker.keg_bank
				_log("   → Talent: Powder Keg — %d banked damage goes in too" % \
					attacker.keg_bank, "#b0a8e0")
			attacker.keg_bank = int(round(
				(detonated + attacker.keg_bank) * attacker.powder_keg / 100.0))
		# THE REFUND. It belongs to Overburn, not to Detonation — the same
		# helper Wildfire calls — so anything the tree later teaches to eat
		# Burn inherits it without a second implementation.
		if det_turns > 0:
			_overburn_refund(attacker, det_turns)
		if is_perfect and ab.display_name == "Detonation" and not strike_target.dead:
			_apply_status(strike_target, "burn", 2,
				int(round((CRIT_CHANCE + attacker.crit_bonus) * 100)),
				_dot_tick("burn", attacker), attacker)
		# Aftershock: the trigger re-lights what it just emptied — and the
		# refund is what pays for the fire it starts again.
		if ab.display_name == "Detonation" and attacker.aftershock > 0 \
				and not strike_target.dead:
			_apply_status(strike_target, "burn", attacker.aftershock, 0,
				_dot_tick("burn", attacker), attacker)
			_log("   → Talent: Aftershock — the fire relights (%s)" % \
				_laid_words(strike_target, attacker.aftershock), "#b0a8e0")
		if ab.display_name == "Flamewave" and not strike_target.dead:
			# Batch N ignite clause: the wave STARTS fires now — 2 turns
			# (3 perfect), and those already Burning gain the same as an
			# extension. Conflagration adds its turns to either path, and
			# the Rune of the Cinder Trail adds its own on top — the field
			# is an ADDITIVE TURN COUNT, so each pays what it advertises.
			var fw_turns := (3 if is_perfect else 2) + attacker.conflagration_ranks \
				+ attacker.rune_conflagration_ranks
			if strike_target.has_status("burn"):
				var fw := strike_target.get_status("burn")
				var binfo: Array = STATUS_INFO["burn"]
				strike_target.update_status("burn", binfo[1], binfo[3], -1,
					int(fw.turns) + fw_turns)
				strike_target.float_text("Burn +%d turns" % fw_turns, binfo[2])
				_log("   → Flamewave stokes %s's Burn (+%d turns)" % [
					strike_target.unit_name, fw_turns], "#e08850")
			else:
				_apply_status(strike_target, "burn", fw_turns, 0,
					_dot_tick("burn", attacker), attacker)
		# RUNE-ONLY since Batch AR: the Rune of the Cinder Trail was
		# RE-POINTED off cinder_trail_ranks (which the node took for a new
		# meaning) onto its own term, so it still pays the effect it
		# advertises — embers scattered onto a second victim — instead of
		# silently doing something else.
		if ab.display_name == "Fireball" and attacker.is_hero \
				and attacker.rune_cinder_ember > 0:
			var ct_pool: Array = enemies.filter(
				func(e): return _pickable(e) and e != strike_target)
			if not ct_pool.is_empty():
				var ct_t: BattleUnit = ct_pool.pick_random()
				_log("   → Rune: the Cinder Trail — embers drift onto %s" % \
					ct_t.unit_name, "#b0a8e0")
				_apply_status(ct_t, "burn", attacker.rune_cinder_ember, 0,
					_dot_tick("burn", attacker), attacker)
		# Blizzard: 1-2 stacks of Chilled settle on each victim.
		if ab.display_name == "Blizzard" and not strike_target.dead:
			# The perfect buys RELIABILITY, not magnitude (Batch AH): the
			# 1-2 roll is waived and every enemy takes the full 2.
			# Whiteout (Batch AS) replaces the 1-2 roll outright: the storm
			# lays a FLAT 3 on everything, which is three quarters of a freeze
			# across the whole field in one cast.
			var bliz_stacks: int = attacker.whiteout_ranks if attacker.whiteout_ranks > 0 \
				else (2 if is_perfect else randi_range(1, 2))
			for chill_i in bliz_stacks:
				if not strike_target.dead:
					_apply_status(strike_target, "chilled", 3, 0, 0, attacker)
			_note_debuff_applied(attacker, "chilled")
		# Icy Veins — NO NODE AND NO RUNE writes this (Batch AS): kept, gated
		# and reported. The charge is still cleared on every Lance so a stale
		# value could never linger if a later batch re-nodes it.
		if ab.display_name == "Ice Lance" and attacker.is_hero:
			attacker.icy_veins_charge = 0.0
			if result.died and attacker.icy_veins_ranks > 0:
				attacker.icy_veins_charge = 0.15 * attacker.icy_veins_ranks
				_log("   → Talent: Icy Veins — the next Ice Lance hits +%d%%" % \
					int(attacker.icy_veins_charge * 100), "#b0a8e0")
		# Honed Shards moved (Batch AS): it rides the RELEASE now, not the
		# crit, and fires from _hold_release — one implementation, so Shatter
		# and an evicted prison inherit it with no second copy.
		# Explosive Force: a fire crit fans the flames longer.
		if is_crit and ab.dmg_type == "fire" and attacker.explosive_ranks > 0 \
				and not strike_target.dead and strike_target.has_status("burn"):
			var ef := strike_target.get_status("burn")
			var ef_info: Array = STATUS_INFO["burn"]
			strike_target.update_status("burn", ef_info[1], ef_info[3], -1,
				int(ef.turns) + attacker.explosive_ranks)
			_log("   → Talent: Explosive Force — the crit extends the Burn (+%d)" % \
				attacker.explosive_ranks, "#b0a8e0")
		if is_perfect:
			_apply_perfect_bonus(attacker, strike_target, ab, result.died)
		# Retaliation stance: the victim counters with their basic attack.
		if strike_target.has_status("retaliate") and not is_counter \
				and _pickable(strike_target) and _pickable(attacker) and ab.damage > 0:
			strike_target.float_text("RETALIATE", Color(0.95, 0.6, 0.25))
			_log("%s retaliates!" % strike_target.unit_name, "#50c8e0")
			await _wait(0.4)
			await _resolve(strike_target, strike_target.abilities[0], attacker, "good", true)
			_dmg_frame(attacker, ab.display_name)
		_tar_lights(attacker, strike_target)  # BATCH LV — Tarred
		if result.broke:
			await _blow_broke(attacker, strike_target)
		if result.died:
			_stat("hero_deaths" if strike_target.is_hero else "enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % strike_target.unit_name)
			_log("† %s dies" % strike_target.unit_name, "#e05050")
			if strike_target.is_companion:
				_on_beast_death(strike_target)
			elif not strike_target.is_hero:
				_on_enemy_death(strike_target)
			await _wait(0.5)
		# Shatterpoint: a Break torn open on this very hit — the
		# Swordmaster drives straight through with a free Overpower
		# (no Rage, no cooldown; the Rampage/Implosion recast pattern).
		if ab.display_name == "Shatterpoint" and result.broke \
				and attacker.is_hero and not attacker.dead \
				and not strike_target.dead and not battle_over:
			var sp_over := _find_ability(attacker, "Overpower")
			if sp_over != null:
				strike_target.float_text("SHATTERPOINT", Color(0.8, 0.4, 1.0))
				_log("%s: Shatterpoint drives through the Break — free Overpower!" % \
					attacker.unit_name, "#c070e0")
				await _wait(0.4)
				await _resolve(attacker, _free_copy(sp_over), strike_target,
					"good", true)
				_dmg_frame(attacker, ab.display_name)
		# Mark of the Hunt: every strike on the marked prey feeds the
		# hunter's Mana (3% max per hit).
		if attacker.is_hero and attacker.has_engine("pack") \
				and not attacker.dead and strike_target.has_status("hunt_mark") \
				and strike_target.status_power("hunt_mark") == heroes.find(attacker):
			attacker.resource = mini(attacker.resource \
				+ int(attacker.max_resource * 0.03), attacker.max_resource)
			attacker.refresh_bars()
		# Implosion: Detonation can slam twice (free echo strike).
		if ab.display_name == "Detonation" and not is_counter \
				and attacker.is_hero and attacker.implosion_ranks > 0 \
				and not strike_target.dead and not attacker.dead \
				and randf() < 0.03 * attacker.implosion_ranks:
			strike_target.float_text("IMPLOSION", Color(1.0, 0.5, 0.15))
			_log("Talent: Implosion — the Detonation strikes twice!", "#b0a8e0")
			await _wait(0.35)
			await _resolve(attacker, _free_copy(ab), strike_target, "good", true)
			_dmg_frame(attacker, ab.display_name)
		# Cataclysm (capstone): the Detonation chains down the burning
		# field — each link fires at the enemy with the most Burn left
		# for 60% of the link before (damage AND BD), up to 3 extra
		# hits (4 total, HARD CAP). Each link consumes its target's
		# Burn as normal, so the chain starves itself; links pass
		# is_counter so they can never re-chain or re-trigger Implosion.
		if ab.display_name == "Detonation" and not is_counter \
				and attacker.is_hero and attacker.cataclysm > 0 \
				and not attacker.dead and not battle_over:
			var cat_mult := 0.6
			for cat_i in 3:
				if attacker.dead or battle_over:
					break
				var cat_t: BattleUnit = null
				var cat_best := 0
				for cat_e in enemies:
					if not _pickable(cat_e) or not cat_e.has_status("burn"):
						continue
					var cat_turns := int(cat_e.get_status("burn").get("turns", 0))
					if cat_turns > cat_best:
						cat_best = cat_turns
						cat_t = cat_e
				if cat_t == null:
					break
				var cat_ab := _free_copy(ab)
				cat_ab.damage = maxi(int(round(ab.damage * cat_mult)), 1)
				cat_ab.pressure = maxi(int(round(ab.pressure * cat_mult)), 0)
				cat_t.float_text("CATACLYSM", Color(1.0, 0.45, 0.1))
				_log("Capstone: Cataclysm — the blast chains to %s (%d%% power)" % [
					cat_t.unit_name, int(round(cat_mult * 100))], "#e8c860")
				await _wait(0.35)
				await _resolve(attacker, cat_ab, cat_t, "good", true)
				_dmg_frame(attacker, ab.display_name)
				cat_mult *= 0.6
		# Counter Attack: a parry answers back. Untouchable (Defensive
		# stance only) answers with a free Pommel Strike — every parry
		# is also a stun. Batch AK: Riposte answers with a free
		# OVERPOWER instead of a basic Strike, riding the recast
		# machinery Opportunist already used — and Opportunist now
		# answers a parry as well as a whiff. They are the SAME answer
		# bought from two different lanes, so a parry fires ONE
		# counter; the log names the node that paid for it.
		if parried and not is_counter \
				and _pickable(strike_target) and _pickable(attacker):
			var ut_pommel: Ability = _find_ability(strike_target, "Pommel Strike") \
				if (strike_target.untouchable > 0 \
				and strike_target.stance == "defensive") else null
			if ut_pommel != null:
				_log("Capstone: Untouchable — %s's wall answers with the pommel!" % \
					strike_target.unit_name, "#50c8e0")
				await _wait(0.4)
				await _resolve(strike_target, _free_copy(ut_pommel), attacker,
					"good", true)
				_dmg_frame(attacker, ab.display_name)
				if attacker.dead:
					break
			elif strike_target.counter_attacks or strike_target.opportunist > 0:
				var rp_over := _find_ability(strike_target, "Overpower")
				if rp_over != null:
					_log("Talent: %s — %s answers the parry with Overpower!" % [
						"Riposte" if strike_target.counter_attacks \
						else "Opportunist", strike_target.unit_name], "#50c8e0")
					await _wait(0.4)
					await _resolve(strike_target, _free_copy(rp_over), attacker,
						"good", true)
					_dmg_frame(attacker, ab.display_name)
					if attacker.dead:
						break
		# BATCH CH — DRUMFIRE COUNTS ITS FOCUS HERE, INSIDE THE HIT LOOP, and
		# it is BR §1's rule arriving at the Focus engine for the first time.
		# That engine has been called once per CAST since AZ (the post-loop
		# Sharpshooter block below), so every existing multi-hit ability builds
		# ONE stack of Focus however many arrows it throws. This is the only
		# ability in the game that counts hits there, and that IS the card.
		#
		# IT SITS BESIDE THE SPLASH AND SHARES ITS GATE for the same reason:
		# `final > 0` means a MISSED, BLOCKED or absolutely-parried arrow feeds
		# nothing. A meter fed by blows that never landed is not patience.
		#
		# THE STREAK IS ROLLED BACK BETWEEN HITS AND THAT IS LOAD-BEARING.
		# `same_target_turns` is what UNWAVERING's ramp reads and it counts
		# TURNS, not blows — letting three arrows advance it three times would
		# silently triple a shipped node's magnitude off a card that never
		# mentions it. Rolling it back leaves the ramp paying its correct value
		# on each of the three, and the streak advancing exactly once.
		if attacker.is_hero and not is_counter and final > 0 \
				and ab.display_name == "Drumfire" \
				and attacker.has_engine("lethal_aim") \
				and strike_target != null and not strike_target.is_hero \
				and not attacker.dead:
			if hit_i > 0:
				attacker.same_target_turns = maxi(
					attacker.same_target_turns - 1, 0)
			_sharpshooter_focus(attacker, strike_target, ab)
		# BATCH BR §1 — ARCANE ARROWS SPLASHES HERE, INSIDE THE HIT LOOP,
		# AND THAT POSITION IS THE WHOLE RULE. Charges and the effects that
		# ride them count HITS, not casts: a three-shot Aimed Volley spends
		# three of five and splashes three times. Placed after the strike
		# has resolved so a MISSED or BLOCKED hit spends no charge — an
		# arrow that never landed cannot carry anything to a second body,
		# and neither can one an absolute parry zeroed (`final > 0`).
		#
		# IT READS `final`, the damage THIS hit actually dealt, so the half
		# is a real half of a real blow rather than a re-derivation of the
		# ability's nominal damage — the two would drift apart the moment a
		# crit, a resist or an armor read differed between them.
		if attacker.is_hero and not is_counter and ab.damage > 0 \
				and attacker.status_power("arrows") > 0 and final > 0 \
				and not attacker.dead:
			await _arcane_arrow_splash(attacker, strike_target, final)
		# BATCH BU — ANOINTING MARKS HERE, INSIDE THE HIT LOOP, and it sits
		# BESIDE Arcane Arrows' splash for exactly the reason that one does:
		# BR §1's standing rule is that on-hit effects count HITS, not
		# casts, so an ally's three-hit ability applies THREE Ruin. The
		# card's own text says so, because a player will assume per cast.
		#
		# `final > 0` is the same gate the splash uses: a MISSED, BLOCKED or
		# absolutely-parried blow marks nothing, because a blow that never
		# landed cannot carry anything onto a body.
		#
		# `_gain_ruin` refuses a hero target and returns without a living
		# Occultist, so the anointing on a party with no Occultist standing
		# is inert by construction rather than by a second check here.
		#
		# BATCH IC §1b — IT READS `connected`, NOT THE FIGURE: a hit the vow silences
		# still reaches its body (its Break lands), so it still marks, as it did.
		if attacker.is_hero and ab.damage > 0 and connected \
				and not strike_target.is_hero \
				and attacker.has_status("anointed"):
			_gain_ruin(strike_target, ANOINTING_RUIN)
		# BATCH BT — ARCANE ECHO REPEATS HERE, INSIDE THE HIT LOOP, FOR THE
		# SAME REASON ARCANE ARROWS SPLASHES HERE: BR §1's standing rule is
		# that on-hit effects count HITS, not casts, so a three-bolt Barrage
		# echoes THREE times. A player will assume once per cast, which is
		# why the card says otherwise outright.
		# Placed AFTER the strike resolves, so a MISSED, BLOCKED or
		# absolutely-parried hit echoes nothing (`final > 0`) — an echo of a
		# blow that never landed is an echo of nothing. And reading `final`
		# is what makes the echo carry his FULL multiplier: the compounding
		# Resonance curve, a crit, a resist and an armor read are all already
		# in that number, where re-deriving from `ab.damage` would drift from
		# it the moment any of the four differed.
		if final > 0 and not is_counter and not attacker.dead:
			await _arcane_echo_repeat(attacker, ab, final)
		if (ab.random_hits > 0 or ab.multi_hits > 0) and total_hits > 1:
			await _wait(0.45)  # sequential strikes land distinctly
	# BATCH HC §5 — THE CAST'S ONE MOVE OF THE PITY METER: reset if any counted
	# blow critted, else one step if any landed. Every strike of the cast
	# rolled on the meter the cast opened with.
	if pity_landed:
		_note_pity(attacker, pity_crit)
	ctx.attacker = attacker
	ctx.total_hits = total_hits
	ctx.total_dealt = total_dealt
	ctx.enemies_struck = enemies_struck
	ctx.struck_before = struck_before
	ctx._spread_struck = _spread_struck
	ctx.any_crit = any_crit
	ctx.pity_landed = pity_landed
	ctx.pity_crit = pity_crit
	ctx.crit_mass_trips = crit_mass_trips
	ctx.butchers_paid = butchers_paid
	ctx.hit_i = hit_i


# REFACTOR battle-resolve — `_resolve`'s STAGE 8 OF 11, in the order the cast runs: after the strikes, the card's own
# riders (the named releases, the ordinary-attack cards' clauses). Its lines moved from `_resolve` unchanged, one tab
# shallower (they stood in the strike's `else:`); the locals it shares with another stage arrive from `ctx` and leave
# through it (`ResolveCtx`, battle.gd, one a call).
func _resolve_card_riders(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var is_perfect: bool = ctx.is_perfect
	# ---- GLACIAL HOLD: the NAMED RELEASES (Batch AS §1/§2) ----
	# Both sit AFTER the strike loop so every hit is paid on the pile the
	# hold was carrying. Ice Lance keeps its damage, its Break and its
	# always-crit against Frozen — which finally means something, because
	# the release is now a deliberate act with a payoff attached rather
	# than a spell that happens to like frozen targets.
	if ab.display_name == "Ice Lance" and attacker.is_hero and _is_held(target):
		_hold_release(target, "Ice Lance")
	if ab.display_name == "Shatter" and attacker.is_hero:
		for sh_t in _holds.duplicate():
			_hold_release(sh_t, "Shatter")
	# ---- BATCH BT: THE THREE MAGE CARDS THAT ARE ORDINARY ATTACKS ----
	# All three sit AFTER the strike loop, on Ice Lance's own model: the blow
	# is paid on the board as it stood, and only then does the card's clause
	# move that board.
	#
	# STOKE doubles the target's REMAINING Burn turns — the clock, not the
	# tick — so on a fire that stands it multiplies and never adds, which keeps
	# it a multiplier on a bank he built rather than a second Backdraft (which
	# ADDS a flat +2 to every burning enemy). An enemy not alight is set
	# Burning (IE §3b). Overburn read
	# the field BEFORE this line (`inferno_turns` is captured at the top of
	# each strike), so THIS cast is not paid for the turns it just created and
	# every later one is — the ordering rule Detonation has followed since
	# Batch AG, pointed the other way.
	if ab.display_name == "Stoke" and attacker.is_hero \
			and target != null and not target.dead:
		var sk_st: Dictionary = target.get_status("burn")
		var sk_left: int = maxi(int(sk_st.get("turns", 0)), 0)
		if sk_left > 0:
			var sk_mult := STOKE_MULT_PERFECT if is_perfect else STOKE_MULT
			var sk_binfo: Array = STATUS_INFO["burn"]
			target.update_status("burn", sk_binfo[1], sk_binfo[3], -1,
				sk_left * sk_mult)
			target.float_text("Burn x%d" % sk_mult, sk_binfo[2])
			_log("   → Stoke: %s's Burn goes %d turn%s to %d%s" % [
				target.unit_name, sk_left, "" if sk_left == 1 else "s",
				sk_left * sk_mult,
				" [PERFECT]" if is_perfect else ""], "#e08850")
		else:
			# BATCH IE §3b — an enemy not alight is set Burning rather than left as it was.
			_apply_status(target, "burn", STOKE_LIGHT_TURNS,
				int(round((CRIT_CHANCE + attacker.crit_bonus) * 100)),
				_dot_tick("burn", attacker), attacker)
			_note_debuff_applied(attacker, "burn")
			_log("   → Stoke finds no fire on %s, and lights one" % target.unit_name,
				"#e08850")
	# ARCANE BOLT HALVES HIS STACKS *AFTER* THE BLOW, never before: the raw
	# block above multiplied by the meter he walked in with, and halving first
	# would quietly pay him for half of what the card promises. Integer
	# division floors, so 15 leaves 7 — the spend is never generous to itself.
	if ab.display_name == "Arcane Bolt" and attacker.is_hero \
			and attacker.second_resource_name == "Resonance":
		var bo_before := attacker.second_resource
		# BATCH FK — THE RUNE OF THE HALF NOTE moves what the bolt LEAVES
		# BEHIND, not what it is paid. The payout above already read the
		# meter as it stood, so the rune is exactly this one term: three
		# quarters kept instead of a half, written as points added to the
		# constant so `ARCANE_BOLT_KEEP` stays the one authored figure.
		attacker.second_resource = int(floor(bo_before * (ARCANE_BOLT_KEEP
			+ 0.01 * attacker.rune_half_note)))
		attacker.refresh_bars()
		attacker.float_text("Resonance %d" % attacker.second_resource,
			Color(0.8, 0.5, 1.0))
		_log("   → Arcane Bolt spends the storm: %d Resonance to %d" % [
			bo_before, attacker.second_resource], "#b085e0")
	# ARCANE ECHO lays its mark. ONE MARK AT A TIME (Hunter's Mark's rule):
	# marking a second enemy clears the first, so "this target" is never
	# ambiguous and the card cannot be stacked into a field-wide echo. The
	# mark carries `src_name` because the echo is HIS — `_arcane_echo_repeat`
	# refuses to spend another caster's mark.
	if ab.display_name == "Arcane Echo" and attacker.is_hero \
			and target != null and not target.dead:
		for ae_e in enemies:
			if ae_e != target and ae_e.has_status("arcane_echo"):
				ae_e.remove_status("arcane_echo")
		var ae_turns := ARCANE_ECHO_PERFECT_TURNS if is_perfect else ARCANE_ECHO_TURNS
		_apply_status(target, "arcane_echo", ae_turns, 0, 0, attacker)
		var ae_st := target.get_status("arcane_echo")
		if not ae_st.is_empty():
			ae_st["src_name"] = attacker.unit_name
		_log("   → Arcane Echo marks %s: every HIT repeats at %d%% here for %s%s" % [
			target.unit_name, int(ARCANE_ECHO_SHARE * 100), _laid_words(target, ae_turns),
			" [PERFECT]" if is_perfect else ""], "#b085e0")
	# BATCH CB — UNMAKING'S HEAL LOCK, laid AFTER the blow rather than before
	# it. The order is the ability: the strike is what unmakes the thing, and
	# a lock applied first would refuse a heal on a target the cast then
	# failed to reach (a miss, a parry, a death earlier in the same volley).
	# It reaches an ordinary rider site at all because the card carries NO
	# `special` — see its definition in `Classes.draft_ability`.
	#
	# THE REFUSAL ITSELF LIVES IN `unit.heal_amount`, WITH THE OTHER
	# ABSOLUTES (Bloodless, Ancient Pact, Caught Fast, Weight of Ruin, Blight
	# the Well) rather than in the multiplier block below them, because
	# "cannot be healed" is a RULE and not an amount — BM's own words for
	# Weight of Ruin, and this is the same claim arriving from a card.
	if ab.display_name == "Unmaking" and attacker.is_hero \
			and target != null and not target.dead:
		var um_turns := UNMAKING_LOCK_PERFECT_TURNS if is_perfect else UNMAKING_LOCK_TURNS
		_apply_status(target, "unmade", um_turns, 0, 0, attacker)
		_note_debuff_applied(attacker, "unmade")
		_log("   → Unmaking: %s cannot be healed for %s%s" % [
			target.unit_name, _laid_words(target, um_turns),
			" [PERFECT]" if is_perfect else ""], "#b085e0")
	# War Stomp: the tremor rallies the line — allies regain 10% resource
	# (20% on a perfect cast; the damage is a 75-Attack tank's, the
	# party refuel is the real payload).
	if ab.display_name == "War Stomp" and attacker.is_hero and not attacker.dead:
		# BATCH DO: Rallying Cry's WAR STOMP rider is gone with the clause
		# that promised it — War Stomp is a `SPEC_POOLS` trophy. The
		# node's turn-start drip is a stat and stands on its own.
		var stomp_pct := 0.20 if is_perfect else 0.10
		for h in heroes:
			if h.dead or h == attacker or h.resource_name == "":
				continue
			var stomp_gain := maxi(int(h.max_resource * stomp_pct), 1)
			h.resource = mini(h.resource + stomp_gain, h.max_resource)
			h.float_text("+%d %s" % [stomp_gain, h.resource_name], Color(0.5, 0.8, 1.0))
			h.refresh_bars()
		_log("   → War Stomp: allies regain %d%% of their resource%s" % [
			int(round(stomp_pct * 100)),
			" [PERFECT]" if is_perfect else ""], "#70d878")
	ctx.attacker = attacker


# REFACTOR battle-resolve — `_resolve`'s STAGE 9 OF 11, in the order the cast runs: after the strikes, the attacker's
# own after-effects: recoil, Siphon, lifesteal. Its lines moved from `_resolve` unchanged, one tab shallower (they stood
# in the strike's `else:`); the locals it shares with another stage arrive from `ctx` and leave through it
# (`ResolveCtx`, battle.gd, one a call).
func _resolve_after_effects(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var is_perfect: bool = ctx.is_perfect
	var total_dealt: int = ctx.total_dealt
	var enemies_struck: int = ctx.enemies_struck
	# Post-strike attacker effects (skipped if a counter felled the attacker).
	var recoil_pct := ab.recoil_base
	# Volatility: escalation's bill. It is a SET, not an add — the node says
	# Cannon's recoil "rises to 25%", so volatility_recoil IS the new
	# percentage and Cannon is the only ability it touches (Batch AT).
	if attacker.volatility_recoil > 0 and ab.display_name == "Arcane Cannon":
		recoil_pct = 0.01 * attacker.volatility_recoil
	# Magi's Wrath: spreading the storm dissipates its backlash.
	if ab.display_name == "Magi's Wrath":
		recoil_pct = maxf(recoil_pct - 0.03 * enemies_struck, 0.0)
	# Mirrorbound (Batch AQ): THE one read site for mod_recoil. It is added
	# AFTER Magi's Wrath's per-hit fade so the modifier's quarter is never
	# dissipated by an ability's own rule — the bargain says a quarter comes
	# back, and a quarter comes back. The backlash is paid through
	# take_tick_damage below, which is not a strike, so RECOIL CANNOT ITSELF
	# RECOIL; and a lethal one still passes through Ashes of Al'ar's guard
	# inside take_tick_damage exactly as a native recoil does.
	recoil_pct += attacker.mod_recoil
	if recoil_pct > 0.0 and not attacker.dead:
		var recoil := maxi(int(round(total_dealt * recoil_pct)), 1)
		# BATCH BM §2 — BLOWBACK (Arcanist, Overload row 8): THE BILL
		# BECOMES AN ASSET. Recoil is the lane's whole cost — Volatility
		# raises it, Feedback Loop pays it in Mana — and this REDIRECTS it
		# outward instead. It sits ABOVE Unity and Feedback Loop because a
		# recoil sent at the enemy team is not a recoil the party can
		# split or pay for; whatever it takes, they never see.
		if attacker.blowback > 0:
			var out: int = mini(int(round(recoil * attacker.blowback / 100.0)), recoil)
			var bl_targets := enemies.filter(func(e): return _pickable(e))
			if out > 0 and not bl_targets.is_empty():
				recoil -= out
				# BATCH IS §3a — the fourth split of the shape, dormant (no writer of `blowback`): what goes
				# outward is what was taken off the recoil, exactly, in the warband's order.
				var bl_shares := _split_shares(out, bl_targets, null)
				for bl_sh in bl_shares:
					var bl_e: BattleUnit = bl_sh[0]
					var each: int = bl_sh[1]
					if each <= 0:
						continue
					_dmg_frame(attacker, "Blowback", attacker.unit_name)
					bl_e.take_tick_damage(each, "-%d" % each, Color(0.8, 0.5, 1.0))
					_stat("dmg_hero_%s" % attacker.unit_name, each)
					if bl_e.dead:
						_on_enemy_death(bl_e)
				_dmg_frame(attacker, ab.display_name)
				_log("   → Talent: Blowback — the recoil goes outward (%s)" % \
					_shares_text(bl_shares), "#b0a8e0")
			if recoil <= 0:
				recoil = 0
		# Unity binds recoil too: the backlash splits across the party — exactly (IS §3a), the remainder
		# staying with the hero who recoils, and a recoil of nothing is nothing for everyone.
		if attacker.has_status("unity"):
			var bound := heroes.filter(func(h): return not h.dead)
			if bound.size() > 1:
				var ur_shares := _split_shares(recoil, bound, attacker)
				var ur_own := 0
				for ur_sh in ur_shares:
					var h: BattleUnit = ur_sh[0]
					var ur_share: int = ur_sh[1]
					if h == attacker:
						ur_own = ur_share
						continue
					if ur_share <= 0:
						continue
					if h.take_tick_damage(ur_share, "-%d Unity" % ur_share,
							Color(0.95, 0.85, 0.4)):
						_stat("hero_deaths")
						_sfx("death", -4.0)
						_log("† %s dies" % h.unit_name, "#e05050")
				recoil = ur_own
		# Feedback Loop (talent): part of the backlash is paid as Mana
		# instead of health (pairs with Conversion — self-harm into fuel).
		# ADDITIVE — the counter is percentage POINTS of the recoil.
		# PERFECT CONVERSION (capstone) takes ALL of it: his self-harm stops
		# being harm, which is the natural end of the Entropy lane. It is
		# folded in here rather than given its own block so there is exactly
		# ONE place the recoil-into-Mana rate is decided.
		var fb_pct := 0.01 * (attacker.feedback_ranks + attacker.rune_feedback_ranks)
		if attacker.perfect_conversion > 0:
			fb_pct = 1.0
		if fb_pct > 0.0 and attacker.resource_name == "Mana":
			var fb_mana := mini(int(round(recoil * fb_pct)),
				mini(attacker.resource, recoil))
			if fb_mana > 0:
				attacker.resource -= fb_mana
				recoil -= fb_mana
				attacker.float_text("-%d Mana" % fb_mana, Color(0.5, 0.7, 1.0))
				_log("   → Talent: %s — %d of the recoil paid as Mana" % [
					"Perfect Conversion" if attacker.perfect_conversion > 0 \
						else "Feedback Loop", fb_mana], "#b0a8e0")
		recoil = _rootbound_precut(attacker, recoil)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var recoil_died := attacker.take_tick_damage(recoil, "-%d Recoil" % recoil,
			Color(1.0, 0.4, 0.5))
		_log("   → %s recoils for %d" % [attacker.unit_name, recoil], "#e08850")
		if recoil_died:
			_stat("hero_deaths")
			_sfx("death", -4.0)
			_message("%s is consumed by their own power!" % attacker.unit_name)
			_log("† %s dies" % attacker.unit_name, "#e05050")
	# SIPHON (Batch AT): the Entropy lane's Mana income, and the reason
	# losing Stabilize does not starve him — he drinks Mana out of the
	# damage he deals instead of out of stacks he vents. ADDITIVE, the
	# counter is percentage POINTS of the damage dealt.
	if attacker.siphon_ranks > 0 and total_dealt > 0 \
			and attacker.resource_name == "Mana" and not attacker.dead:
		var sip := maxi(int(round(total_dealt * 0.01 * attacker.siphon_ranks)), 1)
		var sip_was := attacker.resource
		attacker.resource = mini(attacker.resource + sip, attacker.max_resource)
		var sip_got := attacker.resource - sip_was
		if sip_got > 0:
			attacker.float_text("+%d Mana" % sip_got, Color(0.5, 0.7, 1.0))
			attacker.refresh_bars()
			_log("   → Talent: Siphon — %s draws %d Mana from the wound" % [
				attacker.unit_name, sip_got], "#b0a8e0")
	# BATCH JW §2 — A WARBAND BODY's LIFESTEAL IS A WARBAND HEAL (the Bone Shepherd's Soul Leech): it asks its share of what
	# landed, no more than the pool holds unspent, and pays a point of Malice for every point of health it restores (JJ §3's
	# rule, `_warband_leech`) — so healing himself and raising his dead draw on one bar. A hero's is unchanged.
	if ab.lifesteal > 0.0 and total_dealt > 0 and not attacker.dead and not attacker.is_hero:
		_warband_leech(attacker, ab, int(total_dealt * ab.lifesteal))
	elif ab.lifesteal > 0.0 and total_dealt > 0 and not attacker.dead:
		var leech := int(total_dealt * ab.lifesteal * (1.5 if is_perfect else 1.0))
		attacker.heal_amount(leech)
		attacker.float_text("+%d" % leech, Color(0.4, 0.9, 0.45))
		_log("   → %s leeches %d HP" % [attacker.unit_name, leech], "#70d878")
	# Vampiric Rune (rune_lifesteal, its only read site): every damaging
	# strike drinks, on top of any ability lifesteal.
	if attacker.rune_lifesteal > 0.0 and total_dealt > 0 and not attacker.dead:
		var rl_leech := maxi(int(total_dealt * attacker.rune_lifesteal), 1)
		attacker.heal_amount(rl_leech)
		attacker.float_text("+%d" % rl_leech, Color(0.4, 0.9, 0.45))
		_log("   → Rune: %s drinks %d HP" % [attacker.unit_name, rl_leech], "#70d878")
	if ab.heal_missing > 0.0 and not attacker.dead:
		var drain_frac := 0.45 if is_perfect else ab.heal_missing
		var missing_hp := attacker.max_hp - attacker.hp
		if missing_hp > 0:
			var drained := maxi(int(missing_hp * drain_frac), 1)
			attacker.heal_amount(drained)
			attacker.float_text("+%d" % drained, Color(0.4, 0.9, 0.45))
			_log("   → %s drains %d HP" % [attacker.unit_name, drained], "#70d878")
	ctx.attacker = attacker


# REFACTOR battle-resolve — `_resolve`'s STAGE 10 OF 11, in the order the cast runs: after the strikes, the engines',
# passives' and companions' riders. Its lines moved from `_resolve` unchanged, one tab shallower (they stood in the
# strike's `else:`); the locals it shares with another stage arrive from `ctx` and leave through it (`ResolveCtx`,
# battle.gd, one a call).
func _resolve_engine_riders(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var target: BattleUnit = ctx.target
	var grade: String = ctx.grade
	var is_counter: bool = ctx.is_counter
	var dmg_mult: float = ctx.dmg_mult
	var is_perfect: bool = ctx.is_perfect
	var strike_targets: Array = ctx.strike_targets
	var calib_missing: int = ctx.calib_missing
	var total_dealt: int = ctx.total_dealt
	var kj_braced: Array = ctx.kj_braced
	var any_crit: bool = ctx.any_crit
	var crit_mass_trips: int = ctx.crit_mass_trips
	# Survivalist on-hit package: Shrapnel's poison (perfect adds Slowed),
	# Hamstring's trio, Coated Blades on basics, Venom Coating on all.
	if attacker.is_hero and attacker.has_engine("trapper") \
			and ab.damage > 0 and not is_counter:
		var sv_turns := 4 if is_perfect else 3
		for sv_t in [target, second_target, third_target]:
			if sv_t == null or sv_t.dead or sv_t.is_hero:
				continue
			if ab.display_name == "Shrapnel Charge":
				_apply_poison(attacker, sv_t, sv_turns)
				if is_perfect:
					_apply_status(sv_t, "slow", sv_turns, 0, 0, attacker)
			if ab.display_name == "Hamstring":
				_apply_status(sv_t, "slow", sv_turns, 0, 0, attacker)
				_apply_status(sv_t, "exposed", sv_turns, 0, 0, attacker)
				_hit_and_run(attacker)
			if attacker.coated_blades + attacker.rune_coated_blades > 0 and ab.cost == 0:
				_apply_poison(attacker, sv_t, 2)
				# THE CARRIER (Batch BA): the blade is oiled, and what is on it
				# does two things to the body it opens.
				_apply_status(sv_t, "cripple", 2, 0, 0, attacker)
			if attacker.has_status("venom_coat"):
				_apply_poison(attacker, sv_t, 5)
	# BATCH BV — LOADED SHOT, AND IT IS DELIBERATELY *OUTSIDE* THE SURVIVALIST
	# PACKAGE ABOVE. It first landed inside that block, where it worked
	# perfectly and depended on the caster's PASSIVE rather than on the card:
	# a Loaded Shot in anyone else's hands would have refreshed nothing, silently
	# and without a log line. The card is spec-locked today so nothing was
	# reachable in play, but a card whose effect reads the caster's passive is
	# the BT indentation fault wearing a different hat — the effect belongs to
	# the ABILITY. Gated on the display name alone, and placed AFTER the package
	# for the ordering reason that block gave it: everything above may have just
	# applied a fresh affliction, and a refresh running first would leave the
	# turn's own work un-refreshed.
	if ab.display_name == "Loaded Shot" and attacker.is_hero and not is_counter:
		for ls_t in [target, second_target, third_target]:
			if ls_t == null or ls_t.dead or ls_t.is_hero:
				continue
			_loaded_shot_refresh(attacker, ls_t)
			if is_perfect:
				_apply_poison(attacker, ls_t, LOADED_SHOT_PERFECT_POISON_TURNS)
	# BATCH BV — CROSSFIRE ARMS ITS OWN WINDOW, and like Loaded Shot below it is
	# OUTSIDE the passive-gated block it first landed in, for the same reason:
	# the window belongs to the ABILITY, not to whoever is holding a Focus
	# meter. The SPLASH it arms was never passive-gated — it lives in the
	# on-crit rider block — so leaving the arming behind a passive would have
	# been the half that quietly failed.
	#
	# APPLIED AFTER THE STRIKE THAT CARRIED IT, deliberately: the card promises
	# its NEXT turns of crits, and arming it before the loop would let its own
	# opening shot splash, which the description does not claim.
	if ab.display_name == "Crossfire" and attacker.is_hero and not is_counter:
		var cf_turns := CROSSFIRE_PERFECT_TURNS if is_perfect else CROSSFIRE_TURNS
		var cf_info: Array = STATUS_INFO["crossfire"]
		attacker.add_status("crossfire", cf_info[0], cf_info[1], cf_info[2],
			cf_turns, cf_info[3])
		_log("   → Crossfire: for %s every CRIT also rakes 2 other enemies for %d%% of it%s" % [
			_laid_words(attacker, cf_turns), int(round(CROSSFIRE_SHARE * 100.0)),
			" [PERFECT]" if is_perfect else ""], "#e08840")
	# BATCH DS — HEADS DOWN (Sharpshooter draft), riding the same site as
	# Crossfire directly above and for the same reason: it is an ORDINARY
	# ATTACK with a status rider, so keying on `display_name` here keeps the
	# crit, the armour read, the parry roll, the Break and every talent
	# rider that reads a strike. A `special` would have hand-rolled the blow
	# and lost all of it.
	#
	# **THE STATUS IS THE FIRST SILENCE IN THE PROJECT** and it is written
	# as a DOWNGRADE rather than a lost turn — the enemy still acts, it
	# simply cannot reach past its basic attack. That is what keeps it from
	# being a fourth Stun beside Bola, Deadfall and Pommel Strike, and it is
	# why it is NOT in `_apply_status`'s boss carve-out: a boss that loses
	# its whole turn is the thing that carve-out exists to refuse, and this
	# never takes one.
	#
	# THE REFUSAL ITSELF IS ONE CONDITION IN `_intent_ability_usable` and
	# NOTHING IN `_choose_enemy_action` — BL §1 forbids touching the
	# selection policy, so the enemy still chooses freely and the
	# downgrade happens at re-validation, where the existing fallback log
	# and `intent_fallback` counter already say what happened.
	if ab.display_name == "Heads Down" and attacker.is_hero \
			and not is_counter and target != null and not target.is_hero \
			and not target.dead:
		var hd_turns := HEADS_DOWN_PERFECT_TURNS if is_perfect else HEADS_DOWN_TURNS
		_apply_status(target, "heads_down", hd_turns, 0, 0, attacker)
		_log("   → Heads Down: for %s %s can bring nothing but its basic attack to bear%s" % [
			_laid_words(target, hd_turns), target.unit_name,
			" [PERFECT]" if is_perfect else ""], "#b09070")
	# QUARTERMASTER (Batch BA §2, replacing Plague Bearer): his ALLIES' basic
	# attacks also carry his poison — he oils their blades before the fight.
	# It is party-wide CRAFT with nothing self-propagating, which is what
	# keeps it out of the contagion space Plague Bearer occupied.
	#
	# THE POISON IS HIS, AND THAT IS THE LOAD-BEARING PART: it is applied
	# with the SURVIVALIST as `src`, so the tick reads HIS Attack and HIS
	# Potent Toxins, the carriers his Venom lane bought come with it, and the
	# sim credits the tick to the Survivalist rather than to whoever swung.
	if attacker.is_hero and not attacker.is_companion \
			and not attacker.has_engine("trapper") \
			and ab.damage > 0 and ab.cost == 0 and not is_counter:
		var qm_h := _living_hero_with("quartermaster")
		if qm_h != null:
			for qm_t in [target, second_target, third_target]:
				if qm_t == null or qm_t.dead or qm_t.is_hero:
					continue
				_apply_poison(qm_h, qm_t, 2)
				_log("   → Quartermaster: %s's blade carries %s's poison" % [
					attacker.unit_name, qm_h.unit_name], "#70d878")
	# BATCH FO §2 — THE SHARED MARK, AND IT SITS BESIDE THE ENGINE RATHER
	# THAN INSIDE IT. `_sharpshooter_focus` is the HOLDER's own engine and
	# does the streak bookkeeping (`same_target_turns`, Reacquire, the
	# switch rules); an ally's blow moves none of that and must not be able
	# to. It reads the same gate the block below reads — a damaging,
	# non-counter cast at a live enemy — so **his own shot and an ally's are
	# counted by ONE rule**: neither asks whether the blow landed, both fire
	# once per CAST (the AZ rule), and the two can therefore never disagree
	# about what "attacked the mark" means.
	if attacker.is_hero and ab.damage > 0 and not is_counter \
			and target != null and not target.is_hero:
		_shared_mark_focus(attacker, target)
	# Sharpshooter: the Focus engine, the promised shot's spending, the
	# pin, the called spot, and the spray's echo.
	#
	# BATCH CH — DRUMFIRE IS EXCLUDED HERE AND ONLY HERE. It has already fed
	# the engine ONCE PER LANDED ARROW inside the hit loop above, so leaving
	# it in this post-loop call as well would pay it a FOURTH time off a cast
	# that threw three. The exclusion is BY NAME at the one site rather than a
	# flag on the ability, because it is a statement about where this card's
	# Focus is counted and not a property another card should be able to
	# inherit by accident.
	if attacker.is_hero and attacker.has_engine("lethal_aim") \
			and ab.damage > 0 and not is_counter and not _focus_safe(ab) \
			and ab.display_name != "Drumfire" \
			and target != null and not target.is_hero:
		_sharpshooter_focus(attacker, target, ab)
		# BATCH BV — CALIBRATING SHOT: Focus equal to a share of the target's
		# MISSING health. THE ZERO AGAINST A FULL-HEALTH TARGET IS THE DESIGN,
		# not a failure to fire, and the log says so rather than staying silent
		# — a card that pays nothing without explaining itself reads as broken.
		#
		# MEASURED AFTER HIS OWN BLOW LANDED, which is what makes it accelerate
		# hardest exactly when the target is about to die and clear his meter:
		# a killing Calibrating Shot pays the full share of maximum health. It
		# is added ON TOP of the ordinary engine above rather than replacing it,
		# so Muscle Memory, Unwavering and Quarry's Mark all still pay.
		if ab.display_name == "Calibrating Shot":
			var cs_pct := CALIBRATING_SHOT_PERFECT_PCT if is_perfect else CALIBRATING_SHOT_PCT
			var cs_missing := calib_missing
			var cs_gain := int(round(cs_missing * cs_pct))
			if cs_gain > 0:
				_gain_focus(attacker, cs_gain)
				_log("   → Calibrating Shot: %d Focus, %d%% of the %d health %s had already lost%s" % [
					cs_gain, int(round(cs_pct * 100.0)), cs_missing,
					target.unit_name,
					" [PERFECT]" if is_perfect else ""], "#7ba8e8")
			else:
				_log("   → Calibrating Shot: %s %s, so the range pays nothing" % [
					target.unit_name, "was unhurt when the shot left" if cs_missing <= 0
					else "had lost only %d health when the shot left" % cs_missing], "#909090")
		if ab.display_name == "Pinning Shot" and not target.dead:
			_apply_status(target, "dazed", 3, 0, 0, attacker)
		if ab.display_name == "Called Shot" and not target.dead:
			match called_mode:
				"break":
					target.take_hit(0, 30)
					_stat_bd(attacker, 30)
					target.float_text("+30 BD", Color(0.8, 0.35, 1.0))
					_log("   → Called Shot cracks the Break meter", "#e0a050")
				"exposed":
					_apply_status(target, "exposed", 3, 0, 0, attacker)
				_:
					_apply_status(target, "sunder", 2, 0, 0, attacker)
			called_mode = ""
		# Spray of Arrows: `spray` is HOW MANY extra enemies the shot finds
		# (Batch AZ, 2). It is also the one node that still hands Focus a
		# ceiling, and that cap is what the breadth costs.
		if attacker.spray > 0 and ab.multi_hits == 0 and ab.random_hits == 0:
			var sp_pool := enemies.filter(
				func(e): return _pickable(e) and e != target)
			for _sp_i in attacker.spray:
				if sp_pool.is_empty():
					break
				var sp_t: BattleUnit = sp_pool.pick_random()
				sp_pool.erase(sp_t)
				var sp_raw := ab.damage * 0.005 * attacker.attack \
					* randf_range(0.9, 1.1)
				sp_raw *= 1.0 - float(sp_t.resists.get("physical", 0.0))
				var sp_final := maxi(int(round(sp_raw \
					* (1.0 - sp_t.effective_armor()))), 1)
				var sp_res: Dictionary = sp_t.take_hit(sp_final, 0)
				sp_t.float_text("%d Spray" % sp_final, Color(0.9, 0.75, 0.55))
				_log("   → Spray of Arrows: %d to %s" % [sp_final,
					sp_t.unit_name], "#d8b880")
				if sp_res.died:
					_stat("enemy_deaths")
					_sfx("death", -4.0)
					_message("%s falls!" % sp_t.unit_name)
					_log("† %s dies" % sp_t.unit_name, "#e05050")
					_on_enemy_death(sp_t)
	# BATCH GM §1 — THE HELD BREATH IS SPENT WHERE IT PAYS, AND NOWHERE ELSE.
	# Its countdown sat inside the Lethal Aim block above until GM, so a hero
	# without that engine was paid the promised shot on EVERY attack for the
	# rest of the fight and never spent it — a Sharpshooter who dropped his
	# rune kept Hold Breath in his lineage kit, and GL drove the mean hit from
	# 15.0 to 26.2 over six shots. **THE GATE HERE IS THE PAYOUT'S OWN**: the
	# guaranteed critical and the ignored armor are read for any damaging
	# cast that is not a counter, so the same cast is what spends one shot.
	# That also closes the same hole for a Lethal Aim holder, whose area
	# casts, Called Volley and Drumfire took the promised shot on every
	# target and kept the breath, because the engine block leaves all three
	# out. A status whose expiry lives in an engine is a status that never
	# expires for anyone who does not hold it.
	if attacker.has_status("held_breath") and ab.damage > 0 and not is_counter:
		var hb_left := attacker.status_power("held_breath") - 1
		if hb_left <= 0:
			attacker.remove_status("held_breath")
			_log("   → the held breath releases", "#909090")
		else:
			var hb_info: Array = STATUS_INFO["held_breath"]
			attacker.update_status("held_breath", "HB%d" % hb_left,
				hb_info[3], hb_left)
	# Hunter's Instinct: each empowered shot also tends every beast.
	if ab.display_name == "Quick Shot" and not is_counter \
			and attacker.has_status("instinct"):
		for hi_b in _beasts(attacker):
			var hi_heal: int = hi_b.heal_amount(int(hi_b.max_hp * 0.15))
			hi_b.float_text("+%d" % hi_heal, Color(0.4, 0.9, 0.45))
			hi_b.refresh_bars()
			_log("   → Instinct mends %s for %d" % [
				hi_b.unit_name, hi_heal], "#70d878")
		var hi_left := attacker.status_power("instinct") - 1
		if hi_left <= 0:
			attacker.remove_status("instinct")
			_log("   → Hunter's Instinct is spent", "#909090")
		else:
			var hi_info: Array = STATUS_INFO["instinct"]
			attacker.update_status("instinct", "HI%d" % hi_left,
				hi_info[3], hi_left)
	# The hunter's beasts strike alongside him (The Pack: both fire; a beast
	# whose prey just fell picks the next weakest).
	#
	# **BATCH HB §3 — EVERY HUNTER'S COMPANION FIGHTS, NOT ONLY PACK BOND'S.**
	# This block sat inside `has_engine("pack")` because until HB only Pack
	# Bond brought a companion (Call the Wilds aside, whose beast therefore
	# stood and never struck with its hunter). Every Hunter but the
	# Sharpshooter summons one from the class kit now, and a companion that
	# never strikes is not a companion — so the STRIKE is the companion's and
	# reads no engine. **WHAT PACK BOND DEEPENS IS UNCHANGED AND STAYS ITS**:
	# the blow's Loyalty step reads a meter only the engine grows
	# (`_gain_loyalty`), the three boons read `_bond_reach`, and the two
	# ghost strikes below stay inside the engine test exactly as they stood
	# (Ghostpack's `ENGINE_READ` row says its strike rides this block).
	if attacker.is_hero and ab.damage > 0 and not is_counter:
		var comp_target: BattleUnit = target
		var pack_now := _beasts(attacker)
		var pack_bond: bool = attacker.has_engine("pack")
		# BATCH BM §2 — GHOST PACK (Beastmaster, handler row 8). THE
		# BEAST'S ABSENCE BECOMES AN ASSET. Vengeance already inherits a
		# dead beast's BOON; this inherits its STRIKE, so an empty field
		# still fights as a pair. It rides `_ghost_hit`, the bodiless-blow
		# path Call of the Wild already uses, rather than a second
		# implementation — and it only fires when NOTHING stands, which is
		# what keeps it a Handler node instead of a Pack one.
		if pack_bond and pack_now.is_empty() and attacker.ghost_pack > 0 \
				and comp_target != null and not comp_target.dead:
			_log("   → Talent: Ghost Pack — a shape that is not there strikes",
				"#b0a8e0")
			var gp_kind: String = attacker.vengeance_kind \
				if attacker.vengeance_kind != "" else "canis"
			_ghost_hit(attacker, gp_kind, comp_target,
				0.20 * attacker.attack * attacker.ghost_pack / 100.0)
		# BATCH BV — GHOSTPACK (Beastmaster draft). It rides the SAME
		# `_ghost_hit` door the node above uses, which is what makes both
		# credit the hunter: BB §4 repaired that site after AY found it
		# booking damage to nobody, and a second bodiless striker with an
		# implementation of its own would have undone the repair silently.
		#
		# EVERY KIND IN `kinds_summoned`, STANDING OR NOT — the reading the
		# card's own text carries, decided rather than inferred. Excluding the
		# ones currently standing would make the ability get SMALLER the moment
		# a beast arrived, so a Pack build with two out would be paid LESS than
		# one with none. It reuses AY's ledger rather than writing a second one
		# that could disagree about what "summoned this battle" means.
		#
		# IT STACKS WITH THE GHOST PACK NODE ABOVE rather than replacing it.
		# The two answer different questions — the node covers the beastless
		# case permanently at 60%, the card pays for having ROTATED, for 3
		# turns — so a Beastmaster holding both while standing beastless gets
		# both. FLAGGED IN THE CHANGELOG rather than pre-tuned, per the
		# standing testing scope.
		if pack_bond and attacker.has_status("ghostpack") and comp_target != null \
				and not comp_target.dead:
			for gpk in _pack_kinds(attacker):
				if not attacker.kinds_summoned.has(gpk):
					continue
				if comp_target.dead:
					break
				await _ghost_hit(attacker, gpk, comp_target,
					GHOSTPACK_SHARE * attacker.attack)
		for cs_b in pack_now:
			if comp_target == null or comp_target.is_hero or not _pickable(comp_target):
				var foes := enemies.filter(func(e): return _pickable(e))
				comp_target = null if foes.is_empty() else _lowest_hp(foes)
			if comp_target == null:
				break
			await _companion_strike(cs_b, comp_target, 1.0, false)
			# Apex Predator: the basic shot looses the beast twice.
			if attacker.apex > 0 and ab.display_name == "Quick Shot" \
					and not cs_b.dead and not comp_target.dead:
				await _companion_strike(cs_b, comp_target, 1.0, false)
	# BATCH KJ — A HUNKERED BODY STRIKES BACK (Frozen Stance, Moss Shell) at each hero who hits it in melee with a
	# physical blow, with `BRACE_STRIKE_FRAC` of its basic attack, as a counter. A spell is spared — the page's *"or use
	# spells"* — and a spell is a blow that is not physical, the project's one reading of the word (`CHANNEL_SPARES_PHYSICAL`).
	# Each braced body the blow struck strikes back — the one it was aimed at and any an area blow caught beside it (the
	# page's *"each hero who hits it in melee"*; `kj_braced`, booked where a strike lands).
	if attacker.is_hero and not attacker.is_companion and not is_counter \
			and not attacker.is_ranged and ab.dmg_type == "physical":
		for kj_b in kj_braced:
			if attacker.dead or kj_b.dead or not kj_b.has_status("hunkered"):
				continue
			await _kj_strike_back(kj_b, attacker)
			_dmg_frame(attacker, ab.display_name)
	# Tripwire: rigged ground bites every attacking melee enemy (Snap
	# Shut / The Whole Forest extend it to ranged; Reinforced Wire and
	# Cruel Devices sharpen it).
	if not attacker.is_hero and not is_counter and total_dealt > 0:
		for trapper in heroes:
			if trapper.dead or not trapper.has_status("tripwire") or attacker.dead:
				continue
			if attacker.is_ranged and trapper.snap_shut == 0 \
					and trapper.whole_forest == 0:
				continue
			# ADDITIVE (Batch BA): wire_ranks and cruel_ranks are both
			# percentage POINTS, so node and rune each pay what they say.
			var ret := maxi(int(total_dealt * 0.75), 1) \
				+ int(0.01 * (trapper.wire_ranks + trapper.rune_wire_ranks) * trapper.attack)
			ret = int(round(ret * (1.0 + 0.01 * (trapper.cruel_ranks
				+ trapper.rune_cruel_ranks))))
			# BATCH HY §1c — THE WIRE IS THE TRAPPER'S: his frame while it rips,
			# inside the attacker's swing, and the swing's frame back after. Under
			# the attacker's own frame it was self-inflicted by identity, so the
			# Reaver, the Leech, the Arbiter and the marks never saw it (GO's item).
			var tw_was_src := _dmg_src
			var tw_was_label := _dmg_label
			var tw_was_name := _dmg_src_name
			_dmg_frame(trapper, String(STATUS_INFO["tripwire"][0]), trapper.unit_name)
			ret = _rootbound_precut(attacker, ret)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			var ret_result: Dictionary = attacker.take_hit(ret, 0)
			_stat("dmg_hero_" + trapper.unit_name, ret)
			attacker.float_text("%d Tripwire" % ret, Color(0.8, 0.65, 0.35))
			_log("   → %s's tripwire rips %s for %d" % [trapper.unit_name,
				attacker.unit_name, ret], "#50c8e0")
			if trapper.bone_breaker > 0 and not attacker.dead:
				attacker.take_hit(0, trapper.bone_breaker)
				_stat_bd(trapper, trapper.bone_breaker)
			if trapper.caught_fast > 0 and not attacker.dead:
				_apply_status(attacker, "caught", trapper.caught_fast,
					0, 0, trapper)
			if ret_result.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % attacker.unit_name)
				_log("† %s dies" % attacker.unit_name, "#e05050")
				_on_enemy_death(attacker)
			_dmg_frame(tw_was_src, tw_was_label, tw_was_name)
	# Corrupted Channeling (talent): a Crippled enemy's violence feeds
	# the party — 25%/rank of the damage it dealt.
	var chan_r := _max_hero_rank("channeling_ranks")
	if not attacker.is_hero and attacker.has_status("cripple") and total_dealt > 0 \
			and chan_r > 0:
		var blessed: BattleUnit = heroes.filter(func(h): return not h.dead).pick_random()
		var leech_heal := maxi(int(round(total_dealt * 0.01 * chan_r)), 1)
		var chan_got: int = blessed.heal_amount(leech_heal)
		blessed.float_text("+%d" % chan_got, Color(0.7, 0.4, 0.9))
		_stat_heal(_living_hero_with("channeling_ranks"), chan_got, blessed)
		_log("   → Talent: Corrupted Channeling — %s heals %d" % [blessed.unit_name,
			chan_got], "#b0a8e0")
	# Resonance builds only on the Mage's own casts — parry counters don't
	# count (they made the Mage "start" battles with a stack).
	if not is_counter:
		_blow_resonance(attacker, ab, any_crit, crit_mass_trips, is_perfect)
	# Rampage: a kill lets it surge onward — an immediate free recast on
	# another enemy. Batch AJ put a CAP on it: once per turn, or twice if
	# the capstone landed on an already-earned Rampage. It used to chain
	# for as long as the kills kept coming, which is a capstone with no
	# ceiling and nothing left for the upgrade path to buy.
	if ab.display_name == "Rampage" and attacker.is_hero and not attacker.dead \
			and target != null and target.dead and not battle_over \
			and attacker.rampage_chains < 1 + attacker.rampage_upgraded:
		attacker.rampage_chains += 1
		var rampage_foes := enemies.filter(func(e): return _pickable(e))
		if not rampage_foes.is_empty():
			var next_target: BattleUnit = rampage_foes.pick_random()
			_message("RAMPAGE surges onward!")
			_log("%s: Rampage surges to %s!" % [attacker.unit_name,
				next_target.unit_name], "#e05050")
			await _wait(0.5)
			await _resolve(attacker, _free_copy(ab), next_target, "good", true)
			_dmg_frame(attacker, ab.display_name)
	# LI — A CARD THAT STRIKES FIRST (`Ability.STRIKES_FIRST`) reaches its own handler here, once its
	# blow has landed on every enemy it names: the handler lays what follows the strike.
	if Ability.STRIKES_FIRST.has(ab.special):
		await _resolve_special(attacker, ab, target, grade, dmg_mult)
	ctx.attacker = attacker


# REFACTOR battle-resolve — `_resolve`'s STAGE 11 OF 11, in the order the cast runs: the close: the saved volley and
# echo put back, the walk home, the idle. Its lines moved from `_resolve` unchanged; the locals it shares with another
# stage arrive from `ctx` and leave through it (`ResolveCtx`, battle.gd, one a call).
func _resolve_close(ctx: ResolveCtx) -> void:
	var attacker: BattleUnit = ctx.attacker
	var ab: Ability = ctx.ab
	var grade: String = ctx.grade
	var is_counter: bool = ctx.is_counter
	var echo_now: bool = ctx.echo_now
	var echo_saved: Dictionary = ctx.echo_saved
	var volley_saved: Dictionary = ctx.volley_saved
	var od_n: int = ctx.od_n
	var lunge_origin: Vector2 = ctx.lunge_origin
	var walked: bool = ctx.walked
	# BATCH KB — VOLLEY's CLEAN VOLLEY, PAID ONCE THE WHOLE CAST HAS RESOLVED (the companion's blow included): a target
	# that took two or more arrows and every one of them landed takes the last one's share again. Then the state of the
	# cast this one sits inside, if any, comes back.
	if not _volley_state.is_empty():
		var vc: Dictionary = _volley_state
		_volley_state = {}
		for vt in vc["fired"]:
			var v_fired := int(vc["fired"][vt])
			if is_instance_valid(vt) and not vt.dead and v_fired >= 2 \
					and int(vc["landed"].get(vt, 0)) == v_fired:
				var v_again := int(vc["last"].get(vt, 0)) * (Classes.VOLLEY_CLEAN_MULT - 1)
				_log("   → Rune of the Volley (core): every arrow at %s landed; the last one's buildup counts again (+%d)" % [
					vt.unit_name, v_again], "#e0a050")
				_add_bleed_with_burst(vt, v_again)
	_volley_state = volley_saved
	# BATCH GO — ECHO FIRES HERE, once the whole cast has resolved: a strike, a
	# special handler, a heal and a miss all arrive at this line. The tally is
	# taken and the state restored BEFORE the echo lands, so the echo's own damage
	# is never tallied again.
	if echo_now:
		var echo_tally: Dictionary = _echo_state.get("tally", {})
		_echo_state = echo_saved
		await _echo_fire(attacker, ab, echo_tally)
		_dmg_frame(attacker, ab.display_name)
	if not sim and attacker.position != lunge_origin:
		if walked and not attacker.dead:
			await _walk_to(attacker, lunge_origin)
			attacker.sprite.flip_h = attacker.home_flip()  # restore facing
		elif not walked:
			var back := create_tween()
			back.tween_property(attacker, "position", lunge_origin, 0.18) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await _wait(0.45)
	attacker.return_to_idle()
	if not is_counter:
		var eff_delay := ab.delay
		# BATCH CN §3 — MANA SHIELD'S DISCOUNT IS UNCONDITIONAL NOW, the second
		# of the two orphans that sat outside `_resolve_special`. It is a pure
		# self-buff, so §2 caught it and there is no grade left to read; the
		# other three below are all abilities that still run a bar.
		# BATCH CY §1 — CLAMPED, BECAUSE THE CAP NOW OUT-RANKS THE DISCOUNT.
		# Mana Shield is a pure self-buff, so §1 brings its authored 2.0 down to
		# half a swing; CN's unconditional 1.5 would then be a PENALTY dressed
		# as a bonus — the one card in the game where "it is quick to cast"
		# would have made it slower. `minf` keeps the discount able only to
		# lower, which is what it always claimed to do.
		# BATCH CZ §4 — AND THE CLAMP IS NOW INERT, WHICH IS REPORTED RATHER
		# THAN DELETED. Mana Shield is a pure buff, so its delay IS the cap
		# (1.0) and `minf(1.0, 1.5)` can never bind. The line stays because it
		# is a CLAMP: it is the thing that keeps the discount unable to raise
		# the cost if either number is ever retuned, which is exactly the
		# failure CY caught it in the act of. Its description still says "It is
		# quick to cast" — true, and no longer distinguishing.
		if ab.display_name == "Mana Shield":
			eff_delay = minf(eff_delay, 1.5)
		if grade == "perfect" and ab.display_name == "Lunge":
			eff_delay = 3.0
		if grade == "perfect" and ab.display_name == "Arcane Cannon":
			eff_delay = 3.0
		if grade == "perfect" and ab.display_name == "Magi's Wrath":
			eff_delay = 3.5
		# BATCH BM §2 — INSTINCTIVE ROTATION (Beastmaster, pack row 8). BJ §3a
		# measured the lane's central verb at 0.05 SWAPS A TRASH BATTLE: Wild
		# Rotation already made the swap free of cooldown, and the swap still
		# was not happening, because THE COST WAS NEVER THE COOLDOWN — it was
		# the TURN. This removes that cost and nothing else. `_swapped_free`
		# is set in `_do_summon`, the only place a swap is decided, and
		# consumed here so it can never carry into another cast.
		if attacker.free_swap > 0 and _swapped_free:
			eff_delay = 0.0
			_log("   → Talent: Instinctive Rotation — the swap costs no turn",
				"#b0a8e0")
		_swapped_free = false
		# BATCH KB — THE AMBUSHER's PRICE: each copy costs the card's own pace (its initiative / its arrows), so the copies
		# ride Momentum and speed exactly as the card's own initiative does, through this one line.
		eff_delay += float(od_n) * _overdraw_price(ab)
		# BATCH FT — MOMENTUM'S PAYOUT, READ SITE 1 OF 3. It scales the DELAY
		# the turn being scheduled costs rather than adding a seventh term to
		# `effective_speed()`, which is what all 23 `next_time` writes divide by
		# and would compound with Chilled, Slowed, Quick Draw and Wrath at once.
		# `momentum_delay_mult()` returns exactly 1.0 for every hero in the game
		# today. The three sites read ONE function, which is `_bond_convert`'s
		# shape — one place deciding one thing, read from several.
		attacker.next_time += attacker.momentum_delay_mult() \
			* eff_delay * 100.0 / attacker.effective_speed()
	ctx.attacker = attacker


# BATCH BR — RALLY. THE ONE PLACE THE TURN IS HANDED OVER, and it is the
# existing initiative machinery aimed the other way: `Ability.delay_push` and
# Shockwave both do `next_time += delay * 100 / effective_speed()` to push
# a unit BACK, so pulling one FORWARD is the same write with the ally landing
# ahead of everything on the clock. There is no second turn-order manipulator.
#
# IT PULLS TO JUST AHEAD OF THE EARLIEST UNIT ON THE FIELD rather than to the
# caster's own `next_time`: the Warrior has already paid his delay by the time
# this runs, so reading his clock would sometimes leave the ally BEHIND an enemy
# that was already sooner — "acts next" has to mean next, not merely sooner.
#
# WHY IT CANNOT PRODUCE UNBOUNDED CONSECUTIVE TURNS: the ally spends the turn it
# is given and re-enters the order normally, the Warrior spent HIS to give it,
# the ability holds a 4-turn cooldown, and the target pool excludes the caster
# at all three sites (the player's picker, the bot's pool, `_ability_usable`).
# One turn moves; nothing repeats.
func _rally_forward(caster: BattleUnit, ally: BattleUnit) -> void:
	var soonest := ally.next_time
	for u in heroes + enemies + companions:
		if u.dead or u == ally:
			continue
		soonest = minf(soonest, u.next_time)
	ally.next_time = soonest - 0.01
	ally.float_text("RALLIED", Color(0.95, 0.60, 0.35))
	_sfx("crit", -8.0, 1.2)
	_message("%s shouts %s forward!" % [caster.unit_name, ally.unit_name])
	_log("%s: Rally — %s acts NEXT, straight to the front of the order" % [
		caster.unit_name, ally.unit_name], "#e8c860")


# BATCH IK §1 — WHO PAYS A BLOOD DEBT: the living enemy that can be picked (`_pickable`, JW) with the most health left, the first in the
# warband on a tie — the standing order a moving mark already uses (`_mark_destination`), and no die.
# Null when no enemy stands. Its one caller is Blood Price's arm in `_resolve_special`.
func _blood_debt_payer() -> BattleUnit:
	var best: BattleUnit = null
	for e in enemies:
		if not _pickable(e) or e.hp <= 0:
			continue
		if best == null or e.hp > best.hp:
			best = e
	return best


# BATCH BQ — MIRROR IMAGE's spend, and it is a SINGLE-TARGET rule. True when an
# image ate the blow (and one was spent), false when the attack goes on to roll
# for itself as usual.
#
# IT LIVES INSIDE THE SAME BRANCH AS THE MISS ROLL rather than beside it, and
# that is what makes "counts three SINGLE-TARGET attacks" true rather than
# nearly true: the branch's own conditions — not an area attack, no multi- or
# random-hits, not a chosen pair, not a counter — ARE the game's definition of
# a single-target attack that can miss, and reproducing that definition here in
# a second form is how the two would drift apart. An AoE spends no image.
#
# NO COVER BYPASSES IT AND DOES NOT SPEND A CHARGE. That field is documented at
# `_miss_chance` as an absolute — "these attacks cannot be made to miss by any
# current or future source" — and Mirror Image is a future source. It is
# unreachable in play (only the Sharpshooter carries it, and heroes do not
# attack the Mage), but the rule is honoured rather than quietly excepted.
# NOTE FOR A LATER SUITE: a harness that arms `no_cover` on every unit for
# determinism (test_batch_bp does) will see this return false every time.
func _mirror_dodge(attacker: BattleUnit, defender: BattleUnit) -> bool:
	if defender == null or attacker == null:
		return false
	if attacker.no_cover > 0:
		return false
	var left := defender.status_power("mirror")
	if left < 1:
		return false
	left -= 1
	_stamp_mirror_chip(defender, left)
	_log("   → Mirror Image: %s strikes an image of %s (%d left)" % [
		attacker.unit_name, defender.unit_name, left], "#8c9cc8")
	return true


# THE ONE ANSWER TO "what is this unit's Block chance right now", and the whole
# reason Covering Guard reads correctly. The three slices below are the same
# three the block roll itself adds together — base stat, Heavy Plating (passive
# 15% plus the pity climb), Shieldwall and Bulwark Line — so a ward laid in
# round 1 keeps pace with a Shieldwall raised in round 4 and with every point
# Heavy Plating's ramp has climbed since. A number stamped at cast time would
# have read exactly like the ability working while being quietly worse than the
# card, which is the failure §7 named.
func _live_block_chance(u: BattleUnit) -> float:
	# BATCH EZ §2 — A BARED-PLATE WARDEN COVERS NOBODY, and this is the second
	# of the rune's two sites for the reason the roll's own comment gives: the
	# ward Covering Guard lays reads THIS number, so a rune that only refused
	# his own roll would leave him blocking blows on an ally's body while
	# blocking none on his own. **BATCH HE §1 — AND IT ASKS HEAVY PLATING, as the
	# roll's own site does (ruled)**: with the engine out the rune sits out, price
	# and payout alike.
	if u.rune_no_block > 0 and u.has_engine("heavy_plating"):
		return 0.0
	var bc := u.block_chance + _plating_slice(u)
	return clampf(bc, 0.0, 1.0)


# Heavy Plating's slice of the block roll: the passive's 15% plus its climb,
# plus whichever stances are standing. Extracted from the roll itself so
# Covering Guard cannot read a different number from the one the roll uses.
func _plating_slice(u: BattleUnit) -> float:
	var slice := (0.15 + u.plating_bonus) if u.has_engine("heavy_plating") \
		else 0.0
	if u.has_status("shieldwall"):
		slice += 0.01 * maxi(u.status_power("shieldwall"), 0)
	if u.has_status("bulwark_line"):
		slice += 0.01 * maxi(u.status_power("bulwark_line"), 0)
	return slice


# The Warden covering this unit, or null. Read off the status's stamped
# `src_name` — the same stamp Interpose charges use to credit their caster —
# and re-resolved LIVE, so a dead Warden stops covering (his body is the ward)
# and cannot keep answering blows from the floor.
func _covering_warden(u: BattleUnit) -> BattleUnit:
	var cg := u.get_status("covering_guard")
	if cg.is_empty():
		return null
	var cg_name := String(cg.get("src_name", ""))
	if cg_name == "":
		return null
	for h in heroes:
		if not h.dead and h.unit_name == cg_name and h != u:
			return h
	return null


# BATCH CG §1 — OBSERVANCE IS DELETED AND `_observance_pay` WENT WITH IT. The
# card bought back the perfect bonus an Empowered cast forfeits, for a SECOND
# Mercy per cast; VESPERS takes its slot in the Holy draft pool, and the Empower
# tax goes back to being unbuyable. Nothing is left of the rule — no constant,
# no status, no half-function for a later batch to re-arm — so an Empowered cast
# forfeits its perfect exactly as it did before Batch CE.
#
# WHAT SURVIVES CE HERE AND IS NOT A NO-OP TO UNDO: the casts whose two branches
# CE split from `if empowered ... elif is_perfect` into two independent `if`s
# stay split. With nothing able to keep a perfect through an Empower the two are
# unreachable together again, so the split is once more behaviourally invisible
# — but THE HYMN'S ORDERING IS A REAL RULE AND STAYS WHERE CE PUT IT: its
# Empowered share (35%) is written LAST, so a cast that paid a Mercy for the
# privilege can never be handed the smaller perfect share (25%) instead.


# ══ feat/event-duel — THE ESSENCES (the Duel at the Cairn's rewards) ══════════════════════════════════════════════════
# Each is a chance per eligible action, read off the hero's own Essence (`BattleUnit.essence_of`): the figure is the
# event's data (`data/events.json`, the duel's `essences`), never a constant here. The dice are thrown only for a hero
# who holds the kind, so a run without an Essence draws exactly the numbers it always drew.
#   negate_attack   an enemy's blow on the hero is negated (the strike loop, above the Block roll)
#   physical_twice  a damaging physical attack the hero makes — the basic attack included — is made again
#   magic_twice     an ability the hero uses whose school is not physical — not the basic attack — is used again
# The second is a copy that costs nothing and starts no cooldown, made as a reaction (`is_counter`): it is not a cast, so
# it rolls no Essence of its own and counts toward nothing a cast counts toward (Echo, the Edict), as Rampage's is not.
func _essence_roll(u: BattleUnit, kind: String) -> bool:
	if u == null or u.essences.is_empty():
		return false
	var e := u.essence_of(kind)
	return not e.is_empty() and randf() < float(e.get("chance", 0.0))


# THE OAKBOUND KNIGHT's ESSENCE: an enemy's blow on the hero who holds it is negated whole on its roll — damage, Break
# damage and on-hit effects, as a Block takes them. Asked in the strike loop just above the Block roll (below the blow-met
# door, so a negated blow is met, as a blocked one is), so a blow it negates spends no Interpose charge. A retaliation is
# no attack; a blow already missed never reaches it. True when the blow was negated.
func _essence_negate(attacker: BattleUnit, strike_target: BattleUnit, ab: Ability, is_counter: bool) -> bool:
	if is_counter or not strike_target.is_hero or attacker.is_hero or strike_target.dead \
			or not _essence_roll(strike_target, "negate_attack"):
		return false
	_volley_arrow(attacker, strike_target, false)
	_stat("attacks")
	strike_target.float_text("NEGATED", Color(0.62, 0.85, 0.55))
	_log("%s's Essence of the Oakbound Knight negates %s's %s" % [strike_target.unit_name,
		attacker.unit_name, ab.display_name], "#9fd48c")
	await _wait(0.45)
	_dmg_frame(attacker, ab.display_name)
	return true


# The action of `ab` again, by the hero who just made it, when an Essence says so.
func _essence_repeat(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, is_counter: bool) -> void:
	if is_counter or battle_over or attacker == null or attacker.dead or not attacker.is_hero \
			or attacker.is_companion or attacker.essences.is_empty():
		return
	var kind := ""
	if ab.dmg_type == "physical":
		if ab.target == Ability.Target.ENEMY and (ab.damage > 0 or Ability.DAMAGE_SPECIALS.has(ab.special)):
			kind = "physical_twice"
	elif attacker.abilities.is_empty() or ab != attacker.abilities[0]:
		kind = "magic_twice"
	if kind == "" or not _essence_roll(attacker, kind):
		return
	var again := target
	if again != null and again.dead:
		again = null
		if ab.target == Ability.Target.ENEMY:
			var foes := enemies.filter(func(e): return _pickable(e))
			if not foes.is_empty():
				again = foes.pick_random()
		if again == null:
			return
	var ess := attacker.essence_of(kind)
	attacker.float_text("ESSENCE", Color(0.62, 0.85, 0.55))
	_log("%s's %s: %s %s" % [attacker.unit_name, String(ess.get("name", "Essence")), ab.display_name,
		"strikes twice" if kind == "physical_twice" else "is cast again"], "#9fd48c")
	await _wait(0.35)
	await _resolve(attacker, _essence_copy(ab), again, grade, true)
	_dmg_frame(attacker, ab.display_name)


# The whole ability, every field but its price and cooldown, which keep a new Ability's none (`_free_copy` keeps an
# attack's strike alone). The price is never written here: the copy has none, so `_eff_cost` charges nothing.
func _essence_copy(ab: Ability) -> Ability:
	var uncopied := ["cost", "faith_cost", "cooldown"]
	var c := Ability.new()
	for p in ab.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE and not uncopied.has(String(p["name"])):
			var v: Variant = ab.get(p["name"])
			c.set(p["name"], v.duplicate(true) if (v is Dictionary or v is Array) else v)
	return c


# A cost/cooldown-free copy of an attack for reaction casts (Opportunist,
# Rampage recasts) — _resolve always charges ab.cost, so reactions pass a
# zero-cost twin instead.
func _free_copy(ab: Ability) -> Ability:
	return Ability.make({"display_name": ab.display_name, "damage": ab.damage,
		"pressure": ab.pressure, "dmg_type": ab.dmg_type, "anim": ab.anim,
		"multi_hits": ab.multi_hits, "bleed_build": ab.bleed_build,
		"bleed_chance": ab.bleed_chance, "applies_status": ab.applies_status,
		"status_chance": ab.status_chance,
		"perfect_extra_hit": ab.perfect_extra_hit})


# Opportunist (talent): the Swordmaster answers a whiffed enemy attack with
# a free Overpower. The PARRY half of the node lives in _resolve's counter
# block instead, beside Riposte and Untouchable — a parried hit still lands,
# so its answer has to wait until the strike has fully resolved.
func _try_opportunist(defender: BattleUnit, attacker: BattleUnit) -> void:
	if defender == null or attacker == null or defender.opportunist <= 0 \
			or not defender.is_hero or attacker.is_hero \
			or not _pickable(defender) or not _pickable(attacker):
		return
	var op := _find_ability(defender, "Overpower")
	if op == null:
		return
	defender.float_text("OPPORTUNIST", Color(0.4, 0.9, 1.0))
	_log("%s seizes the opening — Opportunist!" % defender.unit_name, "#50c8e0")
	await _wait(0.4)
	await _resolve(defender, _free_copy(op), attacker, "good", true)


# Walks a unit (walk animation, facing the way it moves) to a point.
func _walk_to(u: BattleUnit, dest: Vector2) -> void:
	u.sprite.flip_h = u.flip_to_face(dest.x >= u.position.x)  # by the way its set is drawn facing
	u.play_anim("walk")
	var dur := clampf(u.position.distance_to(dest) / 650.0, 0.2, 1.1)
	var tw := create_tween()
	tw.tween_property(u, "position", dest, dur) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished


# Non-attack abilities (buffs, shields, party effects). Effect strength scales
# with the skill check via `mult`.
func _resolve_special(attacker: BattleUnit, ab: Ability, target: BattleUnit,
		grade: String, mult: float) -> void:
	var is_perfect := grade == "perfect"
	# Mercy Empowerment: pays +1 stack and forfeits the perfect bonus.
	# BATCH CG §1 — UNCONDITIONALLY AGAIN. Batch CE's Observance could buy the
	# perfect back for a second stack; the card is deleted and the exception went
	# with it, so this is the pre-CE line.
	var empowered := _consume_empower(attacker, ab)
	if empowered:
		is_perfect = false
	# BATCH KJ — STATIC CHARGE (Lightning Storm): each heal the warband casts adds a charge.
	if not attacker.is_hero and KJ_HEAL_SPECIALS.has(ab.special):
		_kj_add_charge(attacker, ab)
	# REFACTOR battle-resolve — THE ARMS ARE FUNCTIONS NOW. Each arm of the `match ab.special:` that stood here is its own
	# `_special_<name>` in its class pool's file (`battle_specials_warrior.gd`, `_mage`, `_cleric`, `_hunter`, `_enemy`), and
	# `SPECIAL_ARMS` (battle.gd) names it; a special with no arm does nothing, as the match did. They are called by NAME
	# because they sit above this file, and a file cannot name a function only a file above it declares.
	var arm: StringName = SPECIAL_ARMS.get(ab.special, &"")
	if arm != &"":
		await call(arm, attacker, ab, target, grade, mult, is_perfect, empowered)


# BATCH BV — LOADED SHOT (Survivalist draft): every harmful effect on the body
# put back to FULL. It is the counterpart to `_status_count` above — that one
# asks how many afflictions stand, this one keeps them standing.
#
# THREE THINGS IT DELIBERATELY DOES NOT DO, each of which is a way the card could
# have been quietly wrong:
# · IT DOES NOT USE THE PURGE FILTER. `_harvest_yield` skips STICKY statuses
#   because a cleanse cannot take them; a refresh is the opposite question, so a
#   Slow Acting or Perfected Toxin poison IS refreshed — "the uncleansable ones
#   too" is the description's own promise and the reason the two walks differ.
# · IT NEVER SHORTENS ANYTHING. A re-applied Burn ADDS its turns to the running
#   timer (unit.gd's own rule), so a Burn can legitimately stand longer than it
#   ever started; `maxi` is what keeps a maintenance card from being a nerf.
# · IT LEAVES PERMANENT STATUSES ALONE. A negative turn count is a permanence
#   FLAG, not a duration, and `full_turns` pins at -1 for exactly this — writing
#   a real number onto Permafrost or a Perfected Toxin would un-permanent it.
func _loaded_shot_refresh(attacker: BattleUnit, victim: BattleUnit) -> void:
	if victim == null or victim.dead:
		return
	var refreshed := 0
	# BATCH HS §2 — every affliction, a composition's ingredients each by its own
	# `full_turns` (the composition's clock re-derives off them at the chip refresh).
	for st in victim.base_statuses():
		if st.id == "broken" or not BattleUnit.DEBUFF_IDS.has(st.id):
			continue
		var full := int(st.get("full_turns", 0))
		if full <= 0 or int(st.turns) < 0:
			continue
		if int(st.turns) < full:
			st.turns = full
			refreshed += 1
	if refreshed <= 0:
		_log("   → Loaded Shot: nothing on %s had run down" % victim.unit_name,
			"#909090")
		return
	victim._refresh_chips()
	victim.float_text("RELOADED", Color(0.75, 0.85, 0.45))
	_log("   → %s: Loaded Shot — %d affliction%s on %s reset to full duration" % [
		attacker.unit_name, refreshed, "" if refreshed == 1 else "s",
		victim.unit_name], "#9ad070")


# BATCH DH §2 — THE FIRST LIVING HERO HOLDING THE KEEP OPEN. It mirrors
# `_living_hero_with` below exactly, and for that function's own reason: the
# effect now outlives the APPLIER'S identity, so the question "is the keep
# open" has to be asked of the party rather than of whoever struck. Companions
# are excluded on the same rule `_living_hero_with` uses.
# BATCH DH §2 — DOES THIS BODY CARRY WORK THAT IS NOT THE PYROMANCER'S? It
# reads the CURATED `DEBUFF_IDS` list, exactly as `_status_count` does, and
# subtracts only his own vocabulary: `burn` is the fire this card is moving and
# `slow_burn` is the Pyromancer's own card holding that fire still, so neither
# is "another spec's". `broken` is excluded on `_status_count`'s standing rule —
# it is a Break-METER state rather than an affliction anybody applied.
func _other_spec_debuff(u: BattleUnit) -> bool:
	if u == null:
		return false
	# BATCH HS §2d — ingredients: the Chilled inside a Rupture is another spec's
	# work standing on a burning body, which is this function's whole question.
	for s2 in u.base_statuses():
		if s2.id in ["burn", "slow_burn", "broken"]:
			continue
		if BattleUnit.DEBUFF_IDS.has(s2.id):
			return true
	return false


# BATCH BM §2 — METRONOME (Sharpshooter, Pace row 8). THE METER SURVIVES
# WHAT CURRENTLY CLEARS IT. Overkill already covers the kill; this covers the
# PAYOUT — One Shot and Coup de Grâce both zero the meter that paid for them,
# and the lane whose whole subject is keeping the rhythm going should not have
# to start from nothing after its own best turn. It deliberately does NOT
# cover a target switch: that is disloyalty, and the spine says it costs.
# ONE function, both payout sites, so they cannot disagree.
func _metronome_left(u: BattleUnit) -> int:
	if u.metronome <= 0:
		return 0
	return int(u.second_resource * u.metronome / 100.0)


# BATCH BO §5 — CALLED VOLLEY: "Focus is not cleared by the switching this
# causes", AND THE VERIFICATION §7 ASKED FOR TURNED THE CLAUSE INTO A FINDING.
# THE CLAUSE IS TRUE BUT IT IS NOT A DISTINCTION: the Focus engine has been
# gated on `not ab.aoe` since Batch AZ, so NO AREA ATTACK HAS EVER CLEARED
# FOCUS. §5's supporting line — "every other multi-target option costs him his
# meter" — does not survive reading the code either: `choose_two` and
# `multi_hits` abilities call the engine against their PRIMARY target, so they
# cost him nothing when that target is already his mark. What actually breaks
# the bond is attacking a DIFFERENT single enemy, which no AoE does.
#
# SHIPPED AS SPECIFIED AND REPORTED RATHER THAN QUIETLY REINTERPRETED. What
# this function buys is that the guarantee is now NAMED and TESTED instead of
# being a side effect of one `not ab.aoe` in an unrelated condition — a later
# batch that makes area attacks feed the meter has to come here and decide
# about Called Volley on purpose.
func _focus_safe(ab: Ability) -> bool:
	return ab.aoe or ab.display_name == "Called Volley"


# ══ BATCH HB §4 — THE SHARPSHOOTER'S PITY METER, AND WHAT "LANDS" MEANS ══════
#
# **EVERY CAST HE LANDS THAT DOES NOT CRIT RAISES HIS CRIT CHANCE BY
# `PITY_CRIT_STEP`; A CRIT RESETS IT TO ZERO** (the designer's rule; per cast
# since HC §5, per hit before it). It is Heavy
# Plating's climb pointed at crit, and it is built the same way: a field on the
# unit (`crit_pity`), one writer — `_note_pity` below, called once after
# `_resolve`'s strike loop off what the loop recorded below every source of
# `is_crit` — and a chip that shows the live figure.
#
# **"LANDS" IS THE COMBAT RULE'S WORD FOR A CHARGE, NOT A NEW ONE** (BR §1,
# `docs/combat-rules.md`): *a strike that MISSED or was BLOCKED spends nothing,
# and neither does one an absolute parry zeroed — a charge rides a blow that
# landed.* A missed or blocked strike never reaches the crit roll, so it is
# never recorded; an absolute parry reaches it and `_pity_counts` refuses it.
#
# **BATCH HC §5 — THE METER COUNTS CASTS, NOT HITS (RULED BY THE DESIGNER).** HB
# read *"per landed attack"* as BR §1 reads a charge, so an area attack climbed
# it once per enemy struck and a multi-hit once per hit. **The ruling is per
# CAST**, because it mirrors Heavy Plating, which counts per incoming ATTACK, and
# **the reset on a crit already bounds it, so no cap is added.** The strike loop
# records whether any counted blow of the cast landed and whether any of them
# critted, and this function moves the meter ONCE after the loop: a crit anywhere
# in the cast resets it, and a cast that landed without one climbs it one step —
# Called Volley on three enemies is +5%, not +15%, and Triple Shot's three
# arrows are one step. **Every strike of a cast rolls on the meter the cast
# opened with**, so it no longer climbs between the arrows of one volley. His
# basic's multi-press sequence was already one blow and is one cast. **The BR §1
# rule is unchanged for what it governs** — charges and on-hit effects still
# count hits; this meter is not one of them.
#
# **ONLY A BLOW THAT DEALS DAMAGE COUNTS** (`ab.damage > 0`), the line Held
# Breath's forced crit already draws: a blow with nothing to multiply cannot
# crit meaningfully, so it neither climbs the meter nor spends it.
func _pity_counts(attacker: BattleUnit, ab: Ability, wall_parry: bool) -> bool:
	return attacker.has_engine("lethal_aim") and ab.damage > 0 and not wall_parry


# THE METER'S ONE WRITER, called once per cast that landed a counted blow.
func _note_pity(attacker: BattleUnit, is_crit: bool) -> void:
	if not attacker.has_engine("lethal_aim"):
		return
	if is_crit:
		if attacker.crit_pity > 0.0:
			_log("   → Lethal Aim: the critical resets the +%d%% the misses built" % \
				int(round(attacker.crit_pity * 100.0)), "#e0c070")
		attacker.crit_pity = 0.0
	else:
		attacker.crit_pity += BattleUnit.PITY_CRIT_STEP
		_log("   → Lethal Aim: no critical — +%d%% critical chance, now +%d%%" % [
			int(round(BattleUnit.PITY_CRIT_STEP * 100.0)),
			int(round(attacker.crit_pity * 100.0))], "#e0c070")
	attacker.refresh_bars()


# The copies a cast takes, read once at its door and spent there: only the hero whose turn it is, never a nested resolve.
func _overdraw_count(u: BattleUnit, ab: Ability, is_counter: bool) -> int:
	if is_counter or u == null or u != current_hero:
		return 0
	var n: int = mini(overdraw_armed, _overdraw_max(u, ab))
	overdraw_armed = 0
	return n
