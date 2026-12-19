# BATCH ID — ONE SURFACE, AND THE GLYPHS.
#
#   §1a THE PICK OVERLAY IS RETIRED, AND ITS CENSUS IS RE-READ AT THE DELETION: no script names it, the
#       card's CHOOSE opens the hero's own screen, and each of the four kinds of pick — the draft, the rune
#       cache, the zone boss's ability, the mini-boss's upgrade — opens that screen with its own section and
#       no other overlay. ABILITIES holds the draft's offer and the zone boss's, each labelled with its door
#       (*from the elite*, *from an event*, *from the zone boss*); UPGRADES names the card and what the
#       upgrade does to it; a section with nothing owed is absent; one Confirm commits all four; Later
#       leaves all four owed. THE CAP ACROSS TWO OFFERS: one free slot asks the boss's card a bench and the
#       draft's none; none free asks both, and the boss's bench offers no card the draft's benches. A card
#       in both offers is drawn in the other dead. A boss offer every card of which waits on an engine
#       says so, does not hold the Confirm, and stays owed.
#       **BATCH LJ — ONE PICKS SCREEN FOR EVERY HERO.** A section is a ROW now (meta `pick_row`, "<hero>:<kind>"),
#       labelled with its kind and door (*New ability · from the elite*, *Upgrade · from the mini-boss*, *Rune · from
#       the cache*); a card is a tile whose whole — its text and its computed block — reads in the detail box on
#       hover; the Confirm is the Done, always pressable, and there is no Later: the Done with nothing chosen is what
#       leaves a pick owed.
#   §1b THE LONGEST SCREEN, MEASURED: a hero owing all four at the cap with both bench steps, and one, two
#       and three sections, with and without a bench — every panel inside the screen and above the Confirm,
#       at the size it declares; every scroller draws Godot's bar exactly when its text outgrows it; the
#       Confirm and Later outside every scroller. The emptiest: an upgrade with nothing left to offer.
#       **BATCH LJ — RE-MEASURED ON THE ROWS**: everything the screen draws inside its 1536 × 864, every tile at the
#       size it declares, at most three a row; nothing scrolls; the Done and the pager below the rows and over none;
#       the detail box's text 258 px at font 11, every card hovered read whole inside it — and the longest of all,
#       every hero owing all four at the cap, PAGED: five rows a page at most, a hero's rows never split.
#   §1c THE WALKERS' ONE HELPER (`Gate.answer_hero_draft`) AT THE LONGEST AND THE EMPTIEST: four sections at
#       the cap, taken and declined, every section answered and both benches pressed; an empty cache let
#       go; a boss offer held back whole, not confirmed — and its census, by shape. BATCH LJ — the Done is always
#       pressable, so the held-back screen is CONFIRMED with nothing pressed on its offer, and stays owed.
#   §2  THE WORDS: the title names what is on the screen and never misnames it, for every combination of
#       the four; the owed line is one sentence and one constant tail; the counter counts to four in words
#       with no parenthesis; the Confirm says the title's noun; ABILITIES, UPGRADES and RUNES are the heads.
#       BATCH LJ — the title is the kinds alone (no hero: the screen is every hero's); the tail is *One click picks a
#       card; whatever you leave waits on the map.*; the counter is the Done's *Done — n of m chosen*, *Done* once
#       every row is decided (it names no noun, so it cannot misname one); the rows' kind words stand where the heads did.
#   §3a THE GLYPH SWEEP, KEPT: every ◆ and ↑ in the game's scripts and data, counted by file; in the
#       game's code (comments stripped) every ◆ is a pending pick's badge and ↑ is drawn at the four upgrade
#       surfaces and nowhere else; no data file carries either. **AND ○, THE FOURTH (II §0.4, the
#       designer's): ◆ a decision waits · ↑ an upgrade · ✦ a rune · ○ a thing you wear is paying nothing** —
#       every ○ in the game's code is the map card's Runes button (HC §5's tell, on it since IH §2) or a
#       rune slot's face for a worn rune that sits out (GX §1's marker, older than the glyph rules); no line
#       carries two of the four, and no data file carries ○. BATCH LJ §3 — ◆ is the card's Choose button (the one
#       door to the decision; the badges are gone), ✦'s map count is the label *✦ n held, not worn*, and HC §5's ○
#       rides the Loadout button, which replaced Kit and Runes.
#   §3b EACH SURFACE APART: a held upgrade reads ↑ on the battle button, the hero sheet's chip, the
#       Blacksmith's offer and the map card's corner; a pick reads ◆ and nothing else; a held rune ✦; none
#       of the three where another is meant; the room each surface gives the glyph, measured. BATCH LJ — the Kit
#       panel's row is the hero window's ability tile (its hover names the upgrade); the pick's ◆ is the Choose.
#   §3c THE CLASS PASSIVE's CHIP IS GONE AND THE PASSIVE IS READ ON THE HERO SHEET; A RARE RELIC READS RARE
#       on the shelf and in the picker, the picker's widest row measured against its button.
#   §4a THE VOW's CHIP SAYS WHAT IT SILENCES — his ground's reflect, the Ruin draught, Suffering's heal —
#       with the heal figure read off his payload; nobody unvowed, and nobody vowed who holds none of the
#       three, wears it.
#   §4b MIRRORBOUND's CARD AGAINST ITS CODE: a quarter, the floor of 1 on an attack that deals nothing, both
#       sides — each read off the line and driven on a real board.
#   §4c THE MAP CARD's KIT BUTTON IS INSIDE ITS CARD, at its widest face, and clear of CHOOSE and of the Runes
#       button beside it (IH §2 — the core-rune line that stood there is gone). BATCH LJ §3 — Kit and Runes are one
#       Loadout button, widest as *○ Loadout*; the card's other way to his runes is its three rune slots, held inside
#       the card and clear of Loadout and Choose; the Runes button is asserted GONE (inverted: nothing replaced it).
#   §9  The player's files are as this gate found them.
#
# **WHAT THIS GATE CANNOT SEE, SAID FIRST.** Whether the sections read well is a playtest question; this
# asserts what each one holds, says and costs, and measures where it sits. The Sanctity and the dice the
# class passive's chip was spending (four events and four floats a spawn) are PRINTED in §3c, not priced.
# `Run` is fetched off the tree, never named in a preload.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script check_id.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://id_profile.json"
const SCRATCH_RELICS := "user://id_relics.json"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SEED := 20261013
const VOW := "vow_of_silence"
const KINDS := ["draft", "boss", "upgrade", "rune"]

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH ID — ONE SURFACE, AND THE GLYPHS")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	seed(SEED)
	await _s1a_the_overlay_is_gone()
	await _s1a_the_sections()
	await _s1a_the_cap_across_offers()
	await _s1a_held_back_and_shared()
	await _s1b_the_longest()
	await _s1c_the_helper()
	await _s2_the_words()
	_s3a_the_sweep()
	await _s3b_each_surface()
	await _s3c_the_passive_and_the_relics()
	await _s4a_the_vow()
	await _s4b_mirrorbound()
	await _s4c_the_kit_button()
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "")
	Engine.time_scale = 1.0
	_s9_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────────

func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta(relic_ids: Array = []) -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Profile.set_flag("run_framing_seen")
	Profile.set_flag("skill_check_taught")
	Profile.set_flag("defensive_check_taught")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string(JSON.stringify(relic_ids))
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		var key := String(_run.party[i]["key"])
		_run.awaken(i, Runes.engine_rune_id(String(Classes.class_engines(key)[0])))
	_run.specs_chosen = true
	_run.active = true
	_run.rune_bag = []
	_run.pending_rune_drops = []
	_run.party_runes = []
	_run.pending_item_offers = []


func _to_map() -> Node:
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 6)
	Engine.time_scale = 1.0
	return current_scene


# His kit filled to the cap, less `leave` slots, with cards his class can be drafted.
func _fill(m: Dictionary, leave: int) -> void:
	for n in Classes.offerable(Classes.draft_pool(String(m["key"])), _run.held_engines(m)):
		if _run.ability_slots_used(m) >= _run.ability_slot_cap() - leave:
			break
		if not _run.owned_ability_names(m).has(String(n)):
			_run.hold_ability(m, String(n), true)


# The picks of `kinds` owed by `m`, each through its own award door.
func _owe(m: Dictionary, kinds: Array) -> void:
	for k in kinds:
		match String(k):
			"draft":
				_run.award_draft_pick(m)
			"event":
				_run.award_draft_pick(m, "event")
			"boss":
				_run.award_ability_pick(m)
			"upgrade":
				_run.award_upgrade_pick(m)
			"rune":
				_run.queue_rune_pick(m, _run.roll_rune_candidates(m))


func _owed(m: Dictionary) -> Array:
	return [_run.pick_owed(m, "draft"), _run.pick_owed(m, "ability"),
		_run.pick_owed(m, "upgrade"), _run.pick_owed(m, "rune")]


func _press(n: Node, method: String, k := 0) -> Array:
	if n == null:
		return []
	var bs: Array = Gate.bound_buttons(n, method)
	if bs.size() <= k:
		return []
	var args := Gate.bound_args(bs[k], method)
	(bs[k] as Button).emit_signal("pressed")
	return args


func _all(n: Node, cls: String) -> Array:
	var out: Array = []
	if n == null:
		return out
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_front()
		if cur.is_class(cls) and not cur.is_queued_for_deletion():
			out.append(cur)
		for c in cur.get_children():
			stack.append(c)
	return out


func _texts(n: Node) -> Array:
	var out: Array = []
	for l in _all(n, "Label"):
		out.append(String((l as Label).text))
	# A pick tile's, the detail box's and a road tile's foot's words are RichTextLabels since LQ (`Keywords.rich`, their
	# keywords drawn), which `is_class("Label")` does not answer for: read as shown, as the Labels' text was.
	for r in _all(n, "RichTextLabel"):
		out.append(String((r as RichTextLabel).get_parsed_text()))
	for b in _all(n, "Button"):
		out.append(String((b as Button).text))
	return out


func _with_meta(n: Node, key: String) -> Array:
	var out: Array = []
	for c in _all(n, "Control"):
		if (c as Control).has_meta(key):
			out.append(c)
	return out


func _metas(n: Node, key: String) -> Array:
	return _with_meta(n, key).map(func(c): return String((c as Control).get_meta(key)))


func _label_at_y(n: Node, y: int) -> String:
	for l in _all(n, "Label"):
		if int((l as Label).position.y) == y:
			return String((l as Label).text)
	return ""


# The title, the owed line and the Confirm's face of the hero's screen up now. BATCH LJ §1 — the one picks screen's
# own labels at its top: the title at y 10, the owed line at y 62 (8 and 52 before feat/1080p), each read only when exactly one of the screen's own
# children stands there (a row's hero name sits at y 8 inside its row's box, never on the screen itself).
func _title(mp: Node) -> String:
	return _own_label_at_y(Gate.hero_draft(mp), 10)


func _owed_line(mp: Node) -> String:
	return _own_label_at_y(Gate.hero_draft(mp), 62)


func _own_label_at_y(n: Node, y: int) -> String:
	if n == null:
		return ""
	var at: Array = n.get_children().filter(func(c): return (c is Label and not c.is_queued_for_deletion()
		and int((c as Label).position.y) == y))
	return String((at[0] as Label).text) if at.size() == 1 else ""


# BATCH LJ §1 — every Button of `n`, disabled ones too, whose press is bound to one of `methods`.
func _bound_any(n: Node, methods: Array) -> Array:
	var out: Array = []
	for b in _all(n, "Button"):
		for c in (b as Button).pressed.get_connections():
			if methods.has((c["callable"] as Callable).get_method()):
				out.append(b)
				break
	return out


