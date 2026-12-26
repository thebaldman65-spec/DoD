# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE FIGHT's END: victory and defeat, the boss's resolution, the spoils and the run summary.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_bot.gd"

func _check_end() -> void:
	if battle_over:
		return
	var victory := enemies.all(func(e): return e.dead) and not stalemate
	var defeat := heroes.all(func(h): return h.dead) or stalemate
	if not victory and not defeat:
		return
	battle_over = true
	# feat/fight-modifiers — the run's tracking and the spent modifiers, booked once whoever ends the fight.
	_fm_close()
	# feat/event-oath-stone — the oath read at the fight's end: kept, raised by a zone boss's fall, or broken.
	if Run.active:
		_oath_line = Oaths.fight_close(Run, victory, String(Run.encounter.get("type", "")))
	if _readout != null:
		_readout.finish(victory, stalemate)
	if sim:
		sim_done += 1
		_stat("battles")
		# Batch AX §0: the denominators for the two Ruin numbers. A run is mostly
		# trash, so averaging detonations over ALL battles would bury the boss
		# half — which is the half the design is aimed at.
		if heroes.any(func(h): return h.has_engine("old_gods")):
			_stat("ruin_boss_battles" if _boss_fight() else "ruin_trash_battles")
		# BATCH CY §0 — ROUNDS TO RESOLUTION, SPLIT THE WAY THE DESIGN SPLITS.
		# Trash / elite / boss, because "how long is a fight" has three answers
		# and the ramp specs live or die on the shortest of them. The party size
		# is counted from the units that STARTED the battle (dead included) —
		# dividing by the survivors would make a wipe read as a long fight.
		var cy_kind := "trash"
		if _boss_fight():
			cy_kind = "boss"
		elif Run.active and String(Run.encounter.get("type", "")) in ["elite", "miniboss"]:
			cy_kind = "elite"
		var cy_party := heroes.filter(func(h): return not h.is_companion).size()
		_stat("cy_battles_" + cy_kind)
		_stat("cy_rounds_" + cy_kind, float(_cy_turns) / maxf(float(cy_party), 1.0))
		# And the four meters, banked per battle a spec STOOD in so the average
		# is over its own fights rather than over every battle in the sim.
		for cy_h in heroes:
			if cy_h.is_companion:
				continue
			# BATCH GK — per held ENGINE: a hero holding two books both meters.
			for cy_pid in cy_h.engines:
				if not cy_pid in ["bloodrage", "pack", "lethal_aim", "conviction"]:
					continue
				_stat("cy_meter_n_" + cy_pid)
				_stat("cy_meter_" + cy_pid,
					float(_cy_peak.get(cy_pid, 0.0)))
				# BATCH CZ §1 — THE RATE'S OWN DENOMINATOR, banked the same way and
				# on the same tick so the two can never be averaged over different
				# battles. `cy_meter_bloodrage` says how deep the band got; this
				# says how much Rage was spent to get there, and the quotient is
				# what `FRENZY_RAGE_PER_STEP` is set against. Read at battle END
				# rather than sampled per turn, because `rage_spent` only ever
				# rises — the end value IS the peak.
				if cy_pid == "bloodrage":
					_stat("cz_rage_spent", float(cy_h.rage_spent))
		# BATCH BJ §3a — the signature table's numerators and denominators:
		# for every spec STANDING in this battle, one denominator tick and this
		# battle's moment counts, split trash/boss exactly as Ruin's are. The
		# "_b" pair is the spec's second moment (holds ≥3 / Intercessions /
		# beast deaths); specs without one simply never book it.
		var sig_kind := "boss" if _boss_fight() else "trash"
		for sg_h in heroes:
			if sg_h.is_companion:
				continue
			# BATCH GK — per held ENGINE, as the meters above are.
			for sg_pid in sg_h.engines:
				_stat("sigb_%s_%s" % [sg_pid, sig_kind])
				var sg_n: float = _b_sig.get(sg_pid, 0.0)
				if sg_n > 0.0:
					_stat("sig_%s_%s" % [sg_pid, sig_kind], sg_n)
				var sg_n2: float = _b_sig.get(sg_pid + "_b", 0.0)
				if sg_n2 > 0.0:
					_stat("sig2_%s_%s" % [sg_pid, sig_kind], sg_n2)
		# BATCH AW §0 — THE ONE NEW NUMBER, and it is the whole batch in one
		# figure: how much maximum health Conviction lent the Devout over the
		# course of this fight. Banked here rather than at the growth site so
		# it is a PER-BATTLE total, and the maximum observed is tracked
		# alongside because §1 ships 3% uncapped as a deliberate trial and the
		# Apostle row is what decides whether it needs a ceiling.
		for cg_h in heroes:
			if not cg_h.has_engine("conviction"):
				continue
			_stat("conviction_growth", float(cg_h.conviction_hp_gained))
			_stat("conviction_battles")
			if cg_h.conviction_base_hp > 0:
				_stat("conviction_growth_pct", 100.0 * cg_h.conviction_hp_gained
					/ float(cg_h.conviction_base_hp))
			sim_stats["conviction_growth_max"] = maxf(
				sim_stats.get("conviction_growth_max", 0.0),
				float(cg_h.conviction_hp_gained))
		# Fights that never reached round 3 record their end state (a win
		# counts 0 standing — the field emptied before AoE could feed).
		if not _r3_recorded:
			_r3_recorded = true
			_stat("enemies_alive_r3",
				enemies.filter(func(e): return not e.dead).size())
		if victory:
			_stat("wins")
		for h in heroes:
			if not h.dead:
				_stat("surviving_hero_hp_pct", h.hp / float(h.max_hp))
				_stat("surviving_heroes")
		# Batch W: per-spec sample counts + share pools. A rotated report
		# needs "this spec's slice of the battles it was IN"; for a fixed
		# party the pool equals the stage total, so old shares reproduce.
		var b_dmg_total := 0.0
		var b_all_total := 0.0
		for k in _b_slice:
			b_all_total += _b_slice[k]
			if String(k).begins_with("dmg_hero_"):
				b_dmg_total += _b_slice[k]
		# BATCH BF §1: the Break-dealt pool, from its own slice. Same rule as
		# the two above — the party's Break output over the battles this spec
		# stood in — so a rotated report and a fixed one read the same way.
		var b_bd_total := 0.0
		for k in _b_bd_slice:
			b_bd_total += _b_bd_slice[k]
		for h in heroes:
			if h.is_companion:
				continue
			_stat("n_hero_" + h.unit_name)
			_stat("pool_dmg_hero_" + h.unit_name, b_dmg_total)
			_stat("pool_all_hero_" + h.unit_name, b_all_total)
			_stat("pool_bd_hero_" + h.unit_name, b_bd_total)
		if run_sim:
			# RunSim replays the real victory/defeat flow (minus UI and
			# persistence), walks the map to the next fight, and reloads
			# this scene — or prints the run report and quits.
			RunSim.on_battle_end(Run, self, victory)
			return
		if sweep and sim_done % sim_target == 0:
			# Stage boundary: bank this budget's stats, start the next clean.
			var stage := int(sim_done / float(sim_target))
			print("sweep: budget %d done — %d/%d wins" % [SWEEP_BUDGETS[stage - 1],
				int(sim_stats.get("wins", 0.0)), int(sim_stats.get("battles", 0.0))])
			sweep_stats.append(sim_stats)
			sim_stats = {}
		var total_target := sim_target * (SWEEP_BUDGETS.size() if sweep else 1)
		if sim_done < total_target:
			get_tree().reload_current_scene()
		else:
			if sweep:
				_print_sweep_report()
			else:
				_print_sim_report()
			get_tree().quit()
		return
	if not Run.active:
		# Standalone battle scene (testing): simple restart loop.
		if victory:
			_sfx("victory", -4.0)
			_show_end("VICTORY", "The Decay recedes... for now.",
				[["Fight Again", func(): get_tree().reload_current_scene()]], true)
		else:
			_sfx("defeat", -4.0)
			_show_end("THE HEROES HAVE FALLEN", "The cycle begins anew.",
				[["Fight Again", func(): get_tree().reload_current_scene()]])
		return

	# Run mode: sync state back and route through the map.
	for id in items:
		Run.items[id] = items[id][1]
	# Batch Z: bank this battle's hero damage into the run ledger while the
	# battle scene still exists — the scene reloads between fights, so
	# anything not banked here dies with it.
	Run.tally_add("battles")
	for key in _run_slice:
		Run.tally_damage(String(key).trim_prefix("dmg_hero_"), _run_slice[key])
	_bank_run_ledgers()
	if victory:
		# Node scaling: every combat victory grows the party (+2% of base
		# Attack and HP at the next spawn).
		Run.combat_wins += 1
		for i in heroes.size():
			# Keep the saved max in sync with talents/runes/scaling so full
			# heals reach the true maximum — but nothing a single battle did to
			# max_hp may leave it. The three-field arithmetic (two gains off,
			# Rot's loss back on) lives in ONE place now —
			# BattleUnit.sync_victory_state, shared with RunSim.on_battle_end
			# (Batch BJ §1) — read the sign-order block there before touching it.
			heroes[i].sync_victory_state(Run.party[i])
		# BATCH GH — the beasts a quit would have brought back do not outlive the
		# fight that fielded them; the next fight's Beastmaster calls his own.
		for gh_m in Run.party:
			gh_m.erase(COMPANIONS_STANDING)
		# BATCH LD — LASTING WOUNDS: a hero still down now takes one (`Run.wound_the_fallen`, the sim's door too), before
		# the heal, so the heal reads the maximum the wound left.
		_wound_line = Run.wound_line(Run.wound_the_fallen())
		var node_type := String(Run.encounter.get("type", "fight"))
		# BATCH BM §6: NOTHING here awards a talent point any more. Fights,
		# elites and mini-bosses pay gold and their own spoils; a ZONE BOSS
		# banks a meta point to Profile in _resolve_boss; the END BOSS pays a
		# relic and no points at all.
		# feat/event-ridge-watch — a fight whose war chest was raided (`no_reward`) pays none of its own spoils: no purse, and
		# nothing its kind drops. The clearing heal, the Decay and a bargain's reward are not its spoils, and stand.
		var no_spoils: bool = _fight_mods.any(func(m): return String(m.get("mod", "")) == "no_reward")
		# BATCH MA — an ordinary fight pays the one reward the map showed: gold, or a pick and no gold (queued with the rows below).
		var ma_pick: bool = Run.won_fight_reward() in ["ability", "rune"]
		var gold_gain := 0 if no_spoils or ma_pick else Run.award_gold(node_type)
		# §6: clearing ANY slot heals the party. This is the whole of the
		# rest-node replacement, and it rides the SAME relic hook the Chalice of
		# Dawn already used, so the relic\'s 10% stacks on top of the base 15%.
		# BATCH JD §2, JE §1: and a hero still down at the end of this fight takes the relics and not the base.
		Run.clearing_heal()
		# feat/fight-modifiers — an event's heal after a won fight, after the clearing heal.
		# feat/event-oath-stone — a run modifier lifted since the spawn (an oath broken at this fight's end) heals nobody.
		var fm_live := {}
		for fm_m in Run.fight_mods:
			fm_live[int(fm_m.get("uid", -1))] = true
		_fm_heal_line = FightMods.heal_after_win(Run, _fight_mods.filter(func(fm_m): return String(fm_m.get("scope", "")) != "run" \
			or fm_live.has(int(fm_m.get("uid", -1)))))
		var v_mana := Run.relic_add("victory_mana_pct")
		if v_mana > 0.0:
			Run.restore_mana(v_mana)
		var v_gold := int(Run.relic_add("victory_gold"))
		if v_gold > 0:
			Run.gold += v_gold
			# BATCH LF — AND IT IS ON THE CARD AND IN THE TALLY. Both victory cards print `gold_gain`, so the Bell's
			# coin joins it here, after `Run.award_gold` and outside it: `gold_find_mult` (the Tithing Scales, the King's
			# Ledger) is read inside it, so the Bell's coin stays unmultiplied. The run summary's gold line counts it.
			gold_gain += v_gold
			Run.tally_add("gold_earned", v_gold)
		# §3: the accepted bargain pays out. claim_reward CLEARS the pending
		# modifier as well, which is why it is called on the victory path even
		# when there is nothing to pay — nothing may leak into the next battle.
		var bargain := Run.claim_reward()
		var reward_text := String(bargain.get("text", ""))
		var merchant_owed: bool = bool(bargain.get("shop", false))
		# BATCH LK §1 — THE SPOILS ARE ROWS: a short label and its line, read down one column (`_show_spoils`); every
		# award below is paid by the same call in the same order as before.
		var rows: Array = []
		var leads := PackedStringArray()
		if reward_text != "":
			# The row's label already says *the bargain*; its line drops the words that said it again.
			rows.append(["THE BARGAIN", reward_text.replace("\n", " ").replace("RUNE (the bargain): ", "A rune: ")
				.replace(" (the bargain)", ""), bool(bargain.get("pick", false))])
		# BATCH LC — THE DECAY: a long fight feeds it, the mini-boss and a zone boss push it back (the one door).
		_decay_line = Run.decay_after_victory(node_type, _turns_taken)
		_spoil_row(rows, _decay_line)
		_spoil_row(rows, _wound_line)
		_spoil_row(rows, _fm_heal_line)
		if no_spoils:
			rows.append(["NO SPOILS", "the war chest was emptied before the fight."])
		_spoil_row(rows, _oath_line)  # feat/event-oath-stone
		# BATCH HK §1 — A NORMAL FIGHT DROPS ONE RUNE, RANDOM (ruled) — onto the hero
		# whose class it is, or into the bag for a crest rune, since HR §1.
		# The `fight` node only: an elite pays its cache below, a mini-boss its
		# upgrade pick, a boss its relic, pick and slot — and the ruling names normal
		# fights, so none of those three drops one too. The roll is `Run`'s one door
		# (`drop_after_fight`), and a full holding keeps the rune for the picks screen's no-room row.
		if node_type == "fight" and not no_spoils:
			_spoil_row(rows, _fight_drop_line())
			# BATCH MA — the pick the map promised, in the words an elite's two carry. With nothing left to offer, the fight's gold.
			if ma_pick and Run.award_fight_pick(Run.won_fight_reward()):
				var ma_offer: int = (Run.party_picks.back() as Dictionary)["offer"].size()
				if Run.won_fight_reward() == "ability":
					rows.append(["THE DRAFT", "the heroes may choose one new ability of %d, on the map." % ma_offer])
				else:
					rows.append(["RUNE CACHE", "the heroes may choose one of %d, on the map." % ma_offer])
			elif ma_pick:
				gold_gain += Run.award_gold(node_type)
		# Elite spoils: a rune for a random hero + a consumable on top of the
		# bigger gold purse — the snowball reward for hunting elites.
		if node_type == "elite" and no_spoils:
			Run.tally_add("elites")
		elif node_type == "elite":
			Run.tally_add("elites")
			var spoils_at := rows.size()
			rows.append(["ELITE SPOILS", _drop_item_line(Run.random_loot())])
			# BATCH BO §3 — AN ELITE ALWAYS OFFERS A DRAFT, on victory, and the
			# designer's reason is stated rather than inferred: the player
			# should always feel their build is improving. Elites run 0-3 per
			# zone since BK, so picks are ROUTE-DEPENDENT — a greedy route
			# drafts far more than a cautious one, which is the map's risk axis
			# paying out in a new currency.
			#
			# BATCH BX §2 — EVERY LIVING HERO, NOT ONE DRAWN AT RANDOM. BO
			# offered to one because four offers in sequence after every elite
			# would slow a run; BX answers that with a SCREEN (one screen, four
			# columns) rather than with a smaller reach. EACH DRAWS FROM THEIR
			# OWN POOL — `award_draft_pick` rolls per member off that member's
			# spec pool and class pool (the ledger since retired) — so a Pyromancer can
			# never be offered a Warden card.
			#
			# THIS IS A 4x INCREASE IN DRAFTING AND IT SHIPS TO BE FELT. A hero
			# has five spec cards and six class cards against four draftable
			# slots, so a hero at cap will be dropping something at nearly every
			# elite. That may be exactly right or it may be churn; the designer
			# has taken the call knowingly, and NOTHING HERE IS PRE-TUNED — not
			# the cap, not the offer size, not the one-in-four seam.
			#
			# THE FALLEN ARE ALREADY UP BY THIS LINE, and it is an ordering that
			# was verified rather than assumed (§2's own instruction). The
			# revive lives in `BattleUnit.sync_victory_state`, called in the
			# loop ~50 lines above this one, and it returns a fallen hero at 20%
			# of their maximum — so "a hero who fell drafts normally" is a
			# consequence of the existing order, not a rule this batch had to
			# add. A hero can only be dead here if the party won without them
			# being restored, which that sync makes impossible.
			#
			# **feat/party-picks — ONE PICK FOR THE PARTY NOW** (`draft-and-builds.md` §1, the designer's): four cards from
			# across the party's classes, one taken, on the map (`Run.award_party_draft`).
			if Run.award_party_draft("elite"):
				rows.append(["THE DRAFT", "the heroes may choose one new ability of %d, on the map." % \
					(Run.party_picks.back() as Dictionary)["offer"].size()])
			# Rune pick-of-3 (Batch X): candidates rolled NOW and stored on the
			# member (never rerolled), chosen on the hero card.
			#
			# ── BATCH FM §2 — THE CACHE SAYS WHAT IT FOUND, INCLUDING NOTHING ─
			#
			# **THE COUNT IS READ OFF THE TRIPLE INSTEAD OF WRITTEN INTO THE
			# SENTENCE.** It said *"one of three"* unconditionally, which was
			# true while the generated family floored every draw; FM §1 makes a
			# SHORT triple ordinary (`roll_rune_candidates` offers what is left
			# rather than discarding it), and a spoils line promising three
			# where two arrive is the screen lying about a reward.
			#
			# **AND AN EMPTY CACHE IS ANNOUNCED RATHER THAN OMITTED.** With no
			# line at all the elite simply appears not to have carried one, and
			# the player has no way to tell a pool he has exhausted from a drop
			# that failed. Runes-off keeps the silence — there is no rune layer
			# to explain — which is the same split the Peddler draws.
			# feat/party-picks — and the cache is the party's too: four runes from across its classes, one taken.
			if Run.award_party_runes("elite"):
				rows.append(["RUNE CACHE", "the heroes may choose one of %d, on the map." % \
					(Run.party_picks.back() as Dictionary)["offer"].size()])
			elif Run.runes_mode() != "off":
				rows.append(["RUNE CACHE", "nothing in it for anyone here — no rune is left that any hero can take."])
			# Gravelight Lantern: the spoils pile runs deeper.
			for extra_i in int(Run.relic_add("loot_extra")):
				rows[spoils_at][1] = "%s; %s (Gravelight Lantern)" % [rows[spoils_at][1], _drop_item_line(Run.random_loot())]
		# §4: the mini-boss awards a GENERIC ABILITY UPGRADE chosen from three,
		# not an ability. No consumable, no rune cache.
		if node_type == "miniboss":
			Run.tally_add("elites")
			var mb_names := PackedStringArray()
			for member in ([] if no_spoils else Run.party):
				if Run.award_upgrade_pick(member):
					mb_names.append(_hero_label(member))
			# APPEND, never assign. A mini-boss carries a bargain (AO §2 put the
			# offer in front of it), so the bargain's line is already in
			# `rows` by here, and assigning would swallow it — a reward that
			# vanishes without a word is the exact failure the item cap's
			# refusal message exists to avoid.
			leads.append("The way is open.")
			if not mb_names.is_empty():
				# BATCH GF — "one of three" UNTIL GF: `roll_upgrade_offer` offers
				# what fits and "shows what exists rather than padding", so an
				# offer can hold one or two, and one line names every hero paid.
				rows.append(["ABILITY UPGRADE", _may_choose(mb_names, "one")])
		Run.save_run()
		_sfx("victory", -4.0)
		if node_type in ["boss", "endboss"]:
			_resolve_boss(gold_gain, node_type == "endboss")
		else:
			if ma_pick and gold_gain == 0:
				leads.insert(0, "The heroes recover %d%%.%s" % [int(round(Run.victory_heal_pct() * 100)), Run.clearing_heal_note()])
			else:
				leads.insert(0, "+%d gold · the heroes recover %d%%.%s" % [
					gold_gain, int(round(Run.victory_heal_pct() * 100)), Run.clearing_heal_note()])
			# BATCH BK §3/§5: NOTHING is rolled behind a cleared fight any more.
			# The merchant and the event are MAP NODES the player routed to, or
			# past. The only thing that can still stand between a victory and the
			# map is the bargain's own "a merchant follows the fight" reward — and
			# that one was BOUGHT, with a bargain's modifier (severity 1's since HW §2).
			var buttons: Array = [["Continue", _to_map]]
			if merchant_owed:
				rows.append(["AHEAD", "A merchant waits on the road."])
				buttons = [["Continue", _to_after]]
			Run.save_run()
			_show_spoils("VICTORY", leads, rows, buttons)
	else:
		# Wipes count toward the profile only for real runs (sims never
		# carry Run.active). Batch AC: nor does dying in a DEBUG-SUMMONED
		# fight — the run really is over, but "cycles lost to the Decay"
		# should not count a fight the tester conjured out of a menu. This
		# is the one Profile booking a summoned node can reach.
		if Run.active and not Run.debug_summon:
			Profile.note_wipe(Run.chronicle_keys())
		# Batch Z: snapshot BEFORE the clear (see the completion branch).
		var wipe_snap := _run_snapshot("wipe", "")
		Run.active = false
		Run.clear_save()
		_sfx("defeat", -4.0)
		_show_run_summary(wipe_snap)


