# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# WHAT THE SCREEN SHOWS AS A FIGHT RUNS: the turn bar, the strips, the chips a card or an engine stamps, the plates'
# places and the skill-check bar.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_rules.gd"

func _fit_enemy_target_zones(units: Array) -> void:
	var zones: Array = []
	for e in units:
		var body: Rect2 = (e as BattleUnit).idle_body_rect().grow(TARGET_ZONE_MARGIN)
		zones.append(Rect2(body.position + (e as BattleUnit).position, body.size))
	for i in zones.size():
		for j in range(i + 1, zones.size()):
			var a: Rect2 = zones[i]
			var b: Rect2 = zones[j]
			var ov := a.intersection(b)
			if not ov.has_area():
				continue
			if ov.size.x <= ov.size.y:
				var mid_x := ov.position.x + ov.size.x / 2.0
				if a.get_center().x <= b.get_center().x:
					a = Rect2(a.position, Vector2(mid_x - a.position.x, a.size.y))
					b = Rect2(Vector2(mid_x, b.position.y), Vector2(b.end.x - mid_x, b.size.y))
				else:
					b = Rect2(b.position, Vector2(mid_x - b.position.x, b.size.y))
					a = Rect2(Vector2(mid_x, a.position.y), Vector2(a.end.x - mid_x, a.size.y))
			else:
				var mid_y := ov.position.y + ov.size.y / 2.0
				if a.get_center().y <= b.get_center().y:
					a = Rect2(a.position, Vector2(a.size.x, mid_y - a.position.y))
					b = Rect2(Vector2(b.position.x, mid_y), Vector2(b.size.x, b.end.y - mid_y))
				else:
					b = Rect2(b.position, Vector2(b.size.x, mid_y - b.position.y))
					a = Rect2(Vector2(a.position.x, mid_y), Vector2(a.size.x, a.end.y - mid_y))
			zones[i] = a
			zones[j] = b
	for k in units.size():
		var u: BattleUnit = units[k]
		var z: Rect2 = zones[k]
		u.set_target_zone(Rect2(z.position - u.position, z.size))


# BATCH IH §6 — the warband's plates, laid one under the next by their own heights, so a taller plate
# (a Rage bar) never runs into the next. From `ENEMY_PLATE_TOP`, lifted only as far as its foot must to clear the DEBUG
# menu (`ENEMY_PLATE_FLOOR`, since KM; the screen's foot until KM), never above the MALICE row (`ENEMY_PLATE_TOP_MIN`); a
# stack still too tall closes its gaps (six with two Rage bars stand 1.2 px apart).
func _stack_enemy_plates() -> void:
	var total := 0.0
	for e in enemies:
		total += (e as BattleUnit).plate_height() + ENEMY_PLATE_GAP
	total -= ENEMY_PLATE_GAP
	var y := ENEMY_PLATE_TOP
	var gap := ENEMY_PLATE_GAP
	if y + total > ENEMY_PLATE_FLOOR:
		y = maxf(ENEMY_PLATE_TOP_MIN, ENEMY_PLATE_FLOOR - total)
		# BATCH KM — a stack still too tall closes its gaps, never under a pixel, before its foot passes the DEBUG menu.
		if y + total > ENEMY_PLATE_FLOOR and enemies.size() > 1:
			var km_heights := total - ENEMY_PLATE_GAP * (enemies.size() - 1)
			gap = maxf(1.0, (ENEMY_PLATE_FLOOR - y - km_heights) / float(enemies.size() - 1))
			total = km_heights + gap * (enemies.size() - 1)
	# BATCH KI §1 — where the stack stands, top and foot, for the Malice column beside it.
	_enemy_stack_span = Vector2(y, y + maxf(total, 0.0))
	for e2 in enemies:
		(e2 as BattleUnit).place_plate(Vector2(ENEMY_PLATE_X, y))
		y += (e2 as BattleUnit).plate_height() + gap


func _hero_plate_pos(slot: int) -> Vector2:
	return Vector2(HERO_PLATE_X, PLATE_TOP + slot * PLATE_STEP)


func _build_skill_check_ui() -> void:
	sc_root = Control.new()
	sc_root.position = Vector2(592, 583)
	sc_root.visible = false
	ui.add_child(sc_root)

	# BATCH IH §6 — its two lines are parented before they are sized (sized first, each took the
	# default font's 22-px line), each as tall as its own line (font 11 → 16, font 12 → 17), and the
	# panel holds the result line under the cursor's foot (it ran 7 px past the 59-px panel).
	var bg := Panel.new()
	bg.size = Vector2(352, 64)
	sc_root.add_child(bg)

	sc_hint = Label.new()
	sc_hint.text = SC_HINT_NORMAL
	sc_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_hint.add_theme_font_size_override("font_size", 11)
	BattleUnit._put(sc_root, sc_hint, Vector2(0, 3), Vector2(352, 16))

	var track := ColorRect.new()
	track.position = Vector2(8, 27)
	track.size = Vector2(SC_TRACK_W, 16)
	track.color = Color(0.15, 0.12, 0.18)
	sc_root.add_child(track)

	# BATCH CN §1 — BUILT EMPTY HERE, SIZED PER CAST by `_apply_sc_profile`.
	# The geometry used to be baked in from the constants at UI-setup time,
	# which is exactly the bug a parameteric bar would have shipped with.
	sc_good_zone = ColorRect.new()
	sc_good_zone.color = Color(0.35, 0.5, 0.3)
	sc_root.add_child(sc_good_zone)

	sc_perfect_zone = ColorRect.new()
	sc_perfect_zone.color = Color(0.9, 0.8, 0.3)
	sc_root.add_child(sc_perfect_zone)

	# BATCH IH §6 — THE NEEDLE RUNS INSIDE ITS TRACK, as the zones do: it stood 3 px proud above and
	# below the 16-px track and across the result line's top.
	sc_cursor = ColorRect.new()
	sc_cursor.size = Vector2(4, 16)
	sc_cursor.position = Vector2(8, 27)
	sc_cursor.color = Color.WHITE
	sc_root.add_child(sc_cursor)

	sc_result = Label.new()
	sc_result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_result.add_theme_font_size_override("font_size", 12)
	BattleUnit._put(sc_root, sc_result, Vector2(0, 46), Vector2(352, 17))

	# The zones exist with a size from the very first frame, before any cast
	# has handed the bar a profile. Nothing grades against this — it only means
	# the rects are never a zero-size flicker on the first bar of a battle.
	_apply_sc_profile(SC_PROFILE_DEFAULT)


# BATCH CN §1 — ONE PLACE WHERE A PROFILE BECOMES BOTH THE GRADE AND THE PICTURE.
#
# THE POINT OF THE SINGLE FUNCTION IS THAT THEY CANNOT DISAGREE. `sc_profile` is
# what `_grade_skill_check()` measures against and these two rects are what the
# player aims at, so they are written on the same line of execution from the
# same dictionary. Split them and a profile that widens the window grades one
# thing while drawing another — the player would be aiming at a lie, and it
# would look like input lag rather than like a bug.
#
# MISSING KEYS FALL BACK TO THE DEFAULT rather than to zero. A profile authored
# at CO with only `sweep_time` in it is a legitimate thing to write — "this spec
# is the fast one, everything else is ordinary" — and it should not silently
# produce a Perfect window of width nothing.
func _apply_sc_profile(profile: Dictionary) -> void:
	var prof := SC_PROFILE_DEFAULT.duplicate()
	for k in profile:
		prof[k] = profile[k]
	# The windows are half-widths measured from `centre`, so a centre pushed
	# far enough out would run the Good zone off the end of the track. Clamped
	# rather than trusted: an off-centre profile is CO's business, but a rect
	# drawn outside the track is this function's.
	prof["centre"] = clampf(float(prof["centre"]), 0.0, 1.0)
	prof["sweep_time"] = maxf(float(prof["sweep_time"]), 0.05)
	prof["presses"] = maxi(int(prof["presses"]), 1)
	# BATCH CS §4 — the taper narrows; it may not widen and it may not collapse
	# the window to nothing. Clamped here for the same reason `centre` is: an
	# authored profile is the caller's business, a window drawn off the track
	# or shrunk to zero is this function's.
	prof["press_taper"] = clampf(float(prof["press_taper"]), 0.2, 1.0)
	sc_profile = prof
	var centre := float(prof["centre"])
	for pair in [[sc_good_zone, float(prof["good_half"])],
			[sc_perfect_zone, float(prof["perfect_half"])]]:
		var rect: ColorRect = pair[0]
		if rect == null:
			continue
		var half: float = pair[1]
		var lo := clampf(centre - half, 0.0, 1.0)
		var hi := clampf(centre + half, 0.0, 1.0)
		rect.position = Vector2(8.0 + lo * SC_TRACK_W, 27)
		rect.size = Vector2((hi - lo) * SC_TRACK_W, 16)


func _toggle_log() -> void:
	history_panel.visible = not history_panel.visible
	_log_toggle.text = "–" if history_panel.visible else "Log"
	_log_toggle.custom_minimum_size = Vector2(24 if history_panel.visible else 44, 20)
	_log_toggle.position = Vector2(1502 if history_panel.visible else 1482, 11)


