extends RefCounted
# BATCH LN §1 — THE LOOK OF A SCREEN OF ITS OWN, IN ONE PLACE (the designer: *"make the UI on the battle screen, the peddler, and
# the blacksmith screens look sleek and clean like you did for the nameplate menus"*). The nameplate menus are LJ's hero window and
# picks screen: an opaque dark ground, a card with a dark fill, a one-pixel edge and corners rounded `CORNER`, gold for the title
# and for what is chosen, headings in capitals in the window's colours. A screen reads it by `preload` (it names no autoload, so
# a `--script` gate can compile it, and it needs no global class). The fight wears the same colours through its own theme
# (`battle.gd`'s `LOOK_*` and `_fight_theme`, which `check_ll` §7 reads live); `check_ln` holds every colour here that the fight
# also names equal to the fight's, so the two cannot drift.

const CORNER := 6
# THE SCREEN (feat/1080p). The window is 1920 x 1080 and every screen is laid out in UI units, Godot's stretch scale 1.25
# (`project.godot`'s `window/stretch/scale`) drawing each unit as 1.25 px: text, panels, buttons and icons a quarter larger
# than at 1280 x 720, so they read at 1080. A screen of UI units is `SCREEN_W` x `SCREEN_H`.
const UI_SCALE := 1.25
const SCREEN_W := 1536.0
const SCREEN_H := 864.0
const SCREEN := Vector2(SCREEN_W, SCREEN_H)
# A pixel-art body keeps its 2x on screen: it is drawn at its own scale times `SPRITE_FIT`, which undoes the stretch scale
# (2.0 x 0.8 x 1.25 = 2.0 px a pixel), so the field gains room around the bodies while the UI grows.
const SPRITE_FIT := 1.0 / UI_SCALE
# The ground behind a whole screen: the hero window's and the picks screen's (`map_screen.gd`'s `HW_BACK`).
const GROUND := Color(0.05, 0.045, 0.065, 1.0)
# A card: the picks screen's panel, with an inner margin so its words stand clear of its edge — `CARD_PAD` at the sides,
# `CARD_PAD_V` above and below.
const CARD := Color(0.09, 0.08, 0.11)
const CARD_EDGE := Color(0.26, 0.24, 0.3)
const CARD_PAD := 8
const CARD_PAD_V := 6
# A button, at rest, pointed at, chosen and shut — the fight's.
const FILL := Color(0.11, 0.10, 0.13, 0.96)
const EDGE := Color(0.30, 0.28, 0.35)
const FILL_HOVER := Color(0.14, 0.13, 0.17, 0.97)
const EDGE_HOVER := Color(0.52, 0.49, 0.58)
const FILL_LIT := Color(0.17, 0.15, 0.09, 0.97)
const FILL_DARK := Color(0.08, 0.075, 0.09, 0.90)
const EDGE_DARK := Color(0.20, 0.19, 0.23)
const TIP := Color(0.08, 0.075, 0.10, 0.97)
# Words: at rest, pointed at, shut, and quiet (a line that explains).
const TEXT := Color(0.93, 0.90, 0.82)
const TEXT_HOVER := Color(1.0, 0.96, 0.86)
const TEXT_DARK := Color(0.50, 0.48, 0.46)
const QUIET := Color(0.64, 0.62, 0.58)
# Gold: what is chosen and the way out (the fight's `UPGRADE_GOLD`), and a screen's title (the hero window's title).
const GOLD := Color(1.0, 0.9, 0.5)
const TITLE_GOLD := Color(0.95, 0.85, 0.4)
# The window's headings (`map_screen.gd`'s `_hw_head` callers) and the rule under a screen's top band.
const HEAD_AMBER := Color(0.95, 0.75, 0.45)
const HEAD_GREEN := Color(0.45, 0.9, 0.5)
const HEAD_VIOLET := Color(0.85, 0.6, 1.0)
const RULE := Color(0.3, 0.28, 0.34)

static var _theme: Theme = null

