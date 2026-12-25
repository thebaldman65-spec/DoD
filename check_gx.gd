extends SceneTree

# ══════════════════════════════════════════════════════════════════════════════
# BATCH GX — A RUNE SITTING OUT SAYS SO
#
# **GV GATED THIRTY-FIVE RUNES ON THEIR ENGINE AND LEFT THE SLOT UNSAID.** A
# rune bought while its engine was slotted is already past the offer's door;
# unequip the engine afterwards and it sits in one of the three ordinary slots
# paying nothing, with nothing on any screen saying why. **GT solved the same
# defect one layer down** for a benched CARD — its tell names which rune brings
# it back, on the hero sheet and the map's Kit panel — and this gate asserts the
# same tell one layer up, in GT's own words, on the three surfaces that show a
# HELD rune.
#
# **BATCH LJ — THE SURFACES MOVED, THE QUESTION DID NOT.** The pouch is the hero
# window's Runes tab (`_open_rune_panel` opens it there): a worn rune is a tile
# whose text is its rule, or GX's sentence in its place, and whose hover holds the
# whole of both. The kit preview opened from a draft is the same window READ-ONLY
# (`_open_kit_preview`, meta `hero_window_ro`): a worn rune is a tile under the
# RUNES head, which is its state. The card's ✦ count is a Label now (`held_marker`,
# `✦ n held, not worn`), not a door, and the Runes button is gone — the card's foot
# button is Loadout (`loadout_button`), bound to `_open_loadout_panel`.
#
# **WHAT THIS GATE IS NOT ABOUT.** No rune is retuned, re-authored or retired;
# the payload is still applied at the spawn and every read site still refuses
# for want of the engine exactly as GV left it. §6 asserts that, because a tell
# that quietly became a mechanic is the failure this batch could commit.
#
# **THE NEGATIVE ANCHORS ARE PAIRED.** Every "this does not say it sits out"
# arm stands beside a "this does" arm on the same surface and the same frame —
# a gate that only ever asserts an absence passes on a screen that draws
# nothing at all (CW §1).
# ══════════════════════════════════════════════════════════════════════════════

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SCRATCH_PROFILE := "user://gx_profile.json"
const SCRATCH_RELICS := "user://gx_relics.json"

# GT's sentence, and the clause GX keeps from it. **PINNED AS LITERALS HERE**
# so a reworded note is a red rather than a silent second phrasing.
const GT_HEAD := "Sits out of every fight while the"
const GX_NOTE_LINES := ["Sits out of every fight while the",
	"Still worn: the slot stays filled.",
	"Unequipping the rune frees the slot."]
const GT_NOTE_LINES := ["Sits out of every fight while the",
	"Still carried: the slot stays counted.",
	"Benching the card frees the slot."]
# The hand-broken ceiling GT measured for the same tooltip (`run_state.gd`).
const NOTE_LINE_CEILING := 44
# The map's three rune slots: 92 px wide, pitched 96 apart (`map_screen.gd`).
const SLOT_W := 92.0
const SLOT_PITCH := 96.0
# The marker the map slot draws for a worn rune that pays nothing.
const SLOT_MARK := "○ "
# A rune that reads NO engine, as the paired positive control on every arm that
# asserts a tell is absent. Beastmaster scope, ungated (GV's third group).
const CONTROL_RUNE := "shared_hide"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _gated: Array = []
var _ungated: Array = []


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH GX — A RUNE SITTING OUT SAYS SO")
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before anything is drawn")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_scratch_files()
	_populations()
	Engine.max_fps = 0
	_s1_the_predicate()
	_s2_the_slot_measures()
	await _s3_the_three_surfaces()
	await _s3c_the_battle_log()
	await _s4_the_pouch_with_six_held()
	_s5_the_sentence()
	await _s6_nothing_was_retuned()
	_s7_the_players_files()
	Engine.time_scale = 1.0
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────────

func _scratch_files() -> void:
	Profile.save_path = SCRATCH_PROFILE
	if FileAccess.file_exists(SCRATCH_PROFILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_PROFILE))
	Profile.loaded = false
	Profile.data = {}
	Relics.save_path = SCRATCH_RELICS
	var rf := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	rf.store_string("[]")
	rf.close()
	Relics.loaded = false


# **THE POPULATIONS ARE DERIVED, NEVER TYPED.** The gated set is
# `Runes.ENGINE_READ`'s own keys and the ungated set is every other live
# ordinary rune in `runes.json` — so a row added or dropped moves this gate's
# counts rather than slipping past a hand-written list (EA §5).
func _populations() -> void:
	for id in Runes.ENGINE_READ:
		_gated.append(String(id))
	_gated.sort()
	var data: Dictionary = Runes._load()
	for id2 in data:
		var e: Dictionary = data[id2]
		if String(e.get("retired", "")) != "":
			continue
		if String(e.get("engine", "")) != "":
			continue
		if Runes.ENGINE_READ.has(String(id2)):
			continue
		_ungated.append(String(id2))
	_ungated.sort()


func _seat_party() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.party[i]["awakened"] = true
		_run.party[i]["spec"] = ""
		_run.party[i]["engines"] = []
		_run.party[i]["runes"] = []
	_run.specs_chosen = true
	_run.active = true


# Seat `idx` wearing `rune_id` in an ordinary slot, holding the engine that rune
# reads, with that engine slotted or not. **THE RUNE IS EQUIPPED IN BOTH ARMS**
# — the batch is about a rune already past the offer's door.
func _dress(idx: int, rune_id: String, engine_in: bool, extra: Array = []) -> void:
	var pid := Runes.engine_read(rune_id)
	var erid := Runes.engine_rune_id(pid)
	var engines: Array = []
	if erid != "":
		var er: Dictionary = Runes.build(erid)
		er["equipped"] = engine_in
		engines.append(er)
	var runes: Array = []
	var r: Dictionary = Runes.build(rune_id)
	r["equipped"] = true
	runes.append(r)
	for x in extra:
		var xr: Dictionary = Runes.build(String(x))
		xr["equipped"] = true
		runes.append(xr)
	_run.party[idx]["engines"] = engines
	_run.party[idx]["runes"] = runes


func _labels(n: Node, out: Array) -> void:
	# A tile's words are a RichTextLabel since LQ (its keywords drawn): collected beside the Labels, read by `_shown`.
	if n is Label or n is RichTextLabel:
		out.append(n)
	for c in n.get_children():
		_labels(c, out)


# What a label shows: a Label's text, or a RichTextLabel's parsed text (a RichTextLabel since LQ, its keywords drawn;
# its `.text` is BBCode).
func _shown(c: Control) -> String:
	return String((c as RichTextLabel).get_parsed_text()) if c is RichTextLabel else String(c.get("text"))


# A label's font size: a RichTextLabel's is `normal_font_size` (since LQ), a Label's `font_size`.
func _fsize(c: Control) -> int:
	return c.get_theme_font_size("normal_font_size" if c is RichTextLabel else "font_size")


func _label_with(n: Node, needle: String) -> Control:
	var all: Array = []
	_labels(n, all)
	for l in all:
		if _shown(l).contains(needle):
			return l
	return null


# **EXACT, NOT CONTAINING, AND THE DIFFERENCE IS LOAD-BEARING.** GT's own card
# chip reads `<card> — sits out`, which CONTAINS the state column's whole text,
# so a substring finder would let a benched CARD satisfy a rune's arm and would
# also break the rune arm's paired negative on any hero holding one. The state
# column is asked for by its exact text (EU: exact-match sweeps and containment
# are different questions, and this is the one that needs exact).
func _label_exact(n: Node, text: String) -> Control:
	var all: Array = []
	_labels(n, all)
	for l in all:
		if _shown(l) == text:
			return l
	return null


func _buttons(n: Node, out: Array) -> void:
	if n is Button:
		out.append(n)
	for c in n.get_children():
		_buttons(c, out)


func _button(n: Node, text: String) -> Button:
	var all: Array = []
	_buttons(n, all)
	for b in all:
		if String((b as Button).text) == text:
			return b
	return null


func _inside_scroll(n: Node) -> bool:
	var p: Node = n.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false


func _first_scroll(n: Node) -> ScrollContainer:
	if n is ScrollContainer:
		return n
	for c in n.get_children():
		var s := _first_scroll(c)
		if s != null:
			return s
	return null


