# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE SIM BOT's ROTATION: what the bot casts and at whom (`_autoplay_pick` and its kin).
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_specials_enemy.gd"

# Simple hero policy for automated battles: heal when hurt, spend when able,
# focus the weakest (preferring Broken) enemy.
# BATCH BO §5 — THE BOT AND THE DRAFTED ABILITIES, IN ONE PLACE RATHER THAN
# NINE. Every spec's rotation below is hand-authored and names its own kit, so
# a drafted ability would never be cast at all — and a spec whose new cards
# never fire is a spec the sim and live autoplay cannot verify.
#
# THE HOOK IS DELIBERATELY THE LOWEST PRIORITY THERE IS: the real rotation runs
# FIRST and is substituted only when it came back with the free basic attack,
# i.e. when the bot had nothing it wanted to do anyway. That gives live
# coverage without re-weighting a single existing rotation, so no measurement
# taken before this batch stops being comparable. It is NOT a policy for
# playing these abilities well; authoring that is each ability's own tuning
# pass, in play, per the batch's testing scope.
func _autoplay_pick(u: BattleUnit) -> Array:
	# feat/butcher-core — THE BUTCHER'S DECISION IS THE BASTION'S BELOW, asked first: a held wound waits on his basic attack.
	var bu_pick := _bot_butcher_pick(u)
	if not bu_pick.is_empty():
		return bu_pick
	# BATCH GO — THE BASTION'S ONE DECISION IS WHEN TO SPEND A TURN ON THE BASIC,
	# and no rotation below ever makes it: each prefers a card and falls back to
	# the basic only when nothing else is worth casting. So a bank at least as
	# large as the basic's own blow is spent before any rotation is asked — BO §5's
	# rule that a sim must measure a hero who plays what he holds.
	var rd_pick := _bot_redoubt_pick(u)
	if not rd_pick.is_empty():
		return rd_pick
	# BATCH KS §2 — THE BOT THAWS THE ENTOMBED FIRST (a POLICY, DV40): a hero holding a castable Unburden or Dispel casts it on
	# an Entombed hero before anything else its policy would pick.
	var ks_thaw := _bot_thaw_pick(u)
	if not ks_thaw.is_empty():
		return ks_thaw
	# BATCH KT §2 — THE BOT HEEDS THE EDICT (a POLICY, DV41): while an Edict stands it uses its basic attack at its mark.
	var kt_edict := _bot_edict_pick(u)
	if not kt_edict.is_empty():
		return kt_edict
	var pick := _autoplay_pick_kit(u)
	# **BATCH IV §3 — THE ROTATION's PICK ASKS THE PLAYER's DOOR (DV05).** `_resolve` asks none, so a
	# pick that reaches it is paid and resolved: a gate added to `_ability_usable` reached the drafted
	# hook and the kit branch, which ask it, and never a rotation arm — Guard Change under Formless
	# (DV06) and Mass Hysteria onto a warband that holds it (DV07) were cast where the player's button
	# is dark. A pick the door refuses falls back to the basic, as an arm that found nothing to cast
	# does, so the kit card and the drafted hook below are still asked. Every door reaches the bot.
	if not pick.is_empty() and pick[0] != u.abilities[0] and not _ability_usable(u, pick[0]):
		var fb_foes := enemies.filter(func(e): return _pickable(e))
		# BATCH KE §2 — the mark passes over a Rootbound body while another stands (`_bot_mark_pool`).
		var fb_mark := _bot_mark_pool(fb_foes)
		var fb_broken := fb_mark.filter(func(e): return e.broken)
		pick = [u.abilities[0], _lowest_hp(fb_broken) if not fb_broken.is_empty() else _lowest_hp(fb_mark)]
	if pick.is_empty() or pick[0] != u.abilities[0]:
		return pick
	var kit_pick := _bot_class_kit_pick(u)
	if not kit_pick.is_empty():
		return kit_pick
	var drafted := _bot_drafted_pick(u)
	return drafted if not drafted.is_empty() else pick


# ══ BATCH GN §4 — THE CLASS KIT HAS A CLASS-LEVEL BRANCH ══════════════════════
#
# **EVERY HERO HOLDS HIS CLASS'S THREE, WHATEVER ENGINE HE HOLDS OR DOES NOT.**
# The rotation above keys on engines for the Warrior and on card names for the
# other three, so before GN the bot cast Bloodlust only under Blood Frenzy,
# Mocking Blow only under Heavy Plating, and Powershot, Tripwire and Magic Burst
# never; the Mage's and the Cleric's kit cards were cast only as drafted filler.
# **A kit the bot does not cast makes every sim figure a measurement of a hero
# who does not use his own kit.**
#
# **IT SITS WHERE THE DRAFTED HOOK SITS, ONE STEP ABOVE IT** (BO §5's shape):
# it is consulted only when the rotation came back with the free basic attack,
# so no engine rotation is re-weighted, and it comes before the drafted hook
# because a guaranteed card is the hero's own. The drafted hook skips kit cards,
# so this is the one place the bot decides them. Each card is cast when it has
# something to do — the same honesty rule as the drafted refinements.
func _bot_class_kit_pick(u: BattleUnit) -> Array:
	var foes := enemies.filter(func(e): return _pickable(e))
	if foes.is_empty():
		return []
	var allies := heroes.filter(func(h): return not h.dead and not h.is_companion)
	# BATCH KE §2 — the mark passes over a Rootbound body while another stands (`_bot_mark_pool`).
	var mark_foes := _bot_mark_pool(foes)
	var broken_foes := mark_foes.filter(func(e): return e.broken)
	var mark: BattleUnit = _lowest_hp(broken_foes) if not broken_foes.is_empty() \
		else _lowest_hp(mark_foes)
	match u.hero_key:
		"warrior":
			# The taunt is his only guard for the others; it goes up whenever
			# no enemy is already held to him (the Warden rotation's own test).
			var ck_mock := _bot_kit_card(u, "Mocking Blow")
			var ck_me := heroes.find(u)
			if ck_mock != null and not foes.any(func(e): \
					return e.has_status("mocked") and e.status_power("mocked") == ck_me):
				return [ck_mock, mark]
			# BATCH GS §2 — POMMEL STRIKE TOOK BLOODLUST'S PLACE IN THE KIT, AND
			# BLOODLUST'S CASE WENT WITH IT (it is the Berserker's enabler now, and
			# his rotation casts it). The Stun is the card's payload and a boss
			# resists it until Broken, so it goes where the Stun can land — the
			# Swordmaster rotation's own test.
			var ck_pommel := _bot_kit_card(u, "Pommel Strike")
			if ck_pommel != null and not (mark.is_boss and not mark.broken):
				return [ck_pommel, mark]
			var ck_crush := _bot_kit_card(u, "Crushing Blow")
			if ck_crush != null and not mark.has_status("sunder"):
				return [ck_crush, mark]
		"mage":
			var ck_ward := _bot_kit_card(u, "Nexus Ward")
			if ck_ward != null and not u.has_status("barrier") \
					and (u.hp < u.max_hp * 0.6 or foes.size() >= 3):
				return [ck_ward, u]
			# The weakness pays for three turns, so it wants an enemy that will
			# still be standing — the healthiest one not already weakened (Arcane
			# Echo's reason).
			var ck_burst := _bot_kit_card(u, "Magic Burst")
			if ck_burst != null:
				var ck_fresh := foes.filter(func(e): return not e.has_status("elem_weak"))
				if not ck_fresh.is_empty():
					var ck_bt: BattleUnit = ck_fresh[0]
					for ck_e in ck_fresh:
						if ck_e.hp > ck_bt.hp:
							ck_bt = ck_e
					return [ck_burst, ck_bt]
			var ck_miss := _bot_kit_card(u, "Magic Missiles")
			if ck_miss != null:
				return [ck_miss, mark]
		"cleric":
			var ck_mend := _bot_kit_card(u, "Heal")
			var ck_low := allies.filter(func(h): return h.hp < h.max_hp * 0.5)
			if ck_mend != null and not ck_low.is_empty():
				return [ck_mend, _lowest_hp(ck_low)]
			var ck_lift := _bot_kit_card(u, "Unburden")
			if ck_lift != null:
				var ck_afflicted := allies.filter(
					func(h): return not _cleansable_debuffs(h).is_empty())
				if not ck_afflicted.is_empty():
					return [ck_lift, _lowest_hp(ck_afflicted)]
			var ck_hurt := allies.filter(func(h): return h.hp < h.max_hp * 0.8)
			var ck_bless := _bot_kit_card(u, "Consecration")
			if ck_bless != null and ck_hurt.size() >= 2 \
					and not allies.any(func(h): return h.has_status("consecration")):
				return [ck_bless, u]
			if ck_mend != null and not ck_hurt.is_empty():
				return [ck_mend, _lowest_hp(ck_hurt)]
		"hunter":
			# Aimed at the Lethal Aim holder's mark, so a switch never clears his
			# Focus (AZ §7's rule reaches the kit too).
			var ck_mark := _focus_mark(u, mark)
			# BATCH HB — SUMMON COMPANION TOOK TRIPWIRE'S KIT SLOT, AND ITS CASE
			# TOOK TRIPWIRE'S PLACE HERE (Tripwire is a drafted card now, and the
			# drafted hook casts it). The rotation's hunter branch above already
			# summons FIRST for every Hunter, so this is the class branch's copy
			# of that rule for the one card it owns: with nothing standing, call a
			# companion — the rotation's own preference order, through the same
			# `_summon_choice` the player's picker builds the calls with.
			if Classes.class_kit_holds(u.hero_key, Classes.PET_CARD) \
					and _beasts(u).is_empty():
				for ck_kind in BOT_PET_ORDER:
					var ck_call := _summon_choice(u, ck_kind)
					if ck_call != null and _ability_usable(u, ck_call):
						return [ck_call, u]
			var ck_snare := _bot_kit_card(u, "Snare Trap")
			if ck_snare != null and not ck_mark.has_status("snared"):
				return [ck_snare, ck_mark]
			var ck_power := _bot_kit_card(u, "Powershot")
			if ck_power != null:
				return [ck_power, ck_mark]
	return []


