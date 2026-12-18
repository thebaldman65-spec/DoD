# BATCH KM — FOCUS FIRE's RANGED UNITS, AN ATTACK's RANGE SAID, A BIGGER AND BOLDER ATTACK LINE, A TIER ON THE HOVER, ALPHA's
# TIER 3 ENEMY, AND THE TWO ZONES' OWN ART (the designer's message in conversation, 28 November; KM's work folder,
# `RECORD_KM.md`).
#
# What this gate asserts, section by section (`docs/reports/KM.md` has the working):
#
#   §1  FOCUS FIRE IS EVERY RANGED UNIT's: its words name ranged units and no archer; in a Poison Volley fight every ranged
#       body aims at the most-poisoned hero and wears the chip, a melee body neither; a ranged mender's blow on that hero
#       lands `FOCUS_FIRE_PCT` harder and is said, a melee body's does not.
#   §2  AN ENEMY ATTACK's HOVER SAYS RANGED OR MELEE: every kind's every move aimed at the heroes says the one its body's
#       `is_ranged` reads, and a move aimed at its own side says neither.
#   §3  THE ATTACK LINE, BIGGER AND BOLDER: a move's line is set larger than KL's 9 and thickened, its row holds the font's
#       line, no kind's move declared alone is trimmed by its label; a line a spend rides takes one size down to fit, 10 and
#       no further (the plate's floor, II §0.5), or its short form, the spend's mark alone (since KN: it trimmed until then,
#       27 of 44 at 11), so none trims at the size it is set, and every one's hover names both (JL §1); and the tallest
#       warband's stack (six plates, one with a Rage bar) ends above the DEBUG menu.
#   §4  THE TIER ON THE HOVER: every kind's plate hover and target hover open with its name and its tier in parentheses —
#       the kind's power for tiers 1 to 3, *Elite* and *Boss* otherwise — and a hero's with its name alone.
#   §5  ALPHA IS A TIER 3 ENEMY's: its words name a tier 3 enemy and no brute; its chip, its blow and its Daze read the tier,
#       each shown by a fight with two kinds' powers changed (the Orc Hexer at 3, the Orc Brute at 2): the brute's blow lands
#       harder and the hexer's does not, and the hexer's fall Dazes the rest.
#   §6  THE TWO ZONES' OWN ART: a Frozen Plains and a Drowned Barrow fight draw their own art, untinted; the Forest's fight its
#       own; the tint dictionary the map and the event screen read still holds both zones (the screens are not drawn here).
#       It holds `check_kl` §7's battle half since KM (HH §2: the note at both ends).
#   §7  The player's files are as this gate found them.
#   §8  THE WORDS MATCH THE GAME (since KN, the designer's cleanup, 29 November): Pack Tactics' words name its skirmishers
#       and snipers and no archer, and its chip marks exactly those bodies; a Brand's and a Silence's chip says the turns it
#       binds — before its bearer's turn, inside it once its clock has ticked, after it, and on a Fleeting hero — and its own
#       words name no turn, while another (an Exposed) says its clock; the intent hover of the move that lays one counts a
#       Fleeting fight's cut; a taunted body
#       of a Blood in the Water warband says nothing pulls it, and no glossary line beside it says it must; a Swarm body's
#       taunt says what it always said; the glossary's taunt says Blood in the Water ignores it; and Goading Roar's words say
#       its cut pays while his taunt lasts and he stands.
#   §9  A FLEETING FIGHT's CUT, IN THE HOVER (since KO): on a Fleeting fight every status line of every kind's every move
#       counts the bargain's cut — a Brand and a Silence the turns they bind, every other status the turns the fight lays it —
#       and the bargain's own words follow the card's wherever the line moved or the card's words state two or more turns, a
#       Brand's and a Silence's saying what it binds here; off a Fleeting fight neither moves; and on a fight laid Fleeting from
#       its start, what the hover counts is what the door lays.
#   §10 A FLEETING FIGHT's TURNS, IN THE LOG (since KP): every log line of the game's scripts that states a count of turns
#       in figures or number words either counts by the door's own cut (`laid_turns`, which `add_status` lays by, in its
#       words) or reads a clock, or is named here as a count of something else —
#       turns consumed or taken off a body, turns held or past, a cooldown's, a clock set without the door; the door's count
#       is what `add_status` lays, written out on a Fleeting body and off one; and on a fight laid Fleeting, every card with
#       a special the twelve specs hold is cast at a Good grade, every enemy move's status laid through the door and every
#       own-side move cast, and each turn count the lines a cast writes ("for N turns", "(N turns)") is a clock that cast
#       laid. A Perfect's, a talent's and a rune's lines are held by the census alone; *a turn* and *next turn* it cannot read.
#
# What it cannot assert, said so it is not mistaken for coverage: whether a player reads the bigger line as easier, and
# whether the new art sits well behind the plates — the designer's eye, not a gate's.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SCRATCH_PROFILE := "user://km_profile.json"
const SCRATCH_RELICS := "user://km_relics.json"
const KL_INTENT_FONT := 9                     # the attack line's size before KM
const ART := {"The Frozen Plains": "res://assets/backgrounds/battle_background_frozen_plains.png",
	"The Drowned Barrow": "res://assets/backgrounds/battle_background_drowned_barrow.png",
	"Forest of Old": "res://assets/backgrounds/battle_background_1.png"}

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KM — FOCUS FIRE's RANGED UNITS, AN ATTACK's RANGE SAID, A BIGGER ATTACK LINE, A TIER ON THE HOVER, ALPHA, THE ART")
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
	await _s1_focus_fire()
	await _s2_to_s4_every_kind()
	await _s5_alpha()
	await _s6_art()
	await _s8_the_words()
	await _s9_fleeting_cut()
	await _s10_the_log()
	Engine.time_scale = 1.0
	_s7_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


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


func _new_run(difficulty := "standard") -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], difficulty)
	_run.specs_chosen = true
	_run.active = true
	_run.rune_bag = []
	_run.pending_rune_drops = []
	_run.party_runes = []
	_run.pending_item_offers = []
	_run.items = {}


func _battle(theme: String, kinds: Array, zone := "", difficulty := "standard") -> Node:
	_new_run(difficulty)
	if zone != "":
		_run.zone_name = zone
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Gate.enter_battle(self, {"type": "fight", "theme": theme, "enemies": kinds.duplicate()})
	await Gate.frames(self, 8)
	Engine.time_scale = 1.0
	var s: Node = current_scene
	for u in s.get("heroes") + s.get("enemies"):
		u.no_cover = 1
		u.parry_chance = 0.0
		u.block_chance = -10.0
		u.crit_bonus = -1.0
	return s


func _end(s: Node) -> void:
	s.queue_free()
	await Gate.frames(self, 2)


func _body(s: Node, kind: String, nth := 0) -> BattleUnit:
	var seen := 0
	for e in s.get("enemies"):
		if (e as BattleUnit).enemy_kind == kind:
			if seen == nth:
				return e
			seen += 1
	return null


func _logtext(s: Node) -> String:
	return (s.get("history") as RichTextLabel).get_parsed_text()


func _chip(u: BattleUnit, id: String) -> String:
	var c: Dictionary = u.display_chip(id)
	return String(c.get("short", "")) if not c.is_empty() else ""


func _combo_words(s: Node, theme: String) -> String:
	return String(((s.get("KJ_COMBOS") as Dictionary)[theme] as Array)[1]).replace("\n", " ")


# The declared line and its hover, as the plate draws them, for a move (and a spend beside it, when one is given).
func _declare(s: Node, u: BattleUnit, ab: Ability, sp: Ability = null) -> Label:
	var heroes: Array = s.get("heroes")
	u.intent = {"ability": ab, "target": heroes[0], "turns": 1, "support": false, "message": "", "logs": [],
		"category": String(s.call("_intent_category", u, ab))}
	if sp != null:
		u.intent["spend"] = {"ability": sp}
	s.call("_refresh_intent_plate", u)
	return u.get("_intent_label") as Label


# ── §1 — FOCUS FIRE ──────────────────────────────────────────────────────────────────────────────────────────────────────