# ---------- the boss slots (Batch AN §4, rewired by BATCH BM §6) ----------
#
# THREE ZONE BOSSES, THEN A FOURTH BOSS AFTER ZONE 3. A zone boss — INCLUDING
# THE THIRD, which used to be the end boss — awards every hero an ability pick
# (the spec pool first, then EA's and EH's two fallbacks), a relic unlock, and
# BANKS ONE META TALENT POINT PER CLASS to Profile (`award_zone_boss_points`
# pays each class once since FX). The END BOSS is its own slot: it awards a
# relic, always; NO ability pick (nothing follows it); NO talent points; and it
# is what OPENS THE META TREE'S TIERS at the difficulty it was beaten on.
func _resolve_boss(gold_gain: int, is_end: bool) -> void:
	var relic := Relics.unlock_random()
	var boss_text := "+%d gold." % gold_gain
	# BATCH LC — the boss's fall moved the Decay (`_check_end`'s victory branch asked the door before this screen).
	if _decay_line != "":
		boss_text += "\n\n" + _decay_line
	if _wound_line != "":
		boss_text += "\n\n" + _wound_line
	if not is_end:
		# BATCH LK §1 — the zone boss's card in the victory card's rows (`_show_spoils`); `boss_text` above feeds the run
		# summary on the end boss's path alone.
		var rows: Array = []
		_spoil_row(rows, _decay_line)
		_spoil_row(rows, _wound_line)
		_spoil_row(rows, _fm_heal_line)
		_spoil_row(rows, _oath_line)  # feat/event-oath-stone
		Run.bank_zone_boss_points()
		# BATCH GF — "EACH SPEC" UNTIL GF, AND NO SPEC HAS BANKED ANYTHING SINCE FX:
		# the purse keys to the class, and `award_zone_boss_points` pays a class
		# once however many of its specs walked.
		rows.append(["TALENTS", "Each class that walked this road banks 1 talent point."])
		# BATCH CT §1 — THE POUCH GROWS, AND IT IS ANNOUNCED HERE.
		# §1 said to copy the rune ladder's zone-victory announcement; there is
		# no such announcement to copy (Batch AN §9 deleted the rune ladder
		# outright and rune_slots() has been flat 3 ever since), so this is it,
		# written to sit beside the talent-point line the player already reads on
		# this screen. It is computed from the ladder rather than restated, so it
		# cannot drift from ITEM_SLOTS_BY_ZONE.
		var slots_now := Run.item_slots()
		var next_zone_i: int = mini(Run.zone_idx + 1,
			Run.ITEM_SLOTS_BY_ZONE.size() - 1)
		var slots_next: int = int(Run.ITEM_SLOTS_BY_ZONE[next_zone_i])
		if Run.has_next_zone() and slots_next > slots_now:
			rows.append(["THE PACKS ARE RE-SLUNG", "the pouch holds %d kinds now, not %d." % [
				slots_next, slots_now]])
		if not relic.is_empty():
			rows.append(["RELIC UNLOCKED", "%s — %s" % [relic["name"], relic["desc"]]])
		# BATCH EG §1 — THE ABILITY SLOT, AND IT ARRIVES BEFORE THE AWARD.
		#
		# **THE ORDER IS THE WHOLE POINT AND IS WHY THIS IS ABOVE THE AWARD
		# (`Run.award_party_draft`, since feat/party-picks) RATHER THAN INSIDE IT.** The brief asked
		# whether the slot arrives WITH the award or separately, and the answer
		# is separately: it is granted by the boss dying, not by the award being
		# offered, so a hero whose spec pool AND fallback pool are both empty
		# still gains the slot. Granting it FIRST is what makes "a hero at cap
		# can still receive both" true — a party pick the map screen
		# resolves through `Run.take_party_pick`, which reads
		# `ability_slots_full` off `ability_slot_cap()`, and that cap has
		# already moved by the time the player clicks.
		#
		# It is announced from the LADDER rather than from a written number, so
		# it cannot drift from `ABILITY_SLOTS_BY_BOSS` — the pouch line four
		# lines up is the shape this copies, and CT wrote that one because the
		# rune ladder the brief named did not exist to copy either.
		var cap_before := Run.ability_slot_cap()
		Run.note_zone_boss_cleared()
		# BATCH LD — and the boss's fall treated every hero's oldest wound: the card says whose.
		_spoil_row(rows, Run.wound_treated_line(Run.zone_boss_treated))
		var cap_now := Run.ability_slot_cap()
		if cap_now > cap_before:
			rows.append(["THE ROAD TEACHES", "every hero carries %d abilities now, not %d." % [
				cap_now, cap_before]])
		# feat/party-picks — THE ZONE BOSS GIVES TWO PARTY PICKS (`draft-and-builds.md` §1), each four cards from across the
		# party's classes (the class boss pools beside the draft pools), one taken from each.
		var boss_picks := int(Run.award_party_draft("boss")) + int(Run.award_party_draft("boss"))
		if boss_picks > 0:
			rows.append(["NEW ABILITY", "the heroes may choose %s, on the map." % (
				"one new ability" if boss_picks == 1 else "two new abilities, one from each offer")])
		# BATCH GF — SAVED WHETHER OR NOT A PICK WAS AWARDED. The slot ladder moved
		# two lines up and it is run state; inside the `if` above it reached the
		# disk only when some hero was paid. A resume from this card LEAVES IT
		# (`Run.leave_zone_boss`), and it must leave with the ladder where the boss
		# left it.
		Run.save_run()
		Profile.note_boss(Run.boss_kind())
		Profile.note_zone_cleared()
		var onward: String = "Descend into %s" % Run.next_zone_name() \
			if Run.has_next_zone() else "Walk on"
		# The heroes recovered here too (`Run.clearing_heal`, before this branch): the lead says so, as every card's does.
		_show_spoils("THE ZONE IS CLEANSED", PackedStringArray(["+%d gold · the heroes recover %d%%.%s" % [gold_gain,
			int(round(Run.victory_heal_pct() * 100)), Run.clearing_heal_note()]]), rows,
			[[onward, _next_zone]])
		return
	# The end boss. The run is over on its death.
	boss_text += "\n\nThe road ends here."
	if not relic.is_empty():
		boss_text += "\n\nRELIC UNLOCKED: %s\n%s" % [relic["name"], relic["desc"]]
	# BATCH BM §4: beating it opens a tier of the meta tree for EVERY class at
	# once. Points are per class (FX); tiers are not. The spend gate still
	# stands inside the tier, so the line says the tier OPENED, not that its
	# every cell can be bought today.
	var tier_before := Profile.talent_tier()
	Profile.note_end_boss(Run.difficulty_rung())
	if Talents.tiers_open(Profile.talent_tier()) > Talents.tiers_open(tier_before):
		boss_text += "\n\nTALENT TIER %d IS OPEN — for every class." % \
			Talents.tiers_open(Profile.talent_tier())
	Profile.note_boss(Run.END_BOSS_KIND)
	Profile.note_completion(Run.chronicle_keys())
	# Batch Z: the summary needs the run state clear_save destroys — snapshot
	# FIRST, never reorder the save logic (a reordering that leaves a dead run
	# resumable is the worse bug).
	var comp_snap := _run_snapshot("complete", boss_text)
	Run.active = false
	Run.clear_save()
	_show_run_summary(comp_snap)


