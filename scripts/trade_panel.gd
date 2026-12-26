# BATCH MA — TRADE IN, DRAWN OVER THE PEDDLER'S SCREEN. Two faces, by whether a trade waits (`Run.pending_trade`): what each
# hero could give up, with the price and the oath a trade breaks, and a payment that names the piece; then the three, one of
# which must be taken, so nothing closes it. The rules are `scripts/trade_in.gd`'s. **LOADED, never preloaded** — it names the
# `Run` autoload (CT's rule).
extends Control

const TradeIn := preload("res://scripts/trade_in.gd")
const Look := preload("res://scripts/look.gd")
const Keywords := preload("res://scripts/keywords.gd")
const Oaths := preload("res://scripts/oaths.gd")
const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")

const RULE_TEXT := "Trade in: give up an ability or rune and choose one of three from the same class. Costs %d gold. Each trade this run costs %d more than the last."
const MARGIN := 24.0
const COL_GAP := 12.0
const LIST_TOP := 192.0
const LIST_BOTTOM := 660.0
const CARD_W := 400.0

signal changed          # the purse or the kits moved: the Peddler's screen redraws under this

var on_counter: Array = []  # the runes the Peddler has out this visit: never among the three
var picked := {}            # {hero, kind, name}: what the payment would take
var _said := ""             # what the last trade did, or the oath it broke


func setup(counter: Array) -> Control:
	on_counter = counter
	return self


func _ready() -> void:
	z_index = 90
	size = Look.SCREEN
	theme = Look.theme()
	_build()


# The Peddler's Escape asks this first. A trade that is paid for is answered before anything closes.
func close_preview() -> void:
	if Run.pending_trade.is_empty():
		queue_free()


func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var ground := ColorRect.new()
	ground.size = Look.SCREEN
	ground.color = Look.GROUND
	ground.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ground)
	_line("Trade In", 24, 38, Look.TITLE_GOLD).add_theme_font_override("font", NAME_FONT)
	_line("Gold: %d" % Run.gold, 74, 18, Look.TITLE_GOLD)
	if Run.pending_trade.is_empty():
		_give_face()
	else:
		_take_face()


