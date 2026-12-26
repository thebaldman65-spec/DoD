# BATCH IA — THE THIRD CORE SLOT, AND THE BAG.
#
#   §1  THE REFLECT PAYS WHAT LANDED (HZ's ruling 6, fixed). On a real battle, a Devout's Consecrated Ground
#       under a raider's blow, Lifewell seated through the spawn (the retired Burning Censer, which a saved run
#       still wears): with his Vow of Silence the log prints no reflect and Lifewell waters nobody; with the vow
#       off the log's figure is the raider's loss and Lifewell pays a fifth of it. The frame is the raider's after.
#   §2  THE THIRD CORE SLOT. The cap is three and read by name; three core runes slot through the panel's own
#       Equip and a fourth is refused with its sentence, the Swap drawn in its place. A save holding two
#       slotted opens with three slots, the third empty and usable; no slot count rides the save. A core rune
#       slotted mid-run changes one flag on the map and its engine and enabler arrive at the next spawn;
#       unslotted, they leave the next one. HL §1a's door at the event verb: a core rune its fallback hands over
#       is held, not slotted, and the line says so; an ordinary one is still worn.
#   §3  THE HERO'S PANEL IN THREE SECTIONS — CORE (every slot drawn), WORN, HELD, NOT WORN — in that order,
#       separated, with no state printed on a row. Negative arms: a hero holding nothing (three empty slots, two
#       empty sections, each legible); the holding cap (more than fit: it scrolls under GT §1, Close pinned);
#       a rune moved between sections by Equip, Unequip and Swap, the panel re-read each time. The crest's bag
#       is untouched, the nameplate's marker survives, the panel counts what he holds once, and the kit
#       preview stays one flat list with its state column.
#   §4  THE PLAYER'S WORD IS CORE — the hero sheet's state column and the kit preview say CORE, never ENGINE.
#   §5  ONE STALE CLAIM — the instrument rules' shared-walk sentence points at `check_dm` §1 and carries no
#       number; the sharing it describes still stands.
#   §6  THE MAP CARD'S CORE LINE WRAPS — three titles, the widest set, inside the card.
#   §9  The player's files are as this gate found them.
#
# **BATCH LJ — THE PANEL IS THE HERO WINDOW's RUNES TAB, AND THE QUESTIONS DID NOT MOVE.** `_open_rune_panel` opens the
# window on Runes: three heads (`CORE RUNES — n of 3 slots`, `RUNES — n of 3 slots`, `HELD, NOT WORN — n of 8`), every
# slot drawn (a worn rune's tile, or an empty `hero_slot_empty` panel), the held runes as tiles paged eight at a time —
# it does not scroll. **ONE CLICK IS THE ACT**: a held tile wears (`Click to wear it.`), a worn one takes off (`Click to
# take it off.`), a held one whose kind is full asks the swap chooser (its hover saying so) — the Equip, Unequip and Swap
# buttons are gone, and each arm reads the tile bound to the same door they were. §3g/§4: from a draft the kit preview is
# the window READ-ONLY (CLAUDE.md's amended HZ bullet); the Peddler's preview (`scripts/kit_preview.gd`) is still one flat
# list with its state column, and both are read. §6: the card's count is on Loadout's hover and the window's Runes tab.
# §3a's legibility floor is 11 points, the size the window draws its hints and its tiles' text at (12 until LJ).
#
# **WHAT THIS GATE CANNOT SEE, SAID FIRST.** The other half of the save — a save this build writes, opened by
# an older one — cannot be driven from inside this build; the report drives it in a copy of HEAD. Whether a
# panel that scrolls should page (HU §1) is a ruling, not a reading: §3d prints the figure and asserts GT §1's
# shape. `Run` is fetched off the tree, never named in a preload.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script check_ia.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://ia_profile.json"
const SCRATCH_RELICS := "user://ia_relics.json"
const SCRATCH_SAVE := "user://ia_scratch_save.bin"
const SPECS := ["warden", "pyromancer", "inquisitor", "mystic"]
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SEED := 20261011
const HN_LINE := "No core rune held. Core runes are found in play, alongside the others."
# BATCH IB §0.3 (ruled): *— empty —*, the map card's word — a row does not repeat its
# section's head, which already says CORE and counts the slots.
const EMPTY_SLOT := "— empty —"
const FULL := "Every core slot is filled."

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH IA — THE THIRD CORE SLOT, AND THE BAG")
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
	await _s1_the_reflect()
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Engine.time_scale = 1.0
	await _s2_the_third_slot()
	await _s3_the_panel()
	await _s4_the_word()
	_s5_the_claim()
	await _s6_the_card_line()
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


func _melee(scene: Node) -> BattleUnit:
	for e in scene.get("enemies"):
		if not (e as BattleUnit).dead and not (e as BattleUnit).is_ranged:
			return e
	return null


func _ability(u: BattleUnit, name: String) -> Ability:
	for a in u.abilities:
		if (a as Ability).display_name == name:
			return a
	return null


func _log_text(scene: Node) -> String:
	return String(scene.get("history").get_parsed_text())


func _line_with(text: String, needle: String) -> String:
	for line in text.split("\n"):
		if String(line).contains(needle):
			return String(line).strip_edges()
	return ""


func _frame(scene: Node) -> Array:
	var src = scene.get("_dmg_src")
	var who: Variant = src if src != null and is_instance_valid(src) else null
	return [who, String(scene.get("_dmg_label")), String(scene.get("_dmg_src_name"))]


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


func _to_map() -> Node:
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 6)
	Engine.time_scale = 1.0
	return current_scene


# A class's core runes as ids (six, the Warrior's eight since LY and the Cleric's seven since LZ), in the class's own order.
func _six(key: String) -> Array:
	return Classes.class_engines(key).map(func(p): return Runes.engine_rune_id(String(p)))


# The live ordinary runes of a class, longest text first (the worst case a panel draws).
func _ordinary(key: String) -> Array:
	var ids: Array = []
	for id in Runes.ids():
		var c: Dictionary = Runes.config(String(id))
		if String(c.get("retired", "")) == "" and String(c.get("scope", "")) == "class:%s" % key \
				and String(c.get("engine", "")) == "":
			ids.append(String(id))
	ids.sort_custom(func(a, b): return Runes.shown_desc(Runes.build(a)).length() \
		> Runes.shown_desc(Runes.build(b)).length())
	return ids


func _built(ids: Array, worn: int) -> Array:
	var out: Array = []
	for k in ids.size():
		var r: Dictionary = Runes.build(String(ids[k]))
		r["equipped"] = k < worn
		out.append(r)
	return out


func _row_index(rows: Array, worn: bool) -> int:
	for i in rows.size():
		if bool(rows[i]["worn"]) == worn:
			return i
	return -1


func _row_of(rows: Array, id: String) -> int:
	for i in rows.size():
		if String((rows[i]["rune"] as Dictionary).get("id", "")) == id:
			return i
	return -1