func _next_zone() -> void:
	# BATCH BM §6: the THIRD zone's boss no longer ends the run — the end boss
	# is the slot after it, on the same board — so there is no zone to advance
	# into. BATCH JE §0.2: and it restores like the other two, so the end boss is fought whole.
	Run.leave_zone_boss()
	Run.save_run()
	_to_map()


func _to_map() -> void:
	# Batch AN: straight back to the map. It carries the hero cards now, so
	# there is no longer a Party screen to route through — points, runes and
	# picks are all spendable on the map itself.
	get_tree().change_scene_to_file("res://scenes/map.tscn")


# Batch BK §3: the ONE interstitial a fight can still queue — the merchant the
# bargain's reward bought (severity 1's since HW §2). Run.next_after_scene consumes the flag.
# BATCH GF: it said a quit on the victory screen "simply drops it"; the flag is
# saved, and `Run.resume_scene` visits the merchant, as this button would have.
func _to_after() -> void:
	var next := Run.next_after_scene()
	Run.save_run()
	get_tree().change_scene_to_file(next)


func _start_new_run() -> void:
	Run.active = false
	get_tree().change_scene_to_file("res://scenes/draft.tscn")


func _show_end(title: String, subtitle: String, buttons: Array,
		keyboard_continue := false) -> void:
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.55)
	ui.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 36)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_label)
	var sub_label := Label.new()
	sub_label.text = subtitle
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub_label)
	for entry in buttons:
		var btn := Button.new()
		btn.text = entry[0]
		btn.custom_minimum_size = Vector2(240, 44)
		btn.pressed.connect(entry[1])
		vbox.add_child(btn)
	if keyboard_continue and not buttons.is_empty():
		_end_action = buttons[0][1]
		var hint := Label.new()
		hint.text = "— Space to continue —"
		hint.add_theme_font_size_override("font_size", 12)
		hint.add_theme_color_override("font_color", Color(0.7, 0.66, 0.58))
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(hint)


