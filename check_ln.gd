# BATCH LN — THE PEDDLER AND THE BLACKSMITH IN THE NAMEPLATE MENUS' LOOK (the designer, 12 December: *"make the UI on the battle
# screen, the peddler, and the blacksmith screens look sleek and clean like you did for the nameplate menus"*). The nameplate
# menus are LJ's hero window and picks screen.
#
# What this gate asserts, section by section (`docs/reports/LN.md` has the working):
#
#   §1  ONE LOOK, ONE PLACE: `scripts/look.gd` holds the look; every colour it shares with the fight equals the fight's (the
#       fight's own theme is `battle.gd`'s, which `check_ll` §7 reads), its ground is the hero window's and the picks screen's,
#       and its theme is built once — a button and a card in the shape the hero window draws (a dark fill, a one-pixel edge,
#       corners rounded), the card's inner margin its own; the look's card is the picks screen's, and its cut of a card's
#       words is the picks screen's `_pk_clip` (the corpus's first 24 cards at one, three and seven lines).
#   §2  THE PEDDLER WEARS IT: the ground; every Control laid on the screen carries the theme; the title and the gold line in
#       the window's gold; a one-pixel rule under the top band, between its buttons and the headings, taking no clicks; the
#       three headings in the window's colours; the supplies' rows with their words at the left; each rune on the counter a
#       card in the window's shape, its words in the rune's tint, Buy at the card's right at its own width; Leave in gold;
#       every button and label outside the two scrollers inside the screen.
#   §3  THE BLACKSMITH WEARS IT: the ground; every Control laid on it carries the theme; the title in gold; each commission a
#       card in the window's shape, the hero's name an amber heading and the upgrade in gold; with the corpus's longest card
#       words on all three, the longest in the middle (whose span covers Leave's), each card still holds its words inside its
#       own height, its Commission inside it, its foot above Leave's top and clear of Leave, which is in gold; a card whose words were cut reads them whole on hover, and one of the three is cut; and the
#       shortest card words that carry a line break stand as written, with no tooltip.
#   §4  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the screens look sleek — the designer's eye, from the
# pictures. The words, prices and doors on both screens are held by the gates that held them before (the Peddler's by `check_gt`,
# `check_gs`, `check_hk`, `check_lc`, `check_ld` and their kin; the Blacksmith's by `check_id`, `check_fh` and `test_batch_bk`).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const Look = preload("res://scripts/look.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const SCRATCH_PROFILE := "user://ln_profile.json"
const SCRATCH_RELICS := "user://ln_relics.json"
# The colours the look shares with the fight: its name here, and the fight's.
const SHARED := [["CORNER", "LOOK_CORNER"], ["FILL", "LOOK_FILL"], ["EDGE", "LOOK_EDGE"], ["FILL_HOVER", "LOOK_FILL_HOVER"],
	["EDGE_HOVER", "LOOK_EDGE_HOVER"], ["FILL_LIT", "LOOK_FILL_LIT"], ["FILL_DARK", "LOOK_FILL_DARK"],
	["EDGE_DARK", "LOOK_EDGE_DARK"], ["TIP", "LOOK_TIP"], ["TEXT", "LOOK_TEXT"], ["TEXT_HOVER", "LOOK_TEXT_HOVER"],
	["TEXT_DARK", "LOOK_TEXT_DARK"], ["QUIET", "LOOK_QUIET"], ["GOLD", "UPGRADE_GOLD"]]

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LN — THE PEDDLER AND THE BLACKSMITH IN THE NAMEPLATE MENUS' LOOK")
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
	_s1_one_look()
	await _s2_the_peddler()
	await _s3_the_blacksmith()
	_run.clear_save()
	change_scene_to_file("res://scenes/main_menu.tscn")
	await Gate.frames(self, 2)
	_s4_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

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