func _open_panel(mp: Node, idx: int) -> Node:
	mp.set("_rune_panel_for", -1)
	for c in mp.get_children():
		if c is Control and (c as Control).z_index == 60 and not c.is_queued_for_deletion():
			c.queue_free()
	await Gate.frames(self, 1)
	mp.call("_open_rune_panel", idx)
	await Gate.frames(self, 2)
	return Gate.overlay(current_scene, 60)


func _scroller(n: Node) -> ScrollContainer:
	if n == null:
		return null
	for c in n.get_children():
		if c is ScrollContainer:
			return c
		var x := _scroller(c)
		if x != null:
			return x
	return null


# THE PANEL'S LIST, READ IN ORDER (until LJ): a label was its text, a separator `<sep>`, a row
# `row:` and its label's text. What a section holds is read off this, never off the
# run's own lists — so the panel is what is asserted, not the door asked about itself.
# BATCH LJ §2 — THE RUNES TAB, READ IN ORDER: every label of the window's body (below its header) is its text, an empty
# slot is its label's text, and a rune is its tile — `row:` and the tile's `hero_tile` name — read top to bottom, left
# to right. There are no separators: a section runs from its head to the next head.
const HEADS := ["CORE RUNES — ", "RUNES — ", "HELD, NOT WORN — "]


func _sequence(ov: Node) -> Array:
	var items: Array = []
	var stack: Array = [] if ov == null else Array(ov.get_children())
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or n.is_queued_for_deletion() or not (n is Control):
			continue
		var at := (n as Control).get_global_rect().position
		if (n as Control).has_meta("hero_tile"):
			items.append([at.y, at.x, "row:" + String((n as Control).get_meta("hero_tile"))])
			continue
		if n is Label and at.y >= 80.0:
			items.append([at.y, at.x, String((n as Label).text)])
		for c in n.get_children():
			stack.append(c)
	items.sort_custom(_reads_before)
	return items.map(func(e): return String(e[2]))


func _reads_before(a: Array, b: Array) -> bool:
	return float(a[0]) < float(b[0]) or (float(a[0]) == float(b[0]) and float(a[1]) < float(b[1]))


func _is_head(e: String) -> bool:
	for h in HEADS:
		if e.begins_with(String(h)):
			return true
	return false


# Everything between a section's head and the next head (or the end).
func _section(seq: Array, head_prefix: String) -> Array:
	var out: Array = []
	var inside := false
	for e in seq:
		var s := String(e)
		if s.begins_with(head_prefix):
			inside = true
			continue
		if inside and _is_head(s):
			break
		if inside:
			out.append(s)
	return out


# The rows (rune names) of a section.
func _section_rows(seq: Array, head_prefix: String) -> Array:
	return _section(seq, head_prefix).filter(func(e): return String(e).begins_with("row:")).map(
		func(e): return String(e).substr(4))


func _head(seq: Array, prefix: String) -> String:
	for e in seq:
		if String(e).begins_with(prefix):
			return String(e)
	return ""


# The ENABLED tile of `ov` bound to `method` with exactly `args` — the fixture's `bound_button`, asked to be a tile.
func _bound_tile(ov: Node, method: String, args: Array) -> Button:
	var b: Button = Gate.bound_button(ov, method, args) if ov != null else null
	return b if b != null and b.has_meta("hero_tile") else null


# The window's head labels and its tiles and empty slots: no tile or slot runs down onto the head after it.
func _sections_apart(ov: Node) -> String:
	if ov == null:
		return "no window"
	var heads: Array = []
	var boxes: Array = []
	var stack: Array = Array(ov.get_children())
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label and _is_head(String((n as Label).text)):
			heads.append(n)
		if n is Control and ((n as Control).has_meta("hero_tile") or (n as Control).has_meta("hero_slot_empty")):
			boxes.append(n)
			continue
		for c in n.get_children():
			stack.append(c)
	for h in heads:
		var hy := (h as Control).get_global_rect().position.y
		for bx in boxes:
			var r := (bx as Control).get_global_rect()
			if r.position.y < hy and r.end.y > hy:
				return "%s runs onto '%s' (%s, head at y %.0f)" % [String((bx as Control).get_meta("hero_tile", "an empty slot")),
					(h as Label).text, str(r), hy]
	return ""


func _names(runes: Array) -> Array:
	return runes.map(func(r): return String((r as Dictionary).get("name", "")))


func _offerable_now() -> Array:
	var out: Array = []
	var held: Array = _run.party_rune_names()
	# BATCH LP §4 — ASKED AS THE DROP ASKS: `roll_fight_drop` passes what someone here builds (`Run.party_builds`), so a rune that
	# feeds on Bleed is in the drop's union only while someone builds it (the close-read found this union the drop's no longer).
	for m in _run.party:
		for id in Runes.eligible_ids(m, Runes.owned_names(m, held), _run.party_builds()):
			if not out.has(String(id)):
				out.append(String(id))
	return out


# PARK every rune the party could be offered but `keep` on the waiting list, which
# `Run.party_rune_names` reads as held — so a real roll has `keep` left (`check_ho`'s
# dressing of the pool; the roll is the game's).
func _park_all_but(keep: Array) -> void:
	for id in _offerable_now():
		if not keep.has(String(id)):
			_run.pending_rune_drops.append(Runes.build(String(id)))


# ── §1 — THE REFLECT PAYS WHAT LANDED ──────────────────────────────────────

func _s1_the_reflect() -> void:
	print("\n§1 — the reflect's log line and Lifewell read the reflect that landed")
	for vowed in [true, false]:
		var tag := "vowed" if vowed else "no vow"
		var worn: Array = [_rune("burning_censer")]
		if vowed:
			worn.append(_rune("vow_of_silence"))
		seed(SEED)
		var s: Node = await _board(SPECS, {2: {"runes": worn}})
		var w := _hero(s, "warrior")
		var c := _hero(s, "cleric")
		var foe := _melee(s)
		if [w, c, foe].any(func(x): return x == null):
			ok(false, "§1 (%s): the board seats a Warden, a Devout and a raider" % tag)
			await _clear(s)
			continue
		# THE PREMISE, SEATED THROUGH THE SPAWN: the Censer's payload on the Devout, the vow's
		# as the arm says, and Conviction — the engine the ground's Devout is found by.
		ok(int(c.rune_lifewell_ranks) == 20 and int(c.rune_righteous_step) == 10,
			"§1 (%s): the Devout wears no Lifewell — the Censer's payload did not land at the spawn (%d, %d)" % [
				tag, int(c.rune_lifewell_ranks), int(c.rune_righteous_step)])
		ok((float(c.rune_vow_of_silence) > 0.0) == vowed,
			"§1 (%s): the Devout's vow is %s" % [tag, str(c.rune_vow_of_silence)])
		ok(c.has_engine("conviction"), "§1 (%s): the Devout does not hold Conviction" % tag)
		s._apply_status(w, "cons_ground", 3, 0, 0, c)
		ok(w.has_status("cons_ground"), "§1 (%s): the Devout's ground did not land on the Warden" % tag)
		var others: Array = []
		var before := {}
		for h in s.get("heroes"):
			if h != w and not (h as BattleUnit).is_companion:
				h.hp = maxi(int(h.max_hp / 2), 1)
				others.append(h)
				before[h] = int(h.hp)
		foe.hp = foe.max_hp
		var f0: int = foe.hp
		var log0 := _log_text(s).length()
		await s._resolve(foe, foe.abilities[0], w, "good")
		var landed: int = f0 - foe.hp
		var tail := _log_text(s).substr(log0)
		var line := _line_with(tail, "Consecrated Ground reflects")
		var well_line := _line_with(tail, "Lifewell")
		var healed := 0
		for h in others:
			if int(h.hp) > int(before[h]):
				healed += 1
		if vowed:
			ok(landed == 0, "§1 (vowed): the raider lost %d — the vowed Devout's own ground reflected" % landed)
			ok(line == "", "§1 (vowed): the log prints a reflect that never landed: '%s'" % line)
			ok(well_line == "" and healed == 0,
				"§1 (vowed): Lifewell watered %d heroes off a reflect the vow silenced ('%s')" % [healed, well_line])
		else:
			var want := maxi(int(round(landed * 0.01 * 20)), 1)
			ok(landed > 0, "§1 (no vow): the ground reflected nothing")
			ok(line.contains("reflects %d to %s" % [landed, foe.unit_name]),
				"§1 (no vow): the log's reflect is not the %d that landed: '%s'" % [landed, line])
			ok(well_line.contains("mends the heroes for %d" % want) and healed == others.size(),
				"§1 (no vow): Lifewell did not pay %d to the %d wounded heroes on the %d that landed ('%s', %d healed)" % [
					want, others.size(), landed, well_line, healed])
		ok(_frame(s)[0] == foe, "§1 (%s): after the reflect the frame is not the raider's own" % tag)
		print("  %-7s the raider lost %d; log: '%s'; Lifewell: '%s' (%d healed)" % [tag, landed, line, well_line, healed])
		await _clear(s)