# BATCH LJ — and the read-only window (z 90) the draft's kit preview opens.
# BATCH LJ §2 — the lowest edge the window draws: every visible Control of it (its back,
# full-screen, aside), so the reading is where its content ends on the 864-unit screen.
var _foot_who := ""


# What a control DRAWS: its rect, or for a label the lines of its text within it. A tile's text
# label given its words before its width has a rect far taller than the lines it draws
# (nothing is drawn there and it takes no click); the reading is the text, not the rect.
func _drawn_rect(c: Control) -> Rect2:
	var r := c.get_global_rect()
	if c is Label:
		r.size.y = minf(r.size.y, (c as Label).get_minimum_size().y)
	return r


func _drawn_bottom(ov: Node) -> float:
	var foot := 0.0
	_foot_who = ""
	var stack: Array = [] if ov == null else Array(ov.get_children())
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Control and not n.is_queued_for_deletion() and (n as Control).is_visible_in_tree() \
				and not (n is ColorRect and (n as Control).size.y >= 864.0):
			var e := _drawn_rect(n as Control).end.y
			if e > foot:
				foot = e
				_foot_who = "%s '%s' at %s" % [n.get_class(), String(n.get("text")) if n.get("text") != null else "",
					str(_drawn_rect(n as Control))]
		for c in n.get_children():
			stack.append(c)
	return foot


func _close_overlays(mp: Node) -> void:
	for z in [60, 90]:
		var ov: Node = Gate.overlay(mp, z)
		while ov != null:
			ov.free()
			ov = Gate.overlay(mp, z)
	mp._rune_panel_for = -1
	mp._loadout_panel_for = -1


# **THE RUNE SLOTS OF ONE SEAT, FOUND BY THE DOOR THEY OPEN AND NOT BY THEIR
# FACE.** A button read by the text it is EXPECTED to carry is invisible to a
# button carrying the WRONG text: the arm simply finds nothing and reports the
# absence, so the width arm beside it never runs at all. That is how `slotword`
# — the face the §2 measurement ruled out, put back — first printed the same
# FAIL lines as deleting the tell outright, proving nothing the other control
# had not. Found this way, the width is measured on whatever the slot drew.
#
# **BATCH HR §2 — AND THE NAMEPLATE'S MARKER OPENS THE SAME PANEL, SO IT IS NOT A
# SLOT.** The count of runes a hero holds unworn is a button on his nameplate bound to
# the same door, `_open_rune_panel(seat)`, and HEAD's sweep counted it: every gated
# rune read four slot buttons with its engine out — the engine rune held unworn, so
# the marker drawn — and three with it in (HR's recon, 42 lines). The marker carries
# the `held_marker` meta; it is left out here and asked for by itself (`_held_marker`),
# so the slot count stays the slot count and the marker's own arm stands beside it.
#
# **BATCH LJ — THE MARKER IS A LABEL AND THE RUNES BUTTON IS GONE.** Neither is a button
# bound to `_open_rune_panel` any more; the card's foot button is Loadout, bound to
# `_open_loadout_panel`. The exclusion is kept, re-pointed at the foot button, so a door
# on the card that someday opens the Runes tab is not read as a slot; the slot count
# (`rune_slots()` buttons, below) is what proves the sweep found the slots and no more.
func _slot_buttons(mp: Node, seat: int) -> Array:
	var all: Array = []
	_buttons(mp, all)
	var out: Array = []
	for b in all:
		if (b as Button).has_meta("held_marker") or (b as Button).has_meta("loadout_button"):
			continue
		for c in (b as Button).pressed.get_connections():
			var cb: Callable = c["callable"]
			if cb.get_method() == "_open_rune_panel" and cb.get_bound_arguments() == [seat]:
				out.append(b)
				break
	return out


# The card's held count for one seat — or null when none is drawn. **BATCH LJ §3: a
# LABEL now** (`held_marker`, its meta the count), on the row under the rune slots, and
# not a door; it is found by its meta and by the seat its card tags it with (`hero_card`,
# IH §6), never by its words. A Button carrying the meta would be the door LJ took away,
# so the walk reads every Control and the caller asks which kind it found.
func _held_marker(mp: Node, seat: int) -> Control:
	var stack: Array = [mp]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is Control and not n.is_queued_for_deletion() and (n as Control).has_meta("held_marker") \
				and int((n as Control).get_meta("hero_card", -1)) == seat:
			return n
		for c in n.get_children():
			stack.append(c)
	return null


# ── BATCH LJ §2 — THE HERO WINDOW's TILES ──────────────────────────────────
# A rune on the Runes tab is a tile (a Button, or a Panel when read-only) carrying
# `hero_tile` = its name; its first label is the name, the label under it the text —
# the rule, or GX's sentence in its place — cut to the tile by whole words with an
# ellipsis where it was cut; its hover is the whole of both.
func _tile(ov: Node, name: String) -> Control:
	var stack: Array = [ov]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null or n.is_queued_for_deletion():
			continue
		if n is Control and (n as Control).has_meta("hero_tile") and String((n as Control).get_meta("hero_tile")) == name:
			return n
		for c in n.get_children():
			stack.append(c)
	return null


# The tile's text under its name: a RichTextLabel since LQ (its keywords drawn), a Label before.
func _tile_desc(t: Node) -> Control:
	if t == null:
		return null
	for c in t.get_children():
		if (c is Label or c is RichTextLabel) and (c as Control).position.y > 10.0:
			return c
	return null


# Is `shown` the text `full`, flattened — whole, or cut by whole words with an ellipsis?
func _cut_of(shown: String, full: String) -> bool:
	var flat := full.replace("\n", " ")
	if shown == flat:
		return true
	return shown.ends_with("…") and shown.length() > 1 and flat.begins_with(shown.trim_suffix("…"))


# The section head a node of the window is drawn under — the last of the three heads
# (`CORE RUNES — `, `RUNES — `, `HELD, NOT WORN — `) whose top is at or above it.
func _section_of(ov: Node, t: Control) -> String:
	var best := ""
	var best_y := -1.0
	if ov == null or t == null:
		return best
	var ty := t.get_global_rect().position.y
	for c in ov.get_children():
		if not (c is Label):
			continue
		var tx := String((c as Label).text)
		for h in ["CORE RUNES — ", "RUNES — ", "HELD, NOT WORN — "]:
			if tx.begins_with(String(h)):
				var hy := (c as Label).get_global_rect().position.y
				if hy <= ty and hy > best_y:
					best_y = hy
					best = String(h).trim_suffix(" — ")
	return best


func _engine_rune_name(rune_id: String) -> String:
	return String(Runes.config(Runes.engine_rune_id(Runes.engine_read(rune_id))).get("name", ""))


# ── §1 — THE PREDICATE, OVER ITS WHOLE DERIVED POPULATION ───────────────────

