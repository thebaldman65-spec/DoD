# BATCH IB — THE DRAFT APPEARS, AND EACH HERO DRAFTS ALONE.
#
#   §1  A WAITING PICK APPEARS AT THE MAP, on the real map screen, the party arriving:
#       a  WHAT COUNTS IS AN UNMADE PICK, NEVER AN UNEQUIPPED HOLDING — four heroes each
#          holding runes unworn and owing nothing: the arrival opens nothing, and the
#          nameplate's ✦ N is drawn; a pick owed beside the same holding opens.
#       b  every kind opens on arrival as its own section of the hero's screen — a draft and the
#          zone boss's ability in ABILITIES, an upgrade in UPGRADES, a rune cache in RUNES (since
#          ID §1; the boss's ability and the upgrade opened the pick overlay until then).
#       c  SEVERAL WAITING APPEAR ONE AFTER ANOTHER, IN THE ORDER EARNED, which is not the
#          party's order here (a draft for the fourth hero earned first).
#       d  DISMISSING LOSES NOTHING: the first dismissed, the second taken; nothing reopens on
#          that arrival; the dismissed pick is still owed, its offer the same, its card still
#          marked, and it is made later from the card's CHOOSE. An upgrade's Later too.
#       e  ONCE PER ARRIVAL: back from the hero sheet through its own button, nothing opens;
#          the next arrival opens the dismissed pick again.
#       f  IT NEVER COVERS ANOTHER CHOICE: it runs from `_ready` after the map is drawn, it
#          opens nothing while an overlay is up, and nothing over the framing card.
#       g  THE MARK OF A PENDING PICK is the card's badge and CHOOSE, beside HR's ✦ N and
#          never mistaken for it: a holding alone shows ✦ only, a pick alone the badge only.
#       h  THE ORDER RIDES THE SAVE ON THE MEMBERS: a save keeps it; a save without it (an
#          older build's) opens with every pick still owed, in the party's order.
#   §2  EACH HERO DRAFTS ALONE:
#       a  the draft's columns were one pick a hero (the premise): each hero's screen draws his
#          own offer and no other hero's card.
#       b  ONE SCREEN SHAPE: a section with nothing owed is absent; the elite's looter owes
#          both and one Confirm commits both, disabled until both are decided; Later leaves both
#          owed; an empty cache is let go; at the cap the bench step names a carried card and
#          never the protected core, and the benched card is kept.
#       c  the kit preview opens on him and does not walk; closing it leaves the screen as it was.
#       d  the crest rune stays out of a hero's pick, and the crest's own bag is untouched.
#       e  the screen fits: both sections on the screen, the Confirm and Later outside any scroller.
#   §4  THE RUNE PANEL'S SCROLL LOOKS LIKE A SCROLL (IB §0.1): at its longest — the holding cap,
#       every core slot empty — the scroller's bar is drawn; where it fits, no bar.
#   §5  THE EMPTY CORE SLOT READS *— empty —* (IB §0.3), and HN §2.6's line follows the slots only
#       where he holds no core rune.
#   §6a THE WALKERS' ONE HELPER (`Gate.answer_hero_draft`) AT THE TWO ENDS OF WHAT THE SCREEN
#       HOLDS: the longest — the looter at the cap, both sections and the bench step — taken
#       and declined, as the four road walkers answer it; the emptiest — a rune alone, its
#       cache empty — let go. A road deals what it deals, so both ends are driven here.
#   §9  The player's files are as this gate found them.
#
# **BATCH LJ — ONE PICKS SCREEN FOR EVERY HERO, AND ONE HERO WINDOW (the designer's *Build all three*).** The arrival
# opens ONE screen (`_open_hero_draft`, meta `hero_draft` the hero it opened for) holding a row for every pick every
# hero owes (`pick_row` meta `"<hero>:<kind>"`); **Done** commits each hero's decided rows and leaves every undecided
# row owed, and there is no Later and no Confirm that waits. Each question above is asked of that screen: a section
# is a row (§1b, §2b, §6a read the rows by meta), *dismissing* is Done with a row left undecided (§1d, §1e, §1g, §2b),
# the order earned is the hero the screen opens on (§1c), *each hero drafts alone* is each hero's own row of his own
# offer (§2a), and the walk's positive arm is the next step after the screen (§1f; the pouch's swap offer at LJ). The
# kit preview from a row is the hero window read-only (§2c). The rune panel is the hero window's Runes tab, which pages
# and never scrolls (§4, LJ §2), its empty slots `hero_slot_empty` panels (§5). The marks are the card's
# *◆ Choose — n waiting* and the *✦ n held, not worn* line, a Label now (§1a, §1g).
#
# **BATCH LK — NO ROOM IS A ROW OF THE SAME SCREEN.** The pouch's swap offer and the full holding's drop are rows of the
# picks screen (`pick_row` `"pouch:<k>"` / `"room:<k>"`), not windows after it, so §1f's positive arm is the one next
# step left after the screen: the screen opening again, alone, for the `room:0` row its own Done made — a cache rune
# taken into a holding already full.
#
# **WHAT THIS GATE CANNOT SEE, SAID FIRST.** Whether a player FINDS the dismissed pick is a
# question about eyes; §1g asserts the mark is drawn and apart from ✦ N, not that it is seen.
# The road walkers (`check_gj`, `check_gp`, `check_gv`, `check_hk`, `check_fh`) meet the
# arrival on whole runs; this gate constructs each state it asserts, through the run's own
# doors, and asserts the premise of every arm. `Run` is fetched off the tree.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script check_ib.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://ib_profile.json"
const SCRATCH_RELICS := "user://ib_relics.json"
const SCRATCH_SAVE := "user://ib_scratch_save.bin"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SEED := 20261012
const EMPTY_ROW := "— empty —"
const OLD_ROW := "— empty core slot —"
const HN_LINE := "No core rune held. Core runes are found in play, alongside the others."

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH IB — THE DRAFT APPEARS, AND EACH HERO DRAFTS ALONE")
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
	await _s1a_a_holding_opens_nothing()
	await _s1b_every_kind()
	await _s1c_the_order()
	await _s1d_dismissing()
	await _s1e_once_an_arrival()
	await _s1f_never_covers()
	await _s1g_the_mark()
	await _s1h_the_save()
	await _s2a_each_his_own()
	await _s2b_one_screen()
	await _s2c_the_preview()
	await _s2d_the_crest()
	await _s2e_the_fit()
	await _s4_the_scroll()
	await _s5_the_empty_slot()
	await _s6a_the_helper()
	_s9_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────────

func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta(framing_seen := true) -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	if framing_seen:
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


# The modal overlays the map has up (its picks, its panels and the hero's screen).
func _modals(mp: Node) -> Array:
	var out: Array = []
	for c in mp.get_children():
		if c is Control and not c.is_queued_for_deletion() \
				and [60, 62, 64, 72, 74].has((c as Control).z_index):
			out.append(c)
	return out


# What the arrival has up, read off the game's own marks: the hero's draft screen by its
# `hero_draft` meta. **BATCH ID §1 — IT IS THE ONLY SCREEN A PICK OPENS** (the pick overlay that
# took the boss's ability and the upgrade is retired), so what the arrival opened is told apart by
# the sections the screen holds — its `kind` is their names joined: *draft*, *boss* (the zone
# boss's offer in ABILITIES), *upgrade*, *rune* — read off the metas the game sets, never words.
# **BATCH LJ §1 — ONE SCREEN FOR EVERY HERO**: a section is a row now, each carrying `pick_row` = `"<hero>:<kind>"`
# (the same four kind names), so `kind` is the rows of the hero the screen opened for, joined, and `rows` is every row
# the screen draws, in the order drawn.
func _up(mp: Node) -> Dictionary:
	var hd: Node = Gate.hero_draft(mp)
	if hd == null:
		return {}
	var idx := int(hd.get_meta("hero_draft"))
	var rows := _rows(hd)
	var parts := PackedStringArray()
	for r in rows:
		var bits := String(r).split(":")
		if int(bits[0]) == idx:
			parts.append(bits[1])
	return {"hero": idx, "kind": " + ".join(parts), "rows": rows, "node": hd}


# Every row the picks screen draws, by its `pick_row` meta, in the order drawn (LJ §1).
func _rows(hd: Node) -> Array:
	var out: Array = []
	if hd == null:
		return out
	for c in hd.get_children():
		if c.has_meta("pick_row") and not c.is_queued_for_deletion():
			out.append(String(c.get_meta("pick_row")))
	return out


# The picks screen's Done (`_confirm_hero_draft`, meta `picks_done`), enabled or not; null when it draws none.
func _done(hd: Node) -> Button:
	return _bound_any(hd, "_confirm_hero_draft") if hd != null else null


# Every node under `n` carrying meta `key` — a Label as readily as a Button (the card's ✦ line is a Label since LJ §3).
func _with_meta(n: Node, key: String) -> Array:
	var out: Array = []
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur == null or cur.is_queued_for_deletion():
			continue
		if cur.has_meta(key):
			out.append(cur)
		for c in cur.get_children():
			stack.append(c)
	return out


