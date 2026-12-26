# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE STRIKE's DOOR: the shared door's pieces (`_blow_*`, `_special_*`), misses and parries, damage taken and deaths,
# the rule engines, the units that enter the field (`_make_unit`, the bargain's stamp), summons and companions.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_statuses.gd"

# Enemy configs live in data/enemies.json (Batch 34) — this wrapper only
# resolves the zone-dependent "boss" slot, then hands off to Enemies.
# Enemy roles set base Attack like hero archetypes (Damage 100 / Tank 75 /
# Support 50); ability damage is a % of it.
func _enemy_config(kind: String) -> Dictionary:
	if kind == "boss":
		# The zone def owns its boss (rotation-safe — never keyed on slot).
		kind = Run.boss_kind() if Run.active else "withered_warden"
	# BATCH BM §6: the RUNG filters authored abilities — the end boss gains a
	# mechanic at difficulty 2 and another at 3. Every other kind carries no
	# tagged ability and reads identically at every rung.
	var cfg := Enemies.config(kind, Run.difficulty_rung() if Run.active else Enemies.MAX_RUNG)
	# BATCH BL §2: the kind travels onto the unit so the recap can aggregate by
	# it. Stamped after the "boss" alias resolves, so a boss books under the
	# kind it actually is rather than under the word "boss".
	cfg["enemy_kind"] = kind
	return cfg


# BATCH LA — ONE BODY OF THE WARBAND AS THE FIGHT FIELDS IT, the opening's and an Overrun's alike: its config scaled by the zone
# and the slot it stands at, the mini-boss's health, a deeper zone's warpaint, the unit made at `spot` with its plate at `idx`, and
# the Glass Prison's hook. The caller puts it into `enemies` — `_spawn_units` at the opening, `_overrun_join` in a fallen body's place.
func _field_enemy(kind: String, spot: Vector2, idx: int) -> BattleUnit:
	# Scaling rebase (Batch 36, rates halved in Batch T): each zone runs its
	# OWN tier ladder (+2% Attack / +2.5% HP of base per tier) — 1..16 since
	# BATCH BK lengthened the zone, and the RATE is deliberately unchanged.
	# The rate is what was authored; holding the old top (x1.30 HP / x1.24
	# attack at slot 12) would have meant re-deriving a number nobody set,
	# and the party's own +2%-a-win ladder gained the same four steps. The
	# budget ramp WAS rescaled instead (Run.battle_budget) and for a
	# different, structural reason: at the old slope slot 15 would have
	# reached the boss's own 10-12 band. Slot 16 now reads x1.40 / x1.32.
	# The zone's SLOT in the run applies a flat base multiplier on top (1st
	# zone x1.0, 2nd x1.5, 3rd x2.2 — Run.zone_base_mult, position not
	# identity). The slot multiplier carries between-zone escalation; the
	# tier rate compounds on the budget ramp WITHIN a zone, and at +4%/+5%
	# those two multiplicative sources outran the party's one additive one.
	# Health pools stay multiples of 10 (rounded UP). Standalone unscaled.
	# BATCH EO §2: TWO multipliers now, and the only thing they disagree about
	# is the rung. `slot_mult` carries it onto ATTACK, which is the rung's
	# forgiveness; `hp_mult` floors it out of HEALTH, which is the fight's
	# length and therefore whether the enemy gets to ask its question at all.
	# Identical above rung 1 by construction — see Run.zone_base_mult_hp.
	var zone_tier := 0
	var slot_mult := 1.0
	var hp_mult := 1.0
	if Run.active:
		zone_tier = clampi(Run.slot_idx + 1, 1, Run.SLOTS_PER_ZONE)
		slot_mult = Run.zone_base_mult(Run.zone_idx + 1)
		hp_mult = Run.zone_base_mult_hp(Run.zone_idx + 1)
		# BATCH GJ §3 — THE END BOSS TAKES NO DISCOUNT FROM THE RUNG. Its two
		# multipliers are one, `Run.end_boss_mult` — the ladder with the rung
		# floored at 1.0 — so rung 1 meets it at rung 2's strength and rungs 2 and
		# 3 spawn it exactly as before. Keyed on the NODE, not the creature: GI
		# made the node's identity the authority for what a boss node fields.
		if String(Run.encounter.get("type", "")) == "endboss":
			slot_mult = Run.end_boss_mult(Run.zone_idx + 1)
			hp_mult = Run.end_boss_mult(Run.zone_idx + 1)
	var cfg := _enemy_config(kind)
	var tint: Color = cfg["tint"]
	cfg.erase("tint")
	# The mini-boss (Batch AH): an elite warband with a BOSS-TIER health
	# pool and nothing else changed. x1.5 puts a chief's 250 at 375, in
	# among the two authored bosses (370 / 500), so the node reads as
	# "between an elite and a boss" the way it is meant to — a longer
	# fight, not a harder-hitting one.
	var mb_hp := MINIBOSS_HP_MULT \
		if Run.active and Run.encounter.get("type", "") == "miniboss" else 1.0
	if zone_tier > 0:
		cfg["max_hp"] = int(ceil(cfg["max_hp"] * hp_mult * mb_hp
			* (1.0 + 0.025 * zone_tier) / 10.0) * 10.0)
		cfg["attack"] = int(round(cfg["attack"] * slot_mult
			* (1.0 + 0.02 * zone_tier)))
	elif mb_hp > 1.0:
		cfg["max_hp"] = int(ceil(cfg["max_hp"] * mb_hp / 10.0) * 10.0)
	if Run.active and Run.zone_idx > 0:
		# Deeper zones keep their scorched warpaint.
		tint = tint.lerp(Color(1.0, 0.6, 0.45), 0.35)
	# ART PREVIEW — a kind with its own test art (`ENEMY_ART`) wears it, at its own colours.
	var art_kind := String(Enemies.RETIRED.get(String(cfg.get("enemy_kind", kind)), String(cfg.get("enemy_kind", kind))))
	if ENEMY_ART.has(art_kind):
		for art_key in ENEMY_ART[art_kind]:
			cfg[art_key] = ENEMY_ART[art_kind][art_key]
		tint = Color.WHITE
	var eu := _make_unit(cfg, spot, tint,
		Vector2(ENEMY_PLATE_X, ENEMY_PLATE_TOP + idx * ENEMY_PLATE_STEP))
	# BATCH FK — the Glass Prison's shatter hook. Wired on every enemy at
	# the spawn rather than at the seal, because a body that is never sealed
	# never sets `glass_hold` and so never calls it — one wiring site beats
	# a conditional one that a later seal path could forget.
	eu.glass_cb = _on_glass_shatter
	return eu


# ══ BATCH FK — THE THREE STAMPED RUNES, WRITTEN ONTO THE ENEMY SIDE ════════
#
# **THEY ARE `mercy_threshold`'s IDIOM AND NOT A NEW ONE**: a party-wide fact
# written once at the spawn onto the units that have to read it, because the
# read site cannot ask the party. Guardian Angel stamps the Mercy line the same
# way and for the same reason.
#
# **THE THREE, AND WHY EACH HAS TO BE STAMPED RATHER THAN LOOKED UP:**
#   · `rune_long_fuse` and `rune_deep_cold` are read in `BattleUnit.tick_statuses`
#     and `BattleUnit.add_status` — unit-side functions with no view of the
#     party. `_add_bleed_with_burst`'s own note records the same constraint
#     from the other side (Slaughterhouse had to move battle-side because
#     `add_bleed` could not see the party); here the code that must change is
#     unit-side, so the fact moves instead.
#   · `rune_second_barb` is on the HERO and is not stamped — it is listed here
#     only so the absence is deliberate rather than forgotten.
#
# **STAMPED ONCE, AT THE SPAWN, AND NEVER RE-READ.** A Pyromancer who falls
# mid-battle leaves the fires he lit standing, which is the same contract
# `slow_burn` gives (the marker is on the body, not on the caster) and the same
# one Guardian Angel's stamp gives. **A BODY JOINS THE ENEMY SIDE AFTER THIS
# PASS ONLY BY AN OVERRUN (LA), AND EACH TAKES THESE TWO FLAGS OFF THE BODY IT
# REPLACES (`_overrun_join`)** — every other summon in the game is hero-side
# (`companions`), and `_next_unit()` walks `heroes + enemies` — so a stamp at
# the spawn, copied onto each such body, is the whole population rather than a
# first instalment of it.
#
# **BATCH HE §1 — AND EACH STAMP ASKS ITS GATE (ruled).** Deep Cold is the
# Cryomancer's, gated on the engine that lays what it reads — Permafrost's Razor Ice
# lays Chilled (`Runes.ENGINE_READ`). **Long Fuse asks Burn's builders since LT**:
# Burn is a shared mechanic, so the stamp holds while someone here builds Burn
# (`Runes.MECHANIC_READ`, `_mech_builds`), whoever lit the fire. A wearer without
# his gate is told the rune sits out (GX), and this is what makes that true: no
# gate, no stamp, however much Burn or Chill a card lights. Read once, here, for the reason the stamp
# itself is here — the wearer's slots are fixed for the fight.
func _stamp_fk_enemy_runes() -> void:
	var lf := _living_hero_with("rune_long_fuse")
	# BATCH LT — Long Fuse asks whether someone here builds Burn (`Runes.MECHANIC_READ`), not its wearer's engine.
	if lf != null and not _mech_builds.has("burn"):
		lf = null
	var dc := _living_hero_with("rune_deep_cold")
	if dc != null and not dc.has_engine("permafrost"):
		dc = null
	if lf == null and dc == null:
		return
	for e in enemies:
		if lf != null:
			e.burn_clock_held = true
		if dc != null:
			e.chill_uncapped = true


# ---------- Batch AN §3 / Batch AQ §3: the battle modifier ----------
#
# The bargain the player accepted at the offer screen, stamped onto every
# combatant it reaches once they all exist. Each modifier is one field
# write (or one stat nudge) and nothing else — no per-modifier branch in the
# damage pipeline — because every unit-side field has exactly one read site
# and the stat-side ones use hooks that already existed.
#
# Applied AFTER spawn and BEFORE the opening initiative roll: Leaden has
# to be on the board before `next_time` is seeded off effective speed, or the
# first turn order would be the unmodified one. That claim was FALSE from AN
# until Batch AS — the roll read the raw `speed` stat, so neither Leaden
# (mod_speed_add) nor Hoarfrost (Chilled) reached it. Both live in
# effective_speed(), which the seed now calls.
func _apply_battle_modifier() -> void:
	var mod_id := _active_modifier()
	if mod_id == "":
		return
	for u in heroes + enemies:
		_stamp_modifier(u, mod_id)
	if mod_id == "ambushed":
		_ambush_left = Run.AMBUSHED_WARBAND_TURNS
	var cfg: Dictionary = Run.MODIFIERS[mod_id]
	_log("[b]%s[/b] — %s" % [String(cfg["name"]).to_upper(), String(cfg["desc"])],
		"#d0a0e0")
	# BATCH IO §5 — and it stands on the screen for the whole fight.
	_draw_bargain_strip()


# ONE branch for each modifier of `Run.MODIFIERS` (AQ's nineteen were the first, Rot
# reinstated by BB §5). `inherited` is true for a companion
# summoned mid-battle (§4): it arrives carrying its hunter's Attack ALREADY
# modified, so the branches that write it must not fire again.
# Everything else has to be stamped or the beast is the one unit on the field
# the bargain does not bind.
func _stamp_modifier(u: BattleUnit, mod_id: String, inherited := false) -> void:
	match mod_id:
		"overgrown":
			# BOTH parties begin at 70% health. Heroes are clamped to
			# their CURRENT hp as well, so an already-wounded party is
			# never healed up to 70% by a modifier that only ever takes.
			u.hp = maxi(mini(u.hp, int(round(u.max_hp * 0.7))), 1)
			u.refresh_bars()
		"frenzied":
			u.mod_speed_add = Run.LEADEN_SPEED_ADD
		"brittle":
			u.mod_ignore_armor = true
		"warded":
			u.mod_cost_mult = 1.25
		"bloodless":
			u.mod_no_heals = true
		"parched":
			# Overgrown's lesson, applied to the other tank: clamp to the
			# CURRENT value too, so a mage who walks in on fumes is never
			# topped UP by a modifier that only ever takes.
			u.resource = mini(u.resource, int(u.max_resource * Run.PARCHED_SHARE))
			if u.second_resource_name != "":
				# An UNCAPPED meter (Focus since AZ) has no maximum to take half
				# of, so Parched halves what he is HOLDING instead. Same promise
				# either way — the modifier only ever takes.
				u.second_resource = int(u.second_resource * Run.PARCHED_SHARE) if u.second_max < 0 \
					else mini(u.second_resource, int(u.second_max * Run.PARCHED_SHARE))
			u.refresh_bars()
		"slick":
			for ab in u.abilities:
				ab.delay += Run.SLICK_DELAY
		"muffled":
			u.mod_bd_mult = Run.MUFFLED_BD_PCT
		"hoarfrost":
			# Through the normal status door, so Frigid Grip and the rest of
			# Chilled's riders behave exactly as they always do. The plate
			# already exists at this point, so the chip renders.
			_apply_status(u, "chilled", Run.HOARFROST_CHILL_TURNS)
		"fleeting":
			u.mod_status_turns = -Run.FLEETING_TURNS
		"feverish":
			if not inherited:
				u.attack = int(round(u.attack * 1.25))
		"deadened":
			u.mod_no_break = true
		"miasma":
			# The mild rung of the ladder Bloodless tops, on the hook Holy
			# Conduit already uses.
			u.healing_received_mult *= 0.5
		"thinair":
			u.mod_no_regen = true
		"encumbered":
			# NEVER ADD TO A ZERO — Warded's discipline on a different field,
			# and it is what makes "basic attacks are unaffected" true rather
			# than aspirational.
			for ab in u.abilities:
				if ab.cooldown > 0:
					ab.cooldown += 2
		"bloodletting":
			u.mod_bleed_add = Run.BLOODLETTING_BLEED
		"mirrorbound":
			u.mod_recoil = 0.25
		"rot":
			# BATCH BB §5 — AQ's fourth severity-4 bargain, reinstated. The
			# halving is stamped here, AFTER spawn, so every max-HP source the
			# hero actually brought (relics, Unwavering Faith, the spec block)
			# is already in the number being halved.
			#
			# `rot_hp_lost` is the WHOLE of the fix AQ named: it banks what was
			# taken so the victory sync can put it back. Accumulating rather
			# than assigning is deliberate — a companion arriving mid-fight is
			# stamped through this same branch, and a field that assigns cannot
			# survive being reached twice.
			#
			# THE HALVING IS NOT EXCLUDED FROM ANYTHING THAT READS max_hp, and
			# that is the design rather than an oversight: Unkillable's mend,
			# the below-half Mercy window and the Devout's whole kit are RATIOS
			# of the maximum, so they scale with the smaller pool exactly as
			# every other modifier reaching both sides does. It was why Rot was
			# AUTHORED at severity 4; IO §2 grades it by what it costs, measured.
			var rot_lost: int = u.max_hp - maxi(u.max_hp / 2, 1)
			u.max_hp -= rot_lost
			u.rot_hp_lost += rot_lost
			u.hp = clampi(u.hp, 1, u.max_hp)
			u.refresh_bars()
		# BATCH IO §1 — THE THIN VEIL IS FEVERISH's DOOR AT TWICE THE FIGURE: the Attack
		# every damage reads — a blow's raw, a status's tick, a companion's (it arrives
		# with its hunter's Attack already raised, hence `inherited`). The harsh rung of
		# the ladder Feverish starts, as Bloodless tops Miasma's.
		"thin_veil":
			if not inherited:
				u.attack = int(round(u.attack * (1.0 + Run.THIN_VEIL_PCT)))
		# BATCH IO §1 — THE LONG SILENCE: every unit may use each ability once, and the
		# one it may always use is its basic attack — a hero's slot 0, an enemy's cheapest
		# attack (`_cheapest_attack`, the ability re-validation falls back to), so nobody
		# is ever left with nothing to do. What it has used is booked at `_resolve`'s spend
		# line; `BattleUnit.silenced` is the one answer, and `ability_ready` asks it.
		"long_silence":
			u.mod_silence = true
			if u.is_hero:
				u.silence_basic = u.abilities[0].display_name if not u.abilities.is_empty() else ""
			else:
				var ls_basic := _cheapest_attack(u)
				u.silence_basic = ls_basic.display_name if ls_basic != null else ""
		# BATCH IN §1, re-cut at IO §1 — WASTING STAMPS NOTHING ON A UNIT. It binds both
		# sides through one door of the battle, which asks `_modifier_is` where it acts:
		# the end of a turn (`_wasting_tick`). Listed so the table's every id has its arm here.
		"wasting":
			pass
		# BATCH JB §2a — AMBUSHED STAMPS NOTHING ON A UNIT EITHER: its run is one count of the battle's (`_ambush_left`), set by
		# `_apply_battle_modifier`, which the loop and the turn bar both read. Listed so the table's every id has its arm here.
		"ambushed":
			pass
		# OUTPACED STAMPS NOTHING EITHER: the door that orders turns asks `_modifier_is` where it orders them (`_turn_precedes`).
		"outpaced":
			pass
		"fractured":
			u.mod_break_recovery = Run.FRACTURED_RECOVERY_MULT
		# BATCH JB §2d — THE HEROES' SIDE ALONE, A COMPANION WITH IT (`is_hero`; its summon comes through here too): the warband lays no
		# barrier, and the card is not to become a rule about one by accident the day a barrier is authored for it (`check_jb` §2d).
		"porous":
			if u.is_hero:
				u.mod_barrier_mult = Run.POROUS_BARRIER_MULT


func _make_unit(config: Dictionary, pos: Vector2, tint: Color,
		plate_pos: Vector2) -> BattleUnit:
	var u := BattleUnit.new()
	u.position = pos
	# feat/1080p — the front row is drawn over the back.
	u.z_index = FIELD_Z_FRONT if pos.y >= FIELD_ROW_FRONT_Y else FIELD_Z_BACK
	add_child(u)
	u.setup(config)
	u.log_proc = _log  # unit-side talent procs reach the combat log
	u.status_expired_cb = _on_status_expired  # Lingering Torment listens
	u.damage_taken_cb = _on_damage_taken  # BATCH BL §2: the recap's taken ledger
	# BATCH BO §5 — Blight the Well. Stamped on EVERY spawned unit rather than
	# on enemies alone: the status is only ever applied to an enemy, but the
	# stamp site is the one place every unit passes through, and a hook that is
	# only attached to half the field is a hook a later batch has to remember.
	u.blight_cb = _on_blight_heal
	# BATCH BS §3 — KILN-FORGED's gate. Stamped here for the same reason
	# `blight_cb` is: this is the ONE place every spawned unit passes through,
	# and a hook attached to half the field is a hook a later batch has to
	# remember. A METHOD reference, never a lambda — the count must be read at
	# the instant the killing blow lands, not sampled at the top of a turn.
	u.burning_foes_cb = _burning_foe_count
	# BATCH CE — MANTLE's door. Stamped here for the third time for the same
	# reason: this is the ONE place every spawned unit passes through, and a
	# barrier can sit on any of them.
	u.barrier_broken_cb = _on_barrier_broken
	# BATCH GO — THE DEATH DOOR, stamped here for the same reason as the three
	# above. `_die()` is the one way down for every unit, a tick's kill included,
	# which `_on_enemy_death` never sees.
	u.died_cb = _on_unit_died
	# BATCH HP §1 — AND THE WAY BACK UP. `revive()` is the only other writer of
	# `dead`, so the two callbacks are every door a hero's standing changes through.
	u.revived_cb = _on_unit_revived
	# BATCH LB — AND THE BREAK DOOR, stamped where every unit passes for the same reason: the heroes' Resolve fills by a
	# Break of the warband's (`_on_unit_broke`).
	u.broke_cb = _on_unit_broke
	# BATCH HF — VOW OF SILENCE'S DOOR, stamped where every unit passes for the
	# same reason as the four above: any body can be struck.
	u.deal_gate_cb = _deal_gate
	# BATCH KE §1 — ROOTBOUND's QUESTION, stamped where every unit passes for the same reason: the two doors ask it of any body
	# whose data carries the field (`BattleUnit._rootbound_cut`).
	u.rootbound_cb = _rootbound_holds
	# BATCH IH §0.2 — A CONJUNCTION's END, stamped where every unit passes for the same reason:
	# a composition can stand on any body, and the readout reads why it left.
	u.conj_end_cb = _on_conj_end
	# The nameplate is a sibling (not a child) so lunges/knockback never move it.
	var plate := Node2D.new()
	plate.position = plate_pos
	add_child(plate)
	u.build_plate(plate)
	u._plate_panel.theme = _fight_theme()  # BATCH LM §3 — a plate's hover takes the fight's look too
	u.set_tint(tint)
	u.clicked.connect(func(): _target_picked.emit(u))
	u.refresh_bars()
	return u


# BATCH IH §0.2 — THE READOUT HEARS WHY A CONJUNCTION ENDED, off the body's own hook.
func _on_conj_end(u: BattleUnit, comp_id: String, why: String) -> void:
	if _readout != null:
		_readout.conj_ended(u, comp_id, why)


# BATCH LA — THE OVERRUN's ONE DOOR, and the only place but the opening a body joins the warband. The called body is fielded as
# the opening fields one (`_field_enemy`) at the fallen body's spot, plate and place in the formation order; the fallen node
# leaves the field — hidden with its plate, kept, so whatever names it stays valid, and out of `enemies`, so no Raise, pick or
# neighbour finds it again. Everything the opening laid on every body is laid on this one: the bargain's stamp, the runes'
# (Long Fuse, Deep Cold — copied off the body it replaces, which the opening stamped, since their wearer may have fallen
# since), Rootbound's question and the passives; the stack is laid again and the pool's strip redrawn beside it, and the
# standing bodies' click zones fitted again, as the opening fits them. A Rally or an Entrench already running is not laid on it:
# those are laid on the bodies standing when bought. Its first turn comes after every unit now waiting (the back of the
# order) — the caller's own next turn is not yet set while it acts, so it may come either side; under Outpaced, whose spans
# put the warband first, that is the next span, and under Ambushed it is not held, as no body of the warband is.
# It declares at once; the arm that calls it pays `MALICE_OVERRUN_PRICE`. Its death passes the one death door. Cursed
# Company's Compounding Curse counts the debuffs laid under the name of a body in `enemies`, so a replaced body's leave its
# count once no body of its name stands there (a called body of its own kind keeps them counting); that recipe is a fight
# node's, and no caller stands in one.
func _overrun_join(caller: BattleUnit, fallen: BattleUnit, ab: Ability) -> BattleUnit:
	var idx := enemies.find(fallen)
	var kind := _overrun_kind(caller)
	if idx < 0 or kind == "":
		return null
	var spot: Vector2 = (ENEMY_LAYOUTS[clampi(enemies.size(), 1, 6)] as Array)[mini(idx, 5)]
	var u := _field_enemy(kind, spot, idx)
	enemies[idx] = u
	fallen.leave_field()
	_overrun_gone.append(fallen)
	_overrun_called.append(caller)
	_stack_enemy_plates()
	_draw_malice_strip()
	_fit_enemy_target_zones(enemies.filter(func(e): return not e.dead))
	var mod_id := _active_modifier()
	if mod_id != "":
		_stamp_modifier(u, mod_id)
	u.burn_clock_held = fallen.burn_clock_held
	u.chill_uncapped = fallen.chill_uncapped
	_sync_rootbound()
	var back := _clock
	for w in heroes + enemies + companions:
		if w != u and not w.dead and w.next_time < INF:
			back = maxf(back, w.next_time)
	u.next_time = back + 0.01
	if _modifier_is("outpaced"):
		var next_span := (floorf(back / OUTPACED_SPAN) + 1.0) * OUTPACED_SPAN
		u.next_time = maxf(u.next_time, next_span)
	_sfx("heal", -6.0, 0.6)
	u.float_text("OVERRUN", MALICE_COLOR, false, true)
	_message("%s: %s!" % [caller.unit_name, ab.display_name])
	_log("%s: %s — %s joins the warband in %s's place, at the back of the order — %d Malice" % [caller.unit_name,
		ab.display_name, u.unit_name, fallen.unit_name, MALICE_OVERRUN_PRICE], "#c04868")
	_istat("overrun")
	_declare_intent(u)
	_rebuild_turn_bar()
	_kl_refresh_passives()
	return u


func _miss_chance(attacker: BattleUnit, defender: BattleUnit = null) -> float:
	# No Cover (Sharpshooter): a BYPASS, not a modifier — these attacks
	# cannot be made to miss by any current or future source.
	if attacker.no_cover > 0:
		return 0.0
	var chance := MISS_CHANCE + (0.20 if attacker.has_status("dazed") else 0.0) \
		+ (BLIND_MISS_PCT if attacker.has_status("blind") else 0.0) \
		+ (NOXIOUS_FUMES_MISS_PCT if attacker.has_status("noxious_fumes") else 0.0)
	# Numbing Veil: chilled fingers fumble the blow. THE NODE IS GONE (Batch AS
	# gave its id to Glacial Prison) — this read site is KEPT because the Rune
	# of the Killing Cold still writes the counter. ADDITIVE: percentage points.
	if not attacker.is_hero and attacker.has_status("chilled"):
		chance += 0.01 * _max_hero_rank("numbing_ranks")
	# Elusiveness: the wolf and the eagle are hard to pin down.
	if defender != null and defender.has_status("elusive"):
		chance += 0.25
	# HEAT HAZE (Pyromancer, Inferno row 3 — BATCH BS §3). The air off a burning
	# body spoils its own aim: an attacker that is BURNING has a 20% chance to
	# miss him. THE BURNING UNIT IS THE ATTACKER, not the defender — that is the
	# reading his kit can actually produce (he sets things alight; nothing in it
	# sets HIM alight) and it is what makes Immolate one row above it a combo
	# rather than a coincidence. ADDITIVE PERCENTAGE POINTS, like every other
	# term in this function; never a multiplier.
	# WORTH KNOWING AND NOT A BUG: the single-target miss roll is gated `not
	# ab.aoe` at its call site, so this blanks single-target blows only — the
	# same bound Blind has carried since BO.
	if defender != null and defender.heat_haze > 0 \
			and attacker.has_status("burn"):
		chance += 0.01 * defender.heat_haze
	return chance


