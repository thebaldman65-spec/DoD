# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE CARD's DOOR: whether a card may be cast (`_ability_usable`), the recast refusal, and who a card may be aimed at.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_warband.gd"

# EVERY UNIT THIS CAST COULD WRITE TO. For a picked target that is the pool the
# player's picker and the bot's wrapper both offer (`_hero_side`, narrowed for
# Covering Guard exactly as `_player_turn` narrows it), so the button cannot
# darken over a target the picker would have allowed.
func _recast_targets(u: BattleUnit, ab: Ability) -> Array:
	if RECAST_SELF_PLAIN.has(ab.special) or ab.special in RECAST_SELF_ONLY:
		return [u]
	match ab.special:
		"warcry", "unity", "divine_wrath":
			return heroes.filter(func(h): return not h.dead)
		"cons_ground", "consecration", "exhortation", "anointing", "interpose", \
				"shield_block":
			return heroes.filter(func(h): return not h.dead and not h.is_companion)
		"resonant_field":
			return heroes.filter(func(h): return not h.dead and not h.is_companion \
				and h != u)
		"hysteria", "slow_burn", "choking_smoke", "rime", "umbral_sigil", \
				"penance", "bola", "counter_time", "forsake", "judgment_brand", "glacial_prison":
			return enemies.filter(func(e): return _pickable(e))
		# BATCH IR §1b — the picker's own pool, so a recast is weighed over the bodies the picker offers.
		"covering_guard", "undying_vigil", "vow_suffering", "rite_of_return", "vespers", \
				"divine_shield", "mantle":
			return _ally_pick_pool(u, ab)
	return []