# The walkers' way through every hero's rows since LJ §1: the screen's own hero answered by the one helper (its Done
# commits his rows and leaves the rest owed), then each hero still owing pressed open from his card's Choose and
# answered the same way. Returns the heroes in the order their rows were answered.
func _answer_all(mp: Node, take: bool) -> Array:
	var order: Array = []
	for _step in 8:
		var hd: Node = Gate.hero_draft(mp)
		if hd == null:
			var next := -1
			for i in _run.party.size():
				if _owed(_run.party[i]) > 0 and Gate.bound_button(mp, "_open_hero_draft", [i]) != null:
					next = i
					break
			if next < 0:
				break
			Gate.bound_button(mp, "_open_hero_draft", [next]).emit_signal("pressed")
			await Gate.frames(self, 2)
			hd = Gate.hero_draft(mp)
			if hd == null:
				break
		order.append(int(hd.get_meta("hero_draft")))
		await Gate.answer_hero_draft(self, mp, take)
	return order


# One pick of `kind` awarded through the run's own door for it.
func _award(kind: String, m: Dictionary) -> bool:
	match kind:
		"draft":
			return bool(_run.award_draft_pick(m))
		"rune":
			var c: Array = _run.roll_rune_candidates(m)
			if c.is_empty():
				return false
			_run.queue_rune_pick(m, c)
			return true
		"ability":
			return bool(_run.award_ability_pick(m))
		"upgrade":
			return bool(_run.award_upgrade_pick(m))
	return false


# The button bound to `method`, enabled or not.
func _bound_any(n: Node, method: String) -> Button:
	var btns: Array = []
	Gate.buttons(n, btns, false)
	for b in btns:
		for c in (b as Button).pressed.get_connections():
			if (c["callable"] as Callable).get_method() == method:
				return b
	return null


func _owed(m: Dictionary) -> int:
	var n := 0
	for k in ["draft_picks_owed", "rune_picks_owed", "bm_picks_owed", "up_picks_owed"]:
		n += int(m.get(k, 0))
	return n


func _press_bound(n: Node, method: String, args: Array) -> bool:
	var b: Button = Gate.bound_button(n, method, args)
	if b == null:
		return false
	b.emit_signal("pressed")
	return true


func _texts(n: Node) -> Array:
	return Gate.texts(n) if n != null else []


# A rune of `key`'s class that `m` can be offered and holds none of: an ordinary one.
func _ordinary_for(m: Dictionary) -> Array:
	var out: Array = []
	for id in Runes.eligible_ids(m, Runes.owned_names(m, _run.party_rune_names())):
		if not Runes.is_engine_rune(String(id)) and not Runes.is_party_rune(Runes.config(String(id))):
			out.append(String(id))
	return out


# BATCH LK §2 — the ordinary runes of `ids` (none retired, none refused) that `m` can wear and no other hero here can, by
# id, sorted: a rune two classes wear goes to the first of them with room (`Run.holder_index`), so with his holding full
# it would settle on another hero and make no row (check_lk §2c's reason, for §1f's premise).
func _bound_only_to(m: Dictionary, ids: Array) -> Array:
	var out: Array = []
	for id in ids:
		var cfg: Dictionary = Runes.config(String(id))
		if Runes.is_engine_rune(String(id)) or Runes.is_party_rune(cfg) or Runes.is_retired(String(id)) \
				or Runes.is_refused(cfg):
			continue
		var r: Dictionary = Runes.build(String(id))
		if _run.party.filter(func(o): return Runes.wearable_by(r, o)).size() == 1 and Runes.wearable_by(r, m):
			out.append(String(id))
	out.sort()
	return out


# ── §1a — AN UNMADE PICK, NEVER AN UNEQUIPPED HOLDING ────────────────────────
func _s1a_a_holding_opens_nothing() -> void:
	print("\n§1a — a holding never opens a screen; a pick beside it does")
	_new_run()
	var held_total := 0
	for i in _run.party.size():
		var m: Dictionary = _run.party[i]
		# Put down through the one door (HO §1), unworn: each held by the hero of its class.
		for id in _ordinary_for(m).slice(0, 2):
			var r: Dictionary = Runes.build(String(id))
			r["equipped"] = false
			_run.hold_rune(m, r)
		held_total += int(_run.held_count(m))
	ok(held_total >= 8 and _run.pending_picks().is_empty(),
		"§1a: the premise — every hero holds runes unworn (%d held) and owes nothing (%d picks)" % [
			held_total, _run.pending_picks().size()])
	var mp := await _to_map()
	ok(_modals(mp).is_empty(),
		"§1a: a HOLDING opened a screen on arrival (%d open) — the reminder became a nag" % _modals(mp).size())
	# BATCH LJ §3 — the ✦ count is a line on the card now (*✦ n held, not worn*, a Label carrying `held_marker`), not a
	# button: read by its meta whatever the node, and by its words.
	var marks := 0
	for n in _with_meta(mp, "held_marker"):
		if n is Label and String((n as Label).text).begins_with("✦ ") and String((n as Label).text).ends_with(" held, not worn"):
			marks += 1
	ok(marks == 4, "§1a: the nameplates drew %d ✦ marks for four heroes holding runes — the holding is not shown at a glance" % marks)
	# THE POSITIVE ARM: the same holding with a pick owed beside it opens the pick.
	_run.award_draft_pick(_run.party[0])
	mp = await _to_map()
	var up := _up(mp)
	ok(not up.is_empty() and int(up["hero"]) == 0 and String(up["kind"]) == "draft",
		"§1a: a draft owed beside the same holding did not open on arrival (%s)" % [up.get("kind", "nothing")])
	print("    four heroes holding %d runes unworn: nothing opened; a draft beside them: it opened" % held_total)


# ── §1b — EVERY KIND OPENS ON ITS OWN SCREEN ─────────────────────────────────
func _s1b_every_kind() -> void:
	print("\n§1b — every kind of pick opens on arrival, a section of his own screen")
	# BATCH ID §1 — RE-POINTED, THE QUESTION UNMOVED: each kind still opens on arrival, and since the
	# fold it opens as its own section of the hero's screen — the boss's ability an offer in
	# ABILITIES, the upgrade UPGRADES — where it opened the pick overlay until ID.
	# BATCH LJ §1 — A SECTION IS A ROW: each kind opens on arrival as the one row of the one screen, `pick_row`
	# `"1:<kind>"`, and its row says what it is in the new words — the kind words under the hero's name — where the
	# old sections' heads (ABILITIES, RUNES, UPGRADES) were read until LJ.
	var sect := {"draft": "draft", "rune": "rune", "ability": "boss", "upgrade": "upgrade"}
	var words := {"draft": "New ability · from ", "rune": "Rune · from the cache",
		"ability": "New ability · from the zone boss", "upgrade": "Upgrade · from the mini-boss"}
	for kind in ["draft", "rune", "ability", "upgrade"]:
		_new_run()
		var m: Dictionary = _run.party[1]
		var made: bool = _award(String(kind), m)
		ok(made and int(_run.pick_owed(m, kind)) == 1, "§1b (%s): the premise — the pick was not awarded" % kind)
		var mp := await _to_map()
		var up := _up(mp)
		var want_kind: String = String(sect[kind])
		ok(not up.is_empty() and int(up["hero"]) == 1 and String(up["kind"]) == want_kind,
			"§1b (%s): the arrival did not open the Mage's pick on its screen (%s)" % [kind, up])
		if not up.is_empty():
			var node: Node = up["node"]
			var said: Array = _texts(node).filter(func(t): return String(t).begins_with(String(words[kind])))
			var other_kinds: Array = words.keys().filter(func(k): return k != kind and not (kind == "ability" and k == "draft"))
			var stray: Array = other_kinds.filter(func(k): return Gate.has_text(node, String(words[k])))
			ok(up["rows"] == ["1:%s" % want_kind] and said.size() == 1 and stray.is_empty(),
				"§1b (%s): the screen is not his %s row alone — rows %s, its words %s, another kind's words %s" % [
					kind, want_kind, up["rows"], said, stray])
	print("    a draft, a rune cache, a boss's ability and an upgrade each opened on arrival, each its row alone")


# ── §1c — IN THE ORDER EARNED ─────────────────────────────────────────────────
func _s1c_the_order() -> void:
	print("\n§1c — several waiting appear one after another, in the order earned")
	_new_run()
	var p: Array = _run.party
	_run.award_draft_pick(p[3])
	_run.award_upgrade_pick(p[0])
	_run.award_ability_pick(p[1])
	var c2: Array = _run.roll_rune_candidates(p[2])
	_run.queue_rune_pick(p[2], c2)
	var pend: Array = _run.pending_picks()
	var earned: Array = pend.map(func(t): return "%d:%s" % [int(t["hero"]), String(t["kind"])])
	ok(earned == ["3:draft", "0:upgrade", "1:ability", "2:rune"],
		"§1c: the premise — the picks were not earned in the order constructed: %s" % [earned])
	var mp := await _to_map()
	# BATCH LJ §1 — EVERY PICK IS ON THE ONE SCREEN AT ONCE, so the order earned is the hero it OPENS ON: the first
	# earned (the fourth hero's draft), never the party's first; its rows are every hero's, in seat order.
	var up := _up(mp)
	var opened := "%d:%s" % [int(up.get("hero", -1)), String(up.get("kind", ""))]
	ok(opened == "3:draft",
		"§1c: the screen opened on %s, not in the order earned (the fourth hero's draft first)" % [opened])
	ok(opened != "0:upgrade",
		"§1c: the screen opened on the party's first hero, not the order earned")
	ok(up.get("rows", []) == ["0:upgrade", "1:boss", "2:rune", "3:draft"],
		"§1c: the one screen does not hold every hero's pick, a row each in seat order: %s" % [up.get("rows", [])])
	# Answered as the walkers answer it: the screen's own hero, then each hero still owing from his card's Choose.
	var seen: Array = await _answer_all(mp, false)
	var left := 0
	for m in p:
		left += _owed(m)
	ok(left == 0, "§1c: %d picks are still owed after every screen was answered" % left)
	await Gate.frames(self, 4)
	ok(_modals(mp).is_empty(), "§1c: a screen opened again after the last pick was answered")
	print("    earned 3:draft 0:upgrade 1:ability 2:rune — opened on %s holding %s; answered hero by hero %s" % [
		opened, up.get("rows", []), seen])


