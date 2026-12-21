# THE OSSUARY DESCENT (feat/event-ossuary): the Drowned Barrow's zone event, built on the event engine from
# `data/events.json` by `gen_event_ossuary.py` (design: `DoD/design/event-designs.md`, Event 4), the Silt Crown, and the one
# check every wound treatment asks (`Run.treat_barred`).
#
# What this gate asserts, section by section:
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE EVENT AS AUTHORED: an authored Drowned Barrow event opening at the gate, and the design's figures on its
#       choices — +3 Decay a step, the dive 20%, ~90 gold, the drain +3, the Font +8, the Wall 25% and ~60 gold and a potion,
#       the Stair 20% to the last in line, the Choir's Malice 25%, the Witch's +8, the Hall's -15; the Crown's +6%.
#   §2  THE DEAL over 400 descents: 3 or 4 rooms, both dealt; four rooms without repeats; every room of the nine dealt.
#   §3  THE DESCENT ON THE SCREEN: a step down costs 3 Decay and lands in the room the deal put there; a room leads to the
#       landing; the last landing leads to the Sleeper's Hall; the Flooded Stair skips a room for one step's Decay;
#       climbing out ends the event and keeps what was found; the page fits the 1536 x 864 frame.
#   §4  THE READINGS: the Cleric's reading; the Leech core states the Font's cost; the Survivalist's safe search and the
#       Pyromancer's fire are drawn only for their core; the Sharpshooter core turns the Pool's wade into a first strike.
#   §5  THE FIGHTS AND MODIFIERS: the Thane, the Pack, the Lurker and the Witch are fights against those enemies that come
#       back to their win pages; the blind Pool lays the Lurker first, the read one the heroes first; the Choir lays the
#       Malice 25% on the next fight and tells which rooms below hold guardians.
#   §6  THE SILT CROWN: unique (never unlocked, never granted at random, not shelved), handed over by the Hall outside the
#       three slots, +6% to every hero per wound in the party.
#   §7  THE ONE CHECK: with the Crown held, the Old Spring, the Deserter's Stash, the Cairn, the Weeping Font, the Caravan's
#       field kit, the Peddler and a zone boss's fall treat nothing, each greyed or saying so and naming the Crown (the Font
#       drawn greyed with the reason under it, the Peddler's button naming it); without it, each treats (the control); the
#       Hall's third reward treats every wound past it.
#   §8  THE OUT-OF-CLASS RUNE: with every class among the heroes the Hall's second reward greys and says why; with a class
#       absent, its pick of three is drawn from that class's runes alone.
#   §9  THE BOT plays the descent page by page (`RunSim._play_event`) and ends it or starts a fight.
#   §10 THE DEBUG ITEMS: the map's Test a node menu starts the descent (id 30) and hands over the Crown with a wound on
#       every hero (id 31).
#   §11 The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: how the descent reads to a player, and whether its
# figures are right (the design's, read here as the design states them; the ones it does not give are in the report).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ID := "ossuary_descent"
const SCRATCH_PROFILE := "user://ossuary_profile.json"
const SCRATCH_RELICS := "user://ossuary_relics.json"
# The generator's room codes.
const REL := 1
const FONT := 2
const WALL := 3
const STAIR := 4
const CHOIR := 5
const LARDER := 6
const THANE := 7
const NEST := 8
const POOL := 9
const CROWN_LINE := "The Silt Crown is held: no wound can be treated."

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_ossuary — the Ossuary Descent, the Silt Crown and the one treatment check")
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
	_s1_authored()
	_s2_deal()
	await _s3_descent()
	await _s4_readings()
	_s5_fights()
	_s6_crown()
	await _s7_one_check()
	_s8_out_of_class()
	_s9_bot()
	await _s10_debug_items()
	_s11_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ──────────────────────────────────────────────────────────────────

func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _fresh_meta() -> void:
	Profile.save_path = SCRATCH_PROFILE
	_remove(SCRATCH_PROFILE)
	Profile.loaded = false
	Profile.set_flag("run_framing_seen")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string("[]")
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


