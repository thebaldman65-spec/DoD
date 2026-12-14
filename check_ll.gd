# BATCH LL — IN A FIGHT, AS LM LEFT IT: THE BAR AND ITS LISTS, A TARGET LINE, ONE CANCEL KEY, ONE LOOK. LL (the designer's
# *Start LL*, 11 December — the second batch the word "these menus are perfect. lets clean up the rest of the menus in the game
# to make them sleeker and more intuative" opened) laid the cards face up in a tray; the designer played it and asked for the
# dropdown back (*"i want the battle controls returned to how they were with the drop down menus, but keep the sleek
# appearance, it made it easier to use the hotkeys"*, 12 December), and LM rebuilt the bar and gave the fight one look.
#
# What this gate asserts, section by section (`docs/reports/LL.md` and `docs/reports/LM.md` have the working):
#
#   §1  THE BAR AND THE CARDS' LIST (LM §1): the fight's interface holds no list in a window of its own; the bar is the basic
#       attack (its card's own button, wearing Q, its words in the detail box), *Abilities ▾*, Items and Resolve, in that
#       order, every button BAR_BTN_H tall and taking no focus, its foot at BAR_FOOT between the plates' columns. The cards'
#       list is built with the bar under *Abilities ▾*, shut; its rows are every row of the page in hotkey order, each the very
#       button the card's one builder gives (its key, its price, its gate lines, its lit state), at the list's row size, no
#       tooltip; the companion's row says *Space picks* (LM §4). *Abilities ▾* opens the list straight up from itself, its head
#       ABILITIES over its keys, the button lit; a second press shuts it; Tab opens and shuts it, as before LL; Esc shuts
#       it and casts nothing.
#   §1b THE DETAIL BOX: pointing at the row with the longest words shows its name and its whole text beside or above the
#       open list, above the bar, inside the screen, the words inside the box by Godot's own measure of the label (LL's reader's M4);
#       leaving it hides the box; with the list shut, pointing at the bar's worded button farthest from where a centred box
#       falls (the basic stands 1 px from it) shows its words above the bar at that button (the fresh reader's M9: read with
#       the list open, the box stood beside it, and that place went unread).
#   §1c ONE CLICK: a press on a lit card's row hands that card to the turn — the bar and the list hide and a target is asked for.
#   §1d A KEY CASTS WITH THE LIST OPEN: the card's hotkey hands it to the turn and shuts the list.
#   §2  THE PICKERS, EACH ON ITS BUTTON (LM §1; one place for the four in LL): Items opens over Items, Resolve over Resolve, a
#       companion's call and Called Shot's spot over *Abilities ▾* — each straight up from its button — in the one shape (a title
#       in capitals, the one line of keys, rows of one size with their words in the detail box and no tooltip); Tab lights a row
#       and reads it in the detail box; Esc closes it, and X still does, the row's words leaving with it (LL's reader's M3);
#       Space picks a Resolve call (paid, the picker shut).
#   §2b ONE AT A TIME: each list's door shuts the other four — the four pickers and the cards' list, twenty orders (LL's
#       reader's M2: two stood on one place and the keys reached the one underneath).
#   §2c CALLED SHOT's SPOT: a card pressed while its panel stands shuts it, no spot chosen; a spot chosen with Space and then
#       backed out of is forgotten, so the next Called Shot asks again (LL's reader's H1).
#   §3  THE TARGET LINE: while a card's target is chosen, a line at the bar's foot names the card in capitals and *CHOOSE A
#       TARGET*, says the keys, and its Cancel says Esc; Esc backs out to the bar.
#   §4  ESC CLOSES THE ☰ MENU's WINDOWS: the restart question, Settings and the glossary (and the forfeit where a fight
#       allows one) each close on Esc, and then no window holds the keys; the count says how many it read.
#   §5  THE FIGHT's SETTINGS WINDOW HOLDS THE KEYS (FOUND AT LK item 1): under it a card's hotkey casts nothing.
#   §7  ONE LOOK (LM §3): the fight builds one theme — LJ's hero window's dark fill, one-pixel edge and corner, gold for what is
#       chosen, at Godot's own margins on buttons and panels so nothing laid out moves — and every Control laid on the fight's
#       screen holds it, the turn strip's panel takes it unstyled, every plate holds it, its own ground at the look's corner,
#       and every Control laid on the fight's own strips (the Resolve and Malice columns among them) holds it, so their
#       tooltips wear it (the close-read's first finding).
#   §6  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the fight now reads cleaner or the keys come easier
# — that is the designer's playtest; no card, price or count moved, and balance waits. A tree without LM's names reads red
# section by section rather than stopping at the first: every read asks for them through `has_method` and `get`.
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
	print("BATCH LL, AS LM LEFT IT — IN A FIGHT: THE BAR AND ITS LISTS, A TARGET LINE, ONE CANCEL KEY, ONE LOOK")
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
		_s7_one_look(b)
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
		elif c is RichTextLabel:  # a card's words since LQ (its keywords drawn), read as shown
			out.append(String((c as RichTextLabel).get_parsed_text()))
		elif c is Container:
			out.append_array(_labels(c))
	return out