func _rebuild_turn_bar(preview_unit: BattleUnit = null, preview_ability: Ability = null) -> void:
	for child in turn_bar.get_children():
		child.queue_free()
	# Batch AS §4: A HELD ENEMY IS REMOVED FROM THE BAR ENTIRELY, because it
	# is not going to act. That single line of UI is the whole spec made
	# visible — an enemy disappearing from the turn order is the control
	# fantasy in a way no damage number can be.
	var alive := (heroes + enemies).filter(
		func(u): return not u.dead and not _is_held(u))
	if alive.is_empty():
		return
	var intent_shown := {}   # BATCH BL §1: one icon per enemy, first slot only
	var ambush_left := _ambush_left  # BATCH JB §2a — the bar walks the run the loop keeps
	var outpaced := _modifier_is("outpaced")  # BATCH JB §2b — and orders as the loop orders
	var sim: Array = alive.map(func(u): return {"unit": u, "t": u.next_time})
	if preview_unit != null and preview_ability != null:
		for entry in sim:
			if entry.unit == preview_unit:
				# BATCH FT — MOMENTUM'S PAYOUT, READ SITE 3 OF 3, and it is the
				# one a static check would miss. This is the initiative PREVIEW:
				# without the term the bar would draw a timeline the fight does
				# not honour, which is a lie the player can see and no gate
				# asserting on `next_time` would ever notice.
				entry.t += preview_unit.momentum_delay_mult() \
					* (preview_ability.delay + _overdraw_preview_delay(preview_unit, preview_ability)) \
					* 100.0 / preview_unit.effective_speed()
				# BATCH LB — and a Press On the caller owes lands once this action has set its turn (`_resolve_press_settle`).
				entry.t = maxf(entry.t - _resolve_press_owed, _clock)
				# BATCH LV — and what a Breaking Tide owes him (`_tide_settle`).
				if _tide_unit == preview_unit:
					entry.t = _clock + maxf(entry.t - _clock, 0.0) * _tide_mult
	for i in 14:
		var best: Dictionary = {}
		for entry in sim:
			if not _ambush_waits(entry.unit, entry.t, ambush_left) and (best.is_empty()
					or _turn_precedes(entry.unit, entry.t, best.unit, best.t, outpaced)):
				best = entry
		if best.is_empty():
			# Every enemy on the bar is held, so the run is drawn as spent; the loop reaches the same order.
			ambush_left = 0
			best = sim[0]
			for entry in sim:
				if _turn_precedes(entry.unit, entry.t, best.unit, best.t, outpaced):
					best = entry
		var u: BattleUnit = best.unit
		if ambush_left > 0 and not u.is_hero:
			ambush_left -= 1
			if ambush_left == 0:
				for entry in sim:
					if entry.unit.is_hero:
						entry.t = _ambush_moved_on(entry.unit, entry.t, best.t)
		var is_ghost: bool = preview_unit != null and u == preview_unit \
			and not best.get("ghost_shown", false)
		if is_ghost:
			best["ghost_shown"] = true
		var slot := VBoxContainer.new()
		var portrait := TextureRect.new()
		portrait.texture = u.portrait()
		portrait.custom_minimum_size = Vector2(38, 53)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.flip_h = u.home_flip()
		portrait.mouse_filter = Control.MOUSE_FILTER_STOP
		portrait.tooltip_text = u.unit_name
		portrait.mouse_entered.connect(u.set_highlight.bind(true))
		portrait.mouse_exited.connect(u.set_highlight.bind(false))
		if is_ghost:
			portrait.modulate = Color(1.0, 0.9, 0.45, 0.7)
			portrait.tooltip_text += " (your next turn if you cast this)"
		slot.add_child(portrait)
		var stripe := ColorRect.new()
		stripe.custom_minimum_size = Vector2(38, 3)
		stripe.color = Color(0.35, 0.8, 0.4) if u.is_hero else Color(0.85, 0.3, 0.3)
		if is_ghost:
			stripe.color = Color(1.0, 0.85, 0.3)
		slot.add_child(stripe)
		# BATCH BL §1 — THE INTENT ICON, on the FIRST appearance of each enemy
		# only. The bar shows fourteen slots and a fast enemy fills several of
		# them; a declaration covers exactly one turn, so stamping it on every
		# slot would promise the same blow three times.
		if not u.is_hero and not u.intent.is_empty() \
				and not intent_shown.has(u):
			intent_shown[u] = true
			var cat := String(u.intent.get("category", "strike"))
			var icon_info: Array = INTENT_ICONS.get(cat, INTENT_ICONS["strike"])
			var icon := Label.new()
			icon.text = String(icon_info[0])
			icon.custom_minimum_size = Vector2(38, 12)
			icon.add_theme_font_size_override("font_size", 10)
			icon.add_theme_color_override("font_color", icon_info[1])
			icon.add_theme_constant_override("outline_size", 2)
			icon.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
			icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			icon.mouse_filter = Control.MOUSE_FILTER_STOP
			# BATCH HZ §1a — the glyph is the same telegraph as the plate's line, so it
			# carries the same detail: what the attack does, never whom it is aimed at.
			icon.tooltip_text = "%s: %s\n%s" % [u.unit_name, cat.capitalize(),
				_intent_hover_text(u)]
			slot.add_child(icon)
		turn_bar.add_child(slot)
		best.t += BASIC_DELAY * 100.0 / u.effective_speed()


# The whole text a bar button or a list row holds: the detail box's words, or a tooltip where a button keeps one.
func _card_text(c: Control) -> String:
	return String(c.get_meta("card_text", c.tooltip_text))