# One parry roll, attributed to the slice it landed in so the log can name
# the source: base reflexes, the Sword Mastery talent, or the Parry Up buff.
# "" = no parry. A spec stat block can replace the baseline outright
# (Swordmaster 12%); Parry Up's power carries its whole % (0 = the classic
# 15; a perfect Guard Change grants 10, or 25 with Swordsmanship — Batch AK
# moved that node's magnitude INTO the granted power, so the chip's live
# number and the roll can never disagree).
func _roll_parry(defender: BattleUnit) -> String:
	# BATCH BM §2 — WAITING GUARD (Swordmaster, Poise row 8). Seven rows
	# deepen a dice roll he can never plan around; this banks CERTAINTY
	# instead of a bigger number. Spent BEFORE the roll, so a banked Guard is
	# never wasted covering a parry he would have made anyway.
	if defender.banked_guards > 0:
		defender.banked_guards -= 1
		defender.update_display_chip("waiting_guard", "%d" % defender.banked_guards,
			"Banked Guards: %d — each parries one attack outright." % defender.banked_guards)
		if defender.banked_guards <= 0:
			defender.remove_display_chip("waiting_guard")
		return "Waiting Guard"
	# BATCH BP — FEINT'S CHARGES, SPENT BELOW WAITING GUARD'S AND THAT ORDER IS
	# A DECISION. Both are guaranteed parries spent before the roll for the same
	# reason (never waste one covering a parry he would have made anyway), so
	# the only question is which goes first — and Waiting Guard RE-BANKS itself
	# every turn he goes undamaged while a Feint charge costs 25 Rage and a
	# turn. Spending the renewable one first preserves the paid one, and the
	# paid one is the only one that reflects.
	if defender.feint_guards > 0:
		defender.feint_guards -= 1
		_stamp_feint_chip(defender)
		return "Feint"
	var base := defender.parry_chance if defender.parry_chance >= 0.0 \
		else (PARRY_CHANCE if defender.is_hero else ENEMY_PARRY_CHANCE)
	var talent := defender.parry_bonus
	var buff := 0.0
	if defender.has_status("parry_up"):
		var pw := defender.status_power("parry_up")
		buff = (pw if pw > 0 else 15) / 100.0
	# BATCH CI — ANSWERING STEEL'S OWN SLICE. It is deliberately NOT
	# written into `parry_up`: that status is shared with a perfect Guard
	# Change and with Precision Strike's Aggressive branch, and one status
	# holding two windows means the shorter one silently ends the longer.
	# Its OWN LABEL for the reason Bulwark Line and Covering Guard have
	# theirs — the log has to be able to name what turned the blade.
	var answering := 0.0
	if defender.has_status("answering_steel"):
		var aw_pct := defender.status_power("answering_steel")
		answering = float(aw_pct if aw_pct > 0 else ANSWERING_PARRY_PCT) / 100.0
	var roll := randf()
	if roll < base:
		return "reflexes"
	if roll < base + talent:
		return "Parry More"
	if roll < base + talent + buff:
		return "Parry Up"
	if roll < base + talent + buff + answering:
		return "Answering Steel"
	return ""


# Bow users get dedicated attack/impact/blocked sounds. Keyed on the class
# id, not the display name — specced heroes are named after their spec.
func _uses_bow(u: BattleUnit) -> bool:
	return u.hero_key == "hunter" or u.unit_name.begins_with("Orc Archer")


# BATCH IR §1f — the sound a BLOCKED blow plays: the bow's own for a bow user, the
# parry's for everyone else. The one answer the block branch asks.
func _block_sfx(attacker: BattleUnit) -> String:
	return "bow_blocked" if _uses_bow(attacker) else "parry"


# Per-ability impact sounds; falls back to bow/generic hits.
func _impact_sfx(attacker: BattleUnit, ab: Ability) -> String:
	if ab.display_name == "Hack and Slash":
		return "hack_slash"
	if ab.display_name == "Wildstrikes":
		return "wildstrikes"
	if ab.display_name == "Strike" and attacker.is_hero:
		return "strike"
	if _uses_bow(attacker):
		return "bow_impact"
	return "hit"


# ---------- THE SHARED BLOW (Batch LI) — one door for the general terms a blow is paid ----------
#
# A card that carries a `special` is resolved by its own arm in `_resolve_special` and never reaches the strike loop
# below `_resolve`'s divert, so until LI it was paid almost none of the general terms a strike is: the party buffs, the engines'
# and the runes' damage, the target's marks and its mitigation, the resist and armor piercers, the Break amplifiers and the
# hooks a landed blow runs (a few arms held their own copy of one). **These functions ARE those terms, moved out of the
# strike loop with their comments, each line the same statement at its function's indent, and the strike loop calls each
# where its lines stood** — so a strike runs what it ran, in the order it ran it, and a `special`'s blow (`_special_raw`,
# `_special_bd`, `_special_landed`) runs the same lines. Four edits move no strike: the card's school (`dmg_type`) and a
# status's id are passed in, *deals a blow* is `_blow_deals`, and the one armor-bypass `if` is split (the general bypasses
# here, the card-keyed ones in the loop).
# **The pieces break at the strike loop's CARD lines that add to or re-set `raw`** (Suppressing Fire to Coup de
# Grâce, Overpower, Debt of Iron): a multiplier moved across one of those would move a strike's figure, so they stay in the
# loop between the calls. A card-keyed multiplier inside a run of general lines moved with its run; it names its card and
# is inert on any other. **Not the door, by design: the crit roll, the miss, Block and parry, the defensive bar and Held
# Breath** — a `special` resolved in its own arm still never crits, misses or is parried (a card that strikes first,
# `Ability.STRIKES_FIRST`, does) — and the strike's own on-hit packages beyond the hooks
# below (`docs/reports/LI.md` names them).

# Does this card deal a blow: a strike's own damage, or a `special` resolving damage or Break (`Ability.DAMAGE_SPECIALS`).
func _blow_deals(ab: Ability) -> bool:
	return ab.damage > 0 or Ability.DAMAGE_SPECIALS.has(ab.special)


func _blow_exhort(attacker: BattleUnit, ab: Ability, is_counter: bool) -> float:
	# BATCH BQ — EXHORTATION IS SPENT ONCE PER CAST, NOT ONCE PER STRIKE,
	# and it is read HERE, above the loop, for exactly that reason: "their
	# NEXT ATTACK deals 25% more damage" means the cast, so Magic Missiles'
	# three bolts are one attack. The share is the status's power, so the
	# chip and the arithmetic read one number, and the status is spent the
	# moment the cast commits — a COUNTER never spends it, because a free
	# swing is not the swing they were called on to take.
	var exhort_mult := 1.0
	if attacker.status_power("exhorted") > 0 and _blow_deals(ab) \
			and not is_counter:
		exhort_mult = 1.0 + 0.01 * attacker.status_power("exhorted")
		_log("   → Exhortation: %s's attack lands %d%% harder (spent)" % [
			attacker.unit_name, attacker.status_power("exhorted")], "#e8c860")
		_stamp_exhort_chip(attacker, 0)
	return exhort_mult


func _blow_opening(attacker: BattleUnit, ab: Ability, is_counter: bool) -> float:
	# BATCH GO — OPENING, ON EXHORTATION'S MODEL ONE BLOCK UP: "his first
	# attack" is the CAST, so a volley's three arrows are one opening, and it is
	# spent the moment the cast commits past the miss roll — a single-target
	# attack that missed never reaches this line and keeps it armed. A counter
	# never spends it. A `special`'s blow spends it too, at its first blow, as a
	# strike spends it once a cast (`_special_raw`, LI).
	var opening_mult := 1.0
	if attacker.opening_armed and attacker.rune_pounce > 0.0 \
			and _blow_deals(ab) and not is_counter:
		opening_mult = 1.0 + 0.01 * Classes.OPENING_BONUS_PCT
		attacker.opening_armed = false
		attacker.opening_quiet = 0
		attacker.opening_struck = false
		attacker.refresh_bars()
		_refresh_rune_chips()
		attacker.float_text("POUNCE", Color(0.75, 0.95, 0.55))
		_log("   → Rune: Pounce — %s's attack lands %d%% harder (spent)" % [
			attacker.unit_name, Classes.OPENING_BONUS_PCT], "#b8e070")
	return opening_mult


# The first run of the blow's terms: the Resonance curve to Conviction (the strike loop's, above its card block).
func _blow_lead(attacker: BattleUnit, ab: Ability, strike_target: BattleUnit, raw: float) -> float:
	# RUNAWAY RESONANCE, CLAUSE 2 (attacker side): the COMPOUNDING
	# damage curve. Conduit and Singularity move its step; nothing caps
	# it. See BattleUnit.resonance_curve for the arithmetic.
	if attacker.second_resource_name == "Resonance":
		raw *= _resonance_dmg_mult(attacker)
	# BATCH EZ §3 — AMBUSH. Called Volley's damage scales with the Focus
	# he is HOLDING, at the meter's own rate: `FOCUS_STEP` per point, so
	# a full conversion point of Focus is +50% on the volley and the
	# rune invents no rate of its own. **THE RATE IS BORROWED RATHER
	# THAN CHOSEN**, which is what keeps it honest if the meter is ever
	# re-priced.
	#
	# **THE CARD'S SECOND CLAUSE WAS ALREADY TRUE AND IS NOT BUILT
	# TWICE.** "and does not clear it" is `_focus_safe`'s existing
	# guarantee — Called Volley is named in it by hand, and every AoE
	# has been Focus-safe since AZ. See `docs/reports/EZ.md` §3d.
	if attacker.rune_ambush > 0 \
			and ab.display_name == "Called Volley":
		raw *= 1.0 + BattleUnit.FOCUS_STEP \
			* float(maxi(attacker.second_resource, 0))
	if attacker.has_status("surge"):
		raw *= 1.2
	if attacker.has_status("wrath"):
		raw *= 1.15
	# Blessing of Zeal: kindled allies strike harder.
	if attacker.has_status("zeal"):
		raw *= 1.15
	# BATCH JK §1 — RALLY: a body of the warband under its Rally strikes `MALICE_RALLY_PCT` harder. Its one read, here in the
	# shared door's first multiplying piece beside Divine Wrath and Zeal (the strike loop calls it, and since LI a card's own blow): a
	# warband heal's figure is a share of the body healed and never passes this line, so the pool's one-for-one and the
	# reserve stand.
	if attacker.has_status("warband_rally"):
		raw *= 1.0 + MALICE_RALLY_PCT
	# BATCH KL — BLOOD TRIBUTE, the Bloodcaller's passive: each fallen ally of its warband, `BLOOD_TRIBUTE_PCT` more (its Break
	# rides `pr_mult`, at `_resolve`'s head), said in the log and over the body as it pays.
	if not attacker.is_hero and _kl_has_passive(attacker, "blood_tribute"):
		var kl_bt := _kl_fallen(attacker)
		if kl_bt > 0:
			raw *= 1.0 + BLOOD_TRIBUTE_PCT * kl_bt
			_kl_fired(attacker, "Blood Tribute", "%s strikes %d%% harder, %d of its warband fallen" % [attacker.unit_name,
				int(round(BLOOD_TRIBUTE_PCT * 100 * kl_bt)), kl_bt])
	# BATCH KJ — THE REWORK's OUTGOING READS, beside Rally: a Flank move, a Doomed hero, a body in its Fury, and the
	# recipe's combo (`_kj_out_mult`).
	if not attacker.is_hero and strike_target.is_hero:
		raw *= _kj_out_mult(attacker, strike_target, ab)
	# Conviction: each Faith stack sharpens the blade — +1.5% a stack,
	# raised to +3% by Apostle and +4.5% by both it and Fervor (the
	# multiplier is a SUM, Batch BI §1) — while the Devout stands. It
	# reads the DEVOUT's capstone and the CARRIER's Faith: the bonus
	# lands on whoever holds it.
	# BATCH BI §1 — ONE OF THE TWO SITES THAT READ THE PEAK RATHER THAN
	# THE CURRENT COUNT. `faith_peak` is the highest Faith this attacker
	# has held THIS BATTLE, so a release stops erasing the held benefit
	# it just spent. See `_faith_stack_mult` and unit.gd's field.
	if attacker.is_hero and _faith_paid_peak(attacker) > 0:
		var fd_dv := _living_devout()
		if fd_dv != null:
			raw *= 1.0 + 0.01 * FAITH_DAMAGE_PCT \
				* _faith_stack_mult(fd_dv, attacker) * _faith_paid_peak(attacker)
	# (Dark Infusion's branch stood here until Batch BJ §1: the AX
	# re-author retired the node, `infusion_ranks` kept no writer and
	# carried no vault marker, so field and branch are deleted — the
	# BA rule, not the AR vault pattern.)
	# THE PER-STACK TERMS ON ARCANE CANNON AND MAGI'S WRATH ARE GONE
	# (Batch AT §2), AND THIS IS THE TRAP THE BATCH EXISTS AROUND: the
	# passive compounds now, so an ability-side "+x% per stack" would
	# multiply a curve by a slope and SQUARE the escalation. Cannon
	# keeps BD = 5 x stacks (Break is a different axis, see the
	# pressure block) and its 15% recoil; Wrath keeps 2.5 x stacks.
	# DO NOT re-add a per-stack damage term to either one.
	#
	# Volatility: the Cannon alone now, and it is a bigger bill as well
	# as a bigger blow — the recoil SET lands in the recoil block.
	if attacker.volatility_ranks > 0 and ab.display_name == "Arcane Cannon":
		raw *= 1.0 + 0.01 * attacker.volatility_ranks
	return raw


# The target's marks: Bonecracker to Necrosis (the strike loop's, between its card block and Overpower).
func _blow_marks(attacker: BattleUnit, strike_target: BattleUnit, raw: float) -> float:
	# Bonecracker: the broken are already lost. ADDITIVE — the counter is
	# percentage POINTS, so the node's 40 and the two runes' 12 apiece
	# each pay their advertised number alone and stacked.
	if strike_target.broken \
			and attacker.bonecracker_ranks + attacker.rune_bonecracker_ranks > 0:
		raw *= 1.0 + 0.01 * (attacker.bonecracker_ranks
			+ attacker.rune_bonecracker_ranks)
	# Exposed Nerve's SECOND clause: he finishes what he opened. The
	# universal Exposed multiplier is target-side and applies to everyone;
	# this is his alone, so it is attacker-side, and the one counter both
	# gates the crit rider and carries this magnitude.
	if attacker.exposed_nerve > 0 and strike_target.has_status("exposed"):
		raw *= 1.0 + 0.01 * attacker.exposed_nerve
	# TRAPPER (Survivalist): breadth of control IS the damage — +8% per
	# DIFFERENT status on the target. Force of Nature raises the rate and
	# lends it to the WHOLE party (ADDITIVE since Batch BA: the counter
	# holds the percentage, 20).
	#
	# THIS IS THE ONE CEILING IN THE GAME THAT IS CORRECT AND STAYS.
	# Overburn, Loyalty, Focus, Resonance and Ruin all had theirs removed;
	# breadth is bounded by how many distinct debuffs EXIST, which is a
	# design constant rather than a dial, so there is nothing to remove.
	if attacker.is_hero and not attacker.is_companion:
		var sv_n := _status_count(strike_target)
		if sv_n > 0:
			var fn_h := _living_hero_with("force_of_nature")
			if fn_h != null:
				raw *= 1.0 + 0.01 * fn_h.force_of_nature * sv_n
			elif attacker.has_engine("trapper"):
				raw *= 1.0 + 0.08 * sv_n
		# THE INSTRUMENT BATCH BA IS ABOUT (§0): the average count of
		# distinct statuses on a target when a Survivalist strikes it.
		# That count IS his damage multiplier, so it is the only figure
		# that says whether the Venom carriers actually landed. Banked at
		# the site that READS it, and only for him.
		if sim and attacker.has_engine("trapper") \
				and not strike_target.is_hero:
			_stat("breadth_strikes")
			_stat("breadth_sum", sv_n)
			if sv_n > int(sim_stats.get("breadth_max", 0.0)):
				sim_stats["breadth_max"] = float(sv_n)
			# BJ §3a: a strike into three-plus open wounds — the
			# window Vulture pays in — is the Survivalist's
			# signature moment, node learned or not.
			if sv_n >= 3:
				_sig("trapper")
		# Vulture: three open wounds is a feast. ADDITIVE (60).
		if attacker.vulture + attacker.rune_vulture > 0 and sv_n >= 3:
			raw *= 1.0 + 0.01 * (attacker.vulture + attacker.rune_vulture)
	# Necrosis: the poisoned rot for everyone's blades (enemies only).
	# ADDITIVE — the counter is percentage POINTS (35).
	if not strike_target.is_hero and strike_target.has_status("poison"):
		var nec_h := _living_hero_with("necrosis")
		if nec_h != null:
			raw *= 1.0 + 0.01 * nec_h.necrosis
	return raw


# The cast's spends and the attacker's engines: Empower to Blood Frenzy (between Overpower and Debt of Iron).
func _blow_spends(attacker: BattleUnit, strike_target: BattleUnit, raw: float, exhort_mult: float,
		opening_mult: float, hf_clarity_mult: float, hf_profligate_mult: float, inferno_turns: int) -> float:
	if attacker.has_status("empower"):
		raw *= 1.25
	# BATCH BQ — EXHORTATION. The multiplier was read and SPENT once,
	# above the strike loop, so a multi-hit ability is ONE attack rather
	# than three — which is what the card says and what a per-strike
	# consumption would quietly make false.
	raw *= exhort_mult
	# BATCH GO — Pounce's opening (the Skirmisher's until KB), read and spent above the loop
	# for Exhortation's reason.
	raw *= opening_mult
	# BATCH HF — CLARITY AND PROFLIGATE, both decided at the spend line
	# above the loop (a spell is a cast with a Mana price; Clarity's "at
	# full Mana" is the bar BEFORE that price came off) and read here per
	# strike, so a volley's every missile carries them. They compose: a
	# Profligate Mage full enough to cast a spell at full Mana gets both.
	raw *= hf_clarity_mult * hf_profligate_mult
	# BATCH HF — GRUDGE: +40% against the last enemy whose blow reached
	# him, -20% against every other. **WITH NO GRUDGE THERE IS NO PENALTY**
	# (the brief's ruling): until an enemy's blow reaches him, and again
	# once that enemy falls, `grudge_foe` is null and neither term applies.
	# The foe is set at the blow-met line below, the door Opening and
	# Momentum already read "an enemy struck him" off.
	if attacker.is_hero and attacker.grudge_foe != null:
		if not is_instance_valid(attacker.grudge_foe) or attacker.grudge_foe.dead:
			attacker.grudge_foe = null
		elif strike_target == attacker.grudge_foe:
			raw *= 1.0 + attacker.rune_grudge_struck
		else:
			raw *= 1.0 + attacker.rune_grudge_rest
	# Overburn: the Pyromancer feeds on every TURN of fire still
	# standing on the enemy team, capped at +40% (see _overburn_mult).
	raw *= _overburn_mult(attacker, inferno_turns)
	# ASH LUNG (Inferno row 7 — BATCH BS §3), the DEALT half. It paid a
	# flat 15% while the drain outran his regen; there is no drain, so it
	# reads the BOARD instead — 4% per burning enemy, both ways,
	# UNCAPPED. The TAKEN half is the mirror of this line in the
	# strike-target block below, and the two must move together: a node
	# that scaled only one way would be half a node.
	if attacker.ash_lung_pct > 0:
		var al_n := _burning_foe_count()
		if al_n > 0:
			raw *= 1.0 + 0.01 * attacker.ash_lung_pct * al_n
	# Seeding Embers: a burning death fuels the next swing.
	if attacker.has_status("seeding"):
		raw *= 1.0 + attacker.status_power("seeding") / 100.0
	# Scorched Earth: enemies wrapped in flame swing 5%/rank softer.
	if not attacker.is_hero and attacker.has_status("burn"):
		var sc_r := _max_hero_rank("scorched_ranks")
		if sc_r > 0:
			raw *= 1.0 - 0.05 * sc_r
	if attacker.has_status("cripple"):
		raw *= 0.75
	# BATCH LP §5 — BLOOD LOSS: a body bled white by a bleedout deals less while it lasts, at Cripple's line.
	if attacker.has_status("blood_loss"):
		raw *= 1.0 - BLOOD_LOSS_CUT
	# BATCH HF — GOADING ROAR: an enemy his taunt holds deals 25% less
	# damage while the taunt lasts and he stands (since KN a Blood in the Water body's too, which the
	# taunt does not pull: the cut has always read the taunt, never the pull). The taunt is `mocked`, and its power
	# is the hero it binds to (100 and up is a companion's roar, never his),
	# so the bind is read the way the enemy's own target pick reads it; a
	# taunt on a fallen Warrior binds nobody and cuts nothing. It sits at
	# Cripple's line, which is where this game says an enemy "deals less",
	# and it books what it spared to him, as Chilled's cut books to its own.
	if not attacker.is_hero and attacker.has_status("mocked"):
		var gr_i := attacker.status_power("mocked")
		if gr_i >= 0 and gr_i < heroes.size() and not heroes[gr_i].dead \
				and heroes[gr_i].rune_goading_roar > 0.0:
			var gr_was := raw
			raw *= 1.0 - heroes[gr_i].rune_goading_roar
			if strike_target.is_hero:
				_prev(heroes[gr_i], gr_was - raw)
	# BATCH CT §5: the Cursed Visage's hex. MULTIPLICATIVE with Cripple
	# rather than replacing it — they are separate statuses from separate
	# sources and both are on the board at once often enough (the Visage
	# hits everything; Cripple is aimed), so stacking is the only reading
	# that does not make one of them silently free.
	if attacker.has_status("hexed"):
		raw *= 0.85
	# Chilled x3: frozen muscles swing 15% softer. Hungering Cold
	# (talent) deepens the malus per stack.
	var atk_chill := attacker.status_stacks("chilled")
	var pv_chill := raw
	if atk_chill >= 3:
		raw *= 0.85
	if atk_chill > 0:
		raw *= 1.0 - 0.01 * _max_hero_rank("hungering_ranks",
			"rune_hungering_ranks") * atk_chill
	if not attacker.is_hero and strike_target.is_hero and pv_chill > raw:
		_prev(_living_hero_passive("permafrost"), pv_chill - raw)
	# Frost Ward — NO NODE AND NO RUNE writes this (Batch AS): kept and
	# gated rather than deleted, the AR vault pattern.
	if not attacker.is_hero and atk_chill > 0 \
			and strike_target.frost_ward_ranks > 0:
		var pv_was := raw
		raw *= 1.0 - 0.04 * strike_target.frost_ward_ranks
		_prev(strike_target, pv_was - raw)
	# Blood Frenzy v2: +2% (plus Unstoppable) per 5% missing, never
	# below the ratcheting floor (half this battle's peak bonus) —
	# the unit-side helper ratchets and returns in one motion.
	if attacker.has_engine("bloodrage"):
		raw *= 1.0 + attacker.frenzy_bonus()
	# BATCH CI — UNSLAKED lives INSIDE the helper above (`frenzy_bonus`, unit.gd)
	# rather than out here, which is what makes this site — and every other site
	# that reads the bonus — answer it for free. A card that branched HERE would
	# have been true of one read of the passive and false of all the others.
	# **BATCH HZ §2 TOOK BOIL OVER'S PER-POINT TERM OUT**: the card is a Rage dump,
	# priced at the raw-damage line off the bar it poured out, and the multiplier
	# one line above reaches it as it reaches every strike — with the dump's own
	# spend already booked to the band at the price line.
	return raw


