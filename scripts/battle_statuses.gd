# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE STATUS DOOR AND THE ENGINES: `_apply_status`, the conjunctions, the holds, the DoTs and their ticks, every
# class engine's meter (Faith, Ruin, Focus, Loyalty, Bleed, Poison, the stances), and the heals.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_display.gd"

# Talent chips whose value depends on battle-wide state. Called every loop
# tick and after bleed changes; Iron Will keeps itself fresh inside unit._refresh_chips instead.
func _update_talent_chips() -> void:
	# Heavy Plating's live-total chip lives in refresh_bars, which only HP
	# changes drive — Shieldwall's stance moves that total on its own clock,
	# so re-read it on the same cadence as every other live chip.
	for wd in heroes:
		if not wd.dead and wd.has_engine("heavy_plating"):
			wd.refresh_bars()
	# Pack Bond (Aguila): the party-wide crit boon shows as a live buff chip.
	var ee_bonus := _party_crit_bonus()
	for h in heroes:
		if h.dead or h.is_companion:
			continue
		if ee_bonus > 0.0:
			var ee_pct := int(round(ee_bonus * 100))
			var ee_desc := "%s: Aguila's bond watches over\nthe heroes — +%d%% crit chance." % [
				STATUS_INFO["keen_eyes"][0], ee_pct]
			var ee_info: Array = STATUS_INFO["keen_eyes"]
			h.set_display_chip("keen_eyes", ee_info[0], "+%d%%" % ee_pct,
				ee_info[2], ee_desc, ee_pct)
		else:
			h.remove_display_chip("keen_eyes")
	# OVERBURN's live chip. BATCH BS §2 took the drain out of it with the drain
	# itself — the chip showed two numbers because the spec was a trade and half
	# of it was invisible; there is one number now and it is the bonus. What the
	# chip must still say is that the fire is a BANK: it pays while it stands
	# and pays again when it is spent, which is the spine the drain was bolted
	# onto rather than the spine itself.
	var burn_turns := _total_burn_turns()
	for h in heroes:
		if h.dead or not h.has_engine("overburn"):
			continue
		var ob_pct := int(round((_overburn_mult(h, burn_turns) - 1.0) * 100.0))
		h.update_engine_chip("overburn", "+%d%%" % ob_pct,
			"Overburn: +%d%% damage for every turn of Burn\non the enemy team, up to +%d%%.\nCurrently +%d%% (%d Burn turns standing).\nEvery turn of Burn you CONSUME refunds Mana." % [
				int(OVERBURN_STEP), int(OVERBURN_CAP), ob_pct, burn_turns])
	# BATCH JZ §4 — the class engines' step count on Overburn's cadence: Sanctity's ledger moves
	# on any body's status, so its chip is re-read every tick.
	for mh in heroes:
		if not mh.dead and not mh.is_companion:
			mh.refresh_meter_chips()
	# Seeding Embers: harvest burning deaths (once per corpse).
	for foe in enemies:
		if not foe.dead or foe.seeding_consumed or foe.burn_at_death <= 0:
			continue
		foe.seeding_consumed = true
		for h in heroes:
			if h.dead or h.seeding_ranks == 0:
				continue
			var prev: int = maxi(h.status_power("seeding"), 0) \
				if h.has_status("seeding") else 0
			var seed_pct: int = prev + h.seeding_ranks * foe.burn_at_death
			var sinfo: Array = STATUS_INFO["seeding"]
			var seed_desc := "Seeding Embers: +%d%% damage for the\nnext turn (harvested from a death with\n%d Burn turns left)." % [
				seed_pct, foe.burn_at_death]
			if not h.update_status("seeding", "+%d%%" % seed_pct, seed_desc,
					seed_pct, 2):
				h.add_status("seeding", sinfo[0], "+%d%%" % seed_pct, sinfo[2],
					2, seed_desc, seed_pct)
			_log("   → Talent: Seeding Embers — %s gains +%d%% damage for a turn" % [
				h.unit_name, seed_pct], "#b0a8e0")
	# Chain Ignition: a burning death does not waste its fuel — the turns
	# it still held are SPLIT among the survivors (the corpse-scan pattern
	# Seeding proved, so it catches DoT deaths too). Splitting rather than
	# handing the whole stack to one enemy is what keeps it a SPREAD: it
	# widens the field he is drained for without deepening any one fire.
	for foe in enemies:
		if not foe.dead or foe.ember_consumed or foe.burn_at_death <= 0:
			continue
		foe.ember_consumed = true
		if _living_hero_with("ember_wind") == null:
			continue
		var ew_pool: Array = enemies.filter(func(e): return _pickable(e))
		if ew_pool.is_empty():
			continue
		var ew_tick: int = maxi(foe.burn_tick_at_death, 0)
		# Whole turns only, and none lost: 5 turns across 2 survivors is 3
		# and 2, never 2.5 apiece and never a rounded-away turn.
		var ew_each: int = foe.burn_at_death / ew_pool.size()
		var ew_rem: int = foe.burn_at_death % ew_pool.size()
		for ew_i in ew_pool.size():
			var ew_share: int = ew_each + (1 if ew_i < ew_rem else 0)
			if ew_share <= 0:
				continue
			var ew_t: BattleUnit = ew_pool[ew_i]
			_apply_status(ew_t, "burn", ew_share, 0, ew_tick)
			_log("   → Talent: Chain Ignition — %s of %s's flame passes to %s" % [
				_laid_words(ew_t, ew_share), foe.unit_name,
				ew_t.unit_name], "#b0a8e0")
	# Deathwish / Undying Rage: edge-state chips that light while the
	# Berserker rides low health.
	for h in heroes:
		if h.dead or h.is_companion:
			continue
		if h.deathwish_ranks > 0:
			if h.hp < h.max_hp * 0.35:
				var dw_pct: int = 25 * h.deathwish_ranks
				var dw_desc := "Deathwish: +%d%% damage while below\n35%% health." % dw_pct
				var dw_info: Array = STATUS_INFO["deathwish"]
				h.set_display_chip("deathwish", dw_info[0], "+%d%%" % dw_pct,
					dw_info[2], dw_desc, dw_pct)
			else:
				h.remove_display_chip("deathwish")
		if h.undying_rage > 0:
			if not h.undying_rage_used and h.hp < h.max_hp * 0.25:
				if not h.has_display_chip("undying_rage"):
					var ur_info: Array = STATUS_INFO["undying_rage"]
					h.set_display_chip("undying_rage", ur_info[0], "UNDYING", ur_info[2],
						ur_info[3])
			else:
				h.remove_display_chip("undying_rage")
		# Killing Edge / Bracing: stance-keyed chips that follow the
		# Swordmaster's guard (the add logs once per lighting).
		if h.killing_edge_ranks > 0:
			if h.stance == "aggressive":
				if not h.has_display_chip("killing_edge"):
					var ke_pct: int = 15 * h.killing_edge_ranks
					var ke_info: Array = STATUS_INFO["killing_edge"]
					h.set_display_chip("killing_edge", ke_info[0], "+%d%%" % ke_pct,
						ke_info[2], ke_info[3])
					_log("   → Talent: Killing Edge — +%d%% crit while the Aggressive guard holds" % \
						ke_pct, "#b0a8e0")
			else:
				h.remove_display_chip("killing_edge")
		if h.bracing_ranks > 0:
			if h.stance == "defensive":
				if not h.has_display_chip("bracing"):
					var br_con: int = 30 * h.bracing_ranks
					var br_info: Array = STATUS_INFO["bracing"]
					h.set_display_chip("bracing", br_info[0], "+%d" % br_con,
						br_info[2], br_info[3])
					_log("   → Talent: Bracing — +%d Constitution while the guard holds" % \
						br_con, "#b0a8e0")
			else:
				h.remove_display_chip("bracing")


# THE FEN LURKER's SUBMERGE: `submerged` for `SUBMERGE_TURNS` on itself, once a fight. The picker cannot pass (an empty choice
# resolves to the basic), so it still acts while under — the record's open question 8, its second branch.
func _submerge(u: BattleUnit, ab: Ability) -> void:
	if not _submerge_holds(u):
		_log("%s: %s — nothing of its warband left to hide behind" % [u.unit_name, ab.display_name], "#909090")
		return
	_submerged_once.append(u)
	_apply_status(u, "submerged", SUBMERGE_TURNS, 0, 0, u)
	_sfx("heal", -9.0, 0.6)
	_message("%s sinks beneath the water!" % u.unit_name)
	_log("%s: %s — no blow, card or spell can pick it for %s" % [u.unit_name, ab.display_name, _laid_words(u, SUBMERGE_TURNS)], "#7cc8c8")


# Alpha: when the last tier 3 enemy of the warband falls, the rest are Dazed.
func _kj_alpha_falls(u: BattleUnit) -> void:
	if _kj_combo != "Monster Den" or not _km_tier3(u):
		return
	var rest := _kj_standing().filter(func(e): return e != u)
	if rest.any(func(e): return _km_tier3(e)):
		return
	for e in rest:
		_apply_status(e, "dazed", ALPHA_DAZE_TURNS)
		_kl_float(e, "Alpha")
	_log("   → Alpha: the last tier %d enemy falls, and its warband reels (Dazed)" % ALPHA_TIER, "#e0a060")


# **BATCH FK — THE RUNE OF THE GLASS PRISON RAISES THE LIMIT HERE, AT THE ONE
# PLACE IT IS DECIDED.** Additive with Second Prison rather than a second table:
# +1 either way, so a Cryomancer holding both seals three, and Absolute Zero's
# sentinel still supersedes both. Writing the rune's second body without moving
# this number would have the eviction loop at the bottom of `_hold_freeze`
# release the first one instantly — the exact Frostbind defect BATCH CB found.
func _hold_limit() -> int:
	if _living_hero_with("absolute_zero") != null:
		return 99
	var hl := 1
	if _living_hero_with("second_prison") != null:
		hl += 1
	if _living_hero_with("rune_glass_prison") != null:
		hl += 1
	return hl


# THE ONE PLACE A HOLD BEGINS. **THREE callers, AND THEY ARE NOT THE THREE
# THIS HEADER USED TO NAME** — the Chilled-4 branch of `_apply_status`,
# GLACIAL PRISON and CRYOCLASM (the latter two skip straight to it).
#
# BATCH DR CORRECTED THIS COUNT TWICE OVER, AND BOTH HALVES WERE STALE PROSE
# OF THE SAME SPECIES THE BATCH EXISTS TO SWEEP. It read THREE while DO's
# Cryoclasm had quietly made it FOUR, and it named Flash Freeze, which DR §2
# retired as a strict duplicate of Glacial Prison.
#
# `force` IS AN OPTIONAL ARGUMENT DEFAULTED OFF (Batch BT) and it threads to
# the ONE `_apply_status` call below — the call-site-visible boss exception.
# **NO CALLER OF THIS FUNCTION ARMS IT.** Batch CR §1 took it off the one that
# did, `test_batch_ax` asserts the absence, and the standing rule is that hard
# control lands on a boss only once that boss is Broken. Were one ever to arm
# it again, what it would buy is the freeze landing on an UNBROKEN boss — never
# a longer one, because `timed` below is true for any boss however it got here,
# so a forced boss still shrugs the ice off after a single turn.
func _hold_freeze(target: BattleUnit, src: BattleUnit, force := false) -> void:
	# BATCH BN §1 — THE RE-ENTRANCY GUARD, AND IT IS THE FIRST LINE ON PURPOSE.
	# A release can chill its own target back to four stacks (Honed Shards), and
	# a freeze past the limit evicts and releases another. Either alone is fine;
	# together they are a cycle that runs to the stack limit. Refusing the freeze
	# WHILE a release resolves breaks it without touching either magnitude.
	# The target keeps its stacks and is freezable again by the next chill — the
	# threshold check is `>= 4`, i.e. it reads BEING at four, not REACHING it.
	if _releasing:
		return
	if target.dead or target.has_status("frozen"):
		return
	# No Cryomancer standing — or the victim is a HERO, which Hoarfrost plus
	# an enemy chill can reach — means an ORDINARY freeze, not a hold. A held
	# hero would be a softlock wearing the spec's clothes.
	var cryo := _living_hero_passive("permafrost")
	# BATCH DA §2 — BOTH FACTS COME OUT OF ONE AUTHORED COPY EACH. Glacial
	# Prison's recast refusal PROPOSES the duration this line writes, and CR §3's
	# defect was exactly a duration authored in the handler and again in the
	# gate's table: they diverged, the gate read its own longer number as an
	# improvement, and it stopped refusing anything. `_freeze_holds` and
	# `_freeze_turns` are below; the branches further down still read `holding`
	# and `timed`, which now derive from them rather than restating them.
	var holding := _freeze_holds(target)
	# The boss carve-out: one turn of ice, then it acts again on its own.
	var frozen_turns := _freeze_turns(target, src)
	var timed := frozen_turns > 0
	_apply_status(target, "frozen", frozen_turns, 0, 0, src, force)
	if not target.has_status("frozen"):
		return                      # boss immunity bounced it; the stacks sit
	# BATCH KS §1 — ENTOMBED: the freeze is marked with the body that laid it, its hover says so, and the chill drops to one
	# stack as every hero's freeze does; it keeps its place in the turn order and loses each turn in the frozen branch.
	if _entombs(target, src):
		target.get_status("frozen")["entombed_by"] = src.get_instance_id()
		target.update_status("frozen", String(target.get_status("frozen").get("short", "Fz")),
			"Entombed by the %s:\nfrozen solid until cleansed, or until\nthe %s falls." % [src.unit_name, src.unit_name])
		target.set_chilled_stacks(1)
		target.float_text("ENTOMBED", Color(0.65, 0.88, 1.0))
		_log("   → %s is ENTOMBED (%d stacks of Chilled) — frozen until cleansed, or until %s falls" % [
			target.unit_name, BattleUnit.CHILLED_FREEZE_STACKS, src.unit_name], "#7cc8f0")
		return
	# (`was_frozen` was stamped here until Batch BJ §1 — the old "shattering"
	# passive's counter, unread since AS replaced that passive. Deleted.)
	# BJ §3a: a freeze that LANDED while his grip stands is the Cryomancer's
	# signature moment (a boss's one-turn ice included; a hero-side or
	# cryomancer-less flash-freeze is not his).
	if holding:
		_sig("permafrost")
	if not holding:
		target.set_chilled_stacks(1)
		_log("   → %s FREEZES SOLID (4 stacks of Chilled)" % target.unit_name,
			"#7cc8f0")
		return
	_holds.append(target)
	# A fresh prison starts on a fresh charge (Batch AT §8) — an enemy released
	# and re-frozen has not been held for the sum of both stints.
	target.hold_turns = 0
	# The pile stays MAXED while he holds it — the ember belongs to the
	# release, not to the freeze (Absolute Zero's old "keeps all 4" clause is
	# redundant under an indefinite hold, which is why it was re-specced).
	target.set_chilled_stacks(4)
	if not timed:
		# Off the timeline entirely: it is not going to act, and §4's empty
		# slot in the turn bar is this line made visible.
		target.next_time = INF
	_log("   → %s is HELD in the ice — %s" % [target.unit_name,
		("a boss shrugs it off after %s" % _laid_words(target, frozen_turns))
		if timed else "it holds until the Cryomancer releases it or falls"], "#7cc8f0")
	target.float_text("HELD", Color(0.65, 0.88, 1.0))
	# §4's other half: the nameplate says HELD, not "Fz", and the tooltip
	# names every door out. A player who cannot see why an enemy stopped
	# taking turns is being shown a bug, not a mechanic.
	var hold_st := target.get_status("frozen")
	if not hold_st.is_empty():
		hold_st["label"] = "HELD"
	target.update_status("frozen", "HELD", _hold_tooltip(timed))
	_hold_freeze_riders(target, cryo)
	# Over the limit: the OLDEST prison gives out. This is a RELEASE, so it
	# pays out through _hold_release like every other one — Shockwave
	# and Honed Shards fire on it too.
	# BATCH CB — IT COUNTS CELLS, NOT BODIES, AND A FROSTBOUND PAIR IS ONE
	# CELL. Frostbind's own text promises that a pair reaching the threshold
	# "freezes together", and against `_holds.size()` that promise was FALSE BY
	# ONE LINE: the second partner's freeze pushed the count past a limit of 1
	# and immediately evicted the first, so the pair took turns being held.
	# FOUND BY DRIVING IT RATHER THAN BY READING IT — the card looked like it
	# worked, because one of the two really was frozen.
	#
	# THIS IS THE ONLY WAY THE CARD PAYS OFF ITS OWN SYNERGY LINE ("how a
	# one-hold Cryomancer comes to hold two") WITHOUT TOUCHING `_hold_limit`,
	# which is what Second Prison and Absolute Zero buy and what a limit bump
	# here would silently make free. A bound pair is ONE prison with two bodies
	# in it, and a THIRD enemy still evicts them both, oldest first.
	while _hold_cells() > _hold_limit() and not _holds.is_empty():
		_hold_release(_holds[0], "the oldest prison gives out")


# **BATCH FK — THE RUNE OF THE KILLING COLD.** An enemy at maximum Chill takes a
# share of its own pile whenever he casts. The share is `rune_killing_cold`
# percent of the victim's MAXIMUM health per stack, so a deep pile on a large
# body is worth what a deep pile on a large body should be — a flat number per
# stack would be a rounding error on a boss and a execute on a mob.
#
# **"MAXIMUM CHILL" IS FOUR, THE FREEZE THRESHOLD**, and it is written `>= 4`
# rather than `== 4` deliberately: the Rune of the Deep Cold lifts the cap, and
# an equality here would make the two runes silently exclusive — the deepest
# piles in the game would be the ones this rune stopped reading.
#
# **IT GOES THROUGH `take_tick_damage`, NOT `take_hit`.** This is the cold
# working, not a blow he threw: it must not roll a crit, must not be parried,
# must not feed a counter, and must not carry Break. A kill still routes through
# `_on_enemy_death` because that is where the function's own lethal path ends.
#
# **BATCH HE §1 — AND IT ASKS HIS ENGINE (ruled).** Chilled is the Cryomancer's —
# Permafrost's Razor Ice lays it — and the rune is gated on that engine at every
# door (`Runes.ENGINE_READ`); a wearer without it is told the rune sits out (GX),
# so the bill must not fire off a pile a drafted Frostbolt built. Until HE it did,
# which is what GV sorted as HALF-WORKS.
func _killing_cold_cast(caster: BattleUnit) -> void:
	if caster.rune_killing_cold <= 0 or not caster.is_hero or caster.is_companion \
			or not caster.has_engine("permafrost"):
		return
	for e in enemies:
		if not _pickable(e) or not e.has_status("chilled"):
			continue
		var kc_stacks: int = e.status_stacks("chilled")
		if kc_stacks < 4:
			continue
		var kc_dmg: int = maxi(int(round(e.max_hp * 0.01
			* caster.rune_killing_cold * kc_stacks)), 1)
		# BATCH HY §1a — BORROWED AND PUT BACK, the five callbacks' shape: this runs
		# at the cast's own line, before its strike, so a frame left naming the rune
		# booked the cast's whole strike under the rune's label — and the Weaver's
		# tally, which reads the cast's label, went blind to it. Found by HY's census.
		var kc_was_src := _dmg_src
		var kc_was_label := _dmg_label
		var kc_was_name := _dmg_src_name
		_dmg_frame(caster, "Rune: the Killing Cold", caster.unit_name)
		kc_dmg = _rootbound_precut(e, kc_dmg)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var kc_died: bool = e.take_tick_damage(kc_dmg, "-%d" % kc_dmg,
			Color(0.65, 0.88, 1.0))
		_stat("dmg_hero_" + _contrib_name(caster), kc_dmg)
		_log("   → Rune: the Killing Cold — %s's own ice bites for %d (x%d)" % [
			e.unit_name, kc_dmg, kc_stacks], "#7cc8f0")
		if kc_died:
			_stat("kills")
			_sfx("death", -4.0)
			_message("%s falls!" % e.unit_name)
			_log("† %s dies" % e.unit_name, "#e05050")
			_on_enemy_death(e)
		_dmg_frame(kc_was_src, kc_was_label, kc_was_name)


# What rides a freeze: the Mana it pays back and the cold it rolls outward.
func _hold_freeze_riders(target: BattleUnit, cryo: BattleUnit) -> void:
	# Glacial Economy: every freeze pays its caster back in Mana.
	var gl_h := _living_hero_with("glacial_ranks")
	if gl_h != null and gl_h.resource_name == "Mana":
		var gl_mana := maxi(int(round(gl_h.max_resource * 0.01 * gl_h.glacial_ranks)), 1)
		gl_h.resource = mini(gl_h.resource + gl_mana, gl_h.max_resource)
		gl_h.float_text("+%d Mana" % gl_mana, Color(0.5, 0.7, 1.0))
		gl_h.refresh_bars()
		_log("   → Talent: Glacial Economy — the freeze returns %d Mana" % gl_mana,
			"#b0a8e0")
	# Bitter Cold: the freeze rolls outward — every OTHER enemy catches
	# stacks. One cascade at a time: a freeze the spread itself causes never
	# re-spreads (that way lies the ice age).
	var bc_h := _living_hero_with("bitter_cold_ranks")
	if bc_h != null and not _bitter_echoing:
		_bitter_echoing = true
		var bc_pool := enemies.filter(func(e): return _pickable(e) and e != target)
		if not bc_pool.is_empty():
			_log("   → Talent: Bitter Cold — the freeze rolls across the field",
				"#b0a8e0")
			for bc_e in bc_pool:
				for _bc_i in bc_h.bitter_cold_ranks:
					if not bc_e.dead:
						_apply_status(bc_e, "chilled", 3, 0, 0, bc_h)
		_bitter_echoing = false


# THE ONE PLACE A HOLD ENDS. Every caller names its reason in the log, because
# "why is that enemy moving again" must always have an answer on screen.
#
# BATCH BN §1 — THE CYCLE `_releasing` BREAKS, WRITTEN OUT IN FULL BECAUSE THE
# GUARD IS THE ONLY THING PREVENTING IT AND A LATER BATCH WOULD DELETE IT FOR
# LOOKING REDUNDANT. Neither half is a bug on its own:
#   · a release comes back on HOLD_RELEASE_STACKS (1) and Honed Shards then
#     applies 3 — exactly the 4 that flash-freezes — so EVERY release re-freezes
#     its own target. The comment at the Honed Shards site below has always said
#     so, and it was accurate;
#   · a freeze past `_hold_limit()` evicts the oldest prison, which is a release.
# Put together at a limit of 1 they are a TWO-BODY CYCLE: freezing a second
# enemy evicts the first, whose release re-freezes it, which evicts the second,
# whose release re-freezes IT — until GDScript's stack limit. Measured at 23
# stack-overflow events per 400 budget-12 battles (Batch BF §3) and 15 in four
# runs with a Thaw Cryomancer (BG §1), and it is DETERMINISTIC, not a race.
# The guard refuses a freeze while a release resolves; every authored magnitude
# is left alone.
func _hold_release(target: BattleUnit, reason: String) -> void:
	if not _holds.has(target):
		return
	# The body is its own function for one reason: GDScript has no `finally`,
	# the body already carries an early return, and a flag left standing would
	# refuse every freeze for the rest of the battle. Set in one place, cleared
	# in one place, whatever the body does.
	_releasing = true
	_hold_release_body(target, reason)
	_releasing = false


# BATCH FK — the Glass Prison's cell giving out. It goes through `_hold_release`
# like every other release, so Shockwave, Honed Shards and Frostbound Hours all
# fire on it — the same argument `_hold_freeze`'s eviction makes for routing the
# limit's own eviction through the named door rather than erasing a hold.
func _on_glass_shatter(victim: BattleUnit) -> void:
	if not _is_held(victim):
		return
	_hold_release(victim, "the glass cell shatters (Rune: the Glass Prison)")


func _hold_release_body(target: BattleUnit, reason: String) -> void:
	_holds.erase(target)
	target.remove_status("frozen")
	_log("   → %s is released from the ice — %s" % [target.unit_name, reason],
		"#7cc8f0")
	if target.dead:
		return
	# BATCH BL §1: back on the timeline means back to declaring — the player
	# should see what the thawed enemy means to do before it does it.
	_declare_intent(target)
	# BATCH FK — THE RUNE OF THE SECOND WINTER. A released enemy comes back on
	# `HOLD_RELEASE_STACKS` (one) by the standing rule; the rune returns it on
	# the depth the hold was WORTH instead — `hold_turns`, the same counter
	# Shatter is paid on and Frostbound Hours reads two clauses down, so the
	# rune and those two can never disagree about how long a prison stood.
	#
	# **READ BEFORE HONED SHARDS**, for the reason that clause is written last:
	# a re-freeze zeroes the counter. And it is a FLOOR rather than a
	# replacement — `maxi` against the standing one — so the rune can only ever
	# leave more cold behind, never less, which is what makes it safe beside a
	# later batch lowering `HOLD_RELEASE_STACKS`.
	var sw_stacks := HOLD_RELEASE_STACKS
	var sw_h := _living_hero_with("rune_second_winter")
	if sw_h != null and target.hold_turns > 0:
		sw_stacks = maxi(HOLD_RELEASE_STACKS, target.hold_turns)
		_log("   → Rune: the Second Winter — the ice does not let go (%d Chilled, the prison's own depth)" % \
			sw_stacks, "#7cc8f0")
	target.set_chilled_stacks(sw_stacks)
	if is_inf(target.next_time):
		# Back onto the timeline a full basic action from NOW — never
		# instantly, and never at the stale clock it was frozen on.
		target.next_time = _clock + BASIC_DELAY * 100.0 \
			/ maxf(target.effective_speed(), 0.1)
	# BATCH BM §2 — FROSTBOUND HOURS (Cryomancer, Thaw row 8). It reads the
	# DEPTH of the charge (`hold_turns`, the same counter Shatter is paid on)
	# and converts it into the party's cooldowns — a currency the lane has
	# never been able to buy. Read BEFORE Honed Shards can re-freeze the
	# target and zero the counter.
	var fb := _max_hero_rank("frostbound_hours")
	if fb > 0 and target.hold_turns > 0:
		var refund: int = int(target.hold_turns / fb)
		if refund > 0:
			for h in heroes:
				if h.dead or h.is_companion:
					continue
				# BATCH BQ: one implementation (`_tick_cooldowns`), per hero.
				_tick_cooldowns(h, refund)
			_log("   → Talent: Frostbound Hours — %d turn%s off every cooldown" % [
				refund, "" if refund == 1 else "s"], "#b0a8e0")
	# Shockwave: the release is paid out in TIME rather than damage —
	# the purest thing in the tree. Same arithmetic as Ability.delay_push.
	var st := _hero_shattered_tempo()
	if st > 0.0:
		_log("   → Talent: Shockwave — the release sets the field back",
			"#b0a8e0")
		for e in enemies:
			if _pickable(e) and e != target and not _is_held(e):
				e.next_time += st * 100.0 / maxf(e.effective_speed(), 0.1)
	# Honed Shards LAST: the release leaves the thawed target already deep in the
	# cold. Since BATCH BN §1 it can no longer re-freeze the enemy it just thawed
	# — `_releasing` refuses that — which closes the MILD version of the same
	# fault as well as the crash: an Ice Lance release that instantly re-took its
	# own hold, so the release read as a no-op. The stacks still land, so the
	# next chill on that target freezes it again (`>= 4`, not `== 4`).
	var hs := _max_hero_rank("honed_shards_ranks")
	if hs > 0 and not target.dead:
		var hs_h := _living_hero_with("honed_shards_ranks")
		_log("   → Talent: Honed Shards — the thaw leaves %d fresh stacks" % hs,
			"#b0a8e0")
		for _hs_i in hs:
			if not target.dead:
				_apply_status(target, "chilled", 3, 0, 0, hs_h)


# Shockwave is the tree's only FLOAT counter, so it needs its own
# scanner: _max_hero_rank reads ints.
func _hero_shattered_tempo() -> float:
	var best := 0.0
	for h in heroes:
		if not h.dead:
			best = maxf(best, h.shattered_tempo)
	return best


# The ledger is authoritative, so it has to stay true. Called at the top of
# every turn, before anything reads it.
func _hold_sync() -> void:
	# The grip is his: if no Cryomancer stands, every prison opens. Nothing in
	# §1 says so, because §1 never contemplates him dying — but a dead hero
	# holding an enemy out of the fight forever is the softlock the boss
	# carve-out exists to refuse, arriving through a different door.
	if _living_hero_passive("permafrost") == null:
		for u in _holds.duplicate():
			_hold_release(u, "the Cryomancer's grip is gone")
		return
	for u in _holds.duplicate():
		# BATCH BL §1: a held enemy is off the timeline entirely — it is not
		# going to act, so it declares nothing. Same rule §4's missing turn-bar
		# slot already states, applied to the plate.
		_discard_intent(u, "held")
		if u.dead:
			_holds.erase(u)
		elif not u.has_status("frozen"):
			# The boss carve-out landing, or an enemy Cleansing Rite (which
			# cannot reach a hold — see _cleansable_debuffs — but a later
			# batch might add a door this catches).
			_hold_release(u, "the ice runs out")
		else:
			# THE CHARGE (Batch AT §8). One increment per turn per prison, at
			# the top of the turn, on the one pass that already walks the ledger.
			# The chip is rewritten with it, because a charge the player cannot
			# see is a decision they cannot make.
			u.hold_turns = mini(u.hold_turns + 1, SHATTER_TURN_CAP)
			# BJ §3a: the charge crossing three IS "a hold held ≥3 turns" — it
			# rises once per turn and resets on a re-freeze, so == fires once
			# per hold.
			if u.hold_turns == 3:
				_sig("permafrost_b")
			u.update_status("frozen", "HELD %d" % u.hold_turns,
				_hold_tooltip(u.is_boss))


func _kn_status_desc(id: String, target: BattleUnit, desc: String) -> String:
	if id == "mocked" and _kj_combo == "Rage Company" and target != null and not target.is_hero:
		return KN_MOCKED_UNPULLED
	return desc