func _s1_focus_fire() -> void:
	print("\n§1 — Focus Fire is every ranged unit's: its words, its aim, its chip, its blow")
	var s := await _battle("Poison Volley", ["archer", "totemist", "raider"])
	ok(String(s.get("_kj_combo")) == "Poison Volley", "§1: the fight's combo is '%s', not Poison Volley" % String(s.get("_kj_combo")))
	var words := _combo_words(s, "Poison Volley")
	ok(words.contains("Every ranged unit aims at the hero with the most Poison") and words.contains("more from ranged units."),
		"§1: Focus Fire's words do not name ranged units: '%s'" % words)
	ok(not words.to_lower().contains("archer"), "§1: Focus Fire's words still name an archer: '%s'" % words)
	var heroes: Array = s.get("heroes")
	var marked: BattleUnit = heroes[2]
	s.call("_apply_status", marked, "poison", 3, 0, 0, _body(s, "archer"))
	var wrong: Array = []
	var ranged_n := 0
	for e in s.get("enemies"):
		var u: BattleUnit = e
		var aim: Array = s.call("_kj_aim", u, s.call("_hero_side"))
		var chipped := u.has_display_chip("kl_combo")
		if u.is_ranged:
			ranged_n += 1
			if aim != [marked] or not chipped:
				wrong.append("%s (ranged): aim %s, chip %s" % [u.enemy_kind, aim.map(func(h): return h.unit_name), chipped])
		elif not aim.is_empty() or chipped:
			wrong.append("%s (melee): aim %s, chip %s" % [u.enemy_kind, aim.map(func(h): return h.unit_name), chipped])
	print("    ranged bodies %d of %d" % [ranged_n, (s.get("enemies") as Array).size()])
	ok(ranged_n == 2 and wrong.is_empty(), "§1: Focus Fire's aim or chip is not every ranged body's and no melee body's: %s" % [wrong])
	var tm := _body(s, "totemist")
	var rd := _body(s, "raider")
	var pct: float = s.get("FOCUS_FIRE_PCT")
	var m_tm: float = s.call("_kj_out_mult", tm, marked, tm.abilities[0])
	var m_rd: float = s.call("_kj_out_mult", rd, marked, rd.abilities[0])
	print("    the Totemist's blow on the most poisoned x%.3f, the Raider's x%.3f" % [m_tm, m_rd])
	ok(is_equal_approx(m_tm, 1.0 + pct), "§1: a ranged mender's blow on the most-poisoned hero is x%.3f, not x%.3f" % [m_tm, 1.0 + pct])
	ok(is_equal_approx(m_rd, 1.0), "§1: a melee body's blow on the most-poisoned hero is x%.3f, not x1.000" % m_rd)
	ok(_logtext(s).contains("Focus Fire: %s takes %d%% more from the ranged units, the most poisoned" % [marked.unit_name,
		int(round(pct * 100))]), "§1: a Focus Fire blow is not said as the ranged units'")
	await _end(s)


# ── §2 to §4 — EVERY KIND: ITS ATTACKS' RANGE, ITS ATTACK LINE, ITS TIER ────────────────────────────────────────────────────

func _s2_to_s4_every_kind() -> void:
	print("\n§2 — every enemy attack's hover says Ranged or Melee; §3 — the attack line; §4 — the tier on the hover")
	var kinds: Array = Enemies.kinds()
	kinds.sort()
	var range_bad: Array = []
	var range_n := 0
	var own_side_n := 0
	var trims: Array = []
	var spend_trims := 0
	var spend_bad: Array = []
	var spend_n := 0
	var spend_sizes := {}
	var spend_shorts: Array = []
	var lines_n := 0
	var tier_bad: Array = []
	var tier_n := 0
	var font_seen: Array = []
	var i := 0
	while i < kinds.size():
		var group: Array = kinds.slice(i, i + 4)
		# at Ruin, the highest rung, so the end boss's whole kit is read (`Enemies.config` drops a move above the rung)
		var s := await _battle("Warband", group, "", "ruin")
		for e in s.get("enemies"):
			var u: BattleUnit = e
			# §4 — the hover's first line, as the plate and the target zone carry it
			var roles: Array = Enemies.roles(u.enemy_kind)
			var tag := " (Boss)" if roles.has("boss") else (" (Elite)" if roles.has("elite")
				else " (Tier %d)" % Enemies.power(u.enemy_kind))
			var want := u.unit_name + tag
			var plate_tip := String((u.get("_plate_panel") as Control).tooltip_text).split("\n")[0]
			var zone_tip := String((u.get("_target_btn") as Control).tooltip_text).split("\n")[0]
			tier_n += 1
			if plate_tip != want or zone_tip != want:
				tier_bad.append("%s: '%s' / '%s', want '%s'" % [u.enemy_kind, plate_tip, zone_tip, want])
			for ab in u.abilities:
				var lbl := _declare(s, u, ab)
				var hover := String(lbl.tooltip_text)
				var sid := String(ab.applies_status.get("id", ""))
				var at_heroes: bool = ab.target != Ability.Target.ALLY and (ab.damage > 0 or ab.pressure > 0 or sid != "")
				var says_r := hover.contains("Ranged attack")
				var says_m := hover.contains("Melee attack")
				if at_heroes:
					range_n += 1
					if says_r != u.is_ranged or says_m == u.is_ranged:
						range_bad.append("%s's %s (ranged %s): ranged %s, melee %s" % [u.enemy_kind, ab.display_name, u.is_ranged,
							says_r, says_m])
				else:
					own_side_n += 1
					if says_r or says_m:
						range_bad.append("%s's %s aims at its own side and says a range" % [u.enemy_kind, ab.display_name])
				lines_n += 1
				if _trimmed(lbl):
					trims.append("%s's %s" % [u.enemy_kind, ab.display_name])
				if font_seen.is_empty():
					# the line's foot, as drawn, against the top of the chip row the plate lays under it (a label grows to its
					# font's line whatever row it is given, so the row is read where it ends, never off the label's own height)
					var chips_v: Variant = u.get("_chips_root")
					font_seen = [lbl.get_theme_font("font"), lbl.get_theme_font_size("font_size"), lbl.position.y + lbl.size.y,
						(chips_v as Node2D).position.y if chips_v is Node2D else -1.0]
			for sp in u.abilities:
				if not String(sp.special).begins_with("malice_"):
					continue
				for ab2 in u.abilities:
					if ab2 == sp:
						continue
					var lbl2 := _declare(s, u, ab2, sp)
					lines_n += 1
					spend_n += 1
					var sz2: int = lbl2.get_theme_font_size("font_size")
					spend_sizes[sz2] = int(spend_sizes.get(sz2, 0)) + 1
					if not lbl2.text.contains(sp.display_name):
						spend_shorts.append("%s: '%s'" % [u.enemy_kind, lbl2.text])
					if _trimmed(lbl2):
						spend_trims += 1
					var tip2 := String(lbl2.tooltip_text)
					if not (tip2.contains("First, free: %s" % sp.display_name) and tip2.contains("Then: %s" % ab2.display_name)):
						spend_bad.append("%s's %s beside %s" % [u.enemy_kind, ab2.display_name, sp.display_name])
		await _end(s)
		i += 4
	print("    CHECKED %d attacks at the heroes and %d moves at their own side; %d declared lines; %d hover titles of %d kinds" % [
		range_n, own_side_n, lines_n, tier_n, kinds.size()])
	ok(range_n > 0 and own_side_n > 0, "§2: the walk read %d attacks and %d own-side moves" % [range_n, own_side_n])
	ok(range_bad.is_empty(), "§2: an attack's hover does not say its range as its body reads it: %s" % [range_bad.slice(0, 6)])
	# §3 — the line's font, size and row; no trim
	var fsize: int = int(font_seen[1]) if font_seen.size() == 4 else 0
	var font: Variant = font_seen[0] if font_seen.size() == 4 else null
	var line_foot: float = float(font_seen[2]) if font_seen.size() == 4 else 0.0
	var chips_top: float = float(font_seen[3]) if font_seen.size() == 4 else -1.0
	print("    the attack line: size %d, font %s, its foot at %.1f, the chip row at %.1f" % [fsize, str(font), line_foot, chips_top])
	ok(fsize > KL_INTENT_FONT, "§3: the attack line's size is %d, not larger than KL's %d" % [fsize, KL_INTENT_FONT])
	ok(font is FontVariation and (font as FontVariation).variation_embolden > 0.0,
		"§3: the attack line's font is not thickened: %s" % str(font))
	ok(font is Font and chips_top >= 0.0 and line_foot <= chips_top,
		"§3: the attack line's row does not hold its font's line: its foot at %.1f, the chip row at %.1f" % [line_foot, chips_top])
	print("    lines a spend rides: %d, set at sizes %s; %d in the short form %s; %d trimmed at the size set" % [spend_n,
		spend_sizes, spend_shorts.size(), spend_shorts.slice(0, 6), spend_trims])
	ok(lines_n > kinds.size() and trims.is_empty(), "§3: %d moves declared alone are trimmed: %s" % [trims.size(), trims.slice(0, 6)])
	ok(spend_n > 0 and spend_trims == 0, "§3: %d of %d lines a spend rides trim at the size they are set" % [spend_trims, spend_n])
	# the line's sizes: 11, the attack line's, and one size down, 10 (`BattleUnit.PLATE_INTENT_FONT_MIN`, the plate's floor)
	var size_bad: Array = spend_sizes.keys().filter(func(z): return int(z) < 10 or int(z) > 11)
	ok(size_bad.is_empty(), "§3: a line a spend rides is set at %s, outside 10 to 11" % [size_bad])
	ok(spend_bad.is_empty(), "§3: a line a spend rides has a hover that does not name both: %s" % [spend_bad.slice(0, 6)])
	# §4
	ok(tier_n == kinds.size() and tier_bad.is_empty(), "§4: a hover does not name its kind's tier: %s" % [tier_bad.slice(0, 6)])
	# §3 — the tallest warbands the recipes field (six bodies, one and two with a Rage bar) stand under the MALICE row and above
	# the DEBUG menu, each plate under the last
	for six in [["chief", "raider", "raider", "raider", "raider", "raider"], ["chief", "rimeclad_warlord", "raider", "raider", "raider", "raider"]]:
		var s6 := await _battle("Warband", six)
		var span: Vector2 = s6.get("_enemy_stack_span")
		var head_foot: float = float(s6.get("MALICE_HEAD_Y")) + float(s6.get("MALICE_HEAD_H"))
		var overlaps := 0
		var prev_foot := -1.0
		for e6 in s6.get("enemies"):
			var pr: Rect2 = (e6.get("_plate_panel") as Control).get_global_rect()
			if pr.position.y < prev_foot:
				overlaps += 1
			prev_foot = pr.end.y
		print("    six plates, %d with Rage: the stack from %.1f to %.1f, the MALICE row's foot %.0f, %d plates over the last" % [
			six.count("chief") + six.count("rimeclad_warlord"), span.x, span.y, head_foot, overlaps])
		ok((s6.get("enemies") as Array).size() == 6 and span.y <= 678.0 - 4.0 + 0.01 and span.x >= head_foot and overlaps == 0,
			"§3: six plates stand from %.1f to %.1f, not between the MALICE row's foot (%.0f) and the DEBUG menu's top less the gap (674), or overlap (%d)" % [
			span.x, span.y, head_foot, overlaps])
		await _end(s6)
	var s2 := await _battle("Warband", ["raider"])
	var hero: BattleUnit = (s2.get("heroes") as Array)[0]
	var hero_tip := String((hero.get("_plate_panel") as Control).tooltip_text).split("\n")[0]
	ok(hero_tip == hero.unit_name, "§4: a hero's hover opens '%s', not its name alone" % hero_tip)
	await _end(s2)


