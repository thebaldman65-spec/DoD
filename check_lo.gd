# BATCH LO — THE RUN'S FIRST SCREENS IN THE NAMEPLATE MENUS' LOOK (the designer, 12 December: *"i want the hero select, relic
# select, difficulty select, and starting core rune draft screens to be cleaner like the hero nameplates you made"*). The
# nameplate menus are LJ's hero window and picks screen; their look is `scripts/look.gd` (LN).
#
# What this gate asserts, section by section (`docs/reports/LO.md` has the working):
#
#   §1  THE DRAFT WEARS IT (`scripts/draft_screen.gd`: the hero, relic and difficulty picks): the ground; every Control laid
#       on the screen carries the look's theme; the title in the window's gold and the line under it quiet; ASSIGN RELICS in
#       the window's amber and THE ROAD in its violet. Then, pressing the screen's own buttons: two heroes, one relic and the
#       middle rung chosen — each chosen pick in the look's lit box (its gold-dark fill and a gold edge) at rest and pointed
#       at, its words in gold and nothing tinting the whole button, a chosen hero's name in gold and its portrait in its own
#       class tint, undimmed (the Mage's, whose tint is not white, among them); an unchosen hero, relic and rung in the look's
#       resting box with the look's words; Begin the Run shut, in the look's shut box and words, with no hero chosen and with
#       two, then open in gold with four; every button and label outside the relic scroller inside the screen; and with no
#       relic earned, the heading that says so in the same amber.
#   §2  THE CORE RUNE DRAFT WEARS IT (`scripts/spec_choice_screen.gd`), for each of the four heroes in turn: the ground; the
#       theme on every Control laid on the screen; the title in gold, the line under it quiet, the class passive line and the
#       kit's head in the window's amber; each rune card in the picks screen's card (its fill, its one-pixel edge, its
#       corners, its inner margin), as wide as `CARD_W`, its words' window the 412 they had before the margin (340 before feat/1080p), the three
#       cards spanning the kit's `ROW_W` from the first card's left edge to the last card's right; each rune's name in gold;
#       *Walk this path* inside its own card; every button and label outside the scrollers inside the screen.
#   §3  The tint that once washed a chosen relic or rung and the grey that once dimmed a chosen hero are gone from the
#       draft's source, and both screens wear the look from their `_ready`.
#   §4  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the screens look cleaner — the designer's eye, from
# the pictures. The words, counts and doors on both screens are held by the gates that held them before (the draft's by
# `check_id`, `check_ij`, `check_ik` and `check_ho`; the core rune draft's by `check_gq`, `check_gn`, `check_go`, `check_gs`,
# `check_jz`, `check_hl`, `test_batch_bm` and their kin).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const Look = preload("res://scripts/look.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const RELIC_IDS := ["waystone", "coin", "chalice", "emberheart", "frostsigil", "nightbloom", "packcharm", "lodestone"]
const SCRATCH_PROFILE := "user://lo_profile.json"
const SCRATCH_RELICS := "user://lo_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LO — THE RUN'S FIRST SCREENS IN THE NAMEPLATE MENUS' LOOK")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH), "§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta(RELIC_IDS)
	await _s1_the_draft()
	await _s2_the_core_rune_draft()
	_s3_the_source()
	_run.active = false
	_run.clear_save()
	change_scene_to_file("res://scenes/main_menu.tscn")
	await Gate.frames(self, 2)
	_s4_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

func _fresh_meta(relics: Array) -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Profile.set_flag("run_framing_seen")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string(JSON.stringify(relics))
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