# ── §1d — DISMISSING LOSES NOTHING ───────────────────────────────────────────
func _s1d_dismissing() -> void:
	print("\n§1d — the first dismissed, the second taken; nothing lost, nothing back")
	_new_run()
	var m1: Dictionary = _run.party[1]
	var m2: Dictionary = _run.party[2]
	_run.award_draft_pick(m1)
	_run.award_draft_pick(m2)
	var offer1: Array = (m1["draft_candidates"] as Array)[0].duplicate()
	var refused1: Array = (m1.get("draft_refused", []) as Array).duplicate()  # feat/party-picks: the ledger is retired
	var mp := await _to_map()
	var up := _up(mp)
	ok(not up.is_empty() and int(up["hero"]) == 1, "§1d: the first earned (the Mage's) did not open first (%s)" % [up])
	# BATCH LJ §1 — THERE IS NO LATER: the dismissal is Done pressed with the Mage's row left undecided, and the second
	# is not brought by it — it is the Cleric's row on the same screen, taken there.
	var hd1: Node = Gate.hero_draft(mp)
	var done0: Button = _done(hd1)
	ok(done0 != null and not done0.disabled and String(done0.text) == "Done — 0 of 2 chosen",
		"§1d: the screen's Done is not live and counting nothing chosen with both rows undecided (%s)" % [
			done0.text if done0 != null else "no Done"])
	ok(up.get("rows", []) == ["1:draft", "2:draft"], "§1d: the second is not on the one screen beside the first (%s)" % [up.get("rows", [])])
	var c2: Array = Gate.hero_buttons(hd1, "_stage_draft", 2)
	var card2 := String(Gate.bound_args(c2[0], "_stage_draft")[1]) if not c2.is_empty() else ""
	if not c2.is_empty():
		(c2[0] as Button).emit_signal("pressed")
		await Gate.frames(self, 1)
	ok(_press_bound(Gate.hero_draft(mp), "_confirm_hero_draft", []), "§1d: the screen drew no Done to press")
	await Gate.frames(self, 4)
	ok(card2 != "" and int(m2["draft_picks_owed"]) == 0 and _run.owned_ability_names(m2).has(card2),
		"§1d: the second was not taken (%s)" % [card2])
	ok(_modals(mp).is_empty(), "§1d: the dismissed screen came back on the same arrival — a modal loop")
	ok(int(m1["draft_picks_owed"]) == 1, "§1d: the dismissed draft is no longer owed (%d)" % int(m1["draft_picks_owed"]))
	ok((m1["draft_candidates"] as Array)[0] == offer1 and (m1.get("draft_refused", []) as Array) == refused1,
		"§1d: dismissing changed the offer or wrote the no-return ledger — dismissing LOST something")
	var choose: Button = Gate.bound_button(mp, "_open_hero_draft", [1])
	ok(choose != null and String(choose.text) == "◆ Choose — 1 waiting" and Gate.bound_button(mp, "_open_hero_draft", [2]) == null,
		"§1d: the dismissed draft is not marked on the Mage's card (%s), or the taken one still is" % [
			choose.text if choose != null else "no Choose"])
	if choose != null:
		choose.emit_signal("pressed")
		await process_frame
	var hd: Node = Gate.hero_draft(mp)
	ok(hd != null and int(hd.get_meta("hero_draft")) == 1, "§1d: the card's CHOOSE did not open the Mage's own screen")
	if hd != null:
		var a2: Dictionary = await Gate.answer_hero_draft(self, mp, true)
		ok(bool(a2.get("confirmed", false)) and int(m1["draft_picks_owed"]) == 0
				and offer1.has(String(a2.get("card", ""))),
			"§1d: the dismissed draft could not be made later from the card (%s)" % [a2])
	# AN UPGRADE's LATER IS THE SAME DISMISSAL (BATCH ID §1: the upgrade is a section of the hero's
	# screen, whose Later is the dismissal the pick overlay's *Not yet* was until ID). BATCH LJ §1 — and the same
	# Done: the Warrior's upgrade row left undecided, the Hunter's on the same screen taken.
	_new_run()
	_run.award_upgrade_pick(_run.party[0])
	_run.award_upgrade_pick(_run.party[3])
	var mp2 := await _to_map()
	var u0 := _up(mp2)
	ok(not u0.is_empty() and int(u0["hero"]) == 0 and String(u0["kind"]) == "upgrade",
		"§1d: the Warrior's upgrade did not open first (%s)" % [u0])
	ok(u0.get("rows", []) == ["0:upgrade", "3:upgrade"],
		"§1d: the Hunter's upgrade is not on the one screen beside the Warrior's (%s)" % [u0.get("rows", [])])
	var up3: Array = Gate.hero_buttons(Gate.hero_draft(mp2), "_stage_upgrade", 3)
	if not up3.is_empty():
		(up3[0] as Button).emit_signal("pressed")
		await Gate.frames(self, 1)
	ok(not up3.is_empty() and _press_bound(Gate.hero_draft(mp2), "_confirm_hero_draft", []),
		"§1d: the upgrade's screen drew no upgrade of the Hunter's to take, or no Done")
	await Gate.frames(self, 4)
	ok(_modals(mp2).is_empty() and int(_run.party[0]["up_picks_owed"]) == 1 and int(_run.party[3]["up_picks_owed"]) == 0,
		"§1d: after Done with the Warrior's row undecided and the Hunter's taken, the Warrior's upgrade is not still owed and closed, or the Hunter's not taken")


# ── §1e — ONCE AN ARRIVAL ─────────────────────────────────────────────────────
func _s1e_once_an_arrival() -> void:
	print("\n§1e — once an arrival: back from the sheet opens nothing; the next arrival does")
	_new_run()
	_run.award_draft_pick(_run.party[2])
	var mp := await _to_map()
	ok(Gate.hero_draft(mp) != null, "§1e: the premise — the Cleric's draft did not open on arrival")
	# BATCH LJ §1 — the dismissal is Done with nothing chosen (Later until LJ).
	_press_bound(Gate.hero_draft(mp), "_confirm_hero_draft", [])
	await Gate.frames(self, 3)
	ok(Gate.hero_draft(mp) == null and int(_run.party[2]["draft_picks_owed"]) == 1,
		"§1e: Done with nothing chosen did not close the screen, or did not leave the draft owed")
	# THE HERO SHEET, AND BACK, THROUGH THE REAL BUTTONS.
	ok(_press_bound(mp, "_open_hero", [2]), "§1e: the Cleric's card has no button into his sheet")
	await Gate.frames(self, 6)
	var sheet: Node = current_scene
	ok(Gate.scene_name(self) == "Party", "§1e: the sheet did not open (%s)" % Gate.scene_name(self))
	var back: Array = Gate.bound_buttons(sheet, "_on_back")
	ok(not back.is_empty(), "§1e: the sheet drew no button back to the map")
	if not back.is_empty():
		(back[0] as Button).emit_signal("pressed")
	await Gate.frames(self, 6)
	var mp2: Node = current_scene
	ok(Gate.scene_name(self) == "Map", "§1e: the sheet's button did not return to the map")
	ok(_modals(mp2).is_empty(),
		"§1e: a return from the sheet opened the dismissed draft again — it is not an arrival")
	ok(not bool(_run.map_reentry), "§1e: the map did not clear the return it read")
	ok(int(_run.party[2]["draft_picks_owed"]) == 1, "§1e: the dismissed draft is not still owed")
	# THE POSITIVE ARM: the party arrives again, and it opens.
	var mp3 := await _to_map()
	var hd: Node = Gate.hero_draft(mp3)
	ok(hd != null and int(hd.get_meta("hero_draft")) == 2,
		"§1e: the next arrival did not open the dismissed draft again")


