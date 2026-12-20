# BATCH LR — ONE OF THE ELEVEN FILES `scripts/battle.gd` WAS SPLIT INTO, BY THE DESIGNER's SHAPE.
# THE PLAYER's MENUS: the action bar and the ability list, the pickers, the items and Resolve menus, the tooltips and
# the restart, forfeit and settings windows.
# The chain, lowest first: battle.gd <- battle_warband.gd <- battle_rules.gd <- battle_display.gd <- battle_statuses.gd <- battle_strike.gd <- battle_cast.gd <- battle_specials_warrior.gd <- battle_specials_mage.gd <- battle_specials_cleric.gd <- battle_specials_hunter.gd <- battle_specials_enemy.gd <- battle_bot.gd <- battle_end.gd <- battle_menus.gd <- battle_scene.gd.
# Every constant, variable and signal is declared in `battle.gd`; a function lives in the lowest file that can reach
# what it calls (GDScript refuses a call to a function only a file above declares). Nothing inside a function moved.
extends "res://scripts/battle_end.gd"

# ---------- UI ----------

func _build_ui() -> void:
	ui = CanvasLayer.new()
	ui.child_entered_tree.connect(_take_fight_theme)  # BATCH LM §3 — one look for the fight
	child_entered_tree.connect(_take_fight_theme_on)  # BATCH LM §3 — and on the strips laid on the fight itself
	add_child(ui)

	# Burger menu: run controls without leaving the battle scene.
	# (All battle UI runs ~20% smaller than the first draft by design.)
	var burger := MenuButton.new()
	burger.text = "☰"
	burger.custom_minimum_size = Vector2(37, 34)
	burger.position = Vector2(12, 10)
	burger.flat = false
	Look.compact(burger)  # fix/1080p-polish — a glyph: too small for the button art's ends
	var bpop := burger.get_popup()
	bpop.add_item("Restart Run", 0)
	# Batch AA: the tester's exit from a fight that will not end. Real play
	# only — the entry is never even BUILT under sim/autoplay, so no code
	# path can reach a forfeit from the harness (same guard discipline as
	# Batch Z's orientation cards; _do_forfeit re-checks anyway).
	if _forfeit_allowed():
		bpop.add_item("Forfeit Run", 4)
	bpop.add_item("Glossary", 3)
	bpop.add_item("Settings", 1)
	bpop.add_item("Exit to Main Menu", 2)
	bpop.id_pressed.connect(_on_burger)
	ui.add_child(burger)

	var bar_panel := PanelContainer.new()
	bar_panel.position = Vector2(56, 10)
	ui.add_child(bar_panel)
	turn_bar = HBoxContainer.new()
	turn_bar.add_theme_constant_override("separation", 3)
	bar_panel.add_child(turn_bar)

	# BATCH LM §1 — THE BAR: the hero's buttons in one row, centred, its foot at BAR_FOOT (`_show_actions` lays them; the
	# cards' list stands up from *Abilities ▾*). LL laid the cards face up in a tray here for one batch.
	_bar_holder = CenterContainer.new()
	_bar_holder.position = Vector2(0, _bar_top())
	_bar_holder.size = Vector2(1536, BAR_BTN_H + 2 * BAR_PAD)
	_bar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_bar_holder)
	action_panel = PanelContainer.new()
	action_panel.add_theme_stylebox_override("panel", _bar_box())
	_bar_holder.add_child(action_panel)
	action_box = HBoxContainer.new()
	action_box.add_theme_constant_override("separation", int(BAR_GAP))
	action_panel.add_child(action_box)
	action_panel.visible = false
	_build_card_detail()

	history_panel = PanelContainer.new()
	history_panel.position = Vector2(1276, 10)
	history_panel.self_modulate = Color(1, 1, 1, 0.85)
	ui.add_child(history_panel)
	history = RichTextLabel.new()
	history.bbcode_enabled = true
	history.scroll_following = true
	history.custom_minimum_size = Vector2(240, 152)
	if Look.skin_on():  # fix/1080p-polish — the panel keeps its outer size; its words stand inside the 2x rim
		history.custom_minimum_size -= Vector2.ONE * 2.0 * Look.skin_rim()
	history.add_theme_font_size_override("normal_font_size", 10)
	history_panel.add_child(history)
	# The log can be tucked away; the little button stays to bring it back.
	_log_toggle = Button.new()
	_log_toggle.text = "–"
	_log_toggle.custom_minimum_size = Vector2(24, 20)
	_log_toggle.position = Vector2(1502, 11)
	_log_toggle.tooltip_text = "Hide / show the combat log"
	Look.compact(_log_toggle)  # fix/1080p-polish — a glyph or a short word: too small for the button art's ends
	_log_toggle.pressed.connect(_toggle_log)
	ui.add_child(_log_toggle)

	# Batch AA: the stalemate nudge. A plain label with input ignored — it can
	# never take a click from a live skill check, and it does NOT gate
	# _modal_open(). Hidden until the fight has run absurdly long.
	_forfeit_nudge = Label.new()
	_forfeit_nudge.visible = false
	_forfeit_nudge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_forfeit_nudge.add_theme_font_size_override("font_size", 13)
	_forfeit_nudge.add_theme_color_override("font_color", Color(0.85, 0.7, 0.4))
	_forfeit_nudge.text = "This fight is not resolving — Forfeit Run is in the ☰ menu."
	# BATCH IH §6 — UNDER THE TURN STRIP, NOT ACROSS IT: at y 52 its line lay over the strip's
	# portraits (the strip runs to y 88), and it was sized before it was parented (22 px, not 18).
	BattleUnit._put(ui, _forfeit_nudge, Vector2(56, 92), Vector2(700, 18))


	_build_skill_check_ui()


func _on_burger(id: int) -> void:
	match id:
		0:  # Restart Run: asks first (LK §4), then abandons this run and heads back to the draft.
			_open_restart_confirm()
		1:
			_open_settings_overlay()
		2:  # The run resumes where `Run.resume_scene` places it: THIS fight,
			# from its opening (BATCH GF). It used to say "the last saved map
			# node" — which was this node, already counted as walked.
			# BATCH GH — against a reset warband, with the party as it stands
			# here: what it lost is written before the scene goes.
			_bank_party_losses()
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		3:
			_open_glossary()
		4:
			_open_forfeit_confirm()

func _open_restart_confirm() -> void:
	if _restart_panel != null and is_instance_valid(_restart_panel):
		return
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.set_meta("restart_confirm", true)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.7)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = RESTART_TITLE
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.9, 0.45, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var body := Label.new()
	body.text = RESTART_BODY
	body.add_theme_font_size_override("font_size", 14)
	body.add_theme_color_override("font_color", Color(0.78, 0.74, 0.66))
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(body)
	var go := Button.new()
	go.text = "Restart the run"
	go.custom_minimum_size = Vector2(360, 38)
	go.pressed.connect(_do_restart)
	vbox.add_child(go)
	var keep := Button.new()
	keep.text = "Keep playing"
	keep.custom_minimum_size = Vector2(360, 42)
	keep.pressed.connect(_close_restart_confirm)
	vbox.add_child(keep)
	ui.add_child(overlay)
	_restart_panel = overlay


func _close_restart_confirm() -> void:
	if _restart_panel != null and is_instance_valid(_restart_panel):
		_restart_panel.queue_free()
	_restart_panel = null


func _do_restart() -> void:
	_close_restart_confirm()
	Run.clear_save()
	Run.active = false
	get_tree().change_scene_to_file("res://scenes/draft.tscn")


# One line, once, real play only. It ends nothing, touches no HP and alters
# no outcome — it only tells a tester that the exit exists.
func _maybe_nudge_forfeit(turns_taken: int) -> void:
	if _forfeit_nudged or turns_taken < FORFEIT_NUDGE_TURNS:
		return
	if not _forfeit_allowed():
		return
	_forfeit_nudged = true
	if _forfeit_nudge != null and is_instance_valid(_forfeit_nudge):
		_forfeit_nudge.visible = true
	_log("This fight is not resolving. Forfeit Run waits in the ☰ menu.", "#d9b168")


# Real play, inside a live run, and nothing the harness drives. Checked when
# the menu entry is BUILT and again when the forfeit actually fires.
func _forfeit_allowed() -> bool:
	return Run.active and not Run.sim_run and not sim and not autoplay


func _open_forfeit_confirm() -> void:
	if not _forfeit_allowed() or battle_over:
		return
	if _forfeit_panel != null and is_instance_valid(_forfeit_panel):
		return
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.7)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "FORFEIT THIS RUN?"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.9, 0.45, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var body := Label.new()
	body.text = "The run ends here, exactly as a wipe would.\nThis cannot be undone.\n\nWhy are you stopping? (it goes in the summary)"
	body.add_theme_font_size_override("font_size", 14)
	body.add_theme_color_override("font_color", Color(0.78, 0.74, 0.66))
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(body)
	for pair in FORFEIT_REASONS:
		var btn := Button.new()
		btn.text = String(pair[1])
		btn.custom_minimum_size = Vector2(360, 38)
		btn.pressed.connect(_do_forfeit.bind(String(pair[0]), String(pair[1])))
		vbox.add_child(btn)
	var cancel := Button.new()
	cancel.text = "Keep fighting"
	cancel.custom_minimum_size = Vector2(360, 42)
	cancel.pressed.connect(_close_forfeit_confirm)
	vbox.add_child(cancel)
	ui.add_child(overlay)
	_forfeit_panel = overlay


func _close_forfeit_confirm() -> void:
	if _forfeit_panel != null and is_instance_valid(_forfeit_panel):
		_forfeit_panel.queue_free()
	_forfeit_panel = null


