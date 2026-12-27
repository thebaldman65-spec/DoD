# BATCH FH — THE RUN IS DRIVEN END TO END, THROUGH THE REAL SCREENS.
#
#   §1  A COMPLETE RUN — 49 encounters, three zones and the end boss, walked by
#       pressing the map's own node handler, fighting the real battle scene and
#       pressing the real end-card buttons
#   §2  THE DRAFT — an offer at each slot count, a swap, a bench, the tag line
#   §3  THE RUNE OFFER — the Peddler, an elite cache ANSWERED A NODE LATER, and
#       what a boss actually awards
#   §4  A RUNE'S CONDITION ON AND OFF BY BENCHING, with the hero sheet's state
#   §5  THE POUCH — a purchase, a slot grant, a full-stack refusal, a sell
#   §6  THE SKILL CHECK — all four cases, on the real bar
#   §7  A ZONE BOSS AWARD AT AN EXHAUSTED POOL — EA's fallback chain, seen paying
#   §8  EVERY BUTTON ON EVERY SCREEN THE RUN OPENED, PRESSED
#
# **BATCH LJ — ONE PICKS SCREEN, ONE HERO WINDOW, A SLIMMER CARD.** §2's confirm is the picks screen's Done (bound
# `_confirm_hero_draft`); §4's bench and carry are one click on a card's tile in the hero window's Abilities tab (bound
# `_toggle_loadout`), where the Bench and Carry rows were; §9b's rune count left the card's face for the Loadout's hover
# and the window's Runes tab title. Every one is found by its binding or its meta.
#
# **WHY THIS GATE EXISTS AND WHY IT IS NOT A SIM ARM.** The last four
# player-visible defects were all found by a person playing and none by a
# battery: retired runes in an elite cache, a duplicate equipped rune, a Peddler
# offering an ability draft, and 604 dead buttons. Every one of them is
# invisible to `run_sim`, because RunSim walks `Run` directly and never loads a
# screen — `map_screen._on_node_pressed` opens with `if Run.sim_run: return`,
# which is the line that makes the sim and the player two different programs.
# **SO THIS DRIVE IS NOT A SIM: `sim_run` IS FALSE, the scenes are the shipped
# scenes, and every step is a press.**
#
# ── THE THREE THINGS THAT MAKE A LIVE DRIVE POSSIBLE AT ALL ─────────────────
#
# 1. **`Engine.time_scale` MUST BE RE-ASSERTED EVERY FRAME, NOT SET ONCE.**
#    `battle._break_impact()` sets `Engine.time_scale = 0.05` for a hitstop and
#    then puts it back to the LITERAL `1.0` rather than to what it was. The
#    first Break of the run therefore cancels the drive's own time scale and
#    everything after it runs at wall-clock pace: **measured at 561 s for ten
#    battles set once, 15 s for the same ten re-asserted.** Reported in §8 as an
#    observation — it is invisible in play, where the scale is always 1.0.
#
# 2. **THE PLAYER'S RUN SAVE IS BACKED UP AND PUT BACK.** `Run.SAVE_PATH` is a
#    `const`, so it cannot be redirected the way `Profile.save_path` can, and a
#    live drive writes it on every step. `check_ct`'s pattern: read it, drive,
#    restore it byte for byte — or delete it if there was none.
#
# 3. **THE DRIVE OWNS NO SCENE.** It is a `--script` SceneTree, so
#    `change_scene_to_file` — which is what every real button calls — lands the
#    next screen in `root` as `current_scene` and frees the last one, with
#    nothing of this gate's in the way.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_fh.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

# The party the drive plays. Four different classes so the draft, the runes and
# the skill check all have a spec that can reach them: the Sharpshooter is in
# it because his four-press sequence is the one bar nothing else in the project
# exercises.
const SPECS := ["berserker", "cryomancer", "inquisitor", "sharpshooter"]

const SCRATCH_PROFILE := "user://fh_profile.json"

# The drive's own bound. A run is 49 encounters and each one is a map press and
# a screen, so the step budget is generous — but it IS a budget, because a
# screen that never advances is a softlock and a gate that waits forever
# reports nothing at all (CLAUDE.md's hang mode 1).
const MAX_STEPS := 400
# BATCH JX §1 — THE DRIVES A WIPE BEFORE THE FIRST ZONE BOSS MAY REDRAW (§1, the designer's coin, never the gate's).
const DRIVE_TRIES := 4
const BATTLE_FRAME_CAP := 20000

var _g := Gate.new()

# What the drive saw, printed at the end of §1 and asserted against.
var _seen := {}
var _visited: Array = []
var _wipe := false
var _end_boss_beaten := false
var _end_boss_screen_seen := false
var _dead_buttons: Array = []
var _observations: Array = []
var _obs_count := {}

var _run: Node = null
var _save_backup: PackedByteArray = PackedByteArray()
var _had_save := false


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


# **ONE FAULT, ONE LINE, WITH A COUNT.** A defect that repeats on every slot
# of a 49-slot run would otherwise print fifty times and bury the ones that
# happened once.
func note(what: String) -> void:
	if _observations.has(what):
		_obs_count[what] = int(_obs_count.get(what, 1)) + 1
		return
	_observations.append(what)


func _initialize() -> void:
	await process_frame
	seed(20260907)
	print("BATCH FH — THE RUN, DRIVEN END TO END THROUGH THE REAL SCREENS")
	_run = root.get_node("/root/Run")
	_take_the_save()
	Profile.save_path = SCRATCH_PROFILE
	Profile.set_flag("run_framing_seen")
	Profile.set_flag("skill_check_taught")
	Profile.set_flag("defensive_check_taught")

	await _s1_the_whole_run()
	await _s2_the_draft()
	await _s3_the_rune_offer()
	await _s4_bench_a_condition()
	await _s5_the_pouch()
	await _s6_the_exhausted_pool()
	await _s7_the_skill_check()
	await _s8_the_end_boss()
	await _s9_every_button()
	await _s9b_the_numbers()
	_s10_the_observations()

	_give_the_save_back()
	_g.report(self)


# ── THE PLAYER'S SAVE ────────────────────────────────────────────────────────
#
# **BATCH FI — THIS IS A WATCH NOW, NOT A BACKUP, AND THAT IS THE WHOLE POINT.**
# This gate drives a real non-sim run, so every step reaches `Run.save_run()`
# and the end boss reaches `Run.clear_save()`. Under FH those calls landed on
# the player's own file and this gate copied it aside and put it back — which
# worked, and which was still the wrong shape, because a gate that repairs the
# damage it does is a gate that hides how many others do the same damage and do
# not repair it. There were twenty-four of those.
#
# `Run.save_path` is redirected for the whole process now, so the drive below
# writes the harness path and the player's file is never opened. What is left
# here is the ASSERTION that this is true — taken before the first step and
# checked after the last one, on the file the drive is no longer allowed to
# touch. **BOTH ARMS RUN WHETHER OR NOT THERE IS A SAVE**: guarding the second
# behind `if _had_save` made this gate's check count depend on whether the
# machine happened to have a run in progress — 160 on one without and 161 on
# one with — which is a baseline row that reds for a reason that has nothing to
# do with the tree. Measured at FH, not predicted.


func _take_the_save() -> void:
	var p: String = _run.SAVE_PATH
	_had_save = FileAccess.file_exists(p)
	if _had_save:
		_save_backup = FileAccess.get_file_as_bytes(p)
	print("  the player's run save: %s" % (
		"present, %d B — this gate writes %s and will not open it"
			% [_save_backup.size(), _run.save_path]
		if _had_save else "none on this machine — the arms below still both run"))


func _give_the_save_back() -> void:
	var p: String = _run.SAVE_PATH
	ok(FileAccess.file_exists(p) == _had_save,
		"the player's run save is NOT as this gate found it")
	ok(not _had_save or FileAccess.get_file_as_bytes(p) == _save_backup,
		"the player's run save came back changed")


# ── THE DRIVE'S PRIMITIVES ───────────────────────────────────────────────────

# Every visible Button under a node, in tree order. A press is
# `emit_signal("pressed")` — the same signal the mouse emits — rather than a
# call to the handler, because a button whose signal was never connected is
# exactly the defect this gate is looking for and calling the handler by hand
# would hide it.
# **A `queue_free`d BUTTON IS STILL IN THE TREE FOR A FRAME.** Every one of
# these screens rebuilds itself by freeing all its children and drawing again,
# so a walk that does not skip the doomed ones presses the button belonging to
# the screen that has already gone — which reads as a live press and does
# nothing.
func _buttons(n: Node, out: Array, visible_only := true) -> void:
	if n.is_queued_for_deletion():
		return
	if n is Button:
		if not visible_only or (n as Button).visible:
			out.append(n)
	for c in n.get_children():
		_buttons(c, out, visible_only)


# BATCH HZ §1b — WITHOUT THE KIT PREVIEW'S BUTTON. Since HZ a pick overlay carries
# it under its title; it opens the hero's kit and answers nothing, and counted here it
# would hold §3's and §6's floors over the live buttons up by one — a cache that drew
# no rune would read one live button. Skipped by the meta the game sets on it.
func _labels(n: Node) -> Array:
	var btns: Array = []
	_buttons(n, btns)
	var out: Array = []
	for b in btns:
		if (b as Button).has_meta("kit_preview"):
			continue
		out.append(String((b as Button).text))
	return out


# Every Label's text under a node. The tag line, the slot ledger and the
# refusal toast are all Labels rather than Buttons, and a drive that only reads
# buttons cannot see any of them.
# A card's or a rune's words are a RichTextLabel since LQ (its keywords drawn): its parsed text is read as a Label's text
# was. `rich` false keeps a screen's own rich text out, as before LQ — the battle's log and its run summary's body.
func _texts(n: Node, out: Array, rich := true) -> void:
	if n is Label:
		out.append(String((n as Label).text))
	elif rich and n is RichTextLabel:
		out.append(String((n as RichTextLabel).get_parsed_text()))
	for c in n.get_children():
		_texts(c, out, rich)


func _has_text(n: Node, needle: String, rich := true) -> bool:
	var t: Array = []
	_texts(n, t, rich)
	for x in t:
		if String(x).contains(needle):
			return true
	return false


# Press one specific Button by its text. **THE STAGED MARK IS PART OF THE
# TEXT**: the draft re-draws its whole column on every stage and marks the
# chosen card `"▸ Gut Rip"`, so an exact-match press works once and then reads
# as a missing button — which is how the first pass of this gate reported
# forty-two dead buttons that were all its own.
func _press_exact(n: Node, want: String) -> bool:
	var btns: Array = []
	_buttons(n, btns)
	for b in btns:
		var t := String((b as Button).text)
		if (t == want or t == "▸ " + want) and not (b as Button).disabled:
			(b as Button).emit_signal("pressed")
			return true
	return false


# Press the first visible button whose text starts with one of `prefixes`.
func _press(n: Node, prefixes: Array) -> String:
	var btns: Array = []
	_buttons(n, btns)
	for p in prefixes:
		for b in btns:
			var t := String((b as Button).text)
			if t.begins_with(String(p)) and not (b as Button).disabled:
				(b as Button).emit_signal("pressed")
				return t
	return ""


# A row is a Button and a Label side by side. Find the row whose Label names
# `needle` and press its Button, which is how every list on these screens is
# actually built: the control says what it DOES ("Bench", "Carry") and the text
# beside it says what it does it TO. **BATCH LJ — the loadout's rows were its last such list and they are tiles
# now (`_press_loadout_tile`, below §4), so this helper has no caller; it is kept for a list of that shape.**
func _press_row(n: Node, needle: String, want: String) -> bool:
	var stack: Array = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.is_queued_for_deletion():
			continue
		var kids: Array = cur.get_children()
		var named := false
		var btn: Button = null
		for k in kids:
			if k is Label and String((k as Label).text).contains(needle):
				named = true
			elif k is Button and String((k as Button).text) == want \
					and not (k as Button).disabled:
				btn = k
		if named and btn != null:
			btn.emit_signal("pressed")
			return true
		for k2 in kids:
			stack.append(k2)
	return false


# The overlay a map-screen panel opens. **READ THE OVERLAY, NEVER THE SCREEN**
# — FE §2d's rule, paid for once already: the map is covered in buttons of its
# own and a walk of the whole tree reads map-node buttons as pick offers. A
# `queue_free`d overlay is still IN the tree for a frame, so the doomed ones
# are skipped rather than counted.
func _overlay(screen: Node, z: int) -> Node:
	var found: Node = null
	for c in screen.get_children():
		if c is Control and (c as Control).z_index == z \
				and not c.is_queued_for_deletion():
			found = c
	return found


# Godot uniquifies a name that collides with a sibling already in `root`, so a
# second Battle arrives as `@Battle@42`. The screen is identified by the name
# it was AUTHORED with, not by the one the tree gave it.
func _scene_name() -> String:
	if current_scene == null:
		return "<none>"
	var raw := String(current_scene.name)
	for known in ["Map", "Battle", "Shop", "Blacksmith", "Event", "Offer",
			"Party", "MainMenu", "Draft", "SpecChoice"]:
		if raw.contains(String(known)):
			return String(known)
	return raw


func _hp_line() -> String:
	var o := ""
	for m in _run.party:
		o += "%d/%d " % [int(m.get("hp", 0)), int(m.get("max_hp", 0))]
	return o


func _bump(key: String, n := 1) -> void:
	_seen[key] = int(_seen.get(key, 0)) + n


