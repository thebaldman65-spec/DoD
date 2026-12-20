# ══ feat/fight-modifiers — THE DEBUG SCREEN: FIGHT MODIFIERS AND THE RUN's TRACKING ════════════════════════════════════
#
# Opened from the map's ☰ (DEBUG → *Fight Modifiers and Tracking*). Laid out on the 1536 x 864 UI frame (1920 x 1080 at the
# stretch scale's 1.25), as every screen since feat/1080p. Three parts: every modifier the events have laid (what it binds,
# what it does, the event it came from, and a Remove), the run's tracking (every count `FightMods.TRACK_KEYS` names), and an
# arm button for each kind at a TEST figure (`FightMods.DEBUG_SAMPLES`), laid on the next fight — the one way to try a kind
# before an authored event lays it. Removing and arming are debug actions: the run is marked as the map's other debug items mark it.
extends Control

const FRAME := Vector2(1536, 864)
const PANEL_POS := Vector2(96, 40)
const PANEL_SIZE := Vector2(1344, 784)
const LIST_SIZE := Vector2(820, 360)
const TRACK_W := 440.0
const TITLE_COLOR := Color(1.0, 0.35, 0.85)     # the map's DEBUG_OUTLINE
const WORDS := Color(0.86, 0.83, 0.76)
const DIM_WORDS := Color(0.6, 0.58, 0.55)
const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")

var redraw_map := Callable()   # the map redraws its node hovers once the screen closes after a change
var _dirty := false
var _body: VBoxContainer = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	z_index = 95
	var dim := ColorRect.new()
	dim.size = FRAME
	dim.color = Color(0, 0, 0, 0.82)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.position = PANEL_POS
	panel.custom_minimum_size = PANEL_SIZE
	var ground := StyleBoxFlat.new()
	ground.bg_color = Color(0.07, 0.06, 0.09, 0.98)
	ground.border_color = TITLE_COLOR
	ground.set_border_width_all(2)
	ground.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", ground)
	add_child(panel)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	panel.add_child(_body)
	_rebuild()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _label(text: String, size := 14, color := WORDS) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _rebuild() -> void:
	for c in _body.get_children():
		c.queue_free()
	var title := _label("DEBUG — FIGHT MODIFIERS AND TRACKING", 30, TITLE_COLOR)
	title.add_theme_font_override("font", NAME_FONT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(title)
	var note := _label("What the events have laid on the fights ahead, and the counts an event can read. "
		+ "Arm buttons lay a kind on the next fight at a test figure.", 13, DIM_WORDS)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(note)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	_body.add_child(top)

	# The modifiers laid.
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	top.add_child(left)
	var mods: Array = Run.fight_mods
	left.add_child(_label("ACTIVE MODIFIERS (%d)" % mods.size(), 16, Color(0.95, 0.85, 0.55)))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = LIST_SIZE
	left.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.custom_minimum_size = Vector2(LIST_SIZE.x - 20, 0)
	scroll.add_child(list)
	if mods.is_empty():
		list.add_child(_label("None. An event's fight_mod verb lays one; so do the arm buttons below.", 13, DIM_WORDS))
	var here: Array = FightMods.for_fight(Run)
	for m in mods:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		list.add_child(row)
		var words := _label(FightMods.line(m) + ("   [binds the fight here]" if here.has(m) else ""), 13)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size = Vector2(LIST_SIZE.x - 140, 0)
		row.add_child(words)
		var drop := Button.new()
		drop.text = "Remove"
		drop.custom_minimum_size = Vector2(96, 30)
		drop.pressed.connect(_remove.bind(int(m.get("uid", -1))))
		row.add_child(drop)

	# The run's tracking.
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 4)
	right.custom_minimum_size = Vector2(TRACK_W, 0)
	top.add_child(right)
	right.add_child(_label("THE RUN'S TRACKING", 16, Color(0.95, 0.85, 0.55)))
	for key in FightMods.TRACK_KEYS:
		var trow := HBoxContainer.new()
		right.add_child(trow)
		var k := _label(String(FightMods.TRACK_WORDS[key]), 13)
		k.custom_minimum_size = Vector2(TRACK_W - 80, 0)
		k.tooltip_text = "key: %s" % key
		k.mouse_filter = Control.MOUSE_FILTER_PASS
		trow.add_child(k)
		trow.add_child(_label(str(Run.track(key)), 13, Color(0.6, 0.85, 0.6)))

	# Arm buttons.
	_body.add_child(_label("ARM FOR TESTING — on the next fight, at a test figure", 16, Color(0.95, 0.85, 0.55)))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	_body.add_child(grid)
	for i in FightMods.DEBUG_SAMPLES.size():
		var sample: Dictionary = FightMods.DEBUG_SAMPLES[i]
		var b := Button.new()
		var d := FightMods.describe(sample)
		b.text = d.left(1).to_upper() + d.substr(1)
		b.clip_text = true
		b.custom_minimum_size = Vector2(436, 30)
		b.add_theme_font_size_override("font_size", 12)
		b.tooltip_text = b.text
		b.pressed.connect(_arm.bind(i))
		grid.add_child(b)

	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(160, 36)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(_close)
	_body.add_child(close)


func _mark_debug(what: String) -> void:
	Run.debug_used = true
	Run.note_debug(what, "on the map")


func _remove(uid: int) -> void:
	_mark_debug("Fight Modifiers: remove one")
	FightMods.remove(Run, {"uid": uid})
	_changed()


func _arm(i: int) -> void:
	var fx: Dictionary = (FightMods.DEBUG_SAMPLES[i] as Dictionary).duplicate()
	fx["source"] = "the debug screen"
	_mark_debug("Fight Modifiers: arm %s" % String(fx["mod"]))
	FightMods.add(Run, fx)
	_changed()


func _changed() -> void:
	Run.save_run()
	_dirty = true
	_rebuild()


# The map's redraw frees every child of the map, this screen among them, so it runs once the screen is shut.
func _close() -> void:
	queue_free()
	if _dirty and redraw_map.is_valid():
		redraw_map.call_deferred()