# A kit card this hero holds and may cast now, or null. `_ability_usable` is the
# player's door — cost, cooldown and every gate — so the bot and the button
# cannot disagree.
func _bot_kit_card(u: BattleUnit, card_name: String) -> Ability:
	if not Classes.class_kit_holds(u.hero_key, card_name):
		return null
	var ab := _find_ability(u, card_name)
	if ab == null or not _ability_usable(u, ab):
		return null
	return ab


# A usable drafted ability and a sane target for it, or [] when there is none.
# Targeting mirrors what `_player_turn` would do with the same ability: an
# ally-facing card goes to whoever needs it, everything else to the mark the
# rotation had already chosen. Self-casts and area attacks resolve their own
# targets, so what is returned for those is never read.
func _bot_drafted_pick(u: BattleUnit) -> Array:
	var foes := enemies.filter(func(e): return _pickable(e))
	if foes.is_empty():
		return []
	# BATCH IS §4 — THE BOT's ALLY POOLS ARE HEROES-ONLY WHERE THE PLAYER's PICKER ADMITS A COMPANION, AND THAT IS
	# NOT REPAIRED HERE: every grade of the severity ladder, every band and every band's mean was measured through
	# this bot, and a constant bias cancels in a comparison where a change mid-ladder does not. The batch that
	# widens these pools re-measures the ladder in the same batch, or retires it (`CLAUDE.md`'s ladder block).
	var allies := heroes.filter(func(h): return not h.dead and not h.is_companion)
	for ab in u.abilities:
		# BATCH HB — TRIPWIRE IS DRAFTED SINCE HB AND ITS ONE DEFINITION STAYS IN
		# THE SURVIVALIST'S TABLE, which `draft_ability` does not read — the reason
		# GS's twenty-nine returned cards are invisible to this hook (GS's finding,
		# reported there). It is let through by its special, because it is the one
		# of them this hook has a case for (below): the case the class branch gave
		# it while it was a kit card, so HB's move does not undo GN's.
		if Classes.draft_ability(ab.display_name) == null and ab.special != "tripwire":
			continue
		# BATCH GN — a class-kit card is the class branch's, above, even where
		# its one definition still lives among the drafted ones.
		if Classes.class_kit_holds(u.hero_key, ab.display_name):
			continue
		if not _ability_usable(u, ab):
			continue
		# BATCH HB — TRIPWIRE IS DRAFTED NOW, AND IT KEEPS THE TEST THE CLASS
		# BRANCH GAVE IT WHILE IT WAS A KIT CARD: rig the ground only when it is
		# not already rigged and a melee enemy stands to walk into it. Targeting
		# honesty (BO §5), not a rotation — a wire with no melee enemy to answer
		# is a turn that reads as the card doing nothing.
		if ab.special == "tripwire":
			if u.has_status("tripwire") or not foes.any(func(e): return not e.is_ranged):
				continue
			return [ab, u]
		# BATCH LV — the two that take no target wait until they would do something: a Bloom until a hero is hurt, and a brand
		# goes to the hardest hitter not yet branded (Penance's reason, below).
		if ab.special == "bloom" and not allies.any(func(h): return h.hp < h.max_hp * 0.8):
			continue
		if ab.special == "judgment_brand":
			var jb_pool := foes.filter(func(e): return not e.has_status("judgment_brand"))
			if jb_pool.is_empty():
				continue
			var jb_pick: BattleUnit = jb_pool[0]
			for jb_e in jb_pool:
				if jb_e.attack > jb_pick.attack:
					jb_pick = jb_e
			return [ab, jb_pick]
		if ab.target == Ability.Target.ALLY:
			# BATCH BP: Covering Guard is for SOMEONE ELSE, so the bot's pool is
			# narrowed exactly as `_player_turn`'s picker is. Two sites, one
			# rule — and `_ability_usable` refuses the cast outright when he is
			# the last one standing, so all three agree.
			if ab.special == "covering_guard":
				var cg_pool := allies.filter(func(h): return h != u)
				if cg_pool.is_empty():
					continue
				return [ab, _lowest_hp(cg_pool)]
			# BATCH BR — RALLY IS FOR SOMEONE ELSE, the third of the three
			# sites that say so. Hand it to whoever is FURTHEST from acting:
			# a turn given to the hero who was about to act anyway buys
			# nothing, which is the one way the bot could make this card look
			# inert in a smoke test.
			if ab.special == "rally_ally":
				var rl_pool := allies.filter(func(h): return h != u)
				if rl_pool.is_empty():
					continue
				var rl_pick: BattleUnit = rl_pool[0]
				for rl_h in rl_pool:
					if rl_h.next_time > rl_pick.next_time:
						rl_pick = rl_h
				return [ab, rl_pick]
			# BATCH BU — RECANT WANTS THE EMPTIEST HERO, NOT THE MOST WOUNDED.
			# `_lowest_hp` is the ordinary ally pick and it is exactly wrong
			# here: the hero on 20% health is very often the one who has not
			# cast anything, and handing 30% of a full bar back reads as the
			# card doing nothing. Lowest resource FRACTION, and skipped
			# entirely when nobody has spent anything.
			if ab.special == "recant":
				var rc_pool := allies.filter(func(h): \
					return h.max_resource > 0 and h.resource < h.max_resource)
				if rc_pool.is_empty():
					continue
				var rc_pick: BattleUnit = rc_pool[0]
				for rc_h in rc_pool:
					if float(rc_h.resource) / float(rc_h.max_resource) \
							< float(rc_pick.resource) / float(rc_pick.max_resource):
						rc_pick = rc_h
				return [ab, rc_pick]
			# BATCH BU — FORTIFIED SPIRIT NEVER LANDS ON AN ALLY ALREADY
			# CARRYING IT. A re-cast unwinds the standing loan and lays a fresh
			# one, which is correct behaviour and a wasted turn: the bot would
			# otherwise re-lend to the same body every four turns and no second
			# ally would ever be covered.
			if ab.special == "fortified_spirit":
				var fs_pool := allies.filter(func(h): \
					return not h.has_status("fortified"))
				if fs_pool.is_empty():
					continue
				return [ab, _lowest_hp(fs_pool)]
			# BATCH CE — MANTLE NEVER LANDS ON AN ALLY ALREADY WEARING A SHIELD.
			# `_grant_divine_shield` merges into a standing barrier (Layered
			# Faith adds to it, `add_status` otherwise maxes it), which would
			# overwrite a live mantle's remaining passes with this cast's — so
			# the bot would spend a turn shortening its own chain. Fortified
			# Spirit's refinement exactly, through a different door.
			if ab.special == "mantle":
				var mn_pool := allies.filter(func(h): \
					return not h.has_status("barrier"))
				if mn_pool.is_empty():
					continue
				return [ab, _lowest_hp(mn_pool)]
			if ab.special == "aegis_reversal":
				for h in allies:
					var st: Dictionary = h.get_status("barrier")
					if not st.is_empty() and bool(st.get("divine", false)) \
							and int(st.get("power", 0)) > 0:
						return [ab, h]
				continue
			return [ab, _lowest_hp(allies)]
		# BATCH BQ — DISPEL PICKS ITS OWN SIDE, which is the one card here whose
		# target is not decided by `ab.target`. Ally first (an affliction the
		# party is wearing is the common case and the half that always has
		# something to do), enemy second, and it is SKIPPED ENTIRELY when
		# neither side is wearing anything — a Dispel into an empty board is a
		# wasted turn, and unlike the player the bot cannot look and decline.
		if ab.special == "dispel":
			var dp_ally := allies.filter(
				func(h): return not _cleansable_debuffs(h).is_empty())
			if not dp_ally.is_empty():
				return [ab, _lowest_hp(dp_ally)]
			var dp_foe := foes.filter(
				func(e): return not _dispellable_buffs(e).is_empty())
			if not dp_foe.is_empty():
				return [ab, dp_foe[0]]
			continue
		# Rimebinding wants a target that is not already the prison it copies.
		if ab.special == "rimebinding":
			var free_foes := foes.filter(func(e): return not _is_held(e))
			if free_foes.is_empty():
				continue
			return [ab, _lowest_hp(free_foes)]
		# BATCH BT — THREE TARGETING REFINEMENTS, each closing a case where the
		# DEFAULT mark would make the card read as inert in a smoke test. This is
		# targeting honesty, not a rotation: NONE of the nine is added to
		# `_autoplay_pick_kit`, so no existing rotation is re-weighted and no
		# measurement taken before this batch stops being comparable (BO §5's
		# rule, kept unchanged by BP, BQ and BR).
		#
		# STOKE and FUNERAL PYRE both read ONE enemy's Burn — one doubles it, one
		# eats it — so both want the DEEPEST stack on the field. `mark` is the
		# lowest-health enemy, which is very often the one carrying no fire at all.
		if ab.display_name == "Stoke" or ab.special == "funeral_pyre":
			var bt_ripest: BattleUnit = null
			var bt_turns := 0
			for bt_e in foes:
				var bt_left := int(bt_e.get_status("burn").get("turns", 0))
				if bt_left > bt_turns:
					bt_turns = bt_left
					bt_ripest = bt_e
			if bt_ripest != null:
				return [ab, bt_ripest]
			# Stoke still lands its 25% on anything, so it falls through to the
			# ordinary mark; the Pyre never reaches here at all, because its gate
			# refuses an unlit field outright.
		# ARCANE ECHO marks an enemy for THREE TURNS, so it wants one that will
		# still be standing to answer them. Aimed at `mark` — the lowest-health
		# enemy, i.e. the one about to die — it would spend its whole window on a
		# corpse, which is Rally's problem arriving through a different door.
		if ab.display_name == "Arcane Echo":
			var ae_pick: BattleUnit = foes[0]
			for ae_e in foes:
				if ae_e.hp > ae_pick.hp:
					ae_pick = ae_e
			return [ab, ae_pick]
		# BATCH BU — TWO MORE OF THE SAME SHAPE, and both are the Arcane Echo
		# case exactly: a card whose payload arrives over the NEXT few turns
		# aimed at the enemy about to die spends its whole window on a corpse.
		#
		# SUFFERING drips for four of the target's own turns and TRANSFERENCE
		# is the card that exists to move a mark OFF something about to die, so
		# both want the enemy still standing at the end of it — the highest
		# health on the field, which on a boss node is the boss.
		if ab.special in ["suffering", "transference"]:
			var bu_pick: BattleUnit = foes[0]
			for bu_e in foes:
				if bu_e.hp > bu_pick.hp:
					bu_pick = bu_e
			# Transference must not name its own source: moving a pile onto the
			# body it already sits on is a no-op the ability refuses anyway, and
			# the bot should not spend the turn discovering that.
			# BATCH IM §3b — the pick's one answer, `_enemy_pick_pool`: a body the picker offers is one another
			# enemy's mark can move onto, so the highest health is aimed at only while it is such a body.
			if ab.special == "transference" and not _enemy_pick_pool(u, ab, foes).has(bu_pick):
				continue
			return [ab, bu_pick]
		# BATCH CE — THREE MORE, and each closes a case where the DEFAULT mark
		# makes the card read as inert in a smoke.
		#
		# REQUIEM consumes ONE enemy's whole pile, so it wants the DEEPEST mark
		# on the field — aimed at `mark` (the lowest-health enemy) it would very
		# often eat two stacks off something about to die and measure nothing.
		if ab.special == "requiem":
			var rq_pick: BattleUnit = null
			var rq_deep := 0
			for rq_e in foes:
				var rq_n: int = rq_e.status_stacks("ruin")
				if rq_n > rq_deep:
					rq_deep = rq_n
					rq_pick = rq_e
			if rq_pick == null:
				continue
			return [ab, rq_pick]
		# BREAKING DARKNESS opens the Madness gate, so it wants the body whose
		# gate is still shut and whose fight is still ahead — the highest health,
		# which on a boss node is the boss. A mark on the enemy about to die
		# spends its three turns on a corpse (Arcane Echo's case).
		if ab.special == "breaking_darkness":
			var an_pick: BattleUnit = foes[0]
			for an_e in foes:
				if an_e.is_boss and not an_pick.is_boss:
					an_pick = an_e
				elif an_e.is_boss == an_pick.is_boss and an_e.hp > an_pick.hp:
					an_pick = an_e
			return [ab, an_pick]
		# PENANCE IS A MIRROR SINCE BATCH CG §3, AND THE MARK IS UNCHANGED — the
		# rule survived the reshape rather than being re-derived. The
		# HIGHEST-ATTACK enemy reflects the most because it deals the most, so
		# what used to be "it is billed for its own strength" is now "it is
		# billed for what its strength does". Aimed at the weakest it reads as a
		# trickle and a smoke would never see the clause it is sold on.
		if ab.special == "penance":
			var pn_pick: BattleUnit = foes[0]
			for pn_e in foes:
				if pn_e.attack > pn_pick.attack:
					pn_pick = pn_e
			return [ab, pn_pick]
		# BATCH CH — THREE MORE, each closing a case where the default mark
		# makes one of the Hunter nine read as inert in a smoke.
		#
		# CULL empties ONE enemy's board and bills the whole field for it, so it
		# wants the WIDEST board on the table. Aimed at `mark` (the lowest-health
		# enemy) it would very often reap two afflictions off something already
		# dying and measure almost nothing — Requiem's case exactly.
		if ab.special == "cull":
			var cu_pick: BattleUnit = null
			var cu_best := 0
			for cu_e in foes:
				var cu_n := _harvest_yield(cu_e)
				if cu_n > cu_best:
					cu_best = cu_n
					cu_pick = cu_e
			if cu_pick == null:
				continue
			return [ab, cu_pick]
		# REACQUIRE names a body he means to come BACK to, so it wants the one
		# whose fight is still ahead — the highest health, which on a boss node
		# is the boss. A battle-long mark laid on the enemy about to die is a
		# card spent on a corpse (Breaking Darkness's case, Arcane Echo's before
		# it).
		if ab.special == "reacquire":
			var rq_pick: BattleUnit = foes[0]
			for rq_e in foes:
				if rq_e.is_boss and not rq_pick.is_boss:
					rq_pick = rq_e
				elif rq_e.is_boss == rq_pick.is_boss and rq_e.hp > rq_pick.hp:
					rq_pick = rq_e
			return [ab, rq_pick]
		# BATCH BV — TWO MORE, same shape, same reason.
		#
		# HUNT is paid PER DIFFERENT AFFLICTION and `mark` is the lowest-health
		# enemy, which in a Survivalist fight is very often the clean one his
		# poisons have not reached yet. Aimed there the card reads as a weak
		# 15%-of-Attack strike and a smoke test would never see it work.
		if ab.display_name == "Hunt":
			var hv_pick: BattleUnit = foes[0]
			var hv_best := -1
			for hv_e in foes:
				var hv_n := _status_count(hv_e)
				if hv_n > hv_best:
					hv_best = hv_n
					hv_pick = hv_e
			return [ab, hv_pick]
		# LOADED SHOT refreshes what is already ON a body, so it wants the WIDEST
		# board rather than the weakest enemy — and it wants one that will live
		# long enough to spend the durations it just restored, which the
		# lowest-health mark by definition will not.
		if ab.display_name == "Loaded Shot":
			var ls_pick: BattleUnit = null
			var ls_best := 0
			for ls_e in foes:
				var ls_n := _status_count(ls_e)
				if ls_n > ls_best or (ls_n == ls_best and ls_pick != null \
						and ls_e.hp > ls_pick.hp):
					ls_best = ls_n
					ls_pick = ls_e
			if ls_pick != null:
				return [ab, ls_pick]
			# Nothing is afflicted: it still lands its 20%, so it falls through to
			# the ordinary mark rather than being skipped.
		# BATCH CB — FOUR MORE TARGETING REFINEMENTS, SAME SHAPE AND SAME
		# REASON. NONE of the nine is added to `_autoplay_pick_kit`, so no
		# existing rotation is re-weighted and no measurement taken before
		# this batch stops being comparable — BO §5's rule, kept unchanged by
		# BP, BQ, BR, BT, BU, BV and BW.
		#
		# FIREDRAW and PYRE WAKE both read ONE enemy's Burn — one deepens it,
		# one scatters it — so both want the DEEPEST stack on the field, and
		# for OPPOSITE reasons. Firedraw does not touch its target's own
		# Burn, so aiming at the deepest gives the deepest possible result;
		# Pyre Wake consumes all of it, so the deepest is the widest scatter.
		# `mark` is the lowest-health enemy, which is very often carrying no
		# fire at all — this is Stoke's and Funeral Pyre's case exactly.
		if ab.special in ["firedraw", "pyre_wake"]:
			var cb_ripest: BattleUnit = null
			var cb_turns := 0
			for cb_e in foes:
				var cb_left := int(cb_e.get_status("burn").get("turns", 0))
				if cb_left > cb_turns:
					cb_turns = cb_left
					cb_ripest = cb_e
			# BATCH IM §3b — the ripest body only while the picker offers it (`_enemy_pick_pool`): a
			# Firedraw aimed at the one enemy alight draws nothing onto it, and the bot skips rather than
			# cast it there. A Pyre Wake's ripest always carries Burn, so its aim does not move.
			if cb_ripest != null and _enemy_pick_pool(u, ab, foes).has(cb_ripest):
				return [ab, cb_ripest]
			continue
		# COLD IRON DOUBLES AGAINST A FROZEN TARGET and its whole point is
		# that it does not open the cell — so a bot aiming it anywhere but
		# the prison measures a 25% strike and never once exercises the
		# clause the card is sold on. It falls through to the ordinary mark
		# rather than being skipped when nothing is frozen, because a 25% hit
		# on the lowest-health enemy is still a perfectly good use of it.
		if ab.display_name == "Cold Iron":
			var ci_held := foes.filter(func(e): return e.has_status("frozen"))
			if not ci_held.is_empty():
				return [ab, ci_held[0]]
		# FROSTBIND wants the deepest Chilled pile as its FIRST body — the
		# fallback inside the special then picks the next-deepest as the
		# second, so the pair the bot chains is the pair closest to freezing
		# together, which is the card's own synergy line.
		if ab.special == "frostbind":
			if foes.size() < 2:
				continue
			var fbp: BattleUnit = foes[0]
			for fb_e in foes:
				if fb_e.status_stacks("chilled") > fbp.status_stacks("chilled"):
					fbp = fb_e
			return [ab, fbp]
		# UNMAKING is a big single-target blow plus a THREE-TURN heal lock,
		# so it wants the enemy still standing to feel the lock — the highest
		# health on the field, which on a boss node is the boss. Aimed at the
		# lowest-health mark the lock spends its window on a corpse, which is
		# Arcane Echo's case and Suffering's.
		if ab.display_name == "Unmaking":
			var um_pick: BattleUnit = foes[0]
			for um_e in foes:
				if um_e.hp > um_pick.hp:
					um_pick = um_e
			return [ab, um_pick]
		# BATCH IL §3 — THE BOT AIMS WHERE THE PLAYER's PICKER WOULD LET HIM, NEVER ELSEWHERE.
		# It aimed every card it had no case for at the lowest-health enemy, so a drafted Execute
		# struck a body above the line and not Broken while another body made the door light — a
		# cast the player cannot make. The pool is `_enemy_pick_pool`'s, the picker's own answer,
		# and for every card without a qualifier it is the whole warband, so the lowest-health enemy
		# it aims at is the one it always aimed at (the `mark` the cases above are written against).
		# A pool with nobody in it skips the card — the next drafted one, or the rotation's basic —
		# which cannot happen while the door is lit (it lights only for a body the pool keeps).
		var pick_pool := _enemy_pick_pool(u, ab, foes)
		if pick_pool.is_empty():
			continue
		return [ab, _lowest_hp(pick_pool)]
	return []


