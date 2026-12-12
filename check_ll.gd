# BATCH LL — IN A FIGHT: THE CARDS IN VIEW, ONE PICKER, A TARGET LINE, ONE CANCEL KEY (the designer's *Start LL*, 11
# December — the second of the four batches the word "these menus are perfect. lets clean up the rest of the menus in the game
# to make them sleeker and more intuative" opened; LL is the screen a player meets every turn).
#
# What this gate asserts, section by section (`docs/reports/LL.md` has the working):
#
#   §1  THE CARDS IN VIEW: at a hero's turn the bar draws no list to open — no popup anywhere in the fight's interface — and
#       lays every card face up as a tile: the basic attack first, wearing Q, every row of the page after it in hotkey order,
#       then Items and Resolve; each tile CARD_W by CARD_H, the tray's foot at TRAY_FOOT inside the screen; a card's tile keeps
#       no tooltip and holds, for the detail box, the very text the card's one builder gives (every gate line with it). The
#       tray clears the plates: a full row of CARD_COLS tiles stands between the heroes' plates and the enemies', and the rows
#       are kept even (the outside reader's M5 — a row of eight ran under both).
#   §1b THE DETAIL BOX: pointing at the tile with the longest words shows its name and its whole text above the tray, inside
#       the screen, covering no tile, the words inside the box by Godot's own measure of the label (the reader's M4 — a long
#       card's last lines ran past it); leaving it hides the box.
#   §1c ONE CLICK: a press on a lit card's tile hands that card to the turn — the bar hides and a target is asked for.
#   §2  ONE PICKER: Items, Resolve, a companion's call and Called Shot's spot each open the one panel — at one place, its
#       right edge PICKER_RIGHT and its foot on the tray's top, a title in capitals, the one line of keys, rows of one size
#       with their words in the detail box and no tooltip; Tab lights a row and reads it in the detail box; Esc closes it, and
#       X still does, the row's words leaving with it (the reader's M3); Space picks a Resolve call (paid, the picker shut).
#   §2b ONE AT A TIME: each picker's door shuts the other three — twelve orders (the reader's M2: two stood on one place and
#       the keys reached the one underneath).
#   §2c CALLED SHOT's SPOT: a card pressed while its panel stands shuts it, no spot chosen; a spot chosen with Space and then
#       backed out of is forgotten, so the next Called Shot asks again (the reader's H1).
#   §3  THE TARGET LINE: while a card's target is chosen, a line at the tray's foot names the card in capitals and *CHOOSE A
#       TARGET*, says the keys, and its Cancel says Esc; Esc backs out to the bar.
#   §4  ESC CLOSES THE ☰ MENU's WINDOWS: the restart question, Settings and the glossary (and the forfeit where a fight
#       allows one) each close on Esc, and then no window holds the keys; the count says how many it read.
#   §5  THE FIGHT's SETTINGS WINDOW HOLDS THE KEYS (FOUND AT LK item 1): under it a card's hotkey casts nothing.
#   §6  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a turn now reads quicker — that is the designer's
# playtest; no card, price or count moved, and balance waits. A HEAD build has none of LL's names, and every read here asks
# for them through `has_method` and `get`, so HEAD's code reads red section by section rather than stopping at the first.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SPECS := ["berserker", "pyromancer", "inquisitor", "beastmaster"]
const SCRATCH_PROFILE := "user://ll_profile.json"
const SCRATCH_RELICS := "user://ll_relics.json"
const TARGET_WORDS := "CHOOSE A TARGET"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _picked: Array = []


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LL — IN A FIGHT: THE CARDS IN VIEW, ONE PICKER, A TARGET LINE, ONE CANCEL KEY")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH), "§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	var b: Node = await _fight()
	if b != null:
		await _s1_cards(b)
		await _s2_pickers(b)
		await _s4_menu_windows(b)
		await _s5_settings_holds_keys(b)
		b.queue_free()
		await process_frame
	Engine.time_scale = 1.0
	_s6_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ──────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta() -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Profile.set_flag("run_framing_seen")
	Profile.set_flag("skill_check_taught")
	Profile.set_flag("defensive_check_taught")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string("[]")
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