func _card_box(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(LOOK_CORNER)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


# The bar's, the lists' and the target line's panel: opaque, so nothing of the field reads through a card's words.
# ART PREVIEW — in `look.gd`'s pixel-art frame, whose centre is opaque, at the bar's own margin, where the skin is worn.
func _bar_box() -> StyleBox:
	var sb := StyleBoxFlat.new()
	sb.bg_color = LOOK_PANEL
	sb.border_color = LOOK_PANEL_EDGE
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(LOOK_CORNER)
	sb.set_content_margin_all(BAR_PAD)
	return Look.skin_panel(int(BAR_PAD), sb, true)  # fix/1080p-polish — its words inside the rim drawn at 2x


# The top of the bar: the lists and the detail box stand on it.
func _bar_top() -> float:
	return BAR_FOOT - BAR_BTN_H - 2 * _bar_pad()


# fix/1080p-polish — the bar's inner margin as drawn: `BAR_PAD`, and the rim of the frame where the skin is worn.
func _bar_pad() -> float:
	return BAR_PAD + (Look.skin_rim() if Look.skin_on() else 0)


func _fight_theme() -> Theme:
	if _the_fight_theme != null:
		return _the_fight_theme
	var t := Theme.new()
	# ART PREVIEW — the fight's buttons and panels wear `look.gd`'s pixel-art skin, at the flat boxes' margins.
	t.set_stylebox("normal", "Button", Look.skin_button("normal", 4, _look_box(LOOK_FILL, LOOK_EDGE, 4)))
	t.set_stylebox("hover", "Button", Look.skin_button("hover", 4, _look_box(LOOK_FILL_HOVER, LOOK_EDGE_HOVER, 4)))
	t.set_stylebox("pressed", "Button", Look.skin_button("pressed", 4, _look_box(LOOK_FILL_LIT, UPGRADE_GOLD, 4)))
	t.set_stylebox("hover_pressed", "Button", Look.skin_button("pressed", 4, _look_box(LOOK_FILL_LIT, UPGRADE_GOLD, 4)))
	t.set_stylebox("disabled", "Button", Look.skin_button("disabled", 4, _look_box(LOOK_FILL_DARK, LOOK_EDGE_DARK, 4)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", LOOK_TEXT)
	t.set_color("font_hover_color", "Button", LOOK_TEXT_HOVER)
	t.set_color("font_focus_color", "Button", LOOK_TEXT)
	t.set_color("font_pressed_color", "Button", UPGRADE_GOLD)
	t.set_color("font_hover_pressed_color", "Button", UPGRADE_GOLD)
	t.set_color("font_disabled_color", "Button", LOOK_TEXT_DARK)
	# A check box is a Button to the theme's lookup: it keeps a bare ground, as Godot draws it, and the look's words.
	for kind in ["CheckBox", "CheckButton"]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			var bare := StyleBoxEmpty.new()
			bare.set_content_margin_all(4)
			t.set_stylebox(state, kind, bare)
	# fix/1080p-polish — a container's words stand inside the rim drawn at 2x; a Panel, laid out by hand, keeps margin 0.
	t.set_stylebox("panel", "PanelContainer", Look.skin_panel(0, _look_box(LOOK_PANEL, LOOK_PANEL_EDGE, 0), true))
	t.set_stylebox("panel", "Panel", Look.skin_panel(0, _look_box(LOOK_PANEL, LOOK_PANEL_EDGE, 0)))
	t.set_stylebox("panel", "PopupMenu", _look_box(LOOK_PANEL, LOOK_PANEL_EDGE, 4))
	t.set_stylebox("hover", "PopupMenu", _look_box(LOOK_FILL_LIT, LOOK_EDGE_HOVER, 4))
	t.set_color("font_color", "PopupMenu", LOOK_TEXT)
	t.set_color("font_hover_color", "PopupMenu", UPGRADE_GOLD)
	var tip := _look_box(LOOK_TIP, LOOK_EDGE_HOVER, 8)
	tip.content_margin_top = 6
	tip.content_margin_bottom = 6
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", LOOK_TEXT)
	_the_fight_theme = t
	return t


func _look_box(bg: Color, border: Color, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(LOOK_CORNER)
	sb.set_content_margin_all(margin)
	return sb


func _card_detail_hide() -> void:
	if _card_detail != null and is_instance_valid(_card_detail):
		_card_detail.visible = false


func _pick_target(pool: Array, refusals := {}) -> BattleUnit:
	for t in pool:
		t.set_targetable(true)
	for r in refusals:
		(r as BattleUnit).set_target_refusal(String(refusals[r]))
	# Tab cycles through the pool, Space/Enter confirms (see _input).
	_kb_pool = pool
	_kb_idx = -1
	# BATCH LL §3 — THE TARGET LINE, where the bar stood (it hides while a target is chosen): what the click is for — the
	# card, the item or the call that asked (`_target_what`) — the keys, and Cancel under them.
	_card_detail_hide()
	var line := _target_line()
	var cancel: Button = line[1]
	cancel.pressed.connect(func(): _target_picked.emit(null))
	var chosen: BattleUnit = await _target_picked
	_kb_pool = []
	_kb_idx = -1
	for t in pool:
		t.set_targetable(false)
		t.set_highlight(false)
	for r in refusals:
		if is_instance_valid(r):
			(r as BattleUnit).set_target_refusal("")
	(line[0] as Control).queue_free()
	return chosen


# The target line's panel — *POWERSHOT — CHOOSE A TARGET* in capitals, the keys, Cancel — its foot at the bar's foot.
# Returns [the panel, the Cancel button].
func _target_line() -> Array:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _bar_box())
	p.set_meta("target_line", true)
	ui.add_child(p)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	p.add_child(box)
	var title := Label.new()
	title.text = (("%s — " % _target_what.to_upper()) if _target_what != "" else "") + "CHOOSE A TARGET"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", PICKER_TITLE_COLOR)
	box.add_child(title)
	var keys := Label.new()
	keys.text = TARGET_KEYS
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	keys.add_theme_font_size_override("font_size", 10)
	keys.add_theme_color_override("font_color", LOOK_QUIET)
	box.add_child(keys)
	var cancel := Button.new()
	cancel.text = "✕ Cancel (Esc)"
	cancel.custom_minimum_size = Vector2(112, 30)
	cancel.add_theme_font_size_override("font_size", 12)
	cancel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(cancel)
	var place := func() -> void:
		if is_instance_valid(p):
			p.position = Vector2((1536.0 - p.size.x) / 2.0, BAR_FOOT - p.size.y)
	p.resized.connect(place)
	place.call()
	return [p, cancel]


# What the HELD chip says. Written from the rules rather than restating them,
# so a rule change that forgets this line shows up as a lie on screen.
func _hold_tooltip(timed: bool) -> String:
	var out := "HELD by Glacial Hold: off the turn order entirely,\n"
	out += "and takes +%d%% damage from every hero's strike.\n" % (
		HOLD_WINDOW + _max_hero_rank("killing_frost"))
	if timed:
		out += "A boss shrugs the ice off after one turn."
	else:
		out += "It thaws only when the Cryomancer lets it or falls:\n"
		out += "Ice Lance, Shatter, or a new freeze past his limit.\n"
		out += "Ally damage, his own Blizzard and time do NOTHING.\n"
		# Batch AT §8: the chip counts, so the tooltip has to say what the
		# count BUYS — otherwise the number on the nameplate is decoration.
		out += "The number is TURNS HELD: Shatter pays %d%% of\n" % SHATTER_PER_TURN
		out += "Attack per turn on release (max %d)." % SHATTER_TURN_CAP
	return out


# ONE enemy, TWO with Second Prison, ANY number under Absolute Zero.
# BATCH CB — HOW MANY CELLS THE PRISONS OCCUPY. A FROSTBOUND PAIR COUNTS AS
# ONE, which is what makes "if both partners reach the threshold the pair
# freezes together" true at a hold limit of 1.
#
# IT TERMINATES, AND THAT IS WORTH SAYING BECAUSE THE CALLER IS A `while`:
# releasing one half of a pair leaves the COUNT unchanged for one iteration
# (the survivor becomes a single cell), and the next pass releases the
# survivor. `_holds` shrinks by one every iteration either way, so the loop
# cannot spin — and the caller carries an `is_empty` guard as the belt to that
# brace.
func _hold_cells() -> int:
	var n := 0
	var counted := {}
	for h in _holds:
		if counted.has(h):
			continue
		counted[h] = true
		var mate := _frostbind_partner(h)
		if mate != null and _holds.has(mate):
			counted[mate] = true
		n += 1
	return n


# BATCH BQ — MIRROR IMAGE. The images are the `mirror` status's POWER and the
# chip is where that number lives; ONE function writes it, and the spend site
# below calls the same one (the Interpose precedent, and BP's lesson about a
# number written twice).
func _stamp_mirror_chip(u: BattleUnit, n: int) -> void:
	if n <= 0:
		u.remove_status("mirror")
		return
	u.update_status("mirror", "MI%d" % n,
		"Mirror Image: %d image%s standing.\nThe next %d single-target HIT%s against\nhim MISS — a multi-hit blow spends one\nper strike. Area attacks and blows that\nhit at random never miss, so they spend\nnone, and the images wait until they\nare spent." % [
			n, "" if n == 1 else "s", n, "" if n == 1 else "s"], n)


# BATCH BQ — EXHORTATION's banked share, same rule: the status's power is the
# number, and this is the one place it is rendered.
func _stamp_exhort_chip(u: BattleUnit, pct: int) -> void:
	if pct <= 0:
		u.remove_status("exhorted")
		return
	u.update_status("exhorted", "+%d%%" % pct,
		"Exhortation: their NEXT attack deals\n%d%% more damage. BANKED, not timed —\nit waits for the swing however long\nthey take to take it." % pct, pct)


# BATCH BR — ARCANE ARROWS' bank, on the same rule for the same reason: the
# status's power IS the charge count, and this is the ONE place it is rendered.
# §1's rule is stated in the chip, because a player meets the ability before
# anyone explains that a three-shot volley spends three.
func _stamp_arrows_chip(u: BattleUnit, n: int) -> void:
	if n <= 0:
		u.remove_status("arrows")
		return
	u.update_status("arrows", "AA%d" % n,
		"Arcane Arrows: %d charge%s left.\nEach HIT — not each cast — also\nstrikes an additional random enemy\nfor half damage, so a three-shot\nvolley spends three. They wait until\nthey are spent." % [
			n, "" if n == 1 else "s"], n)


# The Loyalty chip lives on the companion (permanent, live counter). Every
# number in it moves with his talents, which is why it is built here and not
# in `unit.add_status` — the same reason AX moved the Ruin chip out.
func _stamp_loyalty_chip(hunter: BattleUnit, comp: BattleUnit) -> void:
	var stacks: int = hunter.loyalty.get(comp.companion_kind, 0)
	if stacks <= 0:
		return
	var gift := ""
	match comp.companion_kind:
		"ursus":
			gift = "+%d%% max health" % (3 * stacks)
		"canis":
			gift = "+%d Bleed per strike" % (2 * stacks)
		"aguila":
			gift = "%d%% of armor ignored" % mini(20 * stacks, 100)
		"aper":
			# BATCH HF — the boar has no raw-stack gift (none was authored); what
			# Loyalty buys it past the strike step is its boon, printed below.
			gift = "the stun still every third charge"
	var cap := _loyalty_cap(hunter)
	var strike_step := 5.0 + hunter.wild_communion_step + hunter.rune_wild_communion_step
	# BATCH EU §4 — THE STRIKE FIGURE READS THE PAID HALF, NOT THE METER. A chip
	# still multiplying by `stacks` here would have printed a strike bonus the
	# companion does not have, which is a worse fault than the silent phase: a
	# number on the chip that the blow disagrees with.
	var paid: int = _bond_paid(hunter, comp.companion_kind, stacks)
	var l_desc := "Loyalty %s: +%d%% strike damage\nand %s." % [
		str(stacks) if cap == LOYALTY_UNCAPPED else "%d/%d" % [stacks, cap],
		int(round(strike_step * paid)), gift]
	l_desc += "\nPack Bond boon x%.1f (+%d%% a stack)." % [
		_bond_mult(hunter, comp.companion_kind),
		int(round(_bond_step(hunter) * 100.0))]
	# BATCH EU §4 — AND THE PHASE CHANGE IS NAMED, WHICH IS THE HALF THE CODE
	# CANNOT DO FOR ITSELF. `unit.gd`'s Focus nameplate prints both halves side
	# by side (`Focus %d (+%d%% crit / x%s)`) and that is the only reason a
	# player can see Focus convert; `CLAUDE.md` calls a silent second phase "a
	# stat nobody knows they have". THE LINE IS PRINTED BELOW THE POINT AS WELL
	# AS ABOVE IT — a phase you only learn about by crossing it is still a
	# surprise, and Focus's nameplate shows its second half at zero Focus too.
	#
	# THE LIVE COUNT IS A PARENTHETICAL RATHER THAN THE SENTENCE'S SUBJECT, so
	# the number and the verb can never disagree at one stack. MEASURED RATHER
	# THAN EYEBALLED, over every line either block can produce at its widest
	# substitution: this block reaches 43 characters at a three-digit converted
	# count, against a chip whose existing widest line is 37 (the Pack Bond
	# boon line at a three-digit multiplier). SIX CHARACTERS WIDER THAN WHAT
	# THE CHIP ALREADY CARRIES, and the count is the only part that grows.
	var converted: int = _bond_converted(hunter, comp.companion_kind, stacks)
	l_desc += "\nCONVERTS at %d: stacks past it feed the\nboon instead of the strike%s." % [
		_bond_convert(hunter),
		"" if converted <= 0 else " (%d converted)" % converted]
	# BATCH EV §1 — AND THE FALLBACK IS NAMED FOR THE SAME REASON THE SPLIT IS.
	# `CLAUDE.md`: "a silent second phase is a stat nobody knows they have" —
	# a silent THIRD phase is worse, because the two numbers above it move
	# without explanation. At a saturated bear the converted count FALLS as the
	# meter climbs and the strike figure RISES, and a player reading only the
	# line above would conclude the chip was broken. This says why.
	#
	# MEASURED RATHER THAN EYEBALLED, at its widest substitution: 37 characters
	# at a three-digit count ("Boon at its limit: 100 stacks pay the"), against
	# the chip's existing widest of 43 — EU's own converted-count line. IT ADDS
	# NO WIDTH TO THE CHIP AT ALL, which the count growing cannot change: three
	# digits is already the measurement.
	#
	# IT PRINTS ONLY WHEN IT FIRES, unlike the CONVERTS line above it. That
	# line names a rule the player lives under at every depth; this one reports
	# a state the boon is IN, and a chip that announced "no stacks fell back"
	# at every depth would be noise rather than legibility.
	var fell: int = _bond_fallback(hunter, comp.companion_kind, stacks)
	if fell > 0:
		l_desc += "\nBoon at its limit: %d stack%s pay%s the\nstrike step instead." % [
			fell, "" if fell == 1 else "s", "s" if fell == 1 else ""]
	# BATCH IG §1 — a display chip, on the COMPANION's body: the meter is its hunter's dict.
	var info: Array = STATUS_INFO["loyalty"]
	comp.set_display_chip("loyalty", info[0], "L%d" % stacks, info[2], l_desc, stacks)


# BATCH HF — APER'S RHYTHM CHIP. The count since its last stun, and how many more
# charges to the next one; stamped when the boar arrives and after every charge,
# so what the chip says is what the next charge does. Deterministic on purpose
# (ruled) — a chip that could not say which charge stuns would make Opportunist
# a coin-flip.
func _stamp_aper_rhythm(comp: BattleUnit) -> void:
	if comp == null or comp.dead or comp.companion_kind != "aper":
		return
	var ar_at := comp.aper_strikes % APER_STUN_EVERY
	var ar_left := APER_STUN_EVERY - ar_at
	var ar_desc := "Every third charge STUNS its target\nfor %d turn%s. A BOSS RESISTS UNTIL\nBROKEN. %s" % [
		APER_STUN_TURNS, "" if APER_STUN_TURNS == 1 else "s",
		"The next charge stuns." if ar_left == 1 else "%d charges to the next stun." % ar_left]
	var ar_short := "%d/%d" % [ar_at, APER_STUN_EVERY]
	var ar_info: Array = STATUS_INFO["aper_rhythm"]
	comp.set_display_chip("aper_rhythm", ar_info[0], ar_short, ar_info[2], ar_desc, ar_at)


# Discipline's streak, rendered. Its own function on `_stamp_feint_chip`'s
# and `_stamp_berserk_chip`'s precedent: the cast writes it and the
# turn-start tick rewrites it, and a chip written in two places is a chip
# that eventually disagrees with the counter behind it.
func _stamp_discipline_chip(u: BattleUnit) -> void:
	if not u.has_status("discipline"):
		return
	var d_pct := _discipline_bonus(u)
	var d_guard := "Aggressive" if u.stance == "aggressive" else "Defensive"
	u.update_status("discipline", "+%d%%" % d_pct,
		"Discipline: %d consecutive turn(s) held in\nthe %s guard, so that stance's own effect\nis %d%% stronger (ceiling %d%%). A GUARD\nCHANGE resets this to nothing." % [
			u.discipline_turns, d_guard, d_pct, DISCIPLINE_CAP])

# Feint's banked charges, rendered. Its own function on Deadfall's
# `_stamp_deadfall_chip` precedent — the cast writes it and `_roll_parry`
# rewrites it as charges are spent, and a chip written in two places is a chip
# that eventually disagrees with the counter behind it.
func _stamp_feint_chip(u: BattleUnit) -> void:
	if u.feint_guards <= 0:
		u.remove_display_chip("feint_guard")
		return
	var fg_desc := "Feint: %d charge(s). Each parries one\nmelee blow outright (never an area\nattack, nor while he is Broken) and\nreturns its damage to the attacker.\nThey wait until spent." % \
		u.feint_guards
	var fi: Array = STATUS_INFO["feint_guard"]
	u.set_display_chip("feint_guard", fi[0], "Fg%d" % u.feint_guards, fi[2],
		fg_desc, u.feint_guards)


# BATCH BW — BERSERK's doubled strikes, rendered. Same rule as every other bank
# in the file (Feint's above, Mirror Image's, Arcane Arrows'): the COUNT is the
# status's power and this is the ONE place it is written, so the chip and the
# spend site cannot disagree about how many are left. BATTLE-LONG (-1 turns) is
# what makes "they wait until spent" true rather than a second, unadvertised
# clock — and it is the half of the card that is NOT the 3-turn `berserk_risk`.
func _stamp_berserk_chip(u: BattleUnit) -> void:
	if u.berserk_strikes <= 0:
		u.remove_display_chip("berserk")
		return
	var bk_desc := "Berserk: %d strike(s) banked. Each one\nlands TWICE. They count HITS, not casts,\nso a multi-hit blow spends one a strike —\nand they wait until they are spent." % \
		u.berserk_strikes
	var bi: Array = STATUS_INFO["berserk"]
	u.set_display_chip("berserk", bi[0], "Bk%d" % u.berserk_strikes, bi[2],
		bk_desc, u.berserk_strikes)


# The Ruin chip's own text. It lives here rather than in unit.add_status
# because every number in it moves with the Occultist's talents: Deeper Hex
# widens the per-stack bite and Avatar of Ruin halves the threshold.
func _stamp_ruin_chip(target: BattleUnit) -> void:
	var occ := _living_occultist()
	if occ == null or not target.has_status("ruin"):
		return
	var stacks := target.status_stacks("ruin")
	var step := _ruin_threshold()
	target.update_status("ruin", "R%d" % stacks,
		"Marked by the Old Gods: takes %d%% more\ndamage (%d%% per stack, never clears);\nheroes striking this unit heal. Ruin\ndetonates at %d stacks." % [
			(2 + occ.deep_hex_step + occ.rune_deep_hex_step) * stacks,
			2 + occ.deep_hex_step + occ.rune_deep_hex_step,
			(int(stacks / step) + 1) * step])


# BATCH BI §1 — THE ONE PLACE THE FAITH CHIP IS RENDERED, and it exists because
# the peak made a release stop being the end of the status. Before this batch a
# release removed the chip and that was honest: the stacks were gone and so was
# everything they paid. NOW THE PEAK KEEPS PAYING, so a removed chip would hide
# a live benefit — the player would see nothing on the bar and still be taking
# 10% less damage. The chip therefore survives at zero stacks and prints BOTH
# numbers, the count and the peak, with the value keyed to the peak.
func _refresh_faith_chip(u: BattleUnit, devout: BattleUnit) -> void:
	var mult := _faith_stack_mult(devout, u)
	# BATCH CZ §2 — THE THRESHOLD IS READ, NOT SPELLED. It moved from five to
	# three this batch and this chip is the one place a player is told what it
	# is, so it quotes `FAITH_RELEASE` rather than a literal.
	var f_tail := "At %d stacks: healed for %d%% max\nhealth and the count resets —\nthe PEAK keeps paying." % [
		FAITH_RELEASE, int(round(FAITH_RELEASE_HEAL * 100)) + devout.faithful_step + devout.rune_faithful_step]
	if u == devout:
		f_tail = "His own Faith HOLDS — the\ncount never releases."
	var f_desc := "Conviction: Faith x%d (peak %d) —\n%s%% damage mitigation and +%s%%\ndamage dealt, paid on the PEAK.\n%s" % [
		u.faith_stacks, u.faith_peak,
		_faith_pct_text(FAITH_MITIGATION_PCT * mult * u.faith_peak),
		_faith_pct_text(FAITH_DAMAGE_PCT * mult * u.faith_peak), f_tail]
	# BATCH IG §1 — a display chip, on the body that holds the Faith (the ally, or the Devout).
	u.set_display_chip("faith", "Faith", "Fa%d" % u.faith_stacks,
		Color(0.98, 0.85, 0.45), f_desc)


# BATCH LD — LASTING WOUNDS ON THE HERO's ROW: one display chip a kind carried, its letters the map card's
# (`Run.WOUND_INFO`, held together by `check_ld`), its hover the count and what they take. Written out per kind, each id
# and tag a literal, so `check_hu` §4a's tag walk reads them.
func _lay_wound_chips(u: BattleUnit, member: Dictionary) -> void:
	var col := Color(0.78, 0.32, 0.30)
	if Run.wound_count(member, "gash") > 0:
		u.set_display_chip("wound_gash", "Deep Gash", "Gh", col, Run.wound_chip_desc(member, "gash"))
	if Run.wound_count(member, "hand") > 0:
		u.set_display_chip("wound_hand", "Broken Hand", "Bh", col, Run.wound_chip_desc(member, "hand"))
	if Run.wound_count(member, "leg") > 0:
		u.set_display_chip("wound_leg", "Lame Leg", "Lg", col, Run.wound_chip_desc(member, "leg"))
	if Run.wound_count(member, "concussion") > 0:
		u.set_display_chip("wound_concussion", "Concussion", "Cn", col, Run.wound_chip_desc(member, "concussion"))


# The chip a PERMANENT poison wears. TWO sites move its numbers — this tick
# raises the per-stack bite, and Batch BB's Creeping Death stack clause adds a
# stack — so they share one writer rather than each carrying a copy of the
# sentence (the drift AX moved the Ruin chip out of `add_status` to avoid).
func _perfected_chip(victim: BattleUnit, ps: Dictionary) -> void:
	var per := maxi(int(ps.get("tick", 0)), 1)
	var stacks := maxi(int(ps.get("stacks", 1)), 1)
	victim.update_status("poison", "P%d" % stacks,
		"Perfected Toxin: %d nature damage at the start of\neach turn (%d per stack), and it worsens every turn." % [
			per * stacks, per])


# THE CHIP HAS TO SAY MORE THAN IT DID. `DF#` showed how many traps were armed;
# it now shows CHARGES REMAINING and WHETHER THE TRAP IS RESTING, because a
# player who cannot see that the deadfall is dormant for two turns cannot plan
# around it — and the whole value of the ability is that it is a thing sitting
# on the board. ONE writer, three callers (the cast, the rest tick, the spring),
# so the three can never disagree about what the trap is doing.
# NOTE the chip's VISIBLE text is `short`, not `label` (the AT gotcha).
func _stamp_deadfall_chip(h: BattleUnit) -> void:
	if h.deadfall_armed <= 0:
		h.remove_display_chip("deadfall")
		return
	var short := "DF%d" % h.deadfall_armed
	var desc := "A deadfall lies in the path: %d spring(s) left.\nThe next enemy to act takes %d%% of Attack\nas nature damage and is Stunned %d turn%s.\nIt holds a trap slot until it is spent." % [
		h.deadfall_armed, int(round(DEADFALL_SPRING_PCT * 100.0)), TRAP_STUN_TURNS, "" if TRAP_STUN_TURNS == 1 else "s"]
	if h.deadfall_dormant > 0:
		short = "DF%d·%d" % [h.deadfall_armed, h.deadfall_dormant]
		desc += "\nRESTING: it cannot spring for %d more turn(s)." % h.deadfall_dormant
	h.set_display_chip("deadfall", "Deadfall", short, Color(0.75, 0.65, 0.30),
		desc, h.deadfall_armed)


# BATCH LV — a Tar Pit waiting, on the Hunter who laid it: a display chip, as the deadfall's is.
func _stamp_tar_pit_chip(h: BattleUnit) -> void:
	if not h.tar_pit_armed:
		h.remove_display_chip("tar_pit")
		return
	h.set_display_chip("tar_pit", "Tar Pit", "TP", Color(0.52, 0.42, 0.36),
		"A tar pit lies in the path. The next\nenemy to act springs it and is Tarred\nfor %d turns. It holds a trap slot until\nit springs." % TARRED_TURNS)


# The initiative the turn bar adds for the copies asked, clamped by this card as the cast will clamp it.
func _overdraw_preview_delay(u: BattleUnit, ab: Ability) -> float:
	return float(mini(overdraw_armed, _overdraw_max(u, ab))) * _overdraw_price(ab)


func _run_skill_check(cancellable := false, mode := "",
		profile: Dictionary = {}) -> String:
	# First-run orientation (Batch Z): the design's own framing is that the
	# player's execution matters as much as the build — a tester who never
	# notices the timing window is playing a materially worse game. One
	# card, once ever (Profile flag). Real play only: sims and autoplay
	# roll their grades and never reach this function's UI path, and the
	# guard keeps standalone test battles from writing the profile.
	#
	# BATCH CM §4 — A SECOND CARD, ITS OWN FLAG, THE SAME PATTERN, and the two
	# are mutually exclusive per bar: a bar appearing on an ENEMY's turn is
	# unlike anything else in the game and will read as a bug, so it gets its
	# own pointer rather than a paragraph bolted onto a card about casting.
	# Whichever kind the player meets first teaches itself; the other still
	# waits for its own first time.
	# BATCH CQ §1 — THE BOT GUARD THE STANDING RULE ALREADY REQUIRED, AND IT
	# IS A REAL DEADLOCK RATHER THAN A TEST INCONVENIENCE. Both cards end in
	# `await _hint_done`, and that signal is emitted by ONE thing: the card's
	# own button being pressed. With no player there is no press and no
	# timeout, so the coroutine that opened the card never resumes and the
	# battle stops mid-turn at zero CPU — the shape CLAUDE.md files as
	# hang mode (1).
	#
	# The four conditions above do not exclude a bot: a hand-driven suite sets
	# `Run.active` and clears `sim`, `autoplay` and `sim_run` precisely because
	# it wants the real battle path, and every suite redirects `Profile` to a
	# scratch file, so the "taught" flag is ALWAYS unset on the first bar.
	# `check_cm_live.gd` sets both flags by hand; that is one file knowing about
	# the trap, not a guard — A PROFILE FLAG IS NOT A BOT GUARD, which is
	# CLAUDE.md's rule for new modal/picker flows verbatim.
	#
	# THE DISPLAY SERVER IS THE HONEST TEST because it answers the question the
	# card actually asks — is there anybody there to read it — rather than a
	# proxy for it. Under `--headless` there is no surface to draw on and no
	# input device to press with, so a modal that waits for a press can only
	# ever wait forever. The flag is deliberately NOT set on this path: nobody
	# was taught anything, so nothing should be recorded as taught.
	if not _nobody_can_press() and Run.active and not Run.sim_run:
		if mode == "defensive":
			if not Profile.flag("defensive_check_taught"):
				await _show_defensive_check_hint()
				Profile.set_flag("defensive_check_taught")
		elif not Profile.flag("skill_check_taught"):
			await _show_skill_check_hint()
			Profile.set_flag("skill_check_taught")
	_apply_sc_profile(profile)
	sc_result.text = ""
	# CM §1's tell, on screen at the moment of the press — the stakes are useless
	# on the card and the tooltip alone if they are absent from the one surface
	# the player is actually looking at while the marker sweeps.
	match mode:
		"gated":
			sc_hint.text = "SPACE or CLICK  —  A SLOPPY LOSES THIS CAST"
			sc_hint.add_theme_color_override("font_color", Color(0.95, 0.45, 0.4))
		"defensive":
			sc_hint.text = "INCOMING  —  SPACE or CLICK to brace"
			sc_hint.add_theme_color_override("font_color", Color(0.55, 0.8, 0.95))
		_:
			sc_hint.text = SC_HINT_NORMAL
			sc_hint.remove_theme_color_override("font_color")
	sc_root.visible = true
	sc_active = true
	sc_cancel = null
	if cancellable:
		sc_cancel = Button.new()
		sc_cancel.text = "✕ Cancel (Esc)"   # BATCH LL §4 — the game's cancel key, on every screen
		sc_cancel.custom_minimum_size = Vector2(108, 28)
		sc_cancel.add_theme_font_size_override("font_size", 12)
		sc_cancel.position = Vector2(358, 15)
		sc_cancel.pressed.connect(_cancel_skill_check)
		sc_root.add_child(sc_cancel)
	# BATCH CS §2 — PARTIAL CREDIT, AND IT REPLACES CN's COMBINE RATHER THAN
	# SITTING BESIDE IT. **EACH LANDED PRESS COUNTS; A MISS ENDS THE SEQUENCE
	# AND KEEPS EVERYTHING EARNED BEFORE IT** — Shadow Hearts' rule, and the
	# difference between an involved check and a punishing one. A four-press
	# attempt that misses on the second is worth ONE press, not zero.
	#
	# CN's default returned the WORST GRADE OF THE SET, which was a placeholder
	# it labelled as one. **BOTH BEHAVIOURS ARE NOT LEFT REACHABLE**: the
	# combine and its `_GRADE_ORDER` table are deleted rather than kept for a
	# caller that might want the harsh reading, because two answers to "what is
	# a sequence worth" is how they disagree silently — the scar `no_skill_check`
	# left at CQ §5.
	#
	# "LANDED" MEANS GOOD OR BETTER. A Sloppy is the miss that ends it.
	#
	# **THE GRADE THIS FUNCTION RETURNS IS THE FIRST PRESS'S**, because §3 keeps
	# the change confined to the meter: damage resolves exactly as a single-press
	# basic's does today and presses two through four add none. What the rest of
	# the sequence bought is Focus, and it is paid by the caller off `sc_sequence`.
	var presses := maxi(int(sc_profile["presses"]), 1)
	# §4's taper is applied per press from the OPENING widths, not compounded off
	# whatever the last press left behind, so press i is always taper^i of the
	# profile the caller authored.
	var seq_base := sc_profile.duplicate()
	var base_good := float(seq_base["good_half"])
	var base_perfect := float(seq_base["perfect_half"])
	# The top line is RESTORED rather than rebuilt, tint included. Only the
	# Sharpshooter's basic asks for more than one press today and its mode is
	# "", so the tint is never set — but rebuilding it would mean a second copy
	# of the `match mode` block above, and the two would drift the first time a
	# gated ability ever ran a sequence.
	var seq_hint := sc_hint.text
	var seq_tint := sc_hint.has_theme_color_override("font_color")
	var seq_color := sc_hint.get_theme_color("font_color")
	var grade := "fail"
	var landed := 0
	var cancelled := false
	sc_sequence = {"presses": presses, "landed": 0, "full": false, "missed": false}
	for i in presses:
		if presses > 1:
			_apply_press_window(seq_base, base_good, base_perfect, i)
			# §6 — THE TELL, ON THE BAR ITSELF, WHICH IS CM's GATED TELL APPLIED
			# TO A DIFFERENT STAKE. A player who does not know a fourth press is
			# coming cannot plan for it, so the count is on screen BEFORE the
			# first press sweeps; and the live press is named on every one of
			# them. The first press says what it is FOR — it is the one that
			# sets the damage, and nothing else on screen says so.
			sc_hint.text = "SHOT %d OF %d  —  %s" % [i + 1, presses,
				"THIS ONE SETS THE DAMAGE" if i == 0 else "KEEP THE CHAIN"]
			sc_hint.add_theme_color_override("font_color",
				Color(0.65, 0.90, 0.55))
		sc_pos = 0.0
		sc_dir = 1.0
		sc_active = true
		var one: String = await _skill_done
		if one == "cancel":
			cancelled = true
			break
		if i == 0:
			grade = one
		if one == "fail":
			# THE SEQUENCE ENDS HERE AND READS AS ENDED. A bar that simply
			# stopped would read as dropped input, which is the one way a check
			# the player DID press can feel like a bug.
			_sfx("click", -12.0, 0.55)
			# BATCH GE §1 — A MISS, RECORDED WHERE IT HAPPENS. The Long Draw
			# charges for it at the payout; a CANCEL leaves this loop too and is
			# not a miss, so the payout reads this key and never "not full".
			sc_sequence["missed"] = true
			break
		landed += 1
		# The running tally, and only when there IS one to keep: a player being
		# asked for three windows needs to know which one is coming, and a
		# player being asked for one has a result line arriving in a moment.
		if presses > 1 and i < presses - 1:
			sc_result.text = "%d / %d" % [i + 1, presses]
			sc_result.add_theme_color_override("font_color",
				Color(0.75, 0.75, 0.8))
			_sfx("click", -12.0, 1.2)
			await _wait(0.12)
			sc_result.text = ""
	sc_sequence["landed"] = landed
	sc_sequence["full"] = landed >= presses
	if presses > 1:
		sc_hint.text = seq_hint
		if seq_tint:
			sc_hint.add_theme_color_override("font_color", seq_color)
		else:
			sc_hint.remove_theme_color_override("font_color")
	if sc_cancel != null:
		sc_cancel.queue_free()
		sc_cancel = null
	if cancelled:
		# A cancel on ANY press cancels the whole check rather than the press: a
		# player who has decided not to cast is not asking to skip a repetition.
		# Nothing was earned, so nothing is reported as earned.
		sc_sequence = {"presses": presses, "landed": 0, "full": false, "missed": false}
		sc_root.visible = false
		return "cancel"
	match grade:
		"perfect":
			_sfx("perfect", -6.0)
			sc_result.text = "PERFECT!"
			sc_result.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
		"good":
			_sfx("click", -8.0)
			sc_result.text = "Good"
			sc_result.add_theme_color_override("font_color", Color(0.6, 0.85, 0.6))
		"fail":
			_sfx("click", -10.0, 0.6)
			sc_result.text = "Sloppy..."
			sc_result.add_theme_color_override("font_color", Color(0.8, 0.4, 0.4))
	# BATCH CM — THE SAME GRADE, THREE READINGS, because the same grade genuinely
	# costs three different things. On a gated cast a Sloppy is the whole ability
	# and the bar has to say so. On a DEFENSIVE check it costs nothing at all —
	# Sloppy is identical to Good and never worse — so printing "Sloppy..." there
	# would teach a punishment that does not exist, which is the one way a
	# pure-mitigation bar could read as a penalty.
	if grade != "perfect":
		if mode == "gated" and grade == "fail":
			sc_result.text = "SLOPPY — THE CAST IS LOST"
			sc_result.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3))
		elif mode == "defensive":
			sc_result.text = "Braced"
			sc_result.add_theme_color_override("font_color", Color(0.6, 0.85, 0.6))
	# BATCH CS §6 — A FOURTH READING, AND IT IS A SEQUENCE'S READING RATHER THAN
	# A MODE'S. It is keyed on `presses > 1` and not on a new `mode` string
	# deliberately: at 0–49 Focus the Sharpshooter's basic IS a one-press check
	# and should read as the ordinary bar it is, so the count is the honest
	# condition. The line carries BOTH answers the sequence produced — how much
	# of the chain was kept, and the first press's grade, which is the one that
	# set the damage — because a player who sees only "2 / 4" cannot tell
	# whether the shot that landed hit hard.
	if presses > 1:
		var first_word: String = {"perfect": "PERFECT", "good": "Good",
			"fail": "Sloppy"}.get(grade, grade)
		if landed >= presses:
			sc_result.text = "FULL SEQUENCE %d / %d  —  %s" % [
				landed, presses, first_word]
			sc_result.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
		else:
			sc_result.text = "CHAIN BROKEN %d / %d  —  %s" % [
				landed, presses, first_word]
			sc_result.add_theme_color_override("font_color", Color(0.85, 0.55, 0.4))
	await _wait(0.45)
	sc_root.visible = false
	return grade


# BATCH CS §4 — ONE PRESS'S WINDOWS, AND IT GOES THROUGH `_apply_sc_profile`
# FOR THE REASON THAT FUNCTION EXISTS. The taper changes what the player is
# aiming at, so it has to change what the grader measures on the same line of
# execution — narrowing the rects here and leaving `sc_profile` alone would
# make the bar a lie in the exact way CN built the single entry point to stop.
#
# `base_good` / `base_perfect` are the OPENING widths, so press i is taper^i of
# what the caller authored rather than of whatever the last press left behind.
# Compounding off the live profile would be the same numbers today and a
# different bar the first time a press is ever re-run.
func _apply_press_window(base: Dictionary, base_good: float,
		base_perfect: float, index: int) -> void:
	var shrink: float = pow(float(base["press_taper"]), float(index))
	var prof := base.duplicate()
	prof["good_half"] = base_good * shrink
	prof["perfect_half"] = base_perfect * shrink
	_apply_sc_profile(prof)


func _cancel_skill_check() -> void:
	if sc_active:
		sc_active = false
		_skill_done.emit("cancel")


func _show_skill_check_hint() -> void:
	_hint_active = true
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.6)
	ui.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(528, 300)
	ui.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "YOUR HAND MATTERS"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var body := Label.new()
	body.text = ("Attacks and heals run a timing check: a marker sweeps the bar\n" +
		"below — press SPACE or CLICK to stop it.\n\n" +
		("    Gold center  =  PERFECT: +%d%% damage, +%d%% Break, bonus effects\n" % [
			int(round((float(Ability.GRADE_DMG_MULT["perfect"]) - 1.0) * 100.0)),
			int(round((float(Ability.GRADE_BD_MULT["perfect"]) - 1.0) * 100.0))]) +
		"    Green band   =  Good: full effect\n" +
		("    Outside      =  Sloppy: only %d%% damage, half Break\n\n" %
			int(round(float(Ability.GRADE_DMG_MULT["fail"]) * 100.0))) +
		"Your timing decides as much as your build does.")
	body.add_theme_font_size_override("font_size", 15)
	vbox.add_child(body)
	var btn := Button.new()
	btn.text = "Got it — try me"
	btn.custom_minimum_size = Vector2(200, 42)
	btn.pressed.connect(func(): _hint_done.emit())
	vbox.add_child(btn)
	await _hint_done
	_hint_active = false
	dim.queue_free()
	panel.queue_free()