# ART PREVIEW (branch art/preview) — THE PIXEL-ART SKIN: a 9-slice frame for a panel and three button states, drawn at 1:1
# with nearest-neighbour filtering. Every theme of the game takes its panels and buttons from here — this file's `theme()`
# for a screen of its own and the fight's (`battle_display.gd`'s `_fight_theme`) — so one edit here reskins both. A skinned
# box keeps the content margins of the flat box it replaces, so nothing laid out moves; a hand-set style still wins.
# **IT IS WORN WHERE THERE IS A SCREEN TO SEE IT** (`skin_on`): a headless run — every gate of the battery — keeps the flat
# look the gates that hold this file's colours assert, so the skin moves no count.
const SKIN_DIR := "res://assets/ui/test/"
const SKIN_PANEL := SKIN_DIR + "panel_frame/panel_frame_9slice_v3.png"
const SKIN_PANEL_CORNER := 12
const SKIN_BUTTON := {
	"normal": SKIN_DIR + "button/button_normal_v3.png",
	"hover": SKIN_DIR + "button/button_hover_v3.png",
	"pressed": SKIN_DIR + "button/button_pressed_v3.png",
}
# The button art's slices: its end ornaments are 15 px wide, its rim 5 px above and 6 below.
const SKIN_BUTTON_SIDE := 15
const SKIN_BUTTON_TOP := 5
const SKIN_BUTTON_FOOT := 6
# fix/1080p-polish — THE SKIN AT 2x: every pixel of the art is drawn as 2 screen pixels, the sprites' own scale, whatever the
# stretch scale (`SKIN_PX` UI units an art pixel: 2 / 1.25 = 1.6), so every border pixel is the same size. A drawn rim is
# its art's slice times `SKIN_PX`; a box keeps its words clear of it (`SKIN_CLEAR` beyond it).
const SKIN_PX := 2.0 / UI_SCALE
const SKIN_CLEAR := 4
# A shut button wears the rest state, darkened.
const SKIN_DISABLED_TINT := Color(0.55, 0.55, 0.6, 0.9)
# The three status chips drawn as icons; every other status keeps its letters.
const SKIN_STATUS_ICONS := {
	"bleed": SKIN_DIR + "status_icons/icon_bleed_v3.png",
	"slow": SKIN_DIR + "status_icons/icon_slowed_v3.png",
	"stunned": SKIN_DIR + "status_icons/icon_stunned_v3.png",
}


# Whether the skin is worn: wherever a screen shows the game, never in a headless run.
static func skin_on() -> bool:
	return DisplayServer.get_name() != "headless"


# A panel in the skin, its words kept `margin` from its edge — or `flat`, the box it replaces, where the skin is not worn.
static func skin_panel(margin: int, flat: StyleBox, inside_rim := false) -> StyleBox:
	if not skin_on():
		return flat
	# `inside_rim`: a card's words stand inside the frame's rim, `margin` clear of it (the menu screens' cards). The fight's
	# panels keep `margin` alone: their geometry is laid out by hand around it.
	var pad := margin + (skin_rim() if inside_rim else 0)
	var sb := _skin_box(SKIN_PANEL, SKIN_PANEL_CORNER, SKIN_PANEL_CORNER, SKIN_PANEL_CORNER, pad)
	if sb == null:
		return flat
	sb.texture = _panel_stretchable()
	return sb


# A button in the skin, in `state` ("normal", "hover", "pressed" or "disabled") — or `flat` where the skin is not worn.
static func skin_button(state: String, margin: int, flat: StyleBox) -> StyleBox:
	if not skin_on():
		return flat
	var path: String = SKIN_BUTTON.get(state, SKIN_BUTTON["normal"])
	var sb := _skin_box(path, SKIN_BUTTON_SIDE, SKIN_BUTTON_TOP, SKIN_BUTTON_FOOT, margin)
	if sb == null:
		return flat
	# The words stand clear of the end ornaments at the sides. Above and below the clear is the rim less the line's own
	# leading, so a one-line button keeps its height and its glyphs stay off the rim.
	sb.content_margin_left = ceili(SKIN_BUTTON_SIDE * SKIN_PX) + SKIN_CLEAR
	sb.content_margin_right = ceili(SKIN_BUTTON_SIDE * SKIN_PX) + SKIN_CLEAR
	sb.content_margin_top = maxi(ceili(SKIN_BUTTON_TOP * SKIN_PX) - 4, margin)
	sb.content_margin_bottom = maxi(ceili(SKIN_BUTTON_FOOT * SKIN_PX) - 4, margin)
	if state == "disabled":
		sb.modulate_color = SKIN_DISABLED_TINT
	return sb