# ── §1f — IT NEVER COVERS ANOTHER CHOICE ─────────────────────────────────────
func _s1f_never_covers() -> void:
	print("\n§1f — after the map is drawn, never over an open overlay, never over the framing card")
	var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/map_screen.gd"))
	var ready_at := src.find("func _ready() -> void:")
	var body := src.substr(ready_at, src.find("\nfunc ", ready_at + 10) - ready_at) if ready_at >= 0 else ""
	ok(body.find("_draw_screen()") >= 0 and body.find("_begin_arrival()") > body.find("_draw_screen()"),
		"§1f: the arrival does not start in `_ready` after the map is drawn")
	ok(body.contains("not _maybe_show_framing()"),
		"§1f: the arrival no longer waits on the framing card")
	_new_run()
	_run.award_draft_pick(_run.party[0])
	_run.award_draft_pick(_run.party[1])
	# BATCH LK §2 — THE WALK'S NEXT STEP IS THE SCREEN AGAIN, FOR A ROW WITH NO ROOM ITS OWN DONE MADE. The pouch's swap
	# offer (`_check_item_offers`, z 72) was the next step after the screen at LJ; it is a row of the same screen now
	# (`pouch:<k>`), and a row left undecided at Done is left on the road, so no step follows it. What does follow: a
	# cache rune taken into a holding already full waits on `pending_rune_drops`, and `_confirm_hero_draft` opens the
	# screen again for its `room:0` row. Queued here through the run's own doors, check_lk §2c's premise: the first hero
	# wears every slot and his holding is full of runes only he can wear (a rune two classes wear would settle on the
	# other hero, who has room), and a cache of three more is owed — earned after both drafts, so the screen still opens
	# on him and the walk still has the second hero's draft queued behind it.
	var m0: Dictionary = _run.party[0]
	# The cache's three from what he can be offered (`_ordinary_for`, the roll's own list); his slots and his holding
	# from every other rune only he can wear, the whole data's (the roll's list holds too few to fill a holding).
	var cache_ids: Array = _bound_only_to(m0, _ordinary_for(m0)).slice(0, 3)
	var bound: Array = _bound_only_to(m0, Runes.ids()).filter(func(id): return not cache_ids.has(id))
	print("    the %s: %d runes for the cache, %d more only he can wear" % [String(m0["key"]), cache_ids.size(), bound.size()])
	while _run.runes_worn(m0) < _run.rune_slots() and not bound.is_empty():
		var w: Dictionary = Runes.build(String(bound.pop_back()))
		w["equipped"] = true
		_run.hold_rune(m0, w)
	while not _run.holding_full(m0) and not bound.is_empty():
		var h: Dictionary = Runes.build(String(bound.pop_back()))
		h["equipped"] = false
		_run.hold_rune(m0, h)
	var cache: Array = []
	for id in cache_ids:
		cache.append(Runes.build(String(id)))
	_run.queue_rune_pick(m0, cache)
	ok(_run.runes_worn(m0) == _run.rune_slots() and _run.holding_full(m0) and _run.rune_choice(m0).size() == 3
			and _run.pending_rune_drops.is_empty(),
		"§1f: the premise — the first hero wears %d of %d slots, holding full %s, his cache shows %d of 3, %d runes waiting" % [
			_run.runes_worn(m0), _run.rune_slots(), _run.holding_full(m0), _run.rune_choice(m0).size(),
			_run.pending_rune_drops.size()])
	var mp := await _to_map()
	ok(Gate.hero_draft(mp) != null and _modals(mp).size() == 1, "§1f: the premise — one screen up on arrival")
	# The walk asked to go on while a screen is up opens nothing over it.
	mp.call("_arrival_next")
	await Gate.frames(self, 2)
	ok(_modals(mp).size() == 1 and int(Gate.hero_draft(mp).get_meta("hero_draft")) == 0,
		"§1f: the walk opened a screen over one already up (%d up)" % _modals(mp).size())
	# THE POSITIVE ARM: the screen answered (its Done), the walk goes on to its next step once nothing is up — since LK §2
	# the screen again, for the rune the cache pick had no room for, its one row `room:0` and nothing over it. (The
	# second hero's draft was the walk's next step until LJ §1, the pouch's swap offer until LK §2.) Every row is decided
	# first, each through the button bound to it — both drafts declined, the first hero's cache's first rune staged — so a
	# row left undecided cannot ride into the screen that opens again. (Not the one helper: it answers the hero the screen
	# is on, and a press on the second hero's row moves the screen to him.)
	var staged := PackedStringArray()
	for i in [1, 0]:
		if _press_bound(Gate.hero_draft(mp), "_stage_draft_decline", [i]):
			staged.append("draft %d declined" % i)
		await Gate.frames(self, 1)
	var runes: Array = Gate.hero_buttons(Gate.hero_draft(mp), "_stage_draft_rune", 0).filter(
		func(b): return String(Gate.bound_args(b, "_stage_draft_rune")[1]) != "")
	if not runes.is_empty():
		staged.append("rune %s" % String(Gate.bound_args(runes[0], "_stage_draft_rune")[1]))
		(runes[0] as Button).pressed.emit()
		await Gate.frames(self, 1)
	var first: Node = Gate.hero_draft(mp)
	var had_first := first != null
	var done: Button = _done(first)
	if done != null and not done.disabled:
		staged.append("Done")
		done.pressed.emit()
	await Gate.frames(self, 3)
	var again: Node = Gate.hero_draft(mp)
	ok(staged.size() == 4 and int(m0.get("rune_picks_owed", 0)) == 0 and _run.pending_rune_drops.size() == 1,
		"§1f: the premise — the screen's Done did not take the cache rune into the full holding (pressed %s, %d waiting)" % [
			staged, _run.pending_rune_drops.size()])
	ok(had_first and not is_instance_valid(first) and again != null and _rows(again) == ["room:0"]
			and _modals(mp).size() == 1,
		"§1f: the positive arm — the walk's next step (the screen again, for the rune with no room) did not open alone once the screen closed (%d up, rows %s)" % [
			_modals(mp).size(), _rows(again)])
	# THE FRAMING CARD: the first map of a profile that has not seen it, a pick owed (a
	# state only a fixture reaches): the card is up and nothing opens over it.
	_fresh_meta(false)
	_new_run()
	_run.award_draft_pick(_run.party[0])
	var mp2 := await _to_map()
	var framed := false
	for c in mp2.get_children():
		if c is Control and (c as Control).z_index == 91 and not c.is_queued_for_deletion():
			framed = true
	ok(framed, "§1f: the premise — the framing card did not show on a profile that has not seen it")
	ok(Gate.hero_draft(mp2) == null and _modals(mp2).is_empty(),
		"§1f: a pick opened over the framing card")
	_fresh_meta(true)


# ── §1g — THE MARK OF A PENDING PICK ─────────────────────────────────────────
func _s1g_the_mark() -> void:
	print("\n§1g — a pending pick is marked on its card, apart from HR's ✦ N")
	_new_run()
	var p: Array = _run.party
	# hero 0 holds and owes nothing; hero 1 owes and holds nothing; hero 2 holds and owes.
	for i in [0, 2]:
		var r: Dictionary = Runes.build(String(_ordinary_for(p[i])[0]))
		r["equipped"] = false
		_run.hold_rune(p[i], r)   # the one door (HO §1), unworn
	_run.award_draft_pick(p[1])
	_run.award_draft_pick(p[2])
	var mp := await _to_map()
	# BATCH LJ §1 — both drafts are rows of the one screen: dismissed by its Done with nothing chosen.
	var hd: Node = Gate.hero_draft(mp)
	if hd != null:
		_press_bound(hd, "_confirm_hero_draft", [])
		await Gate.frames(self, 3)
	ok(_modals(mp).is_empty() and int(p[1]["draft_picks_owed"]) == 1 and int(p[2]["draft_picks_owed"]) == 1,
		"§1g: the premise — both drafts dismissed")
	# BATCH LJ §3 — the ✦ mark is the card's *✦ n held, not worn* line (a Label at the card's row under the slots), and
	# the pick's mark is *◆ Choose — n waiting*: each read off its own meta, its card by where it is drawn.
	var consts: Dictionary = preload("res://battle_source.gd").constant_map(mp.get_script())
	var marks := {}
	for n in _with_meta(mp, "held_marker"):
		var at := int(floor(((n as Control).position.y - float(consts["CARD_Y"])) / float(consts["CARD_STEP"])))
		marks[at] = String((n as Label).text) if n is Label else String((n as Button).text)
	var choose := {}
	var choose_text := {}
	for i in 4:
		var cb: Button = Gate.bound_button(mp, "_open_hero_draft", [i])
		choose[i] = cb != null
		choose_text[i] = String(cb.text) if cb != null else ""
	print("    held marks %s, CHOOSE on %s" % [marks, choose_text])
	ok(marks.has(0) and not bool(choose[0]), "§1g: a holding alone did not read as ✦ alone (✦ %s, CHOOSE %s)" % [marks.has(0), choose[0]])
	ok(not marks.has(1) and bool(choose[1]), "§1g: a pick alone did not read as its mark alone (✦ %s, CHOOSE %s)" % [marks.has(1), choose[1]])
	ok(marks.has(2) and bool(choose[2]), "§1g: a holding and a pick did not each carry its own mark (✦ %s, CHOOSE %s)" % [marks.has(2), choose[2]])
	ok(String(marks.get(0, "")).begins_with("✦") and not String(marks.get(0, "")).contains("◆")
			and String(choose_text[1]) == "◆ Choose — 1 waiting" and not String(choose_text[1]).contains("✦"),
		"§1g: the two marks no longer read apart — ✦ for a holding, ◆ for a pick")


# ── §1h — THE ORDER RIDES THE SAVE ON THE MEMBERS ────────────────────────────
func _s1h_the_save() -> void:
	print("\n§1h — the order rides the save on the members; an older save opens in the party's order")
	_new_run()
	_run.award_draft_pick(_run.party[3])
	_run.award_upgrade_pick(_run.party[0])
	var before: Array = _run.pending_picks().map(func(t): return "%d:%s" % [int(t["hero"]), String(t["kind"])])
	var had_path := String(_run.save_path)
	_run.save_path = SCRATCH_SAVE
	_remove(SCRATCH_SAVE)
	_run.save_run()
	var f := FileAccess.open(SCRATCH_SAVE, FileAccess.READ)
	var data: Variant = f.get_var(true) if f != null else null
	if f != null:
		f.close()
	ok(data is Dictionary and not (data as Dictionary).has("pick_serials")
			and ((data as Dictionary)["party"] as Array)[3].has("pick_serials"),
		"§1h: the order does not ride the members (a run-level key would be one an older build writes away)")
	_run.party = []
	ok(_run.load_run(), "§1h: the scratch save did not load")
	var after: Array = _run.pending_picks().map(func(t): return "%d:%s" % [int(t["hero"]), String(t["kind"])])
	ok(before == ["3:draft", "0:upgrade"] and after == before, "§1h: the order did not survive the save (%s → %s)" % [before, after])
	# AN OLDER BUILD'S SAVE: no serials anywhere — every pick still owed, the party's order.
	for m in _run.party:
		(m as Dictionary).erase("pick_serials")
	_run.save_run()
	_run.party = []
	_run.load_run()
	var older: Array = _run.pending_picks().map(func(t): return "%d:%s:%d" % [int(t["hero"]), String(t["kind"]), int(t["serial"])])
	ok(older == ["0:upgrade:0", "3:draft:0"], "§1h: a save with no order did not open in the party's order (%s)" % [older])
	_run.save_path = had_path
	_remove(SCRATCH_SAVE)