# BATCH CM §4 — THE SECOND POINTER, AT THE FIRST DEFENSIVE CHECK. Same pattern
# as the card above, same modal reason (the check has not started sweeping, so
# nothing is being graded while it waits), its own Profile flag.
#
# IT EARNS A CARD OF ITS OWN BECAUSE A BAR ON AN ENEMY'S TURN IS UNLIKE ANYTHING
# ELSE IN THE GAME. Every timing bar the player has met until now belonged to a
# cast they chose; one appearing while something swings at them reads as a bug
# otherwise. Kept to what the existing card does — what the bar is, what the
# grades are worth, and that it can only help.
#
# The five gated abilities need no card: §1's tell is on the button, the tooltip
# and the draft card, all three of them read BEFORE committing, which is the
# whole requirement.
func _show_defensive_check_hint() -> void:
	_hint_active = true
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.6)
	ui.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(488, 300)
	ui.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "BRACE FOR IT"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.55, 0.8, 0.95))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var body := Label.new()
	body.text = ("Defensive heroes answer an incoming attack with a timing\n" +
		"check of their own, so the bar appears on the ENEMY'S turn.\n\n" +
		("    Gold center  =  PERFECT: the blow lands for %d%% less,\n" % int(round((1.0 - DEF_PERFECT_DMG) * 100.0))) +
		("                    and its Break damage for %d%% less\n" % int(round((1.0 - DEF_PERFECT_BD) * 100.0))) +
		"    Anywhere else  =  the blow lands unchanged\n\n" +
		"It can only ever reduce the blow, never increase it, so there\n" +
		"is nothing to lose by trying — and no Cancel button, because\n" +
		"a hero cannot decline to be attacked.")
	body.add_theme_font_size_override("font_size", 15)
	vbox.add_child(body)
	var btn := Button.new()
	btn.text = "Got it — brace"
	btn.custom_minimum_size = Vector2(200, 42)
	btn.pressed.connect(func(): _hint_done.emit())
	vbox.add_child(btn)
	await _hint_done
	_hint_active = false
	dim.queue_free()
	panel.queue_free()


