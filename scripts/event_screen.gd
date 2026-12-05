# The event screen: presents Run.pending_event, greys out choices whose
# requirements fail, applies the chosen effects through the Events
# dispatch table, then shows the outcome + effect summary and returns to
# the map. All UI built in code like every other screen.
extends Node2D

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")

var _resolved := false
var _outcome_shown := false


func _ready() -> void:
	if not Run.active or Run.pending_event == "":
		get_tree().change_scene_to_file.call_deferred("res://scenes/map.tscn")
		return
	Music.play("map")
	_draw_screen()


func _draw_screen() -> void:
	var cfg := Events.config(Run.pending_event)

	var bg := ColorRect.new()
	bg.size = Vector2(1280, 720)
	bg.color = Color(0.08, 0.06, 0.10)
	add_child(bg)
	var zone_backgrounds := {
		"Forest of Old": "res://assets/backgrounds/node_background_forest.png",
		"The Scarlands": "res://assets/backgrounds/node_background_scarlands.png",
		# BATCH JS §1 — A PLACEHOLDER, NAMED: the Frozen Plains has no node art yet and wears the Forest's (its battle art its own since KM).
		"The Frozen Plains": "res://assets/backgrounds/node_background_forest.png",
		# BATCH JW §1 — A PLACEHOLDER, NAMED: the Drowned Barrow has no node art yet and wears the Forest's (its battle art its own since KM).
		"The Drowned Barrow": "res://assets/backgrounds/node_background_forest.png",
	}
	var art := TextureRect.new()
	art.texture = load(zone_backgrounds.get(Run.zone_name,
		"res://assets/backgrounds/node_background_forest.png"))
	# BATCH KL — a zone on the Forest's art wears its own colour (`Run.PLACEHOLDER_TINT`).
	art.modulate = Run.PLACEHOLDER_TINT.get(Run.zone_name, Color.WHITE)
	art.size = Vector2(1280, 720)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	var dim := ColorRect.new()
	dim.size = Vector2(1280, 720)
	dim.color = Color(0.05, 0.04, 0.08, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title := Label.new()
	title.text = String(cfg.get("title", "A Strange Encounter"))
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
	title.position = Vector2(0, 90)
	title.size = Vector2(1280, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var panel := PanelContainer.new()
	panel.position = Vector2(340, 180)
	panel.custom_minimum_size = Vector2(600, 0)
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var text := Label.new()
	text.text = String(cfg.get("text", ""))
	text.add_theme_font_size_override("font_size", 17)
	text.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(text)
	# BATCH LC — THE DECAY GROWS THIS ROAD's COSTS, said once above the choices; each choice below is drawn as the Decay
	# makes it (`Events.choice_now`), its figure, its requirement and its greyed reason the grown ones.
	var mult: float = Run.decay_event_mult()
	if mult > 1.0:
		var dk := Label.new()
		dk.text = "The Decay presses on this road (mark %d): every gold cost and all damage here is %d%% greater." % [
			Run.decay_mark(), int(round((mult - 1.0) * 100.0))]
		dk.add_theme_font_size_override("font_size", 14)
		dk.add_theme_color_override("font_color", Color(0.78, 0.6, 0.66))
		dk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dk.custom_minimum_size = Vector2(560, 0)
		dk.set_meta("decay_line", true)
		vbox.add_child(dk)

	for choice in cfg.get("choices", []):
		var now: Dictionary = Events.choice_now(Run, choice)
		var btn := Button.new()
		btn.text = String(now["label"])
		btn.custom_minimum_size = Vector2(560, 46)
		var req: Dictionary = now.get("requires", {})
		var fail := Events.failed_reason(Run, req)
		if fail != "":
			btn.disabled = true
			btn.tooltip_text = fail
		else:
			btn.pressed.connect(Music.click)
			btn.pressed.connect(_choose.bind(choice))
		vbox.add_child(btn)

	var status := Label.new()
	status.text = "Gold: %d" % Run.gold
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_color", Color(0.75, 0.72, 0.65))
	status.position = Vector2(0, 690)
	status.size = Vector2(1280, 20)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status)


func _choose(choice: Dictionary) -> void:
	if _resolved:
		return
	_resolved = true
	var lines := PackedStringArray()
	# BATCH LC — applied as the Decay makes it, the figure the button showed.
	for fx in Events.choice_now(Run, choice).get("effects", []):
		var line := Events.apply(Run, fx)
		if line != "":
			lines.append(line)
	Run.pending_event = ""
	Run.save_run()
	_show_outcome(String(choice.get("outcome", "")), lines)


func _show_outcome(outcome: String, lines: PackedStringArray) -> void:
	for child in get_children():
		child.queue_free()
	_resolved = false
	_outcome_shown = true
	var bg := ColorRect.new()
	bg.size = Vector2(1280, 720)
	bg.color = Color(0.08, 0.06, 0.10)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)
	var text := Label.new()
	text.text = outcome
	text.add_theme_font_size_override("font_size", 19)
	text.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(text)
	if not lines.is_empty():
		var fx_label := Label.new()
		fx_label.text = "\n".join(lines)
		fx_label.add_theme_font_size_override("font_size", 16)
		fx_label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.6))
		fx_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(fx_label)
	var btn := Button.new()
	btn.text = "Continue"
	btn.custom_minimum_size = Vector2(240, 44)
	btn.pressed.connect(Music.click)
	# Batch BK: the event is a map node now, so leaving is nearly always the
	# map — but the bargain's bought merchant can still be pending, so the run
	# is still asked rather than assumed.
	btn.pressed.connect(_leave)
	vbox.add_child(btn)

# BATCH KI §2 — ESCAPE LEAVES, AS THE SCREEN's OWN WAY OUT DOES (the designer's word: *"I want to be able to return to the
# map screen from the trade, smith, ???, and character stats screen by pressing escape"*). One key, through the one door the
# screen's leave button already uses, so nothing it saves or asks is skipped. On the outcome it is Continue. On the choice it takes the walk-away — the choice
# that does nothing, through `_choose` as its button would — and leaves; an event with no walk-away and one choice takes that
# one, as there is nothing else to do there; an event with no walk-away and several choices waits for one.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _outcome_shown:
		_leave()
		return
	var choice := _walk_away()
	if choice.is_empty() or _resolved:
		return
	_choose(choice)
	_leave()


# The choice Escape takes on the choice page: the first that does nothing and is open, or the only one.
func _walk_away() -> Dictionary:
	var choices: Array = Events.config(Run.pending_event).get("choices", [])
	for c in choices:
		if (c as Dictionary).get("effects", []).is_empty() \
				and Events.failed_reason(Run, Events.choice_now(Run, c).get("requires", {})) == "":
			return c
	if choices.size() == 1 and Events.failed_reason(Run, Events.choice_now(Run, choices[0]).get("requires", {})) == "":
		return choices[0]
	return {}


func _leave() -> void:
	# Batch BK: the event is a map node now, so leaving is nearly always the
	# map — but the bargain's bought merchant can still be pending, so the run
	# is still asked rather than assumed.
	var next := Run.next_after_scene()
	Run.save_run()
	get_tree().change_scene_to_file(next)