# ── §1 — THE WHOLE RUN ───────────────────────────────────────────────────────
#
# Three zones of sixteen and the end boss, walked slot by slot. The route is
# the FIRST reachable node every time, which is a real route a player could
# take rather than a search for an easy one: nothing here re-rolls a node,
# skips a fight, heals between slots or looks at what is coming.
func _s1_the_whole_run() -> void:
	print("\n§1 — a complete run, driven through the real screens")
	_run.sim_run = false
	# **THE RUN IS PLAYED ON WANDERER, RUNG 1 OF 3, AND THAT IS A PLAYER'S
	# CHOICE RATHER THAN A THUMB ON THE SCALE.** `Run.difficulty` defaults to
	# `wanderer`; the string `"standard"` the gate fixture passes is a LEGACY id
	# that resolves to `warden`, rung 2 at x1.00 — so a drive that copied the
	# fixture would be playing a harder run than the one the menu opens on. The
	# autoplay bot is already a weaker player than a person (it rolls a flat
	# `good` on every skill check and never drinks a potion in a fight), so
	# rung 1 is the honest place to ask whether a run completes at all.
	# BATCH JX §1 — A WIPE BEFORE THE FIRST ZONE BOSS IS THE DESIGNER's COIN, NOT THIS GATE's QUESTION (the comment below: what is
	# asserted is the drive, not the balance). Since JX the draw deals any zone at the first stage, and the seeded road met an
	# elite-heavy one the bot did not survive (recon 1: a wipe at the fifteenth encounter, four elites behind it). So the drive is
	# redrawn — a new seed, a fresh run — only when an attempt wipes before its first zone boss (or, since feat/event-ridge-watch, its first elite), at most DRIVE_TRIES times; every
	# attempt is printed, and the arms below read the last. A bound that runs out still reds (`the drive walked only …`).
	var total_slots := -1
	var t0 := 0
	var steps := 0
	var stalled := ""
	for attempt in DRIVE_TRIES:
		if attempt > 0:
			print("    REDRAWN — attempt %d of %d: the road before wiped after %d encounters, before its first zone boss or its first elite" % [
				attempt + 1, DRIVE_TRIES, _visited.size()])
			seed(20260907 + 1000 * attempt)
			_seen.clear()
			_visited.clear()
			_wipe = false
			_end_boss_beaten = false
		_run.new_run(["warrior", "mage", "cleric", "hunter"], [], "wanderer")
		for i in _run.party.size():
			_run.party[i]["spec"] = SPECS[i]
			# BATCH GK — seated by lineage, so holding that lineage's engine rune.
			_run.party[i]["engines"] = Runes.engine_pouch_for_spec(String(SPECS[i]))
			_run.party[i]["tree"] = Talents.generate_tree(SPECS[i], _run.party[i]["key"])
			_run.sync_spec_hp(i)
		_run.specs_chosen = true
		_run.active = true
		total_slots = _run.total_slots()

		OS.set_environment("DOD_AUTOPLAY", "1")
		change_scene_to_file("res://scenes/map.tscn")
		t0 = Time.get_ticks_msec()
		steps = 0
		stalled = ""
		for _step in MAX_STEPS:
			Engine.time_scale = 100.0
			await process_frame
			await process_frame
			if current_scene == null:
				continue
			var s: Node = current_scene
			var nm := _scene_name()
			if nm == "MainMenu":
				stalled = "the run bounced to the MAIN MENU at slot %d" % _run.slot_idx
				break
			if nm == "Map":
				if not _run.active:
					break
				var moved := await _step_the_map(s)
				if moved == "":
					stalled = "nothing pressable on the MAP at slot %d" % _run.slot_idx
					break
			elif nm == "Battle":
				var out := await _fight(s)
				if out == "":
					stalled = "the battle ended with no pressable end card at slot %d" \
						% _run.slot_idx
					break
			else:
				var left := await _leave(s, nm)
				if left == "":
					stalled = "no way off the %s screen at slot %d — a SOFTLOCK" % [
						nm, _run.slot_idx]
					_dead_buttons.append("%s: %s" % [nm, _labels(s) if is_instance_valid(s) else "(the screen is gone)"])
					break
				_bump("screen:" + nm)
			steps += 1
			if _end_boss_beaten or _wipe:
				break
		Engine.time_scale = 1.0
		# feat/event-ridge-watch — A WIPE BEFORE THE FIRST ELITE IS THE SAME COIN. The seeded road's first-reachable route
		# holds no elite in zone 1, and zone 2's road is not the same road from one run of a tree to the next: on 9534c51 the
		# full 3-lane run's second attempt wiped at the twenty-fourth encounter with no elite walked, so the elite arm below
		# had nothing to read, and the same tree run alone walked four (31 encounters). A road that wipes before it meets an
		# elite is redrawn as one that wipes before its zone boss is; a road that LIVES and meets no elite still reds below.
		if not (_wipe and (int(_seen.get("type:boss", 0)) == 0 or int(_seen.get("type:elite", 0)) == 0)):
			break
	ok(total_slots == 49,
		"§1: the run is %d slots, not the 49 the framing card promises"
			% total_slots)

	print("    %d steps, %d ms" % [steps, Time.get_ticks_msec() - t0])
	print("    slots walked: %d — %s" % [_visited.size(), ", ".join(_visited)])
	var keys: Array = _seen.keys()
	keys.sort()
	for k in keys:
		print("      %-24s %d" % [k, int(_seen[k])])
	# **WHAT IS ASSERTED HERE IS THE DRIVE, NOT THE BALANCE.** Whether the
	# autoplay bot survives to the end boss is a tuning fact that moves with
	# every magnitude the designer touches, and a gate that reds on it would be
	# a gate that reds on ordinary design work. What must always hold is that
	# every screen the run opens can be answered and that the road goes on:
	# a stall, a screen with no way off, or a button that does nothing is this
	# batch's business and a wipe in zone 3 is the designer's.
	ok(stalled == "", "§1: %s" % stalled)
	ok(_visited.size() >= 16,
		"§1: the drive walked only %d encounters — a zone is 16, so the road stopped"
			% _visited.size())
	ok(int(_seen.get("type:elite", 0)) > 0,
		"§1: the route walked no ELITE — the rune cache and the draft are both unreached")
	ok(int(_seen.get("type:boss", 0)) > 0, "§1: no zone boss was fought")
	ok(int(_seen.get("battles", 0)) > 0, "§1: no battle was fought")
	print("    OUTCOME: %s after %d of 49 encounters, %d zone bosses down." % [
		"the party WIPED" if _wipe else ("the END BOSS fell" if _end_boss_beaten
			else "the drive stopped"),
		_visited.size(), int(_seen.get("type:boss", 0))])
	print("    (autoplay is the BOT's policy — it rolls a flat `good` on every skill")
	print("     check and never drinks in a fight — so this is a bot datum, not a")
	print("     balance verdict. The end boss's own screen is driven in §8.)")


# One press on the map. Everything the map can put in front of the player
# before it will let them step is answered here, in the order the screen itself
# chains them: the draft screen first, then the pick overlays on the cards,
# then the item offers, then the node.
func _step_the_map(s: Node) -> String:
	# BATCH IB §1/§2 — what the arrival opens: a hero's own draft screen (z=62, his card
	# and his rune cache), then the boss's ability and the upgrade (z=60).
	var draft: Node = Gate.hero_draft(s)
	if draft != null:
		await _answer_the_draft(s, draft)
		return "draft"
	# A pick still owed on a card is answered from what the arrival put up, or from the
	# card's own CHOOSE button. Answer them before stepping.
	for idx in _run.party.size():
		var m: Dictionary = _run.party[idx]
		if int(m.get("bm_picks_owed", 0)) > 0 \
				or int(m.get("up_picks_owed", 0)) > 0 \
				or int(m.get("rune_picks_owed", 0)) > 0 \
				or int(m.get("draft_picks_owed", 0)) > 0:
			if await _answer_a_pick(s, idx):
				return "pick"
	# **A PLAYER DRINKS.** The autoplay bot does not — `battle.gd` gates its
	# item use on `RunSim.active`, which is false in a live run — so a drive
	# that only pressed nodes would be playing the game with the pouch welded
	# shut, and would read as a balance datum when it is a bot datum. The
	# potion is used through the footer's own button and the target picker's
	# own button, which is also how §5's purchase path gets spent.
	if await _drink_if_hurt(s):
		return "potion"
	var reach: Array = _run.reachable()
	if reach.is_empty():
		return ""
	var j := int(reach[0])
	var ty := _type_of(j)
	_visited.append("%d:%s" % [_run.slot_idx + 1, ty])
	_bump("type:" + ty)
	s.call("_on_node_pressed", j)
	return ty


# The footer's pouch button, then the target picker's hero button. Both are
# real presses on real buttons; nothing here calls `_apply_item` by hand.
func _drink_if_hurt(s: Node) -> bool:
	var worst := -1
	var worst_frac := 1.0
	for i in _run.party.size():
		var m: Dictionary = _run.party[i]
		var mx: float = float(max(1, int(m.get("max_hp", 1))))
		var f: float = float(int(m.get("hp", 0))) / mx
		if f < worst_frac:
			worst_frac = f
			worst = i
	if worst < 0 or worst_frac > 0.55:
		return false
	if int(_run.items.get("health", 0)) < 1:
		return false
	var btns: Array = []
	_buttons(s, btns)
	var hit: Button = null
	for b in btns:
		if String((b as Button).text).begins_with("Health  x"):
			hit = b
			break
	if hit == null:
		note("a hero was at %d%% with %d health potions and the footer drew no button"
			% [int(worst_frac * 100), int(_run.items.get("health", 0))])
		return false
	var hp_before: int = int(_run.party[worst].get("hp", 0))
	hit.emit_signal("pressed")
	await process_frame
	var picker: Node = _overlay(s, 70)
	if picker == null:
		note("the health potion opened NO target picker on the map")
		return false
	var pbtns: Array = []
	_buttons(picker, pbtns)
	var took := false
	for pb in pbtns:
		var t := String((pb as Button).text)
		if t == "Cancel":
			continue
		if t.begins_with(String(_run.party[worst].get("spec", ""))) \
				or t.contains("%d/" % hp_before):
			pb.emit_signal("pressed")
			took = true
			break
	if not took and pbtns.size() > 1:
		(pbtns[0] as Button).emit_signal("pressed")
		took = true
	await process_frame
	await process_frame
	var still: Node = _overlay(s, 70)
	if still != null:
		still.queue_free()
		await process_frame
	if took and int(_run.party[worst].get("hp", 0)) > hp_before:
		_bump("potions drunk on the map")
		return true
	if took:
		note("a health potion was applied and hero %d's HP did not move (%d)"
			% [worst, hp_before])
	return took


func _type_of(j: int) -> String:
	var nxt: int = int(_run.slot_idx) + 1
	var mp: Array = _run.map
	if nxt >= mp.size():
		return "?"
	var nodes: Array = mp[nxt]
	if j >= nodes.size():
		return "?"
	return String((nodes[j] as Dictionary).get("type", "?"))


# One battle, fought by the real scene on autoplay, ended by pressing the real
# end card. **`battle_over` IS THE SIGNAL, NOT THE CARD** — the card is built a
# frame or two later, and a driver that watched only for buttons would press
# whatever the battle UI already had on screen.
func _fight(s: Node) -> String:
	var guard := 0
	while not bool(s.get("battle_over")) and guard < BATTLE_FRAME_CAP:
		Engine.time_scale = 100.0
		await process_frame
		guard += 1
	if guard >= BATTLE_FRAME_CAP:
		note("a battle never set `battle_over` in %d frames — hung at slot %d"
			% [BATTLE_FRAME_CAP, _run.slot_idx])
		return ""
	for _i in 6:
		await process_frame
	_bump("battles")
	# The run summary — a wipe or the completion — is its own card, and it is
	# the end of the drive either way.
	var labels := _labels(s)
	# **THE RUN SUMMARY IS HOW A RUN ENDS, BOTH WAYS.** `_show_run_summary` is
	# reached from the wipe branch and from the end boss's own, and its card is
	# the one that carries "Copy summary" and "New Run". Which of the two it is
	# is read off the card's own title, not guessed from the slot number.
	var is_summary := false
	for l in labels:
		if String(l).begins_with("New Run") or String(l).begins_with("Copy summary"):
			is_summary = true
	if is_summary:
		# Labels only, as before LQ: the battle's rich text (its log, the summary's body) is not the card's title.
		var complete := _has_text(s, "THE HOLLOW CROWN", false) or _has_text(s, "RUN COMPLETE", false) \
				or _has_text(s, "complete", false)
		_end_boss_beaten = complete
		_wipe = not complete
		print("    the run ENDED on the %s card after %d encounters (%s)" % [
			"COMPLETION" if complete else "WIPE", _visited.size(), _hp_line()])
		return "end"
	var pressed := _press(s, ["Continue", "Descend into", "Walk on", "Onward"])
	if pressed == "":
		_dead_buttons.append("Battle end card: %s" % [labels])
	return pressed


# ── EVERY OTHER SCREEN A RUN CAN PUT IN FRONT OF THE PLAYER ─────────────────
#
# **THE BARGAIN SCREEN HAS NO DECLINE AND THAT IS DELIBERATE** (AO §2: an event,
# not a toll booth). Three "Take this bargain" buttons and nothing else, so a
# driver looking for a way OUT finds none and reads the screen as a softlock —
# which is what the first pass of this gate did. The drive takes the LEAST
# SEVERE of the three, which is the cautious real choice the design promises is
# always survivable, and it presses the button rather than calling `_accept`.
func _leave(s: Node, nm: String) -> String:
	match nm:
		"Offer":
			return _take_a_bargain(s)
		"Event":
			# THE ASH MARKET (feat/event-ash-market; found by LS's re-rolled road) — a market's first live button is a bid
			# nudge, not a choice, and pressing it forever holds the road in the market; take its walk-away, as check_gp does.
			# THE FORGE-BELL (feat/event-forge-bell) — its strike page waits on a bar a road cannot time; the road takes the
			# page's stop button, as check_gp and check_gv do.
			# THE DUEL AT THE CAIRN (feat/event-duel) — the road reads no duel: it takes the event page's own walk-away.
			var choice := _press(s, ["Leave the market", "Walk away", "Stop", ""])   # else the first ENABLED choice
			if choice == "":
				return ""
			_bump("event choices")
			await process_frame
			await process_frame
			# THE OSSUARY (feat/event-ossuary) — a choice with the `fight` effect swaps the event screen for a battle, so the
			# screen pressed a moment ago is freed: the battle is the road's next step, not a Continue on this screen.
			if not is_instance_valid(s) or current_scene != s:
				return choice
			var on := _press(s, ["Continue"])
			return choice if on == "" else on
		"Shop":
			await _shop(s)
			return _press(s, ["Leave the Shop"])
		"Blacksmith":
			return _press(s, ["Leave the forge", "Walk on"])
	return _press(s, ["Leave", "Walk on", "Onward", "Continue", "Depart"])


func _take_a_bargain(s: Node) -> String:
	var offer: Array = s.get("offer")
	var btns: Array = []
	_buttons(s, btns)
	var takes: Array = []
	for b in btns:
		if String((b as Button).text) == "Take this bargain":
			takes.append(b)
	if takes.is_empty() or offer.size() != takes.size():
		note("the bargain screen drew %d buttons for %d offers" % [
			takes.size(), offer.size()])
		if takes.is_empty():
			return ""
	var best := 0
	var best_sev := 99
	for i in takes.size():
		var id := String((offer[i] as Dictionary).get("modifier", ""))
		var sev: int = int(_run.modifier_severity(id))
		if sev < best_sev:
			best_sev = sev
			best = i
	_bump("bargains taken")
	_bump("bargain severity %d" % best_sev)
	(takes[best] as Button).emit_signal("pressed")
	return "Take this bargain"


# The Peddler, shopped the way a player shops: buy what is affordable, top
# down, until the gold or the shelf runs out. **THE REFUSALS ARE THE POINT** —
# a full stack and a full pouch are two different answers (CT §3) and both are
# reached here by simply buying until they are.
func _shop(s: Node) -> void:
	_bump("shops visited")
	for _pass in 8:
		var btns: Array = []
		_buttons(s, btns)
		var bought := false
		for b in btns:
			var t := String((b as Button).text)
			if (b as Button).disabled:
				continue
			if t.begins_with("Buy — ") or t.contains("g   (have "):
				var gold_before: int = int(_run.gold)
				(b as Button).emit_signal("pressed")
				await process_frame
				await process_frame
				if int(_run.gold) < gold_before:
					_bump("shop purchases")
					bought = true
				break
		if not bought:
			break