func _bar(b: Node) -> Array:
	var box = b.get("action_box")
	if box == null:
		return []
	return (box as Node).get_children().filter(func(c): return c is Button and not c.is_queued_for_deletion())


func _list(b: Node) -> Control:
	var l = b.get("_ability_list")
	return l as Control if l != null and is_instance_valid(l) and not (l as Node).is_queued_for_deletion() else null


# The list's rows in order: every button of it that holds a card's words (the pager's arrows hold none).
func _rows(b: Node) -> Array:
	var l := _list(b)
	var out: Array = []
	if l == null:
		return out
	Gate.buttons(l, out, false)
	return out.filter(func(r): return String((r as Button).get_meta("card_text", "")) != "")


func _bar_top(b: Node) -> float:
	var t = _call(b, "_bar_top")
	return float(t) if t != null else -1.0


# The first lit card of the list past the basic, never Called Shot (its spot asks first): [the row, its ability, its entry].
func _lit_row(b: Node) -> Array:
	var entries: Array = b.get("_menu_entries")
	var rows := _rows(b)
	var first := 1 + int(b.get("_bar_page").get(b.get("current_hero"), 0)) * int(_num(b, "BAR_PAGE_ROWS"))
	for i in rows.size():
		var e_idx := first + i
		if e_idx >= entries.size():
			break
		var e: Dictionary = entries[e_idx]
		if e.has("ability") and not (rows[i] as Button).disabled and String(e["ability"].display_name) != "Called Shot":
			return [rows[i], e["ability"], e_idx]
	return []