func _s1_the_predicate() -> void:
	print("\n§1 — which worn runes sit out, over every live ordinary rune")
	# **BATCH HC §2 — 36 AND 24: LAYERED AEGIS IS A ROW.** Its card is the
	# Devout's enabler and leaves with Conviction, and a cache's answer never asks
	# the requirement, so it joined `Runes.ENGINE_READ`. The populations are still
	# derived from the table and the file (`_populations`); these two lines are
	# the ruling's count, and they move only when a row does.
	# **BATCH HE §1 — 43 AND 17: SEVEN RULED ROWS.** Long Fuse, Killing Cold,
	# Deep Cold, Long Poison, Mirror Guard, Slaughterhouse and Bared Plate read a
	# status or a stance no class kit lays (or a price only one engine gives), and
	# the designer gated each on its engine. Each read site asks the engine too, so
	# each sits out without it, and every arm below walks them as rows.
	# **BATCH HF — 42 AND 33: LONG POISON LEFT THE TABLE AND FIFTEEN RUNES CAME IN
	# BESIDE IT.** HF §6 un-gated Long Poison (Snare Trap, in every Hunter's kit,
	# lays the Poison it reads), and HF §1-§4 authored fifteen class runes that
	# read no engine, so neither sits out for want of one: 17 + 1 + 15.
	# **BATCH HO §3 — 42 AND 35: THE CREST'S TWO.** Tithe and Fellowship are live,
	# are not engine runes and read no engine, so this gate's ungated population
	# holds them: a crest rune sits out for no engine, and never for a hero's (it
	# is worn by the crest). 17 + 1 + 15 + 2.
	# **BATCH HP §2/§3 — 42 AND 37: THE CREST'S FOUR.** Empty Pulpit, Dead Air and
	# Dirge are live crest runes that read no engine, and Fellowship is retired, so
	# the crest's share is four: 17 + 1 + 15 + 4.
	# **BATCH LP §4 — 41 AND 44: THE SLAUGHTERHOUSE LEFT THE TABLE, AND FOUR RUNES SIT OUT FOR WANT OF A BUILDER, NOT AN ENGINE.**
	# It moved to Bleed's gate (`Runes.MECHANIC_READ`) with Red Sacrament, Seared Veins and Pale Prey: each sits out while no one
	# here has a card or a core rune equipped that builds Bleed, which `sits_out` asks only when it is passed what is built
	# (`check_lp` §4 drives it at every door). Asked with no builders, as below, none of the four sits out for any engine set.
	# **BATCH LT — 40 AND 45: LONG FUSE LEFT OVERBURN's ROW FOR BURN's GATE** (`Runes.MECHANIC_READ`, the designer kept it, 21 Dec);
	# asked with no builders it sits out for no engine set. Found unrepaired at LU (feat/shared-mechanics), whose three new
	# payoff rows were already ungated (they read no engine) and move neither count.
	ok(_gated.size() == 40, "§1: %d gated runes — the table holds 40 (GV's 35, HC's Layered Aegis and HE's seven less Long Poison, the Slaughterhouse and Long Fuse)" % _gated.size())
	# **BATCH JG §3 — 42 AND 38: COMMUNION.** Worn by the crest, so it sits out for no hero's engine: 17 + 1 + 15 + 5.
	# **BATCH KB — 40: COMMON FOE AND POUNCE**, ordinary since KB and reading no engine: 17 + 1 + 15 + 2 + 5.
	# **BATCH LV — 51**: LV's five class runes and Breaking Tide, none of which reads an engine.
	ok(_ungated.size() == 51, "§1: %d ungated live ordinary runes — 51 since LV (HE's 17, Long Poison, HF's fifteen, KB's two, the crest's six, LP's four that feed on Bleed, Long Fuse and LV's five)" % _ungated.size())
	# THE GATED FORTY-THREE: out without the engine, in with it. Both arms.
	var out_without := 0
	var in_with := 0
	for rid in _gated:
		var pid := Runes.engine_read(rid)
		ok(pid != "", "§1: %s is in ENGINE_READ with no engine named" % rid)
		ok(Runes.sits_out(rid, []), "§1: %s does not sit out for a hero holding no engine" % rid)
		if Runes.sits_out(rid, []):
			out_without += 1
		ok(not Runes.sits_out(rid, [pid]), "§1: %s still sits out with %s slotted" % [rid, pid])
		if not Runes.sits_out(rid, [pid]):
			in_with += 1
		# AND IT IS THE OFFER'S OWN ANSWER, INVERTED — one predicate, not two.
		ok(Runes.sits_out(rid, []) == (not Runes.offerable(rid, [])),
			"§1: %s reads differently through `sits_out` and `offerable`" % rid)
		# A HERO HOLDING SOME OTHER ENGINE IS NOT HOLDING THIS ONE.
		var other := "old_gods" if pid != "old_gods" else "mercy"
		ok(Runes.sits_out(rid, [other]), "§1: %s does not sit out for a hero holding only %s" % [rid, other])
	ok(out_without == _gated.size() and in_with == _gated.size(),
		"§1: %d of %d sit out with the engine out and %d of %d pay with it in" % [
			out_without, _gated.size(), in_with, _gated.size()])
	# THE PAIRED POSITIVE: the other 17 never sit out, on any engine set —
	# **BATCH HB: ON ANY SET THAT FIELDS A PET.** Four of them need a companion
	# (`Runes.COMPANION_READ`), and a hero holding the engine that dismisses the
	# pet fields none, so those four sit out beside it and for nobody else; the
	# other thirteen never sit out at all (HE §1 took seven into the table, none a
	# companion rune). Both halves on every rune.
	# **BATCH HF — FIVE, AND TWENTY-EIGHT**: Tusk and Bristle adds Aper to the
	# companion card, so it needs a companion too and is the pet gate's fifth row;
	# the other twenty-eight never sit out on an engine set. (Burning Ground sits
	# out beside a worn Vow of Silence — a RUNE, not an engine, so these sets never
	# ask it; `check_hf` §4 drives that pair.)
	var never := 0
	var pet_out := 0
	for uid in _ungated:
		var s_none: bool = Runes.sits_out(uid, [])
		var s_all: bool = Runes.sits_out(uid, ["old_gods", "mercy", "pack"])
		var s_dis: bool = Runes.sits_out(uid, ["old_gods", "mercy", "pack", "lethal_aim"])
		var fits: bool = not s_none and not s_all and s_dis == Runes.reads_companion(uid)
		ok(fits, "§1: %s is ungated and reads as sitting out (%s), or beside the dismisser it reads %s where it %s a companion" % [
			uid, "empty set" if s_none else "a set with a pet", s_dis,
			"needs" if Runes.reads_companion(uid) else "needs no"])
		if fits:
			never += 1
		if s_dis:
			pet_out += 1
	ok(never == _ungated.size() and pet_out == 5,
		"§1: %d of %d ungated runes never sit out on a set that fields a pet, and %d sit out beside the dismisser — the five that need a companion" % [
			never, _ungated.size(), pet_out])
	# AN ENGINE RUNE IS NOT AN ORDINARY ONE AND NEVER SITS OUT.
	for spec in ["beastmaster", "occultist", "holy", "arcanist"]:
		var erid := Runes.engine_rune_id(Classes.engine_of_spec(spec))
		if erid == "":
			continue
		ok(not Runes.sits_out(erid, []), "§1: the engine rune %s reads as sitting out" % erid)
	print("    %d gated runes out in the empty arm and paying in the held arm; %d ungated never out" % [
		out_without, never])


# ── §2 — THE MAP SLOT'S FACE, MEASURED ──────────────────────────────────────