# WHAT THIS CAST WOULD WRITE ONTO `t`, COMPUTED AT CAST TIME AND NOT READ OFF
# THE AUTHORED VALUE. The power of half this set is a live reading — Vespers
# scales off the Cleric's current maximum health, Magic Barrier off the Mage's,
# Divine Shield off the Devout's — so a table of authored numbers would refuse
# casts that would in fact have improved something, which §1 rightly calls the
# worse of the two bugs.
#
# An empty return means this cast writes nothing to this unit, which is the
# honest answer for Alms and Divine Presence in a kit that holds no Mercy: the
# handler logs and does nothing, so there is nothing to protect.
func _recast_writes(u: BattleUnit, ab: Ability, t: BattleUnit) -> Array:
	if RECAST_SELF_PLAIN.has(ab.special):
		if t != u:
			return []
		var plain: Array = RECAST_SELF_PLAIN[ab.special]
		return [{"id": String(plain[0]), "turns": int(plain[1]), "power": 0}]
	if ab.special in RECAST_SELF_ONLY and t != u:
		return []
	match ab.special:
		"emberkeep":
			return [{"id": "emberkeep", "turns": EMBERKEEP_TURNS, "power": 0}]
		"hoarfrost_armor":
			return [{"id": "rimeguard", "turns": HOARFROST_TURNS, "power": 0}]
		"tripwire":
			return [{"id": "tripwire", "turns": -1 if u.whole_forest > 0 else 6,
				"power": 0}]
		"succession":
			return [{"id": "succession", "turns": SUCCESSION_TURNS, "power": SUCCESSION_SHARE}]
		"stalking_horse":
			return [{"id": "stalking_horse", "turns": STALKING_HORSE_TURNS, "power": STALKING_PULL}]
		"camouflage":
			return [{"id": "camouflage", "turns": CAMOUFLAGE_TURNS, "power": CAMOUFLAGE_PCT}]
		# BATCH DS — THE FOUR DS SELF-BUFFS THAT CARRY A POWER GET ARMS HERE
		# RATHER THAN A ROW IN `RECAST_SELF_PLAIN`, for the reason the three
		# above them do: that table writes `power: 0`, and every one of these
		# stores a real number the recast check has to compare against. A row
		# there would have proposed a weaker write than the handler performs and
		# read a genuine improvement as waste — §1 calls that the worse of the
		# two bugs, and it is the fault this function's own header records.
		#
		# `salve` PROPOSES THE BASE THREE TURNS AND NOT THE PERFECT'S FOUR, and
		# it is the one of the four that had to be measured rather than reasoned
		# about. **`check_co` SATURATES BY CASTING AT GRADE "good"**, so the
		# handler writes three; a proposal of four then improves on what is
		# standing every single time and the card would never refuse a recast.
		# It read exactly that way on the first run — 1 failure, "Salve still
		# casts after landing on every target it can reach". THE RULE THE FIX
		# ENCODES: a proposal must equal what a GOOD cast writes, which is why
		# `emberkeep` above proposes `EMBERKEEP_TURNS` — its handler writes
		# that unconditionally, perfect or not. The perfect's fourth turn is
		# bought at the bar, after this door.
		"bear_brunt":
			return [{"id": "bear_brunt", "turns": -1, "power": BRUNT_SHARE}]
		"dug_in":
			return [{"id": "dug_in", "turns": DUG_IN_TURNS, "power": DUG_IN_CAP}]
		"thick_hide":
			return [{"id": "thick_hide", "turns": THICK_HIDE_TURNS, "power": THICK_HIDE_PER}]
		"salve":
			return [{"id": "salve", "turns": SALVE_TURNS, "power": SALVE_PER}]
		"spite":
			return [{"id": "spite", "turns": SPITE_TURNS, "power": SPITE_PERFECT_CAP}]
		"answering_steel":
			return [{"id": "answering_steel", "turns": ANSWERING_TURNS,
				"power": ANSWERING_PERFECT_PARRY}]
		"last_howl":
			return [{"id": "last_howl", "turns": -1, "power": LAST_HOWL_PCT_PER_STACK}]
		"bloodbond":
			return [{"id": "bloodbond", "turns": -1, "power": BLOODBOND_PCT}]
		# Alms and Divine Presence are Mercy cards and REFUSE THEMSELVES in a kit
		# that holds none — the handler says so and applies nothing, so the gate
		# must agree rather than protect a status that never lands.
		#
		# BATCH CR §3 — THESE TURN COUNTS ARE A SECOND COPY OF THE HANDLER'S AND
		# MUST BE EDITED WITH IT. CR reverted three durations 6 -> 4 in the cast
		# handlers and left this table at 6; the gate then proposed a longer
		# write than the handler performs, read it as an improvement, and stopped
		# refusing a saturated recast on all three cards. **`check_co` CAUGHT IT**
		# — three failures, by name — which is the whole reason that gate spawns
		# real battles instead of reading the table. Batch BP's Eye of the Storm
		# is the same defect one door along: two copies of one figure.
		"alms":
			if u.second_resource_name != "Mercy":
				return []
			return [{"id": "alms", "turns": ALMS_TURNS, "power": ALMS_WARD_PCT, "door": true}]
		"divine_presence":
			if u.second_resource_name != "Mercy":
				return []
			return [{"id": "divine_presence", "turns": DIVINE_PRESENCE_TURNS, "power": 0, "door": true}]
		# THREE BANKED COUNTERS THAT PRE-MAX AGAINST WHAT IS HELD, so a recast
		# tops the pile back up and only a FULL pile refuses. The arithmetic is
		# the handler's own, read from the same status it will overwrite.
		"instinct":
			return [{"id": "instinct", "turns": -1,
				"power": u.instinctive if u.instinctive > 0 else 3}]
		"mirror_image":
			return [{"id": "mirror", "turns": -1,
				"power": maxi(MIRROR_IMAGE_IMAGES, u.status_power("mirror"))}]
		"arcane_arrows":
			return [{"id": "arrows", "turns": -1,
				"power": maxi(ARCANE_ARROW_CHARGES, u.status_power("arrows"))}]
		"exhortation":
			return [{"id": "exhorted", "turns": -1,
				"power": maxi(EXHORTATION_PCT, t.status_power("exhorted"))}]
		"interpose":
			var ip_held: int = maxi(t.status_power("shield_charges"), 0) \
				if t.has_status("shield_charges") else 0
			return [{"id": "shield_charges", "turns": -1,
				"power": ip_held + 1}]
		"magic_barrier":
			return [{"id": "barrier", "turns": NEXUS_WARD_TURNS,
				"power": maxi(int(round(u.max_hp * NEXUS_WARD_PCT)), 1)}]
		"shield_block":
			var sw_turns := 3 + 2 * u.shield_mastery_ranks
			# BATCH EZ §2 — THE SPLIT SHIELD, AND ITS BRIEF'S PREMISE DID NOT
			# SURVIVE THE CODE. It was written as "Shieldwall covers a second
			# ally"; Shieldwall covers NO ally — Batch AB made it a SELF stance
			# ("he guarantees the line and gambles for himself"), and the thing
			# that reaches an ally is the Bulwark Line node. So the rune is
			# built as what its NAME says instead: the wall is SPLIT — half of
			# it stays on him and half goes to whoever he set it in front of.
			#
			# **HALF IS FORCED RATHER THAN CHOSEN.** "At reduced Block for each"
			# names no magnitude, and a wall split in two is `SHIELDWALL_BLOCK`
			# divided by two — derived from the constant the card already
			# advertises, so it cannot drift from it if that number moves.
			#
			# **IT DOES NOT DELETE BULWARK LINE.** A Warden holding the node and
			# the rune keeps the larger of the two on the ally, so the rune
			# cannot make a talent he has already bought worse.
			if u.rune_split_shield > 0:
				if t == u:
					return [{"id": "shieldwall", "turns": sw_turns,
						"power": SHIELDWALL_BLOCK / 2}]
				return [{"id": "bulwark_line", "turns": sw_turns,
					"power": maxi(u.bulwark_ally_block, SHIELDWALL_BLOCK / 2)}]
			if t == u:
				return [{"id": "shieldwall", "turns": sw_turns,
					"power": SHIELDWALL_BLOCK}]
			if u.bulwark_ally_block > 0:
				return [{"id": "bulwark_line", "turns": sw_turns,
					"power": u.bulwark_ally_block}]
			return []
		"warcry":
			return [{"id": "warcry", "turns": WARCRY_TURNS, "power": WARCRY_PCT}]
		"unity":
			return [{"id": "unity", "turns": 4 + u.resolve_extra_turns, "power": 0, "door": true}]
		"divine_wrath":
			return [{"id": "wrath", "turns": 4, "power": 0, "door": true}]
		"cons_ground":
			return [{"id": "cons_ground", "turns": 3, "power": 0, "door": true}]
		"consecration":
			return [{"id": "consecration", "turns": CONSECRATION_TURNS, "power": 0, "door": true}]
		"anointing":
			return [{"id": "anointed", "turns": ANOINTING_TURNS, "power": 0}]
		"resonant_field":
			return [{"id": "resonant_field", "turns": RESONANT_FIELD_TURNS,
				"power": 0}]
		"hysteria":
			return [{"id": "hysteria", "turns": -1, "power": 0}]
		"slow_burn":
			return [{"id": "slow_burn", "turns": SLOW_BURN_TURNS, "power": 0}]
		"choking_smoke":
			return [{"id": "blind", "turns": CHOKING_SMOKE_TURNS, "power": 0}]
		"covering_guard":
			return [{"id": "covering_guard", "turns": COVERING_GUARD_TURNS, "power": 0}]
		"undying_vigil":
			return [{"id": "vigil", "turns": UNDYING_VIGIL_TURNS, "power": 0, "door": true}]
		"vow_suffering":
			return [{"id": "vow", "turns": VOW_OF_SUFFERING_TURNS, "power": 0, "door": true}]
		"rite_of_return":
			return [{"id": "rite_return", "turns": RITE_OF_RETURN_TURNS, "power": 0, "door": true}]
		"umbral_sigil":
			return [{"id": "umbral_sigil", "turns": 4, "power": 0, "door": true}]
		"forsake":
			return [{"id": "forsaken", "turns": FORSAKE_TURNS, "power": 0, "door": true}]
		"judgment_brand":
			return [{"id": "judgment_brand", "turns": JUDGMENT_BRAND_TURNS, "power": 0, "door": true}]
		"penance":
			return [{"id": "penance", "turns": PENANCE_TURNS,
				"power": int(round(PENANCE_MIRROR * 100.0)), "door": true}]
		"rime":
			return [{"id": "rime", "turns": 4 + u.icy_resolve_ranks, "power": 0},
				{"id": "frostbite", "turns": 2, "power": 0}]
		# BATCH DA §2 — THE ONLY MEMBER WHOSE HANDLER GUARDS ITS OWN WRITE, so
		# the GUARD is mirrored here and not just the value: on an already-Chilled
		# target `_resolve_special` does not merely lose a max(), it never calls
		# `_apply_status` at all.
		#
		# TWO HALVES, AND THE TEST IS EXACT ON BOTH. The CHILLED half is proposed
		# only when it would land — the handler reads
		# `if not target.has_status("chilled")`, so a target carrying any Chilled
		# gets nothing from it, neither a refresh nor a stack, and proposing a
		# write there would have the gate read its own optimism as an improvement
		# (CR §3 from the other direction). The FREEZE half is proposed
		# unconditionally and `_status_write_improves` decides it, exactly as
		# every other member of this table works: `_hold_freeze` returns
		# immediately on an already-frozen target, and a proposed `frozen` that is
		# neither longer nor deeper than the standing one is what "would not
		# improve" means. The duration is `_freeze_turns`, the handler's own.
		#
		# SO IT REFUSES ONLY WHEN EVERY LIVING ENEMY IS BOTH FROZEN AND CHILLED,
		# which is the honest scope of a rule that darkens a BUTTON rather than a
		# pick — the same scope Rime, Bola and Hysteria have carried since CO.
		# §2 asks which half decides it: the Chilled half almost never saves the
		# cast, because a frozen body always carries Chilled (`_hold_freeze` sets
		# the pile to 4 for a hold and 1 for ordinary ice), so the POOL decides it
		# — one clean enemy anywhere keeps the button lit. Measured in
		# `docs/reports/DA.md`.
		#
		# ONE KNOWN INEXACTNESS AND IT ERRS TOWARD ALLOWING: a NON-BOSS holding a
		# one-turn freeze while a Cryomancer stands would read the proposed
		# permanent hold as an improvement while the handler wrote nothing.
		# `_apply_status(_, "frozen", …)` has exactly ONE call site, inside
		# `_hold_freeze`, and it cannot produce that pairing — it needs a
		# Cryomancer who died, let the ice land timed, and was resurrected.
		# From JS §3 to KL the strike loop's status line laid it too, off the
		# Icewrought Titan's Entomb (on a hero; on the Titan by Umbral Mirror's
		# rebound; on an escort by the Swordmaster's sold opening); since KL
		# Entomb lays Chilled, so no warband move lays it, and a Downwind copy
		# of a freeze is a timed one — the pairing is reachable still, by that
		# copy, and the error stays the safe one: the button errs toward allowing.
		# Allowing a wasted cast is the safe error; refusing a live one is not.
		"glacial_prison":
			var gp: Array = []
			if not t.has_status("chilled"):
				gp.append({"id": "chilled", "turns": 3, "power": 0})
			gp.append({"id": "frozen", "turns": _freeze_turns(t), "power": 0})
			return gp
		"bola":
			return [{"id": "slow", "turns": BOLA_TURNS, "power": 0},
				{"id": "cripple", "turns": BOLA_TURNS, "power": 0}]
		"counter_time":
			return [{"id": "stunned", "turns": COUNTER_TIME_TURNS, "power": 0}]
		"vespers":
			return [{"id": "vespers", "turns": VESPERS_TURNS,
				"power": maxi(int(round(u.max_hp * VESPERS_PCT)), 1), "door": true}]
		# THE TWO DIVINE BARRIER WRITERS, AND THEY CARRY RIDERS. `barrier` is a
		# SHARED status: `_grant_divine_shield` stamps `divine`, Blessed Barrier,
		# Afterglow, Warded Robes and Unyielding onto it, and Mantle adds its
		# hops. A Devout casting over a Mage's larger Magic Barrier improves it
		# even though neither the duration nor the power moves — it becomes
		# DIVINE, which is what feeds Faith — so the riders are part of the test
		# and not decoration.
		#
		# LAYERED FAITH IS READ HERE (BM §2's fix, reconciled rather than
		# assumed): with the node taken the cast ADDS to the standing divine
		# pool instead of maxing against it, so it always improves and is never
		# refused. The bespoke path does something this rule does not, so §2 says
		# leave it — and this line is what stops the general rule contradicting
		# it.
		"divine_shield", "mantle":
			var held: Dictionary = t.get_status("barrier")
			var base := 0
			if ab.special == "mantle":
				if _living_devout() == null:
					return []
				base = maxi(int(round(u.max_hp * MANTLE_PCT)), 1)
			else:
				base = int(round(u.max_hp * (0.35 + 0.01 * u.stalwart_step)))
			if u.layered_faith > 0 and not held.is_empty() \
					and bool(held.get("divine", false)):
				base += int(held.get("power", 0))
			var riders := {
				"divine": 1.0,
				"blessed_pct": 0.01 * (u.blessed_barrier_ranks + u.rune_blessed_barrier_ranks),
				"afterglow": float(int(round(u.max_hp * 0.01 * u.afterglow_ranks))),
				"warded": 0.01 * (u.warded_ranks + u.rune_warded_ranks),
				"unyielding_pct": 0.01 * u.unyielding_ranks,
			}
			if ab.special == "mantle":
				riders["mantle"] = float(MANTLE_HOPS)
			return [{"id": "barrier", "turns": -1, "power": base,
				"riders": riders}]
	return []