# Ends the run down the SAME path a wipe takes (snapshot -> Run.active
# false -> clear_save -> summary), with two differences that keep the data
# honest: the Profile books a forfeit rather than a wipe, and the summary's
# outcome line reads "forfeited", never "wiped".
func _do_forfeit(reason_id: String, reason_label: String) -> void:
	if not _forfeit_allowed() or battle_over:
		return
	_close_forfeit_confirm()
	battle_over = true
	if _readout != null:
		_readout.finish(false, false, reason_label)
	Profile.note_forfeit(Run.chronicle_keys())
	# BATCH BL §2: a forfeit never reaches `_check_end`, so the fight being
	# walked away from would be missing from the recap entirely — and §2 says
	# that fight is exactly what the tester wants explained. Banked here, before
	# the snapshot, so the abandoned battle IS the final battle.
	_bank_run_ledgers()
	# Snapshot BEFORE the clear — the Batch Z rule, unchanged.
	var snap := _run_snapshot("forfeit", "")
	snap["forfeit_reason"] = reason_label
	snap["forfeit_reason_id"] = reason_id
	Run.active = false
	Run.clear_save()
	_show_run_summary(snap)


func _open_glossary() -> void:
	if _glossary != null and is_instance_valid(_glossary):
		return
	_glossary = GlossaryPanel.open(ui)


# In-battle settings: a small overlay so the fight isn't lost to a scene change.
func _open_settings_overlay() -> void:
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.55)
	ui.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(568, 264)
	panel.custom_minimum_size = Vector2(400, 240)
	ui.add_child(panel)
	_settings_panel = panel   # BATCH LL §5 — held, so `_modal_open` sees it and Esc closes it
	_settings_dim = dim
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var vol_label := Label.new()
	vol_label.text = "Master Volume"
	vbox.add_child(vol_label)
	var vol := HSlider.new()
	vol.min_value = 0.0
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = Settings.volume
	vol.custom_minimum_size = Vector2(360, 30)
	vol.value_changed.connect(_on_overlay_volume)
	vbox.add_child(vol)
	var fs := CheckBox.new()
	fs.text = "Fullscreen"
	fs.button_pressed = Settings.fullscreen
	fs.toggled.connect(_on_overlay_fullscreen)
	vbox.add_child(fs)
	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(160, 40)
	close.pressed.connect(_close_settings_overlay.bind(dim, panel))
	vbox.add_child(close)


func _on_overlay_volume(v: float) -> void:
	Settings.volume = v
	Settings.apply()
	Settings.save()


func _on_overlay_fullscreen(on: bool) -> void:
	Settings.fullscreen = on
	Settings.apply()
	Settings.save()


func _close_settings_overlay(dim: ColorRect, panel: PanelContainer) -> void:
	if is_instance_valid(dim):
		dim.queue_free()
	if is_instance_valid(panel):
		panel.queue_free()
	_settings_panel = null
	_settings_dim = null


# Items are shared by the party and never consume the turn: the action
# panel comes right back after the effect resolves. Limit: one item per
# character per turn.
# Cancelled a targeted item: give it back and reopen the action bar.
func _refund_item(item_id: String) -> void:
	items[item_id][1] += 1
	item_used = false
	if Run.active:
		Run.run_track["consumables_used"] = maxi(Run.track("consumables_used") - 1, 0)  # feat/fight-modifiers — handed back
	_bank_party_losses()  # BATCH GH: the save gives it back with the pouch
	if current_hero != null and not current_hero.dead:
		_show_actions(current_hero)


func _use_item(item_id: String) -> void:
	# BATCH CT §1: the pouch is a SLOT LIST, so an id the party does not HOLD has
	# no entry here at all — `items[item_id]` on it is a missing-key crash rather
	# than a zero count. The picker only ever offers held slots, so this guard is
	# for the hotkey path and for a test firing an id directly; it is the same
	# belt-and-braces second gate the shop's buy button already carries.
	if not items.has(item_id) or items[item_id][1] <= 0 or item_used:
		return
	item_used = true
	_target_what = String(items[item_id][0])  # BATCH LL §3 — the target line names the item
	action_panel.visible = false
	items[item_id][1] -= 1
	if Run.active:
		Run.track_add("consumables_used")  # feat/fight-modifiers — the run's tracking
	# BATCH GH — AN ITEM IS SPENT THE MOMENT IT IS USED, and the save says so
	# before its effect resolves; a target picker cancelled hands it back through
	# `_refund_item`, which writes the pouch again.
	_bank_party_losses()
	match item_id:
		"bomb":
			# BATCH CT §6: the damage rides `Run.combat_wins` at the heroes' own
			# +2%-per-win rate. Base 50, so a run opens unchanged.
			var bomb_dmg: int = Run.bomb_damage() if Run.active \
				else Run.BOMB_BASE_DAMAGE
			_message("Bomb thrown!")
			_log("Item: Bomb — %d dmg to all enemies" % bomb_dmg, "#e0c060")
			_sfx("bomb", -2.0)
			_shake()
			# BATCH HY §1b — A BOMB IS THE POUCH'S, NOT A HERO'S, AND ITS FRAME SAYS SO.
			# It is thrown on a hero's turn before any action, so until HY it dealt under
			# the last action's frame — a Vow of Silence worn by whoever acted last could
			# blank it, and an enemy's Penance could bill for it. It credits nobody's
			# dealt ledger, so the frame names nobody: no vow reads it, no mirror and no
			# rule engine is paid off it. The frame it found is put back after.
			var bm_was_src := _dmg_src
			var bm_was_label := _dmg_label
			var bm_was_name := _dmg_src_name
			_dmg_frame(null, String(Run.ITEM_INFO["bomb"][0]))
			for e in enemies.filter(func(en): return _pickable(en)):
				var bm_hit := _rootbound_precut(e, bomb_dmg)  # BATCH KE §1 — cut before this site prints and books (`_rootbound_precut`)
				var result: Dictionary = e.take_hit(bm_hit, 0)
				e.float_text(str(bm_hit), Color(1.0, 0.8, 0.4))
				if result.died:
					_message("%s falls!" % e.unit_name)
					_log("† %s dies" % e.unit_name, "#e05050")
			_dmg_frame(bm_was_src, bm_was_label, bm_was_name)
			await _wait(0.8)
			_rebuild_turn_bar()
			_check_end()
		"health":
			var living := heroes.filter(func(h): return not h.dead)
			var heal_target: BattleUnit = living[0]
			if living.size() > 1:
				heal_target = await _pick_target(living)
			if heal_target == null:
				_refund_item(item_id)
				return
			# BATCH CT §6: 20% of the drinker's MAXIMUM, not a flat 40. The heal
			# reports what actually landed (heal_amount clamps at full health), so
			# the float and the log can never claim a heal the hero did not get.
			var hp_want: int = Run.health_potion_heal(heal_target.max_hp)
			var hp_got: int = heal_target.heal_amount(hp_want, true)
			_sfx("potion", -6.0)
			# A refused heal has ALREADY floated its own reason (Bloodless, the
			# Ancient Pact), so a "+0" on top of it would be noise stacked on the
			# answer. The old flat version floated "+40" through those refusals
			# regardless, which was simply untrue.
			if hp_got > 0:
				heal_target.float_text("+%d" % hp_got, Color(0.4, 0.9, 0.45))
			_message("%s drinks a Health Potion" % heal_target.unit_name)
			_log("Item: Health Potion — %s +%d HP" % [heal_target.unit_name, hp_got],
				"#e0c060")
			await _wait(0.5)
		"mana":
			var drinkers := heroes.filter(func(h): return not h.dead)
			var mana_target: BattleUnit = drinkers[0]
			if drinkers.size() > 1:
				mana_target = await _pick_target(drinkers)
			if mana_target == null:
				_refund_item(item_id)
				return
			# BATCH CT §6: 40% of MAXIMUM resource, which is the old flat 40 exactly
			# at the base max of 100 — a run opens unchanged on this one. Reports
			# what landed rather than what was asked for, same as the heal above.
			var mp_want: int = Run.mana_potion_restore(mana_target.max_resource)
			var mp_before: int = mana_target.resource
			mana_target.resource = mini(mana_target.resource + mp_want,
				mana_target.max_resource)
			var mp_got: int = mana_target.resource - mp_before
			mana_target.refresh_bars()
			_sfx("potion", -8.0, 1.2)
			mana_target.float_text("+%d %s" % [mp_got, mana_target.resource_name],
				Color(0.5, 0.7, 1.0))
			_message("%s drinks a Mana Potion" % mana_target.unit_name)
			_log("Item: Mana Potion — %s +%d %s" % [mana_target.unit_name, mp_got,
				mana_target.resource_name], "#e0c060")
			await _wait(0.5)
		"revive":
			var fallen := heroes.filter(func(h): return h.dead)
			if fallen.is_empty():
				items[item_id][1] += 1
				item_used = false
				_bank_party_losses()
				return
			var target: BattleUnit
			if fallen.size() == 1:
				target = fallen[0]
			else:
				target = await _pick_target(fallen)
			if target == null:
				_refund_item(item_id)
				return
			target.revive(0.5)
			_sfx("potion", -5.0, 0.8)
			target.float_text("REVIVED", Color(0.5, 1.0, 0.6))
			if current_hero != null:
				target.next_time = current_hero.next_time + BASIC_DELAY * 100.0 / target.effective_speed()
			_message("%s returns to the fight!" % target.unit_name)
			_log("Item: Revive Potion — %s revived at 50%% HP" % target.unit_name, "#e0c060")
			_rebuild_turn_bar()
			await _wait(0.6)
		"defense":
			_sfx("potion", -6.0, 0.9)
			_message("The heroes brace!")
			_log("Item: Defense Potion — heroes gain Fortify", "#e0c060")
			for h in heroes.filter(func(he): return not he.dead):
				_apply_status(h, "fortify", 3)
			await _wait(0.6)
		# ---------- BATCH CT §4: the three new ones ----------
		"cleanse":
			# THE HOLE THIS CLOSES IS REAL: a hero's cleanse is a CLERIC's (Unburden),
			# so a party without a Cleric has no answer to a debuff at all — and that
			# worsens the moment enemy interference lands. (HT §3: this said Cleansing
			# Rite is a Cleric ability; the rite is the warband's Ritual Chanter's.)
			#
			# IT READS `DEBUFF_IDS` RATHER THAN A HAND-ROLLED LIST, exactly as §4
			# required, and it does so through `_cleansable_debuffs` — the same
			# derivation the Rite itself uses. That helper IS the DEBUFF_IDS read
			# plus the three carve-outs that already exist for stated reasons:
			# `broken` and `bleed` are METER states rather than afflictions, and
			# sticky poison (Slow Acting, Perfected Toxin) "refuses every cleanse,
			# this one included". Using raw DEBUFF_IDS here would have made a 35g
			# consumable strictly better than the Cleric ability it stands in for,
			# which is the opposite of standing in for it.
			var cl_living := heroes.filter(func(h): return not h.dead)
			var cl_afflicted := cl_living.filter(
				func(h): return not _cleansable_debuffs(h).is_empty())
			if cl_afflicted.is_empty():
				# Nothing to strip: the draught is handed back rather than drunk.
				# A consumable that vanishes for no effect is the same silent theft
				# the item cap's refusal message exists to avoid.
				_refund_item(item_id)
				_message("No one is afflicted — the draught stays corked.")
				return
			var cl_target: BattleUnit = cl_afflicted[0]
			if cl_afflicted.size() > 1:
				cl_target = await _pick_target(cl_afflicted)
			if cl_target == null:
				_refund_item(item_id)
				return
			var cl_taken := PackedStringArray()
			for cl_s in _cleansable_debuffs(cl_target):
				cl_taken.append(String(cl_s.get("id", "")))
			for cl_id in cl_taken:
				cl_target.remove_status(cl_id)
			_sfx("potion", -6.0, 1.1)
			cl_target.float_text("CLEANSED", Color(0.6, 0.95, 0.85))
			_message("%s is cleansed!" % cl_target.unit_name)
			_log("Item: Cleansing Draught — %s loses %d debuff%s" % [
				cl_target.unit_name, cl_taken.size(),
				"" if cl_taken.size() == 1 else "s"], "#e0c060")
			await _wait(0.6)
		"visage":
			# FLAGGED, NOT TUNED (§4's own words). Nothing else in the game applies
			# a permanent, party-wide debuff from one button that costs no turn.
			# The -15% magnitude is modest for exactly that reason.
			var vs_living := enemies.filter(func(en): return _pickable(en))
			if vs_living.is_empty():
				_refund_item(item_id)
				_message("Nothing left to curse.")
				return
			_sfx("potion", -4.0, 0.7)
			_shake()
			_message("The Visage opens its eyes!")
			for vs_e in vs_living:
				# -1 turns is the battle-long convention (`_turns_left` reads it as
				# 999 remaining); `force` is NOT passed, so nothing here bypasses an
				# immunity the rest of the game respects.
				_apply_status(vs_e, "hexed", -1)
			_log("Item: Cursed Visage — %d enem%s Hexed for the battle (-15%% damage)" % [
				vs_living.size(), "y" if vs_living.size() == 1 else "ies"], "#e0c060")
			await _wait(0.8)
		"hourglass":
			# WRITTEN THROUGH `next_time`, which is the field Revive already
			# re-slots a returning hero with — §4 was explicit that there must not
			# be a second scheduling path, and there is not. The idiom is
			# Watchtower's exactly: find the soonest OTHER unit and land just
			# ahead of it, clamped to `_clock` so nothing is scheduled in the past.
			# Landing at `soonest - 0.01` rather than incrementing is also what
			# waives the initiative delay of the current action — there is no
			# BASIC_DELAY added anywhere on this path.
			var hg_living := heroes.filter(
				func(h): return not h.dead and not h.is_companion)
			if hg_living.is_empty():
				_refund_item(item_id)
				return
			# ANY living hero, not only the one acting (§4).
			var hg_target: BattleUnit = hg_living[0]
			if hg_living.size() > 1:
				hg_target = await _pick_target(hg_living)
			if hg_target == null:
				_refund_item(item_id)
				return
			var hg_soonest := INF
			for hg_u in heroes + enemies:
				if hg_u == hg_target or hg_u.dead:
					continue
				if hg_u.next_time < hg_soonest:
					hg_soonest = hg_u.next_time
			if hg_soonest < INF:
				hg_target.next_time = maxf(hg_soonest - 0.01, _clock)
			else:
				hg_target.next_time = _clock
			_sfx("potion", -5.0, 1.3)
			hg_target.float_text("NEXT", Color(0.95, 0.85, 0.45))
			_message("%s steps out of the hour!" % hg_target.unit_name)
			_log("Item: Resonating Hourglass — %s acts next" % hg_target.unit_name,
				"#e0c060")
			# A queue that reorders invisibly reads as a bug (§4).
			_rebuild_turn_bar()
			await _wait(0.6)
	_bank_party_losses()  # BATCH GH: and what the item did, once it has done it
	if not battle_over and current_hero != null and not current_hero.dead:
		_show_actions(current_hero)