func _trimmed(lbl: Label) -> bool:
	var f: Font = lbl.get_theme_font("font")
	return f.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, lbl.get_theme_font_size("font_size")).x > lbl.size.x


# ── §5 — ALPHA ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s5_alpha() -> void:
	print("\n§5 — Alpha is a tier 3 enemy's: its words, its chip, its blow, its Daze, and the tier read, not the role")
	var s := await _battle("Monster Den", ["brute", "raider", "hexer"])
	var words := _combo_words(s, "Monster Den")
	ok(words.contains("While a tier 3 enemy stands") and words.contains("When the last tier 3 enemy falls"),
		"§5: Alpha's words do not name a tier 3 enemy: '%s'" % words)
	ok(not words.to_lower().contains("brute"), "§5: Alpha's words still name a brute: '%s'" % words)
	var br := _body(s, "brute")
	var rd := _body(s, "raider")
	var h: BattleUnit = (s.get("heroes") as Array)[1]
	var pct: float = s.get("ALPHA_PCT")
	ok(_chip(rd, "kl_combo") == "+%d%%" % int(round(pct * 100)) and not br.has_display_chip("kl_combo"),
		"§5: Alpha's chip reads '%s' on the raider and stands %s on the brute" % [_chip(rd, "kl_combo"), br.has_display_chip("kl_combo")])
	var m: float = s.call("_kj_out_mult", rd, h, rd.abilities[0])
	ok(is_equal_approx(m, 1.0 + pct), "§5: a raider's blow beside a tier 3 enemy is x%.3f, not x%.3f" % [m, 1.0 + pct])
	ok(_logtext(s).contains("Alpha: Orc Raider strikes %d%% harder while a tier 3 enemy stands" % int(round(pct * 100))),
		"§5: an Alpha blow is not said as a tier 3 enemy's")
	br._die()
	await Gate.frames(self, 2)
	ok(rd.has_status("dazed") and _body(s, "hexer").has_status("dazed"), "§5: the last tier 3 enemy fell and the rest are not Dazed")
	ok(_logtext(s).contains("Alpha: the last tier 3 enemy falls"), "§5: the last tier 3 enemy's fall is not said")
	await _end(s)
	# THE TIER, NOT THE ROLE — constructed (every tier-3 kind is a brute today): the Orc Hexer at power 3 for one fight counts,
	# and the Orc Brute at power 2 does not.
	var data: Dictionary = Enemies._load()
	var hexer_p: Variant = (data["hexer"] as Dictionary)["power"]
	var brute_p: Variant = (data["brute"] as Dictionary)["power"]
	(data["hexer"] as Dictionary)["power"] = 3
	(data["brute"] as Dictionary)["power"] = 2
	var s3 := await _battle("Monster Den", ["brute", "raider", "hexer"])
	var rd3 := _body(s3, "raider")
	var hx3 := _body(s3, "hexer")
	var br3 := _body(s3, "brute")
	var hexer_counts := _chip(rd3, "kl_combo") == "+%d%%" % int(round(pct * 100)) and not hx3.has_display_chip("kl_combo")
	var brute_out := br3.has_display_chip("kl_combo")
	var h3: BattleUnit = (s3.get("heroes") as Array)[1]
	var m_br3: float = s3.call("_kj_out_mult", br3, h3, br3.abilities[0])
	var m_hx3: float = s3.call("_kj_out_mult", hx3, h3, hx3.abilities[0])
	hx3._die()
	await Gate.frames(self, 2)
	var dazed3 := rd3.has_status("dazed") and br3.has_status("dazed")
	(data["hexer"] as Dictionary)["power"] = hexer_p
	(data["brute"] as Dictionary)["power"] = brute_p
	ok(hexer_counts, "§5: a tier-3 kind that is no brute does not count for Alpha (the raider's chip '%s', the hexer's %s)" % [
		_chip(rd3, "kl_combo"), hx3.has_display_chip("kl_combo")])
	ok(brute_out, "§5: a brute at tier 2 still counts for Alpha (it wears no chip of the rest)")
	print("    powers changed: the brute's blow x%.3f, the hexer's x%.3f" % [m_br3, m_hx3])
	ok(is_equal_approx(m_br3, 1.0 + pct), "§5: a brute at tier 2 beside a tier-3 hexer strikes x%.3f, not x%.3f" % [m_br3, 1.0 + pct])
	ok(is_equal_approx(m_hx3, 1.0), "§5: a tier-3 hexer strikes x%.3f beside a tier-2 brute, not x1.000" % m_hx3)
	ok(dazed3, "§5: the last tier-3 body (a hexer) fell and the rest are not Dazed")
	await _end(s3)
	ok(int(Enemies.power("hexer")) == 2 and int(Enemies.power("brute")) == 3, "§5: the changed powers were not put back")