# ── A HERO'S DRAFT SCREEN, ANSWERED ─────────────────────────────────────────
#
# BATCH IB §2 — ONE SCREEN A HERO: his card and his rune cache, each a section only when
# owed, and one Confirm for both (BX's four columns until IB). A section is DECIDED when
# a card is chosen and, at the cap, the card it replaces named — or declined; a rune is
# chosen, or an empty cache let go. Every button is found by what it is bound to (IA's
# binding-and-index method, IB §6a), never by its words: the card by `_stage_draft` with
# his index and its name, the bench step by `_open_drop_overlay`, its bench by the
# `choice` mark, the rune by `_stage_draft_rune`, the Confirm by `_confirm_hero_draft`.
func _answer_the_draft(s: Node, overlay: Node) -> void:
	_bump("draft screens")
	var i := int(overlay.get_meta("hero_draft"))
	var m: Dictionary = _run.party[i]
	# feat/party-picks — THE HEROES' PICKS FIRST, as `Gate.answer_hero_draft` answers them: rows left unanswered pile up
	# across a run (18 by zone 2 on the Oath-Stone's road) and page this hero's own sections off the screen the drive reads.
	if await Gate._answer_party_rows(self, s, true) > 0:
		_bump("picks for the heroes answered")
	var cap: int = int(_run.ability_slot_cap())
	if int(m.get("draft_picks_owed", 0)) > 0:
		# THE OFFER IS READ THE WAY THE SECTION READS IT — `draft_candidates` is a
		# QUEUE of offers and the section draws its head.
		var queue: Array = m.get("draft_candidates", [])
		var offer: Array = queue[0] if not queue.is_empty() else []
		_bump("draft offers")
		_bump("draft offers at cap %d" % cap)
		if offer.is_empty():
			note("a draft section opened for hero %d with NO cards in the offer" % i)
			await _decline_on_screen(s, i)
		else:
			var card := String(offer[0])
			# **THE CARD IS PRESSED, NOT STAGED.** `_stage_draft` is what the button
			# calls; calling it directly would pass a card whose button was never
			# drawn, which is the exact defect a live drive exists to catch.
			var cb: Button = Gate.bound_button(Gate.hero_draft(s), "_stage_draft", [i, card])
			if cb == null:
				note("the draft drew no pressable button for `%s` on hero %d" % [card, i])
				_dead_buttons.append("draft hero %d: no button for %s" % [i, card])
				await _decline_on_screen(s, i)
			else:
				cb.emit_signal("pressed")
				_bump("draft cards pressed")
				# EK §3 — THE TAG LINE, READ OFF THE SCREEN.
				var tag_line: String = Classes.card_tag_line(card)
				var tag_ov: Node = Gate.hero_draft(s)
				if tag_line == "":
					note("the draft card `%s` has no tag line to render" % card)
				elif tag_ov == null or not _has_text(tag_ov, tag_line):
					note("the draft card `%s` did NOT render its tag line `%s`" % [card, tag_line])
					_bump("cards missing their tag line")
				else:
					_bump("cards showing a tag line")
				await process_frame
				# At the cap the card only STAGES, and the redrawn section carries the
				# bench step, which opens the z=64 overlay of what may be benched — the
				# loadout, `equipped_ability_names`, so the PROTECTED core is not in it.
				if bool(_run.ability_slots_full(m)):
					_bump("draft swaps (at the cap)")
					var steps: Array = Gate.bound_buttons(Gate.hero_draft(s), "_open_drop_overlay")
					var step: Button = steps[0] if not steps.is_empty() else null
					if step != null:
						step.emit_signal("pressed")
					await process_frame
					var drop_ov: Node = _overlay(s, 64)
					var benches: Array = Gate.pick_choices(drop_ov)
					if benches.is_empty():
						note("hero %d: the drop step drew no pressable Bench button" % i)
						_dead_buttons.append("drop overlay hero %d" % i)
						await _decline_on_screen(s, i)
					else:
						(benches[0] as Button).emit_signal("pressed")
						_bump("benches pressed")
					await process_frame
	# BATCH ID §1 — THE ZONE BOSS's ABILITY AND THE MINI-BOSS's UPGRADE ARE SECTIONS OF THIS SCREEN
	# (the pick overlay that took them is retired), answered through the walkers' one helper for the
	# two (`Gate.answer_boss_and_upgrade`): the boss's first card and its bench where the cap asks,
	# the first upgrade. A section that drew nothing to press is the overlay's old STRANDED finding.
	var owed_boss := int(m.get("bm_picks_owed", 0)) > 0
	var owed_up := int(m.get("up_picks_owed", 0)) > 0
	if owed_boss or owed_up:
		var bu: Dictionary = await Gate.answer_boss_and_upgrade(self, s)
		if owed_boss:
			if String(bu["boss"]) == "":
				note("an ability pick was owed on hero %d and the screen drew NO card to press — the pick is STRANDED" % i)
				_dead_buttons.append("ability section hero %d: %s" % [i, _labels(Gate.hero_draft(s))])
			else:
				_bump("picks answered: ability")
				if String(bu["boss_bench"]) != "":
					_bump("benches pressed")
		if owed_up:
			if String(bu["upgrade"]) == "":
				note("an upgrade pick was owed on hero %d and the screen drew NO upgrade to press — the pick is STRANDED" % i)
				_dead_buttons.append("upgrade section hero %d: %s" % [i, _labels(Gate.hero_draft(s))])
			else:
				_bump("picks answered: upgrade")
	if int(m.get("rune_picks_owed", 0)) > 0:
		var rbtns: Array = Gate.bound_buttons(Gate.hero_draft(s), "_stage_draft_rune")
		if rbtns.is_empty():
			note("a rune pick was owed on hero %d and the screen drew NO rune button — the pick is STRANDED" % i)
			_dead_buttons.append("rune section hero %d: %s" % [i, _labels(Gate.hero_draft(s))])
			m["rune_picks_owed"] = 0
		else:
			# A rune pick can put an already-owned rune on the card — CD's defect. Say
			# so rather than pressing past it. BATCH HO §1 — what the PARTY holds, not
			# his pouch alone (`Run.party_rune_names`).
			var owned: Array = _run.party_rune_names()
			for rb in rbtns:
				var rn := String(Gate.bound_args(rb, "_stage_draft_rune")[1])
				if rn != "" and owned.has(rn):
					note("the rune cache offered hero %d `%s`, which they already wear" % [i, rn])
			(rbtns[0] as Button).emit_signal("pressed")
			_bump("picks answered: rune")
			await process_frame
	await process_frame
	var conf: Array = Gate.bound_buttons(Gate.hero_draft(s), "_confirm_hero_draft")
	if conf.is_empty():
		note("hero %d's draft screen would not confirm with every section decided" % i)
		_dead_buttons.append("draft screen hero %d: %s" % [i, _labels(Gate.hero_draft(s))])
		# Drop the picks so the drive can go on, as the stranded overlay did (ID §1c).
		Gate.clear_picks(_run.party, i)
		if Gate.hero_draft(s) != null:
			s.call("_close_hero_draft")
	else:
		(conf[0] as Button).emit_signal("pressed")
		_bump("draft confirms")
	await process_frame
	await process_frame


# A section that cannot be answered is declined through its own button, so the screen
# can still be confirmed and the road goes on; the observation is the finding.
func _decline_on_screen(s: Node, i: int) -> void:
	var dec: Button = Gate.bound_button(Gate.hero_draft(s), "_stage_draft_decline", [i])
	if dec != null:
		dec.emit_signal("pressed")
		await process_frame


# ── A PICK OWED ON A HERO CARD ───────────────────────────────────────────────
#
# **BATCH ID §1 — EVERY KIND IS A SECTION OF THE HERO's OWN SCREEN**: the ability pick and the
# upgrade pick came through the z=60 pick overlay until ID, which is retired. A pick the arrival
# did not put up is opened from the card's CHOOSE (`_open_hero_draft`) and answered on the next
# step, by `_answer_the_draft`, where **EVERY CHOICE IT DRAWS MUST BE LIVE** still holds: a section
# that draws nothing to press is noted STRANDED there. A CHOOSE that opens nothing is noted here.
func _answer_a_pick(s: Node, idx: int) -> bool:
	s.call("_open_hero_draft", idx)
	await process_frame
	if Gate.hero_draft(s) != null:
		return true   # his own screen: answered on the next step
	note("a pick was owed on hero %d and his CHOOSE opened NO screen — the pick is STRANDED" % idx)
	# Drop the picks so the drive can go on; the observation is the finding.
	Gate.clear_picks(_run.party, idx)
	return true


# ── §2 .. §7 ARE WRITTEN BELOW THE RUN, BECAUSE THEY STAND ON ITS STATE ──────

# A LIVE RUN AND ITS MAP, BUILT THE WAY §1 BUILDS ONE. §1 ends with the run
# over — a wipe and a completion both call `Run.clear_save()` — so every
# section below stands one up for itself rather than inheriting a corpse.
func _fresh_map(bosses := 0) -> Node:
	_run.sim_run = false
	_run.new_run(["warrior", "mage", "cleric", "hunter"], [], "wanderer")
	for i in _run.party.size():
		_run.party[i]["spec"] = SPECS[i]
		# BATCH GK — seated by lineage, so holding that lineage's engine rune.
		_run.party[i]["engines"] = Runes.engine_pouch_for_spec(String(SPECS[i]))
		_run.party[i]["tree"] = Talents.generate_tree(SPECS[i], _run.party[i]["key"])
		_run.sync_spec_hp(i)
	_run.specs_chosen = true
	_run.active = true
	_run.zone_bosses_cleared = bosses
	change_scene_to_file("res://scenes/map.tscn")
	for _i in 4:
		await process_frame
	return current_scene


# ── §2 — THE DRAFT ──────────────────────────────────────────────────────────
#
# §1 drove the draft as it fell — 28 cards pressed across seven screens — but
# the SLOT COUNT it saw is whatever the route paid for, and the brief asks for
# an offer at EACH. The ladder is [7, 8, 9, 10] indexed by zone bosses cleared,
# so the fourth rung needs three bosses down and no route reaches it early.
# **THE COUNT IS CONSTRUCTED, THE OFFER AND THE PRESS ARE NOT.**
func _s2_the_draft() -> void:
	print("\n§2 — the draft: an offer at each slot count, a swap, a bench, the tag line")
	var caps_seen: Array = []
	var tag_lines := 0
	var cards := 0
	for bosses in 4:
		var s: Node = await _fresh_map(bosses)
		var cap: int = int(_run.ability_slot_cap())
		caps_seen.append(cap)
		var m: Dictionary = _run.party[0]
		# The offer is awarded through the run's own door, then the screen is
		# opened through the map's own.
		var awarded: bool = bool(_run.award_draft_pick(m))
		ok(awarded, "§2: no draft offer could be rolled at a cap of %d" % cap)
		if not awarded:
			continue
		s.call("_open_hero_draft", 0)
		await process_frame
		var ov: Node = _overlay(s, 62)
		ok(ov != null, "§2: the draft screen did not open at a cap of %d" % cap)
		if ov == null:
			continue
		# THE SLOT LEDGER IS ON THE SCREEN, and it is where a player reads the
		# count. BO §2's rule: stated before the choice, not discovered by it.
		ok(_has_text(ov, "Ability slots %d of %d" % [
				int(_run.ability_slots_used(m)), cap]),
			"§2: the column does not state `Ability slots N of %d`" % cap)
		var queue: Array = m.get("draft_candidates", [])
		var offer: Array = queue[0] if not queue.is_empty() else []
		for card in offer:
			cards += 1
			var cn := String(card)
			var tl: String = Classes.card_tag_line(cn)
			if tl != "" and _has_text(ov, tl):
				tag_lines += 1
			ok(_press_exact(ov, cn) or _press_exact(_overlay(s, 62), cn),
				"§2: the card `%s` drew no pressable button at a cap of %d" % [cn, cap])
			await process_frame
			# Press it again to UNSTAGE — the same button toggles, and a screen
			# that could stage but not unstage is a trap with no way back.
			var ov2: Node = _overlay(s, 62)
			if ov2 != null:
				_press_exact(ov2, cn)
				await process_frame
			ov = _overlay(s, 62)
			if ov == null:
				break
		s.call("_close_hero_draft")
		await process_frame
	print("    slot caps offered against: %s   cards pressed: %d   tag lines rendered: %d" % [
		caps_seen, cards, tag_lines])
	ok(caps_seen == [7, 8, 9, 10],
		"§2: the ladder read %s, not the [7, 8, 9, 10] `ABILITY_SLOTS_BY_BOSS` states"
			% [caps_seen])
	ok(cards > 0 and tag_lines == cards,
		"§2: %d of %d cards rendered their tag line on the screen" % [tag_lines, cards])
	# THE SWAP AND THE BENCH, at the cap, driven end to end on one screen.
	var s2: Node = await _fresh_map(0)
	var hero: Dictionary = _run.party[0]
	# Fill the kit to the cap through the run's own door so the column opens
	# in its at-the-cap shape.
	var guard := 0
	while not bool(_run.ability_slots_full(hero)) and guard < 20:
		guard += 1
		if not bool(_run.award_draft_pick(hero)):
			break
		var q2: Array = hero.get("draft_candidates", [])
		if q2.is_empty():
			break
		var take := String((q2[0] as Array)[0])
		var why: String = String(_run.take_draft_ability(hero, take))
		if why != "":
			break
	ok(bool(_run.ability_slots_full(hero)),
		"§2: the Berserker's kit could not be filled to the cap (%d of %d)" % [
			int(_run.ability_slots_used(hero)), int(_run.ability_slot_cap())])
	var before_loadout: Array = _run.loadout_ability_names(hero)
	var pool_before: int = int(_run.owned_ability_names(hero).size())
	if bool(_run.award_draft_pick(hero)):
		s2.call("_open_hero_draft", 0)
		await process_frame
		var ov3: Node = _overlay(s2, 62)
		var q3: Array = hero.get("draft_candidates", [])
		var incoming := String((q3[0] as Array)[0]) if not q3.is_empty() else ""
		var in_pick := "%s, the first card of the rolled at-the-cap draft offer" % incoming
		ok(ov3 != null and incoming != "", "§2: the at-the-cap draft screen did not open")
		if ov3 != null and incoming != "":
			_press_exact(ov3, incoming)
			await process_frame
			var ov4: Node = _overlay(s2, 62)
			ok(ov4 != null and _press_exact(ov4, "Choose what %s replaces" % incoming),
				"§2: the at-the-cap column drew no `Choose what %s replaces`" % incoming)
			await process_frame
			var drop: Node = _overlay(s2, 64)
			ok(drop != null, "§2: the bench overlay did not open" + " — %s" % in_pick)
			var benched := ""
			if drop != null:
				# **THE PROTECTED CORE MUST NOT BE OFFERED.** A protected name
				# on this list is an ability a player could bench and never get
				# back, and the overlay's own droppable list is what says so.
				var protected: Array = Classes.protected_names(String(hero.get("spec", "")))
				for pn in protected:
					ok(not _has_text(drop, "Bench %s" % String(pn)),
						"§2: the bench overlay offered the PROTECTED `%s`" % String(pn))
				for dn in _run.equipped_ability_names(hero):
					if _press_exact(drop, "Bench %s" % String(dn)):
						benched = String(dn)
						break
			var bench_pick := "%s, the first card of the hero's equipped list, in loadout order, the bench overlay offered" % (
				benched if benched != "" else "none")
			ok(benched != "", "§2: no `Bench …` button could be pressed")
			await process_frame
			# BATCH LJ §1 — THE CONFIRM IS THE ONE PICKS SCREEN's DONE, found by its binding (`_confirm_hero_draft`); it is
			# always pressable, so the question is asked of its face — plain "Done" once every row is decided.
			var ov5: Node = _overlay(s2, 62)
			var done5: Button = Gate.bound_button(ov5, "_confirm_hero_draft", []) if ov5 != null else null
			var done5_text := String(done5.text) if done5 != null else ""
			if done5 != null and done5_text == "Done":
				done5.emit_signal("pressed")
			ok(done5 != null and done5_text == "Done",
				"§2: the confirm would not press with every column decided" + " — %s" % in_pick)
			await process_frame
			await process_frame
			var after_loadout: Array = _run.loadout_ability_names(hero)
			ok(after_loadout.has(incoming),
				"§2: `%s` was taken and is not in the loadout" % incoming)
			ok(not after_loadout.has(benched),
				"§2: `%s` was benched and is still in the loadout" % benched)
			# EG §2 — THE BENCHED CARD IS KEPT. The pool grows by one even
			# though the loadout did not, and that is the whole ruling.
			ok(int(_run.owned_ability_names(hero).size()) == pool_before + 1,
				"§2: the pool went %d → %d — a benched card was LOST, not kept" % [
					pool_before, int(_run.owned_ability_names(hero).size())] + " — %s" % bench_pick)
			ok(_run.benched_ability_names(hero).has(benched),
				"§2: `%s` is benched and does not read as benched" % benched)
			print("    at cap %d: took %s, benched %s, loadout %d → %d, pool %d → %d" % [
				int(_run.ability_slot_cap()), incoming, benched,
				before_loadout.size(), after_loadout.size(), pool_before,
				int(_run.owned_ability_names(hero).size())])


