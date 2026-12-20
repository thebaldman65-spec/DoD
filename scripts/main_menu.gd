# Main menu: New Game, Continue (when a save exists), Relics, Settings, Exit.
extends Node2D

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
# Placeholder art until a dedicated menu background lands in imported files.
const BG_PATH := "res://assets/backgrounds/main_menu.png"
const BG_FALLBACK := "res://assets/backgrounds/node_background_forest.png"


func _ready() -> void:
	Settings.apply()
	Music.play("menu")
	_draw_screen()


func _draw_screen() -> void:
	for child in get_children():
		child.queue_free()

	var bg := ColorRect.new()
	bg.size = Vector2(1536, 864)
	bg.color = Color(0.06, 0.05, 0.08)
	add_child(bg)
	var art_path := BG_PATH if ResourceLoader.exists(BG_PATH) else BG_FALLBACK
	var art := TextureRect.new()
	art.texture = load(art_path)
	art.size = Vector2(1536, 864)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0.03, 0.02, 0.05, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title := Label.new()
	title.text = "DAWN OF DECAY"
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.88, 0.8, 0.62))
	title.add_theme_constant_override("outline_size", 8)
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
	title.position = Vector2(0, 108)
	title.size = Vector2(1536, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	# BATCH FQ §1 — THE REFUSAL IS NOT A QUIET ZERO.
	# `Profile._load()` refuses a profile it cannot read and writes nothing to
	# it. Without this banner that refusal is INDISTINGUISHABLE FROM A FRESH
	# START: the tally reads zero, the talent board is empty, and the file the
	# player wants copied somewhere safe is one they do not know is at risk.
	# Reading `Profile.refused` requires the load to have happened, which the
	# call below both does and is the cheapest read on the class.
	var refusal := Profile.refusal_message()
	# BATCH HL §5 — AND THE RUN SAVE'S CEILING, IN THE SAME BANNER: a run saved by a
	# newer build is kept, untouched, and Continue is dark rather than silent.
	var run_refusal := Run.save_refusal_message()
	if run_refusal != "":
		refusal = run_refusal if refusal == "" else "%s\n\n%s" % [refusal, run_refusal]
	if refusal != "":
		var warn := Label.new()
		warn.text = refusal
		warn.add_theme_font_size_override("font_size", 17)
		warn.add_theme_color_override("font_color", Color(1.0, 0.76, 0.38))
		warn.add_theme_constant_override("outline_size", 6)
		warn.add_theme_color_override("font_outline_color", Color(0.09, 0.02, 0.02))
		warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		warn.position = Vector2(168, 720)
		warn.size = Vector2(1200, 110)
		add_child(warn)

	var entries: Array = [
		["New Game", _on_new_game, true],
		["Continue", _on_continue, Run.has_save() and not Run.save_refused],
		# BATCH BM §4: talents are chosen BETWEEN runs, so the tree needs a
		# home outside one. Always available — a fresh save opens it to a
		# board with no rows, which is the honest first thing to show.
		#
		# BATCH FQ §1 — WITH ONE EXCEPTION, AND IT IS THE SAME RULE. A board
		# with no rows is honest when the profile IS empty. On a REFUSED
		# profile it is a lie: the screen would offer cells to buy with points
		# that are not gone, spend them against a ledger that will never be
		# written, and show a loadout the player did not choose. The button is
		# disabled and the banner above says why.
		["Talents", _on_talents, not Profile.refused],
		["Relics", _on_relics, true],
		["Settings", _on_settings, true],
		["Exit", _on_exit, true],
	]
	for i in entries.size():
		var btn := Button.new()
		btn.text = entries[i][0]
		btn.custom_minimum_size = Vector2(300, 54)
		btn.position = Vector2(618, 288 + i * 79)
		btn.add_theme_font_size_override("font_size", 22)
		btn.disabled = not entries[i][2]
		btn.pressed.connect(Music.click)
		btn.pressed.connect(entries[i][1])
		add_child(btn)


func _on_new_game() -> void:
	Run.active = false
	get_tree().change_scene_to_file("res://scenes/draft.tscn")


func _on_continue() -> void:
	# BATCH GF — THE RUN SAYS WHERE IT RESUMES. This opened the map every time,
	# and the map reads a position the node's own save had already moved past
	# the node, so a fight or bargain the party had stepped into was walked by.
	if Run.load_run():
		get_tree().change_scene_to_file(Run.resume_scene())


func _on_talents() -> void:
	get_tree().change_scene_to_file("res://scenes/talents.tscn")


func _on_relics() -> void:
	get_tree().change_scene_to_file("res://scenes/relics_screen.tscn")


func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")


func _on_exit() -> void:
	get_tree().quit()
