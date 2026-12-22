# BATCH LQ — KEYWORDS (the designer's words, 14 December: *"rather than explaining in text that the runes or abilities
# synergyizes with with berserker lets tip the player to synergies with keywords. whenever the word "Bleed" appears in ability
# text or runes make it bold and red. we dont want to spell it out so plainly"*).
#
# What this gate asserts, section by section (`docs/reports/LQ.md` has the working):
#
#   §1  THE DOOR (`scripts/keywords.gd`): the Bleed family is the word, its forms and Blood Loss, whole words only — an id like
#       `bleed_build` or a word like *Bloodbond* is not caught; each is drawn bold in the family's red, which is the colour
#       Bleed's meter floats in; a `[` in the words is escaped, so the parsed text is the words unchanged; a rich label wraps a
#       text with no keyword to the same lines as a Label and stands 3 px taller; a hover is never wrapped, keeps the words'
#       line breaks and takes the tooltip's colour and size from the node's theme; `give_tip` keeps the node's text, signals and
#       metas; `slack` covers what the bold adds.
#   §2  THE CORPUS: every ability's words and Perfect, every rune's words, core runes' too, that say a family word draw it; the
#       cards and runes LP's tables name that say none are exactly `NO_WORD`, the list the report puts to the designer.
#   §3  THE PICKS SCREEN: every draft tile shows its words through the door, each keyword it shows drawn (a tile cut short of
#       the word has none to draw), a Bleed card's hover draws it in the detail box, and no tile carries a line of LP's.
#   §4  LP's WORDS ARE GONE: no card's block says *Builds* or *Feeds on*; no script names the note, the lines or the rune
#       hover's note; the glossary's entry is Keywords.
#   §5  THE HERO WINDOW: a seated Bleed card's tile shows its words through the door, and its hover is the keyword hover, drawn.
#   §6  THE FIGHT: the ability box draws a Bleed card's words; the engine chips carry the keyword hover and no other chip does.
#   §7  EVERY SURFACE, BY ITS SOURCE: each line the surface census found shows its text through the door, and the functions that
#       read a rune's, a core rune's or an ability's text for a screen are exactly the census's — a new one is a surface the
#       door has not met.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a player reads the red word as a tip — the designer's
# play reads that — and how a hover looks on screen (headless draws nothing).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const Keywords := preload("res://scripts/keywords.gd")

const SCRATCH_PROFILE := "user://lq_profile.json"
const SCRATCH_RELICS := "user://lq_relics.json"
# A group none of whose cards or core runes builds Bleed (check_lp's): the Sharpshooter dismisses the companion.
const BARE := ["warden", "pyromancer", "occultist", "sharpshooter"]
const TRY := ["Hack and Slash", "Rampage", "Wildstrikes", "Gut Rip"]
# The cards and runes LP's tables name (`Classes.MECHANIC_CARDS`, `Runes.MECHANIC_READ`) whose own words say no family word, so
# they carry no red word: the designer's to word, never this batch's (rune text is the designer's; a card's words saying Bleed
# would be the spelling-out the designer turned down).
# BATCH LT, WIDENED: every row of the eight now, each read for a word of its OWN mechanics' families (a Multi-hit card's count is
# drawn in its block, *×3*, not in its words). The list is the designer's to word, as LQ's three were (`docs/reports/LT.md`).
const NO_WORD := ["Aimed Volley", "Arcane Barrage", "Arcane Explosion", "Bulwark of Fortitude", "Call of the Wild",
	"Call the Wilds", "Consecrated Ground", "Dark Pact", "Drumfire", "Feigned Guard", "Magic Missiles", "Mana Shield",
	"Razor Ice", "Retaliation", "Salve", "Spirit Bond", "Summon Companion", "Sweeping Strikes", "Triple Shot", "War Stomp",
	"mirror_guard", "pyre_debt", "second_barb", "seeking_missiles"]