# The buffs, the stance and the marks, then the target's mitigation: Bloodwake to the rework's incoming cuts (between
# Debt of Iron and Rootbound, which an arm cuts at `_rootbound_precut`).
func _blow_guard(attacker: BattleUnit, ab: Ability, strike_target: BattleUnit, raw: float,
		dmg_type: String) -> float:
	# ---- BATCH BM §2: three row-8 damage reads, one line each ----
	# BLOODWAKE (Berserker, Warpath row 8): the lane fills the tank for
	# seven rows and nothing has ever paid for HOLDING it. Now it does,
	# which is the lane's first real argument against spending.
	if attacker.bloodwake > 0 and attacker.resource > 0:
		raw *= 1.0 + 0.01 * floor(
			attacker.resource / float(attacker.bloodwake))
	# SEA OF FLAME (Pyromancer, Kindling row 8): pays for HOW MUCH of
	# the field is lit rather than for lighting it.
	if attacker.sea_of_flame > 0 and dmg_type == "fire":
		var lit := 0
		for e in enemies:
			if not e.dead and e.has_status("burn"):
				lit += 1
		raw *= 1.0 + 0.01 * attacker.sea_of_flame * lit
	# CONTINUOUS AIM (Sharpshooter, Precision row 8): the conversion
	# point stops being a threshold — every point of Focus pays,
	# whether it is above or below the split.
	if attacker.continuous_aim > 0 and attacker.second_resource > 0:
		raw *= 1.0 + 0.001 * attacker.continuous_aim \
			* attacker.second_resource
	# Enraged (talent): stacks from dropping below half HP.
	if attacker.enraged_stacks > 0 and attacker.enraged_ranks > 0:
		raw *= 1.0 + 0.12 * attacker.enraged_ranks * attacker.enraged_stacks
	# Battle Shout: fury fed by the enemy party's open wounds (at cast).
	if attacker.has_status("battle_shout"):
		raw *= 1.0 + attacker.status_power("battle_shout") / 100.0
	# BATCH BR — WARCRY RIDES THE SAME READ, one line below the ability it
	# is priced against. ONE implementation of "this unit deals N% more
	# damage", read off the status's power, so the chip and the
	# arithmetic cannot disagree — and so the class card and the spec
	# card compose additively rather than one silently winning.
	if attacker.has_status("warcry"):
		raw *= 1.0 + attacker.status_power("warcry") / 100.0
	# BATCH DS — BRING IT DOWN rides the same read, for the same reason
	# and one line below it. The number was snapshot off the deepest
	# bond's Loyalty at the cast and stamped on every hero, so this line
	# does not know or care that a beast is what paid for it — which is
	# what lets an 8-of-8 companion engine pay the OTHER THREE HEROES
	# without a single one of them reading Loyalty.
	if attacker.has_status("bring_it_down"):
		raw *= 1.0 + attacker.status_power("bring_it_down") / 100.0
	# BATCH DR §4 — WHEELING CUT's DEFENSIVE arrival, the other half of
	# the same principle: he lands AGGRESSIVE, so that branch hands him
	# offence. Same block as Warcry, so it composes with every other
	# multiplier here exactly as a player would expect and needs no read
	# site of its own.
	if attacker.has_status("wheeling_edge"):
		raw *= 1.0 + WHEELING_EDGE_PCT / 100.0
	# BATCH CB — RESONANT FIELD (Arcanist draft, tranche 3) RIDES THE SAME
	# READ, and it is the FOURTH user of the one implementation of "this
	# unit deals N% more damage" — so it composes ADDITIVELY with Battle
	# Shout, Warcry and Reckless Abandon rather than one of them silently
	# winning.
	#
	# IT IS THE ONE OF THE FOUR THAT READS ITS NUMBER OFF SOMEBODY ELSE,
	# AND IT READS IT LIVE. The status deliberately carries NO power (Null
	# Field's rule): the share is HALF the Arcanist's CURRENT Resonance
	# bonus, resolved through the `src_name` the field stamped, so a field
	# opened at 4 stacks really does deepen as he keeps casting. Stamping
	# the value at cast time would freeze it and delete the whole axis —
	# and it would read exactly like the card working.
	#
	# THE ARCANIST HIMSELF IS NEVER IN THIS BRANCH: the cast excludes him
	# from the status, because he already deals the FULL bonus and handing
	# him half of it again would turn a card sold on SHARING the curve into
	# a self-multiplier on it.
	if attacker.has_status("resonant_field"):
		var rf_src := _resonant_field_source(attacker)
		if rf_src != null:
			raw *= 1.0 + rf_src.resonance_dmg_bonus() * RESONANT_FIELD_SHARE
	# BATCH BW — RECKLESS ABANDON RIDES THE SAME READ, two lines below
	# the two cards it is priced against. THE THIRD USER of the one
	# implementation of "this unit deals N% more damage" — the power is
	# fixed at the cast (it is a record of Rage actually SPENT, not a
	# live read of a bar he has since refilled), so it belongs here
	# rather than anywhere that recomputes.
	if attacker.has_status("reckless_abandon"):
		raw *= 1.0 + attacker.status_power("reckless_abandon") / 100.0
	# BATCH CH — LAST HOWL RIDES THE SAME READ, and it is the FIFTH
	# user of the one implementation of "this unit deals N% more damage",
	# so it composes ADDITIVELY with the four above rather than one of
	# them silently winning.
	#
	# IT IS THE ONE OF THE FIVE THAT READS A FIELD RATHER THAN A STATUS
	# POWER, AND THAT IS FORCED BY WHAT IT IS: the buff ACCUMULATES across
	# every companion that falls, so its value is written after the status
	# is applied and often several times over. A status power is a number
	# stamped once at the cast; this is a running total, which is why
	# `last_howl_dmg` is a SECOND field rather than a second meaning loaded
	# onto the arming one (AW's two-magnitudes-two-fields rule).
	#
	# IT IS A STRIKE-DAMAGE BUFF ON THE HUNTER, NOT ON THE PACK: a beast's
	# blows go through `_companion_hit`, which never reads this block, so
	# the companions are correctly untouched. The card says strike damage
	# and means his.
	if attacker.last_howl_dmg > 0:
		raw *= 1.0 + attacker.last_howl_dmg / 100.0
	# Blood Price: strength bought with his own blood.
	if attacker.has_status("blood_price"):
		raw *= 1.25
	# Deathwish: nothing left to lose below 35% health.
	if attacker.deathwish_ranks > 0 and attacker.hp < attacker.max_hp * 0.35:
		raw *= 1.0 + 0.25 * attacker.deathwish_ranks
	# Undying Rage: the refusal burns while he rides below a quarter.
	if attacker.undying_rage > 0 and not attacker.undying_rage_used \
			and attacker.hp < attacker.max_hp * 0.25:
		raw *= 1.5
	# Grudge: the damage the Warden does keep is aimed at whoever
	# he is holding — +25%/rank against targets HIS taunt binds.
	# The Rune of Grudges keeps its own advertised +6% in a SEPARATE
	# term (Batch AL): it used to add a rank to this counter, and
	# re-pricing the node from 6% to 25% would have quadrupled the
	# rune's number without anyone touching the rune.
	var grudge_cut := 0.25 * attacker.grudge_ranks \
		+ attacker.rune_grudge_bonus
	if grudge_cut > 0.0 and strike_target.has_status("mocked") \
			and strike_target.status_power("mocked") == heroes.find(attacker):
		raw *= 1.0 + grudge_cut
		_log("   → Talent: Grudge — +%d%% against his taunted mark" % \
			int(round(grudge_cut * 100.0)), "#b0a8e0")
	# Rune of the Reaper (rune_execute_bonus, its only read site):
	# wounded prey — targets below 35% health — takes extra.
	if attacker.rune_execute_bonus > 0.0 \
			and strike_target.hp < strike_target.max_hp * 0.35:
		raw *= 1.0 + attacker.rune_execute_bonus
		_log("   → Rune: the Reaper takes the wounded (+%d%%)" % int(round(
			attacker.rune_execute_bonus * 100)), "#b0a8e0")
	# Seasoned Fighter: the chosen stance decides the blade's weight —
	# Aggressive presses (talent-deepened), Defensive pulls the cut.
	if attacker.has_engine("seasoned"):
		# BATCH CI — FORMLESS AND DISCIPLINE BOTH LAND ON THE PASSIVE'S OWN
		# READ SITE rather than at a third site of their own, so neither can
		# drift from the thing it is quoting. FORMLESS holds BOTH stances'
		# upsides and NEITHER downside, so it REPLACES the branch; its recoil
		# is the exact pair of downsides it refused. DISCIPLINE deepens
		# whichever UPSIDE he is actually receiving — never a downside, which
		# is what "strengthens that stance's effect" means — and it composes
		# ADDITIVELY with the node that already deepens the same term.
		var sf_disc := 0.01 * _discipline_bonus(attacker)
		if attacker.has_status("formless"):
			raw *= FORMLESS_DEALT + sf_disc
		elif attacker.has_status("formless_recoil"):
			raw *= FORMLESS_RECOIL_DEALT
		elif attacker.stance == "aggressive":
			# BATCH FK — TWO RUNES LAND ON THIS LINE AND NEITHER ADDS A
			# SITE. **THE WHETSTONE** multiplies the idle
			# `rune_seasoned_off_bonus` by the turns he has held the
			# guard: at zero turns the term reads EXACTLY what a flat
			# writer would give, so re-pointing that field costs nothing
			# to anything that ever wrote it flat. **THE NAKED BLADE**
			# doubles the STANCE's own upside and leaves the talent terms
			# alone — it is written as a delta from 1.0 rather than as a
			# second literal so the doubling and the base cannot drift.
			# BATCH HL §3 — the upside is `SEASONED_AGG_DEALT`, 0.30 by
			# ruling (0.15 until HL).
			var sf_off := BattleUnit.SEASONED_AGG_DEALT \
				* (2.0 if attacker.rune_naked_blade > 0 else 1.0)
			raw *= 1.0 + sf_off + attacker.seasoned_off_bonus \
				+ attacker.rune_seasoned_off_bonus \
					* (1 + attacker.whetstone_turns) + sf_disc
		else:
			# The defensive DOWNSIDE, a bare literal with no bonus term
			# — and the Naked Blade doubles it anyway, which is the
			# whole TRADEOFF. Written as a delta for the reason above.
			raw *= 1.0 - 0.10 * (2.0 if attacker.rune_naked_blade > 0 else 1.0)
	# Overwhelm: every wound on the target is leverage (+8%/rank per
	# debuff — the curated DEBUFF_IDS count, Broken excluded).
	if attacker.overwhelm_ranks > 0:
		var ow_n := _status_count(strike_target)
		if ow_n > 0:
			var ow_pct := 8 * attacker.overwhelm_ranks * ow_n
			raw *= 1.0 + 0.01 * ow_pct
			_log("   → Talent: Overwhelm — +%d%% (%d debuffs)" % [
				ow_pct, ow_n], "#b0a8e0")
	# Pivot: the pivot's momentum rides the next cut.
	if attacker.has_status("tempo"):
		raw *= 1.0 + attacker.status_power("tempo") / 100.0
	# Punishment: the narrow, big half of the Broken window — all of
	# it through Overpower.
	if strike_target.broken and attacker.punishment_ranks > 0 \
			and ab.display_name == "Overpower":
		raw *= 1.0 + 0.60 * attacker.punishment_ranks
		_log("   → Talent: Punishment — Overpower +%d%% vs Broken" % (
			60 * attacker.punishment_ranks), "#b0a8e0")
	# Off Balance: the broad half — the whole kit, but smaller. The
	# two stopped being an exclusive pair in Batch AK (different
	# rows), so with Punishment ALSO taken this widens what counts
	# as a window instead of stacking a second number onto Broken:
	# Exposed and Crippled targets pay out too.
	if attacker.off_balance_ranks > 0:
		var ob_word := ""
		if strike_target.broken:
			ob_word = "Broken"
		elif attacker.off_balance_wide > 0:
			if strike_target.has_status("exposed"):
				ob_word = "Exposed"
			elif strike_target.has_status("cripple"):
				ob_word = "Crippled"
		if ob_word != "":
			raw *= 1.0 + 0.20 * attacker.off_balance_ranks
			_log("   → Talent: Off Balance — +%d%% vs %s" % [
				20 * attacker.off_balance_ranks, ob_word], "#b0a8e0")
	# Pack Bond (Canis): the hunter runs down wounded prey — +15%
	# damage per enemy under 35% health, scaled by the bond tier.
	if attacker.is_hero and attacker.has_engine("pack"):
		var bm_canis := _bond_mult(attacker, "canis")
		if bm_canis > 0.0:
			var bm_wounded := enemies.filter(func(en): return not en.dead and en.hp < en.max_hp * 0.35).size()
			if bm_wounded > 0:
				raw *= 1.0 + 0.15 * bm_canis * bm_wounded
		# The hunt's other fires: Primal Surge, Vengeance, the lone
		# hunter's focus, and the marked prey.
		if attacker.has_status("primal_surge"):
			raw *= 1.10
		if attacker.has_status("vengeance"):
			raw *= 1.0 + 0.01 * attacker.vengeance_dmg
		if attacker.lone_hunter > 0 and _beasts(attacker).is_empty():
			raw *= 1.0 + 0.01 * attacker.lone_hunter_dmg
		if strike_target.has_status("hunt_mark") \
				and strike_target.status_power("hunt_mark") == heroes.find(attacker):
			raw *= 1.25
	# BATCH BR — HUNTER'S MARK. THE PARTY-WIDE ONE, and it sits OUTSIDE
	# the `passive_id == "pack"` block above on purpose: the Beastmaster's
	# `hunt_mark` stamps the marking hunter's index and pays HIM and his
	# beast alone, and this mark carries no owner at all — EVERY hero and
	# EVERY beast reads it, which is the entire distinction between the
	# two cards.
	#
	# IT IS `_party_mark_mult` RATHER THAN A LITERAL BECAUSE A BEAST DOES
	# NOT COME THROUGH HERE. `_companion_hit` is its own damage path and
	# calls the same function — checked at the site rather than assumed
	# from `comp.is_hero`, which is true of a companion and would have
	# made "every beast reads it" look covered while it was not.
	if attacker.is_hero:
		raw *= _party_mark_mult(strike_target)
		# BATCH GO — QUARRY, beside the Hunter's Mark and for its reason: an
		# ownerless read of the mark on the target, called from
		# `_companion_hit` too, so a beast's blow is paid as a hero's is.
		raw *= _quarry_mult(strike_target)
		# THE STRANGER'S THREAD — an event's damage against elites (`_fm_against_mult`, battle.gd).
		raw *= _fm_against_mult(attacker, strike_target)
	# BATCH FT — CHANNEL'S PAYOUT SITS IN THIS SUM AND NOWHERE ELSE.
	# `dmg_bonus` is the ONE general damage multiplier in the game and
	# this is its one read site, so a class core paying "spell damage"
	# has exactly one honest place to land. `channel_bonus` returns 0.0
	# for every hero in the game today (`channel_active` is false for
	# all of them and nothing sets it) and takes `dmg_type` only so
	# the *not physical* ruling has somewhere to live — the BUILD half
	# in `note_resource_spent` still cannot see the ability at all.
	# BATCH GO — SAVAGE ASSAULT'S PAYOUT JOINS THE SAME SUM, for Channel's
	# reason: "a percentage of damage dealt" has one honest place to land.
	# It is ADDED to the other terms, so it compounds with none of them. A crest rune that pays damage writes
	# `dmg_bonus` itself (Dirge, Dead Air, Communion since JH §1), so it lands here with no term of its own.
	raw *= 1.0 + attacker.dmg_bonus + attacker.channel_bonus(dmg_type) \
		+ attacker.reaver_bonus() \
		+ float(attacker.type_dmg_bonus.get(dmg_type, 0.0))
	# RUNAWAY RESONANCE, CLAUSE 2 (target side): the same compounding
	# curve at half the step, and NOTHING SOFTENS IT — Arcane Ward is
	# gone and Singularity no longer caps it. That is the whole bargain:
	# at five stacks he is WEAKER than he used to be, and by twelve he
	# has roughly doubled while taking +59%.
	if strike_target.second_resource_name == "Resonance":
		raw *= _resonance_taken_mult(strike_target)
		# BATCH BO §5 — NULL FIELD, and it reads the CURRENT stack
		# count at the moment of the hit rather than a number stamped
		# at cast time. That is the ability's whole axis: worthless at
		# 2 stacks, enormous at 12, and it deepens for as long as he
		# keeps casting while it holds. The floor at 5% of the incoming
		# hit is a guard, not a magnitude — twenty stacks would
		# otherwise cross zero and start healing him, which is exactly
		# the trap BOND_MITIGATION_MAX exists for on the other side of
		# the file.
		if strike_target.has_status("null_field"):
			var nf_cut := minf(NULL_FIELD_PCT_PER_STACK * strike_target.second_resource, 0.95)
			var nf_saved := raw * nf_cut
			raw -= nf_saved
			_prev(strike_target, nf_saved)
	# Savage Presence (Ursus): the bear stands between the hunter and
	# harm — 10% less damage taken, scaled by the bond curve. THE
	# CLAMP IS LOAD-BEARING under Batch AY's uncapped Loyalty: without
	# it the multiplier crosses zero and enemy attacks start HEALING
	# him (see BOND_MITIGATION_MAX).
	if strike_target.is_hero and strike_target.has_engine("pack"):
		var sp_ursus := _bond_mult(strike_target, "ursus")
		if sp_ursus > 0.0:
			var pv_was := raw
			raw *= 1.0 - minf(SAVAGE_MITIGATION_STEP * sp_ursus,
				BOND_MITIGATION_MAX)
			_prev(strike_target, pv_was - raw)
	# BATCH BP — EYE OF THE STORM. He took the whole field onto himself,
	# and the more of it he took the better he weathers it: 8% off per
	# enemy ACTUALLY taunted, stamped as the status's power at cast. It
	# reads the number TAUNTED rather than the number alive, so an enemy
	# that shrugged the taunt never pays him for cover it did not give —
	# and it is bounded by MAX_FIELD (six bodies) rather than by a cap of
	# its own, which is why nothing here can go stale when the field does.
	if strike_target.has_status("eye_storm"):
		var es_was := raw
		raw *= 1.0 - minf(
			strike_target.status_power("eye_storm") / 100.0, 0.95)
		if strike_target.is_hero:
			_prev(strike_target, es_was - raw)
	# BATCH BQ — UNBURDEN's tail. A flat cut (UNBURDEN_CUT) while it holds, booked to
	# the prevented ledger like every other instrumented mitigation and
	# CREDITED TO THE CLERIC WHO CAST IT rather than to the ally wearing
	# it — Batch W's rule (a barrier's absorbs credit its caster, an
	# Interpose charge credits the granting Warden). `_apply_status`
	# stamps `src_name` at the cast, so the credit survives the caster
	# dying and needs no second bookkeeping.
	if strike_target.has_status("unburdened"):
		var ub_was := raw
		raw *= 1.0 - UNBURDEN_CUT
		if strike_target.is_hero:
			_prev(String(strike_target.get_status("unburdened").get(
				"src_name", "")), ub_was - raw)
	# ---------- BATCH BS §3: THE INFERNO LANE, WHICH IS DEFENCE NOW ----------
	# Four of the eight nodes land here, in row order, and they are FOUR
	# DIFFERENT KINDS of mitigation on purpose — flat, retaliatory,
	# scaling-with-the-board, and converting. Each books to `_prev` like
	# every other instrumented reduction, and each is credited to HIM,
	# because every one of them is his own fire keeping him alive.
	# EMBER SHROUD (row 1): flat, on from turn one, gated on ANY enemy
	# burning — the lane's opening statement and the only one of the four
	# that does not scale.
	if strike_target.ember_shroud > 0 and _burning_foe_count() > 0:
		var es_was := raw
		raw *= 1.0 - 0.01 * strike_target.ember_shroud
		if strike_target.is_hero:
			_prev(strike_target, es_was - raw)
	# IMMOLATE (row 4): the re-specced ability's mitigation half. Its
	# retaliation half — whoever strikes him is set Burning — is in the
	# post-strike block, and the two point the same way: the blow is
	# softened AND the attacker walks away alight.
	if strike_target.has_status("immolate"):
		var im_was := raw
		raw *= 1.0 - IMMOLATE_CUT
		if strike_target.is_hero:
			_prev(strike_target, im_was - raw)
	# ASH LUNG (row 7), the TAKEN half — the mirror of the dealt half in
	# the attacker block above. Uncapped, 4% a burning enemy.
	if strike_target.ash_lung_pct > 0:
		var alt_n := _burning_foe_count()
		if alt_n > 0:
			var alt_was := raw
			raw *= maxf(1.0 - 0.01 * strike_target.ash_lung_pct * alt_n, 0.0)
			if strike_target.is_hero:
				_prev(strike_target, alt_was - raw)
	# FORGE BODY (row 8): the row-8 shape BM specified — it READS the
	# accumulated quantity the lane spent seven rows building (burn TURNS
	# on the field, not burning bodies) and CONVERTS it into offence.
	# THE DIFFERENCE BETWEEN THE TWO QUANTITIES IS THE NODE: four enemies
	# at four turns each is 16, and Firestorm alone puts 12-16 on the
	# board in one cast, so the 50% cap needs about fifty burn-turns and
	# will rarely be reached.
	if strike_target.forge_body_pct > 0:
		var fb_turns := _total_burn_turns()
		if fb_turns > 0:
			var fb_was := raw
			raw *= 1.0 - minf(
				0.01 * strike_target.forge_body_pct * fb_turns,
				FORGE_BODY_CAP)
			var fb_stopped := fb_was - raw
			if strike_target.is_hero:
				_prev(strike_target, fb_stopped)
				_forge_body_throw(strike_target, fb_stopped)
	# BATCH BR — IRONCLAD's damage half (the ability, renamed from Iron
	# Will at CK §2 — the WARDEN TALENT of that name is a different
	# mitigation, forty lines below). A flat 15% while it holds,
	# booked to the prevented ledger like every other instrumented
	# mitigation and credited to HIM, because it is his own card on
	# himself. The status-refusal half lives in `_apply_status` and the
	# Break half in `unit.take_hit`; three sites, one status, and each
	# says where the other two are.
	if strike_target.has_status("ironclad"):
		var iw_was := raw
		raw *= 1.0 - IRONCLAD_CUT_PCT / 100.0
		if strike_target.is_hero:
			_prev(strike_target, iw_was - raw)
	# BATCH DR §4 — WHEELING CUT's AGGRESSIVE arrival. He lands in the
	# DEFENSIVE guard, so the branch hands him defence: BP's
	# arriving-stance principle, read at the same site every other
	# instrumented mitigation is and booked to the prevented ledger the
	# same way. It stacks MULTIPLICATIVELY with SEASONED FIGHTER's own
	# Defensive cut rather than adding into it — two separate windows,
	# and the passive's read site is untouched.
	if strike_target.has_status("wheeling_guard"):
		var wg_was := raw
		raw *= 1.0 - WHEELING_GUARD_PCT / 100.0
		if strike_target.is_hero:
			_prev(strike_target, wg_was - raw)
	# BATCH BT — HOARFROST ARMOR's mitigation half. Its RETALIATION half
	# — whoever strikes him gains 2 stacks of Chilled — is in the
	# post-strike block beside Immolate's ignite, and the two point the
	# same way: the blow is softened AND the attacker walks away colder.
	# Booked to the prevented ledger and credited to HIM, like every
	# other instrumented mitigation, because it is his own card on
	# himself.
	if strike_target.has_status("rimeguard"):
		var hf_was := raw
		raw *= 1.0 - HOARFROST_CUT
		if strike_target.is_hero:
			_prev(strike_target, hf_was - raw)
	# BATCH DS — DUG IN (Sharpshooter draft). THE CUT IS READ LIVE OFF
	# THE FOCUS STANDING AT THIS BLOW, which is the entire card: it is
	# not a number the cast chose, it is the meter he has actually
	# built, so it rises as he commits to one mark and FALLS TO NOTHING
	# the moment a switch clears it. The spec's existing cost made real
	# rather than a second one bolted on.
	#
	# `second_resource` IS THE FOCUS METER and it is read through the
	# same guard every other Focus reader uses — the resource NAME —
	# so a non-Sharpshooter who somehow wore the chip cuts nothing
	# rather than reading a foreign meter as Focus.
	if strike_target.has_status("dug_in") \
			and strike_target.second_resource_name == "Focus":
		var di_pct: int = mini(
			strike_target.second_resource / DUG_IN_DIVISOR,
			strike_target.status_power("dug_in"))
		if di_pct > 0:
			var di_was := raw
			raw *= 1.0 - di_pct / 100.0
			if strike_target.is_hero:
				_prev(strike_target, di_was - raw)
	# BATCH DS — THICK HIDE (Survivalist draft). Read off the DIFFERENT
	# afflictions standing on WHOEVER IS SWINGING, through the same
	# `_status_count` the Trapper's own breadth uses — the first card in
	# the game that reads that measurement on the way IN. STALKING HORSE
	# is what fills it: that card puts a different affliction on every
	# attacker in turn, so the two compound by construction.
	#
	# THE RATE RIDES THE STATUS AND THE CAP IS THE CONSTANT, which is
	# the mirror of Dug In directly above — there the perfect raises the
	# ceiling, here it reaches the same ceiling on a narrower board.
	if strike_target.has_status("thick_hide") and attacker != null:
		var th_pct: int = mini(
			_status_count(attacker) * strike_target.status_power("thick_hide"),
			THICK_HIDE_CAP)
		if th_pct > 0:
			var th_was := raw
			raw *= 1.0 - th_pct / 100.0
			if strike_target.is_hero:
				_prev(strike_target, th_was - raw)
	# Stabilized: grounded resonance blunts incoming blows.
	if strike_target.has_status("stabilized"):
		var pv_was := raw
		raw *= 1.0 - strike_target.status_power("stabilized") / 100.0
		if strike_target.is_hero:
			_prev(strike_target, pv_was - raw)
	# Consecrated Ground: holy footing blunts the blow.
	if strike_target.has_status("cons_ground"):
		var pv_was := raw
		raw *= 0.85
		if strike_target.is_hero:
			_devout_prev(_living_devout(), pv_was - raw, "ground")
	# Conviction: each Faith stack turns the blade — 2% a stack, raised
	# to 4% by Apostle and 6% by both it and Fervor (the multiplier is
	# a SUM, Batch BI §1) — while the Devout stands. It still books to
	# HIM (`_devout_prev`), which is why the capstone can raise his
	# prevented/battle without moving his `d+h+p%` share much: the
	# damage half lands on his allies and raises the denominator instead.
	# BATCH BI §1 — THE SECOND SITE THAT READS THE PEAK. Same rule as the
	# damage term above: `faith_peak` never falls inside a battle, so the
	# mitigation a release paid for survives the release.
	if strike_target.is_hero and _faith_paid_peak(strike_target) > 0:
		var fp_dv := _living_devout()
		if fp_dv != null:
			var pv_was := raw
			raw *= 1.0 - 0.01 * FAITH_MITIGATION_PCT \
				* _faith_stack_mult(fp_dv, strike_target) * _faith_paid_peak(strike_target)
			_devout_prev(fp_dv, pv_was - raw, "stacks")
	# Iron Will: adversity hardens the Warden — 12%/rank less damage
	# taken per debuff on him (the chip tracks the live total; the
	# floor is a sanity clamp for absurd debuff piles).
	if strike_target.iron_will_ranks > 0:
		var iw_n := strike_target.count_debuffs()
		if iw_n > 0:
			var iw_pct := 12 * strike_target.iron_will_ranks * iw_n
			var pv_was := raw
			raw *= maxf(1.0 - 0.01 * iw_pct, 0.1)
			_prev(strike_target, pv_was - raw)
			_log("   → Talent: Iron Will — -%d%% (%d debuffs)" % [
				int(round(100.0 * (pv_was - raw) / pv_was)) if pv_was > 0.0 else iw_pct,
				iw_n], "#b0a8e0")
	# Shared Vigil (WARDEN, Banner row 6): the line holds while he
	# stands tall — allies take less while he is above half health.
	# NAME COLLISION, FLAGGED NOT SILENT: Batch AV gave the Holy
	# Cleric a Vigil row-5 node of the SAME NAME and the opposite
	# trigger (below, holy_vigil_pct). They are separate counters on
	# separate specs and stack cleanly; only the label is shared, and
	# renaming one is the designer's call, not the batch's.
	# The Rune of the Standard carries its own advertised 3% in a
	# SEPARATE term (Batch AL, same reason as Grudge above), so the
	# search cannot use _living_hero_with — that helper reads its
	# field as an int, and a rune-only Warden would be invisible to
	# it. Scanned here so EITHER half finds him.
	if strike_target.is_hero and not strike_target.is_companion:
		var sv_w: BattleUnit = null
		for sv_h in heroes:
			if not sv_h.dead and not sv_h.is_companion \
					and (sv_h.shared_vigil_ranks > 0
					or sv_h.rune_vigil_bonus > 0.0):
				sv_w = sv_h
				break
		if sv_w != null and sv_w != strike_target \
				and sv_w.hp > sv_w.max_hp * 0.5:
			var sv_cut := 0.12 * sv_w.shared_vigil_ranks \
				+ sv_w.rune_vigil_bonus
			var pv_was := raw
			raw *= 1.0 - sv_cut
			_prev(sv_w, pv_was - raw)
			_log("   → Talent: Shared Vigil — %s is covered (-%d%%)" % [
				strike_target.unit_name,
				int(round(sv_cut * 100.0))], "#b0a8e0")
	# BATCH EZ §2 — BRACING LINE. The party is paid off the Warden's
	# PITY METER, and the level is 32 — four consecutive unblocked
	# attacks. The meter climbs 8% a miss to a +40% cap so it sits on
	# exactly one of 0, 8, 16, 24, 32 or 40, and 32 is chosen so the
	# pity meter pays out when the pity is real: a level of 24 would be
	# on in most fights and would read as a flat party buff rather than
	# as a reward for a Warden genuinely failing to block.
	#
	# **IT SCANS RATHER THAN CALLING `_living_hero_with`**, for the
	# Standard's exact reason one block up: that helper reads its field
	# as an int off a NAMED counter, and this rune's holder is found by
	# a rune field plus a live meter, which no single counter carries.
	#
	# **IT PAIRS WITH THE STANDING WALL AND THAT IS THE BUILD.** With
	# the wall held a block HALVES the climb instead of clearing it, so
	# a meter that has reached 32 rarely falls back below it — the pair
	# compounds, deliberately, and `docs/reports/EZ.md` §2b measures how
	# often the level holds with and without.
	if strike_target.is_hero and not strike_target.is_companion:
		var bl_w: BattleUnit = null
		for bl_h in heroes:
			if not bl_h.dead and not bl_h.is_companion \
					and bl_h.rune_bracing_line > 0 \
					and bl_h.has_engine("heavy_plating") \
					and int(round(bl_h.plating_bonus * 100.0)) >= BRACING_LINE_LEVEL:
				bl_w = bl_h
				break
		if bl_w != null and bl_w != strike_target:
			var pv_was := raw
			raw *= 1.0 - 0.01 * bl_w.rune_bracing_line
			_prev(bl_w, pv_was - raw)
			_log("   → Bracing Line: %s braces behind the wall (-%d%%)" % [
				strike_target.unit_name, bl_w.rune_bracing_line], "#8c9cc8")
	# HOUR OF NEED (HOLY, Vigil row 5, Batch AV; RENAMED FROM SHARED
	# VIGIL BY BATCH AW §9 — the Warden above had the name first and
	# his trigger fits it, so hers moved. Label only: the counter
	# `holy_vigil_pct` and this read site are unchanged): the party
	# closes ranks while ANYONE is at death's door — the mirror image
	# of the Warden's above. Deliberately NOT gated on the Cleric's own
	# health: she is the one keeping the party out of the window it
	# reads. The struck hero counts as "any hero", so a lone
	# survivor below the line still gets it.
	if strike_target.is_hero and not strike_target.is_companion:
		var hv_c := _living_hero_with("holy_vigil_pct")
		if hv_c != null and _any_hero_below(HOLY_VIGIL_AT):
			var pv_was := raw
			raw *= 1.0 - 0.01 * hv_c.holy_vigil_pct
			_prev(hv_c, pv_was - raw)
			_log("   → Talent: Hour of Need — the heroes close ranks around %s (-%d%%)" % [
				strike_target.unit_name, hv_c.holy_vigil_pct], "#b0a8e0")
	# BATCH BM §2 — COMMUNION OF MERCY (Holy, Mercy row 8). Mercy
	# HELD has only ever paid HER (Heavenly Aura's healing-done
	# term); this converts it into party mitigation, which the meter
	# could never buy. It reads the CURRENT stack count on purpose:
	# unlike Faith, Mercy has no antagonism to worry about — nothing
	# in the lane pays for spending it down.
	if strike_target.is_hero and not strike_target.is_companion:
		var ma_c := _living_hero_with("mercy_aegis")
		if ma_c != null and ma_c.second_resource > 0:
			var ma_was := raw
			raw *= maxf(1.0 - 0.01 * ma_c.mercy_aegis
				* ma_c.second_resource, 0.25)
			_prev(ma_c, ma_was - raw)
	# Ruin: the Old Gods' mark cracks the target open (+2%/stack;
	# Deeper Hex widens every crack to 5%).
	#
	# LEFT UNCAPPED DELIBERATELY (Batch AX §1). Against stacks that no
	# longer clear this is a multiplier on a number with no ceiling —
	# at twenty stacks Deeper Hex is +100% damage taken — and that IS
	# the intended payoff of a long boss fight. It is the first thing
	# to check if a boss row comes back absurd.
	if not strike_target.is_hero and strike_target.has_status("ruin"):
		var ruin_occ := _living_occultist()
		if ruin_occ != null:
			raw *= 1.0 + 0.01 * (2 + ruin_occ.deep_hex_step
				+ ruin_occ.rune_deep_hex_step) \
				* strike_target.status_stacks("ruin")
	# Shielded: the Hollow Crown's Regalia, its ward on itself.
	if strike_target.has_status("shielded"):
		raw *= 0.75
	# BATCH LB — Stand Together: the heroes' Resolve bought it, beside the Regalia's figure.
	if strike_target.has_status("stand_together"):
		raw *= 1.0 - RESOLVE_STAND_CUT
	# BATCH KJ — THE REWORK's INCOMING CUTS, beside Shielded: a Hunkered body, and the recipe's guards (`_kj_in_mult`).
	if attacker.is_hero and not strike_target.is_hero:
		raw *= _kj_in_mult(strike_target)
	return raw