# WOULD THIS ONE WRITE MAKE THIS ONE UNIT BETTER OFF?
#
# FLEETING IS NORMALISED HERE because `add_status` applies it to the TARGET's own
# count before it maxes (unit.gd's one read site for `mod_status_turns`), so
# comparing an authored 4 against a shortened 3 would call a real refresh an
# improvement and never refuse anything on a cursed body.
#
# A NEGATIVE COUNT IS A PERMANENCE FLAG RATHER THAN A DURATION — add_status says
# so at the top — so it reads as longer than any real number, and a battle-long
# status can never be lengthened by anything.
#
# BATCH IL §1 — AND SANCTITY IS ADDED HERE, AHEAD OF FLEETING, BECAUSE THE DOOR ADDS
# IT THERE. `_apply_status` lengthens a status its source lays while that source holds
# Sanctity, so a Hierophant's recast lands its base turns PLUS his steps; a proposal
# without them reads a standing lengthened status as unbeatable and refuses a recast
# that would lengthen it (CR §3: a duration declared twice owes both copies the edit).
# A write is marked `door` where its cast passes the caster through that door — a
# Cleric's — and only those carry the term: Anointing writes around the door.
func _status_write_improves(t: BattleUnit, w: Dictionary, caster: BattleUnit = null) -> bool:
	var held: Dictionary = t.get_status(String(w["id"]))
	if held.is_empty():
		return true
	var want_turns := int(w["turns"])
	if want_turns > 0 and bool(w.get("door", false)) and caster != null \
			and caster.sanctity_active:
		want_turns += caster.sanctity_turn_bonus()
	want_turns = t.laid_turns(want_turns)
	var have_turns := int(held.get("turns", 0))
	if have_turns >= 0 and (want_turns < 0 or want_turns > have_turns):
		return true
	if int(w.get("power", 0)) > int(held.get("power", 0)):
		return true
	for key in w.get("riders", {}):
		if float(w["riders"][key]) > float(held.get(key, 0.0)):
			return true
	return false


# TRUE when every unit this cast could touch already holds everything it would
# hand out. AN EMPTY POOL IS NOT A REFUSAL: an ability with no legal target has
# its own gate or its own log line, and answering that question here would put
# two rules on one button.
func _recast_refused(u: BattleUnit, ab: Ability) -> bool:
	if not ab.special in RECAST_GATED:
		return false
	var pool := _recast_targets(u, ab)
	var saw_write := false
	for t in pool:
		for w in _recast_writes(u, ab, t):
			saw_write = true
			if _status_write_improves(t, w, u):
				return false
	# A CAST THAT PROPOSES NOTHING ANYWHERE IS NOT THIS GATE'S QUESTION. Alms and
	# Divine Presence write nothing in a kit that holds no Mercy — the sim hands
	# every card to every hero, so that branch is reachable — and the handler
	# already logs why. Refusing here would darken a button with a reason this
	# rule cannot state, which is the §3 bug arriving through the fix for it.
	return saw_write


# §3 — A GREYED BUTTON WITH NO REASON IS A BUG FROM THE PLAYER'S SIDE, so the
# refusal NAMES the thing that would not improve. This is the whole benefit of
# refusing rather than silently replacing: the waste was invisible before and is
# information now.
func _recast_refusal_note(u: BattleUnit, ab: Ability) -> String:
	var names: Array = []
	for t in _recast_targets(u, ab):
		for w in _recast_writes(u, ab, t):
			var sid := String(w["id"])
			var nm: String = String(STATUS_INFO[sid][0]) if STATUS_INFO.has(sid) \
				else sid.capitalize()
			# BATCH JZ §2 — A CRYOMANCER's HOLD IS *HELD* HERE, AS ITS CHIP SAYS (JY's ruling 4).
			if sid == "frozen" and _is_held(t):
				nm = "Held"
			if not names.has(nm):
				names.append(nm)
	if names.is_empty():
		return ""
	return "(%s already stands at full strength — a second cast\nwould not lengthen it or deepen it)" % \
		" and ".join(PackedStringArray(names))


