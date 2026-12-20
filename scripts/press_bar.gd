# THE PRESS BAR OUTSIDE A FIGHT (feat/minigames) — the battle's timing bar, as a control an event can put on its page.
#
# THE SAME BAR: its windows and its grading are the battle's own (`battle.gd`'s `SC_PROFILE_DEFAULT`, graded as
# `_grade_skill_check` grades: within `perfect_half` of `centre` is Perfect, within `good_half` is Good, else Fail), and
# it is drawn in the battle bar's colours: a dark track, a green Good window, a gold Perfect window, a white needle that
# turns round at both ends. A profile handed to `sweep` may override any of the five numbers, as the battle's may.
#
# One sweep at a time: `sweep(profile)` starts the needle at the left end; a press (Space, Enter or a click on the bar,
# or `press()` from code) grades where the needle stands and emits `graded(grade)`. A gate can call `press_at(pos)`.
# Reached by `preload`, not a global class name: a game launched without the editor reads a class list cached
# before this script existed.
extends Control

signal graded(grade: String)

# The battle's script, loaded when first asked rather than preloaded: it names the autoloads, so a script that
# preloaded it could not be compiled by a gate before they exist.
const BATTLE_PATH := "res://scripts/battle.gd"
const TRACK_W := 480.0
const TRACK_H := 22.0
const PAD := 10.0

var profile: Dictionary = {}
var active := false
var pos := 0.0
var dir := 1.0

var _track: ColorRect
var _good: ColorRect
var _perfect: ColorRect
var _needle: ColorRect


# The battle bar's own five numbers (`SC_PROFILE_DEFAULT`), a copy.
static func battle_profile() -> Dictionary:
	return (load(BATTLE_PATH).SC_PROFILE_DEFAULT as Dictionary).duplicate()


# The battle's grading rule, on the battle's numbers unless the profile names others.
static func grade(at: float, prof: Dictionary = {}) -> String:
	var p: Dictionary = battle_profile()
	for k in prof:
		p[k] = prof[k]
	var dist: float = absf(at - float(p["centre"]))
	if dist <= float(p["perfect_half"]):
		return "perfect"
	if dist <= float(p["good_half"]):
		return "good"
	return "fail"


func _init() -> void:
	custom_minimum_size = Vector2(TRACK_W + PAD * 2.0, TRACK_H + PAD * 2.0)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	var frame := ColorRect.new()
	frame.color = Color(0.06, 0.05, 0.08, 0.9)
	frame.size = size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	_track = _rect(Color(0.15, 0.12, 0.18))
	_track.position = Vector2(PAD, PAD)
	_track.size = Vector2(TRACK_W, TRACK_H)
	_good = _rect(Color(0.35, 0.5, 0.3))
	_perfect = _rect(Color(0.9, 0.8, 0.3))
	_needle = _rect(Color.WHITE)
	_needle.size = Vector2(5, TRACK_H)
	_apply({})
	_place_needle()


func _rect(c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _apply(prof: Dictionary) -> void:
	var p: Dictionary = battle_profile()
	for k in prof:
		p[k] = prof[k]
	p["centre"] = clampf(float(p["centre"]), 0.0, 1.0)
	p["sweep_time"] = maxf(float(p["sweep_time"]), 0.05)
	profile = p
	var centre := float(p["centre"])
	for pair in [[_good, float(p["good_half"])], [_perfect, float(p["perfect_half"])]]:
		var rect: ColorRect = pair[0]
		var lo := clampf(centre - float(pair[1]), 0.0, 1.0)
		var hi := clampf(centre + float(pair[1]), 0.0, 1.0)
		rect.position = Vector2(PAD + lo * TRACK_W, PAD)
		rect.size = Vector2((hi - lo) * TRACK_W, TRACK_H)


func _place_needle() -> void:
	_needle.position = Vector2(PAD + pos * TRACK_W - 2.5, PAD)


# Start a sweep on `prof` (any of the battle profile's keys; `sweep_time` is seconds for one end-to-end pass).
func sweep(prof: Dictionary = {}) -> void:
	_apply(prof)
	pos = 0.0
	dir = 1.0
	active = true
	_place_needle()


func stop() -> void:
	active = false


func press() -> void:
	press_at(pos)


# Grade a press with the needle at `at` (0 to 1). Nothing while no sweep runs.
func press_at(at: float) -> void:
	if not active:
		return
	active = false
	pos = clampf(at, 0.0, 1.0)
	_place_needle()
	graded.emit(grade(pos, profile))


func _process(delta: float) -> void:
	if not active:
		return
	pos += dir * delta / float(profile["sweep_time"])
	if pos >= 1.0:
		pos = 1.0
		dir = -1.0
	elif pos <= 0.0:
		pos = 0.0
		dir = 1.0
	_place_needle()


func _gui_input(event: InputEvent) -> void:
	if active and event is InputEventMouseButton and event.pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		press()


func _unhandled_input(event: InputEvent) -> void:
	if not active or event.is_echo():
		return
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed
			and (event as InputEventKey).keycode == KEY_SPACE):
		get_viewport().set_input_as_handled()
		press()
