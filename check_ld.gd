# BATCH LD — LASTING WOUNDS (the designer's, 5 December: a hero still down when a fight is won takes a wound — one of a few, at
# random, each weakening one thing; up to three, a fourth fall adding nothing; treated at the Peddler, at a few events, and by
# beating a zone boss). The figures and the four names are the batch's, provisional, and stand in LD's NEEDS A RULING.
#
# What this gate asserts, section by section (`docs/reports/LD.md` has the working):
#
#   §1  THE FIGURES: the four kinds, their names, tags and cuts, the limit and the price, on their constants; the battle's chip
#       for each kind writes the same name and tag the map card reads; the four tags are free of every status tag, case set aside.
#   §2  THE DRAW, DRIVEN: a hero the won fight left down takes one wound and a hero without the sync's mark (a raised one) takes none; the draw reaches all four
#       kinds about evenly; at the limit a fall takes nothing and is said so; a wound gained or treated moves the member's
#       maximum health and Mana bar (never a Rage hero's), and the last treated erases the key; the victory's line names
#       each; the end boss draws none, the third zone's boss one slot before it does. Held at its lines: the battle's
#       victory and the sim's each draw after the sync and before the heal.
#   §3  THE FIGHT: `apply_wounds` takes each kind's share off the figure it weakens, stacking, Speed a float, the opening
#       resource held under the cut bar, and a member with none leaves the config alone; on two live boards, wounded and not,
#       each hero's spawned figures differ by the cut, within one point's rounding, and each kind carried lays one chip, its tag and its hover,
#       drawn as a cost (KF §1); the hero sheet's live config takes the same cut (IH §5).
#   §4  THE TREATMENTS: one rule (the hero carrying the most, the first on a tie; the oldest wound); the Peddler's door, its
#       price, its two refusals, its effect, again at one visit; its button driven, its words naming whom and which, its box
#       inside the screen and clear of every other button and label and of the title's and the gold line's words; the event verb and
#       condition, three events each carrying the choice before the walk-away, greyed until its own target pool carries a
#       wound, and the verb treating within that pool; a zone boss's fall treats every hero's oldest and its card says whose.
#       Held at its lines: the boss card reads the treatment, and neither door a resume re-enters calls it.
#   §5  THE MAP CARD: one mark per wounded hero, the tags in order, its hover `Run.wound_words`, every line inside the hover
#       ceiling; the widest mark inside its room; the badges beside it inside theirs at the size they are drawn.
#   §6  THE SAVE: the wounds ride the member through a save and back; a member without the key loads with none; the version
#       written is `SAVE_VERSION`'s, read and never pinned; a save's key is guarded at the load (IQ §4): this build's kinds up
#       to the limit kept, a value that is no list dropped.
#   §7  THE BOT: the merchant's treatment driven (above the reserve it treats while it can; at the reserve it does not); DV44 a
#       POLICY row of the census.
#   §8  THE DOCUMENTS: the state and the master document state the wounds' figures off the constants.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether any figure is right — the designer's, and balancing
# waits until the core systems are in; the sim counts what the wounds did and judges nothing.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SPECS := ["warden", "pyromancer", "occultist", "beastmaster"]
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const SCRATCH_PROFILE := "user://ld_profile.json"
const SCRATCH_RELICS := "user://ld_relics.json"
# THE BATCH's FIGURES, PROVISIONAL (RECORD_LD's items 1, 3 and 4), pinned: a re-tune is the designer's, and moves these with the
# constants.
const KINDS := ["gash", "hand", "leg", "concussion"]
const CUTS := {"gash": ["max_hp", 0.10], "hand": ["attack", 0.10], "leg": ["speed", 0.10], "concussion": ["max_resource", 0.20]}
const NAMES := {"gash": ["Deep Gash", "Gh"], "hand": ["Broken Hand", "Bh"], "leg": ["Lame Leg", "Lg"], "concussion": ["Concussion", "Cn"]}
const LIMIT := 3
const PRICE := 50
const TREAT_EVENTS := {"forest_spring": "party", "fallen_cairn": "fell", "deserters_stash": "party"}
const CEILING := 44
const STATE_HEAD := "Lasting wounds"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _docs := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LD — LASTING WOUNDS")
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
	var built := _built()
	ok(built, "§1: the run holds no wounds — no `wound_the_fallen`, no `apply_wounds`, no `WOUND_KINDS`")
	if built:
		_s1_figures()
		_s2_draw()
		await _s3_fight()
		_s4_treatments()
		await _s4_button()
		_s4_events()
		_s4_boss()
		await _s5_card()
		_s6_save()
		_s7_bot()
		_s8_documents()
	Engine.time_scale = 1.0
	OS.set_environment("DOD_ENEMIES_OFF", "")
	_s9_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

# A FILE READ ONCE, BY ITS FULL `res://` PATH — written at the call, so `build_pin_manifest.py` binds the holder.
func _doc(path: String) -> String:
	if not _docs.has(path):
		_docs[path] = preload("res://battle_source.gd").get_file_as_string(path)
	return _docs[path]