# ── §6 — THE TWO ZONES' OWN ART ──────────────────────────────────────────────────────────────────────────────────────────

func _s6_art() -> void:
	print("\n§6 — the Frozen Plains and the Drowned Barrow fight on their own art, untinted")
	for zone in ART:
		var s := await _battle("Warband", ["raider"], zone)
		var path := ""
		var tint := Color(0, 0, 0, 0)
		var size := Vector2.ZERO
		for c in s.get_children():
			if c is Sprite2D and (c as Sprite2D).texture != null \
					and String((c as Sprite2D).texture.resource_path).contains("backgrounds/"):
				path = (c as Sprite2D).texture.resource_path
				tint = (c as Sprite2D).modulate
				size = (c as Sprite2D).texture.get_size()
		print("    %s: %s, %s, %s" % [zone, path, str(size), str(tint)])
		ok(path == String(ART[zone]), "§6: a fight in %s draws '%s', not %s" % [zone, path, ART[zone]])
		ok(tint == Color.WHITE, "§6: a fight in %s has its art tinted %s" % [zone, str(tint)])
		ok(size == Vector2(1672, 941), "§6: a fight in %s has art of %s, not 1672x941" % [zone, str(size)])
		await _end(s)
	var tints_v: Variant = _run.get("PLACEHOLDER_TINT")
	var tints: Dictionary = tints_v if tints_v is Dictionary else {}
	ok(tints.has("The Frozen Plains") and tints.has("The Drowned Barrow"),
		"§6: the map's and the event screen's tint no longer holds both zones: %s" % [tints.keys()])



# ── §8 — THE WORDS MATCH THE GAME ────────────────────────────────────────────────────────────────────────────────────────

# The tooltip of the newest chip on a body's plate whose words hold `word` ("" where none does).
func _tip(u: BattleUnit, word: String) -> String:
	var out := ""
	var root_v: Variant = u.get("_chips_root")
	if root_v is Node:
		for c in (root_v as Node).get_children():
			if c is Control and not (c as Node).is_queued_for_deletion() and String((c as Control).tooltip_text).contains(word):
				out = String((c as Control).tooltip_text)
	return out


func _s8_the_words() -> void:
	print("\n§8 — Pack Tactics' words, a Brand's and a Silence's turns, a taunt Blood in the Water refuses")
	var s := await _battle("Swarm", ["raider", "hexer", "shaman"])
	ok(String(s.get("_kj_combo")) == "Swarm", "§8: the fight's combo is '%s', not Swarm" % String(s.get("_kj_combo")))
	var words := _combo_words(s, "Swarm")
	ok(words.contains("Each skirmisher and sniper of the warband"), "§8: Pack Tactics' words do not name its skirmishers and snipers: '%s'" % words)
	ok(not words.to_lower().contains("archer"), "§8: Pack Tactics' words still name an archer: '%s'" % words)
	var chip_bad: Array = []
	var chipped := 0
	for e in s.get("enemies"):
		var u: BattleUnit = e
		var roles: Array = Enemies.roles(u.enemy_kind)
		var named: bool = roles.has("skirmisher") or roles.has("sniper")
		if u.has_display_chip("kl_combo"):
			chipped += 1
		if u.has_display_chip("kl_combo") != named:
			chip_bad.append("%s %s: chip %s" % [u.enemy_kind, roles, u.has_display_chip("kl_combo")])
	print("    Pack Tactics: '%s'; %d of 3 bodies chipped" % [words, chipped])
	ok(chipped == 2 and chip_bad.is_empty(), "§8: Pack Tactics' chip does not mark exactly its skirmishers and snipers: %s" % [chip_bad])
	# a Brand's and a Silence's chip through a turn; an Exposed beside them says its clock
	var heroes: Array = s.get("heroes")
	var h: BattleUnit = heroes[0]
	var hx := _body(s, "hexer")
	s.call("_apply_status", h, "branded", 4, 0, 0, hx)
	s.call("_apply_status", h, "silenced", 2, 0, 0, hx)
	s.call("_apply_status", h, "exposed", 4, 0, 0, hx)
	await Gate.frames(self, 2)
	var laid := [_tip(h, "Branded"), _tip(h, "Silenced"), _tip(h, "Exposed")]
	h.set_plate_active(true)
	h.tick_statuses()
	await Gate.frames(self, 2)
	var inside := [_tip(h, "Branded"), _tip(h, "Silenced")]
	h.set_plate_active(false)
	await Gate.frames(self, 2)
	var after := [_tip(h, "Branded"), _tip(h, "Silenced")]
	for row in [["laid", laid], ["inside its turn", inside], ["after it", after]]:
		print("    %s: %s" % [row[0], " | ".join((row[1] as Array).map(func(t): return String(t).get_slice("\n", 0)))])
	ok(laid[0].contains("Branded (on its next 3 turns)"), "§8: a Brand laid for 4 does not say the 3 turns it binds: '%s'" % laid[0].get_slice("\n", 0))
	ok(laid[1].contains("Silenced (on its next turn)"), "§8: a Silence laid for 2 does not say the turn it binds: '%s'" % laid[1].get_slice("\n", 0))
	ok(laid[2].contains("Exposed (4 turns left)"), "§8: an Exposed no longer says its clock: '%s'" % laid[2].get_slice("\n", 0))
	ok(inside[0].contains("Branded (this turn and its next 2)") and inside[1].contains("Silenced (this turn)"),
		"§8: inside its bearer's turn a Brand and a Silence do not say the turns they bind: '%s' / '%s'" % [inside[0].get_slice("\n", 0),
		inside[1].get_slice("\n", 0)])
	ok(not (laid[1] + inside[1] + after[1]).contains("next turn,") and not (laid[1] + inside[1] + after[1]).contains("On its next turn"),
		"§8: a Silence's chip still names its next turn below its head: '%s'" % laid[1].replace("\n", " / "))
	ok(after[0].contains("Branded (on its next 2 turns)") and after[1].contains("Silenced (fades before its next turn)"),
		"§8: after its bearer's turn a Brand and a Silence do not say the turns they bind: '%s' / '%s'" % [after[0].get_slice("\n", 0),
		after[1].get_slice("\n", 0)])
	var fl: BattleUnit = heroes[2]
	fl.mod_status_turns = -int(_run.FLEETING_TURNS)
	s.call("_apply_status", fl, "branded", 4, 0, 0, hx)
	await Gate.frames(self, 2)
	var fl_tip := _tip(fl, "Branded")
	ok(fl_tip.contains("Branded (fades before its next turn)"), "§8: a Brand a Fleeting hero takes for 1 does not say it binds no turn: '%s'" % fl_tip.get_slice("\n", 0))
	fl.mod_status_turns = 0
	# a taunt on a Swarm body: what it always said
	s.call("_apply_status", _body(s, "raider"), "mocked", 2, 0, 0, h)
	await Gate.frames(self, 2)
	var sw_tip := _tip(_body(s, "raider"), "Mocked")
	ok(sw_tip.contains("Must attack the taunter.") and not sw_tip.contains("ignores taunts"),
		"§8: a Swarm body's taunt does not say it must attack the taunter: '%s'" % sw_tip.replace("\n", " / "))
	await _end(s)
	# the intent hover of the move that lays a Brand, on a hero and on a Fleeting one
	var s2 := await _battle("Warband", ["blightcap"])
	var bc := _body(s2, "blightcap")
	var rot: Ability = null
	for ab in bc.abilities:
		if String(ab.applies_status.get("id", "")) == "branded":
			rot = ab
	ok(rot != null, "§8: the premise — the Blightcap carries a move that lays a Brand")
	if rot != null:
		var plain := String(_declare(s2, bc, rot).tooltip_text)
		_run.pending_modifier = "fleeting"
		var fleet := String(_declare(s2, bc, rot).tooltip_text)
		_run.pending_modifier = ""
		print("    %s's hover: '%s'; on a Fleeting hero: '%s'" % [rot.display_name, _line_of(plain, "Applies"), _line_of(fleet, "Applies")])
		ok(plain.contains("Applies Branded on that hero's next 3 turns"), "§8: a Brand's hover does not say the 3 turns it binds: '%s'" % _line_of(plain, "Applies"))
		ok(fleet.contains("Applies Branded, which fades before that hero's next turn"),
			"§8: a Brand's hover on a Fleeting hero does not say it binds no turn: '%s'" % _line_of(fleet, "Applies"))
	await _end(s2)
	# a taunt on a body of a Blood in the Water warband
	var s3 := await _battle("Rage Company", ["chief", "raider", "raider"])
	ok(String(s3.get("_kj_combo")) == "Rage Company", "§8: the fight's combo is '%s', not Rage Company" % String(s3.get("_kj_combo")))
	var rc := _body(s3, "raider")
	s3.call("_apply_status", rc, "mocked", 2, 0, 0, (s3.get("heroes") as Array)[0])
	await Gate.frames(self, 2)
	var rc_tip := _tip(rc, "Mocked")
	print("    a Blood in the Water body's taunt: '%s'" % rc_tip.replace("\n", " / "))
	ok(rc_tip.contains("ignores taunts") and rc_tip.contains("Blood in the Water"),
		"§8: a Blood in the Water body's taunt does not say nothing pulls it: '%s'" % rc_tip.replace("\n", " / "))
	ok(rc_tip != "" and not rc_tip.contains("Must attack the taunter"),
		"§8: a Blood in the Water body's taunt says it must attack the taunter: '%s'" % rc_tip.replace("\n", " / "))
	await _end(s3)
	# the glossary's taunt, and Goading Roar's words
	var gloss := preload("res://battle_source.gd").get_file_as_string("res://data/glossary.json")
	ok(gloss.contains("A warband with Blood in the Water ignores taunts."), "§8: the glossary's taunt does not say Blood in the Water ignores it")
	var runes := preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	ok(runes.contains("Enemies Mocked by the Warrior deal") and runes.contains("less damage while the Warrior stands.") and not runes.contains("while they must attack him"),
		"§8: Goading Roar's words do not say its cut pays while his taunt lasts and he stands")