# The functions that read a rune's, a core rune's or an ability's text and put it on a screen (the surface census,
# `report/surfaces.md`), by the reader each calls — and the readers that are not a screen (a door the others go through).
const READERS := {
	"Runes.shown_desc(": ["kit_preview.gd::_fill", "map_screen.gd::_bag_tile_args", "map_screen.gd::_draw_bag_row",
		"map_screen.gd::_draw_hero_card_parts", "map_screen.gd::_hw_engine_tile_args", "map_screen.gd::_hw_rune_tile_args",
		"map_screen.gd::_open_swap_chooser", "map_screen.gd::_pk_party_row", "map_screen.gd::_pk_road_row", "map_screen.gd::_pk_rune_row",
		"shop_screen.gd::_draw_bag_sale", "shop_screen.gd::_draw_screen"],
	"engine_desc(": ["battle.gd::_spawn_units", "classes.gd::engine_desc", "party_screen.gd::_passive_desc_live",
		"runes.gd::engine_text", "spec_choice_screen.gd::_draw_screen", "unit.gd::refresh_bars", "unit.gd::refresh_meter_chips"],
	"Run.ability_hover(": ["kit_preview.gd::_fill", "map_screen.gd::_hw_ab_section"],
	"_ability_tooltip(": ["battle.gd::_ability_popup_button", "battle.gd::_open_summon_picker"],
}
# Each surface's line, by its function and the door's needle there (`report/surfaces.md`'s rows).
const SURFACES := [
	["B1-B3", "scripts/battle.gd", "_build_card_detail", "_card_detail_body = Keywords.rich(12"],
	["B1-B3", "scripts/battle.gd", "_card_detail_show", "_detail_rich_h(_card_detail_body, body)"],
	["B4", "scripts/unit.gd", "_draw_chip", "Keywords.give_tip(chip)"],
	["B4", "scripts/unit.gd", "_refresh_chips", "cut, i < first_cut)"],
	["M1 M3", "scripts/map_screen.gd", "_pk_tile", "Keywords.set_words(d, _pk_clip("],
	["M2 M4 M6 M7", "scripts/map_screen.gd", "_picks_detail", "var body := Keywords.rich(11"],
	["M2 M4 M6 M7", "scripts/map_screen.gd", "_picks_show", "Keywords.set_words(_picks_detail_body, body)"],
	["M5", "scripts/map_screen.gd", "_pk_road_tile", "Keywords.set_words(f, "],
	["M8", "scripts/map_screen.gd", "_pick_button", "Keywords.set_words(text, desc)"],
	["M9 M11 M13 M15", "scripts/map_screen.gd", "_hw_tile", "Keywords.set_words(d, _pk_clip("],
	["M10 M12 M14 M16", "scripts/map_screen.gd", "_hw_tile", "Keywords.give_tip(t)"],
	["M17", "scripts/map_screen.gd", "_draw_hero_card_parts", "Keywords.give_tip(slot_btn)"],
	["M18", "scripts/map_screen.gd", "_draw_bag_row", "Keywords.give_tip(bag_btn)"],
	["M19", "scripts/map_screen.gd", "_open_swap_chooser", "Keywords.give_tip(b)"],
	["K1", "scripts/kit_preview.gd", "_line", "Keywords.give_tip(l)"],
	["K2", "scripts/kit_preview.gd", "_fill", "_rich_line(\"   %s %s — %s\""],
	["S1", "scripts/shop_screen.gd", "_draw_screen", "Keywords.set_words(label, "],
	["S2", "scripts/shop_screen.gd", "_draw_bag_sale", "Keywords.set_words(lbl, "],
	["BS1", "scripts/blacksmith_screen.gd", "_draw_pairing", "Keywords.set_words(about, words)"],
	["BS2", "scripts/blacksmith_screen.gd", "_draw_pairing", "Keywords.give_tip(panel)"],
	["SC1", "scripts/spec_choice_screen.gd", "_draw_screen", "Keywords.set_words(body, words)"],
	["SC2", "scripts/spec_choice_screen.gd", "_draw_kit", "Keywords.set_words(lbl, _ability_text("],
	["P1", "scripts/party_screen.gd", "_draw_detail", "Keywords.set_words(passive_label, "],
]

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _tag := ""
# BATCH LT — Burn and Break joined Bleed in `Keywords.FAMILIES`: a drawn keyword of ANY family opens with this, so the counts
# below (every keyword a text shows is drawn) read every family; §1's forms still read Bleed's own red (`_tag`).
const _ANY_TAG := "[b][color=#"
var _bleed_cards: Array = []


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_lq — keywords")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before anything is written")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	_tag = "[b][color=#%s]" % (Keywords.FAMILIES["bleed"]["color"] as Color).to_html(false)
	await _s1_door()
	_s2_corpus()
	await _s3_picks()
	_s4_gone()
	await _s5_window()
	await _s6_fight()
	_s7_sources()
	Engine.time_scale = 1.0
	_s8_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ──────────────────────────────────────────────────────────────────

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