# BATCH LJ §1 — the picks screen's detail box (meta `picks_detail`): [panel, head label, body label], or [].
func _detail(hd: Node) -> Array:
	var ps: Array = _with_meta(hd, "picks_detail") if hd != null else []
	if ps.size() != 1:
		return []
	# The body is a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn), the head still a Label: both kept, in order.
	var ls: Array = (ps[0] as Node).get_children().filter(func(c): return c is Label or c is RichTextLabel)
	return [ps[0], ls[0], ls[1]] if ls.size() == 2 else []


# BATCH LJ §3 — the engine rune `pid` slotted.
func _eng(pid: String) -> Dictionary:
	var r: Dictionary = Runes.build(Runes.engine_rune_id(pid))
	r["equipped"] = true
	return r


func _confirm(mp: Node) -> Button:
	for b in _all(Gate.hero_draft(mp), "Button"):
		for c in (b as Button).pressed.get_connections():
			if (c["callable"] as Callable).get_method() == "_confirm_hero_draft":
				return b
	return null


func _in_scroller(n: Node) -> bool:
	var p: Node = n.get_parent() if n != null else null
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func _modals(mp: Node) -> Array:
	var out: Array = []
	for c in mp.get_children():
		if c is Control and not c.is_queued_for_deletion() \
				and [60, 62, 64, 70, 72, 74].has((c as Control).z_index):
			out.append(c)
	return out


func _rune(id: String) -> Dictionary:
	var r: Dictionary = Runes.build(id)
	r["equipped"] = true
	return r


func _board(specs: Array, over: Dictionary) -> Node:
	var s: Node = await Gate.spawn(self, specs, {"deterministic": true, "party": over})
	Engine.time_scale = 50.0
	return s


func _clear(scene: Node) -> void:
	if scene != null and is_instance_valid(scene):
		scene.queue_free()
	Engine.time_scale = 1.0
	await Gate.frames(self, 3)


func _hero(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if not (h as BattleUnit).is_companion and String((h as BattleUnit).hero_key) == key:
			return h
	return null


# ── §1a — THE PICK OVERLAY IS RETIRED; EVERY KIND OPENS THE HERO'S SCREEN ───────────────────────

func _s1a_the_overlay_is_gone() -> void:
	print("\n§1a — the pick overlay is retired, its census re-read: every kind opens the hero's screen")
	# NO SCRIPT NAMES IT, comments stripped — so no caller is left to open what is not there.
	var named: Array = []
	var dir := DirAccess.open("res://scripts")
	for f in dir.get_files():
		if f.ends_with(".gd"):
			var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f))
			for needle in ["_open_pick_overlay", "_finish_take", "_pick_group"]:
				if src.contains(needle):
					named.append("%s: %s" % [f, needle])
	ok(named.is_empty(), "§1a: the game's scripts still name the retired overlay: %s" % [named])
	var map_src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/map_screen.gd"))
	ok(map_src.count("func _open_hero_draft(") == 1 and map_src.contains("pick_btn.pressed.connect(_open_hero_draft.bind(idx))"),
		"§1a: the card's CHOOSE does not open the hero's own screen")
	# THE CENSUS AT THE DELETION: the kinds a pick can be are the four, and each opens his screen with its
	# own section and nothing else up.
	ok(Array(_run.PICK_KINDS) == ["draft", "rune", "ability", "upgrade"],
		"§1a: the pick kinds are %s — a fifth kind owes the screen a section" % [_run.PICK_KINDS])
	# BATCH LJ §1 — each kind is the hero's ROW (meta `pick_row` "<hero>:<kind>"), and his screen holds that row alone.
	for k in KINDS:
		_new_run()
		var m: Dictionary = _run.party[2]
		_owe(m, [k])
		var mp := await _to_map()
		var hd: Node = Gate.hero_draft(mp)
		var others: Array = _modals(mp).filter(func(c): return c != hd)
		var rows: Array = _metas(hd, "pick_row") if hd != null else []
		var has_it: bool = rows == ["2:%s" % k]
		ok(hd != null and int(hd.get_meta("hero_draft")) == 2 and has_it and others.is_empty(),
			"§1a (%s): the arrival did not open the Cleric's screen with its section alone (screen %s, section %s, other overlays %d)" % [
				k, hd != null, has_it, others.size()])
		# BATCH LJ §1 — THERE IS NO LATER: the screen's one way out is its Done (meta `picks_done`), always pressable, and
		# pressed with nothing chosen it commits nothing — the pick stays owed and the screen shuts. The card's CHOOSE —
		# bound to the screen, not to an overlay — reopens it.
		var before := _owed(m)
		var done: Button = _confirm(mp)
		var done_ok: bool = done != null and done.has_meta("picks_done") and not done.disabled
		_press(hd, "_confirm_hero_draft")
		await Gate.frames(self, 2)
		ok(done_ok and Gate.hero_draft(mp) == null and _owed(m) == before,
			"§1a (%s): Done with nothing chosen did not leave the pick owed and the screen shut (owed %s, was %s)" % [k, _owed(m), before])
		var choose: Button = Gate.bound_button(mp, "_open_hero_draft", [2])
		ok(choose != null and Gate.bound_button(mp, "_open_hero_draft", [0]) == null,
			"§1a (%s): the Cleric's card carries no CHOOSE bound to his screen, or another card does" % k)
		if choose != null:
			choose.emit_signal("pressed")
			await Gate.frames(self, 2)
		ok(Gate.hero_draft(mp) != null and _modals(mp).size() == 1,
			"§1a (%s): the CHOOSE did not reopen his screen alone" % k)
		mp.call("_shut_hero_draft")
	print("    four kinds, four screens, no other overlay; Done with nothing chosen keeps each, CHOOSE reopens each")


func _s1a_the_sections() -> void:
	print("\n§1a — the sections (rows since LJ): both offers, each labelled with its door; the upgrade names the card and what it does")
	# AN ELITE'S DRAFT, AN EVENT'S DRAFT, A FIXTURE'S (no record): each labelled by its door.
	for src in [["draft", "from the elite"], ["event", "from an event"], ["none", "from an elite or an event"]]:
		_new_run()
		var m: Dictionary = _run.party[0]
		if String(src[0]) == "none":
			m["draft_candidates"] = [_run.roll_draft_offer(m)]
			m["draft_picks_owed"] = 1
		else:
			_owe(m, [src[0]])
		var mp := await _to_map()
		var hd: Node = Gate.hero_draft(mp)
		# BATCH LJ §1 — the door is named in the row's kind words, *New ability · <door>*.
		ok(hd != null and _texts(hd).has("New ability · %s" % src[1]),
			"§1a: a %s draft is not labelled '%s' (%s)" % [src[0], src[1], _texts(hd) if hd != null else "no screen"])
		if hd != null:
			mp.call("_shut_hero_draft")
	# THE DRAFT AND THE ZONE BOSS's ABILITY: one ABILITIES section, two offers, two labels; UPGRADES and RUNES apart.
	_new_run()
	var m2: Dictionary = _run.party[1]
	_owe(m2, ["draft", "boss", "upgrade", "rune"])
	var mp2 := await _to_map()
	var hd2: Node = Gate.hero_draft(mp2)
	# BATCH LJ §1 — ONE ROW A KIND, IN ID's ORDER: the draft's offer and the zone boss's are two rows of his, then the
	# upgrade's, then the cache's — each labelled with its kind and its door.
	var rows2: Array = _metas(hd2, "pick_row")
	ok(rows2 == ["1:draft", "1:boss", "1:upgrade", "1:rune"],
		"§1a: four owed did not draw the hero four rows — the draft's, the zone boss's, the upgrade's and the cache's, in that order (rows %s)" % [rows2])
	ok(_texts(hd2).has("New ability · from the elite") and _texts(hd2).has("New ability · from the zone boss")
			and _texts(hd2).has("Upgrade · from the mini-boss") and _texts(hd2).has("Rune · from the cache"),
		"§1a: an offer is not labelled with its door")
	# The boss's cards draw through the draft's renderer: each live card is a button bound to `_stage_boss`,
	# and its computed block is drawn under it as the draft's is.
	var live_b: Array = _run.ability_choice(m2)
	var boss_btns: Array = Gate.bound_buttons(hd2, "_stage_boss").map(func(b): return String(Gate.bound_args(b, "_stage_boss")[1]))
	ok(not live_b.is_empty() and boss_btns == live_b,
		"§1a: the boss's offer drew %s where its live list is %s" % [boss_btns, live_b])
	# BATCH LJ §1 — A TILE SHOWS ITS TEXT CUT AND ITS FOOT; THE WHOLE CARD, ITS COMPUTED BLOCK WITH IT, READS IN THE DETAIL
	# BOX when the pointer is over it — the boss's first card's as the draft's first card's.
	var res2 := String(Classes.hero_config(String(m2["key"])).get("resource_name", "Mana"))
	var block_read: Array = []
	for meth in ["_stage_draft", "_stage_boss"]:
		var t0: Array = Gate.hero_buttons(hd2, meth, 1)
		var d0: Array = _detail(hd2)
		if t0.is_empty() or d0.is_empty():
			block_read.append([meth, "no tile or no detail box"])
			continue
		var nm0 := String(Gate.bound_args(t0[0], meth)[1])
		var blk0 := Classes.computed_block(Classes.pool_ability(nm0), 0, res2)
		(t0[0] as Button).emit_signal("mouse_entered")
		# The detail box's body is a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): its words read as shown.
		var said0: String = String((d0[2] as RichTextLabel).get_parsed_text()) if d0[2] is RichTextLabel else String((d0[2] as Label).text)
		block_read.append([nm0, String((d0[1] as Label).text) == nm0 and said0.contains(blk0)])
	ok(block_read.size() == 2 and block_read.all(func(r): return typeof(r[1]) == TYPE_BOOL and bool(r[1])),
		"§1a: the boss's first card is not drawn with its computed block, as a draft's card is (%s)" % [block_read])
	mp2.call("_shut_hero_draft")
	# UPGRADES: each choice names the card and the upgrade, says what the upgrade does, and what it does to THIS card.
	# (BATCH LJ — the upgrade's row: each tile's name is *card: upgrade*, its text the upgrade's, its foot the move.)
	_new_run()
	var m3: Dictionary = {}
	var card := ""
	for hm in _run.party:
		for n in _run.owned_ability_names(hm):
			var ab: Ability = Classes.pool_ability(String(n))
			if card == "" and ab != null and ab.damage > 0 and ab.cooldown > 0:
				card = String(n)
				m3 = hm
	var card_pick := "%s on the %s, the first owned card with damage and a cooldown in party order, then each hero's owned-card order" % [
		card, String(m3.get("key", ""))]
	ok(card != "", "§1a: the premise — a hero carries a card with damage and a cooldown")
	if card == "":
		return
	m3["up_candidates"] = [[{"id": "up_damage", "ability": card}, {"id": "up_cooldown", "ability": card},
		{"id": "up_pierce", "ability": card}]]
	m3["up_picks_owed"] = 1
	var mp3 := await _to_map()
	var hd3: Node = Gate.hero_draft(mp3)
	var tx: Array = _texts(hd3)
	var base: Ability = Classes.pool_ability(card)
	var honed := "Damage: %d%% → %d%%" % [base.damage, int(round(base.damage * 1.5))]
	var quick := ("Cooldown: %d → %d" % [base.cooldown, base.cooldown - 2]) if base.cooldown > 2 \
		else "Cooldown: %d turn%s → none" % [base.cooldown, "" if base.cooldown == 1 else "s"]
	ok(card != "" and tx.has("%s: Honed" % card) and tx.has("%s: Quickened" % card) and tx.has("%s: Piercing" % card),
		("§1a: the UPGRADES section does not name each choice as card: upgrade (%s)" % [tx]) + " — %s" % card_pick)
	ok(tx.has(_run.upgrade_desc("up_damage")) and tx.has(_run.upgrade_desc("up_pierce")),
		"§1a: the UPGRADES section does not say what each upgrade does" + " — %s" % card_pick)
	ok(tx.has(honed) and tx.has(quick), ("§1a: the UPGRADES section does not show what Honed and Quickened do to %s ('%s', '%s' in %s)" % [card, honed, quick, tx]) + " — %s" % card_pick)
	ok(_run.upgrade_preview(m3, {"id": "up_pierce", "ability": card}) == "",
		"§1a: Piercing moves a figure the card's block prints — the premise of a choice shown with its sentence alone" + " — %s" % card_pick)
	print("    %s: '%s', '%s', Piercing its sentence alone" % [card, honed, quick])
	mp3.call("_shut_hero_draft")
	# ONE CONFIRM COMMITS ALL FOUR, at the cap, both benches; the benched kept.
	_new_run()
	var m4: Dictionary = _run.party[2]
	_fill(m4, 0)
	_owe(m4, ["draft", "boss", "upgrade", "rune"])
	var ups0: int = (m4.get("upgrades", []) as Array).size()
	var mp4 := await _to_map()
	var a: Dictionary = await Gate.answer_hero_draft(self, mp4, true)
	var eq: Array = _run.equipped_ability_names(m4)
	ok(bool(a.get("confirmed", false)) and _owed(m4) == [0, 0, 0, 0],
		"§1a: one Confirm did not commit all four (owed %s, %s)" % [_owed(m4), a])
	ok(eq.has(String(a["card"])) and eq.has(String(a["boss"])) and not eq.has(String(a["bench"]))
			and not eq.has(String(a["boss_bench"])) and String(a["bench"]) != String(a["boss_bench"])
			and (m4["bm_abilities"] as Array).has(String(a["bench"])) and (m4["bm_abilities"] as Array).has(String(a["boss_bench"])),
		"§1a: at the cap the two cards are not carried and the two benched kept (%s, carried %s)" % [a, eq])
	ok(_run.ability_slots_used(m4) == _run.ability_slot_cap() and (m4["upgrades"] as Array).size() == ups0 + 1,
		"§1a: the kit left its cap or the upgrade did not land")


