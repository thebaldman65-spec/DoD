# BATCH LK — AFTER A FIGHT: THE VICTORY CARD, THE ROWS WITH NO ROOM, THE CREST AND THE BAG, RESTART ASKS (the designer's
# word, 11 December: LJ's menus "are perfect. lets clean up the rest of the menus in the game to make them sleeker and more
# intuative" — LK is the first of four batches, the menus a player meets after every fight).
#
# What this gate asserts, section by section (`docs/reports/LK.md` has the working):
#
#   §1  THE VICTORY CARD IS ROWS: an elite won draws one card, opaque, whose spoils are a two-column grid — ELITE SPOILS,
#       THE DRAFT and RUNE CACHE each a row, its line one line of words; the draft names every hero, joined with *and*;
#       the cache names its hero by the card's own label; no line sends a pick to *their card*; a card that awards a pick
#       says once that every pick opens on the map; Space presses its button.
#   §1b THE ZONE BOSS's CARD is the same card: THE ZONE IS CLEANSED, a TALENTS row and a NEW ABILITY row, the foot.
#   §2  NO ROOM IS A ROW: an arrival with an item the full pouch has no room for and a rune a full holding has no room for
#       opens the picks screen — no window at the pouch's z or the holding's — with one row for each, a small tile for
#       every stack the pouch holds and every rune the hero holds unworn, each row saying it is left on the road unless
#       chosen; one press stages a give-up and Done counts it; Done takes the item in the stack's place and leaves the
#       undecided rune on the road; both lists are empty and the screen does not open again.
#   §2b A ROOM MADE ON THE WAY takes the item in without asking: no screen opens.
#   §2c A RUNE PICK INTO A FULL HOLDING MAKES A ROW: Done on a cache pick whose rune has no room opens the screen again
#       with that rune's row; Leave it and Done let it go and shut the screen.
#   §3  THE CREST AND THE BAG: the map draws one door to them; it opens one opaque window, a tile for each rune in the bag
#       with a Drop, no Equip, Unequip or Swap button; one press on a bag tile wears it in the crest, one press on the worn
#       tile takes it off.
#   §4  RESTART ASKS FIRST: the map's ☰ Restart Run and the fight's put up a question and end nothing, and in a fight the
#       question owns the keys, in the same words on both; the way out is named one way on both menus, and the map's ☰
#       holds Settings.
#   §5  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the screens read quicker — that is the designer's
# playtest; no award, count or price moved, and balance waits.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SPECS := ["berserker", "pyromancer", "inquisitor", "beastmaster"]
const SCRATCH_PROFILE := "user://lk_profile.json"
const SCRATCH_RELICS := "user://lk_relics.json"
const WAY_OUT := "Exit to Main Menu"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _screen: Node = null


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LK — AFTER A FIGHT: THE VICTORY CARD, NO ROOM AS ROWS, THE CREST AND THE BAG, RESTART ASKS")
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
	await _s1_card()
	await _s1b_boss_card()
	await _s2_no_room()
	await _s2b_room_made()
	await _s2c_pick_into_full()
	await _s3_bag()
	await _s4_restart()
	Engine.time_scale = 1.0
	_s5_the_players_files()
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


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		var m: Dictionary = _run.party[i]
		m["spec"] = SPECS[i]
		m["engines"] = Runes.engine_pouch_for_spec(String(SPECS[i]))
		m["awakened"] = true
	_run.specs_chosen = true
	_run.active = true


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


func _first_meta(root_node: Node, key: String) -> Node:
	var all := _with_meta(root_node, key)
	return all[0] if not all.is_empty() else null


func _all_texts(n: Node) -> String:
	return "\n".join(PackedStringArray(Gate.texts(n)))


# The card's grid, read as [label, line] rows by the fixture's one reader — [] unless the card draws exactly one grid.
func _card_rows(card: Node) -> Array:
	var grids := 0
	var stack: Array = [card]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is GridContainer:
			grids += 1
		for c in n.get_children():
			stack.append(c)
	return Gate.card_rows(card) if grids == 1 else []