# ── §3 — THE RUNE OFFER ─────────────────────────────────────────────────────
#
# **THE BRIEF NAMES THREE SOURCES AND THE CODE HAS TWO.** The Peddler and the
# elite cache are real; "a boss trophy" is not a rune source anywhere in the
# tree — `_resolve_boss` awards a RELIC, a slot rung, an ability pick and a
# meta talent point, and no rune. The two live rune doors beside those are the
# BARGAIN's `rune` reward and the event verb `rune_grant`. Asserted below so
# the claim cannot rot back in, and reported in §9.
func _s3_the_rune_offer() -> void:
	print("\n§3 — the rune offer")
	# (a) THE PEDDLER, bought on the real shop screen.
	var s: Node = await _fresh_map(0)
	_run.gold = 2000
	_run.save_run()
	change_scene_to_file("res://scenes/shop.tscn")
	for _i in 4:
		await process_frame
	var shop: Node = current_scene
	ok(_scene_name() == "Shop", "§3: the shop screen did not open")
	var offers: Array = shop.get("offers")
	print("    the Peddler offers %d runes" % offers.size())
	ok(not offers.is_empty(), "§3: the Peddler offered NO rune to any hero")
	var bought := 0
	var owned_before: Array = []
	var buy_pick := "no Peddler offer"
	if not offers.is_empty():
		# BATCH HR — THE ARM BUYS A CLASS RUNE WHEN THE COUNTER HOLDS ONE, through that
		# row's own Buy: a crest rune's purchase cannot show a class rune sent the wrong
		# way, so which kind it bought was the dice's (R39's control read green on a
		# crest draw). Only a counter of crest runes alone falls back to the first row.
		var at := 0
		for oi in offers.size():
			if not Runes.is_party_rune((offers[oi] as Dictionary)["rune"]):
				at = oi
				break
		var first: Dictionary = offers[at]
		var who: int = int(first["member_idx"])
		var rune: Dictionary = first["rune"]
		buy_pick = "%s (%s, a %s rune), offer %d of %d on the Peddler's rolled counter, the first that is not a crest rune (offer 0 when all are)" % [
			String(rune.get("name", "")), String(rune.get("id", "")),
			"crest" if Runes.is_party_rune(rune) else "class", at, offers.size()]
		# BATCH GK — THE HERO'S POUCH IS BOTH LISTS, his runes and his engine runes.
		# (From HK to HR a purchase landed in the BAG whatever its kind; since HR §1 a
		# class or core rune is held by its hero — `Run.buy_rune` through `Run.hold_rune`.)
		for r in (_run.party[who].get("runes", []) as Array) \
				+ (_run.party[who].get("engines", []) as Array):
			owned_before.append(String((r as Dictionary).get("name", "")))
		# THE PRICE IS ON THE BUTTON: EZ §0 ruled a rune 100g flat, and HK §3 150g.
		var gold_before: int = int(_run.gold)
		# BATCH HK — the bag as the purchase finds it: the road above may have dropped
		# runes into it already, so the arm below counts what the purchase ADDS.
		var bag_before: int = (_run.rune_bag as Array).size()
		var buy_btn: Button = Gate.bound_button(shop, "_buy_rune", [at])
		if buy_btn != null and not buy_btn.disabled:
			buy_btn.emit_signal("pressed")
			await process_frame
			await process_frame
			bought = gold_before - int(_run.gold)
			# **BATCH HK §3 — A PURCHASE GOES INTO THE BAG, NEVER ONTO THE HERO (ruled).**
			# This asked the hero's own two lists to grow by the rune offered; the rune
			# lands in `Run.rune_bag` now and equipping it is a separate act on the map,
			# so the arm asks the bag for it, and the hero's lists for their NOT growing.
			# **BATCH HR §1 — RE-POINTED: A PURCHASE LANDS WHERE ITS KIND LANDS (ruled).** A
			# crest rune into the bag, as HK built it; a class or core rune HELD, unworn, by
			# the hero it was offered to, and the bag untouched. Equipping is still its own
			# act on the map. **ON HR's GAME HK's ARM WAS A COIN FLIP**: the Peddler's first
			# offer is whatever its roll put first, and HEAD's copy read green when that was a
			# crest rune (*Dead Air*, in an isolated copy) and red when it was a class rune
			# (HR's recon) — so each kind is asked its own question, and the kind bought is
			# printed.
			var owned_after: Array = []
			var held_after: Array = []
			for r2 in (_run.party[who].get("runes", []) as Array) \
					+ (_run.party[who].get("engines", []) as Array):
				owned_after.append(String((r2 as Dictionary).get("name", "")))
				if not bool((r2 as Dictionary).get("equipped", false)):
					held_after.append(String((r2 as Dictionary).get("name", "")))
			var bag_names: Array = []
			for r3 in _run.rune_bag:
				bag_names.append(String((r3 as Dictionary).get("name", "")))
			var rn := String(rune.get("name", ""))
			if Runes.is_party_rune(rune):
				ok(bag_names.size() == bag_before + 1 and owned_after.size() == owned_before.size(),
					"§3: a crest rune was bought for %dg and the bag did not grow by it alone (bag %d -> %d, hero %d -> %d)" % [
						bought, bag_before, bag_names.size(), owned_before.size(), owned_after.size()] + " — %s" % buy_pick)
				ok(bag_names.has(rn), "§3: the crest rune bought was not the rune offered" + " — %s" % buy_pick)
			else:
				ok(owned_after.size() == owned_before.size() + 1 and bag_names.size() == bag_before,
					"§3: a class rune was bought for %dg and its hero's holding did not grow by it alone (bag %d -> %d, hero %d -> %d)" % [
						bought, bag_before, bag_names.size(), owned_before.size(), owned_after.size()] + " — %s" % buy_pick)
				ok(held_after.has(rn), "§3: the class rune bought is not held, unworn, by the hero it was offered to" + " — %s" % buy_pick)
			print("    bought `%s` for %dg — a %s rune" % [rn, bought,
				"crest" if Runes.is_party_rune(rune) else "class"])
	ok(bought > 0, "§3: the Peddler's rune Buy button spent nothing" + " — %s" % buy_pick)
	# **A PEDDLER OFFERS NO ABILITY DRAFT.** FD's defect, and the one thing on
	# this screen a player already found.
	#
	# ══ BATCH FM §6 — THE NEEDLE IS SCOPED, NOT WEAKENED ════════════════════
	#
	# This was `_has_text(shop, "draft")`: a bare substring over every Label,
	# Button and RichTextLabel on the screen. **EIGHT of the sixty live runes
	# carry the words "his drafted cards" in their own `desc`** — the gated pair
	# FK left owed — so a counter that happened to hold one turned this red for
	# a reason with nothing to do with FD's defect. **It fired on FM's pre-edit
	# run**: with the generated stat family out of the offer (FM §1) the counter
	# is authored-only, which raised the chance of one landing there, and the
	# seeded draw put Deepening Hex on it.
	#
	# **THE CLAIM IS THAT THE SCREEN TALKS ABOUT A DRAFT ON ITS OWN ACCOUNT.**
	# Text a rune brought with it is the rune's, so the offers' own `desc`
	# strings are subtracted and everything else is still swept — a header, a
	# price line or a Buy button naming one all still fail. **The source-level
	# pins are untouched and are the real fence** (`check_fd` §1f and
	# `test_batch_bo` §3 hold three needles each on `Run.draft_price()`,
	# `Run.award_draft_pick(` and `draft_pool_left`); this arm is the screen's
	# own reading and had been the loose one.
	var own_words: Array = []
	var live_offers: Array = shop.get("offers")
	for o in live_offers:
		own_words.append(String(((o as Dictionary)["rune"] as Dictionary).get("desc", "")))
	var screen_says: Array = []
	var shop_texts: Array = []
	_texts(shop, shop_texts)
	for t in shop_texts:
		if not String(t).contains("draft"):
			continue
		var brought := false
		for d in own_words:
			if String(d) != "" and String(t).contains(String(d)):
				brought = true
		if not brought:
			screen_says.append(String(t))
	ok(screen_says.is_empty(),
		"§3: the Peddler's screen names a DRAFT on its own account — FD's defect is back: %s" % [screen_says])
	# **AND THE SUBTRACTION IS NOT A HOLE.** A rune desc is only ever a label in
	# the offer column (a RichTextLabel since LQ, read by its parsed text); a BUTTON naming a draft is the defect itself and can
	# never be excused by a rune's text.
	var draft_buttons: Array = []
	var shop_btns: Array = []
	_buttons(shop, shop_btns)
	for b in shop_btns:
		if String((b as Button).text).to_lower().contains("draft"):
			draft_buttons.append(String((b as Button).text))
	ok(draft_buttons.is_empty(),
		"§3: the Peddler drew a BUTTON naming a draft — %s" % [draft_buttons])

	# (b) THE ELITE CACHE, ANSWERED A NODE LATER. FD's hole was in the ANSWER,
	# not the offer, so the cache is rolled, the party WALKS ON, and only then
	# is it answered — on the hero's screen the arrival opens (IB §1).
	var s2: Node = await _fresh_map(0)
	var looter: Dictionary = _run.party[1]
	var cands: Array = _run.roll_rune_candidates(looter)
	ok(not cands.is_empty(), "§3: an elite cache rolled NO rune candidates")
	if cands.is_empty():
		return
	looter["rune_candidates"] = looter.get("rune_candidates", []) + [cands]
	looter["rune_picks_owed"] = int(looter.get("rune_picks_owed", 0)) + 1
	# WALK ON — one whole node between the cache and the answer.
	var reach: Array = _run.reachable()
	ok(not reach.is_empty(), "§3: nowhere to walk to before answering the cache")
	if not reach.is_empty():
		_run.advance(int(reach[0]))
		_run.save_run()
	change_scene_to_file("res://scenes/map.tscn")
	for _i in 5:
		await process_frame
	var s3: Node = current_scene
	ok(int(looter.get("rune_picks_owed", 0)) == 1,
		"§3: the rune pick did not survive the step to the next node")
	# BATCH IB §1/§2 — THE ARRIVAL OPENS IT, ON THE HERO'S OWN SCREEN: the cache a node
	# later is the Mage's draft screen, put up as the party arrives, its RUNES section his
	# cache (he owes no card, so it is the only section).
	var ov: Node = Gate.hero_draft(s3)
	ok(ov != null and int(ov.get_meta("hero_draft")) == 1,
		"§3: the cache's pick did not open a node later, on the Mage's own screen")
	if ov != null:
		var live: Array = Gate.bound_buttons(ov, "_stage_draft_rune")
		ok(live.size() >= 1,
			"§3: the cache drew %d live buttons a node later — the pick is STRANDED"
				% live.size())
		# ES §1's defect: a RETIRED rune in a cache. The offer's own ids are
		# asked rather than its labels, because a retired rune keeps its name.
		var retired: Array = []
		for c in cands:
			var cid := String((c as Dictionary).get("id", ""))
			if cid != "" and bool(Runes.is_retired(cid)):
				retired.append(cid)
		ok(retired.is_empty(),
			"§3: the elite cache offered RETIRED runes — %s" % [retired])
		# BATCH GN — A RUNE ARRIVES IN THE POUCH, OR IN AN ENGINE SLOT IF IT IS AN
		# ENGINE RUNE (`Run.hold_rune`, GK's one door). GN's code moved what this
		# seed draws, the first candidate came up an engine rune, and a count of
		# the pouch alone read "no rune arrived" for a rune that did.
		# **BATCH HO §1 — AND IT IS LOOKED FOR WHERE ITS KIND LANDS.** GN's count was
		# the hero's two lists. Since HL §1 a core rune taken from a cache is not
		# slotted — it waits in the bag — and since HO a crest rune is worn in the
		# crest, so that count read "no rune arrived" for either whenever the seed
		# drew one first (seven of this Mage's fifteen). Asked in two arms: the
		# party holds exactly this rune more than it did, and it sits where
		# `Run.hold_rune` puts its kind. `first` is read off the list the buttons
		# were built from (`Run.rune_choice`), which is what the press indexes.
		var first: Dictionary = (_run.rune_choice(looter) as Array)[0]
		var first_name := String(first.get("name", "?"))
		var kind := "core" if String(first.get("engine", "")) != "" \
			else ("crest" if Runes.is_party_rune(first) else "ordinary")
		var cache_pick := "%s (a %s rune), the first of the Mage's rolled cache as Run.rune_choice orders it" % [first_name, kind]
		# BATCH HR §1 — WHERE EACH KIND LANDS SINCE THE BAG SPLIT: an ordinary rune worn
		# while a slot is free, a crest rune in the free crest, and otherwise HELD — a
		# class or core rune by its hero, unworn (the bag until HR), a crest rune in the
		# bag — or waiting on that holding's panel when it is full.
		var want := "his holding"
		if kind == "ordinary" and int(_run.runes_worn(looter)) < int(_run.rune_slots()):
			want = "the hero"
		elif kind == "crest" and (_run.party_runes as Array).size() < int(_run.PARTY_RUNE_SLOTS):
			want = "the crest"
		elif kind == "crest":
			want = "the full-bag panel" if bool(_run.bag_full()) else "the bag"
		elif bool(_run.holding_full(looter)):
			want = "the full-holding panel"
		var held_before: Array = _run.party_rune_names()
		# The first rune, pressed through its own button, and the screen's Confirm.
		if not live.is_empty():
			(live[0] as Button).emit_signal("pressed")
			await process_frame
		var conf: Array = Gate.bound_buttons(Gate.hero_draft(s3), "_confirm_hero_draft")
		ok(not conf.is_empty(), "§3: the cache's rune was chosen and the Mage's screen would not confirm" + " — %s" % cache_pick)
		if not conf.is_empty():
			(conf[0] as Button).emit_signal("pressed")
		await process_frame
		await process_frame
		var gained: Array = (_run.party_rune_names() as Array).filter(
			func(n): return not held_before.has(n))
		ok(gained == [first_name],
			"§3: the cache pick was answered and the party gained %s, not the rune it pressed (%s)" % [
				gained, first_name])
		var named := func(list: Array) -> bool:
			return list.any(func(r): return String((r as Dictionary).get("name", "")) == first_name)
		var worn_l: Array = (looter.get("runes", []) as Array).filter(func(r): return bool((r as Dictionary).get("equipped", false)))
		var slotted_l: Array = (looter.get("engines", []) as Array).filter(func(r): return bool((r as Dictionary).get("equipped", false)))
		var held_l: Array = ((looter.get("runes", []) as Array) + (looter.get("engines", []) as Array)).filter(
			func(r): return not bool((r as Dictionary).get("equipped", false)))
		var got := "nowhere"
		if named.call(worn_l):
			got = "the hero"
		elif named.call(slotted_l):
			got = "an engine slot"
		elif named.call(held_l):
			got = "his holding"
		elif named.call(_run.party_runes):
			got = "the crest"
		elif named.call(_run.rune_bag):
			got = "the bag"
		elif named.call(_run.pending_rune_drops):
			got = "the full-bag panel" if Runes.is_party_rune(first) else "the full-holding panel"
		ok(got == want,
			"§3: the cache's first rune %s, a %s rune, landed on %s, not %s" % [first_name, kind, got, want])
		print("    the cache's first rune: %s, a %s rune — it went to %s" % [first_name, kind, got])
		ok(int(looter.get("rune_picks_owed", 0)) == 0,
			"§3: the cache pick was answered and is still owed" + " — %s" % cache_pick)
		print("    the cache was answered a node later: %d candidates, %d retired" % [
			cands.size(), retired.size()])

	# (c) WHAT A BOSS ACTUALLY AWARDS.
	var boss_rune_doors: Array = []
	# **THE HOLDER IS DECLARED WITH `:=`, NOT `: String =`, AND THAT IS NOT A
	# STYLE CHOICE.** `build_pin_manifest.py` binds a holder off
	# `var\s+(\w+)\s*:?=`, which an explicitly typed declaration does not
	# match — so every literal this gate pins into `scripts/battle.gd` was
	# invisible to the manifest and to `check_ed` until these two lines were
	# rewritten. Measured: 1412 pins before, 1418 after.
	var src := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	var at := src.find("func _resolve_boss")
	# BATCH IT §3b — RE-POINTED: 4000 characters ran 1806 past `_resolve_boss` through seven functions, so 45% of what the
	# absence below read was not the function it names. The slice is the function's own block, and it says so.
	var body := Gate.block(src, at) if at >= 0 else ""
	ok(Gate.within(src, at, body), "§3(c): the slice ends inside `_resolve_boss`")
	# BATCH IB §1 — `Run.queue_rune_pick` is the one door a rune cache's pick is queued
	# through since IB (the elite's spoils wrote `rune_picks_owed` here by hand until then).
	for door in ["roll_rune_candidates", "grant_rune", "queue_rune_pick"]:
		if body.contains(door):
			boss_rune_doors.append(door)
	ok(boss_rune_doors.is_empty(),
		"§3: `_resolve_boss` now reaches a rune door (%s) — the brief's `boss trophy` has become real and this claim is stale"
			% [boss_rune_doors])
	print("    a boss awards a relic, a slot rung, an ability pick and a talent point — NO rune")