func _show_actions(u: BattleUnit) -> void:
	# BATCH LM §1 — the old buttons leave the bar at once (and the cards' list with its button), so the bar is laid from its
	# new buttons alone.
	for child in action_box.get_children():
		action_box.remove_child(child)
		child.queue_free()
	_ability_list = null
	_abilities_btn = null
	_items_btn = null
	_resolve_btn = null
	_card_detail_hide()
	_clear_delay_preview()
	_target_what = ""   # BATCH LL §3 — no name outlives the turn's choice
	called_mode = ""   # BATCH LL §2 — a Called Shot backed out of at its target forgets its spot; the next one asks again
	_close_summon_picker()
	_close_item_picker()
	_close_resolve_picker()
	_close_called_picker()  # BATCH LL §2 — every picker closes when the bar is laid again
	# Hotkeys map to menu entries, not raw ability slots: the basic attack is
	# always Q, "Summon Companion" (when the hero has summons) owns W, and the
	# remaining abilities take the following keys in kit order.
	var basic: Ability = u.abilities[0]
	_menu_entries = [{"ability": basic}]
	# Call of the Wild lives inside the summon group, not on its own slot.
	var summons: Array = []
	for i in range(1, u.abilities.size()):
		if u.abilities[i].special in ["summon", "call_wild"]:
			summons.append(u.abilities[i])
	if not summons.is_empty():
		_menu_entries.append({"summons": summons})
	for i in range(1, u.abilities.size()):
		if u.abilities[i].special not in ["summon", "call_wild"]:
			_menu_entries.append({"ability": u.abilities[i]})
	# BATCH LM §1 — THE BAR AGAIN, AND THE CARDS IN ITS LIST (the designer, after playing LL's tray: *"i want the battle controls
	# returned to how they were with the drop down menus, but keep the sleek appearance, it made it easier to use the hotkeys"*).
	# The basic attack is the bar's first button and keeps Q; every other card is a row of the list that stands straight up from
	# *Abilities ▾* — each the button `_ability_popup_button` builds, its key first, its price after the name, its gate lines, its
	# lit state and its press, as the list held them until LL. The list is built with the bar and lives under its button, shut
	# until the button opens it (`_toggle_ability_list`), so a reader of the bar finds every card's button in it, open or shut.
	# (LL laid the cards face up in a tray for one batch.)
	action_box.add_child(_bar_button(_ability_popup_button(u, basic, null, 0), basic.display_name))
	_abilities_btn = Button.new()
	_abilities_btn.text = "Abilities ▾"
	_abilities_btn.toggle_mode = true
	_abilities_btn.disabled = _menu_entries.size() <= 1
	_abilities_btn.pressed.connect(_toggle_ability_list)
	action_box.add_child(_bar_button(_abilities_btn))
	var made := _list_panel("ABILITIES", PICKER_TITLE_COLOR, _abilities_btn, LIST_KEYS)
	_ability_list = made[0]
	var list: VBoxContainer = made[1]
	_abilities_btn.add_child(_ability_list)
	_ability_list.top_level = true
	_ability_list.visible = false
	# BATCH HU §1 — the rows of the page this hero last showed. One page holds every row
	# when the list fits, and then nothing below differs from the list before HU.
	var pages := _bar_pages()
	var page := clampi(int(_bar_page.get(u, 0)), 0, pages - 1)
	var first_row := 1 + page * BAR_PAGE_ROWS
	var end_row := mini(first_row + BAR_PAGE_ROWS, _menu_entries.size())
	for e_idx in range(first_row, end_row):
		var entry: Dictionary = _menu_entries[e_idx]
		if entry.has("summons"):
			# The companion's row: opens the summon picker where the list stood (Tab cycles, Space picks, Esc closes).
			# With a beast already out it becomes the Swap (10 Mana, shared 3cd
			# — `SWAP_COOLDOWN`; Quick Whistle shaves all three).
			var swapping := _beasts(u).size() >= _beast_cap(u)
			var group_btn := Button.new()
			group_btn.text = "[%s] %s Companion ▸" % [_hotkey_name(e_idx),
				"Swap" if swapping else "Summon"]
			if swapping:
				# BATCH HB — the +1 Loyalty is Pack Bond's (`_gain_loyalty`), and every
				# Hunter swaps since HB, so the tooltip says it only to its holder.
				group_btn.tooltip_text = "Swap the active companion (%d %s, %.1f int,\nshared %d-turn cooldown). The newcomer\narrives with its swap effect%s." % [SUMMON_SWAP_COST,
					u.resource_name, SUMMON_SWAP_DELAY, SWAP_COOLDOWN, " and\n+1 Loyalty" if u.has_engine("pack") else ""]
				if u.the_pack > 0:
					group_btn.tooltip_text += "\nThe newcomer replaces whichever companion\nholds LESS Loyalty (ties: the older)."
				if u.cooldowns.get("Swap Companion", 0) > 0:
					group_btn.tooltip_text += "\n(Swap recovering: %d turn(s))" % \
						u.cooldowns["Swap Companion"]
			else:
				# BATCH LM §4 — one verb for Space in every picker's words (LL's *Space summons* left here).
				group_btn.tooltip_text = "Choose which companion answers the call.\n" \
					+ "Tab cycles the options, Space picks.\n" \
					+ ("The Pack: two companions run at once." if u.the_pack > 0 \
					else "Only one companion at a time.")
			group_btn.pressed.connect(_on_summon_group_pressed)
			_picker_row(list, group_btn, "%s Companion" % ("Swap" if swapping else "Summon"))
		else:
			var ab_e: Ability = entry["ability"]
			_picker_row(list, _ability_popup_button(u, ab_e, null, e_idx), ab_e.display_name)
	if pages > 1:
		list.add_child(_bar_pager(u, page, pages))
	# The bar's other doors: the shared pouch, the heroes' Resolve, and a holder's Empower or Overdraw — each the button it
	# was, its words in the detail box.
	_items_btn = _bar_button(_build_items_menu(), "Items")
	action_box.add_child(_items_btn)
	_resolve_btn = _bar_button(_build_resolve_menu(u), "Resolve")  # BATCH LB
	action_box.add_child(_resolve_btn)
	# Mercy (Holy Cleric): the Empower toggle arms the next supporting cast
	# for +1 stack. Empowered casts forgo their perfect bonus.
	if u.second_resource_name == "Mercy":
		var emp_btn := Button.new()
		emp_btn.toggle_mode = true
		emp_btn.button_pressed = empower_armed
		# BATCH IE §4 — NO GLYPH: ✦ names a rune (ID's ruling 1, answered at IE §0.1), and this
		# toggle is neither a rune nor a count of runes.
		emp_btn.text = "Empower (C)"
		emp_btn.disabled = u.second_resource < 1 and u.avatar_of_mercy <= 0
		emp_btn.tooltip_text = "Spend +1 Mercy to Empower the next\nGreater Heal / Renewal / Hymn /\nResurrection / Divine Plea. Empowered\ncasts forgo their perfect bonus.\nC toggles."
		if u.avatar_of_mercy > 0:
			emp_btn.tooltip_text += "\nAvatar of Mercy: it costs nothing and\nGRANTS a stack instead."
		emp_btn.toggled.connect(func(on: bool): empower_armed = on)
		action_box.add_child(_bar_button(emp_btn, "Empower"))
	# BATCH KB — THE AMBUSHER's OVERDRAW: chosen before the card, as Empower is, so no step waits between the pick and
	# the cast; each press asks for one more copy and wraps to none. Hovering a card shows where the turn lands.
	if u.has_engine("ambusher"):
		var od_btn := Button.new()
		od_btn.text = _overdraw_face()
		od_btn.tooltip_text = ("Add copies of the next attack's arrow,\neach shot at its main target. Each copy\n"
			+ "pushes the next turn further out. V adds\none, up to %d, then none. A card takes\n"
			+ "only the copies its cap allows; the turn\nbar shows where the turn lands.") % Classes.OVERDRAW_MAX_ARROWS
		od_btn.pressed.connect(_on_overdraw_pressed.bind(od_btn))
		action_box.add_child(_bar_button(od_btn, "Overdraw"))
	action_panel.visible = true


