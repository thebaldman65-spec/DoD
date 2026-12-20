# THE ICE-LOCKED CARAVAN (feat/event-caravan): the Frozen Plains' puzzle event, built on the event engine from
# `data/events.json` (design: `DoD/design/event-designs.md`, Event 5), and the four engine features it needed — the deal,
# `effects_if` / `requires_if`, `hide_unmet`, the core rune and class conditions (the Ash Market's `core_worn` and `class_present`, which the caravan reads), and `mana_pct {of: current}`.
#
# What this gate asserts, section by section:
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE EVENT AS AUTHORED: an authored event (not a test one), only in the Frozen Plains, opening on the caravan with
#       the storm at 6, and the design's figures on its choices — chip 2 (1 on the Cryomancer's thin crate), smash 1,
#       inspect 1, thaw 1, the strongbox 2, the bomb 15% to every hero, the blizzard 75% of current Mana.
#   §2  THE DEAL over 400 caravans: 1 Clear, 2 Frosted, 2 Opaque; every crate holds one thing of the pool; at most one
#       bomb and at most one rune a caravan, each dealt in some caravans and not in others; the rune lies Opaque more often
#       than not; the thin crate is one of the five.
#   §3  THE ACTIONS ON THE SCREEN: a crate's clue at each clarity; chip frees it whole; smash breaks potions and frees the
#       rest; the smashed bomb hurts every hero 15% and is lost; inspect clears the ice one level and the clue with it;
#       a crate done with greys; leave ends the event; the caravan fits the 1536 x 864 frame.
#   §4  WHO READS THE ICE: no Warrior, the strongbox greys and says why; a Warrior breaks it for a relic; the Cryomancer's
#       thin crate chips for 1; the Pyromancer's thaw is drawn only for a Pyromancer, once, intact; the Survivalist's
#       first inspect is free and the second is not.
#   §5  THE BLIZZARD: the storm at 0 turns to the blizzard whatever was chosen; weathering it takes 75% of the Mana each
#       hero holds, never the Warrior's Rage, and ends the event with every unopened crate lost.
#   §6  ESCAPE: on the caravan it leaves; on a crate it goes back to the caravan.
#   §7  THE BOT plays the caravan page by page (`RunSim._play_event`) and ends it.
#   §8  THE DEBUG ITEM: the map's Test a node menu starts this event directly (id 27).
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: how the caravan reads to a player, and whether its
# figures are right (they are the designer's, read here as the design states them).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ID := "ice_locked_caravan"
const SCRATCH_PROFILE := "user://event_caravan_profile.json"
const SCRATCH_RELICS := "user://event_caravan_relics.json"
# The data's codes (the generator's, in the report): contents and clarity.
const GOLD := 1
const HEALTH := 2
const MANA := 3
const BOMB := 4
const KIT := 5
const RUNE := 6

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_event_caravan — the Ice-Locked Caravan")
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
	await _s3_actions()
	await _s4_readers()
	await _s5_blizzard()
	await _s6_escape()
	_s7_bot()
	await _s8_debug_item()
	_s9_the_players_files()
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


# A run whose four heroes wear these specs' core runes (warrior, mage, cleric, hunter).
func _new_run(specs: Array) -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(Classes.engine_of_spec(String(specs[i]))))
	_run.specs_chosen = true
	_run.active = true


func _std() -> void:
	_new_run(["berserker", "arcanist", "holy", "beastmaster"])


func _open() -> Node:
	_run.pending_event = ID
	_run.event_state = {}
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	return current_scene


# Lay the caravan out by hand: what each crate holds and how clear its ice is, and the thin crate.
func _lay(scene: Node, holds: Array, clarity: Array, thin := 3) -> void:
	var c: Dictionary = Events.session(_run, ID)["counters"]
	for i in 5:
		c["crate%d_holds" % (i + 1)] = int(holds[i])
		c["crate%d_clarity" % (i + 1)] = int(clarity[i])
	c["thin"] = thin
	scene._redraw()
	await Gate.frames(self, 2)


# Every button on the screen, greyed ones too (a greyed choice is never connected, so `bound_buttons` cannot see it).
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