# ── §4 — THE BENCH LEVER, AND THE LINE THAT WENT WITH THE CONDITIONS ────────
#
# **THIS SECTION DROVE A RUNE'S CONDITION ON AND OFF BY BENCHING, AND BATCH FN
# RETIRED THE CONDITIONS.** EZ–FC authored twenty-one runes and gated eight on
# the loadout; FK retired both gated secondaries going forward; FN took them off
# the eight and removed the predicates, the two line builders and the
# `RUNE CONDITIONS` line both screens drew.
#
# **THE LEVER ITSELF IS NOT WHAT WENT, SO THE DRIVE IS NOT WHAT GOES.** The
# claim underneath was never really about runes: `_toggle_loadout` re-opens the
# panel it just acted on, so the tag line is rebuilt from the live member and
# there is no cached count to go stale. **That is now asserted against the
# `CARRIED BY TAG` census** — ES §4's line, which stays because the tags are
# player-facing on the draft card and are not conditions (EK) — with the
# retired line asserted ABSENT on both surfaces beside it. A negative anchor
# with a positive arm through the same press, which is what stops "no
# RUNE CONDITIONS line" being what an unopened panel prints.
func _s4_bench_a_condition() -> void:
	print("\n§4 — the bench lever, and the retired condition line")
	var s: Node = await _fresh_map(3)
	var hero: Dictionary = _run.party[0]
	# Give him cards through the run's own door, until the drafted half carries
	# something a bench can actually move.
	var tag := ""
	var room_cards: Array = []
	for _i in 14:
		if not bool(_run.award_draft_pick(hero)):
			break
		var q: Array = hero.get("draft_candidates", [])
		if q.is_empty():
			break
		var name0 := String((q[0] as Array)[0])
		if String(_run.take_draft_ability(hero, name0)) != "":
			# At the cap, bench the last carried card to make room.
			var carried: Array = _run.equipped_ability_names(hero)
			if carried.is_empty():
				break
			room_cards.append(String(carried[carried.size() - 1]))
			if String(_run.take_draft_ability(hero, name0,
					String(carried[carried.size() - 1]))) != "":
				break
		# The tag to pull on: one the DRAFTED half carries, so a bench moves it.
		var drafted_now: Array = _run.equipped_ability_names(hero)
		for t in Classes.TAG_ORDER:
			if int(Classes.tag_count(drafted_now, String(t))) >= 2:
				tag = String(t)
				break
		if tag != "":
			break
	var hand_s := "the drafted hand %s, the head card of each seeded rolled offer taken in turn, benching %s (the last carried card each time the kit was full) to make room" % [
		str(_run.equipped_ability_names(hero)), str(room_cards)]
	ok(tag != "", "§4: no tag reached two drafted cards on a full Berserker kit" + " — %s" % hand_s)
	if tag == "":
		return
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the tag pulled on is the FIRST in
	# TAG_ORDER that two of his carried cards hold after a seeded run of drafts,
	# and each card benched is the first carried one that holds it — so a card or
	# a tag row that moves re-selects both in silence. Every FAIL line about the
	# bench names the tag, its count and (once there are any) the cards benched.
	var pick_s := "pulling on %s, the first tag in TAG_ORDER two carried cards hold (%d of them)" % [
		tag, int(Classes.tag_count(_run.equipped_ability_names(hero), tag))] + "; %s" % hand_s
	# THE PANEL, AND ITS LINE. The needle is the WHOLE joined census exactly as
	# `map_screen` builds it, not one `TAG n` pair: at ten carried cards a count
	# of 1 is a substring of a count of 13, and a needle that can match a
	# neighbour is a needle that passes for the wrong reason.
	s.call("_open_loadout_panel", 0)
	await process_frame
	var ov: Node = _overlay(s, 60)
	ok(ov != null, "§4: the loadout panel did not open")
	if ov == null:
		return
	var before := _census_needle(hero)
	ok(_has_text(ov, before),
		"§4: the loadout panel does not show its own census `%s`" % before + " — %s" % pick_s)
	ok(not _has_text(ov, "RUNE CONDITIONS"),
		"§4: the loadout panel still draws a `RUNE CONDITIONS` line — FN retired both conditions")
	# BENCH UNTIL THE CENSUS MOVES. Every bench is a real press on the panel's
	# own row.
	var benched: Array = []
	for _i in 8:
		var live_ov: Node = _overlay(s, 60)
		if live_ov == null:
			break
		var carried2: Array = _run.equipped_ability_names(hero)
		var hit := ""
		for c in carried2:
			if Classes.card_tags(String(c)).has(tag):
				hit = String(c)
				break
		if hit == "":
			break
		# **THE ROW'S BUTTON IS `Bench`, NOT THE ABILITY'S NAME.** The name is
		# the Label beside it, so the row is found by its Label and the press
		# lands on its sibling Button — which is what a player clicks.
		# **BATCH LJ §2 — THE ROW IS A TILE NOW, AND THE TILE IS THE PRESS**: the hero window's Abilities tab draws a
		# card a tile, bound `_toggle_loadout` to the hero and the card, and one click on a carried card's tile benches it.
		if not _press_loadout_tile(live_ov, 0, hit):
			note("the loadout panel drew no pressable Bench row for `%s`" % hit)
			_dead_buttons.append("loadout row %s" % hit)
			_run.unequip_earned_ability(hero, hit)
		benched.append(hit)
		await process_frame
		await process_frame
		if _census_needle(hero) != before:
			break
	ok(not benched.is_empty(), "§4: nothing could be benched to move the census — %s" % pick_s)
	var after := _census_needle(hero)
	ok(after != before,
		"§4: %d %s cards were benched and the census did not move (`%s`) — %s; benched %s" % [
			benched.size(), tag, after, pick_s, benched])
	# AND THE SCREEN SAYS SO, on the panel the press landed on.
	var ov2: Node = _overlay(s, 60)
	if ov2 == null:
		s.call("_open_loadout_panel", 0)
		await process_frame
		ov2 = _overlay(s, 60)
	ok(ov2 != null and _has_text(ov2, after),
		"§4: the panel does not show the census `%s` after the bench — %s; benched %s"
			% [after, pick_s, benched])
	ok(ov2 != null and not _has_text(ov2, before),
		"§4: the panel still shows the census it had BEFORE the bench — there is a cached count — %s; benched %s"
			% [pick_s, benched])
	# AND BACK ON. The lever works in both directions or it is not a lever.
	for b in benched:
		var back_ov: Node = _overlay(s, 60)
		# BATCH LJ §2 — and one click on a benched card's tile carries it again, the same binding.
		if back_ov == null or not _press_loadout_tile(back_ov, 0, String(b)):
			note("the loadout panel drew no pressable tile to carry `%s` again" % String(b))
			_dead_buttons.append("loadout tile %s (carry)" % String(b))
			_run.equip_earned_ability(hero, String(b))
		await process_frame
		await process_frame
	ok(_census_needle(hero) == before,
		"§4: the benched cards were carried again and the census did NOT come back — %s; benched %s"
			% [pick_s, benched])
	# BATCH IH §3 — THE CENSUS IS THE KIT PANEL's ALONE: the sheet shows what the hero is, and the
	# panel above — where the bench happens, driven both ways — is the one screen that counts his
	# cards by tag. The sheet carrying none is the negative half of that.
	_run.hero_screen_idx = 0
	change_scene_to_file("res://scenes/party.tscn")
	for _i in 5:
		await process_frame
	var sheet: Node = current_scene
	ok(_scene_name() == "Party", "§4: the hero sheet did not open (got %s)" % _scene_name())
	ok(not _has_text(sheet, "CARRIED BY TAG"),
		"§4: the hero sheet still draws a `CARRIED BY TAG` census — it is the Kit panel's (IH §3)")
	print("    %s pulled, %d cards benched and carried back, and the census followed both ways" % [
		tag, benched.size()])


# BATCH LJ §2 — a card's tile on the hero window's Abilities tab, found by its binding (`_toggle_loadout` with the
# hero's index and the card's name), pressed as the mouse presses it. False when no live tile is bound so.
func _press_loadout_tile(ov: Node, idx: int, card: String) -> bool:
	for b in Gate.bound_buttons(ov, "_toggle_loadout"):
		var a: Array = Gate.bound_args(b, "_toggle_loadout")
		if a.size() >= 2 and int(a[0]) == idx and String(a[1]) == card and not (b as Button).disabled \
				and not (b as Button).is_queued_for_deletion():
			(b as Button).emit_signal("pressed")
			return true
	return false


# The `CARRIED BY TAG` line's own middle, built exactly as `map_screen` builds
# it — `Classes.tag_census` over the WHOLE bar, every tag including the zeroes,
# joined with three spaces. One builder, so this needle cannot drift from the
# screen's without the screen changing.
func _census_needle(member: Dictionary) -> String:
	var census: Dictionary = Classes.tag_census(_run.loadout_ability_names(member))
	var held: Array = []
	for t in Classes.TAG_ORDER:
		held.append("%s %d" % [String(t), int(census[String(t)])])
	return "   ".join(PackedStringArray(held))


# ── §5 — THE POUCH ──────────────────────────────────────────────────────────
#
# CT §3's three outcomes, and §3 was emphatic that the last two must not be
# conflated: it LANDS; there is NO SLOT (a choice, queued as a swap offer); the
# STACK is full (a refusal, with a message). The slot count is a ladder on the
# zone boss, exactly as the ability cap is.
func _s5_the_pouch() -> void:
	print("\n§5 — the pouch")
	# **THE POUCH LADDER IS INDEXED BY THE ZONE YOU ARE STANDING IN, NOT BY
	# BOSSES CLEARED** — `ITEM_SLOTS_BY_ZONE[zone_idx]` — and the ABILITY
	# ladder is indexed by bosses cleared. The two part company on the third
	# boss, which is exactly why they are two functions and not one.
	var slots: Array = []
	await _fresh_map(0)
	for z in 3:
		_run.zone_idx = z
		slots.append(int(_run.item_slots()))
	print("    pouch slots by zone standing in: %s" % [slots])
	ok(slots == [4, 5, 6],
		"§5: the pouch ladder read %s, not the [4, 5, 6] ITEM_SLOTS_BY_ZONE states"
			% [slots])
	_run.zone_idx = 0
	# A PURCHASE, on the real shop screen.
	await _fresh_map(0)
	_run.items.clear()
	_run.gold = 2000
	_run.save_run()
	change_scene_to_file("res://scenes/shop.tscn")
	for _i in 4:
		await process_frame
	var shop: Node = current_scene
	var gold0: int = int(_run.gold)
	var slots0: int = int(_run.slots_used())
	var bought := _press(shop, ["Health"])
	var health_pick := "%s, the first enabled shop button whose text begins `Health`" % (bought if bought != "" else "none")
	ok(bought != "", "§5: the shop drew no consumable button to press")
	await process_frame
	await process_frame
	ok(int(_run.gold) < gold0, "§5: a consumable was bought and no gold was spent" + " — %s" % health_pick)
	ok(int(_run.items.get("health", 0)) >= 1, "§5: a Health Potion was bought and did not arrive" + " — %s" % health_pick)
	ok(int(_run.slots_used()) == slots0 + 1, "§5: the purchase took no pouch slot" + " — %s" % health_pick)
	# A FULL STACK IS A WALL. Buy until the cap, then buy once more.
	var cap: int = int(_run.item_stack_cap("health"))
	var passes := 0
	while int(_run.items.get("health", 0)) < cap and passes < 20:
		passes += 1
		var shop2: Node = current_scene
		if _press(shop2, ["Health"]) == "":
			break
		await process_frame
		await process_frame
	ok(int(_run.items.get("health", 0)) == cap,
		"§5: the stack could not be filled to its cap of %d (reached %d)" % [
			cap, int(_run.items.get("health", 0))] + " — %s" % health_pick)
	ok(bool(_run.item_full("health")), "§5: a full stack does not read as full" + " — %s" % health_pick)
	var before_refusal: int = int(_run.gold)
	var stack_before: int = int(_run.items.get("health", 0))
	var shop3: Node = current_scene
	_press(shop3, ["Health"])
	await process_frame
	await process_frame
	ok(int(_run.items.get("health", 0)) == stack_before,
		"§5: a FULL stack accepted another purchase — %d → %d" % [
			stack_before, int(_run.items.get("health", 0))] + " — %s" % health_pick)
	ok(int(_run.gold) == before_refusal,
		"§5: the refused purchase took %dg anyway" % (before_refusal - int(_run.gold)) + " — %s" % health_pick)
	# THE SELL. Two presses — arm, then confirm — which is the screen's own
	# guard against a mis-click selling a potion the player needs.
	var shop4: Node = current_scene
	var gold_b: int = int(_run.gold)
	var have_b: int = int(_run.items.get("health", 0))
	var armed := _press(shop4, ["Sell +"])
	var sell_pick := "%s, the first enabled shop button whose text begins `Sell +`" % (armed if armed != "" else "none")
	ok(armed != "", "§5: the shop drew no Sell button")
	await process_frame
	await process_frame
	var shop5: Node = current_scene
	ok(int(_run.items.get("health", 0)) == have_b,
		"§5: the FIRST press of Sell sold the item — the confirm step is gone" + " — %s" % sell_pick)
	var sold := _press(shop5, ["Sure? +"])
	ok(sold != "", "§5: the armed Sell drew no `Sure?` confirm" + " — %s" % sell_pick)
	await process_frame
	await process_frame
	# **A SELL TAKES THE WHOLE STACK AND FREES THE SLOT** (CT §2: a partial
	# stack cannot be split across slots, so there is no "sell three of six").
	ok(int(_run.items.get("health", 0)) == 0 and not _run.items.has("health"),
		"§5: the confirmed sell left %d in the pouch — the stack and its SLOT go together"
			% int(_run.items.get("health", 0)) + " — %s, confirmed by `%s`" % [sell_pick, sold])
	ok(int(_run.slots_used()) == 0,
		"§5: the sold stack did not free its slot (%d used)" % int(_run.slots_used()) + " — %s, confirmed by `%s`" % [sell_pick, sold])
	ok(int(_run.gold) > gold_b, "§5: the confirmed sell paid nothing" + " — %s, confirmed by `%s`" % [sell_pick, sold])
	print("    bought %d to the cap, the refusal held, sold the stack for %dg" % [
		have_b, int(_run.gold) - gold_b])
	# NO SLOT IS A CHOICE, NOT A REFUSAL. Fill every slot with other kinds and
	# then offer one more.
	await _fresh_map(0)
	_run.items.clear()
	var kinds: Array = []
	for id in _run.ITEM_INFO:
		kinds.append(String(id))
	var filled := 0
	for id2 in kinds:
		if int(_run.slots_free()) < 1:
			break
		_run.add_item(String(id2), 1)
		filled += 1
	ok(int(_run.slots_free()) == 0,
		"§5: the pouch could not be filled — %d free after %d kinds" % [
			int(_run.slots_free()), filled])
	var spare := ""
	for id3 in kinds:
		if not _run.items.has(String(id3)):
			spare = String(id3)
			break
	if spare != "":
		# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the arriving kind is the FIRST
		# in `ITEM_INFO`'s order the filled pouch does not hold, so an item added
		# or moved there re-selects it in silence; every FAIL line about the
		# arrival names it.
		var pick_s := "the arrival is `%s`, the first kind in ITEM_INFO order the pouch (%d kinds) does not hold" % [
			spare, filled]
		var queued_before: int = int(_run.pending_item_offers.size())
		var landed: bool = bool(_run.offer_item(spare))
		ok(landed, "§5: a NEW kind arriving at a full pouch was not queued as a choice — %s" % pick_s)
		ok(int(_run.pending_item_offers.size()) == queued_before + 1,
			"§5: the no-slot arrival queued no swap offer — %s" % pick_s)
		ok(not _run.items.has(spare),
			"§5: the no-slot arrival was taken anyway, over the slot cap — %s" % pick_s)
		print("    the pouch filled at %d kinds; `%s` queued as a CHOICE, not refused"
			% [filled, spare])