func _new_run(specs: Array) -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		# A spec's core rune, or a core rune named by its engine id (the Leech's `siphon`: a rule engine, no spec's).
		var eng := Classes.engine_of_spec(String(specs[i]))
		_run.awaken(i, Runes.engine_rune_id(eng if eng != "" else String(specs[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.pending_event = ""
	_run.event_state = {}


func _std() -> void:
	_new_run(["berserker", "arcanist", "holy", "beastmaster"])


func _open() -> Node:
	_run.pending_event = ID
	_run.event_state = {}
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	return current_scene


# The deal laid out by hand: how many rooms, and the room at each depth.
func _lay(rooms: int, order: Array) -> void:
	var c: Dictionary = Events.session(_run, ID)["counters"]
	c["rooms"] = rooms
	for i in 4:
		c["r%d" % (i + 1)] = int(order[i]) if i < order.size() else 0
	if current_scene != null and current_scene.has_method("_redraw"):
		current_scene._redraw()
		await Gate.frames(self, 2)


func _btn(scene: Node, prefix: String) -> Button:
	var all: Array = []
	Gate.buttons(scene, all, false)
	for b in all:
		if not (b as Button).is_queued_for_deletion() and (b as Button).text.begins_with(prefix):
			return b
	return null


func _press(prefix: String) -> bool:
	var b := _btn(current_scene, prefix)
	if b == null or b.disabled:
		return false
	b.pressed.emit()
	return true


func _settle() -> void:
	await Gate.frames(self, 2)


func _step() -> String:
	return String((_run.event_state as Dictionary).get("step", ""))


func _ctr(name: String) -> int:
	return Events.counter_value(_run, name)


func _page_text() -> String:
	return Events.reveal(_run, Events.step_cfg(ID, _step()), "text")


func _choice(step: String, prefix: String) -> Dictionary:
	for c in Events.step_cfg(ID, step).get("choices", []):
		if String((c as Dictionary).get("label", "")).begins_with(prefix):
			return c
	return {}


func _fx(effects: Array, verb: String) -> Dictionary:
	for fx in effects:
		if String(fx.get("effect", "")) == verb:
			return fx
	return {}


# A choice taken as the screen takes it, without the screen: its effects as the Decay makes them, then the page it leads to.
func _take(step: String, prefix: String) -> String:
	var st := Events.session(_run, ID)
	st["step"] = step
	var raw := _choice(step, prefix)
	var c: Dictionary = Events.choice_now(_run, Events.reveal_choice(_run, raw))
	for fx in c.get("effects", []):
		Events.apply(_run, fx)
	var nxt := Events.next_step(_run, ID, c)
	st["step"] = nxt
	return nxt


func _wounds() -> int:
	return int(_run.party_wound_count())


func _labels(n: Node, out: Array) -> void:
	if n is Label and not n.is_queued_for_deletion():
		out.append(n)
	for c in n.get_children():
		_labels(c, out)


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_authored() -> void:
	print("\n§1 — the event as authored")
	var cfg := Events.config(ID)
	ok(Events.ids().has(ID) and not Events.is_test(ID), "§1: the descent is not an authored event")
	ok((cfg.get("requires", {}) as Dictionary).get("zone", []) == ["drowned_barrow"], "§1: the descent is not the Drowned Barrow's own")
	ok(String(cfg.get("start", "")) == "gate", "§1: the descent does not open at the gate")
	ok(int(_fx(_choice("gate", "Descend")["effects"], "decay")["amount"]) == 3
		and int(_fx(_choice("landing", "Descend")["effects"], "decay")["amount"]) == 3, "§1: a step down is not +3 Decay")
	var dive := _choice("room_%d" % REL, "Dive: send the Warrior")
	ok(is_equal_approx(float(_fx(dive["effects"], "damage_pct")["amount"]), 0.20)
		and String(_fx(dive["effects"], "damage_pct")["target"]) == "class:warrior", "§1: the dive is not 20% to the hero sent")
	ok(int(_fx(_choice("reliquary_prize", "Take the coins")["effects"], "gold")["amount"]) == 90, "§1: the Reliquary is not 90 gold")
	ok(int(_fx(_choice("room_%d" % REL, "Drain")["effects"], "decay")["amount"]) == 3, "§1: the drain is not +3 Decay")
	ok(int(_fx(_choice("room_%d" % FONT, "Drink")["effects"], "decay")["amount"]) == 8, "§1: the Font is not +8 Decay")
	var blind := _choice("room_%d" % WALL, "Search blind")
	ok(is_equal_approx(float(_fx(blind["effects"], "damage_pct")["amount"]), 0.25) and int(_fx(blind["effects"], "gold")["amount"]) == 60
		and String(_fx(blind["effects"], "item")["id"]) == "health", "§1: the Wall is not 25%, 60 gold and a potion")
	var unbraced := _choice("room_%d" % STAIR, "Cross unbraced")
	ok(is_equal_approx(float(_fx(unbraced["effects"], "damage_pct")["amount"]), 0.20)
		and String(_fx(unbraced["effects"], "damage_pct")["target"]) == "last", "§1: the Stair is not 20% to the last in line")
	var listen := _choice("room_%d" % CHOIR, "Listen")
	ok(String(_fx(listen["effects"], "fight_mod")["mod"]) == "malice_start"
		and is_equal_approx(float(_fx(listen["effects"], "fight_mod")["amount"]), 0.25), "§1: the Choir is not the Malice 25% full")
	ok(int(_fx(_choice("room_%d" % LARDER, "Take the Revive Potion: +")["effects"], "decay")["amount"]) == 8, "§1: the Witch is not +8 Decay")
	ok(int(_fx(_choice("hall", "Every Lasting Wound")["effects"], "decay")["amount"]) == -15, "§1: the Hall does not push the Decay back 15")
	ok(is_equal_approx(float(Relics.POOL["silt_crown"]["hooks"]["wound_silt_dmg"]), 0.06)
		and Relics.desc_of("silt_crown").contains("+6% damage"), "§1: the Crown is not +6% a wound")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_deal() -> void:
	print("\n§2 — the deal")
	_std()
	var sizes := {}
	var seen := {}
	var repeats := 0
	for n in 400:
		_run.event_state = {}
		Events.session(_run, ID)
		sizes[_ctr("rooms")] = true
		var got := {}
		for d in range(1, 5):
			var r := _ctr("r%d" % d)
			seen[r] = true
			if got.has(r):
				repeats += 1
			got[r] = true
	ok(sizes.size() == 2 and sizes.has(3) and sizes.has(4), "§2: the descent is not 3 or 4 rooms, both dealt (%s)" % str(sizes.keys()))
	ok(repeats == 0, "§2: a descent dealt a room twice (%d)" % repeats)
	var all := true
	for c in range(1, 10):
		all = all and seen.has(c)
	ok(all and seen.size() == 9, "§2: not every room of the nine was dealt (%s)" % str(seen.keys()))
	_run.event_state = {}


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_descent() -> void:
	print("\n§3 — the descent on the screen")
	_std()
	_run.decay = 0
	var s := await _open()
	ok(_step() == "gate", "§3: the descent does not open at the gate")
	await _lay(3, [WALL, CHOIR, REL])
	ok(_press("Descend") and _step() == "room_%d" % WALL and _ctr("depth") == 1 and int(_run.decay) == 3,
		"§3: a step down does not cost 3 Decay and land in the dealt room (%s, %d)" % [_step(), int(_run.decay)])
	await _settle()
	ok(_page_text().begins_with("THE OSSUARY WALL"), "§3: the room's page is not its own")
	ok(_press("Bypass") and _step() == "landing", "§3: a room does not lead to the landing")
	await _settle()
	ok(_press("Descend deeper") and _step() == "room_%d" % CHOIR and int(_run.decay) == 6, "§3: the second step down missed the Choir")
	await _settle()
	_press("Move on")
	await _settle()
	_press("Descend deeper")
	await _settle()
	ok(_step() == "room_%d" % REL, "§3: the third step down missed the Reliquary")
	var gold: int = int(_run.gold)
	ok(_press("Drain") and _step() == "reliquary_prize" and int(_run.decay) == 12, "§3: the drain did not cost 3 Decay")
	await _settle()
	ok(_press("Take the coins") and int(_run.gold) == gold + 90 and _step() == "landing", "§3: the Reliquary did not pay 90 gold")
	await _settle()
	ok(_btn(current_scene, "Descend to the bottom chamber") != null, "§3: the last landing does not name the bottom chamber")
	ok(_press("Descend to the bottom chamber") and _step() == "hall" and int(_run.decay) == 15, "§3: the last step down missed the Hall")
	await _settle()
	ok(Gate.bound_buttons(current_scene, "_choose").size() == 2, "§3: the Hall does not offer its rewards (the rune greyed)")
	# The Flooded Stair: one step's Decay, two rooms on.
	_std()
	_run.decay = 0
	s = await _open()
	await _lay(4, [STAIR, CHOIR, REL, WALL])
	_press("Descend")
	await _settle()
	ok(_step() == "room_%d" % STAIR, "§3: the first room is not the Stair")
	ok(_press("Brace it") and _step() == "room_%d" % REL and _ctr("depth") == 3 and int(_run.decay) == 6,
		"§3: the braced Stair did not skip the next room for one step (%s, depth %d, Decay %d)" % [_step(), _ctr("depth"), int(_run.decay)])
	# The Stair as the last room goes on to the Hall.
	_std()
	_run.decay = 0
	s = await _open()
	await _lay(3, [CHOIR, REL, STAIR])
	_run.event_state["counters"]["depth"] = 2
	_run.event_state["step"] = "landing"
	s._redraw()
	await _settle()
	_press("Descend deeper")
	await _settle()
	ok(_step() == "room_%d" % STAIR, "§3: the last room is not the Stair")
	var hp_last := int(_run.party[3]["hp"])
	ok(_press("Cross unbraced") and _step() == "hall" and int(_run.party[3]["hp"]) < hp_last,
		"§3: the unbraced Stair as the last room did not reach the Hall, hurting the last in line")
	# Climbing out keeps what was found.
	_std()
	s = await _open()
	await _lay(3, [REL, CHOIR, WALL])
	_press("Descend")
	await _settle()
	gold = int(_run.gold)
	_press("Drain")
	await _settle()
	_press("Take the coins")
	await _settle()
	ok(_press("Climb out") and String(_run.pending_event) == "" and int(_run.gold) == gold + 90,
		"§3: climbing out did not end the descent with what was found")
	# The frame: every page, read with the cores whose readings lengthen a label (the Occultist's Choir, the Leech's Font),
	# each button inside the 1536 x 864 frame and no wider than the 720 panel.
	_new_run(["warden", "siphon", "occultist", "sharpshooter"])
	_run.add_wound(_run.party[0], "gash")
	s = await _open()
	await _lay(4, [REL, CHOIR, WALL, POOL])
	var outside := PackedStringArray()
	var pages := 0
	for step in (Events.config(ID)["steps"] as Dictionary).keys():
		_run.event_state["step"] = String(step)
		current_scene._redraw()
		await _settle()
		pages += 1
		var all: Array = []
		Gate.buttons(current_scene, all, false)
		for b in all:
			if (b as Control).is_queued_for_deletion():
				continue
			var r: Rect2 = (b as Control).get_global_rect()
			if r.position.x < 0 or r.end.x > 1536 or r.end.y > 864 or r.size.x > 720:
				outside.append("%s: %s" % [step, (b as Button).text])
	ok(outside.is_empty() and pages == 17, "§3: a page of the descent leaves the frame (%d pages): %s" % [pages, ", ".join(outside)])


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_readings() -> void:
	print("\n§4 — the readings")
	_std()
	Events.session(_run, ID)
	ok(Events.reveal(_run, Events.step_cfg(ID, "room_%d" % REL), "text").contains("The Cleric reads it: Consecrated silver"),
		"§4: the Cleric does not read the Reliquary")
	var drink := _choice("room_%d" % FONT, "Drink")
	ok(not Events.reveal(_run, drink, "label").contains("Decay"), "§4: the Font's cost shows with no Leech core")
	ok(_choice("room_%d" % WALL, "Search with the reading").get("hide_unmet", false)
		and Events.failed_reason(_run, _choice("room_%d" % WALL, "Search with the reading")["requires"]) != "",
		"§4: the safe search is open with no Survivalist core")
	ok(Events.failed_reason(_run, _choice("room_%d" % NEST, "Drive them off")["requires"]) != "", "§4: the fire is open with no Pyromancer core")
	ok(Events.reveal_choice(_run, _choice("room_%d" % POOL, "Wade in"))["label"] == "Wade in for the coins",
		"§4: the blind Pool does not read as treasure")
	# Arcanist -> Leech; Beastmaster -> Survivalist; and again with the Pyromancer and the Sharpshooter.
	_new_run(["warden", "siphon", "occultist", "mystic"])
	Events.session(_run, ID)
	ok(Events.reveal(_run, drink, "label").contains("+8 Decay"), "§4: the Leech core does not state the Font's cost")
	ok(Events.failed_reason(_run, _choice("room_%d" % WALL, "Search with the reading")["requires"]) == "",
		"§4: the Survivalist core does not open the safe search")
	ok(Events.reveal(_run, Events.step_cfg(ID, "room_%d" % THANE), "text").contains("It is not dead. It is waiting."),
		"§4: the Occultist does not read the Thane")
	_new_run(["warden", "pyromancer", "holy", "sharpshooter"])
	Events.session(_run, ID)
	ok(Events.failed_reason(_run, _choice("room_%d" % NEST, "Drive them off")["requires"]) == "", "§4: the Pyromancer core cannot drive the Pack off")
	var wade: Dictionary = Events.reveal_choice(_run, _choice("room_%d" % POOL, "Wade in"))
	ok(String(wade["label"]) == "Strike first at the Fen Lurker"
		and String(_fx(wade["effects"], "fight_mod")["target"]) == "party", "§4: the Sharpshooter core does not strike first")
	await _settle()


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_fights() -> void:
	print("\n§5 — the fights and the modifiers")
	for pair in [[THANE, "Wake it", "drowned_thane", "thane_won"], [NEST, "Fight the Carrion", "carrion_pack", "nest_won"],
			[POOL, "Wade in", "fen_lurker", "pool_won"], [LARDER, "Fight her", "peat_witch", "larder_won"]]:
		_std()
		_run.pending_event = ID
		Events.session(_run, ID)
		_take("room_%d" % int(pair[0]), String(pair[1]))
		var f: Dictionary = (_run.event_state as Dictionary).get("fight", {})
		ok(f.get("enemies", []) == [String(pair[2])] and String(f.get("win_step", "")) == String(pair[3]),
			"§5: %s is not a fight against %s back to %s (%s)" % [pair[1], pair[2], pair[3], str(f)])
	# The blind Pool's ambush.
	_std()
	_run.pending_event = ID
	Events.session(_run, ID)
	_take("room_%d" % POOL, "Wade in")
	var lurker_first := false
	for m in _run.fight_mods:
		if String(m["mod"]) == "turn_order" and String(m["target"]) == "enemy:kind:fen_lurker" and String(m["place"]) == "front":
			lurker_first = true
	ok(lurker_first, "§5: the blind Pool does not lay the Lurker first")
	# The Choir: the Malice on the next fight, and the song tells the rooms below.
	_std()
	_run.pending_event = ID
	Events.session(_run, ID)
	_run.event_state["counters"]["rooms"] = 4
	_run.event_state["counters"]["r1"] = CHOIR
	_run.event_state["counters"]["r2"] = THANE
	_run.event_state["counters"]["r3"] = REL
	_run.event_state["counters"]["r4"] = POOL
	_run.event_state["counters"]["depth"] = 1
	var listen: Dictionary = Events.reveal_choice(_run, _choice("room_%d" % CHOIR, "Listen"))
	ok(String(listen["outcome"]) == "The song counts the rooms below: the next room, a guardian; the room after it, none; the third room down, a guardian.",
		"§5: the song does not count the guardians below ('%s')" % String(listen["outcome"]))
	ok(_take("room_%d" % CHOIR, "Listen") == "landing", "§5: the Choir does not lead to the landing")
	var malice := false
	for m in _run.fight_mods:
		if String(m["mod"]) == "malice_start" and is_equal_approx(float(m["amount"]), 0.25) and String(m["scope"]) == "next":
			malice = true
	ok(malice, "§5: the Choir does not lay the Malice 25% on the next fight")
	ok(Events.reveal(_run, Events.step_cfg(ID, "landing"), "text").contains("a guardian waits there"),
		"§5: the landing does not say the choir named a guardian below")


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_crown() -> void:
	print("\n§6 — the Silt Crown")
	ok(Relics.is_unique("silt_crown") and not Relics.is_held("silt_crown"), "§6: the Crown is not a unique relic for every hero")
	var unlocked_crown := false
	for n in Relics.POOL.size() + 2:
		var info := Relics.unlock_random()
		if String(info.get("id", "")) == "silt_crown":
			unlocked_crown = true
	ok(not unlocked_crown and not Relics.unlocked.has("silt_crown"), "§6: a boss can unlock the Crown")
	_std()
	var granted := false
	for n in 200:
		_run.active_relics = []
		Events.apply(_run, {"effect": "relic_grant"})
		granted = granted or (_run.active_relics as Array).has("silt_crown")
	ok(not granted, "§6: an event's random relic grant can hand over the Crown")
	_run.active_relics = ["coin", "waystone", "tollbell"]
	_run.pending_event = ID
	Events.session(_run, ID)
	_take("hall", "The Silt Crown")
	ok((_run.active_relics as Array).has("silt_crown") and (_run.active_relics as Array).size() == 4,
		"§6: the Hall does not hand the Crown over beside three relics")
	_run.add_wound(_run.party[0], "gash")
	_run.add_wound(_run.party[1], "hand")
	_run.add_wound(_run.party[1], "leg")
	ok(is_equal_approx(_run.relic_add("wound_silt_dmg") * _run.party_wound_count(), 0.18),
		"§6: three wounds do not give every hero +18%")
	var src: String = preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src.contains('Run.relic_add("wound_silt_dmg") * Run.party_wound_count()'), "§6: the spawn does not read the Crown")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _treatment(ev: String) -> Dictionary:
	for c in Events.config(ev).get("choices", []):
		if (c as Dictionary).get("requires", {}).has("wounded"):
			return c
	return {}


func _s7_one_check() -> void:
	print("\n§7 — the one check")
	for crown in [false, true]:
		var tag := "with the Crown" if crown else "without it (the control)"
		_std()
		for m in _run.party:
			_run.add_wound(m, "gash")
			m[BattleUnit.FELL_LAST_FIGHT] = true
		if crown:
			_run.active_relics = ["silt_crown"]
		ok((_run.treat_barred() == CROWN_LINE) == crown, "§7 %s: the check reads '%s'" % [tag, _run.treat_barred()])
		for ev in ["forest_spring", "deserters_stash", "fallen_cairn"]:
			var c := _treatment(ev)
			var why := Events.failed_reason(_run, c.get("requires", {}))
			ok((why == CROWN_LINE) == crown and (why == "") == (not crown), "§7 %s: %s reads '%s'" % [tag, ev, why])
		Events.session(_run, ID)
		var font := Events.failed_reason(_run, _choice("room_%d" % FONT, "Drink")["requires"])
		ok((font == CROWN_LINE) == crown, "§7 %s: the Font reads '%s'" % [tag, font])
		var before := _wounds()
		var said := Events.apply(_run, {"effect": "treat_wound", "target": "party"})
		ok((_wounds() == before) == crown and said.contains("Silt Crown") == crown, "§7 %s: the field kit's verb ('%s')" % [tag, said])
		_run.gold = 500
		before = _wounds()
		ok(bool(_run.treat_wound()) != crown and (_wounds() == before) == crown
			and (String(_run.treat_refusal()) == CROWN_LINE) == crown, "§7 %s: the Peddler" % tag)
		before = _wounds()
		_run.note_zone_boss_cleared()
		ok((_wounds() == before) == crown and String(_run.wound_treated_line(_run.zone_boss_treated)).contains("Silt Crown") == crown,
			"§7 %s: a zone boss's fall" % tag)
		# The Caravan's clear-ice kit says it is no use.
		var cv := Events.session(_run, "ice_locked_caravan")
		_run.event_state = {}
		Events.session(_run, "ice_locked_caravan")
		_run.event_state["counters"]["crate1_holds"] = 5
		_run.event_state["counters"]["crate1_clarity"] = 2
		_run.event_state["counters"]["thin"] = 3
		var kit_text := Events.reveal(_run, Events.step_cfg("ice_locked_caravan", "crate1"), "text")
		ok(kit_text.contains("Silt Crown") == crown, "§7 %s: the Caravan's kit ('%s')" % [tag, kit_text])
		_run.event_state = {}
	# On the screen: the Font greyed, the reason under it naming the Crown; the Peddler's button naming it.
	_std()
	_run.add_wound(_run.party[0], "gash")
	_run.active_relics = ["silt_crown"]
	var s := await _open()
	await _lay(3, [FONT, REL, WALL])
	_press("Descend")
	await _settle()
	var drink := _btn(current_scene, "Drink")
	var under := false
	var labels: Array = []
	_labels(current_scene, labels)
	for l in labels:
		if (l as Label).has_meta("treat_barred") and (l as Label).text == "Unavailable: " + CROWN_LINE:
			under = true
	ok(drink != null and drink.disabled and under, "§7: the Font is not drawn greyed with the Crown named under it")
	_run.pending_event = ""
	_run.event_state = {}
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 4)
	var treat := _btn(current_scene, "Treat a Wound")
	ok(treat != null and treat.disabled and treat.text == "Treat a Wound — barred by The Silt Crown", "§7: the Peddler's button does not name the Crown")
	# The Hall's third reward treats every wound past it.
	_std()
	for m in _run.party:
		_run.add_wound(m, "gash")
		_run.add_wound(m, "leg")
	_run.active_relics = ["silt_crown"]
	_run.decay = 40
	_run.pending_event = ID
	Events.session(_run, ID)
	_take("hall", "Every Lasting Wound")
	ok(_wounds() == 0 and int(_run.decay) == 25, "§7: the Hall's third reward did not heal every wound and push the Decay back 15")


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_out_of_class() -> void:
	print("\n§8 — the out-of-class rune")
	_std()
	Events.session(_run, ID)
	var rune := _choice("hall", "A rune of a class")
	ok(Events.failed_reason(_run, rune["requires"]) == "Every class is among the heroes: no rune lies outside them.",
		"§8: with every class among the heroes the out-of-class rune does not grey and say why")
	# A party with no Hunter (only possible by hand today): the pick is drawn from the Hunter's runes.
	_run.party.pop_back()
	ok(Events.failed_reason(_run, rune["requires"]) == "", "§8: with the Hunter absent the out-of-class rune is still greyed")
	var said := Events.apply(_run, {"effect": "rune_pick", "classes": "absent"})
	var picks: Array = []
	for m in _run.party:
		for t in m.get("rune_candidates", []):
			picks += t
	var hunters := picks.size() == 3
	for r in picks:
		hunters = hunters and Runes.rune_class(r) == "hunter"
	ok(hunters and said.contains("one of 3"), "§8: the pick of three is not drawn from the absent class ('%s', %d)" % [said, picks.size()])


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_bot() -> void:
	print("\n§9 — the bot plays the descent")
	var ended := 0
	var fights := 0
	for n in 30:
		_std()
		_run.sim_run = true
		var fought: bool = RunSim._play_event(_run, ID)
		if fought:
			fights += 1
		elif (_run.event_state as Dictionary).is_empty():
			ended += 1
		_run.sim_run = false
		_run.encounter = {}
		_run.event_fight = {}
	ok(ended + fights == 30 and ended > 0, "§9: the bot left a descent unfinished (%d ended, %d fights)" % [ended, fights])


# ── §10 ──────────────────────────────────────────────────────────────────────

func _s10_debug_items() -> void:
	print("\n§10 — the debug items")
	_std()
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	var map := current_scene
	ok(map.get("OSSUARY_EVENT") == ID and String(map._debug_action_name(30)).ends_with("The Ossuary Descent"),
		"§10: the debug item does not name the descent")
	map._on_burger(30)
	await Gate.frames(self, 4)
	ok(String(_run.pending_event) == ID and Gate.scene_name(self) == "Event" and _step() == "gate",
		"§10: the debug item does not start the descent at the gate")
	_std()
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	current_scene._on_burger(31)
	await Gate.frames(self, 2)
	var each := true
	for m in _run.party:
		each = each and _run.wounds_of(m).size() == 1
	ok((_run.active_relics as Array).has("silt_crown") and each, "§10: the Crown debug item does not hand over the Crown and a wound each")
	_run.pending_event = ""
	_run.event_state = {}


# ── §11 ──────────────────────────────────────────────────────────────────────

func _s11_the_players_files() -> void:
	print("\n§11 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§11: %s is not as this gate found it" % p)