# fix/1080p-polish — A BUTTON TOO SMALL FOR THE ART's ENDS (a glyph or a short word: the fight's ☰ and the log's toggle):
# the button art's ornaments drawn at 2x would cover its words, so it wears the flat box, in the fight's colours, where the
# skin is worn. A headless run keeps the theme's own box, which is the same flat box.
static func compact(b: Button) -> void:
	if not skin_on():
		return
	var looks := {"normal": box(FILL, EDGE, 4), "hover": box(FILL_HOVER, EDGE_HOVER, 4), "pressed": box(FILL_LIT, GOLD, 4),
		"hover_pressed": box(FILL_LIT, GOLD, 4), "disabled": box(FILL_DARK, EDGE_DARK, 4)}
	for state in looks:
		b.add_theme_stylebox_override(state, looks[state])


# The icon a status's chip wears in place of its letters, or null where it keeps them (and wherever the skin is not worn).
static func status_icon(id: String) -> Texture2D:
	if not skin_on() or not SKIN_STATUS_ICONS.has(id) or not ResourceLoader.exists(SKIN_STATUS_ICONS[id]):
		return null
	return load(SKIN_STATUS_ICONS[id])


# The panel's drawn rim in UI units, which a card's words stand inside.
static func skin_rim() -> int:
	return ceili(SKIN_PANEL_CORNER * SKIN_PX)


static func _skin_box(path: String, side: int, top: int, foot: int, margin: int) -> PixelBox:
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path)
	if tex == null:
		return null
	var sb := PixelBox.new()
	sb.texture = tex
	sb.margins = [side, top, side, foot]
	sb.set_content_margin_all(margin)
	return sb


# A 9-slice of pixel art drawn at `k` UI units an art pixel (`SKIN_PX`: 2 screen pixels), the corners whole and the edges
# and centre stretched between them. A StyleBoxTexture draws a slice at 1 unit a pixel, which the stretch scale makes
# 1.25 px: borders of uneven pixels. This draws the slice in a space scaled by `k`, then puts the space back for the
# words the control draws after it.
class PixelBox extends StyleBox:
	var texture: Texture2D
	var margins: Array = [0, 0, 0, 0]  # art pixels: left, top, right, bottom
	var modulate_color := Color.WHITE
	var k: float = 2.0 / 1.25

	func _draw(to_canvas_item: RID, rect: Rect2) -> void:
		if texture == null:
			return
		RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D(0.0, Vector2(k, k), 0.0, rect.position))
		RenderingServer.canvas_item_add_nine_patch(to_canvas_item, Rect2(Vector2.ZERO, rect.size / k),
			Rect2(Vector2.ZERO, texture.get_size()), texture.get_rid(),
			Vector2(margins[0], margins[1]), Vector2(margins[2], margins[3]),
			RenderingServer.NINE_PATCH_STRETCH, RenderingServer.NINE_PATCH_STRETCH, true, modulate_color)
		RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D.IDENTITY)


# A button drawn as a card (the draft's tall hero picks): the panel frame for each state, where the skin is worn — the
# button art is a bar, and pulled to a card's height its end ornaments streak. Brighter pointed at, brighter still pressed.
static func skin_card_button(b: Button) -> void:
	if not skin_on():
		return
	var states := {"normal": Color.WHITE, "hover": Color(1.2, 1.15, 1.05), "pressed": Color(1.35, 1.25, 1.05),
		"hover_pressed": Color(1.35, 1.25, 1.05), "disabled": SKIN_DISABLED_TINT}
	for state in states:
		var sb := skin_panel(4, null)
		if sb is PixelBox:
			(sb as PixelBox).modulate_color = states[state]
			b.add_theme_stylebox_override(state, sb)


# The panel frame, made fit to stretch: its centre filled with the centre's mean colour and each edge's run between the
# corners filled from the run's first column or row, so a stretch draws a flat ground and clean rails where it drew the
# speckle as blotches and the rivets as streaks. The corners are the art's own. Built once.
static var _panel_tex: Texture2D = null