func _ability_usable(u: BattleUnit, ab: Ability) -> bool:
	if _eff_cost(u, ab) > u.resource or ab.faith_cost > u.second_resource:
		return false
	# BATCH IO §1 — THE LONG SILENCE refuses a spent card here as well as through `ability_ready` below, so the
	# free-summon clause (No Beast Left's, dormant since FX) can never pass a spent call.
	if u.silenced(ab):
		return false
	# BATCH KJ — SILENCED (Choking Hex, Stillness): this turn the hero may use its basic attack and nothing else.
	if _kj_silenced_from(u, ab):
		return false
	if not u.ability_ready(ab) \
			and not (ab.special == "summon" and u.free_summons > 0):
		return false
	if ab.special in ["kill_command", "bestial", "spirit_bond"] \
			and _beasts(u).is_empty():
		return false
	# ---- BATCH BO §5: the drafted abilities' gates ----
	# Each one refuses a cast that could only ever do nothing — the same rule
	# Shatter, Stabilize and Kill Command already follow, so a greyed button
	# says "not yet" instead of a cast saying "nothing happened".
	# Twin Hunt is the partnership acting together; with no beast it is a
	# worse basic attack.
	if ab.special == "twin_hunt" and _beasts(u).is_empty():
		return false
	# Winter's Toll and Rimebinding both READ a hold — one to bill it, one to
	# copy it — so neither can be cast while he holds nothing.
	if ab.special in ["winters_toll", "rimebinding"] and _holds.is_empty():
		return false
	# Aegis Reversal spends a DIVINE shield: any barrier will not do, because
	# the clause is about the Devout's own unspent protection.
	# BATCH IR §1b — over the picker's own pool (`_ally_pick_pool`): a shield on a companion lights no
	# button the picker would then refuse to aim.
	if ab.special == "aegis_reversal":
		var ar_found := false
		for ar_h in _ally_pick_pool(u, ab):
			if ar_h.dead:
				continue
			var ar_st: Dictionary = ar_h.get_status("barrier")
			if not ar_st.is_empty() and int(ar_st.get("power", 0)) > 0 \
					and bool(ar_st.get("divine", false)):
				ar_found = true
		if not ar_found:
			return false
	# Call the Wilds needs an absent beast to call in.
	if ab.special == "call_wilds":
		var cw_out := {}
		for cw_b2 in _beasts(u):
			cw_out[cw_b2.companion_kind] = true
		if cw_out.size() >= 3:
			return false
	# ---- BATCH BP: the Warrior draft's gates ----
	# Covering Guard lends his Block to ANOTHER body; standing alone there is
	# nobody to lend it to. BATCH IR §1b — the door asks the picker's own pool
	# (`_ally_pick_pool`), so the button and the picker can never disagree.
	if ab.special == "covering_guard":
		if _ally_pick_pool(u, ab).is_empty():
			return false
	# ---- BATCH BR: the Hunter and Warrior class-wide draft's one gate ----
	# Rally HANDS A TURN TO SOMEBODY ELSE; standing alone there is nobody to
	# hand it to, and a Rally on himself is the one shape that could chain
	# turns. Refused at the button, narrowed in the player's picker and
	# narrowed again in the bot's pool — three sites, one rule, so the
	# affordance and the cast can never disagree.
	if ab.special == "rally_ally":
		if not heroes.any(func(a): return a != u and not a.dead):
			return false
	# ---- BATCH BW: THE FIRST STANCE-GATED ABILITIES ----
	# THE STANDING RULE THIS ESTABLISHES: **READERS BRANCH AND FLIP; GATED ONES
	# REQUIRE AND STAY.** BP's Precision Strike and Feint branch on the stance
	# and then switch it. These two are REFUSED OUTRIGHT in the wrong stance —
	# not a weaker branch, unavailable — and casting them moves nothing.
	#
	# THIS IS THE DOOR, and it being the door is what makes Feigned Guard true:
	# `_eff_stance` is read HERE, so a Feigned Guard genuinely LETS AN AGGRESSIVE
	# SWORDMASTER CAST BATTLE POISE rather than merely changing which branch he
	# would have taken had he been allowed to press the button. Those are two
	# different sites and only this one makes the card worth a slot.
	# BATCH CI — FORMLESS SATISFIES **BOTH** GATES, and it is decided HERE
	# for the reason BW gave when it put these gates here at all: THIS IS
	# THE DOOR, so the greyed button, the bot's drafted-pick wrapper and
	# the cast itself can never disagree. `_stance_satisfies` is the one
	# answer to "does this unit count as standing in guard X", and it is
	# deliberately SEPARATE from `_eff_stance` — that helper returns ONE
	# guard and a single string cannot express "both", which is precisely
	# what Formless is. Feigned Guard still works underneath it, so the two
	# cards compose: a Feigned Guard satisfies the OTHER gate, a Formless
	# satisfies both at once.
	if ab.display_name == "Sever" and not _stance_satisfies(u, "aggressive"):
		return false
	if ab.special == "battle_poise" and not _stance_satisfies(u, "defensive"):
		return false
	# BATCH DR §4 — COUNTER TIME IS THE THIRD GATED CARD AND THE SECOND ON THE
	# DEFENSIVE GUARD. Same door for the same reason: a FEIGNED GUARD genuinely
	# lets an Aggressive Swordmaster cast it, a FORMLESS one satisfies it
	# outright, and the greyed button, the bot's pool and the cast can never
	# disagree about which.
	if ab.special == "counter_time" and not _stance_satisfies(u, "defensive"):
		return false
	# ...AND FORMLESS REFUSES THE PIVOT: there is no stance to change while
	# he holds neither and both. Refused at this same door rather than at
	# resolution, so what the player sees is a greyed Guard Change with the
	# reason on it, and the bot's pool loses it for free.
	#
	# **REPORTED, NOT EXTENDED — PRECISION STRIKE AND FEINT STILL CAST.**
	# §3 names Guard Change and only Guard Change. Those two are READERS
	# (they branch and flip) and they stay legal during the window: the
	# flip moves his underlying `stance`, which Formless is not reading, so
	# nothing breaks and he simply leaves the window in whichever guard he
	# last flipped to. Refusing them as well would delete two more cards
	# from his pool for three turns, which is a larger change than §3 asks
	# for. It is the designer's call and it is one condition.
	if ab.special == "guard_change" and u.has_status("formless"):
		return false
	# RECKLESS ABANDON SPENDS ALL HIS RAGE and pays per FULL step of 10, so
	# anything under a step buys exactly zero — BO §5's rule, and the reason
	# Reprisal and Transference are gated.
	#
	# **THE GATE IS ONE STEP, NOT ZERO, AND THAT IS A DELIBERATE WIDENING OF
	# §6's LETTER — REPORTED.** §6 names the zero case; a live smoke found a
	# Swordmaster casting it on 5 Rage and spending a turn and a 4-turn cooldown
	# to buy +0%, which is the same dud one point along. BO §5 says a gate
	# refuses a cast that could only ever do nothing, and at 1-9 Rage it can only
	# ever do nothing. THE RESOLUTION IS STILL SAFE BELOW A STEP (it applies no
	# status and says so in the log), because the gate and the arithmetic are two
	# different promises; test_batch_bw drives both.
	if ab.special == "reckless_abandon" and u.resource < RECKLESS_STEP:
		return false
	# BATCH HZ §2 — BOIL OVER WANTS A MINIMUM TO CAST, and it is a FRACTION of the
	# bar (`Classes.rage_dump_min`) so it scales with a bigger one. Below it the dump
	# is refused at the door, on Reckless Abandon's precedent above; the tooltip says
	# what the bar holds and what it needs (`_ability_tooltip`).
	if Classes.is_rage_dump(ab) and u.resource < Classes.rage_dump_min(u.max_resource):
		return false
	# BATCH CH — UNLEASH NEEDS THE SAME THING PRIMAL SURGE NEEDS, and the gate
	# sits beside it for that reason. BO §5's rule: a button that could only
	# ever print a refusal is refused at the door instead, so the greyed
	# tooltip, the bot's drafted-pick wrapper and the cast itself can never
	# disagree. It asks the DEEPEST bond specifically, because that is the one
	# companion it will actually spend (`_deepest_bond`, BX §3's one answer to
	# which companion an ORDERED action goes to).
	if ab.special == "unleash":
		var ul_b: BattleUnit = _deepest_bond(u)
		if ul_b == null or int(u.loyalty.get(ul_b.companion_kind, 0)) < 1:
			return false
	# CULL needs something to reap, and it asks `_harvest_yield` — the same
	# function that decides what it is paid for, so the button and the payout
	# can never disagree about whether a sticky poison counts. Shatter's and
	# Cryoclasm's precedent: a spender with an empty board is a dud cast.
	if ab.special == "cull" and not enemies.any(func(e): \
			return _pickable(e) and _harvest_yield(e) > 0):
		return false
	# Primal Surge needs a beast with Loyalty to spend.
	if ab.special == "primal_surge":
		if not _beasts(u).any(func(b): \
				return int(u.loyalty.get(b.companion_kind, 0)) >= 1):
			return false
	# BATCH HB §1/§4 — THE PET'S TWO DOORS. The card itself is not a cast: it is
	# the menu entry whose three calls are (`_summon_choice`), so a summon that
	# names no companion is refused rather than resolved as nobody. And a hero
	# who has dismissed the pet — the Sharpshooter — fields no companion by ANY
	# route: his kit holds no card to call with, and this refuses every other,
	# Call the Wilds included, so "a Sharpshooter has no companion" is a door
	# and not a hope (`Classes.dismisses_pet`, the one answer).
	if ab.special == "summon" and not Classes.is_companion_kind(
			ab.display_name.get_slice(" ", 1).to_lower()):
		return false
	if ab.special in ["summon", "call_wilds"] and Classes.dismisses_pet(u.engines):
		return false
	# Lone Bond: one beast per fight — no swaps, no second call.
	if ab.special == "summon" and u.lone_bond > 0 and u.beast_committed:
		return false
	# Traps: one active at a time (THREE under Deadfall Network). The counter is
	# the GATE AND THE MAGNITUDE in one field (Batch BA — AW's `judgement`
	# precedent): it holds the cap it installs, so this site reads the number
	# instead of carrying a hardcoded 2 that has to be found and changed beside
	# the node text every time the design moves.
	if ab.special in ["snare_trap", "deadfall", "tar_pit"]:
		# BATCH BD — `deadfall_armed` COUNTS CHARGES NOW, NOT TRAPS. A placed
		# deadfall is ONE occupant however many springs it has left, and it holds
		# the slot until the last one is spent. That is the honest cost of
		# persistence, and it is what makes Deadfall Network's three slots
		# genuinely valuable to him rather than a stacking bonus.
		var trap_count := 1 if u.deadfall_armed > 0 else 0
		if u.tar_pit_armed:  # BATCH LV — a Tar Pit is one occupant until it springs
			trap_count += 1
		var u_idx := heroes.find(u)
		for e in enemies:
			if not e.dead and e.has_status("snared") \
					and e.status_power("snared") == u_idx:
				trap_count += 1
		if trap_count >= maxi(u.deadfall_network, 1):
			# BATCH BD §1 — THE NUMBER BEHIND THE SLOT RULE, banked at the refusal
			# itself. Making a deadfall hold a slot is the clause most likely to
			# make the ability feel bad, and the alternative (it costs no slot) is
			# one condition right here — so the decision gets a measurement rather
			# than a guess. Split by WHAT was refused and by whether a charged
			# deadfall was the occupant, because only the second half is new.
			_stat("trap_cap_refused")
			if ab.special == "snare_trap":
				_stat("trap_cap_refused_snare")
				if u.deadfall_armed > 0:
					_stat("trap_cap_refused_snare_by_deadfall")
			elif ab.special == "deadfall":
				_stat("trap_cap_refused_deadfall")
			return false
	# Never a second beast of a kind already fielded (Loyalty keys on kind).
	if ab.special == "summon" and _beasts(u).any(func(b): \
			return b.companion_kind == ab.display_name.get_slice(" ", 1).to_lower()):
		return false
	# Swap Companion: shared cooldown (waived by Wild Rotation), and only
	# with a beast out to replace.
	if ab.special == "summon" and ab.display_name.begins_with("Swap"):
		if _beasts(u).is_empty():
			return false
		if u.cooldowns.get("Swap Companion", 0) > 0 and u.wild_rotation == 0:
			return false
	if ab.special == "resurrection" and not heroes.any(func(h): return h.dead):
		return false
	# BATCH BU — TWO CARDS THAT READ AN ACCUMULATION AND DO NOTHING AT ZERO ARE
	# GATED OUT, on Shatter's and Cryoclasm's precedent directly below. Both
	# would otherwise be castable buttons that spend a turn and a cost to print
	# a "nothing to do" line, which is the dud AP §3's eligibility rule exists
	# to prevent arriving through the ability side instead of the upgrade side.
	#
	# REPRISAL needs healing landed in the last two turns; TRANSFERENCE needs a
	# mark on some OTHER enemy to move. Note the deliberate contrast with SLOW
	# BURN, which is ungated on purpose because casting it before the fire is
	# the setup half of its own strongest sequence — there is no equivalent
	# reading here, since neither of these sets anything up.
	if ab.special == "reprisal" and u.healing_done_recent() <= 0:
		return false
	if ab.special == "transference" and not enemies.any(func(e): \
			return _pickable(e) and e.status_stacks("ruin") > 0):
		return false
	# BATCH CE — THREE MORE OF THE SAME SHAPE, and each reads an accumulation
	# that is simply not there yet. JUBILEE spends held Faith and needs three;
	# REQUIEM consumes a mark and needs one on the field.
	#
	# BATCH CG §2 — ELEVATION HAS NO GATE ANY MORE, and removing it is the
	# repair rather than a loosening. The gate read "every peak already stands
	# at or above the floor", which was the right question about a card that
	# raised a FLOOR and is meaningless about one that HANDS OVER STACKS — it
	# would have darkened the button in exactly the late-fight state the card
	# is now worth most in. A plain grant can only be a dud if nobody can gain,
	# and an ALLY never sits at the cap (reaching it releases them), so the
	# case does not arise.
	#
	# DIVINE PRESENCE, ALMS AND VESPERS ARE UNGATED ON PURPOSE, unchanged: all
	# three open a WINDOW, and casting one before the thing it answers has
	# happened is the setup half of its own sequence (Slow Burn's rule).
	if ab.special == "jubilee" and u.faith_stacks < JUBILEE_MIN_FAITH:
		return false
	if ab.special == "requiem" and not enemies.any(func(e): \
			return _pickable(e) and e.status_stacks("ruin") > 0):
		return false
	# Execute: needs an enemy below 20% health — or a Broken one; the
	# Bruiser's own loop sets up his finisher. The upgraded copy raises the
	# threshold to 35%. BATCH IK §2 — ASKED OF `_execute_qualifies`, THE ONE ANSWER the
	# picker offers by, so the button and the pick cannot disagree about who qualifies.
	if ab.display_name == "Execute" \
			and not enemies.any(func(e): return _execute_qualifies(u, e)):
		return false
	# Shatter (Batch AS): it is the MASS RELEASE now, so it needs a hold to
	# break, not merely someone chilled. Cryoclasm needs one for the same
	# reason — it moves a prison, and there has to be a prison.
	if ab.display_name == "Shatter" and _holds.filter(
			func(e): return not e.dead).is_empty():
		return false
	if ab.special == "cryoclasm" and _holds.filter(
			func(e): return not e.dead).is_empty():
		return false
	# Wildfire: there has to be fire to drag (same rule as Shatter). Wildfire
	# Spread lights the unburnt on its way through, so with that node taken a
	# living enemy is enough. Backdraft only DEEPENS existing fires, so it
	# keeps the strict rule with no exception.
	if ab.special == "wildfire" and u.wildfire_spread == 0 \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		return false
	if ab.special == "backdraft" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		return false
	# ---- BATCH BT: the Mage nine's gates ----
	# Funeral Pyre CONSUMES a bank; with nothing alight there is no bank, so
	# there is no shield and no refund — Backdraft's rule exactly.
	if ab.special == "funeral_pyre" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		return false
	# Killing Frost only touches CHILLED enemies, so an unchilled field is a
	# cast that hits nothing at all.
	if ab.special == "killing_frost" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("chilled")):
		return false
	# Arcane Bolt pays per stack: at zero it is a 30-Mana cast for nothing.
	# A single stack is a real (small) blow, so the gate is the smallest pile and no higher —
	# choosing when to cash a shallow meter is the decision the card exists for.
	if ab.display_name == "Arcane Bolt" and u.second_resource < ARCANE_BOLT_MIN_STACKS:
		return false
	# ---- BATCH CB: the Mage nine's gates (tranche 3) ----
	# THREE OF THE NINE ARE GATED AND SIX ARE NOT, and each half is a decision.
	#
	# FIREDRAW and PYRE WAKE both CONSUME a bank, so with nothing alight there is
	# nothing to move and nothing to scatter — Funeral Pyre's rule exactly, and
	# Firedraw needs the fire to be on somebody ELSE, which is the whole card.
	# Both gates SAY SO in the darkened button's tooltip (Death Ray's rule).
	if ab.special == "firedraw" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		return false
	if ab.special == "pyre_wake" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		return false
	# UNMAKING pays per stack: at zero it is a 30-Mana cast for nothing, which is
	# Arcane Bolt's gate five lines above and for its reason. ONE stack is a real
	# (small) blow, so the gate is the smallest pile and not the depth Death Ray uses.
	if ab.display_name == "Unmaking" and u.second_resource < UNMAKING_MIN_STACKS:
		return false
	# THE OTHER SIX ARE UNGATED, DELIBERATELY.
	#   · DEEP WINTER with no hold does nothing and SAYS so — but Slow Burn's
	#     precedent applies in reverse: a gate here would refuse the cast on the
	#     exact turn the hold breaks, and the card is cheap enough that a
	#     misfire is a mistake rather than a trap. The log names the missing
	#     half, which is what §3 asked for.
	#   · EMBERKEEP, RESONANT FIELD and THRESHOLD are self-buffs that are always
	#     legal; Threshold ABOVE 15 is a real cost, and refusing it there would
	#     be the game declining to let him make a mistake the card is honest
	#     about ("above 15 it takes them AWAY").
	#   · COLD IRON works on any target and merely works BETTER on a frozen one.
	#   · FROSTBIND needs two living enemies, and `_resolve_special` says so
	#     rather than the button greying out on a field that is about to change.
	# SLOW BURN IS DELIBERATELY UNGATED and that is a decision rather than an
	# omission. Its marker rides enemies not yet alight, so casting it into an
	# unlit field and THEN casting Firestorm is a real line of play — gating on
	# "something is burning" would refuse the setup half of the card's own
	# strongest sequence. Stoke is ungated for the ordinary reason: it does
	# something to any legal target.
	# Stabilize: nothing to vent unless stacks sit above the floor (2, plus
	# Still Mind ranks).
	if ab.special == "stabilize" and u.second_resource <= 2 + u.still_mind_ranks:
		return false
	# Overcharge: the storm only feeds on itself once per battle — twice once
	# the tree node has landed on an already-earned copy (Batch AU §1).
	if ab.special == "overcharge" and not u.overcharge_ready():
		return false
	# DEATH RAY: THE RESONANCE GATE (8 since Batch AU). Dark until the ramp is
	# genuinely deep and then the only thing he wants to press — escalation
	# expressed as an action rather than as a passive drift. It consumes
	# NOTHING, so the gate is the only thing that stands between him and it.
	if ab.display_name == "Death Ray" and u.second_resource < DEATH_RAY_STACKS:
		return false
	# ---- BATCH BV: the Hunter nine's gates ----
	# Each refuses a cast that could only ever do nothing — BO's own rule, and
	# five of the nine need no gate at all because they deal damage whatever the
	# board looks like (Crossfire, Calibrating Shot, Trophy Shot, Loaded Shot).
	#
	# BLOODBOND'S BESPOKE GATE IS GONE, SUBSUMED BY BATCH CO'S GENERAL RULE
	# rather than left standing beside it. BV refused a second Bloodbond while
	# the guard he already swore was still STANDING; the guard is battle-long
	# and carries a fixed share, so a recast improves neither its duration nor
	# its power and the general rule refuses it for exactly the same reason and
	# in exactly the same cases. Two rules on one status is how a status ends up
	# behaving differently from every other for reasons nobody can reconstruct.
	# What BV's comment established is still true and still load-bearing: the
	# card is NOT gated on a beast being out, because the guard is sworn to the
	# BOND — placing it before summoning is a real line of play — and nothing
	# below reintroduces that condition.
	# SAVAGE SWEEP is an ORDERED action: with no companion standing there is
	# nobody to give the order to. Twin Hunt's gate, exactly.
	if ab.special == "savage_sweep" and _beasts(u).is_empty():
		return false
	# GHOSTPACK pays per kind SUMMONED THIS BATTLE, so before the first summon it
	# is a 25-Mana cast that calls nothing. The gate is at one kind and not
	# higher — choosing to cash a shallow rotation is the decision the card is
	# for, which is Arcane Bolt's reasoning arriving through the Hunter's door.
	if ab.special == "ghostpack" and u.kinds_summoned.is_empty():
		return false
	# HUNT reads the count and nothing else: against a clean field it is
	# `damage * 0` and lands the floor of 1.
	if ab.display_name == "Hunt" and not enemies.any(func(e): \
			return _pickable(e) and _status_count(e) > 0):
		return false
	# PREPARATION CANNOT CHAIN, AND THIS LINE IS THE WHOLE REASON IT CANNOT.
	# Casting it ON the extra turn it bought is the unbounded loop — a hang, not
	# a balance question — so the cast is refused while one is pending. It is the
	# negative control test_batch_bv drives directly.
	if ab.special == "preparation" and u.prep_pending > 0:
		return false
	# ---- BATCH DV §3 — ASHES OF AL'AR, AND WHY IT IS HERE AND NOT IN THE LIST ----
	# CO's criterion, sitting in the wrong place: `_resolve_special` writes
	# `attacker.ashes_return = ASHES_RETURN_PERFECT` unconditionally, so a hero
	# who has already armed the phoenix could recast it for 30 Mana and a turn,
	# writing the same constant and changing nothing — every turn, at cooldown 0.
	# THE BOT ALREADY REFUSED IT (`u.ashes_return <= 0 and not u.ashes_used` in
	# the Mage branch) and the player's door did not, so the autoplay heuristic
	# was playing better than the player was permitted to.
	#
	# **IT IS NOT IN `RECAST_GATED` BECAUSE MEMBERSHIP THERE WOULD BE INERT, AND
	# THAT WAS MEASURED RATHER THAN ASSUMED.** That system reasons about STATUS
	# writes: `_recast_refused` asks `_recast_targets` for a pool and
	# `_recast_writes` for the chips a cast would lay, and `ashes` writes neither
	# — it writes an integer FIELD. `_recast_targets` has no arm for it and
	# returns `[]`, so the loop never runs, `saw_write` stays false and the
	# function returns false. Adding the string to the list changes no behaviour
	# whatever; it would only have taught `check_co` to report the card as never
	# exercised. Inventing a pseudo-status to carry the field would put a name in
	# `_recast_refusal_note` that `STATUS_INFO` cannot render and that the player
	# holds no chip for — a second path wearing the first one's clothes.
	#
	# THE TEST IS EXACT AND COMPUTED AT CAST TIME, WHICH IS CO §1's WHOLE RULE:
	# a refusal that blocks a cast which would in fact have done something is
	# strictly worse than the waste it fixes. So it compares against WHAT THIS
	# CAST WOULD WRITE rather than against zero — `> 0` would refuse a genuine
	# 25 → 40 improvement the day `ASHES_RETURN` acquires a caller (it has none
	# today, and that dead constant is reported rather than collapsed). And
	# `ashes_used` is its own arm because `unit._ashes_guard()` returns early
	# forever once the phoenix has risen: re-arming after that is inert whatever
	# the field says. The two arms agree with the bot's guard in every state the
	# game can currently produce, and this one stays right if that stops being so.
	if ab.special == "ashes" \
			and (u.ashes_used or u.ashes_return >= ASHES_RETURN_PERFECT):
		return false
	# BATCH IM §3b — A CARD WHOSE PICK OFFERS NOBODY IS NOT CAST. The board gates above light the seven of
	# `PICK_DUD_SPECIALS` when the field holds what each reads; the pick then offers only the bodies a cast
	# would do something to (`_enemy_pick_pool`). A card that moves a thing from ANOTHER enemy — Firedraw,
	# Transference, Cryoclasm — produces nothing on any body when the last enemy standing is the one holding
	# it, so the door asks the pool too and the button, the picker and the bot never disagree.
	if ab.special in PICK_DUD_SPECIALS and _enemy_pick_pool(u, ab,
			enemies.filter(func(e): return _pickable(e))).is_empty():
		return false
	# ---- BATCH CO — THE RECAST THAT WOULD DO NOTHING ----
	# LAST, AND DELIBERATELY LAST: every gate above answers "can this be cast at
	# all", and this one answers "would casting it change anything". Asking the
	# cheaper question first keeps the expensive walk off the hot path for the
	# abilities the earlier gates have already refused.
	if _recast_refused(u, ab):
		return false
	return true