# ── §2 — THE THIRD CORE SLOT ────────────────────────────────────────────────

func _s2_the_third_slot() -> void:
	print("\n§2 — three core slots: the cap, the save both ways, a swap mid-run, and nothing slotted on arrival")
	var cap := int(_run.ENGINE_SLOTS)
	ok(cap == 3, "§2a: `Run.ENGINE_SLOTS` is %d — the designer ruled three" % cap)
	# (a) THREE THROUGH THE PANEL'S OWN EQUIP, AND A FOURTH REFUSED.
	_new_run()
	var w: Dictionary = _run.party[0]
	var six := _six("warrior")
	for k in range(1, six.size()):
		var r: Dictionary = Runes.build(String(six[k]))
		r["equipped"] = false
		_run.hold_rune(w, r)
	ok(_run.engines_worn(w) == 1 and (w.get("engines", []) as Array).size() == six.size(),
		"§2a: the Warrior should hold every core rune of his class, one slotted (%d slotted of %d)" % [
			_run.engines_worn(w), (w.get("engines", []) as Array).size()])
	var mp := await _to_map()
	# BATCH LJ §2 — ONE CLICK: the held core rune's tile is bound to `_toggle_engine` and says it wears it.
	for k2 in 2:
		var ov: Node = await _open_panel(mp, 0)
		var hi := _row_index(_run.engine_rows(w), false)
		var eq: Button = _bound_tile(ov, "_toggle_engine", [0, hi, ov])
		ok(eq != null and String(eq.tooltip_text).ends_with("\n\nClick to wear it."),
			"§2a: core rune %d drew no tile that wears it (`Click to wear it.`) with a slot free" % (k2 + 2))
		if eq != null:
			eq.emit_signal("pressed")
		await Gate.frames(self, 2)
		mp = current_scene
	ok(_run.engines_worn(w) == 3, "§2a: two Equips on the panel left %d core runes slotted, not 3" % _run.engines_worn(w))
	var ov4: Node = await _open_panel(mp, 0)
	var h4 := _row_index(_run.engine_rows(w), false)
	var sw: Button = _bound_tile(ov4, "_open_swap_chooser", [0, "engines", h4, ov4])
	ok(String(_run.engine_toggle_refusal(w, h4)) == FULL and not _run.toggle_engine(w, h4),
		"§2a: a fourth core rune was not refused with '%s' (%s)" % [FULL, _run.engine_toggle_refusal(w, h4)])
	ok(sw != null and String(sw.tooltip_text).contains("\n\n" + FULL),
		"§2a: with every core slot full, a held core rune drew no tile that asks the swap, saying so")
	ok(ov4 != null and _head(_sequence(ov4), "CORE RUNES — ") == "CORE RUNES — 3 of 3 slots",
		"§2a: the panel's core head reads '%s'" % (_head(_sequence(ov4), "CORE RUNES — ") if ov4 != null else "<none>"))
	# (b) THE SAVE: two slotted, written by the run's own door, opens with three slots.
	var keep_path: String = _run.save_path
	_run.save_path = SCRATCH_SAVE
	_remove(SCRATCH_SAVE)
	_new_run()
	_run.party[0]["engines"] = _built(six, 2)
	_run.save_run()
	var d: Dictionary = {}
	if FileAccess.file_exists(SCRATCH_SAVE):
		var fr := FileAccess.open(SCRATCH_SAVE, FileAccess.READ)
		var v: Variant = fr.get_var(true)
		if v is Dictionary:
			d = v
	ok(not d.is_empty(), "§2b: the run's own save door wrote nothing to the scratch save")
	var keys_seen: Array = []
	_keys_deep(d, keys_seen)
	var slotty: Array = keys_seen.filter(func(k): return String(k).to_lower().contains("slot") \
		and (String(k).to_lower().contains("engine") or String(k).to_lower().contains("core")))
	ok(slotty.is_empty(), "§2b: the save carries a core-slot count %s — a slot count in a save owes a version" % [slotty])
	# `new_run` clears the save, so the run is emptied by hand and read back (`check_hr` §1e's shape).
	_run.party = []
	var loaded: bool = _run.load_run()
	var w2: Dictionary = _run.party[0] if loaded else {}
	ok(loaded and _run.engines_worn(w2) == 2 and (w2.get("engines", []) as Array).size() == six.size(),
		"§2b: the save did not open with two of his core runes slotted (loaded %s)" % loaded)
	if loaded:
		var mp2 := await _to_map()
		var ovs: Node = await _open_panel(mp2, 0)
		var seq := _sequence(ovs)
		ok(_head(seq, "CORE RUNES — ") == "CORE RUNES — 2 of 3 slots" and _section(seq, "CORE RUNES — ").count(EMPTY_SLOT) == 1,
			"§2b: the loaded save's panel reads '%s' with %d empty core slots — three slots, the third empty" % [
				_head(seq, "CORE RUNES — "), _section(seq, "CORE RUNES — ").count(EMPTY_SLOT)])
		var hs := _row_index(_run.engine_rows(w2), false)
		var eqs: Button = _bound_tile(ovs, "_toggle_engine", [0, hs, ovs])
		ok(eqs != null and String(eqs.tooltip_text).ends_with("\n\nClick to wear it."),
			"§2b: the loaded save's third slot takes no core rune (no held tile wears one)")
		if eqs != null:
			eqs.emit_signal("pressed")
			await Gate.frames(self, 2)
		ok(_run.engines_worn(w2) == 3, "§2b: the third slot of a loaded save did not fill (%d)" % _run.engines_worn(w2))
	_run.save_path = keep_path
	_remove(SCRATCH_SAVE)
	await _s2c_the_swap_mid_run()
	_s2d_the_event_door()