# ── §9 — A FLEETING FIGHT's CUT, IN THE HOVER (since KO) ─────────────────────────────────────────────────────────────────

# Every kind's every move at Ruin, alone and beside each spend its body can buy, declared off a Fleeting fight and on one: the
# status line names the data's turns off it and the cut turns on it (a Brand and a Silence the turns they bind), and the
# bargain's words follow the card's on it exactly where the line moved or the card's words state two or more turns, a Brand's
# and a Silence's saying what they bind here; off it neither. Then a fight laid Fleeting from its start: what the hover counts
# is what the door lays — every move's status on a hero, and every own-side move whose words state turns, cast.
func _s9_fleeting_cut() -> void:
	print("\n§9 — on a Fleeting fight every status line counts the cut, and the bargain's words follow the card's")
	var cut := int(_run.FLEETING_TURNS)
	var fl_cfg: Dictionary = (_run.MODIFIERS as Dictionary)["fleeting"]
	var note := "%s: %s" % [String(fl_cfg["name"]), String(fl_cfg["desc"])]
	var core := note.trim_suffix(".")
	var kinds: Array = Enemies.kinds()
	kinds.sort()
	var walked := 0
	var kinds_seen := {}
	var lined := 0
	var moved_n := 0
	var words_n := 0
	var noted_n := 0
	var bound_n := 0
	var line_bad: Array = []
	var note_bad: Array = []
	var width_bad: Array = []
	var named := {}
	var i := 0
	while i < kinds.size():
		var s := await _battle("Warband", kinds.slice(i, i + 4), "", "ruin")
		for e in s.get("enemies"):
			var u: BattleUnit = e
			kinds_seen[u.enemy_kind] = true
			var pairs: Array = []
			for ab in u.abilities:
				pairs.append([ab, null])
			for sp in u.abilities:
				if String(sp.special).begins_with("malice_"):
					for ab2 in u.abilities:
						if ab2 != sp:
							pairs.append([ab2, sp])
			for pr in pairs:
				var ab: Ability = pr[0]
				var sp: Ability = pr[1]
				_run.pending_modifier = ""
				var plain := String(_declare(s, u, ab, sp).tooltip_text)
				_run.pending_modifier = "fleeting"
				var fleet_raw := String(_declare(s, u, ab, sp).tooltip_text)
				_run.pending_modifier = ""
				# the bargain's words wrap at 44, as the Malice row's do: read flattened, every line of them inside the width
				var flat := plain.replace("\n", " ")
				var fleet := fleet_raw.replace("\n", " ")
				walked += 1
				var who := "%s's %s%s" % [u.enemy_kind, ab.display_name, (" beside %s" % sp.display_name) if sp != null else ""]
				var sid := String(ab.applies_status.get("id", ""))
				var turns := int(ab.applies_status.get("turns", 0))
				var laid := maxi(turns - cut, 1) if turns > 0 else turns
				var moved := sid != "" and turns > 0 and laid != turns
				var bearer: bool = sid != "" and BattleUnit.BEARER_TURN_STATUSES.has(sid) and turns > 1
				if sid != "" and turns > 0:
					lined += 1
					var pl_line := _line_of(plain, "Applies")
					var fl_line := _line_of(fleet_raw, "Applies")
					var pl_ok := false
					var fl_ok := false
					if bearer:
						pl_ok = pl_line.contains("on that hero's next turn" if turns - 1 == 1 else "on that hero's next %d turns" % (turns - 1))
						fl_ok = fl_line.contains("which fades before that hero's next turn") if laid - 1 <= 0 else \
							fl_line.contains("on that hero's next turn" if laid - 1 == 1 else "on that hero's next %d turns" % (laid - 1))
					else:
						pl_ok = pl_line.contains(" for %d turn%s" % [turns, "" if turns == 1 else "s"])
						fl_ok = fl_line.contains(" for %d turn%s" % [laid, "" if laid == 1 else "s"])
					if not pl_ok or not fl_ok or (moved and pl_line == fl_line):
						line_bad.append("%s (data %d, %d on Fleeting): '%s' / '%s'" % [who, turns, laid, pl_line, fl_line])
				var words := ab.description + ("\n" + sp.description if sp != null else "")
				var states := _names_turns(words)
				if moved:
					moved_n += 1
				if states:
					words_n += 1
				if flat.contains(core):
					note_bad.append("%s: the bargain's words off a Fleeting fight" % who)
				if fleet.contains(core) != (moved or states):
					note_bad.append("%s: the bargain's words %s (line moved %s, words state turns %s)" % [who,
						"present" if fleet.contains(core) else "absent", moved, states])
				if fleet.contains(core):
					noted_n += 1
					# a Brand's or a Silence's: the words say what it binds here, as its line does
					var want := note
					if bearer and moved:
						bound_n += 1
						var b := laid - 1
						want = core + (", so here it binds no turn." if b <= 0 else (", so here it binds that hero's next turn." if b == 1
							else ", so here it binds that hero's next %d turns." % b))
					if not fleet.contains(want):
						note_bad.append("%s: the bargain's words are not '%s'" % [who, want])
					var at := fleet.find(core)
					var hits := fleet.find(" Hits ")
					if (ab.description != "" and fleet.find(ab.description.replace("\n", " ")) > at) or (hits != -1 and hits < at):
						note_bad.append("%s: the bargain's words do not stand after the card's and before the reach" % who)
					for ln in fleet_raw.split("\n"):
						if ln != "" and want.contains(ln) and ln.length() > 44:
							width_bad.append("%s: '%s' (%d)" % [who, ln, ln.length()])
				if sp == null and ab.display_name in ["Rot Brand", "Choking Hex", "Carrion Mark"]:
					named[ab.display_name] = fleet_raw
		await _end(s)
		i += 4
	print("    CHECKED %d hovers of %d kinds (%d walked): %d status lines, %d moved on a Fleeting fight, %d whose words state turns, %d noted, %d of them a Brand's or a Silence's" % [
		walked, kinds.size(), kinds_seen.size(), lined, moved_n, words_n, noted_n, bound_n])
	for nm in named:
		print("    %s on a Fleeting fight: %s" % [nm, String(named[nm]).replace("\n", " / ")])
	ok(walked > 0 and kinds_seen.size() == kinds.size() and lined > 0 and moved_n > 0 and words_n > 0 and noted_n > 0 and bound_n > 0,
		"§9: the walk read %d hovers of %d of %d kinds, %d status lines, %d moved, %d whose words state turns, %d noted, %d bound" % [
		walked, kinds_seen.size(), kinds.size(), lined, moved_n, words_n, noted_n, bound_n])
	ok(line_bad.is_empty(), "§9: %d status lines do not count a Fleeting fight's cut: %s" % [line_bad.size(), line_bad.slice(0, 4)])
	ok(note_bad.is_empty(), "§9: %d hovers do not carry the bargain's words as they should: %s" % [note_bad.size(),
		note_bad.slice(0, 4)])
	ok(width_bad.is_empty(), "§9: %d lines of the bargain's words run past 44 characters: %s" % [width_bad.size(), width_bad.slice(0, 4)])
	# FOUND AT KN's two, by name: Rot Brand's card says 3 turns, Choking Hex's its next turn, Carrion Mark's line its Doom
	ok(named.size() == 3, "§9: the premise — Rot Brand, Choking Hex and Carrion Mark were walked: %s" % [named.keys()])
	var rb := String(named.get("Rot Brand", "")).replace("\n", " ")
	ok(rb.contains("Applies Branded, which fades before that hero's next turn") and rb.contains("for 3 turns")
		and rb.find(core + ", so here it binds no turn.") > rb.find("for 3 turns"),
		"§9: Rot Brand's hover on a Fleeting fight does not say, after its card's words, that it binds no turn here: '%s'" % rb)
	ok(String(named.get("Choking Hex", "")).replace("\n", " ").contains(core + ", so here it binds no turn."),
		"§9: Choking Hex's hover on a Fleeting fight does not say it binds no turn here: '%s'" % String(named.get("Choking Hex", "")).replace("\n", " / "))
	ok(String(named.get("Carrion Mark", "")).contains("Applies Doomed for 1 turn\n") and String(named.get("Carrion Mark", "")).replace("\n", " ").contains(note),
		"§9: Carrion Mark's hover on a Fleeting fight does not say a Doom laid for one and the bargain's words: '%s'" % String(named.get("Carrion Mark", "")).replace("\n", " / "))
	await _s9_what_the_door_lays(cut)