# BATCH IK §2 — `refusals` is {unit: why}: a living body the card cannot name, whose hover says
# why while the pick is open (`BattleUnit.set_target_refusal`) and whose click does nothing — the
# hover being where every other refusal is explained. Empty for every card but Execute today.
# ══ BATCH IR §1b — WHO AN ALLY-TARGET CARD's PICK OFFERS: the one answer ══════════════════════════
# The player's picker (`_player_turn`), the recast refusal (`_recast_targets`) and the button
# (`_ability_usable`) ask this, so the three cannot disagree. It is `_hero_side()` — the living heroes
# and companions — narrowed where a card says so:
# - **BATCH BP — COVERING GUARD IS FOR SOMEONE ELSE.** He already rolls his own Block; warding himself
#   would stack a second copy of it for no reason and read as a wasted cast, so the UI cannot offer the
#   mistake and the bot cannot make it (Execute's precedent).
# - **BATCH BR — RALLY IS FOR SOMEONE ELSE, AND THAT IS WHAT BOUNDS IT.** Handing away a turn costs him
#   his own, so a Warrior can never chain turns onto himself — excluded here, in the bot's pool and at
#   the button: "no hero gets unbounded consecutive turns" is structural rather than a hope.
# - **BATCH IR §1b — A CARD WHOSE WORDS SAY *HERO* OFFERS ONLY THE HEROES (`HERO_PICKS`).** Each gives
#   a companion nothing, for a reason a companion carries: Fortified Spirit's loan sheds at its bearer's
#   turn start and a companion takes no turn, so on one it never decayed; Undying Vigil's fork, Vow of
#   Suffering's redirect and Rite of Return's save are wired on the four heroes alone; Renewal pays at
#   its bearer's turn start; Blessing of Zeal's damage, cooldowns and Faith reach no companion; Recant
#   refills a resource bar a companion does not have; Covering Guard lends a Block roll companions never
#   make; and Aegis Reversal spent a companion's shield for an attack it never takes. The bot already
#   aimed every one of them at a hero; the player's picker offered the companion too.
func _ally_pick_pool(u: BattleUnit, ab: Ability) -> Array:
	var pool: Array = _hero_side()
	if ab.special in ["covering_guard", "rally_ally"]:
		pool = pool.filter(func(a): return a != u)
	if ab.special in HERO_PICKS:
		pool = pool.filter(func(a): return not a.is_companion)
	return pool


