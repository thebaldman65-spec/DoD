# Scratch harness, run as a SCENE (autoloads only exist in a scene run): build
# the MAP SCREEN against a real in-flight run and count what it drew. The
# scene-parse gate only proves map.tscn loads — with no active run it bounces
# straight to the main menu, so the lattice draw is never executed.
#   /Applications/Godot.app/Contents/MacOS/Godot --headless \
#       --path /Users/zipples/Documents/DoD/game --quit-after 600 \
#       res://check_map_screen.tscn
extends Node

var stage := 0
var frames := 0
var map_scene: Node = null
# BATCH EK §3 — set by the live tag drive in stage 3; gates the verdict line.
var _ek_tags_ok := false
# BATCH ES §4 — set by the live census drive in stage 3; gates the verdict line.
var _es_census_ok := false


func _ready() -> void:
	Run.sim_run = true          # never touch the real save
	Run.new_run()
	for i in Run.party.size():
		Run.party[i]["spec"] = ["berserker", "cryomancer", "inquisitor",
			"beastmaster"][i]
	Run.specs_chosen = true
	# BATCH FX — A SCRATCH PROFILE, NEVER THE PLAYER'S. This line wrote the real
	# `user://profile.json` on every battery since it was added: the flag was
	# already set, so each write was byte-identical and every md5 freeze read it
	# as untouched. The day the profile format moved (FX's v2 -> v3 fold) the
	# same call wrote the fold over the designer's file. The flag goes on a
	# scratch file now, which is also where the map screen reads it back.
	Profile.save_path = "user://check_map_screen_profile.json"
	Profile.loaded = false
	Profile.data = {}
	Profile.set_flag("run_framing_seen")   # skip the orientation card