func _remove(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


# Every Control under `n`, depth first.
func _controls(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Control and not c.is_queued_for_deletion():
			out.append(c)
		_controls(c, out)


func _label_starting(n: Node, head: String) -> Label:
	var all: Array = []
	_controls(n, all)
	for c in all:
		if c is Label and String((c as Label).text).begins_with(head):
			return c
	return null


func _button_with(n: Node, part: String) -> Button:
	var all: Array = []
	_controls(n, all)
	for c in all:
		if c is Button and String((c as Button).text).contains(part):
			return c
	return null


# A hero's button on the draft: the one whose hover is that class's blurb (the button carries no words of its own).
func _hero_button(n: Node, key: String) -> Button:
	var all: Array = []
	_controls(n, all)
	for c in all:
		if c is Button and String((c as Button).tooltip_text) == String(Classes.CLASS_BLURBS[key]):
			return c
	return null


func _same_colour(a: Color, b: Color) -> bool:
	return a.is_equal_approx(b)


# The box a control draws in: a flat box in the given fill and edge, a one-pixel border, the look's corners.
func _is_look_box(sb: StyleBox, bg: Color, edge: Color) -> bool:
	if not (sb is StyleBoxFlat):
		return false
	var f := sb as StyleBoxFlat
	return _same_colour(f.bg_color, bg) and _same_colour(f.border_color, edge) and f.border_width_left == 1 \
		and f.border_width_top == 1 and f.corner_radius_top_left == Look.CORNER and f.corner_radius_bottom_right == Look.CORNER


# A chosen pick: the lit box at rest and pointed at, gold words at rest and pointed at, and nothing tinting the button.
func _is_lit(b: Button) -> bool:
	return b != null and _is_look_box(b.get_theme_stylebox("normal"), Look.FILL_LIT, Look.GOLD) \
		and _is_look_box(b.get_theme_stylebox("hover"), Look.FILL_LIT, Look.GOLD) \
		and _same_colour(b.get_theme_color("font_color"), Look.GOLD) \
		and _same_colour(b.get_theme_color("font_hover_color"), Look.GOLD) and _same_colour(b.modulate, Color.WHITE)


# An unchosen pick: the look's resting box and words, nothing tinting it.
func _is_at_rest(b: Button) -> bool:
	return b != null and _is_look_box(b.get_theme_stylebox("normal"), Look.FILL, Look.EDGE) \
		and _same_colour(b.get_theme_color("font_color"), Look.TEXT) and _same_colour(b.modulate, Color.WHITE)


# The screen's ground: the full-screen ColorRect laid first.
func _ground(screen: Node) -> ColorRect:
	for c in screen.get_children():
		if c is ColorRect and not c.is_queued_for_deletion() and (c as ColorRect).size == Vector2(1536, 864):
			return c
	return null


# Every Control laid straight on the screen carries the look's theme (a theme passes down to its children).
func _wears(screen: Node, where: String) -> void:
	var top := 0
	var bare: Array = []
	for c in screen.get_children():
		if c is Control and not c.is_queued_for_deletion():
			top += 1
			if (c as Control).theme != Look.theme():
				bare.append("%s '%s'" % [c.get_class(), String(c.get("text")) if c.get("text") != null else ""])
	print("    %s: CHECKED %d of %d Controls laid on the screen carry the look's theme" % [where, top - bare.size(), top])
	ok(top > 0 and bare.is_empty(), "%s: Controls laid on the screen without the look's theme: %s" % [where, str(bare)])


# Every button and label outside a scroller inside the screen.
func _inside(screen: Node, where: String) -> void:
	var all: Array = []
	_controls(screen, all)
	var seen := 0
	var out: Array = []
	for c in all:
		# The kit's card lines are RichTextLabels since LQ (`Keywords.rich`, their keywords drawn): held inside the screen as the Labels were.
		if (c is Button or c is Label or c is RichTextLabel) and (c as Control).is_visible_in_tree() and not _in_scroller(c):
			seen += 1
			var r := (c as Control).get_global_rect()
			if not Rect2(0, 0, 1536, 864).encloses(r):
				out.append("%s '%s' %s" % [c.get_class(), String(c.get("text")).left(40), str(r)])
	print("    %s: CHECKED %d buttons and labels inside the screen" % [where, seen])
	ok(seen > 0 and out.is_empty(), "%s: drawn off the screen: %s" % [where, str(out)])


func _in_scroller(c: Node) -> bool:
	var p := c.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


# A constant of the screen's own script, or null where that script has none (HEAD's has no `CARD_W`), so a missing one reds
# a check rather than stopping the gate.
func _const(n: Node, name: String) -> Variant:
	return preload("res://battle_source.gd").constant_map(n.get_script()).get(name)


func _press(b: Button) -> void:
	if b != null:
		b.pressed.emit()
	await Gate.frames(self, 2)


# ── §1 — THE DRAFT ───────────────────────────────────────────────────────────

func _s1_the_draft() -> void:
	print("\n§1 — the draft (the hero, relic and difficulty picks) wears the look")
	_run.active = false
	change_scene_to_file("res://scenes/draft.tscn")
	await Gate.frames(self, 4)
	var d: Node = current_scene
	ok(Gate.scene_name(self) == "Draft", "§1: the draft is not on screen (%s)" % Gate.scene_name(self))
	if d == null:
		return
	var bg := _ground(d)
	ok(bg != null and _same_colour(bg.color, Look.GROUND), "§1: the draft's ground is not the look's (%s)" % (str(bg.color) if bg != null else "none"))
	_wears(d, "§1")
	var title := _label_starting(d, "Assemble the Untouched")
	var sub := _label_starting(d, "Select your four heroes")
	ok(title != null and _same_colour(title.get_theme_color("font_color"), Look.TITLE_GOLD), "§1: the title is not in the window's gold")
	ok(sub != null and _same_colour(sub.get_theme_color("font_color"), Look.QUIET), "§1: the line under the title is not quiet")
	var relics := _label_starting(d, "ASSIGN RELICS")
	var road := _label_starting(d, "THE ROAD")
	ok(relics != null and _same_colour(relics.get_theme_color("font_color"), Look.HEAD_AMBER), "§1: ASSIGN RELICS is not in the window's amber")
	ok(road != null and _same_colour(road.get_theme_color("font_color"), Look.HEAD_VIOLET), "§1: THE ROAD is not in the window's violet")
	var begin := _button_with(d, "Begin the Run")
	ok(begin != null and begin.disabled and _same_colour(begin.get_theme_color("font_disabled_color"), Look.TEXT_DARK)
		and _is_look_box(begin.get_theme_stylebox("disabled"), Look.FILL_DARK, Look.EDGE_DARK),
		"§1: Begin the Run, shut with no hero chosen, is not in the look's shut box and words")
	_inside(d, "§1 (nothing chosen)")
	# Two heroes, one relic and the middle rung, each through the screen's own button.
	await _press(_hero_button(current_scene, "warrior"))
	await _press(_hero_button(current_scene, "mage"))
	var coin := String(Relics.POOL["coin"]["name"])
	await _press(_button_with(current_scene, coin))
	var mid := String(_run.DIFFICULTIES[_run.DIFFICULTY_ORDER[1]]["name"])
	await _press(_button_with(current_scene, "— " + mid))
	d = current_scene
	ok(d.get("picks") == ["warrior", "mage"] and d.get("relic_picks") == ["coin"] and String(d.get("difficulty")) == String(_run.DIFFICULTY_ORDER[1]),
		"§1: the presses did not choose what they press (%s, %s, %s)" % [str(d.get("picks")), str(d.get("relic_picks")), str(d.get("difficulty"))])
	var lit := 0
	var rest := 0
	for key in ["warrior", "mage"]:
		var hb := _hero_button(d, key)
		ok(_is_lit(hb), "§1: the chosen %s is not in the look's lit box with gold words, untinted" % key)
		lit += 1 if _is_lit(hb) else 0
		var nm := _label_starting(d, String(key).capitalize() + "   ")
		ok(nm != null and _same_colour(nm.get_theme_color("font_color"), Look.GOLD), "§1: the chosen %s's name is not in gold" % key)
	# Each chosen hero's portrait in its own class tint, undimmed: the Warrior's tint is white, so the Mage's is the one that
	# tells its own tint from none.
	var tints := 0
	var all: Array = []
	_controls(d, all)
	for key in ["warrior", "mage"]:
		for c in all:
			if c is TextureRect and (c as TextureRect).position == _hero_button(d, key).position + Vector2(30, 8):
				ok(_same_colour((c as TextureRect).modulate, _const(d, "CLASS_TINTS")[key]), "§1: the chosen %s's portrait is not in its own tint, undimmed (%s)" % [key, str((c as TextureRect).modulate)])
				tints += 1
	ok(tints == 2, "§1: the chosen heroes' two portraits were not found (%d)" % tints)
	for key in ["cleric", "hunter"]:
		var hb2 := _hero_button(d, key)
		ok(_is_at_rest(hb2), "§1: the unchosen %s is not in the look's resting box" % key)
		rest += 1 if _is_at_rest(hb2) else 0
		var nm2 := _label_starting(d, String(key).capitalize())
		ok(nm2 != null and _same_colour(nm2.get_theme_color("font_color"), Look.TEXT), "§1: the unchosen %s's name is not in the look's words" % key)
	var rb := _button_with(d, coin)
	ok(rb != null and String(rb.text).begins_with("[ON]") and _is_lit(rb), "§1: the chosen relic is not in the look's lit box with gold words, untinted")
	lit += 1 if rb != null and _is_lit(rb) else 0
	var other := _button_with(d, String(Relics.POOL["waystone"]["name"]))
	ok(_is_at_rest(other), "§1: an unchosen relic is not in the look's resting box")
	rest += 1 if _is_at_rest(other) else 0
	var db := _button_with(d, "— " + mid)
	ok(db != null and String(db.text).begins_with("[*]") and _is_lit(db), "§1: the chosen rung is not in the look's lit box with gold words, untinted")
	lit += 1 if db != null and _is_lit(db) else 0
	var first := _button_with(d, "— " + String(_run.DIFFICULTIES[_run.DIFFICULTY_ORDER[0]]["name"]))
	ok(_is_at_rest(first), "§1: an unchosen rung is not in the look's resting box")
	rest += 1 if _is_at_rest(first) else 0
	print("    §1: %d of 4 chosen picks lit (two heroes, a relic, a rung); %d of 4 unchosen at rest" % [lit, rest])
	begin = _button_with(d, "Begin the Run")
	ok(begin != null and begin.disabled and _same_colour(begin.get_theme_color("font_disabled_color"), Look.TEXT_DARK)
		and _is_look_box(begin.get_theme_stylebox("disabled"), Look.FILL_DARK, Look.EDGE_DARK),
		"§1: Begin the Run, shut with two heroes chosen, is not in the look's shut box and words")
	_inside(d, "§1 (two heroes, a relic, a rung)")
	await _press(_hero_button(d, "cleric"))
	await _press(_hero_button(current_scene, "hunter"))
	begin = _button_with(current_scene, "Begin the Run")
	ok(begin != null and not begin.disabled and _same_colour(begin.get_theme_color("font_color"), Look.GOLD)
		and _same_colour(begin.get_theme_color("font_hover_color"), Look.GOLD),
		"§1: Begin the Run, open with four heroes, is not in gold")
	# No relic earned: the heading says so, in the same amber.
	_fresh_meta([])
	change_scene_to_file("res://scenes/draft.tscn")
	await Gate.frames(self, 4)
	var none := _label_starting(current_scene, "RELICS - none earned yet")
	ok(none != null and _same_colour(none.get_theme_color("font_color"), Look.HEAD_AMBER), "§1: with no relic earned, the heading is not in the window's amber")
	_fresh_meta(RELIC_IDS)


# ── §2 — THE CORE RUNE DRAFT ─────────────────────────────────────────────────

func _s2_the_core_rune_draft() -> void:
	print("\n§2 — the core rune draft wears the look, for each hero")
	_run.sim_run = false
	_run.new_run(SEATS, [], "wanderer")
	change_scene_to_file("res://scenes/spec_choice.tscn")
	await Gate.frames(self, 4)
	ok(Gate.scene_name(self) == "SpecChoice", "§2: the core rune draft is not on screen (%s)" % Gate.scene_name(self))
	var cards_seen := 0
	var notes := 0
	for i in SEATS.size():
		for j in i:
			_run.party[j]["awakened"] = true
		var s: Node = current_scene
		if s == null:
			return
		s.call("_draw_screen")
		await Gate.frames(self, 3)
		var who := String(SEATS[i]).capitalize()
		var w := "§2 (%s)" % who
		var bg := _ground(s)
		ok(bg != null and _same_colour(bg.color, Look.GROUND), "%s: the ground is not the look's" % w)
		_wears(s, w)
		var title := _label_starting(s, "The %s Awakens" % who)
		ok(title != null and _same_colour(title.get_theme_color("font_color"), Look.TITLE_GOLD), "%s: the title is not in the window's gold" % w)
		var sub := _label_starting(s, "Take one of three core runes")
		ok(sub != null and _same_colour(sub.get_theme_color("font_color"), Look.QUIET), "%s: the line under the title is not quiet" % w)
		var passive := _label_starting(s, "Class Passive — ")
		ok(passive != null and _same_colour(passive.get_theme_color("font_color"), Look.HEAD_AMBER), "%s: the class passive line is not in the window's amber" % w)
		var head := _label_starting(s, "With no core rune, the %s" % who)
		ok(head != null and _same_colour(head.get_theme_color("font_color"), Look.HEAD_AMBER), "%s: the kit's head is not in the window's amber" % w)
		# The kit's note stands only when a dealt rune moves the kit's figures, which the deal decides: one check either way, so
		# the count never moves with the dice.
		var note := _label_starting(s, "Figures are for the %s" % who)
		ok(note == null or _same_colour(note.get_theme_color("font_color"), Look.QUIET), "%s: the kit's note is not quiet" % w)
		notes += 1 if note != null else 0
		var all: Array = []
		_controls(s, all)
		var panels: Array = []
		for c in all:
			if c is PanelContainer:
				panels.append(c)
		ok(panels.size() == 3, "%s: %d rune cards on screen, not three" % [w, panels.size()])
		# The span is read off the cards themselves — the first card's left edge to the last card's right — never off the row
		# that holds them, which the column stretches to the kit's width whatever the cards add up to.
		var row_w: Variant = _const(s, "ROW_W")
		var card_w: Variant = _const(s, "CARD_W")
		var span := -1.0
		if not panels.is_empty():
			var r0: Rect2 = (panels[0] as Control).get_global_rect()
			var r2: Rect2 = (panels[panels.size() - 1] as Control).get_global_rect()
			span = r2.end.x - r0.position.x
		ok(row_w != null and is_equal_approx(span, float(row_w)),
			"%s: the three cards span %s from the first card's left edge to the last card's right, not the kit's ROW_W %s" % [w, str(span), str(row_w)])
		for p in panels:
			var pc := p as PanelContainer
			var sb := pc.get_theme_stylebox("panel")
			ok(_is_look_box(sb, Look.CARD, Look.CARD_EDGE) and is_equal_approx(sb.content_margin_left, Look.CARD_PAD)
				and is_equal_approx(sb.content_margin_right, Look.CARD_PAD) and is_equal_approx(sb.content_margin_top, Look.CARD_PAD_V)
				and is_equal_approx(sb.content_margin_bottom, Look.CARD_PAD_V),
				"%s: a rune card is not in the picks screen's card with its inner margin" % w)
			ok(card_w != null and is_equal_approx(pc.size.x, float(card_w)) and int(card_w) == 412 + 2 * Look.CARD_PAD,
				"%s: a rune card is %s wide, not CARD_W (412 and the margin at each side)" % [w, str(pc.size.x)])
			var inner: Array = []
			_controls(pc, inner)
			var name_ok := false
			var scroll_ok := false
			var walk_ok := false
			for c in inner:
				if c is Label and not _in_scroller(c) and (c as Label).get_theme_font("font") == _const(s, "NAME_FONT"):
					name_ok = _same_colour((c as Label).get_theme_color("font_color"), Look.TITLE_GOLD)
				elif c is ScrollContainer:
					scroll_ok = is_equal_approx((c as Control).size.x, 412.0)
				elif c is Button and String((c as Button).text) == "Walk this path":
					walk_ok = pc.get_global_rect().encloses((c as Control).get_global_rect())
			ok(name_ok, "%s: a rune's name is not in gold" % w)
			ok(scroll_ok, "%s: a rune card's words' window is not the 412 it was before the margin" % w)
			ok(walk_ok, "%s: a card's Walk this path is not inside its card" % w)
			cards_seen += 1
		_inside(s, w)
	print("    §2: CHECKED %d rune cards across %d heroes; the kit's note stood for %d of them (the deal decides)" % [cards_seen, SEATS.size(), notes])


# ── §3 — THE SOURCE ──────────────────────────────────────────────────────────

func _s3_the_source() -> void:
	print("\n§3 — the source: no tint on a chosen pick, both screens wear the look from their _ready")
	ok(not preload("res://battle_source.gd").get_file_as_string("res://scripts/draft_screen.gd").contains("modulate = Color(1.0, 0.9, 0.5)"),
		"§3: the draft still washes a chosen pick in a tint")
	ok(not preload("res://battle_source.gd").get_file_as_string("res://scripts/draft_screen.gd").contains("modulate = Color(0.45, 0.45, 0.45)"),
		"§3: the draft still greys a chosen hero")
	ok(preload("res://battle_source.gd").get_file_as_string("res://scripts/draft_screen.gd").contains("func _ready() -> void:\n\tLook.wear(self)"),
		"§3: the draft does not wear the look from its _ready")
	ok(preload("res://battle_source.gd").get_file_as_string("res://scripts/spec_choice_screen.gd").contains("func _ready() -> void:\n\tLook.wear(self)"),
		"§3: the core rune draft does not wear the look from its _ready")


# ── §4 — THE PLAYER'S FILES ──────────────────────────────────────────────────

func _s4_the_players_files() -> void:
	print("\n§4 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§4: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