func _flat(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	return rx.sub(s, " ", true)


func _untagged(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("<[^>]+>")
	return _flat(rx.sub(s, "", true))


# A state bullet by its bold label (`- **Label** — ...`), to the end of its line.
func _bullet(text: String, label: String) -> String:
	var at := text.find("\n- **" + label + "**")
	if at < 0:
		return ""
	var end := text.find("\n", at + 1)
	return text.substr(at, end - at) if end > at else text.substr(at)

# A function's body in a script's source, from its `func` line to the next top-level `func`.
func _body(path: String, name: String) -> String:
	var src := _doc(path)
	var at := src.find("\nfunc %s(" % name)
	if at < 0:
		at = src.find("\nstatic func %s(" % name)
	if at < 0:
		return ""
	var end := src.find("\nfunc ", at + 1)
	var end2 := src.find("\nstatic func ", at + 1)
	if end < 0 or (end2 >= 0 and end2 < end):
		end = end2
	return src.substr(at, (end if end >= 0 else src.length()) - at)


# Whether `needles` stand in `text` in that order, each after the one before.
func _in_order(text: String, needles: Array) -> bool:
	var at := 0
	for n in needles:
		var i := text.find(String(n), at)
		if i < 0:
			return false
		at = i + String(n).length()
	return true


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


func _built() -> bool:
	for m in ["wounds_of", "wound_count", "wound_factor", "apply_wounds", "add_wound", "treat_one", "wound_to_treat",
			"wound_the_fallen", "wound_what", "wound_cut_words", "wound_line", "wound_treated_line", "wound_treat_price",
			"treat_refusal", "treat_words", "treat_wound", "wound_chip_desc", "wound_words"]:
		if not _run.has_method(m):
			return false
	return preload("res://battle_source.gd").constant_map(_run.get_script()).has("WOUND_KINDS") and Events.VERBS.has("treat_wound")


func _k(name: String) -> Variant:
	return preload("res://battle_source.gd").constant_map(_run.get_script()).get(name)


func _ki(name: String) -> int:
	var v: Variant = _k(name)
	return int(v) if v != null else -1


# A run as a player starts one, past class selection: four heroes, nothing owed, nothing pending, no wound.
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


func _same(a: Variant, b: Variant) -> bool:
	return JSON.stringify(a) == JSON.stringify(b)


func _counts() -> Array:
	var out: Array = []
	for m in _run.party:
		out.append((_run.wounds_of(m) as Array).size())
	return out


# A text's drawn box on one line, centred across `width` from `x0` (a Label centred in a full-width box draws its text there).
func _centred(lbl: Label, text: String, x0: float, width: float) -> Rect2:
	var font: Font = lbl.get_theme_font("font")
	var size := lbl.get_theme_font_size("font_size")
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var h := font.get_height(size)
	return Rect2(Vector2(x0 + (width - w) / 2.0, lbl.position.y + (lbl.size.y - h) / 2.0), Vector2(w, h))


func _controls(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is Control and not c.is_queued_for_deletion() and (c as Control).visible:
			out.append(c)
		_controls(c, out)


# ── §1 — THE FIGURES ──────────────────────────────────────────────────────────

func _s1_figures() -> void:
	print("\n§1 — the four wounds, their cuts, the limit and the price")
	ok(_same(_k("WOUND_KINDS"), KINDS), "§1: the kinds are %s — want %s" % [str(_k("WOUND_KINDS")), str(KINDS)])
	var info: Dictionary = _k("WOUND_INFO")
	var cuts: Dictionary = _k("WOUND_CUTS")
	for kind in KINDS:
		ok(cuts.has(kind) and String(cuts[kind][0]) == String(CUTS[kind][0]) and is_equal_approx(float(cuts[kind][1]), float(CUTS[kind][1])),
			"§1: %s cuts %s — want %s" % [kind, str(cuts.get(kind)), str(CUTS[kind])])
		ok(info.has(kind) and String(info[kind][0]) == String(NAMES[kind][0]) and String(info[kind][1]) == String(NAMES[kind][1]),
			"§1: %s is named %s — want %s" % [kind, str(info.get(kind)), str(NAMES[kind])])
	ok(_ki("WOUND_LIMIT") == LIMIT and _ki("WOUND_TREAT_PRICE") == PRICE,
		"§1: the limit %d and the price %d — want %d and %d" % [_ki("WOUND_LIMIT"), _ki("WOUND_TREAT_PRICE"), LIMIT, PRICE])
	# The battle's chip for each kind: a literal id, the name and the tag the map card reads.
	var lay := _body("res://scripts/battle.gd", "_lay_wound_chips")
	for kind in KINDS:
		ok(lay.contains("set_display_chip(\"wound_%s\", \"%s\", \"%s\"," % [kind, String(info[kind][0]), String(info[kind][1])]),
			"§1: the battle's chip for %s does not write the name and tag the map card reads" % kind)
	# The four tags: free of one another and of every status tag, case set aside (HU §4, HV §1).
	var statuses: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map().get("STATUS_INFO", {})
	var taken := {}
	for sid in statuses:
		var row: Array = statuses[sid]
		if row.size() > 1:
			taken[String(row[1]).to_lower()] = String(sid)
	var seen := {}
	for kind in KINDS:
		var tag := String(info[kind][1]).to_lower()
		ok(not seen.has(tag) and not taken.has(tag), "§1: the tag '%s' is taken (%s)" % [tag, str(taken.get(tag, seen.get(tag, "")))])
		seen[tag] = kind
	print("    four tags CHECKED against %d status tags" % taken.size())


# ── §2 — THE DRAW ─────────────────────────────────────────────────────────────

func _s2_draw() -> void:
	print("\n§2 — the draw at a won fight's end, the limit, the reflection")
	var fell := String(BattleUnit.FELL_LAST_FIGHT)
	_new_run()
	seed(4242)
	_run.party[0][fell] = true
	_run.party[2][fell] = true
	var drawn: Array = _run.wound_the_fallen()
	var who: Array = drawn.map(func(d): return int(d[0]))
	ok(_same(who, [0, 2]) and KINDS.has(String(drawn[0][1])) and KINDS.has(String(drawn[1][1])),
		"§2: the draw gave %s — want one wound each to the two heroes left down" % str(drawn))
	ok(_same(_counts(), [1, 0, 1, 0]), "§2: the line-up carries %s — want [1, 0, 1, 0]" % str(_counts()))
	# Evenly: four thousand draws reach every kind near a quarter of the time.
	var tally := {}
	var m: Dictionary = _run.party[1]
	m[fell] = true
	_run.party[0].erase(fell)
	_run.party[2].erase(fell)
	for _n in 4000:
		m.erase(String(_k("WOUNDS")))
		var d: Array = _run.wound_the_fallen()
		var k := String(d[0][1])
		tally[k] = int(tally.get(k, 0)) + 1
	var low := 4000
	var high := 0
	for kind in KINDS:
		low = mini(low, int(tally.get(kind, 0)))
		high = maxi(high, int(tally.get(kind, 0)))
	print("    four thousand draws: %s" % str(tally))
	ok(tally.size() == KINDS.size() and low >= 800 and high <= 1200, "§2: the draw is not even: %s" % str(tally))
	# At the limit: a fall takes nothing and is said so.
	m[String(_k("WOUNDS"))] = ["gash", "leg", "hand"]
	var at_limit: Array = _run.wound_the_fallen()
	ok(_same(at_limit, [[1, ""]]) and (_run.wounds_of(m) as Array).size() == LIMIT and not bool(_run.add_wound(m, "gash")),
		"§2: at the limit the fall gave %s and the hero carries %d" % [str(at_limit), (_run.wounds_of(m) as Array).size()])
	var lim_line := String(_run.wound_line(at_limit))
	ok(lim_line == "LASTING WOUNDS:\n%s carries %d already and takes no more." % [_run.nameplate(m), LIMIT], "§2: the limit's line reads '%s'" % lim_line)
	var line := String(_run.wound_line([[0, "gash"], [2, "concussion"]]))
	var want := "LASTING WOUNDS:\n%s takes a Deep Gash (10%% less maximum health);\n%s takes a Concussion (20%% less maximum Mana)." % [
		_run.nameplate(_run.party[0]), _run.nameplate(_run.party[2])]
	ok(line == want, "§2: the victory's line reads '%s' — want '%s'" % [line, want])
	# A hero raised before the end takes none: the key is the sync's, and a standing hero carries none.
	_new_run()
	ok((_run.wound_the_fallen() as Array).is_empty() and _same(_counts(), [0, 0, 0, 0]), "§2: a fight nobody was left down in drew a wound")
	# The end boss draws none, the run ending at its fall; the third zone's boss, one slot before it, draws.
	_new_run()
	_run.party[2][BattleUnit.FELL_LAST_FIGHT] = true
	var was_zone := int(_run.zone_idx)
	var was_slot := int(_run.slot_idx)
	_run.zone_idx = int(_run.SLOT_COUNT) - 1
	_run.slot_idx = int(_run.END_BOSS_SLOT)
	ok(bool(_run.is_end_boss_slot(_run.slot_idx)) and (_run.wound_the_fallen() as Array).is_empty() and _same(_counts(), [0, 0, 0, 0]),
		"§2: a hero down at the end boss's fall drew a wound: %s" % str(_counts()))
	_run.slot_idx = int(_run.END_BOSS_SLOT) - 1
	ok((_run.wound_the_fallen() as Array).size() == 1 and _same(_counts(), [0, 0, 1, 0]), "§2: a hero down at the third zone's boss drew %s" % str(_counts()))
	_run.zone_idx = was_zone
	_run.slot_idx = was_slot
	# The reflection: the member's maximum health and Mana bar move with a wound and back with its treatment.
	_new_run()
	var mage: Dictionary = _run.party[1]
	mage["max_hp"] = 200
	mage["hp"] = 200
	mage["max_mana"] = 100
	mage["mana"] = 100
	_run.add_wound(mage, "gash")
	var a1 := [int(mage["max_hp"]), int(mage["hp"])]
	_run.add_wound(mage, "gash")
	var a2 := [int(mage["max_hp"]), int(mage["hp"])]
	_run.add_wound(mage, "concussion")
	var a3 := [int(mage["max_mana"]), int(mage["mana"])]
	_run.treat_one(mage)
	var t1 := int(mage["max_hp"])
	_run.treat_one(mage)
	var t2 := int(mage["max_hp"])
	_run.treat_one(mage)
	var t3 := [int(mage["max_mana"]), mage.has(String(_k("WOUNDS")))]
	ok(_same(a1, [180, 180]) and _same(a2, [160, 160]) and _same(a3, [80, 80]) and t1 == 180 and t2 == 200 and _same(t3, [100, false]),
		"§2: the reflection moved %s, %s, %s, then %d, %d, %s — want [180, 180], [160, 160], [80, 80], then 180, 200, [100, false]" % [
			str(a1), str(a2), str(a3), t1, t2, str(t3)])
	var war: Dictionary = _run.party[0]
	var war_bar := int(war["max_mana"])
	_run.add_wound(war, "concussion")
	ok(int(war["max_mana"]) == war_bar, "§2: a Rage hero's member Mana bar moved (%d → %d)" % [war_bar, int(war["max_mana"])])
	# Held at its lines: each victory draws after the sync and before the heal.
	ok(_in_order(_body("res://scripts/battle.gd", "_check_end"), ["heroes[i].sync_victory_state(Run.party[i])", "Run.wound_the_fallen()",
		"Run.clearing_heal()"]), "§2: the battle's victory does not draw after the sync and before the heal")
	ok(_in_order(_body("res://scripts/run_sim.gd", "on_battle_end"), ["battle.heroes[i].sync_victory_state(run.party[i])",
		"run.wound_the_fallen()", "run.clearing_heal()"]), "§2: the sim's victory does not draw after the sync and before the heal")


# ── §3 — THE FIGHT ────────────────────────────────────────────────────────────

func _s3_fight() -> void:
	print("\n§3 — the cut at the spawn, on a config and on two live boards")
	var member := {"wounds": ["gash", "concussion", "concussion"]}
	var cfg := {"max_hp": 200, "attack": 100, "speed": 105.0, "max_resource": 100, "resource": 100}
	_run.apply_wounds(cfg, member)
	ok(_same(cfg, {"max_hp": 180, "attack": 100, "speed": 105.0, "max_resource": 60, "resource": 60}), "§3: the config came out %s" % str(cfg))
	var cfg2 := {"max_hp": 200, "attack": 100, "speed": 105.0, "max_resource": 100, "resource": 0}
	_run.apply_wounds(cfg2, {"wounds": ["hand", "leg", "leg"]})
	ok(int(cfg2["attack"]) == 90 and typeof(cfg2["speed"]) == TYPE_FLOAT and is_equal_approx(float(cfg2["speed"]), 84.0)
		and int(cfg2["resource"]) == 0 and int(cfg2["max_hp"]) == 200, "§3: the config came out %s" % str(cfg2))
	var cfg3 := {"max_hp": 200, "attack": 100, "speed": 105.0}
	_run.apply_wounds(cfg3, {})
	ok(_same(cfg3, {"max_hp": 200, "attack": 100, "speed": 105.0}), "§3: a member with no wound moved the config: %s" % str(cfg3))
	# Two live boards, the same line-up, wounded and not.
	var plain: Node = await Gate.spawn(self, SPECS, {"deterministic": true})
	var base: Array = []
	for u in plain.get("heroes"):
		base.append([int(u.max_hp), int(u.attack), float(u.speed), int(u.max_resource), (u.display_chips as Array).size()])
	plain.queue_free()
	await Gate.frames(self, 2)
	var marks := {0: {"wounds": ["gash", "hand"]}, 1: {"wounds": ["concussion"]}, 3: {"wounds": ["leg", "leg"]}}
	var hurt: Node = await Gate.spawn(self, SPECS, {"deterministic": true, "party": marks})
	var heroes: Array = hurt.get("heroes")
	var got: Array = []
	for u in heroes:
		got.append([int(u.max_hp), int(u.attack), float(u.speed), int(u.max_resource), (u.display_chips as Array).size()])
	print("    unwounded %s\n    wounded   %s" % [str(base), str(got)])
	var want := [
		[int(round(base[0][0] * 0.9)), int(round(base[0][1] * 0.9)), base[0][2], base[0][3]],
		[base[1][0], base[1][1], base[1][2], int(round(base[1][3] * 0.8))],
		[base[2][0], base[2][1], base[2][2], base[2][3]],
		[base[3][0], base[3][1], base[3][2] * 0.8, base[3][3]]]
	for i in 4:
		var close: bool = absi(int(got[i][0]) - int(want[i][0])) <= 1 and absi(int(got[i][1]) - int(want[i][1])) <= 1 \
			and absf(float(got[i][2]) - float(want[i][2])) < 0.01 and int(got[i][3]) == int(want[i][3])
		ok(close, "§3: hero %d spawned %s — want %s" % [i, str(got[i]), str(want[i])])
	ok(int(heroes[1].resource) <= int(heroes[1].max_resource), "§3: the Concussed hero opens at %d over a %d bar" % [int(heroes[1].resource), int(heroes[1].max_resource)])
	# The chips: one a kind carried, its tag, its hover; none on the unwounded.
	var info: Dictionary = _k("WOUND_INFO")
	var want_chips := {0: ["gash", "hand"], 1: ["concussion"], 2: [], 3: ["leg"]}
	for i in 4:
		var ids: Array = []
		for c in heroes[i].display_chips:
			if String(c.id).begins_with("wound_"):
				ids.append(String(c.id).trim_prefix("wound_"))
				var kind := String(c.id).trim_prefix("wound_")
				ok(String(c.short) == String(info[kind][1]) and String(c.desc) == String(_run.wound_chip_desc(_run.party[i], kind)),
					"§3: hero %d's %s chip reads '%s' / '%s'" % [i, kind, String(c.short), String(c.desc)])
				ok(BattleUnit.status_cut({"id": String(c.id)}) == "cost", "§3: hero %d's %s chip draws as a %s — want a cost (KF §1)" % [
					i, kind, BattleUnit.status_cut({"id": String(c.id)})])
		ok(_same(ids, want_chips[i]), "§3: hero %d carries wound chips %s — want %s" % [i, str(ids), str(want_chips[i])])
		ok(int(got[i][4]) - int(base[i][4]) == (want_chips[i] as Array).size(), "§3: hero %d's chip row grew by %d" % [i, int(got[i][4]) - int(base[i][4])])
	# The sheet's wound cut is the fight's (IH §5's live config): the hero's live config takes the same cut.
	var wk := String(_k("WOUNDS"))
	var m0: Dictionary = _run.party[2]
	var sheet_plain: Dictionary = ((_run.hero_live_config(m0) as Dictionary)["cfg"] as Dictionary).duplicate()
	m0[wk] = ["gash", "hand", "leg"]
	var sheet: Dictionary = (_run.hero_live_config(m0) as Dictionary)["cfg"]
	var cut_want := sheet_plain.duplicate()
	_run.apply_wounds(cut_want, m0)
	ok(int(sheet["max_hp"]) == int(cut_want["max_hp"]) and int(sheet["attack"]) == int(cut_want["attack"])
		and is_equal_approx(float(sheet["speed"]), float(cut_want["speed"])) and int(sheet["max_hp"]) < int(sheet_plain["max_hp"]),
		"§3: the hero sheet reads %d / %d / %.1f — want the cut %d / %d / %.1f" % [int(sheet["max_hp"]), int(sheet["attack"]),
		float(sheet["speed"]), int(cut_want["max_hp"]), int(cut_want["attack"]), float(cut_want["speed"])])
	m0.erase(wk)
	var two := String(_run.wound_chip_desc(_run.party[3], "leg"))
	ok(two == "Lame Leg x2: 20% less Speed\nuntil treated.", "§3: two Lame Legs' hover reads '%s'" % two)
	hurt.queue_free()
	await Gate.frames(self, 2)
	OS.set_environment("DOD_ENEMIES_OFF", "")


# ── §4 — THE TREATMENTS ───────────────────────────────────────────────────────

func _s4_treatments() -> void:
	print("\n§4 — one rule; the Peddler's door")
	var W := String(_k("WOUNDS"))
	_new_run()
	_run.party[0][W] = ["leg"]
	_run.party[1][W] = ["hand", "gash"]
	_run.party[2][W] = ["gash", "leg"]
	var pick: Dictionary = _run.wound_to_treat(_run.party)
	ok(pick == _run.party[1], "§4: the rule picked %s — want the first of the two carrying the most" % _run.nameplate(pick))
	ok((_run.wound_to_treat([_run.party[3]]) as Dictionary).is_empty() and (_run.wound_to_treat([]) as Dictionary).is_empty(),
		"§4: a pool carrying none picked someone")
	ok(String(_run.treat_one(_run.party[1])) == "hand" and _same(_run.wounds_of(_run.party[1]), ["gash"]), "§4: the oldest was not the one treated")
	ok(String(_run.treat_words()) == "%s's Deep Gash" % _run.nameplate(_run.party[2]), "§4: the Peddler would name '%s'" % String(_run.treat_words()))
	# The door: its price, its refusals, its effect, and again at one visit.
	ok(int(_run.wound_treat_price()) == PRICE, "§4: with no discount a treatment costs %d — want %d" % [int(_run.wound_treat_price()), PRICE])
	_run.gold = PRICE - 1
	ok(String(_run.treat_refusal()).contains("Needs %d gold" % PRICE) and not bool(_run.treat_wound()), "§4: a treatment was not refused short of gold")
	_run.gold = 200
	var spent := int((_run.tally as Dictionary).get("gold_spent", 0))
	var before := _counts()
	ok(bool(_run.treat_wound()) and int(_run.gold) == 200 - PRICE and int((_run.tally as Dictionary).get("gold_spent", 0)) == spent + PRICE,
		"§4: the treatment left the purse %d" % int(_run.gold))
	ok(_same(_counts(), [before[0], before[1], before[2] - 1, before[3]]), "§4: the treatment left %s from %s" % [str(_counts()), str(before)])
	ok(bool(_run.treat_wound()) and bool(_run.treat_wound()) and bool(_run.treat_wound()) and _same(_counts(), [0, 0, 0, 0]),
		"§4: treatments again at one visit left %s" % str(_counts()))
	ok(String(_run.treat_refusal()) == "No hero carries a wound." and not bool(_run.treat_wound()), "§4: with no wound a treatment was not refused")
	ok(_doc("res://scripts/shop_screen.gd").contains("if not Run.treat_wound():"), "§4: the button does not treat through the one door")


func _treat_button(shop: Node) -> Button:
	var all: Array = []
	_controls(shop, all)
	for c in all:
		if c is Button and (c as Button).has_meta("treat_a_wound"):
			return c
	return null


func _s4_button() -> void:
	print("\n§4 — the Peddler's button, driven")
	var W := String(_k("WOUNDS"))
	_new_run()
	_run.gold = 200
	_run.party[3][W] = ["concussion", "leg"]
	_run.save_run()
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 4)
	var shop: Node = current_scene
	var b := _treat_button(shop)
	ok(b != null, "§4: the Peddler shows no Treat a Wound button")
	if b == null:
		return
	var words := String(_run.treat_words())
	ok(not b.disabled and b.text.contains("%dg" % PRICE) and b.text.contains(words) and words.contains("Concussion"),
		"§4: the button reads '%s', disabled %s" % [b.text, str(b.disabled)])
	# Its words fit its box at the widest a hero's name and a wound's can make them.
	var font: Font = b.get_theme_font("font")
	var fsize := b.get_theme_font_size("font_size")
	var widest := ""
	for spec in Classes.SPEC_INFO:
		for kind in KINDS:
			var t := "Treat a Wound — %dg   (%s's %s)" % [PRICE, String(Classes.SPEC_INFO[spec]["name"]), String((_k("WOUND_INFO") as Dictionary)[kind][0])]
			if font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x > font.get_string_size(widest, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x:
				widest = t
	var ww := font.get_string_size(widest, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	print("    the widest face '%s' draws %.0f px in a %.0f px button" % [widest, ww, b.size.x])
	ok(ww + 16.0 <= b.size.x, "§4: the widest face draws %.0f px in a %.0f px button" % [ww, b.size.x])
	var box := Rect2(b.global_position, b.size)
	ok(Rect2(0, 0, 1280, 720).encloses(box), "§4: the button's box %s leaves the screen" % str(box))
	var hits: Array = []
	var all: Array = []
	_controls(shop, all)
	var tested := 0
	for c in all:
		if c == b:
			continue
		# The rune offers' and the bag sale's words are RichTextLabels since LQ (`Keywords.rich`, their keywords drawn): counted
		# and tested against the box as the Labels were, read as shown.
		if c is Button or c is Label or c is RichTextLabel:
			tested += 1
		if c is Button and Rect2((c as Control).global_position, (c as Control).size).intersects(box):
			hits.append("%s '%s'" % [c.get_class(), (c as Button).text])
		if c is Label and (String((c as Label).text) == "The Wandering Peddler" or String((c as Label).text).begins_with("Gold: ")):
			var drawn := _centred(c, (c as Label).text, (c as Control).global_position.x, (c as Control).size.x)
			if drawn.intersects(box):
				hits.append("the words '%s' at %s" % [(c as Label).text, str(drawn)])
		elif c is Label and Rect2((c as Control).global_position, (c as Control).size).intersects(box):
			hits.append("the label '%s'" % (c as Label).text)
		elif c is RichTextLabel and Rect2((c as Control).global_position, (c as Control).size).intersects(box):
			hits.append("the label '%s'" % (c as RichTextLabel).get_parsed_text())
	print("    the treatment's box %s, CHECKED against %d buttons and labels of %d controls" % [str(box), tested, all.size()])
	ok(hits.is_empty(), "§4: the button overlaps %s" % [hits])
	b.pressed.emit()
	await Gate.frames(self, 2)
	ok(_same(_run.wounds_of(_run.party[3]), ["leg"]) and int(_run.gold) == 200 - PRICE,
		"§4: the press left %s and the purse %d" % [str(_run.wounds_of(_run.party[3])), int(_run.gold)])
	var b2 := _treat_button(shop)
	ok(b2 != null and not b2.disabled and b2.text.contains("Lame Leg"), "§4: after one press the button does not offer the next wound")
	if b2 != null:
		b2.pressed.emit()
		await Gate.frames(self, 2)
	var b3 := _treat_button(shop)
	ok(b3 != null and b3.disabled and b3.tooltip_text.contains("No hero carries a wound."), "§4: with none left the button is not dark with its reason")
	_run.party[0][W] = ["gash"]
	_run.gold = 10
	shop.call("_draw_screen")
	await Gate.frames(self, 2)
	var b4 := _treat_button(shop)
	ok(b4 != null and b4.disabled and b4.tooltip_text.contains("Needs"), "§4: short of gold the button is not dark with its reason")
	_run.clear_save()


func _s4_events() -> void:
	print("\n§4 — the event verb and condition; three events")
	var W := String(_k("WOUNDS"))
	var fell := String(BattleUnit.FELL_LAST_FIGHT)
	var carriers: Array = []
	for id in Events.ids():
		var ch: Array = Events.config(String(id)).get("choices", [])
		for i in ch.size():
			for fx in (ch[i] as Dictionary).get("effects", []):
				if String(fx.get("effect", "")) == "treat_wound":
					carriers.append(String(id))
					var tgt := String(TREAT_EVENTS.get(String(id), ""))
					ok(i == ch.size() - 2 and (ch[ch.size() - 1].get("effects", []) as Array).is_empty(),
						"§4: %s's treatment is not just before its walk-away" % id)
					ok(String(fx.get("target", "")) == tgt and String((ch[i] as Dictionary).get("requires", {}).get("wounded", "")) == tgt,
						"§4: %s's treatment targets '%s' and greys on '%s' — want '%s' for both" % [id, String(fx.get("target", "")),
							String((ch[i] as Dictionary).get("requires", {}).get("wounded", "")), tgt])
	carriers.sort()
	var want := TREAT_EVENTS.keys()
	want.sort()
	ok(_same(carriers, want), "§4: the events carrying a treatment are %s — want %s" % [str(carriers), str(want)])
	# The condition greys until its own pool carries a wound.
	_new_run()
	ok(String(Events.failed_reason(_run, {"wounded": "party"})) == "Needs a hero carrying a wound.", "§4: an unwounded line-up met `wounded`")
	_run.party[2][W] = ["leg"]
	ok(String(Events.failed_reason(_run, {"wounded": "party"})) == "", "§4: a wounded line-up did not meet `wounded`")
	ok(String(Events.failed_reason(_run, {"wounded": "fell"})) != "", "§4: a wound on a hero who did not fall met the cairn's condition")
	_run.party[0][fell] = true
	_run.party[0][W] = ["hand"]
	ok(String(Events.failed_reason(_run, {"wounded": "fell"})) == "", "§4: a wound on a hero who fell did not meet the cairn's condition")
	# The verb treats within its pool: the cairn's reaches the hero who fell, though another carries as many.
	_run.party[1][W] = ["gash", "gash"]
	var said := String(Events.apply(_run, {"effect": "treat_wound", "target": "fell"}))
	ok(not _run.party[0].has(W) and _same(_run.wounds_of(_run.party[1]), ["gash", "gash"]) and said.contains("Broken Hand"),
		"§4: the cairn's treatment reached %s ('%s')" % [str(_counts()), said])
	var said2 := String(Events.apply(_run, {"effect": "treat_wound", "target": "party"}))
	ok(_same(_run.wounds_of(_run.party[1]), ["gash"]) and said2.contains("Deep Gash"), "§4: the party treatment left %s ('%s')" % [str(_counts()), said2])
	_run.party[1].erase(W)
	_run.party[2].erase(W)
	ok(String(Events.apply(_run, {"effect": "treat_wound", "target": "party"})) == "", "§4: a treatment with nothing to treat said something")
	_run.party[0].erase(fell)


func _s4_boss() -> void:
	print("\n§4 — a zone boss's fall")
	var W := String(_k("WOUNDS"))
	_new_run()
	_run.party[0][W] = ["gash", "leg"]
	_run.party[2][W] = ["concussion"]
	_run.party[3][W] = ["hand", "hand", "leg"]
	var cleared := int(_run.zone_bosses_cleared)
	_run.note_zone_boss_cleared()
	ok(_same(_counts(), [1, 0, 0, 2]) and int(_run.zone_bosses_cleared) == cleared + 1, "§4: the boss's fall left %s" % str(_counts()))
	ok(_same(_run.zone_boss_treated, [[0, "gash"], [2, "concussion"], [3, "hand"]]), "§4: the boss treated %s" % str(_run.zone_boss_treated))
	var line := String(_run.wound_treated_line(_run.zone_boss_treated))
	ok(line == "THE WOUNDS CLOSE: the zone boss's fall treats\n%s's Deep Gash,\n%s's Concussion,\n%s's Broken Hand." % [
		_run.nameplate(_run.party[0]), _run.nameplate(_run.party[2]), _run.nameplate(_run.party[3])], "§4: the boss card's line reads '%s'" % line)
	_run.party[0].erase(W)
	_run.party[3].erase(W)
	_run.note_zone_boss_cleared()
	ok((_run.zone_boss_treated as Array).is_empty() and String(_run.wound_treated_line(_run.zone_boss_treated)) == "",
		"§4: a boss with nothing to treat said '%s'" % String(_run.wound_treated_line(_run.zone_boss_treated)))
	ok(_in_order(_body("res://scripts/battle.gd", "_resolve_boss"), ["Run.note_zone_boss_cleared()", "Run.wound_treated_line(Run.zone_boss_treated)"]),
		"§4: the boss card does not say what the fall treated")
	ok(not _body("res://scripts/run_state.gd", "resume_scene").contains("note_zone_boss_cleared")
		and not _body("res://scripts/run_state.gd", "leave_zone_boss").contains("note_zone_boss_cleared"),
		"§4: a door a resume re-enters treats wounds a second time")


# ── §5 — THE MAP CARD ─────────────────────────────────────────────────────────

func _s5_card() -> void:
	print("\n§5 — the mark on the map card, its hover, its room")
	var W := String(_k("WOUNDS"))
	var info: Dictionary = _k("WOUND_INFO")
	_new_run()
	_run.party[0][W] = ["gash", "hand", "concussion"]
	_run.party[2][W] = ["leg"]
	_run.map_reentry = false
	_run.save_run()
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 6)
	Engine.time_scale = 1.0
	var mp: Node = current_scene
	var all: Array = []
	_controls(mp, all)
	var marks: Array = all.filter(func(c): return (c as Control).has_meta("wound_mark"))
	ok(marks.size() == 2, "§5: the map shows %d wound marks — want two" % marks.size())
	var mk_consts: Dictionary = preload("res://battle_source.gd").constant_map(mp.get_script())
	var room: float = float(mk_consts.get("WOUND_MARK_W", 0.0))
	for mk in marks:
		var i := int((mk as Control).get_meta("wound_mark"))
		var tags := PackedStringArray()
		for k in _run.wounds_of(_run.party[i]):
			tags.append(String(info[String(k)][1]))
		ok((mk as Label).text == " ".join(tags) and (mk as Label).tooltip_text == String(_run.wound_words(_run.party[i]))
			and (mk as Control).mouse_filter == Control.MOUSE_FILTER_PASS, "§5: hero %d's mark reads '%s'" % [i, (mk as Label).text])
	var words := String(_run.wound_words(_run.party[0]))
	var long_lines: Array = Array(words.split("\n")).filter(func(l): return String(l).length() > CEILING)
	ok(long_lines.is_empty() and words.contains("by the Peddler for %d gold," % int(_run.wound_treat_price()))
		and words.contains("Concussion: 20% less maximum Rage") and not _flat(words).to_lower().contains("party"),
		"§5: the hover reads '%s'" % words)
	# The widest mark inside its room, and the badges inside theirs at the size they are drawn.
	if not marks.is_empty():
		var lbl: Label = marks[0]
		var font: Font = lbl.get_theme_font("font")
		var widest := 0.0
		for a in KINDS:
			for b in KINDS:
				for c in KINDS:
					var t := "%s %s %s" % [String(info[a][1]), String(info[b][1]), String(info[c][1])]
					widest = maxf(widest, font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x)
		print("    the widest mark draws %.0f px in its %.0f" % [widest, room])
		ok(widest <= room, "§5: the widest mark draws %.0f px in its %.0f" % [widest, room])
		var badge_room: float = float(mk_consts.get("CARD_W", 0.0)) - 16.0 - room - 4.0
		var four := "◆ 9 ability  ◆ 9 draft  ◆ 9 upgrade  ◆ 9 rune"
		var at12 := font.get_string_size(four, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var at10 := font.get_string_size(four, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		print("    every badge at once draws %.0f px at 12 and %.0f at 10, beside a mark, in %.0f" % [at12, at10, badge_room])
		ok(at10 <= badge_room, "§5: every badge at once draws %.0f px at its smaller size in the %.0f beside a mark" % [at10, badge_room])
		var card := Rect2(0, 0, float(mk_consts.get("CARD_W", 0.0)), float(mk_consts.get("CARD_H", 0.0)))
		var mbox := Rect2(lbl.position, lbl.size)
		ok(card.encloses(mbox) and mbox.end.y <= 114.0 and mbox.position.y >= 88.0, "§5: the mark's box %s leaves its row" % str(mbox))
	_run.clear_save()


# ── §6 — THE SAVE ─────────────────────────────────────────────────────────────

func _s6_save() -> void:
	print("\n§6 — the wounds ride the member through the save")
	var W := String(_k("WOUNDS"))
	_new_run()
	_run.party[1][W] = ["leg", "gash"]
	_run.save_run()
	var f := FileAccess.open(_run.save_path, FileAccess.READ)
	var data: Dictionary = f.get_var(true)
	f.close()
	var saved: Array = (data.get("party", []) as Array)
	ok(int(data.get("version", 0)) == int(_run.SAVE_VERSION) and saved.size() == 4 and _same((saved[1] as Dictionary).get(W, []), ["leg", "gash"]),
		"§6: the save holds version %s and %s" % [str(data.get("version")), str((saved[1] as Dictionary).get(W, [])) if saved.size() > 1 else "no line-up"])
	_run.party[1].erase(W)
	ok(bool(_run.load_run()) and _same(_run.wounds_of(_run.party[1]), ["leg", "gash"]), "§6: the load brought back %s" % str(_run.wounds_of(_run.party[1])))
	(saved[1] as Dictionary).erase(W)
	var w := FileAccess.open(_run.save_path, FileAccess.WRITE)
	w.store_var(data, true)
	w.close()
	ok(bool(_run.load_run()) and _same(_counts(), [0, 0, 0, 0]), "§6: a member without the key loaded with %s" % str(_counts()))
	# A key a save brings in is a key the code did not choose (IQ §4): the load keeps this build's kinds up to the limit, and
	# drops a value that is no list — read off the member's own key, not through `wounds_of`.
	_new_run()
	_run.party[1][W] = ["leg"]
	_run.party[2][W] = ["leg"]
	_run.save_run()
	var g := FileAccess.open(_run.save_path, FileAccess.READ)
	var gdata: Dictionary = g.get_var(true)
	g.close()
	((gdata["party"] as Array)[1] as Dictionary)[W] = ["gash", "a_later_kind", "hand", "leg", "concussion"]
	((gdata["party"] as Array)[2] as Dictionary)[W] = "gash"
	var g2 := FileAccess.open(_run.save_path, FileAccess.WRITE)
	g2.store_var(gdata, true)
	g2.close()
	ok(bool(_run.load_run()) and _same((_run.party[1] as Dictionary).get(W, []), ["gash", "hand", "leg"]) and not (_run.party[2] as Dictionary).has(W),
		"§6: a save's wounds loaded as %s and %s" % [str((_run.party[1] as Dictionary).get(W)), str((_run.party[2] as Dictionary).get(W))])
	_run.clear_save()


# ── §7 — THE BOT ──────────────────────────────────────────────────────────────

func _s7_bot() -> void:
	print("\n§7 — the bot's treatment (DV44), driven through the player's door")
	var W := String(_k("WOUNDS"))
	var reserve := int(RunSim.GOLD_RESERVE)
	var cases := [[reserve + PRICE * 2, 2], [reserve + PRICE * 10, 3], [reserve + PRICE - 1, 0]]
	for c in cases:
		_new_run()
		_run.party[0][W] = ["gash", "leg"]
		_run.party[3][W] = ["hand"]
		_run.gold = int(c[0])
		var before := int(RunSim.wounds_treated_shop)
		RunSim._shop_visit(_run)
		var treated := int(RunSim.wounds_treated_shop) - before
		var left := 0
		for n in _counts():
			left += int(n)
		ok(treated == int(c[1]) and left == 3 - int(c[1]), "§7: a merchant with %d gold: the bot treated %d, %d left — want %d" % [int(c[0]), treated, left, int(c[1])])
	var tsv := _doc("res://docs/reports/IU-bot-divergence.tsv")
	var row := ""
	for line in tsv.split("\n"):
		if String(line).begins_with("DV44\t"):
			row = line
	ok(row != "" and row.split("\t").size() >= 6 and String(row.split("\t")[5]) == "POLICY", "§7: the bot census holds no POLICY row DV44")


# ── §8 — THE DOCUMENTS ────────────────────────────────────────────────────────

func _s8_documents() -> void:
	print("\n§8 — the state and the master document, off the constants")
	var info: Dictionary = _k("WOUND_INFO")
	var cuts: Dictionary = _k("WOUND_CUTS")
	var parts := PackedStringArray()
	for kind in KINDS:
		parts.append("%s (%d%% less %s)" % [String(info[kind][0]), int(round(float(cuts[kind][1]) * 100.0)), String(info[kind][2])])
	var sentence := ("A hero still down when a fight is won takes one lasting wound, drawn at random: %s, %s, %s or %s; a hero carries at most %d, "
		+ "and the Peddler treats the oldest wound of the hero carrying the most for %d gold.") % [parts[0], parts[1], parts[2], parts[3],
		_ki("WOUND_LIMIT"), _ki("WOUND_TREAT_PRICE")]
	var state_md := _doc("res://docs/state.md")
	var master := _doc("res://docs/master.html")
	var st_bullet := _bullet(state_md, STATE_HEAD)
	var st_need: Array = ["max %d (`WOUND_LIMIT`)" % _ki("WOUND_LIMIT"), "for %d gold (`WOUND_TREAT_PRICE`)" % _ki("WOUND_TREAT_PRICE")]
	for kind in KINDS:
		st_need.append("%s (−%d%% " % [String(info[kind][0]), int(round(float(cuts[kind][1]) * 100.0))])
	var st_missing: Array = st_need.filter(func(n): return not st_bullet.contains(n))
	ok(st_missing.is_empty(), "§8: the state does not state the wounds' figures off the constants: '%s'" % [st_missing])
	ok(_untagged(master).contains(sentence), "§8: the master document does not state the wounds' figures off the constants: '%s'" % sentence)


# ── §9 — THE PLAYER's FILES ───────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§9: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