func _autoplay_pick_kit(u: BattleUnit) -> Array:
	var foes := enemies.filter(func(e): return _pickable(e))
	if foes.is_empty():
		return [u.abilities[0], u]  # battle is over; the loop ends it
	var allies := heroes.filter(func(h): return not h.dead)
	# BATCH KE §2 — the mark passes over a Rootbound body while another stands (`_bot_mark_pool`).
	var mark_foes := _bot_mark_pool(foes)
	var broken_foes := mark_foes.filter(func(e): return e.broken)
	var target_foe: BattleUnit = _lowest_hp(broken_foes) if not broken_foes.is_empty() \
		else _lowest_hp(mark_foes)
	var weakest_ally := _lowest_hp(allies)
	match u.hero_key:
		"warrior":
			# Berserker rotation (deterministic — the generic warrior policy
			# below never casts his kit, so sims would call an untested kit
			# "balanced"): Blood Price to throttle the Frenzy while healthy,
			# sweep wide, then grind single targets.
			if u.has_engine("bloodrage"):
				var bprice := _find_ability(u, "Blood Price")
				if bprice != null and u.ability_ready(bprice) \
						and u.resource < 60 and u.hp > u.max_hp * 0.4:
					return [bprice, u]
				var wild := _find_ability(u, "Wildstrikes")
				if wild != null and u.resource >= _eff_cost(u, wild) and u.ability_ready(wild) \
						and foes.size() >= 3:
					return [wild, target_foe]
				var ramp := _find_ability(u, "Rampage")
				if ramp != null and u.resource >= _eff_cost(u, ramp) and u.ability_ready(ramp):
					return [ramp, target_foe]
				var bz_hack := _find_ability(u, "Hack and Slash")
				if bz_hack != null and u.resource >= _eff_cost(u, bz_hack) and u.ability_ready(bz_hack):
					return [bz_hack, target_foe]
				var blust := _find_ability(u, "Bloodlust")
				if blust != null and u.resource >= _eff_cost(u, blust) and u.ability_ready(blust) \
						and u.hp < u.max_hp * 0.5:
					return [blust, target_foe]
				return [u.abilities[0], target_foe]  # Strike
			# Swordmaster rotation (deterministic): keep the right guard up,
			# then run the Bruiser loop — Shatterpoint timed to land the
			# Break (55+ on the meter) is how the sim proves the
			# Break-into-free-Overpower chain fires; Overpower spends the
			# meter and holds Broken targets down.
			if u.has_engine("seasoned"):
				var gchange := _find_ability(u, "Guard Change")
				var sm_want := "defensive" if u.hp < u.max_hp * 0.45 else "aggressive"
				# Pivot makes the swap itself profitable: a healthy Pivot
				# build pivots on cooldown for the buff and swaps right back.
				# Sunder Guard does the same for a different reason — the
				# pivot IS his party-wide Break blow, free and on a 1cd, so
				# it is worth pressing while anyone still has a guard up.
				var sm_sunder: bool = u.guard_change_bd > 0 \
					and foes.any(func(e): return not e.broken)
				if gchange != null and u.ability_ready(gchange) \
						and (u.stance != sm_want or sm_sunder \
						or (u.tempo_ranks > 0 and u.hp > u.max_hp * 0.6)):
					return [gchange, u]
				var sm_exec := _find_ability(u, "Execute")
				if sm_exec != null and _ability_usable(u, sm_exec):
					# _ability_usable already priced the cast (the upgraded
					# copy is free against a Broken target) and checked the
					# threshold, so the bot only picks a legal victim — a
					# Broken one when full price is out of reach. BATCH IL §3: the pool is
					# `_enemy_pick_pool`'s, the picker's own answer — this rotation and the
					# drafted hook are the two places the bot aims an Execute, and both ask it.
					var sm_prey: Array = _enemy_pick_pool(u, sm_exec, foes)
					if not sm_prey.is_empty():
						return [sm_exec, _lowest_hp(sm_prey)]
				var sm_shatter := _find_ability(u, "Shatterpoint")
				if sm_shatter != null and u.resource >= _eff_cost(u, sm_shatter) \
						and u.ability_ready(sm_shatter) and not target_foe.broken \
						and target_foe.pressure >= 55:
					return [sm_shatter, target_foe]
				var sm_pommel := _find_ability(u, "Pommel Strike")
				if sm_pommel != null and u.resource >= _eff_cost(u, sm_pommel) \
						and u.ability_ready(sm_pommel) \
						and not (target_foe.is_boss and not target_foe.broken):
					return [sm_pommel, target_foe]
				var sm_over := _find_ability(u, "Overpower")
				if sm_over != null and u.resource >= _eff_cost(u, sm_over) \
						and u.ability_ready(sm_over) \
						and (target_foe.pressure >= 40 or target_foe.broken):
					return [sm_over, target_foe]
				var sm_lunge := _find_ability(u, "Lunge")
				if sm_lunge != null and u.resource >= _eff_cost(u, sm_lunge) \
						and u.ability_ready(sm_lunge):
					return [sm_lunge, target_foe]
				var sm_sweep := _find_ability(u, "Sweeping Strikes")
				if sm_sweep != null and u.resource >= _eff_cost(u, sm_sweep) \
						and u.ability_ready(sm_sweep) and foes.size() >= 3:
					return [sm_sweep, target_foe]
				return [u.abilities[0], target_foe]  # Strike
			# Warden rotation (deterministic): cover the party when it bleeds,
			# wall up under pressure, keep the taunt and Sunder live, refuel
			# the line, grind. Mocking Blow is free and builds 10 Rage — his
			# engine — so it is never skipped once its taunt has lapsed.
			if u.has_engine("heavy_plating"):
				var wd_idx := heroes.find(u)
				var wd_inter := _find_ability(u, "Interpose")
				if wd_inter != null and u.resource >= _eff_cost(u, wd_inter) \
						and u.ability_ready(wd_inter) \
						and allies.filter(func(h): return not h.is_companion \
						and h != u and h.hp < h.max_hp * 0.6).size() >= 2:
					return [wd_inter, u]
				var wd_wall := _find_ability(u, "Shieldwall")
				if wd_wall != null and u.resource >= _eff_cost(u, wd_wall) \
						and u.ability_ready(wd_wall) \
						and (u.hp < u.max_hp * 0.5 or foes.size() >= 3):
					# BATCH GM §3 — with the Split Shield held the wall names an
					# ally, and the bot names the weakest of the ones it may.
					var wd_wall_at: BattleUnit = u
					if u.rune_split_shield > 0:
						var wd_split := _split_shield_allies(u)
						if not wd_split.is_empty():
							wd_wall_at = _lowest_hp(wd_split)
					return [wd_wall, wd_wall_at]
				var wd_mock := _find_ability(u, "Mocking Blow")
				if wd_mock != null and u.ability_ready(wd_mock) \
						and not foes.any(func(e): return e.has_status("mocked") \
						and e.status_power("mocked") == wd_idx):
					return [wd_mock, target_foe]
				var wd_crush := _find_ability(u, "Crushing Blow")
				if wd_crush != null and u.resource >= _eff_cost(u, wd_crush) \
						and u.ability_ready(wd_crush) \
						and not target_foe.has_status("sunder"):
					return [wd_crush, target_foe]
				var wd_stomp := _find_ability(u, "War Stomp")
				if wd_stomp != null and u.resource >= _eff_cost(u, wd_stomp) \
						and u.ability_ready(wd_stomp) \
						and allies.filter(func(h): return h != u \
						and h.resource_name != "" \
						and h.resource < h.max_resource * 0.7).size() >= 2:
					return [wd_stomp, target_foe]
				return [u.abilities[0], target_foe]  # Strike
			var pommel := _find_ability(u, "Pommel Strike")
			if pommel != null and u.resource >= _eff_cost(u, pommel) and u.ability_ready(pommel) and randf() < 0.35:
				return [pommel, target_foe]
			var hack := _find_ability(u, "Hack and Slash")
			if hack != null and u.resource >= _eff_cost(u, hack) and u.ability_ready(hack) and randf() < 0.4:
				return [hack, target_foe]
			var stomp := _find_ability(u, "War Stomp")
			if stomp != null and u.resource >= _eff_cost(u, stomp) and u.ability_ready(stomp) \
					and foes.size() >= 2 and randf() < 0.35:
				return [stomp, target_foe]
			var crushing := _find_ability(u, "Crushing Blow")
			if crushing != null and u.resource >= _eff_cost(u, crushing) and u.ability_ready(crushing) \
					and not target_foe.has_status("sunder"):
				return [crushing, target_foe]
			var overpower := _find_ability(u, "Overpower")
			if overpower != null and u.resource >= _eff_cost(u, overpower) and u.ability_ready(overpower):
				return [overpower, target_foe]
			return [u.abilities[0], target_foe]          # Strike
		"mage":
			# ASHES OF AL'AR (Batch BB §6), FIRST IN THE MAGE BRANCH AND ONLY
			# WHEN HE IS ALREADY IN TROUBLE. It is an earned class-pool pick, so
			# most rows never hold it; without a rule the sim could never
			# exercise it at all and the ability would be invisible to every
			# measurement. Held to under 40% health because arming it early
			# wastes the turn a Mage does not have — instrument honesty, not
			# tuning. `ashes_return` IS the "already armed" answer, so no second
			# flag can disagree with the guard.
			var ashes := _find_ability(u, "Ashes of Al'ar")
			if ashes != null and u.ashes_return <= 0 and not u.ashes_used \
					and u.hp < u.max_hp * 0.4 \
					and u.resource >= _eff_cost(u, ashes) and u.ability_ready(ashes):
				return [ashes, u]
			# Pyromancer (Batch N loop, Batch AG rework, BATCH BS'S REPLACEMENT
			# RULE). AR's first rule was CONSUME WHEN THE DRAIN EXCEEDS THE
			# REGEN, and §2 deleted the drain — so that rule referenced nothing
			# and had to be replaced rather than merely dropped, or the bot would
			# have kept fire on the board forever and never cashed it.
			# THE HONEST REPLACEMENT: DETONATE THE LARGEST STACK WHEN IT IS WORTH
			# MORE THAN WAITING, AND WILDFIRE WHEN DETONATION IS COOLING. A bank
			# still growing is worth more next turn; one that has reached
			# `DETONATE_AT` is worth cashing now, because burn turns tick away
			# whether he spends them or not. Instrument honesty, not tuning.
			var burning_foes := foes.filter(func(e): return e.has_status("burn"))
			var unburnt: int = foes.size() - burning_foes.size()
			var ripest: BattleUnit = null
			var ripest_turns := 0
			for bf in burning_foes:
				var bf_turns := int(bf.get_status("burn").get("turns", 0))
				if bf_turns > ripest_turns:
					ripest_turns = bf_turns
					ripest = bf
			var det := _find_ability(u, "Detonation")
			var wfire := _find_ability(u, "Wildfire")
			if det != null and ripest != null and ripest_turns >= DETONATE_AT \
					and u.resource >= _eff_cost(u, det) and u.ability_ready(det):
				return [det, ripest]
			if wfire != null and not burning_foes.is_empty() \
					and (det == null or not u.ability_ready(det)) \
					and u.resource >= _eff_cost(u, wfire) and u.ability_ready(wfire):
				return [wfire, u]
			# BATCH BS §3: Immolate is a DEFENSIVE card now (mitigation plus a
			# retaliation burn), so the bot arms it when there is something to
			# retaliate against rather than when the field is already alight.
			var immolate := _find_ability(u, "Immolate")
			if immolate != null and u.resource >= _eff_cost(u, immolate) \
					and u.ability_ready(immolate) and not u.has_status("immolate") \
					and not foes.is_empty():
				return [immolate, u]
			var fwave := _find_ability(u, "Flamewave")
			if fwave != null and u.resource >= _eff_cost(u, fwave) and u.ability_ready(fwave) \
					and unburnt >= 2:
				return [fwave, target_foe]
			# Wildfire is the wide payoff: it wants a line already alight, not one
			# deep fire to copy. Held to 3+ so Detonation still gets its
			# single-target cash-out on a field it could have eaten.
			if wfire != null and u.resource >= _eff_cost(u, wfire) and u.ability_ready(wfire) \
					and burning_foes.size() >= 3:
				return [wfire, u]
			if det != null and u.resource >= _eff_cost(u, det) and u.ability_ready(det) \
					and ripest_turns >= 3:
				return [det, ripest]
			var pblast := _find_ability(u, "Pyroblast")
			if pblast != null and u.resource >= _eff_cost(u, pblast) and u.ability_ready(pblast) \
					and target_foe.has_status("burn"):
				return [pblast, target_foe]
			var backdraft := _find_ability(u, "Backdraft")
			if backdraft != null and u.resource >= _eff_cost(u, backdraft) \
					and u.ability_ready(backdraft) \
					and burning_foes.size() >= 2:
				return [backdraft, u]
			var fstorm := _find_ability(u, "Firestorm")
			if fstorm != null and u.resource >= _eff_cost(u, fstorm) and u.ability_ready(fstorm):
				return [fstorm, target_foe]
			# ARCANIST (Batch AT §6): the rotation is built on one rule —
			# **NEVER COME DOWN.** The old policy vented at 4+ stacks below 80%
			# health, which is the exact opposite of the spec that shipped (and
			# Stabilize is not even in the opening three any more). Death Ray
			# the moment the gate opens, because it consumes nothing and there
			# is no reason on earth to save it; Overcharge as LATE as it can
			# still be spent, because it compounds what he is already holding.
			# Instrument honesty, not tuning: NO DIFFICULTY MEASUREMENT BELONGS
			# IN THIS BATCH — a single-spec re-author has no honest control row,
			# which AJ, AK, AL, AR and AS each recorded.
			var dray := _find_ability(u, "Death Ray")
			if dray != null and u.resource >= _eff_cost(u, dray) and u.ability_ready(dray) \
					and u.second_resource >= DEATH_RAY_STACKS:
				return [dray, target_foe]
			var wrath := _find_ability(u, "Magi's Wrath")
			if wrath != null and u.resource >= _eff_cost(u, wrath) and u.ability_ready(wrath) \
					and foes.size() >= 3:
				return [wrath, target_foe]
			# Overcharge pays HALF of what he holds, so spending it early throws
			# the button away. The bot holds it until the ramp is deep enough
			# that it is worth a turn, then spends it once.
			var ocharge := _find_ability(u, "Overcharge")
			if ocharge != null and u.resource >= _eff_cost(u, ocharge) and u.ability_ready(ocharge) \
					and u.overcharge_ready() and u.second_resource >= OVERCHARGE_BOT_STACKS:
				return [ocharge, u]
			var cannon := _find_ability(u, "Arcane Cannon")
			if cannon != null and u.resource >= _eff_cost(u, cannon) and u.ability_ready(cannon):
				return [cannon, target_foe]
			var barrage := _find_ability(u, "Arcane Barrage")
			if barrage != null and u.resource >= _eff_cost(u, barrage) and u.ability_ready(barrage) and foes.size() >= 2:
				return [barrage, target_foe]
			# NOTE THE ABSENCE, and do not "fix" it: Stabilize is deliberately
			# NOT in this rotation. If a player earns it out of the spec pool it
			# is theirs to press; the bot measuring the spec must never vent,
			# because venting is what the whole batch removed.
			# CRYOMANCER (Batch AS §7): the policy has to know what a HOLD is,
			# or a sim measures a spec that is not the one that shipped.
			# BUILD stacks on the highest-Attack enemy, FREEZE it, LEAVE IT
			# HELD, and release with Ice Lance only when a second freeze is
			# ready or it is the last enemy standing. Instrument honesty, not
			# tuning: NO DIFFICULTY MEASUREMENT BELONGS IN THIS BATCH — a
			# single-spec re-author has no honest control row, which is what
			# AJ, AK, AL and AR each recorded.
			var unheld: Array = foes.filter(func(e): return not _is_held(e))
			# The mark: the biggest threat he is not already holding.
			var cryo_mark: BattleUnit = null
			for e in unheld:
				if cryo_mark == null or e.attack > cryo_mark.attack:
					cryo_mark = e
			var most_chilled: BattleUnit = null
			for e in unheld:
				if e.has_status("chilled") and (most_chilled == null \
						or e.status_stacks("chilled") > most_chilled.status_stacks("chilled")):
					most_chilled = e
			# Glacial Prison on cooldown, against the highest-Attack UNHELD
			# enemy — it needs no build, so it never waits on one.
			var prison := _find_ability(u, "Glacial Prison")
			if prison != null and u.resource >= _eff_cost(u, prison) \
					and u.ability_ready(prison) and cryo_mark != null:
				return [prison, cryo_mark]
			var lance := _find_ability(u, "Ice Lance")
			var lance_up: bool = lance != null and u.resource >= _eff_cost(u, lance) \
				and u.ability_ready(lance)
			# SHATTER, AND IT COMES BEFORE THE LANCE (Batch AT §8). It used to sit
			# below the Lance behind a `_holds.size() >= 2` gate, which is why
			# AS's smoke never cast it once: a Shatter build cannot take Absolute
			# Zero, so it rarely holds two. Now that it charges on TURNS, the
			# honest question is whether the oldest prison has cooked long
			# enough — below the crossover the Lance is still the better button,
			# above it the Lance can never catch up.
			var shat := _find_ability(u, "Shatter")
			if shat != null and u.resource >= _eff_cost(u, shat) and u.ability_ready(shat) \
					and _ability_usable(u, shat) \
					and _holds.any(func(e): return e.hold_turns >= SHATTER_BOT_TURNS):
				return [shat, _holds[0]]
			# THE RELEASE IS A DECISION, not a reflex — and HOLD LONGER is the
			# new default: with Shatter owned he leaves a charging prison alone
			# until it is worth breaking, because the Lance spends the charge for
			# nothing. He spends a hold on the Lance only when he can immediately
			# replace it, or when the held enemy is the last thing standing and
			# the fight cannot end otherwise.
			if lance_up and shat != null and not _holds.is_empty() \
					and not unheld.is_empty() \
					and _holds[0].hold_turns < SHATTER_BOT_TURNS:
				lance_up = false
			if lance_up and not _holds.is_empty():
				var replaceable: bool = (prison != null and u.ability_ready(prison) \
					and u.resource >= _eff_cost(u, prison) + _eff_cost(u, lance) and cryo_mark != null) \
					or (most_chilled != null and most_chilled.status_stacks("chilled") >= BattleUnit.CHILLED_FREEZE_STACKS - 1)
				if unheld.is_empty() or replaceable:
					return [lance, _holds[0]]
			var razor := _find_ability(u, "Razor Ice")
			if razor != null and u.resource >= _eff_cost(u, razor) and u.ability_ready(razor) \
					and cryo_mark != null:
				return [razor, cryo_mark]
			if lance_up and most_chilled != null \
					and most_chilled.status_stacks("chilled") >= BattleUnit.CHILLED_FREEZE_STACKS - 1:
				return [lance, most_chilled]
			var bliz := _find_ability(u, "Blizzard")
			if bliz != null and u.resource >= _eff_cost(u, bliz) and u.ability_ready(bliz) \
					and unheld.filter(func(e): return e.status_stacks("chilled") < 2).size() >= 3:
				return [bliz, target_foe]
			var rime_ab := _find_ability(u, "Rime")
			if rime_ab != null and u.resource >= _eff_cost(u, rime_ab) and u.ability_ready(rime_ab):
				var rime_t: BattleUnit = most_chilled if most_chilled != null else cryo_mark
				if rime_t != null and not rime_t.has_status("rime"):
					return [rime_ab, rime_t]
			# Cryoclasm moves the lockdown onto whatever became the bigger
			# problem while he was holding the old one.
			var clasp := _find_ability(u, "Cryoclasm")
			# BATCH IM §3b — and only at a body the picker offers (`_enemy_pick_pool`): never the prison it moves.
			if clasp != null and u.resource >= _eff_cost(u, clasp) and u.ability_ready(clasp) \
					and _ability_usable(u, clasp) and cryo_mark != null \
					and not _holds.is_empty() and cryo_mark.attack > _holds[0].attack \
					and _enemy_pick_pool(u, clasp, foes).has(cryo_mark):
				return [clasp, cryo_mark]
			if u.has_engine("permafrost") and cryo_mark != null:
				return [u.abilities[0], cryo_mark]       # Frostbolt the mark
			return [u.abilities[0], target_foe]          # basic bolt
		"hunter":
			# BATCH AZ §7 — THE MARKSMAN WORKS ONE TARGET, and this is the ONE
			# place that decides it. Focus is the spec; a bot that retargets on
			# convenience measures a spec nobody plays, so it switches only when
			# its mark is DEAD. Reassigning `target_foe` here rather than at each
			# pick is what makes the rule reach the CLASS-POOL abilities a
			# Sharpshooter can earn — Shrapnel Charge, Snare Trap, Hamstring,
			# Harvest and Deadfall all aimed at `target_foe` and would each have
			# quietly broken the meter they were priced against.
			target_foe = _focus_mark(u, target_foe)
			# BATCH AY §7. IT MUST SUMMON EARLY AND KEEP SOMETHING STANDING:
			# Loyalty only accrues while a beast lives, so a bot that summons
			# late measures a spec nobody plays. This block is FIRST in the
			# hunter branch for exactly that reason, and it re-fires the
			# moment a slot empties.
			var bot_beasts: Array = _beasts(u)
			# Under The Pack, FILL BOTH SLOTS — preferring a second beast over
			# swapping the first is what the `< _beast_cap` gate buys.
			if bot_beasts.size() < _beast_cap(u):
				for want in BOT_PET_ORDER:
					if bot_beasts.any(func(b): return b.companion_kind == want):
						continue
					# BATCH HB §1 — the call the one card makes for this companion,
					# built where the player's picker builds it (`_summon_choice`).
					var summon := _summon_choice(u, want)
					if summon != null and _ability_usable(u, summon):
						return [summon, u]
			elif u.wild_rotation > 0 or u.cooldowns.get("Swap Companion", 0) == 0:
				# AT CAPACITY: SWAP ONLY WHEN THE INCOMING BOON IS THE BETTER
				# ONE — never merely because the cooldown is up. The margin is
				# what stops it churning, and the comparison runs through
				# `_bot_boon_worth`, which reads the Loyalty CURVE: a fresh
				# beast starts near x1 while the one it would replace may be
				# at x4, so under §2 a swap has to clear a real bar.
				# BB §1: the shallower bond is what a swap actually costs him,
				# so the bot prices THAT beast — `_swap_victim` is the same
				# answer `_do_summon` acts on, and the two cannot disagree.
				var out_b: BattleUnit = _swap_victim(u)
				var out_worth := _bot_boon_worth(u, out_b.companion_kind)
				var best_in := ""
				var best_worth := 0.0
				for want in BOT_PET_ORDER:
					if bot_beasts.any(func(b): return b.companion_kind == want):
						continue
					# BATCH IU §4 — the SWAP the picker would offer for this companion, at
					# its price and through its door (`_swap_choice`), never the call.
					var sw := _swap_choice(u, _summon_choice(u, want))
					if sw == null or not _ability_usable(u, sw):
						continue
					var worth := _bot_boon_worth(u, want)
					if worth > best_worth:
						best_worth = worth
						best_in = want
				if best_in != "" and best_worth > out_worth * 1.25:
					return [_swap_choice(u, _summon_choice(u, best_in)), u]
			# Spirit Bond when the pack is hurting.
			var sbond := _find_ability(u, "Spirit Bond")
			if sbond != null and u.resource >= _eff_cost(u, sbond) and u.ability_ready(sbond) \
					and not bot_beasts.is_empty() \
					and (u.hp < u.max_hp * 0.6 \
					or bot_beasts.any(func(b): return b.hp < b.max_hp * 0.5)):
				return [sbond, u]
			# Unleash the beasts, then give the big order.
			var bw := _find_ability(u, "Bestial Wrath")
			if bw != null and u.resource >= _eff_cost(u, bw) and u.ability_ready(bw) \
					and bot_beasts.any(func(b): return not b.has_status("bestial")):
				return [bw, u]
			var kill_cmd := _find_ability(u, "Kill Command")
			if kill_cmd != null and u.resource >= _eff_cost(u, kill_cmd) and u.ability_ready(kill_cmd) \
					and not bot_beasts.is_empty():
				return [kill_cmd, target_foe]
			# Boss trophies, when owned: surge a deep bond, call the pack
			# into a crowd, keep a mark burning.
			var ps := _find_ability(u, "Primal Surge")
			if ps != null and _ability_usable(u, ps) \
					and bot_beasts.any(func(b): \
					return int(u.loyalty.get(b.companion_kind, 0)) >= 4):
				return [ps, target_foe]
			var cotw := _find_ability(u, "Call of the Wild")
			if cotw != null and _ability_usable(u, cotw) \
					and enemies.filter(func(e): return not e.dead).size() >= 3:
				return [cotw, target_foe]
			var mk := _find_ability(u, "Mark of the Hunt")
			if mk != null and _ability_usable(u, mk) \
					and not target_foe.has_status("hunt_mark"):
				return [mk, target_foe]
			# Hunter's Instinct: keep the empowered shots rolling.
			var hi := _find_ability(u, "Hunter's Instinct")
			if hi != null and u.resource >= _eff_cost(u, hi) and u.ability_ready(hi) \
					and not u.has_status("instinct"):
				return [hi, u]
			# Sharpshooter: work one target — hold the breath, then spend it.
			# `ss_t` IS `target_foe` now (the mark was decided at the top of the
			# branch); it stays as a name because every pick below reads it.
			var ss_t: BattleUnit = target_foe
			var hbreath := _find_ability(u, "Hold Breath")
			if hbreath != null and u.resource >= _eff_cost(u, hbreath) \
					and u.ability_ready(hbreath) and not u.has_status("held_breath"):
				return [hbreath, u]
			# COUP'S THRESHOLD MOVED OFF 80 (Batch AZ §7): 80 was most of a
			# capped meter and is a fraction of an uncapped one. It waits for
			# COUP_FOCUS_CAP — the most the ability can READ — so the sim
			# exercises it at the value it is priced for, and so the bot and the
			# damage site can never disagree about what that value is.
			var coup := _find_ability(u, "Coup de Grâce")
			if coup != null and u.second_resource_name == "Focus" \
					and u.second_resource >= COUP_FOCUS_CAP \
					and u.resource >= _eff_cost(u, coup) \
					and u.ability_ready(coup) and ss_t.hp < ss_t.max_hp * 0.6:
				return [coup, ss_t]
			var triple := _find_ability(u, "Triple Shot")
			if triple != null and u.second_resource >= 60 \
					and u.resource >= _eff_cost(u, triple) and u.ability_ready(triple):
				return [triple, ss_t]
			var called := _find_ability(u, "Called Shot")
			if called != null and u.resource >= _eff_cost(u, called) \
					and u.ability_ready(called):
				called_mode = "sunder" if ss_t.armor > 0.05 else "exposed"
				return [called, ss_t]
			var aimed := _find_ability(u, "Aimed Shot")
			if aimed != null and u.resource >= _eff_cost(u, aimed) \
					and u.ability_ready(aimed):
				return [aimed, ss_t]
			var parrow := _find_ability(u, "Poisoned Arrow")
			if parrow != null and u.resource >= _eff_cost(u, parrow) and u.ability_ready(parrow) and randf() < 0.4 \
					and not target_foe.has_status("poison"):
				return [parrow, target_foe]
			var shrapnel := _find_ability(u, "Shrapnel Charge")
			if shrapnel != null and u.resource >= _eff_cost(u, shrapnel) and u.ability_ready(shrapnel) and foes.size() >= 2:
				return [shrapnel, target_foe]
			# SURVIVALIST — BREADTH BEFORE DEPTH (Batch BA §8). His damage is the
			# COUNT of distinct statuses on the target, not the size of any one
			# of them, so the rotation prefers an ability that adds a status the
			# target LACKS over one that deepens a status it already has. Snare
			# and Hamstring lead; a further poison application onto an
			# already-poisoned mark is worth nothing to the passive and waits.
			var snare := _find_ability(u, "Snare Trap")
			if snare != null and u.resource >= _eff_cost(u, snare) \
					and _ability_usable(u, snare) and not target_foe.has_status("snared"):
				return [snare, target_foe]
			# BATCH BD §3 — DEADFALL MOVED UP, from LAST to directly below Snare
			# Trap. Sitting last was right for a one-shot mine and is wrong for a
			# persistent investment: a trap with three charges wants arming EARLY,
			# while there are turns left for it to spend them. Gated on there being
			# no deadfall already out — the trap cap refuses a second one at a cap
			# of 1 anyway, but under Deadfall Network it would not, and two
			# deadfalls are not a thing.
			var dfall := _find_ability(u, "Deadfall")
			if dfall != null and u.deadfall_armed <= 0 \
					and u.resource >= _eff_cost(u, dfall) \
					and _ability_usable(u, dfall):
				return [dfall, u]
			var ham := _find_ability(u, "Hamstring")
			if ham != null and u.resource >= _eff_cost(u, ham) and u.ability_ready(ham) \
					and not (target_foe.has_status("slow") and target_foe.has_status("exposed")):
				return [ham, target_foe]
			var vcoat := _find_ability(u, "Venom Coating")
			if vcoat != null and u.resource >= _eff_cost(u, vcoat) \
					and u.ability_ready(vcoat) and not u.has_status("venom_coat"):
				return [vcoat, u]
			# HARVEST'S THRESHOLD MOVED OFF 4 (§8), and it reads the same
			# `_harvest_yield` the ability itself is paid on rather than a raw
			# status count — §7 stopped Harvest charging for statuses it does not
			# remove, so a bot counting sticky poison would press the button at a
			# value it is no longer priced for (the AZ Coup precedent).
			var harv := _find_ability(u, "Harvest")
			if harv != null and u.resource >= _eff_cost(u, harv) \
					and u.ability_ready(harv) \
					and _harvest_yield(target_foe) >= HARVEST_BOT_YIELD:
				return [harv, target_foe]
			# Depth last: another poison application only after the breadth
			# options above have nothing left to add.
			if ham != null and u.resource >= _eff_cost(u, ham) and u.ability_ready(ham):
				return [ham, target_foe]
			return [u.abilities[0], ss_t]          # Quick Shot works the target
		"cleric":
			# BATCH AV — THE HOLY POLICY, rewritten so a sim measures the real
			# spec rather than a spec missing its identity piece. Resurrection
			# is in her OPENING KIT now, so it leads the rotation from turn one
			# instead of being a talent she might not have drawn.
			# RAISE THE FALLEN FIRST, ALWAYS, whenever she can pay for it.
			var res_ab := _find_ability(u, "Resurrection")
			if res_ab != null and u.second_resource >= res_ab.faith_cost \
					and u.resource >= _eff_cost(u, res_ab) and u.ability_ready(res_ab):
				var fallen := heroes.filter(func(h): return h.dead and not h.is_companion)
				if not fallen.is_empty():
					empower_armed = _holy_empower_ok(u, res_ab)
					return [res_ab, fallen[0]]
			# Intercession: arm the refusal while someone is genuinely close to
			# dying AND she can pay the trigger — the price lands later, so a
			# window opened on an empty hand is a wasted turn. Never doubled up
			# on a window that is already open.
			var icept := _find_ability(u, "Intercession")
			if icept != null and u.resource >= _eff_cost(u, icept) \
					and u.ability_ready(icept) and u.second_resource >= 1 \
					and not u.has_status("intercession") \
					and _any_hero_below(HOLY_VIGIL_AT):
				return [icept, u]
			var dplea := _find_ability(u, "Divine Plea")
			if dplea != null and u.second_resource >= dplea.faith_cost \
					and u.ability_ready(dplea) \
					and weakest_ally.hp < weakest_ally.max_hp * 0.30:
				empower_armed = _holy_empower_ok(u, dplea) \
					and weakest_ally.count_debuffs() > 0
				return [dplea, weakest_ally]
			# Hymn is the party button: it wants TWO wounded, not one.
			var hymn := _find_ability(u, "Hymn of Hope")
			if hymn != null and u.second_resource >= hymn.faith_cost and u.ability_ready(hymn) \
					and _heroes_below(0.70) >= 2:
				empower_armed = _holy_empower_ok(u, hymn)
				return [hymn, u]
			# Renewal is NOT in §6's minimum and is here deliberately: On the
			# Mend and the Renewal half of her throughput are unmeasurable if
			# the bot never casts it. Reported, not silently added.
			var renew := _find_ability(u, "Renewal")
			if renew != null and u.resource >= _eff_cost(u, renew) and u.ability_ready(renew) \
					and weakest_ally.hp < weakest_ally.max_hp * 0.8 \
					and not weakest_ally.has_status("renewal"):
				return [renew, weakest_ally]
			# Greater Heal otherwise — the fallback, so a hurt party is always mended (BATCH KB: Holy's card, never the kit's Heal).
			var hheal := _find_ability(u, "Greater Heal")
			if hheal != null and u.resource >= _eff_cost(u, hheal) and u.ability_ready(hheal) \
					and weakest_ally.hp < weakest_ally.max_hp:
				return [hheal, weakest_ally]
			# Devout: the Conviction toolkit.
			var bulwark_ab := _find_ability(u, "Bulwark of Fortitude")
			if bulwark_ab != null and u.resource >= _eff_cost(u, bulwark_ab) \
					and u.ability_ready(bulwark_ab) \
					and allies.filter(func(h): return h.hp < h.max_hp * 0.7).size() >= 2:
				return [bulwark_ab, u]
			var resolve_ab := _find_ability(u, "Sacred Resolve")
			if resolve_ab != null and u.resource >= _eff_cost(u, resolve_ab) \
					and u.ability_ready(resolve_ab) \
					and weakest_ally.hp < weakest_ally.max_hp * 0.7:
				return [resolve_ab, u]
			# BATCH AW §7 — CONSECRATED GROUND IS THE FAITH ENGINE NOW, so it
			# comes FIRST and goes up whenever it is off cooldown. The old
			# policy treated it as a mitigation button and only laid it at
			# three or more foes, which meant a sim measured a spec whose
			# party-wide Faith source was mostly absent.
			var ground_ab := _find_ability(u, "Consecrated Ground")
			if ground_ab != null and u.resource >= _eff_cost(u, ground_ab) \
					and u.ability_ready(ground_ab) \
					and not u.has_status("cons_ground"):
				return [ground_ab, u]
			# Divine Shield is the other Faith engine: keep it rolling, and
			# put it on whoever is LIKELIEST TO BE HIT NEXT rather than
			# round-robin — a shield that never gets struck builds no Faith.
			# Lowest health is the fallback when nothing is drawing fire.
			var shield_ab := _find_ability(u, "Divine Shield")
			if shield_ab != null and u.resource >= _eff_cost(u, shield_ab) \
					and u.ability_ready(shield_ab):
				var shield_t := _likeliest_target(allies)
				if shield_t == null or shield_t.has_status("barrier"):
					shield_t = weakest_ally
				if not shield_t.has_status("barrier"):
					return [shield_ab, shield_t]
			var zeal_ab := _find_ability(u, "Blessing of Zeal")
			if zeal_ab != null and u.resource >= _eff_cost(u, zeal_ab) and u.ability_ready(zeal_ab):
				# Kindle whoever holds a Divine Shield — doubled Faith gain
				# is worthless without absorbs to double (the old bot sent
				# the shield to the weakest and the zeal to the hardest
				# hitter, so the two never met). Highest Attack fallback.
				var zeal_t: BattleUnit = null
				for zh in allies:
					if zh.has_status("barrier") \
							and zh.get_status("barrier").get("divine", false):
						zeal_t = zh
						break
				if zeal_t == null:
					for zh in allies:
						if zeal_t == null or zh.attack > zeal_t.attack:
							zeal_t = zh
				if not zeal_t.has_status("zeal"):
					return [zeal_ab, zeal_t]
			# Occultist: the Old Gods' toolkit. BATCH AX §6 — two rules, or a
			# sim measures a spec nobody plays.
			#
			# (1) FOCUS RUIN RATHER THAN SPREADING IT. Ten-stack thresholds
			# reward working ONE target; a bot that debuffs whatever is
			# convenient never detonates at all. _ruin_focus overrides the
			# generic lowest-HP pick for everything he aims.
			# (2) AGAINST A BOSS, PRIORITISE BREAK — Shadowrend and Hex on the
			# boss, and HOLD the madness casts until it is Broken, since they
			# are refused outright before that (§2). Spending a turn on one is
			# spending the turn on nothing.
			var oc_t := _ruin_focus(foes, target_foe)
			var oc_gated: bool = oc_t.is_boss and not oc_t.broken
			var pact := _find_ability(u, "Dark Pact")
			if pact != null and u.resource >= _eff_cost(u, pact) and u.ability_ready(pact) \
					and u.hp > u.max_hp * 0.5 \
					and allies.filter(func(h): return h.hp < h.max_hp * 0.6).size() >= 2:
				return [pact, u]
			var hyst := _find_ability(u, "Mass Hysteria")
			if hyst != null and u.resource >= _eff_cost(u, hyst) and u.ability_ready(hyst) \
					and foes.size() >= 3 and not oc_gated:
				return [hyst, u]
			var mflay := _find_ability(u, "Mind Flay")
			if mflay != null and u.resource >= _eff_cost(u, mflay) and u.ability_ready(mflay) \
					and foes.size() >= 2 and not oc_gated:
				return [mflay, oc_t]
			var bwitch := _find_ability(u, "Bewitch")
			if bwitch != null and u.resource >= _eff_cost(u, bwitch) and u.ability_ready(bwitch) \
					and foes.size() >= 2 and not oc_t.has_status("bewitch") \
					and not oc_gated:
				return [bwitch, oc_t]
			var hex := _find_ability(u, "Hex of Ruin")
			if hex != null and u.resource >= _eff_cost(u, hex) and u.ability_ready(hex):
				return [hex, oc_t]
			return [u.abilities[0], oc_t]                # Smite / Shadowrend
	return [u.abilities[0], target_foe]