# The rest of the target's side: Exposed to Hypothermia (below Rootbound).
func _blow_ward(attacker: BattleUnit, strike_target: BattleUnit, raw: float, def_perfect: bool) -> float:
	if strike_target.has_status("exposed"):
		raw *= 1.15
	raw *= _payback_mult(attacker, strike_target)  # feat/avenger-core — beside Exposed: the same strikes, the same exceptions
	# High Guard: hardened stance after a parry.
	if strike_target.has_status("high_guard"):
		var pv_was := raw
		raw *= 0.60
		if strike_target.is_hero:
			_prev(strike_target, pv_was - raw)
	# Guardian's Roar: the bear weathers the storm.
	if strike_target.has_status("roar"):
		var pv_was := raw
		raw *= 0.75
		if strike_target.is_hero:
			_prev(strike_target, pv_was - raw)
	# Reckless Fury raises this, Measured Rage lowers it. THE ONE read
	# site for measured_cancels_reckless: taking both nodes has to
	# land on exactly zero, not on the sum of one node's -20% and the
	# other's +15%, so the flag zeroes the term outright rather than
	# adding a third number to it.
	# (The guard here used to be `> 0.0`, which silently ate every
	# negative value — Measured Rage has been inert since Batch AI
	# gave it a payload of its own. Fixed in the batch that
	# re-authors the node.)
	var dtb := strike_target.dmg_taken_bonus
	if strike_target.measured_cancels_reckless > 0:
		dtb = 0.0
	if dtb != 0.0:
		var dtb_was := raw
		raw *= 1.0 + dtb
		if raw < dtb_was and strike_target.is_hero:
			_prev(strike_target, dtb_was - raw)
	# BATCH BW — BERSERK's half of the trade, beside `dmg_taken_bonus`
	# because it is the same kind of term, and NOT folded into it for
	# two reasons. First, `dmg_taken_bonus` is a permanent stat field
	# talents and runes write and this is a 3-turn status. Second, and
	# load-bearing: MEASURED RAGE ZEROES `dtb` OUTRIGHT, and that node
	# cancels RECKLESS FURY specifically — letting it also delete a
	# drafted card's drawback would delete the card, since the 30% IS
	# the payoff (it drives him into Blood Frenzy's band). Two effects
	# sharing one field is how one of them silently stops existing.
	if strike_target.has_status("berserk_risk"):
		raw *= 1.0 + strike_target.status_power("berserk_risk") / 100.0
	# BATCH BW — VENDETTA. The cut is the WARDEN'S and it applies only
	# to the enemy he swore it on, so it is read off the ATTACKER's mark
	# rather than off anything on him: the status sits on the enemy,
	# carries the Warden's name, and pays only when that enemy is the
	# one swinging. A second Warden's duel therefore cannot shelter the
	# first, and the same enemy hitting anybody else pays nothing —
	# which is moot while the taunt holds and correct the moment
	# something (a Cleansing Rite, a Dispel) takes the taunt off.
	if attacker.has_status("vendetta") and strike_target.is_hero:
		var vd_st: Dictionary = attacker.get_status("vendetta")
		if String(vd_st.get("src_name", "")) == strike_target.unit_name:
			var vd_was := raw
			raw *= 1.0 - 0.01 * maxi(attacker.status_power("vendetta"), 0)
			_prev(strike_target, vd_was - raw)
	# Seasoned Fighter: the guard decides what gets through — Defensive
	# turns blows aside (talent-deepened), Aggressive leaves openings.
	# BATCH CI — SPITE. **MITIGATION, NOT HEALING, AND THAT IS THE WHOLE
	# CARD (§1).** Every other answer to a Berserker being low is a heal,
	# and a heal here would fight his own passive: it would take back the
	# missing health Blood Frenzy is paying him for, so the card would
	# cancel itself. This keeps him exactly where he is and makes the band
	# survivable — and it GROWS as he drops, which is the only defensive
	# term in the game that rewards being nearly dead.
	#
	# IT READS MISSING HEALTH LIVE, in the same 5% steps the passive
	# itself counts in, so the two can never disagree about which band he
	# is standing in. The CAP is carried on the status power (30, or 40 on
	# a perfect) rather than as a constant here, because the perfect moves
	# it and a stamped-at-cast reading is what the Alms pattern exists to
	# get right.
	if strike_target.has_status("spite"):
		var sp_missing := int((1.0 - strike_target.hp
			/ float(strike_target.max_hp)) * 100.0 / SPITE_STEP_PCT)
		var sp_cap := maxi(strike_target.status_power("spite"), 0)
		var sp_cut := mini(sp_missing * SPITE_PER_5_MISSING, sp_cap)
		if sp_cut > 0:
			var sp_was := raw
			raw *= 1.0 - 0.01 * sp_cut
			_prev(strike_target, sp_was - raw)
	if strike_target.has_engine("seasoned"):
		var pv_was := raw
		# BATCH CI — the mirror of the offence site above. The `maxf` floors
		# are new and they guard the term THIS batch adds: Discipline caps at
		# 15 points and `seasoned_def_bonus` is a talent on top of it, so a
		# deeply built Swordmaster could otherwise drive the multiplier
		# through zero and turn incoming damage into healing — the sign flip
		# `heal_amount`'s own clamp exists to refuse one door along.
		var sf_disc := 0.01 * _discipline_bonus(strike_target)
		if strike_target.has_status("formless"):
			raw *= maxf(FORMLESS_TAKEN - sf_disc, 0.0)
		elif strike_target.has_status("formless_recoil"):
			raw *= FORMLESS_RECOIL_TAKEN
		elif strike_target.stance == "aggressive":
			# The aggressive DOWNSIDE, the second of the two bare
			# literals, doubled by the Naked Blade for its TRADEOFF.
			raw *= 1.0 + 0.10 * (2.0 if strike_target.rune_naked_blade > 0 else 1.0)
		else:
			# ...and the other UPSIDE doubled with them. The `maxf`
			# floor is CI's and it matters more now, not less: the
			# doubled 0.15 is 0.30 before a single talent term is added.
			var sf_def := 0.15 * (2.0 if strike_target.rune_naked_blade > 0 else 1.0)
			raw *= maxf(1.0 - sf_def - strike_target.seasoned_def_bonus
				- strike_target.rune_seasoned_def_bonus - sf_disc, 0.0)
		if raw < pv_was:
			_prev(strike_target, pv_was - raw)
	# BATCH HL §3 — MERCY IS HELD AS WELL AS SPENT: every stack the Holy holds
	# takes `MERCY_TAKEN_PER_STACK` off a blow that reaches her (ruled, 5%).
	# Among the DEFENDER's own terms, beside the stance's, and read off the
	# bar the engine installs — so no engine, no term. **THE BAR IS CAPPED AT
	# FIVE** (`second_max`, `5 + mercy_cap_bonus`, which nothing writes), so
	# the term tops out at 25%; the floor below is for a cap that grows.
	if strike_target.has_engine("mercy") and strike_target.second_resource_name == "Mercy" \
			and strike_target.second_resource > 0:
		var mc_was := raw
		raw *= maxf(1.0 - MERCY_TAKEN_PER_STACK * strike_target.second_resource, 0.0)
		_prev(strike_target, mc_was - raw)
	# BATCH CM §2 — THE BRACE, HALF ONE OF TWO. It sits among the DEFENDER's
	# own terms, below Vendetta and Seasoned Fighter, and it is applied to
	# `raw` for the same reason the offensive bar's `dmg_mult` is: THE CHECK
	# DOES NOT TOUCH THE BLOCK OR PARRY ROLLS. Those resolved hundreds of
	# lines above and have already written themselves into this number — the
	# brace multiplies what LANDS, exactly as the offensive bar does not
	# touch miss, parry or crit.
	#
	# `_has_defensive_check` IS ASKED AGAIN RATHER THAN CACHED, because an
	# area or scatter attack chose this victim inside the loop, after the bar
	# was pressed. One press covers the ATTACK; whether it pays is decided
	# per strike_target, so a brace can never mitigate a blow landing on
	# somebody who does not qualify.
	if def_perfect and _has_defensive_check(strike_target):
		var db_was := raw
		raw *= DEF_PERFECT_DMG
		_prev(strike_target, db_was - raw)
	# Molten Core: burning attackers bite softer on the Pyromancer.
	if strike_target.molten_ranks > 0 and attacker.has_status("burn"):
		var pv_was := raw
		raw *= 1.0 - 0.02 * strike_target.molten_ranks
		_prev(strike_target, pv_was - raw)
	# GLACIAL HOLD, CLAUSE 3 — THE WINDOW. A held enemy takes +15%
	# damage from a hero's strike, read HERE in the shared door (the strike
	# loop's, and since LI a card's own blow) and nowhere else — a companion's
	# blow, a tick and a trap never see it (HT §3: this said ALL sources; the
	# glossary had it right) — and +30% with Killing Frost. This is the
	# clause that makes his denial a party resource: everyone wants to
	# pile onto the target he is holding.
	if _is_held(strike_target):
		raw *= _hold_window_mult()
	# Hypothermia (talent): the cold opens wounds wider. ADDITIVE — the
	# counter is percentage POINTS per stack.
	if not strike_target.is_hero and strike_target.has_status("chilled"):
		raw *= 1.0 + 0.01 * _max_hero_rank("hypothermia_ranks",
			"rune_hypothermia_ranks") \
			* strike_target.status_stacks("chilled")
	return raw


# The resistance a blow of this school meets, after the piercers. An arm passes the school it reads.
func _blow_resist(attacker: BattleUnit, strike_target: BattleUnit, dmg_type: String) -> float:
	var resist := float(strike_target.resists.get(dmg_type, 0.0))
	# Rune of the White Flame (rune_resist_pierce, its ONLY read site):
	# a POSITIVE resistance is thinned by this fraction. Weaknesses are
	# untouched — the rune never shrinks a vulnerability.
	if attacker.rune_resist_pierce > 0.0 and resist > 0.0:
		resist = maxf(resist * (1.0 - attacker.rune_resist_pierce), 0.0)
		_log("   → Rune: the flame bites through resistance (-%d%% of it)" % \
			int(round(attacker.rune_resist_pierce * 100)), "#b0a8e0")
	# Elemental Weakness: Crushing Blow strips non-physical resists.
	if dmg_type != "physical" and strike_target.has_status("elem_weak"):
		resist -= strike_target.status_power("elem_weak") / 100.0
	return resist


# The armor a blow meets, after the penetration and the two bypasses the attacker carries (Through and Through,
# and the Open Guard Precision Strike's Defensive branch lays).
func _blow_armor(attacker: BattleUnit, ab: Ability, strike_target: BattleUnit) -> float:
	# Armor Penetration: each % negates a % of the target's armor.
	var pen := ab.armor_pierce + attacker.pierce_bonus
	var effective_armor := strike_target.effective_armor() \
		* (1.0 - clampf(pen, 0.0, 1.0))
	# Through and Through ignores armor entirely, as Held Breath's promised shot and a One Shot execution
	# do at the strike loop's own zero.
	# BATCH BP — PRECISION STRIKE'S DEFENSIVE BRANCH joins them, and it
	# BYPASSES rather than PENETRATES on purpose: `pen` above is a
	# fraction OF the target's armor, so a percentage clause would be
	# "+50% of zero" against every unarmoured enemy in the game — a
	# clause that silently does nothing, which is the exact dud AP §3's
	# eligibility rule exists to prevent.
	if attacker.through_and_through > 0 \
			or attacker.has_status("open_guard"):
		effective_armor = 0.0
	return effective_armor


# The general Break terms, after the card's own: Fault Line, Broken Will and the Breaker runes, the brace.
func _blow_bd(attacker: BattleUnit, ab: Ability, strike_target: BattleUnit, pr: int, parried: bool,
		def_perfect: bool) -> int:
	# BATCH CH — FAULT LINE. THE FIRST AND ONLY BREAK LEVER THE HUNTER
	# CLASS HAS, in twelve specs' worth of kit.
	#
	# IT READS `focus_convert()` AND NEVER A LITERAL 100. DEEP FOCUS MOVES
	# THE SPLIT POINT DOWN (floor 1), so a card watching a hardcoded
	# hundred would silently stop agreeing with the passive in exactly the
	# build that paid for the node — Vespers learned the same lesson
	# against `mercy_threshold`, and the mis-write reads as the card merely
	# being weak rather than as a bug.
	#
	# IT IS ADDED WHERE IT IS AMPLIFIABLE, on purpose: it sits ABOVE Broken
	# Will and the Breaker runes, so every existing multiplier on Break
	# answers it — and so does the OCCULTIST's BREAKING DARKNESS, which is
	# the cross-roster reach §2 sells the card on.
	#
	# STRICTLY ABOVE THE LINE, not at it: the conversion point is where
	# crit CHANCE stops paying and MULTIPLIER starts, so "above" is the half
	# of his own meter this card exists to read. A PARRIED blow pays
	# nothing, which is the rule the whole block above already follows.
	if attacker.has_status("fault_line") \
			and attacker.second_resource_name == "Focus" \
			and attacker.second_resource > attacker.focus_convert() \
			and _blow_deals(ab) and not parried:
		var fl_add: int = maxi(attacker.status_power("fault_line"), 0)
		if fl_add > 0:
			pr += fl_add
			_log("   → Fault Line: %d Focus stands above the line — +%d BD" % [
				attacker.second_resource, fl_add], "#e0a050")
	# Broken Will: the Occultist grinds stability down harder.
	if attacker.broken_will_ranks + attacker.rune_broken_will_ranks > 0:
		pr = int(round(pr * (1.0 + 0.01 * (attacker.broken_will_ranks
			+ attacker.rune_broken_will_ranks))))
	# Breaker runes (rune_bd_bonus, its only read site): every blow
	# lands heavier on the meter.
	#
	# **BATCH HE §1 — BARED PLATE'S SHARE IS ITS OWN FIELD, READ HERE AND
	# ASKING HEAVY PLATING (ruled).** It rode `rune_bd_bonus` until HE, a
	# field three RETIRED runes also write — so gating the field would have
	# withheld theirs from a saved run that still holds one. Summed into
	# the same multiplier at the same line, so with the engine slotted the
	# arithmetic is byte for byte what it was; without it Bared Plate sits
	# out (GX) and pays nothing, as its price at the Block roll does not
	# charge (GW §3).
	var bd_rune: float = attacker.rune_bd_bonus
	if attacker.rune_bared_plate_bd > 0.0 \
			and attacker.has_engine("heavy_plating"):
		bd_rune += attacker.rune_bared_plate_bd
	if bd_rune > 0.0 and pr > 0:
		pr = int(round(pr * (1.0 + bd_rune)))
		_log("   → Rune: +%d%% Break damage" % int(round(
			bd_rune * 100)), "#b0a8e0")
	# BATCH CM §2 — THE BRACE, HALF TWO OF TWO. LAST of everything that
	# moves `pr`, so it reduces the Break damage that is actually about to
	# land rather than a figure the attacker's amplifiers then raise back.
	# Multiplication makes the order arithmetically irrelevant; the position
	# is for the reader.
	#
	# IT IS BOOKED THROUGH `_prev_bd` because BF §1's rule is that every line
	# which lowers Break says so, and until that batch exactly one of them
	# did. A defence that measures zero is a defence nobody can tune.
	if def_perfect and pr > 0 and _has_defensive_check(strike_target):
		var bb_was := pr
		pr = int(round(pr * DEF_PERFECT_BD))
		_prev_bd(strike_target, float(bb_was - pr), "def_check")
	return pr


# The Long Watch's spill, once the blow has landed.
func _blow_spill(attacker: BattleUnit, strike_target: BattleUnit, pr: int) -> void:
	# BATCH EZ §2 — THE LONG WATCH. His Break damage carries to a
	# SECOND enemy, and it carries as `take_hit(0, bd)` — the house
	# idiom for Break with no damage (Guard Change's 15 and Sunder
	# Guard's 40 both land this way), so Overpressure's overflow and the
	# Break announcement behave exactly as they do everywhere else.
	#
	# **ONE ENEMY, NOT THE LINE**, which is the rune's own word: the
	# lowest-health living foe other than the one struck, so the carry
	# is aimed rather than random and two Wardens cannot disagree about
	# where it lands. **AND IT DOES NOT RE-ENTER THIS BRANCH** — it is a
	# `take_hit` on another body, not a second strike, so it cannot
	# chain.
	if attacker.rune_long_watch > 0 and attacker.is_hero \
			and not strike_target.is_hero and pr > 0:
		var lw_pool := enemies.filter(
			func(e): return _pickable(e) and e != strike_target)
		if not lw_pool.is_empty():
			var lw_t: BattleUnit = _lowest_hp(lw_pool)
			var lw_res: Dictionary = lw_t.take_hit(0, pr)
			_stat_bd(attacker, pr)
			lw_t.float_text("+%d BD" % int(lw_res["bd"]),
				Color(0.8, 0.35, 1.0))
			_log("   → Long Watch: the guard reaches %s too (+%d Break damage)" % [
				lw_t.unit_name, int(lw_res["bd"])], "#8c9cc8")
			if lw_res["broke"]:
				_stat("breaks_on_enemies")
				_sfx("break", -3.0)
				_message("%s BREAKS!" % lw_t.unit_name)
				_log("!! %s BREAKS (Long Watch)" % lw_t.unit_name, "#c070e0")
				_warrior_broke(attacker, lw_t)


# Blood Communion, off the Break a hero's blow dealt an enemy (the caller books `_stat_bd` and asks the sides).
func _blow_communion(attacker: BattleUnit, result: Dictionary, pr: int) -> void:
	# BLOOD COMMUNION (Occultist, Leech row 8): THE PARTY DRINKS
	# FROM SOMETHING OTHER THAN HIS MARKS. Break is the currency
	# Broken Will and Entropy spend the Ruin lane building, and it
	# has never fed anybody. Keyed on the OCCULTIST rather than on
	# the attacker, because the node is his and the Break is the
	# party's — but only his own Break pays, which is what makes
	# it a Leech-lane node rather than a party aura.
	#
	# BATCH HO §3a — AND THE CREST'S SHARE, SUMMED HERE. Tithe writes
	# `rune_blood_communion` on every hero (EM's charter: a rune never
	# writes the node's own counter), so each hero's Break pays, and the
	# guard sums the pair for the reason every re-keyed guard does. A
	# PAYOUT SUMS: a hero wearing the node and the crest pays both shares.
	var bc_pct: int = attacker.blood_communion + attacker.rune_blood_communion
	# BATCH IR §1d — IT PAYS ONLY FOR BREAK THAT LANDED. `pr` is the Break the
	# blow carried; what the meter took is `result.bd`, and on an enemy three doors
	# take it all — a Broken body, the Deadened bargain, and a blow so small its
	# Constitution (or Muffled) rounds it to nothing. Gated on `pr` alone, the share
	# of a zero fell to the floor of 1 below and an attack that landed no Break
	# healed 1. The floor stays for a blow that lands any.
	var bc_bd := int(result.get("bd", pr))
	if bc_pct > 0 and bc_bd > 0:
		var bc_pool := heroes.filter(
			func(h): return not h.dead and not h.is_companion)
		if not bc_pool.is_empty():
			var bc_t := _lowest_hp(bc_pool)
			var bc_amt := maxi(int(round(
				bc_bd * bc_pct / 100.0)), 1)
			var bc_got: int = bc_t.heal_amount(bc_amt, bc_t != attacker)
			if bc_got > 0:
				bc_t.float_text("+%d" % bc_got, Color(0.7, 0.4, 0.9))
				_stat_heal(attacker, bc_got, bc_t)


# The Break moment, once a blow has broken its target: the tally, the impact, No Quarter's refuel.
func _blow_broke(attacker: BattleUnit, strike_target: BattleUnit) -> void:
	_stat("breaks_on_heroes" if strike_target.is_hero else "breaks_on_enemies")
	_sfx("break", -3.0)
	_message("%s BREAKS!" % strike_target.unit_name)
	_log("!! %s BREAKS" % strike_target.unit_name, "#c070e0")
	await _break_impact()
	_shake()
	await _wait(0.5)
	# No Quarter: the Break refunds the Rage that opened it —
	# fuel for the Overpower he wants to spend in the window.
	if attacker.no_quarter_ranks > 0 and attacker.is_hero \
			and not attacker.dead and not strike_target.is_hero:
		var nq_gain := 45 * attacker.no_quarter_ranks
		attacker.resource = mini(attacker.resource + nq_gain,
			attacker.max_resource)
		attacker.refresh_bars()
		# BATCH FX — THE POOL IS NAMED, NOT ASSUMED. The node is
		# in a tree every class buys, and the refill has always
		# landed in `resource`, so a Mage paid Mana while the text
		# said Rage.
		attacker.float_text("+%d %s" % [nq_gain, attacker.resource_name],
			Color(1.0, 0.5, 0.4))
		_log("   → Talent: Breaking an Enemy Refuels You — the Break grants %s +%d %s" % [
			attacker.unit_name, nq_gain, attacker.resource_name], "#b0a8e0")
	_warrior_broke(attacker, strike_target)


# BATCH LV — THE WARRIOR BREAKS AN ENEMY WITH HIS OWN HIT: Blood for Rage's Rage and Hold the Breach's guard, once a Break.
# Called where a blow of his lands the Break — the one moment above, Lunge's, the Long Watch's and Sundering's splash — and
# never from the Break's own door, which a tick of a conjunction or a Decay reaches too.
func _warrior_broke(attacker: BattleUnit, broken: BattleUnit) -> void:
	if attacker == null or attacker.dead or not attacker.is_hero or attacker.is_companion \
			or attacker.hero_key != "warrior" or broken == null or broken.is_hero:
		return
	if attacker.rune_blood_for_rage > 0:
		var was := attacker.resource
		attacker.resource = mini(attacker.resource + attacker.rune_blood_for_rage, attacker.max_resource)
		attacker.refresh_bars()
		attacker.float_text("+%d %s" % [attacker.resource - was, attacker.resource_name], Color(1.0, 0.5, 0.4))
		_log("   → Rune: Blood for Rage — the Break pays %s +%d %s" % [
			attacker.unit_name, attacker.resource - was, attacker.resource_name], "#e05050")
	if attacker.rune_hold_the_breach > 0:
		_apply_status(attacker, "hold_breach", 1, 0, 0, attacker)


# BATCH LV — HOLD THE BREACH: the living hero who holds it, or null.
func _breach_holder() -> BattleUnit:
	for h in heroes:
		if not h.dead and not h.is_companion and h.has_status("hold_breach"):
			return h
	return null


# The Old Gods' Ruin on a debuff this attacker laid — a strike's rider and the four Occultist cards that lay one.
func _blow_old_gods(attacker: BattleUnit, ab: Ability, strike_target: BattleUnit, status_id: String) -> void:
	# Wrath of the Old Gods: the Occultist's debuffs mark Ruin.
	if attacker.has_engine("old_gods") and not strike_target.is_hero \
			and BattleUnit.DEBUFF_IDS.has(status_id):
		# BATCH EZ §1 — SPLIT TONGUE. The curse is spoken to the
		# whole line now (`aoe`, set on the Ability by the rune's
		# own payload), so this branch runs once PER ENEMY — and
		# the mark each one takes is REDUCED, which is the half
		# the rune's own text names. **ONE IS FORCED RATHER THAN
		# CHOSEN**: the base mark is `_old_gods_mark()`'s 2, and
		# the only integer below 2 that is not "nothing" is 1.
		if attacker.rune_split_tongue > 0 \
				and ab.display_name == "Hex of Ruin":
			_gain_ruin(strike_target, 1)
		else:
			_gain_ruin(strike_target, _old_gods_mark())