# ── §1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s1_cards(b: Node) -> void:
	print("\n§1 — the bar and the cards' list")
	var h = b.get("current_hero")
	var ui: Node = b.get("ui")
	ok(_of_class(ui, "PopupPanel").is_empty(), "§1: the fight's interface holds a list in a window of its own (a PopupPanel)")
	var bar := _bar(b)
	var names: Array = bar.map(func(x): return String((x as Button).text))
	var basic = h.abilities[0]
	var ab_btn = b.get("_abilities_btn")
	var built0: Button = _call(b, "_ability_popup_button", [h, basic, null, 0])
	ok(bar.size() >= 4 and built0 != null and String(bar[0].text) == built0.text and String(bar[0].text).contains("[Q]")
		and String(bar[0].get_meta("card_text", "")) == built0.tooltip_text and (bar[0] as Button).tooltip_text == "",
		"§1: the bar's first button is not the basic attack's card, wearing Q, its words in the detail box — %s" % [names])
	if built0 != null:
		built0.free()
	ok(bar.size() >= 4 and bar[1] == ab_btn and String(names[1]) == "Abilities ▾" and String(names[2]) == "[Alt] Items"
		and String(names[3]).begins_with("Resolve"),
		"§1: the bar is not the basic attack, Abilities ▾, Items, Resolve, in that order — %s" % [names])
	var btn_h := _num(b, "BAR_BTN_H")
	var odd_btn: Array = bar.filter(func(x): return (x as Button).custom_minimum_size.y != btn_h \
		or (x as Button).focus_mode != Control.FOCUS_NONE)
	ok(btn_h > 0.0 and odd_btn.is_empty(), "§1: bar buttons not BAR_BTN_H tall or able to take focus — %s" % [
		odd_btn.map(func(x): return String((x as Button).text))])
	var foot := _num(b, "BAR_FOOT")
	var panel: Control = b.get("action_panel")
	var r := panel.get_global_rect()
	var hero_edge := _num(b, "HERO_PLATE_X") + BattleUnit.PLATE_W
	var foe_edge := _num(b, "ENEMY_PLATE_X")
	ok(foot > 0.0 and absf(r.end.y - foot) <= 1.0 and r.position.x >= hero_edge and r.end.x <= foe_edge,
		"§1: the bar stands at %s, not with its foot at BAR_FOOT between the plates (the heroes' end at %.0f, the enemies' begin at %.0f)" % [
			r, hero_edge, foe_edge])
	# The list: built with the bar, under its button, shut.
	var list := _list(b)
	ok(list != null and ab_btn is Node and (ab_btn as Node).is_ancestor_of(list) and not list.visible,
		"§1: the cards' list is not built shut under Abilities ▾")
	if list == null:
		return
	var entries: Array = b.get("_menu_entries")
	var page_end := mini(entries.size(), 1 + int(_num(b, "BAR_PAGE_ROWS")))
	var rows := _rows(b)
	var row_size := Vector2(_num(b, "PICKER_ROW_W"), _num(b, "PICKER_ROW_H"))
	var checked := 0
	var bad: Array = []
	var summons_words := ""
	for i in range(1, page_end):
		if i - 1 >= rows.size():
			bad.append("row %d has no button" % i)
			continue
		var t: Button = rows[i - 1]
		var e: Dictionary = entries[i]
		checked += 1
		if not (t.tooltip_text == "" and Vector2(t.custom_minimum_size) == row_size):
			bad.append("row %d keeps a tooltip or is not the list's row size" % i)
		var hk := String(_call(b, "_hotkey_name", [i]))
		if e.has("summons"):
			if not (String(t.text).begins_with("[%s]" % hk) and String(t.text).contains("Companion ▸")):
				bad.append("row %d (the companion's call) reads %s" % [i, t.text])
			summons_words = String(t.get_meta("card_text", ""))
			continue
		var ab = e["ability"]
		var built: Button = _call(b, "_ability_popup_button", [h, ab, null, i])
		if built == null or String(t.text) != built.text or not String(t.text).contains("[%s]" % hk) \
				or String(t.get_meta("card_text", "")) != built.tooltip_text or t.disabled != built.disabled:
			bad.append("row %d (%s)" % [i, ab.display_name])
		if built != null:
			built.free()
	print("    CHECKED %d of %d rows of the page" % [checked, page_end - 1])
	ok(checked >= 2 and checked == page_end - 1 and bad.is_empty(), "§1: rows that are not their cards — %s" % [bad])
	# BATCH LM §4 — the companion's words say Space picks, as every picker's keys do (LL's *Space summons*).
	if summons_words != "":
		ok(not summons_words.contains("Space summons") and (summons_words.contains("Space picks") or summons_words.contains("Swap")),
			"§1: the companion's row says something other than *Space picks* — %s" % summons_words.replace("\n", " "))
	else:
		print("    (no companion's row on this hero's page: its words read in §2's summon picker instead)")
	# Abilities ▾ opens the list straight up from itself, lit; a second press shuts it.
	(ab_btn as Button).pressed.emit()
	await Gate.frames(self, 3)
	var lr := list.get_global_rect()
	var bx := (ab_btn as Control).global_position.x
	var want_x := clampf(bx, _num(b, "LIST_EDGE"), 1280.0 - _num(b, "LIST_EDGE") - lr.size.x)
	print("    the list %s, its button at x %.0f, the bar's top %.0f" % [lr, bx, _bar_top(b)])
	ok(list.visible and absf(lr.end.y - (_bar_top(b) - _num(b, "LIST_GAP"))) <= 1.0 and absf(lr.position.x - want_x) <= 1.0
		and lr.position.y >= 0.0 and (ab_btn as Button).button_pressed,
		"§1: Abilities ▾ did not open the list straight up from itself, lit — %s" % [lr])
	var heads: Array = _labels(list)
	ok(heads.size() >= 2 and String(heads[0]) == "ABILITIES" and String(heads[1]) == _const(b, "LIST_KEYS") and _const(b, "LIST_KEYS") != "",
		"§1: the list's head is not ABILITIES over its line of keys — %s" % [heads])
	await _s1b_detail(b, bar)
	(ab_btn as Button).pressed.emit()
	await Gate.frames(self, 2)
	ok(not list.visible and not (ab_btn as Button).button_pressed, "§1: a second press on Abilities ▾ did not shut the list")
	# Tab opens it and shuts it, as it did before LL (LM §1: the dropdown as it was).
	_key(b, KEY_TAB)
	await Gate.frames(self, 2)
	var tab_opened := list.visible and (ab_btn as Button).button_pressed
	_key(b, KEY_TAB)
	await Gate.frames(self, 2)
	ok(tab_opened and not list.visible, "§1: Tab did not open the list and shut it again")
	# Esc shuts it, and nothing is cast.
	(ab_btn as Button).pressed.emit()
	await Gate.frames(self, 2)
	_picked.clear()
	_key(b, KEY_ESCAPE)
	await Gate.frames(self, 2)
	ok(not list.visible and _picked.is_empty() and panel.visible, "§1: Esc did not shut the list and leave the bar up")
	await _s1c_one_click(b)


