# THE DUEL SCREEN (feat/minigames) — the duel an event opens, drawn over the event's page on the 1536 x 864 frame.
#
# Three stages, one screen: THE PICK (the champion, its style, its Essence and its whole pattern, shown before anyone is
# sent; one button a living hero, and a walk-away), THE DUEL (the pattern strip with the step coming up marked, both
# health bars, the hero's Stamina, the five moves with their cost and effect — keys 1 to 5 — and what the last turn
# did), and THE END (who won, and Continue). The rules are `Duel`'s; this screen only draws them and takes the moves.
# `finished` carries the result `MiniGames.duel_finish` writes: {outcome, hero, hp}.
# Reached by `preload`, not a global class name: a game launched without the editor reads a class list cached
# before this script existed.
extends Control

const Duel := preload("res://scripts/duel.gd")
const MiniGames := preload("res://scripts/minigames.gd")

signal finished(result: Dictionary)

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
const W := 1536.0
const H := 864.0
const TILE := Vector2(126, 66)
const TILE_GAP := 10.0
const MOVE_SIZE := Vector2(262, 118)
const MOVE_GAP := 14.0
const GOLD := Color(0.95, 0.82, 0.4)
const TEXT := Color(0.86, 0.83, 0.76)
const DIM := Color(0.6, 0.58, 0.55)

var run: Node
var champ_id := ""
var champ := {}
var hero := -1
var state := {}
var stage := "pick"
var last_log := {}

var _body: Control


func setup(p_run: Node, p_champion: String) -> void:
	run = p_run
	champ_id = p_champion
	champ = Duel.champion(p_champion)


func _ready() -> void:
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_redraw()


func _redraw() -> void:
	if _body != null:
		_body.queue_free()
	_body = Control.new()
	_body.size = Vector2(W, H)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body)
	var bg := ColorRect.new()
	bg.size = Vector2(W, H)
	bg.color = Color(0.05, 0.06, 0.05)
	_body.add_child(bg)
	_label(String(champ.get("name", "A Champion")), Vector2(0, 26), Vector2(W, 52), 44, GOLD, true)
	_label(String(champ.get("style", "")), Vector2(0, 80), Vector2(W, 24), 17, TEXT)
	_draw_pattern(Vector2(0, 124))
	match stage:
		"pick":
			_draw_pick()
		"duel":
			_draw_duel()
		"end":
			_draw_duel()
			_draw_end()


func _label(text: String, pos: Vector2, sz: Vector2, font_size: int, color: Color, title := false,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	# The wrap is set before the size, or the label grows to its text instead of wrapping inside the box.
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.position = pos
	l.size = sz
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if title:
		l.add_theme_font_override("font", NAME_FONT)
	_body.add_child(l)
	return l


func _hero_member() -> Dictionary:
	var party: Array = run.get("party")
	return party[hero] if hero >= 0 and hero < party.size() else {}


# The champion's whole loop, one tile a step, the step coming up framed in gold. Before a hero is picked a blow reads
# as a share of health; after, in the picked hero's own points.
func _draw_pattern(at: Vector2) -> void:
	var pat: Array = champ.get("pattern", [])
	_label("The champion's pattern — it repeats from the start", at, Vector2(W, 22), 15, DIM)
	var total := pat.size() * TILE.x + maxi(pat.size() - 1, 0) * TILE_GAP
	var x0 := (W - total) / 2.0
	var next_idx := int(state.get("idx", 0)) if stage != "pick" else 0
	var staggered := bool(state.get("stagger", false))
	for i in pat.size():
		var step := String(pat[i])
		var tile := Panel.new()
		tile.position = Vector2(x0 + i * (TILE.x + TILE_GAP), at.y + 28)
		tile.size = TILE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.13, 0.12, 0.14) if i != next_idx else Color(0.22, 0.18, 0.1)
		sb.border_color = GOLD if i == next_idx and stage != "end" else Color(0.3, 0.28, 0.3)
		sb.set_border_width_all(3 if i == next_idx and stage != "end" else 1)
		tile.add_theme_stylebox_override("panel", sb)
		tile.set_meta("duel_step", step)
		_body.add_child(tile)
		var words := String(Duel.CHAMPION_MOVE_NAMES.get(step, step))
		var size_line := _step_size_words(step)
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.text = words + ("\n" + size_line if size_line != "" else "")
		l.size = TILE
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", 14)
		l.add_theme_color_override("font_color", TEXT if not (staggered and i == next_idx) else DIM)
		tile.add_child(l)
	if stage == "duel" and staggered:
		_label("Staggered: the step marked passes without effect.", Vector2(0, at.y + 100), Vector2(W, 20), 14, GOLD)