# `force` is the ONE way past the boss immunity, and ONE caller passes it:
# Pommel Strike's Perfect, on its own target. Batch CR §1 took Snare Trap's
# perfect off it, and Batch HU §3b stopped Downwind's copy carrying it to a
# second body. It is an explicit argument rather than a name check inside
# here, so the exception stays visible at the call site that bought it.
func _apply_status(target: BattleUnit, id: String, turns: int, power := 0,
		tick := 0, src: BattleUnit = null, force := false) -> void:
	# Bosses shrug off Stuns, Freezes, and mind magic until Broken.
	#
	# BATCH DP — RUINED MIND (Occultist, Madness row 8) IS THE ONE EXCEPTION,
	# AND IT IS THE NODE'S WHOLE JOB. The Madness lane's own header states the
	# constraint — every effect in it is refused by a boss until Broken — and a
	# row-8 cell is the cell that REMOVES the constraint its lane has worked
	# around all game. It pays for it in RUIN, the one currency the passive
	# guarantees, so the node is not a bet on the draw.
	#
	# SCOPED THREE WAYS AND EVERY ONE OF THEM MATTERS: to `bewitch` alone (the
	# only one of the three the Occultist can apply without drawing a card, and
	# the only one his node's text names); to a HERO src holding the node (an
	# enemy's charm keeps meeting the boss's own immunity); and to a target
	# already bearing the depth. IT IS SELF-ENABLING BY CONSTRUCTION: the
	# `bewitch` handler marks Ruin on the line after this refusal, so a refused
	# cast still deepens the mark that eventually opens the gate.
	#
	# THE EXCEPTION LIVES INSIDE THE REFUSAL RATHER THAN IN ITS CONDITION, AND
	# THAT IS NOT COSMETIC: `test_batch_ah` §4 and `test_batch_ax` §4 both pin
	# this `if` line as a LITERAL, because the boss rule is the kind of promise
	# a later batch could dissolve by widening one condition. An exception
	# spliced into the line would have moved the needle out from under both.
	if not force and id in ["stunned", "frozen", "psychosis", "bewitch", "hysteria"] \
			and target.is_boss and not target.broken:
		var mind_open := id == "bewitch" and src != null and src.is_hero \
			and src.broken_mind > 0 \
			and target.status_stacks("ruin") >= src.broken_mind
		if not mind_open:
			target.float_text("IMMUNE", Color(0.75, 0.75, 0.75))
			_log("   → %s resists the %s (boss — Break them first)" % [target.unit_name,
				String(STATUS_INFO[id][0])], "#909090")
			return
		_log("   → Talent: Ruined Mind — %d Ruin has hollowed %s out; the charm holds" % [
			target.status_stacks("ruin"), target.unit_name], "#b0a8e0")
	# BATCH BR — IRONCLAD refuses the three statuses that COST HIM A TURN,
	# and nothing else. It sits beside the boss immunity because it is the
	# same kind of rule (this unit does not take that status) and above
	# Hallowed because it is narrower — three named ids, not every debuff.
	#
	# THE FOURTH THING IT REFUSES, BROKEN, IS NOT HERE AND MUST NOT BE ADDED:
	# Broken is a Break-METER state written inside `unit.take_hit`, not a
	# status anyone applies, and it is refused there BY A CAP AT 99 rather
	# than by a refusal. Adding "broken" to this list would look like the
	# same rule and would quietly replace a delay with a negation.
	#
	# `force` DOES NOT BYPASS IT. That argument means "a boss is not immune
	# here"; a hero who spent 20 Rage on three turns of not losing a turn is a
	# different promise.
	# BATCH CR §1 — EXACTLY ONE CALLER PASSES IT NOW: Pommel Strike's perfect,
	# which is still expressible because that card KEPT ITS BAR (25 damage, so
	# `runs_skill_check()` is true). Two abilities bought the same carve-out
	# with perfects CN orphaned and both were BROKEN-gated from CR §1 instead;
	# Snare Trap is the one of those two still standing, and the other was
	# retired at DR §2. A future caller passing `true` is re-opening that door:
	# the standing rule is that hard control lands on a boss only once it is
	# Broken. **BATCH DR's COUNTER TIME IS A NEW `stunned` APPLIER AND PASSES
	# NOTHING**, so it inherits the refusal rather than arguing with it.
	if target.has_status("ironclad") and id in ["stunned", "frozen", "dazed"]:
		target.float_text("IRONCLAD", Color(0.80, 0.80, 0.88))
		_log("   → %s refuses the %s (Ironclad)" % [target.unit_name,
			String(STATUS_INFO[id][0])], "#c0c0d0")
		return
	# Hallowed (Empowered Divine Plea): shrugs off every new debuff.
	if target.has_status("sanctified") and BattleUnit.DEBUFF_IDS.has(id):
		target.float_text("HALLOWED", Color(0.98, 0.88, 0.55))
		_log("   → %s is Hallowed — the %s cannot take hold" % [target.unit_name,
			String(STATUS_INFO[id][0])], "#e8c860")
		return
	if id == "renewal":
		target.renewal_early = _mender_stands_for(target)  # feat/mender-core — read as it lands, for its chip
	var info: Array = STATUS_INFO[id]
	# Permafrost: Chilled stacks the Cryomancer applies NEVER expire (-1 =
	# battle-long). Scoped to the src — enemy-applied chill keeps the
	# 3-turn clock.
	var eff_turns := turns
	if id == "chilled" and src != null and src.is_hero \
			and src.has_engine("permafrost"):
		eff_turns = -1
	# BATCH CB — EMBERKEEP (Pyromancer draft, tranche 3), AND THIS ONE CLAUSE IS
	# THE WHOLE ABILITY. Burn the holder applies lands at DOUBLE duration.
	#
	# IT IS SCOPED TO THE SRC, EXACTLY AS PERMAFROST IS ONE LINE ABOVE, and that
	# is what makes it correct rather than merely working: an enemy Ashblade's
	# burn, a rune's burn and a second applier's burn all pass through this same
	# function, and none of them is his. It is also why there is no per-ability
	# list to keep up to date — Fireball, Flamewave, Firestorm, Ember Debt,
	# Cinder Trail and anything a later batch adds ride it by doing nothing.
	#
	# IT DOUBLES AT APPLICATION AND IS NOT RETROACTIVE, which is the card's own
	# text and the distinction from STOKE (which doubles what is already
	# standing). Fire on the board when the window opens is untouched, because
	# this site only ever sees Burn ARRIVING.
	#
	# THE GUARD ON `turns > 0` IS LOAD-BEARING AND IS THE `full_turns` LESSON
	# THROUGH A NEW DOOR (Batch BV): a NEGATIVE turn count is a PERMANENCE FLAG
	# rather than a duration, so doubling it would turn -1 into -2 — a number
	# nothing downstream understands — and would quietly un-permanent a
	# battle-long fire.
	#
	# BATCH DH §2 — THE KEEP IS THE PARTY'S NOW, NOT ONLY HIS. It used to read
	# `src.has_status("emberkeep")`, so a Burn any OTHER hero applied burned at
	# its own length while the Pyromancer stood beside it holding the window
	# open. He becomes the party's Burn AMPLIFIER, which is what makes §1's
	# Choking Smoke worth drafting beside him — the two clauses are one loop.
	#
	# `src.is_hero` IS THE GUARD AND IT IS LOAD-BEARING. "Anyone" means anyone
	# in the PARTY: an enemy Ashblade's burn, and a rune's, must still land at
	# its own length, or the card would double the fire eating the heroes. The
	# old scoping did that work by accident (only he held the status); saying it
	# outright is what lets the holder be someone else.
	if id == "burn" and turns > 0 and src != null and src.is_hero \
			and _emberkeep_holder() != null:
		eff_turns = turns * EMBERKEEP_MULT
	# BATCH LV — TARRED: ANY BURN LAID ON THIS BODY LASTS TWICE AS LONG, WHOEVER LAYS IT, so it asks the TARGET and never the
	# source (Emberkeep's opposite), and doubles what the keep has doubled. Emberkeep's guard, for its reason: a negative
	# count is a permanence flag. A card that writes a standing Burn's clock (Flamewave, Stoke) lays none, and passes no door.
	if id == "burn" and eff_turns > 0 and target.has_status("tarred"):
		eff_turns *= TARRED_BURN_MULT
	# BATCH BM §2 — THE "IT STOPS EXPIRING" ROW-8 NODES, at ONE site, because
	# they are one rule pointed at more than one status family and two copies of
	# it would drift. -1 is the project's existing battle-long marker (the same
	# one Permafrost sets one line above), so nothing downstream needed teaching.
	#   THE WHOLE ROOM   (Warden, Threat row 8)   — his taunts never lapse
	#   ETERNAL GROUND   (Devout, Zeal row 8)     — the banner never expires
	# BATCH DP — IT WAS THREE AND IS TWO. Permanent Delusion was the third and it
	# kept PSYCHOSIS, BEWITCH and HYSTERIA alive; two of those three have no
	# applier the Occultist is guaranteed, so the cell was re-pointed onto Ruin
	# and renamed RUINED MIND. Its new read is the boss-immunity gate at the top
	# of this function, not this one. THE SHAPE OF THE SITE IS UNCHANGED and a
	# third family can still join it.
	# Scoped to the SRC in every case, exactly as Permafrost is: an enemy's
	# taunt keeps its clock.
	if src != null and src.is_hero:
		if id == "mocked" and src.whole_room > 0:
			eff_turns = -1
		elif id == "cons_ground" and src.eternal_ground > 0:
			eff_turns = -1
	# BATCH FT — SANCTITY'S PAYOUT, AND IT IS THE FOURTH CLAUSE OF THE SAME
	# SENTENCE THE THREE ABOVE WRITE. Permafrost, Emberkeep and the two row-8
	# nodes all lengthen a status SCOPED TO THE SRC; a class core paying
	# "duration" is that shape with the scope widened from one status to all of
	# them, so it lands here rather than in `add_status`.
	#
	# **OFF THE APPLIER, NEVER OFF THE VICTIM — AND THAT IS THE DIFFERENCE FROM
	# FLEETING.** `mod_status_turns` is the game's one general duration term and
	# it is read in `laid_turns`, off the body RECEIVING the status. Sanctity is
	# the other direction, and a function that receives no source cannot ask it.
	#
	# **THE `turns > 0` GUARD IS EMBERKEEP'S GUARD FOR EMBERKEEP'S REASON**: a
	# negative count is a PERMANENCE FLAG, and adding to it would produce a
	# number nothing downstream understands and quietly un-permanent a
	# battle-long status.
	#
	# **AND WHAT IT REACHES IS COUNTED, NOT DESCRIBED.** A call that passes no
	# `src` and a direct `add_status` (which has no source parameter) cannot see
	# this line. **BATCH IL §1 PARTITIONED THE SOURCELESS CALLS** by whether a
	# Cleric can be their source, and passed him at every live one he can — so
	# a status a Cleric lays reaches here with him as its source, but for four
	# kept apart on purpose: two items (the pouch is the party's), a charmed
	# enemy's Daze (an ambiguous source, DI's rule) and the Ruin primer (the
	# engine's own clock). `check_ft` §3i and `check_di`
	# §1 print the live counts; `docs/reports/IL-partition.tsv` carries the partition, a row a site.
	if eff_turns > 0 and src != null and src.sanctity_active:
		eff_turns += src.sanctity_turn_bonus()
	# BATCH HS §2g — WHAT A RE-APPLICATION FINDS, READ BEFORE IT LANDS: a status
	# already standing inside a composition is re-applied there by its own rule
	# (unit.gd's branch for it runs on its own entry), and the log says what moved.
	var hs_inside: Dictionary = target.composition_of(id)
	var hs_before: Dictionary = {}
	if not hs_inside.is_empty():
		var hs_part: Dictionary = target.get_status(id)
		hs_before = {"turns": int(hs_part.get("turns", 0)),
			"stacks": int(hs_part.get("stacks", 1)),
			"clock": BattleUnit.composition_turns(hs_inside)}
	# BATCH HW §3 — THIN BLOOD'S PRICE IS CHARGED HERE, AT THE DOOR EVERY POISON PASSES (ruled: a
	# straight bug, not a magnitude). It was charged in `_apply_poison` alone, which the barb the rune
	# buys and Explosive Shot never reach — they lay their Poison here with a tick of their own — and
	# where it was charged `_dot_pass` read the zero as *no tick set* and dealt the legacy figure. So
	# every Poison he lays is laid at zero, and the entry says the zero is meant (`zero_tick`).
	var hw_thin := id == "poison" and _thin_blood_price(src)
	if hw_thin:
		tick = 0
	# BATCH KN — a taunt Blood in the Water does not pull says so (`_kn_status_desc`); every other status its own words
	var kn_desc := _kn_status_desc(id, target, String(info[3]))
	if kn_desc != String(info[3]):
		info = info.duplicate()
		info[3] = kn_desc
	target.add_status(id, info[0], info[1], info[2], eff_turns, info[3], power, tick)
	if hw_thin:
		var hw_ps: Dictionary = target.get_status("poison")
		if not hw_ps.is_empty():
			hw_ps["zero_tick"] = true
	# Batch W: the sim report's `st/b` column — every status a hero lands on another body, an affliction
	# on an enemy and a blessing on an ally alike (only sites that pass src are counted; the changelog owns
	# the list). BATCH IM §0.6 — NAMED FOR WHAT IT COUNTS: BF's label called it a count of debuffs, which the
	# tally never was, and it is renamed, not narrowed — IL §1c's Sanctity figures read through it.
	# The src name also rides the status so mitigation it later performs
	# (Interpose charges, barrier absorbs) can credit its caster.
	if src != null:
		if src.is_hero and target != src:
			var st_name := _contrib_name(src)
			if st_name != "" and st_name != "(unattributed)":
				_stat("st_hero_" + st_name)
		var st_stamp := target.get_status(id)
		if not st_stamp.is_empty():
			st_stamp["src_name"] = src.unit_name
	# BATCH HS §2 — THE CONJUNCTION IS MADE HERE, AT THE STATUS DOOR, the moment the
	# arriving status has taken hold (every refusal above has returned) and before
	# any hook below copies it onward — so Frostbind's mate, a Downwind carry and a
	# Rime echo each meet their own body's partner through this same line.
	if not hs_inside.is_empty():
		_log_reapplied_inside(target, id, hs_inside, hs_before, src)
	else:
		_conjoin(target, id, src)
	# BATCH CB — FROSTBIND'S FIRST CLAUSE: Chilled landing on either partner
	# lands on the other too. It sits HERE for CREEPING DEATH's exact reason —
	# above every per-status branch, because the `chilled` branch below returns
	# early and a hook under it would never run.
	#
	# `_frostbinding` IS A RE-ENTRANCY LOCK, NOT A CONVENIENCE. Without it the
	# copy onto the partner re-enters this function, finds the partner bound, and
	# copies straight back — a two-body cycle that runs to GDScript's stack
	# limit, which is the AS crash in a new costume and exactly what BN's guard
	# was built to stop on the freeze side.
	#
	# IT RUNS THROUGH `_apply_status` RATHER THAN WRITING THE PILE, so the
	# partner's fourth stack FLASH-FREEZES exactly as its own would — which is
	# how "if both partners reach the threshold the pair freezes together" is
	# true without a line of its own. BN'S GUARD IS RESPECTED BY CONSTRUCTION
	# rather than worked around: the freeze that follows goes through
	# `_hold_freeze`, whose first line already refuses to begin one while a
	# release resolves.
	if id == "chilled" and not _frostbinding and target.has_status("frostbind"):
		var fb_mate := _frostbind_partner(target)
		if fb_mate != null and _pickable(fb_mate):
			_frostbinding = true
			_apply_status(fb_mate, "chilled", turns, power, tick, src, force)
			_frostbinding = false
	# BATCH CH — DOWNWIND. THE ONE SPEC IN THE GAME WHOSE PASSIVE AN ALLY CAN
	# PAY INTO, finally given a card that says so: Trapper's breadth term counts
	# afflictions from ANY source (his `PROTECTED_CORES` entry says exactly
	# that), and nothing had ever exploited it.
	#
	# IT SITS BESIDE FROSTBIND'S COPY because it is the same shape — a status
	# landing on one body appearing on a second — and ABOVE the per-status
	# branches for Creeping Death's reason: `chilled`, `burn` and `poison` each
	# return early below, so a hook underneath them would silently miss every
	# affliction a Cryomancer, a Pyromancer or the Survivalist himself applies,
	# which is most of what the card is for.
	#
	# IT COVERS EVERY HERO, HIMSELF INCLUDED, AND THAT IS ONE RULE RATHER THAN A
	# CARVE-OUT. Excluding the caster would make the card read as inert on every
	# turn he spent applying his own board, and an invisible special case at a
	# shared door is the thing this file keeps warning about. Companions are
	# excluded because a beast is not a hero applying an effect.
	#
	# IT PREFERS A BODY THAT DOES NOT ALREADY CARRY THE STATUS, because the
	# whole point is BREADTH: copying onto an enemy that already has it deepens
	# nothing and pays Trapper nothing. When every other enemy has it already it
	# falls back to any of them, so the card never silently does nothing.
	if not _downwind_spreading and not _carry_withheld and not target.is_hero \
			and src != null and src.is_hero and not src.is_companion \
			and BattleUnit.DEBUFF_IDS.has(id) and id != "broken":
		var dw_src: BattleUnit = null
		for dw_h in heroes:
			if not dw_h.dead and dw_h.has_status("downwind"):
				dw_src = dw_h
				break
		if dw_src != null:
			var dw_others: Array = enemies.filter(
				func(e): return _pickable(e) and e != target)
			var dw_fresh: Array = dw_others.filter(
				func(e): return not e.has_status(id))
			var dw_pool: Array = dw_fresh if not dw_fresh.is_empty() else dw_others
			if not dw_pool.is_empty():
				# BATCH FK — THE RUNE OF THE CARRION. The scent carries to EVERY
				# other body rather than to one, which turns the card from a
				# breadth-doubler into a breadth-multiplier.
				#
				# **IT SPREADS OVER `dw_others`, NOT `dw_pool`.** The pool is
				# already filtered to bodies that do NOT carry the status, which
				# is right when one is being chosen and wrong when all are: the
				# rune's sentence is "every other enemy", and a body that already
				# holds the affliction still wants the refreshed clock the card
				# would have given it. The unruned pick is untouched and still
				# prefers a clean body.
				#
				# **`_downwind_spreading` STILL GUARDS THE WHOLE LOOP**, so a
				# copy never re-enters and spreads again — the re-entrancy bound
				# is the card's and the rune inherits it rather than needing one
				# of its own.
				var dw_carrion: bool = dw_src.rune_carrion > 0
				var dw_targets: Array = dw_others if dw_carrion \
					else [dw_pool.pick_random()]
				# **BATCH HU §3 — DOWNWIND IS BOUNDED. TWO THINGS THE COPY USED TO CARRY AND
				# DOES NOT, BOTH IN THE PLAYER'S FAVOUR, WHICH IS WHY NEITHER WAS NOTICED.**
				#
				# **A — A COPIED FREEZE IS AN ORDINARY TIMED FREEZE, NEVER A HOLD.** A
				# Cryomancer's hold arrives here as a battle-long Frozen, and the copy took
				# that length to a second enemy: not in `_holds`, still on the timeline, no
				# limit, no charge, no release — and with the Carrion rune, on every other
				# enemy. It broke *he holds ONE enemy*. **Chosen over leaving Frozen alone**,
				# because the card promises every affliction an ally applies and refusing one
				# would be a hole in the card; a bounded freeze does not impersonate the
				# engine's hold, which stays Glacial Hold's alone (`_hold_freeze`).
				#
				# **B — THE COPY NEVER CARRIES THE BOSS OVERRIDE.** The original's last
				# argument is the one exception to *hard control lands on a boss only once it
				# is Broken*, and it belongs to the one card the rule sanctions — Pommel
				# Strike's Perfect, on ITS OWN target. A copy that forwarded it stunned an
				# unbroken boss with a stun that card never aimed. Every other caller already
				# lays a status without it, so the copy carrying it was the anomaly.
				#
				# **C (HV §2) — AND NOTHING THAT IS A CARD'S OWN BOOKKEEPING IS CARRIED AT ALL**: the
				# condition above reads `_carry_withheld`, held by Vendetta's lock, Snare Trap's
				# snare and Frostbind's binding as each is laid (see the flag). A copied Frostbind was a
				# chip with no partner; HV §2c put it to the designer, who ruled it refused, not routed
				# (HX §0) — built at KW.
				var dw_turns := ORDINARY_FREEZE_TURNS if id == "frozen" else turns
				# **BATCH HV §2 — A COPY TAKES THE ORIGINAL'S OWN ROUTE (ruled), as A took the hold's.**
				# A Ruin stack goes through `_gain_ruin`, the one door a stack is meant to arrive by: a
				# copy that lands a body on the threshold arms the detonation, and a Covenant of Ash
				# takes its share, as of any stack — the bare door skipped both, in the player's
				# disfavour. A poison takes the stamps `_apply_poison` puts on its own stack after it
				# lands (sticky, its full duration), so a copy of an uncleansable poison is not a
				# cleansable one. Every other affliction's route IS the status door.
				_downwind_spreading = true
				for dw_to in dw_targets:
					if id == "ruin":
						_gain_ruin(dw_to, 1)
					else:
						_apply_status(dw_to, id, dw_turns, power, tick, src)
					if id == "poison" and not _poison_route.is_empty():
						var dw_ps: Dictionary = dw_to.get_status("poison")
						if not dw_ps.is_empty():
							if bool(_poison_route.get("sticky", false)):
								dw_ps["sticky"] = true
							dw_ps["full"] = int(_poison_route.get("full", 0))
					_log("   → Downwind: %s carries from %s to %s%s%s" % [
						String(STATUS_INFO[id][0]) if STATUS_INFO.has(id) else id,
						target.unit_name, dw_to.unit_name,
						" — an ordinary freeze, never a hold" if id == "frozen" else "",
						" (Rune: the Carrion)" if dw_carrion else ""], "#70d878")
				_downwind_spreading = false
	# BATCH GO — FIELD KIT, BESIDE DOWNWIND AND ON ITS PREDICATE: a HERO laying an
	# affliction (Trapper's own vocabulary, `DEBUFF_IDS`) on an ENEMY, reached only
	# once the status has taken hold — every refusal above has already returned.
	# ABOVE the per-status branches for Creeping Death's reason: `chilled`, `burn`
	# and `poison` return early below. A mark is not an affliction and mends
	# nothing. The guard is a re-entry lock; the mend itself lays no status.
	if not _field_kit_mending and not target.is_hero and src != null \
			and src.is_hero and not src.is_companion and not src.dead \
			and src.has_engine("field_kit") \
			and BattleUnit.DEBUFF_IDS.has(id) and id != "broken":
		_field_kit_mending = true
		_field_kit_mend(src, id)
		_field_kit_mending = false
	# CREEPING DEATH sits HERE, above every per-status branch, because three of
	# those branches (chilled, burn, poison) return early and a hook below them
	# would silently miss the statuses a Cryomancer or a Pyromancer lands. It is
	# reached the moment a status genuinely takes hold — the boss-immunity and
	# Hallowed refusals above have already returned.
	_creeping_refresh(target, id)
	if id == "chilled":
		# Frigid Grip rides every stack: stamp the deeper slow on the victim.
		# ADDITIVE units — the counter is percentage POINTS, so the node's 10
		# and a rune's 3 each pay what they advertise, alone and stacked.
		target.frigid_bonus = 0.01 * _max_hero_rank("frigid_ranks", "rune_frigid_ranks")
		# Rime: the chill leaps to one other random enemy (never chains).
		if target.has_status("rime") and not _rime_echoing:
			var others := enemies.filter(func(e): return _pickable(e) and e != target)
			if not others.is_empty():
				var echo_t: BattleUnit = others.pick_random()
				_rime_echoing = true
				_log("   → Rime spreads the chill to %s" % echo_t.unit_name, "#7cc8f0")
				_apply_status(echo_t, "chilled", 3, 0, 0, src)
				_rime_echoing = false
		# Four stacks flash-freeze the victim — unless the ice already holds
		# them (a boss just keeps sitting on its stacks until Broken). What
		# the freeze BECOMES is _hold_freeze's decision, not this branch's.
		if target.status_stacks("chilled") >= BattleUnit.CHILLED_FREEZE_STACKS and not target.has_status("frozen"):
			_hold_freeze(target, src)
			return
		var pile := target.get_status("chilled")
		if int(pile.get("turns", 3)) < 0:
			_log("   → Chilled on %s (x%d — Glacial Hold: never thaws)" % [target.unit_name,
				target.status_stacks("chilled")], "#7cc8f0")
		else:
			_log("   → Chilled on %s (x%d, %d-turn clock reset)" % [target.unit_name,
				target.status_stacks("chilled"), int(pile.get("turns", 3))], "#7cc8f0")
		return
	if id == "burn":
		# Reapplication extends duration — log the running total.
		var bstat := target.get_status("burn")
		_log("   → Burn on %s (%s total)" % [target.unit_name,
			BattleUnit.turns_words(int(bstat.get("turns", turns)))], "#e08850")
		return
	if id == "poison":
		var pstat := target.get_status("poison")
		var stacks := int(pstat.get("stacks", 1))
		var per := int(pstat.get("tick", 0))
		if per <= 0:
			per = DOT_STATUSES["poison"]
		# A permanent poison has no turn count to print. Every other status has
		# said "battle" since long before this; the poison line said "-1 turns",
		# which only Epidemic could reach and Perfected Toxin now reaches often.
		var kp_p := target.laid_turns(eff_turns)
		var p_span := "battle-long" if kp_p < 0 else BattleUnit.turns_words(kp_p)
		_log("   → Poison on %s (x%d — %d nature dmg/turn, %s)" % [target.unit_name,
			stacks, per * stacks, p_span], "#8cc843")
		return
	# BATCH KP — the turns the door laid this body (its Fleeting cut, and what lengthened the figure above: a Sanctity's
	# turns or a permanence; Emberkeep's double is Burn's, whose line above reads the clock), never the figure asked
	var kp_laid := target.laid_turns(eff_turns)
	var span := "battle" if kp_laid < 0 else BattleUnit.turns_words(kp_laid)
	_log("   → %s on %s (%s)" % [info[0], target.unit_name, span], "#b0a8e0")


# ══ BATCH HS §2 / §5 — THE CONJUNCTION'S DOOR, AND THE LOG THAT IS ITS INSTRUMENT ══
#
# **THE LOG IS WHAT REPLACES THE SIM HERE (HS §5)**: the bot will not assemble a
# conjunction on purpose, so the designer reads one in play, and every event writes
# a line — it FORMS (below), it TICKS (`_dot_tick_rider`), a component is RE-APPLIED
# (`_log_reapplied_inside`), it ENDS (`BattleUnit._dissolve` for the clock or a
# consumer, `remove_status` / `purge_debuffs_taken` for a cleanse, `_die` for the
# body). **Every name comes off the data** — the composed status's `STATUS_INFO`
# row and each ingredient's own label — never a literal (HL §2's thirteen stale
# lines; HQ's `_crest_name_for` is the pattern).

# The status `id` has just taken hold on `target`, standing alone. If the table
# pairs it with a status standing alone on the same body, the two become one.
func _conjoin(target: BattleUnit, id: String, src: BattleUnit) -> void:
	if target == null or target.dead or not target.composition_of(id).is_empty():
		return
	for comp_id in CONJUNCTIONS:
		var pair: Array = CONJUNCTIONS[comp_id]
		if not pair.has(id):
			continue
		var partner := String(pair[1]) if String(pair[0]) == id else String(pair[0])
		var partner_alone := false
		for s in target.statuses:
			if String(s.id) == partner:
				partner_alone = true
		if not partner_alone:
			continue
		var cinfo: Array = STATUS_INFO[comp_id]
		var made: Dictionary = target.compose(comp_id, String(pair[0]), String(pair[1]),
			cinfo[0], cinfo[1], cinfo[2], _conjunction_rider(comp_id))
		if made.is_empty():
			continue
		made["src_name"] = src.unit_name if src != null else ""
		var arrived: Dictionary = target.get_status(id)
		var met: Dictionary = target.get_status(partner)
		var a_name := String(arrived.get("label", id))
		var m_name := String(met.get("label", partner))
		if _readout != null:
			_readout.conj_formed(target, made, String(cinfo[0]), a_name, m_name,
				src.unit_name if src != null else "")
		var clock := BattleUnit.composition_turns(made)
		var a_t := int(arrived.get("turns", 0))
		var m_t := int(met.get("turns", 0))
		var from := ""
		if a_t < 0 and m_t < 0:
			from = "both permanent"
		elif a_t < 0:
			from = "the %s's — the %s does not wear off" % [m_name, a_name]
		elif m_t < 0:
			from = "the %s's — the %s does not wear off" % [a_name, m_name]
		elif a_t == m_t:
			from = "each ran %d" % a_t
		else:
			from = "the %s's, the shorter" % (a_name if a_t < m_t else m_name)
		var who := ("%s's " % src.unit_name) if src != null else ""
		var span := "battle-long" if clock < 0 else "%d turn%s" % [clock, "" if clock == 1 else "s"]
		target.float_text(String(cinfo[0]).to_upper(), cinfo[2])
		# HT §1.6 — ON SCREEN A TIER IS A DEGREE (`BattleUnit.tier_ordinal`); the code's
		# word is unmoved.
		_log("   → %s forms on %s: %s%s lands on its %s — %s degree, %s (%s)" % [
			String(cinfo[0]), target.unit_name, who, a_name,
			m_name, BattleUnit.tier_ordinal(BattleUnit.tier_of(made)), span, from], "#d090e0")
		var said := _conj_form_rider(target, comp_id, src)
		if said != "":
			made["rider"] = said
			target._refresh_chips()
		return


# The line a composition's chip carries for what it adds beyond its ingredients,
# built from the constant at render time (CL §1: a figure is computed, never
# authored). Empty for a composition that adds nothing of its own.
func _conjunction_rider(comp_id: String) -> String:
	# BATCH LV — Pitchfire's: its Burn is not resisted (`TICK_UNRESISTED`).
	if TICK_UNRESISTED.has(comp_id):
		return "Its Burn ignores this body's fire\nresistance; a body weak to fire still\ntakes its extra."
	# BATCH KZ — Reckoning's: the Ruin it primes as it forms (`FORM_PRIMES`).
	if FORM_PRIMES.has(comp_id):
		return "Forming, it primes its Ruin: the Old\nGods' blast goes off as this body's\nturn begins."
	# BATCH KU — Seize's: the Stun it lays as it forms (`FORM_LAYS`; every row lays one).
	if FORM_LAYS.has(comp_id):
		return "Forming, it costs its body the next\nturn (a boss only once Broken)."
	# BATCH KY — Foxglove's: the stack its Poison gains on its maker's turn (`TICK_GROW`).
	if int(TICK_GROW.get(comp_id, 0)) > 0:
		return "Adds a stack to its Poison at the start\nof each turn of the hero who made it, or\nof this body's, if no such hero stands."
	# BATCH KX — Marrowfire's: the Sunder it deepens on its maker's turn (`TICK_DEEPEN`).
	if int(TICK_DEEPEN.get(comp_id, 0)) > 0:
		return "Deepens the Sunder a step at the start\nof each turn of the hero who made it, or\nof this body's, if no such hero stands."
	var bd: int = int(TICK_BREAK.get(comp_id, 0))
	if bd <= 0:
		return ""
	return "Deals %d Break damage at the start of\neach turn of the hero who made it, or\nof this body's, if no such hero stands." % bd


# BATCH KU — WHAT A COMPOSITION LAYS ON ITS BODY AS IT FORMS (`FORM_LAYS`): Seize's lost turn, a
# Stun through the status door, so a boss that is not Broken resists it THERE (CR §1's one check,
# logged as every refusal is) and Ironclad refuses it. Its source is the body whose write completed the
# composition (a hero's; an enemy's, for a Seize formed on a hero; or none), as the composition's
# `src_name` is; laid by a hero it is that hero's landing: Downwind carries it as it carries every Stun a
# hero lands (HU §3b; the blocks' reader's H2 at KU), each by a pick of its own, and every hook the door
# fires for a hero's Stun fires for it. Returns the composition's own line for THIS body — what the Stun
# did as it formed — which the caller puts on the chip, so a body that lost no turn is not promised one
# then (the line is written as it forms: a Stun a cleanse lifts later leaves it standing).
func _conj_form_rider(target: BattleUnit, comp_id: String, src: BattleUnit) -> String:
	# BATCH KX — A COMPANION's MARROWFIRE NEVER DEEPENS (the blocks' reader's M4): its Sunder deepens on the turn of the hero who
	# made it, or on its body's own pass when no such hero stands, and a companion has no pass of its own — its statuses count
	# down with its master's turn (`_player_turn`) — so where no standing hero made it, its Sunder never deepens.
	# The chip says so as it forms, and the log; one a standing hero made deepens on that hero's turn like any other.
	if TICK_DEEPEN.has(comp_id) and target.is_companion and not target.dead \
			and _conj_maker(target.composition_of("burn")) == null:
		_log("   → %s's %s: a companion takes no turn of its own, so its Sunder never deepens" % [target.unit_name,
			String(STATUS_INFO[comp_id][0])], "#d090e0")
		return "A companion takes no turn of its own,\nso its Sunder never deepens."
	# BATCH KZ — a Reckoning primes its Ruin as it forms (`FORM_PRIMES`, `_conj_form_prime`).
	if FORM_PRIMES.has(comp_id):
		return _conj_form_prime(target, comp_id)
	var lays: Array = FORM_LAYS.get(comp_id, [])
	if lays.is_empty() or target.dead:
		return ""
	var cname := String(STATUS_INFO[comp_id][0])
	# A COMPANION TAKES NO TURN, SO NONE IS LOST (the fresh reader's M9 at KU; KS's `_entombs` is the precedent): a beast
	# acts with its master and never reaches the turn loop's stunned branch, so no Stun is laid and the chip says so.
	if target.is_companion:
		_log("   → %s's %s: a companion takes no turn of its own, so none is lost" % [target.unit_name, cname], "#d090e0")
		if _readout != null:
			_readout.conj_form_laid(target, comp_id, "none")
		return "As it formed, it took no turn: a\ncompanion takes none of its own."
	var sid := String(lays[0])
	var had := target.has_status(sid)
	_apply_status(target, sid, int(lays[1]), 0, 0, src)
	var sname := String(STATUS_INFO[sid][0])
	var outcome := ""
	var line := ""
	if had:
		outcome = "already"
		line = "As it formed, its body was %s\nalready: no second turn is lost." % sname
		_log("   → %s's %s: it was already %s, so no second turn is lost" % [target.unit_name,
			cname, sname], "#d090e0")
	elif target.has_status(sid):
		outcome = "lost"
		line = "As it formed, it Stunned its body: a\nturn lost to the Stun."
		_log("   → %s's %s: %s loses its next turn" % [target.unit_name, cname,
			target.unit_name], "#d090e0")
	elif target.is_boss and not target.broken:
		outcome = "resisted"
		line = "As it formed, the boss resisted its\nStun: a boss loses no turn until Broken."
	elif target.has_status("ironclad"):
		outcome = "refused"
		line = "As it formed, Ironclad refused its\nStun: no turn is lost."
	else:
		outcome = "refused"
		line = "As it formed, its Stun was refused:\nno turn is lost."
	if _readout != null:
		_readout.conj_form_laid(target, comp_id, outcome)
	return line


# BATCH KZ — RECKONING's OWN HALF AS IT FORMS (`FORM_PRIMES`; the designer's *The bill comes due*): its Ruin is primed, whatever
# its count, by the primer's one writer (`_prime_ruin`, `_gain_ruin`'s own lines), so the blast goes off as its body's turn
# begins and the stacks stay. Its outcomes are said on the chip and in the log as it forms, and booked (`conj_form_primed`): a
# body primed already takes no second primer (one blast, not two); where no Occultist stands nothing is primed (a primer with
# nobody to answer it fizzles at `_detonate_ruin`, so laying one would promise a blast that never comes); otherwise primed
# (`refused` is a guard: no door refuses the primer today — it is no affliction, and no boss rule or ward reads it). The
# primer carries no source, as `_gain_ruin` lays it: it is the Old Gods' notice, no hero's landing (IL §1 keeps it apart from
# Sanctity's term); Downwind's carry reads `DEBUFF_IDS` only, and the primer is not there, so it is never carried. A Ruin stands only on an enemy (`_gain_ruin` refuses a hero), so
# a Reckoning forms on no hero and no companion.
func _conj_form_prime(target: BattleUnit, comp_id: String) -> String:
	if target.dead:
		return ""
	var cname := String(STATUS_INFO[comp_id][0])
	var outcome := ""
	var line := ""
	if target.has_status("ruin_primed"):
		outcome = "already"
		line = "As it formed, its Ruin was primed\nalready: one blast, not two."
		_log("   → %s's %s: its Ruin was primed already — one blast, not two" % [target.unit_name, cname], "#d090e0")
	elif _living_occultist() == null:
		outcome = "none"
		line = "As it formed, no Occultist stood to\nanswer it: its Ruin was not primed."
		_log("   → %s's %s: no Occultist stands to answer it, so its Ruin is not primed" % [target.unit_name, cname],
			"#d090e0")
	else:
		_prime_ruin(target, target.status_stacks("ruin"))
		if target.has_status("ruin_primed"):
			outcome = "primed"
			line = "As it formed, it primed its Ruin: the\nblast comes as this body's turn begins."
			_log("   → %s's %s: its Ruin is primed — the blast comes as its turn begins, and the stacks stay" % [
				target.unit_name, cname], "#d090e0")
		else:
			outcome = "refused"
			line = "As it formed, its Ruin's primer was\nrefused: no blast comes."
			_log("   → %s's %s: its Ruin's primer was refused — no blast comes" % [target.unit_name, cname], "#d090e0")
	if _readout != null:
		_readout.conj_form_primed(target, comp_id, outcome)
	return line


# JZ §1 — the Break line's tail on its maker's turn: whose turn paid it.
func _maker_tag(maker: BattleUnit) -> String:
	return "" if maker == null else " (on %s's turn)" % maker.unit_name