func _step() -> String:
	return String((_run.event_state as Dictionary).get("step", ""))


func _ctr(name: String) -> int:
	return Events.counter_value(_run, name)


func _choice(step: String, prefix: String) -> Dictionary:
	for c in Events.step_cfg(ID, step).get("choices", []):
		if String((c as Dictionary).get("label", "")).begins_with(prefix):
			return c
	return {}


func _storm_cost(effects: Array) -> int:
	for fx in effects:
		if String(fx.get("effect", "")) == "counter" and String(fx.get("name", "")) == "storm":
			return -int(fx.get("amount", 0))
	return 0


func _fx(effects: Array, verb: String) -> Dictionary:
	for fx in effects:
		if String(fx.get("effect", "")) == verb:
			return fx
	return {}


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_authored() -> void:
	print("\n§1 — the event as authored")
	var cfg := Events.config(ID)
	ok(Events.ids().has(ID) and not Events.is_test(ID), "§1: the caravan is not an authored event")
	ok((cfg.get("requires", {}) as Dictionary).get("zone", []) == ["frozen_plains"], "§1: the caravan is not the Frozen Plains' own")
	ok(String(cfg.get("start", "")) == "yard" and int(cfg["counters"]["storm"]["start"]) == 6,
		"§1: the caravan does not open on the crates with the storm at 6")
	var chip := _choice("crate1", "Chip")
	ok(_storm_cost(chip.get("effects", [])) == 2 and int(chip["requires"]["counter_min"]["storm"]) == 2, "§1: chip is not 2 storm")
	ok(_storm_cost(chip["effects_if"][0]["value"]) == 1, "§1: the thin crate does not chip for 1")
	ok(_storm_cost(_choice("crate1", "Smash").get("effects", [])) == 1, "§1: smash is not 1 storm")
	ok(_storm_cost(_choice("crate1", "Inspect").get("effects", [])) == 1, "§1: inspect is not 1 storm")
	ok(_storm_cost(_choice("crate1", "Thaw").get("effects", [])) == 1, "§1: thaw is not 1 storm")
	ok(_storm_cost(_choice("yard", "Break").get("effects", [])) == 2, "§1: the strongbox is not 2 storm")
	var bomb := {}
	for v in _choice("crate1", "Smash")["effects_if"]:
		if int(v["requires"]["counter_min"]["crate1_holds"]) == BOMB:
			bomb = _fx(v["value"], "damage_pct")
	ok(is_equal_approx(float(bomb.get("amount", 0.0)), 0.15) and String(bomb.get("target", "")) == "party",
		"§1: the smashed bomb is not 15% to every hero")
	var storm := _fx(Events.step_cfg(ID, "blizzard")["choices"][0]["effects"], "mana_pct")
	ok(is_equal_approx(float(storm.get("amount", 0.0)), -0.75) and String(storm.get("of", "")) == "current",
		"§1: the blizzard is not 75% of current Mana")
	ok(Events.VERBS.has("mana_pct"), "§1: the Mana verb is not in the vocabulary")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_deal() -> void:
	print("\n§2 — the deal over 400 caravans")
	_std()
	var bombs_seen := 0
	var runes_seen := 0
	var rune_opaque := 0
	var bad_clarity := 0
	var bad_holds := 0
	var two_bombs := 0
	var two_runes := 0
	var bad_thin := 0
	for n in 400:
		_run.event_state = {}
		var c: Dictionary = Events.session(_run, ID)["counters"]
		var clar := []
		var bombs := 0
		var runes := 0
		for i in range(1, 6):
			clar.append(int(c["crate%d_clarity" % i]))
			var h := int(c["crate%d_holds" % i])
			if h < GOLD or h > RUNE:
				bad_holds += 1
			if h == BOMB:
				bombs += 1
			if h == RUNE:
				runes += 1
				if int(c["crate%d_clarity" % i]) == 0:
					rune_opaque += 1
		clar.sort()
		if clar != [0, 0, 1, 1, 2]:
			bad_clarity += 1
		if bombs > 1:
			two_bombs += 1
		if runes > 1:
			two_runes += 1
		bombs_seen += mini(bombs, 1)
		runes_seen += mini(runes, 1)
		if int(c["thin"]) < 1 or int(c["thin"]) > 5:
			bad_thin += 1
	_run.event_state = {}
	print("    CHECKED 400 caravans: a bomb in %d, a rune in %d (%d of them Opaque)" % [bombs_seen, runes_seen, rune_opaque])
	ok(bad_clarity == 0, "§2: %d caravans were not 1 Clear, 2 Frosted, 2 Opaque" % bad_clarity)
	ok(bad_holds == 0, "§2: %d crates held nothing of the pool" % bad_holds)
	ok(two_bombs == 0, "§2: %d caravans held two bombs" % two_bombs)
	ok(two_runes == 0, "§2: %d caravans held two runes" % two_runes)
	ok(bombs_seen > 0 and bombs_seen < 400, "§2: the bomb crate is always or never dealt (%d)" % bombs_seen)
	ok(runes_seen > 0 and runes_seen < 200, "§2: the rune is not rare (%d of 400)" % runes_seen)
	ok(rune_opaque * 2 > runes_seen, "§2: the rune is not usually Opaque (%d of %d)" % [rune_opaque, runes_seen])
	ok(bad_thin == 0, "§2: the thin crate is not one of the five (%d)" % bad_thin)


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_actions() -> void:
	print("\n§3 — the actions on the screen")
	_std()
	var s := await _open()
	ok(_step() == "yard" and Gate.texts(s).has("Actions before the blizzard: 6"), "§3: the caravan does not open with the storm line")
	await _lay(s, [HEALTH, MANA, BOMB, GOLD, KIT], [2, 1, 1, 0, 0])
	ok(_btn(s, "Crate 1 — clear: 2 Health Potions") != null, "§3: the Clear crate does not say exactly what it holds")
	ok(_btn(s, "Crate 2 — frosted: glass vials packed in straw") != null, "§3: a Frosted crate does not say its kind")
	ok(_btn(s, "Crate 3 — frosted: something heavy and round, packed in straw") != null, "§3: the bomb's Frosted clue is not the design's")
	ok(_btn(s, "Crate 4 — opaque: a small crate, heavy for its size") != null, "§3: an Opaque crate does not say size and shape")
	# Chip crate 1: whole, 2 storm.
	var had := int(_run.items.get("health", 0))
	ok(_press("Crate 1") and _step() == "crate1", "§3: a crate does not open its page")
	ok(_press("Chip") and _step() == "yard", "§3: chipping does not go back to the caravan")
	ok(_ctr("storm") == 4 and _ctr("crate1_state") == 1, "§3: chipping did not cost 2 storm and free the crate")
	ok(int(_run.items.get("health", 0)) == had + 2, "§3: the chipped potions did not arrive whole")
	var done := _btn(current_scene, "Crate 1 — freed")
	ok(done != null and done.disabled, "§3: a freed crate does not grey")
	# Smash crate 2 (potions): broken, nothing gained.
	var mana_had := int(_run.items.get("mana", 0))
	_press("Crate 2")
	ok(_press("Smash") and _ctr("storm") == 3 and _ctr("crate2_state") == 2, "§3: smashing did not cost 1 storm and break the potions")
	ok(int(_run.items.get("mana", 0)) == mana_had, "§3: smashed potions arrived")
	# Inspect crate 4: Opaque to Frosted, the clue with it.
	_press("Crate 4")
	ok(_press("Inspect") and _step() == "crate4" and _ctr("crate4_clarity") == 1 and _ctr("storm") == 2,
		"§3: inspecting did not clear the ice one level for 1 storm")
	ok(Gate.texts(current_scene).has("Crate 4. Through frosted ice: The glint of coin."), "§3: the inspected crate's clue did not clear")
	_press("Back")
	# Smash crate 3 (the bomb): every hero 15%, lost.
	var bombs_had := int(_run.items.get("bomb", 0))
	var before := []
	for m in _run.party:
		before.append([int(m["hp"]), int(m["max_hp"])])
	_press("Crate 3")
	_press("Smash")
	var hurt := true
	for i in _run.party.size():
		var want := maxi(int(before[i][0]) - int(round(int(before[i][1]) * 0.15)), 1)
		hurt = hurt and int(_run.party[i]["hp"]) == want
	ok(hurt and _ctr("crate3_state") == 2 and int(_run.items.get("bomb", 0)) == bombs_had,
		"§3: the smashed bomb did not hurt every hero 15%")
	# The frame: the caravan's page with an outcome above it fits 1536 x 864, above the gold line.
	await Gate.frames(self, 2)
	var lowest := 0.0
	for b in Gate.bound_buttons(current_scene, "_choose"):
		lowest = maxf(lowest, (b as Button).get_global_rect().end.y)
	print("    the caravan's last button ends at y %.0f of 864" % lowest)
	ok(lowest > 0.0 and lowest <= 826.0, "§3: the caravan's buttons run past the frame (%.0f)" % lowest)
	ok(_press("Leave") and String(_run.pending_event) == "" and (_run.event_state as Dictionary).is_empty(),
		"§3: leaving did not end the event")


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_readers() -> void:
	print("\n§4 — who reads the ice")
	# No Warrior: the strongbox greys and says why.
	_std()
	var no_warrior: Dictionary = _run.party[0]
	_run.party.remove_at(0)
	var s := await _open()
	var box := _btn(s, "Break the caravan master's strongbox")
	ok(box != null and box.disabled and box.tooltip_text == "Needs a Warrior among the heroes.",
		"§4: without a Warrior the strongbox does not grey with its reason")
	_run.party.insert(0, no_warrior)
	# A Warrior breaks it: a relic, 2 storm.
	_std()
	s = await _open()
	var relics := (_run.active_relics as Array).size()
	ok(_press("Break the caravan master's strongbox") and _ctr("storm") == 4 and (_run.active_relics as Array).size() == relics + 1,
		"§4: the Warrior's strongbox did not give a relic for 2 storm")
	ok(_btn(current_scene, "The caravan master's strongbox — broken open").disabled, "§4: the open strongbox does not grey")
	_press("Leave")
	# The Cryomancer's thin crate chips for 1.
	_new_run(["berserker", "cryomancer", "holy", "beastmaster"])
	s = await _open()
	await _lay(s, [GOLD, HEALTH, MANA, KIT, GOLD], [2, 1, 1, 0, 0], 2)
	ok(_btn(s, "Crate 2 — frosted: glass vials packed in straw (thin ice)") != null, "§4: the Cryomancer does not read the thin crate")
	_press("Crate 2")
	ok(_btn(current_scene, "Chip it free carefully (1 storm: thin ice)") != null, "§4: the thin crate's chip does not say 1 storm")
	ok(_press("Chip") and _ctr("storm") == 5 and _ctr("crate2_state") == 1, "§4: the thin crate did not chip for 1")
	_press("Crate 1")
	ok(_btn(current_scene, "Chip it free carefully (2 storm)") != null, "§4: a crate not thin chips for less than 2")
	ok(_btn(current_scene, "Thaw") == null, "§4: the thaw is drawn without a Pyromancer")
	_press("Back")
	_press("Leave")
	# Without the Cryomancer there is no thin crate.
	_std()
	s = await _open()
	await _lay(s, [GOLD, HEALTH, MANA, KIT, GOLD], [2, 1, 1, 0, 0], 2)
	ok(_btn(s, "Crate 2 — frosted: glass vials packed in straw") != null and _btn(s, "Crate 2 — frosted: glass vials packed in straw (thin") == null,
		"§4: the thin crate shows without a Cryomancer")
	_press("Leave")
	# The Pyromancer thaws one crate, intact, for 1 storm — once.
	_new_run(["berserker", "pyromancer", "holy", "beastmaster"])
	s = await _open()
	await _lay(s, [HEALTH, MANA, GOLD, KIT, GOLD], [2, 1, 1, 0, 0])
	var had := int(_run.items.get("mana", 0))
	_press("Crate 2")
	ok(_press("Thaw") and _ctr("storm") == 5 and _ctr("crate2_state") == 1 and int(_run.items.get("mana", 0)) == had + 2,
		"§4: the thaw did not free the potions whole for 1 storm")
	_press("Crate 1")
	ok(_btn(current_scene, "Thaw") == null, "§4: the thaw is drawn a second time")
	_press("Back")
	_press("Leave")
	# The Survivalist's first inspect is free; the second is not.
	_new_run(["berserker", "arcanist", "holy", "mystic"])
	s = await _open()
	await _lay(s, [HEALTH, MANA, GOLD, KIT, GOLD], [2, 1, 1, 0, 0])
	_press("Crate 4")
	ok(_btn(current_scene, "Inspect it (free") != null, "§4: the Survivalist's inspect does not say free")
	ok(_press("Inspect") and _ctr("storm") == 6 and _ctr("crate4_clarity") == 1, "§4: the Survivalist's first inspect was not free")
	ok(_press("Inspect it (1 storm") and _ctr("storm") == 5 and _ctr("crate4_clarity") == 2, "§4: the second inspect was free too")
	var maxed := _btn(current_scene, "Inspect")
	ok(maxed != null and maxed.disabled and maxed.tooltip_text == "The ice over it is already clear.", "§4: clear ice can still be inspected")
	_press("Back")
	_press("Leave")


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_blizzard() -> void:
	print("\n§5 — the blizzard")
	_std()
	var s := await _open()
	await _lay(s, [GOLD, HEALTH, MANA, KIT, GOLD], [2, 1, 1, 0, 0])
	for i in _run.party.size():
		_run.party[i]["mana"] = 80 if i > 0 else 50
	var gold := int(_run.gold)
	_press("Crate 1")
	_press("Chip")
	_press("Crate 2")
	_press("Chip")
	_press("Crate 3")
	ok(_press("Chip") and _step() == "blizzard" and _ctr("storm") == 0, "§5: the storm at 0 did not bring the blizzard")
	ok(int(_run.gold) == gold + 40 and _ctr("crate3_state") == 1, "§5: what the last action freed was not kept")
	ok(_btn(current_scene, "Weather the blizzard") != null and Gate.bound_buttons(current_scene, "_choose").size() == 1,
		"§5: the blizzard offers a way round it")
	_press("Weather the blizzard")
	ok(int(_run.party[0]["mana"]) == 50, "§5: the blizzard took the Warrior's Rage")
	var took := true
	for i in range(1, _run.party.size()):
		took = took and int(_run.party[i]["mana"]) == 20
	ok(took, "§5: the blizzard did not take 75% of each hero's current Mana")
	ok(String(_run.pending_event) == "" and (_run.event_state as Dictionary).is_empty(), "§5: the blizzard did not end the event")


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_escape() -> void:
	print("\n§6 — Escape")
	_std()
	var s := await _open()
	_press("Crate 2")
	ok(s._walk_away().get("label", "") == "Back to the caravan", "§6: Escape on a crate does not go back to the caravan")
	_press("Back")
	ok(current_scene._walk_away().get("label", "") == "Leave with what was freed", "§6: Escape on the caravan does not leave")
	_press("Leave")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_bot() -> void:
	print("\n§7 — the bot plays the caravan")
	_std()
	_run.sim_run = true
	var fought: bool = RunSim._play_event(_run, ID)
	ok(not fought and (_run.event_state as Dictionary).is_empty(), "§7: the bot did not end the caravan")
	_run.sim_run = false


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_debug_item() -> void:
	print("\n§8 — the debug item")
	_std()
	_run.pending_event = ""
	_run.event_state = {}
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	var map := current_scene
	ok(map.get("CARAVAN_EVENT") == ID and String(map._debug_action_name(27)).ends_with("The Ice-Locked Caravan"),
		"§8: the debug item does not name the caravan")
	map._on_burger(27)
	await Gate.frames(self, 4)
	ok(String(_run.pending_event) == ID and Gate.scene_name(self) == "Event", "§8: the debug item does not start the caravan")
	ok(_step() == "yard", "§8: the debug item does not open on the caravan")
	_run.pending_event = ""
	_run.event_state = {}


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§9: %s is not as this gate found it" % p)
