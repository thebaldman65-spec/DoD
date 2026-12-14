# BATCH LJ — THE MAP's MENUS: ONE PICKS SCREEN, ONE HERO WINDOW, A SLIMMER CARD (the designer's word, 11 December: the
# drafting between fights "just feels like burden between fights that takes too long", and the card's rune and ability
# screens "feel clunky and awkward" — "Build all three").
#
# What this gate asserts, section by section (`docs/reports/LJ.md` has the working):
#
#   §1  ONE SCREEN FOR EVERY HERO: an arrival with picks owed by every hero opens ONE screen; its pages hold a row for
#       each hero and each kind of pick he owes, once, and a hero's rows never split across two pages; the page it opens
#       on is the one it draws; nothing on it is a Later, and Done is pressable with nothing chosen and counts the rows
#       chosen of the rows that can be answered now.
#   §2  ONE CLICK PICKS: a hero's draft row draws one tile per card the offer holds, each bound to the pick; pointing at
#       one puts its name and its text in the detail box, in a label the width the text standard's line was measured in; one
#       press stages it, the tile reads chosen and Done counts it; the row states the slot ledger before the choice.
#   §3  DONE KEEPS THE REST OWED: Done takes the one choice made — the card is his, that counter falls by one — and
#       every other hero's picks stand as they were; the screen does not open again; each hero still owed shows
#       ◆ Choose with the count he owes, and the hero with nothing owed shows none; a Choose opens the screen on its
#       hero's rows, and Done there with nothing chosen leaves that pick owed.
#   §3b A KIND ANSWERED AND STILL OWED COMES BACK: in an arrival where the Berserker owes two drafts, Done on his declined
#       draft opens the screen again at once with his draft row, one draft fewer owed; Done there with nothing chosen
#       shuts it and leaves that draft owed (the walk before LJ opened a hero's screen for each pick he owed; a row left
#       undecided never brings the screen back).
#   §4  THE CARD: no Runes button and no Kit button stand on it; one Loadout button a hero, bound to his window; the held
#       count is a line on the card (a Label), one for each hero holding a rune unworn, and no door.
#   §5  THE WINDOW, ONE CLICK: Loadout opens one window with two tabs and a Close; on its Runes tab a held rune's tile
#       wears it in one press and the worn tile takes it off in one press; no Equip, Unequip or Swap button stands on
#       it; on its Abilities tab an earned card's tile benches it in one press and carries it back in one.
#   §6  READ-ONLY FROM A DRAFT: the read-only window `_open_kit_preview` opens (the call a row's Kit makes) is the same
#       window with no button that changes anything, on either tab, drawn above the picks screen's z — its Abilities tab
#       read on the Berserker, who carries the card §3 gave him, and its Runes tab on the Devout, who holds an ordinary
#       rune unworn beside his core rune, each first shown to draw a tile for what it would bind.
#   §7  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the screens are quicker to use — that is
# the designer's playtest; the number of picks a fight pays did not move, and balance waits.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SPECS := ["berserker", "pyromancer", "inquisitor", "beastmaster"]
const SCRATCH_PROFILE := "user://lj_profile.json"
const SCRATCH_RELICS := "user://lj_relics.json"
const KIND_ROW := {"draft": "draft", "ability": "boss", "upgrade": "upgrade", "rune": "rune"}
const MUTATORS := ["_toggle_rune", "_toggle_engine", "_toggle_loadout", "_drop_held", "_open_swap_chooser"]
const DOORS := ["_picks_pages", "_open_hero_draft", "_confirm_hero_draft", "_open_hero_window", "_close_hero_window",
	"_open_loadout_panel", "_open_kit_preview", "_toggle_rune", "_toggle_loadout"]