func _s1b_detail(b: Node, bar: Array) -> void:
	var detail = b.get("_card_detail")
	var rows := _rows(b)
	var list := _list(b)
	if rows.size() < 2 or detail == null or list == null:
		ok(false, "§1b: no detail box to read")
		return
	var t: Button = rows[0]
	for c in rows:
		if String((c as Button).get_meta("card_text", "")).length() > String(t.get_meta("card_text", "")).length():
			t = c
	t.mouse_entered.emit()
	await process_frame
	var d: Control = detail
	var br := (b.get("action_panel") as Control).get_global_rect()
	var lr := list.get_global_rect()
	var dr := d.get_global_rect()
	var words := _labels(d)
	ok(d.visible and words.has(String(t.get_meta("card_name", ""))) and words.has(String(t.get_meta("card_text", ""))),
		"§1b: pointing at %s did not read its name and whole text in the detail box" % t.get_meta("card_name", ""))
	ok(dr.position.y >= 0.0 and dr.position.x >= 0.0 and dr.end.x <= 1280.0 and dr.end.y <= br.position.y
		and not dr.intersects(lr) and not dr.intersects(br),
		"§1b: the detail box %s does not stand beside the list %s, above the bar %s, inside the screen" % [dr, lr, br])
	var body = b.get("_card_detail_body")
	if body is Label or body is RichTextLabel:  # a RichTextLabel since LQ (its keywords drawn): its words' height is its content's
		var bl: Control = body
		var need: float = bl.get_minimum_size().y if body is Label else float((body as RichTextLabel).get_content_height())
		var pad := _num(b, "DETAIL_PAD")
		ok(bl.position.y + need <= d.size.y - pad + 2.0,
			"§1b: %s's words need %.0f px from %.0f, and the box is %.0f tall — they run past it" % [
				t.get_meta("card_name", ""), need, bl.position.y, d.size.y])
	else:
		ok(false, "§1b: the detail box holds no body label to measure")
	t.mouse_exited.emit()
	await process_frame
	ok(not d.visible, "§1b: leaving the row left the detail box up")
	# A bar button's words: above the bar, at the button — read with no list open, since while one stands the box stands
	# beside it whatever is pointed at (`_detail_spot`); the list is shut first and opened again for the caller.
	_call(b, "_close_ability_list")
	await process_frame
	# The button read is the bar's one with words standing farthest from where a box centred on the screen would: the basic
	# stood 1 px from it, and K18's centred box passed (LM). The gap is part of the check: under 8 px it could not tell.
	var mid := (1280.0 - _num(b, "DETAIL_TEXT_W") - 2.0 * _num(b, "DETAIL_PAD")) / 2.0
	var b0: Button = bar[0]
	for c in bar:
		if String((c as Button).get_meta("card_text", "")) != "" and absf((c as Control).global_position.x - mid) > absf(b0.global_position.x - mid):
			b0 = c
	b0.mouse_entered.emit()
	await process_frame
	var dr0 := d.get_global_rect()
	var want0 := clampf(b0.global_position.x, _num(b, "LIST_EDGE"), 1280.0 - _num(b, "LIST_EDGE") - dr0.size.x)
	print("    the bar's %s pointed at with no list open: the box %s, the button at x %.0f, a centred box's x %.0f" % [
		b0.text, dr0, b0.global_position.x, mid])
	ok(not list.visible and d.visible and _labels(d).has(String(b0.get_meta("card_text", "")))
		and absf(dr0.end.y - (_bar_top(b) - _num(b, "LIST_GAP"))) <= 1.0 and absf(dr0.position.x - want0) <= 1.0
		and absf(want0 - mid) >= 8.0 and not dr0.intersects(br),
		"§1b: pointing at the bar's %s (at x %.0f, a centred box's %.0f) with no list open did not read its words above the bar at the button — %s" % [
			b0.text, b0.global_position.x, mid, dr0])
	b0.mouse_exited.emit()
	await process_frame
	_call(b, "_open_ability_list")
	await Gate.frames(self, 2)