func _step_size_words(step: String) -> String:
	if step != "blow" and step != "crushing":
		return ""
	if hero < 0:
		return "%d%% health" % int(champ.get(step, 0))
	return "%d damage" % int(ceil(Duel.blow_size(champ, step, float(_hero_member().get("max_hp", 100)))))


# ── the pick ─────────────────────────────────────────────────────────────────────────────────────────────────────────

func _draw_pick() -> void:
	# feat/event-duel — the event's own Essence, when it gives one, is the one named: its figure is the event's data.
	var ess: Dictionary = (MiniGames.duel(run).get("essences", {}) as Dictionary).get(champ_id, {})
	var ess_words := String(champ.get("essence", "")) if ess.is_empty() else MiniGames.essence_effect_words(ess) + "."
	_label("Essence (the winner keeps it for the run): %s" % ess_words,
		Vector2(268, 250), Vector2(1000, 24), 17, GOLD)
	_label("Send one hero. They duel at their current health; a loss leaves them at 1 health with a Lasting Wound. " +
		"Every hero duels with the same five moves.", Vector2(268, 286), Vector2(1000, 50), 16, TEXT)
	_draw_kit(Vector2(0, 360), false)
	var party: Array = run.get("party")
	var picks: Array = MiniGames.duel_candidates(run)
	var count := picks.size() + 1
	var bw := minf(280.0, (W - 120.0 - (count - 1) * 16.0) / count)
	var x0 := (W - (count * bw + (count - 1) * 16.0)) / 2.0
	var k := 0
	for i in picks:
		var m: Dictionary = party[int(i)]
		var b := _button("Send %s\n%d / %d health" % [String(run.nameplate(m)), int(m["hp"]), int(m["max_hp"])],
			Vector2(x0 + k * (bw + 16.0), 640), Vector2(bw, 72))
		b.set_meta("duel_pick", int(i))
		b.pressed.connect(_pick.bind(int(i)))
		k += 1
	var walk := _button("Walk away", Vector2(x0 + k * (bw + 16.0), 640), Vector2(bw, 72))
	walk.set_meta("duel_walk", true)
	walk.pressed.connect(_walk_away)


# A button whose words wrap inside it: the words are a label over an empty button, so the button keeps the size given
# (a button's own text would widen it to the longest line). The words are also the button's tooltip.
func _button(text: String, pos: Vector2, sz: Vector2, font_size := 16, align := HORIZONTAL_ALIGNMENT_CENTER) -> Button:
	var b := Button.new()
	b.position = pos
	b.custom_minimum_size = sz
	b.size = sz
	b.clip_contents = true
	b.tooltip_text = text
	b.set_meta("words", text)
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = text
	l.position = Vector2(10, 6)
	l.size = sz - Vector2(20, 12)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", font_size)
	b.add_child(l)
	b.pressed.connect(Music.click)
	_body.add_child(b)
	return b


func _pick(i: int) -> void:
	if stage != "pick":
		return
	var m: Dictionary = run.get("party")[i]
	hero = i
	state = Duel.start(champ, float(m["hp"]), float(m["max_hp"]))
	stage = "duel"
	# Saved now: quitting from here on counts as a loss (`MiniGames.duel_quit_result`).
	MiniGames.duel_sent(run, i)
	run.save_run()
	_redraw()