# BATCH IK §2 — EXECUTE's LINE AND WHO MEETS IT: the one answer the door (`_ability_usable`), the
# picker, its refusal hover and the bot all ask. The upgraded copy draws the line higher.
func _execute_line(u: BattleUnit) -> float:
	return 0.35 if u.execute_upgraded > 0 else 0.2


func _execute_qualifies(u: BattleUnit, e: BattleUnit) -> bool:
	return _pickable(e) and (e.hp < e.max_hp * _execute_line(u) or e.broken)


# BATCH IL §3 — WHICH LIVING ENEMIES A CARD's PICK OFFERS: the player's picker (`_player_turn`) and the
# bot's drafted hook both ask this, so the bot cannot aim where the player cannot (IL's ruling: a sim
# whose bot can do what the player cannot produces figures that do not describe the game). A card whose
# pick has a qualifier narrows here and nowhere else — Execute alone today (IK §2): the door lights the
# button when ANY enemy is below the line or Broken, and the pick is exactly those, so a full-health
# enemy cannot be felled because something else in the room is bleeding; and the upgraded copy he
# cannot pay for, lit by its FREE cast, narrows to the Broken that discount covers (Batch AK), or the
# two checks could disagree and quietly zero his Rage. Every other card's pool comes back as it went in.
#
# BATCH IM §3a — THE UPGRADED COPY TESTS EACH BODY's OWN PRICE. It kept the Broken alone when `ab.cost`
# — the LIST price — was more than his Rage, while every modifier that scales a cost scales it after:
# under Warded a cast costs 1.25 times the list (`mod_cost_mult`), so with his Rage between the two and
# a Broken enemy lighting the button, the pick offered an unbroken body below the line that the ward's
# price put out of his reach. `_eff_cost(u, ab, e)` is the price the door charges for that body —
# nothing for a Broken one, the ward's figure for any other, nothing at all under Snap Shot — so the pool
# is the bodies he can pay for, and agrees with the door whatever modifies the price.
#
# BATCH IM §3b — A PICK THAT CAN PRODUCE NOTHING IS REFUSED WITH A REASON; A PICK THAT PRODUCES LESS IS
# OFFERED (IL §0.7, the designer's). The seven cards in `PICK_DUD_SPECIALS` gate on the board, as Execute
# did, and their handlers do nothing at all to some bodies the board still lights: those bodies are not
# offered, and `_pick_dud` says why, on the hover `_target_refusals` builds. Every other card's pool comes
# back as it went in — Hunt's among them: against a clean body it strikes the floor of 1 and its Break
# damage, its base paid, so a weaker pick is the player's to make.
func _enemy_pick_pool(u: BattleUnit, ab: Ability, pool: Array) -> Array:
	# BATCH JW §3 — AND A BODY NO PICK MAY REACH IS NONE OF ANY CARD's: the door every card's pick narrows in asks `_pickable` first.
	pool = pool.filter(func(e): return _pickable(e))
	if ab.display_name == "Execute":
		var out: Array = pool.filter(func(e): return _execute_qualifies(u, e))
		if u.execute_upgraded > 0:
			out = out.filter(func(e): return _eff_cost(u, ab, e) <= u.resource)
		return out
	if ab.special in PICK_DUD_SPECIALS:
		return pool.filter(func(e): return _pick_dud(u, ab, e) == "")
	return pool


