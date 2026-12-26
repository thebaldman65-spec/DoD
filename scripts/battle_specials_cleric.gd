# REFACTOR battle-resolve — ONE OF THE FIVE FILES THE ARMS OF `_resolve_special` WERE MOVED INTO, BY CLASS POOL.
# THE CLERIC's SPECIALS: each arm of `_resolve_special`'s old `match ab.special:` is its own function here, `_special_<name>`,
# reached through `SPECIAL_ARMS` (battle.gd) from `_resolve_special` (battle_cast.gd). Each arm's lines moved unchanged,
# two tabs shallower; a comment that stood between two arms heads the arm it stood above.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; the arms sit above `battle_cast.gd` because five of them
# call what only that file holds (`_corpse_explosion`, `_rally_forward`, `_blood_debt_payer`, `_live_block_chance`,
# `_other_spec_debuff`), and so the five files are one shelf.
extends "res://scripts/battle_specials_mage.gd"


func _special_divine_shield(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_dawnbreak(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_hymn(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_sanctuary(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_unity(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_cons_ground(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_zeal(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_bulwark(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_bewitch(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_dark_pact(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_hysteria(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("break", -6.0, 1.2)
	for e in enemies.filter(func(en): return _pickable(en)):
		_apply_status(e, "hysteria", -1, 0, 0, attacker)
		_blow_old_gods(attacker, ab, e, "hysteria")
	_message("%s unleashes MASS HYSTERIA!" % attacker.unit_name)
	_log("%s: Mass Hysteria — the warband turns on itself next turn" % \
		attacker.unit_name, "#c070e0")


func _special_second_wind_holy(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_rite_of_return(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_vow_suffering(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_aegis_reversal(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_blight_well(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_covenant_ash(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_kit_heal(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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
		_mender_lays(attacker, target)


func _special_consecration(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_unburden(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_exhortation(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_undying_vigil(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_forsake(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


# BATCH LV — BRAND OF JUDGMENT: the mark is the whole payload; what it does is `_brand_judges`, as the branded enemy's attack
# ends. The Cleric who lays it answers for the Ruin when no Old Gods holder stands (`_living_occultist`), so any core's does.
func _special_judgment_brand(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	if target != null and not target.dead:
		attacker.ruin_keeper = true
		_apply_status(target, "judgment_brand", JUDGMENT_BRAND_TURNS, 0, 0, attacker)
		_sfx("crit", -8.0, 0.9)
		_message("%s brands %s!" % [attacker.unit_name, target.unit_name])
		_log("%s: %s — each attack %s makes on a hero lays %d Ruin on it (%s)" % [attacker.unit_name, ab.display_name,
			target.unit_name, JUDGMENT_BRAND_RUIN, _laid_words(target, JUDGMENT_BRAND_TURNS)], "#e8c860")


# BATCH LV — BLOOM: EVERY HERO's RENEWAL ENDS AND PAYS WHAT IT HAD LEFT AT ONCE, AND HALF AGAIN — its tick times its turns (a
# Renewal of N turns ticks N times). The tick carries its caster's Mercy already, so it is not scaled twice; a hero with none
# is healed off the Cleric's own maximum, which is. Hymn of Hope's riders, in its order. Only a Renewal's harvest feeds
# Overflowing Grace.
func _special_bloom(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("heal", -4.0, 1.0)
	_message("%s calls the Bloom!" % attacker.unit_name)
	_log("%s: %s" % [attacker.unit_name, ab.display_name], "#70d878")
	for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
		var ren: Dictionary = h.get_status("renewal")
		var had := not ren.is_empty()
		var left := maxi(int(ren.get("turns", 0)), 1)
		var amt := attacker.max_hp * BLOOM_FLAT_PCT * _healing_done_mult(attacker)
		if had:
			amt = maxi(int(ren.get("tick", 15)), 1) * left * (1.0 + BLOOM_BONUS)
			h.remove_status("renewal")
		var crit := _heal_crit_mult(attacker)
		h.last_overheal = 0
		var got: int = h.heal_amount(maxi(int(round(amt * crit)), 1), h != attacker)
		h.float_text("+%d%s" % [got, "!" if crit > 1.0 else ""], Color(0.45, 0.9, 0.5), crit > 1.0)
		_stat_heal(attacker, got, h)
		if had:
			_overflowing_grace(h)
		_bank_overheal(attacker, h)
		_overflow_spill(attacker, h)
		_vestments_ward(attacker, h, got)
		if crit > 1.0:
			_radiant_cascade(attacker, got, h)
		_log("   → %s heals %d — %s" % [h.unit_name, got,
			"its Renewal's last %s, and half again" % BattleUnit.turns_words(left) if had else "it held no Renewal"], "#70d878")


# ========== BATCH CE: TRANCHE 3, THE CLERIC NINE ==========
func _special_divine_presence(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_alms(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_vespers(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_elevation(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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
func _special_jubilee(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_mantle(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_breaking_darkness(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_requiem(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_penance(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_resurrection(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_divine_wrath(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_umbral_sigil(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
	_sfx("break", -10.0, 0.7)
	_apply_status(target, "umbral_sigil", 4, 0, 0, attacker)
	_blow_old_gods(attacker, ab, target, "umbral_sigil")
	_message("%s brands %s!" % [attacker.unit_name, target.unit_name])
	_log("%s: Umbral Sigil on %s — its warband shares its pain" % [
		attacker.unit_name, target.unit_name], "#c070e0")


func _special_holy_heal(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_intercession(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_divine_plea(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_renewal(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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
func _special_recant(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_shared_grief(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_reprisal(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_ordination(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_fortified_spirit(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_reliquary(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_suffering(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_transference(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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


func _special_anointing(attacker: BattleUnit, ab: Ability, target: BattleUnit, grade: String, mult: float,
		is_perfect: bool, empowered: bool) -> void:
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