func _refresh_rune_chips() -> void:
	if sim:
		return
	var per_hero := {}
	for h in heroes:
		if not h.is_companion:
			per_hero[h] = []
	# THE CREST — its worn rune, PAYING while the live door pays it; one with no condition
	# pays whenever its own trigger comes, so it reads PAYING whenever it is worn.
	var crest: Array = []
	for r in (Run.party_runes if Run.active else []):
		var rd: Dictionary = r
		if not bool(rd.get("equipped", false)):
			continue
		var pay: Dictionary = rd.get("payload", {})
		var on := not pay.has("condition")
		for e in _live_stamps:
			if bool(e.get("crest", false)) and String(e["name"]) == String(rd.get("name", "")):
				on = bool(e["on"])
		crest.append(_rune_chip_for(String(rd.get("name", "")), "the crest", pay, on))
	# A HERO'S OWN CONDITIONAL RUNE — off the stamp the live door pays it by.
	for e2 in _live_stamps:
		if bool(e2.get("crest", false)):
			continue
		for u in e2["targets"]:
			if per_hero.has(u):
				per_hero[u].append(_rune_chip_for(String(e2["name"]), "", {"stat": e2["stat"],
					"condition": e2["cond"]}, bool(e2["on"])))
	var lr_name := ""
	for node in Talents.tree():
		if ((node as Dictionary).get("payload", {}).get("stat", {}) as Dictionary).has("last_rites"):
			lr_name = String((node as Dictionary).get("name", ""))
	var vow_name := String(Runes.config("vow_of_silence").get("name", ""))
	for h2 in per_hero:
		var hu: BattleUnit = h2
		if hu.dead:
			per_hero[hu] = []
			continue
		# LAST RITES — PAYING inside its window while the bar has Rage to pay with.
		if hu.last_rites > 0 and hu.resource_name == "Rage":
			var lr_on := hu.last_rites_window() and hu.resource > 0
			var lr_tip := "%s — %s\n" % [lr_name, "PAYING" if lr_on else "ARMED"]
			if lr_on:
				lr_tip += "Below a quarter's health: each wound is\npaid out of Rage, %d a point, first (%d left)." % [
					hu.last_rites, hu.resource]
			elif hu.last_rites_window():
				lr_tip += "Below a quarter's health with no Rage left:\nwounds reach health."
			else:
				lr_tip += "Below a quarter's health, each wound is\npaid out of Rage first, %d a point." % hu.last_rites
			per_hero[hu].append({"name": lr_name, "tag": RUNE_CHIP_TAG, "paying": lr_on, "tip": lr_tip})
		# THE VOW — WHAT IT SILENCES THAT HE HOLDS (HY's ruling 3 for his ground; ID §4 for the rest,
		# the designer's: *a vowed Occultist loses his draught and Suffering's heal and nothing tells
		# him*). His ground's reflect, the Ruin draught his blows would drink while an Old Gods holder
		# stands, and Suffering's heal — each named only while he holds what pays it, the heal bonus
		# read off his payload (`rune_vow_of_silence`), never off the rune's line. IN EFFECT while one
		# is live now — his ground laid, or a Ruined enemy standing for the draught — ARMED otherwise.
		if hu.rune_vow_of_silence > 0.0:
			var cg: Ability = _find_ability(hu, "Consecrated Ground")
			var su: Ability = _find_ability(hu, "Suffering")
			var occ := _living_occultist()
			var gone := PackedStringArray()
			var live := false
			if cg != null:
				gone.append("his own ground, which reflects nothing for anybody standing on it")
				live = live or heroes.any(func(x): return not x.dead and x.has_status("cons_ground") \
					and String(x.get_status("cons_ground").get("src_name", "")) == hu.unit_name)
			if occ != null:
				gone.append("the Ruin his blows would drink off a Ruined enemy")
				live = live or enemies.any(func(e): return not e.dead and e.has_status("ruin"))
			if su != null:
				gone.append("%s's heal" % su.display_name)
			if not gone.is_empty():
				var said := gone[0] if gone.size() == 1 else "%s; and %s" % [
					"; ".join(gone.slice(0, gone.size() - 1)), gone[gone.size() - 1]]
				var v_lines := PackedStringArray(["%s — %s" % [vow_name, "IN EFFECT" if live else "ARMED"]])
				v_lines.append_array(_wrap_words("His heals are %d%% stronger, and every blow he lands deals nothing, so it silences %s." % [
					int(round(hu.rune_vow_of_silence * 100.0)), said]))
				per_hero[hu].append({"name": vow_name, "tag": RUNE_CHIP_TAG, "paying": live,
					"tip": "\n".join(v_lines)})
		# BATCH KB — POUNCE (the Skirmisher's rule, an ordinary rune now): READY while the next attack is the large one,
		# ARMED while the quiet turns toward its return are counted. Its state left the engine chip with the engine.
		if hu.rune_pounce > 0.0:
			var po_name := String(Runes.config("engine_opening_strike").get("name", ""))
			var po_lines := PackedStringArray(["%s — %s" % [po_name, "READY" if hu.opening_armed else "ARMED"]])
			if hu.opening_armed:
				po_lines.append("The next attack deals %d%% more damage." % Classes.OPENING_BONUS_PCT)
			else:
				po_lines.append("Quiet turns toward the bonus: %d of %d." % [hu.opening_quiet,
					Classes.OPENING_QUIET_TURNS])
			per_hero[hu].append({"name": po_name, "tag": RUNE_CHIP_TAG, "paying": hu.opening_armed,
				"tip": "\n".join(po_lines)})
	for h3 in per_hero:
		(h3 as BattleUnit).set_rune_chips(per_hero[h3])
	_draw_crest_strip(crest)