# BATCH AW §7 — WHICH ALLY IS LIKELIEST TO BE HIT NEXT, or null when nothing
# in the board state says. Used by the Devout's bot to aim Divine Shield: a
# shield that never gets struck builds no Faith, so "whoever is drawing fire"
# beats "whoever is hurt" as an opening question.
#
# THE ONLY HONEST SIGNAL ON THIS BOARD IS A TAUNT, and it is a certainty rather
# than a lean: `_enemy_turn` narrows a mocked enemy's whole target list to the
# taunter. Everything else an enemy does is a 40/60 roll between lowest health
# and `_threat_pick`, and lowest health is what the caller already falls back
# to — so guessing past the taunt would be inventing policy, not reading it.
# Companion taunts (mocked power 100+) are deliberately skipped: the beast
# eats the hit, and it cannot hold Faith.
func _likeliest_target(pool: Array) -> BattleUnit:
	for e in enemies:
		# BATCH KL — a taunt pulls no body of a Blood in the Water warband (`_choose_enemy_action`), so it names no target.
		if e.dead or not e.has_status("mocked") or _kj_combo == "Rage Company":
			continue
		var m_idx: int = e.status_power("mocked")
		if m_idx < 0 or m_idx >= heroes.size() or m_idx >= 100:
			continue
		var taunter: BattleUnit = heroes[m_idx]
		if not taunter.dead and pool.has(taunter):
			return taunter
	return null


