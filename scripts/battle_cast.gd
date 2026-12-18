# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# A CAST RESOLVING: `_resolve` and `_resolve_special`, which call each other, and the helpers only they use.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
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
	# BATCH JW §3 — THE PICK DOOR's BACKSTOP, AT THE BLOW's OWN DOOR: a single blow aimed at a body no pick may reach (a submerged
	# one) does not land — a counter, a riposte, a redirect, or any aim that did not ask `_pickable` first. An area or a scatter
	# drops it from its own targets (`strike_targets`, the shard pool), and a body's own self-cast is no pick.
	if target != null and target != attacker and not target.dead and target.has_status("submerged") \
			and not ab.aoe and ab.random_hits == 0:
		_log("%s: %s cannot reach %s — it is beneath the water" % [attacker.unit_name, ab.display_name, target.unit_name],
			"#909090")
		return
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
	# BATCH BL §2 — THE ATTRIBUTION FRAME, set once at the top and covering
	# everything this cast does to anyone's health: the strike itself, its
	# splash and echoes, the reflect and retaliation it draws, and the recoil
	# and blood-price it costs the caster. One site rather than forty, and a
	# damage effect added inside `_resolve` later is attributed correctly
	# without knowing this ledger exists.
	_dmg_frame(attacker, ab.display_name)
	# BATCH CM §2 — THE DEFENSIVE CHECK, ONCE PER INCOMING ATTACK. It is run HERE,
	# above everything, because "once per attack, not per strike" is a statement
	# about THIS FUNCTION CALL: the strike loop three thousand lines below runs
	# once for a single blow and six times for a doubled three-strike, and a bar
	# inside it would ask for six presses on one enemy action. One call, one bar,
	# and `def_perfect` is an ordinary local, so the recursive calls this function
	# makes for counters and echoes each get their own — a nested attack cannot
	# inherit a brace that was pressed against a different blow.
	var def_perfect := await _defensive_brace(attacker, ab, target, is_counter)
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
				if attacker.is_hero else _hero_side()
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
		while true:
			hit_i += 1
			if hit_i >= total_hits:
				break
			var strike_target: BattleUnit
			if ab.random_hits > 0:
				# Each shard picks a fresh living target at launch time.
				var live_pool: Array = enemies.filter(func(t): return _pickable(t)) \
					if attacker.is_hero else _hero_side()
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
			# Pommel Strike carries its own keen crit base (`POMMEL_STRIKE_CRIT`).
			var crit_chance := (POMMEL_STRIKE_CRIT if ab.display_name == "Pommel Strike" else CRIT_CHANCE) \
				+ (0.25 if strike_target.broken else 0.0)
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
			# Freezing Advance — same: unreachable but kept.
			if attacker.freezing_ranks > 0 and strike_target.freezing_adv_mark \
					and ab.damage > 0:
				raw *= 1.0 + 0.10 * attacker.freezing_ranks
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
			# existing resist hook would have served either — `avatar_flame` is
			# FIRE-ONLY and positive-only, and `rune_resist_pierce` THINS a
			# resistance by a fraction rather than removing it.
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
						foe.take_hit(0, splash_bd)
						_stat_bd(attacker, splash_bd)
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
					bleed_amount += attacker.mod_bleed_add
				bleed_amount += volley_share  # BATCH KB — Volley's share, one call with the card's own
				if bleed_amount > 0:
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
		# Freezing Advance: the whole attack rode the opening — spend the mark.
		if attacker.is_hero and attacker.freezing_ranks > 0 and ab.damage > 0 \
				and not is_counter:
			for fa_t in strike_targets:
				if fa_t.freezing_adv_mark:
					fa_t.freezing_adv_mark = false
					_log("   → Talent: Freezing Advance — the opening is taken (+%d%%)" % (
						10 * attacker.freezing_ranks), "#b0a8e0")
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
			attacker.sprite.flip_h = not attacker.is_hero  # restore facing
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
	u.sprite.flip_h = dest.x < u.position.x  # both sheets face right natively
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
	match ab.special:
		"rally":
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
		"barrier":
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
		"focus":
			_apply_status(attacker, "focus", 2)
			if is_perfect:
				attacker.resource = mini(attacker.resource + 10, attacker.max_resource)
				attacker.float_text("+10 Mana", Color(0.5, 0.7, 1.0))
			attacker.refresh_bars()
			_message("%s focuses..." % attacker.unit_name)
			_log("%s: Focus — regenerating Mana" % attacker.unit_name, "#70d878")
		"ashes":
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
		"surge":
			# Lasts through one status tick so it covers exactly the next turn's attack.
			_apply_status(attacker, "surge", 2)
			_gain_resonance(attacker, 2)
			_message("%s surges with power!" % attacker.unit_name)
			_log("%s: Arcane Surge — +20%% attack next turn" % attacker.unit_name, "#70d878")
		"divine_shield":
			# Absorbs 35% of the DEVOUT's max health — CN took the bar off, so
			# there is no perfect half left to name — carrying
			# the tree's riders (Blessed Barrier / Afterglow; Covenant fires
			# through the lethal-save hook). Stalwart deepens the absorb.
			# BATCH FK — THE RUNE OF THE BARE ALTAR'S PRICE, and the Rune of
			# the Layered Aegis's second body, both land on this cast.
			# The Altar halves the absorb AFTER Stalwart rather than before, so
			# the node keeps paying what it says and the rune halves the total —
			# the reading that keeps a talent's own text true.
			var ds_pct := 0.35 + 0.01 * attacker.stalwart_step
			if attacker.rune_bare_altar > 0:
				ds_pct *= 0.5
			var shield := int(round(attacker.max_hp * ds_pct))
			_sfx("parry", -6.0, 0.6)
			_grant_divine_shield(attacker, target, shield)
			# BATCH FK — THE RUNE OF THE LAYERED AEGIS. A SECOND ally is shielded
			# at the same size, unconditionally — which is what separates it from
			# RADIENT AEGIS directly below, a node that echoes the shield on a
			# ROLL. The two compose and are not a duplicate: a Devout holding
			# both shields two by rule and may shield a third by luck. The rune
			# picks the ally lowest on health rather than at random, because a
			# guaranteed second shield that lands on the healthiest body is the
			# clause reading as working while doing nothing.
			if attacker.rune_layered_aegis > 0:
				var la_pool := heroes.filter(
					func(h): return not h.dead and h != target and not h.is_companion)
				if not la_pool.is_empty():
					la_pool.sort_custom(func(a, b): return a.hp < b.hp)
					var la_t: BattleUnit = la_pool[0]
					_grant_divine_shield(attacker, la_t, shield)
					la_t.float_text("Layered Aegis", Color(0.95, 0.9, 0.6))
					_log("   → Rune: the Layered Aegis — the ward holds on %s as well (%d)" % [
						la_t.unit_name, shield], "#70d878")
			_message("%s shields %s (%d)" % [attacker.unit_name, target.unit_name, shield])
			_log("%s: Divine Shield on %s — absorbs %d (%d%% of the Devout's health%s)" % [
				attacker.unit_name, target.unit_name, shield,
				int(round(ds_pct * 100)),
				", Stalwart" if attacker.stalwart_step > 0 else ""], "#70d878")
			# Radient Aegis: the shield can echo onto another ally.
			if attacker.aegis_ranks > 0 and randf() < 0.01 * attacker.aegis_ranks:
				var aegis_pool := heroes.filter(
					func(h): return not h.dead and h != target and not h.is_companion)
				if not aegis_pool.is_empty():
					var aegis_t: BattleUnit = aegis_pool.pick_random()
					_grant_divine_shield(attacker, aegis_t, shield)
					aegis_t.float_text("Radient Aegis", Color(0.95, 0.9, 0.6))
					_log("   → Talent: Radient Aegis — the shield echoes onto %s" % \
						aegis_t.unit_name, "#b0a8e0")
		"quickdraw":
			_sfx("click", -6.0, 1.3)
			_apply_status(attacker, "quickdraw", 6)
			_message("%s's hands blur!" % attacker.unit_name)
			_log("%s: Quick Draw — +50%% ability speed" % attacker.unit_name, "#70d878")
		"retaliate":
			_sfx("parry", -7.0, 0.8)
			_apply_status(attacker, "retaliate", 4)
			_message("%s enters a retaliatory stance" % attacker.unit_name)
			_log("%s: Retaliation stance" % attacker.unit_name, "#70d878")
		"phoenix":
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
		"dawnbreak":
			# VAULTED ability's machinery (kept): scales with Mercy like all
			# Holy healing now does.
			var base := int((55 if is_perfect else 40) * mult * _healing_done_mult(attacker))
			var missing_hp := target.max_hp - target.hp
			var applied := mini(base, missing_hp)
			target.heal_amount(applied, target != attacker)
			target.float_text("+%d" % applied, Color(0.4, 0.9, 0.45))
			var overflow := base - applied
			if overflow > 0 and target != attacker:
				attacker.heal_amount(overflow)
				attacker.float_text("+%d" % overflow, Color(0.4, 0.9, 0.45))
			_sfx("heal", -6.0)
			_stat_heal(attacker, base, target)
			_message("%s calls the dawn" % attacker.unit_name)
			_log("%s: Dawnbreak heals %s for %d (overflow %d to self)" % [
				attacker.unit_name, target.unit_name, applied, overflow], "#70d878")
		"hymn":
			# 20% of each ally's max health; Empowered 35%; perfect 25%.
			# BATCH CE — REORDERED RATHER THAN SPLIT, and the order is the
			# decision: 35% Empowered is STRICTLY BIGGER than 25% perfect, so
			# the Empowered share must be written LAST or a cast that paid a
			# Mercy for the surge could be handed the smaller number instead.
			# CE wrote it against Observance, which could make both true;
			# BATCH CG §1 DELETED THAT CARD AND THE ORDER STAYS, because it
			# costs nothing and it is the half of CE's reasoning that was
			# about the Hymn rather than about the card.
			var pct := 0.20
			if is_perfect:
				pct = 0.25
			if empowered:
				pct = 0.35
			pct *= _healing_done_mult(attacker)
			_sfx("heal", -4.0, 0.9)
			for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
				# Triage: every voice of the hymn rolls its own crit.
				var h_crit := _heal_crit_mult(attacker)
				var amt := int(h.max_hp * pct * h_crit)
				var got: int = h.heal_amount(amt, h != attacker)
				h.float_text("+%d%s" % [got, "!" if h_crit > 1.0 else ""],
					Color(0.4, 0.9, 0.45), h_crit > 1.0)
				_stat_heal(attacker, got, h)
				_bank_overheal(attacker, h)
				_overflow_spill(attacker, h)
				_vestments_ward(attacker, h, got)
				if h_crit > 1.0:
					_radiant_cascade(attacker, got, h)
			_message("%s sings the Hymn of Hope!" % attacker.unit_name)
			_log("%s: Hymn of Hope — heroes heal %d%%%s" % [attacker.unit_name,
				int(round(pct * 100)), " (Empowered)" if empowered else ""], "#70d878")
			# BATCH FK — THE RUNE OF THE GRACE banks the SHARE here and pays it
			# at the end of the turn (`_grace_echo`). It banks the PERCENTAGE,
			# not the healed total: the hymn's amount is a fraction of each
			# hero's OWN maximum and every voice rolls its own crit, so a banked
			# total would pay the smallest hero the largest hero's number. Half
			# the pct, echoed the same way, is the only reading that keeps the
			# card's shape.
			#
			# **AN OVERHEALED FIRST PASS DOES NOT CANCEL THE ECHO**, deliberately:
			# the party takes damage between the hymn and the end of the turn far
			# more often than not, and that window is what the rune buys.
			if attacker.rune_grace > 0:
				attacker.grace_echo_pct = pct * 0.01 * attacker.rune_grace
		"sanctuary":
			# VAULTED ability's machinery (kept): Mercy-scaled like all heals.
			# Batch AB: it used to hand out a Shieldwall v1 ward as well; that
			# status is gone with the fossil, so the vault keeps the heal only.
			var sanct_pct := (0.18 if is_perfect else 0.12) * _healing_done_mult(attacker)
			_sfx("heal", -4.0, 0.8)
			# BATCH DK §1 — `_hero_side()`, SO THE BEAST IS HEALED. The card says
			# "every ally heals 12% of their max health"; a companion has a max
			# health and `heal_amount` mends it (Hunter's Instinct already does).
			# Measured: 1200 off a 10000 body, which is the 12% the card promises.
			# ANCIENT PACT STILL REFUSES IT — `no_heals` sits at the top of the
			# heal pipeline — and that is the node doing its job, not this loop
			# missing the beast.
			#
			# `dead` IS EXCLUDED — a corpse is revived, not healed.
			for h in _hero_side():
				var amt := int(h.max_hp * sanct_pct)
				h.heal_amount(amt, h != attacker)
				h.float_text("+%d" % amt, Color(0.4, 0.9, 0.45))
				_stat_heal(attacker, amt, h)
			_message("Sanctuary!")
			_log("%s: Sanctuary — every ally healed" % attacker.unit_name, "#70d878")
		"unity":
			# Sacred Resolve (talent ability). Healing Pulse and Cleansing
			# Waters are no longer snapshotted here — they read the living
			# Devout at the turn-start block, and key off EITHER banner
			# (this or Consecrated Ground) since Batch K.
			_sfx("heal", -5.0, 0.7)
			# Batch AW §5: the authored fallback for a hero who already EARNED
			# Sacred Resolve — its node pays a longer split instead of a
			# grant it cannot make (resolve_extra_turns, +2).
			var res_turns := 4 + attacker.resolve_extra_turns
			# BATCH DM §1 — TWO WORDS, ONE SHAPE, AND THE WORDS ARE RIGHT. This
			# card LOOKS like the split-clause family and is not: the card says
			# "the heroes'" for the split and "the struck hero" for the Break
			# carve-out, and BOTH halves are the same four.
			# **THE COLLECTION IS ASSERTED IN TWO PLACES AND THEY MUST AGREE.**
			# This apply walks bare `heroes`, and all three trigger sites gate
			# again on `is_hero and not is_companion` (the strike split, the
			# recoil split and the bleedout split) over their own
			# `heroes.filter(not dead)` pool. A widening here alone would hang
			# the chip on a beast and split nothing — the gates below would still
			# refuse it — which is why the card is pinned by its APPLY and its
			# SPLIT together in `check_dm` §1 rather than by either one.
			for h in heroes.filter(func(he): return not he.dead):
				_apply_status(h, "unity", res_turns, 0, 0, attacker)
			_message("%s binds the heroes as one!" % attacker.unit_name)
			_log("%s: Sacred Resolve — the heroes' souls are bound (%s)" % [
				attacker.unit_name, _laid_words(attacker, res_turns)], "#70d878")
		"cons_ground":
			_sfx("heal", -5.0, 0.6)
			# BATCH DM §1 — HERO ON ALL THREE CLAUSES, AND THE FAITH ONE IS TWO
			# EXCLUSIONS DEEP WHILE THE OTHER TWO ARE ONE CHOICE DEEP.
			#   · mitigation (`strike_target.has_status("cons_ground")`) and
			#     reflect are RECEIVABLE — a companion takes hits and could carry
			#     the banner. They are narrow by choice, and widening them is a
			#     magnitude change on beast survivability rather than a widening.
			#   · **THE FAITH KINDLE CANNOT ARRIVE BY EITHER OF TWO ROUTES.** It
			#     is paid in `_ground_faith_tick`, inside the turn-start block —
			#     and `_next_unit()` walks `heroes + enemies`, so a summon
			#     (`next_time = INF`) never takes a turn. Even if it did,
			#     `_gain_faith` refuses `u.is_companion` on its first line.
			#     **Two independent refusals, so no Faith-flavoured text can ever
			#     say `ally`** — which is text-standard §4.9's binding rule, and
			#     DM §1 corrected the three surfaces that still did.
			for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
				_apply_status(h, "cons_ground", 3, 0, 0, attacker)
			_message("%s consecrates the ground!" % attacker.unit_name)
			_log("%s: Consecrated Ground — every hero takes 15%% less damage and reflects 10%% (%s)" % [
				attacker.unit_name, _laid_words(attacker, 3)], "#c8b880")
		"zeal":
			_sfx("heal", -6.0, 1.2)
			_apply_status(target, "zeal", 4, 0, 0, attacker)
			# Crusade: the cast-time cooldown tick digs deeper.
			var zeal_ticks := 1 + attacker.crusade_ranks
			# BATCH BQ: one implementation (`_tick_cooldowns`). Its return is
			# the count that moved, which is exactly what `zeal_ticked` asked.
			var zeal_ticked := _tick_cooldowns(target, zeal_ticks) > 0
			_message("%s kindles %s!" % [attacker.unit_name, target.unit_name])
			_log("%s: Blessing of Zeal on %s — +15%% damage, Faith gain doubled (%s)%s" % [
				attacker.unit_name, target.unit_name, _laid_words(target, 4),
				("; cooldowns tick %d" % zeal_ticks) if zeal_ticked else ""], "#e8b860")
			if zeal_ticked and attacker.crusade_ranks > 0:
				_log("   → Talent: Crusade — the blessing hastens %d turns of cooldown" % \
					zeal_ticks, "#b0a8e0")
			# Purity: the blessing carries a Divine Shield — doubled Faith
			# gain finally travels WITH a Faith source.
			if attacker.purity_ranks > 0:
				var purity_pow := maxi(int(round(
					attacker.max_hp * 0.01 * attacker.purity_ranks)), 1)
				_grant_divine_shield(attacker, target, purity_pow)
				target.float_text("Purity %d" % purity_pow, Color(0.95, 0.9, 0.6))
				_log("   → Talent: Purity — the blessing carries a shield (%d)" % \
					purity_pow, "#b0a8e0")
		"bulwark":
			_sfx("parry", -5.0, 0.5)
			# Batch AW §5: the first CLERIC capstone that grants an ability and
			# therefore owes a fallback (Holy's three granted none; eight other
			# capstones across the roster already did — see talents.gd) —
			# already owned, it pays +1 turn instead.
			var bw_turns := 3 + attacker.bulwark_extra_turns
			# BATCH DM §1 — HERO ON ALL FOUR CLAUSES, AND THE FOUR DO NOT SHARE A
			# REASON. **THREE OF THEM A COMPANION COULD PLAINLY RECEIVE** and the
			# honest record says so rather than implying an impossibility:
			#   · Break immunity is read in `unit.take_hit`, and a companion HAS
			#     a Break meter — `pressure` against its own `stability`. DK's
			#     Hold the Line already cuts Break for one on that same meter.
			#   · armor +50% is read in `unit.effective_armor()`, which every
			#     unit on the field runs.
			#   · the cast's instant 5% is `heal_amount` on the body in hand.
			# **THE FOURTH CANNOT ARRIVE AT ALL**: the 10%-a-turn regen is paid
			# in the turn-start block (`u.has_status("bulwark")`, above), and
			# `_next_unit()` walks `heroes + enemies` — a summon carries
			# `next_time = INF` and never takes a turn, so the tick never runs
			# for it. **So widening this loop would ship three-quarters of a
			# card**, and the missing quarter is the sustain the card is named
			# for. That is a magnitude change on beast survivability — new PLAY,
			# DK's rule — not a widening, so the collection stays the four and
			# the card says HERO. `check_dm` §2 measures the turn tick's absence.
			#
			# THE `not he.is_companion` TERM REMOVES NOTHING and is kept as
			# INTENT, which is CLAUDE.md's standing reading of all 23 of them:
			# `heroes.append` is reached at exactly one site and a summon goes to
			# `companions`, so the COLLECTION is what excludes here.
			for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
				_apply_status(h, "bulwark", bw_turns, 0, 0, attacker)
				# BATCH BF §1: three turns of NO Break damage, party-wide, and
				# until this batch it was counted nowhere in the game. The
				# caster's name rides the status so the refused points land in
				# his column and not the unattributed bucket.
				var bw_st: Dictionary = h.get_status("bulwark")
				if not bw_st.is_empty():
					bw_st["src_name"] = attacker.unit_name
				var bw_heal := maxi(int(round(h.max_hp * 0.05)), 1)
				var bw_got: int = h.heal_amount(bw_heal, h != attacker)
				h.float_text("+%d" % bw_got, Color(0.4, 0.9, 0.45))
				_stat_heal(attacker, bw_got, h)
			_message("%s raises the BULWARK OF FORTITUDE!" % attacker.unit_name)
			_log("%s: Bulwark of Fortitude — no Break damage, armor +50%%, 10%% healing per turn (%s)" % [
				attacker.unit_name, _laid_words(attacker, bw_turns)], "#8c9cc8")
		"bewitch":
			_sfx("break", -8.0, 1.4)
			_apply_status(target, "bewitch", 3, 0, 0, attacker)
			_gain_ruin(target, _old_gods_mark())
			_message("%s bewitches %s!" % [attacker.unit_name, target.unit_name])
			_log(("%s: Bewitch — %s will turn on its allies (" + _laid_words(target, 3) + ")" if target.has_status("bewitch")
				else "%s: Bewitch — %s resists the charm") % [
				attacker.unit_name, target.unit_name], "#c070e0")
			# BATCH CR §2 — THE INSTANT STRIKE IS REMOVED. It was the PERFECT's
			# half; CN took this card's bar away (the whole of its damage sat
			# inside `if is_perfect`), so the strike became unconditional and a
			# free extra enemy attack arrived with no gate on it — acquired by
			# accident rather than chosen. Base behaviour only: the charm is
			# three turns of the target attacking its own, starting on ITS turn.
		"dark_pact":
			# Blood for blood: the Occultist bleeds so the party may live.
			# Pact of Flesh thins the toll (20% base, -10%/rank — free at 2).
			var pact_pct := maxf(0.20 - 0.01 * attacker.pact_flesh_ranks, 0.0)
			var pact_cost := 0
			if pact_pct > 0.0:
				pact_cost = maxi(int(round(attacker.max_hp * pact_pct)), 1)
				var dp_before: int = attacker.hp
				attacker.hp = maxi(attacker.hp - pact_cost, 1)
				_book_self_cost(attacker, dp_before, ab.display_name)  # BATCH GF: the recap
				attacker.float_text("-%d" % pact_cost, Color(1.0, 0.4, 0.5))
				attacker.refresh_bars()
			elif attacker.pact_flesh_ranks > 0:
				_log("   → Talent: Pact of Flesh — the pact costs nothing", "#b0a8e0")
			_sfx("heal", -5.0, 0.6)
			# The pact-maker bleeds; every OTHER party member drinks. Dark
			# Barter deepens the draught (15% base, +10%/rank).
			var pact_heal_pct := 0.15 + 0.01 * attacker.barter_step
			for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
				if h == attacker:
					continue
				var dp_amt := maxi(int(round(h.max_hp * pact_heal_pct)), 1)
				var dp_hgot: int = h.heal_amount(dp_amt, true)
				h.float_text("+%d" % dp_hgot, Color(0.7, 0.4, 0.9))
				_stat_heal(attacker, dp_hgot, h)
			if attacker.barter_step > 0:
				_log("   → Talent: Dark Barter — the heroes drink %d%% (up from 15%%)" % \
					int(round(pact_heal_pct * 100)), "#b0a8e0")
			# The Occultist knits back together over 3 turns (10%/turn).
			var pact_tick := maxi(int(round(attacker.max_hp * 0.10)), 1)
			_apply_status(attacker, "renewal", 3, 0, pact_tick, attacker)
			attacker.update_status("renewal", "R+",
				"Dark Pact: restores %d HP at the start\nof each turn (10%% of max health)." % pact_tick)
			# Invigoration (talent): the pact also drips Mana back.
			if attacker.invigoration_ranks > 0:
				var invig_tick := maxi(int(round(attacker.max_resource
					* 0.01 * attacker.invigoration_ranks)), 1)
				_apply_status(attacker, "invig", 3, invig_tick)
			if is_perfect:
				attacker.resource = mini(attacker.resource + 5, attacker.max_resource)
				attacker.float_text("+5 Mana", Color(0.5, 0.7, 1.0))
				attacker.refresh_bars()
			_message("%s seals the Dark Pact!" % attacker.unit_name)
			_log("%s: Dark Pact — bleeds %d; the other heroes heal %d%% of max health" % [
				attacker.unit_name, pact_cost, int(round(pact_heal_pct * 100))], "#b070d0")
		"hysteria":
			_sfx("break", -6.0, 1.2)
			for e in enemies.filter(func(en): return _pickable(en)):
				_apply_status(e, "hysteria", -1, 0, 0, attacker)
				_blow_old_gods(attacker, ab, e, "hysteria")
			_message("%s unleashes MASS HYSTERIA!" % attacker.unit_name)
			_log("%s: Mass Hysteria — the warband turns on itself next turn" % \
				attacker.unit_name, "#c070e0")
		"rampage":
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
		"mana_shield":
			_sfx("parry", -8.0, 1.2)
			_apply_status(attacker, "mana_shield", 3)
			_message("%s weaves a shield of mana" % attacker.unit_name)
			_log("%s: Mana Shield — damage feeds Mana" % attacker.unit_name, "#70d878")
		"tripwire":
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
		"summon":
			# BATCH HB — THE CARD ITSELF NAMES NO COMPANION: the picker and the bot
			# cast one of its three calls, and `_ability_usable` refuses the card.
			# Resolved directly past that door (a gate's sweep), it summons nothing
			# and says so, rather than reading a companion called "companion".
			var sm_kind := ab.display_name.get_slice(" ", 1).to_lower()
			if not Classes.is_companion_kind(sm_kind):
				push_warning("%s resolved with no companion chosen — nothing is summoned" % ab.display_name)
			else:
				await _do_summon(attacker, sm_kind, target)
		"kill_command":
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
		"snare_trap":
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
		"deadfall":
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
		# ---------- BATCH BO §5 — THE DRAFTED ABILITIES ----------
		"cinderfall":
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
		"ember_debt":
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
		"winters_toll":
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
		"rimebinding":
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
		"null_field":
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
		"second_wind_holy":
			# AXIS: undoing recent history rather than topping up. It reads the
			# BL damage-taken door, which books what was actually removed below
			# every death refusal — so a hero saved by Intercession is not
			# healed for the blow that never landed.
			if target != null and not target.dead:
				var sw_taken := target.damage_taken_recent()
				var sw_cap_pct := SECOND_WIND_PERFECT_CAP_PCT if is_perfect else SECOND_WIND_CAP_PCT
				var sw_amount: int = mini(sw_taken,
					int(round(target.max_hp * sw_cap_pct)))
				sw_amount = int(round(sw_amount * _healing_done_mult(attacker)))
				if sw_amount <= 0:
					_log("%s: Second Wind — %s has taken nothing to take back" % [
						attacker.unit_name, target.unit_name], "#909090")
				else:
					_sfx("heal", -8.0)
					var sw_got := target.heal_amount(sw_amount, target != attacker)
					_stat_heal(attacker, sw_amount, target)
					target.float_text("+%d" % sw_got, Color(0.4, 0.9, 0.45))
					_message("%s takes back the last two turns" % attacker.unit_name)
					_log("%s: Second Wind — %s regains %d, the damage of the last two turns%s" % [
						attacker.unit_name, target.unit_name, sw_got,
						" [PERFECT]" if is_perfect else ""], "#70d878")
		"rite_of_return":
			# AXIS: reversal bought in advance rather than reacted to. The
			# STATUS is the one answer to "is the promise live", so it expires
			# by itself and no flag can outlive it (Intercession's rule).
			if target != null and not target.dead:
				_apply_status(target, "rite_return", RITE_OF_RETURN_TURNS, 0, 0, attacker)
				_sfx("heal", -9.0, 0.6)
				_message("%s promises %s the road back" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Rite of Return — the next blow that would fell %s returns them at 50%% instead (%s)" % [
					attacker.unit_name, target.unit_name, _laid_words(target, RITE_OF_RETURN_TURNS)], "#e0d070")
		"vow_suffering":
			# AXIS: mitigation by relocation. Divine Shield absorbs a CAPPED
			# amount; this has no cap at all — what bounds it is the Devout's
			# own health, which is the trade.
			if target != null and not target.dead:
				_apply_status(target, "vow", VOW_OF_SUFFERING_TURNS, 0, 0, attacker)
				var vw_st := target.get_status("vow")
				if not vw_st.is_empty():
					vw_st["src_name"] = attacker.unit_name
				_sfx("parry", -8.0, 0.8)
				_message("%s takes %s's wounds as his own" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Vow of Suffering — half of %s's wounds come to him for %s" % [
					attacker.unit_name, target.unit_name, _laid_words(target, VOW_OF_SUFFERING_TURNS)], "#e0c060")
		"aegis_reversal":
			# AXIS: unspent protection becomes offence. His shields expire
			# unspent constantly; this makes over-shielding a resource, and it
			# is the Devout dealing damage without attacking.
			if target != null and not target.dead:
				var ag_st := target.get_status("barrier")
				var ag_left: int = int(ag_st.get("power", 0)) if not ag_st.is_empty() \
					else 0
				if ag_left <= 0 or not bool(ag_st.get("divine", false)):
					_log("%s: Aegis Reversal — %s carries no Divine Shield to spend" % [
						attacker.unit_name, target.unit_name], "#909090")
				else:
					target.remove_status("barrier")
					var ag_bonus: int = int(round(ag_left * AEGIS_REVERSAL_MULT))
					target.aegis_bonus += ag_bonus
					target.float_text("+%d next hit" % ag_bonus,
						Color(0.95, 0.85, 0.45))
					_sfx("crit", -9.0, 0.9)
					_message("%s turns the shield outward" % attacker.unit_name)
					_log("%s: Aegis Reversal — %s's shield is spent as %d bonus damage on their next attack" % [
						attacker.unit_name, target.unit_name, ag_bonus], "#e0c060")
		"blight_well":
			# AXIS: corrupting recovery. DELIBERATELY SITUATIONAL — near-dead
			# against a warband with no healer, decisive against one with.
			if target != null and not target.dead:
				_apply_status(target, "blight", BLIGHT_THE_WELL_TURNS, 0, 0, attacker)
				# It IS a debuff the Occultist applied, so the passive marks it
				# — through the same call the generic hook makes, at the same
				# magnitude, rather than a second rule of its own.
				if attacker.has_engine("old_gods"):
					_gain_ruin(target, _old_gods_mark())
				_sfx("bomb", -9.0, 0.7)
				_message("%s poisons the well beneath %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Blight the Well — healing on %s will damage it for %s" % [
					attacker.unit_name, target.unit_name, _laid_words(target, BLIGHT_THE_WELL_TURNS)], "#a050b0")
		"covenant_ash":
			# AXIS: corruption that compounds onto a chosen target. ONE
			# COVENANT AT A TIME — cleared off every other enemy first, so the
			# mark cannot be quietly stacked across the field.
			if target != null and not target.dead:
				for foe2 in enemies:
					foe2.remove_status("covenant")
				_apply_status(target, "covenant", -1, 0, 0, attacker)
				_gain_ruin(target, 2)
				_sfx("bomb", -9.0, 0.6)
				_message("%s binds %s to the ash" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Covenant of Ash — every stack of Ruin landing anywhere also lands on %s, and 2 Ruin land there now" % [
					attacker.unit_name, target.unit_name], "#a050b0")
		"twin_hunt":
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
					if target.dead:
						attacker.free_ability += 1
						_log("   → Twin Hunt: %s made the kill — the hunter's next ability is free" % \
							th_b.unit_name, "#e0a050")
						_on_enemy_death(target)
		"call_wilds":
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
		"quarrys_mark":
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
		"choking_smoke":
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
		"snare_line":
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
		# ================= BATCH BP — THE WARRIOR DRAFT =================
		"blood_offering":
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
		"gut_rip":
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
		"reckless_abandon":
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
		"berserk":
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
		"precision_strike":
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
		"feint":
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
		"battle_poise":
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
		"feigned_guard":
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
		"covering_guard":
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
		"eye_of_storm":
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
		"shield_slam":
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
		"vendetta":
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
		"aegis_wall":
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
		"unslaked":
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
		"spite":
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
		"anvil":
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
		"recompense":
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
		"turn_the_blade":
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
		"discipline":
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
		"answering_steel":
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
		"formless":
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
		"wheeling_cut":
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
		"counter_time":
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
		# ============ BATCH BQ: THE CLASS-WIDE TWELVE ============
		# TEN OF THE TWELVE RESOLVE HERE. Magic Missiles and Chastise are
		# ordinary attacks and need no case at all — which is the point of a
		# class pool: half of it is tools, and the tools are what needs code.
		"magic_barrier":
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
		"mirror_image":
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
		"mana_well":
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
		"dispel":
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
		"blink":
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
		"kit_heal":
			# AXIS: the plain heal none of the three Clerics has. BATCH KB — HEAL (Ministration until KB, the designer's
			# ruling): it reads the CLERIC's maximum, as Greater Heal does, at a smaller share; the same Mercy
			# multiplier is applied to both.
			if target != null and not target.dead:
				var mn_pct := HEAL_PERFECT_PCT if is_perfect else HEAL_PCT
				# BATCH HF — ELEVENTH HOUR: twice as much on an ally below a quarter
				# health, read BEFORE the heal lands (after it, nobody is low). The
				# rune's field is the increase, so 1.0 is twice; it multiplies the
				# whole heal, the Perfect and the healer terms included.
				var mn_eleventh := attacker.rune_eleventh_hour > 0.0 \
					and target.hp < target.max_hp * ELEVENTH_HOUR_AT
				var mn_amount := maxi(int(round(attacker.max_hp * mn_pct
					* _healing_done_mult(attacker)
					* (1.0 + attacker.rune_eleventh_hour if mn_eleventh else 1.0))), 1)
				if mn_eleventh:
					_log("   → Rune: Eleventh Hour — %s is below %d%% health; the heal doubles" % [
						target.unit_name, int(round(ELEVENTH_HOUR_AT * 100.0))], "#70d878")
				_sfx("heal", -8.0)
				# Book what LANDED, not what was asked for (the BC log-honesty
				# rule): a heal into a full bar must not read like a heal into
				# an empty one.
				var mn_got := target.heal_amount(mn_amount, target != attacker)
				_stat_heal(attacker, mn_got, target)
				target.float_text("+%d" % mn_got, Color(0.4, 0.9, 0.45))
				_message("%s heals %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: %s — %s regains %d (%d%% of the Cleric's maximum)%s" % [
					attacker.unit_name, ab.display_name, target.unit_name, mn_got,
					int(round(mn_pct * 100)),
					" [PERFECT]" if is_perfect else ""], "#70d878")
		"consecration":
			# AXIS: sustained rather than burst, the opposite read to
			# Heal. THE TICK IS ITS OWN FUNCTION (`_consecration_tick`)
			# for the standing reason: `_run_battle` cannot be driven headlessly
			# (the AR trap), so a rule left inside its loop can only ever be
			# checked by a grep and its negative control could never fail — the
			# AW `_ground_faith_tick` / BA `_perfected_toxin_tick` precedent.
			#
			# COMPANIONS ARE EXCLUDED, exactly as Healing Pulse excludes them:
			# "the whole party" is the four heroes, and a beast that regenerates
			# 5% of its own maximum every turn is a different ability.
			var cn_turns := CONSECRATION_TURNS
			var cn_n := 0
			for cn_h in heroes:
				if cn_h.dead or cn_h.is_companion:
					continue
				_apply_status(cn_h, "consecration", cn_turns, 0, 0, attacker)
				# BATCH IL §1 — THE CASTER IS PASSED AS `src` NOW, AS EVERY STATUS A
				# CLERIC LAYS IS (the Hierophant's *each status the Cleric applies*,
				# IJ's ruling 9): the door lengthens it for a Sanctity holder. The
				# stamp below is kept and names the same Cleric, so the drip's
				# healing still books to the one who paid for it. Until IL it was
				# stamped INSTEAD of passed, because `src` also bumps the `st/b`
				# column; that column counts every status a hero lands on another
				# body (the door's own words — Renewal and Consecrated Ground were
				# counted already), so it counts these too, and reads the move.
				var cn_st: Dictionary = cn_h.get_status("consecration")
				if not cn_st.is_empty():
					cn_st["src_name"] = attacker.unit_name
				cn_n += 1
			_sfx("heal", -8.0, 0.7)
			_message("%s consecrates the ground" % attacker.unit_name)
			_log("%s: Consecration — %d %s 5%% of maximum health each turn for %s" % [
				attacker.unit_name, cn_n,
				"hero regains" if cn_n == 1 else "heroes regain", _laid_words(attacker, cn_turns)], "#70d878")
		"unburden":
			# AXIS: cleanse with a tail. THE TAIL IS THE POINT — a pure cleanse
			# is a dead card against a warband that applies nothing, and the
			# mitigation is what makes this one unconditional. `purge_debuffs`
			# is the existing cleanse and its rules are unchanged: Broken is a
			# METER STATE and stays, sticky poison refuses every cleanse.
			if target != null and not target.dead:
				var ub_turns := UNBURDEN_TURNS
				# BATCH HF — the cleanse hands back what it took (one filter,
				# `purge_debuffs_taken`), so Returned Burden can cast it onward.
				var ub_taken: Array = target.purge_debuffs_taken()
				var ub_removed := ub_taken.size()
				if attacker.rune_returned_burden > 0.0 and not ub_taken.is_empty():
					_return_burden(attacker, target, ub_taken)
				_apply_status(target, "unburdened", ub_turns, 0, 0, attacker)
				var ub_st := target.get_status("unburdened")
				if not ub_st.is_empty():
					ub_st["src_name"] = attacker.unit_name
				_sfx("heal", -9.0, 0.9)
				target.float_text("UNBURDENED", Color(0.85, 0.92, 0.70))
				_message("%s lifts the weight from %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Unburden — %d harmful effect%s lifted from %s, and they take %d%% less damage for %s" % [
					attacker.unit_name, ub_removed,
					"" if ub_removed == 1 else "s", target.unit_name, int(round(UNBURDEN_CUT * 100)), _laid_words(target, ub_turns)], "#70d878")
		"exhortation":
			# AXIS: the only offensive party buff a Cleric has. BANKED, NOT
			# TIMED, and the STATUS IS BATTLE-LONG (-1) precisely so that is
			# true: it waits for each hero's next swing however many turns they
			# take to take it, so a slow hero is not cheated of it. The share
			# lives in the status's power — one number, in one place, and the
			# chip reads the same field the damage site does.
			var ex_pct := EXHORTATION_PCT
			var ex_n := 0
			for ex_h in heroes:
				if ex_h.dead or ex_h.is_companion:
					continue
				# A held Exhortation is never downgraded by a second cast.
				var ex_have: int = ex_h.status_power("exhorted")
				var ex_val: int = maxi(ex_pct, ex_have)
				_apply_status(ex_h, "exhorted", -1, ex_val, 0, attacker)
				_stamp_exhort_chip(ex_h, ex_val)
				ex_h.float_text("+%d%% next hit" % ex_val, Color(0.98, 0.88, 0.55))
				ex_n += 1
			_sfx("heal", -8.0, 1.3)
			_message("%s calls every hero on!" % attacker.unit_name)
			_log("%s: Exhortation — %d %s called on: each one's NEXT attack deals %d%% more damage (banked, not timed)" % [
				attacker.unit_name, ex_n, "hero is" if ex_n == 1 else "heroes are",
				ex_pct], "#70d878")
		"undying_vigil":
			# AXIS: making one heal into two, and THE ONE CLASS ABILITY THAT
			# GETS BETTER THE MORE SPEC-SPECIFIC THE BUILD IS — a deliberate
			# inversion of the unconditional-floor role the other five play.
			# The fork itself hangs off `heal_amount` (see `_on_vigil_heal`), so
			# it answers healing from ANY source rather than from a list of
			# abilities somebody has to keep up to date.
			if target != null and not target.dead:
				var uv_turns := UNDYING_VIGIL_TURNS
				_apply_status(target, "vigil", uv_turns, 0, 0, attacker)
				var uv_st := target.get_status("vigil")
				if not uv_st.is_empty():
					uv_st["src_name"] = attacker.unit_name
				_sfx("heal", -9.0, 0.6)
				target.float_text("VIGIL", Color(0.95, 0.90, 0.70))
				_message("%s keeps vigil over %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Undying Vigil — every heal on %s also mends a second hero on lower health for half, %s" % [
					attacker.unit_name, target.unit_name, _laid_words(target, uv_turns)], "#70d878")
		"forsake":
			# BATCH JQ §1 — FORSAKE: the party's say in what a kill feeds the warband. The mark is the whole payload; what it
			# denies is read where Malice fills — the kill's term in `_on_unit_died`, the overkill in `_malice_on_damage` — and
			# a death clears it with every status, so a Raised body stands up unmarked and must be marked again.
			if target != null and not target.dead:
				var fk_turns := FORSAKE_TURNS
				_apply_status(target, "forsaken", fk_turns, 0, 0, attacker)
				fk_turns = int(target.get_status("forsaken").get("turns", fk_turns))
				_sfx("crit", -8.0, 0.8)
				target.float_text("FORSAKEN", Color(0.62, 0.58, 0.72))
				_message("%s forsakes %s!" % [attacker.unit_name, target.unit_name])
				_log("%s: %s — %s is Forsaken: its death feeds the warband no Malice (%s)" % [
					attacker.unit_name, ab.display_name, target.unit_name, _laid_words(target, fk_turns)], "#a89cc8")
		# ====== BATCH BR: THE HUNTER AND WARRIOR CLASS-WIDE TWELVE ======
		# EIGHT OF THE TWELVE RESOLVE HERE. Aimed Volley, Charge and Cleave are
		# ordinary attacks and need no case at all — which is again the shape of
		# a class pool: half of it is tools, and the tools are what needs code.
		"field_dressing":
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
		"camouflage":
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
		"bola":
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
		"hunters_mark":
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
		"arcane_arrows":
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
		"battle_trance":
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
		"rally_ally":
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
		"warcry":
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
		"ironclad":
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
		# ============ BATCH BT: THE MAGE NINE ============
		# SIX OF THE NINE RESOLVE HERE. Stoke, Arcane Bolt and Arcane Echo are
		# ORDINARY ATTACKS and deliberately carry no `special` at all: a special
		# is resolved INSTEAD of the strike loop, so an ability written as one
		# would have to re-implement crit, variance, resists, armor, Overburn
		# and the Resonance curve — and would then drift from every other
		# attack in the game. Their clauses are name-keyed blocks inside
		# `_resolve` instead (the Ice Lance / Pyroblast / Overpower pattern).
		"slow_burn":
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
		"funeral_pyre":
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
		"killing_frost":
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
		"hoarfrost_armor":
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
		"inner_arcane":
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
		"firedraw":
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
		"pyre_wake":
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
		"emberkeep":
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
		"deep_winter":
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
		"frostbind":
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
		"resonant_field":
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
		"threshold":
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
		# ========== BATCH CE: TRANCHE 3, THE CLERIC NINE ==========
		"divine_presence":
			# The watch is REFUSED rather than laid when there is no Mercy to
			# keep it for. `DOD_SIM_ABILITIES` hands every card to every hero, so
			# a Beastmaster reaches this branch in a smoke — and a chip promising
			# a resource he does not own is a lie on the bar (Threshold's rule,
			# Inner Arcane's lesson).
			if attacker.second_resource_name != "Mercy":
				_log("%s: Divine Presence — he holds no Mercy to keep the watch for" % \
					attacker.unit_name, "#909090")
			else:
				# BATCH CR §3 — 6 WAS THE PERFECT'S DURATION (`6 if is_perfect
				# else 4`), and against a 4-turn cooldown the fold made the watch
				# PERMANENT. The ruling is `duration > cooldown`, not `>=`: a
				# duration equal to its cooldown still spends an action and its
				# resource every cycle, which is a real tradeoff; slack on top is
				# where the decision disappears. CG had already flagged this card
				# at 100% uptime before the fold widened it.
				var mt_turns := DIVINE_PRESENCE_TURNS
				_apply_status(attacker, "divine_presence", mt_turns, 0, 0, attacker)
				_sfx("heal", -9.0, 0.8)
				_message("%s keeps the watch" % attacker.unit_name)
				_log("%s: Divine Presence — for %s she gains %d Mercy at the start of every %s turn of hers on which nobody fell" % [
					attacker.unit_name, _laid_words(attacker, mt_turns), DIVINE_PRESENCE_MERCY,
					"second" if DIVINE_PRESENCE_EVERY == 2 else str(DIVINE_PRESENCE_EVERY) + "th"], "#e8c860")
		"alms":
			if attacker.second_resource_name != "Mercy":
				_log("%s: Alms — he holds no Mercy to give away" % \
					attacker.unit_name, "#909090")
			else:
				# BATCH CR §3 — 6 was the perfect's; the base is `ALMS_TURNS`, against
				# its cooldown. See `divine_presence` above for the ruling.
				var al_turns := ALMS_TURNS
				# THE PERCENTAGE RIDES THE STATUS POWER, so the chip a player
				# reads and the ward `_alms_spill` lays are ONE number. Batch BP's
				# Eye of the Storm is what two copies of one figure costs.
				_apply_status(attacker, "alms", al_turns, ALMS_WARD_PCT, 0, attacker)
				_sfx("heal", -9.0, 0.6)
				_message("%s gives away what will not fit" % attacker.unit_name)
				_log("%s: Alms — for %s Mercy earned at the cap wards the ally who earned it (%d%% of her maximum)" % [
					attacker.unit_name, _laid_words(attacker, al_turns), ALMS_WARD_PCT], "#e8c860")
		"vespers":
			# BATCH CG §1 — THE ABSORB IS SIZED AND STAMPED AT CAST, off HER
			# maximum, and carried on the status power (the Alms pattern). Two
			# consequences worth having: a Holy who falls after laying it does
			# not take the ward with her, and the chip a player reads and the
			# absorb `unit.take_hit` performs are ONE number.
			if target == null or target.dead:
				_log("%s: Vespers finds nobody to say it over" % \
					attacker.unit_name, "#909090")
			else:
				# BATCH CR §3 — 6 was the perfect's; the base is `VESPERS_TURNS`, against
				# its cooldown. THE ABSORB IS NOT TOUCHED: `VESPERS_PCT` has
				# been 0.20 at CG, CK and HEAD and was never Perfect-gated, so
				# there is nothing to revert on that half.
				var vs_turns := VESPERS_TURNS
				var vs_power := maxi(int(round(attacker.max_hp * VESPERS_PCT)), 1)
				_apply_status(target, "vespers", vs_turns, vs_power, 0, attacker)
				target.float_text("VESPERS %d" % vs_power,
					Color(0.98, 0.80, 0.50))
				_sfx("heal", -9.0, 0.9)
				_message("%s says the evening office over %s" % [
					attacker.unit_name, target.unit_name])
				_log("%s: Vespers — for %s, or until it fires, the next blow that would take %s below the window is absorbed for %d (%d%% of %s's maximum)" % [
					attacker.unit_name, _laid_words(target, vs_turns), target.unit_name, vs_power,
					int(round(VESPERS_PCT * 100)), attacker.unit_name], "#e8c860")
		"elevation":
			# BATCH CG §2 — IT GRANTS REAL FAITH NOW. CE's version wrote
			# `faith_peak` and never `faith_stacks`, so nobody held anything and
			# nobody was ever walked toward a release. These are stacks on the
			# bar, handed over through `_gain_faith` — THE ONE DOOR — so every
			# consequence of a Faith gain follows for free rather than being
			# reimplemented here: the peak still ratchets on the way up, Zeal
			# still doubles, the source table still books it, and an ally who
			# crosses the cap RELEASES.
			#
			# THE RELEASE IS THE POINT, NOT AN EDGE CASE TO GUARD AGAINST. An
			# ally the grant carries to the cap (`FAITH_RELEASE`) pays out — healed,
			# the count reset, the Devout given his share of Mana — and their
			# PEAK is untouched by the reset (BI §1), so the release costs them
			# nothing they were holding. Binding Oath and Communion ride it
			# exactly as they ride any other release, because it IS one.
			if _living_devout() == null:
				_log("%s: Elevation — no Devout stands, so Faith pays nothing" % \
					attacker.unit_name, "#909090")
			else:
				# BATCH CQ §2 — REVERTED TO 2, WHICH IS WHAT THE DESIGNER
				# CHOSE. CN §3 folded the Perfect's +1 in here and made the
				# grant 3. That was not drift: 3 and 2 were both on the table
				# at CG and the conservative option was picked DELIBERATELY,
				# with a raised cost paid for it. `ELEVATION_STACKS_TEST := 2`
				# in test_batch_cp pins the intended value and was already
				# red against the folded 3.
				var el_stacks := ELEVATION_STACKS
				var el_n := 0
				for el_h in heroes:
					if el_h.dead or el_h.is_companion:
						continue
					_gain_faith(el_h, el_stacks, "elevation")
					el_h.float_text("+%d Faith" % el_stacks,
						Color(0.98, 0.85, 0.45))
					el_n += 1
				if el_n == 0:
					_log("%s: Elevation — there is nobody left to raise up" % \
						attacker.unit_name, "#909090")
				else:
					_sfx("perfect", -8.0, 0.7)
					_message("%s raises them up" % attacker.unit_name)
					_log("%s: Elevation — %d hero(es) gain %d stacks of Faith" % [
						attacker.unit_name, el_n, el_stacks], "#c8b880")
		# BATCH CG §2 — JUBILEE IS DISPLAYED AS "BLESSING OF THE FAITHFUL". The
		# SPECIAL ID SURVIVES THE RENAME, which is this project's own convention
		# for a save- and resolver-bearing identifier (BX renamed two talent
		# nodes and kept their ids for exactly this reason): the label is what
		# moved, and a moved id is what silently breaks a saved kit.
		#
		# FLAGGED, NOT RESOLVED — THE DEVOUT'S CORE ALREADY HOLDS BLESSING OF
		# ZEAL, so his sheet now carries two abilities beginning "Blessing of…".
		# It is not a break (`pool_ability` is keyed on the WHOLE display name
		# and the two strings differ), it is the near-miss BR §1's sweep would
		# ordinarily raise, and it was NAMED DELIBERATELY BY THE DESIGNER.
		# Recorded here rather than silently accepted.
		"jubilee":
			# THIS IS NOT A RELEASE AND MUST NEVER BECOME ONE. BH §2 took the
			# Devout off the release branch because a releasing Devout puts the
			# FREQUENCY LOOP straight back — his release would heal, grow the
			# principal (`_conviction_growth`) and roll Communion, which feeds
			# further releases. So this pays its own payout at its own site and
			# does NOT go through `_gain_faith`: no growth, no Communion, no
			# Binding Oath, no chain.
			if not attacker.has_engine("conviction"):
				_log("%s: Blessing of the Faithful — only the Devout carries Faith that never releases" % \
					attacker.unit_name, "#909090")
			elif attacker.faith_stacks < JUBILEE_MIN_FAITH:
				_log("%s: Blessing of the Faithful — only %d Faith held; the blessing needs %d" % [
					attacker.unit_name, attacker.faith_stacks,
					JUBILEE_MIN_FAITH], "#909090")
			else:
				var jb_stacks := attacker.faith_stacks
				var jb_pct := BLESSING_OF_THE_FAITHFUL_PERFECT_PCT if is_perfect else BLESSING_OF_THE_FAITHFUL_PCT
				var jb_peak_was := attacker.faith_peak
				# BATCH CG §2 — THE PEAK DROPS TO MATCH THE COUNT, AND THAT IS
				# THE POINT OF THE CHANGE. As CE shipped it the high-water mark
				# stood through the spend, so the payout was FREE: the count
				# bought him nothing while he held it, so emptying it cost him
				# nothing either. Now the burst is bought with the mitigation and
				# damage the peak was paying for the rest of the fight.
				#
				# IT IS A DELIBERATE EXCEPTION TO BI §1 RATHER THAN A REVERSAL OF
				# IT. BI's repair was that HELD VALUE MUST NOT BE COUPLED TO
				# SPEND FREQUENCY — that a release must not silently cost the
				# mitigation. Here the surrender is NAMED ON THE CARD and paid
				# once by one deliberate cast; `_gain_faith`'s release branch
				# still leaves every peak standing, and this is the only site in
				# the game that lowers one.
				attacker.faith_stacks = 0
				attacker.faith_peak = 0
				_refresh_faith_chip(attacker, attacker)
				var jb_heal := maxi(int(round(attacker.max_hp * jb_pct
					* jb_stacks)), 1)
				var jb_got: int = attacker.heal_amount(jb_heal)
				_devout_heal(attacker, jb_got, "jubilee", attacker)
				var jb_mana := maxi(int(round(attacker.max_resource * BLESSING_OF_THE_FAITHFUL_MANA_PCT
					* jb_stacks)), 1)
				var jb_before := attacker.resource
				attacker.resource = mini(attacker.resource + jb_mana,
					attacker.max_resource)
				var jb_res := attacker.resource - jb_before
				attacker.refresh_bars()
				attacker.float_text("+%d" % jb_got, Color(0.98, 0.85, 0.45))
				_sfx("heal", -8.0, 0.7)
				_message("%s blesses the faithful" % attacker.unit_name)
				_log("%s: Blessing of the Faithful — %d Faith spent for %d health and %d Mana; his PEAK falls from %d to %d with it%s" % [
					attacker.unit_name, jb_stacks, jb_got, jb_res,
					jb_peak_was, attacker.faith_peak,
					" [PERFECT]" if is_perfect else ""], "#c8b880")
		"mantle":
			if target == null or target.dead or _living_devout() == null:
				_log("%s: Mantle finds nobody to lay it on" % attacker.unit_name,
					"#909090")
			else:
				var mn_hops := MANTLE_HOPS
				var mn_power := maxi(int(round(attacker.max_hp * MANTLE_PCT)), 1)
				# IT IS A REAL DIVINE SHIELD, granted through the ONE door, which
				# is what makes every hop build Faith and carry Blessed Barrier,
				# Afterglow, Warded Robes and Sacred Covenant with it. A private
				# barrier would have been a second answer to what a shield is.
				_grant_divine_shield(attacker, target, mn_power)
				var mn_stat: Dictionary = target.get_status("barrier")
				if not mn_stat.is_empty():
					mn_stat["mantle"] = mn_hops
				target.float_text("MANTLE %d" % mn_power, Color(0.95, 0.88, 0.60))
				_sfx("heal", -8.0, 0.8)
				_message("%s lays the mantle on %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Mantle — %s is shielded for %d, and when it breaks it passes %d more time(s)" % [
					attacker.unit_name, target.unit_name, mn_power, mn_hops], "#c8b880")
		"breaking_darkness":
			if target == null or target.dead:
				_log("%s: Breaking Darkness finds nothing to name" % \
					attacker.unit_name, "#909090")
			else:
				var an_turns := BREAKING_DARKNESS_PERFECT_TURNS if is_perfect else BREAKING_DARKNESS_TURNS
				# THE CAST'S OWN BREAK LANDS BEFORE THE MARK, so the card does
				# not amplify itself. The mark is what the party's NEXT blows
				# read; a self-amplifying opener would make the headline number
				# depend on the order of two lines in this function.
				var an_pr := _special_bd(attacker, ab, target, ab.pressure)
				var an_hit: Dictionary = target.take_hit(0, an_pr)
				_stat_bd(attacker, an_pr)
				target.float_text("+%d BD" % an_hit.get("bd", 0),
					Color(0.80, 0.35, 0.70))
				_apply_status(target, "breaking_darkness", an_turns,
					BREAKING_DARKNESS_BD_PCT, 0, attacker)
				_blow_old_gods(attacker, ab, target, "breaking_darkness")
				_sfx("break", -8.0, 0.7)
				_message("%s breaks the dark over %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Breaking Darkness — %s takes +%d BD now, and every source of Break lands %d%% harder on it for %s%s" % [
					attacker.unit_name, target.unit_name, an_hit.get("bd", 0),
					BREAKING_DARKNESS_BD_PCT, _laid_words(target, an_turns),
					" [PERFECT]" if is_perfect else ""], "#a050b0")
				await _special_landed(attacker, ab, target, an_hit, an_pr)
		"requiem":
			var rq_stacks: int = 0 if target == null else target.status_stacks("ruin")
			if target == null or target.dead or rq_stacks <= 0:
				_log("%s: Requiem — there is no mark on it to sing out" % \
					attacker.unit_name, "#909090")
			else:
				var rq_per := REQUIEM_PERFECT_PER_STACK if is_perfect else REQUIEM_PER_STACK
				# THE PILE IS SPENT BEFORE THE BLOW LANDS, and that ordering is
				# a decision rather than a convenience: Ruin is +2% damage taken
				# a stack (+5% under Deeper Hex), so striking through the mark
				# the card is made of would make the damage QUADRATIC in the
				# stack count — the squaring trap arriving through the damage
				# door rather than the Break one.
				#
				# THE PRIMER GOES WITH IT. A mark sitting primed at ten would
				# otherwise detonate for a full 90% of Attack at its next turn
				# off a pile that no longer exists.
				target.remove_status("ruin_primed")
				target.remove_status("ruin")
				target.weight_of_ruin = 0
				var rq_raw := rq_per * rq_stacks * attacker.attack * mult \
					* randf_range(0.9, 1.1)
				rq_raw = _special_raw(attacker, ab, target, rq_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
				rq_raw *= 1.0 - _blow_resist(attacker, target, "shadow")
				var rq_final := maxi(int(round(rq_raw
					* (1.0 - _blow_armor(attacker, ab, target)))), 1)
				# BATCH IC §2 — what lands is what is booked, floated and printed; the mending is
				# paid off the stacks sung out, not off the blow, so it is untouched.
				var rq_land := _landed(target, rq_final)
				var rq_pr := _special_bd(attacker, ab, target, ab.pressure)
				var rq_hit: Dictionary = target.take_hit(rq_final, rq_pr)
				_stat("dmg_hero_" + attacker.unit_name, rq_land)
				_stat_bd(attacker, rq_pr)
				await _special_landed(attacker, ab, target, rq_hit, rq_pr)
				if rq_land > 0:
					target.float_text("%d" % rq_land, Color(0.75, 0.45, 0.85))
				var rq_share := maxi(int(round(attacker.max_hp * REQUIEM_HEAL_PCT
					* rq_stacks)), 1)
				# BOOKED AS WHAT LANDED RATHER THAN WHAT WAS ASKED FOR. An ally
				# at full health takes none of it, and printing the headline
				# would teach a player a rule the fight did not follow (BT's
				# Inner Arcane lesson, BC's Blessed Barrier before it).
				var rq_paid := 0
				var rq_total := 0
				for rq_h in heroes:
					if rq_h.dead or rq_h.is_companion:
						continue
					var rq_got: int = rq_h.heal_amount(rq_share, rq_h != attacker)
					if rq_got <= 0:
						continue
					rq_paid += 1
					rq_total += rq_got
					rq_h.float_text("+%d" % rq_got, Color(0.7, 0.4, 0.9))
					_stat_heal(attacker, rq_got, rq_h)
				_sfx("crit", -7.0, 0.5)
				_message("%s sings the ruin out of %s" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Requiem — %d stacks of Ruin consumed for %s, and %d hero(es) mended %d in all (2%% of his maximum a stack)%s" % [
					attacker.unit_name, rq_stacks,
					("%d shadow" % rq_land) if rq_land > 0 else "nothing (silenced by %s)" % _vow_name(),
					rq_paid, rq_total, " [PERFECT]" if is_perfect else ""], "#a050b0")
				if rq_hit.died:
					_stat("enemy_deaths")
					_sfx("death", -4.0)
					_message("%s falls!" % target.unit_name)
					_log("† %s dies" % target.unit_name, "#e05050")
					_on_enemy_death(target)
		"penance":
			if target == null or target.dead:
				_log("%s: Penance finds nobody to set it on" % attacker.unit_name,
					"#909090")
			else:
				var pn_turns := PENANCE_TURNS
				# BATCH CG §3 — NOTHING IS SNAPSHOTTED AND NOTHING READS THE
				# TARGET'S SHEET. The mark carries only its SHARE, as percentage
				# points on the status power (the Alms/Breaking Darkness
				# pattern), and the mirror reads the damage the enemy actually
				# deals at the moment it deals it. That is what makes a Sundered
				# or Crippled enemy pay less: it is billed for what it did, not
				# for what it was worth when it was named.
				_apply_status(target, "penance", pn_turns,
					int(round(PENANCE_MIRROR * 100.0)), 0, attacker)
				_blow_old_gods(attacker, ab, target, "penance")
				_sfx("break", -9.0, 0.6)
				_message("%s sets %s to penance" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Penance — for %s %s takes shadow damage equal to %d%% of the damage it deals, whoever it hits" % [
					attacker.unit_name, _laid_words(target, pn_turns), target.unit_name,
					int(round(PENANCE_MIRROR * 100.0))], "#a050b0")
		# ========== BATCH CH: THE HUNTER NINE ==========
		#
		# LAST HOWL — ARMED, NOT TIMED. It stands for the rest of the battle, so
		# the status carries -1 turns and the RATE lives on the unit rather than
		# on the status power: `_on_beast_death` is the one site that reads it,
		# and that site is reached long after the cast is over.
		"last_howl":
			attacker.last_howl = LAST_HOWL_PCT_PER_STACK
			_apply_status(attacker, "last_howl", -1, attacker.last_howl)
			_sfx("heal", -9.0, 0.7)
			_message("%s swears the last howl" % attacker.unit_name)
			_log("%s: Last Howl — for the rest of the battle a fallen companion pays him +%d%% strike damage per stack of Loyalty it held" % [
				attacker.unit_name, attacker.last_howl], "#e0a050")
		# SUCCESSION — the share rides the STATUS POWER (the Alms / Breaking
		# Darkness pattern), so `_do_summon` reads one number from one place and
		# a hunter who dies does not take the window with him.
		"succession":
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
		"unleash":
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
		"reacquire":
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
		"fault_line":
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
		"stalking_horse":
			var sh_turns := STALKING_HORSE_TURNS
			_apply_status(attacker, "stalking_horse", sh_turns, STALKING_PULL)
			_sfx("heal", -9.0, 0.7)
			_message("%s plays the stalking horse" % attacker.unit_name)
			_log("%s: Stalking Horse — for %s enemies are drawn to him, and each attacker takes a DIFFERENT affliction" % [
				attacker.unit_name, _laid_words(attacker, sh_turns)], "#70d878")
		"downwind":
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
		"cull":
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
		"bear_brunt":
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
		"bring_it_down":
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
		"dug_in":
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
		"thick_hide":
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
		"salve":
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
		"venom_coat":
			_apply_status(attacker, "venom_coat", 4)
			_sfx("heal", -9.0, 0.7)
			_message("%s coats their arrows" % attacker.unit_name)
			_log("%s: Venom Coating — for %s every attack Poisons" % [
				attacker.unit_name, _laid_words(attacker, 4)], "#70d878")
		"harvest":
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
		"hold_breath":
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
		"instinct":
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
		"bestial":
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
		"spirit_bond":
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
		"primal_surge":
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
		"call_wild":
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
		"mark_hunt":
			if target != null and not target.dead:
				var mk_turns := 7
				_apply_status(target, "hunt_mark", mk_turns, heroes.find(attacker))
				_sfx("crit", -8.0, 1.1)
				_message("%s marks %s for the hunt!" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Mark of the Hunt — %s is marked (%s)" % [
					attacker.unit_name, target.unit_name, _laid_words(target, mk_turns)], "#e0a050")
		"blood_price":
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
		"battle_shout":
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
		"guard_change":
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
		"shield_block":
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
		"interpose":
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
		"hold_the_line":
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
		"resurrection":
			if target != null and target.dead:
				var rez_frac := 0.25
				if empowered:
					rez_frac = 1.0
				target.revive(rez_frac)
				target.resource = int(target.max_resource * rez_frac)
				target.refresh_bars()
				if empowered:
					var rez_tick := maxi(int(round(attacker.max_hp * 0.15
						* _healing_done_mult(attacker))), 1)
					_apply_status(target, "renewal", 5, 0, rez_tick, attacker)
					if target.has_status("renewal"):
						target.get_status("renewal")["mend"] = attacker.on_mend_pct
						target.get_status("renewal")["ward"] = attacker.vestments_pct
				_sfx("heal", -4.0, 0.65)
				target.float_text("RESURRECTED", Color(0.95, 0.9, 0.55))
				target.next_time = attacker.next_time \
					+ BASIC_DELAY * 100.0 / target.effective_speed()
				_message("%s returns to life!" % target.unit_name)
				_log("%s: Resurrection — %s returns at %d%% HP and resource%s" % [
					attacker.unit_name, target.unit_name, int(round(rez_frac * 100)),
					" with Renewal (Empowered)" if empowered else ""], "#70d878")
				_rebuild_turn_bar()
		"divine_wrath":
			# BATCH DM §1 — HERO ON BOTH CLAUSES, AND THEY DIE FOR TWO DIFFERENT
			# REASONS. This card is Tank and Spank's finding twice over in one
			# sentence: `wrath` carries +15% damage AND +15% speed, and widening
			# the collection would deliver NEITHER to a beast.
			#   · THE DAMAGE TERM is read at `_resolve`'s `raw *= 1.15` — inside
			#     the hero strike loop, which `_companion_hit` never enters. A
			#     beast's blows resolve on their own path and read none of that
			#     multiplier block (DK measured the same gap on `empower` at
			#     exactly 1.0000 over 40 seeded blows).
			#   · THE SPEED TERM is read in `unit.effective_speed()`, which only
			#     ever matters to a turn order a companion is not in:
			#     `_next_unit()` walks `heroes + enemies` and a summon is built
			#     with `next_time = INF`.
			# So the chip would attach cleanly and pay nothing twice — the no-op
			# that reads as working, which is worse than the narrow word.
			# `check_dm` §2 MEASURES both rather than asserting them.
			_sfx("heal", -5.0, 0.85)
			for h in heroes.filter(func(he): return not he.dead):
				_apply_status(h, "wrath", 4, 0, 0, attacker)
			_message("%s calls down Divine Wrath!" % attacker.unit_name)
			_log("%s: Divine Wrath — the heroes deal +15%% damage, +15%% speed" % \
				attacker.unit_name, "#70d878")
		"umbral_sigil":
			_sfx("break", -10.0, 0.7)
			_apply_status(target, "umbral_sigil", 4, 0, 0, attacker)
			_blow_old_gods(attacker, ab, target, "umbral_sigil")
			_message("%s brands %s!" % [attacker.unit_name, target.unit_name])
			_log("%s: Umbral Sigil on %s — its warband shares its pain" % [
				attacker.unit_name, target.unit_name], "#c070e0")
		"bodyguard":
			# BATCH KJ — THE GUARD (Shield Guard, Rootguard, Bog Guard): for `BODYGUARD_TURNS` it takes the first blow each
			# turn aimed at another body of its warband (`_kj_guard_for`, at the top of `_resolve`).
			_apply_status(attacker, "guarding", BODYGUARD_TURNS, 0, 0, attacker)
			_sfx("parry", -7.0, 0.6)
			_message("%s stands guard!" % attacker.unit_name)
			_log("%s: %s — it guards its warband" % [attacker.unit_name, ab.display_name], "#9cb8e0")
		"brace":
			# BATCH KJ — THE BRACE (Frozen Stance, Moss Shell): Hunkered until its next turn (`_kj_in_mult`, `_kj_strike_back`).
			_apply_status(attacker, "hunkered", 1, 0, 0, attacker)
			_sfx("parry", -7.0, 0.6)
			_message("%s braces!" % attacker.unit_name)
			_log("%s: %s — it hunkers down" % [attacker.unit_name, ab.display_name], "#8cc8e0")
		"enrage":
			# BATCH KJ — FROST FURY IS A SLOT, NOT A TURN: it fires at the damage door (`_on_damage_taken`) and is never cast.
			pass
		"enemy_shield":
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
		"royal_edict":
			# BATCH KT §1 — THE HOLLOW CROWN's EDICT: it stands on its issuer until that body's next turn (`_edict_lapse`).
			attacker.edict_standing = true
			_sync_edict(attacker)
			_sfx("parry", -7.0, 0.5)
			_message("%s issues a Royal Edict!" % attacker.unit_name)
			_log("%s: %s — until its next turn, each ability a hero uses but the basic attack costs that hero %d%% of its maximum health" % [
				attacker.unit_name, ab.display_name, int(round(EDICT_PCT * 100))], "#b8a4f0")
		"wild_growth":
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
		"cleanse_allies":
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
		"windup":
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
		"corpse_explosion":
			await _corpse_explosion(attacker, ab, target, grade)
		"submerge":
			_submerge(attacker, ab)
		"totem_pulse":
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
		"malice_raise":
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
		"malice_rally":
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
		"malice_entrench":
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
		"malice_overrun":
			# BATCH LA — OVERRUN: the caller's zone's small body takes a fallen body's place at the back of the order, once a caller
			# a fight, for `MALICE_OVERRUN_PRICE`, paid here as every spend is paid in its own arm — `_overrun_join` is the one door.
			if _overrun_called.has(attacker) or not _overrun_holds(target, attacker) or _overrun_kind(attacker) == "":
				_log("%s: %s finds no fallen body to fill" % [attacker.unit_name, ab.display_name], "#909090")
			elif _overrun_join(attacker, target, ab) != null:
				_malice_pay(MALICE_OVERRUN_PRICE)
		"wildfire":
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
		"immolate":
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
		"backdraft":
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
		"rime":
			_sfx("break", -9.0, 1.4)
			# Icy Resolve (talent): the hoarfrost roots deeper.
			var rime_turns := 4 + attacker.icy_resolve_ranks
			_apply_status(target, "rime", rime_turns)
			_apply_status(target, "frostbite", 2, 0, 0, attacker)
			_message("%s rimes %s!" % [attacker.unit_name, target.unit_name])
			_log("%s: Rime on %s — its chills will spread (%s)" % [
				attacker.unit_name, target.unit_name, _laid_words(target, rime_turns)], "#7cc8f0")
		"glacial_prison":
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
		"cryoclasm":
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
		"stabilize":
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
		"overcharge":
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
		"holy_heal":
			# 40% of the CASTER's max health, Mercy-scaled; Triage can crit;
			# Holy Capacitor releases its stored overheal here.
			var hh_crit := _heal_crit_mult(attacker)
			var hh_amt := maxi(int(round(attacker.max_hp * 0.40
				* _healing_done_mult(attacker) * hh_crit)), 1)
			if attacker.stored_overheal > 0:
				hh_amt += attacker.stored_overheal
				_log("   → Talent: Holy Capacitor releases %d stored healing" % \
					attacker.stored_overheal, "#b0a8e0")
				attacker.stored_overheal = 0
				attacker.remove_display_chip("capacitor")
			_sfx("heal", -6.0)
			var hh_got: int = target.heal_amount(hh_amt, target != attacker)
			target.float_text("+%d%s" % [hh_got, "!" if hh_crit > 1.0 else ""],
				Color(0.4, 0.9, 0.45), hh_crit > 1.0)
			_stat_heal(attacker, hh_got, target)
			_bank_overheal(attacker, target)
			_overflow_spill(attacker, target)
			if hh_crit > 1.0:
				_radiant_cascade(attacker, hh_got, target)
			_vestments_ward(attacker, target, hh_got)
			var hh_note := ""
			if empowered:
				var purged := target.purge_debuffs()
				hh_note = " — cleansed %d harmful effect%s (Empowered)" % [
					purged, "" if purged == 1 else "s"]
			# BATCH CE — INDEPENDENT `if` RATHER THAN `elif`, AND IT IS A
			# BEHAVIOURAL NO-OP TODAY. An Empowered cast has ALWAYS zeroed
			# `is_perfect`, so the two could never both be true and the `elif`
			# was an accident of that impossibility rather than a rule.
			# OBSERVANCE made the pair reachable, and BATCH CG §1 DELETED THAT
			# CARD — so the two are unreachable together again and this reads
			# exactly as the `elif` did. It stays split because the shape is
			# the honest one: nothing about these two branches requires them
			# to be exclusive, and the next thing that makes them reachable
			# should not have to find this line first.
			if is_perfect:
				var hh_self := maxi(int(round(attacker.max_hp * 0.05)), 1)
				var self_got: int = attacker.heal_amount(hh_self)
				attacker.float_text("+%d" % self_got, Color(0.4, 0.9, 0.45))
				_stat_heal(attacker, self_got, attacker)
			_message("%s mends %s" % [attacker.unit_name, target.unit_name])
			_log("%s: Greater Heal — %s recovers %d%s (40%% of the Cleric's health)%s" % [
				attacker.unit_name, target.unit_name, hh_got,
				" CRIT" if hh_crit > 1.0 else "", hh_note], "#70d878")
		"intercession":
			# BATCH AV — THE REVERSAL BUTTON. It arms a window, it does not pay
			# for one: the stack leaves her hand only when a blow actually
			# lands (`_on_intercession_save`). The STATUS is the one answer to
			# "is the refusal live", so it expires on its own clock and the
			# guard cannot outlive its window. Applied to every living hero
			# because the check runs on WHOEVER takes the blow.
			var ic_turns := 2 + attacker.intercession_long + (1 if is_perfect else 0)
			_sfx("heal", -6.0, 0.55)
			for ic_h in heroes.filter(func(he): return not he.dead and not he.is_companion):
				_apply_status(ic_h, "intercession", ic_turns, 0, 0, attacker)
			_message("%s intercedes!" % attacker.unit_name)
			_log("%s: Intercession — for %s the next lethal blow on any hero is refused (1 Mercy, on trigger)%s" % [
				attacker.unit_name, _laid_words(attacker, ic_turns),
				" [PERFECT]" if is_perfect else ""], "#70d878")
		"divine_plea":
			# Spend 2 Mercy: a full heal; Empowered also cleanses and wards.
			_sfx("heal", -4.0, 0.7)
			var dp_got: int = target.heal_amount(target.max_hp, target != attacker)
			target.float_text("+%d" % dp_got, Color(0.4, 0.9, 0.45))
			_stat_heal(attacker, dp_got, target)
			_vestments_ward(attacker, target, dp_got)
			# BATCH FK — THE RUNE OF THE OPEN HAND. The named ally is healed by
			# the card exactly as it always was; the rune adds every OTHER ally
			# already under the Mercy line, at the same full heal.
			#
			# **IT READS `mercy_threshold` RATHER THAN A LITERAL HALF**, which is
			# Shared Grief's own rule at this same engine: Guardian Angel moves
			# that line party-wide, and a card that read 0.5 while the passive
			# read 0.51 would grant Mercy for a fall it then refused to answer.
			#
			# **THE EMPOWERED CLEANSE AND WARD ARE NOT WIDENED**, deliberately.
			# The rune's sentence is "heals every ally below half to full", and
			# spreading the Hallowed as well would be a second card riding in on
			# the first — the same displacement FE §1 refused for `bared_plate`.
			if attacker.rune_open_hand > 0:
				for oh_h in heroes:
					if oh_h.dead or oh_h.is_companion or oh_h == target:
						continue
					if oh_h.hp > oh_h.max_hp * oh_h.mercy_threshold:
						continue
					var oh_got: int = oh_h.heal_amount(oh_h.max_hp, oh_h != attacker)
					if oh_got <= 0:
						continue
					oh_h.float_text("+%d" % oh_got, Color(0.4, 0.9, 0.45))
					_stat_heal(attacker, oh_got, oh_h)
					_vestments_ward(attacker, oh_h, oh_got)
					_log("   → Rune: the Open Hand — %s is raised as well (+%d)" % [
						oh_h.unit_name, oh_got], "#70d878")
			var dp_note := ""
			if empowered:
				var dp_purged := target.purge_debuffs()
				_apply_status(target, "sanctified", 3, 0, 0, attacker)
				dp_note = " — cleansed %d and Hallowed 3 turns (Empowered)" % dp_purged
			# BATCH CE — INDEPENDENT `if` RATHER THAN `elif`, AND IT IS A
			# BEHAVIOURAL NO-OP TODAY. An Empowered cast has ALWAYS zeroed
			# `is_perfect`, so the two could never both be true and the `elif`
			# was an accident of that impossibility rather than a rule.
			# OBSERVANCE made the pair reachable, and BATCH CG §1 DELETED THAT
			# CARD — so the two are unreachable together again and this reads
			# exactly as the `elif` did. It stays split because the shape is
			# the honest one: nothing about these two branches requires them
			# to be exclusive, and the next thing that makes them reachable
			# should not have to find this line first.
			if is_perfect:
				attacker.resource = mini(attacker.resource + 10, attacker.max_resource)
				attacker.float_text("+10 Mana", Color(0.5, 0.7, 1.0))
				attacker.refresh_bars()
			_message("%s answers with Divine Plea!" % attacker.unit_name)
			_log("%s: Divine Plea — %s is fully healed (+%d)%s" % [
				attacker.unit_name, target.unit_name, dp_got, dp_note], "#70d878")
		"healing_wave":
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
		"renewal":
			# Ticks snapshot the CASTER: 15% of their max health per turn,
			# Mercy-scaled at cast time.
			var ren_tick := maxi(int(round(attacker.max_hp * 0.15
				* _healing_done_mult(attacker))), 1)
			_sfx("heal", -9.0, 1.1)
			_apply_status(target, "renewal", 5, 0, ren_tick, attacker)
			target.update_status("renewal", "R+",
				"Renewal: restores %d HP at the start\nof each turn (15%% of the caster's\nmax health)." % ren_tick)
			# On the Mend and Living Sanctum ride the status (snapshotted):
			# ticks can dispel, and can echo to the party.
			if target.has_status("renewal"):
				target.get_status("renewal")["mend"] = attacker.on_mend_pct
				target.get_status("renewal")["ward"] = attacker.vestments_pct
			if empowered and target != attacker:
				_apply_status(attacker, "renewal", 5, 0, ren_tick, attacker)
				attacker.update_status("renewal", "R+",
					"Renewal: restores %d HP at the start\nof each turn (15%% of the caster's\nmax health)." % ren_tick)
				if attacker.has_status("renewal"):
					attacker.get_status("renewal")["mend"] = attacker.on_mend_pct
					attacker.get_status("renewal")["ward"] = attacker.vestments_pct
			if is_perfect:
				# Triage: the burst can crit (captured so Radiant Cascade
				# knows to splash).
				var rb_crit := _heal_crit_mult(attacker)
				var ren_burst := maxi(int(round(attacker.max_hp * 0.05 * rb_crit)), 1)
				var burst_got: int = target.heal_amount(ren_burst, target != attacker)
				target.float_text("+%d" % burst_got, Color(0.4, 0.9, 0.45))
				_stat_heal(attacker, burst_got, target)
				_bank_overheal(attacker, target)
				_overflow_spill(attacker, target)
				if rb_crit > 1.0:
					_radiant_cascade(attacker, burst_got, target)
				_vestments_ward(attacker, target, burst_got)
			_message("%s blesses %s with Renewal" % [attacker.unit_name, target.unit_name])
			_log("%s: Renewal on %s — %d HP/turn for %s%s" % [attacker.unit_name,
				target.unit_name, ren_tick, _laid_words(target, 5),
				" (Empowered: the Cleric too)" if empowered else ""], "#70d878")
		# ========== BATCH BU: TRANCHE 2, THE CLERIC NINE ==========
		"recant":
			# THE PRIMARY RESOURCE ONLY, AND THE GUARD IS THE RULE. `resource`
			# is what a hero casts with — Rage, Mana or Focus — and
			# `second_resource` is the SPEC METER (Resonance, Mercy, Faith, the
			# converted half of Focus). This line never touches the second one,
			# so an Arcanist cannot be handed his compounding curve back for 25
			# Mana and Holy cannot refill her own Mercy with it.
			var rc_pct := RECANT_PCT
			if target == null or target.dead or target.resource_name == "" \
					or target.max_resource <= 0:
				_log("%s: Recant finds nothing to give back" % attacker.unit_name,
					"#909090")
			else:
				# Booked as what LANDED rather than what was asked for: a hero
				# already near full takes less than the card's headline, and
				# printing the headline would teach a wrong rule (BT's Inner
				# Arcane lesson).
				var rc_before := target.resource
				var rc_amt := maxi(int(round(target.max_resource * rc_pct)), 1)
				target.resource = mini(target.resource + rc_amt,
					target.max_resource)
				var rc_got := target.resource - rc_before
				target.refresh_bars()
				_sfx("heal", -9.0, 1.3)
				target.float_text("+%d %s" % [rc_got, target.resource_name],
					Color(0.5, 0.8, 1.0))
				_message("%s recants %s's spending" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Recant — %s takes back %d %s (%d%% of maximum)" % [
					attacker.unit_name, target.unit_name, rc_got,
					target.resource_name, int(round(rc_pct * 100))], "#70d878")
		"shared_grief":
			# THE HEALTH IS REMOVED DIRECTLY RATHER THAN THROUGH `take_hit`, on
			# BLOOD OFFERING's precedent and for a second reason of its own.
			# First, this is a PRICE SHE PAYS, not a wound anyone dealt: the
			# damage path would feed Blood Price and every on-damage rider with
			# an event that has no attacker (the recap's ledger is booked on
			# its own, through `_book_self_cost`, since BATCH GF). Second, and
			# this is the one specific to Mercy: crossing
			# below half health is exactly what GENERATES a Mercy stack, so a
			# hit routed through `take_hit` would sometimes pay a fourth one and
			# the card would stop paying "exactly 3".
			var sg_cost := maxi(int(round(attacker.max_hp * SHARED_GRIEF_COST_PCT)), 1)
			# BATCH DH §4 — THE BEST COUPLING IN THE BATCH, AND THE REASON IS
			# STRUCTURAL. Mercy accrues on the CROSSING below half
			# (`_check_below_half` fires once, on `was_above`), so a hero who
			# PARKS in that band pays her exactly once and then nothing — and
			# the Berserker's entire Blood Frenzy band lives down there on
			# purpose. Her engine and his are inverted, and this is the line
			# that makes each the other's fuel: she is starved when the party is
			# healthy, and paid when it is not.
			#
			# IT READS `mercy_threshold` RATHER THAN A LITERAL HALF, which is
			# the rule `_check_below_half` and `take_hit` already keep — the
			# stamp is party-wide and GUARDIAN ANGEL RAISES IT, so a literal
			# 0.5 here would silently disagree with the passive it is named
			# after the moment that node is learned.
			#
			# COMPANIONS ARE EXCLUDED and SHE IS EXCLUDED. A companion is not
			# an ally Mercy has ever counted (`_check_below_half` gates on
			# `is_hero and not is_companion`), and paying her for her OWN
			# wound would double-count the 25% she just paid — the card would
			# fund its own price.
			var sg_low := 0
			for sg_h in heroes:
				if sg_h.dead or sg_h.is_companion or sg_h == attacker:
					continue
				if sg_h.hp <= sg_h.max_hp * sg_h.mercy_threshold:
					sg_low += 1
			var sg_grant := SHARED_GRIEF_MERCY + sg_low * SHARED_GRIEF_PER_WOUNDED
			var sg_hp_before: int = attacker.hp
			attacker.hp = maxi(attacker.hp - sg_cost, SHARED_GRIEF_HP_FLOOR)
			_book_self_cost(attacker, sg_hp_before, ab.display_name)
			attacker.refresh_bars()
			attacker.float_text("-%d" % sg_cost, Color(0.85, 0.35, 0.35))
			if attacker.second_resource_name != "Mercy":
				_log("%s: Shared Grief — %s holds no Mercy to gain" % [
					attacker.unit_name, attacker.unit_name], "#909090")
			else:
				var sg_before := attacker.second_resource
				attacker.second_resource = mini(
					attacker.second_resource + sg_grant, attacker.second_max)
				var sg_got := attacker.second_resource - sg_before
				attacker.refresh_bars()
				attacker.float_text("+%d Mercy" % sg_got, Color(0.95, 0.8, 0.3))
				_sfx("heal", -9.0, 0.6)
				_message("%s takes the grief upon herself" % attacker.unit_name)
				_log("%s: Shared Grief — %d health for %d Mercy (%d/%d)%s" % [
					attacker.unit_name, sg_cost, sg_got,
					attacker.second_resource, attacker.second_max,
					" — %d other hero below half, and the grief is shared" % sg_low \
						if sg_low == 1 else \
					(" — %d other heroes below half, and the grief is shared" % sg_low \
						if sg_low > 1 else "")], "#e8c860")
		"reprisal":
			# HEALING LANDED IN THE LAST TWO TURNS, read off the ledger
			# `_book_healing` keeps — never off the contribution stat, which is
			# sim-only and counts overheal.
			var rp_healed := attacker.healing_done_recent()
			var rp_share := REPRISAL_PERFECT_SHARE if is_perfect else REPRISAL_SHARE
			if rp_healed <= 0 or target == null or target.dead:
				_log("%s: Reprisal — no healing in the last two turns to answer for" % \
					attacker.unit_name, "#909090")
			else:
				var rp_raw := rp_healed * rp_share * mult * randf_range(0.9, 1.1)
				rp_raw = _special_raw(attacker, ab, target, rp_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
				rp_raw *= 1.0 - _blow_resist(attacker, target, "holy")
				var rp_final := maxi(int(round(rp_raw
					* (1.0 - _blow_armor(attacker, ab, target)))), 1)
				# BATCH IC §2 — what lands is what is booked, floated and printed.
				var rp_land := _landed(target, rp_final)
				var rp_pr := _special_bd(attacker, ab, target, ab.pressure)
				var rp_hit: Dictionary = target.take_hit(rp_final, rp_pr)
				_stat("dmg_hero_" + attacker.unit_name, rp_land)
				_stat_bd(attacker, rp_pr)
				await _special_landed(attacker, ab, target, rp_hit, rp_pr)
				if rp_land > 0:
					target.float_text("%d" % rp_land, Color(0.98, 0.90, 0.55))
				_sfx("crit", -7.0, 1.2)
				_message("%s answers for the wounded!" % attacker.unit_name)
				_log("%s: Reprisal — %s, %d%% of the %d she healed in the last two turns%s" % [
					attacker.unit_name,
					("%d damage" % rp_land) if rp_land > 0 else "silenced by %s" % _vow_name(),
					int(round(rp_share * 100)), rp_healed, " [PERFECT]" if is_perfect else ""], "#70d878")
				if rp_hit.died:
					_stat("enemy_deaths")
					_sfx("death", -4.0)
					_message("%s falls!" % target.unit_name)
					_log("† %s dies" % target.unit_name, "#e05050")
					_on_enemy_death(target)
		"ordination":
			# THE LOWEST HOLDER, NOT A CLICK. `faith_stacks` caps at the threshold
			# (`FAITH_RELEASE`), so a grant to an ally already near it throws the
			# excess away; aiming at the floor makes the grant worth its whole
			# `od_grant` every time. It
			# also points the card at the ally COMMUNION CANNOT REACH — that
			# roll is (15 x their OWN stacks)%, i.e. zero for an ally on zero.
			# THE CASTER IS EXCLUDED: his own Faith holds at the threshold and never
			# releases (BH §2), so a stack spent on him buys held mitigation and
			# none of the release engine this card exists to start.
			var od_grant := ORDINATION_FAITH
			var od_pick: BattleUnit = null
			for od_h in heroes:
				if od_h.dead or od_h.is_companion or od_h == attacker:
					continue
				if od_pick == null or od_h.faith_stacks < od_pick.faith_stacks:
					od_pick = od_h
			if od_pick == null or _living_devout() == null:
				_log("%s: Ordination finds nobody to ordain" % attacker.unit_name,
					"#909090")
			else:
				var od_before := od_pick.faith_stacks
				_sfx("heal", -9.0, 0.9)
				_message("%s ordains %s" % [attacker.unit_name, od_pick.unit_name])
				_log("%s: Ordination — %s held the least Faith (%d) and is granted %d" % [
					attacker.unit_name, od_pick.unit_name, od_before, od_grant], "#c8b880")
				_gain_faith(od_pick, od_grant, "ordination")
		"fortified_spirit":
			# THE LOAN IS THREE EQUAL STEPS OF TEN PERCENTAGE POINTS, and it is
			# built that way so the decay is exact rather than a re-derivation
			# that drifts: `step` is 10% of HIS maximum captured at cast, the
			# grant is three of them (four on a perfect), and each turn hands
			# exactly one back. 30 -> 20 -> 10 -> gone, arithmetically.
			#
			# `turns` IS -1 AND THE CLOCK IS `_fortified_tick`'s, deliberately:
			# the generic status tick decrements and never touches `max_hp`, so
			# a status expiring by itself would strand the lent health on the
			# ally forever. One clock, one owner.
			var fs_steps := FORTIFIED_SPIRIT_PERFECT_STEPS if is_perfect else FORTIFIED_SPIRIT_STEPS
			var fs_step := maxi(int(round(attacker.max_hp * FORTIFIED_SPIRIT_STEP_PCT)), 1)
			var fs_lent := fs_step * fs_steps
			if target == null or target.dead:
				_log("%s: Fortified Spirit finds nobody to lend to" % \
					attacker.unit_name, "#909090")
			else:
				# A RE-CAST UNWINDS THE STANDING LOAN FIRST. Two loans on one
				# body would each believe they owned a share of `max_hp`, and
				# the second to expire would hand back health the first already
				# had — the compounding leak this whole effect is guarded
				# against.
				target.expire_fortified_spirit()
				target.max_hp += fs_lent
				var fs_got: int = target.heal_amount(fs_lent, target != attacker)
				target.add_status("fortified", "Fortified Spirit",
					"FS%d" % fs_steps, Color(0.95, 0.88, 0.60), -1,
					"Maximum health lent by the Devout.\nIt sheds a tenth of his maximum at the\nstart of each of this hero's turns —\ncurrent health clamps under it.")
				var fs_st := target.get_status("fortified")
				fs_st["lent"] = fs_lent
				fs_st["step"] = fs_step
				fs_st["src_name"] = attacker.unit_name
				target.refresh_bars()
				target.float_text("+%d MAX" % fs_lent, Color(0.95, 0.88, 0.60))
				_sfx("heal", -8.0, 0.8)
				_message("%s lends %s his own bulk" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Fortified Spirit — %s's maximum rises %d (%d%% of his own) and heals %d; it sheds %d a turn%s" % [
					attacker.unit_name, target.unit_name, fs_lent,
					fs_steps * int(round(FORTIFIED_SPIRIT_STEP_PCT * 100)), fs_got, fs_step, " [PERFECT]" if is_perfect else ""], "#c8b880")
		"reliquary":
			# IT READS `faith_peak`, NOT `faith_stacks`. The peak is BI's
			# high-water mark: it ratchets with the count and never falls inside
			# a battle, so an ally who released down to zero is still paid in
			# full for what they carried. Reading the live count would pay most
			# to whoever happens not to have cashed in yet, which is the exact
			# antagonism BI introduced the field to remove.
			var rq_pct := RELIQUARY_PERFECT_PCT if is_perfect else RELIQUARY_PCT
			var rq_paid := 0
			for rq_h in heroes:
				if rq_h.dead or rq_h.is_companion or rq_h.faith_peak <= 0:
					continue
				var rq_amt := maxi(int(round(attacker.max_hp * rq_pct
					* rq_h.faith_peak)), 1)
				var rq_got: int = rq_h.heal_amount(rq_amt, rq_h != attacker)
				if rq_got <= 0:
					continue
				rq_paid += 1
				rq_h.float_text("+%d" % rq_got, Color(0.95, 0.88, 0.60))
				_stat_heal(attacker, rq_got, rq_h)
				_log("   → Reliquary: %s is paid for a peak of %d Faith (+%d)" % [
					rq_h.unit_name, rq_h.faith_peak, rq_got], "#c8b880")
			if rq_paid == 0:
				var rq_carried := heroes.any(func(rq_x): return not rq_x.dead and not rq_x.is_companion and rq_x.faith_peak > 0)
				_log("%s: Reliquary — %s" % [attacker.unit_name,
					"the heroes who carried Faith take no healing from it" if rq_carried
					else "nobody has carried any Faith yet"], "#909090")
			else:
				_sfx("heal", -7.0, 0.7)
				_message("%s opens the reliquary" % attacker.unit_name)
				_log("%s: Reliquary — %d hero(es) paid %.1f%% of his maximum per point of PEAK Faith%s" % [
					attacker.unit_name, rq_paid, rq_pct * 100.0, " [PERFECT]" if is_perfect else ""],
					"#c8b880")
		"suffering":
			# THE HEAL IS 100% OF THIS CAST'S OWN DAMAGE AND IT DOES NOT GO
			# THROUGH THE RUIN LIFESTEAL. That door is the strike loop's, it is
			# capped at RUIN_LEECH_CAP (0.40) whatever the stacks and whatever
			# the talents, and routing this through it would silently pay 40%
			# with nothing to complain about. Different mechanism, different
			# door — and ON CAST, off `su_final`, never per tick.
			var su_raw := 0.01 * ab.damage * attacker.attack * mult \
				* randf_range(0.9, 1.1)
			su_raw = _special_raw(attacker, ab, target, su_raw)  # LI — the shared door (`_special_raw`): the door's terms, as a strike is paid them (no crit)
			su_raw *= 1.0 - _blow_resist(attacker, target, "shadow")
			var su_final := maxi(int(round(su_raw
				* (1.0 - _blow_armor(attacker, ab, target)))), 1)
			# BATCH IC §2 — THE HEAL IS THE WHOLE OF WHAT LANDED, and a blow the vow refuses
			# landed nothing: it heals nothing and prints no figure.
			var su_land := _landed(target, su_final)
			var su_pr := _special_bd(attacker, ab, target, ab.pressure)
			var su_hit: Dictionary = target.take_hit(su_final, su_pr)
			_stat("dmg_hero_" + attacker.unit_name, su_land)
			_stat_bd(attacker, su_pr)
			await _special_landed(attacker, ab, target, su_hit, su_pr)
			var su_got := 0
			if su_land > 0:
				target.float_text("%d" % su_land, Color(0.75, 0.45, 0.85))
				su_got = attacker.heal_amount(su_land)
				attacker.float_text("+%d" % su_got, Color(0.4, 0.9, 0.45))
				_stat_heal(attacker, su_got, attacker)
			attacker.refresh_bars()
			_sfx("crit", -7.0, 0.6)
			_message("%s opens a wound that thinks" % attacker.unit_name)
			if su_land > 0:
				_log("%s: Suffering — %d damage to %s and %d healed (the whole of it)%s" % [
					attacker.unit_name, su_land, target.unit_name, su_got,
					" [PERFECT]" if is_perfect else ""], "#a050b0")
			else:
				_log("%s: Suffering on %s — silenced by %s, and nothing healed%s" % [
					attacker.unit_name, target.unit_name, _vow_name(),
					" [PERFECT]" if is_perfect else ""], "#a050b0")
			if su_hit.died:
				_stat("enemy_deaths")
				_sfx("death", -4.0)
				_message("%s falls!" % target.unit_name)
				_log("† %s dies" % target.unit_name, "#e05050")
				_on_enemy_death(target)
			else:
				# THE DRIP RIDES THE ENEMY AND PAYS ON THE ENEMY'S CLOCK, which
				# is the axis: eight stacks bought with one turn of his.
				# BATCH DH §3 — THE WOUND RUNS DEEPER IN A BROKEN BODY, and
				# this ties his MADNESS GATE to whoever is generating Break.
				# CR made hard control Broken-gated, so Broken is already the
				# axis the party works toward; nothing in the Occultist's own
				# kit is the fastest way there. A Warden, a Sharpshooter or an
				# Inquisitor breaking the target now pays HIM.
				#
				# IT IS READ ON `target.broken`, THE METER STATE, NOT ON A
				# STATUS — `broken` is deliberately outside `DEBUFF_IDS`'s
				# reach for counting purposes (`_status_count` excludes it by
				# name) because it is a Break-METER state rather than an
				# affliction anybody applied. This is the same distinction
				# `_other_spec_debuff` keeps one screen up.
				#
				# THE PERFECT AND THE BREAK STACK, and deliberately: a perfect
				# cast into a broken body is the best this card has, and both
				# halves are stated on the draft card.
				var su_rate := SUFFERING_PERFECT_RUIN if is_perfect else SUFFERING_RUIN
				if target.broken:
					su_rate += SUFFERING_BROKEN_BONUS
				_apply_status(target, "suffering", SUFFERING_TURNS, su_rate, 0, attacker)
				_log("   → Suffering: %s gains %d Ruin at the start of its turns (%s)%s" % [
					target.unit_name, su_rate, _laid_words(target, SUFFERING_TURNS),
					" (the body is BROKEN — the wound runs deeper)" \
						if target.broken else ""], "#a050b0")
		"transference":
			# A MOVE IS NOT A GAIN. It deliberately does NOT go through
			# `_gain_ruin` — that function arms the detonation threshold on
			# every stack it adds, and stacks already earned once must not arm
			# it a second time simply for changing bodies. CRYOCLASM's precedent
			# exactly, which is likewise kept out of `_hold_release` so no
			# release payoff fires on a relocation.
			var tf_from: BattleUnit = null
			for tf_e in enemies:
				if not _pickable(tf_e) or tf_e == target:
					continue
				if tf_e.status_stacks("ruin") <= 0:
					continue
				if tf_from == null \
						or tf_e.status_stacks("ruin") > tf_from.status_stacks("ruin"):
					tf_from = tf_e
			if tf_from == null or target == null or target.dead:
				_log("%s: Transference finds no mark to move" % attacker.unit_name,
					"#909090")
			else:
				var tf_moved := tf_from.status_stacks("ruin")
				var tf_have := target.status_stacks("ruin")
				var tf_bonus := TRANSFERENCE_BONUS
				tf_from.set_ruin_stacks(0)
				_stamp_ruin_chip(tf_from)
				if tf_have <= 0:
					# The destination carries no mark yet, so one has to exist
					# before its depth can be set. `_apply_status` ADDS the
					# status without arming anything — the threshold lives in
					# `_gain_ruin` alone — and the count is corrected on the
					# next line.
					# BATCH KZ — EXCEPT ON A STUNNED BODY: there the Ruin it adds joins the Stun in a
					# Reckoning, which primes it as it forms (one rule, every Stun), and the primer's
					# log counts the one stack the door laid, before the depth is set below.
					_apply_status(target, "ruin", -1, 0, 0, attacker)
					tf_have = target.status_stacks("ruin")
				target.set_ruin_stacks(tf_have + tf_moved + tf_bonus)
				_stamp_ruin_chip(target)
				_sfx("break", -9.0, 0.8)
				_message("%s drags the ruin onto %s!" % [attacker.unit_name,
					target.unit_name])
				_log("%s: Transference — %d Ruin moves from %s to %s (now %d), and nothing detonates in transit" % [
					attacker.unit_name, tf_moved, tf_from.unit_name,
					target.unit_name, target.status_stacks("ruin")], "#a050b0")
		"anointing":
			# THE PARTY MARKS FOR HIM. Ruin is his alone and three other heroes
			# swing every turn contributing nothing to the meter that IS his
			# spec; for three turns their blades carry it too.
			#
			# THE STATUS RIDES EACH HERO, so the hook in the strike loop asks
			# the ATTACKER a question rather than searching the board, and an
			# ally who dies simply stops carrying it.
			var an_turns := ANOINTING_TURNS
			var an_n := 0
			for an_h in heroes:
				if an_h.dead or an_h.is_companion:
					continue
				an_h.add_status("anointed", "Anointed", "An",
					Color(0.72, 0.40, 0.80), an_turns,
					"Every hit this ally lands applies\n1 Ruin. It counts HITS, not casts.")
				an_n += 1
			_sfx("break", -9.0, 1.2)
			_message("%s anoints the heroes' blades" % attacker.unit_name)
			_log("%s: Anointing — %d heroes' attacks apply 1 Ruin per HIT for %s" % [
				attacker.unit_name, an_n, _laid_words(attacker, an_turns)], "#a050b0")
		# ========== BATCH BV: THE HUNTER FOUR THAT ARE PURE EFFECT ==========
		# The other five carry no `special` at all and ride the ordinary attack
		# pipeline — see the header in `Classes.draft_ability` for why.
		"bloodbond":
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
		"savage_sweep":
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
		"ghostpack":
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
		"preparation":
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