func _s1a_the_cap_across_offers() -> void:
	print("\n§1a — the cap across two offers: the Confirm's order counts it")
	_new_run()
	var m: Dictionary = _run.party[1]
	_fill(m, 1)
	_owe(m, ["draft", "boss"])
	var mp := await _to_map()
	# BATCH LJ §1 — THE LEDGER STATES THE COST BEFORE THE CHOICE: each undecided ability row reads it (once a card is
	# staged, that row's state names what it benches), so it is read here, both rows undecided — on both.
	var ledger := "Ability slots %d of %d  —  taking both means benching one" % [_run.ability_slots_used(m), _run.ability_slot_cap()]
	var ledger_n: int = _texts(Gate.hero_draft(mp)).count(ledger)
	_press(Gate.hero_draft(mp), "_stage_draft")
	await Gate.frames(self, 1)
	ok(Gate.bound_buttons(Gate.hero_draft(mp), "_open_drop_overlay").is_empty(),
		"§1a: with one slot free the draft's card asks a bench")
	_press(Gate.hero_draft(mp), "_stage_boss")
	await Gate.frames(self, 1)
	var steps: Array = Gate.bound_buttons(Gate.hero_draft(mp), "_open_drop_overlay")
	ok(steps.size() == 1 and String(Gate.bound_args(steps[0], "_open_drop_overlay")[1]) == "ability",
		"§1a: with one slot free and the draft's card staged, the boss's card does not ask the bench")
	ok(ledger_n == 2, "§1a: the ledger does not say taking both costs a bench")
	_press(Gate.hero_draft(mp), "_stage_draft_decline")
	await Gate.frames(self, 1)
	ok(Gate.bound_buttons(Gate.hero_draft(mp), "_open_drop_overlay").is_empty() \
			and _confirm(mp) != null and not _confirm(mp).disabled,
		"§1a: with the draft declined the boss's card still asks the bench, or the screen will not confirm")
	mp.call("_shut_hero_draft")
	# NONE FREE: both ask, and the boss's bench offers no card the draft's benches.
	_new_run()
	var m2: Dictionary = _run.party[1]
	_fill(m2, 0)
	_owe(m2, ["draft", "boss"])
	var mp2 := await _to_map()
	_press(Gate.hero_draft(mp2), "_stage_draft")
	await Gate.frames(self, 1)
	_press(Gate.hero_draft(mp2), "_stage_boss")
	await Gate.frames(self, 1)
	var kinds: Array = Gate.bound_buttons(Gate.hero_draft(mp2), "_open_drop_overlay").map(
		func(b): return String(Gate.bound_args(b, "_open_drop_overlay")[1]))
	ok(kinds == ["draft", "ability"], "§1a: with no slot free both cards do not ask a bench (%s)" % [kinds])
	var d_bench := String(_press(Gate.hero_draft(mp2), "_open_drop_overlay", 0)[2]) if kinds.size() == 2 else ""
	await Gate.frames(self, 1)
	var first: Array = Gate.pick_choices(Gate.overlay(mp2, 64))
	var named := String(((first[0] as Button).get_meta("choice") as Array)[1][1]) if not first.is_empty() else ""
	if not first.is_empty():
		(first[0] as Button).emit_signal("pressed")
	await Gate.frames(self, 1)
	for b in Gate.bound_buttons(Gate.hero_draft(mp2), "_open_drop_overlay"):
		if String(Gate.bound_args(b, "_open_drop_overlay")[1]) == "ability":
			(b as Button).emit_signal("pressed")
	await Gate.frames(self, 1)
	var second: Array = Gate.pick_choices(Gate.overlay(mp2, 64)).map(
		func(b): return String(((b as Button).get_meta("choice") as Array)[1][1]))
	ok(d_bench != "" and named != "" and not second.is_empty() and not second.has(named),
		"§1a: the boss's bench step offers %s, the card the draft's benches (%s)" % [second, named])
	for ov in _modals(mp2):
		if (ov as Control).z_index == 64:
			ov.queue_free()
	mp2.call("_shut_hero_draft")
	await Gate.frames(self, 1)
	# THE BOSS's COMMIT DOOR ITSELF (`_pick_ability`), which the screen never reaches unbenched at the cap — so its own
	# refusal is driven here, not left to a source needle: at the cap with no bench it refuses and moves nothing; at the cap
	# with a bench it commits and benches that card; below the cap a bench named is not taken.
	_new_run()
	var m3: Dictionary = _run.party[1]
	_fill(m3, 0)
	_owe(m3, ["boss"])
	var mp3 := await _to_map()
	mp3.call("_shut_hero_draft")
	var offer3: Array = _run.ability_choice(m3)
	var card3 := String(offer3[0]) if not offer3.is_empty() else ""
	var kit3: Array = (m3["bm_equipped"] as Array).duplicate()
	var why3 := String(mp3.call("_pick_ability", 1, card3, ""))
	ok(card3 != "" and why3 == "the kit is full — name an ability to bench" and int(_owed(m3)[1]) == 1
			and m3["bm_equipped"] == kit3,
		"§1a: at the cap the boss's commit door took %s with no bench ('%s', owed %d)" % [card3, why3, int(_owed(m3)[1])])
	var bench3 := String(kit3[0]) if not kit3.is_empty() else ""
	var why3b := String(mp3.call("_pick_ability", 1, card3, bench3))
	ok(why3b == "" and (m3["bm_equipped"] as Array).has(card3) and not (m3["bm_equipped"] as Array).has(bench3)
			and int(_owed(m3)[1]) == 0,
		"§1a: at the cap with %s named the boss's commit door did not take %s and bench it ('%s')" % [bench3, card3, why3b])
	_new_run()
	var m4: Dictionary = _run.party[1]
	_fill(m4, 2)
	_owe(m4, ["boss"])
	var mp4 := await _to_map()
	mp4.call("_shut_hero_draft")
	var offer4: Array = _run.ability_choice(m4)
	var card4 := String(offer4[0]) if not offer4.is_empty() else ""
	var earned4: Array = (m4["bm_equipped"] as Array).duplicate()
	var why4 := String(mp4.call("_pick_ability", 1, card4, String(earned4[0]) if not earned4.is_empty() else ""))
	ok(card4 != "" and not earned4.is_empty() and why4 == "" and (m4["bm_equipped"] as Array).has(card4)
			and (m4["bm_equipped"] as Array).has(String(earned4[0])),
		"§1a: below the cap the boss's commit door benched the card it was handed (%s, '%s')" % [earned4, why4])
	await Gate.frames(self, 1)


func _s1a_held_back_and_shared() -> void:
	print("\n§1a — a boss offer held back whole stays owed and does not hold the Confirm; a card in both offers is taken once")
	_new_run()
	var m: Dictionary = _run.party[2]
	var gated: Array = Classes.draft_pool("cleric").filter(func(n): return Classes.engine_read(String(n)) != "")
	m["bm_candidates"] = [gated.slice(0, 3)]
	m["bm_picks_owed"] = 1
	for e in m.get("engines", []):
		(e as Dictionary)["equipped"] = false
	ok(gated.size() >= 3 and _run.ability_choice(m).is_empty() and _run.ability_choice_withheld(m).size() == 3,
		"§1a: the premise — three cards that wait on an engine, none slotted")
	var mp := await _to_map()
	var hd: Node = Gate.hero_draft(mp)
	var says_wait := false
	for t in _texts(hd):
		if String(t).begins_with("The offer holds 3 more that wait on") and String(t).ends_with("Equip it and they return."):
			says_wait = true
	ok(says_wait and _texts(hd).has("nothing to take now — the pick stays owed"),
		"§1a: the held-back offer does not say what it waits on and that the pick stays owed (%s)" % [_texts(hd)])
	# BATCH LJ §1 — the Done, never disabled: nothing on the screen can be answered, so it counts nothing and reads "Done".
	ok(_confirm(mp) != null and not _confirm(mp).disabled and _confirm(mp).text == "Done",
		"§1a: a screen with nothing to take shows '%s'" % (_confirm(mp).text if _confirm(mp) != null else "no Confirm"))
	mp.call("_shut_hero_draft")
	# BESIDE A DRAFT: the draft confirms, the boss's pick stays owed and stored.
	_owe(m, ["draft"])
	var mp2 := await _to_map()
	_press(Gate.hero_draft(mp2), "_stage_draft")
	await Gate.frames(self, 1)
	var c2: Button = _confirm(mp2)
	ok(c2 != null and not c2.disabled and c2.text == "Done",
		"§1a: the draft decided beside a held-back boss offer did not light the Confirm ('%s')" % (c2.text if c2 != null else ""))
	if c2 != null:
		c2.emit_signal("pressed")
		await Gate.frames(self, 3)
	ok(_run.pick_owed(m, "draft") == 0 and _run.pick_owed(m, "ability") == 1 and (m["bm_candidates"] as Array).size() == 1,
		"§1a: the Confirm did not take the draft and keep the boss's pick owed and stored (owed %s)" % [_owed(m)])
	if Gate.hero_draft(current_scene) != null:
		current_scene.call("_shut_hero_draft")
	# A CARD IN BOTH OFFERS: staged in the draft's, drawn dead in the boss's, and refused there.
	_new_run()
	var w: Dictionary = _run.party[0]
	_owe(w, ["draft", "boss"])
	var x := String((w["draft_candidates"] as Array)[0][0])
	((w["bm_candidates"] as Array)[0] as Array)[0] = x
	var mp3 := await _to_map()
	var shared: bool = _run.ability_choice(w).has(x) and _run.draft_choice(w).has(x)
	ok(shared, "§1a: the premise — %s in both live offers" % x)
	mp3.call("_stage_draft", 0, x)
	await Gate.frames(self, 1)
	# BATCH LJ §1 — the boss's tile for it is drawn disabled, its foot saying where it was chosen.
	var dead := false
	for b in _bound_any(Gate.hero_draft(mp3), ["_stage_boss"]):
		if (b as Button).disabled and Gate.bound_args(b, "_stage_boss") == [0, x] \
				and _all(b, "Label").any(func(l): return String((l as Label).text) == "chosen from the elite"):
			dead = true
	ok(dead and Gate.bound_button(Gate.hero_draft(mp3), "_stage_boss", [0, x]) == null,
		"§1a: the boss's copy of %s is pressable while the draft's is staged" % x)
	mp3.call("_stage_boss", 0, x)
	await Gate.frames(self, 1)
	ok(String(mp3.call("_stage_of", 0)["bcard"]) == "", "§1a: the boss's offer staged %s, which the draft's has" % x)
	mp3.call("_shut_hero_draft")