# THE EMPOWER RULE FOR THE BOT (Batch AV §6), asked the same way by every
# Holy cast so the policy lives in one place:
#   * Avatar of Mercy makes it unconditional — it now GRANTS a stack.
#   * If ARDOR is learned, bank to its threshold first and Empower freely
#     above it. Below the threshold the surcharge is a real spend, and the
#     rhythm the node exists for is "bank, then spend".
#   * NEVER Empower down past a Resurrection she could otherwise cast. Her
#     identity is the raise; a prettier Hymn is not worth losing it.
func _holy_empower_ok(u: BattleUnit, ab: Ability) -> bool:
	if u.second_resource_name != "Mercy":
		return false
	if u.avatar_of_mercy > 0:
		return true
	if u.ardor_at > 0 and u.second_resource < u.ardor_at:
		return false
	var free_empower: bool = u.ardor_at > 0 and u.second_resource >= u.ardor_at
	var surcharge := 0 if free_empower else 1
	if u.second_resource < ab.faith_cost + surcharge:
		return false
	var res_ab := _find_ability(u, "Resurrection")
	if res_ab != null \
			and u.second_resource - ab.faith_cost - surcharge < res_ab.faith_cost:
		return false
	return true


# BATCH KS §2 — THE BOT's THAW (DV40): Unburden (the Cleric's kit) or Dispel (drafted), castable, on the lowest-health Entombed
# hero; [] when there is none or no card.
func _bot_thaw_pick(u: BattleUnit) -> Array:
	var tombs: Array = heroes.filter(func(b): return _is_entombed(b))
	if tombs.is_empty():
		return []
	for card in ["Unburden", "Dispel"]:
		var ab := _find_ability(u, card)
		if ab != null and _ability_usable(u, ab):
			return [ab, _lowest_hp(tombs)]
	return []