func _process(_d: float) -> void:
	frames += 1
	if frames % 4 != 0:
		return
	match stage:
		0:
			_open("fresh zone, nothing entered   ")
		1:
			_close()
			for i in 6:
				var reach: Array = Run.reachable()
				Run.advance(int(reach[reach.size() - 1]))
			_open("standing on column 6          ")
		2:
			_close()
			while Run.slot_idx < Run.BOSS_SLOT - 1:
				var reach2: Array = Run.reachable()
				if reach2.is_empty():
					break
				Run.advance(int(reach2[0]))
			for m in Run.party:
				Run.award_upgrade_pick(m)
			_open("boss next, every hero owed one")
		3:
			var before: int = _tally(map_scene)["all"]
			# BATCH ID §1 — the upgrade owed opens the hero's own screen (its UPGRADES section);
			# the pick overlay that drew it until ID is retired. BATCH LJ — it is the ONE picks
			# screen now, every hero's owed rows on it (`_open_hero_draft`, opened for hero 0).
			map_scene._open_hero_draft(0)
			print("  the picks screen added %d nodes" % (int(_tally(map_scene)["all"]) - before))
			# BATCH LJ — the rune pouch is the hero window's Runes tab: `_open_rune_panel` opens it there.
			map_scene._open_rune_panel(1)
			var hw: Node = map_scene.get("_hero_window")
			print("  hero window opened without error on its '%s' tab" % (
				String(hw.get_meta("tab", "")) if hw != null else "(none)"))
			# **BATCH EG §2 — THE LOADOUT PANEL, DRAWN NOWHERE ELSE.** (BATCH LJ — it is the hero
			# window's Abilities tab now; `_open_loadout_panel` opens it there, a tile a card, and
			# the toggle below is the door a tile is bound to.) It is the
			# rune pouch's shape, so it inherits the rune pouch's hazard: a
			# Callable that does not bind and a row that overflows both fail at
			# DRAW time, where no source-level check can see them. Hero 1 is
			# given a pool with a BENCHED card first, so the panel renders both
			# row states and the CORE rows above them — a panel driven on an
			# empty pool would draw the header and nothing else and read as
			# passing.
			var lm: Dictionary = Run.party[1]
			var lpool: Array = Classes.spec_draft_pool(String(lm["spec"]))
			# BATCH GN — HELD TO WHAT FITS BESIDE THE LIVE OPENING. The class kit's
			# three count against the cap, so three earned cards on the
			# Cryomancer's five-slot opening leave him full with one benched, the
			# carry door rightly refused it back, and the census below never saw
			# a swap. He holds what fits — at least two, so the panel still draws
			# a carried row and a benched one.
			var lroom: int = Run.ability_slot_cap() - Run.ability_slots_used(
				{"key": lm["key"], "spec": lm["spec"], "bm_abilities": []})
			for nm in lpool.slice(0, mini(3, lroom)):
				Run.hold_ability(lm, String(nm), true)
			Run.unequip_earned_ability(lm, String(lpool[0]))
			var lbefore: int = _tally(map_scene)["all"]
			map_scene._open_loadout_panel(1)
			print("  loadout panel added %d nodes (%d held, %d carried, cap %d)" % [
				int(_tally(map_scene)["all"]) - lbefore,
				Run.earned_ability_names(lm).size(),
				Run.equipped_ability_names(lm).size(), Run.ability_slot_cap()])
			# BOTH DIRECTIONS THROUGH THE REAL TOGGLE, which is what proves the
			# bind rather than the layout.
			map_scene._toggle_loadout(1, String(lpool[0]))
			print("  ...carried again: %s" % str(
				Run.equipped_ability_names(lm).has(String(lpool[0]))))
			map_scene._toggle_loadout(1, String(lpool[0]))
			print("  ...benched again: %s  (pool still %d)" % [str(
				not Run.equipped_ability_names(lm).has(String(lpool[0]))),
				Run.earned_ability_names(lm).size()])
			# **BATCH ES §4 — THE TAG CENSUS, DRAWN AND MOVED.** A count that is
			# right in the source and never reaches a Label is DS's Heads Down
			# shape, and a Label that is drawn once and never redrawn on a swap
			# is the same defect one step later — both pass every static check in
			# the tree. `check_es` §4 drives the ARITHMETIC through the real
			# doors; this drives the SCREEN, which is the half only a scene run
			# can reach. The panel is re-opened by `_toggle_loadout` itself, so
			# the text below is whatever the live loadout produced.
			var es_line := _census_label(map_scene)
			print("  ES census line (card benched): '%s'" % es_line)
			map_scene._toggle_loadout(1, String(lpool[0]))
			var es_line2 := _census_label(map_scene)
			print("  ES census line (card carried): '%s'" % es_line2)
			var swapped: bool = Classes.card_tags(String(lpool[0])).is_empty()
			_es_census_ok = es_line != "" and es_line2 != "" \
				and (es_line != es_line2 or swapped)
			print("  ES census moved on the swap: %s%s" % [str(_es_census_ok),
				"  (the swapped card carries no tag)" if swapped else ""])
			map_scene._toggle_loadout(1, String(lpool[0]))
			_close()
			# BATCH BX §2 — THE DRAFT SCREEN, which like the lattice is only ever
			# EXECUTED here; **SINCE IB §2 IT WAS EACH HERO'S OWN**, drawn four times, once a
			# hero. **BATCH LJ — IT IS ONE SCREEN FOR EVERY HERO AGAIN, A ROW A HERO AND KIND,
			# PAGED BY WHOLE HEROES**, so it is drawn once and every page of it is turned, and
			# a row that overflows or a Callable that does not bind fails at DRAW time, where
			# no source-level check can see it.
			# ONE HERO AT THE CAP, so his section renders its DROP step. That
			# button and the modal it opens are drawn nowhere else, and a
			# Callable that does not bind fails at DRAW time.
			var capped: Dictionary = Run.party[0]
			var cap_pool: Array = Classes.spec_draft_pool(String(capped["spec"]))
			# BATCH GN — FILLED TO THE CAP OFF THE LIVE OPENING, which counts the
			# class kit; a fill off `core_slots` left him two over it.
			capped["bm_abilities"] = cap_pool.slice(0,
				Run.ability_slot_cap() - Run.ability_slots_used(
					{"key": capped["key"], "spec": capped["spec"], "bm_abilities": []}))
			for m2 in Run.party:
				Run.award_draft_pick(m2)
			_open("four heroes owed a draft      ")
			var d_before: int = _tally(map_scene)["all"]
			map_scene._open_hero_draft(0)
			var d_after: Dictionary = _tally(map_scene)
			print("  the picks screen, opened for the Warrior, added %d nodes, %d Buttons; %d picks owed" % [
				int(d_after["all"]) - d_before, int(d_after["btn"]), Run.owed_draft_picks()])
			# **BATCH EK §3 — THE TAG LINE, DRIVEN RATHER THAN ASSERTED.** A
			# vocabulary that renders on NOTHING passes every static check in
			# the tree — DS's Heads Down shape, where the code was right and the
			# behaviour was inert. This walks the drawn tree for Labels whose
			# text is a live tag line and requires one PER OFFERED CARD, so a
			# renderer that stops being called says so here and nowhere else —
			# **on each hero's own screen from IB §2 to LJ; on the ONE picks screen since
			# BATCH LJ, every page of it turned (`_picks_turn`)**, each page read off the
			# screen up — so a card on a page the screen cannot reach is a card short.
			var ek_offered := 0
			var ek_drawn: Array = []
			for i3 in Run.party.size():
				var ekq: Array = Run.party[i3].get("draft_candidates", [])
				if not ekq.is_empty():
					ek_offered += (ekq[0] as Array).size()
			map_scene._open_hero_draft(0)
			var ek_pages: int = (map_scene._picks_pages() as Array).size()
			for pg in ek_pages:
				if pg > 0:
					map_scene._picks_turn(1)
				var up: Node = map_scene.get("_draft_overlay")
				if up != null:
					ek_drawn.append_array(_tag_labels(up))
			var ek_ok: bool = ek_drawn.size() == ek_offered and ek_offered > 0
			print("  EK tag lines drawn: %d for %d offered cards over %d page(s) (%s)" % [
				ek_drawn.size(), ek_offered, ek_pages, "OK" if ek_ok else "MISMATCH"])
			print("  EK first tag line: '%s'" % (
				String(ek_drawn[0]) if not ek_drawn.is_empty() else ""))
			# **AND IT IS AN ASSERTION, NOT A REPORT.** This target carries no
			# failure counter — its whole verdict is the ONE line at the foot,
			# pinned as `expect` in `baselines.json` — so a MISMATCH has to take
			# that line away or `check_de` reads a mismatched run as a clean one.
			_ek_tags_ok = ek_ok and _es_census_ok
			# Stage a card on every hero and confirm each through the real door.
			for i2 in Run.party.size():
				var q: Array = Run.party[i2].get("draft_candidates", [])
				if not q.is_empty() and not q[0].is_empty():
					map_scene._stage_draft(i2, String(q[0][0]))
			print("  hero 0 at cap, decided BEFORE naming a drop: %s"
				% str(map_scene._draft_decided(0)))
			map_scene._open_hero_draft(0)
			var pre: int = _tally(map_scene)["all"]
			map_scene._open_drop_overlay(0, "draft",
				String((Run.party[0]["draft_candidates"] as Array)[0][0]),
				map_scene._stage_draft_drop.bind(0))
			print("  drop step added %d nodes" % (int(_tally(map_scene)["all"]) - pre))
			map_scene._stage_draft_drop(0,
				String((Run.party[0]["bm_abilities"] as Array)[0]))
			print("  ...decided AFTER: %s" % str(map_scene._draft_decided(0)))
			# BATCH LJ — ONE Done commits every hero's decided rows and leaves the undecided ones
			# owed: the four drafts are staged and go; the four upgrades (owed since case 2, never
			# staged) stay.
			map_scene._open_hero_draft(0)
			map_scene._confirm_hero_draft()
			var ups_owed := 0
			for m5 in Run.party:
				ups_owed += Run.pick_owed(m5, "upgrade")
			print("  confirmed with one Done; draft picks still owed: %d, upgrade picks left owed: %d" % [
				Run.owed_draft_picks(), ups_owed])
			_close()
			if _ek_tags_ok:
				print("check_map_screen: OK")
			elif not _es_census_ok:
				print("check_map_screen: TAG MISMATCH — the loadout panel's ES census did not draw or did not move on a swap")
			else:
				print("check_map_screen: TAG MISMATCH — the draft card drew no tag line")
			_drop_scratch_profile()
			get_tree().quit(0 if _ek_tags_ok else 1)
	stage += 1