# ── §1b — THE LONGEST SCREEN, MEASURED ──────────────────────────────────────────────────────

# BATCH LJ §1 — RE-MEASURED ON THE ROWS. The four-column screen's panels and scrollers are gone; what is measured is what
# the one picks screen draws: every control of it inside 1536 × 864 (`inside`); every tile (meta `pick_tile`) at the size
# it declares (`grew`) and at most three a row (`widest_row`, by the tiles' top edge); the rows' parts — each row's box
# (meta `pick_row`), its tiles and its action buttons — spanning `span` px and ending at `lowest`; the Done and the pager
# below every row part and over none (`clear`); no scroller at all (`scrollers`); and the detail box's body text
# (`detail`) 258 px at font 11, with every tile hovered in turn and the tallest card's text read whole inside the box
# (`tallest`, `fits`). A Label is read by the text it draws, not by its box: a Label's box is clamped up to its text's
# minimum and is never shrunk after, so a tile's description — sized before it wraps — keeps a box hundreds of px tall
# while it draws its three lines; what it draws ends at its minimum height at its own width, less its style's foot.
# Every tile measured on every screen is counted into `_tiles_measured`, and one that is not drawn at the size it
# declares into `_tiles_grown`, for the one verdict after the last screen.
var _tiles_measured := 0
var _tiles_grown: Array = []


func _drawn_rect(c: Control) -> Rect2:
	var r := c.get_global_rect()
	if c is Label:
		var lb: Label = c
		var sb: StyleBox = lb.get_theme_stylebox("normal")
		var drawn: float = lb.get_minimum_size().y - (sb.get_margin(SIDE_BOTTOM) if sb != null else 0.0)
		r = Rect2(r.position, Vector2(r.size.x, minf(r.size.y, drawn)))
	elif c is RichTextLabel:  # a tile's and the detail box's words since LQ (`Keywords.rich`, keywords drawn): its words' height, as a Label's
		r = Rect2(r.position, Vector2(r.size.x, minf(r.size.y, float((c as RichTextLabel).get_content_height()))))
	return r


func _measure(mp: Node, label: String) -> Dictionary:
	var hd: Node = Gate.hero_draft(mp)
	var out := {"label": label, "rows": 0, "tiles": 0, "tile_rows": 0, "widest_row": 0, "inside": hd != null, "grew": false,
		"span": 0.0, "lowest": 0.0, "scrollers": 0, "clear": hd != null, "detail": "", "tallest": 0.0, "box": 0.0,
		"fits": hd != null, "astray": []}
	if hd == null:
		return out
	for c in _all(hd, "Control"):
		if c == hd or not (c as Control).is_visible_in_tree():
			continue
		var r := _drawn_rect(c)
		if r.position.x < -0.5 or r.end.x > 1536.5 or r.position.y < -0.5 or r.end.y > 864.5:
			out["inside"] = false
			(out["astray"] as Array).append("off-screen %s '%s' drawn %s (box %s)" % [c.get_class(), String(c.get("text")).left(24), r,
				(c as Control).get_global_rect()])
	var parts: Array = _with_meta(hd, "pick_row") + _with_meta(hd, "pick_tile") \
		+ _bound_any(hd, ["_open_drop_overlay", "_stage_spend", "_stage_draft_decline", "_stage_draft_rune"])
	var lo := 1536.0
	var hi := 0.0
	for p in parts:
		var r2 := (p as Control).get_global_rect()
		lo = minf(lo, r2.position.x)
		hi = maxf(hi, r2.end.x)
		out["lowest"] = maxf(float(out["lowest"]), r2.end.y)
	out["span"] = hi - lo
	out["rows"] = _with_meta(hd, "pick_row").size()
	var per_y := {}
	for t in _with_meta(hd, "pick_tile"):
		var tc: Control = t
		out["tiles"] += 1
		_tiles_measured += 1
		if not tc.size.is_equal_approx(tc.custom_minimum_size):
			out["grew"] = true
			_tiles_grown.append("'%s' drawn %s of %s declared (its minimum %s)" % [String(tc.get_meta("pick_tile")), tc.size,
				tc.custom_minimum_size, tc.get_combined_minimum_size()])
		var ky := int(round(tc.get_global_rect().position.y))
		per_y[ky] = int(per_y.get(ky, 0)) + 1
	out["tile_rows"] = per_y.size()
	for ky2 in per_y:
		out["widest_row"] = maxi(int(out["widest_row"]), int(per_y[ky2]))
	out["scrollers"] = _all(hd, "ScrollContainer").size()
	for b in _bound_any(hd, ["_confirm_hero_draft", "_picks_turn"]):
		var rb := (b as Control).get_global_rect()
		if rb.position.y < float(out["lowest"]):
			out["clear"] = false
			(out["astray"] as Array).append("'%s' above the rows' foot %s" % [String((b as Button).text), rb])
		for p2 in parts:
			if rb.intersects((p2 as Control).get_global_rect()):
				out["clear"] = false
				(out["astray"] as Array).append("'%s' over a row part %s" % [String((b as Button).text), rb])
	var d: Array = _detail(hd)
	if d.is_empty():
		out["detail"] = "no detail box"
		out["fits"] = false
		return out
	# The body is a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): held as a Control, its size `normal_font_size`.
	var body: Control = d[2]
	out["detail"] = "%d px at font %d" % [int(round(body.size.x)), body.get_theme_font_size("normal_font_size" if body is RichTextLabel else "font_size")]
	out["box"] = (d[0] as Control).size.y
	for t2 in _with_meta(hd, "pick_tile"):
		(t2 as Button).emit_signal("mouse_entered")
		var foot: float = body.position.y + body.get_minimum_size().y
		out["tallest"] = maxf(float(out["tallest"]), foot)
		if foot > (d[0] as Control).size.y + 0.5:
			out["fits"] = false
	return out


# The verdicts every measured screen owes (`_measure`'s keys), said once for the nine single-hero cases and the pages.
func _measured_ok(r: Dictionary) -> void:
	ok(bool(r["inside"]) and bool(r["clear"]),
		"§1b (%s): a part of the screen runs off its 1536 × 864, or a row runs under the Done or the pager (lowest %.0f): %s" % [
			r["label"], r["lowest"], (r["astray"] as Array).slice(0, 6)])
	ok(int(r["scrollers"]) == 0, "§1b (%s): the screen scrolls — %d scroller(s); its rows page, they never scroll" % [r["label"], r["scrollers"]])
	ok(int(r["tiles"]) > 0 and bool(r["fits"]) and String(r["detail"]) == "258 px at font 11",
		"§1b (%s): the detail box's text is not 258 px at font 11, or a card hovered runs past the box (%s, tallest %.0f of %.0f)" % [
			r["label"], r["detail"], r["tallest"], r["box"]])