# THE BASTION'S BOT CASE (`_autoplay_pick`): spend the bank on the basic once it
# is at least as large as the basic's own nominal blow, at the rotation's mark.
func _bot_redoubt_pick(u: BattleUnit) -> Array:
	if not u.is_hero or u.is_companion or not u.has_engine("redoubt") \
			or u.abilities.is_empty():
		return []
	var basic: Ability = u.abilities[0]
	if u.redoubt_bank < maxf(basic.damage * 0.01 * u.attack, 1.0) \
			or not _ability_usable(u, basic):
		return []
	var foes := enemies.filter(func(e): return _pickable(e))
	if foes.is_empty():
		return []
	# BATCH KE §2 — the mark passes over a Rootbound body while another stands (`_bot_mark_pool`).
	var mark_foes := _bot_mark_pool(foes)
	var broken_foes := mark_foes.filter(func(e): return e.broken)
	return [basic, _lowest_hp(broken_foes) if not broken_foes.is_empty() else _lowest_hp(mark_foes)]


# feat/butcher-core — THE BUTCHER'S BOT CASE: the fullest wound standing at 100 or more is opened with the basic attack, at once (a
# policy: it holds none for 200, so no automated fight leaves one held).
func _bot_butcher_pick(u: BattleUnit) -> Array:
	if not u.is_hero or u.is_companion or not u.has_engine("butcher") or u.abilities.is_empty() \
			or not _ability_usable(u, u.abilities[0]):
		return []
	var best: BattleUnit = null
	for e in _bot_mark_pool(enemies.filter(func(f): return _pickable(f))):
		if e.bleed_buildup >= 100 and (best == null or e.bleed_buildup > best.bleed_buildup):
			best = e
	return [] if best == null else [u.abilities[0], best]