# A fight laid Fleeting from its start: every body stamped, every move's status laid on a hero at the count the hover says, and
# every own-side move whose words state turns cast, each status it lays at its words' count cut.
func _s9_what_the_door_lays(cut: int) -> void:
	var kinds: Array = Enemies.kinds()
	kinds.sort()
	var laid_n := 0
	var cast_n := 0
	var unstamped: Array = []
	var lay_bad: Array = []
	var cast_bad: Array = []
	var i := 0
	while i < kinds.size():
		_new_run("ruin")
		_run.pending_modifier = "fleeting"
		OS.set_environment("DOD_AUTOPLAY", "")
		OS.set_environment("DOD_ENEMIES_OFF", "1")
		Gate.enter_battle(self, {"type": "fight", "theme": "Warband", "enemies": kinds.slice(i, i + 4)})
		await Gate.frames(self, 8)
		Engine.time_scale = 1.0
		var s = current_scene
		var heroes: Array = s.get("heroes")
		for x in heroes + s.get("enemies"):
			if (x as BattleUnit).mod_status_turns != -cut:
				unstamped.append((x as BattleUnit).unit_name)
		for e in s.get("enemies"):
			var u: BattleUnit = e
			for ab in u.abilities:
				var sid := String(ab.applies_status.get("id", ""))
				var turns := int(ab.applies_status.get("turns", 0))
				if sid != "" and turns > 0:
					var got := -99
					for h0 in heroes:
						var h: BattleUnit = h0
						if h.has_status(sid):
							h.remove_status(sid)
						s.call("_apply_status", h, sid, turns, 0, 0, u)
						if h.has_status(sid):
							got = int(h.get_status(sid).get("turns", -99))
							h.remove_status(sid)
							break
					laid_n += 1
					if got != maxi(turns - cut, 1):
						lay_bad.append("%s's %s: %s laid for %d, the hover's count %d" % [u.enemy_kind, ab.display_name, sid, got, maxi(turns - cut, 1)])
				elif ab.target == Ability.Target.ALLY and _names_turns(ab.description) and String(ab.special) != "":
					var n := _turn_count(ab.description)
					for x in s.get("enemies"):
						for st in ((x as BattleUnit).statuses as Array).duplicate():
							if int((st as Dictionary).get("turns", 0)) > 0:
								(x as BattleUnit).remove_status(String((st as Dictionary).get("id", "")))
					# the caster stands at 1 health, the lowest any move's own condition asks (Submerge's: under half)
					var hp0 := u.hp
					u.hp = 1
					await s._resolve_special(u, ab, u, "good", 1.0)
					u.hp = hp0
					var seen := 0
					for x in s.get("enemies"):
						for st in ((x as BattleUnit).statuses as Array):
							var t := int((st as Dictionary).get("turns", 0))
							if t > 0:
								seen += 1
								if t != maxi(n - cut, 1):
									cast_bad.append("%s's %s: %s on %s for %d, its words' %d cut to %d" % [u.enemy_kind, ab.display_name,
										String((st as Dictionary).get("id", "")), (x as BattleUnit).unit_name, t, n, maxi(n - cut, 1)])
					cast_n += 1
					if seen == 0:
						cast_bad.append("%s's %s laid nothing" % [u.enemy_kind, ab.display_name])
		await _end(s)
		i += 4
	_run.pending_modifier = ""
	print("    a fight laid Fleeting: %d statuses laid on a hero, %d own-side moves cast" % [laid_n, cast_n])
	ok(laid_n > 0 and cast_n > 0 and unstamped.is_empty(), "§9: the fight laid Fleeting read %d laid and %d cast, unstamped %s" % [
		laid_n, cast_n, unstamped.slice(0, 4)])
	ok(lay_bad.is_empty(), "§9: %d statuses a move lays on a Fleeting fight are not the hover's count: %s" % [lay_bad.size(), lay_bad.slice(0, 4)])
	ok(cast_bad.is_empty(), "§9: %d own-side moves on a Fleeting fight do not lay their words' turns cut: %s" % [cast_bad.size(), cast_bad.slice(0, 4)])


# Do words state a count of two or more turns, and the first such count.
func _names_turns(t: String) -> bool:
	return _turn_count(t) >= 2


func _turn_count(t: String) -> int:
	var re := RegEx.new()
	re.compile("(\\d+)\\s+turns?\\b")
	for m in re.search_all(t):
		if int(m.get_string(1)) >= 2:
			return int(m.get_string(1))
	return 0


func _line_of(t: String, head: String) -> String:
	for ln in t.split("\n"):
		if ln.begins_with(head):
			return ln
	return ""


# ── §10 — A FLEETING FIGHT's TURNS, IN THE LOG (since KP) ──────────────────────────────────────────────────────────────
# The log lines that state a count of turns that is not the turns a status is laid for, each by words its line holds, and
# what it counts.
const KP_OTHER_COUNTS := {
	"Detonation consumes": "Burn consumed",
	"Flamewave stokes": "a stoke's turns, the clock set without the door",
	"Stoke: %s's Burn goes": "a stoke's clock, set without the door",
	"Frostbound Hours": "a cooldown",
	"-turn clock reset": "Chilled's clock, read",
	"Creeping Death: the wound": "a clock set without the door",
	"Pounce — %d turns unstruck": "turns unstruck, a rune's count",
	"Overburn: %d turn%s of Burn consumed": "Burn consumed",
	"Crusade — the blessing hastens": "a cooldown",
	"Cinderfall — %d damage": "Burn skimmed",
	"Winter's Toll — %s has been held": "turns held",
	"Blink — %d cooldown": "a cooldown",
	"Funeral Pyre — %d turn%s of Burn": "Burn consumed, or left standing",
	"Firedraw — %d turn%s of Burn pulled": "Burn taken from other bodies",
	"Pyre Wake — %d turn%s consumed": "Burn consumed",
	"Wildfire — %d turn%s of Burn torn": "Burn torn",
	"Backdraft — +%d turns of Burn": "a stoke's turns, the clock set without the door",
	"inside %s's %s: its turns %d": "a clock update_status sets, read",
	"Broken one turn longer": "the Break meter held, no status",
	"the damage of the last two turns": "turns past",
	"no healing in the last two turns": "turns past",
	"she healed in the last two turns": "turns past",
}
const KP_FIXTURES := [["warden", "pyromancer", "holy", "beastmaster"], ["berserker", "cryomancer", "inquisitor", "sharpshooter"],
	["swordmaster", "arcanist", "occultist", "mystic"]]