func _s1b_the_longest() -> void:
	print("\n§1b — the longest screen: four rows at the cap with both benches; one to four rows, with and without a bench; every hero at the cap, paged")
	# One to four kinds, with and without a bench: an ability offer at the cap draws its bench step once
	# its card is staged, so "with a bench" stages every ability offer on the screen.
	var cases := [["one: an upgrade", ["upgrade"], false], ["one: the draft", ["draft"], false],
		["two: the draft and the boss", ["draft", "boss"], false],
		["three: + the upgrade", ["draft", "boss", "upgrade"], false], ["four: + the rune", ["draft", "boss", "upgrade", "rune"], false],
		["one at the cap, its bench", ["draft"], true],
		["two at the cap, both benches", ["draft", "boss"], true], ["three at the cap, both benches", ["draft", "boss", "upgrade"], true],
		["four at the cap, both benches", ["draft", "boss", "upgrade", "rune"], true]]
	var rows: Array = []
	for c in cases:
		_new_run()
		var m: Dictionary = _run.party[2]
		if bool(c[2]):
			_fill(m, 0)
		_owe(m, c[1])
		var mp := await _to_map()
		if bool(c[2]):
			var staged := 0
			for st in [["draft", "_stage_draft"], ["boss", "_stage_boss"]]:
				if (c[1] as Array).has(st[0]):
					_press(Gate.hero_draft(mp), String(st[1]))
					await Gate.frames(self, 2)
					staged += 1
			ok(Gate.bound_buttons(Gate.hero_draft(mp), "_open_drop_overlay").size() == staged,
				"§1b (%s): the premise — a bench step drawn for each of the %d offers staged" % [c[0], staged])
		var r := _measure(mp, String(c[0]))
		rows.append(r)
		_measured_ok(r)
		# BATCH LJ §1 — there is no Later: the Done is the one way out of the screen (the pager, where there is one, below).
		for meth in ["_confirm_hero_draft"]:
			var bs: Array = Gate.bound_buttons(Gate.hero_draft(mp), meth)
			var b: Button = bs[0] if not bs.is_empty() else _confirm(mp)
			ok(b != null and not _in_scroller(b), "§1b (%s): %s is missing or inside a scroller" % [c[0], meth])
		mp.call("_shut_hero_draft")
		await Gate.frames(self, 1)
	# THE LONGEST OF ALL — BATCH LJ §1: EVERY HERO OWING ALL FOUR AT THE CAP, BOTH BENCHES. Sixteen rows outgrow a page, so
	# the screen PAGES (`_picks_turn`): at most five rows a page and a hero's rows never split across two, so four pages of
	# four. Every page is measured as above, the pager is pressed through to the last, and every row is met once.
	_new_run()
	for pm in _run.party:
		_fill(pm, 0)
		_owe(pm, KINDS)
	var mpp := await _to_map()
	for i in _run.party.size():
		var dc: Array = _run.draft_choice(_run.party[i])
		var bc: Array = _run.ability_choice(_run.party[i]).filter(func(n): return dc.is_empty() or String(n) != String(dc[0]))
		if not dc.is_empty():
			mpp.call("_stage_draft", i, String(dc[0]))
		if not bc.is_empty():
			mpp.call("_stage_boss", i, String(bc[0]))
	await Gate.frames(self, 2)
	# A stage redraws the screen on the staged hero's page; back to the first page by its own ◀ before the walk.
	for guard0 in 8:
		var back_btn: Array = Gate.bound_buttons(Gate.hero_draft(mpp), "_picks_turn").filter(
			func(pb): return Gate.bound_args(pb, "_picks_turn") == [-1])
		if back_btn.is_empty():
			break
		(back_btn[0] as Button).emit_signal("pressed")
		await Gate.frames(self, 2)
	var met: Array = []
	var page_rows: Array = []
	var page_heroes: Array = []
	for guard in 8:
		var hdp: Node = Gate.hero_draft(mpp)
		if hdp == null:
			break
		var here: Array = _metas(hdp, "pick_row")
		met.append_array(here)
		page_rows.append(here.size())
		var hs := {}
		for rr in here:
			hs[String(rr).get_slice(":", 0)] = true
		page_heroes.append(hs.keys())
		var rp := _measure(mpp, "every hero at the cap, page %d" % page_rows.size())
		rows.append(rp)
		_measured_ok(rp)
		ok(int(rp["widest_row"]) <= 3 and int(rp["tile_rows"]) == here.size(),
			"§1b (%s): a row drew no tile, or more than three (%d rows of tiles for %d rows, widest %d)" % [
				rp["label"], rp["tile_rows"], here.size(), rp["widest_row"]])
		var pager: Array = _bound_any(hdp, ["_picks_turn"])
		ok(pager.size() == 2 and not pager.any(func(pb): return _in_scroller(pb)),
			"§1b (%s): %s is missing or inside a scroller" % [rp["label"], "_picks_turn"])
		var fwd: Array = Gate.bound_buttons(hdp, "_picks_turn").filter(func(pb): return Gate.bound_args(pb, "_picks_turn") == [1])
		if fwd.is_empty():
			break
		(fwd[0] as Button).emit_signal("pressed")
		await Gate.frames(self, 2)
	var want_rows: Array = []
	for i in _run.party.size():
		for k in KINDS:
			want_rows.append("%d:%s" % [i, k])
	var heroes_seen: Array = []
	for ph in page_heroes:
		heroes_seen.append_array(ph)
	ok(met == want_rows and page_rows.size() == 4 and page_rows.all(func(n): return int(n) <= 5)
			and heroes_seen.size() == _run.party.size(),
		"§1b: sixteen rows did not page by whole heroes, at most five a page, each row met once (pages %s, heroes a page %s, rows met %s)" % [
			page_rows, page_heroes, met])
	mpp.call("_shut_hero_draft")
	await Gate.frames(self, 1)
	# EVERY TILE ON EVERY SCREEN MEASURED IS DRAWN AT THE 214 × 104 IT DECLARES — one verdict, so one cause reds once.
	print("    CHECKED %d tiles on %d screens for the size each declares: %d drawn otherwise" % [_tiles_measured, rows.size(), _tiles_grown.size()])
	ok(_tiles_measured > 0 and _tiles_grown.is_empty(),
		"§1b: a tile outgrew what it declares — %d of %d tiles on %d screens, e.g. %s" % [_tiles_grown.size(), _tiles_measured,
			rows.size(), _tiles_grown.slice(0, 3)])
	for r2 in rows:
		print("    %-36s %d rows, %2d tiles (widest row %d), %4.0f px wide, lowest y %3.0f; scrollers %d; detail %s, tallest card %3.0f of %3.0f" % [
			r2["label"], r2["rows"], r2["tiles"], r2["widest_row"], r2["span"], r2["lowest"], r2["scrollers"], r2["detail"],
			r2["tallest"], r2["box"]])
	var four: Dictionary = rows[cases.size() - 1]
	ok(String(four["label"]) == "four at the cap, both benches" and int(four["rows"]) == 4 and int(four["tile_rows"]) == 4
			and int(four["widest_row"]) <= 3 and float(four["span"]) <= 1536.0 and int(four["scrollers"]) == 0,
		"§1b: the longest screen is not four rows of at most three tiles, inside 1536 px, with nothing scrolling (%s)" % [four])
	# THE EMPTIEST: an upgrade with nothing left — every id he could be offered already his.
	_new_run()
	var e: Dictionary = _run.party[0]
	var all_ups: Array = []
	for id in _run.ABILITY_UPGRADES:
		all_ups.append({"id": String(id), "ability": "Strike"})
	e["upgrades"] = all_ups
	e["up_candidates"] = [[{"id": "up_damage", "ability": "Strike"}]]
	e["up_picks_owed"] = 1
	ok(_run.upgrade_choice(e).is_empty(), "§1b: the premise — an upgrade offer with nothing left to take")
	var mpe := await _to_map()
	var tx: Array = _texts(Gate.hero_draft(mpe))
	# RE-POINTED BY BATCH IE §5 (ruled at IE §0.3): an offer with nothing left at all cannot refill, so it
	# is SPENT, in the cache's words, rather than left owed — the screen says so and offers Let it go;
	# the Confirm waits on that one decision. `check_ie` §5 drives the spend to the card.
	# BATCH LJ §1 — the Done waits on that decision by counting it ("Done — 0 of 1 chosen"), never by refusing to press.
	ok(tx.has(mpe.get("UPGRADE_SPENT_NOTE")) and not tx.has("nothing to take now — the pick stays owed")
			and Gate.bound_buttons(Gate.hero_draft(mpe), "_stage_spend").size() == 1
			and _confirm(mpe) != null and not _confirm(mpe).disabled and _confirm(mpe).text == "Done — 0 of 1 chosen",
		"§1b: the emptiest screen does not say its pick is spent and offer Let it go (%s)" % [tx])
	mpe.call("_shut_hero_draft")


# ── §1c — THE ONE HELPER AT THE LONGEST AND THE EMPTIEST ────────────────────────────────────

func _s1c_the_helper() -> void:
	print("\n§1c — the walkers' one helper: four sections at the cap, taken and declined; the emptiest")
	Gate.draft_census = {}
	for take in [true, false]:
		_new_run()
		var m: Dictionary = _run.party[3]
		_fill(m, 0)
		_owe(m, ["draft", "boss", "upgrade", "rune"])
		var mp := await _to_map()
		var a: Dictionary = await Gate.answer_hero_draft(self, mp, take)
		ok(bool(a["confirmed"]) and _owed(m) == [0, 0, 0, 0] and String(a["boss"]) != "" and String(a["upgrade"]) != ""
				and String(a["rune"]) != "" and String(a["boss_bench"]) != ""
				and (String(a["bench"]) != "" if take else bool(a["declined"])),
			"§1c (take %s): the helper did not answer every section of the longest screen: %s, owed %s" % [take, a, _owed(m)])
	# THE EMPTIEST: a rune alone, its cache empty, let go.
	_new_run()
	var r: Dictionary = _run.party[1]
	r["rune_candidates"] = [[]]
	r["rune_picks_owed"] = 1
	var mpr := await _to_map()
	var b: Dictionary = await Gate.answer_hero_draft(self, mpr, true)
	ok(bool(b["confirmed"]) and bool(b["let_go"]) and _run.pick_owed(r, "rune") == 0,
		"§1c: the helper did not let an empty cache go: %s" % [b])
	# A BOSS OFFER HELD BACK WHOLE: the helper presses nothing there, and says it could not confirm. BATCH LJ §1 — the
	# Done is always pressable, so the helper presses it: nothing on the offer is pressed and the pick stays owed and stored.
	_new_run()
	var h: Dictionary = _run.party[2]
	h["bm_candidates"] = [Classes.draft_pool("cleric").filter(func(n): return Classes.engine_read(String(n)) != "").slice(0, 3)]
	h["bm_picks_owed"] = 1
	for e in h.get("engines", []):
		(e as Dictionary)["equipped"] = false
	var mph := await _to_map()
	var c: Dictionary = await Gate.answer_hero_draft(self, mph, true)
	ok(bool(c["confirmed"]) and String(c["boss"]) == "" and String(c["boss_bench"]) == "" and not bool(c["boss_let_go"])
			and _run.pick_owed(h, "ability") == 1 and (h["bm_candidates"] as Array).size() == 1 and Gate.hero_draft(mph) == null,
		"§1c: the helper pressed something on a screen with nothing to take, or its Done did not leave the pick owed: %s" % [c])
	mph.call("_shut_hero_draft")
	var cen: Dictionary = Gate.draft_census
	print("    the helper's census, by shape: %s" % [cen])
	ok(int(cen.get("draft + boss + upgrade + rune", 0)) == 2 and int(cen.get("at the cap, both offers benched", 0)) == 1
			and int(cen.get("at the cap, a card benched", 0)) == 2 and int(cen.get("rune", 0)) == 1
			and int(cen.get("an empty cache let go", 0)) == 1 and int(cen.get("boss", 0)) == 1
			and not cen.has("NOT CONFIRMED") and int(cen.get("screens", 0)) == 4,
		"§1c: the helper's census did not count the longest, the emptiest and the held-back by shape: %s" % [cen])
	Gate.draft_census = {}


# ── §2 — THE WORDS ───────────────────────────────────────────────────────────────────────────

func _s2_the_words() -> void:
	print("\n§2 — the title, the owed line, the counter and the Confirm, for every combination of the four")
	var nouns := {"draft": "a new ability", "boss": "a new ability", "upgrade": "an ability upgrade", "rune": "a rune from the cache"}
	var seen_titles := {}
	for mask in range(1, 16):
		var kinds: Array = []
		for k in 4:
			if mask & (1 << k):
				kinds.append(KINDS[k])
		_new_run()
		var m: Dictionary = _run.party[2]
		_owe(m, kinds)
		var mp := await _to_map()
		var t := _title(mp)
		var line := _owed_line(mp)
		var who := String(_run.nameplate(m))
		# BATCH IE §0.4 — THE ABILITY: a zone boss's pick without the draft names itself, and the
		# non-draft kinds join as the owed line joins (*A, B and C*); a draft still takes THE DRAFT.
		var tn: Array = []
		for kn in [["boss", "THE ABILITY"], ["upgrade", "THE UPGRADE"], ["rune", "THE CACHE"]]:
			if kinds.has(kn[0]):
				tn.append(kn[1])
		var want_title: String = "THE DRAFT" if kinds.has("draft") else (String(tn[0]) if tn.size() == 1
			else "%s AND %s" % [", ".join(tn.slice(0, tn.size() - 1)), tn[tn.size() - 1]])
		# BATCH LJ §1 — the one picks screen's title is the kinds alone: the screen is every hero's, so it names no hero.
		ok(t == want_title and not t.contains(who), "§2 %s: the title reads '%s'" % [kinds, t])
		seen_titles[want_title] = true
		# The owed line: what he is owed, as one sentence, then the one tail.
		var items: Array = []
		var abilities := int(kinds.has("draft")) + int(kinds.has("boss"))
		if abilities == 2:
			items.append("two new abilities")
		elif abilities == 1:
			items.append("a new ability")
		if kinds.has("upgrade"):
			items.append(nouns["upgrade"])
		if kinds.has("rune"):
			items.append(nouns["rune"])
		var said: String = items[0] if items.size() == 1 else "%s and %s" % [", ".join(items.slice(0, items.size() - 1)), items[items.size() - 1]]
		# BATCH LJ §1 — THE TAIL IS NEW: one click picks a card, and whatever is left waits on the map.
		var want_line := "%s. One click picks a card; whatever you leave waits on the map." % (said.substr(0, 1).to_upper() + said.substr(1))
		ok(line == want_line and not line.contains("\n") and line.count(".") == 2,
			"§2 %s: the owed line reads '%s', not one sentence and the tail ('%s')" % [kinds, line, want_line])
		# The counter: words to four, no parenthesis; then the Confirm says the title's noun. BATCH LJ §1 — the counter is
		# the Done's own face, "Done — n of m chosen", and the Done is pressable whatever it counts.
		var n := kinds.size()
		var cf: Button = _confirm(mp)
		ok(cf != null and not cf.disabled and cf.text == "Done — 0 of %d chosen" % n
				and not cf.text.contains("(") and not cf.text.contains(")"),
			"§2 %s: the counter reads '%s'" % [kinds, cf.text if cf != null else ""])
		var a: Dictionary = await Gate.answer_hero_draft(self, mp, true)
		# (answered: the Confirm's face just before it was pressed is the noun's — read it on a fresh screen below)
		ok(bool(a["confirmed"]), "§2 %s: the screen would not confirm once every section was decided" % [kinds])
	ok(seen_titles.size() == 8, "§2: the eight titles (THE DRAFT and the seven joins of the other three) were not all met: %s" % [seen_titles.keys()])
	# THE CONFIRM's DECIDED FACE, AND THE HEADS: four owed, every section decided, before the press.
	_new_run()
	var m2: Dictionary = _run.party[0]
	_owe(m2, KINDS)
	var mp2 := await _to_map()
	for meth in ["_stage_draft", "_stage_boss", "_stage_upgrade", "_stage_draft_rune"]:
		_press(Gate.hero_draft(mp2), meth)
		await Gate.frames(self, 1)
	# BATCH LJ §1 — every row decided, the Done drops its counter: "Done", no noun, so it names nothing it could misname.
	var cf2: Button = _confirm(mp2)
	ok(cf2 != null and not cf2.disabled and cf2.text == "Done", "§2: the decided Confirm reads '%s'" % (cf2.text if cf2 != null else ""))
	# BATCH LJ §1 — THE HEADS ARE GONE WITH THE SECTIONS; each row names its kind where they stood — New ability, Upgrade,
	# Rune — beside its door.
	var heads: Array = _texts(Gate.hero_draft(mp2))
	ok(heads.has("New ability · from the elite") and heads.has("New ability · from the zone boss")
			and heads.has("Upgrade · from the mini-boss") and heads.has("Rune · from the cache"),
		"§2: the rows do not name their kinds — New ability, Upgrade, Rune — where the heads ABILITIES, UPGRADES and RUNES stood")
	mp2.call("_shut_hero_draft")
	# THE UPGRADE AND THE CACHE: the Confirm says that noun, never the draft's.
	_new_run()
	var m3: Dictionary = _run.party[0]
	_owe(m3, ["upgrade", "rune"])
	var mp3 := await _to_map()
	_press(Gate.hero_draft(mp3), "_stage_upgrade")
	await Gate.frames(self, 1)
	_press(Gate.hero_draft(mp3), "_stage_draft_rune")
	await Gate.frames(self, 1)
	# BATCH LJ §1 — the Done names no noun, so it never says the draft's: decided, it reads "Done".
	ok(_confirm(mp3) != null and _confirm(mp3).text == "Done",
		"§2: an upgrade-and-cache screen's Confirm reads '%s'" % (_confirm(mp3).text if _confirm(mp3) != null else ""))
	mp3.call("_shut_hero_draft")
	# THE HOUSE WORD FOR AN UPGRADE IS THE GAME's OWN: the victory card and the corner's tooltip say it.
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var msrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/map_screen.gd")
	# BATCH LK §1 — the victory card's upgrade is a row now, its label the word: ABILITY UPGRADE beside who may choose one.
	ok(bsrc.contains("rows.append([\"ABILITY UPGRADE\", _may_choose(mb_names, \"one\")])") and msrc.contains("\"Ability upgrades\\n%s\""),
		"§2: the game no longer says *ability upgrade* where a player reads one — UPGRADES is not its word")