func _s1c_one_click(b: Node) -> void:
	var lit := _lit_row(b)
	if lit.is_empty():
		ok(false, "§1c: no lit card past the basic to press")
		return
	var list := _list(b)
	_call(b, "_open_ability_list")
	await Gate.frames(self, 2)
	_picked.clear()
	(lit[0] as Button).pressed.emit()
	for _i in 6:
		await process_frame
	ok(_picked.size() == 1 and _picked[0] == lit[1], "§1c: one press on %s's row did not hand it to the turn" % lit[1].display_name)
	ok(not (b.get("action_panel") as Control).visible and list != null and not list.visible,
		"§1c: the bar or the list stayed up after a card was chosen")
	await _s3_target_line(b, lit[1])
	# §1d — A KEY CASTS WITH THE LIST OPEN, AND SHUTS IT (the designer's *it made it easier to use the hotkeys*).
	var lit2 := _lit_row(b)
	var list2 := _list(b)
	if lit2.is_empty() or list2 == null:
		ok(false, "§1d: no lit card on the bar laid again")
		return
	_call(b, "_open_ability_list")
	await Gate.frames(self, 2)
	var keys: Array = b.get("ABILITY_KEYS")
	var idx: int = lit2[2]
	_picked.clear()
	if idx < keys.size():
		_key(b, keys[idx])
	for _i in 6:
		await process_frame
	ok(idx < keys.size() and _picked.size() == 1 and _picked[0] == lit2[1] and not list2.visible,
		"§1d: %s's key with the list open did not cast it and shut the list" % lit2[1].display_name)
	_key(b, KEY_ESCAPE)
	for _i in 6:
		await process_frame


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
		ok(absf(lr.end.y - _num(b, "BAR_FOOT")) <= 1.0, "§3: the line stands at %s, not at the bar's foot" % [lr])
	_key(b, KEY_ESCAPE)
	for _i in 6:
		await process_frame
	ok(_with_meta(b.get("ui"), "target_line").is_empty() and (b.get("action_panel") as Control).visible,
		"§3: Esc did not back out of the target to the bar")


# ── §2 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

func _picker_node(b: Node, var_name: String) -> Control:
	var p = b.get(var_name)
	return p as Control if p != null and is_instance_valid(p) else null


# A list stands: a picker exists; the cards' list, built with the bar, shows.
func _standing(b: Node, var_name: String) -> bool:
	var p := _picker_node(b, var_name)
	if var_name == "_ability_list":
		return p != null and p.visible
	return p != null