# BATCH AX §6 — THE BOT WORKS ONE TARGET. Ruin detonates on multiples of ten
# and the stacks live on the enemy, so spreading the mark across a warband is
# how a build never sees its own payoff. The deepest mark wins; a field with no
# mark on it yet falls back to the generic pick, and an UNBROKEN BOSS outranks
# both, because Break is the gate on the other half of his kit.
func _ruin_focus(foes: Array, fallback: BattleUnit) -> BattleUnit:
	if foes.is_empty():
		return fallback
	# BATCH KE §2 — THE FOCUS PASSES OVER A ROOTBOUND BODY WHILE ANOTHER STANDS (`_bot_mark_pool`, DV38): it ranks an unbroken
	# boss first, which the Warden's grove answers. The bot's own aim, asked by the Cleric's rotation alone.
	foes = _bot_mark_pool(foes)
	for e in foes:
		if e.is_boss and not e.broken:
			return e
	var best: BattleUnit = fallback
	var best_r := 0
	for e in foes:
		var r: int = e.status_stacks("ruin")
		if r > best_r:
			best_r = r
			best = e
	return best


# BATCH AY §7 — WHAT A BOON IS WORTH TO THE BOT RIGHT NOW, so "swap only when
# the incoming boon is the better one" is a comparison and not a vibe. Each
# kind's own read site decides its base worth; `_bond_mult` supplies the
# Loyalty curve, which is what makes an established beast expensive to give
# up. An ABSENT kind is valued at the curve it would arrive on — it keeps its
# meter, so a beast rotated out and back is not starting from nothing.
#
# BATCH EU §1 — IT MIRRORS `_bond_mult` AND MUST MIRROR THE CONVERSION WITH IT.
# This is the boon's curve computed a second time so the bot can price a swap
# it has not made yet; leaving the old shape here would have made the bot
# UNDER-value exactly the deep bonds the conversion pays most for, and it would
# have drifted silently because nothing compares the two functions.
func _bot_boon_worth(hunter: BattleUnit, kind: String) -> float:
	var l: int = int(hunter.loyalty.get(kind, 0))
	var curve := _bond_curve(hunter, l + _bond_converted(hunter, kind, l))
	match kind:
		"canis":
			# +15% damage per enemy under 35% health — worth what the field is.
			var wounded := enemies.filter(func(e): return not e.dead \
				and e.hp < e.max_hp * 0.35).size()
			return 0.15 * curve * maxf(float(wounded), 0.5)
		"ursus":
			# 10% less damage taken, and it draws the blows — worth double
			# while the hunter himself is in danger.
			return 0.10 * curve * (2.0 if hunter.hp < hunter.max_hp * 0.5 else 1.0)
		"aguila":
			# +10% crit for the whole party: flat, and always live.
			return 0.10 * curve
		"aper":
			# BATCH HF — its charge lands 15% harder a curve step, and every third
			# charge stuns: priced at its boon, flat, as the eagle's is. The stun is
			# not priced in — it is the same every third strike at any Loyalty.
			return APER_BOON_PCT * curve
	return 0.0