func _s2_the_slot_measures() -> void:
	print("\n§2 — the map's rune slot: why the face is a marker and not a word")
	var f: Font = ThemeDB.fallback_font
	var widest := {"name": 0.0, "mark": 0.0, "paren": 0.0, "dash": 0.0, "sits": 0.0}
	var who := {}
	for rid in _gated:
		var n := String(Runes.config(rid).get("name", ""))
		var forms := {"name": n, "mark": SLOT_MARK + n, "paren": "%s (out)" % n,
			"dash": "%s — out" % n, "sits": "%s — sits out" % n}
		for k in forms:
			var w: float = f.get_string_size(String(forms[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			if w > float(widest[k]):
				widest[k] = w
				who[k] = String(forms[k])
	ok(float(widest["name"]) <= SLOT_W,
		"§2: the widest gated name is %.0f px, over the %.0f-px slot" % [widest["name"], SLOT_W])
	ok(float(widest["mark"]) <= SLOT_W,
		"§2: the marker form is %.0f px (%s), over the %.0f-px slot" % [
			widest["mark"], who.get("mark", ""), SLOT_W])
	# THE NEGATIVE HALF, AND IT IS WHY THE FACE IS A MARKER: every word form
	# overflows. Paired with the two positives above, on the same measurement.
	for k2 in ["paren", "dash", "sits"]:
		ok(float(widest[k2]) > SLOT_W,
			"§2: the %s form fits the slot at %.0f px — the marker is no longer the only face that fits" % [
				k2, widest[k2]])
	print("    font 10, widest of the gated: name %.0f, marker %.0f, (out) %.0f, — out %.0f, — sits out %.0f; the slot is %.0f px, pitched %.0f" % [
		widest["name"], widest["mark"], widest["paren"], widest["dash"], widest["sits"], SLOT_W, SLOT_PITCH])


# ── §3 — THE THREE SURFACES, DRIVEN, IN BOTH ARMS ───────────────────────────

func _s3_the_three_surfaces() -> void:
	print("\n§3 — the pouch, the map's slot and the hero sheet, engine out and engine in")
	_seat_party()
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 10)
	var mp: Node = current_scene
	ok(Gate.scene_name(self) == "Map", "§3: the map is not on screen (%s)" % Gate.scene_name(self))
	if Gate.scene_name(self) != "Map":
		return
	var seat := 0
	var pouch_said := 0
	var pouch_quiet := 0
	var slot_said := 0
	var slot_quiet := 0
	var marker_out := 0
	var marker_in := 0
	var cut_tells := 0
	# EVERY ONE OF THE THIRTY-FIVE, ON THE POUCH AND ON THE MAP'S SLOT, IN BOTH
	# ARMS. The pouch is the surface the brief names as the one that matters.
	for rid in _gated:
		var rname := String(Runes.config(rid).get("name", ""))
		var ername := _engine_rune_name(rid)
		var note: String = _run.rune_sits_out_note(rid)
		for engine_in in [false, true]:
			_dress(seat, rid, engine_in)
			_close_overlays(mp)
			await Gate.frames(self, 2)
			mp._draw_screen()
			await Gate.frames(self, 2)
			var arm := "engine in" if engine_in else "engine out"
			# THE MAP'S SLOT BUTTON, before anything is opened — the slot the
			# rune is in, whatever face it drew.
			var slots: Array = _slot_buttons(mp, seat)
			ok(slots.size() == _run.rune_slots(),
				"§3 %s (%s): %d rune slot buttons — %d expected" % [
					rid, arm, slots.size(), _run.rune_slots()])
			# HR §2 — THE PAIRED POSITIVE: with the engine out its rune is held unworn,
			# so the card counts one; with it in, nothing waits and no marker draws.
			# BATCH LJ §3 — the count is a Label reading `✦ 1 held, not worn`, not a door.
			var mk: Control = _held_marker(mp, seat)
			if engine_in and mk == null:
				marker_in += 1
			elif not engine_in and mk is Label and int(mk.get_meta("held_marker")) == 1 \
					and String((mk as Label).text) == "✦ 1 held, not worn":
				marker_out += 1
			var face: Button = null
			for b in slots:
				if String((b as Button).text).contains(rname):
					face = b
					break
			ok(face != null, "§3 %s (%s): no rune slot draws %s at all" % [rid, arm, rname])
			if face != null:
				# **THE WIDTH IS MEASURED IN BOTH ARMS AND ON WHATEVER THE SLOT
				# DREW**, which is the arm that catches a face the §2
				# measurement ruled out: the 92 is a MINIMUM, so an overlong
				# face grows the button past the 96-px pitch and lies over its
				# neighbour rather than clipping.
				ok(face.size.x <= SLOT_PITCH,
					"§3 %s (%s): the slot drawing `%s` is %.0f px wide, over the %.0f-px pitch" % [
						rid, arm, face.text, face.size.x, SLOT_PITCH])
				if engine_in:
					ok(String(face.text) == rname,
						"§3 %s (%s): the map's slot reads `%s`, not the rune's bare name" % [
							rid, arm, face.text])
					if String(face.text) == rname:
						slot_quiet += 1
				else:
					ok(String(face.text) == SLOT_MARK + rname,
						"§3 %s (%s): the map's slot reads `%s`, not the marked name" % [
							rid, arm, face.text])
					if String(face.text) == SLOT_MARK + rname:
						slot_said += 1
					var tip := String(face.tooltip_text)
					ok(tip.contains(note) and tip.contains(ername),
						"§3 %s (%s): the slot's tooltip does not carry the sentence and the engine rune" % [rid, arm])
			# THE POUCH — BATCH LJ §2: the hero window's Runes tab, where `_open_rune_panel` opens it.
			mp._open_rune_panel(seat)
			await Gate.frames(self, 3)
			var ov: Node = Gate.overlay(mp, 60)
			ok(ov != null and String(ov.get_meta("tab", "")) == "runes",
				"§3 %s (%s): the pouch (the hero window's Runes tab) did not open" % [rid, arm])
			if ov == null:
				continue
			# BATCH IA §3 — RE-TUNED, THE QUESTION UNMOVED: the pouch's rows carry no ✦ any
			# more — the WORN section says what is worn — so a row is the rune's name and then
			# its rule, or GX's sentence in its place. The hero sheet's row lost its ✦ too, at IE §4.
			# BATCH LJ §2 — RE-POINTED, THE QUESTION UNMOVED: the row is the rune's TILE under the
			# RUNES head; its name is its first label, and the label under it is its rule, or GX's
			# sentence in its place (flattened, cut to the tile by whole words); the hover holds both whole.
			var tile: Control = _tile(ov, rname)
			var desc: Control = _tile_desc(tile)
			var shown := _shown(desc) if desc != null else ""
			var tip := String(tile.tooltip_text) if tile != null else ""
			var own_rule := Runes.shown_desc(Runes.build(rid))
			var told := shown.begins_with(GT_HEAD)
			var ordinary := desc != null and _cut_of(shown, own_rule)
			ok(tile != null and _section_of(ov, tile) == "RUNES",
				"§3 %s (%s): the Runes tab draws no tile for %s under its RUNES head (%s)" % [
					rid, arm, rname, _section_of(ov, tile)])
			if engine_in:
				ok(not told and ordinary and not tip.contains(GT_HEAD),
					"§3 %s (%s): the pouch does not show the rune's own rule" % [rid, arm])
				if not told and ordinary and not tip.contains(GT_HEAD):
					pouch_quiet += 1
			else:
				ok(told and not ordinary,
					"§3 %s (%s): the pouch row does not say the rune is sitting out" % [rid, arm])
				if told:
					pouch_said += 1
					ok(shown.contains(ername),
						"§3 %s: the pouch row does not name the engine rune that brings it back" % rid)
					ok(_cut_of(shown, note),
						"§3 %s: the pouch row is not the one sentence, flattened (whole, or cut where the tile ends): `%s`" % [rid, shown])
					ok(not shown.contains("\n"),
						"§3 %s: the pouch row carries a raw line break" % rid)
					# AND THE HOVER HOLDS THE WHOLE SENTENCE, line breaks and all, and the rune's own rule.
					ok(tip.contains(note) and tip.contains(own_rule),
						"§3 %s: the tile's hover does not carry the whole sentence and the rune's own rule" % rid)
					if shown != note.replace("\n", " "):
						cut_tells += 1
			_close_overlays(mp)
			await Gate.frames(self, 1)
	ok(pouch_said == _gated.size() and pouch_quiet == _gated.size(),
		"§3: the pouch said it for %d of the gated with the engine out and stayed quiet for %d of them with it in" % [
			pouch_said, pouch_quiet])
	ok(slot_said == _gated.size() and slot_quiet == _gated.size(),
		"§3: the map's slot marked %d of the gated with the engine out and left %d of them bare with it in" % [
			slot_said, slot_quiet])
	ok(marker_out == _gated.size() and marker_in == _gated.size(),
		"§3: the card counted the held engine rune (a `✦ 1 held, not worn` label) for %d of the gated with the engine out, and drew no marker for %d of them with it in — of %d" % [
			marker_out, marker_in, _gated.size()])
	print("    the Runes tab said it for %d of %d with the engine out (%d of them cut where the tile ends, whole on the hover); the card's count read `✦ 1 held, not worn` for %d" % [
		pouch_said, _gated.size(), cut_tells, marker_out])
	# THE UNGATED CONTROL, ON THE SAME SURFACES AND THE SAME FRAME: a rune with
	# no engine to wait on is never marked, whatever the hero's slots hold.
	var cr: Dictionary = Runes.build(CONTROL_RUNE)
	cr["equipped"] = true
	_run.party[seat]["engines"] = []
	_run.party[seat]["runes"] = [cr]
	_close_overlays(mp)
	await Gate.frames(self, 2)
	mp._draw_screen()
	await Gate.frames(self, 2)
	var cname := String(cr["name"])
	ok(_button(mp, cname) != null and _button(mp, SLOT_MARK + cname) == null,
		"§3: the ungated control %s is marked on the map's slot with no engine held" % CONTROL_RUNE)
	mp._open_rune_panel(seat)
	await Gate.frames(self, 3)
	var cov: Node = Gate.overlay(mp, 60)
	# BATCH LJ §2 — its tile on the Runes tab: the rule under the name, and on the hover.
	var ctile: Control = _tile(cov, cname) if cov != null else null
	var cdesc: Control = _tile_desc(ctile)
	ok(ctile != null and cdesc != null and _cut_of(_shown(cdesc), Runes.shown_desc(cr))
			and String(ctile.tooltip_text).contains(Runes.shown_desc(cr)),
		"§3: the ungated control does not show its own rule in the pouch")
	ok(cov != null and _label_with(cov, GT_HEAD) == null and ctile != null
			and not String(ctile.tooltip_text).contains(GT_HEAD),
		"§3: the ungated control is told it sits out")
	_close_overlays(mp)
	await Gate.frames(self, 2)
	# AND A GATED RUNE THE HERO HAS NOT EQUIPPED — in the pouch, not in a slot —
	# is not marked either: the tell is about a slot that is paying nothing.
	var unworn: Dictionary = Runes.build(_gated[0])
	unworn["equipped"] = false
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the rune is the FIRST of the gated by id, so a
	# row added to or dropped from GV's table re-selects it; every line about it names it.
	var unworn_s := "the first gated rune by id, %s (%s)" % [
		(String(_gated[0]) if not _gated.is_empty() else "none"), String(unworn.get("name", ""))]
	_run.party[seat]["engines"] = []
	_run.party[seat]["runes"] = [unworn]
	ok((_run.sitting_out_rune_names(_run.party[seat]) as Array).is_empty(),
		"§3: a gated rune sitting in the pouch unequipped is reported as sitting out — %s" % unworn_s)
	_close_overlays(mp)
	await Gate.frames(self, 2)
	mp._open_rune_panel(seat)
	await Gate.frames(self, 3)
	var uov: Node = Gate.overlay(mp, 60)
	# BATCH LJ §2 — held, it is a tile under HELD, NOT WORN; no tile and no hover says it sits out.
	var utile: Control = _tile(uov, String(unworn["name"])) if uov != null else null
	ok(uov != null and _label_with(uov, GT_HEAD) == null and utile != null
			and not String(utile.tooltip_text).contains(GT_HEAD),
		"§3: an unequipped gated rune is told it sits out — %s" % unworn_s)
	ok(utile != null and _section_of(uov, utile) == "HELD, NOT WORN",
		"§3: the unequipped gated rune is not drawn in the pouch at all — %s" % unworn_s)
	_close_overlays(mp)
	await Gate.frames(self, 2)
	# THE KIT PREVIEW, ONE RUNE PER ENGINE, BOTH ARMS — the hero sheet's rune block until IH §3.
	await _s3b_the_kit_preview(seat)


# BATCH IH §3 — RE-POINTED, THE QUESTION UNMOVED: the read-only list of his runes says a worn rune
# sits out, with GX's sentence, and stays quiet while it pays. The hero sheet's rune block was that
# list until IH §3; the kit preview carries the state on the line itself, so a line's state and its
# reason are one line, and its sentence hangs on that line.
# BATCH LJ §2 — RE-POINTED, THE QUESTION UNMOVED: from a draft the kit preview is the hero window
# READ-ONLY (`_open_kit_preview`, `hero_window_ro`). Its Runes tab draws the worn rune as a tile under
# the RUNES head (its state), with nothing pressable; the tile's text is the rule, or GX's sentence in
# its place, and the hover is the rule with the sentence under it. (The Peddler's flat list,
# `scripts/kit_preview.gd`, is not a draft surface, and `check_ia` §3g reads it.)
func _s3b_the_kit_preview(seat: int) -> void:
	var per_engine := {}
	for rid in _gated:
		var pid := Runes.engine_read(rid)
		if not per_engine.has(pid):
			per_engine[pid] = rid
	var per_s := "the first gated rune by id for each engine: %s" % str(per_engine)
	ok(per_engine.size() == 12, "§3: %d engines in GV's table — twelve expected" % per_engine.size())
	var said := 0
	var quiet := 0
	for pid2 in per_engine:
		var rid2 := String(per_engine[pid2])
		var rname := String(Runes.config(rid2).get("name", ""))
		var ername := _engine_rune_name(rid2)
		var note: String = _run.rune_sits_out_note(rid2)
		for engine_in in [false, true]:
			_dress(seat, rid2, engine_in)
			change_scene_to_file("res://scenes/map.tscn")
			await Gate.frames(self, 6)
			var mp: Node = current_scene
			# BATCH LJ §2 — FROM A DRAFT THE PREVIEW IS THE HERO WINDOW, READ-ONLY: it opens on
			# Abilities, and its Runes tab is one press of the tab the player presses.
			var kp0: Node = mp.call("_open_kit_preview", seat)
			await Gate.frames(self, 2)
			var tab: Button = null
			var tbs: Array = []
			if kp0 != null:
				_buttons(kp0, tbs)
			for tb in tbs:
				if String((tb as Button).get_meta("hero_tab", "")) == "runes":
					tab = tb
			if tab != null:
				tab.emit_signal("pressed")
				await Gate.frames(self, 2)
			var kp: Node = null
			for c in mp.get_children():
				if c is Control and not c.is_queued_for_deletion() and (c as Control).has_meta("hero_window_ro") \
						and int((c as Control).get_meta("hero_window_ro")) == seat and String(c.get_meta("tab", "")) == "runes":
					kp = c
			var arm := "engine in" if engine_in else "engine out"
			var row: Control = _tile(kp, rname) if kp != null else null
			var desc: Control = _tile_desc(row)
			var line := _shown(desc) if desc != null else ""
			# THE STATE FIRST — the tile's state is the head it is drawn under, RUNES (worn); and a read-only
			# tile is a Panel, nothing pressable.
			ok(row != null and desc != null and _section_of(kp, row) == "RUNES" and not (row is BaseButton),
				("§3 %s (%s): the kit preview (the read-only window's Runes tab) does not draw the worn rune's tile under RUNES, unpressable" % [rid2, arm]) + " — %s" % per_s)
			if row == null:
				_close_overlays(mp)
				continue
			var sits := line.begins_with(GT_HEAD)
			var tip := String(row.tooltip_text)
			var own_rule := Runes.shown_desc(Runes.build(rid2))
			if engine_in:
				ok(not sits, ("§3 %s (%s): the kit preview says a paying rune sits out" % [rid2, arm]) + " — %s" % per_s)
				ok(tip == "%s\n%s" % [rname, own_rule] and _cut_of(line, own_rule),
					("§3 %s (%s): the kit preview hangs a sits-out note on a paying rune, or does not show its rule" % [rid2, arm]) + " — %s" % per_s)
				if not sits:
					quiet += 1
			else:
				ok(sits, ("§3 %s (%s): the kit preview's tile does not say it sits out" % [rid2, arm]) + " — %s" % per_s)
				ok(tip.ends_with("\n\n" + note) and note.contains(ername) and _cut_of(line, note),
					("§3 %s (%s): the kit preview's tile does not carry the sentence naming %s" % [rid2, arm, ername]) + " — %s" % per_s)
				# THE HOVER STILL SHOWS THE RUNE'S OWN RULE — the list is read to study a loadout.
				ok(tip.begins_with("%s\n%s" % [rname, own_rule]),
					("§3 %s: the kit preview dropped the rune's own rule" % rid2) + " — %s" % per_s)
				if sits:
					said += 1
			_close_overlays(mp)
			await Gate.frames(self, 1)
	ok(said == 12 and quiet == 12,
		("§3: the kit preview said it for %d of 12 engines and stayed quiet for %d of 12" % [said, quiet]) + " — %s" % per_s)
	print("    the pouch, the map's slot and the kit preview each said it in the engine-out arm and stayed quiet in the engine-in arm")


# ── §3c — THE BATTLE LOG'S ROLL CALL ────────────────────────────
#
# **THE FOURTH SURFACE, AND THE ONE THE CARD LAYER HAS NO COUNTERPART FOR.** A
# card that sits out is absent from the fight, so GT had nothing to mark in the
# log; a rune that sits out is still equipped and still has its payload applied,
# so the spawn named it in the log of a fight it paid nothing in. Driven through
# a real spawn rather than read off the source: the roll call is built inside
# `battle.gd`'s hero loop and there is no other way to see what it holds.

func _s3c_the_battle_log() -> void:
	print("\n§3c — the battle log's opening roll call")
	var rid := ""
	for g in _gated:
		if Runes.engine_read(g) == "old_gods":
			rid = g
			break
	ok(rid != "", "§3c: no Occultist rune found")
	if rid == "":
		return
	var rname := String(Runes.config(rid).get("name", ""))
	var pick_s := "%s (%s), the first gated rune by id that reads old_gods" % [rid, rname]
	var ername := _engine_rune_name(rid)
	for engine_in in [false, true]:
		var erid := Runes.engine_rune_id("old_gods")
		var er: Dictionary = Runes.build(erid)
		er["equipped"] = engine_in
		var r: Dictionary = Runes.build(rid)
		r["equipped"] = true
		var scene: Node = await Gate.spawn(self, ["occultist", "", "", ""],
			{"party": {0: {"engines": [er], "runes": [r]}}})
		var arm := "engine in" if engine_in else "engine out"
		var roll: Array = scene.get("_rune_roll_call")
		var mine: Array = roll.filter(func(l): return String(l).contains(rname))
		ok(mine.size() == 1,
			("§3c %s: the roll call names %s %d times — once expected" % [arm, rname, mine.size()]) + " — %s" % pick_s)
		if mine.size() != 1:
			scene.queue_free()
			await Gate.frames(self, 2)
			continue
		var line := String(mine[0])
		if engine_in:
			# THE PAIRED POSITIVE: with the engine in the line is the bare one it
			# has always been, so the arm below cannot pass on a log that simply
			# stopped naming runes.
			ok(line.ends_with(": " + rname),
				("§3c %s: the roll call marks a rune that is paying (%s)" % [arm, line]) + " — %s" % pick_s)
			ok(not line.to_lower().contains("sits out"),
				("§3c %s: the roll call says a paying rune sits out" % arm) + " — %s" % pick_s)
		else:
			# The note opens with a capital, so the needle is case-folded here
			# and NOT in the paired arm above, where a bare line must contain
			# no form of the words at all.
			ok(line.to_lower().contains("sits out"),
				("§3c %s: the roll call does not say the rune sits out (%s)" % [arm, line]) + " — %s" % pick_s)
			ok(line.contains(ername),
				("§3c %s: the roll call does not name %s (%s)" % [arm, ername, line]) + " — %s" % pick_s)
			ok(line.begins_with(String(scene.get("heroes")[0].unit_name) + ": " + rname),
				("§3c %s: the roll call's line no longer opens `<hero>: <rune>` (%s)" % [arm, line]) + " — %s" % pick_s)
			# **AND IT IS THE NOTE'S OWN WORDS, NOT A FOURTH PHRASING.** The
			# tail is built from `rune_sits_out_note`; asserting it against
			# that function is what makes the log part of the one sentence
			# rather than a second thing to keep in step.
			# **BATCH HL §2 — ITS FIRST SENTENCE, NOT ITS FIRST TWO LINES.** A core
			# rune's name wears "(core)" and takes a line of its own under the 44-
			# character ceiling, so the first two lines stopped being the first
			# sentence. The tail is re-derived here, not read off the function the
			# battle calls: the note's lines, joined, up to the first that ends a
			# sentence — which must still name the core rune and say it is not
			# equipped.
			var nl: PackedStringArray = String(_run.rune_sits_out_note(rid)).split("\n")
			var first := PackedStringArray()
			for piece in nl:
				first.append(String(piece))
				if String(piece).ends_with("."):
					break
			var sentence := " ".join(first)
			ok(line.ends_with(" — %s" % sentence) and sentence.contains(ername)
					and sentence.ends_with("is not equipped."),
				("§3c %s: the roll call's tail is not the note's first sentence (%s)" % [arm, line]) + " — %s" % pick_s)
			print("    %s" % line)
		scene.queue_free()
		await Gate.frames(self, 2)



# ── §4 — THE POUCH WITH SIX HELD AND TWO SITTING OUT ────────────────────────
#
# **A TELL ADDED TO A LIST THAT ALREADY OVERFLOWED IS WORTH MEASURING.** GT
# found this panel's Close button drew off the 864-unit screen for all sixty pairs
# of one class's engines before it fixed the layout; GX puts a two-line sentence
# into rune rows that were one line. The brief asks what the pouch measures with
# six runes held and two sitting out, so that is what this drives.

func _s4_the_pouch_with_six_held() -> void:
	print("\n§4 — the pouch with six runes held and two sitting out")
	_seat_party()
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 10)
	var mp: Node = current_scene
	if Gate.scene_name(self) != "Map":
		ok(false, "§4: the map is not on screen (%s)" % Gate.scene_name(self))
		return
	var seat := 0
	# SIX RUNES HELD — the pouch's own worst case, since three is the slot cap
	# and elite drops have no cap on what is CARRIED. Two of them are gated and
	# worn, so two sit out; the engine they read is held and unequipped.
	var gated_two: Array = []
	for rid in _gated:
		if Runes.engine_read(rid) == "old_gods" and gated_two.size() < 2:
			gated_two.append(rid)
	# BATCH IN §4 — THE PICKS, NAMED (IM §0.8): the two sitting out are the FIRST two gated
	# runes by id that read old_gods, and the filler the FIRST four ungated by id, so a
	# rune added, dropped or re-gated re-selects them — and every rune's text is part of
	# what the pouch measures. Every line about the six says which six they are.
	var gated_two_s := "the first two gated runes by id that read old_gods, %s" % str(gated_two)
	ok(gated_two.size() == 2, "§4: %d Occultist runes found for the two sitting out — %s" % [gated_two.size(), gated_two_s])
	var others: Array = _ungated.slice(0, 4)
	var pick_s := "%s; the first four ungated by id, %s" % [gated_two_s, str(others)]
	ok(others.size() == 4, "§4: %d filler runes — four expected — %s" % [others.size(), pick_s])
	var pinned := Rect2()
	var have_pin := false
	var rows := {}
	for engine_in in [true, false]:
		var erid := Runes.engine_rune_id("old_gods")
		var er: Dictionary = Runes.build(erid)
		er["equipped"] = engine_in
		var held: Array = []
		for k in gated_two.size():
			var r: Dictionary = Runes.build(String(gated_two[k]))
			r["equipped"] = true
			held.append(r)
		for m in others.size():
			var o: Dictionary = Runes.build(String(others[m]))
			o["equipped"] = m == 0
			held.append(o)
		_run.party[seat]["engines"] = [er]
		_run.party[seat]["runes"] = held
		ok(held.size() == 6, "§4: %d runes held — six expected — %s" % [held.size(), pick_s])
		var sitting: Array = _run.sitting_out_rune_names(_run.party[seat])
		ok(sitting.size() == (0 if engine_in else 2),
			"§4: %d runes sit out with the engine %s — %d expected — %s" % [
				sitting.size(), "in" if engine_in else "out", 0 if engine_in else 2, pick_s])
		_close_overlays(mp)
		await Gate.frames(self, 2)
		mp._open_rune_panel(seat)
		await Gate.frames(self, 4)
		var ov: Node = Gate.overlay(mp, 60)
		ok(ov != null, "§4: the pouch did not open with six held — %s" % pick_s)
		if ov == null:
			continue
		var arm := "engine in" if engine_in else "engine out"
		# CLOSE IS GT'S RULE AND IT STILL HOLDS: on the screen, in one place,
		# and not inside the scroller where text can carry it off.
		var close: Button = _button(ov, "Close")
		ok(close != null, "§4 (%s): the pouch drew no Close button — %s" % [arm, pick_s])
		if close == null:
			continue
		var cr := close.get_global_rect()
		if not have_pin:
			pinned = cr
			have_pin = true
		ok(cr.position.x >= 0.0 and cr.position.y >= 0.0 and cr.end.x <= 1536.0 and cr.end.y <= 864.0,
			"§4 (%s): Close is not wholly on the 1536 x 864 screen (%s) — %s" % [arm, str(cr), pick_s])
		ok(cr == pinned, "§4 (%s): Close moved to %s from %s — %s" % [arm, str(cr), str(pinned), pick_s])
		ok(not _inside_scroll(close), "§4 (%s): Close is inside a scroller — %s" % [arm, pick_s])
		# BATCH LJ §2 — THE RUNES TAB DOES NOT SCROLL (held runes page, eight a page), so the
		# reading is how far down the 864-unit screen the window draws, and the scroller it had is absent.
		ok(_first_scroll(ov) == null, "§4 (%s): the Runes tab draws a scroller — it pages, it does not scroll — %s" % [arm, pick_s])
		rows[arm] = [_drawn_bottom(ov), 864.0]
		# AND THE PLAYER LEAVES THROUGH IT.
		close.emit_signal("pressed")
		await Gate.frames(self, 2)
		ok(Gate.overlay(mp, 60) == null and int(mp._rune_panel_for) == -1,
			"§4 (%s): pressing Close did not close the pouch — %s" % [arm, pick_s])
	# THE MEASUREMENT THE BRIEF ASKED FOR, PRINTED RATHER THAN ASSERTED — a
	# height is a reading, and pinning it would red on any later layout change.
	for a2 in ["engine in", "engine out"]:
		if rows.has(a2):
			print("    six held, %s: the Runes tab draws down to y %.0f of the %.0f-px screen%s" % [
				a2, rows[a2][0], rows[a2][1],
				"" if float(rows[a2][0]) <= float(rows[a2][1]) else " — past its foot"])
	if rows.has("engine in") and rows.has("engine out"):
		print("    the two runes sitting out move the window's foot %.0f px (a tile's text is cut to the tile; the hover holds the rest)" % [
			float(rows["engine out"][0]) - float(rows["engine in"][0])])
	print("    Close at %s in both arms" % str(pinned))
	await _s4b_the_panels_worst_case(mp, seat, gated_two, others, pinned)
	_close_overlays(mp)
	await Gate.frames(self, 2)


# **AND GT's OWN WORST CASE, WITH GX's TEXT ON TOP OF IT.** Six ordinary runes
# is the brief's case; the panel's MEASURED worst case is a class holding all
# six of its engine runes, each drawn with its whole rule — that is the
# combination GT found Close 422 px below the screen for. Driving the two
# together is the only reading that says whether a tell added to a list that
# already overflowed put it back over.
func _s4b_the_panels_worst_case(mp: Node, seat: int, gated_two: Array, others: Array,
		pinned: Rect2) -> void:
	var six: Array = Classes.class_engines("mage").map(
		func(pid): return Runes.engine_rune_id(String(pid)))
	ok(six.size() == 6, "§4: the Mage holds %d engine runes — six expected" % six.size())
	var engines: Array = []
	for k in six.size():
		var er: Dictionary = Runes.build(String(six[k]))
		# THE ARCANIST'S IS SLOTTED SECOND, so the two Resonance runes below
		# sit out while five other rules are drawn at full length.
		er["equipped"] = k < 2
		engines.append(er)
	# Two RESONANCE runes worn, and the Arcanist's engine NOT among the slotted
	# two, so both sit out on a panel already holding six rules.
	var res: Array = []
	for g in _gated:
		if Runes.engine_read(g) == "resonance" and res.size() < 2:
			res.append(g)
	# BATCH IN §4 — THE PICKS, NAMED (IM §0.8): the two sitting out are the FIRST two gated
	# runes by id that read resonance, beside §4's first four ungated, so a rune added,
	# dropped or re-gated re-selects them; every line about the panel says which they are.
	var pick_s := "the first two gated runes by id that read resonance, %s; the first four ungated by id, %s" % [
		str(res), str(others)]
	ok(res.size() == 2, "§4: %d Resonance runes found — %s" % [res.size(), pick_s])
	var arc := Runes.engine_rune_id("resonance")
	for e in engines:
		if String((e as Dictionary).get("id", "")) == arc:
			(e as Dictionary)["equipped"] = false
	var runes: Array = []
	for r2 in res:
		var rr: Dictionary = Runes.build(String(r2))
		rr["equipped"] = true
		runes.append(rr)
	for m in others.size():
		var o: Dictionary = Runes.build(String(others[m]))
		o["equipped"] = m == 0
		runes.append(o)
	_run.party[seat]["engines"] = engines
	_run.party[seat]["runes"] = runes
	var sitting: Array = _run.sitting_out_rune_names(_run.party[seat])
	ok(sitting.size() == 2,
		"§4: %d runes sit out on the panel's worst case — two expected — %s" % [sitting.size(), pick_s])
	_close_overlays(mp)
	await Gate.frames(self, 2)
	mp._open_rune_panel(seat)
	await Gate.frames(self, 5)
	var ov: Node = Gate.overlay(mp, 60)
	ok(ov != null, "§4: the pouch did not open on the worst case — %s" % pick_s)
	if ov == null:
		return
	var close: Button = _button(ov, "Close")
	ok(close != null, "§4 (worst case): the pouch drew no Close button — %s" % pick_s)
	if close == null:
		return
	var cr := close.get_global_rect()
	ok(cr.position.x >= 0.0 and cr.position.y >= 0.0 and cr.end.x <= 1536.0 and cr.end.y <= 864.0,
		"§4 (worst case): Close is not wholly on the 1536 x 864 screen (%s) — %s" % [str(cr), pick_s])
	ok(cr == pinned, "§4 (worst case): Close moved to %s from %s — %s" % [str(cr), str(pinned), pick_s])
	ok(not _inside_scroll(close), "§4 (worst case): Close is inside a scroller — %s" % pick_s)
	# THE TELL IS DRAWN, WHOLE, INSIDE THE SCROLLER — the paired positive, so
	# "Close is fine" cannot be satisfied by a panel that drew no tell at all.
	# BATCH LJ §2 — RE-POINTED: the tell is the worn tile's text (GX's sentence in place of the rule),
	# drawn wholly on the screen the window does not scroll, at the size every other tile's text is
	# drawn at — the first ungated filler's worn tile is the yardstick — and whole on the tile's hover.
	var yard: Control = _tile_desc(_tile(ov, String(Runes.config(String(others[0])).get("name", "")))) if not others.is_empty() else null
	var yard_size: int = _fsize(yard) if yard != null else -1
	var screen := Rect2(0, 0, 1536, 864)
	var sitting_ids := {}
	for rw in runes:
		sitting_ids[String((rw as Dictionary).get("name", ""))] = String((rw as Dictionary).get("id", ""))
	var told := 0
	for nm in sitting:
		var t: Control = _tile(ov, String(nm))
		var l: Control = _tile_desc(t)
		ok(l != null and _shown(l).begins_with(GT_HEAD), "§4 (worst case): %s is not told it sits out" % nm)
		if l == null or not _shown(l).begins_with(GT_HEAD):
			continue
		ok(screen.encloses(t.get_global_rect()) and screen.encloses(_drawn_rect(l))
				and String(t.tooltip_text).contains(_run.rune_sits_out_note(String(sitting_ids.get(nm, "")))),
			"§4 (worst case): %s's tell is drawn off the 1536 x 864 screen, or its hover lacks the whole sentence (tile %s, text %s)" % [
				nm, str(t.get_global_rect()), str(_drawn_rect(l))])
		ok(yard_size > 0 and _fsize(l) == yard_size,
			"§4 (worst case): %s's tell is drawn at size %d, not the %d every other rune's text is — the text was shrunk" % [
				nm, _fsize(l), yard_size])
		told += 1
	ok(told == 2, "§4 (worst case): %d of 2 tells drawn — %s" % [told, pick_s])
	# BATCH LJ §2 — no scroller to measure: how far down the screen the window draws.
	var foot := _drawn_bottom(ov)
	ok(_first_scroll(ov) == null and foot <= 864.0,
		"§4 (worst case): the Runes tab scrolls, or draws past the 864-unit screen (to y %.0f, %s) — %s" % [foot, _foot_who, pick_s])
	print("    the panel's worst case — six engine rules and six runes, two sitting out: the Runes tab draws down to y %.0f of 864, no scroller" % foot)
	print("    Close at %s on the worst case too" % str(cr))
	close.emit_signal("pressed")
	await Gate.frames(self, 2)
	ok(Gate.overlay(mp, 60) == null and int(mp._rune_panel_for) == -1,
		"§4 (worst case): pressing Close did not close the pouch — %s" % pick_s)


# ── §5 — THE SENTENCE IS GT'S, AND THERE IS ONLY ONE OF IT ──────────────────

func _s5_the_sentence() -> void:
	print("\n§5 — one phrasing, GT's, and the 44-character break it was written to")
	var note: String = _run.rune_sits_out_note(_gated[0])
	var note_s := "the note of %s, the first gated rune by id" % (String(_gated[0]) if not _gated.is_empty() else "none")
	for line in GX_NOTE_LINES:
		ok(note.contains(String(line)), ("§5: the rune note has lost the line \"%s\"" % line) + " — %s" % note_s)
	# IT OPENS WITH GT'S OWN CLAUSE, WORD FOR WORD.
	ok(note.begins_with(GT_HEAD), "§5: the rune note does not open with GT's clause" + " — %s" % note_s)
	var card_note: String = _run.sits_out_note("Divine Plea")
	ok(card_note.begins_with(GT_HEAD), "§5: GT's card note no longer opens with its own clause")
	for line2 in GT_NOTE_LINES:
		ok(card_note.contains(String(line2)), "§5: GT's card note has lost the line \"%s\"" % line2)
	# THE TWO DIFFER ONLY IN THEIR NOUNS — a rune is worn and unequipped, a card
	# is carried and benched. **PAIRED**: the shared clause is asserted present
	# above and the divergent clauses are asserted to differ here, so a batch
	# that collapsed the two into one sentence reds, and so does one that
	# reworded the shared half.
	ok(not note.contains("Benching") and not note.contains("stays counted"),
		"§5: the rune note carries the card's own nouns" + " — %s" % note_s)
	ok(not card_note.contains("Unequipping") and not card_note.contains("stays filled"),
		"§5: the card note carries the rune's own nouns")
	# EVERY LINE UNDER THE HAND-BROKEN CEILING, OVER EVERY ENGINE IN THE TABLE.
	var longest := ""
	for rid in _gated:
		for l in String(_run.rune_sits_out_note(rid)).split("\n"):
			ok(String(l).length() <= NOTE_LINE_CEILING,
				"§5: \"%s\" is %d characters, over the %d the tooltip was broken to" % [
					l, String(l).length(), NOTE_LINE_CEILING])
			if String(l).length() > longest.length():
				longest = String(l)
	ok(longest.length() > 0, "§5: no note line was measured")
	# AND IT NAMES A REAL ENGINE RUNE FOR EVERY ONE OF THE THIRTY-FIVE, never
	# the fallback. The fallback is kept and is asserted to be reachable.
	var named := 0
	for rid2 in _gated:
		var ername := _engine_rune_name(rid2)
		ok(ername != "" and String(_run.rune_sits_out_note(rid2)).contains(ername),
			"§5: %s's note does not name its engine rune" % rid2)
		if ername != "":
			named += 1
	ok(named == _gated.size(), "§5: %d of %d notes name a real engine rune" % [named, _gated.size()])
	# BATCH HL §2: the fallback says *core rune*, as every screen does.
	ok(String(_run.rune_sits_out_note("no_such_rune")).contains("core rune it needs"),
		"§5: the note's fallback clause is unreachable")
	print("    the longest line of the gated: %d characters — \"%s\"" % [longest.length(), longest])


# ── §6 — NOTHING WAS RETUNED ────────────────────────────────────────────────
#
# **THE ONE THING THIS BATCH COULD HAVE DONE WRONG.** GV's ruling 3 named four
# options — leave it, sit it out with a note, unequip it automatically, or let
# it be sold — and GX takes the SECOND. A tell that quietly unequipped the rune,
# freed its slot or moved a magnitude would be a different ruling built under
# this one's name.

func _s6_nothing_was_retuned() -> void:
	print("\n§6 — the tell moved no magnitude, no slot and no state")
	# **BATCH HC §1 — THE CLERIC'S SEAT, BECAUSE THE RUNE IS A CLERIC'S.** This
	# stood at the Warrior's seat with `spec = "occultist"` below, which reached
	# an Occultist rune only because the spec scope matched the LINEAGE and never
	# the class. The scope is the class now, so the rune is dressed on the class
	# it belongs to and the paired positive asks the question it always asked.
	var seat := SEATS.find("cleric")
	_seat_party()
	var rid := ""
	for g in _gated:
		if Runes.engine_read(g) == "old_gods":
			rid = g
			break
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the rune is the FIRST gated rune by id that
	# reads old_gods, so a rune added, dropped or re-gated re-selects it; every line about
	# it names it.
	var pick_s := "the first gated rune by id that reads old_gods, %s" % (rid if rid != "" else "none")
	ok(rid != "", "§6: no Occultist rune found — %s" % pick_s)
	if rid == "":
		return
	for engine_in in [true, false]:
		_dress(seat, rid, engine_in)
		var m: Dictionary = _run.party[seat]
		var arm := "engine in" if engine_in else "engine out"
		# THE RUNE IS STILL EQUIPPED AND STILL FILLS ITS SLOT.
		ok(bool((m["runes"][0] as Dictionary).get("equipped", false)),
			"§6 (%s): the rune was unequipped — %s" % [arm, pick_s])
		var worn := 0
		for r in m.get("runes", []):
			if bool((r as Dictionary).get("equipped", false)):
				worn += 1
		ok(worn == 1, "§6 (%s): %d runes worn — the slot did not stay filled — %s" % [arm, worn, pick_s])
		# ITS PAYLOAD IS STILL APPLIED — the refusal is inside the read site,
		# where GV put it, and this batch did not move it to the spawn.
		var cfg := {"unit_name": "probe", "max_hp": 100, "attack": 100}
		Talents.apply_payload(cfg, (m["runes"][0] as Dictionary)["payload"], 1,
			{"learned": {}, "member": m})
		var fields: Array = []
		for k in cfg:
			if String(k).begins_with("rune_"):
				fields.append(String(k))
		ok(not fields.is_empty(),
			"§6 (%s): the rune's payload wrote no `rune_` field — the spawn stopped applying it — %s" % [arm, pick_s])
		# AND ITS AUTHORED TERMS ARE BYTE-UNCHANGED.
		var e: Dictionary = Runes.config(rid)
		var built: Dictionary = Runes.build(rid)
		ok(int(built["price"]) == int(e["price"]) and String(built["desc"]) == String(e["desc"]),
			"§6 (%s): %s's price or text moved" % [arm, rid])
	# THE OFFER'S OWN DOORS ARE UNTOUCHED: a gated rune is still unofferable with
	# the engine out and offerable with it in, which is GV's gate, not GX's.
	var pid := Runes.engine_read(rid)
	ok(not Runes.offerable(rid, []) and Runes.offerable(rid, [pid]),
		"§6: GV's offer gate reads differently under GX — %s" % pick_s)
	# THE PEDDLER AND THE CACHE NEED NO TELL AND GOT NONE — a gated rune cannot
	# be OFFERED while the engine is out, so a tell there could never render.
	# Asserted through the doors themselves rather than by reading the screens.
	_dress(seat, rid, false)
	var m2: Dictionary = _run.party[seat]
	var elig: Array = Runes.eligible_ids(m2, Runes.owned_names(m2))
	var leaked: Array = []
	for g2 in _gated:
		if elig.has(g2):
			leaked.append(g2)
	ok(leaked.is_empty(),
		"§6: the offer pool hands %d gated runes to a hero with no engine slotted (%s) — %s" % [
			leaked.size(), str(leaked.slice(0, 3)), pick_s])
	# PAIRED POSITIVE: with the engine in, its own runes ARE in the pool, so the
	# emptiness above is the gate and not an empty pool.
	_dress(seat, rid, true)
	var m3: Dictionary = _run.party[seat]
	m3["spec"] = "occultist"
	var elig2: Array = Runes.eligible_ids(m3, Runes.owned_names(m3))
	var back := 0
	for g3 in _gated:
		if elig2.has(g3):
			back += 1
	ok(back > 0, "§6: with the engine slotted no gated rune is offerable either — the arm proves nothing — %s" % pick_s)
	print("    the rune stays worn, its slot stays filled, its payload still applies, and GV's offer gate is unmoved")
	print("    the offer pool holds %d gated runes with the engine out and %d with it in" % [leaked.size(), back])


# ── §7 — THE PLAYER'S FILES ─────────────────────────────────────────────────

func _s7_the_players_files() -> void:
	for p in _player:
		var was: Array = _player[p]
		var has := FileAccess.file_exists(p)
		ok(has == bool(was[0]), "§7: %s exists as it did before the gate (%s)" % [p, has])
		ok(not has or FileAccess.get_file_as_bytes(p) == was[1],
			"§7: %s is byte for byte what it was" % p)