func _s2_pickers(b: Node) -> void:
	print("\n§2 — the pickers, each on its button")
	var h = b.get("current_hero")
	b.set("resolve", 100)
	var bm = null
	for u in b.get("heroes"):
		if (u as Object).call("has_engine", "pack") or String(u.unit_name) == "Beastmaster":
			bm = u
	var called = Classes.sharpshooter_pool_ability("Called Shot")
	var openers := [["_item_picker", "_open_item_picker", [], "_items_btn"], ["_resolve_picker", "_open_resolve_picker", [], "_resolve_btn"],
		["_summon_picker", "_open_summon_picker", [bm if bm != null else h], "_abilities_btn"],
		["_called_picker", "_open_called_picker", [called], "_abilities_btn"]]
	var places: Array = []
	var keys := _const(b, "PICKER_KEYS")
	var row_size := Vector2(_num(b, "PICKER_ROW_W"), _num(b, "PICKER_ROW_H"))
	for o in openers:
		_call(b, String(o[1]), o[2])
		await Gate.frames(self, 3)
		var p := _picker_node(b, String(o[0]))
		ok(p != null and p.has_meta("fight_picker"), "§2: %s is not in the one shape" % o[1])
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
		var anchor = b.get(String(o[3]))
		var ax: float = (anchor as Control).global_position.x if anchor is Control and is_instance_valid(anchor) else -1.0
		var want_x := clampf(ax, _num(b, "LIST_EDGE"), 1280.0 - _num(b, "LIST_EDGE") - r.size.x)
		var stands := ax >= 0.0 and absf(r.position.x - want_x) <= 1.0 and absf(r.end.y - (_bar_top(b) - _num(b, "LIST_GAP"))) <= 1.0
		if stands:
			places.append(String(o[3]))
		ok(stands, "§2: %s stands at %s, not straight up from %s (at x %.0f)" % [o[1], r, o[3], ax])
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
	print("    CHECKED %d of 4 pickers standing on their buttons: %s" % [places.size(), places])
	# §2b — one open at a time, the four pickers and the cards' list, in all twenty orders.
	b.set("resolve", 100)
	b.set("resolve_used", false)
	var lists: Array = openers + [["_ability_list", "_open_ability_list", [], "_abilities_btn"]]
	var both: Array = []
	var orders := 0
	for o1 in lists:
		for o2 in lists:
			if o1 == o2:
				continue
			_call(b, String(o1[1]), o1[2])
			await Gate.frames(self, 2)
			_call(b, String(o2[1]), o2[2])
			await Gate.frames(self, 2)
			var open_now: Array = lists.filter(func(x): return _standing(b, String(x[0]))).map(func(x): return String(x[0]))
			orders += 1
			if open_now != [String(o2[0])]:
				both.append("%s then %s: %s" % [o1[1], o2[1], open_now])
			for x in lists:
				_call(b, String(x[1]).replace("_open_", "_close_"))
			await process_frame
	print("    CHECKED %d of 20 orders of two lists" % orders)
	ok(orders == 20 and both.is_empty(), "§2b: a list opened over another left it standing — %s" % [both])
	await _s2c_called_spot(b, called)
	b.set("resolve", 0)


func _s2c_called_spot(b: Node, called) -> void:
	var lit := _lit_row(b)
	var other: Button = lit[0] if not lit.is_empty() else null
	var other_ab = lit[1] if not lit.is_empty() else null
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


# ── §7 ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────