const DETAIL_TEXT_W := 258.0
const DETAIL_FONT := 11

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _screen: Node = null


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LJ — ONE PICKS SCREEN, ONE HERO WINDOW, A SLIMMER CARD")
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
	var owed := _setup()
	await _arrive()
	var missing: Array = DOORS.filter(func(m): return not _screen.has_method(m))
	var built := missing.is_empty()
	ok(built, "§1: the map draws no one picks screen and no hero window — it lacks %s" % [missing])
	var ov: Node = await _s1_one_screen(owed) if built else null
	if ov != null:
		var name := await _s2_one_click(ov, owed)
		await _s3_done(owed, name)
		await _s3b_stacked()
		_s4_card()
		await _s5_window(name)
		await _s6_read_only(name)
	Engine.time_scale = 1.0
	_s7_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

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


# Every hero owes a draft; the Pyromancer an upgrade too; the Beastmaster a rune cache where one rolls; the Devout holds a
# rune unworn. The picks are earned through the run's own award doors and the rune is put down through `Run.hold_rune`.
func _setup() -> Array:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		var m: Dictionary = _run.party[i]
		m["spec"] = SPECS[i]
		m["engines"] = Runes.engine_pouch_for_spec(String(SPECS[i]))
		m["awakened"] = true
	_run.specs_chosen = true
	_run.active = true
	for i in _run.party.size():
		_run.award_draft_pick(_run.party[i])
	_run.award_upgrade_pick(_run.party[1])
	var cands: Array = _run.roll_rune_candidates(_run.party[3])
	if not cands.is_empty():
		_run.queue_rune_pick(_run.party[3], cands)
	# The Devout's held rune is chosen, never rolled: `grant_rune`'s roll can deal a crest rune, which the bag takes and no
	# hero holds, and §4–§5 then had nothing to read (a coin flip LJ's own runs lost once). The first ordinary rune by id
	# he can wear, put down unworn through the run's door.
	var dv: Dictionary = _run.party[2]
	var ids: Array = Runes.eligible_ids(dv, Runes.owned_names(dv, _run.party_rune_names())).filter(
		func(id): return not Runes.is_engine_rune(String(id)))
	ids.sort()
	for id in ids:
		var r: Dictionary = Runes.build(String(id))
		if not Runes.is_party_rune(r) and Runes.wearable_by(r, dv):
			r["equipped"] = false
			_run.hold_rune(dv, r)
			break
	return _owed_keys()


# The rows the screen owes: "<hero>:<row kind>" for each pick `Run.pending_picks` names, a kind once a hero.
func _owed_keys() -> Array:
	var out: Array = []
	for p in _run.pending_picks():
		var k := "%d:%s" % [int(p["hero"]), String(KIND_ROW.get(String(p["kind"]), String(p["kind"])))]
		if not out.has(k):
			out.append(k)
	return out


func _owed_of(idx: int) -> int:
	var n := 0
	for kind in ["draft", "rune", "ability", "upgrade"]:
		n += _run.pick_owed(_run.party[idx], kind)
	return n


func _arrive() -> void:
	_screen = load("res://scenes/map.tscn").instantiate()
	root.add_child(_screen)
	for _i in 30:
		await Gate.frames(self, 1)
		if Gate.hero_draft(_screen) != null:
			break


func _row_keys(ov: Node) -> Array:
	var out: Array = []
	var stack: Array = [ov]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or n.is_queued_for_deletion():
			continue
		if n.has_meta("pick_row"):
			out.append(String(n.get_meta("pick_row")))
		for c in n.get_children():
			stack.append(c)
	return out