func _s10_the_log() -> void:
	print("\n§10 — on a Fleeting fight the log says the turns the door laid")
	var cut := int(_run.FLEETING_TURNS)
	_s10_census()
	_s10_the_door(cut)
	await _s10_heroes(cut)
	await _s10_enemies(cut)


# Every `_log(` call of the game's scripts, joined across its lines: does it state a count of turns, and by what.
func _s10_census() -> void:
	var states := RegEx.new()
	states.compile("(%d|\\d)[ -]?(-|\\s)?turns?\\b|turns?\\)|turn clock|%d turn|\\b(one|two|three|four|five|six|seven|eight) (more )?turns?\\b")
	var figure := RegEx.new()
	figure.compile("%d[ -]turns?\\b|%d turn%s|\\b\\d+ turns?\\b|\\b(one|two|three|four|five|six|seven|eight) turns?\\b")
	var calls := 0
	var stated := 0
	var read_n := 0
	var unsettled: Array = []
	var hits := {}
	for k in KP_OTHER_COUNTS:
		hits[k] = 0
	for fn in DirAccess.get_files_at("res://scripts"):
		if not String(fn).ends_with(".gd"):
			continue
		var lines := preload("res://battle_source.gd").get_file_as_string("res://scripts/" + fn).split("\n")
		var i := 0
		while i < lines.size():
			var ln := String(lines[i])
			var at := ln.find("_log(")
			if at < 0 or ln.strip_edges().begins_with("#") or ln.contains("func _log(") or ln.contains("func _proc_log("):
				i += 1
				continue
			var flat := ""
			var depth := 0
			var q := ""
			var j := i
			var pos := at + 4
			var done := false
			while not done and j < lines.size() and j < i + 12:
				var t := String(lines[j])
				while pos < t.length():
					var c := t[pos]
					flat += c
					if q != "":
						if c == "\\":
							pos += 1
							if pos < t.length():
								flat += t[pos]
						elif c == q:
							q = ""
					elif c == "\"" or c == "'":
						q = c
					elif c == "(":
						depth += 1
					elif c == ")":
						depth -= 1
						if depth == 0:
							done = true
							break
					pos += 1
				flat += " "
				j += 1
				pos = 0
			calls += 1
			# a call that reads the door's count holds no other turn figure (a second branch, a typed count)
			if flat.contains("_laid_words(") or flat.contains("turns_words(") or flat.contains("laid_turns("):
				read_n += 1
				if figure.search(flat) != null:
					unsettled.append("%s: %s" % [fn, flat.strip_edges().substr(0, 90)])
			elif states.search(flat) != null:
				stated += 1
				var named := ""
				for k in KP_OTHER_COUNTS:
					if flat.contains(k):
						named = k
				if named != "":
					hits[named] = int(hits[named]) + 1
				else:
					unsettled.append("%s: %s" % [fn, flat.strip_edges().substr(0, 90)])
			i = maxi(j, i + 1)
	var stale: Array = []
	for k in hits:
		if int(hits[k]) != 1:
			stale.append("%s x%d" % [k, int(hits[k])])
	print("    CHECKED %d log calls: %d read the door's count, %d state another count of turns, named" % [calls, read_n, stated])
	ok(calls >= 700 and read_n >= 90 and stated >= 18, "§10: the census read %d log calls, %d reading the door's count, %d another count — it has stopped reading" % [calls, read_n, stated])
	ok(unsettled.is_empty(), "§10: %d log lines state turns and neither read the door's count nor are a named count of something else: %s" % [
		unsettled.size(), unsettled.slice(0, 3)])
	ok(stale.is_empty(), "§10: a named count of something else does not match exactly one log line: %s" % [stale])


# The door's count is what `add_status` lays, on a Fleeting body and off one, and its words.
func _s10_the_door(cut: int) -> void:
	var s := await _battle("Warband", ["raider"])
	var h: BattleUnit = (s.get("heroes") as Array)[0]
	var has := h.has_method("laid_turns") and h.has_method("turns_words")
	var bad: Array = []
	var words_bad: Array = []
	# the cut written out for a body three short and one untouched, never the formula: asked -> laid
	var want := {0: {1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, -1: -1}, -3: {1: 1, 2: 1, 3: 1, 4: 1, 5: 2, 6: 3, -1: -1}}
	if has:
		for m in want:
			h.mod_status_turns = int(m)
			for t in want[m]:
				if h.has_status("weakened"):
					h.remove_status("weakened")
				h.add_status("weakened", "Weakened", "Wk", Color.WHITE, int(t))
				var got := int(h.get_status("weakened").get("turns", -99))
				if got != int(want[m][t]) or got != int(h.call("laid_turns", int(t))):
					bad.append("mod %d, %d asked: laid %d, the count %d, want %d" % [int(m), int(t), got, int(h.call("laid_turns", int(t))), int(want[m][t])])
				h.remove_status("weakened")
		h.mod_status_turns = 0
		for pr in [[1, "1 turn"], [3, "3 turns"], [-1, "the battle"]]:
			if String(h.call("turns_words", pr[0])) != String(pr[1]):
				words_bad.append("%d: %s" % [pr[0], String(h.call("turns_words", pr[0]))])
	ok(has and bad.is_empty(), "§10: the door's count is not what add_status lays (the count %s): %s" % [
		"present" if has else "absent", bad.slice(0, 3)])
	ok(has and words_bad.is_empty(), "§10: the door's count in words is not 1 turn / N turns / the battle: %s" % [words_bad])
	await _end(s)


# The turn counts a cast's lines state, and the clocks on the bodies once it has resolved.
func _s10_counts(text: String) -> Array:
	var re := RegEx.new()
	re.compile("(?:\\bfor |\\bover |\\bafter |\\bburns |\\bnext |half, |/turn, |\\()(\\d+) turns?\\b")
	var out: Array = []
	for m in re.search_all(text):
		out.append([int(m.get_string(1)), text.substr(maxi(m.get_start() - 48, 0), 64).replace("\n", " / ")])
	return out


func _s10_clocks(bodies: Array) -> Dictionary:
	var out := {}
	for b in bodies:
		for st in ((b as BattleUnit).statuses as Array):
			out[int((st as Dictionary).get("turns", 0))] = String((st as Dictionary).get("id", ""))
	return out


func _s10_clear(bodies: Array) -> void:
	for b in bodies:
		for st in ((b as BattleUnit).statuses as Array).duplicate():
			if int((st as Dictionary).get("turns", 0)) > 0:
				(b as BattleUnit).remove_status(String((st as Dictionary).get("id", "")))


func _s10_log_text(s: Node) -> String:
	var h = s.get("history")
	return String((h as RichTextLabel).get_parsed_text()) if h != null else ""