func _remove(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(ENG4[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.rune_bag = []
	_run.pending_rune_drops = []
	_run.party_runes = []
	_run.pending_item_offers = []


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


func _button_starting(n: Node, head: String) -> Button:
	var all: Array = []
	_controls(n, all)
	for c in all:
		if c is Button and String((c as Button).text).begins_with(head):
			return c
	return null


func _same_colour(a: Color, b: Color) -> bool:
	return a.is_equal_approx(b)


# The box a control draws in: a flat box in the look's fill and edge, a one-pixel border, the look's corners.
func _is_look_box(sb: StyleBox, bg: Color, edge: Color) -> bool:
	if not (sb is StyleBoxFlat):
		return false
	var f := sb as StyleBoxFlat
	return _same_colour(f.bg_color, bg) and _same_colour(f.border_color, edge) and f.border_width_left == 1 \
		and f.border_width_top == 1 and f.corner_radius_top_left == Look.CORNER and f.corner_radius_bottom_right == Look.CORNER


# The screen's ground: the full-screen ColorRect laid first.
func _ground(screen: Node) -> ColorRect:
	for c in screen.get_children():
		if c is ColorRect and not c.is_queued_for_deletion() and (c as ColorRect).size == Vector2(1280, 720):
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


# Every button and label inside the screen.
func _inside(screen: Node, where: String) -> void:
	var all: Array = []
	_controls(screen, all)
	var seen := 0
	var out: Array = []
	for c in all:
		# A commission's words are a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): held inside the screen as the Label was.
		if (c is Button or c is Label or c is RichTextLabel) and (c as Control).is_visible_in_tree() and not _in_scroller(c):
			seen += 1
			var r := (c as Control).get_global_rect()
			if not Rect2(0, 0, 1280, 720).encloses(r):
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


# ── §1 — ONE LOOK, ONE PLACE ─────────────────────────────────────────────────

func _s1_one_look() -> void:
	print("\n§1 — one look, one place: the fight's colours, the window's ground, one theme")
	var fight: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map()
	var mine: Dictionary = (Look as Script).get_script_constant_map()
	var held := 0
	for pair in SHARED:
		var a: Variant = mine.get(pair[0])
		var b: Variant = fight.get(pair[1])
		var same: bool = a != null and b != null and (_same_colour(a, b) if a is Color else a == b)
		ok(same, "§1: the look's %s (%s) is not the fight's %s (%s)" % [pair[0], str(a), pair[1], str(b)])
		if same:
			held += 1
	print("    CHECKED %d of %d colours the look shares with the fight, equal" % [held, SHARED.size()])
	var window: Dictionary = (load("res://scripts/map_screen.gd") as Script).get_script_constant_map()
	ok(window.get("HW_BACK") is Color and _same_colour(Look.GROUND, window["HW_BACK"]) and window.get("PK_BACK") is Color
		and _same_colour(Look.GROUND, window["PK_BACK"]),
		"§1: the look's ground %s is not the hero window's %s and the picks screen's %s" % [str(Look.GROUND), str(window.get("HW_BACK")), str(window.get("PK_BACK"))])
	var t: Theme = Look.theme()
	ok(t != null and t == Look.theme(), "§1: the look's theme is not built once (two calls, two themes)")
	if t == null:
		return
	var states := {"normal": [Look.FILL, Look.EDGE], "hover": [Look.FILL_HOVER, Look.EDGE_HOVER], "pressed": [Look.FILL_LIT, Look.GOLD],
		"hover_pressed": [Look.FILL_LIT, Look.GOLD], "disabled": [Look.FILL_DARK, Look.EDGE_DARK]}
	for st in states:
		var sb: StyleBox = t.get_stylebox(st, "Button")
		ok(_is_look_box(sb, states[st][0], states[st][1]) and is_equal_approx(sb.content_margin_left, 4.0),
			"§1: the theme's %s button is not the look's box (%s)" % [st, str(sb)])
	ok(_same_colour(t.get_color("font_color", "Button"), Look.TEXT) and _same_colour(t.get_color("font_disabled_color", "Button"), Look.TEXT_DARK),
		"§1: the theme's button words are not the look's")
	for kind in ["PanelContainer", "Panel"]:
		var card: StyleBox = t.get_stylebox("panel", kind)
		ok(_is_look_box(card, Look.CARD, Look.CARD_EDGE) and is_equal_approx(card.content_margin_left, float(Look.CARD_PAD))
			and is_equal_approx(card.content_margin_right, float(Look.CARD_PAD))
			and is_equal_approx(card.content_margin_top, float(Look.CARD_PAD_V))
			and is_equal_approx(card.content_margin_bottom, float(Look.CARD_PAD_V)),
			"§1: the theme's %s is not the picks screen's card with its own margin (%s)" % [kind, str(card)])
	var tip: StyleBox = t.get_stylebox("panel", "TooltipPanel")
	ok(_is_look_box(tip, Look.TIP, Look.EDGE_HOVER), "§1: the theme's tooltip is not the look's box (%s)" % str(tip))
	# The look's card is the picks screen's: its fill and edge the very colours the picks screen's card is drawn in, and the
	# picks screen's own box, given them, rounded as the look's.
	var picks: Node = (load("res://scripts/map_screen.gd") as Script).new()
	var drawn := "_pk_box(Color(0.09, 0.08, 0.11), Color(0.26, 0.24, 0.3), 1)"
	var pk_box: StyleBoxFlat = picks.call("_pk_box", Look.CARD, Look.CARD_EDGE, 1)
	# The needle is written inline, not through `drawn`, so the pin manifest binds it (positional reader A's third soft spot).
	ok(preload("res://battle_source.gd").get_file_as_string("res://scripts/map_screen.gd").contains("_pk_box(Color(0.09, 0.08, 0.11), Color(0.26, 0.24, 0.3), 1)")
		and _same_colour(Look.CARD, Color(0.09, 0.08, 0.11)) and _same_colour(Look.CARD_EDGE, Color(0.26, 0.24, 0.3))
		and _is_look_box(pk_box, Look.CARD, Look.CARD_EDGE),
		"§1: the look's card (%s, %s, corner %d) is not the picks screen's (%s)" % [str(Look.CARD), str(Look.CARD_EDGE), Look.CORNER, drawn])
	# The look's cut of a card's words is the picks screen's: the same text, width, size and lines give the same words.
	var font: Font = ThemeDB.fallback_font
	var cuts := 0
	var differ: Array = []
	for ab in Classes.ability_corpus().slice(0, 24):
		var words := Classes.resolve_values(String(ab.description))
		for lines in [1, 3, 7]:
			cuts += 1
			var a := Look.clip(font, words, 335.0, 12, lines)
			var b := String(picks.call("_pk_clip", font, words, 335.0, 12, lines))
			if a != b:
				differ.append("%s at %d lines" % [ab.display_name, lines])
	picks.free()
	print("    CHECKED %d cuts of card words: the look's and the picks screen's agree on %d" % [cuts, cuts - differ.size()])
	ok(cuts > 0 and differ.is_empty(), "§1: the look's cut of a card's words is not the picks screen's — %s" % str(differ))


# ── §2 — THE PEDDLER WEARS IT ────────────────────────────────────────────────

func _s2_the_peddler() -> void:
	print("\n§2 — the Peddler wears the look")
	_new_run()
	_run.gold = 900
	_run.decay = 30
	for id in ["health", "mana", "bomb"]:
		_run.add_item(id, 2)
	_run.save_run()
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 4)
	var shop: Node = current_scene
	ok(Gate.scene_name(self) == "Shop", "§2: the Peddler is not on screen (%s)" % Gate.scene_name(self))
	if shop == null:
		return
	var bg := _ground(shop)
	ok(bg != null and _same_colour(bg.color, Look.GROUND), "§2: the Peddler's ground is not the look's (%s)" % (str(bg.color) if bg != null else "none"))
	_wears(shop, "§2")
	var title := _label_starting(shop, "The Wandering Peddler")
	var gold := _label_starting(shop, "Gold: ")
	ok(title != null and _same_colour(title.get_theme_color("font_color"), Look.TITLE_GOLD)
		and gold != null and _same_colour(gold.get_theme_color("font_color"), Look.TITLE_GOLD),
		"§2: the title and the gold line are not in the window's gold")
	# The rule under the top band: one pixel high, between the band's buttons and the headings, taking no clicks.
	var rule: ColorRect = null
	for c in shop.get_children():
		if c is ColorRect and not c.is_queued_for_deletion() and is_equal_approx((c as ColorRect).size.y, 1.0):
			rule = c
	var treat := _button_starting(shop, "Treat a Wound")
	var ward := _button_starting(shop, "Ward the Road")
	var heads := {"SUPPLIES": Look.HEAD_AMBER, "RUNES": Look.HEAD_GREEN, "SELL A RUNE NOBODY WEARS": Look.HEAD_VIOLET}
	var top_head := 720.0
	for h in heads:
		var hl := _label_starting(shop, String(h))
		ok(hl != null and _same_colour(hl.get_theme_color("font_color"), heads[h]),
			"§2: the heading '%s' is not in the window's colour %s" % [h, str(heads[h])])
		if hl != null:
			top_head = minf(top_head, hl.global_position.y)
	ok(rule != null and treat != null and ward != null, "§2: no rule under the top band (%s), or no Treat a Wound / Ward the Road" % str(rule))
	if rule != null and treat != null and ward != null:
		var ry := rule.global_position.y
		print("    the rule at y %d, %d px wide; the band's buttons end at %d and %d, the first heading stands at %d" % [
			int(ry), int(rule.size.x), int(treat.get_global_rect().end.y), int(ward.get_global_rect().end.y), int(top_head)])
		ok(_same_colour(rule.color, Look.RULE) and rule.mouse_filter == Control.MOUSE_FILTER_IGNORE
			and ry >= treat.get_global_rect().end.y and ry >= ward.get_global_rect().end.y and ry + 1.0 <= top_head
			and rule.size.x >= ward.get_global_rect().end.x - treat.global_position.x,
			"§2: the rule (y %d, %d wide) is not a quiet pixel line across the band, between its buttons and the headings" % [int(ry), int(rule.size.x)])
	# The supplies: one row a kind, words at the left, in the look's box.
	var rows := 0
	var off: Array = []
	for id in _run.ITEM_IDS:
		var b := _button_starting(shop, String(_run.ITEM_INFO[id][0]) + " — ")
		if b == null:
			off.append("%s: no row" % id)
			continue
		rows += 1
		if b.alignment != HORIZONTAL_ALIGNMENT_LEFT:
			off.append("%s: words not at the left" % id)
		var sb: StyleBox = b.get_theme_stylebox("disabled" if b.disabled else "normal")
		if not _is_look_box(sb, Look.FILL_DARK if b.disabled else Look.FILL, Look.EDGE_DARK if b.disabled else Look.EDGE):
			off.append("%s: not the look's box" % id)
	print("    CHECKED %d of %d supplies' rows in the look, words at the left" % [rows - off.size(), _run.ITEM_IDS.size()])
	ok(rows == _run.ITEM_IDS.size() and off.is_empty(), "§2: supplies' rows out of the look: %s" % str(off))
	# The runes on the counter: each a card in the window's shape, its words in the tint, Buy at the card's right.
	var offers: Array = shop.get("offers")
	var cards: Array = []
	var all: Array = []
	_controls(shop, all)
	for c in all:
		if c is PanelContainer and _button_starting(c, "Buy — ") != null:
			cards.append(c)
	var bad: Array = []
	for card in cards:
		var pc := card as PanelContainer
		var sb: StyleBox = pc.get_theme_stylebox("panel")
		if not _is_look_box(sb, Look.CARD, Look.CARD_EDGE):
			bad.append("a card not in the window's shape")
		var buy := _button_starting(pc, "Buy — ")
		var words: Control = null
		for c in pc.find_children("*", "Label", true, false):
			if String((c as Label).text).contains("(for "):
				words = c
		# The rune's words are a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): found as the Label was, read as
		# shown, its tint the rich label's `default_color` where a Label's is `font_color`.
		for c in pc.find_children("*", "RichTextLabel", true, false):
			if String((c as RichTextLabel).get_parsed_text()).contains("(for "):
				words = c
		if words == null or not _same_colour(words.get_theme_color("default_color" if words is RichTextLabel else "font_color"), Runes.RUNE_TINT):
			bad.append("its words not in the rune's tint")
		var inner_right := pc.get_global_rect().end.x - float(Look.CARD_PAD)
		var br := buy.get_global_rect()
		if absf(br.end.x - inner_right) > 1.0 or br.size.x > pc.get_global_rect().size.x / 2.0:
			bad.append("Buy at %s, not at the card's right (%d) at its own width" % [str(br), int(inner_right)])
	print("    CHECKED %d of %d rune cards on the counter in the window's shape, Buy at the right" % [cards.size() - bad.size(), offers.size()])
	ok(cards.size() == offers.size() and cards.size() > 0 and bad.is_empty(), "§2: %d cards for %d offers — %s" % [cards.size(), offers.size(), str(bad)])
	var leave := _button_starting(shop, "Leave the Shop")
	ok(leave != null and _same_colour(leave.get_theme_color("font_color"), Look.GOLD), "§2: Leave is not in gold")
	_inside(shop, "§2")


# ── §3 — THE BLACKSMITH WEARS IT ─────────────────────────────────────────────

func _s3_the_blacksmith() -> void:
	print("\n§3 — the Blacksmith wears the look")
	_new_run()
	_run.gold = 900
	_run.save_run()
	change_scene_to_file("res://scenes/blacksmith.tscn")
	await Gate.frames(self, 4)
	var smith: Node = current_scene
	ok(Gate.scene_name(self) == "Blacksmith", "§3: the Blacksmith is not on screen (%s)" % Gate.scene_name(self))
	if smith == null:
		return
	# The corpus's three longest card words, each with the upgrade whose words are longest among those that fit it, on three heroes.
	var longest: Array = []
	for ab in Classes.ability_corpus():
		if ab == null or Classes.pool_ability(String(ab.display_name)) == null:
			continue
		longest.append([Classes.resolve_values(ab.description).length(), String(ab.display_name)])
	longest.sort_custom(func(x, y): return int(x[0]) > int(y[0]))
	var deal: Array = []
	for k in mini(3, longest.size()):
		var name := String(longest[k][1])
		var ab: Ability = Classes.pool_ability(name)
		var best := ""
		for uid in _run.ABILITY_UPGRADES:
			var u := String(uid)
			if not bool(_run.upgrade_fits(u, ab)):
				continue
			if best == "" or String(_run.upgrade_desc(u)).length() > String(_run.upgrade_desc(best)).length():
				best = u
		deal.append({"member_idx": k, "id": best, "ability": name})
	# The longest in the middle: the middle commission's span covers Leave's (x 455-820 against 520-760), so a card stretched
	# there runs under Leave itself, where one stretched at either side ends below Leave's top beside it.
	if deal.size() == 3:
		deal = [deal[1], deal[0], deal[2]]
	print("    dealt the longest card words, the longest in the middle: %s" % str(deal.map(func(d): return "%s %s" % [d["ability"], d["id"]])))
	ok(deal.size() == 3 and not deal.any(func(d): return String(d["id"]) == ""), "§3: three of the corpus's longest cards with a fitting upgrade were not found (%s)" % str(deal))
	smith.set("offer", deal)
	smith.call("_draw_screen")
	await Gate.frames(self, 3)
	var bg := _ground(smith)
	ok(bg != null and _same_colour(bg.color, Look.GROUND), "§3: the Blacksmith's ground is not the look's")
	_wears(smith, "§3")
	var title := _label_starting(smith, "The Blacksmith")
	ok(title != null and _same_colour(title.get_theme_color("font_color"), Look.TITLE_GOLD), "§3: the title is not in the window's gold")
	var leave := _button_starting(smith, "Leave the forge")
	ok(leave != null and _same_colour(leave.get_theme_color("font_color"), Look.GOLD), "§3: Leave is not in gold")
	var cards: Array = []
	for c in smith.get_children():
		if c is PanelContainer and not c.is_queued_for_deletion():
			cards.append(c)
	var bad: Array = []
	var cut_cards := 0
	for card in cards:
		var pc := card as PanelContainer
		if not _is_look_box(pc.get_theme_stylebox("panel"), Look.CARD, Look.CARD_EDGE):
			bad.append("a card not in the window's shape")
		var labels: Array = pc.find_children("*", "Label", true, false)
		var hero: Label = labels[0] if labels.size() > 0 else null
		var up: Label = null
		for l in labels:
			if String((l as Label).text).begins_with("↑ "):
				up = l
		# A card's own words cut to its lines read whole in its tooltip.
		var whole := ""
		for d in deal:
			for l in labels:
				if String((l as Label).text) == "on %s" % String(d["ability"]):
					whole = Classes.resolve_values(Classes.pool_ability(String(d["ability"])).description)
		var cut := false
		for l in labels:
			if String((l as Label).text).ends_with("…"):
				cut = true
		# The card's words are a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn), which the Label walk above does not
		# find: read as shown, as the Label's text was.
		for l in pc.find_children("*", "RichTextLabel", true, false):
			if String((l as RichTextLabel).get_parsed_text()).ends_with("…"):
				cut = true
		if cut and pc.tooltip_text != whole:
			bad.append("a card's words cut, and its tooltip not the whole")
		if cut:
			cut_cards += 1
		if hero == null or not _same_colour(hero.get_theme_color("font_color"), Look.HEAD_AMBER):
			bad.append("the hero's name not an amber heading")
		if up == null or not _same_colour(up.get_theme_color("font_color"), Look.GOLD):
			bad.append("the upgrade not in gold")
		var r := pc.get_global_rect()
		# What its words need: the stack inside it and the card's own margins, never the card's fixed height (which a combined
		# minimum would return whatever the words).
		var csb: StyleBox = pc.get_theme_stylebox("panel")
		var need := (pc.get_child(0) as Control).get_combined_minimum_size().y + csb.content_margin_top + csb.content_margin_bottom
		var buy := _button_starting(pc, "Commission")
		print("    a card %s: its words need %d px of its %d; Commission %s; Leave's top %d" % [str(r), int(need),
			int(pc.custom_minimum_size.y), str(buy.get_global_rect()) if buy != null else "none", int(leave.global_position.y) if leave != null else -1])
		if need > pc.custom_minimum_size.y + 0.5:
			bad.append("a card's words need %d px of its %d" % [int(need), int(pc.custom_minimum_size.y)])
		if buy == null or not r.encloses(buy.get_global_rect()):
			bad.append("Commission outside its card")
		if leave != null and r.end.y > leave.global_position.y:
			bad.append("a card's foot below Leave's top (%d > %d)" % [int(r.end.y), int(leave.global_position.y)])
		if leave != null and r.intersects(leave.get_global_rect()):
			bad.append("a card runs under Leave (%s against %s)" % [str(r), str(leave.get_global_rect())])
	print("    CHECKED %d of %d commission cards in the window's shape, holding their words, above Leave; %d cut, whole on hover" % [
		cards.size() - bad.size(), deal.size(), cut_cards])
	ok(cut_cards > 0, "§3: none of the corpus's longest card words was cut — the cut went unread")
	ok(cards.size() == deal.size() and bad.is_empty(), "§3: %d cards for %d commissions — %s" % [cards.size(), deal.size(), str(bad)])
	_inside(smith, "§3")
	# Words that fit stand as written: the corpus's three shortest card words that carry a line break, each with an upgrade that
	# fits it, keep their break and no tooltip (the cut lays a text as one paragraph, so a card that fits never meets it).
	var broken: Array = []
	for ab in Classes.ability_corpus():
		if ab == null or Classes.pool_ability(String(ab.display_name)) == null:
			continue
		var words := Classes.resolve_values(ab.description)
		if words.contains("\n"):
			broken.append([words.length(), String(ab.display_name)])
	broken.sort_custom(func(x, y): return int(x[0]) < int(y[0]))
	var plain: Array = []
	for k in mini(3, broken.size()):
		var ab2: Ability = Classes.pool_ability(String(broken[k][1]))
		for uid in _run.ABILITY_UPGRADES:
			if bool(_run.upgrade_fits(String(uid), ab2)):
				plain.append({"member_idx": k, "id": String(uid), "ability": String(broken[k][1])})
				break
	print("    dealt the shortest card words with a line break: %s" % str(plain.map(func(d): return "%s %s" % [d["ability"], d["id"]])))
	ok(plain.size() > 0, "§3: no card's words with a line break and a fitting upgrade were found — the uncut card went unread")
	smith.set("offer", plain)
	smith.call("_draw_screen")
	await Gate.frames(self, 3)
	var kept: Array = []
	for c in smith.get_children():
		if not (c is PanelContainer) or c.is_queued_for_deletion():
			continue
		var pc2 := c as PanelContainer
		var ls: Array = pc2.find_children("*", "Label", true, false)
		for d in plain:
			var whole2 := Classes.resolve_values(Classes.pool_ability(String(d["ability"])).description)
			if ls.any(func(l): return String((l as Label).text) == "on %s" % String(d["ability"])):
				# The card's words are a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): read as shown, as the Label's text was.
				var stands := ls.any(func(l): return String((l as Label).text) == whole2) \
					or pc2.find_children("*", "RichTextLabel", true, false).any(func(l): return String((l as RichTextLabel).get_parsed_text()) == whole2)
				kept.append("%s: %s, tooltip %s" % [d["ability"], "as written" if stands else "changed", "none" if pc2.tooltip_text == "" else "set"])
	print("    CHECKED %s" % str(kept))
	ok(kept.size() == plain.size() and kept.all(func(k): return String(k).ends_with("as written, tooltip none")),
		"§3: a card's words that fit did not stand as written with no tooltip — %s" % str(kept))


# ── §4 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s4_the_players_files() -> void:
	print("\n§4 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§4: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