func _walk_away() -> void:
	if stage != "pick":
		return
	stage = "done"
	finished.emit({"outcome": "declined"})


# ── the duel ─────────────────────────────────────────────────────────────────────────────────────────────────────────

# The five moves, one tile each: name, cost, effect, hotkey. As buttons in the duel; as a reference at the pick.
func _draw_kit(at: Vector2, live: bool) -> void:
	var total := Duel.MOVES.size() * MOVE_SIZE.x + (Duel.MOVES.size() - 1) * MOVE_GAP
	var x0 := (W - total) / 2.0
	var st := int(state.get("stamina", 0))
	for i in Duel.MOVES.size():
		var mv := String(Duel.MOVES[i])
		var text := "%d  %s  —  %d Stamina\n%s" % [i + 1, Duel.MOVE_NAMES[mv], Duel.cost(mv), Duel.move_text(mv)]
		var pos := Vector2(x0 + i * (MOVE_SIZE.x + MOVE_GAP), at.y)
		if live:
			var b := _button(text, pos, MOVE_SIZE, 14, HORIZONTAL_ALIGNMENT_LEFT)
			b.set_meta("duel_move", mv)
			b.disabled = stage != "duel" or Duel.cost(mv) > st
			b.pressed.connect(choose.bind(mv))
		else:
			var p := Panel.new()
			p.position = pos
			p.size = MOVE_SIZE
			_body.add_child(p)
			var l := Label.new()
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.text = text
			l.position = Vector2(10, 8)
			l.size = MOVE_SIZE - Vector2(20, 16)
			l.add_theme_font_size_override("font_size", 14)
			l.add_theme_color_override("font_color", TEXT)
			p.add_child(l)


func _bar(at: Vector2, w: float, frac: float, color: Color) -> void:
	var back := ColorRect.new()
	back.position = at
	back.size = Vector2(w, 20)
	back.color = Color(0.15, 0.12, 0.14)
	_body.add_child(back)
	var fill := ColorRect.new()
	fill.position = at
	fill.size = Vector2(w * clampf(frac, 0.0, 1.0), 20)
	fill.color = color
	_body.add_child(fill)


func _draw_duel() -> void:
	var m := _hero_member()
	var hp := float(state.get("hero", 0.0))
	var hmax := float(state.get("hero_max", 1.0))
	# The hero, left.
	_label(String(run.nameplate(m)), Vector2(150, 250), Vector2(500, 36), 30, TEXT, true, HORIZONTAL_ALIGNMENT_LEFT)
	_bar(Vector2(150, 292), 500.0, hp / hmax, Color(0.55, 0.2, 0.2))
	_label("Health %d / %d" % [int(ceil(hp)), int(hmax)], Vector2(150, 316), Vector2(500, 22), 16, TEXT,
		false, HORIZONTAL_ALIGNMENT_LEFT)
	var stam := int(state.get("stamina", 0))
	var smax := int(Duel.kit().get("stamina_max", 3))
	_label("Stamina", Vector2(150, 346), Vector2(100, 22), 16, TEXT, false, HORIZONTAL_ALIGNMENT_LEFT)
	for i in smax:
		var pip := ColorRect.new()
		pip.position = Vector2(240 + i * 34, 348)
		pip.size = Vector2(26, 18)
		pip.color = Color(0.45, 0.75, 0.4) if i < stam else Color(0.2, 0.22, 0.2)
		pip.set_meta("duel_pip", i < stam)
		_body.add_child(pip)
	# The champion, right.
	var cmax := float(champ.get("health", 1))
	var ch := float(state.get("champ", 0))
	_label(String(champ.get("name", "")), Vector2(886, 250), Vector2(500, 36), 30, TEXT, true, HORIZONTAL_ALIGNMENT_RIGHT)
	_bar(Vector2(886, 292), 500.0, ch / cmax, Color(0.35, 0.45, 0.6))
	_label("Health %d / %d" % [int(ch), int(cmax)], Vector2(886, 316), Vector2(500, 22), 16, TEXT,
		false, HORIZONTAL_ALIGNMENT_RIGHT)
	var marks := PackedStringArray()
	if bool(state.get("windup", false)):
		marks.append("Wound up: its next blow is doubled")
	if bool(state.get("vuln", false)):
		marks.append("Guard shattered: it takes double damage this turn")
	_label("\n".join(marks), Vector2(886, 346), Vector2(500, 48), 15, GOLD, false, HORIZONTAL_ALIGNMENT_RIGHT)
	# What the last turn did.
	var said := _log_words(last_log)
	var ll := _label(said, Vector2(268, 430), Vector2(1000, 80), 18, TEXT)
	ll.set_meta("duel_log", true)
	_draw_kit(Vector2(0, 560), true)
	_label("Keys 1 to 5 choose a move. Stamina: +%d at the end of every turn, at most %d." % [
		int(Duel.kit().get("stamina_regen", 1)), smax], Vector2(0, 700), Vector2(W, 22), 14, DIM)