# ── §2a — EACH HIS OWN OFFER ─────────────────────────────────────────────────
func _s2a_each_his_own() -> void:
	print("\n§2a — the draft is one pick a hero, and each hero's screen draws his own")
	_new_run()
	var offers := {}
	for i in _run.party.size():
		ok(_run.award_draft_pick(_run.party[i]), "§2a: the premise — no draft could be rolled for hero %d" % i)
		offers[i] = _run.draft_choice(_run.party[i])
	var mp := await _to_map()
	# BATCH LJ §1 — ONE SCREEN, A ROW A HERO: each hero still drafts his own offer, on his own row — the cards bound with
	# his index are his offer, laid at his row's height, and no other hero's card is laid on it.
	var hd: Node = Gate.hero_draft(mp)
	var rows := _rows(hd)
	var row_y := {}
	if hd != null:
		for c in hd.get_children():
			if c.has_meta("pick_row"):
				row_y[String(c.get_meta("pick_row"))] = (c as Control).position.y
	var drawn: Array = Gate.bound_buttons(hd, "_stage_draft") if hd != null else []
	var checked := 0
	for i in _run.party.size():
		var y: float = float(row_y.get("%d:draft" % i, -1.0))
		var mine: Array = Gate.hero_buttons(hd, "_stage_draft", i)
		var names: Array = mine.map(func(b): return String(Gate.bound_args(b, "_stage_draft")[1]))
		var off_row: Array = mine.filter(func(b): return not is_equal_approx((b as Control).position.y, y))
		var others: Array = drawn.filter(func(b): return is_equal_approx((b as Control).position.y, y) and int(Gate.bound_args(b, "_stage_draft")[0]) != i)
		ok(y >= 0.0 and names == offers[i] and off_row.is_empty() and others.is_empty(),
			"§2a: hero %d's row drew %s for his offer %s (%d off his row), and %d of another hero's" % [
				i, names, offers[i], off_row.size(), others.size()])
		checked += 1
	print("    CHECKED %d of %d heroes' rows on the one screen: %s" % [checked, _run.party.size(), rows])
	ok(hd != null and rows == ["0:draft", "1:draft", "2:draft", "3:draft"],
		"§2a: %s rows for four heroes' drafts — not one a hero, on one screen" % [rows])
	await _answer_all(mp, false)
	ok(Gate.hero_draft(mp) == null and _run.pending_picks().is_empty(),
		"§2a: the four heroes' drafts were not each answered on his own row (%d left)" % _run.pending_picks().size())


# ── §2b — ONE SCREEN SHAPE ────────────────────────────────────────────────────
func _s2b_one_screen() -> void:
	print("\n§2b — a row only when owed, one Done for both, a row left undecided loses nothing")
	# THE ELITE'S LOOTER: a draft and a cache.
	_new_run()
	var m: Dictionary = _run.party[2]
	_run.award_draft_pick(m)
	var cands: Array = _run.roll_rune_candidates(m)
	_run.queue_rune_pick(m, cands)
	ok(int(m["draft_picks_owed"]) == 1 and int(m["rune_picks_owed"]) == 1 and not cands.is_empty(),
		"§2b: the premise — the looter does not owe both")
	var mp := await _to_map()
	var hd: Node = Gate.hero_draft(mp)
	ok(hd != null and _rows(hd) == ["2:draft", "2:rune"] and Gate.has_text(hd, "Rune · from the cache")
			and _texts(hd).any(func(t): return String(t).begins_with("New ability · from ")),
		"§2b: the looter's screen does not show both sections")
	# BATCH LJ §1 — DONE IS NEVER HELD: it is live with nothing decided and counts what is chosen of what is owed (the
	# Confirm stayed dark until both were decided until LJ — the nearest true question is that it says so in figures).
	var conf0: Button = _done(hd)
	ok(conf0 != null and not conf0.disabled and String(conf0.text) == "Done — 0 of 2 chosen",
		"§2b: Done is not live counting 0 of 2 chosen with nothing decided (%s)" % [conf0.text if conf0 != null else "no Done"])
	var card := String(Gate.bound_args(Gate.hero_buttons(hd, "_stage_draft", 2)[0], "_stage_draft")[1])
	_press_bound(hd, "_stage_draft", [2, card])
	await process_frame
	var conf1: Button = _done(Gate.hero_draft(mp))
	ok(conf1 != null and not conf1.disabled and String(conf1.text) == "Done — 1 of 2 chosen",
		"§2b: Done does not count 1 of 2 chosen with the card decided and the rune not (%s)" % [conf1.text if conf1 != null else "no Done"])
	var rn := String(Gate.bound_args(Gate.hero_buttons(Gate.hero_draft(mp), "_stage_draft_rune", 2)[0], "_stage_draft_rune")[1])
	_press_bound(Gate.hero_draft(mp), "_stage_draft_rune", [2, rn])
	await process_frame
	var conf: Array = Gate.bound_buttons(Gate.hero_draft(mp), "_confirm_hero_draft")
	ok(conf.size() == 1 and String((conf[0] as Button).text) == "Done", "§2b: Done does not read whole with both decided")
	var bag0: Array = _run.rune_bag.duplicate()
	if conf.size() == 1:
		(conf[0] as Button).emit_signal("pressed")
		await Gate.frames(self, 3)
	ok(int(m["draft_picks_owed"]) == 0 and int(m["rune_picks_owed"]) == 0
			and _run.owned_ability_names(m).has(card) and _run.party_rune_names().has(rn),
		"§2b: one Confirm did not commit both (card %s owned %s, rune %s held %s)" % [
			card, _run.owned_ability_names(m).has(card), rn, _run.party_rune_names().has(rn)])
	ok(_run.rune_bag == bag0, "§2b: the crest's bag moved when a hero answered his own cache")
	# A CARD ALONE, AND A RUNE ALONE.
	_new_run()
	_run.award_draft_pick(_run.party[0])
	var c3: Array = _run.roll_rune_candidates(_run.party[3])
	_run.queue_rune_pick(_run.party[3], c3)
	mp = await _to_map()
	hd = Gate.hero_draft(mp)
	# BATCH LJ §1 — both heroes' rows on the one screen: a kind owed is a row, a kind not owed is absent from his rows.
	ok(hd != null and int(hd.get_meta("hero_draft")) == 0 and _rows(hd) == ["0:draft", "3:rune"]
			and Gate.hero_buttons(hd, "_stage_draft_rune", 0).is_empty() and not Gate.hero_buttons(hd, "_stage_draft", 0).is_empty(),
		"§2b: a hero owing a card alone was shown a RUNES section, or no card")
	await Gate.answer_hero_draft(self, mp, false)
	# His Done left the Hunter's row owed; the Hunter's card's Choose opens the screen on his row alone.
	var ch3: Button = Gate.bound_button(mp, "_open_hero_draft", [3])
	if ch3 != null:
		ch3.emit_signal("pressed")
		await Gate.frames(self, 2)
	hd = Gate.hero_draft(mp)
	ok(hd != null and int(hd.get_meta("hero_draft")) == 3 and _rows(hd) == ["3:rune"]
			and Gate.hero_buttons(hd, "_stage_draft_decline", 3).is_empty() and not Gate.hero_buttons(hd, "_stage_draft_rune", 3).is_empty(),
		"§2b: a hero owing a rune alone was shown an ABILITIES section, or no rune")
	# LATER LEAVES BOTH OWED — BATCH LJ §1: Done with neither row decided leaves both owed and both offers as they were;
	# Done with the card decided and the rune not takes the card and leaves the rune owed, its offer as it was.
	_new_run()
	var mL: Dictionary = _run.party[1]
	_run.award_draft_pick(mL)
	_run.queue_rune_pick(mL, _run.roll_rune_candidates(mL))
	var d0: Array = (mL["draft_candidates"] as Array).duplicate(true)
	var r0: Array = (mL["rune_candidates"] as Array).duplicate(true)
	mp = await _to_map()
	_press_bound(Gate.hero_draft(mp), "_confirm_hero_draft", [])
	await Gate.frames(self, 3)
	ok(int(mL["draft_picks_owed"]) == 1 and int(mL["rune_picks_owed"]) == 1
			and mL["draft_candidates"] == d0 and mL["rune_candidates"] == r0,
		"§2b: Done with nothing decided did not leave both picks owed and both offers as they were")
	# Two picks owed, the screen closed: nothing reopens on the same arrival — a modal loop.
	ok(Gate.hero_draft(mp) == null and _modals(mp).is_empty(),
		"§2b: Done on a hero owing a card and a rune brought his screen straight back — a modal loop")
	var chL: Button = Gate.bound_button(mp, "_open_hero_draft", [1])
	var had_chL := chL != null
	if had_chL:
		chL.emit_signal("pressed")
		await Gate.frames(self, 2)
	var cardL := String(_run.draft_choice(mL)[0])
	_press_bound(Gate.hero_draft(mp), "_stage_draft", [1, cardL])
	await process_frame
	_press_bound(Gate.hero_draft(mp), "_confirm_hero_draft", [])
	await Gate.frames(self, 3)
	ok(had_chL and int(mL["draft_picks_owed"]) == 0 and _run.owned_ability_names(mL).has(cardL)
			and int(mL["rune_picks_owed"]) == 1 and mL["rune_candidates"] == r0 and _modals(mp).is_empty(),
		"§2b: Done with the card decided and the rune not did not take the card and leave the rune owed as it was (Choose %s, draft owed %d, %s owned %s, rune owed %d, offer kept %s, %d up)" % [
			had_chL, int(mL["draft_picks_owed"]), cardL, _run.owned_ability_names(mL).has(cardL),
			int(mL["rune_picks_owed"]), mL["rune_candidates"] == r0, _modals(mp).size()])
	# AN EMPTY CACHE IS LET GO: his pool spent between the drop and the answer.
	_new_run()
	var mE: Dictionary = _run.party[1]
	var cE: Array = _run.roll_rune_candidates(mE)
	_run.queue_rune_pick(mE, cE)
	var worn: Array = []
	for id in Runes.eligible_ids(mE, []):
		worn.append(Runes.build(String(id)))
	mE["runes"] = worn
	ok(Runes.pool_empty_for(mE) and (_run.rune_choice(mE) as Array).is_empty(),
		"§2b: the premise — the Mage's cache is not empty")
	mp = await _to_map()
	hd = Gate.hero_draft(mp)
	ok(hd != null and Gate.has_text(hd, "The cache holds nothing this hero can take")
			and Gate.bound_button(hd, "_stage_draft_rune", [1, ""]) != null,
		"§2b: an empty cache does not say why, or offers no way to let it go")
	_press_bound(hd, "_stage_draft_rune", [1, ""])
	await process_frame
	_press_bound(Gate.hero_draft(mp), "_confirm_hero_draft", [])
	await Gate.frames(self, 3)
	ok(int(mE["rune_picks_owed"]) == 0 and (mE.get("rune_candidates", []) as Array).is_empty(),
		"§2b: letting an empty cache go did not spend the pick")
	# AT THE CAP: the bench step, never the protected core, the benched card kept.
	_new_run()
	var mC: Dictionary = _run.party[0]
	var guard := 0
	while not _run.ability_slots_full(mC) and guard < 20:
		guard += 1
		if not _run.award_draft_pick(mC):
			break
		_run.take_draft_ability(mC, String(_run.draft_choice(mC)[0]))
	ok(_run.ability_slots_full(mC) and _run.award_draft_pick(mC), "§2b: the premise — the Warrior's kit is not at the cap with a draft owed")
	var pool0: int = _run.owned_ability_names(mC).size()
	mp = await _to_map()
	var inc := String(_run.draft_choice(mC)[0])
	_press_bound(Gate.hero_draft(mp), "_stage_draft", [0, inc])
	await process_frame
	var step: Array = Gate.bound_buttons(Gate.hero_draft(mp), "_open_drop_overlay")
	ok(step.size() == 1, "§2b: at the cap the screen drew no bench step")
	if step.size() == 1:
		(step[0] as Button).emit_signal("pressed")
		await process_frame
	var benches: Array = Gate.pick_choices(Gate.overlay(mp, 64)).map(func(b): return String(((b as Button).get_meta("choice") as Array)[1][1]))
	var protected: Array = Classes.protected_names(String(mC.get("spec", "")))
	ok(not benches.is_empty() and benches.all(func(n): return _run.equipped_ability_names(mC).has(n) and not protected.has(n)),
		"§2b: the bench step offered %s — not the carried earned cards alone" % [benches])
	if not benches.is_empty():
		(Gate.pick_choices(Gate.overlay(mp, 64))[0] as Button).emit_signal("pressed")
		await process_frame
	_press_bound(Gate.hero_draft(mp), "_confirm_hero_draft", [])
	await Gate.frames(self, 3)
	var benched := String(benches[0]) if not benches.is_empty() else "?"
	ok(_run.loadout_ability_names(mC).has(inc) and _run.benched_ability_names(mC).has(benched)
			and _run.owned_ability_names(mC).size() == pool0 + 1,
		"§2b: at the cap, %s was not taken with %s benched and kept" % [inc, benched])