func _with_meta(root_node: Node, key: String) -> Array:
	var out: Array = []
	var stack: Array = [root_node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or n.is_queued_for_deletion():
			continue
		if n.has_meta(key):
			out.append(n)
		for c in n.get_children():
			stack.append(c)
	return out


# The map's own buttons, the overlays left out: a card's doors.
func _card_buttons() -> Array:
	var out: Array = []
	for c in _screen.get_children():
		if c is Control and (c as Control).z_index >= 10:
			continue
		Gate.buttons(c, out)
	return out


func _window() -> Node:
	var w: Node = Gate.overlay(_screen, 60)
	return w if w != null and w.has_meta("hero_window") else null


func _done_text(chosen: int, of: int) -> String:
	return "Done — %d of %d chosen" % [chosen, of]


# ── §1 ──────────────────────────────────────────────────────────────────

func _s1_one_screen(owed: Array) -> Node:
	print("\n§1 — one screen for every hero")
	var heroes := {}
	for k in owed:
		heroes[String(k).split(":")[0]] = true
	ok(heroes.size() == 4, "§1: the setup owes picks to %d heroes, not all four — %s" % [heroes.size(), owed])
	var ov: Node = Gate.hero_draft(_screen)
	ok(ov != null, "§1: the arrival opened no picks screen with %d picks owed" % owed.size())
	if ov == null:
		return null
	var screens := 0
	for c in _screen.get_children():
		if c is Control and (c as Control).z_index == 62 and c.has_meta("hero_draft") and not c.is_queued_for_deletion():
			screens += 1
	ok(screens == 1, "§1: %d picks screens stand at once — want one for every hero" % screens)
	var pages: Array = _screen.call("_picks_pages")
	var paged: Array = []
	var split: Array = []
	for pi in pages.size():
		for row in pages[pi]:
			var key := "%d:%s" % [int(row["hero"]), String(row["kind"])]
			ok(not paged.has(key), "§1: the row %s stands twice in the pages" % key)
			paged.append(key)
		for h in 4:
			var here: bool = (pages[pi] as Array).any(func(r): return int(r["hero"]) == h)
			var elsewhere := false
			for pj in pages.size():
				if pj != pi and (pages[pj] as Array).any(func(r): return int(r["hero"]) == h):
					elsewhere = true
			if here and elsewhere and not split.has(h):
				split.append(h)
	var missing: Array = owed.filter(func(k): return not paged.has(k))
	var extra: Array = paged.filter(func(k): return not owed.has(k))
	ok(missing.is_empty() and extra.is_empty(),
		"§1: the pages do not hold every owed pick once — missing %s, not owed %s" % [missing, extra])
	ok(split.is_empty(), "§1: hero(es) %s have rows on two pages" % [split])
	var drawn := _row_keys(ov)
	var want: Array = []
	var at: int = clampi(int(_screen.get("_picks_page")) if _screen.get("_picks_page") != null else 0, 0, pages.size() - 1)
	for row in pages[at]:
		want.append("%d:%s" % [int(row["hero"]), String(row["kind"])])
	drawn.sort()
	want.sort()
	ok(drawn == want and not drawn.is_empty(), "§1: the screen drew rows %s where its page holds %s" % [drawn, want])
	print("    CHECKED %d owed rows on %d page(s); drawn on this page: %s" % [paged.size(), pages.size(), drawn])
	var later: Array = []
	var btns: Array = []
	Gate.buttons(ov, btns)
	for b in btns:
		if String((b as Button).text).strip_edges() == "Later":
			later.append(b)
	ok(later.is_empty() and Gate.bound_buttons(ov, "_close_hero_draft").is_empty(),
		"§1: the screen still offers a Later — Done leaves what is undecided owed")
	var done: Array = Gate.bound_buttons(ov, "_confirm_hero_draft")
	ok(done.size() == 1, "§1: the screen draws %d pressable Done buttons with nothing chosen — want one" % done.size())
	if done.size() == 1:
		ok(String((done[0] as Button).text) == _done_text(0, owed.size()),
			"§1: Done reads '%s' — want '%s'" % [(done[0] as Button).text, _done_text(0, owed.size())])
	return ov


# ── §2 ──────────────────────────────────────────────────────────────────

func _s2_one_click(ov: Node, owed: Array) -> String:
	print("\n§2 — one click picks")
	var m0: Dictionary = _run.party[0]
	var offer: Array = _run.draft_choice(m0)
	var tiles: Array = Gate.hero_buttons(ov, "_stage_draft", 0)
	ok(not offer.is_empty() and tiles.size() == offer.size(),
		"§2: the Berserker's draft row draws %d tiles for an offer of %d" % [tiles.size(), offer.size()])
	if tiles.is_empty():
		return ""
	for t in tiles:
		ok((t as Button).has_meta("pick_tile"), "§2: a draft tile carries no `pick_tile` mark — %s" % (t as Button).text)
	var name := String(Gate.bound_args(tiles[0], "_stage_draft")[1])
	(tiles[0] as Button).emit_signal("mouse_entered")
	await Gate.frames(self, 1)
	var boxes := _with_meta(ov, "picks_detail")
	ok(boxes.size() == 1, "§2: the screen draws %d detail boxes — want one" % boxes.size())
	if boxes.size() == 1:
		ok(Gate.has_text(boxes[0], name), "§2: pointing at %s did not put its name in the detail box" % name)
		var body: Variant = _screen.get("_picks_detail_body")
		# A RichTextLabel since LQ (its keywords drawn): its size is `normal_font_size`, its words the parsed text.
		var lbl: Control = body as Control if (body is Label or body is RichTextLabel) and is_instance_valid(body) else null
		var fsz: int = -1 if lbl == null else lbl.get_theme_font_size("normal_font_size" if lbl is RichTextLabel else "font_size")
		var said: String = "" if lbl == null else (String((lbl as RichTextLabel).get_parsed_text()) if lbl is RichTextLabel else String((lbl as Label).text))
		ok(lbl != null and (boxes[0] as Node).is_ancestor_of(lbl), "§2: the detail box holds no body text")
		ok(lbl != null and is_equal_approx(lbl.size.x, DETAIL_TEXT_W) and fsz == DETAIL_FONT,
			"§2: the detail box's text is not %d px at font %d — the width the text standard's line was measured in (%s)" % [
				DETAIL_TEXT_W, DETAIL_FONT, "none" if lbl == null else "%d px, font %d" % [lbl.size.x, fsz]])
		ok(lbl != null and said.length() > 0, "§2: pointing at %s left the detail box's text empty" % name)
	var used := int(_run.ability_slots_used(m0))
	ok(Gate.has_text(ov, "Ability slots %d of %d" % [used, int(_run.ability_slot_cap())]),
		"§2: the Berserker's ability row does not state `Ability slots %d of %d` before the choice" % [used, _run.ability_slot_cap()])
	(tiles[0] as Button).emit_signal("pressed")
	await Gate.frames(self, 2)
	var ov2: Node = Gate.hero_draft(_screen)
	var t2: Button = Gate.bound_button(ov2, "_stage_draft", [0, name]) if ov2 != null else null
	ok(t2 != null and bool(t2.get_meta("chosen", false)), "§2: one press on %s did not leave its tile chosen" % name)
	var done: Array = Gate.bound_buttons(ov2, "_confirm_hero_draft") if ov2 != null else []
	ok(done.size() == 1 and String((done[0] as Button).text) == _done_text(1, owed.size()),
		"§2: after one pick Done reads %s — want '%s'" % [
			"nothing" if done.is_empty() else "'%s'" % (done[0] as Button).text, _done_text(1, owed.size())])
	return name


# ── §3 ──────────────────────────────────────────────────────────────────

func _s3_done(owed: Array, name: String) -> void:
	print("\n§3 — Done takes what was chosen and keeps the rest owed")
	var before: Array = []
	for i in _run.party.size():
		var row := {}
		for kind in ["draft", "rune", "ability", "upgrade"]:
			row[kind] = _run.pick_owed(_run.party[i], kind)
		before.append(row)
	var n_before: int = _run.pending_picks().size()
	var ov: Node = Gate.hero_draft(_screen)
	var done: Array = Gate.bound_buttons(ov, "_confirm_hero_draft") if ov != null else []
	ok(done.size() == 1, "§3: no Done to press")
	if done.is_empty():
		return
	(done[0] as Button).emit_signal("pressed")
	await Gate.frames(self, 3)
	ok(Gate.hero_draft(_screen) == null, "§3: the screen opened again after Done — what was left waits on the cards")
	var m0: Dictionary = _run.party[0]
	ok(name != "" and _run.owned_ability_names(m0).has(name), "§3: Done did not hand %s to the Berserker" % name)
	ok(_run.pick_owed(m0, "draft") == int(before[0]["draft"]) - 1,
		"§3: the Berserker's draft owed went %d → %d — want one fewer" % [before[0]["draft"], _run.pick_owed(m0, "draft")])
	for i in range(1, _run.party.size()):
		for kind in ["draft", "rune", "ability", "upgrade"]:
			ok(_run.pick_owed(_run.party[i], kind) == int(before[i][kind]),
				"§3: hero %d's %s owed moved under a Done that chose nothing of his (%d → %d)" % [
					i, kind, before[i][kind], _run.pick_owed(_run.party[i], kind)])
	ok(_run.pending_picks().size() == n_before - 1,
		"§3: %d picks owed after Done — want %d" % [_run.pending_picks().size(), n_before - 1])
	var chooses := {}
	for b in _card_buttons():
		if (b as Button).has_meta("choose_button"):
			chooses[int((b as Button).get_meta("choose_button"))] = b
	for i in _run.party.size():
		var n := _owed_of(i)
		if n > 0:
			ok(chooses.has(i) and String((chooses[i] as Button).text) == "◆ Choose — %d waiting" % n,
				"§3: hero %d owes %d and his card reads %s" % [i, n,
					"no Choose" if not chooses.has(i) else "'%s'" % (chooses[i] as Button).text])
			if chooses.has(i):
				ok(Gate.bound_args(chooses[i], "_open_hero_draft") == [i], "§3: hero %d's Choose does not open his rows" % i)
		else:
			ok(not chooses.has(i), "§3: hero %d owes nothing and his card still shows a Choose" % i)
	print("    CHECKED %d cards' Choose against what each owes" % _run.party.size())
	# A Choose opens the screen on its hero's rows; Done there with nothing chosen leaves the pick owed.
	var h := 3 if chooses.has(3) else 1
	if chooses.has(h):
		var held_before := _owed_of(h)
		(chooses[h] as Button).emit_signal("pressed")
		await Gate.frames(self, 2)
		var ov2: Node = Gate.hero_draft(_screen)
		ok(ov2 != null and int(ov2.get_meta("hero_draft")) == h, "§3: hero %d's Choose did not open the screen for him" % h)
		if ov2 != null:
			var mine: Array = _row_keys(ov2).filter(func(k): return String(k).begins_with("%d:" % h))
			ok(not mine.is_empty(), "§3: hero %d's Choose opened a page without his rows" % h)
			var d2: Array = Gate.bound_buttons(ov2, "_confirm_hero_draft")
			if not d2.is_empty():
				(d2[0] as Button).emit_signal("pressed")
				await Gate.frames(self, 3)
			ok(_owed_of(h) == held_before, "§3: Done with nothing chosen spent hero %d's picks (%d → %d)" % [h, held_before, _owed_of(h)])


func _s3b_stacked() -> void:
	print("\n§3b — a kind answered and still owed comes back")
	var m0: Dictionary = _run.party[0]
	_run.award_draft_pick(m0)
	_run.award_draft_pick(m0)
	var owed0: int = _run.pick_owed(m0, "draft")
	ok(owed0 >= 2, "§3b: the setup could not stack two drafts on the Berserker (%d owed)" % owed0)
	_screen.call("_begin_arrival")
	await Gate.frames(self, 3)
	var ov: Node = Gate.hero_draft(_screen)
	ok(ov != null, "§3b: an arrival with %d drafts owed opened no picks screen" % owed0)
	if ov == null:
		return
	var dec: Button = Gate.bound_button(ov, "_stage_draft_decline", [0])
	ok(dec != null, "§3b: the Berserker's draft row draws no Decline")
	if dec == null:
		return
	dec.emit_signal("pressed")
	await Gate.frames(self, 2)
	var done: Array = Gate.bound_buttons(Gate.hero_draft(_screen), "_confirm_hero_draft") if Gate.hero_draft(_screen) != null else []
	ok(done.size() == 1, "§3b: no Done to press after the decline")
	if done.is_empty():
		return
	(done[0] as Button).emit_signal("pressed")
	await Gate.frames(self, 4)
	ok(_run.pick_owed(m0, "draft") == owed0 - 1,
		"§3b: Done on a declined draft moved the Berserker's drafts owed %d → %d — want one fewer" % [owed0, _run.pick_owed(m0, "draft")])
	var again: Node = Gate.hero_draft(_screen)
	ok(again != null and _row_keys(again).has("0:draft"),
		"§3b: the Berserker still owes %d draft(s) and Done did not open the screen again on his draft row — %s" % [
			_run.pick_owed(m0, "draft"), "no screen" if again == null else str(_row_keys(again))])
	if again == null:
		return
	var d2: Array = Gate.bound_buttons(again, "_confirm_hero_draft")
	if not d2.is_empty():
		(d2[0] as Button).emit_signal("pressed")
		await Gate.frames(self, 4)
	ok(Gate.hero_draft(_screen) == null, "§3b: Done with nothing chosen brought the screen back — an undecided row must not")
	ok(_run.pick_owed(m0, "draft") == owed0 - 1,
		"§3b: Done with nothing chosen moved the Berserker's drafts owed (%d → %d)" % [owed0 - 1, _run.pick_owed(m0, "draft")])


# ── §4 ──────────────────────────────────────────────────────────────────

func _s4_card() -> void:
	print("\n§4 — the card: Loadout, the held line, no Runes or Kit button")
	ok(_with_meta(_screen, "runes_button").is_empty(), "§4: a card still draws a Runes button")
	var cards := _card_buttons()
	var loadouts: Array = cards.filter(func(b): return (b as Button).has_meta("loadout_button"))
	ok(loadouts.size() == _run.party.size(), "§4: %d Loadout buttons for %d heroes" % [loadouts.size(), _run.party.size()])
	for b in loadouts:
		var idx := int((b as Button).get_meta("loadout_button"))
		ok(Gate.bound_args(b, "_open_loadout_panel") == [idx], "§4: hero %d's Loadout does not open his window" % idx)
	for b in Gate.bound_buttons(_screen, "_open_loadout_panel"):
		ok((b as Button).has_meta("loadout_button"), "§4: a button opens the Abilities tab that is not Loadout — '%s'" % (b as Button).text)
	var kits: Array = cards.filter(func(b): return String((b as Button).text).begins_with("Kit"))
	ok(kits.is_empty(), "§4: a card still draws a Kit button")
	var holders := 0
	for i in _run.party.size():
		if int(_run.held_count(_run.party[i])) > 0:
			holders += 1
	var marks := _with_meta(_screen, "held_marker")
	ok(holders > 0 and marks.size() == holders, "§4: %d held lines for %d heroes holding a rune unworn" % [marks.size(), holders])
	for mk in marks:
		ok(mk is Label and not (mk is Button), "§4: the held count is a door, not a line")
		var words := String((mk as Label).text) if mk is Label else ""
		ok(words == "✦ %d held, not worn" % int(mk.get_meta("held_marker")), "§4: the held line reads '%s'" % words)


# ── §5 ──────────────────────────────────────────────────────────────────

func _s5_window(name: String) -> void:
	print("\n§5 — one window, one click")
	var loadout: Button = null
	for b in _card_buttons():
		if (b as Button).has_meta("loadout_button") and int((b as Button).get_meta("loadout_button")) == 2:
			loadout = b
	ok(loadout != null, "§5: the Devout has no Loadout button")
	if loadout == null:
		return
	loadout.emit_signal("pressed")
	await Gate.frames(self, 2)
	var w: Node = _window()
	ok(w != null and int(w.get_meta("hero_window")) == 2 and String(w.get_meta("tab", "")) == "abilities",
		"§5: Loadout did not open the Devout's window on its Abilities tab")
	if w == null:
		return
	var tabs := _with_meta(w, "hero_tab").map(func(t): return String(t.get_meta("hero_tab")))
	tabs.sort()
	ok(tabs == ["abilities", "runes"], "§5: the window's tabs are %s — want Abilities and Runes" % [tabs])
	ok(_with_meta(w, "hero_close").size() == 1, "§5: the window has no Close")
	var to_runes: Button = null
	for t in _with_meta(w, "hero_tab"):
		if String(t.get_meta("hero_tab")) == "runes":
			to_runes = t
	if to_runes != null:
		to_runes.emit_signal("pressed")
		await Gate.frames(self, 2)
	w = _window()
	ok(w != null and String(w.get_meta("tab", "")) == "runes", "§5: the Runes tab did not open")
	if w == null:
		return
	var texts := Gate.texts(w)
	for word in ["Equip", "Unequip", "Swap"]:
		ok(not texts.any(func(t): return String(t).strip_edges() == word), "§5: the Runes tab still draws a `%s` button" % word)
	var m2: Dictionary = _run.party[2]
	var rows: Array = _run.rune_rows(m2)
	var hi := -1
	for i in rows.size():
		if not bool(rows[i]["worn"]):
			hi = i
	ok(hi >= 0, "§5: the Devout holds no rune unworn to wear")
	if hi >= 0:
		var rname := String((rows[hi]["rune"] as Dictionary)["name"])
		var held0 := int(_run.held_count(m2))
		var worn0 := int(_run.runes_worn(m2))
		var tile: Button = Gate.bound_button(w, "_toggle_rune", [2, hi, w])
		ok(tile != null and tile.has_meta("hero_tile"), "§5: %s's held tile is not one press bound to wear it" % rname)
		if tile != null:
			tile.emit_signal("pressed")
			await Gate.frames(self, 2)
			ok(int(_run.held_count(m2)) == held0 - 1 and int(_run.runes_worn(m2)) == worn0 + 1,
				"§5: one press did not wear %s (held %d → %d, worn %d → %d)" % [rname, held0, _run.held_count(m2), worn0, _run.runes_worn(m2)])
			w = _window()
			var wi := -1
			var rows2: Array = _run.rune_rows(m2)
			for i in rows2.size():
				if bool(rows2[i]["worn"]) and String((rows2[i]["rune"] as Dictionary)["name"]) == rname:
					wi = i
			var worn_tile: Button = Gate.bound_button(w, "_toggle_rune", [2, wi, w]) if w != null and wi >= 0 else null
			ok(worn_tile != null, "§5: the window drew no worn tile for %s that takes it off" % rname)
			if worn_tile != null:
				worn_tile.emit_signal("pressed")
				await Gate.frames(self, 2)
				ok(int(_run.held_count(m2)) == held0 and int(_run.runes_worn(m2)) == worn0,
					"§5: one press did not take %s off (held %d, worn %d)" % [rname, _run.held_count(m2), _run.runes_worn(m2)])
	_screen.call("_close_hero_window")
	await Gate.frames(self, 1)
	# The Abilities tab: the card the Berserker took in §3 is earned and carried; one press benches it, one carries it.
	var m0: Dictionary = _run.party[0]
	if name == "":
		return
	_screen.call("_open_loadout_panel", 0)
	await Gate.frames(self, 2)
	w = _window()
	var carried: Button = Gate.bound_button(w, "_toggle_loadout", [0, name, w]) if w != null else null
	ok(carried != null and carried.has_meta("hero_tile"), "§5: the Berserker's Abilities tab has no tile for %s that benches it" % name)
	if carried != null:
		var used0 := int(_run.ability_slots_used(m0))
		carried.emit_signal("pressed")
		await Gate.frames(self, 2)
		ok(not _run.equipped_ability_names(m0).has(name) and int(_run.ability_slots_used(m0)) == used0 - 1,
			"§5: one press did not bench %s" % name)
		w = _window()
		var benched: Button = Gate.bound_button(w, "_toggle_loadout", [0, name, w]) if w != null else null
		ok(benched != null, "§5: the benched %s has no tile that carries it again" % name)
		if benched != null:
			benched.emit_signal("pressed")
			await Gate.frames(self, 2)
			ok(_run.equipped_ability_names(m0).has(name) and int(_run.ability_slots_used(m0)) == used0,
				"§5: one press did not carry %s again" % name)
	_screen.call("_close_hero_window")
	await Gate.frames(self, 1)


# ── §6 ──────────────────────────────────────────────────────────────────

func _s6_read_only(name: String) -> void:
	print("\n§6 — read-only from a draft")
	# Each tab is read on a hero who has a tile there that a mutator would bind — a read-only tab with nothing on it to bind
	# would pass every arm below in silence (LJ's control K7 found §6 opened on a hero with no ordinary rune). The
	# Berserker carries the card §3 gave him; the Devout holds an ordinary rune unworn (§5) beside his core rune.
	var dv: Dictionary = _run.party[2]
	var runes_want: Array = _run.rune_rows(dv).map(func(r): return String((r["rune"] as Dictionary)["name"]))
	runes_want.append_array(_run.engine_rows(dv).map(func(r): return String((r["rune"] as Dictionary)["name"])))
	for job in [[0, "abilities", [name] if name != "" else []], [2, "runes", runes_want]]:
		var idx: int = job[0]
		var tab: String = job[1]
		var want: Array = job[2]
		var ro: Variant = _screen.call("_open_kit_preview", idx)
		await Gate.frames(self, 1)
		ok(ro is Control and (ro as Control).has_meta("hero_window_ro") and (ro as Control).z_index > 62,
			"§6: the preview is not the read-only window above the picks screen")
		if not (ro is Control):
			return
		var cur: Node = ro
		if tab == "runes":
			var to_runes: Button = null
			for t in _with_meta(ro, "hero_tab"):
				if String(t.get_meta("hero_tab")) == "runes":
					to_runes = t
			ok(to_runes != null, "§6: the read-only window has no Runes tab")
			if to_runes == null:
				(ro as Node).queue_free()
				return
			to_runes.emit_signal("pressed")
			await Gate.frames(self, 2)
			cur = null
			for c in _screen.get_children():
				if c is Control and c.has_meta("hero_window_ro") and not c.is_queued_for_deletion():
					cur = c
		ok(cur != null, "§6: the read-only window closed on its %s tab" % tab)
		if cur == null:
			return
		var named: Array = _with_meta(cur, "hero_tile").map(func(t): return String(t.get_meta("hero_tile")))
		var lacking: Array = want.filter(func(n): return not named.has(n))
		ok(not want.is_empty() and lacking.is_empty(),
			"§6: the read-only %s tab of hero %d draws no tile for %s — the arms below would read nothing" % [
				tab, idx, lacking if not want.is_empty() else "anything (he has none)"])
		print("    CHECKED %d of hero %d's tiles drawn on the read-only %s tab" % [want.size() - lacking.size(), idx, tab])
		for meth in MUTATORS:
			ok(Gate.bound_buttons(cur, meth).is_empty(), "§6: the read-only %s tab has a button bound to %s" % [tab, meth])
		ok(_with_meta(cur, "held_drop").is_empty(), "§6: the read-only %s tab draws a Drop" % tab)
		print("    the read-only %s tab: %d mutators checked" % [tab, MUTATORS.size()])
		(cur as Node).queue_free()
		await Gate.frames(self, 1)


# ── §7 ──────────────────────────────────────────────────────────────────

func _s7_the_players_files() -> void:
	print("\n§7 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§7: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