func _keys_deep(v: Variant, out: Array) -> void:
	if v is Dictionary:
		for k in (v as Dictionary):
			out.append(k)
			_keys_deep((v as Dictionary)[k], out)
	elif v is Array:
		for e in (v as Array):
			_keys_deep(e, out)


# (c) A SWAP MID-RUN — one flag on the map, the engine and its card at the spawn.
func _s2c_the_swap_mid_run() -> void:
	_new_run()
	var w: Dictionary = _run.party[0]
	var bz := Runes.engine_rune_id("bloodrage")
	var st := Runes.engine_rune_id("seasoned")
	var awake_pick := "the Warrior was awakened on %s, the first of Classes.class_engines(\"warrior\") as _new_run seats it; this arm names `%s` and `%s` by hand" % [
		str(_run.held_engines(w)), bz, st]
	ok(_run.held_engines(w) == ["bloodrage"], ("§2c: the Warrior was not awakened on the Berserker's rune (%s)" % [_run.held_engines(w)]) + " — %s" % awake_pick)
	var held_st: Dictionary = Runes.build(st)
	held_st["equipped"] = false
	_run.hold_rune(w, held_st)
	var mp := await _to_map()
	var before: Dictionary = w.duplicate(true)
	var ov: Node = await _open_panel(mp, 0)
	var si := _row_of(_run.engine_rows(w), st)
	var eq: Button = _bound_tile(ov, "_toggle_engine", [0, si, ov])
	ok(eq != null and String(eq.tooltip_text).ends_with("\n\nClick to wear it."),
		"§2c: the Stances' rune drew no tile that wears it" + " — %s" % awake_pick)
	if eq != null:
		eq.emit_signal("pressed")
		await Gate.frames(self, 2)
	# SLOT TIME WRITES ONE FLAG: put it back by hand and the member is what it was.
	var after: Dictionary = w.duplicate(true)
	var changed := false
	for r in after.get("engines", []):
		if String((r as Dictionary).get("id", "")) == st:
			changed = bool((r as Dictionary).get("equipped", false))
			(r as Dictionary)["equipped"] = false
	ok(changed and after == before, "§2c: slotting a core rune on the map wrote more than its own `equipped` flag" + " — %s" % awake_pick)
	# THE SPAWN READS IT — the run's own battle.
	Gate.enter_battle(self, {"type": "fight", "theme": "Warband", "enemies": ["raider", "raider", "archer"]})
	await Gate.frames(self, 90)
	var b: Node = current_scene
	var wu := _hero(b, "warrior") if Gate.scene_name(self) == "Battle" else null
	ok(wu != null and wu.has_engine("seasoned") and wu.has_engine("bloodrage")
			and _ability(wu, "Guard Change") != null and _ability(wu, "Bloodlust") != null,
		"§2c: the next fight did not seat both slotted engines and both enablers" + " — %s" % awake_pick)
	# UNSLOT ONE, AND THE NEXT FIGHT LACKS IT.
	mp = await _to_map()
	var ov2: Node = await _open_panel(mp, 0)
	var bi := _row_of(_run.engine_rows(w), bz)
	var un: Button = _bound_tile(ov2, "_toggle_engine", [0, bi, ov2])
	ok(un != null and String(un.tooltip_text).ends_with("\n\nClick to take it off."),
		"§2c: the Berserker's slotted rune drew no tile that takes it off" + " — %s" % awake_pick)
	if un != null:
		un.emit_signal("pressed")
		await Gate.frames(self, 2)
	Gate.enter_battle(self, {"type": "fight", "theme": "Warband", "enemies": ["raider", "raider", "archer"]})
	await Gate.frames(self, 90)
	var wu2 := _hero(current_scene, "warrior") if Gate.scene_name(self) == "Battle" else null
	ok(wu2 != null and wu2.has_engine("seasoned") and not wu2.has_engine("bloodrage")
			and _ability(wu2, "Guard Change") != null and _ability(wu2, "Bloodlust") == null,
		"§2c: the fight after the unslot still seats the Berserker's engine or its card" + " — %s" % awake_pick)
	print("  a swap mid-run: slotted on the map (one flag), seated at the spawn; unslotted, gone from the next")
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)


# (d) HL §1a's DOOR AT THE EVENT VERB.
func _s2d_the_event_door() -> void:
	_new_run()
	var w: Dictionary = _run.party[0]
	var core := Runes.engine_rune_id(String(Classes.class_engines("warrior")[1]))
	_park_all_but([core])
	var line: String = Events.apply(_run, {"effect": "rune_grant", "amount": 1})
	_run.pending_rune_drops = []
	var got: Dictionary = {}
	for r in w.get("engines", []):
		if String((r as Dictionary).get("id", "")) == core:
			got = r
	ok(not got.is_empty(), "§2d: the event's grant did not hand the Warrior the core rune left to it ('%s')" % line)
	ok(not got.is_empty() and not bool(got.get("equipped", true)) and _run.engines_worn(w) == 1,
		"§2d: the event slotted the core rune it handed over — one choice handing over two things")
	ok(line.contains("held, not worn"), "§2d: the event's line does not say the core rune is held: '%s'" % line)
	# THE POSITIVE ARM: an ordinary rune the verb hands over with a slot free is still worn.
	# BATCH IL — THE RUNE IS ONE THE VERB CAN HAND OVER. The longest by its shown words was Whetstone until IL gave
	# Blood Debt words with no token in them (the payer named), and Blood Debt asks for Blood Price, which a fresh run's
	# Warrior does not hold — so the arm parked everything but a rune no door could give, and read *nothing answers*.
	# The arm is about the verb wearing what it hands over, so it takes the longest one the Warrior can be offered.
	_new_run()
	var w2: Dictionary = _run.party[0]
	var can_now := _offerable_now()
	var ords: Array = _ordinary("warrior").filter(func(id): return can_now.has(String(id)))
	var ord: String = String(ords[0]) if not ords.is_empty() else ""
	_park_all_but([ord])
	var line2: String = Events.apply(_run, {"effect": "rune_grant", "amount": 1})
	_run.pending_rune_drops = []
	var worn2 := false
	for r2 in w2.get("runes", []):
		if String((r2 as Dictionary).get("id", "")) == ord and bool((r2 as Dictionary).get("equipped", false)):
			worn2 = true
	ok(worn2 and not line2.contains("held, not worn"),
		"§2d: an ordinary rune (%s) the event handed over with a slot free was not worn ('%s')" % [ord if ord != "" else "none offerable", line2])
	print("  the event door: a core rune held ('%s'); an ordinary one worn ('%s')" % [line, line2])