func _show_spoils(title: String, leads: PackedStringArray, rows: Array, buttons: Array) -> void:
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.62)
	ui.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.set_meta("spoils_card", title)
	ui.add_child(center)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = SPOILS_BACK
	sb.border_color = Color(0.55, 0.47, 0.3)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 36)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_label)
	for lead in leads:
		var ll := Label.new()
		ll.text = String(lead).strip_edges()
		ll.add_theme_font_size_override("font_size", 17)
		ll.add_theme_color_override("font_color", Color(0.95, 0.82, 0.45))
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(ll)
	if not rows.is_empty():
		var rule := ColorRect.new()
		rule.custom_minimum_size = Vector2(SPOILS_LABEL_W + SPOILS_TEXT_W + 12, 1)
		rule.color = Color(0.32, 0.28, 0.22)
		vbox.add_child(rule)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 8)
		vbox.add_child(grid)
		for row in rows:
			var lab := Label.new()
			lab.text = String(row[0])
			lab.custom_minimum_size = Vector2(SPOILS_LABEL_W, 0)
			lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lab.add_theme_font_size_override("font_size", 12)
			lab.add_theme_color_override("font_color", Color(0.78, 0.68, 0.48))
			grid.add_child(lab)
			var txt := Label.new()
			txt.text = String(row[1])
			txt.custom_minimum_size = Vector2(SPOILS_TEXT_W, 0)
			txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			txt.add_theme_font_size_override("font_size", 14)
			txt.add_theme_color_override("font_color", Color(0.9, 0.87, 0.8))
			grid.add_child(txt)
		if rows.any(func(r): return String(r[0]) in SPOILS_PICK_LABELS or (r.size() > 2 and bool(r[2]))):
			var foot := Label.new()
			foot.text = SPOILS_PICKS_FOOT
			foot.add_theme_font_size_override("font_size", 13)
			foot.add_theme_color_override("font_color", Color(0.85, 0.75, 0.5))
			foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			vbox.add_child(foot)
	for entry in buttons:
		var btn := Button.new()
		btn.text = entry[0]
		btn.custom_minimum_size = Vector2(240, 44)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.pressed.connect(entry[1])
		vbox.add_child(btn)
	if not buttons.is_empty():
		_end_action = buttons[0][1]
		var hint := Label.new()
		hint.text = "— Space to continue —"
		hint.add_theme_font_size_override("font_size", 12)
		hint.add_theme_color_override("font_color", Color(0.7, 0.66, 0.58))
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(hint)


