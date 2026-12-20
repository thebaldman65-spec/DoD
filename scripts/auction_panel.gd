# THE ASH MARKET (feat/event-ash-market) — the market drawn on the event screen, for an event with an `auction` block.
# Laid out in UI units (the 1536 x 864 frame the 1920 x 1080 window shows at 1.25). The rules live in `EventAuction`;
# this draws them and takes the heroes' sealed bid. Each action (a sale, a reading) is saved and the screen redrawn, so a
# quit resumes on the lot it left. When the last lot sells, `finished` hands the screen the closing line and what was won.
extends VBoxContainer

const EventAuction := preload("res://scripts/event_auction.gd")

signal changed
signal finished(outcome: String, lines: Array)

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
const WIDTH := 1160.0
const TEXT := Color(0.85, 0.82, 0.75)
const GOLD := Color(0.9, 0.85, 0.6)
const DIM := Color(0.68, 0.65, 0.6)
const COOL := Color(0.7, 0.82, 0.9)

var event_id := ""
var _bid: SpinBox
var _asking := ""  # a reading waiting on a crew: "spy" or "stare"


func setup(id: String) -> VBoxContainer:
	event_id = id
	add_theme_constant_override("separation", 14)
	custom_minimum_size = Vector2(WIDTH, 0)
	EventAuction.state(Run, event_id)
	_build()
	return self


func _build() -> void:
	for child in get_children():
		child.queue_free()
	_rivals_row()
	if not EventAuction.done(Run, event_id):
		_lot_box()
		if _asking != "":
			_crew_pick()
		else:
			_bid_row()
			_readings_row()
	_results()


func _label(text: String, size: int, color: Color, width := WIDTH) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


# The three crews: name, the purse word shown at the start, and what the heroes know beyond it.
func _rivals_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(row)
	var s := EventAuction.state(Run, event_id)
	var rivals: Array = EventAuction.cfg(event_id).get("rivals", [])
	var card_w := (WIDTH - 16.0 * maxf(rivals.size() - 1, 0)) / maxf(rivals.size(), 1)
	for rv in rivals:
		var rid := String(rv["id"])
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(card_w, 96)
		card.set_meta("auction_rival", rid)
		row.add_child(card)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		card.add_child(box)
		var nm := _label(String(rv.get("name", rid)), 24, Color(0.85, 0.78, 0.62), card_w - 16)
		nm.add_theme_font_override("font", NAME_FONT)
		box.add_child(nm)
		box.add_child(_label("Purse at the start: %s" % String(rv.get("hint", "unknown")), 15, DIM, card_w - 16))
		var known := ""
		var spied: Dictionary = s.get("spied", {})
		if String(spied.get("rival", "")) == rid:
			known = "Spied before lot %d: %d gold left" % [int(spied["at"]) + 1, int(spied["purse"])]
		var out: Dictionary = s.get("sits_out", {})
		if out.has(rid) and int(out[rid]) == int(s.get("at", 0)) and not EventAuction.done(Run, event_id):
			known = (known + "\n" if known != "" else "") + "Stared down: sits out this lot"
		if known != "":
			box.add_child(_label(known, 15, COOL, card_w - 16))


# The lot now up: its place in the order, its name, what it is (the covered lot's hidden until won or appraised).
func _lot_box() -> void:
	var s := EventAuction.state(Run, event_id)
	var lot_id := EventAuction.current_lot(Run, event_id)
	var lot := EventAuction.lot_cfg(event_id, lot_id)
	var head := _label("Lot %d of %d: %s" % [int(s["at"]) + 1, (s["lots"] as Array).size(), String(lot.get("name", lot_id))],
		30, Color(0.85, 0.78, 0.62))
	head.add_theme_font_override("font", NAME_FONT)
	head.set_meta("auction_lot", lot_id)
	add_child(head)
	add_child(_label(String(lot.get("text", "")), 16, TEXT))
	if EventAuction.is_covered(event_id, lot_id) and EventAuction.appraised(Run, event_id):
		add_child(_label("Appraised: %s." % String(EventAuction.covered_contents(Run, event_id).get("text", "")), 16, COOL))


# The sealed bid: a number from 0 to the gold the heroes hold, sealed or passed.
func _bid_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(row)
	var ask := Label.new()
	ask.text = "Your sealed bid:"
	ask.add_theme_font_size_override("font_size", 17)
	ask.add_theme_color_override("font_color", TEXT)
	row.add_child(ask)
	_bid = SpinBox.new()
	_bid.min_value = 0
	_bid.max_value = maxi(Run.gold, 0)
	_bid.step = 1
	_bid.rounded = true
	_bid.value = 0
	_bid.suffix = "gold"
	_bid.custom_minimum_size = Vector2(150, 40)
	_bid.get_line_edit().add_theme_font_size_override("font_size", 17)
	_bid.set_meta("auction_bid", true)
	for step in [-10, -1]:
		row.add_child(_nudge(step))
	row.add_child(_bid)
	for step in [1, 10]:
		row.add_child(_nudge(step))
	var seal := Button.new()
	seal.text = "Seal the bid"
	seal.custom_minimum_size = Vector2(170, 40)
	seal.disabled = Run.gold <= 0
	if seal.disabled:
		seal.tooltip_text = "The heroes have no gold to bid."
	seal.pressed.connect(Music.click)
	seal.pressed.connect(func(): _sell(int(_bid.value)))
	row.add_child(seal)
	var skip := Button.new()
	skip.text = "Bid nothing"
	skip.custom_minimum_size = Vector2(150, 40)
	skip.pressed.connect(Music.click)
	skip.pressed.connect(_sell.bind(0))
	row.add_child(skip)


