extends Control
# BATCH LQ — a hover that draws keywords (`keywords.gd`'s `tip`): a node whose `tooltip_text` carries an ability's or a rune's
# text is given this script (`Keywords.give_tip(node)`), and its hover shows the same words with every keyword bold in its
# family's colour. Godot's own tooltip is a plain Label; this is the one place a hover is drawn instead. The text is the node's
# own `tooltip_text`, unchanged, so a gate that reads `tooltip_text` reads what it always read.

const Keywords := preload("res://scripts/keywords.gd")


func _make_custom_tooltip(for_text: String) -> Object:
	if for_text == "":
		return null
	return Keywords.tip(for_text, self)