func _show_run_summary(snap: Dictionary) -> void:
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.72)
	ui.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var lines := _summary_lines(snap)
	var title_label := Label.new()
	title_label.text = String(lines[0][1])
	title_label.add_theme_font_size_override("font_size", 34)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if snap["outcome"] == "complete":
		title_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45))
	elif snap["outcome"] == "forfeit":
		# Its own colour: abandoning a run is not the same event as dying in one.
		title_label.add_theme_color_override("font_color", Color(0.72, 0.68, 0.6))
	else:
		title_label.add_theme_color_override("font_color", Color(0.9, 0.45, 0.45))
	vbox.add_child(title_label)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(912, 564)
	vbox.add_child(scroll)
	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.custom_minimum_size = Vector2(892, 0)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bb := PackedStringArray()
	for i in range(1, lines.size()):
		match String(lines[i][0]):
			"s":
				bb.append("\n[color=#d9b168][b]%s[/b][/color]" % lines[i][1])
			"w":
				bb.append("[color=#ff5aa0][b]%s[/b][/color]" % lines[i][1])
			_:
				bb.append(String(lines[i][1]))
	body.text = "\n".join(bb)
	scroll.add_child(body)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(row)
	var copy_btn := Button.new()
	copy_btn.text = "Copy summary"
	copy_btn.custom_minimum_size = Vector2(200, 44)
	copy_btn.pressed.connect(func():
		DisplayServer.clipboard_set(_summary_plain_text(snap))
		copy_btn.text = "Copied!")
	row.add_child(copy_btn)
	var new_run := Button.new()
	new_run.text = "New Run"
	new_run.custom_minimum_size = Vector2(200, 44)
	new_run.pressed.connect(_start_new_run)
	row.add_child(new_run)

	_end_action = _start_new_run
	var hint := Label.new()
	hint.text = "— Space for a new run —"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.7, 0.66, 0.58))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(hint)