# The crest's one chip, above the party's plates. Not built at all while the crest wears
# nothing that turns on and off — a strip with nothing to say takes no space.
func _draw_crest_strip(chips: Array) -> void:
	if _crest_strip != null and is_instance_valid(_crest_strip):
		_crest_strip.queue_free()
	_crest_strip = null
	if chips.is_empty():
		return
	_crest_strip = Node2D.new()
	_crest_strip.position = Vector2(HERO_PLATE_X, PLATE_TOP - 16.0)
	add_child(_crest_strip)
	var lbl := Label.new()
	lbl.text = "CREST"
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.add_theme_color_override("font_color", BattleUnit.RUNE_CHIP_PAYING)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# BATCH IH §6 — parented, then sized: a font-9 line is 13 px, and sized first it took the default
	# font's 50 × 22 and lay over its first chip and into the plate below.
	BattleUnit._put(_crest_strip, lbl, Vector2(0, -1), Vector2(40, 13))
	var x := 44.0
	for rc in chips:
		var chip := BattleUnit.rune_chip(rc)
		chip.position = Vector2(x, 0)
		_crest_strip.add_child(chip)
		x += BattleUnit.RUNE_CHIP_W + 2.0
		# BATCH JJ §5 — the party's count beside the chip whose condition it is (`_rune_chip_for`'s `progress`).
		if (rc as Dictionary).has("progress"):
			var pg := Label.new()
			pg.text = String(rc["progress"])
			pg.add_theme_font_size_override("font_size", 9)
			pg.add_theme_color_override("font_color", BattleUnit.RUNE_CHIP_PAYING if bool(rc.get("paying", false)) \
				else BattleUnit.RUNE_CHIP_ARMED)
			pg.mouse_filter = Control.MOUSE_FILTER_STOP
			pg.tooltip_text = String(rc.get("progress_tip", ""))
			pg.set_meta("rune_progress", String(rc.get("name", "")))
			BattleUnit._put(_crest_strip, pg, Vector2(x + 2.0, -1), Vector2(36, 13))
			x += 40.0