# One card of the hero's — a row of the Abilities list, or the bar's basic attack: hotkey + label with cost, tooltip, preview.
# `key_idx` is the entry's position in _menu_entries (= its hotkey slot).
# BATCH LM §1 — the one builder of a card's button, a row of the list again (LL laid it as a tray's tile for one batch);
# `_popup` was the old list's own window, kept in the signature so a reader that hands one still builds the same button.
func _ability_popup_button(u: BattleUnit, ab: Ability, _popup = null,
		key_idx := -1) -> Button:
	var label: String = ab.display_name
	# BATCH CM §1 — THE TELL, first of three surfaces. A glyph rather than words
	# because the button is 184px and already carries a hotkey, a cost and a
	# cooldown; the WORDS are two lines below in the tooltip, which is where
	# every other gate on this button explains itself (the Death Ray rule: a
	# button that behaves unusually has to say why, or the player learns the
	# wrong rule). It does NOT tint the label — `_mark_upgraded` owns the font
	# colour here, and two marks fighting over one override is how one of them
	# silently stops existing.
	if ab.gated:
		label = "⚠ " + label
	var hk := _hotkey_name(key_idx)
	if hk != "":
		label = "[%s] %s" % [hk, label]
	# BATCH IO §4 — THE BUTTON PRINTS THE PRICE THE DOOR CHARGES (`_eff_cost`), the one the
	# usability door lights it by, so under Warded it reads 38 where it read the list's 30 and
	# the number and the lit state can no longer disagree. A card with no list price shows none.
	if ab.cost > 0:
		label += "   %d %s" % [_eff_cost(u, ab), u.resource_name]
	elif ab.faith_cost > 0:
		label += "   %d %s" % [ab.faith_cost, u.second_resource_name]
	if u.cooldown_left(ab) > 0:
		label += "   (CD %d)" % u.cooldown_left(ab)
	var ab_btn := Button.new()
	ab_btn.text = label
	ab_btn.custom_minimum_size = Vector2(184, 30)
	ab_btn.add_theme_font_size_override("font_size", 13)
	ab_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	ab_btn.tooltip_text = _ability_tooltip(u, ab)
	if ab.special in ["kill_command", "bestial", "spirit_bond"] \
			and _beasts(u).is_empty():
		ab_btn.tooltip_text += "\n(No living companion)"
	if ab.special == "resurrection" and not heroes.any(func(h): return h.dead):
		ab_btn.tooltip_text += "\n(No fallen heroes)"
	if ab.special == "stabilize" and u.second_resource <= 2 + u.still_mind_ranks:
		ab_btn.tooltip_text += "\n(Requires more than %d Resonance)" % (2 + u.still_mind_ranks)
	if ab.special == "overcharge" and not u.overcharge_ready():
		ab_btn.tooltip_text += "\n(Already Overcharged %s this battle)" % (
			"twice" if u.overcharge_extra > 0 else "once")
	# BATCH BU — a gate that darkens a button has to SAY why, and say the LIVE
	# number, or the player learns the wrong rule (Death Ray's lesson, directly
	# below). Both of these read an accumulation that is simply not there yet.
	if ab.special == "reprisal" and u.healing_done_recent() <= 0:
		ab_btn.tooltip_text += "\n(No healing landed in the last two turns)"
	if ab.special == "transference" and not enemies.any(func(e): \
			return _pickable(e) and e.status_stacks("ruin") > 0):
		ab_btn.tooltip_text += "\n(No Ruin on the field to move)"
	# BATCH CE — the tranche-3 Cleric gates say so too, with the LIVE number. A
	# darkened button that does not explain itself reads as a bug. ELEVATION
	# lost its gate at CG §2 and so has nothing to explain here.
	if ab.special == "jubilee" and u.faith_stacks < JUBILEE_MIN_FAITH:
		ab_btn.tooltip_text += "\n(Requires %d Faith held — you have %d)" % [
			JUBILEE_MIN_FAITH, u.faith_stacks]
	if ab.special == "requiem" and not enemies.any(func(e): \
			return _pickable(e) and e.status_stacks("ruin") > 0):
		ab_btn.tooltip_text += "\n(No Ruin on the field to consume)"
	# Death Ray's gate has to SAY so, and say the LIVE number, or a button dark
	# for most of a fight reads as a bug rather than as the ramp it measures.
	if ab.display_name == "Death Ray" and u.second_resource < DEATH_RAY_STACKS:
		ab_btn.tooltip_text += "\n(Requires %d Resonance — you have %d)" % [
			DEATH_RAY_STACKS, u.second_resource]
	# BATCH BT — every gate above SAYS so on the button it darkens, Death Ray's
	# rule: a button dark for most of a fight reads as a bug rather than as the
	# condition it is measuring.
	if ab.special == "funeral_pyre" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		ab_btn.tooltip_text += "\n(Nothing is Burning)"
	if ab.special == "killing_frost" \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("chilled")):
		ab_btn.tooltip_text += "\n(No Chilled enemy)"
	if ab.display_name == "Arcane Bolt" and u.second_resource < ARCANE_BOLT_MIN_STACKS:
		ab_btn.tooltip_text += "\n(Requires at least %d Resonance)" % ARCANE_BOLT_MIN_STACKS
	# BATCH CB — the three tranche-3 gates say so too. A darkened button that
	# does not explain itself is the same bug in a smaller form.
	if ab.special in ["firedraw", "pyre_wake"] \
			and not enemies.any(func(e): return _pickable(e) and e.has_status("burn")):
		ab_btn.tooltip_text += "\n(Nothing is Burning)"
	if ab.display_name == "Unmaking" and u.second_resource < UNMAKING_MIN_STACKS:
		ab_btn.tooltip_text += "\n(Requires at least %d Resonance)" % UNMAKING_MIN_STACKS
	# BATCH BV — same rule again: every gate above SAYS so on the button it
	# darkens, and Preparation's says it in the words of the mechanic rather than
	# the field, because a player meeting the first extra turn in the game has
	# nothing else to learn the rule from.
	#
	# BLOODBOND'S LINE IS NOT MISSING FROM THIS GROUP, IT MOVED: Batch CO's
	# general rule refuses that recast now and `_ability_tooltip` states it, so
	# a second string here would say the same thing twice on one button.
	if ab.special == "savage_sweep" and _beasts(u).is_empty():
		ab_btn.tooltip_text += "\n(No living companion)"
	if ab.special == "ghostpack" and u.kinds_summoned.is_empty():
		ab_btn.tooltip_text += "\n(You have summoned nothing yet this battle)"
	# BATCH HB §4 — a summon the dismissed pet refuses says so, on the same rule
	# as every line above: a darkened button explains itself.
	if ab.special in ["summon", "call_wilds"] and Classes.dismisses_pet(u.engines):
		ab_btn.tooltip_text += "\n(The %s fields no companion)" % Classes.engine_title(String(
			Classes.PET_DISMISSERS.filter(func(p): return u.engines.has(String(p)))[0]))
	if ab.display_name == "Hunt" and not enemies.any(func(e): \
			return _pickable(e) and _status_count(e) > 0):
		ab_btn.tooltip_text += "\n(Nothing on the field is afflicted)"
	# BATCH IL §0.2 — EXECUTE's GATE SAYS SO, IN THE VOICE THE OTHERS USE, its line read off
	# `_execute_line` — the door, the picker and the hover's answer — so the upgraded copy says 35%.
	# A RAGE GATE IS NOT A TARGET GATE: while he cannot pay, the button keeps the cost's own reason
	# (its price), and this line is not written — he cannot cast it at all, the stronger fact.
	if ab.display_name == "Execute" and _eff_cost(u, ab) <= u.resource \
			and not enemies.any(func(e): return _execute_qualifies(u, e)):
		ab_btn.tooltip_text += "\n(No enemy is below %d%% health or Broken)" % \
			int(round(_execute_line(u) * 100.0))
	# BATCH IM §3b — EVERY REFUSAL OF THE SEVEN SAYS WHY. Cull's and Cryoclasm's board gates darkened their
	# buttons with no line (the others' are above); and the door refuses a card that moves a thing from
	# ANOTHER enemy while the last one standing holds it, because its pick then offers nobody.
	if ab.special == "cull" and not enemies.any(func(e): \
			return _pickable(e) and _harvest_yield(e) > 0):
		ab_btn.tooltip_text += "\n(Nothing on the field can be reaped)"
	if ab.special == "cryoclasm" and _cryoclasm_source() == null:
		ab_btn.tooltip_text += "\n(No enemy is held in a prison)"
	if ab.special in ["firedraw", "transference", "cryoclasm"]:
		var pl_live: Array = enemies.filter(func(e): return _pickable(e))
		if pl_live.size() == 1 and _enemy_pick_pool(u, ab, pl_live).is_empty():
			var pl_last: BattleUnit = pl_live[0]
			if ab.special == "firedraw" and _burn_turns_on(pl_last) > 0:
				ab_btn.tooltip_text += "\n(The last enemy standing carries the only fire)"
			elif ab.special == "transference" and pl_last.status_stacks("ruin") > 0:
				ab_btn.tooltip_text += "\n(The last enemy standing carries the only Ruin)"
			elif ab.special == "cryoclasm" and _cryoclasm_source() == pl_last:
				ab_btn.tooltip_text += "\n(The last enemy standing is the only prison)"
	if ab.special == "preparation" and u.prep_pending > 0:
		ab_btn.tooltip_text += "\n(An extra turn is already pending)"
	# BATCH DV §3 — THE PHOENIX SAYS WHY, and it is TWO reasons rather than one.
	# Death Ray's rule, and the CO §3 rule the general refusal already follows:
	# a button this gate darkens has to explain itself, or the fix for a wasted
	# cast ships as a button that reads broken. The two arms are genuinely
	# different states to be in — the phoenix STANDING is a resource the player
	# still holds, the phoenix SPENT is gone for the battle — so they do not
	# share a sentence.
	if ab.special == "ashes" and u.ashes_used:
		ab_btn.tooltip_text += "\n(The phoenix has already risen this battle)"
	elif ab.special == "ashes" and u.ashes_return >= ASHES_RETURN_PERFECT:
		ab_btn.tooltip_text += "\n(Already wreathed — the next lethal blow returns you at %d%%)" % \
			u.ashes_return
	_mark_upgraded(ab_btn, u, ab)
	ab_btn.disabled = not _ability_usable(u, ab)
	ab_btn.pressed.connect(_on_ability_button.bind(ab))
	ab_btn.mouse_entered.connect(_preview_delay.bind(u, ab))
	ab_btn.mouse_exited.connect(_clear_delay_preview)
	return ab_btn