# ── §2c — THE KIT PREVIEW OPENS ON HIM ────────────────────────────────────────
func _s2c_the_preview() -> void:
	print("\n§2c — the kit preview (the hero window, read-only) opens on him, does not walk, and changes nothing")
	_new_run()
	var m: Dictionary = _run.party[3]
	_run.award_draft_pick(m)
	var mp := await _to_map()
	var hd: Node = Gate.hero_draft(mp)
	var card := String(_run.draft_choice(m)[0])
	_press_bound(hd, "_stage_draft", [3, card])
	await process_frame
	hd = Gate.hero_draft(mp)
	var kb: Button = null
	var btns: Array = []
	Gate.buttons(hd, btns)
	for b in btns:
		if (b as Button).has_meta("kit_preview"):
			kb = b
	ok(kb != null and int(kb.get_meta("kit_preview")) == 3, "§2c: the Hunter's screen carries no kit button on him")
	if kb != null:
		kb.emit_signal("pressed")
		await Gate.frames(self, 2)
	# BATCH LJ §2 — FROM A DRAFT THE PREVIEW IS THE HERO WINDOW, READ-ONLY (`_open_kit_preview`, meta `hero_window_ro`,
	# z 90): it opens on its hero and does not walk — no button in it opens another hero — and nothing in it is a
	# move (no tile is a button, no Drop); its Close frees only itself. `scripts/kit_preview.gd` is the Peddler's.
	var pv: Node = null
	for c in mp.get_children():
		if c is Control and c.has_meta("hero_window_ro") and not c.is_queued_for_deletion():
			pv = c
	var moves := 0
	var walks := 0
	var close_b: Button = null
	if pv != null:
		var pbs: Array = []
		Gate.buttons(pv, pbs, false)
		for b in pbs:
			if (b as Button).has_meta("hero_close"):
				close_b = b
			elif (b as Button).has_meta("hero_tile") or (b as Button).has_meta("held_drop"):
				moves += 1
			for cn in (b as Button).pressed.get_connections():
				var cb: Callable = cn["callable"]
				var ba: Array = cb.get_bound_arguments()
				if ["_open_hero_window", "_hw_switch", "_open_kit_preview"].has(cb.get_method()) and not ba.is_empty() and int(ba[0]) != 3:
					walks += 1
	ok(pv != null and int(pv.get_meta("hero_window_ro")) == 3 and (pv as Control).z_index == 90 and walks == 0 and moves == 0,
		"§2c: the preview did not open on the Hunter, or it walks (%d buttons to another hero, %d moves)" % [walks, moves])
	ok(close_b != null, "§2c: the read-only window drew no Close")
	var had_pv := pv != null
	if close_b != null:
		close_b.emit_signal("pressed")
		await Gate.frames(self, 2)
	ok(had_pv and (not is_instance_valid(pv) or pv.is_queued_for_deletion()),
		"§2c: the read-only window's Close did not close it")
	var still: Node = Gate.hero_draft(mp)
	ok(still != null and Gate.has_text(still, "▸ " + card) and int(m["draft_picks_owed"]) == 1,
		"§2c: closing the preview lost the screen or its staged card")


# ── §2d — THE CREST RUNE STAYS OUT OF A HERO'S PICK ──────────────────────────
func _s2d_the_crest() -> void:
	print("\n§2d — a hero's own pick holds no crest rune; the crest's bag is untouched")
	_new_run()
	var m: Dictionary = _run.party[1]
	var crest_id := ""
	for id in Runes.ids():
		if Runes.is_party_rune(Runes.config(String(id))) and not Runes.is_retired(String(id)) \
				and not _run.party_rune_names().has(Runes.display_name(Runes.config(String(id)))):
			crest_id = String(id)
			break
	var cls: Array = _ordinary_for(m)
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the first live crest rune the party does not hold, in the data file's id
	# order, and the first ordinary class rune the roll's own door offers this hero — the pre-HW triple's two runes.
	var crest_pick := "the first live crest rune not held, in id order, %s; the first class rune offered him, %s" % [
		(("%s (`%s`)" % [String(Runes.config(crest_id).get("name", "")), crest_id]) if crest_id != "" else "none"),
		(("%s (`%s`)" % [String(Runes.config(String(cls[0])).get("name", "")), String(cls[0])]) if not cls.is_empty() else "none")]
	ok(crest_id != "" and not cls.is_empty(), "§2d: the premise — no live crest rune or no class rune to offer — %s" % crest_pick)
	# A triple from before HW: a crest rune beside a class rune.
	_run.queue_rune_pick(m, [Runes.build(crest_id), Runes.build(String(cls[0]))])
	var bag0: Array = _run.rune_bag.duplicate(true)
	var crest0: Array = _run.party_runes.duplicate(true)
	var mp := await _to_map()
	var hd: Node = Gate.hero_draft(mp)
	var drawn: Array = Gate.bound_buttons(hd, "_stage_draft_rune").map(func(b): return String(Gate.bound_args(b, "_stage_draft_rune")[1]))
	var crest_name := Runes.display_name(Runes.config(crest_id))
	ok(not drawn.is_empty() and not drawn.has(crest_name) and drawn.has(Runes.display_name(Runes.config(String(cls[0])))),
		"§2d: the hero's screen drew %s — a crest rune in his pick, or not his class rune — %s" % [drawn, crest_pick])
	await Gate.answer_hero_draft(self, mp, false)
	ok(_run.rune_bag == bag0 and _run.party_runes == crest0, "§2d: answering a hero's cache moved the crest's bag or its slot — %s" % crest_pick)