# ── §3a — THE GLYPH SWEEP, KEPT ─────────────────────────────────────────────────────────────

const DIAMOND := "◆"
const ARROW := "↑"
const STAR := "✦"  # BATCH IE §4 — ✦ names a rune (§3a's third glyph)
const CIRCLE := "○"  # BATCH II §0.4 — ○ a thing you wear is paying nothing (§3a's fourth glyph)


func _s3a_the_sweep() -> void:
	print("\n§3a — the glyph sweep: every ◆, ↑, ✦ and ○ in the game's scripts and data")
	var census := {}
	var code_diamonds: Array = []
	var code_arrows: Array = []
	var code_stars: Array = []
	var code_circles: Array = []
	var two_glyphs: Array = []
	var dir := DirAccess.open("res://scripts")
	for f in dir.get_files():
		if not f.ends_with(".gd"):
			continue
		var raw := preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f)
		if raw.contains(DIAMOND) or raw.contains(ARROW):
			census["scripts/" + f] = [raw.count(DIAMOND), raw.count(ARROW)]
		var lines := Gate.strip_comments(raw).split("\n")
		for ln in lines:
			if String(ln).contains(DIAMOND):
				code_diamonds.append("%s: %s" % [f, String(ln).strip_edges()])
			if String(ln).contains(ARROW):
				code_arrows.append("%s: %s" % [f, String(ln).strip_edges()])
			if String(ln).contains(STAR):
				code_stars.append("%s: %s" % [f, String(ln).strip_edges()])
			if String(ln).contains(CIRCLE):
				code_circles.append("%s: %s" % [f, String(ln).strip_edges()])
			var kinds := [DIAMOND, ARROW, STAR, CIRCLE].filter(func(gl): return String(ln).contains(gl))
			if kinds.size() > 1:
				two_glyphs.append("%s: %s" % [f, String(ln).strip_edges()])
	var data_hits: Array = []
	var dd := DirAccess.open("res://data")
	for f2 in dd.get_files():
		var raw2 := preload("res://battle_source.gd").get_file_as_string("res://data/" + f2)
		if raw2.contains(DIAMOND) or raw2.contains(ARROW) or raw2.contains(STAR) or raw2.contains(CIRCLE):
			data_hits.append(f2)
	print("    per script [◆, ↑] including comments: %s" % [census])
	print("    in code, comments stripped — ◆: %d line(s), ↑: %d line(s); data files carrying either: %s" % [
		code_diamonds.size(), code_arrows.size(), data_hits])
	# EVERY ◆ LEFT IN THE GAME's CODE IS A PENDING PICK's BADGE — one line for each of the four kinds. BATCH LJ §3 — THE
	# FOUR BADGES ARE GONE WITH THE FOUR KINDS' SEPARATE DOORS: ◆ is the face of the card's one door to the decision, its
	# Choose button, counting what waits — one line, and nothing else in the game's code draws it.
	var stray: Array = code_diamonds.filter(func(l):
		return not RegEx.create_from_string("^map_screen\\.gd: pick_btn\\.text = \"◆ Choose — %d waiting\" % owed_n$").search(String(l)))
	ok(code_diamonds.size() == 1 and stray.is_empty(), "§3a: ◆ is drawn for something that is not the card's Choose: %s" % [stray if not stray.is_empty() else code_diamonds])
	# ↑ IS DRAWN AT THE FOUR UPGRADE SURFACES AND NOWHERE ELSE (a fifth line is the preview's arrow, →, not ↑):
	# the battle button, the Blacksmith's offer, and on the map the card's corner and — since IH §5, where the
	# hero sheet's chip carried it until IH §3 — the Kit panel's row. BATCH LJ §2 — the Kit panel is the hero window's
	# Abilities tab, and its tile's name reads the mark through `_upgraded_mark`, the same one line of map_screen.gd.
	var where := {"battle.gd": 0, "blacksmith_screen.gd": 0, "map_screen.gd": 0}
	var want_where := {"battle.gd": 1, "blacksmith_screen.gd": 1, "map_screen.gd": 2}
	var other: Array = []
	for l2 in code_arrows:
		var f3 := String(l2).get_slice(":", 0)
		if where.has(f3):
			where[f3] += 1
		else:
			other.append(l2)
	ok(other.is_empty() and where == want_where,
		"§3a: ↑ is not drawn once on each of the four upgrade surfaces and nowhere else: %s %s" % [where, other])
	# BATCH IE §4 (ruled at IE §0.1) — ✦ NAMES A RUNE: every ✦ left in the game's code is a rune's mark or a
	# count of runes held unworn — the battle's rune chip, the nameplate's count, the bag's crest count and the kit
	# preview's prose — and nothing else. **AND SINCE IF §3 THE RULE IS FINISHED, WITH NO EXCEPTION LEFT**: the
	# loadout panel's two lines (IE's finding — a CARRIED CARD marked ✦) and the crest panel's worn rune are gone
	# with the sections each panel now draws, so no panel in the game states a row's state twice (`check_if` §3c
	# sweeps the three sectioned panels for it).
	var star_lines := {
		"rune mark — the battle's rune chip": "^battle\\.gd: const RUNE_CHIP_TAG := \"✦\"$",
		"rune count — the kit preview's prose": "^kit_preview\\.gd: _line\\(\"   ✦ %d held, not worn",
		"rune count — the card's held label": "^map_screen\\.gd: held_lbl\\.text = \"✦ %d held, not worn\" % waiting$",
		"rune count — the bag's crest runes": "^map_screen\\.gd: \"  ✦ %d\" % crest_waiting if crest_waiting > 0",
	}
	var met := {}
	var stray_star: Array = []
	for l3 in code_stars:
		var named := ""
		for what in star_lines:
			if RegEx.create_from_string(String(star_lines[what])).search(String(l3)) != null:
				named = String(what)
		if named == "":
			stray_star.append(l3)
		else:
			met[named] = int(met.get(named, 0)) + 1
	print("    ✦ in code, comments stripped: %d line(s) — %s" % [code_stars.size(), met])
	ok(stray_star.is_empty() and met.size() == star_lines.size() and code_stars.size() == star_lines.size(),
		"§3a: ✦ is drawn for something that is not a rune's mark or a rune count: %s (met %s)" % [stray_star, met])
	# BATCH II §0.4 — ○ IS THE FOURTH GLYPH: A THING YOU WEAR IS PAYING NOTHING. It marks the way in to the thing that
	# wants attention, as ◆ does a card — the Runes button for a slotted core rune that sits out (HC §5's tell, moved
	# onto it at IH §2), and the card's rune slot for a worn rune that sits out (GX §1's marker) — and nothing else.
	# BATCH LJ §3 — the Runes button and the Kit button are one Loadout button, and HC §5's tell rides it.
	var circle_lines := {
		"the Loadout button — a core rune he wears pays nothing": "^map_screen\\.gd: b\\.text = \\(\"○ \" if note != \"\" else \"\"\\) \\+ \"Loadout\"$",
		"a rune slot — a rune he wears pays nothing": "^map_screen\\.gd: slot_btn\\.text = \"○ %s\" % String\\(rune\\[\"name\"\\]\\)$",
	}
	var met_c := {}
	var stray_c: Array = []
	for l4 in code_circles:
		var named_c := ""
		for what_c in circle_lines:
			if RegEx.create_from_string(String(circle_lines[what_c])).search(String(l4)) != null:
				named_c = String(what_c)
		if named_c == "":
			stray_c.append(l4)
		else:
			met_c[named_c] = int(met_c.get(named_c, 0)) + 1
	print("    ○ in code, comments stripped: %d line(s) — %s" % [code_circles.size(), met_c])
	ok(stray_c.is_empty() and met_c.size() == circle_lines.size() and code_circles.size() == circle_lines.size(),
		"§3a: ○ is drawn for something that is not a thing he wears paying nothing: %s (met %s)" % [stray_c, met_c])
	ok(two_glyphs.is_empty(), "§3a: a line of the game's code carries two of the four glyphs: %s" % [two_glyphs])
	ok(data_hits.is_empty(), "§3a: a data file carries ◆, ↑, ✦ or ○: %s" % [data_hits])


# ── §3b — EACH SURFACE APART ────────────────────────────────────────────────────────────────

