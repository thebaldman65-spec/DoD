# BATCH MA — WHAT AN ORDINARY FIGHT PAYS, DRAWN ABOVE ITS NODE ON THE MAP: a shape, a colour and a word for each of the three
# rewards (`Run.FIGHT_REWARDS`), so they are told apart without a hover and without colour alone. A coin for gold, a star for an
# ability, a cut stone for a rune. Placeholder icons, drawn in code: no art file. It takes no mouse, so the node keeps its hover.
extends Control

const H := 20.0
const LOOKS := {
	"gold": {"word": "Gold", "color": Color(1.0, 0.82, 0.3)},
	"ability": {"word": "Ability", "color": Color(0.5, 0.8, 1.0)},
	"rune": {"word": "Rune", "color": Color(0.85, 0.6, 1.0)},
}
const FONT_SIZE := 12
const R := 7.0

var reward := "gold"


func setup(what: String, span: Vector2) -> void:
	reward = what
	size = span
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_meta("fight_reward", what)


func _draw() -> void:
	var font := get_theme_default_font()
	var word := String(LOOKS[reward]["word"])
	var c: Color = LOOKS[reward]["color"]
	var tw := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var x := (size.x - (2.0 * R + 4.0 + tw)) / 2.0
	var mid := Vector2(x + R, H / 2.0)
	draw_rect(Rect2(x - 4.0, 0.0, 2.0 * R + 12.0 + tw, H), Color(0.04, 0.035, 0.05, 0.8))
	match reward:
		"gold":
			draw_circle(mid, R - 0.5, c)
			draw_arc(mid, R - 3.0, 0.0, TAU, 20, c.darkened(0.5), 1.2)
		"ability":
			var star := PackedVector2Array()
			for i in 10:
				star.append(mid + Vector2.UP.rotated(TAU * i / 10.0) * (R + 0.5 if i % 2 == 0 else R * 0.45))
			draw_colored_polygon(star, c)
		"rune":
			var stone := PackedVector2Array([mid + Vector2(0, -R - 0.5), mid + Vector2(R * 0.8, 0), mid + Vector2(0, R + 0.5),
				mid + Vector2(-R * 0.8, 0)])
			draw_colored_polygon(stone, c)
			draw_line(mid + Vector2(0, -R * 0.5), mid + Vector2(0, R * 0.5), c.darkened(0.6), 1.5)
	draw_string(font, Vector2(x + 2.0 * R + 4.0, H / 2.0 + 4.5), word, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, c)
