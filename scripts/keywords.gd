extends RefCounted
# ══ BATCH LQ — KEYWORDS: THE TIP IS THE WORD, NOT A SENTENCE ══════════════════════════════════════════════════════════════
#
# **THE DESIGNER's WORDS (14 December)**: *"rather than explaining in text that the runes or abilities synergyizes … lets tip the
# player to synergies with keywords. whenever the word "Bleed" appears in ability text or runes make it bold and red. we dont
# want to spell it out so plainly. part of what will contribute to a build will be the accumulation of one or types of keywords
# that work together across the heros runes and abilties"*.
#
# **A KEYWORD is a word a card's or a rune's own text already says, drawn in its family's colour and bold wherever that text is
# shown**, so a card that makes Bleed and a rune that cashes it in carry the same red word, and nothing says they go together.
# BLEED shipped first (LQ); BURN and BREAK joined at LT; the other six of the eight at feat/shared-mechanics (`FAMILIES` below). BLEED — the word and its forms (*bleeds*, *bleeding*, *bleedout*, *bled*) and *Blood Loss*, the status only a
# bleedout lays (so Pale Prey, whose text names Blood Loss and not Bleed, carries the family's red too — LQ's call). The next
# family is the designer's to name; a family is one row of `FAMILIES`.
#
# **THE ONE DOOR**: `bbcode(text)` is what every surface that shows an ability's or a rune's text renders — a RichTextLabel's
# text, or a hover through `tip(text)` (Godot's own tooltip is a plain Label and cannot colour one word, so a surface whose hover
# carries such text gets `give_tip(node)`, which sets `scripts/rich_tip.gd` on it). The text itself is never edited: the colour
# is added at the door, so a card's words stay the designer's and a figure the door resolves stays where it is. `check_lq` holds
# the door and every surface to it. **A reader takes it by `preload`** (`const Keywords := preload("res://scripts/keywords.gd")`,
# `look.gd`'s way): it has no `class_name`, because a class name is registered only when the editor rescans, and a game launched
# straight from a pull would not know it.

# Each family: its colour, and the patterns its words match (case set aside, whole words only, so an id like `bleed_build` or a
# word like *Bloodbond* is never caught).
const FAMILIES := {
	"bleed": {
		"color": Color(0.85, 0.3, 0.3),
		"patterns": ["bleed(?:s|ing|outs?)?", "bled", "blood loss"],
	},
	# BATCH LT — BURN (design/draft-and-builds.md §4): the word and its forms, in the Burn chip's orange (`STATUS_INFO`,
	# the colour its float text already wears). *Burn the Mage's own life* (Phoenix Rebirth) is drawn too: the one use of
	# the word in a card's text that is not the status (`docs/reports/LT.md`).
	"burn": {
		"color": Color(1.0, 0.55, 0.2),
		"patterns": ["burn(?:s|ing|ed)?"],
	},
	# BATCH LT — BREAK: the word, *Broken*, *Breaking* and the BREAKER mark, in the Broken chip's violet (the colour of the
	# Break float and the meter's start). NOT *breaks*: five of its seven uses in a card's text are a shield or a hold that
	# breaks (Divine Shield, Mantle, Shatter, Divine Presence, Last Howl), not the meter.
	"break": {
		"color": Color(0.8, 0.4, 1.0),
		"patterns": ["break(?:ing|ers?)?", "broken"],
	},
	# feat/shared-mechanics — THE OTHER SIX OF THE EIGHT (design/draft-and-builds.md §4). Each is the words a card or rune that
	# builds or feeds it already says; the colours are the batch's (the chips' where a chip exists: Poison's green, Barrier's
	# cyan for Ward, Renewal's green made paler so it is not Poison's) and the designer's to move (`docs/reports/LU.md`).
	"poison": {
		"color": Color(0.45, 0.8, 0.3),
		"patterns": ["poison(?:s|ed|ing)?"],
	},
	# CRIT: the word and *critical* (a *critical hit*, *critical strike*, *critical multiplier*).
	"crit": {
		"color": Color(1.0, 0.85, 0.25),
		"patterns": ["crit(?:s|ical(?:ly)?)?"],
	},
	# MULTI-HIT: no card says the word, so the family is the count of strikes the card names — *Three arrows*, *Six bolts*,
	# *3 shockwaves*, *Three brutal strikes* (one word between) — and *strike TWICE*, *land twice*.
	"multihit": {
		"color": Color(0.95, 0.5, 0.75),
		"patterns": ["multi-hits?",
			"(?:two|three|four|five|six|[2-8](?:-[2-8])?)(?: [a-z]+)? (?:hits|strikes|bolts|arrows|shots|cuts|shards|shockwaves|bites)",
			"(?:strikes?|lands?|hits?) twice"],
	},
	"retaliation": {
		"color": Color(0.85, 0.65, 0.45),
		"patterns": ["retaliat(?:e|es|ed|ing|ion)", "reflects?"],
	},
	# WARD: *ward* and its forms, a *barrier*, what an absorb does, and the two shields that are one (Divine Shield, a shield
	# charge) — not a bare *shield* (Shield Slam, Mana Shield, Shieldwall are no Ward).
	"ward": {
		"color": Color(0.40, 0.85, 0.95),
		"patterns": ["wards?", "warded", "barriers?", "absorb(?:s|ed)?", "divine shield", "shield charges?"],
	},
	"renewal": {
		"color": Color(0.6, 0.95, 0.75),
		"patterns": ["renewal", "regenerat(?:e|es|ion)"],
	},
}

static var _rx: RegEx = null
static var _rx_family: Array = []