func _opaque(card: Node) -> bool:
	for n in _with_meta(card, "spoils_card") + [card]:
		for c in (n as Node).get_children():
			if c is PanelContainer:
				var sb := (c as PanelContainer).get_theme_stylebox("panel") as StyleBoxFlat
				return sb != null and is_equal_approx(sb.bg_color.a, 1.0)
	return false


func _arrive() -> void:
	_screen = load("res://scenes/map.tscn").instantiate()
	root.add_child(_screen)
	for _i in 30:
		await Gate.frames(self, 1)
		if Gate.hero_draft(_screen) != null:
			break


func _leave() -> void:
	if _screen != null and is_instance_valid(_screen):
		_screen.queue_free()
	_screen = null
	await Gate.frames(self, 2)


func _row_keys(ov: Node) -> Array:
	var out: Array = []
	for n in _with_meta(ov, "pick_row"):
		out.append(String(n.get_meta("pick_row")))
	out.sort()
	return out


func _road_tiles(ov: Node, prefix: String) -> Array:
	return _with_meta(ov, "road_tile").filter(func(t): return String(t.get_meta("road_tile")).begins_with(prefix))


func _press_done() -> void:
	var ov := Gate.hero_draft(_screen)
	var done: Array = _with_meta(ov, "picks_done") if ov != null else []
	ok(done.size() == 1, "§2: the picks screen draws %d Done buttons, not one" % done.size())
	if done.size() == 1:
		(done[0] as Button).pressed.emit()
	await Gate.frames(self, 6)


# Fill the pouch to its slots with kinds the offer is not.
func _fill_pouch(offer: String) -> void:
	for id in _run.ITEM_IDS:
		if _run.slots_free() < 1:
			break
		if String(id) != offer and not _run.items.has(id):
			_run.add_item(String(id))


# Every ordinary rune only he can wear, that he does not own, by id — the whole data, not the cache's offer (which holds
# seven he can wear at a run's start, too few to fill his holding and spare one). Only he: a rune two classes wear goes to
# the first of them with room (`Run.holder_index`), so with his holding full it would settle on another hero.
func _ordinary_runes_for(m: Dictionary) -> Array:
	var owned: Array = Runes.owned_names(m, _run.party_rune_names())
	var seat: int = _run.party.find(m)
	var ids: Array = Runes._load().keys().filter(func(id): return not Runes.is_engine_rune(String(id)))
	ids.sort()
	var out: Array = []
	for id in ids:
		var r: Dictionary = Runes.build(String(id))
		if not Runes.is_party_rune(r) and not owned.has(String(r.get("name", ""))) \
				and _run.party.filter(func(o): return Runes.wearable_by(r, o)) == [m]:
			out.append(r)
	print("    %d ordinary runes bound to seat %d" % [out.size(), seat])
	return out


# Fill the hero's holding to its cap with ordinary runes he can wear, chosen by id, never rolled (a roll can deal a crest
# rune, which the bag takes); the ones left over are returned.
func _fill_holding(m: Dictionary) -> Array:
	var spare: Array = []
	for r in _ordinary_runes_for(m):
		if _run.holding_full(m):
			spare.append(r)
			continue
		r["equipped"] = false
		_run.hold_rune(m, r)
	return spare


func _held_names(m: Dictionary) -> Array:
	var out: Array = []
	for hr in _run.held_rows(m):
		out.append(String((hr["rune"] as Dictionary).get("name", "")))
	out.sort()
	return out


# ── §1 ──────────────────────────────────────────────────────────────────