# BATCH LM §3 — ONE LOOK FOR THE FIGHT: the theme every Control laid on the fight's screen takes, and every plate.
func _s7_one_look(b: Node) -> void:
	print("\n§7 — one look for the fight")
	var th = _call(b, "_fight_theme")
	ok(th is Theme, "§7: the fight builds no theme")
	if not (th is Theme):
		return
	var theme: Theme = th
	# Every Control laid straight on the fight's screen holds it (and so every child under it, and every tooltip they show).
	var tops: Array = (b.get("ui") as Node).get_children().filter(func(c): return c is Control and not c.is_queued_for_deletion())
	var bare: Array = tops.filter(func(c): return (c as Control).theme != theme).map(func(c): return String((c as Node).name))
	print("    CHECKED %d of %d Controls laid on the fight's screen" % [tops.size() - bare.size(), tops.size()])
	ok(tops.size() >= 5 and bare.is_empty(), "§7: Controls on the fight's screen without the look — %s" % [bare])
	# The look itself: LJ's — a dark fill, a one-pixel edge, the corner, gold for what is chosen — at Godot's own margins.
	var corner := int(_num(b, "LOOK_CORNER"))
	var normal := theme.get_stylebox("normal", "Button") as StyleBoxFlat
	var lit := theme.get_stylebox("pressed", "Button") as StyleBoxFlat
	var panel := theme.get_stylebox("panel", "PanelContainer") as StyleBoxFlat
	var tip := theme.get_stylebox("panel", "TooltipPanel") as StyleBoxFlat
	ok(normal != null and normal.corner_radius_top_left == corner and normal.border_width_left == 1
		and normal.bg_color == (b.get("LOOK_FILL") as Color) and normal.content_margin_left == 4.0 and normal.content_margin_top == 4.0,
		"§7: the look's button is not a dark fill, a one-pixel edge and the corner at Godot's margins")
	ok(lit != null and lit.border_color == (b.get("UPGRADE_GOLD") as Color), "§7: a chosen button is not edged in gold")
	ok(panel != null and panel.corner_radius_top_left == corner and panel.content_margin_left == 0.0 and panel.content_margin_top == 0.0
		and theme.get_stylebox("panel", "Panel") is StyleBoxFlat, "§7: the look's panels are not the corner at Godot's margins (0)")
	ok(tip != null and tip.corner_radius_top_left == corner, "§7: the tooltips are not in the look")
	# A panel nobody styled by hand takes it: the turn strip's.
	var strip_panel := (b.get("turn_bar") as Control).get_parent() as Control
	ok(strip_panel != null and strip_panel.get_theme_stylebox("panel") == panel, "§7: the turn strip's panel is not in the look")
	# Every plate holds the look for its hover, and its own ground is the look's: the corner, the fill, the edge.
	# (The plate's corner is read off unit.gd's constants by name, so a tree without it reads red here, not unloadable.)
	var plate_corner := int((load("res://scripts/unit.gd") as Script).get_script_constant_map().get("PLATE_CORNER", -1))
	var plates_ok := 0
	var units: Array = (b.get("heroes") as Array) + (b.get("enemies") as Array)
	for u in units:
		var bu := u as BattleUnit
		if bu._plate_panel != null and bu._plate_panel.theme == theme and bu._plate_style != null \
				and bu._plate_style.corner_radius_top_left == plate_corner and plate_corner == corner:
			plates_ok += 1
	print("    CHECKED %d of %d plates" % [plates_ok, units.size()])
	ok(units.size() >= 5 and plates_ok == units.size(), "§7: %d of %d plates hold the look" % [plates_ok, units.size()])
	# THE STRIPS (the close-read's first finding): a Control laid on a Node2D the fight lays on itself — the Resolve and Malice
	# columns, the combo row, the crest and bargain strips, the plates — holds the look too, and so its tooltip; a unit is left.
	var strip_ctls: Array = []
	for s in b.get_children():
		if s is Node2D and not (s is BattleUnit) and not s.is_queued_for_deletion():
			for c in s.get_children():
				if c is Control and not c.is_queued_for_deletion():
					strip_ctls.append(c)
	var strip_bare: Array = strip_ctls.filter(func(c): return (c as Control).theme != theme).map(func(c): return String((c as Node).name))
	var r_hover = b.get("_resolve_hover")
	var m_hover = b.get("_malice_head_hover")
	print("    CHECKED %d of %d Controls laid on the fight's strips" % [strip_ctls.size() - strip_bare.size(), strip_ctls.size()])
	ok(r_hover is Control and m_hover is Control and strip_ctls.has(r_hover) and strip_ctls.has(m_hover) and strip_bare.is_empty(),
		"§7: Controls on the fight's strips without the look — %s" % [strip_bare])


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