static func _compile() -> void:
	if _rx != null:
		return
	var parts: PackedStringArray = []
	_rx_family = []
	for fam in FAMILIES:
		for p in (FAMILIES[fam] as Dictionary)["patterns"]:
			parts.append("(%s)" % String(p))
			_rx_family.append(String(fam))
	_rx = RegEx.new()
	_rx.compile("(?i)(?<![A-Za-z0-9_])(?:%s)(?![A-Za-z0-9_])" % "|".join(parts))


# The family a word belongs to, or "" (a word outside every family, or a phrase).
static func family_of(word: String) -> String:
	_compile()
	var m := _rx.search(word)
	if m == null or m.get_start() != 0 or m.get_end() != word.length():
		return ""
	for i in _rx_family.size():
		if m.get_string(i + 1) != "":
			return String(_rx_family[i])
	return ""


# Every keyword in `text`, in order: [family, the word as written].
static func found(text: String) -> Array:
	_compile()
	var out: Array = []
	for m in _rx.search_all(text):
		for i in _rx_family.size():
			if m.get_string(i + 1) != "":
				out.append([String(_rx_family[i]), m.get_string()])
				break
	return out


# `text` as BBCode: every `[` escaped, so nothing in a card's words is read as a tag, and every keyword bold in its family's
# colour. Plain text in, BBCode out; a RichTextLabel shows it, `get_parsed_text()` gives `text` back unchanged.
static func bbcode(text: String) -> String:
	_compile()
	var out := ""
	var at := 0
	for m in _rx.search_all(text):
		out += text.substr(at, m.get_start() - at).replace("[", "[lb]")
		var fam := ""
		for i in _rx_family.size():
			if m.get_string(i + 1) != "":
				fam = String(_rx_family[i])
				break
		out += "[b][color=#%s]%s[/color][/b]" % [(FAMILIES[fam]["color"] as Color).to_html(false), m.get_string().replace("[", "[lb]")]
		at = m.get_end()
	return out + text.substr(at).replace("[", "[lb]")


# A label that draws keywords, made to lay out as the plain Label it stands in for: the same font size for its bold, the same
# line spacing (a Label's `line_spacing`, a RichTextLabel's `line_separation`), sized to its words (`fit_content`), never
# scrolled, ignoring the mouse unless the caller says; a `color` of null keeps the theme's, as a Label with none set would.
# `set_words(r, text)` gives it its text; `get_parsed_text()` gives the plain text back.
static func rich(size: int, color: Variant = null, wrap := true) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	_like_a_label(r)
	if color != null:
		r.add_theme_color_override("default_color", color)
	return r


# A RichTextLabel sets `line_separation` under EVERY line, the last too, where a Label sets `line_spacing` only between lines:
# with the same figure the two wrap to the same lines and a rich label stands `LINE_SPACING` (3 px) taller, under its last line
# (LQ measured it; a negative margin cannot take it back — Godot reads one as *unset*).
static func _like_a_label(r: RichTextLabel) -> void:
	r.add_theme_constant_override("line_separation", LINE_SPACING)


# Puts `text` in a label `rich` made, keywords drawn.
static func set_words(r: RichTextLabel, text: String) -> void:
	r.text = bbcode(text)


# A Label's line spacing in the default theme, which a rich label copies so a line of each stands as tall.
const LINE_SPACING := 3


# A hover for `text`: a RichTextLabel sized to its lines, as Godot's own tooltip sizes a Label — never wrapped, because the
# hand-written `\n` in a card's text is what keeps a hover narrow (CLAUDE.md, *`\n` IS LOAD-BEARING IN TOOLTIPS*). It takes
# the font, size and colour Godot's own tooltip would have had on `from` (its theme's `TooltipLabel`: the fight's, `look.gd`'s,
# or the default), so the hover changes in nothing but its keywords.
static func tip(text: String, from: Control = null) -> Control:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.scroll_active = false
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_like_a_label(r)
	if from != null:
		var f: Font = from.get_theme_font("font", "TooltipLabel")
		var fs: int = from.get_theme_font_size("font_size", "TooltipLabel")
		r.add_theme_font_override("normal_font", f)
		r.add_theme_font_override("bold_font", _bold(f))
		r.add_theme_font_size_override("normal_font_size", fs)
		r.add_theme_font_size_override("bold_font_size", fs)
		r.add_theme_color_override("default_color", from.get_theme_color("font_color", "TooltipLabel"))
		r.add_theme_constant_override("line_separation", from.get_theme_constant("line_spacing", "TooltipLabel"))
	r.text = bbcode(text)
	return r


# The bold of `f`, as the default theme makes its own: the same font, emboldened 1.2.
static var _bolds := {}
static func _bold(f: Font) -> Font:
	if not _bolds.has(f):
		var v := FontVariation.new()
		v.base_font = f
		v.variation_embolden = 1.2
		_bolds[f] = v
	return _bolds[f]


# How much wider `text`'s keywords draw in bold at `size`, at most — what a clipper that measures plain text (`_pk_clip`,
# `Look.clip`) takes off its width, so the bold never pushes a word onto a line the clip did not count. LQ measured 1–2 px a
# keyword at 11; this allows a fifth of the size, rounded up.
static func slack(text: String, size: int) -> float:
	return float(found(text).size() * ceili(size * 0.2))


# Gives `node` the keyword hover (`scripts/rich_tip.gd`) and returns it. A node that already carries a script keeps it (none of
# the surfaces LQ reaches does, and `check_lq` asserts every one of them carries this one).
static func give_tip(node: Control) -> Control:
	if node.get_script() == null:
		node.set_script(load(TIP_SCRIPT))
	return node


const TIP_SCRIPT := "res://scripts/rich_tip.gd"