# Why a pick of `e` for `ab` would produce nothing at all — "" when it produces something. Each arm asks
# what its handler asks, in its handler's words (`check_im` §3b casts every card on every body both ways).
func _pick_dud(_u: BattleUnit, ab: Ability, e: BattleUnit) -> String:
	# Written as a chain with the special FIRST, so no `"<special>":` spelling stands here ahead of the handler it
	# reads — a `match` arm and `sp == "x":` both carry it, and gates find each handler by its first occurrence.
	var sp := String(ab.special)
	if "firedraw" == sp:
		if enemies.any(func(o): return _pickable(o) and o != e and _burn_turns_on(o) > 0):
			return ""
		return "Firedraw: no other enemy is Burning,\nso no fire would be drawn onto %s." % e.unit_name
	if "transference" == sp:
		if enemies.any(func(o): return _pickable(o) and o != e and o.status_stacks("ruin") > 0):
			return ""
		return "Transference: no other enemy carries\nRuin, so no mark would move onto %s." % e.unit_name
	if "cryoclasm" == sp:
		var pd_from := _cryoclasm_source()
		if pd_from != null and pd_from != e:
			return ""
		if pd_from == null:
			return "Cryoclasm: no enemy is held,\nso there is no prison to move."
		return "Cryoclasm: %s is the prison it\nwould move, so it cannot take it." % e.unit_name
	if "cull" == sp:
		if _harvest_yield(e) > 0:
			return ""
		return "Cull: nothing on %s can be reaped,\nso it would consume nothing." % e.unit_name
	if "requiem" == sp:
		if e.status_stacks("ruin") > 0:
			return ""
		return "Requiem: %s carries no Ruin,\nso there is no mark to sing out." % e.unit_name
	if "funeral_pyre" == sp:
		if _burn_turns_on(e) > 0:
			return ""
		return "Funeral Pyre: %s is not Burning,\nso there is no fire to smother." % e.unit_name
	if "pyre_wake" == sp:
		if _burn_turns_on(e) > 0:
			return ""
		return "Pyre Wake: %s is not Burning,\nso there is no pyre to scatter." % e.unit_name
	return ""