# ── §6 — A ZONE BOSS AWARD AT AN EXHAUSTED POOL ────────────────────────────
#
# EA §1: a zone-boss award ALWAYS PAYS, and the baseline it replaced was
# SILENCE. EH §1 added the third tier when EG broke EA's floor. The chain is
# spec boss pool → spec draft pool → class pool, and this drives a hero whose
# first two are empty so the third is SEEN paying rather than reasoned about.
func _s6_the_exhausted_pool() -> void:
	print("\n§6 — a zone boss award at an exhausted pool")
	var s: Node = await _fresh_map(2)
	var hero: Dictionary = _run.party[2]
	# TIER 1 — the ordinary award, so the fallback is measured against it.
	hero["bm_abilities"] = []
	hero["bm_equipped"] = []
	hero["bm_candidates"] = []
	hero["bm_picks_owed"] = 0
	ok(bool(_run.award_ability_pick(hero)), "§6: the ordinary boss award paid nothing")
	var tier1: Array = hero["bm_candidates"]
	print("    tier 1 (the boss pool) offered %d" % (tier1[0] as Array).size())
	# TIER 2 — the BOSS pool emptied, by OWNING everything in it.
	# `owned_ability_names` is what each roll subtracts, so a hero who holds the
	# whole spec boss pool falls through to the fallback and nowhere else.
	#
	# **BATCH GP — THIS WAS TIER 3 AND THE CHAIN IS TWO TIERS NOW.** The pool
	# merge put the spec draft pool and the class-wide pool into one, so what
	# EH §1 added as a third tier is the second tier's own depth: the arm below
	# empties the boss pool alone and reads the fallback paying out of the whole
	# CLASS pool. Emptying the draft pool as well — which is what the old arm
	# did next — would now empty the chain and prove nothing but silence.
	hero["bm_candidates"] = []
	hero["bm_picks_owed"] = 0
	# **THE POOLS ARE ASKED THROUGH `Run.draft_pool_left`, WHICH IS THE DRAFT'S
	# OWN DOOR.** `Classes.spec_draft_pool` / `class_draft_pool` are the table
	# and `check_da` §3 forbids a gate reading them — rightly: a gate that
	# re-derives a corpus is a gate that goes stale the day the corpus moves.
	# The run's door answers the membership question the flat corpus cannot,
	# and it answers it after the owned filter, which is what this section is
	# manipulating.
	var spec := String(hero.get("spec", ""))
	var everything: Array = []
	for n in Classes.boss_pool(String(hero.get("key", ""))):  # LS: the class's boss pool
		everything.append(String(n))
	hero["bm_abilities"] = everything.duplicate()
	hero["bm_equipped"] = []
	ok(_run.roll_spec_ability_offer(hero).is_empty(),
		"§6: the class BOSS pool is not empty with every one of its names held")
	# AND THE POSITIVE ARM BESIDE IT: the fallback is not empty, so what pays
	# below is the fallback paying rather than the boss pool quietly refilling.
	ok(not _run.roll_draft_fallback_offer(hero).is_empty(),
		"§6: the class DRAFT pool is empty too — the tier below cannot be read")
	var paid: bool = bool(_run.award_ability_pick(hero))
	ok(paid, "§6: THE AWARD PAID NOTHING at an exhausted pool — EA §1's silence is back")
	if not paid:
		return
	var q: Array = hero["bm_candidates"]
	var offer: Array = q[q.size() - 1]
	ok(not offer.is_empty(), "§6: the third tier queued an EMPTY offer")
	var from_class: Array = []
	for n3 in _run.draft_pool_left(hero):
		from_class.append(String(n3))
	for held in _run.owned_ability_names(hero):
		from_class.append(String(held))
	var outside: Array = []
	for c in offer:
		if not from_class.has(String(c)):
			outside.append(String(c))
	ok(outside.is_empty(),
		"§6: the class fallback offered a card that is not in the class pool — %s" % [outside])
	print("    tier 2 (the class pool) offered %d: %s" % [offer.size(), offer])
	# AND IT IS ANSWERABLE ON THE REAL CARD. A tier that pays an offer nobody
	# can press is the same silence with more steps. **BATCH ID §1 — ON THE HERO's OWN
	# SCREEN**, the zone boss's offer in ABILITIES (the pick overlay is retired): its card staged
	# by its own button, the bench named where the cap asks one, and the screen's Confirm.
	s.call("_open_hero_draft", 2)
	await process_frame
	var ov: Node = Gate.hero_draft(s)
	ok(ov != null, "§6: the fallback award drew no offer on the hero's screen")
	if ov != null:
		var live: Array = Gate.bound_buttons(ov, "_stage_boss").map(
			func(b): return String(Gate.bound_args(b, "_stage_boss")[1]))
		ok(live.size() >= offer.size(),
			"§6: the screen drew %d live buttons for a %d-card fallback offer" % [
				live.size(), offer.size()])
		var held_before: int = int((hero["bm_abilities"] as Array).size())
		var cb: Button = Gate.bound_button(ov, "_stage_boss", [2, String(offer[0])])
		var fb_pick := "%s, the first card of the rolled class-pool fallback offer (%d cards)" % [String(offer[0]), offer.size()]
		ok(cb != null, "§6: the fallback card `%s` drew no pressable button" % String(offer[0]))
		if cb != null:
			cb.emit_signal("pressed")
			await process_frame
			for step in Gate.bound_buttons(Gate.hero_draft(s), "_open_drop_overlay"):
				if String(Gate.bound_args(step, "_open_drop_overlay")[1]) == "ability":
					(step as Button).emit_signal("pressed")
					await process_frame
					var bench: Array = Gate.pick_choices(_overlay(s, 64))
					if not bench.is_empty():
						(bench[0] as Button).emit_signal("pressed")
						await process_frame
			var conf: Array = Gate.bound_buttons(Gate.hero_draft(s), "_confirm_hero_draft")
			if not conf.is_empty():
				(conf[0] as Button).emit_signal("pressed")
		await process_frame
		await process_frame
		ok(int((hero["bm_abilities"] as Array).size()) == held_before + 1,
			"§6: the fallback card was pressed and the hero did not gain it" + " — %s" % fb_pick)


# ── §7 — THE SKILL CHECK, ALL FOUR CASES ────────────────────────────────────
#
# CM/CN/CS's four: the normal check, the gated check, the defensive check and
# the Sharpshooter's SEQUENCE. **THEY SHARE ONE BAR AND ONE SET OF ZONES**, and
# the zones are a PROFILE rather than constants — so what is driven here is the
# bar itself, at real positions, on a real battle scene with autoplay off.
func _s7_the_skill_check() -> void:
	print("\n§7 — the skill check, all four cases")
	# **THE FOUR CASES NEED TWO PARTIES.** The defensive check belongs to the
	# Warden and the sequence to the Sharpshooter; the Warden and the Berserker
	# are both WARRIOR specs, so one party cannot hold the Warden, a gated
	# ability's owner and the Sharpshooter at once.
	var scene: Node = await Gate.spawn(self,
		["berserker", "pyromancer", "holy", "sharpshooter"], {"deterministic": true})
	var ss: BattleUnit = null
	var gated_owner: BattleUnit = null
	var gated_ab: Ability = null
	for h in scene.get("heroes"):
		if h.is_companion:
			continue
		if h.has_engine("lethal_aim"):
			ss = h
		for a in h.abilities:
			if a != null and a.gated and gated_ab == null:
				gated_ab = a
				gated_owner = h
	ok(ss != null, "§7: the party has no Sharpshooter")
	if ss == null:
		return
	var ss_pick := "%s, the last seated hero holding lethal_aim" % ss.unit_name
	# (1) THE ORDINARY CHECK. Dead centre is Perfect, 0.60 is a Good, the far
	# end is a Sloppy — and the bar is VISIBLE while it grades.
	var g_perfect := await _bar(scene, "", 0.5)
	var g_good := await _bar(scene, "", 0.6)
	var g_fail := await _bar(scene, "", 0.99)
	print("    ordinary: centre=%s  0.60=%s  0.99=%s   hint=`%s`" % [
		g_perfect, g_good, g_fail, String(scene.sc_hint.text)])
	ok(g_perfect == "perfect", "§7: a centred press graded %s, not perfect" % g_perfect)
	ok(g_good == "good", "§7: a press at 0.60 graded %s, not good" % g_good)
	ok(g_fail == "fail", "§7: a press at the far end graded %s, not a Sloppy" % g_fail)
	ok(String(scene.sc_hint.text) == String(scene.SC_HINT_NORMAL),
		"§7: the ordinary bar's line is `%s`, not the plain one" % String(scene.sc_hint.text))
	# (2) THE GATED CHECK — the stakes are ON THE BAR at the moment of the
	# press (CM §1), and a Sloppy loses the cast while spending nothing.
	var g_gated := await _bar(scene, "gated", 0.99)
	ok(g_gated == "fail", "§7: the gated bar graded %s at the far end" % g_gated)
	ok(String(scene.sc_hint.text).contains("LOSES THIS CAST"),
		"§7: the gated bar does not name the stakes (was: `%s`)" % String(scene.sc_hint.text))
	# **A GATED ABILITY IS A DRAFT CARD, NOT A BASE KIT SLOT** — the five in
	# the tree (Reckless Abandon, Boil Over, Requiem, Unleash, Death Ray) are
	# all pool cards, so a party that has not drafted one carries none. It is
	# fetched from the pool by the same door the draft card renders through.
	if gated_ab == null:
		for pool_name in ["Reckless Abandon", "Boil Over", "Unleash", "Requiem"]:
			var cand: Ability = Classes.pool_ability(String(pool_name))
			if cand != null and cand.gated:
				gated_ab = cand
				# The card's own spec owner, so the resource the refusal is
				# asserted not to spend is the one the cast would have spent.
				for h3 in scene.get("heroes"):
					if not h3.is_companion and gated_owner == null:
						gated_owner = h3
				break
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the gated card is the FIRST one
	# found in the seated heroes' kits (hero order, then slot order), else the
	# first of the pool list above that is gated — so a kit or a gated flag that
	# moves re-selects it in silence. Every FAIL line about the gated failure
	# names the card, its owner and which of the two routes found it (a kit card
	# is the very object its owner holds; the pool's is a fresh copy).
	var gated_pick: String = "none" if gated_ab == null else (
		"the gated card is %s on the %s, the first gated card in the seated kits"
			% [gated_ab.display_name, gated_owner.unit_name]
		if gated_owner != null and gated_owner.abilities.has(gated_ab)
		else "the gated card is %s, the first gated card of the pool list (no seated kit holds one), driven on the %s"
			% [gated_ab.display_name,
				(gated_owner.unit_name if gated_owner != null else "nobody")])
	ok(gated_ab != null,
		"§7: no gated ability could be found in the pool — the case cannot be driven")
	if gated_ab != null:
		# **THE METER AND THE COOLDOWN ARE PUT SOMEWHERE THEY CAN FALL FROM.**
		# A hero at zero resource and no cooldown satisfies both arms below no
		# matter what `_gated_failure` does — an injected `resource -= 1`
		# clamps at zero and the gate reads clean. Found by arming exactly that
		# control against this section and watching it NOT bite.
		gated_owner.resource = 40.0
		gated_owner.cooldowns[gated_ab.display_name] = 2
		var res_before: float = float(gated_owner.resource)
		var cd_before: int = int(gated_owner.cooldowns.get(gated_ab.display_name, 0))
		ok(res_before > 0.0 and cd_before > 0,
			"§7: the gated arms are standing on a zero meter and no cooldown — they cannot fall — %s"
				% gated_pick)
		await scene._gated_failure(gated_owner, gated_ab)
		ok(is_equal_approx(float(gated_owner.resource), res_before),
			"§7: A GATED FAILURE SPENT THE RESOURCE — %s → %s. Nothing is spent but the turn. — %s"
				% [res_before, float(gated_owner.resource), gated_pick])
		ok(int(gated_owner.cooldowns.get(gated_ab.display_name, 0)) == cd_before,
			"§7: a gated failure started the cooldown — nothing is spent but the turn — %s"
				% gated_pick)
		print("    gated: `%s` lost on a Sloppy; %s and cooldown both unspent" % [
			gated_ab.display_name, gated_owner.resource_name])
	# (4) THE SHARPSHOOTER'S SEQUENCE. **HIS BAR IS HARDER IN SECONDS AND WIDER
	# AS A FRACTION, AND READING THE FRACTION IS THE WRONG READING** — CLAUDE.md
	# says so in as many words. `sweep_time` is his own literal (a 0.52 s pass),
	# and the half-widths are scaled so the TOLERANCE is a fixed 15% less than
	# everybody else's. A gate comparing `good_half` alone reads his window as
	# 63% WIDER and concludes the exception is backwards.
	var base: Dictionary = scene.SC_PROFILE_DEFAULT
	var prof: Dictionary = scene._sharpshooter_basic_profile(ss)
	var base_secs: float = float(base["good_half"]) * float(base["sweep_time"])
	var ss_secs: float = float(prof["good_half"]) * float(prof["sweep_time"])
	var base_p: float = float(base["perfect_half"]) * float(base["sweep_time"])
	var ss_p: float = float(prof["perfect_half"]) * float(prof["sweep_time"])
	print("    sharpshooter: good half %.4f of the track vs %.4f — but %.4f s vs %.4f s"
		% [float(prof["good_half"]), float(base["good_half"]), ss_secs, base_secs])
	ok(float(prof["good_half"]) > float(base["good_half"]),
		"§7: the Sharpshooter's Good FRACTION is not wider than the default — the derivation moved" + " — %s" % ss_pick)
	ok(ss_secs < base_secs,
		"§7: the Sharpshooter's Good tolerance is %.4f s against the default %.4f s — his bar is not harder"
			% [ss_secs, base_secs] + " — %s" % ss_pick)
	ok(ss_p < base_p,
		"§7: the Sharpshooter's Perfect tolerance is %.4f s against %.4f s" % [ss_p, base_p] + " — %s" % ss_pick)
	var off: float = ss_secs / base_secs
	ok(absf(off - (base_p / base_p * ss_p / base_p)) < 1.0,
		"§7: the two halves take DIFFERENT offsets — the exception is a slope, not an offset" + " — %s" % ss_pick)
	ok(absf((ss_p / base_p) - off) < 0.001,
		"§7: Good is scaled %.4f and Perfect %.4f — a fixed offset scales both the same"
			% [off, ss_p / base_p] + " — %s" % ss_pick)
	# THE FOCUS METER IS `second_resource`, and the press count comes off it.
	# The Focus meter is `second_resource`, and the press ladder is one press
	# below 50 and then one per `SS_SEQ_STEP` — so the four-press case needs the
	# meter at the top of its ladder rather than at some "max" field, which the
	# unit does not carry.
	ss.second_resource = int(scene.SS_SEQ_STEP) * int(scene.SS_SEQ_MAX_PRESSES)
	var full: Dictionary = scene._sharpshooter_basic_profile(ss)
	var presses: int = int(scene._sequence_presses(ss))
	print("    at %d Focus the sequence is %d presses (profile says %d)" % [
		int(ss.second_resource), presses, int(full.get("presses", 1))])
	ok(presses > 1,
		"§7: at full Focus the sequence is %d press — the multi-press case is unreachable"
			% presses + " — %s" % ss_pick)
	var landed := await _sequence(scene, full, 0.5)
	print("    every press centred: %d of %d landed" % [
		int(landed["landed"]), int(landed["pressed"])])
	ok(int(landed["pressed"]) == presses,
		"§7: the bar asked for %d presses and %d were taken" % [
			presses, int(landed["pressed"])] + " — %s" % ss_pick)
	ok(String(landed["grade"]) == "perfect",
		"§7: every press was centred and the sequence graded %s" % String(landed["grade"]) + " — %s" % ss_pick)
	var partial := await _sequence(scene, full, 0.99)
	ok(String(partial["grade"]) == "fail",
		"§7: every press missed and the sequence graded %s" % String(partial["grade"]) + " — %s" % ss_pick)
	ok(int(partial["pressed"]) == 1,
		"§7: a Sloppy on the FIRST press did not end the sequence — %d presses were taken"
			% int(partial["pressed"]) + " — %s" % ss_pick)
	# (3) THE DEFENSIVE CHECK. **ITS BAR IS DRIVEN AND ITS JOIN CANNOT BE.**
	# `_defensive_brace` chooses between the bar and a bot roll on
	# `_nobody_can_press()`, which is `sim or autoplay or headless` — so under
	# `--headless` the player branch is unreachable BY CONSTRUCTION and no
	# headless gate can press it through an attack. That is what `check_cm_live`'s
	# four standing failures were until LF, which repaired it to drive the bar as
	# this section does and to read the bot's branch, each attack classified by the
	# brace's own log line. What CAN be driven headless is the bar itself, called
	# the way the brace calls it.
	scene.queue_free()
	await process_frame
	var dscene: Node = await Gate.spawn(self,
		["warden", "pyromancer", "holy", "beastmaster"], {"deterministic": true})
	var warden: BattleUnit = null
	var other: BattleUnit = null
	for h2 in dscene.get("heroes"):
		if h2.is_companion:
			continue
		if h2.has_engine("heavy_plating"):
			warden = h2
		elif other == null:
			other = h2
	ok(warden != null, "§7: the party has no Warden")
	ok(other != null, "§7: the party has no hero who is not the Warden")
	if warden == null or other == null:
		return
	var warden_pick := "%s, the last seated hero holding heavy_plating; %s, the first seated hero who holds none" % [
		warden.unit_name, other.unit_name]
	ok(bool(dscene._has_defensive_check(warden)), "§7: the Warden does not qualify to brace" + " — %s" % warden_pick)
	ok(not bool(dscene._has_defensive_check(other)),
		"§7: a hero with no defensive passive qualifies to brace" + " — %s" % warden_pick)
	var d_perfect := await _bar(dscene, "defensive", 0.5)
	ok(d_perfect == "perfect", "§7: a centred defensive press graded %s" % d_perfect)
	ok(String(dscene.sc_hint.text).contains("INCOMING"),
		"§7: the defensive bar's line is `%s`" % String(dscene.sc_hint.text))
	ok(dscene.sc_cancel == null,
		"§7: the defensive bar carries a Cancel — a hero cannot decline to be attacked")
	ok(bool(dscene._nobody_can_press()),
		"§7: `_nobody_can_press` is FALSE under --headless — the defensive brace's player branch is reachable now, and check_cm_live, which reads the bot's branch, should be re-derived")
	print("    defensive: the bar grades and says INCOMING with no Cancel; the")
	print("    BRACE's player branch is unreachable headless by construction")
	dscene.queue_free()
	await process_frame