# ── §3 — THE HERO'S PANEL IN THREE SECTIONS ────────────────────────────────

func _s3_the_panel() -> void:
	print("\n§3 — the hero's panel: CORE RUNES, RUNES, HELD, NOT WORN, each clear of the next, no state on a row")
	# (a) A HERO HOLDING NOTHING.
	_new_run()
	var hn: Dictionary = _run.party[3]
	hn["engines"] = []
	hn["runes"] = []
	var mp := await _to_map()
	var ov: Node = await _open_panel(mp, 3)
	var seq := _sequence(ov)
	# BATCH LJ §2 — the Runes tab: every slot drawn (the first empty core slot carries HN's line, the rest `— empty —`),
	# each head's hint beside it, and the held section's empty line.
	var want_bare := ["CORE RUNES — 0 of %d slots" % int(_run.ENGINE_SLOTS), "Click a worn rune to take it off.",
		HN_LINE, EMPTY_SLOT, EMPTY_SLOT,
		"RUNES — 0 of %d slots" % int(_run.rune_slots()), EMPTY_SLOT, EMPTY_SLOT, EMPTY_SLOT,
		"HELD, NOT WORN — 0 of %d" % int(_run.HERO_HOLD_CAP),
		"Click one to wear it. A rune taken off stays with the hero; Drop lets one go for good.",
		"Nothing held. A rune drops after every normal fight, and the Peddler sells them."]
	ok(seq == want_bare, "§3a: a hero holding nothing draws %s" % [seq])
	var why := _illegible(ov)
	ok(why == "", "§3a: a label of the bare panel is not legible — %s" % why)
	ok(_close_outside_scroller(ov), "§3a: the bare panel's Close is inside the scroller, where text can carry it off")
	ok(_close_on_screen(ov), "§3a: the bare panel's Close is not wholly on the 1536 x 864 screen")
	# (b) EVERY KIND, EACH IN ITS SECTION, NO STATE ON A ROW.
	_new_run()
	var m: Dictionary = _run.party[1]
	var six := _six("mage")
	var ords := _ordinary("mage")
	m["engines"] = _built(six.slice(0, 4), 2)
	m["runes"] = _built(ords.slice(0, 4), 2)
	mp = await _to_map()
	ov = await _open_panel(mp, 1)
	seq = _sequence(ov)
	var core_n: Array = _names(m["engines"]).slice(0, 2)
	var worn_n: Array = _names(m["runes"]).slice(0, 2)
	var held_n: Array = _names(m["engines"]).slice(2, 4) + _names(m["runes"]).slice(2, 4)
	ok(_section_rows(seq, "CORE RUNES — ") == core_n, "§3b: CORE RUNES holds %s, not the slotted %s" % [_section_rows(seq, "CORE RUNES — "), core_n])
	ok(_section_rows(seq, "RUNES — ") == worn_n, "§3b: RUNES holds %s, not the worn %s" % [_section_rows(seq, "RUNES — "), worn_n])
	ok(_section_rows(seq, "HELD, NOT WORN — ") == held_n,
		"§3b: HELD, NOT WORN holds %s, not %s (core runes first)" % [_section_rows(seq, "HELD, NOT WORN — "), held_n])
	var heads: Array = []
	for e in seq:
		if _is_head(String(e)):
			heads.append(String(e).get_slice(" — ", 0))
	var apart := _sections_apart(ov)
	ok(heads == ["CORE RUNES", "RUNES", "HELD, NOT WORN"] and apart == "",
		"§3b: the sections read %s — the designer's order, each clear of the next head (%s)" % [heads, apart])
	ok(_section(seq, "CORE RUNES — ").count(EMPTY_SLOT) == int(_run.ENGINE_SLOTS) - 2,
		"§3b: two slotted of three drew %d empty core slots" % _section(seq, "CORE RUNES — ").count(EMPTY_SLOT))
	var marked: Array = seq.filter(func(e): return String(e).begins_with("row:") and (String(e).substr(4).begins_with("✦")
		or String(e).ends_with("(held)")))
	ok(marked.is_empty(), "§3b: a row prints its state beside the section that says it: %s" % [marked])
	ok(not Gate.has_text(ov, "HELD, NOT WORN: "), "§3b: HR's count line stands beside the section that counts — two counts of one thing")
	ok(_head(seq, "HELD, NOT WORN — ") == "HELD, NOT WORN — %d of %d" % [_run.held_count(m), int(_run.HERO_HOLD_CAP)],
		"§3b: the held section's head reads '%s'" % _head(seq, "HELD, NOT WORN — "))
	# (c) A RUNE MOVED BETWEEN SECTIONS — wear, take off, swap: ONE CLICK on its tile (LJ §2) — AND THE PANEL RE-READ EACH TIME.
	var o3 := String(m["runes"][2]["name"])
	var i3 := _row_of(_run.rune_rows(m), String(m["runes"][2]["id"]))
	var eq: Button = _bound_tile(ov, "_toggle_rune", [1, i3, ov])
	ok(eq != null and String(eq.tooltip_text).ends_with("\n\nClick to wear it."), "§3c: the held %s drew no tile that wears it" % o3)
	if eq != null:
		eq.emit_signal("pressed")
		await Gate.frames(self, 2)
	ov = Gate.overlay(current_scene, 60)
	seq = _sequence(ov)
	ok(_section_rows(seq, "RUNES — ").has(o3) and not _section_rows(seq, "HELD, NOT WORN — ").has(o3)
			and _head(seq, "RUNES — ") == "RUNES — 3 of 3 slots",
		"§3c: after the click the re-read panel does not show %s under RUNES (%s)" % [o3, seq])
	var c1 := String(m["engines"][0]["name"])
	var ci := _row_of(_run.engine_rows(m), String(m["engines"][0]["id"]))
	var un: Button = _bound_tile(ov, "_toggle_engine", [1, ci, ov])
	ok(un != null and String(un.tooltip_text).ends_with("\n\nClick to take it off."), "§3c: the slotted %s drew no tile that takes it off" % c1)
	if un != null:
		un.emit_signal("pressed")
		await Gate.frames(self, 2)
	ov = Gate.overlay(current_scene, 60)
	seq = _sequence(ov)
	ok(_section_rows(seq, "HELD, NOT WORN — ").has(c1) and not _section_rows(seq, "CORE RUNES — ").has(c1)
			and _section(seq, "CORE RUNES — ").count(EMPTY_SLOT) == 2,
		"§3c: after the click the re-read panel does not show %s under HELD, NOT WORN with two empty slots" % c1)
	var o4 := String(m["runes"][3]["name"])
	var i4 := _row_of(_run.rune_rows(m), String(m["runes"][3]["id"]))
	var swb: Button = _bound_tile(ov, "_open_swap_chooser", [1, "runes", i4, ov])
	ok(swb != null and String(swb.tooltip_text).contains("\n\nEvery rune slot is filled."),
		"§3c: with every rune slot full the held %s drew no tile that asks the swap" % o4)
	var out_n := String(m["runes"][0]["name"])
	if swb != null:
		swb.emit_signal("pressed")
		await Gate.frames(self, 1)
		var ch: Node = Gate.overlay(current_scene, 80)
		var took := Gate.press(ch, [out_n]) if ch != null else ""
		ok(took != "", "§3c: the swap chooser offered no %s to swap out" % out_n)
		await Gate.frames(self, 2)
	ov = Gate.overlay(current_scene, 60)
	seq = _sequence(ov)
	ok(_section_rows(seq, "RUNES — ").has(o4) and _section_rows(seq, "HELD, NOT WORN — ").has(out_n)
			and not _section_rows(seq, "RUNES — ").has(out_n) and _head(seq, "RUNES — ") == "RUNES — 3 of 3 slots",
		"§3c: after the swap the re-read panel does not show %s worn and %s held" % [o4, out_n])
	# (d) MORE THAN FIT — THE HOLDING CAP: three slotted, three held core runes, three worn, five held.
	_new_run()
	var cm: Dictionary = _run.party[1]
	cm["engines"] = _built(six, 3)
	cm["runes"] = _built(ords.slice(0, 8), 3)
	# BATCH IN §4 — THE PICK, NAMED IN EVERY LINE BELOW (IM §0.8): the eight ordinary runes this arm ranked
	# longest by their shown words, with the length the eighth won its place by, and the six core runes.
	var cap_pick := "the Mage's eight longest shown ordinary runes (%d to %d characters: %s) beside his six core runes" % [
		Runes.shown_desc(Runes.build(String(ords[mini(7, ords.size() - 1)]))).length(),
		Runes.shown_desc(Runes.build(String(ords[0]))).length(), ", ".join(PackedStringArray(_names(cm["runes"])))]
	ok(_run.held_count(cm) == int(_run.HERO_HOLD_CAP), "§3d: the Mage holds %d unworn, not the cap — %s" % [_run.held_count(cm), cap_pick])
	mp = await _to_map()
	ov = await _open_panel(mp, 1)
	seq = _sequence(ov)
	var rows_n: int = seq.filter(func(e): return String(e).begins_with("row:")).size()
	ok(rows_n == 14, "§3d: the panel at the holding cap drew %d rune rows, not 14 — %s" % [rows_n, cap_pick])
	# BATCH LJ §2 — THE TAB DOES NOT SCROLL (it pages the held, eight a page), so every tile it draws is on the screen.
	var off: Array = []
	var stack_d: Array = [ov] if ov != null else []
	while not stack_d.is_empty():
		var nd: Node = stack_d.pop_back()
		if nd is Control and (nd as Control).has_meta("hero_tile"):
			if not Rect2(0, 0, 1536, 864).encloses((nd as Control).get_global_rect()):
				off.append(String((nd as Control).get_meta("hero_tile")))
			continue
		for kd in nd.get_children():
			stack_d.append(kd)
	ok(off.is_empty() and _scroller(ov) == null,
		"§3d: at the holding cap the Runes tab scrolls, or draws a tile off the screen %s — %s" % [off, cap_pick])
	ok(_close_outside_scroller(ov), "§3d: at the holding cap Close is inside the scroller — GT §1's pin — %s" % cap_pick)
	ok(_close_on_screen(ov), "§3d: at the holding cap Close is not wholly on the screen — %s" % cap_pick)
	print("    [record] at the holding cap the Runes tab draws %d runes as tiles, every one on the screen — %s; it pages the held eight at a time and does not scroll (HU §1)" % [
		rows_n, cap_pick])
	# (e) THE CREST'S BAG IS UNTOUCHED, AND (f) THE NAMEPLATE'S MARKER SURVIVES — a LABEL on his card since LJ §3.
	_run.bag_rune(Runes.build("tithe"))
	mp = await _to_map()
	var mk: Label = null
	var stack_f: Array = [mp]
	while not stack_f.is_empty():
		var nf: Node = stack_f.pop_back()
		if nf is Label and (nf as Label).has_meta("held_marker") and int((nf as Label).get_meta("hero_card", -1)) == 1 \
				and int((nf as Label).get_meta("held_marker")) == _run.held_count(cm):
			mk = nf
		for kf in nf.get_children():
			stack_f.append(kf)
	ok(mk != null and String(mk.text) == "✦ %d held, not worn" % _run.held_count(cm),
		"§3f: the Mage's card does not carry `✦ %d held, not worn`" % _run.held_count(cm))
	mp.call("_open_bag_panel")
	await Gate.frames(self, 2)
	var bp: Node = Gate.overlay(current_scene, 60)
	ok(bp != null and Gate.has_text(bp, "THE CREST — ") and Gate.has_text(bp, "Tithe"),
		"§3e: the crest's bag does not list the crest's rune under THE CREST")
	ok(bp != null and not Gate.has_text(bp, "CORE — ") and not Gate.has_text(bp, "CORE RUNES — ") and not Gate.has_text(bp, "WORN — ")
			and not Gate.has_text(bp, "HELD, NOT WORN"),
		"§3e: the crest's bag drew a hero's section head")
	if bp != null:
		bp.queue_free()
	mp.set("_bag_panel_open", false)
	await Gate.frames(self, 1)
	# (g) THE KIT PREVIEW — BATCH LJ §2: FROM A DRAFT IT IS THE HERO WINDOW, READ-ONLY (CLAUDE.md's amended HZ bullet):
	# the same three sections on its Runes tab, and nothing pressable but its tabs and Close.
	var kw: Control = mp.call("_open_kit_preview", 1)
	var opened := kw != null and kw.z_index == 90 and int(kw.get_meta("hero_window_ro", -1)) == 1
	await Gate.frames(self, 2)
	var rtab: Button = null
	var kbtn: Array = []
	if kw != null:
		Gate.buttons(kw, kbtn, false)
	for kb in kbtn:
		if String((kb as Button).get_meta("hero_tab", "")) == "runes":
			rtab = kb
	if rtab != null:
		rtab.emit_signal("pressed")
		await Gate.frames(self, 2)
	var kr: Control = _ro_window(mp, 1)
	var kseq := _sequence(kr)
	var kheads: Array = kseq.filter(func(e): return _is_head(String(e))).map(func(e): return String(e).get_slice(" — ", 0))
	var presses: Array = []
	var kb2: Array = []
	if kr != null:
		Gate.buttons(kr, kb2, false)
	for b2 in kb2:
		if not (b2 as Button).has_meta("hero_tab") and not (b2 as Button).has_meta("hero_close"):
			presses.append(String((b2 as Button).text))
	ok(opened and kr != null and kr.z_index == 90 and kheads == ["CORE RUNES", "RUNES", "HELD, NOT WORN"]
			and _section_rows(kseq, "CORE RUNES — ") == _names(cm["engines"]).slice(0, 3) and presses.is_empty(),
		"§3g: from a draft the kit preview is not the hero window read-only (opened %s) — its sections %s, its pressable %s, CORE RUNES %s" % [
			opened, kheads, presses, _section_rows(kseq, "CORE RUNES — ")])
	if kr != null:
		kr.queue_free()
	await Gate.frames(self, 1)
	# AND THE PEDDLER's PREVIEW STAYS FLAT, WITH ITS STATE COLUMN (`scripts/kit_preview.gd`, opened as the shop opens it).
	var kp: Control = load("res://scripts/kit_preview.gd").new()
	kp.call("setup", 1, false)
	mp.add_child(kp)
	await Gate.frames(self, 2)
	var kt := "\n".join(PackedStringArray(Gate.texts(kp)))
	ok(kt.contains("RUNES") and kt.contains("CORE     ") and kt.contains("WORN     ") and kt.contains("held     ")
			and not kt.contains("CORE — ") and not kt.contains("CORE RUNES — ") and not kt.contains("HELD, NOT WORN"),
		"§3g: the Peddler's kit preview is not one flat list with its state column")
	kp.queue_free()
	await Gate.frames(self, 1)