func _s3b_each_surface() -> void:
	print("\n§3b — a held upgrade reads ↑ on the button, the hero window's tile, the Blacksmith and the corner; a pick ◆; a held rune ✦")
	# THE BATTLE BUTTON: the Cleric's basic carries Honed; his other buttons carry nothing.
	var s: Node = await _board(["warden", "pyromancer", "inquisitor", "mystic"],
		{2: {"upgrades": [{"ability": "Smite", "id": "up_damage"}]}})
	var cl := _hero(s, "cleric")
	var war := _hero(s, "warrior")
	if cl == null or war == null:
		ok(false, "§3b: the board seats a Cleric and a Warrior")
	else:
		ok(not (cl.ability_upgrades.get("Smite", []) as Array).is_empty(), "§3b: the premise — Honed landed on Smite")
		s.call("_show_actions", cl)
		await Gate.frames(self, 2)
		var faces: Array = []
		for b in _all(s.get("action_box"), "Button"):
			faces.append(String((b as Button).text))
		var marked: Array = faces.filter(func(t): return String(t).begins_with(ARROW + " ") and String(t).contains("Smite"))
		ok(marked.size() == 1 and not faces.any(func(t): return String(t).contains(DIAMOND)),
			"§3b: the upgraded basic does not read ↑, or a button draws ◆: %s" % [faces])
		for b2 in _all(s.get("action_box"), "Button"):
			if String((b2 as Button).text).contains("Smite"):
				var bw: float = ThemeDB.fallback_font.get_string_size((b2 as Button).text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
				print("    the button '%s': its face %.0f px in %.0f" % [(b2 as Button).text, bw, (b2 as Button).size.x])
				ok(bw + 8.0 <= (b2 as Button).size.x + 0.5, "§3b: the ↑ face does not fit its button")
		s.call("_show_actions", war)
		await Gate.frames(self, 2)
		var wfaces: Array = []
		for b3 in _all(s.get("action_box"), "Button"):
			wfaces.append(String((b3 as Button).text))
		ok(not wfaces.any(func(t): return String(t).contains(ARROW) or String(t).contains(DIAMOND)),
			"§3b: a hero holding no upgrade draws a mark: %s" % [wfaces])
	await _clear(s)
	# THE KIT PANEL's ROW — BATCH IH §5: the hero sheet's chip carried ↑ until IH §3 took the cards off
	# the sheet; the row that names the card on the Kit panel carries it now, and its hover names the
	# upgrade that landed, as the battle button's does. BATCH LJ §2 — the Kit panel is the hero window's Abilities tab: the
	# card is a tile (meta `hero_tile`) whose name reads ↑ Smite, and the hover is the tile's, its last line of names
	# (`Run.ability_hover`) naming the upgrade.
	_new_run()
	_run.party[2]["upgrades"] = [{"ability": "Smite", "id": "up_damage"}]
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 6)
	current_scene.call("_open_loadout_panel", 2)
	await Gate.frames(self, 2)
	var kov: Node = Gate.overlay(current_scene, 60)
	var kit_labels: Array = _all(kov, "Label") if kov != null else []
	var kit: Array = kit_labels.map(func(l): return String((l as Label).text))
	# A tile's words are a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): swept for ◆ with the Labels, read as shown.
	kit.append_array((_all(kov, "RichTextLabel") if kov != null else []).map(func(r): return String((r as RichTextLabel).get_parsed_text())))
	var chip: Array = kit.filter(func(t): return String(t).begins_with(ARROW + " Smite"))
	ok(chip.size() == 1 and not kit.any(func(t): return String(t).contains(DIAMOND)),
		"§3b: the Kit panel's row does not read ↑ Smite, or the panel draws ◆: %s" % [chip])
	var hovered := 0
	for l in kit_labels:
		if String((l as Label).text).begins_with(ARROW + " Smite"):
			var tile: Control = (l as Label).get_parent() as Control
			var tip: String = String(tile.tooltip_text) if tile != null and tile.has_meta("hero_tile") else ""
			hovered += 1
			ok(tip.split("\n").has(String(_run.upgrade_name("up_damage"))),
				"§3b: the Kit panel's ↑ Smite row does not name its upgrade on its hover: '%s'" % tip)
	ok(hovered == 1, "§3b: CHECKED %d of 1 ↑ Smite tile's hover" % hovered)
	# THE BLACKSMITH's OFFER.
	_new_run()
	change_scene_to_file("res://scenes/blacksmith.tscn")
	await Gate.frames(self, 6)
	var smith: Array = _all(current_scene, "Label").map(func(l): return String((l as Label).text))
	# A commission's words are a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): swept for ◆ with the Labels, read as shown.
	smith.append_array(_all(current_scene, "RichTextLabel").map(func(r): return String((r as RichTextLabel).get_parsed_text())))
	var offers: Array = current_scene.get("offer")
	var marks: Array = smith.filter(func(t): return String(t).begins_with(ARROW + " "))
	ok(not offers.is_empty() and marks.size() == offers.size() and not smith.any(func(t): return String(t).contains(DIAMOND)),
		"§3b: the Blacksmith's %d offers do not each read ↑ <upgrade>, or it draws ◆: %s" % [offers.size(), marks])
	# THE MAP CARD: ↑N held, ◆ N kind owed, ✦ N held rune — and no label carries two of them.
	_new_run()
	var p: Array = _run.party
	p[0]["upgrades"] = [{"ability": "Strike", "id": "up_damage"}, {"ability": "Strike", "id": "up_speed"}]
	_run.award_upgrade_pick(p[1])
	var hr: Dictionary = Runes.build(String(Runes.eligible_ids(p[3], Runes.owned_names(p[3], _run.party_rune_names())).filter(
		func(id): return not Runes.is_engine_rune(String(id)) and not Runes.is_party_rune(Runes.config(String(id))))[0]))
	hr["equipped"] = false
	_run.hold_rune(p[3], hr)
	var mp := await _to_map()
	if Gate.hero_draft(mp) != null:
		mp.call("_close_hero_draft")
		await Gate.frames(self, 2)
	var all: Array = _all(mp, "Label").map(func(l): return String((l as Label).text)) \
		+ _all(mp, "Button").map(func(b): return String((b as Button).text))
	var corner: Array = all.filter(func(t): return String(t).begins_with(ARROW))
	var badge: Array = all.filter(func(t): return String(t).contains(DIAMOND))
	var mark: Array = all.filter(func(t): return String(t).begins_with("✦ "))
	var mixed: Array = all.filter(func(t):
		return int(String(t).contains(ARROW)) + int(String(t).contains(DIAMOND)) + int(String(t).contains("✦")) > 1)
	# BATCH LJ §3 — the pick's ◆ is the Mage's Choose button, its hover naming the kind; the held rune's ✦ is the
	# Hunter's label, its words on its face.
	var ch: Array = _all(mp, "Button").filter(func(b): return ((b as Button).has_meta("choose_button")
		and Gate.bound_args(b, "_open_hero_draft") == [1]))
	var ch_tip: String = String((ch[0] as Button).tooltip_text) if ch.size() == 1 else ""
	ok(corner == [ARROW + "2"] and badge == [DIAMOND + " Choose — 1 waiting"] and ch_tip.contains("1 ability upgrade")
			and mark == ["✦ 1 held, not worn"] and mixed.is_empty(),
		"§3b: the map reads corner %s, badge %s, mark %s (mixed %s) — want ↑2, ◆ Choose — 1 waiting naming 1 ability upgrade on its hover ('%s'), and ✦ 1 held, not worn, each alone" % [
			corner, badge, mark, mixed, ch_tip])
	print("    the map: %s, %s, %s; the corner's 40 px holds ↑12 (IC §3a measured it)" % [corner, badge, mark])


# ── §3c — THE CLASS PASSIVE's CHIP, AND THE RELIC's WORD ─────────────────────────────────────