# One press on the real bar, at `pos`, and the grade it produces.
func _bar(scene: Node, mode: String, pos: float) -> String:
	var out := ["", false]
	var task := func():
		out[0] = await scene._run_skill_check(false, mode, {})
		out[1] = true
	task.call()
	for _i in 400:
		if bool(out[1]):
			break
		if bool(scene.sc_active):
			ok(bool(scene.sc_root.visible), "§7: the bar graded while its UI was hidden")
			scene.sc_pos = pos
			scene._grade_skill_check()
		await process_frame
	return String(out[0])


# The sequence, pressed `presses` times at the same position.
func _sequence(scene: Node, profile: Dictionary, pos: float) -> Dictionary:
	var out := ["", false]
	var task := func():
		out[0] = await scene._run_skill_check(false, "", profile)
		out[1] = true
	task.call()
	var pressed := 0
	for _i in 2000:
		if bool(out[1]):
			break
		if bool(scene.sc_active):
			scene.sc_pos = pos
			scene._grade_skill_check()
			pressed += 1
		await process_frame
	var seq: Dictionary = scene.sc_sequence
	return {"grade": String(out[0]), "presses": int(seq.get("presses",
		int(profile.get("presses", 1)))), "landed": int(seq.get("landed", 0)),
		"pressed": pressed}


# ── §8 — THE END BOSS ───────────────────────────────────────────────────────
#
# **THIS IS A SECOND ARM AND IT SAYS SO.** §1's run is played straight and the
# autoplay bot loses in zone 3, so the end boss's own screen would go undriven
# on the honest arm alone. This fights it on its own — the real encounter, the
# real battle scene, the real end card — with the party at full health, and it
# is NOT evidence about the run's balance.
func _s8_the_end_boss() -> void:
	print("\n§8 — the end boss, reached and fought through the map")
	# **THE END BOSS SLOT ONLY EXISTS IN THE FINAL ZONE.** `_build_lattice`
	# appends it after the third zone's boss and links that boss's `next` to
	# it, so the way to stand in front of it is to BE in the last zone — which
	# `advance_zone` is the one door to.
	var s: Node = await _fresh_map(0)
	while bool(_run.has_next_zone()):
		_run.advance_zone()
	_run.zone_bosses_cleared = 3
	_run.slot_idx = _run.BOSS_SLOT
	_run.node_idx = 0
	_run.heal_party(1.0)
	ok(bool(_run.is_end_boss_slot(_run.END_BOSS_SLOT)),
		"§8: slot %d does not read as the end boss slot" % _run.END_BOSS_SLOT)
	var reach: Array = _run.reachable()
	ok(reach.size() == 1,
		"§8: the third zone's boss leads to %d nodes, not the one end boss" % reach.size())
	if reach.is_empty():
		return
	# **THE BATTLE SCENE'S PATH IS NEVER NAMED IN THIS FILE — NOT EVEN IN A
	# COMMENT.** `_on_node_pressed` is what a player presses and it is what
	# changes the scene; a gate that wrote that path itself would be
	# instantiating the battle by hand, which is DB §1's rule and `check_da`
	# §3's fingerprint. **The fingerprint is a plain substring match on the RAW
	# source, so PROSE ABOUT THE PATH TRIPS IT EXACTLY AS THE PATH DOES** —
	# measured, after the sentence above was written with the literal in it and
	# the gate went 42 / 2 on a file that instantiates nothing.
	OS.set_environment("DOD_AUTOPLAY", "1")
	OS.set_environment("DOD_ENEMIES_OFF", "")
	_run.save_run()
	change_scene_to_file("res://scenes/map.tscn")
	for _i in 5:
		await process_frame
	var mapscene: Node = current_scene
	ok(_scene_name() == "Map", "§8: the final zone's map did not open")
	mapscene.call("_on_node_pressed", int(reach[0]))
	for _i in 5:
		await process_frame
	ok(String(_run.encounter.get("type", "")) == "endboss",
		"§8: pressing the last node armed a `%s`, not the end boss"
			% String(_run.encounter.get("type", "")))
	var scene: Node = current_scene
	ok(_scene_name() == "Battle",
		"§8: the end boss's battle did not open — the screen is `%s`" % _scene_name())
	if _scene_name() != "Battle":
		return
	var names: Array = []
	for e in scene.get("enemies"):
		names.append(String(e.unit_name))
	print("    the board: %s" % [names])
	ok(not names.is_empty(), "§8: the end boss's board is empty")
	var guard := 0
	while not bool(scene.get("battle_over")) and guard < BATTLE_FRAME_CAP:
		Engine.time_scale = 100.0
		await process_frame
		guard += 1
	Engine.time_scale = 1.0
	ok(guard < BATTLE_FRAME_CAP, "§8: the end boss battle never ended in %d frames"
		% BATTLE_FRAME_CAP)
	for _i in 8:
		await process_frame
	var alive := 0
	for h in scene.get("heroes"):
		if not h.is_companion and not h.dead:
			alive += 1
	var labels := _labels(scene)
	var summary := false
	for l in labels:
		if String(l).begins_with("New Run") or String(l).begins_with("Copy summary"):
			summary = true
	ok(summary, "§8: the end boss ended and drew NO run-summary card — %s" % [labels])
	ok(not _run.active, "§8: the run is still active after the end boss died")
	print("    %d heroes standing, %s card drawn, run closed" % [
		alive, "summary" if summary else "no"])
	_end_boss_screen_seen = summary


# ── §9 — EVERY BUTTON ON EVERY SCREEN ───────────────────────────────────────
#
# **A BUTTON WITH NOTHING CONNECTED TO `pressed` IS A BUTTON THAT DOES NOTHING,
# AND IT IS THE ONE DEFECT CLASS A PLAYER FINDS IMMEDIATELY AND NO ASSERTION ON
# STATE EVER WILL.** 604 of them shipped once. This asks every visible, enabled
# button on every screen a run opens whether anything is listening, which needs
# no press and so is safe on the destructive ones (Sell, Discard, Confirm).
#
# **THE POPULATION IS PRINTED AS `n of m`**, because a census that walked
# nothing prints exactly like a census that found nothing wrong.
# **TWO EXEMPTIONS, AND BOTH ARE MECHANICAL RATHER THAN A LIST OF NAMES.**
# A list of names goes stale the day a screen is redrawn; a signature does not.
#
#   A MENU BUTTON's action lives on its POPUP (`id_pressed`), never on
#   `pressed` — the map's burger is one, and so is every submenu it opens.
#
#   A HOVER SURFACE is a `Button` used as the cheapest thing that can raise a
#   tooltip. The hero sheet's talent tree is 27 of them and `party_screen.gd`
#   says so in as many words: *"neither is clickable. `Button` survives only
#   because it is the cheapest hover surface; `disabled` stays false or the
#   tooltip stops firing."* The signature is exact — `focus_mode` NONE, an
#   ARROW cursor, and something connected to `mouse_entered` — and a control
#   that lost its handler would match none of the three.
#
# **BOTH ARE COUNTED AND PRINTED**, because an exemption nobody can see is how
# a real dead button gets filed under a sanctioned one.
var _census_screens := 0
var _census_buttons := 0
var _census_exempt := 0
var _census_hover := 0
var _census_menu := 0
var _census_dead: Array = []


func _is_hover_surface(btn: Button) -> bool:
	return btn.focus_mode == Control.FOCUS_NONE \
		and btn.mouse_default_cursor_shape == Control.CURSOR_ARROW \
		and not (btn.mouse_entered as Signal).get_connections().is_empty()


func _census(n: Node, where: String) -> void:
	_census_screens += 1
	var btns: Array = []
	_buttons(n, btns)
	var here := 0
	var exempt := 0
	for b in btns:
		var btn := b as Button
		if btn.disabled:
			continue
		here += 1
		_census_buttons += 1
		if not (btn.pressed as Signal).get_connections().is_empty():
			continue
		if btn is MenuButton or btn is OptionButton:
			exempt += 1
			_census_exempt += 1
			_census_menu += 1
			continue
		if _is_hover_surface(btn):
			exempt += 1
			_census_exempt += 1
			_census_hover += 1
			continue
		_census_dead.append("%s: `%s`" % [where, String(btn.text)])
	print("    %-34s %3d buttons%s" % [where, here,
		"   (%d are hover surfaces or menus)" % exempt if exempt > 0 else ""])


func _s9_every_button() -> void:
	print("\n§9 — every button on every screen a run opens")
	var s: Node = await _fresh_map(1)
	_census(s, "map (standing on the road)")
	# The overlays, each opened through the map's own door.
	var m0: Dictionary = _run.party[0]
	if bool(_run.award_draft_pick(m0)):
		s.call("_open_hero_draft", 0)
		await process_frame
		var d: Node = _overlay(s, 62)
		if d != null:
			_census(d, "the draft screen")
			var q: Array = m0.get("draft_candidates", [])
			if not q.is_empty():
				var card := String((q[0] as Array)[0])
				_press_exact(d, card)
				await process_frame
				var d2: Node = _overlay(s, 62)
				if d2 != null:
					_census(d2, "the draft, one card staged")
		s.call("_close_hero_draft")
		await process_frame
	# BATCH ID §1 — THE UPGRADE IS A SECTION OF THE HERO's SCREEN NOW (the pick overlay is
	# retired), so the draft still owed from the block above is cleared first and the screen
	# censused holds the upgrade alone.
	m0["draft_picks_owed"] = 0
	m0["draft_candidates"] = []
	_run.award_upgrade_pick(m0)
	s.call("_open_hero_draft", 0)
	await process_frame
	var up: Node = _overlay(s, 62)
	if up != null:
		_census(up, "the hero's screen, an upgrade alone")
		s.call("_shut_hero_draft")
		await process_frame
	# **A PANEL WITH NOTHING IN IT DRAWS ONE BUTTON, AND THAT IS A VACUOUS
	# CENSUS.** Both are stocked first — through the run's own doors — so the
	# rows themselves are what gets read.
	var m1: Dictionary = _run.party[1]
	# `grant_rune` RETURNS a rune and does not fit it, so a census that only called
	# the door would read an empty pouch and one Close button.
	# **BATCH HO §1 — PUT DOWN THROUGH `Run.hold_rune`, AS ITS CALLERS DO SINCE HK.**
	# The grant was appended to the hero's own list by hand, which seats a crest
	# rune (two of his nine) where no run puts one. Enough are granted that his
	# panel has rows whatever is drawn: a class rune worn or waiting in the bag.
	var m0r: Dictionary = _run.party[0]
	# BATCH MA — "whatever is drawn" is held, not hoped: four draws can all be crest runes (the seeded road dealt that), and
	# there are fewer crest runes than draws below.
	for _r in 12:
		if _r >= 4 and not (_run.rune_rows(m0r) as Array).is_empty():
			break
		var got: Dictionary = _run.grant_rune(m0r)
		if got.is_empty():
			break
		got["equipped"] = _r == 0
		_run.hold_rune(m0r, got)
	ok(not (_run.rune_rows(m0r) as Array).is_empty(),
		"§9: the rune pouch was stocked and lists no row — the census reads an empty panel")
	for _d in 4:
		if not bool(_run.award_draft_pick(m1)):
			break
		var dq: Array = m1.get("draft_candidates", [])
		if dq.is_empty():
			break
		_run.take_draft_ability(m1, String((dq[0] as Array)[0]))
	s.call("_open_rune_panel", 0)
	await process_frame
	var rp: Node = _overlay(s, 60)
	if rp != null:
		_census(rp, "the rune pouch")
		rp.queue_free()
		await process_frame
	s.call("_open_loadout_panel", 1)
	await process_frame
	var lp: Node = _overlay(s, 60)
	if lp != null:
		_census(lp, "the loadout panel")
		lp.queue_free()
		await process_frame
	_run.add_item("health", 2)
	s.call("_use_item", "health")
	await process_frame
	var tp: Node = _overlay(s, 70)
	if tp != null:
		_census(tp, "the item target picker")
		tp.queue_free()
		await process_frame
	# The four screens a node leads to, each opened as the map opens it.
	_run.gold = 900
	for pair in [["res://scenes/shop.tscn", "the Peddler"],
			["res://scenes/blacksmith.tscn", "the Blacksmith"],
			["res://scenes/party.tscn", "the hero sheet"]]:
		change_scene_to_file(String(pair[0]))
		for _i in 4:
			await process_frame
		if current_scene != null:
			_census(current_scene, String(pair[1]))
	# The bargain, armed the way an elite arms it. The screen rolls its own
	# three at `_ready` and refuses to open with no encounter — which is a
	# guard, so it is satisfied rather than bypassed.
	_run.active = true
	_run.encounter = {"type": "elite", "enemies": ["raider", "raider"],
		"theme": "Warband"}
	_run.arm_fixed_modifier("elite")
	change_scene_to_file("res://scenes/offer.tscn")
	for _i in 4:
		await process_frame
	if _scene_name() == "Offer":
		_census(current_scene, "the bargain")
	# The event, armed through its own door.
	if bool(_run.begin_event_node()):
		change_scene_to_file("res://scenes/event.tscn")
		for _i in 4:
			await process_frame
		if _scene_name() == "Event":
			_census(current_scene, "an event")
	# The main menu, which is where a run begins and ends. Its root node is
	# named `Screen`, so it is censused off the scene the tree is holding
	# rather than off a name match.
	_run.active = false
	change_scene_to_file("res://scenes/main_menu.tscn")
	for _i in 4:
		await process_frame
	if current_scene != null:
		_census(current_scene, "the main menu")
	print("    CENSUS: %d buttons across %d screens; %d exempt (menus and hover" % [
		_census_buttons, _census_screens, _census_exempt])
	print("    surfaces), %d with nothing connected" % _census_dead.size())
	ok(_census_screens >= 10,
		"§9: only %d screens were censused — the walk did not reach them" % _census_screens)
	ok(_census_buttons >= 100,
		"§9: only %d buttons were censused — the walk read almost nothing" % _census_buttons)
	ok(_census_dead.is_empty(),
		"§9: %d buttons have NOTHING connected to `pressed` — %s" % [
			_census_dead.size(), _census_dead.slice(0, 10)])