# The read-only window open for hero `idx` (`hero_window_ro`), or null.
func _ro_window(mp: Node, idx: int) -> Control:
	var found: Control = null
	for c in mp.get_children():
		if c is Control and not c.is_queued_for_deletion() and (c as Control).has_meta("hero_window_ro") \
				and int((c as Control).get_meta("hero_window_ro")) == idx:
			found = c
	return found


# The first label of the panel's list that a player could not read, and why — "" when every one can.
# BATCH LJ §2 — every label of the Runes tab (it has no scroller); its text lines read where they are drawn, at no less
# than the size the window draws its hints and its tiles' text at (11, the text standard's card size — the panel drew
# 12 and up until LJ; see the report).
const LEGIBLE_FLOOR := 11


func _illegible(ov: Node) -> String:
	if ov == null:
		return "no panel"
	var stack: Array = Array(ov.get_children())
	var n_read := 0
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for k in n.get_children():
			stack.append(k)
		if not (n is Label):
			continue
		var l := n as Label
		var r := l.get_global_rect()
		r.size.y = minf(r.size.y, l.get_minimum_size().y)
		n_read += 1
		if String(l.text).strip_edges() == "":
			return "an empty label"
		if not l.is_visible_in_tree():
			return "'%s' is hidden" % l.text
		if l.get_theme_font_size("font_size") < LEGIBLE_FLOOR:
			return "'%s' is under %d points" % [l.text, LEGIBLE_FLOOR]
		if r.position.x < 0.0 or r.end.x > 1536.0 or r.position.y < 0.0 or r.end.y > 864.0:
			return "'%s' is off the screen (%s)" % [l.text, str(r)]
	return "" if n_read > 0 else "no label read"