func _s1_card() -> void:
	print("\n§1 — the victory card is rows")
	var b: Node = await Gate.spawn(self, SPECS, {"run": _run})
	_run.encounter["type"] = "elite"
	_run.encounter["theme"] = "A lone whelp"
	for e in b.get("enemies"):
		e.dead = true
	b.call("_check_end")
	for _j in 8:
		await process_frame
	var card := _first_meta(b, "spoils_card")
	ok(card != null, "§1: an elite won draws no spoils card")
	if card == null:
		b.queue_free()
		await process_frame
		return
	ok(_opaque(card), "§1: the victory card is see-through")
	var rows := _card_rows(card)
	var labels: Array = rows.map(func(r): return String(r[0]))
	print("    the elite's rows: %s" % [labels])
	for want in ["ELITE SPOILS", "THE DRAFT", "RUNE CACHE"]:
		ok(labels.has(want), "§1: the elite's card has no %s row — its rows are %s" % [want, labels])
	for r in rows:
		ok(not String(r[1]).contains("\n"), "§1: the %s row's line breaks — `%s`" % [r[0], r[1]])
	var all := _all_texts(card)
	ok(not all.contains("on their card"), "§1: the card still sends a pick to *their card*")
	ok(all.contains(String(b.get("SPOILS_PICKS_FOOT"))), "§1: the card awards picks and never says they open on the map")
	var heroes: Array = _run.party.map(func(m): return String(b.call("_hero_label", m)))
	for r in rows:
		# feat/party-picks — RE-POINTED, THE QUESTION UNMOVED (whom the row pays): the draft and the cache are each one pick
		# for the heroes, four from across their classes, so the row names the heroes rather than each hero.
		if String(r[0]) == "THE DRAFT":
			ok(String(r[1]).begins_with("the heroes may choose one new ability of "),
				"§1: THE DRAFT does not say the heroes choose — `%s`" % r[1])
		if String(r[0]) == "RUNE CACHE":
			ok(String(r[1]).begins_with("the heroes may choose one of "),
				"§1: RUNE CACHE does not say the heroes choose — `%s`" % r[1])
	ok((b.get("_end_action") as Callable).is_valid(), "§1: Space presses nothing on the card")
	b.queue_free()
	await process_frame


func _s1b_boss_card() -> void:
	print("\n§1b — the zone boss's card is the same card")
	var b: Node = await Gate.spawn(self, SPECS, {"run": _run})
	b.call("_resolve_boss", 120, false)
	for _j in 4:
		await process_frame
	var card := _first_meta(b, "spoils_card")
	ok(card != null and String(card.get_meta("spoils_card")) == "THE ZONE IS CLEANSED",
		"§1b: the zone boss draws no THE ZONE IS CLEANSED card")
	if card != null:
		ok(_opaque(card), "§1b: the zone boss's card is see-through")
		var labels: Array = _card_rows(card).map(func(r): return String(r[0]))
		print("    the zone boss's rows: %s" % [labels])
		for want in ["TALENTS", "NEW ABILITY"]:
			ok(labels.has(want), "§1b: the zone boss's card has no %s row — its rows are %s" % [want, labels])
		ok(_all_texts(card).contains(String(b.get("SPOILS_PICKS_FOOT"))), "§1b: the zone boss's card never says picks open on the map")
	b.queue_free()
	await process_frame


# ── §2 ──────────────────────────────────────────────────────────────────