# ── §2e — THE SCREEN FITS ─────────────────────────────────────────────────────
func _s2e_the_fit() -> void:
	print("\n§2e — both rows on the screen, nothing on it scrolls, Done outside any scroller")
	_new_run()
	var m: Dictionary = _run.party[2]
	_run.award_draft_pick(m)
	_run.queue_rune_pick(m, _run.roll_rune_candidates(m))
	var mp := await _to_map()
	var hd: Node = Gate.hero_draft(mp)
	# BATCH LJ §1 — THE SCREEN IS ROWS AND NOTHING ON IT SCROLLS: the two rows (the looter's draft and his cache) and
	# every card, action and the detail box inside 1,536 × 864 and above Done; no scroller anywhere on it.
	var parts: Array = []
	var scrollers := 0
	var stack: Array = [hd]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur == null:
			continue
		if cur is ScrollContainer:
			scrollers += 1
		if cur != hd and cur.get_parent() == hd and (cur.has_meta("pick_row") or cur.has_meta("pick_tile")
				or cur.has_meta("picks_detail")):
			parts.append(cur)
		for k in cur.get_children():
			stack.append(k)
	var done: Button = _done(hd)
	var floor_y: float = (done as Control).position.y if done != null else 652.0
	var outside: Array = []
	for p in parts:
		var r: Rect2 = (p as Control).get_global_rect()
		if r.position.x < 0 or r.end.x > 1536 or r.position.y < 0 or r.end.y > floor_y:
			outside.append(String(p.get_meta("pick_row", p.get_meta("pick_tile", "detail"))))
	var row_n: int = parts.filter(func(p): return p.has_meta("pick_row")).size()
	print("    CHECKED %d of the screen's rows, cards and detail box against the screen and Done's top (%.0f)" % [parts.size(), floor_y])
	ok(row_n == 2 and parts.size() > row_n and outside.is_empty() and scrollers == 0,
		"§2e: %d rows (want 2), %d of its parts outside the screen or under Done %s, %d scrollers on it" % [
			row_n, outside.size(), outside, scrollers])
	var in_scroll := false
	var pn: Node = done.get_parent() if done != null else null
	while pn != null:
		if pn is ScrollContainer:
			in_scroll = true
		pn = pn.get_parent()
	ok(done != null and not in_scroll, "§2e: _confirm_hero_draft is missing or inside a scroller, where text can carry it off")
	# INVERTED AT LJ §1 — Later is retired (Done leaves every undecided row owed), so nothing on the screen is bound to
	# `_close_hero_draft` any more; the function stays, a close that commits nothing.
	ok(_bound_any(hd, "_close_hero_draft") == null,
		"§2e: a button on the screen is still bound to _close_hero_draft — Later is retired at LJ §1")


# ── §4 — THE RUNE PANEL'S SCROLL LOOKS LIKE A SCROLL (IB §0.1) ───────────────
# **BATCH LJ §2 — SUPERSEDED: THE RUNE PANEL IS THE HERO WINDOW's RUNES TAB, AND IT DOES NOT SCROLL** (the designer's
# word; IB §0.1's sanctioned scroll is kept in CLAUDE.md as its record). Its slots and held runes are cards, so HU §1's
# pager is their rule: the held cards page at eight, the holding cap. The question this section asked — is the
# overflow where the player can see it — is asked of the tab: at its longest in play (every core slot empty, three
# worn, the holding full) every card lies on the screen with no scroller and no pager; past the cap (a load may open a
# hero over it) the pager is drawn, its marker counting the pages, and still nothing scrolls; where it fits, no pager.
func _scroller(n: Node) -> ScrollContainer:
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_front()
		if cur is ScrollContainer and not cur.is_queued_for_deletion():
			return cur
		for c in cur.get_children():
			stack.append(c)
	return null


# The hero window the map has up (z 60, meta `hero_window`), or null.
func _window(mp: Node) -> Node:
	var w: Node = Gate.overlay(mp, 60)
	return w if w != null and w.has_meta("hero_window") else null


# What the Runes tab lays: its tiles and empty slots (each inside 1,536 × 864 or not), the held cards on the page (each
# carries a Drop), its scrollers, and its pager (the buttons bound to `_hw_held_turn`, and the marker's words).
func _tab_read(w: Node) -> Dictionary:
	var out := {"cards": 0, "outside": 0, "held": 0, "scrollers": 0, "pager": 0, "marker": ""}
	if w == null:
		return out
	var stack: Array = [w]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is ScrollContainer:
			out["scrollers"] = int(out["scrollers"]) + 1
		if cur.has_meta("hero_tile") or cur.has_meta("hero_slot_empty"):
			out["cards"] = int(out["cards"]) + 1
			var r: Rect2 = (cur as Control).get_global_rect()
			if r.position.x < 0 or r.position.y < 0 or r.end.x > 1536 or r.end.y > 864:
				out["outside"] = int(out["outside"]) + 1
		if cur is Button and (cur as Button).has_meta("held_drop"):
			out["held"] = int(out["held"]) + 1
		if cur is Button:
			for cn in (cur as Button).pressed.get_connections():
				if (cn["callable"] as Callable).get_method() == "_hw_held_turn":
					out["pager"] = int(out["pager"]) + 1
		if cur is Label and cur.get_parent() == w and RegEx.create_from_string("^\\d+ of \\d+$").search(String((cur as Label).text)) != null:
			out["marker"] = String((cur as Label).text)
		for c in cur.get_children():
			stack.append(c)
	return out


func _s4_the_scroll() -> void:
	print("\n§4 — the Runes tab: every card on the screen, a pager past the cap, nothing that scrolls (LJ §2)")
	_new_run()
	var mp := await _to_map()
	var idx := SEATS.find("cleric")
	var m: Dictionary = _run.party[idx]
	var six: Array = Classes.class_engines("cleric").map(func(p): return Runes.engine_rune_id(String(p)))
	var ords: Array = []
	for rid in Runes.ids():
		if not Runes.is_engine_rune(String(rid)) and not Runes.is_retired(String(rid)) \
				and String(Runes.config(String(rid)).get("scope", "")) == "class:cleric":
			ords.append(String(rid))
	ords.sort_custom(func(a, b):
		var la := String(Runes.config(String(a)).get("desc", "")).length()
		var lb := String(Runes.config(String(b)).get("desc", "")).length()
		return la > lb or (la == lb and String(a) < String(b)))
	# THE LONGEST: every core slot empty, three worn, the holding full (IA §3d, 815 px).
	var worn: Array = []
	for k in 3:
		var w: Dictionary = Runes.build(String(ords[k]))
		w["equipped"] = true
		worn.append(w)
	var held_e: Array = six.map(func(rid): return Runes.build(String(rid)))
	var held_o: Array = []
	var k4 := 3
	while held_e.size() + held_o.size() < int(_run.HERO_HOLD_CAP) and k4 < ords.size():
		held_o.append(Runes.build(String(ords[k4])))
		k4 += 1
	m["engines"] = held_e
	m["runes"] = worn + held_o
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the Cleric's ordinary runes this arm ranked longest by their authored
	# words — three worn, the rest held to the cap — with the length the last one won its place by.
	var longest_pick := "the Cleric's longest ordinary runes, %d to %d characters (worn %s; held %s) beside his six core runes" % [
		String(Runes.config(String(ords[maxi(k4 - 1, 0)])).get("desc", "")).length(),
		String(Runes.config(String(ords[0])).get("desc", "")).length(),
		str(worn.map(func(x): return String(x["name"]))), str(held_o.map(func(x): return String(x["name"])))]
	ok(_run.held_engines(m).is_empty() and _run.holding_full(m), "§4: the premise — every core slot empty and the holding full — %s" % longest_pick)
	mp.call("_open_rune_panel", idx)
	await Gate.frames(self, 4)
	var w1: Node = _window(mp)
	var t1 := _tab_read(w1)
	var want_cards: int = int(_run.ENGINE_SLOTS) + int(_run.rune_slots()) + int(_run.HERO_HOLD_CAP)
	print("    the longest: %d cards (%d held on the page), %d off the screen, %d scrollers, pager %d" % [
		t1["cards"], t1["held"], t1["outside"], t1["scrollers"], t1["pager"]])
	ok(w1 != null and String(w1.get_meta("tab", "")) == "runes" and int(t1["cards"]) == want_cards
			and int(t1["held"]) == int(_run.HERO_HOLD_CAP) and int(t1["outside"]) == 0
			and int(t1["scrollers"]) == 0 and int(t1["pager"]) == 0,
		"§4: at its longest the Runes tab drew %d cards of %d (%d held of %d), %d off the screen, %d scrollers and %d pager buttons — it must hold the cap whole, with nothing that scrolls — %s" % [
			t1["cards"], want_cards, t1["held"], int(_run.HERO_HOLD_CAP), t1["outside"], t1["scrollers"], t1["pager"], longest_pick])
	# PAST THE CAP (a load hands a hero his runes over it; the cap binds at intake): the held cards page — the pager
	# drawn, its marker counting the pages, a page of eight — and still nothing scrolls.
	mp.call("_close_hero_window")
	var over: Array = held_o.duplicate()
	while held_e.size() + over.size() < int(_run.HERO_HOLD_CAP) + 2 and k4 < ords.size():
		over.append(Runes.build(String(ords[k4])))
		k4 += 1
	m["runes"] = worn + over
	await Gate.frames(self, 2)
	mp.call("_open_rune_panel", idx)
	await Gate.frames(self, 4)
	var t2 := _tab_read(_window(mp))
	var held_n: int = int(_run.held_count(m))
	print("    past the cap: %d held — %d on the page, pager %d, marker `%s`, %d scrollers" % [
		held_n, t2["held"], t2["pager"], t2["marker"], t2["scrollers"]])
	ok(held_n > int(_run.HERO_HOLD_CAP) and int(t2["held"]) == int(_run.HERO_HOLD_CAP) and int(t2["pager"]) == 2
			and String(t2["marker"]) == "1 of %d" % int(ceil(float(held_n) / float(_run.HERO_HOLD_CAP)))
			and int(t2["outside"]) == 0 and int(t2["scrollers"]) == 0,
		"§4: past the cap (%d held) the Runes tab laid %d on its page with %d pager buttons and marker `%s`, %d off the screen, %d scrollers — an overflow the player cannot see" % [
			held_n, t2["held"], t2["pager"], t2["marker"], t2["outside"], t2["scrollers"]])
	# AND WHERE IT FITS, NO PAGER.
	mp.call("_close_hero_window")
	m["engines"] = []
	m["runes"] = []
	await Gate.frames(self, 2)
	mp.call("_open_rune_panel", idx)
	await Gate.frames(self, 4)
	var t3 := _tab_read(_window(mp))
	ok(_window(mp) != null and int(t3["pager"]) == 0 and int(t3["scrollers"]) == 0 and String(t3["marker"]) == "",
		"§4: a tab that fits shows a pager (%d) or a scroller (%d)" % [t3["pager"], t3["scrollers"]])
	mp.call("_close_hero_window")