func _close(ov: Node) -> Button:
	if ov == null:
		return null
	var btns: Array = []
	Gate.buttons(ov, btns)
	for b in btns:
		# BATCH LJ — the window's Close carries `hero_close`; found by it, never by its word.
		if (b as Button).has_meta("hero_close"):
			return b
	return null


func _close_outside_scroller(ov: Node) -> bool:
	var b := _close(ov)
	var n: Node = b
	while n != null and n != ov:
		if n is ScrollContainer:
			return false
		n = n.get_parent()
	return b != null


func _close_on_screen(ov: Node) -> bool:
	var b := _close(ov)
	if b == null:
		return false
	var r := b.get_global_rect()
	return r.position.y >= 0.0 and r.end.y <= 864.0 and r.position.x >= 0.0 and r.end.x <= 1536.0


# ── §4 — THE PLAYER'S WORD IS CORE ─────────────────────────────────────────

func _s4_the_word() -> void:
	print("\n§4 — the Runes tab, the draft's preview and the Peddler's say CORE; the sheet carries no rune state at all (IH §3)")
	_new_run()
	_run.hero_screen_idx = 0
	change_scene_to_file("res://scenes/party.tscn")
	await Gate.frames(self, 6)
	var sheet: Node = current_scene
	var core_state := 0
	var engine_word := 0
	for t in Gate.texts(sheet):
		if String(t) == "CORE":
			core_state += 1
		if String(t) == "ENGINE" or String(t).begins_with("ENGINE "):
			engine_word += 1
	# BATCH IH §3 — THE SHEET's RUNE BLOCK LEFT IT, state column and all: the negative half here, the
	# word's positive halves on the rune panel (CORE heads the core runes) and the kit preview below.
	ok(core_state == 0 and engine_word == 0,
		"§4: the sheet reads CORE %d time(s) and ENGINE %d — it carries no rune state since IH §3" % [core_state, engine_word])
	var mp := await _to_map()
	mp.call("_open_rune_panel", 0)
	await Gate.frames(self, 2)
	var rp: Node = Gate.overlay(mp, 60)
	var rpt: Array = Gate.texts(rp) if rp != null else []
	# BATCH LJ §2 — the Runes tab heads its core runes `CORE RUNES — n of 3 slots`: the word CORE, once, still no ENGINE.
	ok(rpt.filter(func(t): return String(t).begins_with("CORE RUNES — ")).size() == 1
			and not rpt.any(func(t): return String(t).contains("ENGINE")),
		"§4: the rune panel does not head its core runes CORE, once, with no ENGINE: %s" % [rpt.slice(0, 6)])
	if rp != null:
		rp.queue_free()
	mp.set("_rune_panel_for", -1)
	mp.set("_loadout_panel_for", -1)
	await Gate.frames(self, 1)
	var nm := String((_run.party[0]["engines"][0] as Dictionary).get("name", ""))
	# BATCH LJ §2 — TWO PREVIEWS NOW, AND THE WORD IS ASKED OF BOTH: from a draft the preview is the hero window
	# read-only, whose Runes tab holds his core rune under CORE RUNES; the Peddler's (`scripts/kit_preview.gd`) is
	# still the flat list whose state column reads `CORE     name`.
	var kw: Control = mp.call("_open_kit_preview", 0)
	await Gate.frames(self, 2)
	var rtab: Button = null
	var kb: Array = []
	if kw != null:
		Gate.buttons(kw, kb, false)
	for b in kb:
		if String((b as Button).get_meta("hero_tab", "")) == "runes":
			rtab = b
	if rtab != null:
		rtab.emit_signal("pressed")
		await Gate.frames(self, 2)
	var kr: Control = _ro_window(mp, 0)
	var kseq := _sequence(kr)
	ok(_section_rows(kseq, "CORE RUNES — ").has(nm) and not kseq.any(func(e): return String(e).contains("ENGINE")),
		"§4: the draft's kit preview does not hold %s under CORE RUNES, or says ENGINE: %s" % [nm, kseq.slice(0, 4)])
	if kr != null:
		kr.queue_free()
	await Gate.frames(self, 1)
	var kp: Control = load("res://scripts/kit_preview.gd").new()
	kp.call("setup", 0, false)
	mp.add_child(kp)
	await Gate.frames(self, 2)
	var kt := "\n".join(PackedStringArray(Gate.texts(kp)))
	ok(kt.contains("CORE     %s" % nm), "§4: the kit preview's row does not read 'CORE     %s'" % nm)
	ok(not kt.contains("ENGINE"), "§4: the kit preview still says ENGINE")
	kp.queue_free()
	await Gate.frames(self, 1)