static func _panel_stretchable() -> Texture2D:
	if _panel_tex != null:
		return _panel_tex
	var img: Image = (load(SKIN_PANEL) as Texture2D).get_image()
	img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	var c := SKIN_PANEL_CORNER
	var sum := Color(0, 0, 0, 0)
	for y in range(c, h - c):
		for x in range(c, w - c):
			sum += img.get_pixel(x, y)
	var mean := sum / float((w - 2 * c) * (h - 2 * c))
	img.fill_rect(Rect2i(c, c, w - 2 * c, h - 2 * c), mean)
	for y in range(0, c):
		for x in range(c + 1, w - c):
			img.set_pixel(x, y, img.get_pixel(c, y))
			img.set_pixel(x, h - 1 - y, img.get_pixel(c, h - 1 - y))
	for x in range(0, c):
		for y in range(c + 1, h - c):
			img.set_pixel(x, y, img.get_pixel(x, c))
			img.set_pixel(w - 1 - x, y, img.get_pixel(w - 1 - x, c))
	_panel_tex = ImageTexture.create_from_image(img)
	return _panel_tex


# The theme a screen of its own gives every Control laid on it: the fight's buttons, check boxes, menus and tooltips, and the
# picks screen's card for a panel. Built once.
static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.set_stylebox("normal", "Button", skin_button("normal", 4, box(FILL, EDGE, 4)))
	t.set_stylebox("hover", "Button", skin_button("hover", 4, box(FILL_HOVER, EDGE_HOVER, 4)))
	t.set_stylebox("pressed", "Button", skin_button("pressed", 4, box(FILL_LIT, GOLD, 4)))
	t.set_stylebox("hover_pressed", "Button", skin_button("pressed", 4, box(FILL_LIT, GOLD, 4)))
	t.set_stylebox("disabled", "Button", skin_button("disabled", 4, box(FILL_DARK, EDGE_DARK, 4)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", TEXT_HOVER)
	t.set_color("font_focus_color", "Button", TEXT)
	t.set_color("font_pressed_color", "Button", GOLD)
	t.set_color("font_hover_pressed_color", "Button", GOLD)
	t.set_color("font_disabled_color", "Button", TEXT_DARK)
	for kind in ["CheckBox", "CheckButton"]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			var bare := StyleBoxEmpty.new()
			bare.set_content_margin_all(4)
			t.set_stylebox(state, kind, bare)
	var card := skin_panel(CARD_PAD, box(CARD, CARD_EDGE, CARD_PAD), true)
	var rim := skin_rim() if card is PixelBox else 0
	card.content_margin_top = CARD_PAD_V + rim
	card.content_margin_bottom = CARD_PAD_V + rim
	for kind in ["PanelContainer", "Panel"]:
		t.set_stylebox("panel", kind, card)
	t.set_stylebox("panel", "PopupMenu", box(CARD, CARD_EDGE, 4))
	t.set_stylebox("hover", "PopupMenu", box(FILL_LIT, EDGE_HOVER, 4))
	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", GOLD)
	var tip := box(TIP, EDGE_HOVER, 8)
	tip.content_margin_top = 6
	tip.content_margin_bottom = 6
	t.set_stylebox("panel", "TooltipPanel", tip)
	t.set_color("font_color", "TooltipLabel", TEXT)
	_theme = t
	return t


static func box(bg: Color, border: Color, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(CORNER)
	sb.set_content_margin_all(margin)
	return sb


# A screen whose root is a `Node2D` gives the theme to each Control laid on it as it enters — a theme passes down through
# Controls, never through a `Node2D`. A Control that carries its own theme keeps it. Called once, from the screen's `_ready`.
static func wear(root: Node) -> void:
	root.child_entered_tree.connect(func(n: Node) -> void:
		if n is Control and (n as Control).theme == null:
			(n as Control).theme = theme())


# Whether a text, its line breaks kept, stands in `lines` lines of `width` at `size` — the test `clip` cuts by.
static func fits(font: Font, text: String, width: float, size: int, lines: int) -> bool:
	return font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, size).y <= font.get_height(size) * lines + 0.5


# A text cut to `lines` lines of `width` at `size`, by whole words, with an ellipsis where it was cut — the picks screen's rule
# for a card's words (`map_screen.gd`'s `_pk_clip`, which `check_ln` §1 holds this equal to); the whole reads on hover. Like
# `_pk_clip` it lays the words as one paragraph (its line breaks made spaces), cut or not: a caller that keeps a text that
# already fits asks `fits` first.
static func clip(font: Font, text: String, width: float, size: int, lines: int) -> String:
	var flat := text.replace("\n", " ")
	if fits(font, flat, width, size, lines):
		return flat
	var words := flat.split(" ")
	var n := words.size()
	while n > 1:
		n -= 1
		var t := " ".join(words.slice(0, n)) + "…"
		if fits(font, t, width, size, lines):
			return t
	return words[0] + "…"