func _s2_no_room() -> void:
	print("\n§2 — no room is a row of the picks screen")
	_new_run()
	var offer := "defense"
	_fill_pouch(offer)
	var bz: Dictionary = _run.party[0]
	var spare := _fill_holding(bz)
	ok(_run.slots_free() == 0 and _run.holding_full(bz) and not spare.is_empty(),
		"§2: the premise failed — pouch %d free, holding full %s, %d spare runes" % [_run.slots_free(), _run.holding_full(bz), spare.size()])
	if spare.is_empty():
		return
	_run.offer_item(offer)
	(spare[0] as Dictionary)["equipped"] = false
	_run.hold_on_hero(bz, spare[0])
	var held_before := _held_names(bz)
	var items_before: Array = _run.items.keys()
	ok(_run.pending_item_offers.size() == 1 and _run.pending_rune_drops.size() == 1,
		"§2: the premise failed — %d offers, %d waiting runes" % [_run.pending_item_offers.size(), _run.pending_rune_drops.size()])
	await _arrive()
	var ov := Gate.hero_draft(_screen)
	ok(ov != null, "§2: an arrival with an item and a rune with no room opens no picks screen")
	ok(Gate.overlay(_screen, 72) == null and Gate.overlay(_screen, 74) == null,
		"§2: a window opened at the pouch's z or the holding's")
	if ov == null:
		await _leave()
		return
	ok(_row_keys(ov) == ["pouch:0", "room:0"], "§2: the screen's rows are %s, not the pouch's and the room's" % [_row_keys(ov)])
	ok(String(_screen.call("_screen_name_all")) == "NO ROOM", "§2: the screen is titled `%s`" % _screen.call("_screen_name_all"))
	var give := _road_tiles(ov, "give:")
	var drop := _road_tiles(ov, "drop:")
	ok(give.size() == items_before.size(), "§2: the pouch row draws %d tiles for %d stacks" % [give.size(), items_before.size()])
	ok(drop.size() == held_before.size(), "§2: the room row draws %d tiles for %d runes held" % [drop.size(), held_before.size()])
	var warned := Gate.texts(ov).filter(func(t): return String(t) == String(_screen.get("ROAD_LEFT"))).size()
	ok(warned == 2, "§2: %d of 2 rows say they are left on the road unless chosen" % warned)
	ok(String(_screen.call("_confirm_text")) == "Done — 0 of 2 chosen", "§2: Done reads `%s`" % _screen.call("_confirm_text"))
	if give.is_empty():
		await _leave()
		return
	var gone := String(give[0].get_meta("road_tile")).trim_prefix("give:")
	(give[0] as Button).mouse_entered.emit()
	var head: Label = _screen.get("_picks_detail_head")
	ok(head != null and head.text.begins_with("Give up"), "§2: pointing at a stack puts nothing of it in the detail box")
	(give[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	ok(String(_screen.call("_confirm_text")) == "Done — 1 of 2 chosen", "§2: one press staged nothing — Done reads `%s`" % _screen.call("_confirm_text"))
	await _press_done()
	ok(_run.pending_item_offers.is_empty() and _run.pending_rune_drops.is_empty(),
		"§2: Done left %d offers and %d waiting runes" % [_run.pending_item_offers.size(), _run.pending_rune_drops.size()])
	ok(_run.items.has(offer) and not _run.items.has(gone), "§2: Done did not take the %s in the %s's place — %s" % [offer, gone, _run.items])
	ok(_held_names(bz) == held_before, "§2: the undecided rune was not left on the road — the holding moved")
	ok(Gate.hero_draft(_screen) == null, "§2: the screen opened again after a Done with nothing left owed")
	await _leave()


func _s2b_room_made() -> void:
	print("\n§2b — a room made on the way takes the item in without asking")
	_new_run()
	_fill_pouch("defense")
	_run.offer_item("defense")
	_run.discard_item(String(_run.items.keys()[0]))
	await _arrive()
	await Gate.frames(self, 4)
	ok(Gate.hero_draft(_screen) == null, "§2b: a screen opened for an item the pouch has room for")
	ok(_run.pending_item_offers.is_empty() and _run.items.has("defense"), "§2b: the item with room did not go in — %s" % [_run.items])
	await _leave()


func _s2c_pick_into_full() -> void:
	print("\n§2c — a rune pick into a full holding makes a row")
	_new_run()
	var bz: Dictionary = _run.party[0]
	var spare := _fill_holding(bz)
	# A cache rune taken is WORN while a rune slot is free (`Run.take_rune_pick`), so his slots are filled first, through
	# the same door asked to wear.
	while _run.runes_worn(bz) < _run.rune_slots() and spare.size() > 3:
		var w: Dictionary = spare.pop_back()
		w["equipped"] = true
		_run.hold_rune(bz, w)
	ok(_run.runes_worn(bz) == _run.rune_slots() and _run.holding_full(bz),
		"§2c: the premise failed — %d of %d slots worn, holding full %s" % [_run.runes_worn(bz), _run.rune_slots(), _run.holding_full(bz)])
	_run.queue_rune_pick(bz, spare.slice(0, 3))
	var shown: Array = _run.rune_choice(bz)
	ok(not shown.is_empty(), "§2c: the premise failed — the cache shows none of %d spare runes" % mini(spare.size(), 3))
	if shown.is_empty():
		return
	var nm := String((shown[0] as Dictionary).get("name", ""))
	await _arrive()
	var ov := Gate.hero_draft(_screen)
	ok(ov != null and _row_keys(ov).has("0:rune"), "§2c: the cache pick drew no rune row")
	if ov == null:
		await _leave()
		return
	var tiles: Array = _with_meta(ov, "pick_tile").filter(func(t): return String(t.get_meta("pick_tile")) == nm)
	ok(tiles.size() == 1, "§2c: the cache's %s draws %d tiles" % [nm, tiles.size()])
	if tiles.size() != 1:
		await _leave()
		return
	(tiles[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	await _press_done()
	await Gate.frames(self, 4)
	var again := Gate.hero_draft(_screen)
	ok(_run.pending_rune_drops.size() == 1 and again != null and _row_keys(again) == ["room:0"],
		"§2c: the rune with no room opened no row — %d waiting, rows %s" % [_run.pending_rune_drops.size(),
			_row_keys(again) if again != null else []])
	if again == null:
		await _leave()
		return
	var leave: Array = Gate.bound_buttons(again, "_stage_road")
	leave = leave.filter(func(b): return String((b as Button).text).ends_with("Leave it"))
	ok(leave.size() == 1, "§2c: the room row draws %d Leave it buttons" % leave.size())
	if leave.size() == 1:
		(leave[0] as Button).pressed.emit()
		await Gate.frames(self, 2)
	await _press_done()
	ok(_run.pending_rune_drops.is_empty() and Gate.hero_draft(_screen) == null,
		"§2c: Leave it and Done did not let the rune go and shut the screen")
	await _leave()


# ── §3 ──────────────────────────────────────────────────────────────────

func _s3_bag() -> void:
	print("\n§3 — the crest and the bag, one door and one window")
	_new_run()
	var crest: Array = []
	for id in Runes._load().keys():
		var r: Dictionary = Runes.build(String(id))
		if Runes.is_party_rune(r) and crest.size() < 2:
			crest.append(r)
	for r in crest:
		_run.bag_rune(r)
	ok(_run.rune_bag.size() == 2 and _run.party_runes.is_empty(), "§3: the premise failed — %d in the bag, %d worn" % [
		_run.rune_bag.size(), _run.party_runes.size()])
	await _arrive()
	await Gate.frames(self, 2)
	var doors: Array = Gate.bound_buttons(_screen, "_open_bag_panel")
	ok(doors.size() == 1 and _with_meta(_screen, "bag_door").size() == 1, "§3: the map draws %d doors to the bag" % doors.size())
	_screen.call("_open_bag_panel")
	await Gate.frames(self, 2)
	var win := _first_meta(_screen, "bag_window")
	ok(win != null, "§3: the door opens no window")
	if win == null:
		await _leave()
		return
	var back: Array = win.get_children().filter(func(c): return c is ColorRect and (c as ColorRect).size == Vector2(1536, 864))
	ok(not back.is_empty() and is_equal_approx((back[0] as ColorRect).color.a, 1.0), "§3: the window is see-through")
	var tiles: Array = _with_meta(win, "hero_tile")
	ok(tiles.size() == 2, "§3: the window draws %d tiles for 2 runes in the bag" % tiles.size())
	ok(_with_meta(win, "held_drop").size() == 2, "§3: %d Drops for 2 runes in the bag" % _with_meta(win, "held_drop").size())
	var old_words: Array = []
	var stack: Array = [win]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Button and ["Equip", "Unequip", "Swap"].has((n as Button).text):
			old_words.append((n as Button).text)
		for c in n.get_children():
			stack.append(c)
	ok(old_words.is_empty(), "§3: the window still draws %s buttons" % [old_words])
	var first := String((crest[0] as Dictionary).get("name", ""))
	var t: Array = tiles.filter(func(x): return String(x.get_meta("hero_tile")) == first)
	ok(t.size() == 1 and t[0] is Button, "§3: %s's tile is not one pressable tile" % first)
	if t.size() == 1 and t[0] is Button:
		(t[0] as Button).pressed.emit()
		await Gate.frames(self, 3)
		ok(_run.party_runes.size() == 1 and String((_run.party_runes[0] as Dictionary).get("name", "")) == first,
			"§3: one press on %s did not wear it in the crest" % first)
		var win2 := _first_meta(_screen, "bag_window")
		var worn: Array = _with_meta(win2, "hero_tile").filter(func(x): return String(x.get_meta("hero_tile")) == first) \
			if win2 != null else []
		ok(worn.size() == 1 and worn[0] is Button, "§3: the worn %s has no pressable tile" % first)
		if worn.size() == 1 and worn[0] is Button:
			(worn[0] as Button).pressed.emit()
			await Gate.frames(self, 3)
			ok(_run.party_runes.is_empty(), "§3: one press on the worn %s did not take it off" % first)
	await _leave()


# ── §4 ──────────────────────────────────────────────────────────────────

func _menu_texts(n: Node) -> Array:
	var out: Array = []
	var stack: Array = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is MenuButton:
			var pop := (c as MenuButton).get_popup()
			for i in pop.item_count:
				out.append(pop.get_item_text(i))
		for k in c.get_children():
			stack.append(k)
	return out


# Every menu item naming the main menu other than the one name for the way out (HEAD's map read *Quit to Main Menu*).
func _other_ways_out(items: Array) -> Array:
	return items.filter(func(t): return String(t).contains("Main Menu") and String(t) != WAY_OUT)


# A text constant the screen declares, or "" where it declares none: HEAD's code has no restart question, and §4 says so
# in a FAIL, where `String(null)` threw and hid every arm after it.
func _const(o: Object, name: String) -> String:
	var v = o.get(name)
	return String(v) if v is String else ""


func _s4_restart() -> void:
	print("\n§4 — Restart Run asks first; one name for the way out")
	_new_run()
	await _arrive()
	await Gate.frames(self, 2)
	var items := _menu_texts(_screen)
	var map_words := [_const(_screen, "RESTART_TITLE"), _const(_screen, "RESTART_BODY")]
	ok(items.has(WAY_OUT) and _other_ways_out(items).is_empty() and items.has("Settings") and items.has("Restart Run"),
		"§4: the map's ☰ holds %s" % [items])
	_screen.call("_on_burger", 0)
	await Gate.frames(self, 2)
	var ask := _first_meta(_screen, "restart_confirm")
	ok(ask != null and _run.active, "§4: the map's Restart Run asked nothing, or ended the run")
	if ask != null:
		var keep: Array = []
		Gate.buttons(ask, keep)
		keep = keep.filter(func(b): return (b as Button).text == "Keep playing")
		ok(keep.size() == 1, "§4: the map's question has no Keep playing")
		if keep.size() == 1:
			(keep[0] as Button).pressed.emit()
			await Gate.frames(self, 2)
			ok(_first_meta(_screen, "restart_confirm") == null and _run.active, "§4: Keep playing did not close the question")
	await _leave()
	var b: Node = await Gate.spawn(self, SPECS, {"run": _run})
	var bitems := _menu_texts(b)
	ok(bitems.has(WAY_OUT) and _other_ways_out(bitems).is_empty(), "§4: the fight's ☰ holds %s" % [bitems])
	b.call("_on_burger", 0)
	for _j in 2:
		await process_frame
	ok(_first_meta(b, "restart_confirm") != null and _run.active, "§4: the fight's Restart Run asked nothing, or ended the run")
	ok(bool(b.call("_modal_open")), "§4: under the fight's restart question the keys still act on the fight behind it")
	ok(map_words[1] != "" and map_words == [_const(b, "RESTART_TITLE"), _const(b, "RESTART_BODY")],
		"§4: the map's restart question and the fight's say different words — %s" % [map_words])
	b.queue_free()
	await process_frame


# ── §5 ──────────────────────────────────────────────────────────────────

func _s5_the_players_files() -> void:
	print("\n§5 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§5: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