func _seat(specs: Array) -> void:
	_run.sim_run = false
	_run.new_run(["warrior", "mage", "cleric", "hunter"], [], "standard")
	for i in _run.party.size():
		var m: Dictionary = _run.party[i]
		m["spec"] = specs[i]
		m["engines"] = Runes.engine_pouch_for_spec(String(specs[i]))
		m["awakened"] = true
		m["runes"] = []
		m["bm_abilities"] = []
		m["bm_equipped"] = []
	_run.specs_chosen = true
	_run.active = true


# The first of `TRY` the Warrior seats when it is carried and whose own words say a family word.
func _seat_bleed_card() -> String:
	var w: Dictionary = _run.party[0]
	for nm in TRY:
		var ab: Ability = Classes.pool_ability(nm)
		if ab == null or Keywords.found(ab.description).is_empty():
			continue
		w["bm_abilities"] = [nm]
		w["bm_equipped"] = [nm]
		if _run.seated_ability_names(w).has(nm):
			return nm
	w["bm_abilities"] = []
	w["bm_equipped"] = []
	return ""


# Every RichTextLabel under `n`.
func _rich_under(n: Node) -> Array:
	var out: Array = []
	for c in n.find_children("*", "RichTextLabel", true, false):
		out.append(c)
	return out


func _draws(r: RichTextLabel) -> bool:
	return r != null and r.bbcode_enabled and String(r.text).contains(_ANY_TAG)


# A rich label draws every keyword its words show, and only those: a tile cut short of the word has none to draw.
func _whole(r: RichTextLabel) -> bool:
	return r != null and r.bbcode_enabled and Keywords.found(r.get_parsed_text()).size() == String(r.text).count(_ANY_TAG)


# ── §1 — THE DOOR ────────────────────────────────────────────────────────────