func _draw_bargain_strip() -> void:
	if _bargain_strip != null and is_instance_valid(_bargain_strip):
		_bargain_strip.queue_free()
	_bargain_strip = null
	var mod_id := _active_modifier()
	if sim or mod_id == "":
		return
	var cfg: Dictionary = Run.MODIFIERS[mod_id]
	var sev := int(cfg["severity"])
	var top := 0
	for m_id in Run.MODIFIERS:
		top = maxi(top, Run.modifier_severity(String(m_id)))
	var tint: Color = Run.SEVERITY_COLORS.get(sev, Color.WHITE)
	var tip := "\n".join(PackedStringArray(["%s — severity %d of %d" % [String(cfg["name"]), sev, top]])
		+ _wrap_words(String(cfg["desc"])))
	_bargain_strip = Node2D.new()
	_bargain_strip.position = BARGAIN_STRIP_POS
	add_child(_bargain_strip)
	var head := Label.new()
	# BATCH LC — a twist the Decay laid says so: it is neither bought nor the rung's.
	var by_decay: bool = Run.pending_reward.is_empty() and Run.is_decay_twist(mod_id)
	if by_decay:
		tip += "\nThe Decay laid it, past mark %d: it pays nothing." % Run.decay_mark()
	head.text = "BARGAIN" if not Run.pending_reward.is_empty() else ("THE DECAY" if by_decay else "IMPOSED")
	head.add_theme_font_size_override("font_size", 9)
	head.add_theme_color_override("font_color", tint)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Parented, then sized (IH §6's three Godot facts): a font-9 line is 13 px.
	BattleUnit._put(_bargain_strip, head, Vector2(0, 0), Vector2(60, 13))
	var chip := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.08, 0.95)
	sb.border_color = tint
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	chip.add_theme_stylebox_override("panel", sb)
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.tooltip_text = tip
	chip.set_meta("bargain_chip", mod_id)
	BattleUnit._put(_bargain_strip, chip, Vector2(0, 16), Vector2(22, BARGAIN_CHIP_H))
	var tag := Label.new()
	tag.text = String(cfg.get("tag", ""))
	tag.add_theme_font_size_override("font_size", 8)
	tag.add_theme_color_override("font_color", tint)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_child(tag)
	tag.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for p in top:
		var pip := ColorRect.new()
		pip.color = tint if p < sev else Color(0.22, 0.21, 0.25)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		BattleUnit._put(_bargain_strip, pip, Vector2(28.0 + p * 11.0, 20.0), Vector2(8, 5))
	var nm := Label.new()
	nm.text = String(cfg["name"])
	nm.add_theme_font_size_override("font_size", 11)
	nm.add_theme_color_override("font_color", Color(0.9, 0.86, 0.78))
	nm.mouse_filter = Control.MOUSE_FILTER_STOP
	nm.tooltip_text = tip
	# A font-11 line is 16 px; the name sits beside the pips, short of the combat log (x 1028).
	BattleUnit._put(_bargain_strip, nm, Vector2(28.0 + top * 11.0 + 6.0, 15.0), Vector2(260, 16))


# One rune's chip: its state and its words, every magnitude read off `payload`.
func _rune_chip_for(name: String, whose: String, payload: Dictionary, on: bool) -> Dictionary:
	var lines := PackedStringArray(["%s%s — %s" % [name, " (%s)" % whose if whose != "" else "",
		"PAYING" if on else "ARMED"]])
	var cw := _condition_words(payload.get("condition", {}))
	if cw != "":
		lines.append(("Now: %s." if on else "Pays only %s.") % cw)
	lines.append_array(_wrap_words(_rune_effect_words(payload)))
	var chip := {"name": name, "tag": RUNE_CHIP_TAG, "paying": on, "tip": "\n".join(lines)}
	# BATCH JJ §5 — A CONDITION ON WHAT EVERY HERO WEARS SAYS HOW CLOSE THE PARTY IS (Communion's): of the heroes who
	# stand, how many wear enough core runes — off the live party the condition itself reads (`_live_party`), so the count
	# and the rune cannot disagree. **A dud you can see is a goal; a dud you cannot see is a brick.**
	var cond: Dictionary = payload.get("condition", {})
	if cond.has("heroes_all_hold_cores"):
		var k := int(cond["heroes_all_hold_cores"])
		var standing: Array = _live_party().filter(func(m): return int(m["hp"]) > 0)
		var met := standing.filter(func(m): return Runes.held_engines(m as Dictionary).size() >= k).size()
		chip["progress"] = "%d of %d" % [met, standing.size()]
		chip["progress_tip"] = "\n".join(_wrap_words("%s: %d of the %d heroes who stand wear %d or more core runes." % [
			name, met, standing.size(), k]))
	return chip


func _rune_effect_words(payload: Dictionary) -> String:
	var parts := PackedStringArray()
	var stat: Dictionary = payload.get("stat", {})
	for f in stat:
		var v := float(stat[f])
		match String(f):
			# BATCH IL §0.3 — BOTH FIELDS ARE READ IN THE STRIKE LOOP ALONE (the glossary's Strike
			# Damage), so the chip says so, as the crest runes' own words do.
			"dmg_taken_bonus":
				parts.append("every hero takes %d%% %s strike damage" % [int(round(absf(v) * 100.0)),
					"less" if v < 0.0 else "more"])
			"dmg_bonus":
				parts.append("every hero deals %d%% %s strike damage" % [int(round(absf(v) * 100.0)),
					"more" if v > 0.0 else "less"])
			"rune_blood_communion":
				parts.append("a hero's attack that lands Break heals the hero furthest from full for %d%% of it" % int(round(v)))
			_:
				parts.append("%s %s" % [String(f).replace("_", " "), str(stat[f])])
	var s := ", and ".join(parts)
	return s.substr(0, 1).to_upper() + s.substr(1) + "." if s != "" else ""


func _condition_words(cond: Dictionary) -> String:
	if cond.has("heroes_lack_class"):
		return "while no %s stands" % String(cond["heroes_lack_class"]).capitalize()
	if cond.has("heroes_all_standing"):
		return "while every hero stands" if bool(cond["heroes_all_standing"]) else "while a hero lies fallen"
	if cond.has("heroes_include_class"):
		return "while a %s stands" % String(cond["heroes_include_class"]).capitalize()
	if cond.has("heroes_hold_core"):
		return "while a hero wearing the %s stands" % Runes.core_noun(String(cond["heroes_hold_core"]))
	if cond.has("heroes_all_hold_cores"):
		return "while every hero who stands wears %d or more core runes" % int(cond["heroes_all_hold_cores"])
	if cond.has("heroes_class_count"):
		var cc: Dictionary = cond["heroes_class_count"]
		return "while %d to %d %ss stand" % [int(cc.get("min", 0)), int(cc.get("max", 4)),
			String(cc.get("class", "")).capitalize()]
	return ""