# HS §2g, AS BUILT: a component re-applied inside a composition runs ITS OWN rule
# on its own entry — Burn's turns ADD, Chilled adds a stack and RESETS its clock —
# and the composition's clock follows as the shorter of the two. Read before and
# after, so the line says exactly what the second cast did.
func _log_reapplied_inside(target: BattleUnit, id: String, comp: Dictionary,
		before: Dictionary, src: BattleUnit) -> void:
	var part: Dictionary = target.get_status(id)
	if part.is_empty() or comp.is_empty():
		return
	var after_t := int(part.get("turns", 0))
	var after_s := int(part.get("stacks", 1))
	var clock_after := BattleUnit.composition_turns(comp)
	var what := ""
	var bt := int(before.get("turns", 0))
	if int(before.get("stacks", 1)) != after_s:
		what = "x%d → x%d, its clock %s" % [int(before.get("stacks", 1)), after_s,
			"reset to %d" % after_t if after_t >= 0 else "permanent"]
	elif after_t != bt:
		what = "its turns %d → %d" % [bt, after_t] if after_t >= 0 and bt >= 0 \
			else "permanent"
	else:
		what = "nothing moved"
	var c_before := int(before.get("clock", 0))
	var clock_txt := "%s %s" % [String(comp.label),
		"battle-long" if clock_after < 0 else "%d turn%s" % [clock_after, "" if clock_after == 1 else "s"]]
	if c_before != clock_after:
		clock_txt += " (was %s)" % ("battle-long" if c_before < 0 else str(c_before))
	_log("   → %s%s re-applied inside %s's %s: its own rule — %s; %s" % [
		("%s's " % src.unit_name) if src != null else "", String(part.label),
		target.unit_name, String(comp.label), what, clock_txt], "#d090e0")


# BATCH JZ §1 — WHO MADE A COMPOSITION: the hero whose write completed it, as `_conjoin` stamped
# its `src_name`, resolved against the party (a companion's to its hunter, `_layer_credit_name`);
# null when nobody standing made it — an enemy, no source at all (a bargain's, Chain Ignition's),
# or a hero who has fallen. Null sends its tick back to the bearer's own pass.
func _conj_maker(comp: Dictionary) -> BattleUnit:
	var who := _layer_credit_name(String(comp.get("src_name", "")))
	var h: BattleUnit = _hero_named(who) if who != "" else null
	return h if h != null and not h.dead else null


# BATCH JZ §1 — A RUPTURE TICKS ON THE TURN OF THE HERO WHO MADE IT (and since KX a Marrowfire deepens there,
# `TICK_DEEPEN`, and since KY a Foxglove's Poison grows there, `TICK_GROW`) (JY's ruling 2, accepted at JZ,
# the designer's): at the start of his turn, beside Burning Ground (the caster's-turn precedent),
# every composition he made pays its own half — on a HELD body too, which is the ruling's point.
# It deals nothing itself: `_dot_tick_rider` stays the one Break dealer.
func _conj_maker_tick(u: BattleUnit) -> void:
	if u.dead or not u.is_hero or u.is_companion:
		return
	for body in enemies.duplicate() + _hero_side():
		if body.dead:
			continue
		var comp: Dictionary = body.composition_of("burn")
		# BATCH KY — AND A FOXGLOVE's POISON GROWS THERE (`TICK_GROW`): its composition holds a Poison and no Burn, so it is
		# found by its own ingredient in this same walk — a body wearing a Rupture and a Foxglove he made pays both.
		var vcomp: Dictionary = body.composition_of("poison")
		if not vcomp.is_empty() and TICK_GROW.has(String(vcomp.id)) and _conj_maker(vcomp) == u:
			_dot_tick_rider(body, u, "poison")
		if comp.is_empty() or not (TICK_BREAK.has(String(comp.id)) or TICK_DEEPEN.has(String(comp.id))):
			continue
		if _conj_maker(comp) == u:
			_dot_tick_rider(body, u)


# HS §3 — A COMPOSITION'S OWN HALF (since KX a Marrowfire's deepening too, above the Break's returns, so a Broken body
# deepens; since KY a Foxglove's stack, its composition found by its Poison, `key`): Break damage, through `take_hit`'s Break
# block like
# Decay's (every Break-taken term applies), skipped while the body is Broken as Decay's
# is. Since JZ §1 it is dealt on its maker's turn (`maker`, named in the line), and on
# the bearer's own pass, after the Burn's tick, only when no standing hero made it.
func _dot_tick_rider(u: BattleUnit, maker: BattleUnit = null, key := "burn") -> void:
	var comp: Dictionary = u.composition_of(key)
	if comp.is_empty() or u.dead:
		return
	# BATCH KY — FOXGLOVE's OWN HALF: THE POISON INSIDE IT GAINS A STACK (the designer's *Venom builds*), on the same two
	# timings — its composition found by its Poison (`key`). `TICK_GROW`'s stacks, each what an application adds, the timer
	# standing as it was (`BattleUnit.poison_grow`, Cocktail's stacks the precedent). It is no landing — no door, no snapshot:
	# the new stack ticks at the Poison's standing tick. It deals nothing itself, so a boss and a Broken body gain one too.
	# Its float is steady (no draw), so a stack moves no dice.
	if TICK_GROW.has(String(comp.id)):
		var grow: int = int(TICK_GROW[String(comp.id)])
		if not u.has_status("poison"):
			return
		var was := maxi(u.status_stacks("poison"), 1)
		var now := u.poison_grow(grow)
		var pt := int(u.get_status("poison").get("turns", 0))
		# A Perfected Toxin Poison wears its own writer's words, after a stack as after Creeping Death's: `poison_grow`
		# moved its count only.
		if bool(u.get_status("poison").get("sticky", false)):
			_perfected_chip(u, u.get_status("poison"))
		if _readout != null:
			_readout.conj_grew(u, String(comp.id), now, grow)
		u.float_text("Poison x%d" % now, STATUS_INFO[String(comp.id)][2], false, true)
		_log("   → %s's %s — the Poison gains a stack: x%d → x%d, %s%s" % [u.unit_name, String(comp.label),
			was, now, "battle-long" if pt < 0 else "%s left" % BattleUnit.turns_words(pt), _maker_tag(maker)], "#d090e0")
		return
	# BATCH KX — MARROWFIRE's OWN HALF: THE SUNDER INSIDE IT DEEPENS (the designer's *Fire eats armor*), on the same two
	# timings, BEFORE the Break's returns — a Broken body deepens too: a Sunder is not hard control, and a boss and an
	# Ironclad body deepen like any other. `TICK_DEEPEN`'s steps of Sunder's own figure, through `update_status`, as Rending
	# Blows deepens one, so the armor line and the chip read the depth where the Sunder stands inside the composition; to
	# the floor (`sunder_floor_depth`), where the log says so and nothing deepens — a deeper Sunder is never made shallower.
	if TICK_DEEPEN.has(String(comp.id)):
		var steps: int = int(TICK_DEEPEN[String(comp.id)])
		if not u.has_status("sunder"):
			return
		var depth := u.sunder_depth()
		var floor_d := BattleUnit.sunder_floor_depth()
		if depth >= floor_d:
			if _readout != null:
				_readout.conj_deepened(u, String(comp.id), depth, false)
			_log("   → %s's %s burns — the Sunder: %d deep, no armor left to take%s" % [u.unit_name,
				String(comp.label), depth, _maker_tag(maker)], "#d090e0")
			return
		var to := mini(depth + steps, floor_d)
		var pct := mini(int(round(BattleUnit.SUNDER_STEP * 100.0)) * to, 100)
		u.update_status("sunder", "D%d" % to, "-%d%% armor (Sundered %d deep)." % [pct, to], to)
		if _readout != null:
			_readout.conj_deepened(u, String(comp.id), to, true)
		u.float_text("-%d%% armor" % pct, STATUS_INFO[String(comp.id)][2])
		_log("   → %s's %s burns — the Sunder deepens to %d (%d%% of its armor gone)%s" % [u.unit_name,
			String(comp.label), to, pct, _maker_tag(maker)], "#d090e0")
		return
	var bd: int = int(TICK_BREAK.get(String(comp.id), 0))
	if bd <= 0:
		return
	# A Broken body takes no Break (Decay's shape), and the log says so rather than
	# leaving the tick's second half to read as missing (HS §5).
	if u.broken:
		if _readout != null:
			_readout.conj_tick(u, String(comp.id), 0, false)
		_log("   → %s's %s ticks — the Break: none, while %s is Broken%s" % [u.unit_name,
			String(comp.label), u.unit_name, _maker_tag(maker)], "#d090e0")
		return
	var rp_result: Dictionary = u.take_hit(0, bd)
	if _readout != null:
		_readout.conj_tick(u, String(comp.id), int(rp_result.get("bd", 0)), bool(rp_result.broke))
	_stat_bd(String(comp.get("src_name", "")), bd)
	u.float_text("+%d BD" % rp_result.get("bd", 0), STATUS_INFO[String(comp.id)][2])
	_log("   → %s's %s ticks — the Break: +%d Break damage%s" % [u.unit_name,
		String(comp.label), int(rp_result.get("bd", 0)), _maker_tag(maker)], "#d090e0")
	if rp_result.broke:
		_sfx("break", -4.0)
		_message("%s BREAKS!" % u.unit_name)
		_log("!! %s BREAKS (%s)" % [u.unit_name, String(comp.label)], "#c070e0")


# CREEPING DEATH, RE-SPECCED (Batch BA §2): laying ANY status on an enemy that
# is already Poisoned opens the wound again — the Poison goes back to the full
# duration it was applied with. He keeps the wound open; nothing crawls
# anywhere, which is what keeps it out of the reserved contagion space.
#
# IT HAS TWO CLAUSES SINCE BATCH BB §2, AND THE SPLIT IS WHAT KEEPS IT ALIVE.
# Perfected Toxin makes his poison PERMANENT, and a poison with no clock has no
# duration to refresh — so Venom row 5 plus the Venom capstone owned a node that
# could never fire. YOU CANNOT EXTEND FOREVER, SO YOU DEEPEN INSTEAD: on a
# permanent poison the node ADDS A STACK; on a clocked one it refreshes, exactly
# as BA wrote it. Both halves read the same `full` stamp `_apply_poison` leaves
# rather than a constant of their own, so a Slow Acting poison refreshes to its
# DOUBLED span and the capstone's `full` of -1 routes to the other clause.
#
# THE GOVERNOR IS ON THE STACK CLAUSE ALONE, AND ONLY IT NEEDS ONE. The node
# fires on applying ANY status to a poisoned enemy, and since BA a single
# Distillate cast lands poison, Exposed and Slowed together — refreshing three
# times is refreshing once, so the original never had to care, but ADDING THREE
# STACKS IS NOT ADDING ONE. The stack half is limited to once per enemy per
# turn; the refresh half is deliberately left firing freely, because each half
# is bounded by what it does.
#
# It lives on the status-application path deliberately: the death path books
# nothing for it any more.
func _creeping_refresh(target: BattleUnit, applied_id: String) -> void:
	if target == null or target.dead or target.is_hero or applied_id == "poison":
		return
	if not target.has_status("poison"):
		return
	if _living_hero_with("creeping_death") == null:
		return
	var cp: Dictionary = target.get_status("poison")
	var full := int(cp.get("full", 0))
	if full < 0:
		# THE STACK CLAUSE — permanent poison, once per enemy per turn. The
		# marker rides the STATUS rather than a dict beside it, so it dies with
		# the poison it governs and no bookkeeping can outlive its subject.
		if int(cp.get("creep_turn", -1)) == _turns_taken:
			return
		cp["creep_turn"] = _turns_taken
		var stacks: int = maxi(int(cp.get("stacks", 1)), 1) + 1
		cp["stacks"] = stacks
		_perfected_chip(target, cp)
		target.float_text("Poison x%d" % stacks, STATUS_INFO["poison"][2])
		_log("   → Creeping Death: the venom in %s bites deeper (x%d)" % [
			target.unit_name, stacks], "#70d878")
		return
	# THE REFRESH CLAUSE — a poison with a clock, ungoverned.
	if full == 0:
		return
	cp["turns"] = full
	_log("   → Creeping Death: the wound on %s is opened again (%d turns)" % [
		target.unit_name, full], "#70d878")


func _apply_elem_weak(target: BattleUnit, pct: int, turns: int,
		src: BattleUnit) -> void:
	if target == null or target.dead:
		return
	var had: int = target.status_power("elem_weak")
	_apply_status(target, "elem_weak", turns, pct, 0, src)
	if pct >= had:
		# The chip carries the number that stands.
		target.update_status("elem_weak", "-%d%%" % pct,
			"Elemental Weakness: all non-physical\nresistances reduced by %d%%." % pct,
			pct)
	_note_debuff_applied(src, "elem_weak")


func _dot_tick(id: String, applier: BattleUnit) -> int:
	if applier == null or not DOT_STATUSES.has(id):
		return 0
	var pct: int = DOT_STATUSES[id]
	if id == "burn":
		pct += applier.accelerant_ranks + applier.rune_accelerant_ranks
	return maxi(int(round(pct * 0.01 * applier.attack)), 1)


func _mana_regen(u: BattleUnit) -> int:
	var regen := 12 + u.mana_regen_bonus
	if u.has_status("mana_well"):
		regen *= MANA_WELL_REGEN_MULT
	return regen


# BATCH BQ — TAKE `turns` OFF THIS UNIT'S COOLDOWNS. Returns how many actually
# moved, and `skip` names one ability that is exempt.
#
# THIS IS AN EXTRACTION, NOT A NEW HOOK, and §3 asked for exactly that ("the
# cooldown-reduction hook already exists — reuse it"). What existed was FOUR
# hand-written copies of the same six lines — Follow-Through, Practised Hands,
# Frostbound Hours and Crusade — and this project keeps re-learning
# what that costs (Batch BP's Eye of the Storm: a number written three times,
# and the wrong copy silently won). All four call this now and BEHAVE
# IDENTICALLY: cutting an entry already at zero was always a no-op, so folding
# the `> 0` guard in changes nothing any of them did.
func _tick_cooldowns(u: BattleUnit, turns: int, skip := "") -> int:
	var moved := 0
	for cd_name in u.cooldowns.keys():
		if skip != "" and String(cd_name) == skip:
			continue
		if int(u.cooldowns[cd_name]) > 0:
			u.cooldowns[cd_name] = maxi(int(u.cooldowns[cd_name]) - turns, 0)
			moved += 1
	return moved


# FIELD KIT — the most wounded hero (the lowest share of health, `_lowest_hp`)
# heals `FIELD_KIT_HEAL_PCT` of HIS OWN maximum and sheds one harmful effect.
# **HERO, NOT ALLY, AND BY CHOICE** — the designer's word; a companion could take
# both halves.
func _field_kit_mend(hunter: BattleUnit, applied_id: String) -> void:
	var pool := heroes.filter(func(h): return not h.dead and not h.is_companion)
	if pool.is_empty():
		return
	var pick: BattleUnit = _lowest_hp(pool)
	var fk_amt := maxi(int(round(pick.max_hp * 0.01 * Classes.FIELD_KIT_HEAL_PCT)), 1)
	var fk_got: int = pick.heal_amount(fk_amt, pick != hunter)
	if fk_got > 0:
		_stat_heal(hunter, fk_got, pick)
		pick.float_text("+%d" % fk_got, Color(0.55, 0.9, 0.5))
	var fk_shed := pick.dispel_one_debuff()
	_log("   → Rune of the Medic (core): %s lays %s — %s mends %d%s" % [
		hunter.unit_name,
		String(STATUS_INFO[applied_id][0]) if STATUS_INFO.has(applied_id) else applied_id,
		pick.unit_name, fk_amt,
		(" and sheds %s" % fk_shed) if fk_shed != "" else ""], "#88d070")
	pick.refresh_bars()


# BATCH BS §2 — OVERBURN'S THIRD CLAUSE IS DELETED, NOT ZEROED, AND SO ARE THE
# THREE FUNCTIONS THAT SERVED IT: `_overburn_drain`, `_overburn_tick` and
# `_overburn_capped`. There is no constant left for a later batch to flip.
#
# WHAT WAS DELETED: 1 Mana per remaining Burn turn on the enemy team, billed at
# the start of each of his turns, uncapped.
#
# WHY, AND THIS IS THE FINDING RATHER THAN THE CHANGE: seven of the eight
# INFERNO nodes existed to mitigate that one term — Fire Walker reduced it,
# Invigorating Ashes offset it, Immolate doubled it, Kiln-Forged floored it,
# Ash Lung paid him for outrunning it, Cauterise billed it to health and Forge
# Body threw the paid bill at an enemy. A lane whose every node acts on one
# term is one node with eight prices (BC diagnosed the shape, BH proved it),
# and it is worse when the term is a punishment: the lane was not a build, it
# was a payment plan. §3 re-authored the whole column around a new thesis.
#
# THE SPINE SURVIVES THE REMOVAL AND THAT MUST NOT BE FORGOTTEN: his damage is
# still DEFERRED. Burn ticks are small, Detonation pays 250% of the bank, and
# turns spent lighting are turns not killing — the commitment is that he is
# weak until he cashes in. That was always the interesting half; the drain was
# a punishment bolted onto it.
#
# THE 6% GLOBAL BURN TICK CONSTANT IS STILL NOT TOUCHED, for AR's reason: it is
# shared with enemies, runes and every other burn source in the game.


# OVERBURN, CLAUSE 2 — the refund, and THE ONE PLACE IT IS PAID. It is a
# property of the PASSIVE, not of any ability, so Detonation, Wildfire,
# Cataclysm and anything the tree adds later inherit it from this single
# implementation. Crucible doubles the rate.
# **BATCH FK — TWO RUNES LAND INSIDE THIS FUNCTION AND NEITHER ADDS A CALL
# SITE.** That is the point of the passive owning the refund: this is the ONE
# door every Burn consumer already shares, so a rune that wants to fire "when a
# stack is consumed" fires for all six of them by being written here — and
# `test_batch_ar`'s pinned call-site count does not move.
#
# **THE EMBER LEAP IS ABOVE THE `back <= 0` RETURN AND THAT IS LOAD-BEARING.**
# A Pyromancer at full Mana refunds nothing and returns early; a jump written
# below that line would silently stop firing exactly when he is playing well,
# which is the failure mode that reads as the rune working.
func _overburn_refund(u: BattleUnit, turns_consumed: int) -> void:
	if u == null or not u.has_engine("overburn") or turns_consumed <= 0:
		return
	# BATCH FK — THE RUNE OF THE EMBER LEAP. The consumed fire does not go out:
	# it lands on the SHALLOWEST burning body at half the turns, which is the
	# clause pointed the opposite way to Firedraw's consolidation — this one
	# spreads the field wide where the draw pulls it deep, and the two are
	# deliberately opposed rather than stacked. An enemy carrying no Burn at all
	# is preferred over a burning one for the same reason Downwind prefers a
	# clean body: the point is BREADTH, and OVERBURN counts turns standing on the
	# whole team.
	if u.rune_ember_leap > 0:
		var el_half: int = turns_consumed / 2
		if el_half > 0:
			var el_pool: Array = enemies.filter(func(e): return _pickable(e))
			var el_to: BattleUnit = null
			for el_e in el_pool:
				var el_have: int = maxi(int(el_e.get_status("burn").get("turns", 0)), 0)
				if el_to == null \
						or el_have < maxi(int(el_to.get_status("burn").get("turns", 0)), 0):
					el_to = el_e
			if el_to != null:
				_apply_status(el_to, "burn", el_half, 0, _dot_tick("burn", u), u)
				_log("   → Rune: the Ember Leap — %s of the consumed fire jumps to %s" % [
					_laid_words(el_to, el_half), el_to.unit_name], "#e08850")
	var rate := 2 if u.crucible > 0 else 1
	# BATCH FK — THE RUNE OF THE PYRE DEBT doubles the refund and bills him a
	# tenth of it back as fire. It is MULTIPLICATIVE with Crucible rather than
	# additive, deliberately: Crucible is "the refund rate doubles" and so is
	# this, and two doublings of one rate compose. The recoil is priced off the
	# refund actually PAID (below the `mini` against his missing Mana), so a
	# Pyromancer at a full bar pays no debt for a refund he never received.
	if u.rune_pyre_debt > 0:
		rate *= 2
	var back: int = mini(turns_consumed * rate, u.max_resource - u.resource)
	if back <= 0:
		return
	u.resource += back
	u.refresh_bars()
	u.float_text("+%d Mana" % back, Color(0.5, 0.7, 1.0))
	_log("   → Overburn: %d turn%s of Burn consumed refunds %d Mana%s" % [
		turns_consumed, "" if turns_consumed == 1 else "s", back,
		" (Rune: the Pyre Debt doubles it)" if u.rune_pyre_debt > 0 else ""], "#70a0e0")
	if u.rune_pyre_debt > 0:
		var pd_burn: int = maxi(int(round(back * 0.01 * u.rune_pyre_debt)), 1)
		u.take_tick_damage(pd_burn, "PYRE DEBT", Color(1.0, 0.45, 0.2))
		_log("   → Rune: the Pyre Debt — the fire he took back burns him for %d" % \
			pd_burn, "#e05050")


# Loyalty: each beast's devotion to the Beastmaster (per beast, NO MAXIMUM).
# +1 every hunter turn that begins with it active and on every summon/
# swap-in (Unbroken Watch adds more on no-damage turns; One Soul and Lone
# Bond double all gains); +5% strike damage per stack (Wild Communion
# deepens it) plus a beast-specific gift, and the Pack Bond boon climbs
# continuously with it. A beast's death breaks its meter (Steadfast Bond
# keeps a share).
func _gain_loyalty(hunter: BattleUnit, kind: String, amount := 1) -> void:
	if hunter == null or hunter.dead or not hunter.has_engine("pack") or kind == "":
		return
	if hunter.one_soul > 0:
		amount *= 2
	# Lone Bond: one beast, and it grows twice as fast for the rest of it.
	if hunter.lone_bond > 0:
		amount *= 2
	var before: int = hunter.loyalty.get(kind, 0)
	var cap := _loyalty_cap(hunter)
	var now := before + amount
	if cap != LOYALTY_UNCAPPED:
		now = mini(now, cap)
	hunter.loyalty[kind] = now
	if now == before:
		return
	var comp: BattleUnit = null
	for gl_b in _beasts(hunter):
		if gl_b.companion_kind == kind:
			comp = gl_b
	if comp != null:
		# Ursus grows with devotion: +3% of base max health per stack.
		if kind == "ursus":
			var hp_step: int = int(round(COMPANION_STATS["ursus"][0] * 0.03)) \
				* (now - before)
			comp.max_hp += hp_step
			comp.hp += hp_step
		comp.float_text("+%d Loyalty" % (now - before), Color(0.95, 0.75, 0.30))
		_stamp_loyalty_chip(hunter, comp)
		comp.refresh_bars()
	# BATCH AY §0's FIRST NEW NUMBER: how deep the bond actually gets now that
	# it has no ceiling. Banked at the gain site rather than at battle end,
	# because Primal Surge and a beast's death both wipe the meter.
	if now > int(sim_stats.get("loyalty_deepest", 0)):
		sim_stats["loyalty_deepest"] = now


# RUNAWAY RESONANCE (Batch AT), CLAUSE 1: NO CEILING, and nothing removes it.
# It builds 1 per damaging cast and 2 on a crit, it persists to the end of the
# battle, and `second_max` is a sentinel 99 nothing is meant to reach.
#
# DELETED WITH THEIR PREMISE, not left unreachable: UNLIMITED POWER (overflow AT
# a cap) and BACKLASH WARD (+15 Mana on every gain at the cap). Both existed
# only to answer "what happens when the ramp runs out of room", and the answer
# now is that it never does. The one thing that still takes stacks away is an
# EARNED Stabilize — a deliberate exception a player buys out of the spec pool.
func _gain_resonance(caster: BattleUnit, stacks: int) -> void:
	if caster.second_resource_name != "Resonance":
		return
	# BATCH CB — THRESHOLD'S LOCKOUT, AND THIS IS WHY IT IS ONE LINE. Every
	# source of Resonance in the game comes through this function, so refusing
	# here refuses ALL of them without naming any: the passive's own +1 a
	# damaging cast, Kindled Mind, Inner Arcane, Cascade, Critical Mass,
	# Backlash, On the Edge, Entropy's toll and Singularity's crit and kill
	# builds alike. A list of sources at the card would go stale the first time
	# a node was added, and it would go stale SILENTLY.
	#
	# IT SITS ABOVE HARMONIC CONVERGENCE ON PURPOSE: the convergence multiplies
	# what is being gained, and multiplying a refused gain is still a refused
	# gain — but reading the meter to compute it while the card says he cannot
	# gain would be the kind of half-applied rule that reads as working.
	#
	# THRESHOLD ITSELF DOES NOT COME THROUGH HERE. It SETS the meter, which can
	# move it DOWN, and this door only ever adds — see the `threshold` case in
	# `_resolve_special`.
	if caster.has_status("threshold_lock"):
		return
	# BATCH BM §2 — HARMONIC CONVERGENCE (Arcanist, Resonance row 8): THE
	# BUILD RATE READS THE BUILD. AT §3 measured that build rate beats
	# per-stack value QUADRATICALLY on a triangular curve, so this is the
	# most dangerous shape in the batch and §7 names it as the lane to run
	# BH's leave-one-out grid on. It is authored at +1 per N HELD stacks
	# rather than as a multiplier for exactly that reason.
	if caster.convergence > 0 and stacks > 0:
		stacks += int(caster.second_resource / caster.convergence)
	var before := caster.second_resource
	caster.second_resource = mini(caster.second_resource + stacks, caster.second_max)
	var gained := caster.second_resource - before
	if gained > 0:
		caster.float_text("+%d Resonance" % gained, Color(0.8, 0.5, 1.0))
		# Mana Attunement — NO NODE AND NO RUNE writes this (Batch AT): Siphon
		# took its lane slot. Kept, gated and reported rather than deleted, the
		# AR vault pattern, so a later batch can re-node or remove it on purpose.
		if caster.mana_attune_ranks > 0:
			var att_mana := int(round(caster.max_resource * 0.02
				* caster.mana_attune_ranks * gained))
			if att_mana > 0:
				caster.resource = mini(caster.resource + att_mana, caster.max_resource)
				caster.float_text("+%d Mana" % att_mana, Color(0.5, 0.7, 1.0))
				_log("   → Talent: Mana Attunement — %s sips %d Mana" % [
					caster.unit_name, att_mana], "#b0a8e0")
	caster.refresh_bars()


# THE ONE PLACE THE OVERFLOW SHARE IS DECIDED. Sanctum spills ALL of it, so
# the capstone and the Overflow node cannot disagree about the number and
# taking both is not a double spill.
func _overflow_share(caster: BattleUnit) -> int:
	if caster.sanctum > 0:
		return 100
	return caster.overflow_pct


# Radiant Cascade: a critical heal splashes a share of its value onto the
# lowest-health OTHER ally (needs Triage — nothing else crits a heal).
func _radiant_cascade(caster: BattleUnit, healed: int, primary: BattleUnit) -> void:
	if caster.cascade_pct <= 0 or healed <= 0:
		return
	var cc_pool: Array = heroes.filter(
		func(h): return not h.dead and not h.is_companion and h != primary)
	if cc_pool.is_empty():
		return
	var cc_t: BattleUnit = _lowest_hp(cc_pool)
	if cc_t.hp >= cc_t.max_hp:
		return
	var cc_amt := int(round(healed * 0.01 * caster.cascade_pct))
	if cc_amt <= 0:
		return
	var cc_got: int = cc_t.heal_amount(cc_amt, cc_t != caster)
	cc_t.float_text("+%d" % cc_got, Color(0.95, 0.9, 0.6))
	_stat_heal(caster, cc_got, cc_t)
	_vestments_ward(caster, cc_t, cc_got)
	_log("   → Talent: Radiant Cascade — the crit splashes %d onto %s" % [
		cc_got, cc_t.unit_name], "#b0a8e0")


# Overflow: a share of the overheal spills onto the lowest-health OTHER
# ally at once. Reads the same overheal Holy Capacitor banks from, at the
# same three sites (Greater Heal, Hymn voices, Renewal's perfect burst).
func _overflow_spill(caster: BattleUnit, target: BattleUnit) -> void:
	if _overflow_share(caster) <= 0 or target.last_overheal <= 0:
		return
	var ov_pool: Array = heroes.filter(
		func(h): return not h.dead and not h.is_companion and h != target)
	if ov_pool.is_empty():
		return
	var ov_t: BattleUnit = _lowest_hp(ov_pool)
	if ov_t.hp >= ov_t.max_hp:
		return
	var ov_amt := int(round(target.last_overheal * 0.01 * _overflow_share(caster)))
	if ov_amt <= 0:
		return
	var ov_got: int = ov_t.heal_amount(ov_amt, ov_t != caster)
	ov_t.float_text("+%d" % ov_got, Color(0.95, 0.9, 0.6))
	_stat_heal(caster, ov_got, ov_t)
	_vestments_ward(caster, ov_t, ov_got)
	_log("   → Talent: Overflow — %d overhealing spills onto %s" % [
		ov_got, ov_t.unit_name], "#b0a8e0")


# Blessed Vestments (Batch AV re-spec): her healing leaves cloth-of-light
# behind — a 2-turn barrier worth a share of what landed. Called from every
# site that credits HER with healing, so the ward follows the heal rather
# than one named ability. `barrier` power takes the MAX on re-application
# (unit.add_status), so a Renewal tick can never downgrade a Hymn's ward.
func _vestments_ward(caster: BattleUnit, target: BattleUnit, healed: int) -> void:
	if caster == null or target == null or caster.vestments_pct <= 0 or healed <= 0:
		return
	var bv_power := int(round(healed * 0.01 * caster.vestments_pct))
	if bv_power <= 0:
		return
	_apply_status(target, "barrier", 2, bv_power)
	var bv_stat := target.get_status("barrier")
	if not bv_stat.is_empty():
		bv_stat["src"] = caster.unit_name  # Batch W: absorbs credit the caster


# Grace (Batch AV): at maximum Mercy an ally's brush with death paid her
# nothing — the one place her reactive economy wasted what it earned. Now
# the stack she cannot hold becomes healing on the ally who earned it.
func _grace_spill(cleric: BattleUnit, low_ally: BattleUnit) -> void:
	if cleric.grace_pct <= 0 or low_ally == null or low_ally.dead:
		return
	var gr_amt := maxi(int(round(cleric.max_hp * 0.01 * cleric.grace_pct
		* _healing_done_mult(cleric))), 1)
	var gr_got: int = low_ally.heal_amount(gr_amt, low_ally != cleric)
	low_ally.float_text("+%d" % gr_got, Color(0.95, 0.9, 0.6))
	_stat_heal(cleric, gr_got, low_ally)
	_vestments_ward(cleric, low_ally, gr_got)
	_log("   → Talent: Grace — the Mercy she cannot hold mends %s (+%d)" % [
		low_ally.unit_name, gr_got], "#b0a8e0")


# BATCH CE — ALMS (Holy draft, tranche 3). THE SIXTH STACK GOES SOMEWHERE.
#
# IT SITS BESIDE GRACE RATHER THAN INSTEAD OF IT, and the pair is the whole
# design: one trigger, two effects, DIFFERENT SHEETS. Grace pays HEALTH, which
# a full bar throws away; this pays a BARRIER, which a full bar keeps. Both
# fire on the same spill, which is what stops this being a strictly better
# Grace wearing a draft card's clothes (BD §4).
#
# THE WARD IS DELIBERATELY NOT `divine`: it is Holy's, and a Mercy overflow
# feeding the DEVOUT's Conviction would be one spec's engine leaking out
# through another's card (Magic Barrier's rule, Batch BT, through a new door).
func _alms_spill(cleric: BattleUnit, low_ally: BattleUnit) -> void:
	if not cleric.has_status("alms") or low_ally == null or low_ally.dead:
		return
	var al_power := maxi(int(round(cleric.max_hp * 0.01
		* maxi(cleric.status_power("alms"), 1))), 1)
	_apply_status(low_ally, "barrier", -1, al_power, 0, cleric)
	var al_stat: Dictionary = low_ally.get_status("barrier")
	if not al_stat.is_empty():
		al_stat["src"] = cleric.unit_name  # Batch W: absorbs credit the caster
	low_ally.float_text("ALMS %d" % al_power, Color(0.95, 0.85, 0.55))
	_log("   → Alms — the Mercy she cannot hold wards %s (absorbs %d)" % [
		low_ally.unit_name, al_power], "#e8c860")