func _s1_door() -> void:
	print("\n§1 — the door")
	var red: Color = Keywords.FAMILIES["bleed"]["color"]
	var unit_src := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	ok(unit_src.contains("float_text(\"Bleed %d\" % bleed_buildup, Color(0.85, 0.3, 0.3))") and red.is_equal_approx(Color(0.85, 0.3, 0.3)),
		"§1: the family's red (%s) is not the colour Bleed's meter floats in" % red)
	var forms := ["Bleed", "bleed", "bleeds", "bleeding", "bleedout", "bleedouts", "bled", "Blood Loss", "blood loss", "BLEEDS"]
	var miss: Array = []
	for w in forms:
		if Keywords.bbcode("x %s, y" % w) != "x %s%s[/color][/b], y" % [_tag, w] or Keywords.family_of(w) != "bleed":
			miss.append(w)
	ok(miss.is_empty(), "§1: the door does not draw %s" % [miss])
	var not_words := ["bleed_build", "Bloodbond", "Bleeder", "bloodless", "Blood", "Loss", "rebleed", "bleed2"]
	var caught: Array = []
	for w2 in not_words:
		if Keywords.bbcode(w2) != w2 or Keywords.family_of(w2) != "":
			caught.append(w2)
	ok(caught.is_empty(), "§1: the door draws what is not a keyword: %s" % [caught])
	print("    CHECKED %d forms drawn, %d words not" % [forms.size(), not_words.size()])
	var host := Control.new()
	root.add_child(host)
	# Escaped: a card's `[` is never read as a tag, and the parsed text is the words.
	var raw := "Opens [b]two[/b] wounds [color=red]: 15 Bleed; [lb] stays."
	var r0 := Keywords.rich(11, Color.WHITE)
	host.add_child(r0)
	Keywords.set_words(r0, raw)
	ok(r0.get_parsed_text() == raw and String(r0.text).count(_tag) == 1, "§1: the door's words parse to %s" % r0.get_parsed_text())
	# The rich label against a Label: the same lines for words with no keyword, 3 px taller.
	var plain: Array = []
	for ab in Classes.ability_corpus():
		var d := String((ab as Ability).description).replace("\n", " ")
		if d.length() > 60 and Keywords.found(d).is_empty():
			plain.append(d)
		if plain.size() >= 40:
			break
	var off: Array = []
	for d2 in plain:
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 11)
		host.add_child(l)
		l.custom_minimum_size = Vector2(198, 0)
		l.size = Vector2(198, 0)
		l.text = d2
		var r := Keywords.rich(11, Color.WHITE)
		host.add_child(r)
		r.custom_minimum_size = Vector2(198, 0)
		r.size = Vector2(198, 0)
		Keywords.set_words(r, d2)
		await Gate.frames(self, 1)
		if l.get_line_count() != r.get_line_count() or absf(r.get_combined_minimum_size().y - l.get_combined_minimum_size().y - 3.0) > 0.5:
			off.append("%s… (%d/%d lines, %.0f/%.0f px)" % [d2.left(24), l.get_line_count(), r.get_line_count(),
				l.get_combined_minimum_size().y, r.get_combined_minimum_size().y])
		l.queue_free()
		r.queue_free()
	print("    CHECKED %d card words with no keyword laid as a Label and as a rich label" % plain.size())
	ok(plain.size() >= 20 and off.is_empty(), "§1: a rich label does not lay out as its Label does: %s" % [off])
	# The slack covers the bold.
	var r1 := Keywords.rich(12, Color.WHITE)
	host.add_child(r1)
	var nf: Font = r1.get_theme_font("normal_font")
	var bf: Font = r1.get_theme_font("bold_font")
	var short: Array = []
	var wider := 0
	for size in [10, 11, 12, 13, 14]:
		for w3 in forms:
			var extra: float = bf.get_string_size(w3, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x - nf.get_string_size(w3, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			wider += 1 if extra > 0.0 else 0
			if extra > Keywords.slack(w3, size):
				short.append("%s at %d: %.1f px, slack %.1f" % [w3, size, extra, Keywords.slack(w3, size)])
	print("    CHECKED %d words at five sizes: %d draw wider in bold" % [forms.size(), wider])
	ok(wider > forms.size() and short.is_empty(), "§1: the slack does not cover the bold (%d drew wider): %s" % [wider, short])
	# The hover: never wrapped, the words' breaks kept, the theme's tooltip colour and size.
	var th := Theme.new()
	th.set_color("font_color", "TooltipLabel", Color(0.1, 0.8, 0.3))
	th.set_font_size("font_size", "TooltipLabel", 17)
	var themed := Control.new()
	themed.theme = th
	host.add_child(themed)
	var b := Button.new()
	var hits := [0]
	b.set_meta("hero_tile", "x")
	b.pressed.connect(func(): hits[0] += 1)
	b.tooltip_text = "Hack twice\nand 15 Bleed on each.\n\nA long last line that a wrapping label would have broken in two."
	themed.add_child(b)
	Keywords.give_tip(b)
	b.emit_signal("pressed")
	ok(b.get_script() != null and String((b.get_script() as Script).resource_path) == Keywords.TIP_SCRIPT and hits[0] == 1
		and String(b.get_meta("hero_tile", "")) == "x" and b.tooltip_text.begins_with("Hack twice\n"),
		"§1: give_tip did not keep the button's signal, meta and text")
	var t: Object = b.call("_make_custom_tooltip", b.tooltip_text)
	var tr := t as RichTextLabel
	ok(tr != null and _draws(tr) and tr.get_parsed_text() == b.tooltip_text and tr.autowrap_mode == TextServer.AUTOWRAP_OFF,
		"§1: the hover is not the words, drawn, unwrapped")
	if tr != null:
		themed.add_child(tr)
		await Gate.frames(self, 1)
		ok(tr.get_line_count() == 4 and tr.get_theme_color("default_color").is_equal_approx(Color(0.1, 0.8, 0.3))
			and tr.get_theme_font_size("normal_font_size") == 17 and tr.get_theme_font_size("bold_font_size") == 17,
			"§1: the hover reads %d lines, colour %s, size %d — want 4, the theme's tooltip colour, 17" % [tr.get_line_count(),
			tr.get_theme_color("default_color"), tr.get_theme_font_size("normal_font_size")])
	ok(b.call("_make_custom_tooltip", "") == null, "§1: an empty hover draws a box")
	host.queue_free()
	await Gate.frames(self, 1)


# ── §2 — THE CORPUS ──────────────────────────────────────────────────────────

func _s2_corpus() -> void:
	print("\n§2 — the corpus")
	var carriers := 0
	var bad: Array = []
	var texts := 0
	for ab in Classes.ability_corpus():
		for w in [String((ab as Ability).description), String((ab as Ability).perfect_text)]:
			if w == "":
				continue
			texts += 1
			var n := Keywords.found(w).size()
			if n == 0:
				continue
			carriers += 1
			if not _bleed_cards.has((ab as Ability).display_name):
				_bleed_cards.append((ab as Ability).display_name)
			if Keywords.bbcode(w).count(_ANY_TAG) != n:
				bad.append((ab as Ability).display_name)
	var rcarriers := 0
	for id in Runes._load():
		var rw := Runes.shown_desc(Runes.build(String(id)))
		texts += 1
		var rn := Keywords.found(rw).size()
		if rn == 0:
			continue
		rcarriers += 1
		if Keywords.bbcode(rw).count(_ANY_TAG) != rn:
			bad.append(String(id))
	print("    CHECKED %d texts: %d card texts and %d runes say a family word (%d cards)" % [texts, carriers, rcarriers,
		_bleed_cards.size()])
	ok(carriers >= 12 and rcarriers >= 8 and bad.is_empty(), "§2: a text's keywords are not all drawn: %s" % [bad])
	# BATCH LT, WIDENED — EVERY ROW OF THE EIGHT: a card or rune the tables name that says no word of ITS OWN mechanics'
	# families (`Classes.card_mechanics`, `Runes.rune_mechanics`; Break left aside, everyone's) is on the designer's list.
	var none: Array = []
	for nm in Classes.MECHANIC_CARDS:
		var ab2: Ability = Classes.pool_ability(String(nm))
		var words := "" if ab2 == null else ab2.description + " " + ab2.perfect_text
		if ab2 == null or not _says_own(words, Classes.card_mechanics(String(nm))):
			none.append(String(nm))
	var rids: Array = Runes.MECHANIC_READ.keys()
	for rid0 in Runes.RUNE_MECHANICS:
		if not rids.has(rid0):
			rids.append(rid0)
	for rid in rids:
		if not _says_own(Runes.shown_desc(Runes.build(String(rid))), Runes.rune_mechanics(String(rid))):
			none.append(String(rid))
	none.sort()
	print("    the tables' cards and runes that say no word of their own mechanics: %s" % [none])
	ok(none == NO_WORD, "§2: the cards and runes the tables name with no word of their own are %s — the report names %s" % [none, NO_WORD])


func _says_own(words: String, mechs: Array) -> bool:
	var fams: Array = Keywords.found(words).map(func(x): return String(x[0]))
	for m in mechs:
		if String(m) != "break" and fams.has(String(m)):
			return true
	return mechs.all(func(m): return String(m) == "break") and fams.has("break")


# ── §3 — THE PICKS SCREEN ────────────────────────────────────────────────────

func _s3_picks() -> void:
	print("\n§3 — the picks screen")
	_seat(BARE)
	_run.award_draft_pick(_run.party[0])
	var offer: Array = []
	for nm in TRY:
		var ab: Ability = Classes.pool_ability(nm)
		if ab != null and not Keywords.found(ab.description).is_empty() and not Classes.offerable([nm], _run.held_engines(_run.party[0])).is_empty():
			offer.append(nm)
			break
	for nm2 in Classes.draft_pool("warrior"):
		if offer.size() < 3 and not offer.has(String(nm2)) and not Classes.offerable([String(nm2)], _run.held_engines(_run.party[0])).is_empty():
			offer.append(String(nm2))
	ok(offer.size() == 3, "§3: the Warden's draft offers %s — want a Bleed card and two others" % [offer])
	_run.party[0]["draft_candidates"] = [offer]
	var screen: Node = load("res://scenes/map.tscn").instantiate()
	root.add_child(screen)
	var ov: Node = null
	for _i in 30:
		await Gate.frames(self, 1)
		ov = Gate.hero_draft(screen)
		if ov != null:
			break
	ok(ov != null, "§3: the arrival opened no picks screen with a draft owed")
	if ov == null:
		screen.queue_free()
		await process_frame
		return
	var tiles: Array = Gate.hero_buttons(ov, "_stage_draft", 0)
	var drawn := 0
	var lp_words: Array = []
	for t in tiles:
		var nm3 := String(Gate.bound_args(t, "_stage_draft")[1])
		var ab3: Ability = Classes.pool_ability(nm3)
		var says := ab3 != null and not Keywords.found(ab3.description).is_empty()
		var rich := _rich_under(t)
		var any_drawn := false
		var all_whole := not rich.is_empty()
		for r in rich:
			any_drawn = any_drawn or _draws(r)
			all_whole = all_whole and _whole(r)
		ok(all_whole, "§3: %s's tile shows a keyword it does not draw, or shows its words in no rich label" % nm3)
		drawn += 1 if any_drawn else 0
		ok(not (t as Node).has_meta("tile_synergy"), "§3: %s's tile carries LP's line" % nm3)
		for s in Gate.texts(t):
			if String(s).contains("Builds") or String(s).contains("Feeds on") or String(s).contains("here builds"):
				lp_words.append("%s: %s" % [nm3, s])
		(t as Button).emit_signal("mouse_entered")
		await Gate.frames(self, 1)
		var body: Variant = screen.get("_picks_detail_body")
		var bl: RichTextLabel = body as RichTextLabel if body is RichTextLabel and is_instance_valid(body) else null
		ok(bl != null and (not says or _draws(bl))
			and (ab3 == null or bl.get_parsed_text().contains(Classes.resolve_values(ab3.description).left(12))),
			"§3: %s's hover does not fill the detail box with its words, drawn" % nm3)
		if bl != null:
			for k in ["Builds: ", "Feeds on: ", "here builds", "feeds on it"]:
				if bl.get_parsed_text().contains(k):
					lp_words.append("%s hover: %s" % [nm3, k])
	print("    CHECKED %d tiles, %d drawn" % [tiles.size(), drawn])
	ok(tiles.size() == 3 and drawn >= 1, "§3: the draft row drew %d tiles, %d drawn — want three, a Bleed card drawn" % [tiles.size(), drawn])
	ok(lp_words.is_empty(), "§3: the picks screen still says LP's words: %s" % [lp_words])
	screen.queue_free()
	await process_frame


# ── §4 — LP's WORDS ARE GONE ─────────────────────────────────────────────────

func _s4_gone() -> void:
	print("\n§4 — LP's words are gone")
	var said: Array = []
	for nm in Classes.MECHANIC_CARDS:
		var ab: Ability = Classes.pool_ability(String(nm))
		if ab == null:
			continue
		for ln in Classes.computed_block(ab, 0, "Mana").split("\n"):
			if String(ln).begins_with("Builds") or String(ln).begins_with("Feeds on"):
				said.append("%s: %s" % [nm, ln])
	ok(said.is_empty(), "§4: a card's block still says %s" % [said])
	var named: Array = []
	var files := 0
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		files += 1
		var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/" + String(f)))
		for k in ["mechanic_note", "mechanic_lines", "_mech_tip", "tile_synergy", "\"Builds: ", "\"Feeds on: "]:
			if src.contains(k):
				named.append("%s: %s" % [f, k])
	print("    CHECKED %d table cards' blocks, %d scripts" % [Classes.MECHANIC_CARDS.size(), files])
	ok(files > 20 and named.is_empty(), "§4: a script still names LP's words: %s" % [named])
	var gl: Variant = JSON.parse_string(preload("res://battle_source.gd").get_file_as_string("res://data/glossary.json"))
	var entry: Dictionary = {}
	for e in (gl as Array):
		if String((e as Dictionary).get("id", "")) == "shared_mechanics":
			entry = e
	var long := String(entry.get("long", ""))
	ok(String(entry.get("term", "")) == "Keywords" and long.contains("Bleed") and long.contains("Blood Loss")
		and not long.contains("Builds:") and not long.contains("Feeds on") and not long.to_lower().contains("party"),
		"§4: the glossary's entry reads %s: %s" % [entry.get("term", ""), long])


# ── §5 — THE HERO WINDOW ─────────────────────────────────────────────────────

func _s5_window() -> void:
	print("\n§5 — the hero window")
	_seat(BARE)
	var card := _seat_bleed_card()
	ok(card != "", "§5: the Warden seats none of %s that says a family word" % [TRY])
	var screen: Node = load("res://scenes/map.tscn").instantiate()
	root.add_child(screen)
	await Gate.frames(self, 4)
	screen.call("_open_loadout_panel", 0)
	await Gate.frames(self, 2)
	var w: Node = Gate.overlay(screen, 60)
	ok(w != null and w.has_meta("hero_window"), "§5: the Warrior's Loadout opened no hero window")
	var tile: Node = null
	if w != null:
		for c in w.find_children("*", "", true, false):
			if (c as Node).has_meta("hero_tile") and String((c as Node).get_meta("hero_tile")) == card:
				tile = c
				break
	ok(tile != null, "§5: the window drew no tile for %s" % card)
	if tile != null:
		var rich := _rich_under(tile)
		ok(rich.size() == 1 and _whole(rich[0]) and (rich[0] as RichTextLabel).get_parsed_text() != "",
			"§5: %s's tile does not show its words through the door" % card)
		ok(tile.get_script() != null and String((tile.get_script() as Script).resource_path) == Keywords.TIP_SCRIPT,
			"§5: %s's tile has no keyword hover" % card)
		var tip: Object = tile.call("_make_custom_tooltip", (tile as Control).tooltip_text) if tile.has_method("_make_custom_tooltip") else null
		ok(tip is RichTextLabel and _draws(tip as RichTextLabel)
			and (tip as RichTextLabel).get_parsed_text() == (tile as Control).tooltip_text,
			"§5: %s's hover is not its words, drawn" % card)
		if tip != null:
			(tip as Node).free()
	print("    CHECKED %s's tile" % card)
	screen.queue_free()
	await process_frame


# ── §6 — THE FIGHT ───────────────────────────────────────────────────────────

func _s6_fight() -> void:
	print("\n§6 — the fight")
	var hunter_engines: Array = Runes.engine_pouch_for_spec("sharpshooter")
	var volley: Dictionary = Runes.build("engine_volley")
	volley["equipped"] = true
	hunter_engines.append(volley)
	var s: Node = await Gate.spawn(self, BARE, {"party": {3: {"engines": hunter_engines}}})
	var ab: Ability = Classes.pool_ability(TRY[0])
	var words := Classes.resolve_values(ab.description)
	s.call("_card_detail_show", ab.display_name, words)
	await Gate.frames(self, 1)
	var body: Variant = s.get("_card_detail_body")
	var bl: RichTextLabel = body as RichTextLabel if body is RichTextLabel else null
	ok(bl != null and _draws(bl) and bl.get_parsed_text() == words, "§6: the ability box does not draw %s's words" % ab.display_name)
	if bl != null:
		ok(bl.size.y + 0.5 >= bl.get_content_height() and bl.size.y > 0.0,
			"§6: the ability box's body (%.0f px) is shorter than its words (%d px)" % [bl.size.y, bl.get_content_height()])
	# A status chip beside every hero's engine chips, so the arm below that no other chip carries the hover has chips to ask
	# (without one it walked none and passed: LQ's control K15).
	for h0 in s.get("heroes"):
		s.call("_apply_status", h0, "fortify", 3)
		(h0 as BattleUnit)._refresh_chips()
	await Gate.frames(self, 1)
	var engine_n := 0
	var tipped := 0
	var stray: Array = []
	var other_n := 0
	var drawn := 0
	for h in s.get("heroes"):
		var u := h as BattleUnit
		var root2: Node = u.get("_chips_root")
		if root2 == null:
			continue
		var chips: Array = root2.get_children().filter(func(c): return c is ColorRect)
		var n := (u.get("engine_chips") as Array).size()
		engine_n += n
		for i in chips.size():
			var has_tip: bool = (chips[i] as Node).get_script() != null
			if i < n and has_tip:
				tipped += 1
				var tt: Object = (chips[i] as Node).call("_make_custom_tooltip", (chips[i] as Control).tooltip_text)
				if tt is RichTextLabel and _draws(tt as RichTextLabel):
					drawn += 1
				if tt != null:
					(tt as Node).free()
			elif i >= n:
				other_n += 1
				if has_tip:
					stray.append("%s chip %d" % [u.hero_key, i])
	print("    CHECKED %d engine chips, %d with the hover, %d drawing a keyword; %d other chips" % [engine_n, tipped, drawn, other_n])
	ok(engine_n >= 4 and tipped == engine_n and drawn >= 1, "§6: %d of %d engine chips carry the keyword hover, %d draw one (the Volley's)" % [tipped, engine_n, drawn])
	ok(other_n >= 4 and stray.is_empty(), "§6: of %d chips that are no engine's, these carry the keyword hover: %s" % [other_n, stray])
	s.queue_free()
	await process_frame


# ── §7 — EVERY SURFACE, BY ITS SOURCE ────────────────────────────────────────

func _s7_sources() -> void:
	print("\n§7 — every surface, by its source")
	var cache := {}
	var miss: Array = []
	for row in SURFACES:
		var body := Gate.fn_body(String(row[1]), String(row[2]), cache)
		if not body.contains(String(row[3])):
			miss.append("%s %s::%s" % [row[0], String(row[1]).get_file(), row[2]])
	print("    CHECKED %d surface lines" % SURFACES.size())
	ok(miss.is_empty(), "§7: a census surface does not show its text through the door: %s" % [miss])
	var found := {}
	for f in DirAccess.get_files_at("res://scripts"):
		if not String(f).ends_with(".gd"):
			continue
		var lines := preload("res://battle_source.gd").get_file_as_string("res://scripts/" + String(f)).split("\n")
		var fn := "(top)"
		for ln in lines:
			var l := String(ln)
			if l.begins_with("func ") or l.begins_with("static func "):
				fn = l.trim_prefix("static ").trim_prefix("func ").get_slice("(", 0)
				continue
			if l.strip_edges().begins_with("#") or l.strip_edges().begins_with("func ") or l.strip_edges().begins_with("static func "):
				continue
			var code := l.get_slice("#", 0)
			for k in READERS:
				if code.contains(String(k)):
					if not found.has(k):
						found[k] = []
					var key := "%s::%s" % [f, fn]
					if not (found[k] as Array).has(key):
						(found[k] as Array).append(key)
	var off: Array = []
	for k2 in READERS:
		var got: Array = found.get(k2, [])
		got.sort()
		var want: Array = (READERS[k2] as Array).duplicate()
		want.sort()
		if got != want:
			off.append("%s: %s, the census %s" % [k2, got, want])
	ok(off.is_empty(), "§7: the functions that read a card's or a rune's text are not the census's: %s" % [off])


# ── §8 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files are as this gate found them")
	for p in _player:
		var was: Array = _player[p]
		var now_has := FileAccess.file_exists(p)
		ok(now_has == bool(was[0]), "§8: %s %s" % [p, "appeared" if now_has else "vanished"])
		ok(not (now_has and bool(was[0])) or FileAccess.get_file_as_bytes(p) == was[1], "§8: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