# BATCH HU §1 — HOW MANY PAGES THE ABILITIES LIST TAKES: its rows (every menu entry but the
# basic, which is its own button) a page's worth at a time, and never fewer than one.
func _bar_pages() -> int:
	var rows := _menu_entries.size() - 1
	return maxi(int(ceil(float(rows) / float(BAR_PAGE_ROWS))), 1)


# The pager row under the last card of a page: previous, the marker, next. Built only when
# the list takes more than one page (`_show_actions`), so a hero whose cards all fit never
# sees it. Each end's arrow is dark rather than wrapping round, so the marker always says
# which way the rest of the list lies.
func _bar_pager(u: BattleUnit, page: int, pages: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var prev := Button.new()
	prev.text = "◂ Prev"
	prev.custom_minimum_size = Vector2(60, PICKER_ROW_H)
	prev.add_theme_font_size_override("font_size", 13)
	prev.focus_mode = Control.FOCUS_NONE
	prev.disabled = page <= 0
	prev.tooltip_text = "The previous page of abilities."
	prev.pressed.connect(_turn_bar_page.bind(u, -1))
	var mark := Label.new()
	mark.text = "%d of %d" % [page + 1, pages]
	mark.custom_minimum_size = Vector2(56, PICKER_ROW_H)
	mark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.add_theme_font_size_override("font_size", 13)
	mark.add_theme_color_override("font_color", LOOK_QUIET)
	var nxt := Button.new()
	nxt.text = "Next ▸"
	nxt.custom_minimum_size = Vector2(60, PICKER_ROW_H)
	nxt.add_theme_font_size_override("font_size", 13)
	nxt.focus_mode = Control.FOCUS_NONE
	nxt.disabled = page >= pages - 1
	nxt.tooltip_text = "The next page of abilities."
	nxt.pressed.connect(_turn_bar_page.bind(u, 1))
	row.add_child(prev)
	row.add_child(mark)
	row.add_child(nxt)
	return row


# Turns the list one page and opens it again where it stood. The bar is rebuilt through
# `_show_actions` — the one builder — so a card on page two is the same button, with the
# same gates, tooltip and cast, as it would be on page one.
func _turn_bar_page(u: BattleUnit, step: int) -> void:
	if u == null or u.dead or u != current_hero:
		return
	_bar_page[u] = clampi(int(_bar_page.get(u, 0)) + step, 0, _bar_pages() - 1)
	_show_actions(u)
	_open_ability_list()


# ══ BATCH LM — THE FIGHT's MENUS: THE BAR AND ITS LISTS, IN LJ's LOOK ════════════════════════════════════════════════════════
#
# The designer played LL's tray and asked for the bar back: *"i want the battle controls returned to how they were with the drop
# down menus, but keep the sleek appearance, it made it easier to use the hotkeys"*. So the bar is 039b106's again — the basic
# attack, *Abilities ▾*, Items, Resolve, and Empower or Overdraw for their holders — and every list stands straight up from the
# button that opened it: the cards from *Abilities ▾*, the pouch from Items, the calls from Resolve; a companion's call and Called
# Shot's spot where the cards' list stands. What LL gave stays: every list is one shape (`_list_panel`: a title in capitals, one
# line of keys, rows of one size), a row's whole text shows in the detail box beside its list, the target line names the card,
# Esc backs out. The look is LJ's hero window, given to the whole fight by one theme (`_fight_theme`, §3).


# One button of the bar, in the bar's size: its words moved off the tooltip (which Godot draws without wrapping) into the detail
# box, read on hover above the bar (or beside the open list while one stands); `head` names it there. No focus, so a Space meant for a skill check never presses it.
func _bar_button(b: Button, head := "") -> Button:
	b.custom_minimum_size = Vector2(0, BAR_BTN_H)
	b.add_theme_font_size_override("font_size", 13)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.focus_mode = Control.FOCUS_NONE
	if head != "" and b.tooltip_text != "":
		var words := b.tooltip_text
		b.set_meta("card_text", words)
		b.set_meta("card_name", head)
		b.tooltip_text = ""
		b.mouse_entered.connect(_card_detail_show.bind(head, words, b))
		b.mouse_exited.connect(_card_detail_hide)
	return b


# §1 — THE CARDS' LIST: *Abilities ▾* opens it and shuts it; opening it shuts any picker, as every picker shuts the others.
func _toggle_ability_list() -> void:
	if _ability_list != null and is_instance_valid(_ability_list) and _ability_list.visible:
		_close_ability_list()
		return
	_open_ability_list()


func _open_ability_list() -> void:
	if _ability_list == null or not is_instance_valid(_ability_list) or not action_panel.visible:
		return
	_close_summon_picker()
	_close_item_picker()
	_close_resolve_picker()
	_close_called_picker()
	_ability_list.visible = true
	_place_list(_ability_list, _abilities_btn)
	if _abilities_btn != null and is_instance_valid(_abilities_btn):
		_abilities_btn.set_pressed_no_signal(true)


# Shuts the list (a card cast, a picker opened, Esc, the bar laid again); its button lit only while it stands.
func _close_ability_list() -> void:
	if _ability_list != null and is_instance_valid(_ability_list) and _ability_list.visible:
		_ability_list.visible = false
		_card_detail_hide()
		_clear_delay_preview()
	if _abilities_btn != null and is_instance_valid(_abilities_btn):
		_abilities_btn.set_pressed_no_signal(false)


# ONE SHAPE FOR EVERY LIST: a title in capitals, one line of keys, then the rows. Placed straight up from `anchor` each time
# its size, its showing or its button's place settles (`_place_list`). Returns [the panel, the rows' box]; the caller parents it.
func _list_panel(title_text: String, title_color: Color, anchor: Control, keys_text: String) -> Array:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _bar_box())
	p.custom_minimum_size = Vector2(PICKER_W, 0)
	p.set_meta("fight_picker", title_text)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	p.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", title_color)
	box.add_child(title)
	var keys := Label.new()
	keys.text = keys_text
	keys.add_theme_font_size_override("font_size", 10)
	keys.add_theme_color_override("font_color", LOOK_QUIET)
	box.add_child(keys)
	var place := func() -> void:
		_place_list(p, anchor)
	p.resized.connect(place)
	p.visibility_changed.connect(place)
	if anchor != null:
		anchor.item_rect_changed.connect(place)
	return [p, box]


# A list's place: its left edge at its button's, kept on the screen, its foot `LIST_GAP` above the bar. A list with no button
# to stand on (none drawn yet) stands centred above the bar.
func _place_list(p: Control, anchor: Control) -> void:
	if p == null or not is_instance_valid(p) or not p.is_inside_tree():
		return
	var x := (1536.0 - p.size.x) / 2.0
	if anchor != null and is_instance_valid(anchor) and anchor.is_inside_tree():
		x = clampf(anchor.global_position.x, LIST_EDGE, 1536.0 - LIST_EDGE - p.size.x)
	p.global_position = Vector2(x, maxf(0.0, _bar_top() - LIST_GAP - p.size.y))