# ── §5 — ONE STALE CLAIM, POINTED AT ITS INSTRUMENT ─────────────────────────

func _s5_the_claim() -> void:
	print("\n§5 — the shared-walk sentence points at its instrument and carries no number")
	var doc := preload("res://battle_source.gd").get_file_as_string("res://docs/instrument-rules.md")
	var at := doc.find("- **ANCHOR ON THE CLAUSE LINE AND SEARCH BACKWARD FOR THE WALK.**")
	var para := doc.substr(at, 900) if at >= 0 else ""
	var walk := "heroes.filter(func(he): return not he.dead and not he.is_companion)"
	ok(at >= 0 and para.contains(walk), "§5: the instrument rules lost the sentence about the shared walk")
	var cut := para.substr(0, para.find("Bulwark")) if para.contains("Bulwark") else para
	ok(cut.contains("`check_dm` §1") and cut.contains("live count"),
		"§5: the shared-walk sentence does not point at `check_dm` §1's live count")
	var re := RegEx.new()
	re.compile("(?i)\\b(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|[0-9]+) sites\\b")
	ok(re.search(cut) == null, "§5: the shared-walk sentence states a count of sites again: %s" % (re.search(cut).get_string() if re.search(cut) != null else ""))
	# THE CLAIM'S SUBJECT STILL STANDS: the walk is spelled at more than one site.
	var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	ok(src.count(walk) > 1, "§5: the walk is spelled at %d site(s) — the hazard the sentence warns of is gone" % src.count(walk))
	print("  the walk is spelled at %d sites of `battle.gd` (check_dm §1 prints it every battery)" % src.count(walk))


# ── §6 — THE MAP CARD SAYS WHAT HE WEARS, INSIDE THE CARD (the core line until IH §2) ─────

func _s6_the_card_line() -> void:
	print("\n§6 — three core runes: counted on the card's Loadout hover, inside the card, on its window's Runes tab, and named there")
	_new_run()
	var hi := 3
	var titles: Array = Classes.class_engines("hunter").map(func(p): return Classes.engine_title(String(p)))
	var font: Font = ThemeDB.fallback_font
	var best := []
	var best_w := 0.0
	for a in titles.size():
		for b in range(a + 1, titles.size()):
			for c in range(b + 1, titles.size()):
				var t := "core runes: %s + %s + %s — click the card for the sheet" % [titles[a], titles[b], titles[c]]
				var wd := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
				if wd > best_w:
					best_w = wd
					best = [a, b, c]
	var six := _six("hunter")
	# BATCH IN §4 — THE PICK, NAMED IN EVERY LINE BELOW (IM §0.8): the three titles this arm ranked widest, and
	# the width they won by.
	var widest := "the widest three core-rune titles, %s (%.0f px)" % [
		" + ".join(PackedStringArray(best.map(func(i): return String(titles[i])))), best_w]
	var eng: Array = []
	for k in six.size():
		if best.has(k):
			eng.append(_rune(String(six[k])))
	_run.party[hi]["engines"] = eng
	var mp := await _to_map()
	# BATCH IH §2 — THE LINE IS GONE (the designer's), so the question IA asked of it — does the card
	# say what he wears, inside the card — is asked of the button that took its room: the widest set
	# of three core runes, counted on the Runes button inside its card and named on the panel it opens.
	# BATCH LJ §3 — THE RUNES BUTTON IS GONE TOO: the card's door to the window is Loadout, whose hover counts what he wears, and the
	# window it opens titles its Runes tab `Runes  x / y` and names the three on it. Found by meta and binding.
	var line: Label = null
	var btn: Button = null
	var stack: Array = [mp]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Label and String((n as Label).text).begins_with("core runes:"):
			line = n
		if n is Button and (n as Button).has_meta("loadout_button") and int((n as Button).get_meta("loadout_button")) == hi \
				and Gate.bound_args(n, "_open_loadout_panel") == [hi]:
			btn = n
		for k2 in n.get_children():
			stack.append(k2)
	ok(line == null, "§6: a card still draws the core-rune line: '%s' — %s" % [line.text if line != null else "", widest])
	var wears := "wears 3 of %d core runes and 0 of %d runes" % [int(_run.ENGINE_SLOTS), int(_run.rune_slots())]
	ok(btn != null and String(btn.tooltip_text).contains(wears),
		"§6: the Hunter's card does not count three slotted core runes on its Loadout hover ('%s', want `%s`) — %s" % [
			btn.tooltip_text if btn != null else "none", wears, widest])
	if btn == null:
		return
	var card := Rect2(Vector2(20.0, 101.0 + hi * 186.0), Vector2(340.0, 152.0))
	var r := btn.get_global_rect()
	ok(card.encloses(r) and btn.get_combined_minimum_size().x <= r.size.x + 0.5,
		"§6: the Loadout button runs out of its card or its face out of the button (%s in %s, needs %.0f px) — %s" % [
			str(r), str(card), btn.get_combined_minimum_size().x, widest])
	btn.emit_signal("pressed")
	await Gate.frames(self, 2)
	var tab: Button = null
	var tbs: Array = []
	var w0: Node = Gate.overlay(mp, 60)
	if w0 != null:
		Gate.buttons(w0, tbs, false)
	for tb in tbs:
		if String((tb as Button).get_meta("hero_tab", "")) == "runes":
			tab = tb
	var want_tab := "Runes  3 / %d" % (int(_run.ENGINE_SLOTS) + int(_run.rune_slots()))
	ok(tab != null and String(tab.text) == want_tab,
		"§6: the window the Loadout button opens titles its Runes tab '%s' — want `%s` — %s" % [
			tab.text if tab != null else "none", want_tab, widest])
	var tab_face := String(tab.text) if tab != null else "none"
	if tab != null:
		tab.emit_signal("pressed")
		await Gate.frames(self, 2)
	var rp: Node = Gate.overlay(mp, 60)
	var core_rows: Array = _section_rows(_sequence(rp), "CORE RUNES — ")
	var named := 0
	for k3 in best:
		if core_rows.has(String(Runes.config(String(six[k3])).get("name", "?"))):
			named += 1
	ok(named == 3, "§6: the panel the button opens names %d of the three core runes — %s" % [named, widest])
	print("  the widest three (%.0f px as the old line) are counted on Loadout's hover (`%s`), its window's tab (%s), and named on its Runes tab" % [
		best_w, wears, tab_face])
	_close_hw(mp)
	await Gate.frames(self, 1)


func _close_hw(mp: Node) -> void:
	for c in mp.get_children():
		if c is Control and [60, 80, 90].has((c as Control).z_index) and not c.is_queued_for_deletion():
			c.queue_free()
	mp.set("_rune_panel_for", -1)
	mp.set("_loadout_panel_for", -1)


# ── §9 — THE PLAYER'S FILES ────────────────────────────────────────────────
func _s9_the_players_files() -> void:
	print("\n§9 — the player's files are as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var bytes: PackedByteArray = _player[p][1]
		if had:
			ok(FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p) == bytes, "§9: %s was rewritten" % p)
		else:
			ok(not FileAccess.file_exists(p), "§9: %s was created" % p)
