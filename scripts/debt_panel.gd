# THE DEBT-TAKER (feat/event-debt-taker) — the ledger drawn on the event screen, for a page with `ledger`: the one debt the
# map's "Settle the debt" opened, or every open debt at the reckoning. Laid out in UI units (the 1536 x 864 frame the
# 1920 x 1080 window shows at 1.25). Each debt is a card: what was lent, what is owed now, and the four ways to pay it,
# each greyed with its reason when it cannot. A rune or a wound asks which (a rune held, a hero) before it is paid; the
# choice in progress rides `event_state.debt_pick`, so a redraw keeps it. When the page's debts are paid, `finished` hands
# the screen the page's `end_text` and every payment's lines. The rules are `scripts/debts.gd`'s.
extends VBoxContainer

const Debts := preload("res://scripts/debts.gd")

signal changed
signal finished(outcome: String, lines: Array)

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
const WIDTH := 1160.0
const TEXT := Color(0.85, 0.82, 0.75)
const GOLD := Color(0.9, 0.85, 0.6)
const DIM := Color(0.68, 0.65, 0.6)
const COOL := Color(0.7, 0.82, 0.9)

var event_id := ""


func setup(id: String) -> VBoxContainer:
	event_id = id
	add_theme_constant_override("separation", 14)
	custom_minimum_size = Vector2(WIDTH, 0)
	_build()
	return self


func _st() -> Dictionary:
	return Run.event_state


func _page() -> Dictionary:
	return Events.step_cfg(event_id, String(_st().get("step", "")))


func _label(text: String, size: int, color: Color, width := WIDTH) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


func _build() -> void:
	for child in get_children():
		child.queue_free()
	var debts := Debts.on_page(Run)
	var paid: Array = _st().get("debt_lines", [])
	if not paid.is_empty():
		var said := _label("\n".join(PackedStringArray(paid)), 15, COOL)
		said.set_meta("debt_paid", true)
		add_child(said)
	if debts.is_empty():
		add_child(_label("No debt is open.", 17, DIM))
		var go := Button.new()
		go.text = "Continue"
		go.custom_minimum_size = Vector2(240, 44)
		go.set_meta("debt_continue", true)
		go.pressed.connect(Music.click)
		go.pressed.connect(_finish)
		add_child(go)
		return
	add_child(_label("The Decay stands at %d of %d." % [Run.decay, Run.DECAY_MAX], 15, DIM))
	for d in debts:
		_debt_card(d)


# One debt: its line, then the four ways to pay (or, while a rune or wound is being chosen, the choices).
func _debt_card(d: Dictionary) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(WIDTH, 0)
	card.set_meta("debt_card", int(d["uid"]))
	add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var head := _label(String(d.get("loan", "")), 26, Color(0.85, 0.78, 0.62), WIDTH - 20)
	head.add_theme_font_override("font", NAME_FONT)
	box.add_child(head)
	var line := Debts.describe(d).trim_prefix(String(d.get("loan", "")) + " — ")
	box.add_child(_label(line.left(1).to_upper() + line.substr(1), 16, TEXT, WIDTH - 20))
	var pick: Dictionary = _st().get("debt_pick", {})
	if int(pick.get("uid", -1)) == int(d["uid"]):
		_choices(box, d, pick)
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	for method in Debts.METHODS:
		var b := Button.new()
		b.text = Debts.method_label(d, method)
		b.custom_minimum_size = Vector2(270, 44)
		b.set_meta("debt_method", method)
		var why := Debts.refusal(Run, d, method)
		if why != "":
			b.disabled = true
			b.tooltip_text = why
		else:
			b.pressed.connect(Music.click)
			b.pressed.connect(_method.bind(int(d["uid"]), method))
		row.add_child(b)


func _method(uid: int, method: String) -> void:
	if method == "rune" or method == "wound":
		_st()["debt_pick"] = {"uid": uid, "method": method, "picks": []}
		changed.emit()
		return
	_pay(uid, method, [])


# The runes to give up, or the heroes to wound, one button each; the picks so far stay off the list.
func _choices(box: VBoxContainer, d: Dictionary, pick: Dictionary) -> void:
	var method := String(pick.get("method", ""))
	var picks: Array = pick.get("picks", [])
	var n := Debts.count_owed(d)
	var ask := "Choose the rune to give up" if method == "rune" else "Choose the hero who takes the wound"
	if n > 1:
		ask += " (%d of %d)" % [picks.size() + 1, n]
	box.add_child(_label(ask + ":", 17, GOLD, WIDTH - 20))
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 8)
	flow.custom_minimum_size = Vector2(WIDTH - 20, 0)
	box.add_child(flow)
	if method == "rune":
		for opt in Debts.rune_options(Run):
			var taken := picks.any(func(p): return String(p.get("src", "")) == String(opt["src"]) \
				and int(p.get("who", -1)) == int(opt["who"]) and int(p.get("at", -1)) == int(opt["at"]))
			if taken:
				continue
			var b := Button.new()
			b.text = String(opt["label"])
			b.custom_minimum_size = Vector2(0, 40)
			b.set_meta("debt_rune", true)
			b.pressed.connect(Music.click)
			b.pressed.connect(_picked.bind({"src": opt["src"], "who": opt["who"], "at": opt["at"]}))
			flow.add_child(b)
	else:
		for i in Debts.wound_options(Run, picks):
			var m: Dictionary = Run.party[i]
			var b := Button.new()
			b.text = "%s (%d of %d wounds)" % [Run.nameplate(m), Run.wounds_of(m).size() + picks.count(i), Run.WOUND_LIMIT]
			b.custom_minimum_size = Vector2(260, 40)
			b.set_meta("debt_hero", i)
			b.pressed.connect(Music.click)
			b.pressed.connect(_picked.bind(i))
			flow.add_child(b)
	var back := Button.new()
	back.text = "Never mind"
	back.custom_minimum_size = Vector2(180, 40)
	back.set_meta("debt_back", true)
	back.pressed.connect(Music.click)
	back.pressed.connect(func():
		_st().erase("debt_pick")
		changed.emit())
	box.add_child(back)


func _picked(what: Variant) -> void:
	var pick: Dictionary = _st().get("debt_pick", {})
	var d := Debts.find(Run, int(pick.get("uid", -1)))
	if d.is_empty():
		_st().erase("debt_pick")
		changed.emit()
		return
	var picks: Array = pick.get("picks", [])
	picks.append(what)
	pick["picks"] = picks
	if picks.size() < Debts.count_owed(d):
		changed.emit()
		return
	_st().erase("debt_pick")
	_pay(int(d["uid"]), String(pick["method"]), picks)


func _pay(uid: int, method: String, picks: Array) -> void:
	var lines := Debts.pay(Run, uid, method, picks)
	if lines.is_empty():
		changed.emit()
		return
	var all: Array = _st().get("debt_lines", [])
	all.append_array(lines)
	_st()["debt_lines"] = all
	if Debts.on_page(Run).is_empty():
		_finish()
		return
	Run.save_run()
	changed.emit()


func _finish() -> void:
	finished.emit(String(_page().get("end_text", "")), _st().get("debt_lines", []))