# ── §5 — THE EMPTY CORE SLOT'S WORDS (IB §0.3) ───────────────────────────────
# **BATCH LJ §2 — the core slots are the Runes tab's first row of cards**, under its head *CORE RUNES — n of 3 slots*;
# an empty one is a `hero_slot_empty` panel reading *— empty —*, and HN §2.6's line, where he holds no core rune, is
# read in the first of them (the row says where a core rune comes from, in its own room). The core row's empties are
# those laid between the CORE RUNES head and the RUNES head below it.
func _core_empties(w: Node) -> Array:
	var out: Array = []
	if w == null:
		return out
	var core_y := -1.0
	var runes_y := -1.0
	for c in w.get_children():
		if c is Label and String((c as Label).text).begins_with("CORE RUNES — "):
			core_y = (c as Label).position.y
		elif c is Label and String((c as Label).text).begins_with("RUNES — "):
			runes_y = (c as Label).position.y
	for c in w.get_children():
		if c.has_meta("hero_slot_empty") and core_y >= 0.0 and runes_y > core_y \
				and (c as Control).position.y > core_y and (c as Control).position.y < runes_y:
			var said := ""
			for k in c.get_children():
				if k is Label:
					said = String((k as Label).text)
			out.append(said)
	return out


func _s5_the_empty_slot() -> void:
	print("\n§5 — an empty core slot reads `%s`" % EMPTY_ROW)
	_new_run()
	var mp := await _to_map()
	var m: Dictionary = _run.party[1]
	m["engines"] = []
	m["runes"] = []
	mp.call("_open_rune_panel", 1)
	await Gate.frames(self, 3)
	var e1: Array = _core_empties(_window(mp))
	var tx: Array = _texts(_window(mp))
	print("    no core rune held: the core row's empty slots read %s" % [e1])
	ok(e1.size() == int(_run.ENGINE_SLOTS) and e1.slice(1).all(func(t): return t == EMPTY_ROW) and not tx.has(OLD_ROW),
		"§5: a hero holding no core rune drew %d `%s` rows of %d, or the old words" % [e1.size(), EMPTY_ROW, int(_run.ENGINE_SLOTS)])
	ok(not e1.is_empty() and String(e1[0]) == HN_LINE and tx.count(HN_LINE) == 1,
		"§5: HN §2.6's line does not stand in the first empty core slot where he holds no core rune (%s)" % [e1])
	# One core rune slotted: one fewer empty slot, each reading `— empty —`, and HN's line gone.
	mp.call("_close_hero_window")
	var core: Dictionary = Runes.build(Runes.engine_rune_id(String(Classes.class_engines("mage")[0])))
	core["equipped"] = true
	m["engines"] = [core]
	await Gate.frames(self, 2)
	mp.call("_open_rune_panel", 1)
	await Gate.frames(self, 3)
	var e2: Array = _core_empties(_window(mp))
	var tx2: Array = _texts(_window(mp))
	ok(e2.size() == int(_run.ENGINE_SLOTS) - 1 and e2.all(func(t): return t == EMPTY_ROW) and not tx2.has(HN_LINE),
		"§5: one slotted drew %d empty rows (want %d), or HN's line still follows" % [e2.size(), int(_run.ENGINE_SLOTS) - 1])
	mp.call("_close_hero_window")


# ── §6a — THE WALKERS' ONE HELPER, AT THE LONGEST AND THE EMPTIEST ───────────
# IA's standing rule: a re-point opens the longest case, not the shortest. The road walkers
# answer every hero's screen through `Gate.answer_hero_draft`, and a road deals what it deals,
# so the two ends are constructed here: THE LONGEST, the elite's looter at the cap — both
# sections and the bench step — TAKEN (check_gp's and check_gv's answer) and DECLINED
# (check_gj's and check_hk's); THE EMPTIEST, a rune alone with its cache empty, let go.
func _s6a_the_helper() -> void:
	print("\n§6a — the walkers' one helper, at the longest screen and the emptiest")
	for take in [true, false]:
		_new_run()
		var m: Dictionary = _run.party[0]
		var guard := 0
		while not _run.ability_slots_full(m) and guard < 20:
			guard += 1
			if not _run.award_draft_pick(m):
				break
			_run.take_draft_ability(m, String(_run.draft_choice(m)[0]))
		var owes_card: bool = _run.ability_slots_full(m) and _run.award_draft_pick(m)
		var cands: Array = _run.roll_rune_candidates(m)
		_run.queue_rune_pick(m, cands)
		ok(owes_card and not cands.is_empty() and int(m["rune_picks_owed"]) == 1,
			"§6a: the premise — the Warrior is not at the cap owing a card and a rune")
		var pool0: int = _run.owned_ability_names(m).size()
		var mp := await _to_map()
		var hd: Node = Gate.hero_draft(mp)
		# BATCH LJ §1 — both sections are his two rows on the one screen (`pick_row`), read by meta.
		ok(hd != null and int(hd.get_meta("hero_draft")) == 0 and _rows(hd) == ["0:draft", "0:rune"],
			"§6a: the longest screen did not open with both sections (%s)" % [_rows(hd)])
		var a: Dictionary = await Gate.answer_hero_draft(self, mp, take)
		var rn := String(a.get("rune", ""))
		ok(bool(a.get("confirmed", false)) and rn != "" and _run.party_rune_names().has(rn)
				and int(m["rune_picks_owed"]) == 0 and int(m["draft_picks_owed"]) == 0,
			"§6a: the helper did not answer the longest screen (take %s): %s" % [take, a])
		if take:
			var card := String(a.get("card", ""))
			var bench := String(a.get("bench", ""))
			ok(card != "" and bench != "" and _run.loadout_ability_names(m).has(card)
					and _run.benched_ability_names(m).has(bench)
					and _run.owned_ability_names(m).size() == pool0 + 1,
				"§6a: at the cap the helper did not take the card and bench a carried one: %s" % [a])
		else:
			ok(bool(a.get("declined", false)) and String(a.get("bench", "")) == ""
					and (m.get("draft_refused", []) as Array).is_empty()  # feat/party-picks: a decline refuses nothing
					and _run.owned_ability_names(m).size() == pool0,
				"§6a: the helper did not decline the card at the cap: %s" % [a])
	# THE EMPTIEST: a rune alone, the cache empty.
	_new_run()
	var mE: Dictionary = _run.party[1]
	var cE: Array = _run.roll_rune_candidates(mE)
	_run.queue_rune_pick(mE, cE)
	var worn: Array = []
	for id in Runes.eligible_ids(mE, []):
		worn.append(Runes.build(String(id)))
	mE["runes"] = worn
	ok(Runes.pool_empty_for(mE) and (_run.rune_choice(mE) as Array).is_empty()
			and int(mE.get("draft_picks_owed", 0)) == 0,
		"§6a: the premise — the Mage's screen is not a rune alone with an empty cache")
	var mp2 := await _to_map()
	var hd2: Node = Gate.hero_draft(mp2)
	ok(hd2 != null and _rows(hd2) == ["1:rune"] and Gate.has_text(hd2, "Rune · from the cache"),
		"§6a: the emptiest screen did not open as a rune section alone (%s)" % [_rows(hd2)])
	var b: Dictionary = await Gate.answer_hero_draft(self, mp2, true)
	ok(bool(b.get("confirmed", false)) and bool(b.get("let_go", false))
			and String(b.get("card", "")) == "" and int(mE["rune_picks_owed"]) == 0,
		"§6a: the helper did not let the empty cache go: %s" % [b])
	ok(int(Gate.draft_census.get("at the cap, a card benched", 0)) >= 1
			and int(Gate.draft_census.get("an empty cache let go", 0)) >= 1,
		"§6a: the helper's census did not count the longest and the emptiest: %s" % [Gate.draft_census])


# ── §9 — THE PLAYER'S FILES ──────────────────────────────────────────────────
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
