extends RefCounted
# BATCH LN §1 — THE LOOK OF A SCREEN OF ITS OWN, IN ONE PLACE (the designer: *"make the UI on the battle screen, the peddler, and
# the blacksmith screens look sleek and clean like you did for the nameplate menus"*). The nameplate menus are LJ's hero window and
# picks screen: an opaque dark ground, a card with a dark fill, a one-pixel edge and corners rounded `CORNER`, gold for the title
# and for what is chosen, headings in capitals in the window's colours. A screen reads it by `preload` (it names no autoload, so
# a `--script` gate can compile it, and it needs no global class). The fight wears the same colours through its own theme
# (`battle.gd`'s `LOOK_*` and `_fight_theme`, which `check_ll` §7 reads live); `check_ln` holds every colour here that the fight
# also names equal to the fight's, so the two cannot drift.

const CORNER := 6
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


# The theme a screen of its own gives every Control laid on it: the fight's buttons, check boxes, menus and tooltips, and the
# picks screen's card for a panel. Built once.
static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.set_stylebox("normal", "Button", box(FILL, EDGE, 4))
	t.set_stylebox("hover", "Button", box(FILL_HOVER, EDGE_HOVER, 4))
	t.set_stylebox("pressed", "Button", box(FILL_LIT, GOLD, 4))
	t.set_stylebox("hover_pressed", "Button", box(FILL_LIT, GOLD, 4))
	t.set_stylebox("disabled", "Button", box(FILL_DARK, EDGE_DARK, 4))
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
	var card := box(CARD, CARD_EDGE, CARD_PAD)
	card.content_margin_top = CARD_PAD_V
	card.content_margin_bottom = CARD_PAD_V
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