# A text constant the fight declares, or "" where it declares none (HEAD's code declares none of LL's).
func _const(o: Object, name: String) -> String:
	var v = o.get(name)
	return String(v) if v is String else ""


func _num(o: Object, name: String) -> float:
	var v = o.get(name)
	return float(v) if (v is float or v is int) else -1.0


func _call(o: Object, method: String, args: Array = []) -> Variant:
	return o.callv(method, args) if o.has_method(method) else null


# A fight at a hero's turn, the bar laid: the fixture's party with a full pouch, enemies that never act.
func _fight() -> Node:
	var b: Node = await Gate.spawn(self, SPECS, {"run": _run,
		"items": {"health": 2, "mana": 2, "bomb": 1, "revive": 1}})
	for _i in 120:
		var ap = b.get("action_panel")
		if b.get("current_hero") != null and ap != null and (ap as Control).visible:
			break
		await process_frame
	var ok_turn: bool = b.get("current_hero") != null and (b.get("action_panel") as Control).visible
	ok(ok_turn, "§0: no hero's turn opened its bar in the fight")
	if not ok_turn:
		b.queue_free()
		return null
	b.connect("_ability_picked", func(a): _picked.append(a))
	return b


func _key(b: Node, code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	b.call("_input", ev)


func _with_meta(root_node: Node, key: String) -> Array:
	var out: Array = []
	var stack: Array = [root_node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or n.is_queued_for_deletion():
			continue
		if n.has_meta(key):
			out.append(n)
		for c in n.get_children():
			stack.append(c)
	return out


func _of_class(root_node: Node, cls: String) -> Array:
	var out: Array = []
	var stack: Array = [root_node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or n.is_queued_for_deletion():
			continue
		if n.is_class(cls):
			out.append(n)
		for c in n.get_children():
			stack.append(c)
	return out


func _labels(n: Node) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is Label:
			out.append(String((c as Label).text))
		elif c is Container:
			out.append_array(_labels(c))
	return out


func _tiles(b: Node) -> Array:
	var box = b.get("action_box")
	if box == null:
		return []
	return (box as Node).get_children().filter(func(c): return c is Button and not c.is_queued_for_deletion())


func _tray_top(b: Node) -> float:
	var t = _call(b, "_tray_top")
	return float(t) if t != null else -1.0


# ── §1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s1_cards(b: Node) -> void:
	print("\n§1 — the cards in view")
	var h = b.get("current_hero")
	var ui: Node = b.get("ui")
	ok(_of_class(ui, "PopupPanel").is_empty(), "§1: the fight's interface still holds a list to open (a PopupPanel)")
	var tiles := _tiles(b)
	var entries: Array = b.get("_menu_entries")
	var basic = h.abilities[0]
	ok(tiles.size() >= 3 and String(tiles[0].get_meta("card_name", "")) == String(basic.display_name)
		and String(tiles[0].get_meta("card_text", "")) != "",
		"§1: the tray's first tile is not the basic attack's card (%d tiles)" % tiles.size())
	var cw := _num(b, "CARD_W")
	var ch := _num(b, "CARD_H")
	var names: Array = tiles.map(func(t): return String(t.get_meta("card_name", "")))
	var foot0 = tiles[0].get_meta("foot_label", null) if not tiles.is_empty() else null
	ok(foot0 is Label and String((foot0 as Label).text).begins_with("Q"), "§1: the basic attack's tile does not wear Q")
	var page_end := mini(entries.size(), 1 + int(_num(b, "BAR_PAGE_ROWS"))) if entries != null else 0
	ok(names.find("Items") >= page_end and names.find("Resolve") == names.find("Items") + 1,
		"§1: Items and Resolve are not the two tiles after the page's cards, in that order — %s" % [names])
	# Every row of the page, in hotkey order, each the card its one builder gives.
	var checked := 0
	var bad: Array = []
	var page_rows := page_end
	for i in page_rows:
		if i >= tiles.size():
			bad.append("row %d has no tile" % i)
			continue
		var t: Button = tiles[i]
		var e: Dictionary = entries[i]
		checked += 1
		if not (t.tooltip_text == "" and Vector2(t.custom_minimum_size) == Vector2(cw, ch)):
			bad.append("row %d keeps a tooltip or is not CARD_W by CARD_H" % i)
		if e.has("summons"):
			if not String(t.get_meta("card_name", "")).contains("▸"):
				bad.append("row %d (the companion's call) reads %s" % [i, t.get_meta("card_name", "")])
			continue
		var ab = e["ability"]
		var built: Button = _call(b, "_ability_popup_button", [h, ab, null, i])
		if built == null or not String(t.get_meta("card_name", "")).ends_with(String(ab.display_name)) \
				or String(t.get_meta("card_text", "")) != built.tooltip_text or t.disabled != built.disabled:
			bad.append("row %d (%s)" % [i, ab.display_name])
		if built != null:
			built.free()
	print("    CHECKED %d of %d rows of the page" % [checked, page_rows])
	ok(checked >= 3 and checked == page_rows and bad.is_empty(), "§1: tiles that are not their cards — %s" % [bad])
	var foot := _num(b, "TRAY_FOOT")
	var panel: Control = b.get("action_panel")
	var r := panel.get_global_rect()
	ok(foot > 0.0 and absf(r.end.y - foot) <= 1.0 and r.position.y > 400.0 and r.position.x >= 0.0 and r.end.x <= 1280.0,
		"§1: the tray stands at %s, not with its foot at TRAY_FOOT inside the screen" % [r])
	# The plates' columns: a full row stands between them, and the tray as laid does too.
	var cols := _num(b, "CARD_COLS")
	var widest := cols * cw + (cols - 1.0) * _num(b, "CARD_GAP") + 2.0 * _num(b, "TRAY_PAD")
	var hero_edge := _num(b, "HERO_PLATE_X") + BattleUnit.PLATE_W
	var foe_edge := _num(b, "ENEMY_PLATE_X")
	ok(cols > 0.0 and 640.0 - widest / 2.0 >= hero_edge and 640.0 + widest / 2.0 <= foe_edge \
		and r.position.x >= hero_edge and r.end.x <= foe_edge,
		"§1: a full row of %d tiles (%.0f wide) or the tray %s runs under the plates (the heroes' end at %.0f, the enemies' begin at %.0f)" % [
			int(cols), widest, r, hero_edge, foe_edge])
	var n_t := tiles.size()
	var want_cols := int(ceil(float(n_t) / ceil(float(n_t) / cols))) if cols > 0.0 else -1
	var grid = b.get("action_box")
	var got_cols := (grid as GridContainer).columns if grid is GridContainer else -1
	ok(got_cols == want_cols, "§1: %d tiles lie %d to a row, want %d (the rows kept even)" % [n_t, got_cols, want_cols])
	await _s1b_detail(b, tiles)
	await _s1c_one_click(b, tiles)


func _s1b_detail(b: Node, tiles: Array) -> void:
	var detail = b.get("_card_detail")
	if tiles.size() < 3 or detail == null:
		ok(false, "§1b: no detail box to read")
		return
	var t: Button = tiles[0]
	for c in tiles:
		if String((c as Button).get_meta("card_text", "")).length() > String(t.get_meta("card_text", "")).length():
			t = c
	t.mouse_entered.emit()
	await process_frame
	var d: Control = detail
	var tr := (b.get("action_panel") as Control).get_global_rect()
	var dr := d.get_global_rect()
	var words := _labels(d)
	ok(d.visible and words.has(String(t.get_meta("card_name", ""))) and words.has(String(t.get_meta("card_text", ""))),
		"§1b: pointing at %s did not read its name and whole text in the detail box" % t.get_meta("card_name", ""))
	ok(dr.end.y <= tr.position.y and dr.position.y >= 0.0 and dr.end.x <= 1280.0 and not dr.intersects(tr),
		"§1b: the detail box %s does not stand above the tray %s inside the screen" % [dr, tr])
	# The words inside the box: the body label's height by Godot's own measure, its foot inside the box's padding.
	var body = b.get("_card_detail_body")
	if body is Label:
		var bl: Label = body
		var need := bl.get_minimum_size().y
		var pad := _num(b, "DETAIL_PAD")
		ok(bl.position.y + need <= d.size.y - pad + 2.0,
			"§1b: %s's words need %.0f px from %.0f, and the box is %.0f tall — they run past it" % [
				t.get_meta("card_name", ""), need, bl.position.y, d.size.y])
	else:
		ok(false, "§1b: the detail box holds no body label to measure")
	t.mouse_exited.emit()
	await process_frame
	ok(not d.visible, "§1b: leaving the tile left the detail box up")


func _s1c_one_click(b: Node, tiles: Array) -> void:
	var h = b.get("current_hero")
	var entries: Array = b.get("_menu_entries")
	var lit: Button = null
	var want = null
	for i in mini(tiles.size(), entries.size()):
		var e: Dictionary = entries[i]
		if i > 0 and e.has("ability") and not (tiles[i] as Button).disabled \
				and String(e["ability"].display_name) != "Called Shot":
			lit = tiles[i]
			want = e["ability"]
			break
	if lit == null:
		ok(false, "§1c: no lit card past the basic to press")
		return
	_picked.clear()
	lit.pressed.emit()
	for _i in 6:
		await process_frame
	ok(_picked.size() == 1 and _picked[0] == want, "§1c: one press on %s did not hand it to the turn" % want.display_name)
	ok(not (b.get("action_panel") as Control).visible, "§1c: the bar stayed up after a card was chosen")
	await _s3_target_line(b, want)


# ── §3 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s3_target_line(b: Node, ab) -> void:
	print("\n§3 — the target line")
	var lines := _with_meta(b.get("ui"), "target_line")
	ok(lines.size() == 1, "§3: %d target lines while %s's target is chosen" % [lines.size(), ab.display_name])
	if lines.size() == 1:
		var line: Control = lines[0]
		var texts: Array = Gate.texts(line)
		ok(texts.has("%s — %s" % [String(ab.display_name).to_upper(), TARGET_WORDS]),
			"§3: the line does not name %s and ask for a target — %s" % [ab.display_name, texts])
		var keys := _const(b, "TARGET_KEYS")
		ok(keys != "" and texts.has(keys) and keys.contains("Esc"), "§3: the line does not say its keys — %s" % [texts])
		ok(texts.has("✕ Cancel (Esc)"), "§3: the line's Cancel does not say Esc — %s" % [texts])
		var lr := line.get_global_rect()
		ok(absf(lr.end.y - _num(b, "TRAY_FOOT")) <= 1.0, "§3: the line stands at %s, not at the tray's foot" % [lr])
	_key(b, KEY_ESCAPE)
	for _i in 6:
		await process_frame
	ok(_with_meta(b.get("ui"), "target_line").is_empty() and (b.get("action_panel") as Control).visible,
		"§3: Esc did not back out of the target to the bar")


# ── §2 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _picker_node(b: Node, var_name: String) -> Control:
	var p = b.get(var_name)
	return p as Control if p != null and is_instance_valid(p) else null


func _s2_pickers(b: Node) -> void:
	print("\n§2 — one picker")
	var h = b.get("current_hero")
	b.set("resolve", 100)
	var bm = null
	for u in b.get("heroes"):
		if (u as Object).call("has_engine", "pack") or String(u.unit_name) == "Beastmaster":
			bm = u
	var called = Classes.sharpshooter_pool_ability("Called Shot")
	var openers := [["_item_picker", "_open_item_picker", []], ["_resolve_picker", "_open_resolve_picker", []],
		["_summon_picker", "_open_summon_picker", [bm if bm != null else h]], ["_called_picker", "_open_called_picker", [called]]]
	var places: Array = []
	var keys := _const(b, "PICKER_KEYS")
	var row_size := Vector2(_num(b, "PICKER_ROW_W"), _num(b, "PICKER_ROW_H"))
	for o in openers:
		_call(b, String(o[1]), o[2])
		await Gate.frames(self, 3)
		var p := _picker_node(b, String(o[0]))
		ok(p != null and p.has_meta("fight_picker"), "§2: %s is not the one picker" % o[1])
		if p == null:
			continue
		var texts: Array = _labels(p)
		ok(texts.size() >= 2 and String(texts[0]) == String(texts[0]).to_upper() and String(texts[1]) == keys and keys != "",
			"§2: %s's head is not a title in capitals over the line of keys — %s" % [o[1], texts])
		var rows: Array = []
		Gate.buttons(p, rows)
		var odd := rows.filter(func(rb): return Vector2((rb as Button).custom_minimum_size) != row_size \
			or (rb as Button).tooltip_text != "" or String((rb as Button).get_meta("card_text", "")) == "")
		ok(rows.size() >= 2 and odd.is_empty(), "§2: %s's rows are not of one size with their words in the detail box (%d of %d)" % [
			o[1], odd.size(), rows.size()])
		var r := p.get_global_rect()
		places.append([r.end.x, r.end.y])
		ok(absf(r.end.x - _num(b, "PICKER_RIGHT")) <= 1.0 and absf(r.end.y - (_tray_top(b) - _num(b, "DETAIL_GAP"))) <= 1.0,
			"§2: %s stands at %s, not at the one place" % [o[1], r])
		# Tab lights a row and reads it.
		b.call("_on_tab_pressed")
		await process_frame
		var gold := rows.filter(func(rb): return (rb as Button).modulate == Color(1.0, 0.92, 0.55))
		var d = b.get("_card_detail")
		ok(gold.size() == 1 and d != null and (d as Control).visible \
			and _labels(d).has(String(gold[0].get_meta("card_text", ""))),
			"§2: Tab in %s did not light one row and read it in the detail box" % o[1])
		if String(o[0]) == "_resolve_picker":
			var before := int(b.get("resolve"))
			_key(b, KEY_SPACE)
			for _i in 30:
				await process_frame
			ok(_picker_node(b, "_resolve_picker") == null and int(b.get("resolve")) < before,
				"§2: Space on a lit Resolve call did not pay it and shut the picker (Resolve %d → %d)" % [before, int(b.get("resolve"))])
			continue
		var by_x := String(o[0]) == "_summon_picker"
		_key(b, KEY_X if by_x else KEY_ESCAPE)
		await process_frame
		ok(_picker_node(b, String(o[0])) == null, "§2: %s did not close on %s" % [o[1], "X" if by_x else "Esc"])
		var dd = b.get("_card_detail")
		ok(dd != null and not (dd as Control).visible, "§2: %s closed on %s and left its row's words up" % [o[1], "X" if by_x else "Esc"])
	print("    CHECKED %d of 4 pickers' places: %s" % [places.size(), places])
	ok(places.size() == 4 and places.all(func(pl): return pl == places[0]), "§2: the four pickers stand at %s" % [places])
	# §2b — one open at a time, in all twelve orders.
	b.set("resolve", 100)
	b.set("resolve_used", false)
	var both: Array = []
	var orders := 0
	for o1 in openers:
		for o2 in openers:
			if o1 == o2:
				continue
			_call(b, String(o1[1]), o1[2])
			await Gate.frames(self, 2)
			_call(b, String(o2[1]), o2[2])
			await Gate.frames(self, 2)
			var open_now: Array = openers.filter(func(x): return _picker_node(b, String(x[0])) != null).map(func(x): return String(x[0]))
			orders += 1
			if open_now != [String(o2[0])]:
				both.append("%s then %s: %s" % [o1[1], o2[1], open_now])
			for x in openers:
				_call(b, String(x[1]).replace("_open_", "_close_"))
			await process_frame
	print("    CHECKED %d of 12 orders of two pickers" % orders)
	ok(orders == 12 and both.is_empty(), "§2b: a picker opened over another left it standing — %s" % [both])
	await _s2c_called_spot(b, called)
	b.set("resolve", 0)


func _s2c_called_spot(b: Node, called) -> void:
	var entries: Array = b.get("_menu_entries")
	var tiles := _tiles(b)
	var other: Button = null
	var other_ab = null
	for i in mini(tiles.size(), entries.size()):
		var e: Dictionary = entries[i]
		if i > 0 and e.has("ability") and not (tiles[i] as Button).disabled and String(e["ability"].display_name) != "Called Shot":
			other = tiles[i]
			other_ab = e["ability"]
			break
	if other == null or called == null:
		ok(false, "§2c: no lit card to press beside Called Shot's panel")
		return
	_call(b, "_open_called_picker", [called])
	await Gate.frames(self, 2)
	var stood := _picker_node(b, "_called_picker") != null
	other.pressed.emit()
	for _i in 6:
		await process_frame
	ok(stood and _picker_node(b, "_called_picker") == null and String(b.get("called_mode")) == "",
		"§2c: %s pressed with Called Shot's panel open left it standing (open before: %s) or a spot chosen ('%s') — Tab and Space would reach it, not the target" % [
			other_ab.display_name, stood, String(b.get("called_mode"))])
	_key(b, KEY_ESCAPE)
	for _i in 6:
		await process_frame
	_call(b, "_open_called_picker", [called])
	await Gate.frames(self, 2)
	_key(b, KEY_SPACE)
	for _i in 6:
		await process_frame
	var chose := String(b.get("called_mode"))
	_key(b, KEY_ESCAPE)
	for _i in 8:
		await process_frame
	ok(chose != "" and String(b.get("called_mode")) == "" and (b.get("action_panel") as Control).visible,
		"§2c: Space chose the spot '%s'; backed out to the cards, the spot reads '%s' — the next Called Shot would not ask" % [
			chose, String(b.get("called_mode"))])


# ── §4, §5 ──────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s4_menu_windows(b: Node) -> void:
	print("\n§4 — Esc closes the ☰ menu's windows")
	var shut: Array = []
	for w in [[0, "_restart_panel", "the restart question"], [1, "_settings_panel", "Settings"], [3, "_glossary", "the glossary"]]:
		b.call("_on_burger", int(w[0]))
		await Gate.frames(self, 2)
		var open = b.get(String(w[1]))
		var was_open: bool = open != null and is_instance_valid(open)
		_key(b, KEY_ESCAPE)
		await Gate.frames(self, 2)
		var still = b.get(String(w[1]))
		var closed: bool = still == null or not is_instance_valid(still) or (still as Node).is_queued_for_deletion()
		ok(was_open and closed and not bool(b.call("_modal_open")), "§4: Esc did not close %s" % w[2])
		if closed:
			shut.append(w[2])
		else:
			_call(b, "_close_menu_window")
			if String(w[1]) == "_restart_panel":
				_call(b, "_close_restart_confirm")
			if String(w[1]) == "_glossary" and open != null and is_instance_valid(open):
				(open as Node).queue_free()
			await Gate.frames(self, 2)
	var windows := 3
	if bool(b.call("_forfeit_allowed")):
		windows += 1
		b.call("_on_burger", 4)
		await Gate.frames(self, 2)
		_key(b, KEY_ESCAPE)
		await Gate.frames(self, 2)
		var f = b.get("_forfeit_panel")
		var f_shut: bool = f == null or not is_instance_valid(f) or (f as Node).is_queued_for_deletion()
		ok(f_shut, "§4: Esc did not close the forfeit")
		if f_shut:
			shut.append("the forfeit")
		if not f_shut:
			b.call("_close_forfeit_confirm")
			await Gate.frames(self, 2)
	print("    CHECKED %d of %d windows closed by Esc: %s" % [shut.size(), windows, shut])


func _s5_settings_holds_keys(b: Node) -> void:
	print("\n§5 — the fight's Settings window holds the keys")
	var ap = b.get("action_panel")
	if not (ap as Control).visible:
		ok(false, "§5: no bar to cast from")
		return
	# The premise: no window holds the keys before Settings opens — else §5 would read §4's leftover, not Settings.
	ok(not bool(b.call("_modal_open")), "§5: a window still held the keys before Settings opened")
	b.call("_on_burger", 1)
	await Gate.frames(self, 2)
	_picked.clear()
	ok(bool(b.call("_modal_open")), "§5: the fight's Settings window does not hold the keys")
	_key(b, KEY_Q)
	for _i in 4:
		await process_frame
	ok(_picked.is_empty(), "§5: under the fight's Settings window Q cast %s" % [_picked])
	_call(b, "_close_menu_window")
	await Gate.frames(self, 2)


# ── §6 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s6_the_players_files() -> void:
	print("\n§6 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§6: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