func _line(text: String, y: float, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.position = Vector2(MARGIN, y)
	l.size = Vector2(Look.SCREEN_W - 2 * MARGIN, font_size + 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	add_child(l)
	return l


func _button(text: String, at: Vector2, w: float) -> Button:
	var b := Button.new()
	b.text = text
	b.position = at
	b.custom_minimum_size = Vector2(w, 48)
	b.pressed.connect(Music.click)
	add_child(b)
	return b


# ── What each hero could give up ──
func _give_face() -> void:
	_line(RULE_TEXT % [TradeIn.price(Run), TradeIn.PRICE_STEP], 104, 15, Look.TEXT).set_meta("trade_rule", true)
	var oath := _said if _said != "" else Oaths.warning(Run, ["peddler_purchases"])
	if oath != "":
		_line(oath, 134, 14, Look.TITLE_GOLD).set_meta("trade_oath", true)
	var n := maxi(Run.party.size(), 1)
	var w := (Look.SCREEN_W - 2 * MARGIN - COL_GAP * (n - 1)) / n
	for i in Run.party.size():
		_hero_column(i, MARGIN + i * (w + COL_GAP), w)
	_payment()


func _hero_column(i: int, x: float, w: float) -> void:
	var head := Label.new()
	head.text = Run.nameplate(Run.party[i])
	head.position = Vector2(x, LIST_TOP - 26)
	head.size = Vector2(w, 24)
	head.clip_text = true
	head.add_theme_font_size_override("font_size", 16)
	head.add_theme_color_override("font_color", Look.HEAD_AMBER)
	add_child(head)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(x, LIST_TOP)
	scroll.size = Vector2(w, LIST_BOTTOM - LIST_TOP)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 5)
	rows.custom_minimum_size = Vector2(w - 12, 0)
	scroll.add_child(rows)
	var pieces: Array = TradeIn.pieces(Run, i, on_counter)
	for kind in ["ability", "rune"]:
		var sub := Label.new()
		sub.text = "ABILITIES" if kind == "ability" else "RUNES"
		sub.add_theme_font_size_override("font_size", 13)
		sub.add_theme_color_override("font_color", Look.HEAD_GREEN if kind == "ability" else Look.HEAD_VIOLET)
		rows.add_child(sub)
		var mine: Array = pieces.filter(func(p): return p["kind"] == kind)
		for p in mine:
			_piece_row(rows, i, p, w - 12)
		if mine.is_empty():
			_quiet(rows, "None to trade.", w - 12)


func _quiet(rows: Container, text: String, w: float) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(w, 0)
	l.add_theme_font_size_override("font_size", 12)
	l.add_theme_color_override("font_color", Look.QUIET)
	rows.add_child(l)


const STATES := {"opening": "opening ability", "benched": "benched", "worn": "equipped", "held": "not equipped", "": "carried"}


func _piece_row(rows: Container, i: int, p: Dictionary, w: float) -> void:
	var mine := {"hero": i, "kind": p["kind"], "name": p["name"]}
	var b := Button.new()
	b.text = "%s%s  (%s)" % ["▸ " if picked == mine else "", p["name"], STATES[p["state"]]]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.custom_minimum_size = Vector2(w, 32)
	b.add_theme_font_size_override("font_size", 13)
	if picked == mine:
		b.add_theme_color_override("font_color", Look.GOLD)
	b.tooltip_text = _hover(i, String(p["kind"]), String(p["name"]))
	Keywords.give_tip(b)
	b.set_meta("trade_piece", mine)
	b.disabled = p["why"] != ""
	b.pressed.connect(Music.click)
	b.pressed.connect(func():
		picked = mine
		_build.call_deferred())
	rows.add_child(b)
	if p["why"] != "":
		_quiet(rows, p["why"], w)


func _hover(i: int, kind: String, name: String) -> String:
	if kind == "ability":
		var ab: Ability = Classes.pool_ability(name)
		return name if ab == null else "%s\n%s\n%s" % [name, Classes.resolve_values(ab.description),
			Classes.computed_block(ab, 0, _resource(i))]
	for r in Run.party[i].get("runes", []):
		if String(r["name"]) == name:
			return "%s\n%s" % [name, Runes.shown_desc(r)]
	return name


func _resource(i: int) -> String:
	return String(Classes.hero_config(String(Run.party[i]["key"])).get("resource_name", "Mana"))


func _payment() -> void:
	var back := _button("Back", Vector2(24, 792), 180)
	back.set_meta("trade_back", true)
	back.pressed.connect(close_preview)
	if picked.is_empty():
		_line("Choose what to give up.", 690, 16, Look.QUIET)
		return
	var cost := TradeIn.price(Run)
	var nm := String(picked["name"])
	var ask := "Give up %s for one of three %s. The three are shown once the gold is paid." % [nm,
		"abilities" if picked["kind"] == "ability" else "runes"]
	var n := TradeIn.left(Run, int(picked["hero"]), String(picked["kind"]), nm, on_counter)
	if n < TradeIn.SIZE:
		ask = "Give up %s. Only %d %s left to offer in its place, shown once the gold is paid." % [nm, n, "is" if n == 1 else "are"]
	_line(ask, 690, 16, Look.TEXT).set_meta("trade_ask", true)
	var pay := _button("Pay %d gold and give up %s" % [cost, nm], Vector2((Look.SCREEN_W - 560) / 2, 728), 560)
	pay.set_meta("trade_pay", true)
	pay.add_theme_color_override("font_color", Look.GOLD)
	if Run.gold < cost:
		pay.disabled = true
		_line("Needs %d gold (the heroes have %d)." % [cost, Run.gold], 784, 14, Look.HEAD_AMBER)
	pay.pressed.connect(_pay)


func _pay() -> void:
	if TradeIn.pay(Run, int(picked["hero"]), String(picked["kind"]), String(picked["name"]), on_counter) != "":
		return
	picked = {}
	_said = Oaths.take_news(Run)
	Run.save_run()
	changed.emit()
	_build.call_deferred()


# ── The three ──
func _take_face() -> void:
	var t: Dictionary = Run.pending_trade
	var offer: Array = t["offer"]
	_line("%s gave up %s. Choose one to take its place:" % [Run.nameplate(Run.party[int(t["hero"])]), t["gave"]], 116, 18, Look.TEXT)
	if _said != "":
		_line(_said, 150, 14, Look.TITLE_GOLD).set_meta("trade_oath", true)
	var x := (Look.SCREEN_W - CARD_W * offer.size() - 24.0 * (offer.size() - 1)) / 2.0
	for k in offer.size():
		_offer_card(k, offer[k], Vector2(x + k * (CARD_W + 24.0), 200))


func _offer_card(k: int, e: Dictionary, at: Vector2) -> void:
	var i := int(e["hero"])
	var is_card := e.has("name")
	var panel := PanelContainer.new()
	panel.position = at
	panel.custom_minimum_size = Vector2(CARD_W, 0)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var nm := String(e["name"]) if is_card else String(e["rune"]["name"])
	var name_l := Label.new()
	name_l.text = nm
	name_l.add_theme_font_size_override("font_size", 20)
	name_l.add_theme_color_override("font_color", Look.TITLE_GOLD if is_card else Runes.RUNE_TINT)
	box.add_child(name_l)
	var bits := PackedStringArray()
	if is_card:
		var tag := Classes.card_tag_line(nm)
		if tag != "":
			bits.append(tag)
	var waits: String = Run.party_pick_waits_label(e)
	if waits != "":
		bits.append(waits)
	if not bits.is_empty():
		var note := Label.new()
		note.text = "\n".join(bits)
		note.add_theme_font_size_override("font_size", 13)
		note.add_theme_color_override("font_color", Look.HEAD_AMBER)
		note.set_meta("trade_waits", waits)
		box.add_child(note)
	var words := Keywords.rich(14, Look.TEXT)
	words.custom_minimum_size = Vector2(CARD_W - 40, 0)
	box.add_child(words)
	if is_card:
		var ab: Ability = Classes.pool_ability(nm)
		Keywords.set_words(words, "%s\n\n%s" % [Classes.resolve_values(ab.description).replace("\n", " "),
			Classes.computed_block(ab, 0, _resource(i))])
	else:
		Keywords.set_words(words, Runes.shown_desc(e["rune"]).replace("\n", " "))
	var b := Button.new()
	b.text = "Take %s" % nm
	b.custom_minimum_size = Vector2(0, 44)
	b.add_theme_color_override("font_color", Look.GOLD)
	b.set_meta("trade_take", k)
	b.pressed.connect(Music.click)
	b.pressed.connect(_take.bind(k))
	box.add_child(b)


func _take(k: int) -> void:
	var got := TradeIn.take(Run, k)
	if got.is_empty():
		return
	_said = "%s takes %s%s." % [Run.nameplate(Run.party[int(got["hero"])]), got["name"],
		"" if got["on"] else ", benched" if Classes.pool_ability(String(got["name"])) != null else ", not equipped"]
	Run.save_run()
	changed.emit()
	_build.call_deferred()