func _s3c_the_passive_and_the_relics() -> void:
	print("\n§3c — the class passive's chip is gone and the passive reads on the sheet; a rare relic reads RARE")
	BattleUnit.reset_sanctity()
	var s: Node = await _board(["warden", "pyromancer", "inquisitor", "mystic"], {})
	var with_chip: Array = []
	var shorts: Array = []
	for u in s.get("heroes") + s.get("enemies"):
		if (u as BattleUnit).has_status("class_passive"):
			with_chip.append((u as BattleUnit).unit_name)
		for st in (u as BattleUnit).statuses:
			shorts.append(String((st as Dictionary).get("short", "")))
	ok(with_chip.is_empty() and not shorts.has(DIAMOND), "§3c: the class passive's chip is still laid on %s, or a chip reads ◆" % [with_chip])
	print("    a spawn now books %d Sanctity events (each hero's class chip booked one more before ID, and floated one die)" % BattleUnit.sanctity_events)
	await _clear(s)
	_new_run()
	_run.hero_screen_idx = 1
	change_scene_to_file("res://scenes/party.tscn")
	await Gate.frames(self, 6)
	var cp: Dictionary = Classes.CLASS_PASSIVES["mage"]
	var line_seen := false
	# The passive block is a RichTextLabel since LQ (`Keywords.rich`, its keywords drawn): walked with the Labels, read as shown.
	for l in _all(current_scene, "Label") + _all(current_scene, "RichTextLabel"):
		if String((l as RichTextLabel).get_parsed_text() if l is RichTextLabel else (l as Label).text).contains("Class: %s — %s" % [cp["name"], cp["desc"]]):
			line_seen = true
	ok(line_seen, "§3c: the hero sheet does not read the class passive ('Class: %s — …')" % cp["name"])
	ok(preload("res://battle_source.gd").get_file_as_string("res://scripts/spec_choice_screen.gd").contains("\"Class Passive — "),
		"§3c: the class-selection card no longer reads the class passive")
	# THE RELIC SHELF AND THE PICKER: the word, no glyph; the picker's widest row against its button.
	var rares: Array = Relics.POOL.keys().filter(func(id): return String(Relics.POOL[id].get("tier", "common")) == "rare")
	var commons: Array = Relics.POOL.keys().filter(func(id): return String(Relics.POOL[id].get("tier", "common")) != "rare")
	_fresh_meta([rares[0], commons[0]])
	change_scene_to_file("res://scenes/relics_screen.tscn")
	await Gate.frames(self, 6)
	var shelf: Array = _all(current_scene, "Label").map(func(l): return String((l as Label).text))
	var rare_name := String(Relics.POOL[rares[0]]["name"])
	var common_name := String(Relics.POOL[commons[0]]["name"])
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the shelf's two relics are the first rare and the first common in
	# `Relics.POOL`'s key order; the shelf's line names both.
	var relic_pick := "the first rare relic in the pool's order, %s (%s), and the first common, %s (%s)" % [
		rare_name, String(rares[0]), common_name, String(commons[0])]
	ok(shelf.any(func(t): return String(t).begins_with(rare_name + "  RARE\n")) and not shelf.any(func(t): return String(t).contains(DIAMOND))
			and not shelf.any(func(t): return String(t).begins_with(common_name + "  RARE")),
		"§3c: the shelf does not read '%s  RARE' alone for the rare one, or draws ◆ — %s" % [rare_name, relic_pick])
	var widest := ""
	var wpx := 0.0
	for id in rares:
		var face := "[ON]  " + String(Relics.POOL[id]["name"]) + "  RARE"
		var px: float = ThemeDB.fallback_font.get_string_size(face, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		if px > wpx:
			wpx = px
			widest = face
	_fresh_meta(rares.slice(0, 1))
	_run.sim_run = false
	change_scene_to_file("res://scenes/draft.tscn")
	await Gate.frames(self, 6)
	var picker: Array = _all(current_scene, "Button").map(func(b): return String((b as Button).text))
	ok(picker.has(rare_name + "  RARE") and not picker.any(func(t): return String(t).contains(DIAMOND)),
		"§3c: the picker does not read '%s  RARE', or draws ◆: %s" % [rare_name, picker.filter(func(t): return String(t).contains(rare_name))])
	ok(wpx + 8.0 <= 370.0, "§3c: the picker's widest rare row ('%s', %.0f px) does not fit its 370-px button" % [widest, wpx])
	print("    the picker's widest rare row '%s' is %.0f px of its 305-px button" % [widest, wpx])
	_fresh_meta()


# ── §4a — THE VOW's CHIP SAYS WHAT IT SILENCES ───────────────────────────────────────────────

# The rune chips a hero's plate draws now (`set_rune_chips`'s root), the doomed ones left out.
func _chips(u: BattleUnit) -> Array:
	var out: Array = []
	var r: Node = u.get("_rune_chip_root")
	if r != null and is_instance_valid(r) and not r.is_queued_for_deletion():
		for c in r.get_children():
			if not c.is_queued_for_deletion():
				out.append(c)
	return out


func _s4a_the_vow() -> void:
	print("\n§4a — the vow's chip names what it silences that he holds, its heal figure off the payload")
	var vow_name := String(Runes.config(VOW).get("name", ""))
	var kit := ["Consecrated Ground", "Suffering"]
	# THE FIGURE IS HIS PAYLOAD's, NOT A LITERAL: the rune he wears carries a figure no card prints (0.7, where the
	# authored one is 0.5), seated through the payload's own door at the spawn — never set on the unit (check_gw §2).
	var odd: Dictionary = _rune(VOW)
	(odd["payload"]["stat"] as Dictionary)["rune_vow_of_silence"] = 0.7
	var s: Node = await _board(["warden", "pyromancer", "occultist", "mystic"],
		{2: {"runes": [odd], "bm_abilities": kit, "bm_equipped": kit}})
	var oc := _hero(s, "cleric")
	if oc == null:
		ok(false, "§4a: the board seats a vowed Occultist")
		await _clear(s)
		return
	ok(absf(oc.rune_vow_of_silence - 0.7) < 0.001 and oc.has_engine("old_gods"),
		"§4a: the premise — a vowed Cleric holding the Old Gods, his payload's figure seated (%s)" % oc.rune_vow_of_silence)
	s.call("_refresh_rune_chips")
	var vc: Array = _chips(oc).filter(func(c): return String((c as Control).tooltip_text).begins_with(vow_name))
	var tip := String((vc[0] as Control).tooltip_text).replace("\n", " ") if not vc.is_empty() else ""
	ok(vc.size() == 1 and tip.contains("70% stronger") and not tip.contains("50%") and tip.contains("reflects nothing")
			and tip.contains("Ruin his blows would drink") and tip.contains("Suffering's heal") and tip.contains("ARMED"),
		"§4a: the vowed Occultist's chip does not name his ground, his draught and Suffering's heal with his payload's 70%%: '%s'" % tip)
	# IN EFFECT while a Ruined enemy stands.
	var foe: BattleUnit = null
	for e in s.get("enemies"):
		if not (e as BattleUnit).dead:
			foe = e
			break
	if foe != null:
		s.call("_apply_status", foe, "ruin", -1, 0, 0, oc)
		s.call("_refresh_rune_chips")
		vc = _chips(oc).filter(func(c): return String((c as Control).tooltip_text).begins_with(vow_name))
		ok(not vc.is_empty() and bool((vc[0] as Control).get_meta("paying")) and String((vc[0] as Control).tooltip_text).contains("IN EFFECT"),
			"§4a: with a Ruined enemy standing the vow's chip is not IN EFFECT")
	await _clear(s)
	# NOBODY UNVOWED WEARS IT, AND NOBODY VOWED WHO HOLDS NONE OF THE THREE.
	var s2: Node = await _board(["warden", "pyromancer", "occultist", "mystic"], {2: {"bm_abilities": kit, "bm_equipped": kit}})
	var oc2 := _hero(s2, "cleric")
	s2.call("_refresh_rune_chips")
	ok(oc2 != null and _chips(oc2).filter(func(c): return String((c as Control).tooltip_text).begins_with(vow_name)).is_empty(),
		"§4a: an unvowed Occultist wears the vow's chip")
	await _clear(s2)
	var s3: Node = await _board(["warden", "pyromancer", "holy", "mystic"], {2: {"runes": [_rune(VOW)]}})
	var hc := _hero(s3, "cleric")
	s3.call("_refresh_rune_chips")
	ok(hc != null and hc.rune_vow_of_silence > 0.0 and not hc.has_engine("old_gods")
			and _chips(hc).filter(func(c): return String((c as Control).tooltip_text).begins_with(vow_name)).is_empty(),
		"§4a: a vowed Holy holding no ground, no Old Gods and no Suffering wears the vow's chip")
	await _clear(s3)
	print("    the chip: '%s'" % tip)


# ── §4b — MIRRORBOUND's CARD AGAINST ITS CODE ────────────────────────────────────────────────

func _s4b_mirrorbound() -> void:
	print("\n§4b — Mirrorbound's card: a quarter, at least 1 on an attack that deals nothing, both sides")
	var desc := String(_run.MODIFIERS["mirrorbound"]["desc"])
	ok(desc.contains("a quarter of the damage it deals") and desc.contains("at least 1, even when it deals none")
			and desc.contains("On both sides") and desc.contains("does not miss") and not desc.contains(" you"),
		"§4b: the card does not say the quarter, the floor, both sides and the miss, without a pronoun: '%s'" % desc)
	var bsrc := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	ok(bsrc.contains("var recoil := maxi(int(round(total_dealt * recoil_pct)), 1)") and bsrc.contains("u.mod_recoil = 0.25"),
		"§4b: the code's floor or its quarter moved — the card is read against them")
	# BOTH SIDES, ON A REAL BOARD UNDER THE BARGAIN; THE FLOOR, DRIVEN: a vowed Smite deals nothing and pays 1.
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	var specs := ["warden", "pyromancer", "inquisitor", "mystic"]
	for i in _run.party.size():
		_run.party[i]["spec"] = specs[i]
		_run.party[i]["engines"] = Runes.engine_pouch_for_spec(String(specs[i]))
		_run.party[i]["awakened"] = true
		_run.party[i]["tree"] = Talents.generate_tree(specs[i], _run.party[i]["key"])
		_run.party[i]["runes"] = []
		_run.party[i]["talents"] = {}
		_run.sync_spec_hp(i)
	_run.party[2]["runes"] = [_rune(VOW)]
	_run.specs_chosen = true
	_run.active = true
	_run.party_runes = []
	_run.pending_modifier = "mirrorbound"
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Gate.enter_battle(self, {"type": "fight", "theme": "Warband", "enemies": ["raider", "raider", "archer"]})
	Engine.time_scale = 50.0
	await Gate.frames(self, 90)
	var s: Node = current_scene
	for u in s.get("heroes") + s.get("enemies"):
		u.no_cover = 1
		u.parry_chance = 0.0
		u.block_chance = -10.0
		u.crit_bonus = -1.0
	var sides: Array = (s.get("heroes") + s.get("enemies")).filter(func(u): return absf((u as BattleUnit).mod_recoil - 0.25) > 0.001)
	ok(sides.is_empty(), "§4b: the bargain does not stamp its quarter on both sides: %s" % [sides.map(func(u): return (u as BattleUnit).unit_name)])
	var cl := _hero(s, "cleric")
	var foe: BattleUnit = null
	for e in s.get("enemies"):
		if not (e as BattleUnit).dead and not (e as BattleUnit).is_ranged:
			foe = e
			break
	if cl != null and foe != null:
		var hp0 := cl.hp
		seed(SEED)
		await s._resolve(cl, cl.abilities[0], foe, "good")
		ok(hp0 - cl.hp == 1, "§4b: a vowed Smite that dealt nothing recoiled %d — the card's floor is 1" % (hp0 - cl.hp))
	# THE QUARTER: an unvowed attacker on the same board — the Warden's own basic, not the Cleric unvowed by hand.
	var wa := _hero(s, "warrior")
	if wa != null and foe != null:
		ok(wa.rune_vow_of_silence <= 0.0, "§4b: the premise — the Warden is unvowed")
		var hp1 := wa.hp
		var f0 := foe.hp
		seed(SEED)
		await s._resolve(wa, wa.abilities[0], foe, "good")
		var dealt := f0 - foe.hp
		ok(dealt > 0 and hp1 - wa.hp == maxi(int(round(dealt * 0.25)), 1),
			"§4b: an unvowed %s that dealt %d recoiled %d — the card's quarter" % [wa.abilities[0].display_name, dealt, hp1 - wa.hp])
		print("    a vowed Smite that dealt nothing paid 1; an unvowed %s that dealt %d paid %d" % [wa.abilities[0].display_name, dealt, hp1 - wa.hp])
	await _clear(s)
	_run.pending_modifier = ""


# ── §4c — THE KIT BUTTON IS INSIDE ITS CARD ──────────────────────────────────────────────────
# BATCH LJ §3 — KIT AND RUNES ARE ONE LOADOUT BUTTON (meta `loadout_button`, bound `_open_loadout_panel`), at the card's
# bottom-right on the Choose row. Its widest face is "○ Loadout" — HC §5's tell, a slotted core rune that sits out (the
# Hunter wearing the pack's and Lethal Aim's, `check_hc` §4's arm) — and every card owes a pick so every card draws its
# Choose beside it. The card's three rune slots (bound `_open_rune_panel`) are its other door to his runes, and they
# stand inside the card, clear of both. The Runes button is GONE with nothing in its place: that arm is INVERTED.

func _s4c_the_kit_button() -> void:
	print("\n§4c — the map card's Loadout button inside its card, at its widest face, beside Choose and under the rune slots")
	_new_run()
	_run.zone_bosses_cleared = 3
	var m: Dictionary = _run.party[0]
	_fill(m, 0)
	for pm in _run.party:
		_owe(pm, ["upgrade"])
	_run.party[3]["engines"] = [_eng("pack"), _eng("lethal_aim")]
	var mp := await _to_map()
	if Gate.hero_draft(mp) != null:
		mp.call("_close_hero_draft")
		await Gate.frames(self, 2)
	var faces: Array = []
	var slots_met := 0
	for i in _run.party.size():
		var card := Rect2(Vector2(20.0, 101.0 + i * 186.0), Vector2(340.0, 152.0))
		var kit: Button = Gate.bound_button(mp, "_open_loadout_panel", [i])
		ok(kit != null and kit.has_meta("loadout_button") and int(kit.get_meta("loadout_button")) == i,
			"§4c: card %d draws no Loadout button" % i)
		if kit == null:
			continue
		faces.append(kit.text)
		ok(card.encloses(kit.get_global_rect()), "§4c: card %d's Loadout button %s runs past its card %s" % [i, kit.get_global_rect(), card])
		var choose: Button = Gate.bound_button(mp, "_open_hero_draft", [i])
		ok(choose != null and card.encloses(choose.get_global_rect()) and not choose.get_global_rect().intersects(kit.get_global_rect()),
			"§4c: card %d's CHOOSE is missing, runs past its card, or lies over its Loadout button (%s)" % [i,
				choose.get_global_rect() if choose != null else "none"])
		# The card's rune slots: three, inside the card, over neither Loadout nor CHOOSE.
		var slots: Array = _bound_any(mp, ["_open_rune_panel"]).filter(func(b): return Gate.bound_args(b, "_open_rune_panel") == [i])
		slots_met += slots.size()
		var bad: Array = slots.filter(func(b): return (not card.encloses((b as Button).get_global_rect())
			or (b as Button).get_global_rect().intersects(kit.get_global_rect())
			or (choose != null and (b as Button).get_global_rect().intersects(choose.get_global_rect()))))
		ok(slots.size() == _run.rune_slots() and bad.is_empty(),
			"§4c: card %d's rune slots are not %d inside its card, clear of Loadout and CHOOSE (%d drawn, astray %s)" % [i,
				_run.rune_slots(), slots.size(), bad.map(func(b): return (b as Button).get_global_rect())])
	# INVERTED (BATCH LJ §3): the Runes button IH §2 put on this row is gone, and no control replaced it under its meta.
	var runes_btns: Array = _all(mp, "Control").filter(func(c): return (c as Control).has_meta("runes_button"))
	ok(runes_btns.is_empty(), "§4c: a Runes button still stands on a card, which the Loadout button replaced (%d)" % runes_btns.size())
	ok(faces.has("○ Loadout"), "§4c: the premise — a card at its widest face, ○ Loadout (%s)" % [faces])
	print("    the Loadout faces %s, each inside its card; %d rune slots met" % [faces, slots_met])
	_run.zone_bosses_cleared = 0


# ── §9 — THE PLAYER'S FILES ──────────────────────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files are as this gate found them")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var had: bool = _player[p][0]
		var bytes: PackedByteArray = _player[p][1]
		if had:
			ok(FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p) == bytes, "§9: %s was rewritten" % p)
		else:
			ok(not FileAccess.file_exists(p), "§9: %s was created" % p)