# The list standing now, if any — the detail box stands beside it.
func _open_list() -> Control:
	for p in [_called_picker, _summon_picker, _item_picker, _resolve_picker, _ability_list]:
		if p != null and is_instance_valid(p) and (p as Control).is_visible_in_tree():
			return p
	return null


# Where the detail box stands: beside the open list — on its right while it clears the warband's plates, else on its left while
# it clears the heroes', else above it, else on its right kept on the screen — or, for a bar button, above the bar at the
# button's left edge.
func _detail_spot(w: float, h: float, near: Control) -> Vector2:
	var list := _open_list()
	if list != null:
		var r := list.get_global_rect()
		var right := r.end.x + LIST_GAP
		var left := r.position.x - LIST_GAP - w
		var foot := clampf(r.end.y - h, 0.0, 864.0 - h)
		if right + w <= ENEMY_PLATE_X - LIST_GAP:
			return Vector2(right, foot)
		if left >= HERO_PLATE_X + BattleUnit.PLATE_W + LIST_GAP:
			return Vector2(left, foot)
		if r.position.y - LIST_GAP - h >= DETAIL_TOP_MIN:
			return Vector2(clampf(r.position.x, LIST_EDGE, 1536.0 - LIST_EDGE - w), r.position.y - LIST_GAP - h)
		return Vector2(clampf(right, LIST_EDGE, 1536.0 - LIST_EDGE - w), foot)
	var x := (1536.0 - w) / 2.0
	if near != null and is_instance_valid(near) and near.is_inside_tree():
		x = clampf(near.global_position.x, LIST_EDGE, 1536.0 - LIST_EDGE - w)
	return Vector2(x, maxf(0.0, _bar_top() - LIST_GAP - h))


# Every Control laid straight on the fight's screen takes the look, and its children with it (a theme passes down to them).
func _take_fight_theme(n: Node) -> void:
	if n is Control and (n as Control).theme == null:
		(n as Control).theme = _fight_theme()


# THE STRIPS TOO (the close-read's first finding). The Resolve and Malice columns, the combo row, the crest and bargain strips
# and the plates are `Node2D`s laid on the fight itself, not on `ui`, and a theme does not pass down through a `Node2D`: so a
# Control laid straight on the fight, or on a `Node2D` laid on it, takes the look here, and its tooltip with it. A unit's own
# body is left as it is.
func _take_fight_theme_on(n: Node) -> void:
	if n is BattleUnit:
		return
	if n is Control:
		_take_fight_theme(n)
	elif n is Node2D and not n.child_entered_tree.is_connected(_take_fight_theme):
		n.child_entered_tree.connect(_take_fight_theme)


# The detail box: hidden until a bar button or a list's row is pointed at, then its name and its whole text, beside the open
# list or above the button (`_detail_spot`). It takes no clicks, so it never stands between the pointer and a card.
func _build_card_detail() -> void:
	_card_detail = Panel.new()
	_card_detail.add_theme_stylebox_override("panel", _card_box(Color(0.09, 0.08, 0.11, 0.97), Color(0.38, 0.35, 0.44)))
	_card_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_detail.visible = false
	ui.add_child(_card_detail)
	_card_detail_head = Label.new()
	_card_detail_head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_detail_head.add_theme_font_size_override("font_size", 14)
	_card_detail_head.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	_card_detail_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_detail.add_child(_card_detail_head)
	_card_detail_head.position = Vector2(DETAIL_PAD, DETAIL_PAD - 2)
	# BATCH LQ — the card's words draw their keywords (`scripts/keywords.gd`: the designer's *whenever the word "Bleed" appears
	# in ability text or runes make it bold and red*).
	_card_detail_body = Keywords.rich(12, Color(0.86, 0.83, 0.76))
	_card_detail.add_child(_card_detail_body)


func _card_detail_show(head: String, body: String, near: Control = null) -> void:
	if _card_detail == null or not is_instance_valid(_card_detail):
		return
	var hh := _detail_lines_h(_card_detail_head, head)
	var bh := _detail_rich_h(_card_detail_body, body)
	_card_detail_head.size = Vector2(DETAIL_TEXT_W, hh)
	_card_detail_body.position = Vector2(DETAIL_PAD, DETAIL_PAD - 2 + hh + 6)
	_card_detail_body.size = Vector2(DETAIL_TEXT_W, bh)
	var h := 2 * DETAIL_PAD + hh + 6 + bh
	_card_detail.size = Vector2(DETAIL_TEXT_W + 2 * DETAIL_PAD, h)
	_card_detail.position = _detail_spot(_card_detail.size.x, h, near)
	ui.move_child(_card_detail, -1)
	_card_detail.visible = true


# BATCH LL §1 — the height a detail label's words take, measured by the label itself: its wrapped lines at its own line height
# and line spacing (a font's string size leaves the spacing out, and a long card's last lines ran past the box).
func _detail_lines_h(lbl: Label, text: String) -> float:
	lbl.text = text
	lbl.size = Vector2(DETAIL_TEXT_W, lbl.size.y)
	if text == "":
		return 0.0
	return lbl.get_line_count() * (lbl.get_line_height() + lbl.get_theme_constant("line_spacing"))


# BATCH LQ — the body's height, measured as `_detail_lines_h` measures a Label's: the rich label's own content height, which
# counts the line spacing under every line as LL's sum does.
func _detail_rich_h(r: RichTextLabel, text: String) -> float:
	Keywords.set_words(r, text)
	r.size = Vector2(DETAIL_TEXT_W, r.size.y)
	if text == "":
		return 0.0
	return float(r.get_content_height())


# A list's row the keys moved to: its words in the detail box, as the pointer's would be.
func _card_detail_for(b: Control) -> void:
	if b != null and is_instance_valid(b):
		_card_detail_show(String(b.get_meta("card_name", b.get("text"))), _card_text(b))


# §2 — ONE PICKER SHAPE: the panel every choice in a fight opens — the pouch, a Resolve call, a companion's call, Called Shot's
# spot — is `_list_panel`'s, standing straight up from the bar's button that opened it (BATCH LM §1: one place for the four, the
# tray's left half, in LL). Returns [the panel, the rows' box].
func _picker_panel(title_text: String, title_color := PICKER_TITLE_COLOR, anchor: Control = null) -> Array:
	var made := _list_panel(title_text, title_color, anchor, PICKER_KEYS)
	ui.add_child(made[0])
	_place_list(made[0], anchor)
	return made


# One row of a list: the button its list built (its text, its lit state, its press), at the one size, its words moved off
# the tooltip into the detail box, named there by `head` (its own text when none is given).
func _picker_row(box: VBoxContainer, b: Button, head := "") -> Button:
	var words := b.tooltip_text
	if head == "":
		head = b.text
	b.set_meta("card_text", words)
	b.set_meta("card_name", head)
	b.tooltip_text = ""
	b.custom_minimum_size = Vector2(PICKER_ROW_W, PICKER_ROW_H)
	b.add_theme_font_size_override("font_size", 13)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE  # highlight is drawn, not focus-based
	b.mouse_entered.connect(_card_detail_show.bind(head, words))
	b.mouse_exited.connect(_card_detail_hide)
	box.add_child(b)
	return b


# Tab's step through a picker's rows, the lit ones only, the row it lands on drawn gold and read in the detail box. Returns the
# row it landed on (-1 when none is lit).
func _cycle_rows(btns: Array, idx: int) -> int:
	if btns.is_empty() or btns.all(func(b): return b.disabled):
		return -1
	for step in btns.size():
		idx = (idx + 1) % btns.size()
		if not btns[idx].disabled:
			break
	for i in btns.size():
		btns[i].modulate = Color(1.0, 0.92, 0.55) if i == idx else Color(1, 1, 1)
	_card_detail_for(btns[idx])
	return idx


func _on_summon_group_pressed() -> void:
	if current_hero != null:
		_open_summon_picker(current_hero)


# BATCH HB §1 — ONE CARD, THREE CALLS, AND THIS IS WHERE THE CHOICE IS MADE.
# The three summons were three cards and the picker listed them; Summon Companion
# is one card and the picker lists its three CALLS — `_summon_choice` builds each
# — so the choice at the cast is the same three buttons it always was, under one
# card. **The swap is unchanged**: at capacity the picker offers the same three
# swap clones at the same price, one per companion the hero can call.
func _open_summon_picker(u: BattleUnit) -> void:
	_close_ability_list()  # BATCH LM §1 — the call stands where the cards' list stood
	_close_summon_picker()
	_close_resolve_picker()  # BATCH LB — one picker at a time
	_close_item_picker()  # BATCH LL §2 — one open at a time (each over its own button since LM §1)
	_close_called_picker()
	# At beast capacity the picker offers SWAPS instead: cheap, quick
	# clones that share one "Swap Companion" cooldown (set in _do_summon).
	var swapping := _beasts(u).size() >= _beast_cap(u)
	var calls: Array = []
	# BATCH HF — the three, and any a rune adds (`_summon_choice` refuses Aper to a
	# hunter who does not wear Tusk and Bristle).
	for kind in Classes.COMPANION_KINDS + Classes.RUNE_COMPANION_KINDS:
		var call := _summon_choice(u, String(kind))
		if call != null:
			calls.append(call)
	if swapping:
		_summon_opts = []
		for a in calls:
			_summon_opts.append(_swap_choice(u, a))
	else:
		_summon_opts = calls
	# Call of the Wild (boss trophy) rides in the group in both modes.
	for a in u.abilities:
		if a.special == "call_wild":
			_summon_opts.append(a)
	if _summon_opts.is_empty():
		return
	# BATCH LL §2 — the one picker's panel and rows (`_picker_panel`, `_picker_row`).
	var made := _picker_panel("SWAP A COMPANION" if swapping else "SUMMON A COMPANION", PICKER_TITLE_COLOR, _abilities_btn)
	_summon_picker = made[0]
	var box: VBoxContainer = made[1]
	_summon_btns = []
	for i in _summon_opts.size():
		var ab: Ability = _summon_opts[i]
		var b := Button.new()
		# BATCH IO §4 — the picker prints the door's price, as the ability button does.
		b.text = "%s   %d %s" % [ab.display_name, _eff_cost(u, ab), u.resource_name]
		b.tooltip_text = _ability_tooltip(u, ab)
		# BATCH HB — a call built from the card wears the CARD's upgrade mark:
		# the upgrade was baked into the card, and the call carries its price.
		var mark_ab: Ability = ab
		var pet_card := _find_ability(u, Classes.PET_CARD)
		if pet_card != null and ab.display_name.begins_with("Summon "):
			mark_ab = pet_card
		_mark_upgraded(b, u, mark_ab)
		b.disabled = not _ability_usable(u, ab)
		b.pressed.connect(_confirm_summon.bind(i))
		b.mouse_entered.connect(_preview_delay.bind(u, ab))
		b.mouse_exited.connect(_clear_delay_preview)
		_picker_row(box, b)
		_summon_btns.append(b)
	_summon_idx = -1
	_cycle_summon()  # land on the first affordable beast