# A fight laid Fleeting, three parties holding the twelve specs; every card with a special a spec holds, cast by its hero.
func _s10_heroes(cut: int) -> void:
	var specials := {}
	for ab in Classes.ability_corpus():
		if String(ab.special) != "":
			specials[String(ab.special)] = true
	# THE ONE WALK (`Classes.ability_corpus()`, DA §3): each card with a special, cast once, by the first spec of the three
	# parties that holds it — on its shelf, in its pool or lineage, among its cards — else by its class's hero (the class's
	# kit or its draft).
	var specs: Array = []
	for fx0 in KP_FIXTURES:
		specs.append_array(fx0)
	var owner := {}
	var cards := {}
	# (asked here, in a function that returns nothing: a membership read inside the one walk, never a walk of its own)
	for ab0 in Classes.ability_corpus():
		var sp0 := String(ab0.special)
		if sp0 == "" or owner.has(sp0):
			continue
		var nm0 := String(ab0.display_name)
		for spec0 in specs:
			var held: bool = (Classes.spec_draft_pool(String(spec0)) as Array).has(nm0) \
				or (Classes.spec_pool(String(spec0)) as Array).has(nm0) or (Gate.lineage_cards(String(spec0)) as Array).has(nm0)
			for a0 in Classes.spec_abilities(String(spec0)):
				if a0 != null and a0.display_name == nm0:
					held = true
			if held:
				owner[sp0] = String(spec0)
				break
		if not owner.has(sp0):
			for spec0 in specs:
				var cls0 := Classes.class_of_spec(String(spec0))
				var held2: bool = (Classes.draft_pool(cls0) as Array).has(nm0)
				for a1 in Classes.kit(cls0) + Classes.class_kit(cls0):
					if a1 != null and a1.display_name == nm0:
						held2 = true
				if held2:
					owner[sp0] = String(spec0)
					break
		cards[sp0] = ab0
	var cast := {}
	var read_n := 0
	var bad: Array = []
	for fx in KP_FIXTURES:
		var s: Node = await Gate.spawn(self, fx)
		# the spawn's new run clears the bargain: set it again, so a companion that arrives mid-fight inherits it as the fight's own
		_run.pending_modifier = "fleeting"
		var bodies: Array = (s.get("heroes") as Array) + (s.get("enemies") as Array) + (s.get("companions") as Array)
		for b in bodies:
			(b as BattleUnit).mod_status_turns = -cut
		Engine.time_scale = 40.0
		for spec in fx:
			var h: BattleUnit = null
			for x in s.get("heroes"):
				if not (x as BattleUnit).is_companion and String((x as BattleUnit).hero_key) == Classes.class_of_spec(String(spec)):
					h = x
			if h == null:
				continue
			for sp1 in owner:
				if String(owner[sp1]) != String(spec) or cast.has(String(sp1)):
					continue
				var ab: Ability = cards[sp1]
				if not is_instance_valid(s) or not s.is_inside_tree():
					break
				cast[String(ab.special)] = true
				bodies = (s.get("heroes") as Array) + (s.get("enemies") as Array) + (s.get("companions") as Array)
				_s10_clear(bodies)
				for b in bodies:
					var u: BattleUnit = b
					u.mod_status_turns = -cut
					if u.is_hero:
						u.hp = u.max_hp
						u.resource = u.max_resource
					else:
						u.max_hp = 100000000
						u.hp = u.max_hp
				var target: BattleUnit = h
				if ab.target == Ability.Target.ENEMY:
					for e in s.get("enemies"):
						if not (e as BattleUnit).dead:
							target = e
							break
				var t0 := _s10_log_text(s).length()
				await s._resolve_special(h, ab, target, "good", 1.0)
				if not is_instance_valid(s):
					break
				var text := _s10_log_text(s).substr(t0)
				var clocks := _s10_clocks((s.get("heroes") as Array) + (s.get("enemies") as Array) + (s.get("companions") as Array))
				for nc in _s10_counts(text):
					read_n += 1
					if not clocks.has(int(nc[0])):
						bad.append("%s (%s): '%s' — no status laid for %d (%s)" % [ab.display_name, spec, nc[1], int(nc[0]), clocks.keys()])
		Engine.time_scale = 1.0
		_run.pending_modifier = ""
		if is_instance_valid(s):
			s.queue_free()
		await Gate.frames(self, 2)
	var uncast: Array = []
	for sp in specials:
		if not cast.has(sp):
			uncast.append(sp)
	uncast.sort()
	print("    a fight laid Fleeting: %d cards with a special cast across the twelve specs (of %d specials), %d turn counts read" % [
		cast.size(), specials.size(), read_n])
	print("    not cast: %s" % (", ".join(PackedStringArray(uncast)) if not uncast.is_empty() else "none"))
	ok(cast.size() >= 150 and read_n >= 150, "§10: the heroes' sweep cast %d cards and read %d turn counts — it has stopped reading" % [cast.size(), read_n])
	ok(bad.is_empty(), "§10: %d turn counts a hero's card logs on a Fleeting fight are not a clock it laid: %s" % [bad.size(), bad.slice(0, 4)])


# A fight laid Fleeting from its start, every kind in fours: every move's status laid on a hero through the door, Poison's
# among them, and every own-side move cast — each line's turn count a clock laid.
func _s10_enemies(cut: int) -> void:
	var kinds: Array = Enemies.kinds()
	kinds.sort()
	var laid_n := 0
	var cast_n := 0
	var read_n := 0
	var bad: Array = []
	var seen := {}
	var i := 0
	while i < kinds.size():
		_new_run("ruin")
		_run.pending_modifier = "fleeting"
		OS.set_environment("DOD_AUTOPLAY", "")
		OS.set_environment("DOD_ENEMIES_OFF", "1")
		Gate.enter_battle(self, {"type": "fight", "theme": "Warband", "enemies": kinds.slice(i, i + 4)})
		await Gate.frames(self, 8)
		Engine.time_scale = 40.0
		var s = current_scene
		var heroes: Array = s.get("heroes")
		var hero: BattleUnit = heroes[0]
		var lays: Array = []
		for e in s.get("enemies"):
			for ab in (e as BattleUnit).abilities:
				lays.append([e, ab])
		lays.append([(s.get("enemies") as Array)[0], null])
		for pr in lays:
			var u: BattleUnit = pr[0]
			var ab: Ability = pr[1]
			var sid := "poison" if ab == null else String(ab.applies_status.get("id", ""))
			var turns := 3 if ab == null else int(ab.applies_status.get("turns", 0))
			if sid != "" and turns > 0:
				_s10_clear(heroes)
				var t0 := _s10_log_text(s).length()
				s.call("_apply_status", hero, sid, turns, 0, 3 if sid == "poison" else 0, u)
				var text := _s10_log_text(s).substr(t0)
				var clocks := _s10_clocks(heroes)
				laid_n += 1
				for nc in _s10_counts(text):
					read_n += 1
					seen["poison" if sid == "poison" else "the door"] = true
					if not clocks.has(int(nc[0])):
						bad.append("%s's %s on a hero: '%s', laid %s" % [u.enemy_kind, sid, nc[1], clocks.keys()])
			if ab != null and ab.target == Ability.Target.ALLY and String(ab.special) != "":
				_s10_clear(s.get("enemies"))
				var hp0 := u.hp
				u.hp = 1
				var t1 := _s10_log_text(s).length()
				await s._resolve_special(u, ab, u, "good", 1.0)
				u.hp = hp0
				var text2 := _s10_log_text(s).substr(t1)
				var clocks2 := _s10_clocks(s.get("enemies"))
				cast_n += 1
				for nc in _s10_counts(text2):
					read_n += 1
					for v in clocks2.values():
						seen[String(v)] = true
					if not clocks2.has(int(nc[0])):
						bad.append("%s's %s: '%s', laid %s" % [u.enemy_kind, ab.display_name, nc[1], clocks2.keys()])
		Engine.time_scale = 1.0
		await _end(s)
		i += 4
	_run.pending_modifier = ""
	var want := ["the door", "poison", "submerged", "warband_rally", "warband_entrench"]
	var missing: Array = []
	for w in want:
		if not seen.has(w):
			missing.append(w)
	print("    a fight laid Fleeting: %d statuses laid through the door, %d own-side moves cast, %d turn counts read" % [laid_n, cast_n, read_n])
	ok(laid_n > 0 and cast_n > 0 and missing.is_empty(), "§10: the enemies' sweep laid %d and cast %d, and read no count for %s" % [
		laid_n, cast_n, missing])
	ok(bad.is_empty(), "§10: %d turn counts the log writes for an enemy's move on a Fleeting fight are not a clock it laid: %s" % [
		bad.size(), bad.slice(0, 4)])


func _s7_the_players_files() -> void:
	print("\n§7 — the player's files are as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var bytes: PackedByteArray = _player[p][1]
		if had:
			ok(FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p) == bytes, "§7: %s was rewritten" % p)
		else:
			ok(not FileAccess.file_exists(p), "§7: %s was created" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