# Resonance built once a cast: every strike, and a `special` that landed a blow (Runaway Resonance's *damaging casts*).
func _blow_resonance(attacker: BattleUnit, ab: Ability, any_crit: bool, crit_mass_trips: int,
		is_perfect: bool) -> void:
	# Charged Bolts (talent): there is no ceiling to sit at any more, so
	# it pays for the stacks he is HOLDING — 5% of max Mana per 4 stacks
	# (Batch AT). Checked BEFORE this cast's gain lands, so the number is
	# what he was carrying when he pressed the button.
	if attacker.second_resource_name == "Resonance" \
			and attacker.charged_bolts_ranks > 0 \
			and attacker.second_resource >= 4:
		var cb_mana := maxi(int(round(attacker.max_resource * 0.01
			* attacker.charged_bolts_ranks
			* float(attacker.second_resource / 4))), 1)
		attacker.resource = mini(attacker.resource + cb_mana,
			attacker.max_resource)
		attacker.float_text("+%d Mana" % cb_mana, Color(0.5, 0.7, 1.0))
		_log("   → Talent: Charged Bolts — %s recovers %d Mana" % [
			attacker.unit_name, cb_mana], "#b0a8e0")
	# THE BUILD RATE, and every Resonance-lane node that moves it. Base
	# is 1 per damaging cast, 2 on a crit; Attunement raises the crit
	# figure, Harmonics the free basic, Resonant Core the first cast of
	# each turn, Cascade every cast once he is 10 deep, and Critical
	# Mass pays out its third-crit trips HERE rather than mid-loop.
	#
	# CRIT BUILDING IS ADDITIVE AND THIS IS ITS ONLY READ SITE (Batch
	# AU §4): base 2, Attunement +1 = 3, Singularity +2 = 5 with both.
	# NOT the higher of the two, and never summed at a second site.
	# BATCH FK — THE RUNE OF THE OVERFLOW joins the crit term ADDITIVELY,
	# which is this block's general rule (base 2, Attunement +1,
	# Singularity +2) rather than an exception it would have to carve
	# out. A crit builds three instead of two; with both nodes it builds
	# six, and the card says "instead of two" because that is the base
	# it moves.
	var res_gain := (2 + attacker.rune_overflow + attacker.attunement_crit
		+ attacker.singularity_crit_build) if any_crit else RESONANCE_PER_CAST
	if ab.display_name == "Arcane Explosion" and attacker.harmonics_ranks > 0:
		res_gain += attacker.harmonics_ranks
	if attacker.resonant_core_ranks + attacker.rune_resonant_core_ranks > 0 \
			and not attacker.res_cast_this_turn:
		res_gain += attacker.resonant_core_ranks + attacker.rune_resonant_core_ranks
	# CASCADE — the Resonance lane's thesis: the curve gets steeper the
	# higher it already is.
	if attacker.cascade_stacks > 0 and attacker.second_resource >= 10:
		res_gain += attacker.cascade_stacks
	if crit_mass_trips > 0 and attacker.critical_mass_stacks > 0:
		res_gain += crit_mass_trips * attacker.critical_mass_stacks
		_log("   → Talent: Critical Mass — the third crit detonates into Resonance",
			"#b0a8e0")
	# BATCH BO §5 — KINDLED MIND banks more than the base. ADDITIVE, like
	# every other term in this block: its own grant on the base, so an
	# ordinary cast reads exactly what the card promises and a CRIT
	# still reads more, which is the general rule of the meter rather
	# than an exception this ability would have to carve out.
	if ab.display_name == "Kindled Mind":
		res_gain += KINDLED_MIND_PERFECT_RESONANCE if is_perfect else KINDLED_MIND_RESONANCE
	# BATCH IK §3b — REALITY FRACTURE's PERFECT BANKS THE ENGINE's GRANT A SECOND TIME. The
	# Resonance a damaging cast builds — the `else 1` that opens this block, which every grade
	# of every card is paid — is banked once more on this card's Perfect, so an Arcanist who
	# Perfects it banks two where any other grade banks one. No new figure: the 1 is the
	# engine's own, written again here, and nothing above it moved. A hero without the
	# meter banks nothing, as his base cast does (`_gain_resonance` refuses him).
	if ab.display_name == "Reality Fracture" and is_perfect:
		res_gain += 1
	if attacker.second_resource_name == "Resonance":
		attacker.res_cast_this_turn = true
	# BATCH FK — THE RUNE OF THE OVERTONE, and it is a DOUBLING of the
	# whole term rather than a flat add: "every third cast builds
	# double" has to compose with the crit that lands on it, or the
	# rune would be worth less on the casts it is most likely to matter
	# on. The counter is advanced at `_resolve`'s cost line — the one
	# place every cast in the game passes — and is read here, so a cast
	# that builds nothing still advances the count. That is the honest
	# reading of "every third CAST" and it is what makes the rune
	# predictable enough to play around.
	if attacker.rune_overtone > 0 \
			and attacker.second_resource_name == "Resonance" \
			and attacker.overtone_casts % attacker.rune_overtone == 0:
		res_gain *= 2
		_log("   → Rune: the Overtone — every %d%s cast rings double (%d)" % [
			attacker.rune_overtone, "rd" if attacker.rune_overtone == 3 \
				else "th", res_gain], "#b0a8e0")
	_gain_resonance(attacker, res_gain)


# ---- the special path's three calls: what a `special`'s blow is paid, at the doors above ----
# `_special_cast` is the cast `_resolve` hands its arm (set at the divert, put back after it). Exhortation and Pounce are
# spent once a cast, at its first blow, as a strike spends them once a cast; Berserk doubles a damaging blow and its
# Break, one charge a blow (an arm that lays Break alone, Breaking Darkness or Guard Change, is never doubled). `inferno_turns` is the fire an arm read before it spent any (Overburn's count); `dmg_type`
# the type the arm deals, when its card names another (Harvest).
func _special_raw(attacker: BattleUnit, ab: Ability, t: BattleUnit, raw: float,
		inferno_turns: int = -1, dmg_type: String = "") -> float:
	if raw <= 0.0 or t == null or _special_cast.is_empty():
		return raw
	var sc: Dictionary = _special_cast
	if inferno_turns < 0:
		inferno_turns = _total_burn_turns()
	if dmg_type == "":
		dmg_type = ab.dmg_type
	if float(sc["exhort"]) < 0.0:
		sc["exhort"] = _blow_exhort(attacker, ab, sc["is_counter"])
		sc["opening"] = _blow_opening(attacker, ab, sc["is_counter"])
		if float(sc["clarity"]) > 1.0:
			_log("   → Rune: Clarity — %s casts at full Mana; its blows land %d%% harder" % [
				attacker.unit_name, int(round(attacker.rune_clarity * 100.0))], "#8fc8e0")
	sc["doubled"] = false
	if attacker.berserk_strikes > 0 and not sc["is_counter"]:
		attacker.berserk_strikes -= 1
		_stamp_berserk_chip(attacker)
		sc["doubled"] = true
		raw *= 2.0
		_log("Berserk: the blow lands TWICE (%d left)" % attacker.berserk_strikes, "#e05050")
	raw = _blow_lead(attacker, ab, t, raw)
	raw = _blow_marks(attacker, t, raw)
	raw = _blow_spends(attacker, t, raw, sc["exhort"], sc["opening"], sc["clarity"],
		sc["profligate"], inferno_turns)
	raw = _blow_guard(attacker, ab, t, raw, dmg_type)
	raw = _blow_ward(attacker, t, raw, sc["def_perfect"])
	sc["blows"] = int(sc["blows"]) + 1
	return raw


func _special_bd(attacker: BattleUnit, ab: Ability, t: BattleUnit, pr: int) -> int:
	if pr <= 0 or t == null or _special_cast.is_empty():
		return pr
	var sc: Dictionary = _special_cast
	if bool(sc["doubled"]):
		pr *= 2
		sc["doubled"] = false
	pr = _blow_bd(attacker, ab, t, pr, false, sc["def_perfect"])
	sc["blows"] = int(sc["blows"]) + 1
	return pr


# feat/butcher-core — `struck` is false where the card dealt no damage here (Guard Change's Break, a Gut Rip that tore nothing).
func _special_landed(attacker: BattleUnit, ab: Ability, t: BattleUnit, result: Dictionary,
		pr: int, struck := true) -> void:
	if t == null:
		return
	var cut := _butcher_bleed(attacker, t) if struck else 0
	if cut > 0:
		_add_bleed_with_burst(t, cut)
	_blow_spill(attacker, t, pr)
	_tar_lights(attacker, t)  # BATCH LV — Tarred
	# Blood Communion and Tithe (`_blow_communion`) stay the strike loop's: their read site waits on the talent's own
	# batch (`CLAUDE.md`, JG §1.3, the designer's), so a card's own blow does not widen it.
	if bool(result.get("broke", false)):
		await _blow_broke(attacker, t)


# Clause 3, and the ONE place the window's size is decided.
func _hold_window_mult() -> float:
	return 1.0 + (HOLD_WINDOW + _max_hero_rank("killing_frost")) * 0.01


# BATCH BS §3 — HOW MANY ENEMIES ARE ALIGHT, which is a DIFFERENT question from
# how many burn TURNS stand and the Inferno lane deliberately asks both. Ember
# Shroud reads "any", Kiln-Forged reads "three or more", Ash Lung reads the
# count itself; Forge Body reads `_total_burn_turns` above. One function each,
# so a node can never be re-pointed at the other quantity by accident — and
# they diverge hard (one enemy at eight turns is 1 here and 8 there).
func _burning_foe_count() -> int:
	var n := 0
	for foe in enemies:
		if not foe.dead and foe.has_status("burn"):
			n += 1
	return n


# BATCH CB — WHOSE FIELD IS THIS ALLY STANDING IN. It resolves the Arcanist
# by the `src_name` `_apply_status` already stamps, rather than by scanning for
# "a living hero holding Resonance": one Mage stands in a party today, but a
# scan would be a rule that happens to be right rather than one that is, and it
# would silently pick the wrong caster the first time it stopped being true.
#
# A DEAD ARCANIST PAYS NOBODY. The field is his meter shared out, so it is worth
# what his meter is worth — and when he is gone that is nothing. Returning null
# here rather than freezing the last value is the same call `_covering_warden`
# made for Covering Guard: his body is the ward.
func _resonant_field_source(ally: BattleUnit) -> BattleUnit:
	if ally == null:
		return null
	var st: Dictionary = ally.get_status("resonant_field")
	if st.is_empty():
		return null
	var owner: String = String(st.get("src_name", ""))
	if owner == "":
		return null
	for h in heroes:
		if not h.dead and h.unit_name == owner \
				and h.second_resource_name == "Resonance":
			return h
	return null


# BATCH CB — WHO LAID THIS BOND. It is the same shape as
# `_resonant_field_source` and for the same reason: the answer is read off the
# `src_name` `_apply_status` stamps rather than scanned for, so a second
# Cryomancer can never collect on the first one's chain, and a DEAD one
# collects nothing. The bond itself keeps working when its caster falls — the
# chain is on the enemies, not on him — so this returns null and the damage
# simply books to nobody, which is honest rather than wrong.
func _frostbind_caster(u: BattleUnit) -> BattleUnit:
	if u == null:
		return null
	var st: Dictionary = u.get_status("frostbind")
	if st.is_empty():
		return null
	var owner: String = String(st.get("src_name", ""))
	if owner == "":
		return null
	for h in heroes:
		if not h.dead and not h.is_companion and h.unit_name == owner:
			return h
	return null


func _arcane_arrow_splash(attacker: BattleUnit, struck: BattleUnit,
		final: int) -> void:
	var left := attacker.status_power("arrows")
	if left < 1 or final <= 0:
		return
	var pool: Array = enemies.filter(func(e): return _pickable(e) and e != struck)
	if pool.is_empty():
		return
	var victim: BattleUnit = pool.pick_random()
	left -= 1
	_stamp_arrows_chip(attacker, left)
	var splash := maxi(int(round(final * ARCANE_ARROW_SPLASH)), 1)
	splash = maxi(int(round(splash * (1.0 - float(victim.resists.get("arcane", 0.0))))), 1)
	splash = _rootbound_precut(victim, splash)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
	var res: Dictionary = victim.take_hit(splash, 0)
	victim.float_text("%d" % splash, Color(0.72, 0.62, 0.95))
	_stat("dmg_hero_" + _contrib_name(attacker), splash)
	_log("   → Arcane Arrows: the shot forks into %s for %d (%d charge%s left)" % [
		victim.unit_name, splash, left, "" if left == 1 else "s"], "#a090e0")
	if res.died:
		_stat("enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % victim.unit_name)
		_log("† %s dies" % victim.unit_name, "#e05050")
		_on_enemy_death(victim)
	await _wait(0.2)


# BATCH BV — CROSSFIRE (Sharpshooter draft): a crit that lands on the field.
# Called from INSIDE the `is_crit` rider block in `_resolve`'s strike loop, so it
# fires per HIT and only ever on a CRITICAL hit — a three-shot volley that crits
# twice splashes twice, which is BR §1's standing rule arriving through a third
# door.
#
# EXACTLY TWO ADDITIONAL ENEMIES, AT 40% OF THE CRIT'S OWN DAMAGE. The pool
# excludes the enemy actually struck, so "2 OTHER enemies" is true rather than
# nearly true, and it fills SHORT on a thin field (one other enemy = one splash)
# rather than hitting the same body twice — AP §3's rule, applied to a target
# list instead of an offer.
#
# THE VICTIMS ARE THE LOWEST-HEALTH TWO rather than random. Crossfire is bought
# by a crit build to CLOSE fights, and a random scatter would make the card worse
# the more it was needed; it is also the same `_lowest_hp` answer Overkill's carry
# and Savage Sweep use, so "the weakest thing standing" has one implementation.
func _crossfire_splash(attacker: BattleUnit, struck: BattleUnit,
		final: int) -> void:
	if final <= 0:
		return
	var pool: Array = enemies.filter(func(e): return _pickable(e) and e != struck)
	if pool.is_empty():
		return
	var picks: Array = []
	while picks.size() < CROSSFIRE_SPLASH_TARGETS and not pool.is_empty():
		var pick: BattleUnit = _lowest_hp(pool)
		picks.append(pick)
		pool.erase(pick)
	for victim in picks:
		if victim.dead:
			continue
		var splash := maxi(int(round(final * CROSSFIRE_SHARE)), 1)
		splash = maxi(int(round(splash
			* (1.0 - float(victim.resists.get("physical", 0.0))))), 1)
		splash = _rootbound_precut(victim, splash)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var res: Dictionary = victim.take_hit(splash, 0)
		victim.float_text("%d" % splash, Color(0.95, 0.55, 0.25))
		_stat("dmg_hero_" + _contrib_name(attacker), splash)
		_log("   → Crossfire: the crit rakes %s for %d" % [
			victim.unit_name, splash], "#e08840")
		if res.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % victim.unit_name)
			_log("† %s dies" % victim.unit_name, "#e05050")
			_on_enemy_death(victim)
	await _wait(0.2)


# BATCH BT — ARCANE ECHO. THE ARCANE-ARROWS DOOR, ARRIVING AGAIN: it is called
# from INSIDE `_resolve`'s hit loop, so it fires PER HIT and a three-bolt Barrage
# echoes three times (BR §1's standing rule). One function both finds the mark
# and deals the blow, and it reads `final` — the damage THIS hit actually dealt —
# so the echo carries the caster's full multiplier without re-deriving anything.
#
# THREE GUARDS, EACH LOAD-BEARING:
# · `_echoing` is a RE-ENTRANCY LOCK on the `_rime_echoing` / `_bitter_echoing`
#   pattern. The echo's own `take_hit` cannot reach this function today, but it
#   is one line from doing so the moment anything echo-shaped is added beside
#   it, and an unbounded echo is a stack overflow rather than a balance problem
#   (Batch BN's two-body cycle is what that costs).
# · THE MARK IS THE CASTER'S. It carries `src_name`, so a second Arcanist
#   cannot spend the first one's mark and a Pyromancer standing beside him
#   cannot spend it at all — "every damaging cast HE makes" is what the card
#   says, and a mark on the board is not a party-wide amplifier.
# · THE VICTIM MUST STILL BE ALIVE. An echo into a corpse is not a smaller
#   echo, it is nothing.
#
# IT ECHOES ONTO THE MARKED TARGET EVEN WHEN THE MARKED TARGET IS THE ONE
# STRUCK, deliberately: the card reads "every damaging HIT you land anywhere",
# and carving out the obvious case would make focusing the mark worse than
# hitting anything else — the exact opposite of the only reason he has to focus.
# BATCH II §2 — UMBRAL SIGIL's ECHO IS ITS CASTER's, NOT THE STRIKER's. The brand is a status the
# Occultist laid, and a laid status's damage is its layer's (DI's rule; HY §1c, IC §0.3): the echo
# deals under the sigil's `src_name`, borrowed inside the striker's swing and put back, so every
# reader of the frame reads the caster — his Vow of Silence silences it, and a Reaver's kill credit,
# a Mage's Siphon, a penanced striker's mirror and the Weaver's tally no longer collect on a wound
# the Occultist dealt. **The echo is HALF OF WHAT LANDED** on the branded body (`landed`, the strike's
# zeroed figure since IC §1b), so a blow the striker's own vow refused echoes nothing. It is booked to
# the caster as the frame names him: the frame and the ledger agree (HZ: a bomb names nobody in
# either), where the echo booked to nobody until II.
func _umbral_sigil_echo(branded: BattleUnit, landed: int) -> void:
	if branded.is_hero or landed <= 0 or not branded.has_status("umbral_sigil"):
		return
	var echo := maxi(int(round(landed * 0.5)), 1)
	var sg_by := String(branded.get_status("umbral_sigil").get("src_name", ""))
	var sg_was_src := _dmg_src
	var sg_was_label := _dmg_label
	var sg_was_name := _dmg_src_name
	_dmg_frame(_hero_named(sg_by), "Umbral Sigil", sg_by)
	var sg_credit := _layer_credit_name(sg_by)
	var echoed := false
	var sg_landed := false
	for fellow in enemies:
		if not _pickable(fellow) or fellow == branded:
			continue
		echoed = true
		var sg_land := _landed(fellow, echo)
		if sg_credit != "":
			_stat("dmg_hero_" + sg_credit, sg_land)
		var echo_result: Dictionary = fellow.take_hit(echo, 0)
		if sg_land > 0:
			sg_landed = true
			fellow.float_text("-%d Sigil" % sg_land, Color(0.65, 0.35, 0.80))
		if echo_result.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % fellow.unit_name)
			_log("† %s dies" % fellow.unit_name, "#e05050")
	if echoed:
		if sg_landed:
			_log("   → Umbral Sigil echoes %d to the warband" % echo, "#b070d0")
		else:
			_log("   → Umbral Sigil echoes to the warband — silenced by %s" % _vow_name(), "#b070d0")
	_dmg_frame(sg_was_src, sg_was_label, sg_was_name)