func _log_words(lg: Dictionary) -> String:
	if lg.is_empty():
		return "The champion waits for your move."
	var step := String(lg.get("step", ""))
	var parts := PackedStringArray()
	parts.append("You %s; the champion %s." % [String(Duel.MOVE_NAMES.get(String(lg.get("move", "")), "")).to_lower(),
		"is staggered" if step == "none" else "uses " + String(Duel.CHAMPION_MOVE_NAMES.get(step, step))])
	if int(lg.get("dealt", 0)) > 0:
		parts.append("You deal %d." % int(lg["dealt"]))
	elif String(lg.get("move", "")) == "strike":
		parts.append("The Guard takes your Strike.")
	if bool(lg.get("broke", false)):
		parts.append("Its Guard shatters.")
	if bool(lg.get("parried", false)):
		parts.append("Parried: it loses its next action.")
	if float(lg.get("taken", 0.0)) > 0.0:
		parts.append("You take %d." % int(ceil(float(lg["taken"]))))
	return " ".join(parts)


# One move, from a button, a key or a gate.
func choose(move: String) -> void:
	if stage != "duel" or not Duel.legal(state).has(move):
		return
	state = Duel.resolve(champ, state, move)
	last_log = state.get("log", {})
	if String(state["over"]) != "":
		stage = "end"
		# Saved now: a quit at the end screen keeps the result the duel reached.
		MiniGames.duel_ended(run, _result())
		run.save_run()
	_redraw()


# ── the end ──────────────────────────────────────────────────────────────────────────────────────────────────────────

func _draw_end() -> void:
	var dim := ColorRect.new()
	dim.size = Vector2(W, H)
	dim.color = Color(0, 0, 0, 0.6)
	_body.add_child(dim)
	var won := String(state.get("over", "")) == "won"
	var who := String(run.nameplate(_hero_member()))
	_label("%s wins the duel." % who if won else "%s yields." % who, Vector2(0, 330), Vector2(W, 56), 46, GOLD, true)
	_label("The champion lowers its blade." if won else
		"The duel is lost: %s is left at 1 health with a Lasting Wound." % who, Vector2(0, 396), Vector2(W, 28), 18, TEXT)
	var b := _button("Continue", Vector2((W - 260) / 2.0, 450), Vector2(260, 48))
	b.set_meta("duel_continue", true)
	b.pressed.connect(_continue)


func _continue() -> void:
	if stage != "end":
		return
	stage = "done"
	finished.emit(_result())


func _result() -> Dictionary:
	return {"outcome": String(state.get("over", "lost")), "hero": hero, "hp": float(state.get("hero", 0.0))}


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.is_echo():
		return
	var key := (event as InputEventKey).keycode
	if stage == "duel" and key >= KEY_1 and key <= KEY_5:
		get_viewport().set_input_as_handled()
		choose(String(Duel.MOVES[key - KEY_1]))
	elif stage == "end" and (key == KEY_ENTER or key == KEY_SPACE):
		get_viewport().set_input_as_handled()
		_continue()