# BATCH CE — MATINS, RENAMED DIVINE PRESENCE AND RESHAPED AT BATCH CG §1 (Holy
# draft, tranche 3). ITS OWN FUNCTION FOR THE STANDING REASON: `_run_battle`
# cannot be driven headlessly (the AR trap), so a rule buried in that loop could
# only ever be checked by a grep and its negative control could never fail (the
# AW `_ground_faith_tick` / BA `_perfected_toxin_tick` / BR `_battle_trance_tick`
# precedent).
#
# CALLED FROM ABOVE `tick_statuses`, which is what makes a 4-turn watch reach
# FOUR of her turns rather than three: the watch is read at the top of her turn
# and only decremented afterwards.
#
# THE CADENCE COUNTS HER TURNS ON ITS OWN COUNTER RATHER THAN READING THE
# STATUS'S REMAINING TURNS, and that is load-bearing rather than tidy: `turns`
# is what `tick_statuses` decrements, and FLEETING (a battle modifier) can take
# a turn off a status at application, so a payout keyed on the remaining count
# would silently move its payout turns under a modifier that has nothing to do
# with this card. The counter starts at zero and pays on every DIVINE_PRESENCE_
# EVERY-th of HER turns — so a 4-turn watch fires twice for 4 Mercy and a
# perfect's 6 fires three times for 6.
#
# THE FLAG IS CLEARED ON EVERY ONE OF HER TURNS, PAYOUT OR NOT, so "since her
# last turn" is true rather than "at any point since the cast" — one broken turn
# does not poison the rest of the watch. It is read BEFORE the cadence check for
# that reason: a fall on a non-payout turn still costs her nothing, and must not
# be banked and charged against the next payout.
func _divine_presence_tick(u: BattleUnit) -> void:
	if u.dead or not u.has_status("divine_presence"):
		return
	var dp: Dictionary = u.get_status("divine_presence")
	var dp_broken := bool(dp.get("broken", false))
	dp["broken"] = false
	var dp_seen := int(dp.get("turn", 0)) + 1
	dp["turn"] = dp_seen
	if dp_seen % DIVINE_PRESENCE_EVERY != 0:
		return
	if dp_broken:
		u.float_text("watch broken", Color(0.7, 0.68, 0.6))
		_log("   → Divine Presence: the watch is broken — a hero dropped below half health, and the passive paid instead",
			"#909090")
		return
	if u.second_resource_name != "Mercy":
		_log("   → Divine Presence: %s holds no Mercy to gain" % u.unit_name,
			"#909090")
		return
	# THE OVERFLOW IS THE POINT OF PAYING IN TWOS AND IS WHY THIS IS NO LONGER A
	# BARE `>= cap` REPORT (Batch CG §1). Two stacks arriving at once can cross
	# the ceiling from below, so the spill is a REAL event on an ordinary turn
	# rather than only on a fall — and ALMS catches it. It is the first time two
	# of her own draft cards feed each other.
	#
	# GRACE IS DELIBERATELY NOT FIRED HERE AND THAT IS A DECISION RATHER THAN AN
	# OVERSIGHT. At `_on_hero_below_half` the two spill together by design (one
	# trigger, two sheets — BD §4), but the card this batch names is ALMS, and
	# paying a talent node off a second, unasked-for trigger is a power change
	# nobody specified. REPORTED FOR THE DESIGNER; it is one line if wanted.
	var dp_room := maxi(u.second_max - u.second_resource, 0)
	var dp_got := mini(DIVINE_PRESENCE_MERCY, dp_room)
	var dp_spill := DIVINE_PRESENCE_MERCY - dp_got
	if dp_got > 0:
		u.second_resource += dp_got
		u.refresh_bars()
		u.float_text("+%d Mercy" % dp_got, Color(0.95, 0.8, 0.3))
		_log("   → Divine Presence: the watch is kept — %s gains %d Mercy (%d/%d)" % [
			u.unit_name, dp_got, u.second_resource, u.second_max], "#e8c860")
	if dp_spill > 0:
		_log("   → Divine Presence: %d stack(s) will not fit at %d/%d Mercy" % [
			dp_spill, u.second_resource, u.second_max], "#909090")
		# ONE CALL RATHER THAN ONE PER SPILLED STACK, because `add_status` merges
		# a repeated `barrier` by `maxi` on the power rather than by adding: two
		# calls would log twice and ward once, which is the existing behaviour
		# of an ally who crosses the window twice under Alms.
		_alms_spill(u, u)


# Intercession (Batch AV): THE ONE PLACE THE REFUSAL IS DECIDED. Asked by
# BattleUnit._holy_reversal and answered with a bool, because the price is
# paid ON TRIGGER, not on cast — a Cleric holding nothing gets nothing, and
# that has to be decided at the moment the blow lands rather than when the
# button was pressed. Spending it clears the window for the WHOLE party.
func _on_intercession_save(saved: BattleUnit) -> bool:
	var cleric := _mercy_holder()
	if cleric == null or cleric.second_resource < 1:
		_log("   → Intercession: the refusal goes unpaid — no Mercy in hand", "#909090")
		return false
	if not _sanctified_refund(cleric):
		cleric.second_resource -= 1
	cleric.refresh_bars()
	for h in heroes:
		h.remove_status("intercession")
	_log("   → Intercession — death is refused; %s survives at 1 HP (%s spends 1 Mercy)" % [
		saved.unit_name, cleric.unit_name], "#b0a8e0")
	_sig("mercy_b")  # BJ §3a: a PAID refusal is Holy's second signature moment
	return true


# Martyrdom (Batch AV capstone): the once-per-battle latch, spent for the
# whole party the moment it catches someone. The unit side has already put
# them back on their feet — this only reports and disarms.
func _on_martyrdom_return(saved: BattleUnit) -> void:
	for h in heroes:
		h.martyrdom_guard = false
	_log("   → Capstone: Martyrdom — %s is returned at %d%% health" % [
		saved.unit_name, int(round(BattleUnit.MARTYRDOM_RETURN * 100))], "#b0a8e0")


# ---------- BATCH BO §5 — the three cross-unit hooks ----------

# RITE OF RETURN (Holy). The unit side has already refused the death and put
# the ally back at half health; this bills the caster and reports. Returns
# FALSE when there is nobody left to pay, and then the hero simply dies —
# `intercession_cb`'s own contract, for the same reason: "the promise is spent"
# and "the promiser is gone" must be one line of code, not two states that can
# disagree.
func _on_rite_return(saved: BattleUnit) -> bool:
	var cleric := _mercy_holder()
	if cleric == null or cleric.dead:
		_log("   → Rite of Return: the rite goes unanswered — its caster has fallen",
			"#909090")
		return false
	# THE ORDER OF THESE THREE LINES IS THE WHOLE FUNCTION, and it is written
	# for the case where Holy swore the rite ON HERSELF: the toll below runs
	# `take_tick_damage`, which re-enters `_holy_reversal`. SPEND the promise
	# first (or it answers its own toll, forever), RESTORE the health second
	# (or the toll is billed against zero and marks her dead a line before the
	# restore would have run), and only then bill.
	saved.remove_status("rite_return")
	saved.hp = maxi(int(saved.max_hp * RITE_OF_RETURN_RESTORE_PCT), 1)
	saved.float_text("RITE OF RETURN", Color(0.95, 0.9, 0.55), true)
	# HER TOLL IS A REAL COST AND IT GOES THROUGH take_tick_damage, so a rite
	# that kills her is handled like any other lethal tick — including by the
	# party's other refusals, which is the correct and slightly grim reading of
	# a resurrection cult's arithmetic.
	var toll := maxi(int(round(cleric.max_hp * RITE_OF_RETURN_TOLL_PCT)), 1)
	# BATCH HY §1a — THE FRAME IS BORROWED FOR THE BILL AND PUT BACK (Forge Body's
	# shape). This runs inside the blow that would have killed `saved`, so the rest
	# of that blow, and of its dealer's action, reads the dealer's frame again.
	var rr_was_src := _dmg_src
	var rr_was_label := _dmg_label
	var rr_was_name := _dmg_src_name
	_dmg_frame(cleric, "Rite of Return")
	cleric.take_tick_damage(toll, "-%d" % toll, Color(0.95, 0.9, 0.55))
	_dmg_frame(rr_was_src, rr_was_label, rr_was_name)
	saved.refresh_bars()
	_log("   → Rite of Return — %s is restored to 50%% health; %s pays %d of her own" % [
		saved.unit_name, cleric.unit_name, toll], "#e0d070")
	if cleric.dead:
		_log("† %s falls paying the rite" % cleric.unit_name, "#e05050")
	return true


# VOW OF SUFFERING (Devout). The unit side has decided the SPLIT; this bills
# the Devout and kindles the ally. Returns the share actually relocated, so a
# vow with nobody left to carry it costs the ally nothing rather than deleting
# half a wound.
func _on_vow_share(ally: BattleUnit, share: int) -> int:
	if share <= 0:
		return 0
	var devout := _living_devout()
	if devout == null or devout == ally:
		return 0
	# BATCH HZ §0.1 — THE CARRIED HALF IS THE DEALER'S DAMAGE ON A SECOND BODY (ruled by
	# the designer). The vow moves where a blow LANDS, not who swung it, so the share
	# KEEPS THE FRAME IT FOUND and sets none of its own: the Devout's ledger books the
	# raider, a Devout the share kills is the raider's kill, Penance's mirror pays on
	# both bodies, and a Covenant-bound Devout shares it. A frame names a dealer; it
	# does not re-run an attack — the swing's riders fire once, in `_resolve`, off its
	# result. Nothing re-enters: the bill goes through `take_tick_damage`, which has
	# no vow block, and the refusal above reads no frame.
	devout.take_tick_damage(share, "-%d" % share, Color(0.98, 0.85, 0.45))
	_log("   → Vow of Suffering: %s carries %d of %s's wound" % [
		devout.unit_name, share, ally.unit_name], "#e0c060")
	# "Every hit he eats builds that ally's Faith" — the ALLY's meter, because
	# Conviction's release is theirs. Its own source term, so BI §2's per-source
	# table keeps summing to its total (a default would land it in the wrong
	# bucket, which is why `_gain_faith` refuses to have one).
	_gain_faith(ally, VOW_OF_SUFFERING_FAITH, "vow")
	if devout.dead:
		_log("† %s falls under the weight of the vow" % devout.unit_name, "#e05050")
	return share


# BATCH BV — BLOODBOND (Beastmaster draft). Asked by a COMPANION's take_hit
# whether a killing blow may be refused. Returns true only when the hunter
# actually paid, so unit.gd's refusal and the bill can never come apart.
#
# HALF OF THE BLOW, AND IT CAN KILL HIM. It goes through `take_tick_damage` on
# the Vow's precedent — a redirect is not an attack, so it must not roll a
# parry, feed a counter or wake an on-being-struck talent — and the hunter's
# death is reported here rather than swallowed, because a guard that cannot cost
# anything is not a decision.
#
# THE GUARD IS SPENT WHETHER OR NOT THE HUNTER SURVIVES PAYING. "It holds until
# it fires" is one firing, and a Beastmaster who dies covering his beast has
# still covered it.
func _on_bloodbond_guard(comp: BattleUnit, amount: int) -> bool:
	if comp == null or amount <= 0:
		return false
	var hunter: BattleUnit = comp.pack_master
	if hunter == null or hunter.dead or not hunter.has_status("bloodbond"):
		return false
	# The perfect halves his share again — the number lives on the status, put
	# there by the cast, so the chip and the bill cannot disagree about it.
	# THE SHARE IS THE STATUS'S OWN NUMBER. A `maxi(..., 50)` here would read as
	# a harmless default and would silently clamp the PERFECT (25%) back up to
	# 50 — the chip would say a quarter and the bill would take a half.
	var share_pct: int = hunter.status_power("bloodbond")
	if share_pct <= 0:
		share_pct = 50
	var share := maxi(int(round(amount * share_pct / 100.0)), 1)
	hunter.remove_status("bloodbond")
	_sfx("crit", -6.0, 0.8)
	_message("%s takes the wound meant for %s!" % [hunter.unit_name,
		comp.unit_name])
	_log("%s: Bloodbond — the blow that would have felled %s is REFUSED; %s takes %d of it" % [
		hunter.unit_name, comp.unit_name, hunter.unit_name, share], "#e05070")
	# BATCH HY §1a — borrowed for the bill and put back, inside the killing blow.
	var bb_was_src := _dmg_src
	var bb_was_label := _dmg_label
	var bb_was_name := _dmg_src_name
	_dmg_frame(hunter, "Bloodbond")
	hunter.take_tick_damage(share, "-%d" % share, Color(0.85, 0.30, 0.35))
	_dmg_frame(bb_was_src, bb_was_label, bb_was_name)
	if hunter.dead:
		_log("† %s falls paying the bond" % hunter.unit_name, "#e05050")
	return true


# BATCH DS — BEAR THE BRUNT, AND IT IS `_on_bloodbond_guard` ABOVE POINTED THE
# OTHER WAY. The pair is meant to read as deliberate opposites: that one refuses
# the blow that would fell the COMPANION and bills the hunter a quarter, this
# refuses the blow that would fell the HUNTER and bills his deepest bond the
# whole of it. Same placed-guard shape, same battle-long duration, same "it
# waits until it is needed", same "and it can kill the payer".
#
# THE DEEPEST BOND PAYS, WHICH IS `_deepest_bond` AND NOT `beasts[0]`. This is
# an ORDERED action in the sense this file's Beastmaster header settles — one
# companion, not the whole pack — so under The Pack it takes the animal the
# player has actually invested in, exactly as Unleash does.
#
# IT GOES THROUGH `take_tick_damage` FOR THE VOW'S REASON, inherited from
# Bloodbond rather than re-derived: a redirect is not an attack, so it must not
# roll a parry, feed a counter or wake an on-being-struck talent. That is also
# what makes the pair loop-proof — the `bloodbond_cb` question is asked inside
# `take_hit` and a tick never re-enters it, so a beast felled paying this cannot
# bounce a share back onto the hunter.
#
# THE GUARD IS SPENT WHETHER OR NOT THE BEAST SURVIVES PAYING, which is
# Bloodbond's own rule: "it holds until it fires" is ONE firing, and a
# Beastmaster who loses the animal covering him has still been covered.
func _on_brunt_guard(hunter: BattleUnit, amount: int) -> bool:
	if hunter == null or amount <= 0:
		return false
	# BATCH EZ §4 — THE ANSWERING PACK RIDES THIS EXACT GUARD, and it is placed
	# here rather than given a second one because `brunt_cb` is already wired on
	# every hero at spawn and `take_hit` already asks it at the one moment that
	# matters. A second callback would be a second set of rules for "the blow
	# that would fell the hunter", and the two would eventually disagree about
	# whether a beast that dies paying still counts as having covered him.
	#
	# **BEAR THE BRUNT WINS WHERE BOTH STAND**, and it must: the card is a cast
	# with a cost and the rune is passive, so a rune that consumed the guard
	# first would spend a status the player paid Mana for. The rune is the
	# fallback, and a Beastmaster holding both is covered twice in a fight.
	#
	# **ONCE A FIGHT IS THE SPEND, NOT THE HOLDING.** `answering_pack_spent` is
	# reset at spawn beside the field; the rune itself is never removed, which
	# is what keeps it a held item rather than a consumable.
	var by_rune := false
	if not hunter.has_status("bear_brunt"):
		if hunter.rune_answering_pack <= 0 or hunter.answering_pack_spent:
			return false
		by_rune = true
	var comp: BattleUnit = _deepest_bond(hunter)
	if comp == null or comp.dead:
		# NOTHING STANDS TO TAKE IT, SO THE GUARD IS NOT SPENT. A refusal that
		# never landed must not also swallow the wound (Bloodbond's own rule for
		# a missing hunter), and it must not silently burn the card either —
		# this is the one branch where the beast is the thing that is absent.
		return false
	# THE RUNE TAKES THE WHOLE BLOW, which is what "takes the blow that would
	# fell the hunter" says and is the same 100 the card's own share would be at
	# full strength. It is written as `100` rather than as `BRUNT_SHARE` because
	# the two are different quantities that happen to be near each other, and
	# pointing the rune at the card's constant would silently re-tune the rune
	# the day the card is re-tuned.
	var share_pct: int = 100 if by_rune else hunter.status_power("bear_brunt")
	if share_pct <= 0:
		share_pct = BRUNT_SHARE
	var share := maxi(int(round(amount * share_pct / 100.0)), 1)
	if by_rune:
		hunter.answering_pack_spent = true
	else:
		hunter.remove_status("bear_brunt")
	_sfx("crit", -6.0, 0.8)
	var brunt_name := "Answering Pack" if by_rune else "Bear the Brunt"
	_message("%s takes the blow meant for %s!" % [comp.unit_name,
		hunter.unit_name])
	_log("%s: %s — the blow that would have felled %s is REFUSED; %s takes %d of it" % [
		hunter.unit_name, brunt_name, hunter.unit_name, comp.unit_name, share],
		"#e0a050")
	# BATCH HY §1a — borrowed for the bill and put back, inside the killing blow.
	var br_was_src := _dmg_src
	var br_was_label := _dmg_label
	var br_was_name := _dmg_src_name
	_dmg_frame(comp, brunt_name)
	comp.take_tick_damage(share, "-%d" % share, Color(0.80, 0.55, 0.30))
	_dmg_frame(br_was_src, br_was_label, br_was_name)
	if comp.dead:
		# A COMPANION KILLED BY A TICK IS ANNOUNCED AND BOOKED BY ITS CALLER,
		# never by `take_tick_damage` — the bleed-out site is the precedent and
		# this mirrors it. `_on_beast_death` is the part that matters: Last
		# Howl, Steadfast Bond and Vengeance all read the meter as it stood when
		# the body fell, and skipping it would leave a beast dead with its
		# Loyalty silently intact.
		_sfx("death", -4.0)
		_message("%s falls!" % comp.unit_name)
		_log("† %s falls covering %s" % [comp.unit_name, hunter.unit_name],
			"#e05050")
		_on_beast_death(comp)
	return true


# BATCH BV — PREPARATION (Survivalist draft), the first extra-turn mechanic in
# the game. IT IS THE `_rally_forward` WRITE AIMED AT THE CASTER: Rally is the
# only turn-order manipulator the project had, and it proved that "acts next"
# has to mean pulling ahead of the EARLIEST unit on the field rather than to the
# actor's own clock — by the time this runs he has already paid his delay, so
# reading his own `next_time` would sometimes leave him behind an enemy that was
# already sooner.
#
# THE EXTRA TURN IS A FULL TURN AND IT RE-TICKS HIS STATUSES, and that falls out
# of the implementation rather than being bolted on: he re-enters the ordinary
# initiative loop, so his DoTs bite, his buffs shorten and his cooldowns tick,
# exactly as they would on any turn. The cost is real without being punishing
# because ENEMY statuses tick on ENEMY turns — the board he just armed is
# untouched by his second action.
#
# WHY IT CANNOT PRODUCE UNBOUNDED CONSECUTIVE TURNS, which is the whole risk of
# an extra-turn mechanic: `prep_pending` is set to 2 by the cast and decremented
# only here, `_ability_usable` REFUSES Preparation while it is above zero, and
# the ability holds a 5-turn cooldown besides. One turn is granted; nothing
# repeats. test_batch_bv drives the refusal directly as its negative control.
func _preparation_tick(u: BattleUnit) -> void:
	if u == null or u.dead or battle_over or u.prep_pending <= 0:
		return
	u.prep_pending -= 1
	if u.prep_pending > 0:
		return
	var soonest := u.next_time
	for other in heroes + enemies + companions:
		if other.dead or other == u:
			continue
		soonest = minf(soonest, other.next_time)
	u.next_time = soonest - 0.01
	u.float_text("PREPARED", Color(0.65, 0.85, 0.45))
	_sfx("crit", -8.0, 1.1)
	_message("%s was ready — and acts again!" % u.unit_name)
	_log("%s: Preparation — the groundwork pays; he takes ANOTHER turn at once" % \
		u.unit_name, "#a0d060")


# ══ BATCH FK — THE FREE ACTION, ONE IMPLEMENTATION FOR TWO RUNES ═══════════
#
# **THE SAME THREE LINES `_preparation_tick` USES**, lifted into a helper the
# moment a second thing wanted them, so "acts immediately" cannot come to mean
# two different positions in the turn order. The unit is moved to the front of
# the queue and re-enters the ORDINARY initiative loop: his DoTs bite, his buffs
# shorten, his cooldowns tick. That is Preparation's stated design and it is
# what keeps the grant honest rather than free.
#
# **WHY IT CANNOT PRODUCE UNBOUNDED CONSECUTIVE TURNS**, which is the whole risk
# of an extra-turn mechanic and the one the brief names for the Slaughterhouse:
# every caller carries its own latch. THE LAST WORD's is `last_word_armed`,
# cleared at the crossing and re-armed only by a heal back over the quarter, so
# one dive pays once however many blows land inside it. THE SLAUGHTERHOUSE's is
# `free_action_taken`, cleared at the start of each of his turns, so a Wildstrikes
# that bleeds out four enemies at once grants ONE turn and not four — and the
# bleedout → free action → Gut Rip → bleedout loop the brief asks about is
# bounded at one extra turn per turn, not by the number of open wounds.
func _grant_free_action(u: BattleUnit, label: String, why: String) -> void:
	if u == null or u.dead or battle_over:
		return
	var soonest := u.next_time
	for other in heroes + enemies + companions:
		if other.dead or other == u:
			continue
		soonest = minf(soonest, other.next_time)
	u.next_time = soonest - 0.01
	u.float_text(label, Color(0.9, 0.25, 0.3))
	_sfx("crit", -8.0, 1.1)
	_message("%s acts at once!" % u.unit_name)
	_log("%s: %s — he takes ANOTHER turn at once" % [u.unit_name, why], "#e05050")


# BLIGHT THE WELL (Occultist). Healing became damage; unit.gd returned 0 and
# handed the number here so the DEATH it can cause routes through
# `_on_enemy_death` like every other one — the whole reason this is a callback
# rather than a `take_tick_damage` inside `heal_amount`.
func _on_blight_heal(victim: BattleUnit, amount: int) -> void:
	if amount <= 0 or victim.dead:
		return
	# BATCH II §2 — IT DEALS UNDER ITS LAYER's FRAME (DI's rule: a laid status's damage is its
	# layer's), read off the `src_name` the blight carries. It stood on the Old Gods' holder until
	# II, and the card carries no engine row, so a Cleric who drafted it without that engine dealt
	# it under the victim's own frame — and his Vow of Silence never reached it.
	var bw_by := String(victim.get_status("blight").get("src_name", ""))
	# BATCH HY §1a — borrowed for the bill and put back: the heal it turns is
	# usually another unit's action (a mender's rite), whose frame resumes after.
	var bw_was_src := _dmg_src
	var bw_was_label := _dmg_label
	var bw_was_name := _dmg_src_name
	_dmg_frame(_hero_named(bw_by), "Blight the Well", bw_by)
	# BATCH II §1 — what the turned heal lands, asked before its door: the line and the credit read it.
	var bw_land := _landed(victim, amount)
	if bw_land > 0:
		_log("   → Blight the Well: the mending turns on %s for %d" % [
			victim.unit_name, bw_land], "#a050b0")
	else:
		_log("   → Blight the Well: the mending turns on %s — silenced by %s" % [
			victim.unit_name, _vow_name()], "#a050b0")
	var bw_credit := _layer_credit_name(bw_by)
	if bw_credit != "":
		_stat("dmg_hero_" + bw_credit, bw_land)
	if victim.take_tick_damage(amount, "-%d" % bw_land, Color(0.7, 0.3, 0.6)):
		if not victim.is_hero:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % victim.unit_name)
			_log("† %s dies" % victim.unit_name, "#e05050")
			_on_enemy_death(victim)
	_dmg_frame(bw_was_src, bw_was_label, bw_was_name)


# The living hero whose second resource IS Mercy — the Holy Cleric. Her
# reversals are stamped party-wide, so every one of them has to be able to
# find her again from whoever the blow landed on.
func _mercy_holder() -> BattleUnit:
	for h in heroes:
		if not h.dead and not h.is_companion and h.second_resource_name == "Mercy":
			return h
	return null


func _grant_divine_shield(devout: BattleUnit, target: BattleUnit, power: int) -> void:
	# BATCH BM §2 — LAYERED FAITH (Devout, Bulwark row 8). `add_status` MAXES
	# a re-applied barrier's power, so seven rows of investment have always
	# been capped at one cast's worth. This ADDS instead: the shield
	# compounds across casts with no limit, which is the lane's whole thesis
	# finally allowed to compound. Written by pre-adding the standing pool to
	# the power, so the max() below lands on the sum and nothing else in the
	# barrier pipeline needed touching.
	if devout.layered_faith > 0:
		var held := target.get_status("barrier")
		if not held.is_empty() and bool(held.get("divine", false)):
			power += int(held.get("power", 0))
	_apply_status(target, "barrier", -1, power, 0, devout)
	var bstat := target.get_status("barrier")
	if bstat.is_empty():
		return
	bstat["divine"] = true  # only Divine Shield absorbs build Faith
	bstat["src"] = devout.unit_name  # Batch W: absorbs credit the caster
	bstat["blessed_pct"] = 0.01 * (devout.blessed_barrier_ranks
		+ devout.rune_blessed_barrier_ranks)
	bstat["afterglow"] = int(round(devout.max_hp * 0.01 * devout.afterglow_ranks))
	bstat["warded"] = 0.01 * (devout.warded_ranks + devout.rune_warded_ranks)
	# Re-applying merges to the bigger power (add_status maxes), so the
	# re-form baseline is the pool as it stands, not this cast's power.
	bstat["original"] = int(bstat.get("power", power))
	bstat["unyielding_pct"] = 0.01 * devout.unyielding_ranks
	if devout.warded_ranks + devout.rune_warded_ranks > 0:
		_log("   → Talent: Warded Robes — the shield hardens %s (+%d%% armor while it holds)" % [
			target.unit_name, devout.warded_ranks + devout.rune_warded_ranks], "#b0a8e0")