# The turns of Burn on a body as the Burn handlers read them (Firedraw's, Funeral Pyre's, Pyre Wake's).
func _burn_turns_on(e: BattleUnit) -> int:
	return maxi(int(e.get_status("burn").get("turns", 0)), 0)


# The prison Cryoclasm moves: the OLDEST living hold, as its handler takes it.
func _cryoclasm_source() -> BattleUnit:
	for h in _holds:
		if not h.dead:
			return h
	return null


# What the picker's hover says on a living enemy it does not offer: for Execute, the line it is
# above (read off `_execute_line`, never typed), or — the upgraded copy he cannot pay for, which only
# a Broken body makes free — that it is not Broken; for the seven of `PICK_DUD_SPECIALS`, `_pick_dud`'s
# reason. Empty for any other card.
func _target_refusals(u: BattleUnit, ab: Ability, pool: Array) -> Dictionary:
	var out := {}
	if ab.special in PICK_DUD_SPECIALS:
		for e in enemies:
			if not _pickable(e) or pool.has(e):
				continue
			out[e] = _pick_dud(u, ab, e)
		return out
	if ab.display_name != "Execute":
		return out
	for e in enemies:
		if not _pickable(e) or pool.has(e):
			continue
		if _execute_qualifies(u, e):
			out[e] = "Execute: only a Broken enemy is free,\nand %s cannot pay its Rage." % u.unit_name
		else:
			out[e] = "Execute: %s is not below %d%% health\nand not Broken, so it cannot be chosen." % [
				e.unit_name, int(round(_execute_line(u) * 100.0))]
	return out


# HOW LONG THAT FREEZE WOULD LAST, and the ONE authored copy of THAT. One turn
# for a boss (the carve-out — it shrugs the ice off and acts again) or for
# ordinary ice with no Cryomancer standing; PERMANENT for a real prison.
#
# TWO CALLERS AND THAT IS THE WHOLE REASON IT EXISTS: `_hold_freeze` performs
# the write, and `_recast_writes` PROPOSES it for Glacial Prison's refusal
# (Batch DA §2). Two copies of one duration is CR §3's defect exactly.
# BATCH KS §1 — AND UNTIL CLEANSED for a hero frozen by the chill of a living body whose data carries `entombs` (`src`, the
# body whose stack froze it; Glacial Prison's proposal names none).
func _freeze_turns(target: BattleUnit, src: BattleUnit = null) -> int:
	if _entombs(target, src):
		return -1
	return ORDINARY_FREEZE_TURNS if (target.is_boss or not _freeze_holds(target)) else -1


# ---------- BATCH BP — the three shared answers ----------
#
# THE STANCE PIVOT, ONE IMPLEMENTATION, THREE CALLERS (Guard Change, Precision
# Strike, Feint). Batch AK's Guard Change was the only stance swap in the game
# and could afford to own the pivot inline; two draft cards now switch it too,
# and three copies of "flip it, restamp the chip, pay Pivot" would drift.
#
# PIVOT IS PART OF THE SWAP AND NOT PART OF GUARD CHANGE, and that is a
# decision rather than a convenience: the node's own text reads "Switching
# stance grants +{v}% damage for 1 turn" and names no ability, so a swap that
# skipped it would make a shipped tooltip false. Everything Guard Change pays
# BEYOND the pivot — its Break damage, Sunder Guard, No Quarter, the parry
# perfect — stays on Guard Change, because those are on its card and on no
# other.
# BATCH BW — THE STANCE AN ABILITY RESOLVES FROM, WHICH IS NOT ALWAYS THE
# STANCE HE IS STANDING IN.
#
# FEIGNED GUARD IS THE ONLY THING THAT MAKES THE TWO DIFFER: for 2 turns his
# ABILITIES resolve as though cast from the other stance and SATISFY THAT
# STANCE'S GATE, while he keeps the guard he is actually holding.
#
# **THE SCOPE IS ABILITIES AND NOTHING ELSE, AND THAT IS THE DESIGN RATHER THAN
# A CONVENIENCE.** Seasoned Fighter (the passive), Killing Edge, Bracing and
# Untouchable all keep reading `u.stance` directly — so an Aggressive build
# under a Feigned Guard gets Battle Poise AND Precision Strike's Defensive
# branch WHILE KEEPING AGGRESSIVE'S DAMAGE BONUS THE WHOLE TIME, which is the
# synergy the card is sold on. Widening this helper to the passive would delete
# that, and it would do it silently.
#
# FOUR CALLERS, all of them abilities: `_ability_usable`'s two gates (Sever,
# Battle Poise), the `precision_strike` and `feint` branches, and Lunge's
# stance-keyed wound.
func _eff_stance(u: BattleUnit) -> String:
	if u.has_status("feigned_guard"):
		return "defensive" if u.stance == "aggressive" else "aggressive"
	return u.stance


# BATCH CI — THE ONE ANSWER TO "does this unit count as standing in
# guard X", and it is deliberately NOT folded into `_eff_stance` above.
# That helper returns ONE guard (the feigned one, or the real one) and a
# single string cannot express BOTH, which is exactly what FORMLESS is.
#
# TWO CALLERS, both of them the stance gates in `_ability_usable` — the
# door BW established for this question, so the greyed button, the bot's
# pool and the cast cannot disagree. FEIGNED GUARD STILL WORKS THROUGH
# `_eff_stance` UNDERNEATH, so the two cards compose rather than one
# shadowing the other: a Feigned Guard satisfies the OTHER gate, a
# Formless satisfies both.
func _stance_satisfies(u: BattleUnit, want: String) -> bool:
	if u.has_status("formless"):
		return true
	return _eff_stance(u) == want


# BATCH CM §2 — WHO GETS A DEFENSIVE CHECK. Two specs, no exceptions, and this
# is the ONE place that decides it: the bar, the mitigation at the strike site,
# the bot's roll and the sim's count all ask here, so what pauses the fight and
# what actually reduces the blow can never disagree.
#
#   WARDEN — always. He is the most attacked unit in the game and that is the
#     point of the first pass.
#   SWORDMASTER — only while in the DEFENSIVE guard. In Aggressive he gets none.
#   FORMLESS counts as both guards, so it grants one, consistent with CI's rule
#     that it satisfies every stance gate.
#
# IT READS `u.stance` DIRECTLY AND DELIBERATELY DOES NOT GO THROUGH
# `_stance_satisfies` ABOVE, and the reason is Feigned Guard rather than
# Formless. That helper answers "does this unit count as standing in guard X"
# **for an ABILITY GATE**, and Feigned Guard's scope is abilities and nothing
# else (see `_eff_stance`'s header): Seasoned Fighter, Killing Edge, Bracing and
# Untouchable — every DEFENSIVE property he has — all read the guard he is
# actually holding. A defensive check is one of those, not an ability, so it
# reads the real guard and a Feigned Guard does not conjure one. Formless is
# named explicitly here for the same reason it is named in `_stance_satisfies`:
# a single stance string cannot express "both".
#
# COMPANIONS ARE EXCLUDED BY CONSTRUCTION — a beast has no spec passive — and
# so is every other hero, which is what keeps an attack on anybody else
# resolving exactly as it does today, with no bar and no pause.
func _has_defensive_check(u: BattleUnit) -> bool:
	if u == null or u.dead or not u.is_hero:
		return false
	if u.has_engine("heavy_plating"):
		return true
	return u.has_engine("seasoned") \
		and (u.stance == "defensive" or u.has_status("formless"))