func _close_summon_picker() -> void:
	_card_detail_hide()  # BATCH LL §2 — the row's words leave with the picker, however it closes
	if _summon_picker != null and is_instance_valid(_summon_picker):
		_summon_picker.queue_free()
	_summon_picker = null
	_summon_opts = []
	_summon_btns = []
	_summon_idx = -1


func _cycle_summon() -> void:
	if _summon_btns.is_empty():
		return
	for step in _summon_btns.size():
		_summon_idx = (_summon_idx + 1) % _summon_btns.size()
		if not _summon_btns[_summon_idx].disabled:
			break
	for i in _summon_btns.size():
		_summon_btns[i].modulate = Color(1.0, 0.92, 0.55) if i == _summon_idx \
			else Color(1, 1, 1)
	if current_hero != null and _summon_idx >= 0:
		_preview_delay(current_hero, _summon_opts[_summon_idx])
		_card_detail_for(_summon_btns[_summon_idx])  # BATCH LL §2 — the row the keys reach reads in the detail box


func _confirm_summon(i: int) -> void:
	if i < 0 or i >= _summon_opts.size() or current_hero == null:
		return
	var ab: Ability = _summon_opts[i]
	if not _ability_usable(current_hero, ab):
		return
	_on_ability_button(ab)  # closes the picker via the shared pick funnel


func _preview_delay(u: BattleUnit, ab: Ability) -> void:
	if not _preview_locked:
		_rebuild_turn_bar(u, ab)


func _clear_delay_preview() -> void:
	if not _preview_locked:
		_rebuild_turn_bar()


func _on_ability_button(ab: Ability) -> void:
	_close_ability_list()  # BATCH LM §1 — a card cast, by click or key, shuts the list
	_close_summon_picker()
	_close_item_picker()
	_close_resolve_picker()
	_close_called_picker()  # BATCH LL §2 — a spot panel left open would take Tab and Space from the target
	_card_detail_hide()
	_target_what = ab.display_name  # BATCH LL §3 — the target line names the card
	_sfx("click", -12.0)
	# Called Shot picks its spot BEFORE targeting (bot auto-picks).
	if ab.display_name == "Called Shot" and called_mode == "" and not autoplay:
		_open_called_picker(ab)
		return
	_ability_picked.emit(ab)


func _open_called_picker(ab: Ability) -> void:
	_close_ability_list()  # BATCH LM §1 — the spot stands where the cards' list stood
	_close_summon_picker()  # BATCH LL §2 — one open at a time (each over its own button since LM §1)
	_close_item_picker()
	_close_resolve_picker()
	_close_called_picker()
	# BATCH LL §2 — the one picker's panel and rows (`_picker_panel`, `_picker_row`).
	var made := _picker_panel("CALLED SHOT — PICK YOUR SPOT", PICKER_TITLE_COLOR, _abilities_btn)
	_called_picker = made[0]
	var box: VBoxContainer = made[1]
	_called_ab = ab
	var modes := [["sunder", "Armor — Sunder (-%d%%, 2 turns)" % int(round(BattleUnit.SUNDER_STEP * 100))],
		["break", "Break — +30 Break damage"],
		["exposed", "Flesh — Exposed (3 turns)"]]
	for m in modes:
		var b := Button.new()
		b.text = m[1]
		b.tooltip_text = String(m[1])
		b.pressed.connect(_confirm_called.bind(str(m[0]), ab))
		_picker_row(box, b)
		_called_btns.append(b)
		_called_modes.append(str(m[0]))
	_called_idx = -1
	_cycle_called()  # BATCH LL §2 — the first row lit and read, as the other three open


func _cycle_called() -> void:
	_called_idx = _cycle_rows(_called_btns, _called_idx)


func _confirm_called_idx() -> void:
	if _called_idx < 0 or _called_idx >= _called_modes.size() or _called_ab == null:
		return
	_confirm_called(String(_called_modes[_called_idx]), _called_ab)


func _confirm_called(mode: String, ab: Ability) -> void:
	called_mode = mode
	_close_called_picker()
	_ability_picked.emit(ab)


func _close_called_picker() -> void:
	_card_detail_hide()  # BATCH LL §2 — the row's words leave with the picker, however it closes
	if _called_picker != null and is_instance_valid(_called_picker):
		_called_picker.queue_free()
	_called_picker = null
	_called_btns = []
	_called_modes = []
	_called_idx = -1
	_called_ab = null


# Tooltip with live damage ranges (includes the unit's current buffs).
func _ability_tooltip(u: BattleUnit, ab: Ability) -> String:
	# BATCH CL §1 — a live BattleUnit is the richest ctx in the game: every token
	# here resolves against a real maximum health, a real CURRENT health and a
	# real Attack. The volatile ones move between reads and that is correct —
	# they are right at the moment they are read, and a tooltip is re-read every
	# time it opens, so nothing is frozen, snapshotted or marked.
	var ctx := Classes.value_ctx_from_unit(u)
	var tip := Classes.resolve_values(ab.description, ctx)
	if ab.cooldown > 0:
		tip += "\nCooldown: %d turns" % ab.cooldown
		var left := u.cooldown_left(ab)
		if left > 0:
			tip += "  (ready in %d)" % left
	if ab.damage > 0:
		tip += "\n" + _damage_line(u, ab)
	if Classes.is_rage_dump(ab):
		tip += "\nPours out the whole bar: %d %s now (at least %d to cast)" % [
			u.resource, u.resource_name, Classes.rage_dump_min(u.max_resource)]
	if ab.heal > 0:
		tip += "\nHeals: %d" % ab.heal
	tip += "\nInitiative cost: %.1f" % ab.delay
	if ab.perfect_text != "":
		tip += "\nPerfect: %s" % Classes.resolve_values(ab.perfect_text, ctx)
	# BATCH CM §1 — THE TELL, second of three surfaces (button, tooltip, draft
	# card). The player must know an ability is gated BEFORE committing to it: a
	# cast silently lost to a grade nobody knew was lethal is a bug that reads as
	# jank. Rendered from the FLAG rather than authored into `description`, on
	# CL §1's rule — one owner for the fact, and a card whose gate is later
	# removed cannot keep claiming one.
	if ab.gated:
		tip += "\n%s" % Classes.GATED_TELL
	# BATCH CO §3 — A GREYED BUTTON WITH NO REASON IS A BUG FROM THE PLAYER'S
	# SIDE. It sits in the tooltip rather than in the per-ability chain below
	# because this is the ONE site every surface reads — the list's card (LL's tray tile for one batch), the
	# basic-attack button and the draft card all come through here — and §4's
	# whole point is that there is one answer rather than one string per card.
	if _recast_refused(u, ab):
		var recast_note := _recast_refusal_note(u, ab)
		if recast_note != "":
			tip += "\n%s" % recast_note
	# BATCH IO §1 — A CARD THE LONG SILENCE HAS SPENT LOOKS SPENT AND SAYS WHY (CO §3's rule):
	# the usability door darkens it through `ability_ready`, and this is the line it reads.
	if u.silenced(ab):
		var ls_cfg: Dictionary = Run.MODIFIERS["long_silence"]
		tip += "\nUsed this fight — %s: %s" % [String(ls_cfg["name"]), String(ls_cfg["desc"])]
	# BATCH KJ — and a Silenced hero's darkened card says why.
	if _kj_silenced_from(u, ab):
		tip += "\nSilenced: only the basic attack this turn."
	# Mini-boss upgrades on this ability (Batch AP §4): NAMES ONLY. Every
	# number above already reflects them — the upgrade was baked into the
	# Ability at spawn — so repeating the magnitudes here would be a second
	# copy of a number that has already moved once.
	var ups: Array = u.ability_upgrades.get(ab.display_name, [])
	if not ups.is_empty():
		tip += "\n%s" % " · ".join(PackedStringArray(ups))
	return tip


func _mark_upgraded(btn: Button, u: BattleUnit, ab: Ability) -> void:
	if (u.ability_upgrades.get(ab.display_name, []) as Array).is_empty():
		return
	btn.text = "↑ " + btn.text
	btn.add_theme_color_override("font_color", UPGRADE_GOLD)
	btn.add_theme_color_override("font_hover_color", UPGRADE_GOLD)
	btn.add_theme_color_override("font_pressed_color", UPGRADE_GOLD)


# The Items button opens the same picker Alt does (one item per hero per turn).
func _build_items_menu() -> Button:
	var btn := Button.new()
	btn.text = "[Alt] Items"
	btn.custom_minimum_size = Vector2(76, 32)
	btn.add_theme_font_size_override("font_size", 13)
	btn.disabled = item_used
	btn.tooltip_text = "Already used an item this turn." if item_used \
		else "Shared hero inventory.\nAlt opens · Tab cycles · Space picks · Esc closes."
	btn.pressed.connect(_open_item_picker)
	return btn