func _open(label: String) -> void:
	map_scene = (load("res://scenes/map.tscn") as PackedScene).instantiate()
	add_child(map_scene)
	var c := _tally(map_scene)
	print("%s | %4d nodes  %3d Buttons  %3d edges  scroll %4.0f" % [
		label, int(c["all"]), int(c["btn"]), int(c["line"]), map_scene._map_scroll])


func _close() -> void:
	if map_scene != null and is_instance_valid(map_scene):
		map_scene.free()
	map_scene = null


# BATCH EK §3 — every Label in the drawn tree whose whole text is a tag line
# built out of `Classes.TAG_ORDER`. Derived from that constant rather than from
# a literal list, so a seventh tag is covered by doing nothing here.
func _tag_labels(n: Node) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is Label:
			var t := String((c as Label).text)
			if t != "":
				var ok := true
				for part in t.split(" · "):
					if not Classes.TAG_ORDER.has(String(part)):
						ok = false
						break
				if ok:
					out.append(t)
		out.append_array(_tag_labels(c))
	return out


# BATCH ES §4 — the loadout panel's census line, found by its own prefix rather
# than by position, so a re-laid panel does not silently stop being measured.
# Returns "" when nothing drew one, which is the reading that fails the verdict.
#
# **IT SKIPS A NODE QUEUED FOR DELETION, AND THAT IS THE WHOLE TRICK — WITHOUT
# IT THIS CHECK READS THE OLD PANEL AND PASSES ON A CENSUS THAT NEVER MOVED.**
# `_toggle_loadout` frees the overlay and opens a fresh one in the same call,
# and `queue_free()` is DEFERRED: until the frame ends both overlays are
# children of the map and the doomed one comes FIRST. A walk that took the
# first match would compare a panel against itself and report a moving count as
# green, which is the exact defect this drive exists to catch.
func _census_label(n: Node) -> String:
	for c in n.get_children():
		if c.is_queued_for_deletion():
			continue
		if c is Label and String((c as Label).text).begins_with("CARRIED BY TAG"):
			return String((c as Label).text)
		var deeper := _census_label(c)
		if deeper != "":
			return deeper
	return ""


func _tally(n: Node) -> Dictionary:
	var out := {"all": 0, "btn": 0, "line": 0}
	for c in n.get_children():
		out["all"] += 1
		if c is Button:
			out["btn"] += 1
		if c is Line2D:
			out["line"] += 1
		var sub := _tally(c)
		out["all"] += int(sub["all"])
		out["btn"] += int(sub["btn"])
		out["line"] += int(sub["line"])
	return out


# BATCH FX — the scratch profile goes, and the path goes back to the player's,
# so nothing that runs after this gate in one process inherits the redirect.
func _drop_scratch_profile() -> void:
	if FileAccess.file_exists(Profile.save_path) and Profile.save_path != "user://profile.json":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Profile.save_path))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}