# ── §9b — THE NUMBERS ON THE SCREEN AGAINST THE NUMBERS IN THE RUN ─────────
#
# **A NUMBER THAT DISAGREES WITH ITS CARD IS THE DEFECT A PLAYER TRUSTS AND
# THE INSTRUMENTS CANNOT SEE**, because every gate in the tree reads `Run` and
# so does the label. This reads the LABEL — the rendered string on the shipped
# screen — and asks whether it says what the run says, before AND after an act
# that must move it. The second half is the one that catches a screen that
# does not refresh.
func _s9b_the_numbers() -> void:
	print("\n§9b — the numbers on the screen against the numbers in the run")
	var s: Node = await _fresh_map(1)
	_run.gold = 764
	_run.items.clear()
	_run.add_item("health", 2)
	_run.add_item("mana", 1)
	s.call("_draw_screen")
	await process_frame
	ok(_has_text(s, "Gold: %d" % int(_run.gold)),
		"§9b: the map footer does not say `Gold: %d`" % int(_run.gold))
	ok(_has_text(s, "Pouch  %d/%d slots" % [int(_run.slots_used()), int(_run.item_slots())]),
		"§9b: the map footer does not say `Pouch  %d/%d slots`" % [
			int(_run.slots_used()), int(_run.item_slots())])
	# THE HERO CARD'S HP, against the member the card is drawn from.
	var m: Dictionary = _run.party[0]
	m["hp"] = int(int(m["max_hp"]) * 0.5)
	s.call("_draw_screen")
	await process_frame
	# The card writes the bar's numbers with spaces around the slash — the
	# footer's pouch line does not, and reading one shape for both is how a
	# label check passes on the wrong label.
	ok(_has_text(s, "%d / %d" % [int(m["hp"]), int(m["max_hp"])]),
		"§9b: the hero card does not show `%d / %d` after the member's HP moved" % [
			int(m["hp"]), int(m["max_hp"])])
	# THE SHOP, AND THE REFRESH. The gold line must be right on arrival and
	# must MOVE on a purchase — a screen that draws once and never again is a
	# stale label with a correct first frame.
	_run.save_run()
	change_scene_to_file("res://scenes/shop.tscn")
	for _i in 4:
		await process_frame
	var shop: Node = current_scene
	ok(_has_text(shop, "Gold: %d" % int(_run.gold)),
		"§9b: the Peddler does not say `Gold: %d` on arrival" % int(_run.gold))
	ok(_has_text(shop, "pouch: %d/%d slots" % [
			int(_run.slots_used()), int(_run.item_slots())]),
		"§9b: the Peddler's SUPPLIES header does not say `pouch: %d/%d slots`" % [
			int(_run.slots_used()), int(_run.item_slots())])
	var gold_before: int = int(_run.gold)
	var pressed := _press(shop, ["Health"])
	await process_frame
	await process_frame
	var shop2: Node = current_scene
	ok(pressed != "" and int(_run.gold) < gold_before,
		"§9b: nothing could be bought to test the refresh")
	ok(not _has_text(shop2, "Gold: %d" % gold_before),
		"§9b: the Peddler still shows `Gold: %d` after spending — THE SCREEN DID NOT REFRESH"
			% gold_before)
	ok(_has_text(shop2, "Gold: %d" % int(_run.gold)),
		"§9b: the Peddler does not show `Gold: %d` after the purchase" % int(_run.gold))
	# THE HERO SHEET'S RUNE LINE, against the runes actually worn.
	# BATCH HO §1 — EACH GRANT IS PUT DOWN THROUGH `Run.hold_rune`, and the count is
	# the run's own (`runes_worn`): a crest rune granted here is worn in the crest
	# and is not one of the hero's slots, which is what the line must say.
	var m0: Dictionary = _run.party[0]
	m0["runes"] = []
	# Four grants, the first three asked for, so he wears at least one and holds at
	# least one he does not. BATCH HR — THE CREST'S RUNES ARE HELD FIRST, so no grant can
	# be one: the line read *at most two of any four are the crest's*, true while two
	# existed and false since HP made it four — a coin flip HR's seed shift turned over
	# (three of four grants were the crest's). Held, they are out of every roll.
	for cid in Runes.ids():
		if not Runes.is_retired(String(cid)) and Runes.is_party_rune(Runes.build(String(cid))) \
				and not (_run.party_rune_names() as Array).has(Runes.display_name(Runes.config(String(cid)))):
			_run.hold_rune(m0, Runes.build(String(cid)))
	var grants := PackedStringArray()
	for i in 4:
		var got: Dictionary = _run.grant_rune(m0)
		if got.is_empty():
			grants.append("<nothing>")
			break
		got["equipped"] = i < 3
		grants.append("%s -> %s" % [String(got.get("id", "")), String(_run.hold_rune(m0, got))])
	print("    the four grants: %s" % ", ".join(grants))
	var worn: int = int(_run.runes_worn(m0))
	ok(worn >= 1, "§9b: four grants left the hero wearing no rune — the line is read against nothing")
	# BATCH IH §2 — the count is the map card's Runes button now (the sheet's rune line left it at
	# IH §3): his slotted core runes and his worn runes, of both slot counts.
	# **BATCH LJ §2–§3 — THE RUNES BUTTON IS GONE, AND THE COUNT IS THE HERO WINDOW's RUNES TAB**: the card's one door is
	# its Loadout (bound `_open_loadout_panel` [0], meta `loadout_button`), whose hover says what he wears of each slot
	# count, and the window it opens titles its Runes tab (meta `hero_tab` "runes") with the same count `Runes  n / m`.
	var face := "Runes  %d / %d" % [worn + int(_run.engines_worn(m0)),
		int(_run.ENGINE_SLOTS) + int(_run.rune_slots())]
	var hover := "wears %d of %d core runes and %d of %d runes" % [int(_run.engines_worn(m0)), int(_run.ENGINE_SLOTS),
		worn, int(_run.rune_slots())]
	change_scene_to_file("res://scenes/map.tscn")
	for _i in 4:
		await process_frame
	var loadout: Button = null
	for b in Gate.bound_buttons(current_scene, "_open_loadout_panel"):
		if (b as Button).has_meta("loadout_button") and int((b as Button).get_meta("loadout_button")) == 0:
			loadout = b
	ok(loadout != null and String(loadout.tooltip_text).contains(hover),
		"§9b: the first card's Loadout does not say `%s` on its hover — the run's own count" % hover)
	if loadout != null:
		loadout.emit_signal("pressed")
		await process_frame
	var on_card := ""
	var hw: Node = _overlay(current_scene, 60)
	if hw != null:
		var tabs: Array = []
		_buttons(hw, tabs, false)
		for tb in tabs:
			if String((tb as Button).get_meta("hero_tab", "")) == "runes":
				on_card = String((tb as Button).text)
	ok(on_card == face,
		"§9b: the first card's Loadout opens a Runes tab reading '%s' — want `%s`, the run's own count" % [on_card, face])
	print("    gold, pouch, hero HP, the shop's refresh and the card's rune count all agree")


func _s10_the_observations() -> void:
	print("\n§10 — what the drive saw and is NOT fixing")
	# **SIX FINDINGS, AND NONE OF THEM IS A CRASH OR A SOFTLOCK**, so none is
	# repaired here. Each is asserted where the assertion is cheap and true
	# TODAY, so the day one of them changes the gate says so instead of this
	# paragraph going quietly stale.
	#
	# (1) `battle._break_impact()` RESTORES `Engine.time_scale` TO THE LITERAL
	# 1.0 RATHER THAN TO WHAT IT WAS. It is invisible in play — the scale is
	# always 1.0 there — and it is not invisible to anything that drives the
	# game: this gate measured 561 s for ten battles with the scale set once
	# and 15 s for the same ten with it re-asserted every frame, because the
	# first Break of the run silently cancelled it.
	var battle_src := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	var hits := battle_src.count("Engine.time_scale = 1.0")
	print("    (1) `Engine.time_scale = 1.0` is written %d time(s) in battle.gd —" % hits)
	print("        a hitstop that RESETS rather than restores. Invisible in play;")
	print("        it cost this gate 546 seconds a run before it was found.")
	ok(hits >= 1,
		"§10: battle.gd no longer resets `Engine.time_scale` — finding (1) is stale")
	# (2) THE DEFENSIVE BRACE'S PLAYER BRANCH CANNOT BE REACHED HEADLESS.
	# `_defensive_brace` chooses on `_nobody_can_press()`, which is
	# `sim or autoplay or DisplayServer.get_name() == "headless"` — so under
	# every gate in this project the bot branch is taken and the bar never
	# opens through an attack. **`check_cm_live`'s four standing failures were
	# exactly that** until LF, its baseline recording them as on purpose: not four
	# separate defects but one consequence of CQ §1's hang fix, and the only way to
	# press that bar through an attack is a run with a display server. Since LF
	# `check_cm_live` drives the bar as §7 does and reads the bot's branch.
	print("    (2) the defensive brace's PLAYER branch is unreachable under")
	print("        --headless by construction; check_cm_live drives the bar")
	print("        and reads the bot's branch since LF.")
	# (3) THE HERO SHEET DRAWS 27 ENABLED BUTTONS THAT DO NOTHING WHEN PRESSED.
	# `party_screen._make_tree_node` says so in as many words — they are hover
	# surfaces and `disabled` must stay false or the tooltip stops firing — so
	# this is a deliberate shape, not a fault. It is reported because it is the
	# same silhouette as the 604 dead buttons that shipped once, and because
	# §9's census has to know which is which.
	print("    (3) %d enabled Buttons in the census have nothing connected to" % _census_exempt)
	print("        `pressed`: %d HOVER SURFACES (the hero sheet's talent tree)" % _census_hover)
	print("        and %d MENU %s (the map's burger). Both are deliberate," % [
		_census_menu, "button" if _census_menu == 1 else "buttons"])
	print("        and the census exempts them by SIGNATURE, never by name.")
	# (4) `Run.grant_rune` RETURNS A RUNE IT DOES NOT FIT. Its callers put it
	# down afterwards — through `Run.hold_rune` since HK, which decides by kind —
	# so the door that LOOKS like the grant is only the roll. Not a defect today
	# — the callers are COUNTED below rather than restated, because this gate's
	# own first draft called the door and read an empty pouch.
	var callers: Array = []
	for f in ["res://scripts/events.gd", "res://scripts/run_sim.gd",
			"res://scripts/shop_screen.gd", "res://scripts/battle.gd",
			"res://scripts/map_screen.gd", "res://scripts/run_state.gd"]:
		var body: String = Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string(String(f)))
		var n2 := body.count("grant_rune(")
		if String(f).ends_with("run_state.gd"):
			n2 -= 1   # the declaration itself
		if n2 > 0:
			callers.append("%s x%d" % [String(f).get_file(), n2])
	print("    (4) `Run.grant_rune` returns a rune and does not FIT it — every")
	print("        caller appends to `member[\"runes\"]` itself: %s" % [callers])
	# (5) TWENTY-FOUR BATTERY TARGETS DESTROY THE PLAYER'S RUN SAVE.
	# `gate_fixture.spawn` sets `run.sim_run = false` and `run.active = true`
	# — it has to, because a `sim_run` battle is not the battle a player
	# fights — and `battle._check_end` then reaches `Run.clear_save()` on a
	# wipe and `Run.save_run()` on a victory. **CENSUSED BEHAVIOURALLY RATHER
	# THAN SAMPLED: every one of the 80 battery targets that reaches a spawn or
	# sets `sim_run` was run ALONE against a fresh copy of a real 62,360 B run
	# save, and the save checked after each. 24 DELETE IT, 56 leave it
	# byte-identical, none overwrites it in place.**
	#
	# **ONLY THIS GATE PROTECTS IT END TO END, AND `check_ct` IS THE
	# CAUTIONARY CASE**: its §2 backs the save up and puts it back, with an arm
	# asserting exactly that which PASSES, and then its §3 spawns a battle that
	# destroys it after the restore. A protection scoped to a section is not a
	# protection, and its own passing arm is what makes that invisible.
	#
	# **AND THE FIRST MEASUREMENT OF THIS REPORTED TWO.** It bisected eight
	# gates, drew mostly document gates, and the number reached five documents
	# before the save went missing again after a seven-target re-run that the
	# "two" did not include. **A SAMPLE IS NOT A POPULATION.**
	#
	# **IT IS NOT REPAIRED HERE** — the brief's rule is that a defect that is
	# not a crash or a softlock is reported and ruled on — but it is why a
	# battery must not be run over a run the designer cares about.
	print("    (5) REPAIRED AT BATCH FI — the player's run save is no longer")
	print("        reachable from a harness process at all. `Run.save_path` is")
	print("        redirected in `_ready()` from how the process was launched,")
	print("        so no target has to remember, and `check_fi` holds it.")
	# (6) A BOSS AWARDS NO RUNE — see §3.
	print("    (6) no boss awards a rune. The live rune doors are the Peddler,")
	print("        the elite cache, the bargain's `rune` reward and the event")
	print("        verb `rune_grant`; `_resolve_boss` reaches none of them.")
	if _observations.is_empty():
		print("    the drive itself reported nothing further")
	for o in _observations:
		var n := int(_obs_count.get(o, 1))
		print("    * %s%s" % [o, "" if n == 1 else "   (x%d)" % n])
	ok(_end_boss_screen_seen, "§10: the end boss's own screen was never driven")
	ok(_dead_buttons.is_empty(),
		"§10: %d screens drew a button the drive could not press — %s" % [
			_dead_buttons.size(), _dead_buttons.slice(0, 6)])