func _nudge(step: int) -> Button:
	var b := Button.new()
	b.text = "%+d" % step
	b.custom_minimum_size = Vector2(52, 40)
	b.pressed.connect(func(): _bid.value = clampf(_bid.value + step, _bid.min_value, _bid.max_value))
	return b


# The class and core rune readings the heroes have, each once a market; the Arbiter's is a standing note.
func _readings_row() -> void:
	var rd: Dictionary = EventAuction.cfg(event_id).get("readings", {})
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for key in ["spy", "stare", "appraise"]:
		if not rd.has(key) or not EventAuction.has_reading(Run, event_id, key):
			continue
		if key == "appraise" and String(EventAuction.state(Run, event_id).get("covered", "")) == "":
			continue
		var b := Button.new()
		b.text = String(rd[key].get("label", key.capitalize()))
		b.custom_minimum_size = Vector2(300, 40)
		b.set_meta("auction_reading", key)
		if not EventAuction.can_use(Run, event_id, key):
			b.disabled = true
			b.tooltip_text = "Used." if (EventAuction.state(Run, event_id).get("used", {}) as Dictionary).has(key) \
				else "The covered lot is sold."
		else:
			b.pressed.connect(Music.click)
			b.pressed.connect(_reading.bind(key))
		row.add_child(b)
	if row.get_child_count() > 0:
		add_child(row)
	else:
		row.free()
	if rd.has("ties") and EventAuction.has_reading(Run, event_id, "ties"):
		add_child(_label(String(rd["ties"].get("label", "")), 15, COOL))


func _reading(key: String) -> void:
	if key == "appraise":
		EventAuction.appraise(Run, event_id)
		_saved()
		return
	_asking = key
	_build()


# Spy and stare ask which crew.
func _crew_pick() -> void:
	var rd: Dictionary = EventAuction.cfg(event_id).get("readings", {}).get(_asking, {})
	add_child(_label(String(rd.get("ask", "Which crew?")), 17, TEXT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(row)
	for rv in EventAuction.cfg(event_id).get("rivals", []):
		var b := Button.new()
		b.text = String(rv.get("name", rv["id"]))
		b.custom_minimum_size = Vector2(260, 40)
		b.pressed.connect(Music.click)
		b.pressed.connect(_crew.bind(String(rv["id"])))
		row.add_child(b)
	var back := Button.new()
	back.text = "Never mind"
	back.custom_minimum_size = Vector2(160, 40)
	back.pressed.connect(Music.click)
	back.pressed.connect(func():
		_asking = ""
		_build())
	row.add_child(back)


func _crew(rid: String) -> void:
	if _asking == "spy":
		EventAuction.spy(Run, event_id, rid)
	elif _asking == "stare":
		EventAuction.stare(Run, event_id, rid)
	_asking = ""
	_saved()


# What has sold, as announced (the winning bid only), and what the heroes' last win paid.
func _results() -> void:
	var s := EventAuction.state(Run, event_id)
	var said := PackedStringArray()
	for entry in s.get("log", []):
		said.append(EventAuction.announce(event_id, entry))
	if said.is_empty():
		return
	var head := _label("Sold so far", 16, DIM)
	add_child(head)
	var l := _label("\n".join(said), 16, GOLD)
	l.set_meta("auction_results", true)
	add_child(l)
	var won: Array = s.get("last_lines", [])
	if not won.is_empty():
		add_child(_label("\n".join(PackedStringArray(won)), 15, COOL))


func _sell(bid: int) -> void:
	var result := EventAuction.sell(Run, event_id, bid)
	if result.is_empty():
		return
	var s := EventAuction.state(Run, event_id)
	s["last_lines"] = result.get("lines", [])
	var all: Array = s.get("won_lines", [])
	all.append_array(result.get("lines", []))
	s["won_lines"] = all
	if EventAuction.done(Run, event_id):
		var lines: Array = []
		for entry in s.get("log", []):
			lines.append(EventAuction.announce(event_id, entry))
		lines.append_array(all)
		finished.emit(String(EventAuction.cfg(event_id).get("end_text", "")), lines)
		return
	_saved()


func _saved() -> void:
	Run.save_run()
	changed.emit()