# THE BOT'S MARK (Batch AZ §7), the AX `_ruin_focus` shape. A Sharpshooter
# aims everything he casts at the enemy he is already working, and gives it up
# only when it is dead — the ONE answer to "who is he shooting", so no pick in
# the hunter branch can quietly break the meter the spec is made of. Any other
# hunter keeps whatever the generic picker chose.
func _focus_mark(u: BattleUnit, fallback: BattleUnit) -> BattleUnit:
	if not u.has_engine("lethal_aim"):
		return fallback
	if u.last_attack_target != null and not u.last_attack_target.dead:
		return u.last_attack_target
	return fallback


# THE BOT's POLICY (an instrument's choice, not a rule): copies only to finish the main target before it acts again —
# the fewest whose plain damage, at the middle of the roll and through its armour, reaches its health; none when the
# card alone does, or when the caps cannot. No die is drawn.
func _bot_overdraw(u: BattleUnit, ab: Ability, t: BattleUnit) -> int:
	var most := _overdraw_max(u, ab)
	if most <= 0 or t == null or t.dead or t.is_hero:
		return 0
	var per := float(ab.damage) * 0.01 * u.attack * (1.0 - t.effective_armor())
	var base := float(maxi(ab.multi_hits, 1))
	if per <= 0.0 or per * base >= float(t.hp):
		return 0
	for n in range(1, most + 1):
		if per * (base + float(n)) >= float(t.hp):
			return n
	return 0


# BATCH KE §2 — THE BOT ANSWERS THE WARDEN's QUESTION, A POLICY (DV38 in the census of record): its MARK — Broken first, then
# lowest health — passes over a body that is Rootbound now while another pickable body stands, as a player reading the chip
# would. Asked at the bot's six mark sites only — the fallback's, the two kit branches', the Bastion's, the Edict's (KT) and the Cleric's Ruin
# focus; a card's own aim, and a rule's own choice of the lowest-health foe (Long Watch, a companion's re-aim, the eagle's
# dive), read `_lowest_hp` as they stand.
func _bot_mark_pool(foes: Array) -> Array:
	var open := foes.filter(func(e): return not (e.rootbound > 0.0 and _rootbound_holds(e)))
	var pool := open if not open.is_empty() else foes
	# BATCH KR §2 — AND THE TYRANT's QUESTION, A POLICY (DV39): an Overheated body first, where one is pickable, as a player
	# reading the chip would — Break it before its move comes. Read off the body (`overheat_share`), never off the chip.
	var hot := pool.filter(func(e): return e.overheat_share() > 0.0)
	return hot if not hot.is_empty() else pool


# BATCH KT §2 — THE BOT HEEDS THE EDICT (a POLICY, DV41): while one stands, the basic attack at the bot's mark — the fallback
# arm's aim (`_bot_mark_pool`, a Broken body first) — so the bot pays no toll. Items cost no turn and stay as they are. Nothing
# when no Edict stands, or when the basic cannot be used.
func _bot_edict_pick(u: BattleUnit) -> Array:
	if u == null or not u.is_hero or u.is_companion or u.abilities.is_empty() or not _edict_stands():
		return []
	var basic: Ability = u.abilities[0]
	if not _ability_usable(u, basic):
		return []
	var ed_foes := enemies.filter(func(e): return _pickable(e))
	if ed_foes.is_empty():
		return []
	var ed_mark := _bot_mark_pool(ed_foes)
	var ed_broken := ed_mark.filter(func(e): return e.broken)
	return [basic, _lowest_hp(ed_broken) if not ed_broken.is_empty() else _lowest_hp(ed_mark)]


# ---------- the bot: the player's door, its own choice ----------

# Rise Again while a hero is down (and nothing else while it waits for the price); else Stand Together while no hero holds it and
# one standing is hurt; else Press On when the pool is full. The first fallen hero in the order is the one it stands up.
func _bot_resolve_pick(u: BattleUnit) -> String:
	if heroes.any(func(h): return h.dead) and not _resolve_rose:
		return "rise" if _resolve_refusal(u, "rise") == "" else ""
	if _resolve_refusal(u, "stand") == "" \
			and not heroes.any(func(h): return not h.dead and h.has_status("stand_together")) \
			and heroes.any(func(h): return not h.dead and h.hp < h.max_hp * RESOLVE_BOT_HURT):
		return "stand"
	if _resolve_refusal(u, "press") == "" and resolve >= RESOLVE_CAP:
		return "press"
	return ""


func _bot_resolve(u: BattleUnit) -> void:
	var move := _bot_resolve_pick(u)
	if move != "":
		await _resolve_call(u, move)