func _arcane_echo_repeat(attacker: BattleUnit, ab: Ability, final: int) -> void:
	if _echoing or not attacker.is_hero or attacker.is_companion or final <= 0:
		return
	var mark: BattleUnit = null
	for e in enemies:
		if not _pickable(e) or not e.has_status("arcane_echo"):
			continue
		if String(e.get_status("arcane_echo").get("src_name", "")) \
				!= attacker.unit_name:
			continue
		mark = e
		break
	if mark == null:
		return
	_echoing = true
	var echo := maxi(int(round(final * ARCANE_ECHO_SHARE)), 1)
	echo = maxi(int(round(echo
		* (1.0 - float(mark.resists.get("arcane", 0.0))))), 1)
	echo = _rootbound_precut(mark, echo)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
	var res: Dictionary = mark.take_hit(echo, 0)
	mark.float_text("%d Echo" % echo, Color(0.72, 0.55, 1.0))
	_stat("dmg_hero_" + _contrib_name(attacker), echo)
	_log("   → Arcane Echo: %s answers %s for %d" % [mark.unit_name,
		ab.display_name, echo], "#a090e0")
	if res.died:
		_stat("enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % mark.unit_name)
		_log("† %s dies" % mark.unit_name, "#e05050")
		_on_enemy_death(mark)
	_echoing = false
	await _wait(0.15)


# BATCH BR — HUNTER'S MARK's multiplier, and it is ONE function because the
# hero strike loop and `_companion_hit` are two damage paths and the card
# says "the WHOLE party". Returns 1.0 when nothing is marked, so both call
# sites are unconditional and neither can forget the gate.
func _party_mark_mult(victim: BattleUnit) -> float:
	if victim == null or not victim.has_status("party_mark"):
		return 1.0
	return 1.0 + 0.01 * victim.status_power("party_mark")


# COVENANT — bind a Cleric to the other living hero with the LOWEST MAXIMUM
# HEALTH, seat order breaking a tie; a hero already bound to another Cleric is
# not taken. **THE PLAYER DOES NOT PICK IT**: the brief rules re-aiming out ("a
# per-turn optimisation rather than a commitment"), and a pick at the opening
# would be a modal a headless run can never answer (CQ §1). With nobody left the
# Cleric stands unbound — a dead link is a dead engine.
#
# **HERO, NOT ALLY, AND BY CHOICE** — the designer's word. A companion could take
# a share and a heal; nothing structural stops it. Widening it is a ruling.
func _covenant_bind(cleric: BattleUnit) -> void:
	if cleric == null or cleric.dead:
		return
	var pick: BattleUnit = null
	for h in heroes:
		if h == cleric or h.dead or h.is_companion or h.covenant_partner() != null:
			continue
		if pick == null or h.max_hp < pick.max_hp:
			pick = h
	cleric.covenant_with = pick
	if pick == null:
		cleric.refresh_bars()
		return
	pick.covenant_with = cleric
	_apply_status(pick, "oathbound", -1, 0, 0, cleric)
	pick.update_status("oathbound", String(STATUS_INFO["oathbound"][1]),
		"Oathbound to the %s. Of any damage\neither one takes, and any healing either\none receives, the other carries %d%%." % [
			cleric.unit_name, int(round(Classes.COVENANT_SHARE * 100.0))])
	pick.float_text("OATHBOUND", Color(0.95, 0.82, 0.55))
	_log("Rune of the Oathkeeper (core): %s is bound to %s" % [cleric.unit_name,
		pick.unit_name], "#e0c880")
	cleric.refresh_bars()


# COVENANT'S DAMAGE HALF (`unit.covenant_cb`), billed on the other body through
# `take_tick_damage`, the Vow's door: a bond paying out is not a blow, so it rolls
# no parry and wakes no on-being-struck rider. **THE FRAME IS LEFT NAMING WHOEVER
# DEALT THE WOUND**, so the recap reads one enemy blow landing on two bodies. A
# hero's own price — a frame naming the body itself — is not a wound (BL §2) and
# is not shared.
func _on_covenant_share(body: BattleUnit, half: int) -> int:
	var other := body.covenant_partner()
	if other == null or half <= 0:
		return 0
	if _frame_dealer() == body:
		return 0
	other._covenant_guard = true
	other.take_tick_damage(half, "-%d Oath" % half, Color(0.95, 0.82, 0.55))
	other._covenant_guard = false
	_log("   → Rune of the Oathkeeper (core): %s carries %d of %s's wound" % [
		other.unit_name, half, body.unit_name], "#e0c880")
	if other.dead:
		_log("† %s falls under the oath" % other.unit_name, "#e05050")
	return half


# COVENANT'S HEALING HALF (`unit.covenant_heal_cb`), through the other body's own
# heal pipeline. A heal it REFUSES comes back to the body it was meant for; a heal
# into a full bar is simply spent there — a split is a split.
func _on_covenant_heal(body: BattleUnit, half: int) -> int:
	var other := body.covenant_partner()
	if other == null or half <= 0:
		return 0
	other._covenant_guard = true
	var got: int = other.heal_amount(half, true)
	other._covenant_guard = false
	if got <= 0:
		return 0
	other.float_text("+%d Oath" % got, Color(0.95, 0.82, 0.55))
	return half


# THE TWO MARKS. The living enemy carrying this holder's mark, or null.
func _engine_mark_on(holder: BattleUnit, sid: String) -> BattleUnit:
	for e in enemies:
		if e.dead or not e.has_status(sid):
			continue
		if String(e.get_status(sid).get("src_name", "")) == holder.unit_name:
			return e
	return null


func _lay_engine_mark(holder: BattleUnit, pid: String, target: BattleUnit) -> void:
	if holder == null or target == null or target.dead or target.is_hero:
		return
	var sid: String = ENGINE_MARKS[pid]
	_apply_status(target, sid, -1, 0, 0, holder)
	if not target.has_status(sid):
		return
	var info: Array = STATUS_INFO[sid]
	var desc := ""
	if pid == "rune_common_foe":
		desc = "Tracked by the %s: every ally deals\n%d%% more damage to this enemy. When it\nfalls, the tracking passes to another." % [
			holder.unit_name, Classes.QUARRY_PCT]
	else:
		desc = "Judged by the %s: damage any ally deals\nto this enemy heals every ally %d%% of\nit. When it falls, another enemy is\njudged in its place." % [
			holder.unit_name, Classes.JUDGMENT_HEAL_PCT]
	target.update_status(sid, String(info[1]), desc)
	target.float_text(String(info[0]).to_upper(), info[2])
	if Classes.is_rule_engine(pid):
		_log("Rune of the %s (core): %s judges %s" % [Classes.engine_title(pid), holder.unit_name,
			target.unit_name], "#e0c880")
	else:
		_log("   → Rune: %s — %s tracks %s" % [String(Runes.config("engine_quarry_hunt").get("name", "")),
			holder.unit_name, target.unit_name], "#e0c880")


# BATCH KB — WHO HOLDS A MARK's RULE: an engine's holder by `has_engine`, a rune's by its field (Common Foe's).
func _holds_mark_rule(u: BattleUnit, key: String) -> bool:
	if u == null:
		return false
	return u.has_engine(key) if Classes.is_rule_engine(key) else float(u.get(key)) > 0.0


# Where a mark goes when the enemy wearing it falls: the living enemy that can be picked (`_pickable`, JW) with the most
# health left — a mark wants the body that will stand longest — the first in the
# warband on a tie. GO's brief said the Tracker's mark MOVES (Common Foe's since KB); the
# Arbiter's is given the same move so neither rule dies with its first target (NEEDS A RULING).
func _mark_destination(fallen: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	for e in enemies:
		if e == fallen or not _pickable(e) or e.hp <= 0:
			continue
		if best == null or e.hp > best.hp:
			best = e
	return best


# COMMON FOE's PAYOUT (the Tracker's rule, an ordinary rune since KB), read by the hero strike loop and by
# `_companion_hit` — `_party_mark_mult`'s shape, so the two damage paths cannot disagree.
func _quarry_mult(victim: BattleUnit) -> float:
	if victim == null or not victim.has_status("tracked"):
		return 1.0
	var holder := _hero_named(String(victim.get_status("tracked").get("src_name", "")))
	if holder == null or holder.dead or holder.rune_common_foe <= 0.0:
		return 1.0
	return 1.0 + 0.01 * Classes.QUARRY_PCT


# feat/avenger-core — THE AVENGER's MARK: an enemy's attack has reached the hero who holds the core, so that enemy is marked
# for Payback until its next turn. Asked in the strike loop on the blow-met line's ground: past the miss rolls, above the
# Essence, the Block and the Parry, so a blow any of them or a ward stops still marks, a miss does not, and the mark stands
# before any counter this blow draws. It asks who was HIT, so an area, a taunt and a redirect mark by reaching him. A strike
# back (`is_counter`) is no attack, and a move that deals no damage is none either (Brand of Judgment's reading). One turn,
# laid by the ordinary door: a second hit refreshes it, and the clock ends it as the enemy's next turn starts, lost or not.
func _avenger_mark(attacker: BattleUnit, victim: BattleUnit, ab: Ability, is_counter: bool) -> void:
	if is_counter or ab.damage <= 0 or attacker == null or attacker.is_hero or attacker.dead \
			or victim == null or victim.dead or not victim.is_hero or victim.is_companion \
			or not victim.has_engine("avenger"):
		return
	_apply_status(attacker, "payback", 1, 0, 0, victim)


# What Payback adds to a hero's blow. It asks the mark alone and never its holder, so a mark stands to its end when the
# Warrior falls (Common Foe's asks its holder; the design says this one does not).
func _payback_mult(attacker: BattleUnit, victim: BattleUnit) -> float:
	if attacker == null or not attacker.is_hero or victim == null or not victim.has_status("payback"):
		return 1.0
	return 1.0 + 0.01 * Classes.PAYBACK_PCT


# feat/butcher-core — WHAT THE BUTCHER ADDS TO A WOUND: each damaging hit of his abilities that lands on an enemy, his basic
# attack's among them. Asked in the strike loop beside the Bloodletting bargain's and in `_special_landed` for a card with its own
# handler, so every strike and every body is its own hit. A counter adds none (`_blow_answers`); a free recast is his ability still.
func _butcher_bleed(attacker: BattleUnit, victim: BattleUnit) -> int:
	if attacker == null or attacker.dead or not attacker.is_hero or attacker.is_companion or not attacker.has_engine("butcher") \
			or _blow_answers or victim == null or victim.is_hero:
		return 0
	return Classes.BUTCHER_BLEED


# feat/butcher-core — DOES THIS BLOW OPEN A WOUND: the Butcher's own basic attack on an enemy at 100 Bleed or more, read BEFORE the
# hit, so no blow fills a wound and opens it. The Bastion's test of a basic attack (slot 0, itself): a counter opens nothing, and
# neither does a free copy of it, which the player did not aim.
func _wound_opens(attacker: BattleUnit, ab: Ability, victim: BattleUnit, is_counter: bool) -> bool:
	return attacker.is_hero and attacker.has_engine("butcher") and not is_counter and not attacker.abilities.is_empty() \
		and ab == attacker.abilities[0] and not victim.is_hero and victim.bleed_buildup >= 100


# THE DAMAGE DOOR'S FOUR READERS (`_on_damage_taken`, above its hero gate).
func _rule_engines_on_damage(victim: BattleUnit, lost: int) -> void:
	if victim == null or victim.is_hero or lost <= 0:
		return
	var dealer := _frame_dealer()
	if dealer == null or dealer == victim or not dealer.is_hero:
		return
	# ECHO — what the armed cast deals, enemy by enemy.
	if not _echo_state.is_empty() and _echo_state.get("caster") == dealer \
			and String(_echo_state.get("label", "")) == _dmg_label:
		var tally: Dictionary = _echo_state["tally"]
		tally[victim] = int(tally.get(victim, 0)) + lost
	# SIPHON — the Mage's damage returns as Mana.
	if dealer.has_engine("siphon") and not dealer.dead and not dealer.is_companion \
			and dealer.resource_name == "Mana":
		var back := int(round(lost * 0.01 * Classes.SIPHON_RETURN_PCT))
		if back > 0:
			var was := dealer.resource
			dealer.resource = mini(dealer.resource + back, dealer.max_resource)
			var got := dealer.resource - was
			if got > 0:
				dealer.siphon_returned += got
				dealer.float_text("+%d Mana" % got, Color(0.5, 0.7, 1.0))
			dealer.refresh_bars()
	# JUDGMENT — damage an ally deals the judged enemy heals every living ally.
	# Read BEFORE a mark is laid below, so the blow that judges an enemy is not paid
	# as a blow dealt to a judged one. "The whole party" is ALLY: a companion takes
	# a heal (DK's measurement), and `_hero_side()` is the living of both.
	if not _judging and victim.has_status("judged"):
		var judge := _hero_named(String(victim.get_status("judged").get("src_name", "")))
		if judge != null and not judge.dead and judge.has_engine("judgment"):
			_judging = true
			var jd_amt := maxi(int(round(lost * 0.01 * Classes.JUDGMENT_HEAL_PCT)), 1)
			var jd_n := 0
			for a in _hero_side():
				var jd_got: int = a.heal_amount(jd_amt, a != judge)
				if jd_got > 0:
					_stat_heal(judge, jd_got, a)
					a.float_text("+%d" % jd_got, Color(0.95, 0.88, 0.55))
					jd_n += 1
			_judging = false
			if jd_n > 0:
				_log("   → Rune of the Arbiter (core): the judged %s's wound mends %d all%s for %d" % [
					victim.unit_name, jd_n, "y" if jd_n == 1 else "ies", jd_amt], "#e0c880")
	# THE MARKS — the first enemy a holder damages is marked, and once his mark
	# has fallen with nowhere to go, the next one he damages is. A blow that fells
	# its target marks nothing.
	if not dealer.is_companion and not dealer.dead and victim.hp > 0:
		for mk_pid in ENGINE_MARKS:
			if _holds_mark_rule(dealer, String(mk_pid)) \
					and _engine_mark_on(dealer, String(ENGINE_MARKS[mk_pid])) == null:
				_lay_engine_mark(dealer, String(mk_pid), victim)


# A UNIT HAS DIED (`unit._die`, called before its statuses are cleared).
func _on_unit_died(u: BattleUnit) -> void:
	if u == null:
		return
	if _readout != null and u.is_hero:
		_readout.hero_fell(u)
	if u.is_hero and not u.is_companion:
		_fm_heroes_fell += 1  # feat/fight-modifiers — a fall, for the run's tracking
		_reread_wounds()  # feat/butcher-core — with the Butcher down, his wounds stand under the ordinary rule
		_reread_menders()  # feat/mender-core — with the Mender down, a Renewal waits for its turns
	if not u.is_hero:
		# BATCH KS §1 — AND A BODY THAT ENTOMBS FALLS: every hero it Entombed thaws.
		if u.entombs:
			_thaw_entombed(u)
		# BATCH KT §1 — AND A BODY WHOSE EDICT STANDS FALLS: the Edict ends with it.
		if u.edict_standing:
			_edict_lapse(u, "ends with its fall")
		# BATCH JW §3 — THE STALL RULE's SECOND HALF: when no pickable body of the warband stands, every submerged one surfaces,
		# so while any enemy lives one can be picked.
		_surface_if_alone()
		# BATCH KE §1 — AND A BODY OF THE WARBAND FALLS: the last one standing beside a Rootbound body takes its chip off.
		_sync_rootbound()
		# BATCH KJ — ALPHA (Monster Den): when the last tier 3 enemy falls (a brute until KM), the rest of the warband is Dazed.
		_kj_alpha_falls(u)
		# BATCH KL — BLOOD TRIBUTE: each Bloodcaller standing takes the fall, said; then every passive's chip reads the field again.
		for kl_e in enemies:
			if kl_e != u and not kl_e.dead and _kl_has_passive(kl_e, "blood_tribute"):
				_kl_tribute[kl_e] = _kl_fallen(kl_e) + 1
				_kl_fired(kl_e, "Blood Tribute", "%s's fall feeds the rite: %s's attacks deal %d%% more damage and Break" % [
					u.unit_name, kl_e.unit_name, int(round(BLOOD_TRIBUTE_PCT * 100 * _kl_fallen(kl_e)))])
		_kl_refresh_passives()
		# BATCH JJ §2 — A BODY OF THE WARBAND FALLS: its pool fills by a kill's worth, whoever dealt it.
		# BATCH JQ §1 — UNLESS IT DIES FORSAKEN, AND THEN THE KILL FEEDS NOTHING. Every death of the warband passes here, from
		# `unit._die`, before the body's statuses are cleared — a strike's, a handler's, a tick's, a debug kill's — so the mark
		# is read on the body it is leaving; and the clearing takes it, so a Raised body stands up unmarked.
		if u.has_status("forsaken"):
			_log("   → Forsaken: %s's death feeds the warband no Malice" % u.unit_name, "#a89cc8")
		else:
			_malice_fill(MALICE_PER_KILL)
		# BATCH LB — AND THE HEROES' RESOLVE BY A KILL's WORTH, whoever dealt it; a Forsaken death too (Forsaken guards Malice only).
		_resolve_fill(RESOLVE_PER_KILL)
		# SAVAGE ASSAULT — the enemy's death is the Reaver's when the frame that
		# killed it names him: his strike, his handler, his echo or a tick he laid.
		# An ally's kill, a companion's and the enemy's own do not count.
		var killer := _frame_dealer()
		if killer != null and killer != u and killer.is_hero and not killer.is_companion \
				and killer.has_engine("savage_assault"):
			killer.reaver_kills += 1
			killer.refresh_bars()
			_log("   → Rune of the Reaver (core): %s fells %s — +%d%% damage now (%d kill%s)" % [
				killer.unit_name, u.unit_name, Classes.REAVER_KILL_PCT * killer.reaver_kills,
				killer.reaver_kills, "" if killer.reaver_kills == 1 else "s"], "#e07050")
		# THE MARKS MOVE, while their holder stands.
		for mk_pid in ENGINE_MARKS:
			var sid := String(ENGINE_MARKS[mk_pid])
			if not u.has_status(sid):
				continue
			var holder := _hero_named(String(u.get_status(sid).get("src_name", "")))
			if holder == null or holder.dead or not _holds_mark_rule(holder, String(mk_pid)):
				continue
			var dest := _mark_destination(u)
			if dest != null:
				_lay_engine_mark(holder, String(mk_pid), dest)
		# BATCH HW §3 — MARK OF THE HUNT RESETS WHEN ITS MARKED ENEMY DIES (ruled: the code goes to the card).
		# The read stood in `_on_enemy_death`, and every caller of that reaches it after `_die()` has cleared
		# the body, so the reset never fired. It is read here, off the body it is leaving, as the marks above
		# are — and every death passes here, whatever dealt it.
		if u.has_status("hunt_mark"):
			var mk_idx := u.status_power("hunt_mark")
			if mk_idx >= 0 and mk_idx < heroes.size() and not heroes[mk_idx].dead \
					and heroes[mk_idx].cooldowns.get("Mark of the Hunt", 0) > 0:
				heroes[mk_idx].cooldowns.erase("Mark of the Hunt")
				_log("   → The hunt is rewarded: Mark of the Hunt resets", "#b0a8e0")
		return
	if u.is_companion:
		return
	# BATCH HP §1 — A HERO HAS FALLEN: every condition read as the fight runs is read
	# again, and a rune that switches says so. Before the bond below, which can log.
	_reread_live(true)
	# COVENANT — a bound hero has fallen. The bond PASSES when the bound hero
	# falls and ENDS when the Cleric does.
	var other: BattleUnit = u.covenant_with
	if other == null or not is_instance_valid(other):
		return
	u.covenant_with = null
	other.covenant_with = null
	other.remove_status("oathbound")
	if other.has_engine("covenant_oath") and not other.dead:
		_log("Rune of the Oathkeeper (core): %s has fallen — the bond passes on" % u.unit_name,
			"#e0c880")
		_covenant_bind(other)
	else:
		_log("Rune of the Oathkeeper (core): %s has fallen — the bond ends" % u.unit_name,
			"#e0c880")
	other.refresh_bars()


# ECHO — each enemy the armed cast damaged is struck again for `ECHO_SHARE` of
# what it took. **THE REPEAT IS THE DAMAGE, NOT THE CARD**: no status is laid
# again, no heal or shield is repeated, nothing is summoned and nothing is
# consumed a second time — a Detonation's echo is half of the blow its consumed
# Burn already paid for, never a second consumption. It carries no Break damage,
# Frostbind's rule for a mirrored blow. Through `take_hit`, as Arcane Echo's repeat
# is, so a barrier, a death and the recap all read it as a blow of this cast.
func _echo_fire(caster: BattleUnit, ab: Ability, tally: Dictionary) -> void:
	if caster == null or caster.dead:
		return
	if tally.is_empty():
		_log("   → Rune of the Weaver (core): the %s repeats, but it damaged nothing" % \
			ab.display_name, "#a090e0")
		return
	var echoed := 0
	for victim in tally.keys():
		if not is_instance_valid(victim) or victim.dead:
			continue
		var dmg := int(round(int(tally[victim]) * Classes.ECHO_SHARE))
		if dmg <= 0:
			continue
		_dmg_frame(caster, ab.display_name)
		dmg = _rootbound_precut(victim, dmg)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
		var res: Dictionary = victim.take_hit(dmg, 0)
		victim.float_text("%d Repeat" % dmg, Color(0.78, 0.62, 1.0))
		_stat("dmg_hero_" + _contrib_name(caster), dmg)
		echoed += dmg
		if res.died:
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % victim.unit_name)
			_log("† %s dies" % victim.unit_name, "#e05050")
			_on_enemy_death(victim)
	if echoed > 0:
		_log("   → Rune of the Weaver (core): the %s repeats for %d" % [ab.display_name, echoed],
			"#a090e0")
		await _wait(0.15)


# FORGE BODY'S SECOND HALF (BATCH BS §3): the damage the node PREVENTED is
# dealt to a random BURNING enemy as fire — the lane's whole accumulated
# defence converted into offence, which is what makes it a row 8 rather than a
# fifth mitigation term.
#
# ITS OWN FUNCTION FOR TWO REASONS, both load-bearing. (1) It is called from
# INSIDE `_resolve`'s strike-target block, and `_dmg_frame` is set at
# `_resolve`'s entry — so the frame is SAVED AND RESTORED around the throw or
# every later hit of the same cast books against Forge Body (BL §2's rule about
# re-establishing the frame after a nested resolve, arriving through a new
# door). (2) A rule buried in a 700-line strike block is a rule only a grep can
# check.
#
# IT TARGETS A BURNING ENEMY, NOT ANY ENEMY, and that is the card's text rather
# than a convenience: the mitigation it converts was itself bought by burn
# turns, so there is always one alight when the amount is non-zero. The guard
# survives for the frame in which the last burning enemy has just died.
func _forge_body_throw(hero: BattleUnit, prevented: float) -> void:
	if hero == null or battle_over or prevented <= 0.0:
		return
	var alight := enemies.filter(func(e): return _pickable(e) and e.has_status("burn"))
	if alight.is_empty():
		return
	var thrown := maxi(int(round(prevented)), 1)
	var mark: BattleUnit = alight.pick_random()
	var was_src := _dmg_src
	var was_label := _dmg_label
	var was_name := _dmg_src_name
	_dmg_frame(hero, "Forge Body", hero.unit_name)
	mark.take_tick_damage(thrown, "-%d" % thrown, Color(1.0, 0.55, 0.25))
	_stat("dmg_hero_%s" % hero.unit_name, thrown)
	_log("   → Talent: Forge Body — the blow it stopped is thrown at %s for %d" % [
		mark.unit_name, thrown], "#b0a8e0")
	if mark.dead:
		_on_enemy_death(mark)
	_dmg_frame(was_src, was_label, was_name)


func _resonance_taken_mult(u: BattleUnit) -> float:
	return 1.0 + u.resonance_taken_bonus()


# Divine Shield: applies the barrier and stamps the tree's riders on it
# (Blessed Barrier heal share; Afterglow heal on break; Warded Robes
# armor; Unyielding Aegis re-form). EVERY Divine Shield goes through
# here — Purity's blessing-carried shield included — so the "divine"
# flag (the Faith trigger) can never be missed.
# BATCH BM §2 — CREED (Devout, Faith row 8). BI §1 made the held half read a
# DERIVED quantity (`faith_peak`) rather than the meter, precisely so a second
# axis could exist without fighting the release. This is that second axis and
# it obeys the same rule: it touches NO frequency term (the lane holds three
# already) and reads DEPTH ACROSS THE PARTY instead — every hero is paid at
# the highest peak anyone reached. ONE function, and both faith read sites
# call it, so the damage half and the mitigation half can never disagree.
func _faith_paid_peak(holder: BattleUnit) -> int:
	var mine := holder.faith_peak
	var dv := _living_devout()
	if dv == null or dv.creed <= 0:
		return mine
	var best := mine
	for h in heroes:
		if not h.dead and not h.is_companion:
			best = maxi(best, h.faith_peak)
	return best


# Removes a beast from the field entirely (replaced, or a corpse cleaned
# up by the next call). Its plate goes with it — a corpse's lingers only
# until then.
func _free_beast(hunter: BattleUnit, comp: BattleUnit) -> void:
	hunter.beasts.erase(comp)
	if not is_instance_valid(comp):
		return
	companions.erase(comp)
	_sync_soul_bond(hunter)
	comp.free_plate()
	comp.queue_free()


#
# BATCH GH — `returning` FIELDS A BEAST THAT WAS STANDING WHEN THE FIGHT WAS QUIT
# (`_return_standing_beasts`, at the spawn). It is the same body built the same
# way — the one place a body reaches the field stays this one — without the
# call: no announcement, no arrival gain, no Shared Devotion and no arrival
# effect, because the call already happened in the fight the party walked away
# from, and a fresh one would hand a quitter an arrival against a fresh warband.
func _do_summon(hunter: BattleUnit, kind: String, target: BattleUnit = null,
		returning := false) -> void:
	# Fallen beasts leave the field on the next call, exactly as the
	# single-beast flow always did.
	for old in hunter.beasts.duplicate():
		if not is_instance_valid(old) or old.dead:
			_free_beast(hunter, old)
	var was_swap := false
	_swapped_free = false
	# BATCH CH — SUCCESSION reads the OUTGOING bond, so it has to be captured
	# before `_free_beast` takes the body off the field. The meter itself lives on
	# the HUNTER's dict and survives a swap untouched (BO §5 corrected exactly this
	# premise: a swap has never cost Loyalty) — what the card changes is what the
	# ARRIVING kind starts from, which for a kind never fielded is nothing at all.
	var sc_out_loyalty := 0
	if _beasts(hunter).size() >= _beast_cap(hunter):
		# BATCH BB §1: the shallower bond is the one that breaks — one rule,
		# one implementation, and `_swap_victim` carries the reason.
		was_swap = true
		_swapped_free = hunter.free_swap > 0
		var sc_victim: BattleUnit = _swap_victim(hunter)
		if sc_victim != null:
			sc_out_loyalty = int(hunter.loyalty.get(sc_victim.companion_kind, 0))
		_free_beast(hunter, sc_victim)
	# THE HANDOVER ITSELF, and it RAISES rather than assigns. A returning beast
	# already keeps whatever it earned, so an assignment would let a rotation into
	# a deep bond LOWER it — a card sold on carrying the bond forward quietly
	# costing depth, which is the one way it could be worse than not holding it.
	# It is placed above `prior_l` so Ursus's per-stack health gift reads the
	# handed-on meter rather than the one it replaced.
	if was_swap and sc_out_loyalty > 0 and hunter.has_status("succession"):
		var sc_share: int = maxi(hunter.status_power("succession"), 0)
		var sc_carry: int = sc_out_loyalty * sc_share / 100
		if sc_carry > int(hunter.loyalty.get(kind, 0)):
			hunter.loyalty[kind] = sc_carry
			_log("   → Succession: the bond is handed on — %s arrives holding %d Loyalty" % [
				kind.capitalize(), sc_carry], "#e0a050")
	if was_swap and hunter.wild_rotation == 0:
		# Quick Whistle shaves the shared swap cooldown; the node shaves all
		# of it (the floor is zero — "no cooldown" has to be reachable).
		hunter.cooldowns["Swap Companion"] = maxi(
			SWAP_COOLDOWN - hunter.quick_whistle_ranks
				- hunter.rune_quick_whistle_ranks, 0)
		if hunter.cooldowns["Swap Companion"] == 0:
			hunter.cooldowns.erase("Swap Companion")
	# No Beast Left: an armed free call is consumed by this summon.
	if hunter.free_summons > 0:
		hunter.free_summons -= 1
		_log("   → None Left Behind: the call costs nothing (%d left)" % \
			hunter.free_summons, "#b0a8e0")
		# ...and the beast it calls arrives already devoted.
		if hunter.no_beast_left_loyalty > int(hunter.loyalty.get(kind, 0)):
			hunter.loyalty[kind] = hunter.no_beast_left_loyalty
	var stats: Array = COMPANION_STATS[kind]
	# Lone Bond: the one beast of the fight arrives deep in the bond.
	if hunter.lone_bond > 0 and int(hunter.loyalty.get(kind, 0)) < hunter.lone_bond:
		hunter.loyalty[kind] = hunter.lone_bond
	# BATCH EZ §4 — THE SECOND WHISTLE. Every summon fields its beast with 3
	# Loyalty already earned. **IT RAISES RATHER THAN ASSIGNS**, which is
	# Succession's own discipline four blocks up and is load-bearing for the
	# same reason: a returning beast already keeps what it earned, so an
	# assignment would let a re-call into a deep bond LOWER it — a rune sold on
	# arriving devoted quietly costing depth.
	#
	# **IT NAMES THE CARD EVERY HUNTER BUT THE SHARPSHOOTER HOLDS** — Summon
	# Companion, the class kit's since HB (the three summons were Pack Bond's
	# enablers until then), so no draft can take the thing it reads away; its
	# three calls all come through here.
	if hunter.rune_second_whistle > int(hunter.loyalty.get(kind, 0)):
		hunter.loyalty[kind] = hunter.rune_second_whistle
	# BATCH EZ §4 — THE SHARED SCENT. Loyalty carries to the NEXT companion when
	# one dies: `_on_beast_death` banks the fallen meter on the hunter and this
	# is where it is spent. **IT IS SPENT, NOT COPIED** — the bank is cleared
	# here, so one death pays one arrival and a Beastmaster cannot ride a single
	# fallen bond through a whole rotation.
	#
	# **AND IT RAISES, FOR SUCCESSION'S REASON.** A beast returning to a deeper
	# bond than the one that fell keeps its own.
	if hunter.rune_shared_scent > 0 and hunter.shared_scent_bank > 0:
		if hunter.shared_scent_bank > int(hunter.loyalty.get(kind, 0)):
			hunter.loyalty[kind] = hunter.shared_scent_bank
			_log("   → Shared Scent: the pack remembers — %s arrives holding %d Loyalty" % [
				kind.capitalize(), hunter.shared_scent_bank], "#e0a050")
		hunter.shared_scent_bank = 0
	# Returning beasts keep their Loyalty; Ursus carries its HP gift too.
	var prior_l: int = int(hunter.loyalty.get(kind, 0))
	# Beast Within grows the base. (The flat `companion_hp_bonus` that used to
	# ride on top lost its last writer in the AY re-author and was deleted in
	# Batch BJ §1 — a field nothing can write goes, the BA rule.)
	var base_hp: int = int(round(stats[0] * (1.0 + hunter.companion_hp_pct
		+ hunter.rune_companion_hp_pct)))
	if kind == "ursus":
		base_hp += int(round(stats[0] * 0.03)) * prior_l
	var cfg := {"unit_name": kind.capitalize(), "is_hero": true, "sheet_dir": "sphere",
		"sprite_scale": 1.4, "max_hp": base_hp,
		"attack": hunter.attack,  # beast blows scale with their master
		"armor": hunter.armor, "speed": hunter.speed, "stability": hunter.stability,
		"constitution": hunter.constitution, "abilities": []}
	# Plate slots continue the hero stack: the first free one below the party.
	var plate_slot := heroes.size()
	var used_slots: Array = hunter.beasts.map(
		func(b): return int(b.get_meta("plate_slot", -1)))
	while plate_slot in used_slots:
		plate_slot += 1
	# feat/1080p — a beast takes its own place in the rows (`COMPANION_SLOTS`), by the plate it takes after the party's.
	var comp := _make_unit(cfg, COMPANION_SLOTS[clampi(plate_slot - heroes.size(), 0, COMPANION_SLOTS.size() - 1)],
		stats[1], _hero_plate_pos(plate_slot))
	comp.set_meta("plate_slot", plate_slot)
	comp.is_companion = true
	comp.companion_kind = kind
	comp.pack_master = hunter
	comp.crit_bonus = hunter.crit_bonus
	comp.companion_power = hunter.companion_power
	# BATCH GW §1 — THE SHARED HIDE CROSSES HERE, AND IT HAD NEVER CROSSED
	# ANYWHERE. `Talents.apply_payload` writes every `rune_` field onto the HERO
	# at the spawn, and `_shared_hide_mult` reads `comp.rune_shared_hide` — so
	# from the day the rune shipped at EZ a hunter's flag sat on the hunter, the
	# companion's copy stayed 0, and a 100g rune multiplied a beast's blow by
	# exactly 1.0000 for everyone who bought it (GV §3c measured it: 15 damage
	# dealt in all four of its arms).
	#
	# **IT SITS WITH `crit_bonus` AND `companion_power` BECAUSE THOSE ARE THE
	# PRECEDENT**, not beside the cfg above it: the cfg is the BODY the beast is
	# built from (its health, its sheet, its stats) and these three lines are the
	# hunter's own terms handed across. A field added to the cfg would also have
	# to be declared on every other `_make_unit` caller.
	#
	# **AND IT IS THE ONLY `rune_` FIELD THAT CROSSES.** GW §1b traced all 120 of
	# them to every line that reads them: this is the one whose read site takes a
	# COMPANION as its receiver and whose rune a Hunter can hold. The others are
	# read off the hunter (`rune_bared_fang` four screens down, `rune_second_whistle`
	# above), or off a unit a companion can be but for a rune no Hunter can own,
	# or behind a guard a companion can never satisfy — `has_engine` above all,
	# because a companion holds no engine.
	comp.rune_shared_hide = hunter.rune_shared_hide
	# Batch AQ §4: the beast joins a fight that is ALREADY under a bargain.
	# _apply_battle_modifier walks heroes + enemies at spawn, and a companion
	# exists at neither moment — so before this line a summoned beast was the
	# only unit on the field the modifier did not bind. It sits beside the
	# armor / Stability / crit copies above because those are the existing
	# precedent for "inherit the state of the fight". `inherited` is true: the
	# Attack it just copied off the hunter already carries Feverish or the Thin
	# Veil, and stamping it twice would double it.
	var comp_mod := _active_modifier()
	if comp_mod != "":
		_stamp_modifier(comp, comp_mod, true)
	comp.next_time = INF  # never drawn a turn from the timeline
	# BATCH BV — BLOODBOND. Wired at the ONE place a companion is built, so a
	# beast summoned mid-fight is covered by a guard placed before it arrived —
	# the guard is sworn to the BOND, not to whichever animal happened to be
	# standing at the time. `_on_bloodbond_guard` decides whether it fires.
	comp.bloodbond_cb = _on_bloodbond_guard
	companions.append(comp)
	hunter.beasts.append(comp)
	if not returning:
		_sfx("heal", -7.0, 0.6)
		_message("%s answers the call!" % comp.unit_name)
		_log("%s %s %s" % [hunter.unit_name,
			"swaps in" if was_swap else "summons", comp.unit_name], "#70d878")
		# BJ §3a: the SWAP is the Beastmaster's signature moment — the rotation
		# his capstone lane is named for — not the plain summon.
		if was_swap:
			_sig("pack")
	# The wolf and the eagle are permanently Elusive (enemies miss them more).
	if kind in ["canis", "aguila"]:
		var el_info: Array = STATUS_INFO["elusive"]
		comp.add_status("elusive", el_info[0], el_info[1], el_info[2], -1, el_info[3])
	# BATCH HF — the boar arrives showing its rhythm at 0 of 3: a fresh body.
	if kind == "aper":
		_stamp_aper_rhythm(comp)
	# Feral Momentum / Menagerie bookkeeping: this beast has been fielded.
	hunter.kinds_summoned[kind] = true
	# Lone Bond's gate: only a REAL summon spends the one beast. Call of the
	# Wild writes kinds_summoned for the talents above but never comes
	# through here, so it can no longer lock the hunter out of summoning.
	hunter.beast_committed = true
	# Ancient Pact: the beast is beyond all mending.
	if hunter.ancient_pact > 0:
		comp.no_heals = true
	# BATCH EZ §4 — THE BARED FANG'S COST, AND IT IS ANCIENT PACT'S OWN FIELD
	# RATHER THAN A SECOND ONE. `no_heals` sits at the top of `heal_amount`
	# with the absolute refusals, so "the companion cannot be healed" is a RULE
	# and not an amount — which is the same reading Unmaking and Weight of Ruin
	# already ship. A second field would be a second answer to one question.
	if hunter.rune_bared_fang > 0.0:
		comp.no_heals = true
	# One Soul: the hunter and EVERY beast he fields share every wound.
	_sync_soul_bond(hunter)
	# BATCH GH — a returning beast stops here: the body is fielded, its chip is
	# drawn, and nothing below is a thing it has not already done once.
	if returning:
		_stamp_loyalty_chip(hunter, comp)
		return
	# BATCH GH — and a beast called in is on the save as it lands, so a quit
	# before the arrival resolves does not leave the call paid for and the beast
	# gone.
	_bank_party_losses()
	# Lone Bond seats its beast deep instead of granting the arrival gain.
	if hunter.lone_bond == 0:
		_gain_loyalty(hunter, kind)
	# Shared Devotion: the whole pack feels the call, the arriving beast
	# included — "not only the arriving one" is the node's whole sentence.
	if hunter.shared_devotion > 0:
		for k2 in ["ursus", "canis", "aguila"]:
			_gain_loyalty(hunter, k2, hunter.shared_devotion)
	_stamp_loyalty_chip(hunter, comp)
	await _wait(0.5)
	await _arrival_effect(hunter, comp, target)


# Summon-and-swap arrival effects: the beast announces itself.
func _arrival_effect(hunter: BattleUnit, comp: BattleUnit,
		target: BattleUnit) -> void:
	await _arrival_for_kind(hunter, comp.companion_kind, comp, target)


# The arrival itself, per beast. `body` is the summoned unit — null when a
# spirit answers Call of the Wild (self-buffs are skipped; taunts land on
# the active companion if one stands, else on the hunter). Herald widens
# every arrival to an extra target.
func _arrival_for_kind(hunter: BattleUnit, kind: String, body: BattleUnit,
		target: BattleUnit) -> void:
	var caller_name: String = body.unit_name if body != null else kind.capitalize()
	match kind:
		"ursus":
			# Guardian's Roar: taunt the weakest enemy (preferring one not
			# already taunted); a real bear digs in for 2 turns.
			var pool := enemies.filter(func(e): return _pickable(e))
			if pool.is_empty():
				return
			_sfx("break", -6.0, 0.8)
			_message("%s: GUARDIAN'S ROAR!" % caller_name)
			var taunts := 1 + hunter.herald
			var h_idx := heroes.find(hunter)
			var taunted_names: Array = []
			for _t in taunts:
				var fresh := pool.filter(func(e): return not e.dead \
					and not e.has_status("mocked"))
				if fresh.is_empty():
					break
				var tgt: BattleUnit = _lowest_hp(fresh)
				if h_idx >= 0:
					# Companion taunts encode as 100 + the hunter's index; a
					# bodiless roar pulls to the active beast, else the hunter.
					# BATCH DJ §1 — THE SOURCE IS THE ROARER AND THE POWER IS THE
					# PULL, and they are not the same question. A bear on the
					# field roared it; a bodiless roar (Call of the Wild) has no
					# beast to credit, so it is the hunter's.
					var gr_src: BattleUnit = body if body != null else hunter
					if body != null or not _beasts(hunter).is_empty():
						_apply_status(tgt, "mocked", 2, 100 + h_idx, 0, gr_src)
					else:
						_apply_status(tgt, "mocked", 2, h_idx, 0, gr_src)
				taunted_names.append(tgt.unit_name)
			if body != null:
				_apply_status(body, "roar", 2)
			_log("%s: Guardian's Roar — %s taunted%s" % [caller_name,
				", ".join(taunted_names), "; the bear digs in" if body != null \
				else ""], "#e0a050")
		"canis":
			# Bloodhowl: open wounds across the whole warband (Herald doubles
			# the Bleed on the bloodiest enemy).
			_sfx("crit", -6.0, 0.6)
			_message("%s: BLOODHOWL!" % caller_name)
			_log("%s: Bloodhowl — 15 Bleed to every enemy" % caller_name,
				"#e05050")
			# Herald widens it to the `herald` bloodiest enemies.
			var howl_live: Array = enemies.filter(func(en): return _pickable(en))
			var bloodiest: Array = howl_live.duplicate()
			bloodiest.sort_custom(
				func(a, b): return a.bleed_buildup > b.bleed_buildup)
			bloodiest = bloodiest.slice(0, hunter.herald)
			for e in howl_live:
				_add_bleed_with_burst(e, 30 if e in bloodiest else 15)
			if not bloodiest.is_empty():
				_log("   → Herald: the howl bleeds %s twice as deep" % \
					", ".join(bloodiest.map(func(e): return e.unit_name)),
					"#e05050")
		"aguila":
			# The eagle dives a chosen enemy: 15% of the hunter's Attack,
			# Dazed (Herald: a second dive on the weakest other enemy).
			var dive: BattleUnit = target
			if dive == null or not _pickable(dive) or dive.is_hero:
				var foes := enemies.filter(func(e): return _pickable(e))
				dive = null if foes.is_empty() else _lowest_hp(foes)
			if dive == null:
				return
			var dives: Array = [dive]
			for _extra in hunter.herald:
				var others := enemies.filter(
					func(e): return _pickable(e) and not dives.has(e))
				if others.is_empty():
					break
				dives.append(_lowest_hp(others))
			for d in dives:
				if d.dead:
					continue
				_sfx("crit", -8.0, 1.3)
				_message("%s dives %s!" % [caller_name, d.unit_name])
				if body != null:
					await _companion_hit(body, d, 0.15 * hunter.attack, 0)
				else:
					await _ghost_hit(hunter, kind, d, 0.15 * hunter.attack)
				if not d.dead:
					# BATCH DJ §1 — whoever actually dived: the eagle if one
					# stands, else the hunter whose spirit answered.
					_apply_status(d, "dazed", 2, 0, 0,
						body if body != null else hunter)
					_log("   → %s is Dazed by the dive" % d.unit_name, "#e0a050")


# A bodiless beast's blow (Call of the Wild): hunter-statted, Loyalty and
# Momentum honored, Aguila's armor-piercing gift included.
func _ghost_hit(hunter: BattleUnit, kind: String, victim: BattleUnit,
		dmg: float) -> void:
	if victim == null or victim.dead:
		return
	var l: int = int(hunter.loyalty.get(kind, 0))
	# BATCH EU §1 — THE TWO READS OF THIS METER IN THIS FUNCTION FALL ON
	# OPPOSITE SIDES OF THE SPLIT AND THAT IS WHY THEY ARE TWO NAMES NOW. The
	# strike step is a PAYOUT (it converts, exactly as `_comp_dmg_mult` does —
	# the bodiless blow is the same blow); AGUILA'S ARMOR PIERCE IS A RAW-STACK
	# READER and keeps the whole meter (ER §1d). One `l` serving both would
	# have silently converted the pierce, which nothing ruled.
	var paid: int = _bond_paid(hunter, kind, l)
	var raw := dmg * (1.0 + (0.05 + 0.01 * (hunter.wild_communion_step
		+ hunter.rune_wild_communion_step)) * paid) \
		* randf_range(0.9, 1.1)
	if hunter.momentum_ranks + hunter.rune_momentum_ranks > 0 \
			and hunter.kinds_summoned.size() > 0:
		raw *= 1.0 + 0.01 * (hunter.momentum_ranks + hunter.rune_momentum_ranks) \
			* hunter.kinds_summoned.size()
	# BATCH EW: named so the roll and the surplus read ONE value. A bodiless
	# blow carries the hunter's own crit chance and NOT the party boon, so this
	# total is two terms since feat/shared-mechanics (a Broken target's 25% is gone) and reaches 1.0 nowhere (EW §0) —
	# the call is here so the rule holds if a later term changes that.
	var gh_chance := CRIT_CHANCE + hunter.crit_bonus
	var is_crit := randf() < gh_chance
	if is_crit:
		raw *= 1.5 + _crit_excess_mult(gh_chance)
	raw *= 1.0 - float(victim.resists.get("physical", 0.0))
	var pen := clampf(((0.20 * l) if kind == "aguila" else 0.0), 0.0, 1.0)
	var gh_armor := victim.effective_armor() * (1.0 - pen)
	var final := maxi(int(round(raw * (1.0 - gh_armor))), 1)
	final = _rootbound_precut(victim, final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
	var result: Dictionary = victim.take_hit(final, 0)
	# BATCH BB §4 — A BODILESS BLOW IS STILL THE HUNTER'S BLOW. AY §0 found this
	# site booking NOTHING and correctly reported rather than fixed it, which
	# left a Beastmaster who earned Call of the Wild measured dishonestly. It
	# resolves the credit exactly the way `_companion_hit` does (`comp_credit`),
	# so the two sites cannot drift; here the spirit has no body, so the hunter
	# IS the credit. NO BREAK DAMAGE IS BOOKED because none is dealt — the
	# `take_hit` above passes a hardcoded pressure of 0, checked at the site
	# rather than assumed, so there is no `_stat_bd` half to mirror.
	if not victim.is_hero:
		var ghost_credit: BattleUnit = hunter
		_stat("dmg_hero_" + ghost_credit.unit_name, final)
	_sfx("crit" if is_crit else "hit", -6.0, 1.2)
	victim.float_text("%d%s" % [final, "!" if is_crit else ""],
		Color(0.7, 0.85, 1.0), is_crit)
	_log("The spirit of %s strikes %s for %d%s" % [kind.capitalize(),
		victim.unit_name, final, " CRIT" if is_crit else ""], "#9ab8e0")
	if result.died:
		_stat("enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % victim.unit_name)
		_log("† %s dies" % victim.unit_name, "#e05050")
		_on_enemy_death(victim)
	await _wait(0.3)


# One companion attack. `mult` scales damage (every caller passes 1.0); `boosted`
# doubles the special effect (doubled Bleed, Exposed twice as long). Loyalty
# feeds every blow: +5% per stack, plus the beast's own gift.
func _companion_strike(comp: BattleUnit, victim: BattleUnit, mult: float,
		boosted: bool) -> void:
	if comp == null or comp.dead or victim == null or victim.dead:
		return
	var l: int = 0
	if comp.pack_master != null:
		l = int(comp.pack_master.loyalty.get(comp.companion_kind, 0))
	var dmg_mult := mult * _comp_dmg_mult(comp)
	# Beast blows are a % of the companion's Attack (inherited from the
	# hunter, node scaling included): Ursus 10% + adjacent, Canis 20%,
	# Aguila 20%.
	match comp.companion_kind:
		"ursus":
			await _companion_hit(comp, victim, 0.10 * comp.attack * dmg_mult, 0)
			# The bear's sweep also mauls the enemies beside the target.
			for adj in _adjacent_enemies(victim):
				if not adj.dead:
					await _companion_hit(comp, adj, 0.10 * comp.attack * dmg_mult, 0)
		"canis":
			await _companion_hit(comp, victim, 0.20 * comp.attack * dmg_mult, 0)
			# The wolf always worries the wound open (+2 Bleed per Loyalty;
			# +10 more while its Wrath rides).
			if not victim.dead:
				var wolf_bleed := (20 + 2 * l \
					+ (10 if comp.has_status("bestial") else 0)) \
					* (2 if boosted else 1)
				_add_bleed_with_burst(victim, wolf_bleed)
		"aguila":
			await _companion_hit(comp, victim, 0.20 * comp.attack * dmg_mult, 0,
				0.20 * l)
			# Every eagle strike lays the prey open — and Blinds under Wrath.
			# BATCH DJ §1 — THE EAGLE IS THE SOURCE, and this is the pair the
			# whole batch is named after: DH's Harvest clause promised a bonus
			# for "a wound an ALLY opened" and Aguila's Exposed is the one it
			# was written around.
			if not victim.dead:
				_apply_status(victim, "exposed", 4 if boosted else 2, 0, 0, comp)
				if comp.has_status("bestial"):
					_apply_status(victim, "blind", 2, 0, 0, comp)
		"aper":
			# BATCH HF — THE BOAR CHARGES, AND EVERY THIRD STRIKE STUNS ITS TARGET
			# FOR ONE TURN. **THE RHYTHM IS FIXED AND NEVER SHORTENS** (ruled: a stun
			# that tightened with the bond would end at a boar that locks a room),
			# and it is DETERMINISTIC ON PURPOSE, so the player can see which charge
			# stuns and hold Powershot for it — the chip below says it. Every charge
			# counts, on the body (`aper_strikes`: a fresh summon, a swap and a new
			# fight each start it over). **A BOSS RESISTS UNTIL BROKEN**, Pommel
			# Strike's rule exactly — the refusal in `_apply_status`, reached by not
			# forcing; the charge still counts, so a boss is not stun-locked by a pet.
			# **LOYALTY RAISES ITS CHARGE**: the strike step every companion takes
			# (`dmg_mult`) and, under Pack Bond, its boon — its own charge, 15% harder
			# a curve step (PROPOSED: the wolf's 15%); the stun stays every third.
			var ap_boon := 0.0
			if comp.pack_master != null:
				ap_boon = APER_BOON_PCT * _bond_mult(comp.pack_master, "aper")
			await _companion_hit(comp, victim, APER_CHARGE_PCT * comp.attack * dmg_mult
				* (1.0 + ap_boon), 0)
			comp.aper_strikes += 1
			if comp.aper_strikes % APER_STUN_EVERY == 0 and not victim.dead:
				_apply_status(victim, "stunned", APER_STUN_TURNS, 0, 0, comp)
				if victim.has_status("stunned"):
					_log("   → %s's third charge STUNS %s" % [comp.unit_name,
						victim.unit_name], "#e0a050")
			_stamp_aper_rhythm(comp)


# All beasts deal physical damage using the hunter's inherited crit chance.
# `pen` ignores that share of the victim's armor (Aguila's Loyalty gift).
# ══ BATCH EZ §4 — THE SHARED HIDE, AND WHAT IT COULD AND COULD NOT BE ══════
#
# **THE RULING WAS "THE COMPANION INHERITS EVERYTHING — THE FULL HERO
# MULTIPLIER BLOCK, NOT A SHARE AND NOT A NAMED LIST", AND WHAT SHIPPED IS A
# NAMED LIST. THAT IS THE BATCH'S SHARPEST DIVERGENCE AND IT IS SAID HERE
# RATHER THAN LEFT TO BE FOUND.** The reason is structural: the hero block is
# ~84 terms written INLINE inside `_resolve_ability`'s strike loop, interleaved
# with reads of `ab` (the Ability), of `strike_target`, of `grade` and of local
# state built forty lines earlier. There is no function to call and no
# expression to reuse — extracting one is a refactor of the largest function in
# the project, and this batch's own charter forbids moving an ability, a
# magnitude or a constant. **`docs/reports/EZ.md` §4b carries the term-by-term
# reading the brief asked for, and names the gap in both directions.**
#
# ── WHAT THIS LIST IS, AND WHY IT IS THE RIGHT LIST TO HAVE ────────────────
# **EVERY TERM HERE IS A BUFF THE COMPANION ALREADY WEARS AND HAS NEVER READ.**
# That is DK's measurement made actionable: Empower attached to a beast
# perfectly — chip, tooltip and all — and paid exactly 1.0000, because
# `_companion_hit` reads none of them. So the population is not "the hero's
# terms handed to the beast"; it is "the terms the beast is ALREADY CARRYING
# and was silently ignoring", which is a set this function can be complete
# over. **It is read off the COMPANION**, not off the hunter, so a party buff
# that missed the beast is honestly worth nothing and one that landed pays.
#
# **AND THE HUNTER'S OWN TWO ARE HERE TOO** — Last Howl and Vengeance's
# `vengeance_dmg` are fields rather than statuses and live on him, and both are
# by construction about a companion that died, which is exactly the thing a
# rune called the Shared Hide should carry across.
#
# ── WHAT IT CANNOT REACH, REGARDLESS OF THIS RUNE ──────────────────────────
# **A TERM THE BEAST CANNOT BE GIVEN IS NOT TURNED ON BY THIS RUNE.** DU §2
# enumerated the block and found 76 of its 78 absent terms unreachable BY
# SHAPE, and the shape is in `_companion_hit`'s signature: it takes a float and
# not an `Ability`, so 26 ability-keyed terms cannot apply; a companion's
# `passive_id` is always the empty string (10 more); and a companion is never
# allocated a tree, so every talent-rank field on one is zero (20 more). **This
# rune does not change any of that and does not pretend to.**
func _shared_hide_mult(comp: BattleUnit) -> float:
	if comp == null or comp.rune_shared_hide <= 0:
		return 1.0
	var m := 1.0
	# The five party/self buff statuses that read as a flat multiplier —
	# `has_status` and a literal, exactly as the strike loop writes them.
	if comp.has_status("surge"):
		m *= 1.2
	if comp.has_status("empower"):
		m *= 1.25
	if comp.has_status("blood_price"):
		m *= 1.25
	if comp.has_status("hexed"):
		m *= 0.85
	# ...and the five that carry their number ON the status, which is the one
	# implementation of "this unit deals N% more damage" the file already has.
	for sid in ["battle_shout", "warcry", "bring_it_down", "reckless_abandon",
			"tempo"]:
		if comp.has_status(sid):
			m *= 1.0 + comp.status_power(sid) / 100.0
	# The hunter's own two. Both are about a bond that ALREADY BROKE, which is
	# why a rune sharing the hide is the item that carries them onto the animal
	# standing in the fallen one's place.
	var pm: BattleUnit = comp.pack_master
	if pm != null and not pm.dead:
		if pm.last_howl_dmg > 0:
			m *= 1.0 + pm.last_howl_dmg / 100.0
		if pm.has_status("vengeance") and pm.vengeance_dmg > 0:
			m *= 1.0 + 0.01 * pm.vengeance_dmg
	return m


func _companion_hit(comp: BattleUnit, victim: BattleUnit, dmg: float, pr: int,
		pen := 0.0) -> void:
	if victim == null or victim.dead:
		return
	var raw := (dmg + comp.companion_power) * randf_range(_volley_floor(comp.pack_master, victim), 1.1)
	# BATCH EW: named so the roll and the surplus read ONE value. The companion
	# inherits `crit_bonus` from its hunter (`_spawn_companion`) and wears none of
	# the strike loop's other terms, so this total is two terms as well (feat/shared-mechanics took the Broken 25%).
	var ch_chance := CRIT_CHANCE + comp.crit_bonus
	var is_crit := randf() < ch_chance
	if is_crit:
		raw *= 1.5 + _crit_excess_mult(ch_chance)
	# BATCH DU §2/§3 — THE TWO TERMS OF THE HERO STRIKE LOOP'S EIGHTY-FOUR THAT
	# A COMPANION CAN ACTUALLY WEAR. DT enumerated that block and found 78
	# genuinely absent from this function; SEVENTY-SIX ARE UNREACHABLE BY SHAPE
	# RATHER THAN BY OVERSIGHT, and the shape is in this signature — it takes a
	# float and not an `Ability`, so 26 ability-keyed terms cannot apply; a
	# companion's `passive_id` is always the empty string (10 more); and every
	# talent-rank field on one is always zero, because a companion is never
	# allocated a tree (20 more). A TERM NOTHING CAN RECEIVE IS A NON-ISSUE, so
	# the loop is deliberately NOT widened generally: a general widening would
	# hang visible chips on a companion that change nothing, which is worse than
	# the narrow miss because it reads as working.
	#
	# THESE TWO ARE DIFFERENT. Both attach to a live companion today, both hang
	# a chip, and before this batch both moved nothing — measured at 40 seeded
	# blows, ratio 1.0000 on each.
	#
	# CRIPPLE IS AN *ENEMY'S* EFFECT FAILING, WHICH IS WHY IT IS REPAIRED HERE
	# WHERE DK RULED A PARTY-WIDE BUFF TO *TEXT* INSTEAD. `_choose_enemy_action`
	# picks its target from `_hero_side()`, which holds the living companion,
	# and `_apply_status` lands the rider on whatever was struck with no
	# companion filter — so the Wolfrider's Ride-by Slash and the Grave Totem's
	# Grasping Roots each landed a -25% that paid nothing, in the PLAYER's
	# favour. A dead player card is a dead card; a dead enemy debuff is an
	# exploit, and that is the whole distinction.
	#
	# CHILLED REACHES A COMPANION THROUGH THE HOARFROST MODIFIER, which stamps a
	# summoned one deliberately (AQ §4 — it joins a fight already under a
	# bargain) on a branch that carries no `inherited` guard. **MEASURED AT ONE
	# STACK, AND ONE IS THE CEILING IN PRACTICE**: every other application of
	# this status in the file targets an enemy, so the `>= 3` arm below is
	# UNREACHABLE on this path today. It is written anyway rather than dropped —
	# the hero loop's two chilled terms are one rule, and half a rule here is
	# the next thing to diverge — and the stack count was NOT raised to make it
	# reachable, which would be authoring rather than repair.
	#
	# `type_dmg_bonus` IS DELIBERATELY NOT READ, AND IT IS INERT TWICE OVER. The
	# Tinderbox modifier could write a fire bonus onto a companion until IZ §5
	# removed it, and nothing does now; and a
	# companion's blow carries no damage type at all — see the flat physical
	# resist read below — so the term would find nothing to apply to. Fixing
	# half of that would read as working while paying exactly what it pays now.
	# BATCH EZ §4 — THE SHARED HIDE and THE BARED FANG, the two runes that move
	# this line. The hide is the whole block above; the fang is a flat +30% and
	# is paid for with `no_heals` at the summon. **THEY COMPOSE**: a Beastmaster
	# holding both gets both, and neither reads the other.
	raw *= _shared_hide_mult(comp)
	var bf_pm: BattleUnit = comp.pack_master
	if bf_pm != null and bf_pm.rune_bared_fang > 0.0:
		raw *= 1.0 + bf_pm.rune_bared_fang
	if comp.has_status("cripple"):
		raw *= 0.75
	var comp_chill := comp.status_stacks("chilled")
	if comp_chill >= 3:
		raw *= 0.85
	if comp_chill > 0:
		raw *= 1.0 - 0.01 * _max_hero_rank("hungering_ranks",
			"rune_hungering_ranks") * comp_chill
	# Mark of the Hunt: the pack tears at the marked prey.
	var pm: BattleUnit = comp.pack_master
	if pm != null and victim.has_status("hunt_mark") \
			and victim.status_power("hunt_mark") == heroes.find(pm):
		raw *= 1.25
	# BATCH BR — HUNTER'S MARK reaches the beast too, through the SAME
	# function the strike loop calls. A second literal here is how the two
	# paths would eventually disagree about what a mark is worth.
	raw *= _party_mark_mult(victim)
	# BATCH GO — and Common Foe's quarry (the Tracker's until KB) reaches it the same way: "every ally".
	raw *= _quarry_mult(victim)
	# Necrosis: poisoned enemies take more from ALL sources — a beast's jaws
	# included. ADDITIVE (Batch BA): the counter is percentage points.
	if victim.has_status("poison"):
		var nec_c := _living_hero_with("necrosis")
		if nec_c != null:
			raw *= 1.0 + 0.01 * nec_c.necrosis
	raw *= 1.0 - float(victim.resists.get("physical", 0.0))
	var comp_armor := victim.effective_armor() * (1.0 - clampf(pen, 0.0, 1.0))
	var final := maxi(int(round(raw * (1.0 - comp_armor))), 1)
	final = _rootbound_precut(victim, final)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
	var result: Dictionary = victim.take_hit(final, pr)
	# BATCH KB — VOLLEY: a companion's blow is an arrow (the designer's), and it never misses.
	var vb_share := _volley_arrow(comp.pack_master, victim, true)
	if vb_share > 0 and not victim.dead:
		_add_bleed_with_burst(victim, vb_share)
	# Sim bookkeeping: the beast's damage is the hunter's damage.
	if not victim.is_hero:
		var comp_credit: BattleUnit = pm if pm != null else comp
		_stat("dmg_hero_" + comp_credit.unit_name, final)
		if pr > 0:
			_stat_bd(comp_credit, pr)
	_sfx("crit" if is_crit else "hit", -4.0 if is_crit else -7.0, 1.1)
	victim.float_text("%d%s" % [final, "!" if is_crit else ""],
		Color(1.0, 0.45, 0.15) if is_crit else Color(0.9, 0.75, 0.55), is_crit)
	if not sim and not result.died:
		victim.hit_react((victim.position - comp.position).normalized())
	_log("%s: strikes %s for %d%s" % [comp.unit_name, victim.unit_name, final,
		" CRIT" if is_crit else ""], "#d8b880")
	# BATCH FO §2 — THE SHARED MARK'S COMPANION ARM. *Ally* is heroes AND
	# companions (CV §4), and a beast's blows never enter the hero strike loop —
	# so without this line the card would say the wide word and the code would
	# implement the narrow one, which is DJ §1's failure and it reports nothing.
	# **The unit here is the BLOW rather than the cast**, which is what this
	# function is: Ursus's adjacent sweep lands on other bodies, so only a blow
	# that strikes the mark itself can reach the branch inside.
	_shared_mark_focus(comp, victim)
	# Symbiosis and the Mark: the beast's blows feed the hunter's Mana.
	if pm != null and not pm.dead:
		var fed := 0
		if pm.symbiosis > 0:
			fed += int(pm.max_resource * 0.01 * pm.symbiosis)
		if victim.has_status("hunt_mark") \
				and victim.status_power("hunt_mark") == heroes.find(pm):
			fed += int(pm.max_resource * 0.03)
		if fed > 0:
			pm.resource = mini(pm.resource + fed, pm.max_resource)
			pm.refresh_bars()
	if result.broke:
		_stat("breaks_on_enemies" if not victim.is_hero else "breaks_on_heroes")
		_sfx("break", -3.0)
		_message("%s BREAKS!" % victim.unit_name)
		_log("!! %s BREAKS" % victim.unit_name, "#c070e0")
		await _break_impact()
		_shake()
	if result.died:
		_stat("hero_deaths" if victim.is_hero else "enemy_deaths")
		_sfx("death", -4.0)
		_message("%s falls!" % victim.unit_name)
		_log("† %s dies" % victim.unit_name, "#e05050")
		if not victim.is_hero:
			_on_enemy_death(victim)
	await _wait(0.35)
	# No _check_end here: the battle loop checks after the turn fully resolves
	# (ending mid-resolve reloads the scene under running code in sim mode).


# ══ BATCH FO §2 — THE RUNE OF THE SHARED MARK ══════════════════════════════
#
# **THE MARK IS `last_attack_target` AND THERE IS NO SECOND DEFINITION.**
# `_focus_mark` already reads that field for the bot's own targeting — *"a
# Sharpshooter aims everything he casts at the enemy he is already working"* —
# so *the enemy he is working* is one concept with one owner, and this rune
# reads the same field rather than deriving its own idea of a mark.
#
# **IT PAYS THROUGH `_gain_focus`, WHICH IS THE ONLY WAY IN.** Spray of Arrows'
# 50-point ceiling, the conversion-point signature and the deepest-Focus ledger
# all read the meter through that function, and a second write site would be a
# second set of rules for one meter. This function computes WHO and HOW MUCH and
# hands the number to the engine, exactly as `_pay_sequence_focus` does.
#
# **IT IS "ALLY", WHICH IS HEROES AND COMPANIONS (CV §4 / DM §3), AND THE
# COMPANION HALF IS WHY THIS IS A FUNCTION RATHER THAN A LINE.** A companion's
# blows go through `_companion_hit`, a separate damage path that never enters
# the hero strike loop — so a hook written only at the ability site would have
# implemented the narrow word while the card said the wide one, which is DJ §1's
# exact failure and it reports nothing when it happens. ONE function, BOTH
# paths, so they cannot disagree (`_metronome_left`'s precedent).
#
# **AND THE COMPANION ARM IS UNREACHABLE IN A LEGAL PARTY, WHICH IS RECORDED
# HERE RATHER THAN LEFT TO BE FOUND.** A run's party is one of each class
# (`draft_screen.ROSTER`), the Sharpshooter IS the Hunter, and since HB he is the
# one Hunter who DISMISSES the pet — every other Hunter summons from the class
# kit, and the summon door refuses a Lethal Aim holder every route to one
# (`Classes.dismisses_pet`) — so no beast can stand beside a Sharpshooter today.
# **The arm is written and DRIVEN anyway**:
# `check_fo` §2 seats both Hunter specs through the fixture and measures the
# Focus arriving off a live companion's blow, which is DK §1's rule met with a
# real measurement rather than with an argument that it cannot be measured.
#
# **THE ATTACKER IS NEVER THE HOLDER.** His own blow on his own mark is already
# paid by `_sharpshooter_focus` at 20 + Muscle Memory; paying it here as well
# would be a second write site for the same event wearing a rune's name.
func _shared_mark_focus(attacker: BattleUnit, victim: BattleUnit) -> void:
	if attacker == null or victim == null or victim.is_hero:
		return
	for h in heroes:
		if h == attacker or h.dead or h.rune_shared_mark <= 0:
			continue
		if h.second_resource_name != "Focus":
			continue
		if h.last_attack_target != victim:
			continue
		_gain_focus(h, SHARED_MARK_FOCUS)
		_log("   → Shared Mark: %s works %s's mark — +%d Focus" % [
			attacker.unit_name, h.unit_name, SHARED_MARK_FOCUS], "#a0d060")


func _on_overdraw_pressed(btn: Button) -> void:
	overdraw_armed = (overdraw_armed + 1) % (Classes.OVERDRAW_MAX_ARROWS + 1)
	if is_instance_valid(btn):
		btn.text = _overdraw_face()


func _open_live_payloads() -> void:
	for p in _live_pending:
		var pd: Dictionary = p
		var targets: Array = []
		if int(pd["seat"]) < 0:
			for h in heroes:
				if not h.is_companion:
					targets.append(h)
		elif int(pd["seat"]) < heroes.size():
			targets.append(heroes[int(pd["seat"])])
		var pay: Dictionary = pd["payload"]
		_live_stamps.append({"name": pd["name"], "who": pd["who"], "roll": pd["roll"],
			"tailed": pd["tailed"], "cond": pay.get("condition", {}),
			"stat": pay.get("stat", {}), "targets": targets, "on": false,
			"crest": int(pd["seat"]) < 0})
	_live_pending.clear()
	_live_opened = true
	_reread_live(false)
	_refresh_rune_chips()
	for e in _live_stamps:
		if not bool(e["on"]) and not bool(e["tailed"]) and int(e["roll"]) >= 0 \
				and int(e["roll"]) < _rune_roll_call.size():
			_rune_roll_call[int(e["roll"])] = "%s — %s" % [_rune_roll_call[int(e["roll"])],
				CONDITION_UNMET_LIVE_TAIL]


func _on_unit_revived(u: BattleUnit) -> void:
	_reread_wounds()  # feat/butcher-core — a Butcher risen holds them again; a Raised body's meter shows
	_reread_menders()  # feat/mender-core — and a Mender risen calls them early again
	# BATCH KE §1 — A BODY OF THE WARBAND STANDS BACK UP (a mender's Raise, Call the Drowned): the chip is re-read, so a
	# Rootbound body that stood alone wears it again. Above the hero gate, which every line below it is for.
	if u != null and not u.is_hero:
		_sync_rootbound()
	if u == null or not u.is_hero or u.is_companion:
		return
	_reread_live(true)


# `tell` is false for the opening read, which the roll call speaks for, and true at
# every door after it.
func _reread_live(tell: bool) -> void:
	if not _live_opened or _live_stamps.is_empty():
		return
	var party := _live_party()
	var touched := {}
	for e in _live_stamps:
		var now := Talents.live_condition_met(e["cond"], party)
		if now == bool(e["on"]):
			continue
		e["on"] = now
		for u in e["targets"]:
			for f in e["stat"]:
				touched["%d|%s" % [(u as BattleUnit).get_instance_id(), String(f)]] = [u, String(f)]
		if tell:
			_log("Rune: %s: %s — %s" % [e["who"], e["name"], LIVE_ON_TAIL if now else LIVE_OFF_TAIL],
				"#b0a8e0")
	var refreshed := {}
	for key in touched:
		var pair: Array = touched[key]
		_live_recompute(pair[0], pair[1])
		refreshed[pair[0]] = true
	for u2 in refreshed:
		(u2 as BattleUnit).refresh_bars()
	# BATCH JJ §5 — AND AT EVERY FALL AND RISE: Communion's count moves with who stands, whether or not its condition flips.
	if not refreshed.is_empty() or tell:
		_refresh_rune_chips()


func _live_recompute(u: BattleUnit, field: String) -> void:
	var iid := u.get_instance_id()
	var base: Dictionary = _live_base.get(iid, {})
	var last: Dictionary = _live_last.get(iid, {})
	var cur: Variant = u.get(field)
	if not base.has(field):
		base[field] = cur
	elif cur != last.get(field):
		base[field] = base[field] + (cur - last[field])
	var v: Variant = base[field]
	for e in _live_stamps:
		if bool(e["on"]) and (e["targets"] as Array).has(u) and (e["stat"] as Dictionary).has(field):
			v = v + e["stat"][field]
	if base[field] is int:
		v = int(v)
	u.set(field, v)
	last[field] = v
	_live_base[iid] = base
	_live_last[iid] = last


func _on_damage_taken(victim: BattleUnit, lost: int, hp_before: int, past_last := 0) -> void:
	if lost <= 0 or victim == null:
		return
	# BATCH KJ — FROST FURY: a body carrying an `enrage` move roars the first time a blow or a tick takes it from above
	# `ENRAGE_AT` of its health to at or under it, while it lives — once a fight (`_kj_roared`): a Fury a Dispel lifts does
	# not come back when the body is healed above its share and falls again (the page's *"The first time"*).
	if not victim.is_hero and victim.hp > 0 and not _kj_roared.has(victim) \
			and hp_before > victim.max_hp * ENRAGE_AT and victim.hp <= victim.max_hp * ENRAGE_AT \
			and victim.abilities.any(func(a): return a.special == "enrage"):
		_kj_roared[victim] = true
		_apply_status(victim, "fury", -1, 0, 0, victim)
		victim.float_text("FURY", Color(0.95, 0.3, 0.25))
		_log("%s roars — its blows land %d%% harder for the rest of the fight, unless a Dispel lifts it" % [victim.unit_name,
			int(round(ENRAGE_PCT * 100))], "#e06050")
	# BATCH CB — FROSTBIND'S SECOND CLAUSE, AND IT SITS ABOVE THE HERO GATE
	# BELOW ON PURPOSE. Its victims are ENEMIES, and every line under that gate
	# is hero-side bookkeeping (Backblast, the recap's taken ledger); putting the
	# mirror below it would make the card silently do nothing.
	#
	# IT RIDES BL's ONE DOOR, which is the whole point of that door: a strike, a
	# splash, an echo, a Burn tick, a Killing Frost, a Winter's Toll and a
	# reflect all arrive here, so "damage dealt to one is dealt to the other"
	# needs no list of sources and a later damage source cannot forget to report.
	# It reports the DELTA and sits BELOW every death refusal, so what mirrors is
	# health that genuinely left the body.
	#
	# THE MIRRORED BLOW DOES NOT MIRROR BACK — `_frostbind_mirroring`, and see
	# the flag's own comment for why that is a rule rather than a tidy-up. It is
	# dealt through `take_tick_damage` so it cannot itself be parried, blocked or
	# crit: it is not a blow anybody swung, it is the bond paying out.
	#
	# IT CARRIES NO BREAK, DELIBERATELY. Break is a party resource and a bond
	# that doubled the party's Break output would be a second axis nobody asked
	# for — the card is sold on damage suffering twice, not on the meter filling
	# twice.
	if not _frostbind_mirroring and not victim.is_hero \
			and victim.has_status("frostbind"):
		var fb_mate := _frostbind_partner(victim)
		if fb_mate != null and _pickable(fb_mate):
			var fb_share := maxi(int(round(lost * FROSTBIND_SHARE)), 1)
			var fb_owner := _frostbind_caster(victim)
			_frostbind_mirroring = true
			# THE FRAME NAMES THE BOND WHILE THE BOND IS DEALING DAMAGE, and is
			# restored on the way out — BL §2's rule through the same door Forge
			# Body's throw already uses. Without the restore every later hit of
			# the same cast would book against Frostbind.
			var fb_was_src := _dmg_src
			var fb_was_label := _dmg_label
			var fb_was_name := _dmg_src_name
			if fb_owner != null:
				_dmg_frame(fb_owner, "Frostbind", fb_owner.unit_name)
			fb_share = _rootbound_precut(fb_mate, fb_share)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
			fb_mate.take_tick_damage(fb_share, "-%d" % fb_share,
				Color(0.55, 0.80, 1.0))
			# IT CREDITS THE CRYOMANCER WHO LAID THE BOND, which is BB §4's
			# `_ghost_hit` repair arriving through a new door: a damage source
			# that books to nobody is invisible to every instrument this project
			# owns, and AY shipped exactly that gap and found it a batch later.
			# It resolves the owner through the `src_name` the status carries, so
			# a second Cryomancer could never collect on the first one's chain.
			if fb_owner != null:
				_stat("dmg_hero_" + fb_owner.unit_name, fb_share)
			_log("   → Frostbind: %s suffers with %s (%d)" % [fb_mate.unit_name,
				victim.unit_name, fb_share], "#7cc8f0")
			if fb_mate.dead:
				_stat("enemy_deaths")
				_log("† %s dies" % fb_mate.unit_name, "#e05050")
				_on_enemy_death(fb_mate)
			_dmg_frame(fb_was_src, fb_was_label, fb_was_name)
			_frostbind_mirroring = false
	# BATCH CG §3 — PENANCE, AND IT SITS ABOVE THE HERO GATE BELOW FOR EXACTLY
	# FROSTBIND'S REASON. The card bills the marked enemy for the damage IT
	# deals, "whoever it hits" — and a Feint redirect, a Bewitch, a Psychosis or
	# a Hysteria all make its victim one of its own, so a mirror written below
	# the gate would silently do nothing on precisely the turns the Occultist
	# engineered. IT READS THE DEALER (`_dmg_src`), NOT THE VICTIM.
	#
	# RIDING BL'S ONE DOOR IS WHAT MAKES "whoever it hits" TRUE WITHOUT A LIST:
	# a strike, its splash, an echo, a retaliation, a DoT tick and a reflect all
	# arrive here, so a damage source added later cannot forget to be mirrored.
	# It reports the DELTA and sits BELOW every death refusal, so what mirrors is
	# health that genuinely left a body rather than a number that was refused.
	#
	# SELF-INFLICTED IS EXCLUDED BY IDENTITY, the same rule the recap's ledger
	# uses fifteen lines down: recoil, Blood Price and the mirror's own payment
	# are damage a unit deals to ITSELF, and "whoever it hits" means somebody
	# else. Without it a recoil would be billed twice and the mirror would have
	# a second door into its own loop.
	if not _penance_mirroring and _dmg_src != null \
			and is_instance_valid(_dmg_src) and _dmg_src != victim \
			and not _dmg_src.is_hero and _dmg_src.has_status("penance"):
		var pn_owed := _dmg_src
		var pn_share := maxi(int(round(lost * 0.01
			* maxi(pn_owed.status_power("penance"), 1))), 1)
		# SHADOW-TYPED, so shadow resists and weaknesses both read — the same
		# arithmetic the snapshotted tick did before CG, applied to a live
		# figure rather than a stored one.
		var pn_resist := float(pn_owed.resists.get("shadow", 0.0))
		pn_share = maxi(int(round(pn_share * (1.0 - pn_resist))), 1)
		var pn_tag := ""
		if pn_resist > 0.0:
			pn_tag = " (resisted)"
		elif pn_resist < 0.0:
			pn_tag = " (WEAK!)"
		var pn_stat: Dictionary = pn_owed.get_status("penance")
		var pn_owner := String(pn_stat.get("src_name", ""))
		_penance_mirroring = true
		# THE FRAME NAMES PENANCE WHILE PENANCE IS DEALING DAMAGE and is restored
		# on the way out — BL §2's rule, through the door Frostbind's mirror and
		# Forge Body's throw already use.
		var pn_was_src := _dmg_src
		var pn_was_label := _dmg_label
		var pn_was_name := _dmg_src_name
		_dmg_frame(null, "Penance", pn_owner)
		# BATCH IC §2 — asked under Penance's frame, before the door: a mirror its setter's vow
		# refuses is credited and printed as what it landed.
		var pn_land := _landed(pn_owed, pn_share)
		# IT CREDITS THE OCCULTIST WHO SET IT, resolved through the `src_name`
		# the status carries rather than through a live unit — a dead caster
		# credits nobody and the penance goes on being paid, which is honest
		# rather than wrong (the mark is on the enemy, not on him).
		if pn_owner != "":
			_stat("dmg_hero_" + pn_owner, pn_land)
		_sfx("hit", -14.0, 0.7)
		pn_owed.take_tick_damage(pn_share, "-%d PENANCE" % pn_land,
			Color(0.70, 0.38, 0.78))
		_log("   → Penance: %s pays for the blow — %s%s" % [
			pn_owed.unit_name,
			("%d shadow damage" % pn_land) if pn_land > 0 else "silenced by %s" % _vow_name(),
			pn_tag if pn_land > 0 else ""], "#a050b0")
		if pn_owed.dead:
			# NO `_on_enemy_death` CALL, and that is the consistency the tick had
			# before it: every non-strike damage site in this file reports the
			# death and none of them fires the on-death hooks, so one card's
			# kills would otherwise pay Scavenger and Overkill where a Burn's do
			# not.
			_stat("enemy_deaths")
			_sfx("death", -4.0)
			_message("%s falls!" % pn_owed.unit_name)
			_log("† %s dies" % pn_owed.unit_name, "#e05050")
		_dmg_frame(pn_was_src, pn_was_label, pn_was_name)
		_penance_mirroring = false
	# BATCH GO — FOUR RULE ENGINES READ DAMAGE AN ALLY DEALS TO AN ENEMY, AND THIS
	# IS THE DOOR THAT SEES ALL OF IT: a strike, a handler's own damage, a splash, an
	# echo and a tick arrive here alike. Above the hero gate for Frostbind's
	# reason — every victim they read is an enemy.
	_rule_engines_on_damage(victim, lost)
	# BATCH JJ §2 — AND MALICE, FOR THE SAME REASON: every blow and tick the hero side lands on the warband arrives here,
	# and so does what it spent past a body's last (`past_last`, the door's own figure since JJ).
	_malice_on_damage(victim, lost, past_last)
	# BATCH GH — THE PARTY'S HEALTH REACHES THE SAVE AS IT LEAVES, and this door is
	# why that needs no list: every hit and every tick passes here, below every
	# death refusal, so a hero at zero here is a hero who fell. A companion's
	# health goes too, because a beast still standing at the quit returns as it
	# was.
	if victim.is_hero:
		_bank_party_losses()
	if not victim.is_hero or victim.is_companion:
		return
	# BACKBLAST (Pyromancer, Inferno row 5 — BATCH BS §3) RIDES BL'S ONE DOOR,
	# which is the whole point of that door: it fires for a strike, a splash, a
	# Burn tick, a recoil or a bane alike, and a future damage source cannot
	# forget to arm it. It is ABOVE the `sim` guard below ON PURPOSE — the
	# LEDGER is real-play-only, but a TALENT that fired only outside the sim is
	# a talent no measurement in this project could ever see (BL's own dropped
	# `sim and` guard in the DoT loop is the precedent, from the other side).
	_backblast_check(victim)
	# Real play only from here. RunSim keeps its own statistics path and must
	# never double-count (the rule that keeps the harness honest); a beast
	# eating a hit is not the hunter's health, so companions stay out too.
	if sim:
		return
	_book_taken(victim, lost, hp_before)


# BATCH GF — THE RECAP'S TAKEN LEDGER, LIFTED OUT OF THE DOOR ABOVE SO THAT A
# COST CAN REACH THE LEDGER WITHOUT REACHING THE RIDERS IN FRONT OF IT. The body
# is the door's own and unchanged; `_on_damage_taken` calls it where it ran, and
# `_book_self_cost` is its one other caller.
func _book_taken(victim: BattleUnit, lost: int, hp_before: int) -> void:
	# SELF-INFLICTED IS DECIDED BY IDENTITY: the victim is the unit currently
	# acting. That covers Cauterise, the Overburn drain and recoil in one rule,
	# and it cannot go stale the way a list of ability names would — and since
	# GF the direct costs `_book_self_cost` books (Blood Price's and Dark Pact's
	# among them), under a frame that names the payer. §2 asks that a hero
	# killed by his own Overburn drain reads as killed by his own Overburn
	# drain, and this is the line that delivers it.
	var self_hit: bool = _dmg_src != null and _dmg_src == victim
	var source := "themself" if self_hit else _taken_source(_dmg_src)
	var label := _dmg_label if _dmg_label != "" else "unknown"
	var key := "%s / %s" % [source, label]
	var t_rows: Dictionary = _run_taken.get(victim.unit_name, {})
	t_rows[key] = float(t_rows.get(key, 0.0)) + lost
	_run_taken[victim.unit_name] = t_rows
	_run_taken_total[victim.unit_name] = \
		float(_run_taken_total.get(victim.unit_name, 0.0)) + lost
	# THE KILLING BLOW. `hp <= 0` rather than `dead`: unit.gd reports below all
	# four death-refusals, so health at zero here means the hit actually landed
	# fatally and nothing bought it back.
	if victim.hp <= 0:
		_run_kills.append({
			"hero": victim.unit_name, "source": source, "ability": label,
			"amount": lost, "hp_before": hp_before, "self": self_hit,
			"zone": Run.zone_idx + 1 if Run.active else 0,
			"tier": clampi(Run.slot_idx + 1, 1, Run.SLOTS_PER_ZONE) if Run.active else 0,
		})


# BATCH GF — A HEALTH COST PAID DIRECTLY IS BOOKED TO THE RECAP, AND TO NOTHING
# ELSE. Five `_resolve_special` branches take a hero's own health without
# `take_hit` — Phoenix Rebirth, Dark Pact, Blood Offering, Blood Price and Shared
# Grief — and two say why at the site: the damage path would feed Blood Price,
# Second Wind, Battle Trance, Momentum and Backblast with a blow nobody struck.
# What that also skipped was the recap, so none of the five reached the
# taken-by-source rows and the summary's "self-inflicted costs are marked as the
# hero's own" was false of every one. This books the health that actually left
# — the DELTA, `_report_taken`'s rule, because each cost is floored at 1 — under
# a frame naming the hero and the card, restores the frame it found, and calls
# none of the riders. A sixth direct cost owes this call.
func _book_self_cost(u: BattleUnit, hp_before: int, label: String) -> void:
	if u == null or not u.is_hero or u.is_companion or sim:
		return
	var lost := hp_before - u.hp
	if lost <= 0:
		return
	var was_src := _dmg_src
	var was_label := _dmg_label
	var was_name := _dmg_src_name
	_dmg_frame(u, label)
	_book_taken(u, lost, hp_before)
	_dmg_frame(was_src, was_label, was_name)
	# BATCH GH — a cost paid is a loss like a wound, and it reaches the save the
	# same way (`_bank_party_losses`); it passes no damage door, so it calls here.
	_bank_party_losses()


# BACKBLAST (Pyromancer, Inferno row 5 — BATCH BS §3): once per battle, the
# first time he is put under 40% health, the furnace vents — every enemy is set
# Burning and he takes back 15% of his maximum. It is the lane's EMERGENCY, the
# one row that does nothing at all until the fight goes wrong.
#
# TWO GUARDS THAT ARE NOT INTERCHANGEABLE. `backblast_used` is what makes "once
# per battle" true (a threshold check alone would re-fire on every hit taken
# while he sits under 40%). `hp > 0` is what stops a dead Pyromancer venting: it
# is called BELOW all four death refusals, so a hero Kiln-Forged or Ashes of
# Al'ar just saved at 1 HP DOES get it — which is correct, he is alive and very
# far under the line — while one who actually fell does not.
func _backblast_check(u: BattleUnit) -> void:
	if u.backblast <= 0 or u.backblast_used or u.dead or u.hp <= 0:
		return
	if u.hp > int(u.max_hp * BACKBLAST_AT):
		return
	u.backblast_used = true
	var bb_heal := u.heal_amount(maxi(int(round(u.max_hp * 0.01 * u.backblast)), 1))
	if bb_heal > 0:
		_stat_heal(u, bb_heal, u)
		u.float_text("+%d" % bb_heal, Color(1.0, 0.7, 0.4))
	var bb_lit := 0
	for foe in enemies:
		if not _pickable(foe):
			continue
		_apply_status(foe, "burn", BACKBLAST_BURN, 0, _dot_tick("burn", u), u)
		bb_lit += 1
	_sfx("bomb", -8.0, 0.9)
	_message("%s's furnace vents!" % u.unit_name)
	_log("   → Talent: Backblast — %s sets %d enem%s alight (%s) and takes back %d" % [
		u.unit_name, bb_lit, "y" if bb_lit == 1 else "ies", _laid_words(u, BACKBLAST_BURN),
		bb_heal], "#b0a8e0")


# Barrier absorbs report through the unit callback (unit.gd can't reach
# the stats directly): credit the caster stamped on the barrier, else the
# unattributed bucket. Only hero-side barriers are the party's ledger.
# BATCH BC §1 takes the `divine` flag as well, because the pooled figure
# cannot tell a Divine Shield from Holy's Blessed Vestments ward.
func _on_barrier_prevented(src_name: String, absorbed: int, holder: BattleUnit,
		divine := false) -> void:
	if not holder.is_hero:
		return
	# BATCH GO — A BARRIER THAT EATS A BLOW KEEPS IT OFF THE BASTION WHO WEARS IT,
	# whoever cast the barrier, and it is banked here rather than through `_prev`:
	# this door is reached from inside `take_hit`, after the strike loop has
	# stopped naming its victim.
	if holder.has_engine("redoubt") and absorbed > 0:
		holder.redoubt_bank += float(absorbed)
		holder.refresh_bars()
	_prev(src_name, float(absorbed))
	if divine:
		_stat("faith_prev_shield", float(absorbed))


# BATCH BC §1 — what unit.gd computes and battle.gd cannot see, credited and
# NAMED. `term` is decided at the site that computes the number, so a later
# effect added inside unit.gd has to say which term it belongs to rather than
# dropping into a pool — or, as all three of these did until now, vanishing.
# ONE TERM IS NOT A HEAL and is routed here rather than at its call site: the
# Break points Devoutness removes are a different unit and must not be summed
# with healing.
func _on_unit_credit(src_name: String, amount: int, term: String,
		healed: BattleUnit = null) -> void:
	if term == "devoutness_break":
		_stat("faith_break_cut", float(amount))
		_prev_bd(src_name, float(amount), "devoutness")
		return
	# BATCH BF §1: a `bd_` term is BREAK PREVENTED and goes to the Break door.
	# The prefix is the whole routing rule, so a new reducer in unit.gd names
	# itself into the right ledger and cannot land in the healing total.
	if term.begins_with("bd_"):
		_prev_bd(src_name, float(amount), term.trim_prefix("bd_"))
		return
	_devout_heal(src_name, float(amount), term, healed)


# The Break payoff moment: brief hitstop freeze, purple fracture flash,
# and a camera zoom punch (per the UI design doc).
func _break_impact() -> void:
	if sim:
		return
	# Hitstop: freeze the world for ~90ms of real time.
	Engine.time_scale = 0.05
	await get_tree().create_timer(0.09, true, false, true).timeout
	Engine.time_scale = 1.0
	# Purple fracture flash over the whole screen.
	var overlay := ColorRect.new()
	overlay.size = Vector2(1536, 864)
	overlay.color = Color(0.60, 0.20, 0.90, 0.0)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(overlay)
	var flash := create_tween()
	flash.tween_property(overlay, "color:a", 0.28, 0.05)
	flash.tween_property(overlay, "color:a", 0.0, 0.35)
	flash.tween_callback(overlay.queue_free)
	# Camera zoom punch.
	var punch := create_tween()
	punch.tween_property(cam, "zoom", Vector2(1.06, 1.06), 0.08) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	punch.tween_property(cam, "zoom", Vector2(1.0, 1.0), 0.25)


# The Break door (`unit.take_hit`'s one Break line): a body of the warband Broken fills it.
func _on_unit_broke(u: BattleUnit) -> void:
	if u != null and not u.is_hero:
		_resolve_fill(RESOLVE_PER_BREAK)
		_breaking_tide()