func _open_item_picker() -> void:
	if current_hero == null or not action_panel.visible or item_used:
		return
	_close_ability_list()  # BATCH LM §1 — one list stands at a time
	_close_summon_picker()
	_close_resolve_picker()  # BATCH LB — one picker open at a time (each over its own button since LM §1)
	_close_called_picker()  # BATCH LL §2 — one open at a time (each over its own button since LM §1)
	_close_item_picker()
	# BATCH LL §2 — the one picker's panel and rows (`_picker_panel`, `_picker_row`).
	var made := _picker_panel("ITEMS — USING ONE DOES NOT END THE TURN", PICKER_TITLE_COLOR, _items_btn)
	_item_picker = made[0]
	var box: VBoxContainer = made[1]
	_item_btns = []
	_item_ids = []
	# BATCH CT §1: the held slots, in ITEM_IDS order so the list does not
	# reshuffle itself between fights as the pouch changes shape.
	for id in Run.ITEM_IDS.filter(func(i): return items.has(i)):
		var entry: Array = items[id]
		var b := Button.new()
		b.text = "%s  x%d" % [entry[0], entry[1]]
		b.tooltip_text = "%s\nDoes not consume the turn." % entry[2]
		var usable: bool = entry[1] > 0
		if id == "revive":
			usable = usable and heroes.any(func(h): return h.dead)
		# BATCH CT §4: the same door Revive already uses — an item with nothing
		# to act on is greyed HERE rather than being drunk and refunded. The
		# refund inside `_use_item` stays as the second gate (the hotkey path and
		# the tests reach it directly), on the shop's own belt-and-braces rule.
		if id == "cleanse":
			usable = usable and heroes.any(
				func(h): return not h.dead and not _cleansable_debuffs(h).is_empty())
			if not usable and entry[1] > 0:
				b.tooltip_text = "%s\n\nNo one is afflicted." % entry[2]
		if id == "visage":
			usable = usable and enemies.any(func(e): return _pickable(e))
		b.disabled = not usable
		b.pressed.connect(_confirm_item.bind(_item_ids.size()))
		_picker_row(box, b)
		_item_btns.append(b)
		_item_ids.append(id)
	_item_idx = -1
	_cycle_item()


func _close_item_picker() -> void:
	_card_detail_hide()  # BATCH LL §2 — the row's words leave with the picker, however it closes
	if _item_picker != null and is_instance_valid(_item_picker):
		_item_picker.queue_free()
	_item_picker = null
	_item_btns = []
	_item_ids = []
	_item_idx = -1


func _cycle_item() -> void:
	if _item_btns.is_empty() or _item_btns.all(func(b): return b.disabled):
		return
	for step in _item_btns.size():
		_item_idx = (_item_idx + 1) % _item_btns.size()
		if not _item_btns[_item_idx].disabled:
			break
	for i in _item_btns.size():
		_item_btns[i].modulate = Color(1.0, 0.92, 0.55) if i == _item_idx \
			else Color(1, 1, 1)
	_card_detail_for(_item_btns[_item_idx])  # BATCH LL §2 — the row the keys reach reads in the detail box


func _confirm_item(i: int) -> void:
	if i < 0 or i >= _item_ids.size() or _item_btns[i].disabled:
		return
	var id: String = _item_ids[i]
	_close_item_picker()
	_use_item(id)


# Tab: cycles whichever picker is open; cycles targets while picking one; else opens and shuts the cards' list, as it did
# until LL (BATCH LM §1 — the dropdown back as it was; LL's tray had nothing for it to open).
func _on_tab_pressed() -> void:
	get_viewport().set_input_as_handled()
	if _item_picker != null:
		_cycle_item()
	elif _summon_picker != null:
		_cycle_summon()
	elif _resolve_picker != null:     # BATCH LL §2 — Tab cycles every picker
		_cycle_resolve()
	elif _called_picker != null:
		_cycle_called()
	elif not _kb_pool.is_empty():
		_cycle_kb_target()
	elif action_panel.visible:
		_toggle_ability_list()


# BATCH LL §4 — the ☰ menu's open window closed by its own way back; false when none is open. The once-ever orientation
# cards are not among them: they close by their own button alone.
func _close_menu_window() -> bool:
	if _restart_panel != null and is_instance_valid(_restart_panel):
		_close_restart_confirm()
		return true
	if _forfeit_panel != null and is_instance_valid(_forfeit_panel):
		_close_forfeit_confirm()
		return true
	if _settings_panel != null and is_instance_valid(_settings_panel):
		_close_settings_overlay(_settings_dim, _settings_panel)
		return true
	if _glossary != null and is_instance_valid(_glossary):
		_glossary.call("_close")
		return true
	return false


func _cycle_kb_target() -> void:
	if _kb_idx >= 0 and _kb_idx < _kb_pool.size():
		_kb_pool[_kb_idx].set_highlight(false)
	_kb_idx = (_kb_idx + 1) % _kb_pool.size()
	_kb_pool[_kb_idx].set_highlight(true)


# Space/Enter confirms the Tab-selected target. False = nothing to confirm.
func _kb_confirm_target() -> bool:
	if _kb_pool.is_empty() or _kb_idx < 0:
		return false
	_target_picked.emit(_kb_pool[_kb_idx])
	return true


# Q/W/E/R/A/S/D/F/G pick menu entries by slot while the action bar is open,
# and SHIFT + the same key picks slots 10-18. The summon group (W on the
# Beastmaster) opens the beast picker. Gating is unchanged: the entry still
# has to pass _ability_usable, and its one call site (`_input`; the popup's second went at LL) is fenced off during
# a skill check and autoplay; pressed while a picker stands, a key closes it (`_on_ability_button` and the summon door
# close the other pickers — BATCH LL §2).
func _try_ability_hotkey(keycode: Key, shifted := false) -> void:
	if current_hero == null or not action_panel.visible:
		return
	var idx := ABILITY_KEYS.find(keycode)
	if idx < 0:
		return
	if shifted:
		idx += ABILITY_KEYS.size()
	if idx >= _menu_entries.size():
		return
	var entry: Dictionary = _menu_entries[idx]
	if entry.has("summons"):
		get_viewport().set_input_as_handled()
		_open_summon_picker(current_hero)
		return
	var ab: Ability = entry["ability"]
	if not _ability_usable(current_hero, ab):
		return
	get_viewport().set_input_as_handled()
	_on_ability_button(ab)


# True while an overlay owns input (see _input).
func _modal_open() -> bool:
	# BATCH LK §4 — the restart question owns the keys too, as the forfeit's does: under it no hotkey casts and Space
	# presses no card's button behind it.
	# BATCH LL §5 — AND SO DOES THE FIGHT's SETTINGS WINDOW (FOUND AT LK item 1): under it a key cast the card behind it.
	return _hint_active or (_glossary != null and is_instance_valid(_glossary)) \
		or (_forfeit_panel != null and is_instance_valid(_forfeit_panel)) \
		or (_restart_panel != null and is_instance_valid(_restart_panel)) \
		or (_settings_panel != null and is_instance_valid(_settings_panel))


# ---------- the action bar's Resolve button and its picker ----------

func _build_resolve_menu(u: BattleUnit) -> Button:
	var btn := Button.new()
	btn.text = "Resolve %d" % resolve
	btn.custom_minimum_size = Vector2(96, 32)
	btn.add_theme_font_size_override("font_size", 13)
	var why := ""
	if resolve_used:
		why = "Already called this turn."
	elif not RESOLVE_MOVES.any(func(m): return _resolve_refusal(u, m) == ""):
		why = "Nothing can be called now."
	btn.disabled = why != ""
	btn.tooltip_text = ("%s\n" % why if why != "" else "") + "The heroes' Resolve: %d of %d.\nCall one move beside this turn's action." % [
		resolve, RESOLVE_CAP]
	btn.pressed.connect(_open_resolve_picker)
	return btn


func _open_resolve_picker() -> void:
	if current_hero == null or not action_panel.visible or resolve_used:
		return
	_close_ability_list()  # BATCH LM §1 — one list stands at a time
	_close_summon_picker()
	_close_item_picker()
	_close_resolve_picker()
	_close_called_picker()  # BATCH LL §2 — one open at a time (each over its own button since LM §1)
	# BATCH LL §2 — the one picker's panel and rows (`_picker_panel`, `_picker_row`).
	var made := _picker_panel("RESOLVE %d OF %d — ONE CALL A TURN" % [resolve, RESOLVE_CAP], RESOLVE_COLOR, _resolve_btn)
	_resolve_picker = made[0]
	var box: VBoxContainer = made[1]
	for move in RESOLVE_MOVES:
		var b := Button.new()
		b.text = "%s  (%d)" % [RESOLVE_NAMES[move], _resolve_price(move)]
		var why := _resolve_refusal(current_hero, move)
		b.disabled = why != ""
		b.tooltip_text = "\n".join(_resolve_move_words(move)) + ("\n\n%s" % why if why != "" else "")
		b.set_meta("resolve_move", move)
		b.pressed.connect(_on_resolve_move.bind(move))
		_picker_row(box, b)
		_resolve_btns.append(b)
	_resolve_idx = -1
	_cycle_resolve()  # BATCH LL §2 — the first callable row lit and read, as the other three open


func _close_resolve_picker() -> void:
	_card_detail_hide()  # BATCH LL §2 — the row's words leave with the picker, however it closes
	if _resolve_picker != null and is_instance_valid(_resolve_picker):
		_resolve_picker.queue_free()
	_resolve_picker = null
	_resolve_btns = []
	_resolve_idx = -1


# BATCH LL §2 — Tab and Space reach a Resolve call as they reach an item.
func _cycle_resolve() -> void:
	_resolve_idx = _cycle_rows(_resolve_btns, _resolve_idx)


func _confirm_resolve_idx() -> void:
	if _resolve_idx < 0 or _resolve_idx >= _resolve_btns.size() or _resolve_btns[_resolve_idx].disabled:
		return
	_on_resolve_move(String(_resolve_btns[_resolve_idx].get_meta("resolve_move")))


func _on_resolve_move(move: String) -> void:
	var u := current_hero
	_close_resolve_picker()
	if u == null or u.dead or not action_panel.visible:
		return
	action_panel.visible = false
	await _resolve_call(u, move)
	if not battle_over and current_hero == u and not u.dead:
		_show_actions(u)