# The four heroes' stack, top and foot: the first plate's top to the last hero's plate's foot (a companion's plate, called
# later, stands under it and is no hero).
func _hero_stack_span() -> Vector2:
	var top := PLATE_TOP
	var foot := top
	for i in heroes.size():
		var h := heroes[i] as BattleUnit
		if h != null and is_instance_valid(h):
			foot = maxf(foot, _hero_plate_pos(i).y + h.plate_height())
	return Vector2(top, foot)


func _draw_resolve_strip() -> void:
	if sim:
		return
	if _resolve_strip != null and is_instance_valid(_resolve_strip):
		_resolve_strip.queue_free()
	_resolve_strip = Node2D.new()
	add_child(_resolve_strip)
	_resolve_drawn = -1
	var span := _hero_stack_span()
	var top := span.x
	var h := maxf(span.y - span.x, MALICE_BAR_MIN_H)
	var x := RESOLVE_BAR_X
	# THE ROW ABOVE: RESOLVE and its count, left-aligned to the column's edge — Malice's row, mirrored.
	var head := Label.new()
	head.text = "RESOLVE"
	head.add_theme_font_size_override("font_size", 12)
	head.add_theme_color_override("font_color", RESOLVE_COLOR)
	head.add_theme_stylebox_override("normal", _malice_head_box())
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_resolve_strip, head, Vector2(x, RESOLVE_HEAD_Y), Vector2(72, RESOLVE_HEAD_H))
	_resolve_count = Label.new()
	_resolve_count.add_theme_font_size_override("font_size", 12)
	_resolve_count.add_theme_color_override("font_color", Color(0.98, 0.94, 0.84))
	_resolve_count.add_theme_stylebox_override("normal", _malice_head_box())
	_resolve_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_resolve_strip, _resolve_count, Vector2(x + 74, RESOLVE_HEAD_Y), Vector2(58, RESOLVE_HEAD_H))
	# THE COLUMN: a frame, its track, and the fill rising from the foot.
	var frame := ColorRect.new()
	frame.color = RESOLVE_FRAME_COLOR
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_resolve_strip, frame, Vector2(x, top), Vector2(RESOLVE_BAR_W, h))
	_resolve_track = ColorRect.new()
	_resolve_track.color = Color(0.12, 0.10, 0.06, 0.97)
	_resolve_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_resolve_strip, _resolve_track, Vector2(x + RESOLVE_BAR_INSET, top + RESOLVE_BAR_INSET),
		Vector2(RESOLVE_BAR_W - 2 * RESOLVE_BAR_INSET, h - 2 * RESOLVE_BAR_INSET))
	_resolve_fill_rect = ColorRect.new()
	_resolve_fill_rect.color = RESOLVE_COLOR
	_resolve_fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BattleUnit._put(_resolve_strip, _resolve_fill_rect, _resolve_track.position + Vector2(0, _resolve_track.size.y),
		Vector2(_resolve_track.size.x, 0))
	# The hover: two bare Controls, over the row and over the column, so a pointer anywhere on either reads the rule.
	_resolve_head_hover = Control.new()
	_resolve_head_hover.mouse_filter = Control.MOUSE_FILTER_STOP
	BattleUnit._put(_resolve_strip, _resolve_head_hover, Vector2(x, RESOLVE_HEAD_Y), Vector2(132, RESOLVE_HEAD_H))
	_resolve_hover = Control.new()
	_resolve_hover.mouse_filter = Control.MOUSE_FILTER_STOP
	BattleUnit._put(_resolve_strip, _resolve_hover, Vector2(x, top), Vector2(RESOLVE_BAR_W, h))
	_refresh_resolve_strip()


func _refresh_resolve_strip() -> void:
	if sim or _resolve_strip == null or not is_instance_valid(_resolve_strip):
		return
	var inner := _resolve_track.size.y
	var fill_h := inner * clampf(float(resolve) / RESOLVE_CAP, 0.0, 1.0)
	_resolve_fill_rect.position = _resolve_track.position + Vector2(0, inner - fill_h)
	_resolve_fill_rect.size = Vector2(_resolve_track.size.x, fill_h)
	_resolve_count.text = "%d/%d" % [resolve, RESOLVE_CAP]
	var words := _resolve_words()
	_resolve_hover.tooltip_text = words
	_resolve_head_hover.tooltip_text = words
	# A change in the pool flashes the fill, as Malice's does.
	if _resolve_drawn >= 0 and resolve != _resolve_drawn and is_inside_tree():
		_resolve_fill_rect.modulate = Color(1.9, 1.9, 1.9)
		create_tween().tween_property(_resolve_fill_rect, "modulate", Color.WHITE, 0.4)
	_resolve_drawn = resolve


# One move in words, every figure off its constant, hand-broken for a tooltip that does not wrap.
func _resolve_move_words(move: String) -> PackedStringArray:
	match move:
		"stand":
			return _wrap_words("Stand Together (%d Resolve): every hero takes %d%% less damage from blows for %d turns." % [
				RESOLVE_STAND_PRICE, int(round(RESOLVE_STAND_CUT * 100)), RESOLVE_STAND_TURNS])
		"press":
			return _wrap_words("Press On (%d Resolve): every hero's next turn comes %d%% of a basic swing sooner." % [
				RESOLVE_PRESS_PRICE, int(round(RESOLVE_PRESS_SWING * 100))])
		"rise":
			return _wrap_words("Rise Again (%d Resolve): a fallen hero stands up at %d%% of its maximum health. Once a fight." % [
				RESOLVE_RISE_PRICE, int(round(RESOLVE_RISE_PCT * 100))])
	return PackedStringArray()


# THE RULE IN WORDS, every figure off its constant.
func _resolve_words() -> String:
	var lines := PackedStringArray(["Resolve — the heroes' pool: %d of %d" % [resolve, RESOLVE_CAP]])
	lines.append_array(_wrap_words("It fills by %d when a body of the warband falls, by %d when one is Broken, and by %d for a Perfect press — a cast graded Perfect, or a Perfect brace." % [
		RESOLVE_PER_KILL, RESOLVE_PER_BREAK, RESOLVE_PER_PERFECT]))
	lines.append_array(_wrap_words("Any hero may call one move on its own turn, beside its action:"))
	for move in RESOLVE_MOVES:
		lines.append_array(_resolve_move_words(move))
	lines.append_array(_wrap_words("It is empty at every fight's start."))
	return "\n".join(lines)


# ART PREVIEW — THE EFFECT PLAYER: plays `VFX_EFFECTS[vfx_name]` on the field from `from` to `to` (the field's coordinates)
# and returns at once; the beats run on the field's own tweens and timers and every sprite frees itself. A beat whose strip
# is missing is skipped. It reads and writes nothing of the fight. A `caster` whose class has a cast point (`VFX_CAST_POINT`, the
# Mage's staff) carries the flash there as he lunges, and the projectile leaves from where the point is by then.
func _vfx_play(vfx_name: String, from: Vector2, to: Vector2, caster: BattleUnit = null) -> void:
	if not VFX_EFFECTS.has(vfx_name):
		return
	var fx: Dictionary = VFX_EFFECTS[vfx_name]
	var dir := (to - from).normalized() if to != from else Vector2.RIGHT
	var carried := caster != null and not caster.is_companion and VFX_CAST_POINT.has(caster.hero_key)
	var point := Vector2.ZERO
	if carried:
		point = VFX_CAST_POINT[caster.hero_key]
		if dir.x < 0.0:
			point.x = -point.x
	var cast := _vfx_sprite(fx.get("cast", []), false)
	if cast != null:
		if carried:
			cast.reparent(caster, false)
		cast.position = point if carried else from + dir * VFX_CAST_REACH
		cast.flip_h = dir.x < 0.0
	var proj_beat: Array = fx.get("projectile", [])
	var impact_beat: Array = fx.get("impact", [])
	var flight := float(fx.get("flight", 0.35))
	get_tree().create_timer(VFX_CAST_LEAD).timeout.connect(func() -> void:
		if not is_inside_tree():
			return
		var proj := _vfx_sprite(proj_beat, true)
		if proj == null:
			_vfx_impact(impact_beat, to)
			return
		proj.position = caster.position + point if carried and is_instance_valid(caster) else from + dir * VFX_CAST_REACH
		proj.rotation = (to - proj.position).angle() if carried else dir.angle()
		var tw := create_tween()
		tw.tween_property(proj, "position", to, flight)
		tw.tween_callback(func() -> void:
			if is_instance_valid(proj):
				proj.queue_free()
			_vfx_impact(impact_beat, to)))


func _vfx_impact(beat: Array, at: Vector2) -> void:
	var hit := _vfx_sprite(beat, false)
	if hit != null:
		hit.position = at


# One beat as an animated sprite on the field: it loops (the projectile, freed by its flight) or plays once and frees itself.
func _vfx_sprite(beat: Array, loops: bool) -> AnimatedSprite2D:
	if beat.size() < 3 or not ResourceLoader.exists(String(beat[0])):
		return null
	var tex: Texture2D = load(String(beat[0]))
	if tex == null or tex.get_height() <= 0:
		return null
	var edge := tex.get_height()
	var count := int(tex.get_width() / edge)
	if count <= 0:
		return null
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", float(beat[1]))
	frames.set_animation_loop("default", loops)
	for i in count:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.filter_clip = true
		atlas.region = Rect2(i * edge, 0, edge, edge)
		frames.add_frame("default", atlas)
	var s := AnimatedSprite2D.new()
	s.sprite_frames = frames
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.scale = Vector2(float(beat[2]), float(beat[2]))
	s.z_index = VFX_Z
	add_child(s)
	if not loops:
		s.animation_finished.connect(s.queue_free)
	s.play("default")
	return s