# ══ BATCH FK — THE RUNE OF THE MIRROR GUARD, ONE IMPLEMENTATION ════════════
#
# **THE NUMBER COMES FROM THE NOMINAL HIT THROUGH HIS ARMOR AND NOT FROM
# `final`.** That is Batch W's idiom and Feint's own reason, and it is forced
# here rather than chosen: a blow that was blocked or parried was never rolled,
# so its variance, its crit and its riders do not exist to read. One helper for
# both doors, so the two can never come to return different halves.
#
# **DEFENSIVE ONLY**, which is the rune's whole shape: the guard that gives up
# ten percent of his blade is what turns the refusal into an answer. A Formless
# Swordmaster is in NEITHER stance and gets nothing — `stance` still holds the
# guard he will land back in, and reading it here would pay him for a stance he
# is not currently in.
#
# **BATCH HE §1 — AND IT ASKS THE STANCES (ruled).** A guard is every Warrior's,
# reached by a swap card — Feint, Precision Strike and Wheeling Cut with no
# engine at all — but the rune is ruled the Stances holder's and gated on
# `seasoned` at every door (`Runes.ENGINE_READ`); a wearer without it is told the
# rune sits out (GX), so a Defensive guard a drafted Feint reached returns
# nothing. The Stances lay no guard: they are the engine the guard's numbers are
# read under, which is the one sense in which the stance is theirs.
func _mirror_guard_return(defender: BattleUnit, attacker: BattleUnit,
		ab: Ability, how: String) -> void:
	if defender.rune_mirror_guard <= 0 or defender.stance != "defensive" \
			or not defender.has_engine("seasoned") \
			or defender.has_status("formless") or attacker == null \
			or attacker.dead or ab.damage <= 0:
		return
	var mg_dmg := maxi(int(round(ab.damage * 0.01 * attacker.attack
		* (1.0 - defender.effective_armor())
		* 0.01 * defender.rune_mirror_guard)), 1)
	# BATCH HY §1c — THE RETURN IS THE DEFENDER'S: his frame while it deals, inside
	# the attacker's swing, and the swing's own frame back after (GO's item).
	var mg_was_src := _dmg_src
	var mg_was_label := _dmg_label
	var mg_was_name := _dmg_src_name
	_dmg_frame(defender, Runes.display_name(Runes.config("mirror_guard")), defender.unit_name)
	mg_dmg = _rootbound_precut(attacker, mg_dmg)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
	var mg_res: Dictionary = attacker.take_hit(mg_dmg, 0)
	attacker.float_text("-%d Mirror" % mg_dmg, Color(0.55, 0.85, 1.0))
	if defender.is_hero and not attacker.is_hero:
		_stat("dmg_hero_" + _contrib_name(defender), mg_dmg)
	_log("   → Rune: the Mirror Guard — the %s comes back on %s for %d" % [
		how, attacker.unit_name, mg_dmg], "#7cc8f0")
	if mg_res["died"]:
		_stat("hero_deaths" if attacker.is_hero else "enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % attacker.unit_name)
		_log("† %s dies" % attacker.unit_name, "#e05050")
		if not attacker.is_hero:
			_on_enemy_death(attacker)
	_dmg_frame(mg_was_src, mg_was_label, mg_was_name)


func _swordmaster_switch(u: BattleUnit) -> void:
	# BATCH CI — DISCIPLINE'S ACCUMULATION DIES HERE, AT THE ONE PIVOT WITH
	# THREE CALLERS, so Guard Change, Precision Strike and Feint all throw it
	# away by doing nothing at all. That is the whole tension the card is sold
	# on: the spec is built on switching, and this is the first thing that
	# pays him for refusing to. A list of switchers at the card's own site
	# would have gone stale the first time a fourth one was authored.
	#
	# It fires BEFORE the flip below so the log line names the guard he is
	# leaving rather than the one he lands in.
	if u.discipline_turns > 0:
		u.discipline_turns = 0
		if u.has_status("discipline"):
			_log("   → Discipline: the guard changes and the accumulation is lost",
				"#7cc8f0")
		_stamp_discipline_chip(u)
	# BATCH FK — THE RUNE OF THE WHETSTONE'S EDGE DIES AT THE SAME PIVOT, and
	# it is written HERE rather than at the read site for Discipline's own
	# stated reason: three abilities switch the stance and a list of them at the
	# rune's site would go stale the first time a fourth was authored. The two
	# accumulations are deliberately NOT merged — Discipline deepens whichever
	# upside he is receiving and this one only ever deepens the Aggressive
	# term, so a hero in Defensive keeps his Discipline and holds no edge.
	if u.whetstone_turns > 0:
		u.whetstone_turns = 0
		if u.rune_growing_edge > 0:
			_log("   → Rune: the Whetstone — the guard changes and the edge is lost",
				"#7cc8f0")
	u.stance = "defensive" if u.stance == "aggressive" else "aggressive"
	var sw_label := "Aggressive" if u.stance == "aggressive" else "Defensive"
	_sfx("parry", -6.0, 0.8)
	u.float_text("%s Stance" % sw_label, Color(0.4, 0.9, 1.0))
	u.refresh_bars()  # restamps the stance chip
	# Pivot: the pivot itself becomes an attack — momentum for a turn.
	if u.tempo_ranks > 0:
		var tp_pct := 30 * u.tempo_ranks
		_apply_status(u, "tempo", 2, tp_pct)
		u.update_status("tempo", "+%d%%" % tp_pct,
			"Pivot: +%d%% damage for one turn\n(granted by switching stance)." % tp_pct,
			tp_pct)
		_log("   → Talent: Pivot — +%d%% damage for a turn" % tp_pct, "#b0a8e0")


# Lingering Torment (talent): when a madness effect ends, the mind rots
# on — Decay takes root. Fires from unit.tick_statuses (natural expiry)
# and from the Hysteria act-consumption site in _enemy_turn.
func _on_status_expired(u: BattleUnit, id: String) -> void:
	# BATCH HF — Detonating Ward's second door: the ward ENDS. It is a HERO's
	# barrier, so it is asked above the enemy-only early return.
	if id == "barrier" and u.ward_det_armed and not u.dead and not battle_over:
		_ward_detonate(u, "ends")
	if u.is_hero or u.dead or battle_over:
		return
	if not (id in ["psychosis", "bewitch", "hysteria"]):
		return
	var occ := _living_occultist()
	if occ == null or occ.torment_ranks == 0:
		return
	var torment_turns := occ.torment_ranks
	_apply_status(u, "decay", torment_turns, 0, 0, occ)
	_log("   → Talent: Lingering Torment — the madness curdles into Decay on %s (%s)" % [
		u.unit_name, _laid_words(u, torment_turns)], "#b0a8e0")


# BATCH KZ — THE PRIMER's ONE WRITER: the Old Gods take notice. `_gain_ruin` lays it at every threshold-th stack and a
# Reckoning as it forms (`_conj_form_prime`), so the two cannot lay it two ways. No source: it is the Old Gods' notice, no
# hero's landing.
func _prime_ruin(target: BattleUnit, stacks: int) -> void:
	_apply_status(target, "ruin_primed", 1)
	_log("   → The Old Gods take notice — %s's Ruin is PRIMED (%d stack%s)" % [target.unit_name, stacks,
		"" if stacks == 1 else "s"], "#c060d0")


# Wrath of the Old Gods: every Occultist-applied debuff marks its victim.
#
# THE ARMING TEST IS "DID A STACK LAND ON A MULTIPLE OF THE THRESHOLD", NOT
# "== 5". Stacks survive their detonations now, so an equality would arm once
# and never again — and a `>=` would arm on every stack after the first
# threshold. The modulo is the whole rule: 10, 20, 30 arm; 11 does not. Stacks
# are added ONE AT A TIME so a multi-stack gain can never step over a
# threshold without touching it.
func _gain_ruin(target: BattleUnit, n: int = 1) -> void:
	var occ := _living_occultist()
	if occ == null or target.is_hero or target.dead:
		return
	var step := _ruin_threshold()
	# BATCH BM §2 — WEIGHT OF RUIN (Occultist, Ruin row 8): the mark's DEPTH
	# buys something other than damage. Stamped on the BEARER here (only this
	# site knows an Occultist stands), and read unit-side by effective_speed
	# and heal_amount, so the two halves of the node are one number.
	target.weight_of_ruin = occ.weight_of_ruin
	for i in n:
		_apply_status(target, "ruin", -1, 0, 0, occ)
		# `> 0` is load-bearing: _apply_status can REFUSE the mark (Hallowed
		# bounces every debuff), and 0 % anything is 0 — a refused stack would
		# otherwise arm the bomb.
		var st := target.status_stacks("ruin")
		if st > 0 and st % step == 0 and not target.has_status("ruin_primed"):
			_prime_ruin(target, st)
	_stamp_ruin_chip(target)
	# BATCH BO §5 — COVENANT OF ASH. Every stack landing on ANY enemy also
	# lands on the covenant's bearer. IT IS THE LAST THING THIS FUNCTION DOES
	# and the recursion is broken by identity, not by a flag: the mirrored
	# stacks go on the BEARER, and a stack landing on the bearer finds
	# `mirror == target` and stops. One covenant exists at a time (the cast
	# clears the field first), so there is no chain to guard against.
	#
	# The mirrored stacks go through this same function, so they arm the
	# detonation threshold, deepen the chip and book the AX depth reading
	# exactly as a directly-applied stack does — which is the point of
	# "spread pressure becomes focused pressure without giving up the spread".
	for mirror in enemies:
		if mirror == target or not _pickable(mirror) or not mirror.has_status("covenant"):
			continue
		_log("   → Covenant of Ash: the ash claims %d stack%s on %s too" % [
			n, "" if n == 1 else "s", mirror.unit_name], "#a050b0")
		_gain_ruin(mirror, n)
	# BATCH DP — SPREAD OF MADNESS, RE-POINTED ONTO RUIN. The node read
	# PSYCHOSIS, which only Mind Flay applies and DO moved into the draft; it
	# reads AN APPLICATION now — this one — which the passive guarantees.
	#
	# IT FIRES ON A MARK LANDING, WHERE UNRAVELING FIRES ON A DETONATION, so the
	# lane's two propagation nodes never read the same event.
	#
	# THE SPREAD GOES THROUGH THIS FUNCTION, WHICH IS THE POINT — a caught mark
	# arms the threshold, deepens the chip and books the AX depth reading exactly
	# as a directly-applied one does. THE GUARD IS WHAT MAKES THAT SAFE, and it
	# is bounded rather than absolute: a covenant mirror can still roll its own
	# contagion (its `_gain_ruin` re-enters before the flag is ever set), so the
	# ceiling is TWO rolls per originating mark and no chain can run past them.
	#
	# BOTH FIELDS SURVIVED THE RE-POINT DELIBERATELY. The Rune of the Whispering
	# Dark writes `spread_ranks` AND `spread_ruin`, so a new field name would
	# have left two of that rune's four clauses paying nothing, in silence —
	# which is the exact dud the rune schema exists to prevent.
	var sp_chance := occ.spread_ranks + occ.rune_spread_ranks
	var sp_ruin := occ.spread_ruin + occ.rune_spread_ruin
	if not _ruin_spreading and sp_chance > 0 and sp_ruin > 0 \
			and randf() < 0.01 * sp_chance:
		var catchers := enemies.filter(func(e): return _pickable(e) and e != target)
		if not catchers.is_empty():
			var caught: BattleUnit = catchers.pick_random()
			_log("   → Talent: Spread of Madness — the mark leaps to %s (+%d Ruin)" % [
				caught.unit_name, sp_ruin], "#b0a8e0")
			_ruin_spreading = true
			_gain_ruin(caught, sp_ruin)
			_ruin_spreading = false
	# BATCH AX §0 — THE SECOND NEW NUMBER: how deep the mark actually gets now
	# that it has no ceiling. Banked at the gain site rather than at battle end
	# because a target that DIES holding twenty stacks still measured twenty.
	if sim:
		var mk := "ruin_max_boss" if _boss_fight() else "ruin_max_trash"
		sim_stats[mk] = maxf(sim_stats.get(mk, 0.0),
			float(target.status_stacks("ruin")))


# The primed Ruin detonates: shadow damage off the Occultist's Attack and
# a wave of stolen vitality for the party. Grim Focus deepens the blast and
# Unraveling seeds the mark in every other enemy.
#
# BATCH AX §1 — THE STACKS SURVIVE. Only the primer is consumed; the mark
# itself never washes off, so the +2%-per-stack amplification climbs for the
# whole battle and the next detonation waits for the next multiple of the
# threshold. It is bigger than it was (50% -> 90% of Attack, 15% -> 25% party
# heal) because it costs twice as long to earn — not quite double, because the
# persisting stacks are themselves new value.
func _detonate_ruin(target: BattleUnit) -> void:
	var occ := _living_occultist()
	target.remove_status("ruin_primed")
	# BATCH FC §2 — THE CHAIN BOUND IS READ AND CONSUMED HERE, ABOVE EVERY
	# EARLY RETURN, so a detonation that resolves into nothing still clears the
	# flag rather than leaving the next one silently unable to jump.
	var sr_fed := target.ruin_shared_in
	target.ruin_shared_in = false
	if occ == null or target.dead:
		return
	var det_raw := 0.90 * occ.attack * randf_range(0.9, 1.1)
	# Grim Focus: the detonation strikes 80% harder.
	det_raw *= 1.0 + 0.01 * occ.grim_ranks
	var resist := float(target.resists.get("shadow", 0.0))
	var det_dmg := maxi(int(round(det_raw * (1.0 - resist))), 1)
	# BATCH AX §0 — THE FIRST OF TWO NEW NUMBERS, and §1 says to report it
	# rather than assume it: moving the threshold from the 5th stack to the 10th
	# largely takes his signature payoff OUT of ordinary fights, by construction.
	# Split trash vs boss because that split IS the design.
	_stat("ruin_detonations_boss" if _boss_fight() else "ruin_detonations_trash")
	_sig("old_gods")  # BJ §3a: the detonation is the Occultist's signature moment
	_message("RUIN consumes %s!" % target.unit_name)
	# BATCH HY §1b — A DETONATION IS THE OCCULTIST'S, AND IT FIRES AT ITS BEARER'S
	# TURN START, OUTSIDE EVERY ACTION — so until HY it dealt under whatever the
	# last action or tick had left standing. The frame names him for the blast and
	# what it moves, and the one it found is put back at the end.
	var dr_was_src := _dmg_src
	var dr_was_label := _dmg_label
	var dr_was_name := _dmg_src_name
	_dmg_frame(occ, String(STATUS_INFO["ruin"][0]), occ.unit_name)
	# BATCH IC §2 — asked under the detonation's own frame, before its door: a blast his vow
	# refuses is booked and printed as what it landed. The feast below is paid off the blast
	# itself, not off its figure, and is untouched.
	var det_land := _landed(target, det_dmg)
	var det_died := target.take_tick_damage(det_dmg, "-%d RUIN" % det_land,
		Color(0.8, 0.3, 0.9))
	_stat("dmg_hero_" + occ.unit_name, det_land)
	_log("%s: Wrath of the Old Gods — Ruin detonates on %s for %s" % [
		occ.unit_name, target.unit_name,
		("%d shadow" % det_land) if det_land > 0 else "nothing (silenced by %s)" % _vow_name()], "#c060d0")
	for h in heroes.filter(func(he): return not he.dead and not he.is_companion):
		var rw_heal := maxi(int(round(occ.max_hp * 0.25)), 1)
		var rw_got: int = h.heal_amount(rw_heal, h != occ)
		h.float_text("+%d" % rw_got, Color(0.7, 0.4, 0.9))
		_stat_heal(occ, rw_got, h)
	_log("   → the heroes feast on the ruin (25%% of %s health each)" % \
		("the Occultist's" if occ.has_engine("old_gods") else "%s's" % occ.unit_name),
		"#b070d0")
	# Unraveling: the blast seeds Ruin in every OTHER enemy. One propagation
	# per detonation BY CONSTRUCTION: a seeded enemy only gets PRIMED here —
	# primed Ruin detonates at its bearer's own turn start, never inside
	# another detonation — so the chain can never recurse on a full field.
	if occ.unravel_ranks > 0:
		var unr_hit := 0
		for e in enemies:
			if _pickable(e) and e != target:
				_gain_ruin(e, occ.unravel_ranks)
				unr_hit += 1
		if unr_hit > 0:
			_log("   → Talent: Unraveling — the ruin seeps outward (+%d Ruin to %d others)" % [
				occ.unravel_ranks, unr_hit], "#b0a8e0")
	# The mark endures. It is NOT re-primed here: the next blast waits for the
	# next multiple of the threshold, which is what _gain_ruin's modulo decides.
	if not target.dead:
		_stamp_ruin_chip(target)
		var sr_left := target.status_stacks("ruin")
		_log("   → the mark endures — %s still bears %d Ruin" % [target.unit_name,
			sr_left], "#b070d0")
		# BATCH FC §2 — THE RUNE OF THE SHARED RUIN, AND IT SITS HERE BECAUSE
		# THIS IS THE ONE PLACE THE SURVIVORS ARE KNOWN. `sr_left` is the same
		# number the line above prints; a second site computing "what survived"
		# would be a second answer to one question, and the two would drift.
		#
		# **"THE STACKS THAT SURVIVE THE BLAST" IS THE PROJECT'S OWN IDIOM AND
		# IS NOT A CLAIM ABOUT DEATH.** AX §1's rule is that the mark is not
		# consumed by its own detonation, so on a living bearer the survivors ARE
		# the whole pile. A bearer the blast KILLS carries nothing at all —
		# `BattleUnit._die` clears every status — so this block is inside the
		# `not target.dead` arm by construction rather than by a second guard,
		# and a killing detonation moves nothing. That is reported, not assumed.
		#
		# **HALF, ROUNDED DOWN, AND THE MOVE IS A MOVE.** Integer division on a
		# meter that only holds integers; a rune rounding up would take the one
		# stack out of a mark of one. The bearer LOSES what the receiver gains,
		# which is the rune's cost — and it costs him no cadence: detonation
		# arms on a MULTIPLE of the threshold, so a pile halved from 20 to 10 is
		# still exactly one threshold away from its next blast.
		#
		# **THE TARGET IS THE ENEMY CARRYING THE MOST RUIN AND `_ruin_focus` IS
		# DELIBERATELY NOT REUSED.** That helper answers the BOT's question —
		# it returns an unbroken boss ahead of any mark at all — which is a
		# different question wearing the same words. Ties go to the first body in
		# field order, and an all-zero board still receives: feeding the
		# next-deepest mark is what makes a single deep mark cascade, and with
		# nothing else marked the deepest mark is the one this seeds.
		#
		# **IT CANNOT CHAIN INSIDE ITSELF, BY CONSTRUCTION AND NOT BY A CAP.**
		# The jump goes through `_gain_ruin`, so it arms the receiver's own
		# threshold, deepens its chip and books the AX depth reading exactly as a
		# directly-applied stack does — Unraveling's reason, ten lines up. But
		# `_gain_ruin` only ARMS: a primed mark detonates at its bearer's turn
		# start and never inside another detonation, so the cascade is one
		# detonation per bearer per turn and there is no loop to bound.
		# **AND A FED DETONATION DOES NOT FEED ONWARD, WHICH IS THE BOUND THE
		# BRIEF'S OWN QUESTION NAMES.** Measured before it was written: with the
		# jump unbounded, two marks seeded once and NEVER touched again produced
		# **80 detonations over 40 rounds** — the stacks slosh between two bodies,
		# every crossing re-arms the one it left, and the Occultist supplies
		# nothing at all. That is not a payoff, it is perpetual motion on a meter
		# with no ceiling. **THE BOUND IS A RULE AND NOT AN AMOUNT**: a mark the
		# Occultist primed HIMSELF jumps; a mark a jump primed detonates in full
		# and stops. **Chain length is exactly two, by construction** — the same
		# shape as Unraveling's one-propagation-per-detonation, and there is no
		# number in it to re-tune.
		if occ.rune_shared_ruin > 0 and sr_left > 0 and not sr_fed:
			var sr_share: int = sr_left / 2
			var sr_to: BattleUnit = null
			var sr_best := -1
			for sr_e in enemies:
				if not _pickable(sr_e) or sr_e == target:
					continue
				var sr_r: int = sr_e.status_stacks("ruin")
				if sr_r > sr_best:
					sr_best = sr_r
					sr_to = sr_e
			if sr_to == null:
				_log("   → the Shared Ruin finds no other body — %s keeps all %d" % [
					target.unit_name, sr_left], "#a070b0")
			elif sr_share <= 0:
				_log("   → the Shared Ruin has nothing to halve — %s keeps its %d" % [
					target.unit_name, sr_left], "#a070b0")
			else:
				target.set_ruin_stacks(sr_left - sr_share)
				_stamp_ruin_chip(target)
				_log("   → the Shared Ruin: %d of %s's %d stacks leap to %s (deepest at %d)" % [
					sr_share, target.unit_name, sr_left, sr_to.unit_name, sr_best],
					"#c060d0")
				# **THE FLAG IS SET ONLY IF THE JUMP ITSELF DID THE ARMING**, and
				# that is read across the call rather than assumed. A receiver
				# the jump merely DEEPENED keeps its own next detonation whole —
				# flagging it would quietly withhold the rune from a mark the
				# player went on to build by hand.
				var sr_armed := sr_to.has_status("ruin_primed")
				_gain_ruin(sr_to, sr_share)
				if not sr_armed and sr_to.has_status("ruin_primed"):
					sr_to.ruin_shared_in = true
	if det_died:
		_stat("enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % target.unit_name)
		_log("† %s dies" % target.unit_name, "#e05050")
	_dmg_frame(dr_was_src, dr_was_label, dr_was_name)


# BATCH BI §2 — THE ONE DOOR FAITH IS BOOKED THROUGH, on `_devout_heal`'s
# pattern: the TOTAL and the NAMED TERM are written by the same call, so the
# parts of the table can never disagree with its sum. The whole point of §2 is
# that releases sat at 0.4 a battle and nobody could say WHICH source was dry —
# Conviction's absorbs, the ground's drip, Communion or Sacred Covenant — and
# BC's lesson is that guessing at a term is how four batches missed.
# `n` is what the meter ACTUALLY took, computed by the caller as the difference
# across the assignment, so Zeal's doubling and the cap at five are already in it.
func _faith_gained(u: BattleUnit, n: int, source: String) -> void:
	if not sim or n <= 0:
		return
	_stat("faith_gained_total", float(n))
	_stat("faith_gained_" + source, float(n))
	# Whose meter it landed on, split the one way that matters: the Devout's own
	# Faith HOLDS and never releases (Batch BH §2), so Faith paid onto him buys
	# held value only and can never appear as a release. A table that mixed the
	# two would read as a healthy rate feeding a dry payout.
	if u == _living_devout():
		_stat("faith_gained_devout", float(n))


# BATCH CG §2 — `_raise_faith_peak` IS DELETED, NOT LEFT UNREACHABLE. It was
# ELEVATION's write and its only caller, and Elevation grants real Faith now, so
# NOTHING IN THE GAME RAISES `faith_peak` WITHOUT THE COUNT ANY MORE — the peak
# follows the count at the one ratchet in `_gain_faith`, which is the state BI §1
# shipped. A dead function that a later batch could re-arm is exactly the kind of
# thing this file deletes rather than keeps (BJ §1's rule), and its absence is
# pinned in test_batch_bi where its presence used to be.
#
# THE ONE SITE THAT LOWERS A PEAK IS NOW BLESSING OF THE FAITHFUL, at its own
# resolver, and it is named there.


# BATCH CE — MANTLE. Fired by `unit.barrier_broken_cb` when a barrier is
# EXHAUSTED AND REMOVED — never when Unyielding Aegis re-forms it, because a
# re-formed shield has not broken and the unit side decides that at its one
# site.
#
# THE HOP COUNT IS WHAT BOUNDS THE CHAIN, so there is deliberately NO
# re-entrancy lock here (CB's `_frostbind_mirroring` needed one because that
# recursion had no natural bound; this one strictly decrements and stops).
#
# IT PASSES TO THE LOWEST HEALTH FRACTION OTHER THAN THE BODY IT JUST LEFT.
# Excluding that body is load-bearing rather than tidy: the ally whose shield
# just broke is very often the lowest, so without it the mantle would bounce in
# place and cover one hero three times instead of finding the fight.
#
# A DEAD DEVOUT'S MANTLE FALLS. Every hop is a real Divine Shield and its
# riders are HIS talents read live, so there is nobody to grant the next one —
# the same rule `_covering_warden` and Conviction itself already follow.
func _on_barrier_broken(holder: BattleUnit, broke: Dictionary) -> void:
	_sanctified_ward(holder, broke)
	# BATCH HF — Detonating Ward's first door: the ward BREAKS.
	if holder.ward_det_armed:
		_ward_detonate(holder, "breaks")
	var hops := int(broke.get("mantle", 0))
	if hops <= 0:
		return
	var devout := _living_devout()
	if devout == null:
		_log("   → Mantle: it falls where it lies — its caster has fallen", "#909090")
		return
	var pick: BattleUnit = null
	for h in heroes:
		if h.dead or h.is_companion or h == holder:
			continue
		if pick == null or float(h.hp) / float(maxi(h.max_hp, 1)) \
				< float(pick.hp) / float(maxi(pick.max_hp, 1)):
			pick = h
	if pick == null:
		_log("   → Mantle: there is nobody left for it to pass to", "#909090")
		return
	var power := maxi(int(broke.get("original", 0)), 1)
	_grant_divine_shield(devout, pick, power)
	var next_stat: Dictionary = pick.get_status("barrier")
	if not next_stat.is_empty():
		next_stat["mantle"] = hops - 1
	pick.float_text("MANTLE", Color(0.95, 0.88, 0.60))
	_log("   → Mantle: the broken shield passes from %s to %s (%d pass(es) left)" % [
		holder.unit_name, pick.unit_name, hops - 1], "#c8b880")


# BATCH LV — SANCTIFIED WARD (Cleric): AN ENEMY's ATTACK THAT BREAKS A WARD ON A HERO IS ANSWERED WITH HALF THE WARD's FULL
# VALUE, in holy damage. A ward is a `barrier` — Nexus Ward, a Divine Shield, a Mantle, Overflowing Grace's — whoever laid it;
# it is asked once for each ward broken, so an area blow through several pays several times. The blow is `_resolve`'s
# (`_blow_by`), so a tick that wears a ward out answers nobody. Its frame is the Cleric's while it lands, as Detonating
# Ward's is the Mage's; the enemy's holy resistance is read and its armor is not (that rune's precedent).
func _sanctified_ward(holder: BattleUnit, broke: Dictionary) -> void:
	var foe := _blow_by
	if foe == null or not is_instance_valid(foe) or foe.is_hero or foe.dead or not holder.is_hero \
			or holder.is_companion or not _mech_builds.has("ward"):
		return
	var sw_h := _living_hero_with("rune_sanctified_ward")
	var full := int(broke.get("ward_full", 0))
	if sw_h == null or full <= 0 or sw_h.rune_vow_of_silence > 0.0:  # it sits out beside the vow (`Runes.CANCELLED_BY`)
		return
	var amt := int(round(full * 0.01 * sw_h.rune_sanctified_ward * (1.0 - float(foe.resists.get("holy", 0.0)))))
	if amt <= 0:
		return
	var was_src := _dmg_src
	var was_label := _dmg_label
	var was_name := _dmg_src_name
	_dmg_frame(sw_h, Runes.display_name(Runes.config("sanctified_ward")), sw_h.unit_name)
	var land := _rootbound_precut(foe, amt)  # KE §1 — cut before this site prints and books
	var res: Dictionary = foe.take_hit(land, 0)
	_stat("dmg_hero_" + _contrib_name(sw_h), land)
	foe.float_text("-%d Ward" % land, Color(0.95, 0.88, 0.60))
	_log("   → Rune: Sanctified Ward — %s breaks %s's ward (%d) and takes %d holy damage" % [
		foe.unit_name, holder.unit_name, full, land], "#e8d890")
	if res["died"]:
		_stat("enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % foe.unit_name)
		_log("† %s dies" % foe.unit_name, "#e05050")
		_on_enemy_death(foe)
	_dmg_frame(was_src, was_label, was_name)


# BATCH HF — DETONATING WARD: WHEN THE WARD BREAKS OR ENDS, IT DEALS THE DAMAGE IT
# ABSORBED TO EVERY ENEMY. Armed at Nexus Ward's cast; `unit.take_hit` books every
# absorb while armed (the barrier is one pool, so whatever shares it — an
# Abundance shield, a Divine Shield the ward was cast over — is the ward too).
# **THE TWO DOORS THE BRIEF NAMES AND NO THIRD**: a break (`barrier_broken_cb`,
# the Mantle's door, called from inside the blow that broke it — so the blast
# lands mid-blow, exactly where Mirror Guard's return already does) and an end
# (`status_expired_cb`, at his turn's tick). A barrier stripped some other way, or
# a ward on a Mage who falls, pays nothing, and the next cast starts the count
# over. **THE NUMBER IS THE NUMBER**: what it absorbed, to each living enemy, as a
# flat blow — no armor and no resistance, because either would make it less than
# the damage it ate. The frame is his while it lands and the blow's own after.
func _ward_detonate(holder: BattleUnit, how: String) -> void:
	var wd_total := holder.ward_det_absorbed
	holder.ward_det_armed = false
	holder.ward_det_absorbed = 0
	if holder.dead or holder.rune_detonating_ward <= 0.0:
		return
	var wd_amt := int(round(wd_total * holder.rune_detonating_ward))
	if wd_amt <= 0:
		_log("   → Rune: Detonating Ward — the ward %s having absorbed nothing" % how,
			"#909090")
		return
	var wd_was_src: BattleUnit = _dmg_src
	var wd_was_label := _dmg_label
	var wd_was_name := _dmg_src_name
	var wd_hit: Array = []
	for wd_e in enemies.duplicate():
		if not _pickable(wd_e):
			continue
		_dmg_frame(holder, "Detonating Ward")
		var wd_each := _rootbound_precut(wd_e, wd_amt)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var wd_res: Dictionary = wd_e.take_hit(wd_each, 0)
		wd_e.float_text("-%d Ward" % wd_each, Color(0.40, 0.85, 0.95))
		_stat("dmg_hero_" + _contrib_name(holder), wd_each)
		wd_hit.append(wd_e.unit_name)
		if wd_res["died"]:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % wd_e.unit_name)
			_log("† %s dies" % wd_e.unit_name, "#e05050")
			_on_enemy_death(wd_e)
	_dmg_frame(wd_was_src, wd_was_label, wd_was_name)
	if not wd_hit.is_empty():
		_log("   → Rune: Detonating Ward — %s's ward %s and deals the %d it absorbed to every enemy (%s)" % [
			holder.unit_name, how, wd_amt, ", ".join(wd_hit)], "#8fc8e0")


# Conviction: a mitigated hit steels the struck ally. At the threshold the
# ally is healed (Blessed are the Faithful deepens it), the COUNT resets — the
# peak does not (Batch BI §1) — the Devout sips Mana, and Communion may spread
# the fervor.
#
# BATCH BI §2 — EVERY CALLER NAMES ITS SOURCE, and the parameter has no default
# on purpose: the decomposition is the batch's deliverable and a source that
# defaults is a source that silently lands in the wrong bucket the next time
# somebody adds a Faith generator. Four sources were named in the brief
# (absorbs, the ground's drip, Communion, Sacred Covenant) and TWO MORE EXIST IN
# THE CODE and are printed beside them rather than folded away: Binding Oath's
# stack to the Devout and the Rune of the Binding Oath's opening grant. Printing
# four while six are counted would break the one property that makes the table
# trustworthy — the parts summing to the total.
func _gain_faith(u: BattleUnit, n: int, source: String) -> void:
	var devout := _living_devout()
	if devout == null or u.dead or u.is_companion or not u.is_hero:
		return
	# Blessing of Zeal: the kindled build Faith twice as fast.
	if u.has_status("zeal"):
		n *= 2
	# BATCH BH §2 — THE DEVOUT'S OWN FAITH HOLDS AT THE CAP AND NEVER RELEASES.
	# His stacks pay him the mitigation and the damage exactly as they pay
	# everyone else (both read sites test `is_hero`, and always have), but the
	# release below is an ALLY'S. A RELEASING DEVOUT PUTS THE FREQUENCY LOOP
	# STRAIGHT BACK — his release heals, grows the principal and rolls Communion,
	# which feeds further releases — and he has been doing exactly that since
	# Batch AW §2 put the Faith drip in the base kit, because nothing here ever
	# excluded him. THE BRIEF SAID HE "HAS NO METER OF HIS OWN ANYWHERE IN HIS
	# KIT"; he has had one for six batches, and it released. Closing that is part
	# of §2's job rather than a side effect of Binding Oath.
	#
	# ONE BRANCH, so there is one answer to "can this unit release".
	var own := u == devout
	var f_was := u.faith_stacks
	# BATCH FK — FORBEARANCE (named at HN §2) moves the release THRESHOLD, and
	# `FAITH_RELEASE` is both the cap and the threshold, so it moves both — an
	# ally who cannot hold the one more stack cannot release on it. It is read off
	# the DEVOUT, never off the ally: the release is his engine, and reading it
	# off the wearer's own field would mean the rune worked only when the Devout
	# happened to be the ally being kindled.
	#
	# **THE PEAK IS WHAT PAYS, AND THE PEAK NEVER FALLS**, so the one more stack is
	# permanently more mitigation and more damage on that ally for the rest of
	# the battle — not merely a later release. That is the rune's real weight
	# and it is why the heal arrives less often rather than more.
	var f_release := FAITH_RELEASE + devout.rune_fourth_stack
	u.faith_stacks = mini(u.faith_stacks + n, f_release)
	# BATCH BI §1 — THE PEAK RATCHETS HERE AND NOWHERE ELSE. It is raised from
	# the count immediately after the count moves, so there is exactly one line
	# in the file where the two can disagree and it is this one.
	u.faith_peak = maxi(u.faith_peak, u.faith_stacks)
	# BATCH BI §2 — THE SOURCE TABLE, banked as WHAT WAS ACTUALLY GAINED rather
	# than what was asked for: Zeal doubles `n` above and the cap at five throws
	# the remainder away, so crediting `n` would print a table that adds up to
	# more Faith than the meter ever held. Total and term are written by the SAME
	# call, the `_devout_heal` pattern, so the parts can never disagree with the
	# sum — which is the property §5 asserts.
	_faith_gained(u, u.faith_stacks - f_was, source)
	if own or u.faith_stacks < f_release:
		_refresh_faith_chip(u, devout)
		return
	# The threshold stack: an ALLY releases, always to zero.
	#
	# BATCH BG §2 took Apostle off this branch (the capstone no longer changes
	# what a release consumes). BATCH BH §2 TOOK BINDING OATH'S REMNANT, WHICH
	# WAS THE LAST THING LEFT ON IT AND WAS A FREQUENCY MULTIPLIER IN DISGUISE:
	# keeping 3 of 5 meant the NEXT release cost two stacks rather than five, so
	# "you keep some" bought releases per battle. §2's whole subject is that this
	# lane had three such multipliers; Communion is the one that stays.
	#
	# BATCH BI §1 — THE COUNT RESETS, THE PEAK DOES NOT, AND THE CHIP STAYS UP.
	# This line is the whole point of the batch: the release no longer erases the
	# held benefit it just spent, so the lane's two axes stop being one meter
	# pulled in opposite directions. The chip is REFRESHED rather than removed
	# (it used to be removed here) because a live benefit with no chip is a lie
	# on the bar — see `_refresh_faith_chip`.
	u.faith_stacks = 0
	_refresh_faith_chip(u, devout)
	var f_heal := maxi(int(round(u.max_hp * (FAITH_RELEASE_HEAL + 0.01 * (devout.faithful_step
		+ devout.rune_faithful_step)))), 1)
	var f_got: int = u.heal_amount(f_heal, u != devout)
	u.float_text("FAITH +%d" % f_got, Color(0.98, 0.85, 0.45))
	# BATCH BC §1 — THE TWO NUMBERS THE WHOLE DECOMPOSITION TURNS ON, banked
	# here because this IS the release: how OFTEN Faith pays out, and how much
	# THE PAYOUT ITSELF is worth, separated from every other heal he does. The
	# shape of the answer matters more than either figure — a row that is large
	# because it pays a lot per release and a row that is large because it
	# releases a great many times want opposite repairs, and two batches have
	# now guessed without being able to tell them apart.
	_stat("faith_releases")
	_sig("conviction")  # BJ §3a: a release IS the Devout's signature moment
	_devout_heal(devout, f_got, "release", u)
	var d_mana := maxi(int(round(devout.max_resource * FAITH_RELEASE_MANA)), 1)
	devout.resource = mini(devout.resource + d_mana, devout.max_resource)
	devout.refresh_bars()
	_log("   → Conviction: %s's Faith overflows — healed %d; %s recovers %d Mana" % [
		u.unit_name, f_got, devout.unit_name, d_mana], "#e8c860")
	# Batch AW §1 — THE THIRD CLAUSE: the returns increase the principal. He
	# lends out his own bulk and collects a dividend on every release.
	# BATCH AY §9: A RELEASE THAT CONSUMED NO STACKS PAYS HALF.
	#
	# BATCH BG §2 made the half branch unreachable and BATCH BH §2 makes it
	# unreachable TWICE OVER: Apostle was the only thing that ever parked an ally
	# at five, and Binding Oath's remnant — the last writer of a non-zero `keep`
	# — is deleted, so a release now always consumes every stack. The argument and
	# the rule STAY inside `_conviction_growth`, where test_batch_ay drives them
	# directly; the docs do not claim it happens.
	_conviction_growth(devout, true)
	# BATCH BH §2 — BINDING OATH PAYS THE DEVOUT HIMSELF NOW. An ally's release
	# swears him a stack of his own, which HOLDS (the branch at the top of this
	# function) and pays him the same mitigation and damage it pays them. It costs
	# the lane nothing in frequency: his stacks never release, so this adds a
	# payer rather than another payout.
	if devout.oath_faith > 0 and not own:
		_log("   → Talent: Binding Oath — %s takes the oath upon himself (+%d Faith)" % [
			devout.unit_name, devout.oath_faith], "#b0a8e0")
		_gain_faith(devout, devout.oath_faith, "oath")
	# Communion: fervor spreads to allies who are STILL BUILDING it (the chance
	# scales with their own Faith).
	#
	# BATCH BF §2 — AN ALLY AT FIVE IS NOT BUILDING, HE IS AT THE PAYOUT, AND
	# COMMUNION NO LONGER ROLLS FOR HIM. This attacked the COUPLING rather than
	# the output: the roll reads the recipient's CURRENT stacks, and Apostle
	# parked allies at 5, so parked allies rolled 75% (BE measured it) and every
	# advance on one was itself a release. THE CONDITION IS NOT WRITTEN FOR
	# APOSTLE and does not name it — it does not care WHICH node parks an ally,
	# which is why it survives BG unchanged.
	#
	# `faith_stacks` is capped at `FAITH_RELEASE` above and an ALLY who reaches it
	# releases on the spot, so with Apostle off the release axis (Batch BG §2) and
	# Binding Oath's remnant deleted (Batch BH §2) nothing parks an ally at the cap
	# and the condition is dormant for allies in every shipped build. THE GUARD
	# STAYS, and BH gave it a second job: THE DEVOUT'S OWN FAITH HOLDS AT THE CAP, so he
	# is a hero this loop really does skip. That is correct — a roll spent on a
	# meter that never releases buys nothing — and it is why the guard reads
	# "still building" rather than naming any node.
	#
	# THE CLIFF IS REAL AND STATED IN THE TOOLTIP: 60% at four stacks, 0% at
	# five. BG'S RE-SPEC INVERTS THE SMELL BF RECORDED rather than reducing it
	# — Communion wants allies below five and Apostle now wants them carrying
	# stacks, so both nodes pull toward the same 1-4 band instead of cancelling.
	if devout.communion_ranks > 0 and not _communion_chain:
		_communion_chain = true
		for h in heroes:
			if h == u or h.dead or h.is_companion or h.faith_stacks <= 0 \
					or h.faith_stacks >= f_release:
				continue
			if randf() < 0.01 * devout.communion_ranks * h.faith_stacks:
				_log("   → Talent: Communion — %s's fervor spreads to %s" % [
					u.unit_name, h.unit_name], "#b0a8e0")
				_gain_faith(h, 1, "communion")
		_communion_chain = false


func _conviction_growth(devout: BattleUnit, consumed := true) -> void:
	if devout.conviction_base_hp <= 0:
		devout.conviction_base_hp = devout.max_hp - devout.conviction_hp_gained
	var pct := CONVICTION_GROWTH_PCT
	if not consumed:
		pct *= CONVICTION_NO_CONSUME_SHARE
	var step := maxi(int(round(devout.conviction_base_hp * pct)), 1)
	devout.max_hp += step
	devout.conviction_hp_gained += step
	var grow_got: int = devout.heal_amount(step)
	devout.float_text("+%d MAX" % step, Color(0.98, 0.85, 0.45))
	devout.refresh_bars()
	_devout_heal(devout, grow_got, "growth", devout)
	_log("   → Conviction: the principal grows — %s's maximum health rises %d (now %d)%s" % [
		devout.unit_name, step, devout.max_hp,
		"" if consumed else " (half — the Faith was never spent)"], "#e8c860")


# BATCH AW §2 — THE HOLY GROUND IS A FAITH SOURCE IN THE BASE KIT, and this is
# the whole of it. Faith had ONE real source and it sat on a 2-turn cooldown:
# one shield, one target, while Conviction's description promised a party-wide
# system. Fervor's effect MOVED HERE — every ally gains 1 Faith at the start of
# their turn while Consecrated Ground holds, WITH NO NODE REQUIRED — and the
# Fervor DEEPENED it (2 per ally per turn) from Batch AW until Batch BH §2.
#
# BATCH BH §2 — THE DRIP IS BACK TO A FLAT 1 AND FERVOR NO LONGER TOUCHES IT.
# A bigger drip is a release-frequency multiplier, which is the term §2 exists
# to take out of this lane; Fervor moved onto the HELD half instead (it doubles
# what a stack standing on the ground is worth — see `_faith_stack_mult`). The
# base drip is Batch AW §2's and is unchanged: every ally, 1 Faith, no node.
#
# It is its own function rather than an inline block because the turn-start
# upkeep lives inside `_run_battle`, which cannot be driven headlessly (the AR
# trap: awaiting a turn awaits an ability pick that never arrives). A clause
# with a real gate in it has to be reachable by a test, or the negative control
# "the ground still drips" can only ever be a grep.
func _ground_faith_tick(u: BattleUnit) -> void:
	if not u.is_hero or u.is_companion or u.dead:
		return
	# The ground gate MOVED BELOW the Devout lookup in Batch BI §2 so the
	# denominator could be banked between the two. Same outcomes either way —
	# both are pure reads — but the order is now load-bearing for the report.
	var devout := _living_devout()
	if devout == null:
		return
	# BATCH BI §2 — THE GROUND'S DENOMINATOR, banked at the only site that knows
	# it. `faith_ground_turns` counts hero turn-starts on the ground and
	# `faith_hero_turns` counts hero turn-starts full stop, so the report can say
	# what share of the fight the ground was actually up — the number behind the
	# batch's own guess that a 3-turn cooldown against a 2-turn duration puts it
	# at two thirds at best. Both are banked BEFORE the ground gate below, or the
	# denominator would be the numerator.
	_stat("faith_hero_turns")
	if not u.has_status("cons_ground"):
		return
	_stat("faith_ground_turns")
	_log("   → Consecrated Ground kindles %s (+%d Faith)%s" % [
		u.unit_name, FAITH_PER_GROUND_TURN,
		" — and his Faith is worth double here (Fervor)" \
			if devout.fervor > 0 else ""], "#c8b880")
	_gain_faith(u, FAITH_PER_GROUND_TURN, "ground")


# BATCH BQ — CONSECRATION's drip: 5% of a hero's OWN maximum at the start of
# each of their turns while the blessing holds. ITS OWN FUNCTION for the AR
# reason (`_run_battle` cannot be driven headlessly, so a clause inside its loop
# has no reachable negative control), and it books the heal to the CLERIC who
# cast it off the status's `src_name` — the same rule Renewal's tick follows.
func _consecration_tick(u: BattleUnit) -> void:
	if u.dead or not u.has_status("consecration"):
		return
	var cn_src := String(u.get_status("consecration").get("src_name", ""))
	var cn_pct := CONSECRATION_PCT
	# BATCH HF — VOW OF SILENCE reaches the drip. The drip is 5% of the
	# RECIPIENT's maximum and never read `_healing_done_mult`, so the vow's term is
	# asked here off the Cleric the ground is booked to; nothing else of his is.
	var cn_cleric := _hero_named(cn_src)
	if cn_cleric != null and cn_cleric.rune_vow_of_silence > 0.0:
		cn_pct *= 1.0 + cn_cleric.rune_vow_of_silence
	var cn_amt := maxi(int(round(u.max_hp * cn_pct)), 1)
	var cn_got := u.heal_amount(cn_amt, true)
	if cn_got <= 0:
		return
	u.float_text("+%d" % cn_got, Color(0.95, 0.88, 0.60))
	_stat_heal(cn_src, cn_got, u)
	_log("%s regains %d on consecrated ground" % [u.unit_name, cn_got], "#c8b880")


# BATCH HF — BURNING GROUND: CONSECRATION ALSO BURNS EVERY ENEMY, EACH TURN IT
# LASTS. **"Each turn it lasts" is the CASTER's**: the blessing is four turns on
# every hero he laid it on, and his own copy counts down on his own turns, so the
# ground burns once at the start of each of HIS turns while HIS copy holds — four
# burns a cast, the four heals his own body takes — rather than once per hero's
# turn, which would be sixteen. It ticks beside the drip and above
# `tick_statuses`, for the drip's reason (a four-turn blessing is read four
# times). **THE BURN IS 5% OF HIS MAXIMUM HEALTH — PROPOSED, NOT RULED**: the
# drip's own 5%, measured off the caster where the heal is measured off each
# recipient, carried in the rune's payload so a ruling moves data and not code.
# Holy, so an enemy's holy resistance takes its share, and a tick, so no armor —
# the drip's school and a DoT's rule. A dead Cleric's ground still heals and no
# longer burns: nothing starts his turn.
# **AND IT SITS OUT BESIDE VOW OF SILENCE** (HF §5): the vow forbids every point of
# damage he deals, this is all this rune does, and the tell says so
# (`Runes.CANCELLED_BY`); it does not even try, so the log is not a column of
# zeroes.
func _burning_ground_tick(u: BattleUnit) -> void:
	if u.dead or not u.is_hero or u.is_companion or u.rune_burning_ground <= 0.0 \
			or u.rune_vow_of_silence > 0.0 or not u.has_status("consecration") \
			or String(u.get_status("consecration").get("src_name", "")) != u.unit_name:
		return
	var bg_base := u.max_hp * u.rune_burning_ground
	var bg_hit: Array = []
	for bg_e in enemies.duplicate():
		if not _pickable(bg_e):
			continue
		var bg_amt := maxi(int(round(bg_base
			* (1.0 - float(bg_e.resists.get("holy", 0.0))))), 1)
		_dmg_frame(u, "Burning Ground")
		bg_amt = _rootbound_precut(bg_e, bg_amt)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var bg_died: bool = bg_e.take_tick_damage(bg_amt, "-%d Burning Ground" % bg_amt,
			Color(0.95, 0.80, 0.45))
		if not bg_e.is_hero:
			_stat("dmg_hero_" + _contrib_name(u), bg_amt)
		bg_hit.append("%s %d" % [bg_e.unit_name, bg_amt])
		if bg_died:
			_stat("enemy_deaths")
			_message("%s falls!" % bg_e.unit_name)
			_log("† %s dies" % bg_e.unit_name, "#e05050")
			_on_enemy_death(bg_e)
	if not bg_hit.is_empty():
		_log("Burning Ground: the consecrated ground burns — %s" % \
			", ".join(bg_hit), "#e8c070")


# BATCH HF — RETURNED BURDEN: EVERY HARMFUL EFFECT UNBURDEN REMOVES IS CAST ONTO AN
# ENEMY. **WHICH ENEMY: THE ONE THAT APPLIED IT, WHILE IT STILL STANDS** — the
# rune's own word is *returned*, and a burden returned goes back to whoever laid
# it, which also makes the card an answer to the enemy doing the laying. The
# applier is the name `_apply_status` stamped on the status (`src_name`, DI's
# rule), matched to a living enemy of that name — so where two of one kind stand,
# the first of that name on the field takes it, since instances of a kind share
# a name. **OTHERWISE ANOTHER, AT RANDOM**: the applier has fallen, or the effect
# carries no applier (a bargain's, a modifier's — 104 applications pass no
# `src`), or a hero laid it; nothing says which other enemy, so none is preferred.
# **EACH GOES AS IT STOOD** — its turns left, its power, its tick, every stack —
# through `_apply_status` with the Cleric as its source, so a boss still refuses
# a stun until Broken (CR §1), Hallowed still refuses, and a tick of it is now
# his (under Vow of Silence, a tick that deals nothing). BATCH KS — BUT A FREEZE GOES BACK
# FOR ONE TURN AT MOST (`ORDINARY_FREEZE_TURNS`): an Entombed hero's freeze reads -1.
func _return_burden(cleric: BattleUnit, from: BattleUnit, taken: Array) -> void:
	var rb_sent: Array = []
	# BATCH HS §2 — A COMPOSITION GOES BACK AS ITS INGREDIENTS, each to whoever laid
	# it, and they meet again at the status door only if they land on one body: a
	# Rupture lifted is a Burn and a Chilled lifted, as the unmerged chips would be.
	for eff in BattleUnit.flatten_statuses(taken):
		var rb: Dictionary = eff
		var rb_id := String(rb.get("id", ""))
		if not STATUS_INFO.has(rb_id):
			continue
		var rb_to: BattleUnit = null
		var rb_src := String(rb.get("src_name", ""))
		if rb_src != "":
			for rb_e in enemies:
				if _pickable(rb_e) and rb_e.unit_name == rb_src:
					rb_to = rb_e
					break
		if rb_to == null:
			var rb_live: Array = enemies.filter(func(e): return _pickable(e))
			if rb_live.is_empty():
				break
			rb_to = rb_live.pick_random()
		var rb_turns := int(rb.get("turns", 1))
		if rb_turns == 0:
			rb_turns = 1
		# BATCH KS §1 — A FREEZE GOES BACK AS AN ORDINARY ONE: an Entombed hero's freeze reads until cleansed, and sent back
		# whole it would freeze a Broken boss for the rest of the fight (Downwind's copy is always `ORDINARY_FREEZE_TURNS` too).
		if rb_id == "frozen" and rb_turns < 0:
			rb_turns = ORDINARY_FREEZE_TURNS
		for _rb_s in maxi(int(rb.get("stacks", 1)), 1):
			_apply_status(rb_to, rb_id, rb_turns, int(rb.get("power", 0)),
				int(rb.get("tick", 0)), cleric)
		rb_sent.append("%s to %s" % [String(STATUS_INFO[rb_id][0]), rb_to.unit_name])
	if not rb_sent.is_empty():
		_log("   → Rune: Returned Burden — what %s carried goes back: %s" % [
			from.unit_name, ", ".join(rb_sent)], "#70d878")


func _on_shield_absorbed(holder: BattleUnit) -> void:
	# The absorb denominator: how many hits the shields actually soaked. Faith
	# from absorbs divided by this is the effective rate, and without it the
	# per-source table cannot say whether a small number means a weak source or
	# a rare one.
	_stat("faith_absorb_hits")
	# BATCH FK — TWO RUNES MEET AT THIS LINE AND THEY PULL OPPOSITE WAYS, which
	# is the point. THE DEEP ABSORB adds to what an absorb is worth; THE BARE
	# ALTAR doubles the whole rate and pays for it at the shield's own size.
	# Both are read off the DEVOUT rather than off the holder — the shield is
	# his work and the ally is only where it landed, which is the same reading
	# `_gain_faith`'s own `_living_devout()` lookup already takes.
	var da_devout := _living_devout()
	var da_n := FAITH_PER_ABSORB
	if da_devout != null:
		da_n += da_devout.rune_deep_absorb
		if da_devout.rune_bare_altar > 0:
			da_n *= 2
	_gain_faith(holder, da_n, "absorb")


# Sacred Covenant: a Divine Shield that saved a life rewards its holder.
func _on_lethal_saved(saved: BattleUnit) -> void:
	var devout := _living_devout()
	if devout == null or devout.covenant_heal <= 0:
		return
	var cov_heal := maxi(int(round(saved.max_hp * 0.01 * devout.covenant_heal)), 1)
	var cov_got: int = saved.heal_amount(cov_heal, saved != devout)
	saved.float_text("+%d" % cov_got, Color(0.95, 0.9, 0.6))
	_devout_heal(devout, cov_got, "covenant", saved)
	_log("   → Talent: Sacred Covenant — the shield held the line; %s heals %d and keeps the Faith" % [
		saved.unit_name, cov_got], "#b0a8e0")
	_gain_faith(saved, maxi(devout.covenant_faith, 1), "covenant")


# Mercy (Holy passive): an ally's brush with death steels the healer.
# Fired by unit.below_half_cb whenever a party member crosses below 50%
# (Guardian Angel widens the window to 65%). THE GENERATOR ITSELF IS
# UNTOUCHED BY BATCH AV — only the dead end at the ceiling is closed: Grace
# turns the stack she cannot hold into healing for the ally who earned it.
# BATCH FK — THE RUNE OF THE MARTYR'S ACCRUAL. Its cost (nobody but himself may
# heal him) is in `heal_amount`, at the top of the heal pipeline with the other
# absolute refusals; this is the upside, and the two are deliberately in
# different files because they are different mechanisms — one is a rule about
# healing and one is a resource event.
#
# **THE STACK IS HIS OWN, not the party's**, which is what separates it from
# Mercy's ordinary accrual: the passive pays when an ALLY falls, and this pays
# when HE is struck. A Holy Cleric holding the rune has two feeders for one bar.
func _on_martyr_struck(h: BattleUnit) -> void:
	if h.rune_martyr <= 0 or h.dead or h.is_companion or not h.is_hero:
		return
	if h.second_resource_name != "Mercy" or h.second_resource >= h.second_max:
		return
	h.second_resource += 1
	h.float_text("+1 Mercy", Color(0.95, 0.8, 0.3))
	h.refresh_bars()
	_log("   → Rune: the Martyr — the wound is its own offering (+1 Mercy)", "#e8c860")


func _on_hero_below_half(low_ally: BattleUnit) -> void:
	for h in heroes:
		if h.dead or h.second_resource_name != "Mercy":
			continue
		# BATCH CE — DIVINE PRESENCE'S WATCH IS BROKEN HERE, AND THIS IS THE ONLY
		# SITE THAT CAN BREAK IT, because this is the only site that knows an
		# ally crossed the window. The flag rides the STATUS rather than a field
		# on her, so it dies with the watch and costs no unit-side state.
		#
		# IT BREAKS WHETHER OR NOT A STACK LANDED — a fall at the cap pays her
		# nothing (or pays Alms below), and the rule the card is sold on is "a
		# fall pays the passive instead", not "a fall pays her". Reading the cap
		# here would make the two cards double up on exactly the turns Alms was
		# authored to cover.
		var mt: Dictionary = h.get_status("divine_presence")
		if not mt.is_empty():
			mt["broken"] = true
		if h.second_resource < h.second_max:
			h.second_resource += 1
			h.float_text("+1 Mercy", Color(0.95, 0.8, 0.3))
			h.refresh_bars()
			_log("   → Mercy: %s steels themselves (%s falls below half health)" % [
				h.unit_name, low_ally.unit_name], "#e8c860")
		else:
			_grace_spill(h, low_ally)
			_alms_spill(h, low_ally)


# BATCH FK — THE RUNE OF THE LAST WORD. The latch is the unit's (it is a
# property of HIS bar, and re-arming it is a property of HIS heal), so this
# handler owns only the turn order.
func _on_last_word(u: BattleUnit) -> void:
	if u.rune_last_word <= 0:
		return
	_grant_free_action(u, "LAST WORD", "Rune: the Last Word — cornered, he swings first")


# BATCH FK — THE RUNE OF THE VIGIL. The Mercy line crossed UPWARD, which is
# `_on_hero_below_half`'s exact mirror and is written beside it for that reason.
# **THE STACK IS THE CLERIC'S AND THE CROSSING IS THE ALLY'S**, so this walks
# the party for a holder rather than paying the unit that crossed — the same
# shape the downward handler already has, and the reason the rune reads
# `second_resource_name == "Mercy"` rather than the shared `second_resource`
# field: that field is also Resonance and Focus.
func _on_hero_healed_above_half(risen: BattleUnit) -> void:
	for h in heroes:
		if h.dead or h.is_companion or h.rune_vigil <= 0:
			continue
		if h.second_resource_name != "Mercy":
			continue
		if h.second_resource >= h.second_max:
			continue
		h.second_resource += 1
		h.float_text("+1 Mercy", Color(0.95, 0.8, 0.3))
		h.refresh_bars()
		_log("   → Rune: the Vigil — %s is pulled back over the line, and %s takes heart" % [
			risen.unit_name, h.unit_name], "#e8c860")


# Mercy: arms and pays the Empower surcharge (+1 stack) for a supporting
# cast. Empowered casts forgo their perfect bonus by design.
func _consume_empower(attacker: BattleUnit, ab: Ability) -> bool:
	if not empower_armed:
		return false
	empower_armed = false
	if ab.special not in ["holy_heal", "renewal", "hymn", "resurrection", "divine_plea"]:
		return false
	if attacker.second_resource_name != "Mercy":
		return false
	# Avatar of Mercy makes Empower unconditional — no stack even needed.
	if attacker.second_resource < 1 and attacker.avatar_of_mercy <= 0:
		return false
	# The no-cost checks are either/or — never a double refund: Avatar of
	# Mercy (unconditional) supersedes Ardor (held-Mercy threshold), and
	# Sanctified only rolls when a stack would actually be spent.
	# BATCH AV: Avatar of Mercy now GRANTS a stack instead of merely waiving
	# one, so an Empowered cast pays for itself and then some — the payoff for
	# a whole lane spent on the resource. Ardor's threshold is the counter
	# ITSELF now (3), not 5-minus-a-rank.
	if attacker.avatar_of_mercy > 0:
		if attacker.second_resource < attacker.second_max:
			attacker.second_resource += 1
			attacker.float_text("+1 Mercy", Color(0.95, 0.8, 0.3))
		_log("   → Capstone: Avatar of Mercy — the Empowerment costs nothing and GRANTS a stack (%d/%d)" % [
			attacker.second_resource, attacker.second_max], "#b0a8e0")
	elif attacker.ardor_at > 0 and attacker.second_resource >= attacker.ardor_at:
		attacker.float_text("Mercy preserved", Color(0.95, 0.8, 0.3))
		_log("   → Talent: Ardor — held Mercy carries the Empowerment; no stack is consumed", "#b0a8e0")
	# Sanctified (talent): the surcharge can be refunded too.
	elif _sanctified_refund(attacker):
		_log("   → Talent: Sanctified — the Empowerment costs nothing", "#b0a8e0")
	else:
		attacker.second_resource -= 1
	attacker.refresh_bars()
	attacker.float_text("EMPOWERED", Color(0.95, 0.8, 0.3))
	_log("   → %s spends 1 Mercy to Empower the cast" % attacker.unit_name, "#e8c860")
	return true


func _emberkeep_holder() -> BattleUnit:
	for h in heroes:
		if not h.dead and not h.is_companion and h.has_status("emberkeep"):
			return h
	return null


# BATCH HW §3 — WHETHER `src` PAYS THIN BLOOD'S PRICE: the rune worn and Trapper equipped
# (GW §3: no engine, no cost and no payout — the barb's own predicate). THE ONE ANSWER: the
# status door and `_apply_poison` both ask it.
func _thin_blood_price(src: BattleUnit) -> bool:
	return src != null and src.rune_thin_blood > 0 and src.has_engine("trapper")


# EVERY SURVIVALIST POISON FLOWS THROUGH HERE, and since Batch BA the Venom
# lane's nodes hang a DIFFERENT AFFLICTION off it rather than more of the same:
# Potent Toxins deepens the tick, Distillate stacks it AND Exposes, Slow Acting
# halves-and-doubles (sticky) AND Slows, Perfected Toxin makes it permanent and
# uncleansable. His passive pays for BREADTH, so the lane named for his
# signature damage now feeds it instead of fighting it.
# **NOT EVERY ONE, FOUND AT HW §3**: Trapper's plain barb and Explosive Shot lay
# theirs at the status door with a tick of their own and never come here — the
# Venom lane does not ride them, and Thin Blood's price meets them at the door.
#
# `full` is stamped on the status so Creeping Death knows what "full duration"
# means without a second constant; a permanent poison (turns < 0) has no
# duration to refresh and simply ignores it.
func _apply_poison(src: BattleUnit, victim: BattleUnit, turns: int) -> void:
	if victim == null or victim.dead:
		return
	var tick := maxi(int(round(0.03 * src.attack)), 1) + src.potent_ranks \
		+ src.rune_potent_ranks
	# BATCH FK — THE RUNE OF THIN BLOOD'S PRICE. His Poison deals NO damage: the
	# affliction still lands, still counts toward Trapper's breadth, still feeds
	# Cull, Harvest, Vulture and every carrier — it simply stops biting. That is
	# the trade the rune names, and it is written as the TICK going to zero
	# rather than as the status not being applied, because the whole upside
	# (a barb on EVERY strike) is worthless if the barbs are not really there.
	#
	# **ZERO, NOT ONE.** The `maxi(..., 1)` floor above is what keeps an ordinary
	# poison from rounding away to nothing on a small Attack; overriding it after
	# the fact is the only way to say "no damage" without teaching that floor an
	# exception it would carry for every other caster.
	#
	# **BATCH GW §3 — AND IT IS GATED ON THE ENGINE, BECAUSE THE PAYOUT IS.**
	# The barb this price buys is read at `_resolve`'s counter-hit behind
	# `strike_target.has_engine("trapper")`, so a Survivalist who unequipped
	# Trapper kept the dead poison and bought nothing with it — GV §3b drove it:
	# a poison he lays ticked for 0 with the rune worn and 3 without it, on a
	# board where the engine was merely owned. **No engine, no cost and no
	# payout** — the ruling. The predicate is the payout's own, copied rather
	# than re-derived, so the two cannot come to disagree about what Thin Blood
	# costs and what it buys.
	#
	# **BATCH HW §3 — AND THE PRICE IS CHARGED AT THE STATUS DOOR NOW**, for every
	# Poison he lays: this line alone missed the barb itself and Explosive Shot,
	# and `_dot_pass` read its zero as *no tick set*. It stays here so the
	# function's own tick is the one it lays; the door asks the same predicate.
	if _thin_blood_price(src):
		tick = 0
	var p_turns := turns
	var sticky := false
	if src.slow_acting > 0:
		tick = maxi(int(ceil(tick / 2.0)), 1)
		if p_turns > 0:
			p_turns *= 2
		sticky = true
	# BATCH FK — THE RUNE OF THE LONG POISON, written BESIDE Perfected Toxin
	# rather than folded into it. **THE CAPSTONE ALREADY MAKES HIS POISON
	# PERMANENT** ("cannot be cleansed, never expires, and its tick rises") —
	# see `docs/reports/FK.md` §8, where this overlap is reported rather than
	# quietly resolved. The rune buys the FIRST of those three clauses and
	# neither of the other two, so a Survivalist holding the capstone gains
	# nothing from it and one who has not taken the Venom lane gains the whole
	# permanence. `sticky` is deliberately NOT set here: that flag is what makes
	# a poison uncleansable, and taking cleansing off the table is the
	# capstone's, not this rune's.
	#
	# **BATCH HE §1 GATED THE RUNE ON TRAPPER; BATCH HF §6 UN-GATED IT.** HE read
	# his Poison as the Survivalist's alone, on HC's finding that no class kit lays
	# one — but Snare Trap is in every Hunter's kit, and its spring calls THIS
	# function with the Hunter as `src` (the turn-start snare block): the same
	# status, through the same door, that this rune reads. So it asks no engine
	# again, and every Hunter's snare poison stops counting down. Thin Blood's
	# price above still asks Trapper, for GW §3's reason — its payout is the barb.
	if src.perfected_toxin > 0:
		p_turns = -1
		sticky = true
	elif src.rune_long_poison > 0:
		p_turns = -1
	# BATCH HV §2 — the stamps below ride the carry's copy too (Downwind's block reads them).
	_poison_route = {"sticky": sticky, "full": p_turns}
	for _i in 1 + src.virulence_ranks:
		_apply_status(victim, "poison", p_turns, 0, tick, src)
	_poison_route = {}
	var ps: Dictionary = victim.get_status("poison")
	if not ps.is_empty():
		if sticky:
			ps["sticky"] = true
		ps["full"] = p_turns
	# THE CARRIER CLAUSES. Each is a SECOND affliction, which is the whole point
	# — a poison build used to earn the passive's +8% where a five-affliction
	# build earned +40%. Applied after the stacks so a single application lands
	# each rider once, not once per stack.
	if src.slow_acting > 0:
		_apply_status(victim, "slow", 3, 0, 0, src)
	if src.virulence_ranks > 0:
		_apply_status(victim, "exposed", 3, 0, 0, src)
	_hit_and_run(src)


# PERFECTED TOXIN (Batch BA capstone, replacing Epidemic): a poison that cannot
# be cleansed and never expires gets WORSE the longer it sits — its tick rises
# by the counter's value each turn it survives to bite. Called once per victim
# per turn, from the DoT block, immediately before the tick is read.
#
# IT IS ITS OWN FUNCTION DELIBERATELY: `_run_battle` cannot be driven headlessly
# (the AR trap — it awaits an ability pick that never comes), so a clause buried
# inside its loop can only ever be checked by a grep. This one a test can call.
#
# It raises only a poison that is genuinely PERMANENT (turns < 0), which is what
# the capstone applies — a Slow Acting poison with a real clock is untouched.
# BATCH BM §2 — COCKTAIL's own function, on the `_perfected_toxin_tick`
# precedent: the DoT loop lives inside `_run_battle`, which cannot be driven
# headlessly, so a clause buried in it could only ever be checked by a grep.
# It reads the lane's own accumulated quantity — how many DIFFERENT statuses
# the breadth spine has put on one mark — and turns it back into depth.
func _cocktail_tick(victim: BattleUnit) -> void:
	var mixer := _living_hero_with("cocktail")
	if mixer == null or victim.is_hero or victim.dead:
		return
	var others := maxi(_status_count(victim) - 1, 0)  # the Poison itself does not count
	var extra: int = int(others / mixer.cocktail)
	if extra <= 0:
		return
	var ps := victim.get_status("poison")
	if ps.is_empty():
		return
	ps["stacks"] = int(ps.get("stacks", 1)) + extra
	victim.update_status("poison", "P%d" % int(ps["stacks"]),
		"Poison x%d — the dose deepens with every affliction it shares a body with." % \
			int(ps["stacks"]))
	_log("   → Talent: Cocktail — the mixture bites deeper on %s (x%d)" % [
		victim.unit_name, int(ps["stacks"])], "#b0a8e0")


func _perfected_toxin_tick(victim: BattleUnit) -> void:
	if victim == null or victim.dead or victim.is_hero:
		return
	var pt_h := _living_hero_with("perfected_toxin")
	if pt_h == null:
		return
	var ps: Dictionary = victim.get_status("poison")
	if ps.is_empty() or int(ps.get("turns", 0)) >= 0:
		return
	ps["tick"] = int(ps.get("tick", 0)) + pt_h.perfected_toxin
	_perfected_chip(victim, ps)


# Hit and Run: laying a status on an enemy melts the Survivalist away.
# ADDITIVE — the counter holds the DURATION it grants (Batch BA: 2).
func _hit_and_run(src: BattleUnit) -> void:
	if src != null and not src.dead and src.hit_and_run > 0 \
			and not src.has_status("elusive"):
		_apply_status(src, "elusive", src.hit_and_run)


# The Whole Forest: even spellwork trips the wire (attacks are covered
# by the retaliation block — this catches enemy support casts).
func _forest_bite(enemy: BattleUnit) -> void:
	for trapper in heroes:
		if trapper.dead or enemy.dead or trapper.whole_forest == 0 \
				or not trapper.has_status("tripwire"):
			continue
		# ADDITIVE (Batch BA), same units as the retaliation block above.
		var fb := maxi(int(trapper.attack
			* (0.25 + 0.01 * (trapper.wire_ranks + trapper.rune_wire_ranks)) \
			* (1.0 + 0.01 * (trapper.cruel_ranks + trapper.rune_cruel_ranks))), 1)
		# BATCH HY §1c — the retaliation block's frame, for the same wire: the
		# trapper's while it bites, inside the enemy's own action, and put back.
		var fw_was_src := _dmg_src
		var fw_was_label := _dmg_label
		var fw_was_name := _dmg_src_name
		_dmg_frame(trapper, String(STATUS_INFO["tripwire"][0]), trapper.unit_name)
		var fb_res: Dictionary = enemy.take_hit(fb, 0)
		_stat("dmg_hero_" + trapper.unit_name, fb)
		enemy.float_text("%d Tripwire" % fb, Color(0.8, 0.65, 0.35))
		_log("   → the forest bites %s for %d" % [enemy.unit_name, fb], "#50c8e0")
		if fb_res.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % enemy.unit_name)
			_log("† %s dies" % enemy.unit_name, "#e05050")
			_on_enemy_death(enemy)
		_dmg_frame(fw_was_src, fw_was_label, fw_was_name)


# THE DEADFALL RESTS AND SPRINGS HERE, AND NOWHERE ELSE. Called from the
# turn-start block of `_run_battle` for every unit about to act, so the
# dormancy is counted in the same beats the trap is waiting through — a rest
# ticked anywhere else would be a second answer to "may it fire".
#
# ORDER IS THE WHOLE RULE: a resting trap spends this turn resting and does NOT
# spring, so `deadfall_dormant` is read before the charge is taken.
# BATCH BR — BATTLE TRANCE TICKS HERE, AND NOWHERE ELSE. Called from the
# turn-start block of `_run_battle` for the unit about to act — its own function
# for the standing reason (`_run_battle` cannot be driven headlessly, so a rule
# left inside its loop can only ever be checked by a grep and its negative
# control could never fail: the `_ground_faith_tick` / `_perfected_toxin_tick` /
# `_deadfall_tick` precedent).
#
# IT READS DAMAGE TAKEN, NOT MISSING HEALTH, AND THAT DISTINCTION IS THE
# ABILITY. A Warrior who enters the fight full and gets hammered heals hard; one
# who enters already low and is then ignored heals the 3% floor. A share of
# CURRENT MISSING HEALTH is the alternative reading and it is a plain low-health
# heal — a different and worse ability, and the one a later batch would write by
# accident because it needs no accumulator.
#
# THE ACCUMULATOR IS CLEARED AT EVERY TICK, which is what makes "since his last
# turn" true rather than "since the trance began": without the clear, turn three
# would pay for turn one's damage a third time.
#
# THE 3% FLOOR PAYS EVEN WHEN HE TOOK NOTHING. That is not a rounding artefact —
# it is what stops the card being dead in the fight where nobody hits him.
# BATCH BU — FORTIFIED SPIRIT sheds one step of the Devout's lent bulk.
#
# THE CLAMP IS THE ABILITY. `hp = mini(hp, max_hp)` is what makes an ally kept
# topped up lose REAL health each turn while an ally sitting at half never
# notices the loan shrinking — so the card rewards healing them inside the
# window rather than after it. Without that line the decay would be invisible
# and the effect would be a free three turns of a bigger bar.
#
# ONE OWNER FOR THE CLOCK. The status carries `turns = -1`, so the generic
# `tick_statuses` decrement never touches it; this function counts it down by
# handing back `step` at a time and removes the status when the loan is spent.
# Two clocks on one loan would eventually disagree about how much is still out.
func _fortified_tick(u: BattleUnit) -> void:
	if u.dead or not u.has_status("fortified"):
		return
	var f := u.get_status("fortified")
	var step := int(f.get("step", 0))
	var lent := int(f.get("lent", 0))
	if step <= 0 or lent <= 0:
		u.expire_fortified_spirit()
		return
	var shed := mini(step, lent)
	u.max_hp = maxi(u.max_hp - shed, 1)
	u.hp = mini(u.hp, u.max_hp)
	var left := lent - shed
	f["lent"] = left
	if left <= 0:
		u.remove_status("fortified")
		u.refresh_bars()
		u.float_text("-%d MAX" % shed, Color(0.85, 0.70, 0.45))
		_log("   → Fortified Spirit fades from %s — the lent bulk is returned" % \
			u.unit_name, "#c8b880")
		return
	# The desc is read back out and handed straight in: `update_status` REWRITES
	# it, so passing "" here would quietly strip the chip's tooltip.
	u.update_status("fortified",
		"FS%d" % maxi(int(round(float(left) / float(step))), 1),
		String(f.get("desc", "")))
	u.refresh_bars()
	u.float_text("-%d MAX" % shed, Color(0.85, 0.70, 0.45))
	_log("   → Fortified Spirit: %s's lent bulk sheds %d (%d still lent)" % [
		u.unit_name, shed, left], "#c8b880")


# BATCH BU — SUFFERING: the enemy's own turn feeds the mark.
#
# THE STACKS GO THROUGH `_gain_ruin`, WHICH IS THE POINT. They must arm the
# detonation threshold, deepen the chip, mirror through Covenant of Ash and book
# the AX depth reading exactly as a directly-applied stack does — this card buys
# GENERATION, and generation that skipped the threshold would buy nothing at
# all. Contrast Transference directly below, which MOVES stacks and therefore
# must not go through it.
#
# Its own function for the standing reason: `_run_battle` cannot be driven
# headlessly, so a rule left inside that loop could only ever be greped for.
func _suffering_tick(u: BattleUnit) -> void:
	if u.dead or not u.has_status("suffering"):
		return
	var rate := maxi(u.status_power("suffering"), 1)
	_log("   → Suffering: the wound in %s works on its own (+%d Ruin)" % [
		u.unit_name, rate], "#a050b0")
	_gain_ruin(u, rate)


func _battle_trance_tick(u: BattleUnit) -> void:
	if u == null or u.dead or not u.has_status("battle_trance"):
		return
	var taken := u.trance_taken
	u.trance_taken = 0
	var floor_hp := maxi(int(round(u.max_hp * BATTLE_TRANCE_FLOOR)), 1)
	var share := int(round(taken * BATTLE_TRANCE_SHARE))
	var healed := u.heal_amount(floor_hp + share)
	if healed <= 0:
		return
	u.refresh_bars()
	_stat_heal(u, healed, u)
	u.float_text("+%d" % healed, Color(0.90, 0.55, 0.40))
	_log("   → Battle Trance: %s comes back %d — %d%% of maximum plus half of the %d he took since his last turn" % [
		u.unit_name, healed, int(round(BATTLE_TRANCE_FLOOR * 100)), taken],
		"#e09070")


# BATCH KY — THE SNARE's SPRING, MOVED HERE FROM `_run_battle` WORD FOR WORD AND CALLED FROM THE SAME SITE, for
# `_snare_line_tick`'s reason below (`_run_battle` cannot be driven headlessly): a Snare Trap's spring lays its Poison through
# `_apply_poison`, so where a Mocked stands it makes a Foxglove with the Hunter its maker — `check_ky` §2 drives it, and the
# draft label's census springs it (`check_kv` §2).
func _snare_spring(u: BattleUnit) -> void:
	if not u.is_hero and not u.dead and u.has_status("snared"):
		var sn_idx := u.status_power("snared")
		u.remove_status("snared")
		if sn_idx >= 0 and sn_idx < heroes.size() and not heroes[sn_idx].dead:
			_message("The snare springs on %s!" % u.unit_name)
			_log("%s's snare springs on %s" % [heroes[sn_idx].unit_name,
				u.unit_name], "#c8a860")
			# BATCH CR §1 — THE SPRING NO LONGER FORCES ITS STUN. A boss
			# shrugs it off until BROKEN, through the one check in
			# `_apply_status`; the Poison is laid for its full turns either way.
			_spring_trap(heroes[sn_idx], u, 0.0)
			_apply_poison(heroes[sn_idx], u, SNARE_TRAP_POISON_TURNS)


# BATCH BO §5 — SNARE LINE. The traps stop waiting: every enemy that
# ACTS while the line holds springs one where it stands. It is called beside
# the snare rather than from a hook of its own because it asks the identical
# question at the identical moment, and it goes through the same
# `_spring_trap`, so Bone Breaker's Break, Cruel Devices' multiplier,
# Quick Rigging's Cripple and Caught Fast all pay per spring exactly as
# they do on a placed trap. It spends NO placed trap and fills no trap
# slot — checked at the cast, stated on the card.
#
# **BATCH HY §1b — THE SPRING DEALS UNDER ITS LAYER'S FRAME, AND ONLY WHILE IT
# DEALS.** It fires at an enemy's turn start, outside every action, so it had no
# frame of its own and took whatever the last action left: after the Devout's
# Smite, his Vow of Silence silenced the Survivalist's spring (HX §4c). The frame
# names the hero the spring credits, and the one it found is put back after.
func _snare_line_tick(u: BattleUnit) -> void:
	if not u.is_hero and not u.dead and u.has_status("snare_line"):
		var sl_idx2 := u.status_power("snare_line")
		u.remove_status("snare_line")
		if sl_idx2 >= 0 and sl_idx2 < heroes.size() and not heroes[sl_idx2].dead:
			_message("The line springs under %s!" % u.unit_name)
			_log("%s's snare line springs on %s" % [heroes[sl_idx2].unit_name,
				u.unit_name], "#c8a860")
			_stat("snare_line_springs")
			var sl_cold := u.has_status("chilled")
			var sl_was_src := _dmg_src
			var sl_was_label := _dmg_label
			var sl_was_name := _dmg_src_name
			_dmg_frame(heroes[sl_idx2], String(STATUS_INFO["snare_line"][0]),
				heroes[sl_idx2].unit_name)
			_spring_trap(heroes[sl_idx2], u,
				DEADFALL_SPRING_PCT * heroes[sl_idx2].attack)
			_dmg_frame(sl_was_src, sl_was_label, sl_was_name)
			# BATCH DH §1 — THE LINE BINDS A CHILLED BODY HARDER, and the
			# feeder is the CRYOMANCER: Chilled is everywhere in that spec
			# and nothing in the Survivalist's kit applies it, so this is a
			# bonus he can only reach by drafting beside one. NAMED on the
			# card, per §0.
			#
			# IT IS WRITTEN HERE AND NOT IN `_spring_trap`, WHICH IS THE
			# WHOLE CARE OF THIS CLAUSE: that helper is shared with the
			# placed deadfall and Snare Trap, so a clause inside it would
			# move a magnitude on TWO existing effects — exactly what §5
			# forbids. Only the LINE binds harder.
			#
			# `add_status` MAXES turns, so re-applying `stunned` at 2 raises
			# the spring's own 1 rather than stacking a second stun; and the
			# boss refusal in `_apply_status` still stands, so an unbroken
			# boss shrugs this off exactly as it shrugs off the spring.
			#
			# **BATCH HW §3 — IT BINDS NO HARDER, AND THE CARD NO LONGER SAYS IT
			# DOES (ruled: the card goes to the code).** The turn loop strips a
			# stun whole at the first turn it costs, so a chilled body loses the
			# one turn any sprung body loses. The clause is KEPT and pays nothing;
			# making a stun's length real is a system change across every stun,
			# not a card repair. Its log line, which named two turns, is gone with
			# the card's sentence — `SNARE_LINE_COLD_STUN` is unmoved.
			if sl_cold and not u.dead:
				_apply_status(u, "stunned", SNARE_LINE_COLD_STUN, 0, 0,
					heroes[sl_idx2])


# BATCH LV — THE TAR PIT's SPRING, beside the snare's and the deadfall's and on their question: the next enemy to act. One pit
# springs an enemy's turn. It lays no Stun (the design names none); what a Hunter's traps do besides still pays, through the
# one spring (`_spring_trap`).
func _tar_pit_tick(u: BattleUnit) -> void:
	if u == null or u.is_hero or not _pickable(u):
		return
	for tp_h in heroes:
		if tp_h.dead or not tp_h.tar_pit_armed:
			continue
		tp_h.tar_pit_armed = false
		_stamp_tar_pit_chip(tp_h)
		_message("The tar pit springs on %s!" % u.unit_name)
		_log("%s's tar pit springs on %s" % [tp_h.unit_name, u.unit_name], "#c8a860")
		_spring_trap(tp_h, u, 0.0, false, false)
		_apply_status(u, "tarred", TARRED_TURNS, 0, 0, tp_h)
		break


# BATCH LV — TARRED's OTHER HALF: A HUNTER's ATTACK ON A TARRED BODY LAYS A TURN OF BURN — once a cast on each body, however many
# strikes it lands (`_tar_lit`, cleared as each cast begins). A companion's blow is not the Hunter's.
func _tar_lights(attacker: BattleUnit, t: BattleUnit) -> void:
	if attacker == null or t == null or t.dead or t.is_hero or not attacker.is_hero or attacker.is_companion \
			or attacker.hero_key != "hunter" or not t.has_status("tarred") or _tar_lit.has(t):
		return
	_tar_lit.append(t)
	_apply_status(t, "burn", TARRED_BURN_TURNS, 0, _dot_tick("burn", attacker), attacker)


func _deadfall_tick(u: BattleUnit) -> void:
	if u == null or u.is_hero or not _pickable(u):
		return
	for df_h in heroes:
		if df_h.dead or df_h.deadfall_armed <= 0:
			continue
		# Resting: this turn buys one tick and nothing else. `continue` rather
		# than `break`, because another hero's trap may still be live.
		if df_h.deadfall_dormant > 0:
			df_h.deadfall_dormant -= 1
			_stamp_deadfall_chip(df_h)
			continue
		df_h.deadfall_armed -= 1
		# ONLY A TRAP WITH A CHARGE LEFT RESTS. The last spring frees the slot
		# outright — that is §1's cost of persistence ending, and the half that
		# would fail quietly if it were forgotten.
		df_h.deadfall_dormant = (DEADFALL_DORMANCY if df_h.deadfall_armed > 0 else 0)
		_stamp_deadfall_chip(df_h)
		_message("The deadfall springs on %s!" % u.unit_name)
		_log("%s's deadfall springs on %s%s" % [df_h.unit_name, u.unit_name,
			(" — %d spring(s) left, resting" % df_h.deadfall_armed) \
				if df_h.deadfall_armed > 0 else " — its last"], "#c8a860")
		_stat("deadfall_springs")
		# BATCH HY §1b — Snare Line's frameless spring, a second time: the frame
		# names the hero who laid the trap while it bites, and is put back after.
		var df_was_src := _dmg_src
		var df_was_label := _dmg_label
		var df_was_name := _dmg_src_name
		_dmg_frame(df_h, "Deadfall", df_h.unit_name)
		_spring_trap(df_h, u, DEADFALL_SPRING_PCT * df_h.attack)
		_dmg_frame(df_was_src, df_was_label, df_was_name)
		# BATCH BM §2 — SET AND FORGET (Survivalist, Snares row 8). A trap is
		# spent the moment it works, so the lane pays a turn for every spring
		# it wants. Marked owed HERE and put back out at his own turn start
		# (`_row8_turn_start`), so the re-arm is visible as a beat rather than
		# happening inside the spring that consumed it.
		if df_h.set_and_forget > 0 and df_h.deadfall_armed <= 0:
			df_h.trap_rearm = 1
		break


func _spring_trap(placer: BattleUnit, victim: BattleUnit, dmg: float,
		force_stun := false, stuns := true) -> void:
	if victim == null or victim.dead:
		return
	if dmg > 0.0:
		# ADDITIVE (Batch BA): cruel_ranks is percentage POINTS of trap damage.
		var tr_raw := dmg * (1.0 + 0.01 * (placer.cruel_ranks + placer.rune_cruel_ranks)) \
			* randf_range(0.9, 1.1)
		tr_raw *= 1.0 - float(victim.resists.get("nature", 0.0))
		var tr_final := maxi(int(round(tr_raw * (1.0 - victim.effective_armor()))), 1)
		tr_final = _rootbound_precut(victim, tr_final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var tr_res: Dictionary = victim.take_hit(tr_final, 0)
		_stat("dmg_hero_" + placer.unit_name, tr_final)
		victim.float_text("%d Trap" % tr_final, Color(0.75, 0.65, 0.30))
		_log("   → the trap bites %s for %d" % [victim.unit_name, tr_final],
			"#c8a860")
		if tr_res.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % victim.unit_name)
			_log("† %s dies" % victim.unit_name, "#e05050")
			_on_enemy_death(victim)
			return
	if stuns:
		_apply_status(victim, "stunned", TRAP_STUN_TURNS, 0, 0, placer, force_stun)
	if placer.quick_rigging > 0:
		_apply_status(victim, "cripple", 3, 0, 0, placer)
	# ADDITIVE (Batch BA): each counter IS the number its clause pays — Break
	# damage (90) and the turns the teeth hold the wound open (5).
	if placer.bone_breaker > 0:
		victim.take_hit(0, placer.bone_breaker)
		_stat_bd(placer, placer.bone_breaker)
		victim.float_text("+%d BD" % placer.bone_breaker, Color(0.8, 0.35, 1.0))
	if placer.caught_fast > 0:
		_apply_status(victim, "caught", placer.caught_fast, 0, 0, placer)
	_hit_and_run(placer)


func _focus_cap(u: BattleUnit) -> int:
	if u.spray > 0:
		return 50
	return FOCUS_UNCAPPED


# §3 — WHAT THE SEQUENCE PAID, AND IT IS FOCUS RATHER THAN DAMAGE.
#
# Each landed press grants `SS_SEQ_FOCUS_PER_PRESS`; a FULL sequence — every
# press landed — grants `SS_SEQ_FULL_BONUS` on top. A partial grants its
# per-press Focus and no bonus, which is §2's partial credit read into the
# payout: the presses he landed are worth what they were worth.
#
# **BATCH GE §1 — AND WITH THE LONG DRAW HELD, A MISS COSTS.** The press that
# breaks the chain takes back `SS_SEQ_MISS_DRAIN` from what the chain paid, in
# the SAME `_gain_focus` call as the partial credit — one net figure, so a miss
# on the first press drains the meter and a miss late in a long chain still
# nets Focus. **IT IS DECIDED HERE AND NOWHERE ELSE**, because "what is a
# broken chain worth" is one question and a second site would be a second
# answer to it. It reads `missed`, which the bar and the bot write where the
# miss happens, never "not full": a CANCEL is not full either, and a cast the
# player withdrew is not a press he missed.
#
# **IT PAYS OFF `sc_sequence` AND NOTHING ELSE.** An EMPTY dictionary means no
# bar and no bot roll produced a sequence this turn, and it pays nothing — the
# state the no-bar branch leaves behind, and the one honest answer there.
#
# **`_gain_focus` IS THE ONLY WAY IN**, so Spray of Arrows' 50-point ceiling,
# the conversion-point signature and the deepest-Focus ledger all see this Focus
# exactly as they see the engine's — and its floor at zero is what keeps a drain
# from reading below it. A second write site would be a second set of rules for
# the same meter.
func _pay_sequence_focus(u: BattleUnit, ab: Ability) -> void:
	if not _is_sharpshooter_basic(u, ab) or u.dead or sc_sequence.is_empty():
		return
	var landed := int(sc_sequence.get("landed", 0))
	var presses := int(sc_sequence.get("presses", 0))
	var drain: int = SS_SEQ_MISS_DRAIN if (u.rune_long_draw_presses > 0
		and bool(sc_sequence.get("missed", false))) else 0
	if landed <= 0 and drain <= 0:
		if presses > 1:
			_log("   → The chain broke on the first shot — no Focus from the sequence",
				"#909090")
		return
	var gain := landed * SS_SEQ_FOCUS_PER_PRESS
	var full: bool = bool(sc_sequence.get("full", false))
	if full:
		gain += SS_SEQ_FULL_BONUS
	var before := u.second_resource
	_gain_focus(u, gain - drain)
	if full:
		_log("   → The sequence holds — %d of %d, +%d Focus (%d + the %d full-sequence bonus)" % [
			landed, presses, gain, landed * SS_SEQ_FOCUS_PER_PRESS,
			SS_SEQ_FULL_BONUS], "#a0d060")
	elif drain > 0:
		# THE LINE PRINTS WHAT THE METER ACTUALLY MOVED. The floor at zero can
		# take less than the drain, and a line quoting the ruled figure over a
		# meter that did not move by it would be the log lying.
		var moved := u.second_resource - before
		var stopped := " (the meter stops at 0)" if moved > gain - drain else ""
		if landed <= 0:
			_log("   → The chain broke on the first shot — the Long Draw's miss costs %d Focus%s" % [
				-moved, stopped], "#e07050")
		else:
			_log("   → The chain broke at %d of %d — the %d shot%s landed %s %d, the Long Draw's miss takes back %d: %+d Focus%s" % [
				landed, presses, landed, "" if landed == 1 else "s", "pays" if landed == 1 else "pay",
				gain, drain, moved,
				stopped], "#e07050")
	else:
		_log("   → The chain broke at %d of %d — the %d shot%s already landed still pay: +%d Focus" % [
			landed, presses, landed, "" if landed == 1 else "s", gain], "#e0a050")


func _gain_focus(u: BattleUnit, amount: int) -> void:
	if u.second_resource_name != "Focus":
		return
	var before := u.second_resource
	var cap := _focus_cap(u)
	u.second_resource = maxi(u.second_resource + amount, 0)
	if cap >= 0:
		u.second_resource = mini(u.second_resource, cap)
	# BJ §3a: crossing the conversion point — patience becoming FORCE — is the
	# Sharpshooter's signature moment. The point is his live focus_convert()
	# (Deep Focus moves it), and a meter that resets and climbs back over
	# counts again, honestly: he earned the depth twice.
	if before <= u.focus_convert() and u.second_resource > u.focus_convert():
		_sig("lethal_aim")
	if u.second_resource > before:
		u.float_text("+%d Focus" % (u.second_resource - before),
			Color(0.55, 0.85, 0.40))
	elif u.second_resource < before:
		# BATCH GE §1 — A NEGATIVE AMOUNT IS A DRAIN, AND IT COMES IN THIS WAY
		# TOO: the Long Draw's miss is the one caller that can pass one. The floor
		# above keeps it from reading below zero, and the ledger below records a
		# depth REACHED, so a drain cannot move it. The loss floats the way a gain
		# does, because a meter that falls in silence reads as a bug.
		u.float_text("-%d Focus" % (before - u.second_resource),
			Color(0.90, 0.45, 0.35))
	# BATCH AZ §0 — the deepest Focus reached, banked AT THE GAIN SITE because a
	# switch, a kill and One Shot all wipe the meter (the AY Loyalty precedent,
	# unguarded for the same reason: a test that cannot read the instrument
	# cannot prove it works). Paired with the multiplier it was paying, since
	# §1's whole question is what the converted half is actually worth at the
	# depth his patience really reaches.
	#
	# IT IS DELIBERATELY OUTSIDE THE `> before` BRANCH, and the first smoke is
	# why: on a SPRAY build the meter opens at Opening Volley's value clamped to
	# the node's cap of 50, so no gain ever raises it and the whole line printed
	# NOTHING — a real depth reading as a broken instrument. What is being banked
	# is how deep the meter GOT, not whether this call moved it.
	if u.second_resource > int(sim_stats.get("focus_deepest", 0)):
		sim_stats["focus_deepest"] = u.second_resource
		sim_stats["focus_deepest_mult"] = u.lethal_crit_mult()
	u.refresh_bars()


func _sharpshooter_focus(attacker: BattleUnit, victim: BattleUnit,
		ab: Ability = null) -> void:
	if attacker.second_resource_name != "Focus" or victim == null:
		return
	if victim.dead:
		# The mark is gone, so the streak is too — but the meter is not. Overkill
		# carries the blow onward at full value and keeps the Focus whole with it.
		#
		# BATCH BV — TROPHY SHOT is the second thing that keeps it whole, and the
		# ONLY reason this function now takes the ability at all. THE CLAUSE IS
		# KILL-ONLY BY CONSTRUCTION: it is read inside the `victim.dead` branch
		# and nowhere else, so a Trophy Shot that did not kill cannot reach it and
		# falls through to the ordinary switch rules below — the card behaves as a
		# plain 35% strike, exactly as its description promises.
		#
		# "Carries whole to the next enemy he attacks" needs no code of its own:
		# `last_attack_target` is set to null two lines down, and a null last
		# target matches NEITHER branch on his next shot, so the meter is not
		# cleared by the switch either. Overkill has relied on that since AZ.
		var trophy: bool = ab != null and ab.display_name == "Trophy Shot"
		if trophy:
			_log("   → Trophy Shot: the kill costs him NOTHING — all %d Focus carries to the next mark" % \
				attacker.second_resource, "#e0a050")
		elif attacker.rune_wide_watch > 0:
			# BATCH EZ §3 — THE WIDE WATCH. The kill costs him nothing: the
			# meter carries in FULL rather than the 50 the base rule retains.
			# It is written as its own arm above the Overkill one rather than
			# beside it because the two are the SAME outcome by different
			# routes, and a rune quietly reading as a talent's proc line is what
			# the roll-call rule exists to stop.
			if attacker.second_resource > 50:
				_log("   → Wide Watch: the whole watch holds — all %d Focus survives the kill" % \
					attacker.second_resource, "#e0a050")
		elif attacker.overkill <= 0:
			attacker.second_resource = mini(attacker.second_resource, 50)
		elif attacker.second_resource > 50:
			_log("   → Overkill: the chain keeps all %d Focus" % \
				attacker.second_resource, "#e0a050")
		attacker.last_attack_target = null
		attacker.same_target_turns = 0
		attacker.refresh_bars()
		return
	if attacker.last_attack_target == victim:
		attacker.same_target_turns += 1
		var gain := 20 + attacker.muscle_memory_ranks + attacker.rune_muscle_memory_ranks
		# BATCH BO §5 — QUARRY'S MARK doubles the Focus gained from the marked
		# enemy. It multiplies the WHOLE gain including Unwavering's ramp
		# below, because the card says "Focus gained from attacking the marked
		# enemy is doubled" and paying only the base would be the tooltip
		# lying. The doubling is applied after the ramp for exactly that
		# reason. FLAGGED IN THE CHANGELOG: doubled may be too much on a build
		# stacking Muscle Memory and Unwavering, and +50% is the stated
		# fallback if it reads hot in play.
		var qm_mark := victim.has_status("quarry")
		if attacker.unwavering > 0:
			var ramp: int = attacker.unwavering \
				* mini(attacker.same_target_turns, UNWAVERING_STEPS)
			gain += ramp
			_log("   → Unwavering: +%d Focus for %d %s on one mark" % [ramp,
				attacker.same_target_turns,
				"turn" if attacker.same_target_turns == 1 else "turns"], "#b0a8e0")
		if qm_mark:
			gain *= QUARRYS_MARK_FOCUS_MULT
			_log("   → Quarry's Mark: the named quarry pays double (+%d Focus)" % \
				gain, "#a0d060")
		_gain_focus(attacker, gain)
	elif attacker.last_attack_target != null:
		# BATCH CH — REACQUIRE. THE ONE NAMED EXCEPTION TO THE RULE THIS
		# WHOLE SPEC IS PRICED ON, and it is written as a BANK rather than as a
		# refusal to clear: the meter really does leave him while he is away, so
		# every Focus reader in the game (the crit chance, the crit multiplier,
		# Continuous Aim, Coup de Grace, One Shot, Fault Line) sees an honest zero
		# on the other target. What he bought is that it is set aside instead of
		# thrown away.
		#
		# IT READS THE MARK'S OWN `src_name`, so a second Sharpshooter can never
		# collect on the first one's quarry (the Frostbind / Resonant Field rule).
		# A stale bank is unreachable rather than guarded: the only thing that can
		# pay it out is an attack on a body still wearing the mark, and a fresh cast
		# zeroes it.
		var rq_left: Dictionary = attacker.last_attack_target.get_status("reacquire")
		if not rq_left.is_empty() \
				and String(rq_left.get("src_name", "")) == attacker.unit_name:
			if attacker.second_resource > 0:
				attacker.reacquire_bank = attacker.second_resource
				attacker.float_text("Focus banked", Color(0.90, 0.65, 0.25))
				_log("   → Reacquire: %d Focus is banked on %s rather than lost" % [
					attacker.reacquire_bank,
					attacker.last_attack_target.unit_name], "#e0a050")
		elif attacker.second_resource > 0:
			attacker.float_text("Focus broken", Color(0.65, 0.65, 0.65))
		# BATCH EZ §3 — KEEN FOCUS. A switch HALVES the meter instead of
		# clearing it. **IT SITS BELOW REACQUIRE AND ABOVE THE ZERO**, which is
		# the whole ordering: Reacquire banks the WHOLE meter on a marked body
		# and pays it back on the return, so a rune that halved first would
		# quietly halve what the node banks. A hero holding both banks the full
		# meter and keeps half of it in hand — the two compose rather than
		# competing, which is the shape this file already gives Steadfast Bond
		# and Vengeance.
		if attacker.rune_keen_focus > 0:
			attacker.second_resource = attacker.second_resource / 2
		else:
			attacker.second_resource = 0
		attacker.same_target_turns = 0
		attacker.refresh_bars()
	# THE RETURN. It sits below BOTH branches deliberately: coming back to the
	# quarry is a SWITCH like any other, so the meter is cleared above and the
	# bank is what puts it back — which is why a hero who banked nothing gets
	# nothing, and why the streak (`same_target_turns`) correctly starts again.
	if attacker.reacquire_bank > 0 and victim != null \
			and attacker.last_attack_target != victim:
		var rq_back: Dictionary = victim.get_status("reacquire")
		if not rq_back.is_empty() \
				and String(rq_back.get("src_name", "")) == attacker.unit_name:
			attacker.second_resource = attacker.reacquire_bank
			attacker.reacquire_bank = 0
			attacker.float_text("+%d Focus" % attacker.second_resource,
				Color(0.90, 0.65, 0.25))
			_log("   → Reacquire: he is back on %s — %d banked Focus is his again" % [
				victim.unit_name, attacker.second_resource], "#e0a050")
			attacker.refresh_bars()
	attacker.last_attack_target = victim


# A beast has died: Loyalty breaks (or endures at half under Steadfast
# Bond), Vengeance inherits the boon, and No Beast Left arms a free call.
func _on_beast_death(comp: BattleUnit) -> void:
	var pm: BattleUnit = comp.pack_master
	if pm == null:
		return
	var kind: String = comp.companion_kind
	var had: int = int(pm.loyalty.get(kind, 0))
	_sig("pack_b")  # BJ §3a: a beast's death is the Beastmaster's second moment
	# BATCH CH — LAST HOWL. IT READS `had`, i.e. THE METER AS IT STOOD WHEN THE
	# BEAST FELL, and it must: Steadfast Bond rewrites that meter three lines
	# down, so a read taken afterwards would pay him for the share that SURVIVED
	# rather than for what the companion actually earned — which is backwards,
	# because the whole card is that the meter outlives the body.
	#
	# IT IS NOT VENGEANCE AND IT SITS ABOVE IT ON PURPOSE. Vengeance inherits the
	# BOON (the `_bond_mult` curve, plus its own flat +30%) and reads whatever
	# Loyalty survived, so the two compose exactly as Steadfast Bond and
	# Vengeance already do: this takes its number from the full meter, that one
	# from the remainder, and a hero holding all three gets all three.
	#
	# PER-COMPANION, DELIBERATELY (§0's question, answered): it reads the DYING
	# companion's own meter, not the pack's total. Under The Pack that means two
	# beasts falling pay him twice, each for what IT earned — which is the
	# honest reading of "its accumulated Loyalty" and the one that keeps a deep
	# single bond and two shallow ones worth different amounts.
	if pm.last_howl > 0 and had > 0 and not pm.dead:
		var lh_gain: int = pm.last_howl * had
		pm.last_howl_dmg += lh_gain
		_log("   → Last Howl: %s's %d Loyalty passes to %s — +%d%% strike damage for the rest of the battle (%d%% in all)" % [
			comp.unit_name, had, pm.unit_name, lh_gain, pm.last_howl_dmg],
			"#e0a050")
		pm.float_text("+%d%% dmg" % lh_gain, Color(0.95, 0.75, 0.30))
	if pm.steadfast_bond > 0 and had > 0:
		# Steadfast Bond holds a SHARE of the meter (100 = all of it). It
		# runs before Vengeance deliberately: the boon Vengeance inherits
		# reads the Loyalty that survived, so the two nodes compose.
		pm.loyalty[kind] = had * pm.steadfast_bond / 100
		_log("   → Steadfast Bond: %s's Loyalty endures at %d" % [
			comp.unit_name, pm.loyalty[kind]], "#c08850")
	elif had > 0:
		pm.loyalty[kind] = 0
		_log("   → %s's Loyalty is broken" % comp.unit_name, "#c08850")
	# BATCH EZ §4 — THE SHARED SCENT BANKS IT, AND IT READS `had`. Last Howl's
	# own reasoning applies exactly: Steadfast Bond rewrites this meter three
	# lines up, so a read taken afterwards would carry only the share that
	# SURVIVED rather than what the companion actually earned — and the whole
	# card is that the bond outlives the body it was sworn to.
	#
	# **IT STACKS WITH STEADFAST BOND RATHER THAN REPLACING IT**: that node
	# holds a share of the DEAD kind's meter, this carries the full meter to the
	# NEXT kind, and the two are different meters. A Beastmaster holding both
	# gets both, which is what the pair's shapes already say.
	if pm.rune_shared_scent > 0 and had > 0:
		pm.shared_scent_bank = maxi(pm.shared_scent_bank, had)
		_log("   → Shared Scent: %d Loyalty waits for the next of the pack" % \
			had, "#e0a050")
	if pm.vengeance > 0 and not pm.dead:
		# BATCH AY §3: for the REST OF THE BATTLE, not a status's duration.
		_apply_status(pm, "vengeance", -1)
		pm.vengeance_kind = kind
		_log("   → Vengeance: %s inherits the %s bond at full strength — +%d%% damage, for the rest of the battle" % [
			pm.unit_name, kind.capitalize(), pm.vengeance_dmg], "#e0a050")
	if pm.no_beast_left > 0 and not pm.dead:
		pm.free_summons = pm.no_beast_left
		_log("   → None Left Behind: the next %d summons cost nothing" % \
			pm.no_beast_left, "#b0a8e0")
	# One Soul: the bond closes over the body it lost.
	_sync_soul_bond(pm)


# An enemy has died: Apex Predator re-arms Kill Command. (A marked kill's reset of
# Mark of the Hunt is read in `_on_unit_died`, before the body is cleared — HW §3.)
func _on_enemy_death(_victim: BattleUnit) -> void:
	for h in heroes:
		if not h.dead and not h.is_companion and h.apex > 0 \
				and h.cooldowns.get("Kill Command", 0) > 0:
			h.cooldowns.erase("Kill Command")
			_log("   → Apex Predator: Kill Command is ready again", "#b0a8e0")
	# Overkill (Batch AJ): a kill resets the two abilities the archetype is
	# built on. THE ONE read site for `overkill_reset` — the existing kill
	# hook, which is also where Bloodied Momentum and Apex Predator live.
	for ok_h in heroes:
		if ok_h.dead or ok_h.overkill_reset == 0:
			continue
		var ok_cleared := PackedStringArray()
		for ok_name in ["Hack and Slash", "Wildstrikes"]:
			if ok_h.cooldowns.get(ok_name, 0) > 0:
				ok_h.cooldowns.erase(ok_name)
				ok_cleared.append(ok_name)
		if not ok_cleared.is_empty():
			_log("   → Overkill: %s is ready again (%s)" % [ok_h.unit_name,
				" and ".join(ok_cleared)], "#b0a8e0")
	# SINGULARITY (Batch AU): the Resonance capstone's second clause — every
	# enemy killed builds Resonance. It rides THIS hook, the one place a death
	# is booked, so it can only ever fire once per death (a negative control
	# that also pays it from the strike loop trips the test).
	for sg_h in heroes:
		if sg_h.dead or sg_h.singularity_kill_build <= 0:
			continue
		if sg_h.second_resource_name != "Resonance":
			continue
		_gain_resonance(sg_h, sg_h.singularity_kill_build)
		_log("   → Talent: Singularity — the collapse feeds on the kill (+%d Resonance)" % \
			sg_h.singularity_kill_build, "#b0a8e0")
	# Bloodied Momentum: every kill feeds the Berserker's swing.
	for mo_h in heroes:
		if not mo_h.dead and mo_h.bloodied_momentum_ranks > 0:
			var mo_rage := 40 * int(mo_h.bloodied_momentum_ranks)
			mo_h.resource = mini(mo_h.resource + mo_rage, mo_h.max_resource)
			mo_h.float_text("+%d Rage" % mo_rage, Color(1.0, 0.5, 0.4))
			mo_h.refresh_bars()
			_log("   → Bloodied Momentum: %s drinks the kill (+%d Rage)" % [
				mo_h.unit_name, mo_rage], "#b0a8e0")
	# Scavenger: the Survivalist strips the corpse for supplies. ADDITIVE — the
	# counter is percentage POINTS of his maximum Mana (Batch BA: 25).
	for sc_h in heroes:
		if not sc_h.dead and sc_h.scavenger_ranks + sc_h.rune_scavenger_ranks > 0:
			var scv := int(sc_h.max_resource
				* 0.01 * (sc_h.scavenger_ranks + sc_h.rune_scavenger_ranks))
			sc_h.resource = mini(sc_h.resource + scv, sc_h.max_resource)
			sc_h.float_text("+%d Mana" % scv, Color(0.45, 0.6, 0.95))
			sc_h.refresh_bars()
	# CREEPING DEATH DOES NOT LIVE HERE ANY MORE (Batch BA). It used to pass a
	# poisoned corpse's stacks to the living — transmission from a body, i.e.
	# the reserved contagion spec's idea. It is a RE-SPEC, not a deletion: the
	# node keeps its id and its name and now refreshes a Poison whenever he lays
	# another status on the same enemy (`_creeping_refresh`, on the
	# status-application path). A death books nothing for it.


# Adds bleed buildup (logged) and detonates the bleedout when the meter fills.
# Bleedout damage IGNORES armor (take_hit applies none — armor only reduces
# attack damage inside _resolve) and respects Unity's soul-binding.
#
# feat/butcher-core — WHILE A BUTCHER STANDS AN ENEMY'S WOUNDS HOLD: nothing that adds Bleed opens them, whoever it is, and they
# climb to `Classes.WOUND_CAP`. `opener` is the hero whose own hand opens one now, at whatever it holds (the Butcher's basic
# attack, Gut Rip); everything under the burst is the one bleedout, so whatever reads a bleedout reads this one.
func _add_bleed_with_burst(victim: BattleUnit, amount: int,
		chain_hops: Array = [], opener: BattleUnit = null) -> void:
	if victim.dead:
		return
	var holds := _wounds_hold(victim)
	victim.wounds_hold = holds
	var full: bool = holds and opener != null and victim.bleed_buildup >= Classes.WOUND_CAP
	# Rune of Exsanguination (blood_pact, a NEGATIVE threshold shift; its
	# only battle.gd read site): enemy veins open early — the meter pops at
	# 100+pact, and the bleedout pays 15% of max HP instead of 20%.
	# (_living_hero_with wants positives, so scan for the negative here.)
	var pact := 0
	if not victim.is_hero:
		for pact_h in heroes:
			if not pact_h.dead and not pact_h.is_companion and pact_h.blood_pact < 0:
				pact = pact_h.blood_pact
				break
	# Forced only when the rune actually matters — a meter that would top
	# 100 on its own pops the normal way (still at the pact's 15%).
	var forced: bool = pact < 0 and opener == null and not holds and victim.bleed_buildup + amount >= 100 + pact \
		and victim.bleed_buildup + amount < 100
	if forced:
		_log("   → Rune: Exsanguination opens the vein early (bleedout at %d)" % (
			100 + pact), "#b0a8e0")
	var opened := opener != null
	if opened:
		victim.spend_wound()
	else:
		opened = victim.add_bleed((100 - victim.bleed_buildup) if forced else amount)
	if opened:
		# BATCH BM §2 — SLAUGHTERHOUSE (Berserker, Bloodletting row 8). The
		# meter no longer resets to zero on a bleedout: it falls to the node's
		# value, so the SAME enemy can bleed out repeatedly and every payoff
		# hanging off a bleedout event (Exsanguination's surge, Blood Debt,
		# the Rune of the Slaughterhouse) fires again. Written HERE, immediately after
		# add_bleed has zeroed it, because add_bleed is unit-side and cannot
		# see the party.
		if not victim.is_hero:
			var butcher := _living_hero_with("slaughterhouse")
			if butcher != null:
				victim.bleed_buildup = mini(butcher.slaughterhouse, 99)
				victim.log_bleed_chip()
				_log("   → Talent: Slaughterhouse — the wound stays open (%d)" % \
					victim.bleed_buildup, "#e07070")
		# Exsanguination (capstone): enemy bleedouts hit for 35% instead.
		var exsang := not victim.is_hero \
			and _living_hero_with("exsanguination") != null
		var pact_pct := 0.35 if exsang else (0.15 if pact < 0 else 0.20)
		if full:
			pact_pct = 0.01 * Classes.WOUND_CAP_PCT
		var bleed_dmg := maxi(int(victim.max_hp * pact_pct), 1)
		if victim.is_hero and not victim.is_companion and victim.has_status("unity"):
			var bound := heroes.filter(func(h): return not h.dead)
			if bound.size() > 1:
				# BATCH IS §3a — exactly, the remainder staying with the hero who bleeds out.
				var ub_shares := _split_shares(bleed_dmg, bound, victim)
				_log("   → Unity splits the bleedout's %d across %d souls: %s" % [
					bleed_dmg, bound.size(), _shares_text(ub_shares)], "#e0d060")
				var ub_own := 0
				for ub_sh in ub_shares:
					var h: BattleUnit = ub_sh[0]
					if h == victim:
						ub_own = ub_sh[1]
						continue
					if int(ub_sh[1]) <= 0:
						continue
					if h.take_hit(int(ub_sh[1]), 0).died:
						_stat("hero_deaths")
						_sfx("death", -4.0)
						_log("† %s dies" % h.unit_name, "#e05050")
				bleed_dmg = ub_own
		# BATCH HW §3 — BLOOD DEBT'S MARK IS READ BEFORE THE BLEEDOUT LANDS (ruled: the code goes to
		# the card). A bleedout that kills its bearer clears the body inside `take_hit`, so a read after
		# it found no mark and *every time it bleeds out* skipped the one the Berserker most wants paid.
		var debt_mark: Dictionary = victim.get_status("blood_debt").duplicate()
		# BATCH II §1 — WHAT THE BURST LANDS, asked under the frame standing at its door (the strike's that
		# filled the meter — under the Bloodletting bargain a vowed Cleric's own): its float and its line
		# read it. A burst the vow refuses floats the door's SILENT alone and names the vow, not a figure.
		var bleed_land := _landed(victim, bleed_dmg)
		var bleed_result: Dictionary = victim.take_hit(bleed_dmg, 0)
		if bleed_land > 0:
			victim.float_text("BLEEDOUT %d" % bleed_land, Color(0.9, 0.15, 0.2), true)
		if not victim.is_hero:
			# The battle's bleedout tally — every hero carries the counter.
			for tally_h in heroes:
				tally_h.bleedouts_this_battle += 1
			# feat/fight-modifiers — and the run's tracking.
			if Run.active:
				Run.track_add("enemies_bled_out")
			# BATCH LP §5 — BLOOD LOSS: a body that survives its bleedout is bled white for a while, whoever filled its meter.
			if not victim.dead:
				_apply_status(victim, "blood_loss", BLOOD_LOSS_TURNS)
				# feat/butcher-core — THE FULL WOUND TAKES ITS NEXT TURN: a Stun, so a boss refuses it until Broken by the
				# one check every hard control passes (`_apply_status`), and the turn loop cancels its intent as any Stun does.
				if full:
					_apply_status(victim, "stunned", 1, 0, 0, opener)
			# BATCH LP §6 — RED SACRAMENT (Cleric): the bleedout mends every hero, read off its living wearer — while someone here
			# builds Bleed (`Runes.MECHANIC_READ`: a worn one sits out otherwise, and this read refuses with it).
			var sac_h := _living_hero_with("rune_red_sacrament")
			if sac_h != null and _mech_builds.has("bleed"):
				for sac_t in heroes:
					if sac_t.dead or sac_t.is_companion:
						continue
					var sac_heal := maxi(int(round(sac_t.max_hp * 0.01 * sac_h.rune_red_sacrament)), 1)
					# What the door lands is what is shown and booked (a hero who cannot be healed takes, shows and books none).
					var sac_got: int = sac_t.heal_amount(sac_heal, sac_t != sac_h)
					if sac_got <= 0:
						continue
					_stat_heal(sac_h, sac_got, sac_t)
					sac_t.float_text("+%d Red Sacrament" % sac_got, Color(0.85, 0.25, 0.3))
				_log("   → Red Sacrament: the bleedout mends every hero (%d%% of maximum health)" % sac_h.rune_red_sacrament, "#e05050")
			# BJ §3a: an enemy BLEEDING OUT is the Berserker's signature
			# moment (banked only when one stands — the _sig slice rule).
			_sig("bloodrage")
			# BATCH FK — THE RUNE OF THE SLAUGHTERHOUSE, at the ONE bleedout
			# path in the game. It is here rather than at Gut Rip or at the
			# strike loop for the reason the node three screens up is here: this
			# is where a bleedout IS, so every route to one pays — a meter that
			# filled on its own, Gut Rip's forced burst, the Exsanguination
			# capstone's deeper bite and its chain alike.
			#
			# **IT CHAINS WITH EXSANGUINATION AND IS BOUNDED ANYWAY.** Both hang
			# off this same event, so a capstone Berserker's bleedouts are worth
			# more AND arrive more often — but `free_action_taken` is cleared at
			# his turn start, so the loop is one extra turn per turn regardless
			# of how many wounds open. The rune reads the WEARER through
			# `_living_hero_with`, exactly as the node's own clause does, because
			# `_add_bleed_with_burst` is called from sites that do not carry him.
			#
			# **BATCH LP §4 — AND IT ASKS WHETHER SOMEONE HERE BUILDS BLEED, NOT THE BERSERKER'S ENGINE.** HE §1 gated it on
			# Blood Frenzy; since LP a rune that feeds on a shared mechanic is gated on someone here having a card or core rune
			# equipped that builds it (`Runes.MECHANIC_READ`, the designer's *Build it, Bleed first*), so a bleedout a drafted
			# Hack and Slash or an ally's wolf opened buys him his action. A wearer with no builder here is told it sits out (GX),
			# and this refuses.
			var butcher_rune := _living_hero_with("rune_bleedout_action")
			if butcher_rune != null and _mech_builds.has("bleed") \
					and not butcher_rune.free_action_taken:
				butcher_rune.free_action_taken = true
				_grant_free_action(butcher_rune, "SLAUGHTERHOUSE",
					"Rune: the Slaughterhouse — the bleedout is an opening")
			# BATCH BW — BLOOD DEBT COLLECTS: a heal paid on a marked enemy's
			# bleedout.
			#
			# **THE MARK IS NOT REMOVED.** That is the whole card and it is the
			# clause most likely to be built as one-shot by accident:
			# SLAUGHTERHOUSE re-seeds this meter to 50 rather than 0 a few lines
			# above, so the SAME enemy bleeds out repeatedly and one mark pays
			# three or four times. A `remove_status` here would leave the card
			# working, logging, and quietly worth a quarter of what it says.
			#
			# It reads the mark's stamped `src_name` so a second Berserker
			# cannot collect on the first's debt, and it is resolved LIVE
			# against the living party — a dead Berserker collects nothing.
			# The mark is the one read above the bleedout's hit (HW §3), so the bleedout
			# that kills the bearer pays too.
			if not debt_mark.is_empty():
				var debt_owner := String(debt_mark.get("src_name", ""))
				for creditor in heroes:
					if creditor.dead or creditor.unit_name != debt_owner:
						continue
					var debt_pct: int = maxi(int(debt_mark.get("power", 0)), 0)
					var debt_heal := maxi(int(round(
						creditor.max_hp * 0.01 * debt_pct)), 1)
					creditor.heal_amount(debt_heal)
					# BOOKED THROUGH `_stat_heal`, BC's ONE credit door, because
					# this is an ABILITY's output and abilities are credited.
					_stat_heal(creditor, debt_heal, creditor)
					creditor.float_text("+%d Blood Debt" % debt_heal,
						Color(0.85, 0.2, 0.3))
					_log("   → Blood Debt: %s collects on the mark (+%d HP, %d%% of maximum)" % [
						creditor.unit_name, debt_heal, debt_pct], "#e05050")
		_sfx("crit", -5.0, 0.8)
		if bleed_land > 0:
			_log("   → %s BLEEDS OUT for %d" % [victim.unit_name, bleed_land], "#e05050")
		else:
			_log("   → %s BLEEDS OUT — silenced by %s" % [victim.unit_name, _vow_name()], "#e05050")
		if bleed_result.died:
			_stat("hero_deaths" if victim.is_hero else "enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % victim.unit_name)
			_log("† %s dies" % victim.unit_name, "#e05050")
			if victim.is_companion:
				_on_beast_death(victim)
			elif not victim.is_hero:
				_on_enemy_death(victim)
		# Exsanguination: the burst blood finds a new host — a FULL transfer.
		# Each chain visits an enemy at most once, so a full-buildup wave
		# sweeps the field and stops.
		if not victim.is_hero:
			var t_pct := 1.0 if exsang else 0.0
			if t_pct > 0.0:
				chain_hops.append(victim)
				var hosts: Array = enemies.filter(
					func(e): return _pickable(e) and e != victim and not chain_hops.has(e))
				if not hosts.is_empty():
					var host: BattleUnit = hosts.pick_random()
					var surge := int(round(100.0 * t_pct))
					_log("   → Exsanguination: %d Bleed surges to %s" % [
						surge, host.unit_name], "#e08850")
					_add_bleed_with_burst(host, surge, chain_hops)
	else:
		_log("   → %s: +%d Bleed (%d/%d)" % [victim.unit_name, amount,
			victim.bleed_buildup, Classes.WOUND_CAP if holds else 100], "#e08850")
	_update_talent_chips()


# feat/butcher-core — DO THIS BODY'S WOUNDS HOLD: an enemy's, while a living Warrior holds the core. Asked live at every Bleed,
# so his fall lets the next one burst by the ordinary rule and his rising holds them again.
func _wounds_hold(victim: BattleUnit) -> bool:
	return victim != null and not victim.is_hero and _living_hero_passive("butcher") != null


# Every wound standing re-read as the Butcher falls or rises, and as an enemy stands back up with its meter: the chip says which
# rule it is under. Nothing opens here.
func _reread_wounds() -> void:
	for e in enemies:
		var holds := _wounds_hold(e)
		if e.dead or (holds == e.wounds_hold and (not holds or e.has_status("bleed"))):
			continue
		e.wounds_hold = holds
		if e.bleed_buildup > 0:
			e.log_bleed_chip()


# Unique bonus effects for Perfect skill checks (per ability).
func _apply_perfect_bonus(attacker: BattleUnit, target: BattleUnit, ab: Ability, target_died: bool) -> void:
	match ab.perfect_id:
		"rage":
			attacker.resource = mini(attacker.resource + 10, attacker.max_resource)
			attacker.refresh_bars()
			attacker.float_text("+10 Rage", Color(1.0, 0.5, 0.4))
			_log("   → %s gains +10 Rage" % attacker.unit_name, "#b0a8e0")
		"mana15":
			attacker.resource = mini(attacker.resource + 15, attacker.max_resource)
			attacker.refresh_bars()
			attacker.float_text("+15 Mana", Color(0.5, 0.7, 1.0))
			_log("   → %s restores 15 Mana" % attacker.unit_name, "#b0a8e0")
		"rage5":
			attacker.resource = mini(attacker.resource + 5, attacker.max_resource)
			attacker.refresh_bars()
			attacker.float_text("+5 Rage", Color(1.0, 0.5, 0.4))
			_log("   → %s gains +5 Rage" % attacker.unit_name, "#b0a8e0")
		"focus":
			attacker.resource = mini(attacker.resource + 10, attacker.max_resource)
			attacker.refresh_bars()
			attacker.float_text("+10 Focus", Color(0.6, 0.9, 0.5))
			_log("   → %s gains +10 Focus" % attacker.unit_name, "#b0a8e0")
		"focus20":
			_gain_focus(attacker, 20)
			_log("   → Perfect: %s steadies — +20 Focus" % attacker.unit_name,
				"#b0a8e0")
		"mana":
			attacker.resource = mini(attacker.resource + 10, attacker.max_resource)
			attacker.refresh_bars()
			attacker.float_text("+10 Mana", Color(0.5, 0.7, 1.0))
			_log("   → %s restores 10 Mana" % attacker.unit_name, "#b0a8e0")
		"self_heal":
			var sh_amt := maxi(int(round(attacker.max_hp * 0.05)), 1)
			var sh_got := attacker.heal_amount(sh_amt)
			attacker.float_text("+%d" % sh_got, Color(0.4, 0.9, 0.45))
			_log("   → %s recovers %d HP" % [attacker.unit_name, sh_got], "#b0a8e0")
		"sunder":
			# BATCH IK §3a — A PERFECT SEVER's ARM, AND SUNDER AT ITS OWN STEP AND DURATION: one deep
			# (power 0, the depth a base application lays) for `SUNDER_TURNS`, the turns Crushing Blow
			# lays — so the blow lands and the body it cut takes Sunder. It laid a typed 2 while no
			# card named it; Sever is the one card that does.
			if not target_died:
				_apply_status(target, "sunder", BattleUnit.SUNDER_TURNS, 0, 0, attacker)
		"burn":
			if not target_died:
				_apply_status(target, "burn", 2, 0, _dot_tick("burn", attacker),
					attacker)


# BATCH CM §2 — THE DEFENSIVE CHECK. Returns TRUE on a Perfect brace and false
# on everything else, and that boolean return IS the guarantee the section
# opens with: **pure mitigation**. There is no grade to plumb because there is
# no third outcome — Good and Sloppy are identical, so the only thing the
# strike site can learn from this bar is whether the blow lands for less.
#
# WHEN IT FIRES, and every clause is a refusal that matters:
#   `is_counter` — a counter is a free swing DRAWN BY the hero's own action,
#     not a declared incoming attack, and the offensive bar does not run for one
#     either (every counter call site passes a hardcoded "good"). Excluding them
#     keeps the two bars symmetrical and keeps a retaliation chain from asking
#     for presses nobody chose to be in. REPORTED, because §2 says "every
#     qualifying incoming attack" and this narrows it by one class of attack.
#   `attacker.is_hero` — heroes striking enemies is the other bar's business.
#   `ab.special != ""` — an ability with a special never reaches the ordinary
#     strike loop, which is the only place this mitigation is applied, so a bar
#     there would pause the fight and then reduce nothing. The Bloodcaller's
#     BLOOD TRIBUTE, the enemy attack this clause named, is a passive since KL
#     and strikes nothing. The Hurler's SIEGE STONE is NOT skipped — its `windup` hoists the
#     blow and deals nothing, and the landing comes back through here a turn
#     later as a plain attack copy with no special at all, which is exactly when
#     the brace should be offered.
#   `ab.damage <= 0` — nothing to reduce.
#
# THE POOL IS THE DECLARED TARGET, widened to the whole hero side for an area or
# scatter attack because those pick their victims inside the strike loop, after
# this runs. Being generous there costs nothing: the mitigation is applied per
# strike_target and asks `_has_defensive_check` again, so a bar offered for a
# scatter that then misses the Warden simply reduces nothing.
#
# NO CANCEL BUTTON, and `cancellable` is left at its default rather than passed:
# a hero cannot decline to be attacked.
func _defensive_brace(attacker: BattleUnit, ab: Ability, target: BattleUnit,
		is_counter: bool) -> bool:
	if is_counter or battle_over or attacker == null or attacker.is_hero:
		return false
	if ab.damage <= 0 or ab.special != "":
		return false
	var pool: Array = _hero_side() if (ab.aoe or ab.random_hits > 0) else [target]
	if not pool.any(func(h): return _has_defensive_check(h)):
		return false
	_stat("def_checks")
	# BATCH CM §3 — THE BOT ROLLS ONE ON THE SAME FOOTING IT ROLLS ITS OWN.
	# Without this the Warden is untestable in sims and every incoming hit
	# silently resolves as if the bar had never existed. 20% Perfect, otherwise
	# no mitigation: Sloppy and Good are identical here, so the bot's own 15%
	# Sloppy rate is irrelevant to the outcome and is deliberately not rolled.
	var braced: bool
	# BATCH CQ §1 — `_nobody_can_press()` RATHER THAN `sim or autoplay`, and
	# this is the line the four hung suites were stopped on. A headless suite
	# driving `_resolve` directly is not a sim and not the bot, so it fell to
	# the `else` and awaited a key press that no device exists to send. It now
	# rolls on the same footing the bot does.
	if _nobody_can_press():
		braced = randf() < DEF_BOT_PERFECT
	else:
		# Two statements rather than `await ... == "perfect"`: `await` binds
		# tighter than `==` and the one-liner is correct, but this is the only
		# line in the batch a sim can never exercise, so it is written so that
		# reading it settles the question instead of remembering a precedence
		# table.
		var grade: String = await _run_skill_check(false, "defensive")
		braced = grade == "perfect"
	if braced:
		_stat("def_perfect")
		_resolve_fill(RESOLVE_PER_PERFECT)  # BATCH LB — a Perfect brace is a Perfect press
		# ONE LINE PER ATTACK, HERE RATHER THAN AT THE TWO ARITHMETIC SITES,
		# because those sit inside the strike loop and a doubled three-strike
		# would print the same brace six times. Silent mitigation is mitigation
		# nobody can audit — every other reduction in this file says its name.
		_log("   → Braced: the blow lands for %d%% less and its Break for %d%% less" % [
			int(round((1.0 - DEF_PERFECT_DMG) * 100.0)),
			int(round((1.0 - DEF_PERFECT_BD) * 100.0))], "#7cc8f0")
	return braced


# Healing done, credited to the hero whose KIT produced it — lifesteal a
# debuff grants credits the debuffer, not the striker. Always feeds the
# old aggregate "healing" stat so that line stays comparable.
func _stat_heal(owner, amount: float, healed: BattleUnit = null) -> void:
	if _readout != null:
		_readout.healed(owner, amount)
	_stat("healing", amount)
	# BATCH BU — REPRISAL'S LEDGER RIDES THIS DOOR AND SITS ABOVE THE `sim`
	# GUARD ON PURPOSE. Everything below this line is measurement; the ledger is
	# a shipped ABILITY, and an ability that only worked inside the sim would be
	# an ability no player could ever use (BS's Backblast, whose early return was
	# split for exactly this, and BL's dropped `sim and` in the DoT loop from the
	# other side). The SIM COLUMNS ARE BYTE-UNCHANGED — they still book `amount`,
	# so every contribution row ever measured stays comparable.
	_book_healing(owner, amount, healed)
	# BATCH HF — ABUNDANCE rides the same door, for Reprisal's reason: every heal
	# that names its healer and its recipient arrives here, so a heal a later
	# card adds reaches the rune without anybody remembering to.
	_abundance_shield(owner, healed)
	if not sim or amount <= 0.0:
		return
	var name := _contrib_name(owner)
	if name != "":
		_stat("heal_hero_" + name, amount)


# BATCH HF — ABUNDANCE: HEALING BEYOND AN ALLY'S MISSING HEALTH BECOMES A SHIELD ON
# THEM. The spill is `last_overheal`, which `heal_amount` stamps on the recipient
# and `_book_healing` above already trusts; the healer is the owner this door was
# handed (a name for a Consecration drip, whose caster may have fallen — and a
# fallen Cleric's ground still shields: the drip is still his heal, booked to him,
# and `_hero_named` finds his body where it fell).
# **THE SHIELD ADDS**: it is the `barrier` pipeline every shield in the game rides
# (the absorb, its riders, the prevented ledger), and the overheal is added to
# whatever barrier stands rather than maxed against it — the rune says the spill
# BECOMES a shield, and a max would make most of it become nothing. **IT HOLDS
# TWO TURNS — PROPOSED, NOT RULED**: Blessed Vestments' duration, the one other
# heal that leaves a barrier behind; a standing barrier's longer clock is kept.
# **NO CEILING IS WRITTEN** — how fast it stacks under Consecration is measured
# in `docs/reports/HF.md` §5 and is the designer's to cap or not. A barrier that
# stood with no source takes his name, so what it absorbs credits him; one laid by
# someone else keeps theirs, and its riders (a divine flag, a Mantle) with it.
func _abundance_shield(owner, healed: BattleUnit) -> void:
	if healed == null or not is_instance_valid(healed) or healed.dead \
			or healed.last_overheal <= 0 or healed.overheal_shielded:
		return
	var ab_h: BattleUnit = null
	if owner is BattleUnit:
		ab_h = owner
	elif owner is String:
		ab_h = _hero_named(String(owner))
	if ab_h == null or not is_instance_valid(ab_h) or ab_h.rune_abundance <= 0.0:
		return
	var ab_add := int(round(healed.last_overheal * ab_h.rune_abundance))
	if ab_add <= 0:
		return
	healed.overheal_shielded = true
	var ab_turns := ABUNDANCE_TURNS
	if healed.has_status("barrier") \
			and int(healed.get_status("barrier").get("turns", 0)) < 0:
		ab_turns = -1
	var ab_had := maxi(healed.status_power("barrier"), 0)
	_apply_status(healed, "barrier", ab_turns, ab_had + ab_add, 0, ab_h)
	var ab_st := healed.get_status("barrier")
	if not ab_st.is_empty() and String(ab_st.get("src", "")) == "":
		ab_st["src"] = ab_h.unit_name
	healed.float_text("+%d shield" % ab_add, Color(0.40, 0.85, 0.95))
	_log("   → Rune: Abundance — %s's overheal of %d becomes a shield on %s (%d)" % [
		ab_h.unit_name, healed.last_overheal, healed.unit_name, ab_had + ab_add],
		"#70d878")


# BATCH LV — THE RENEWAL's TICK, MOVED HERE FROM `_run_battle` WORD FOR WORD (KY's reason for the snare's spring: that loop
# cannot be driven headlessly), with Overflowing Grace after it.
func _renewal_tick(u: BattleUnit) -> void:
	if not u.has_status("renewal"):
		return
	# The tick was snapshotted at cast: 15% of the caster's max HP.
	var ren_stat := u.get_status("renewal")
	var ren_amt := maxi(int(ren_stat.get("tick", 15)), 1)
	# A heal refused outright leaves the last heal's spill standing, which no ward may be made of.
	u.last_overheal = 0
	var ren_got := u.heal_amount(ren_amt, true)
	u.float_text("+%d" % ren_got, Color(0.45, 0.9, 0.5))
	_log("%s regenerates %d HP (Renewal)" % [u.unit_name, ren_got], "#70d878")
	# Batch W: ticks are the caster's healing too (src stamped at
	# cast; pre-W the "healing" line never counted ticks at all).
	_stat_heal(String(ren_stat.get("src_name", "")), ren_got, u)
	_overflowing_grace(u)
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


# ══ feat/mender-core — THE MENDER, THE CLERIC'S RENEWAL CORE ═════════════════════════════════════════════════════════
# HIS HEAL LEAVES RENEWAL on the hero it healed, once the heal has landed: the real status, laid as the Renewal card lays it
# (`_special_renewal`: the healer's terms at the cast, On the Mend and Blessed Vestments riding it), at the core's own share and
# turns. It never takes a better one: what stands is kept when it has more healing left, its tick times its turns (Bloom's
# count), and is replaced whole otherwise, so the two are never added.
func _mender_lays(cleric: BattleUnit, hero: BattleUnit) -> void:
	if not cleric.has_engine("mender") or not hero.is_hero or hero.is_companion or hero.dead:
		return
	var tick := maxi(int(round(cleric.max_hp * 0.01 * Classes.MENDER_RENEWAL_PCT * _healing_done_mult(cleric))), 1)
	var turns := hero.laid_turns(Classes.MENDER_RENEWAL_TURNS + cleric.sanctity_turn_bonus())
	var had := hero.get_status("renewal")
	if not had.is_empty():
		var left := maxi(int(had.get("tick", 15)), 1) * int(had.turns)
		var whole := tick * turns
		if int(had.turns) < 0 or left > whole:
			var words := "the battle's" if int(had.turns) < 0 else str(left)
			_log("   → Rune of the Mender (core): %s's Renewal has more left to heal (%s to %d) and stays" % [hero.unit_name, words, whole], "#70d878")
			return
	_apply_status(hero, "renewal", Classes.MENDER_RENEWAL_TURNS, 0, tick, cleric)
	hero.update_status("renewal", "R+", "Renewal: restores %d HP at the start\nof each turn (%d%% of the caster's\nmax health)." % [
		tick, Classes.MENDER_RENEWAL_PCT], -1, turns)
	var st := hero.get_status("renewal")
	st["mend"] = cleric.on_mend_pct
	st["ward"] = cleric.vestments_pct
	_log("   → Rune of the Mender (core): Heal leaves Renewal on %s — %d HP/turn for %s" % [hero.unit_name, tick,
		BattleUnit.turns_words(turns)], "#70d878")


# A blow of an enemy's attack took health from the hero it struck: he is noted once, however many strikes land. A share of the
# blow another hero carried (Sacred Resolve, Steadfast, a vow) is no hit on him.
func _mender_notes(bled: Array, victim: BattleUnit, lost: int) -> void:
	if lost > 0 and victim.is_hero and not victim.is_companion and not bled.has(victim):
		bled.append(victim)


# THE EARLY HEAL, once the attack has landed on everyone and everything it drew has answered: each hero it took health from and who
# still stands has his Renewal's next heal now, through the one tick, for one of its turns. It asks a living Mender here, after
# the attack, so a blow that fells him answers nobody.
func _mender_answers(bled: Array) -> void:
	if battle_over or bled.is_empty() or _living_hero_passive("mender") == null:
		return
	var due: Array = bled.filter(func(h): return not h.dead and h.has_status("renewal"))
	if due.is_empty():
		return
	await _wait(0.6)  # the blow's own number has risen clear by then
	_sfx("heal", -6.0, 1.15)
	for h in due:
		_log("   → Rune of the Mender (core): the blow calls %s's Renewal early" % h.unit_name, "#70d878")
		_renewal_tick(h)
		h.spend_renewal_turn()
		h.float_text("RENEWAL", Color(0.45, 0.9, 0.5))
		if not sim:
			h.mend_react()


# Does this hero's Renewal answer a hit: while a living hero holds the core. Its chip says so, re-read as a hero falls or rises.
func _mender_stands_for(u: BattleUnit) -> bool:
	return u.is_hero and not u.is_companion and _living_hero_passive("mender") != null


func _reread_menders() -> void:
	for h in heroes:
		var early := _mender_stands_for(h)
		if early != h.renewal_early:
			h.renewal_early = early
			h._refresh_chips()


# BATCH LV — OVERFLOWING GRACE (Cleric): THE HEALTH A RENEWAL HEALS PAST FULL BECOMES A WARD ON ITS BEARER, to a share of the
# bearer's own maximum. Called by the Renewal's tick and by Bloom's harvest of one, and by nothing else, so an ordinary heal
# never feeds it; whoever laid the Renewal. A body holds ONE `barrier`, so it tops up whatever ward stands to the cap and never
# past it, and leaves a larger ward as it is. Abundance may have shielded this same spill already (`overheal_shielded`): one
# spill is one ward.
func _overflowing_grace(u: BattleUnit) -> void:
	if u == null or u.dead or not u.is_hero or u.is_companion or u.last_overheal <= 0 or u.overheal_shielded \
			or not _mech_builds.has("renewal"):
		return
	var og_h := _living_hero_with("rune_overflowing_grace")
	if og_h == null:
		return
	var had := maxi(u.status_power("barrier"), 0)
	var cap := int(round(u.max_hp * 0.01 * og_h.rune_overflowing_grace))
	var to := mini(had + u.last_overheal, cap)
	if to <= had:
		return
	u.overheal_shielded = true
	var turns := OVERFLOWING_GRACE_TURNS
	if u.has_status("barrier") and int(u.get_status("barrier").get("turns", 0)) < 0:
		turns = -1
	_apply_status(u, "barrier", turns, to, 0, og_h)
	var st := u.get_status("barrier")
	if not st.is_empty() and String(st.get("src", "")) == "":
		st["src"] = og_h.unit_name
	u.float_text("+%d ward" % (to - had), Color(0.40, 0.85, 0.95))
	_log("   → Rune: Overflowing Grace — the Renewal's overflow wards %s (%d, of %d at most)" % [u.unit_name, to, cap],
		"#70d878")


# BATCH LV — BRAND OF JUDGMENT: EACH ATTACK THE BRANDED ENEMY MAKES ON A HERO LAYS RUIN ON ITSELF — once an attack, however many
# heroes or strikes, and whether or not it lands (*every time it attacks*). Asked as `_resolve` ends, so the attack that lays it
# is not worsened by it. A counter it makes is no attack of its own (a brace's strike back); a wind-up's blow and a Corpse
# Explosion's plain copy are.
func _brand_judges(attacker: BattleUnit, ab: Ability, target: BattleUnit, is_counter: bool) -> void:
	if attacker == null or attacker.is_hero or attacker.dead or is_counter or battle_over or ab.damage <= 0 \
			or ab.special != "" or target == null or not target.is_hero or not attacker.has_status("judgment_brand"):
		return
	if target.is_companion and not ab.aoe and ab.random_hits == 0:
		return
	_log("   → Brand of Judgment: %s attacks the heroes (+%d Ruin)" % [attacker.unit_name, JUDGMENT_BRAND_RUIN], "#a050b0")
	_gain_ruin(attacker, JUDGMENT_BRAND_RUIN)


# BATCH BQ — UNDYING VIGIL's fork. Fired from `heal_amount` for the WARDED ally
# with the healing that actually LANDED, and it does two things unit.gd cannot:
# it looks at the board, and it heals somebody else.
#
# THE SECOND ALLY IS CHOSEN, NOT SUPPLIED, AND THE CHOICE IS THE ABILITY. It is
# the living hero on the LOWEST health fraction among those strictly below the
# warded ally — so the ward genuinely spreads DOWNWARD and can never re-heal
# the ally who was just healed. With nobody below them the fork simply does not
# happen, which is correct and is why the card says "a second ally at lower
# health" rather than "another ally".
func _on_vigil_heal(healed: BattleUnit, amount: int) -> void:
	if _vigil_forking or healed == null or amount <= 0:
		return
	var share := maxi(int(round(amount * VIGIL_SHARE)), 1)
	var ratio := healed.hp / float(maxi(healed.max_hp, 1))
	var pool: Array = heroes.filter(func(h):
		return not h.dead and not h.is_companion and h != healed \
			and h.hp / float(maxi(h.max_hp, 1)) < ratio)
	if pool.is_empty():
		return
	var second: BattleUnit = _lowest_hp(pool)
	_vigil_forking = true
	var got := second.heal_amount(share, true)
	_vigil_forking = false
	if got <= 0:
		return
	second.float_text("+%d" % got, Color(0.95, 0.90, 0.70))
	_stat_heal(String(healed.get_status("vigil").get("src_name", "")), got, second)
	_log("   → Undying Vigil: the mending reaches %s as well (+%d)" % [
		second.unit_name, got], "#e8d890")


# BATCH BC §1 — THE ONE PLACE A DEVOUT HEAL IS BOOKED. His contribution has
# been an aggregate since Batch W and two batches have now aimed a fix at a
# term inside it without knowing which term was load-bearing. Every heal his
# kit produces goes through here with its term named, so the report can print
# the parts rather than the sum — and so the parts can never disagree with the
# total, which they would the moment a site banked one and forgot the other.
func _devout_heal(owner, amount: float, term: String,
		healed: BattleUnit = null) -> void:
	_stat_heal(owner, amount, healed)
	if sim and amount > 0.0:
		_stat("faith_heal_" + term, amount)


# The one way Resolve comes in. What the cap refuses is wasted, and counted.
func _resolve_fill(points: int) -> void:
	if points <= 0:
		return
	var got := mini(points, maxi(RESOLVE_CAP - resolve, 0))
	resolve += got
	resolve_ledger["generated"] += points
	resolve_ledger["banked"] += got
	resolve_ledger["wasted"] += points - got
	_refresh_resolve_strip()


# The one way Resolve goes out: a call's price.
func _resolve_pay(points: int) -> void:
	if points <= 0:
		return
	resolve = maxi(resolve - points, 0)
	resolve_ledger["spent"] += points
	_refresh_resolve_strip()


# The one door a call passes, the button's and the bot's: pays, resolves, says so. False when nothing was called (a refusal, or
# Rise Again's pick withdrawn — nothing is paid before the pick).
func _resolve_call(u: BattleUnit, move: String) -> bool:
	if _resolve_refusal(u, move) != "":
		return false
	var fallen: BattleUnit = null
	if move == "rise":
		var down := heroes.filter(func(h): return h.dead)
		fallen = down[0]
		_target_what = String(RESOLVE_NAMES[move])  # BATCH LL §3 — the target line names the call
		if down.size() > 1 and not autoplay:
			fallen = await _pick_target(down)
		if fallen == null or not fallen.dead or _resolve_refusal(u, move) != "":
			return false
	resolve_used = true
	var price := _resolve_price(move)
	_resolve_pay(price)
	resolve_calls[move] = int(resolve_calls.get(move, 0)) + 1
	_istat("resolve_" + move)
	match move:
		"stand":
			for h in heroes:
				if not h.dead:
					_apply_status(h, "stand_together", RESOLVE_STAND_TURNS, 0, 0, u)
			_sfx("potion", -6.0, 0.9)
			u.float_text("STAND TOGETHER", RESOLVE_COLOR, false, true)
			_message("The heroes stand together!")
			_log("Resolve: %s calls Stand Together — every hero takes %d%% less from blows for %s (%d Resolve)" % [
				u.unit_name, int(round(RESOLVE_STAND_CUT * 100)), _laid_words(u, RESOLVE_STAND_TURNS), price], "#e8c060")
		"press":
			for h in heroes:
				if h.dead:
					continue
				var pull: float = BASIC_DELAY * RESOLVE_PRESS_SWING * 100.0 / h.effective_speed()
				if h == u:
					_resolve_press_owed = pull
				else:
					h.next_time = maxf(h.next_time - pull, _clock)
			_sfx("potion", -8.0, 1.2)
			u.float_text("PRESS ON", RESOLVE_COLOR, false, true)
			_message("The heroes press on!")
			_log("Resolve: %s calls Press On — every hero's next turn comes %d%% of a basic swing sooner (%d Resolve)" % [
				u.unit_name, int(round(RESOLVE_PRESS_SWING * 100)), price], "#e8c060")
			_rebuild_turn_bar()
		"rise":
			_resolve_rose = true
			fallen.revive(RESOLVE_RISE_PCT)
			fallen.next_time = u.next_time + BASIC_DELAY * 100.0 / fallen.effective_speed()
			_sfx("heal", -4.0, 0.65)
			fallen.float_text("RISES AGAIN", RESOLVE_COLOR, false, true)
			_message("%s rises again!" % fallen.unit_name)
			_log("Resolve: %s calls Rise Again — %s stands up at %d%% health (%d Resolve)" % [
				u.unit_name, fallen.unit_name, int(round(RESOLVE_RISE_PCT * 100)), price], "#e8c060")
			_rebuild_turn_bar()
	return true


# Press On's pull on the hero that called it, once its action has set its next turn; never before now.
func _resolve_press_settle(u: BattleUnit) -> void:
	if _resolve_press_owed <= 0.0:
		return
	var owed := _resolve_press_owed
	_resolve_press_owed = 0.0
	if u == null or u.dead:
		return
	u.next_time = maxf(u.next_time - owed, _clock)
	_rebuild_turn_bar()


# BATCH LV — BREAKING TIDE (a crest rune): AN ENEMY BREAKS AND EVERY HERO's NEXT TURN COMES SOONER, by a share of the wait he has
# left. Asked at the one door every Break of the warband passes (`_on_unit_broke`), whoever broke it. The hero whose turn it is
# has no next turn yet, so his is owed and paid as the next unit is chosen (`_tide_settle`).
func _breaking_tide() -> void:
	var bt_h := _living_hero_with("rune_breaking_tide")
	if bt_h == null or battle_over:
		return
	var keep := 1.0 - 0.01 * bt_h.rune_breaking_tide
	for h in heroes:
		if h.dead or h.is_companion or is_inf(h.next_time):
			continue
		if h == active_unit:
			if _tide_unit != h:
				_tide_unit = h
				_tide_mult = 1.0
			_tide_mult *= keep
		elif h.next_time > _clock:
			h.next_time = _clock + (h.next_time - _clock) * keep
	_log("   → %s — every hero's next turn comes %d%% sooner" % [
		Runes.display_name(Runes.config("breaking_tide")), bt_h.rune_breaking_tide], "#c070e0")


# What the tide owes the hero whose turn just ended, paid off the wait his action set, before the next unit is chosen.
func _tide_settle() -> void:
	var u := _tide_unit
	var keep := _tide_mult
	_tide_unit = null
	_tide_mult = 1.0
	if u == null or not is_instance_valid(u) or u.dead or is_inf(u.next_time) or u.next_time <= _clock:
		return
	u.next_time = _clock + (u.next_time - _clock) * keep
