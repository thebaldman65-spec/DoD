# FIGHT MODIFIERS (feat/fight-modifiers): what an event lays on the fights ahead, the run's tracking an event reads, both
# through the save, and the debug screen that lists them.
#
# What this gate asserts, section by section (`scripts/fight_mods.gd`'s header is the data's reference):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE KINDS AND THE WORDS: every kind lays, says what it does and what it binds; an unknown kind lays nothing; the
#       verbs are in `Events.VERBS`; a node modifier finds the nearest upcoming node of its type, or falls back to the next
#       fight of that type.
#   §2  WHICH FIGHT IT BINDS: a run modifier binds every fight and outlives it, a next-fight modifier binds the next fight
#       its types allow and is spent by it, a node modifier binds only its node's fight and goes when the party passes it.
#   §3  THE EVENT VERBS AND CONDITIONS: `fight_mod` lays and names its event, `fight_mod_remove` lifts by tag and by kind,
#       `track_min` / `track_max` grey a choice with their sentence; the test event lays its stones.
#   §4  THE SAVE: written at `Run.SAVE_VERSION` (20 or later: the Debt-Taker's v21, the party picks' v22, the Oath-Stone's v23) with the modifiers, their numbering and the tracking, and read back
#       whole; a v19 save loads with none; a modifier of a kind this build does not hold is dropped.
#   §5  IN A FIGHT: Malice and Resolve open primed; damage and maximum health raised for the fight alone (the victory's sync
#       writes the member's own maximum); the ward catches one killing blow and stays spent through a quit and a resume; the spend lock refuses the first N turns; a
#       hidden hero is no enemy's aim until every unit at the opening has acted and the lone hero cannot hide; an escort stays away beside a chief; the chief's first
#       move is thrown away and its first turn lost; the turn order front and back; a free strike lands before the first turn;
#       heal after a win; the fight's end spends what it was fought under and books the tracking.
#   §6  THE TRACKING: each count is moved by its door (cancelled moves, Sloppy presses, a hero's fall, wounds treated), and
#       the doors that cannot be driven here are read in the source.
#   §7  THE DEBUG SCREEN: lists every modifier and every count, arms each sample and removes one, inside the 1536 x 864
#       frame; the map's node hover names what a node carries.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: how the screens read to a player, and the turn loop's own
# calls (`_run_battle` cannot be stepped headlessly — the AR trap); §5 drives each door the loop calls.
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const NO_SPECS := ["", "", "", ""]
const SCRATCH_PROFILE := "user://fight_mods_profile.json"
const SCRATCH_RELICS := "user://fight_mods_relics.json"
const ELITE := {"type": "elite", "theme": "Warband", "enemies": ["chief", "raider", "raider", "archer"]}

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _src := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_fight_mods — fight modifiers and the run's tracking")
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
	_s1_kinds()
	_s2_binding()
	_s3_events()
	_s4_save()
	await _s5_fight()
	_s6_tracking()
	await _s7_screen()
	_s8_the_players_files()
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


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	_run.specs_chosen = true
	_run.active = true


func _kinds_of(list: Array) -> Array:
	return list.map(func(m): return String(m.get("mod", "")))


# A map node of `ty` the party can still reach within the zone, as {slot, node}; {} when none.
func _upcoming(ty: String, within: int) -> Dictionary:
	for o in _run.upcoming_nodes(within):
		if String(o["type"]) == ty:
			return o
	return {}


# ── §1 the kinds and the words ───────────────────────────────────────────────

func _s1_kinds() -> void:
	print("\n§1 the kinds and the words")
	_new_run()
	ok(Events.VERBS.has("fight_mod") and Events.VERBS.has("fight_mod_remove"), "§1: both verbs are in Events.VERBS")
	ok(FightMods.KINDS.size() == 14, "§1: fourteen kinds — the Stranger's Thread added fight_gold, Ridge Watch no_reward (got %d)" % FightMods.KINDS.size())
	var armed := {}
	for sample in FightMods.DEBUG_SAMPLES:
		armed[String(sample["mod"])] = true
	ok(armed.size() == FightMods.KINDS.size(), "§1: the debug screen's samples arm every kind (%d of %d)" % [armed.size(), FightMods.KINDS.size()])
	for kind in FightMods.KINDS:
		var line := FightMods.add(_run, {"mod": kind, "amount": 0.25, "turns": 2, "count": 1})
		var words := FightMods.describe((_run.fight_mods as Array).back())
		var lead := "Every fight this run: " if kind == "heal_after_win" else "The next fight: "
		ok(line.begins_with(lead) and words != "" and words != kind and line.ends_with(words),
			"§1: %s lays and says it in a line (%s)" % [kind, line])
	ok(FightMods.add(_run, {"mod": "no_such_kind"}) == "" and (_run.fight_mods as Array).size() == FightMods.KINDS.size(),
		"§1: an unknown kind lays nothing")
	var uids := (_run.fight_mods as Array).map(func(m): return int(m["uid"]))
	ok(uids == range(1, FightMods.KINDS.size() + 1), "§1: each modifier is numbered in turn (%s)" % str(uids))
	ok(FightMods.describe({"mod": "hero_damage", "target": "class:mage", "amount": 0.3}) == "the Mage deals 30% more damage"
		and FightMods.describe({"mod": "malice_start", "amount": 0.5}) == "the warband's Malice starts at 50%"
		and FightMods.describe({"mod": "turn_order", "target": "enemy:chief", "place": "back"}) == "the warband's chief acts last",
		"§1: the words read the figure and the target off the modifier")
	ok(FightMods.scope_words({"scope": "run", "types": []}) == "Every fight this run"
		and FightMods.scope_words({"scope": "next", "types": ["elite", "miniboss"]}) == "The next elite fight or mini-boss fight",
		"§1: the scope's words")
	# A node modifier: the nearest upcoming node of its type.
	_new_run()
	var elite_at := _upcoming("elite", 16)
	if not elite_at.is_empty():
		var m := FightMods.make(_run, {"mod": "malice_start", "amount": 0.5, "scope": "node", "node_type": "elite", "within": 16})
		ok(String(m["scope"]) == "node" and int(m["slot"]) == int(elite_at["slot"]) and int(m["node"]) == int(elite_at["node"])
			and int(m["zone"]) == int(_run.zone_idx), "§1: a node modifier sits on the nearest upcoming elite (%s)" % str(elite_at))
	else:
		ok(false, "§1: this run's map holds no elite to lay on (the fixture needs one)")
	var none := FightMods.make(_run, {"mod": "malice_start", "amount": 0.5, "scope": "node", "node_type": "boss", "within": 1})
	ok(String(none["scope"]) == "next" and none["types"] == ["boss"],
		"§1: with no node of its type in reach, it binds the next fight of that type")


# ── §2 which fight it binds ──────────────────────────────────────────────────

func _s2_binding() -> void:
	print("\n§2 which fight it binds")
	_new_run()
	FightMods.add(_run, {"mod": "heal_after_win", "amount": 0.1})          # run, by default
	FightMods.add(_run, {"mod": "hero_damage", "amount": 0.1})             # next fight
	FightMods.add(_run, {"mod": "resolve_start", "amount": 50, "types": ["elite"]})
	ok(String((_run.fight_mods as Array)[0]["scope"]) == "run", "§2: heal_after_win binds the run by default")
	_run.encounter = {"type": "fight", "enemies": ["raider"]}
	var here: Array = FightMods.for_fight(_run)
	ok(_kinds_of(here) == ["heal_after_win", "hero_damage"], "§2: a fight reads the run and next-fight modifiers its type allows (%s)" % str(_kinds_of(here)))
	FightMods.spend(_run, here)
	ok(_kinds_of(_run.fight_mods) == ["heal_after_win", "resolve_start"], "§2: the fight spends its next-fight modifier and keeps the run's")
	_run.encounter = {"type": "elite", "enemies": ["chief"]}
	here = FightMods.for_fight(_run)
	ok(_kinds_of(here) == ["heal_after_win", "resolve_start"], "§2: the elite reads the elite-only modifier")
	FightMods.spend(_run, here)
	ok(_kinds_of(_run.fight_mods) == ["heal_after_win"], "§2: and spends it")
	_run.encounter = {"type": "shop"}
	ok(FightMods.for_fight(_run).is_empty(), "§2: a node that is no fight reads none")
	# A node modifier: binds only on its node, goes once passed.
	_new_run()
	var at := _upcoming("fight", 2)
	if at.is_empty():
		ok(false, "§2: no fight node within two columns (the fixture needs one)")
		return
	_run.fight_mods.append({"uid": 99, "mod": "hero_damage", "amount": 0.1, "scope": "node", "types": [],
		"zone": _run.zone_idx, "slot": int(at["slot"]), "node": int(at["node"]), "node_type": "fight", "target": "party"})
	ok(FightMods.on_node(_run, int(at["slot"]), int(at["node"])).size() == 1, "§2: the node carries it (its hover reads this)")
	_run.encounter = {"type": "fight", "enemies": ["raider"]}
	ok(FightMods.for_fight(_run).is_empty(), "§2: a node modifier does not bind a fight elsewhere")
	_run.slot_idx = int(at["slot"])
	_run.node_idx = int(at["node"])
	ok(FightMods.for_fight(_run).size() == 1, "§2: it binds the fight on its node")
	_run.slot_idx -= 1
	# Another node of the same column: the party passes it.
	var other := -1
	for j in (_run.map[int(at["slot"])] as Array).size():
		if j != int(at["node"]):
			other = j
	if other >= 0:
		_run.advance(other)
		ok(_run.fight_mods.is_empty(), "§2: stepping onto another node of its column drops it")
	else:
		_run.advance(int(at["node"]))
		ok(_run.fight_mods.size() == 1, "§2: stepping onto its own node keeps it (a column of one)")


# ── §3 the event verbs and conditions ────────────────────────────────────────

func _s3_events() -> void:
	print("\n§3 the event verbs and conditions")
	_new_run()
	_run.pending_event = "test_fight_mods"
	var line := Events.apply(_run, {"effect": "fight_mod", "mod": "death_ward", "scope": "run", "tag": "t"})
	ok(line.begins_with("Every fight this run: once a fight") and String((_run.fight_mods as Array)[0]["source"]) == "TEST — The Omen Stones",
		"§3: fight_mod lays, says it, and names the event that laid it (%s)" % line)
	Events.apply(_run, {"effect": "fight_mod", "mod": "hero_damage", "amount": 0.1})
	Events.apply(_run, {"effect": "fight_mod", "mod": "hero_damage", "amount": 0.2})
	ok(Events.apply(_run, {"effect": "fight_mod_remove", "tag": "t"}) == "1 fight modifier lifted" and _run.fight_mods.size() == 2,
		"§3: fight_mod_remove lifts by tag")
	ok(Events.apply(_run, {"effect": "fight_mod_remove", "mod": "hero_damage"}) == "2 fight modifiers lifted" and _run.fight_mods.is_empty(),
		"§3: and by kind")
	ok(Events.apply(_run, {"effect": "fight_mod_remove", "mod": "hero_damage"}) == "", "§3: lifting nothing says nothing")
	var req := {"track_min": {"heroes_fallen": 1}}
	ok(Events.failed_reason(_run, req) == "Needs hero falls at 1 or more (it is 0).", "§3: track_min greys with its sentence")
	_run.track_add("heroes_fallen", 2)
	ok(Events.requires_met(_run, req), "§3: and holds once the count is reached")
	ok(Events.failed_reason(_run, {"track_max": {"heroes_fallen": 1}, "reason": "Too bloodied."}) == "Too bloodied.",
		"§3: track_max greys with the requirement's own reason")
	# The test event: never drawn, and its red stone lays four modifiers on the next elite.
	ok(Events.is_test("test_fight_mods") and not Events.ids().has("test_fight_mods"), "§3: the test event is a test event, never drawn")
	var stones: Array = Events.config("test_fight_mods")["choices"]
	_new_run()
	_run.pending_event = "test_fight_mods"
	for fx in stones[0]["effects"]:
		Events.apply(_run, fx)
	ok(_run.fight_mods.size() == 4 and (_run.fight_mods as Array).all(func(m): return String(m["source"]) == "TEST — The Omen Stones"),
		"§3: the red stone lays its four modifiers")
	for fx in stones[1]["effects"]:
		Events.apply(_run, fx)
	ok(_run.fight_mods.size() == 11, "§3: the white stone lays seven more")


# ── §4 the save ──────────────────────────────────────────────────────────────

func _s4_save() -> void:
	print("\n§4 the save")
	# feat/event-debt-taker moved the version to 21 (the debts), feat/party-picks to 22, feat/event-oath-stone to 23; the modifiers ride every save from 20 on.
	ok(int(_run.SAVE_VERSION) >= 20, "§4: the save version is below 20")
	_new_run()
	FightMods.add(_run, {"mod": "malice_start", "amount": 0.4, "scope": "run", "tag": "keep"})
	FightMods.add(_run, {"mod": "spend_lock", "turns": 3})
	_run.track_add("peddler_purchases", 3)
	_run.track_fight(41, 1)
	var mods_before: Array = (_run.fight_mods as Array).duplicate(true)
	var track_before: Dictionary = (_run.run_track as Dictionary).duplicate(true)
	_run.save_run()
	var f := FileAccess.open(_run.save_path, FileAccess.READ)
	var data: Dictionary = f.get_var(true)
	f.close()
	ok(int(data.get("version", 0)) == int(_run.SAVE_VERSION) and data.has("fight_mods") and data.has("fight_mod_seq") and data.has("run_track"),
		"§4: the save is written at Run.SAVE_VERSION with the three keys")
	_run.fight_mods = []
	_run.fight_mod_seq = 0
	_run.run_track = {}
	ok(_run.load_run(), "§4: the save loads")
	ok(_run.fight_mods == mods_before and int(_run.fight_mod_seq) == 2 and _run.run_track == track_before,
		"§4: the modifiers, their numbering and the tracking come back whole")
	ok(_run.track("fight_turns_last") == 41 and _run.track("heroes_fallen") == 1 and _run.track("peddler_purchases") == 3,
		"§4: the counts read back by name")
	# A v19 save: none of the three.
	data["version"] = 19
	data.erase("fight_mods")
	data.erase("fight_mod_seq")
	data.erase("run_track")
	_write(data)
	ok(_run.load_run() and _run.fight_mods.is_empty() and int(_run.fight_mod_seq) == 0 and _run.run_track.is_empty(),
		"§4: a v19 save loads with no modifier and every count at 0")
	# A kind this build does not hold.
	data["version"] = int(_run.SAVE_VERSION)
	data["fight_mods"] = [{"uid": 1, "mod": "gone_kind", "scope": "run"}, {"uid": 2, "mod": "death_ward", "scope": "run"}]
	data["run_track"] = {"fights": -4}
	_write(data)
	ok(_run.load_run() and _kinds_of(_run.fight_mods) == ["death_ward"] and _run.track("fights") == 0,
		"§4: a modifier of an unknown kind is dropped, and a count is never below 0")


func _write(data: Dictionary) -> void:
	var f := FileAccess.open(_run.save_path, FileAccess.WRITE)
	f.store_var(data, true)
	f.close()


# ── §5 in a fight ────────────────────────────────────────────────────────────

func _alive(list: Array) -> Array:
	return list.filter(func(u): return not u.dead)


func _s5_fight() -> void:
	print("\n§5 in a fight")
	# The control: the same fight with nothing laid.
	var ctl: Node = await Gate.spawn(self, NO_SPECS)
	var ctl_dmg: Array = ctl.heroes.map(func(h): return float(h.dmg_bonus))
	var ctl_max: Array = ctl.heroes.map(func(h): return int(h.max_hp))
	var ctl_enemy_hp := 0
	for e in ctl.enemies:
		ctl_enemy_hp += int(e.max_hp) - int(e.hp)
	ok(int(ctl.malice) == 0 and int(ctl.resolve) == 0 and ctl_enemy_hp == 0 and ctl._fight_mods.is_empty(),
		"§5 control: nothing laid — Malice and Resolve at 0, every enemy whole")
	ctl.queue_free()
	await process_frame

	var fm := [
		{"mod": "malice_start", "amount": 0.5},
		{"mod": "resolve_start", "amount": 75},
		{"mod": "hero_damage", "amount": 0.2, "target": "class:warrior"},
		{"mod": "hero_max_hp", "amount": 0.2},
		{"mod": "death_ward", "count": 1},
		{"mod": "spend_lock", "target": "enemy:all", "turns": 2},
		{"mod": "hidden_hero", "target": "class:cleric"},
		{"mod": "turn_order", "target": "class:mage", "place": "front"},
		{"mod": "turn_order", "target": "enemy:first", "place": "back"},
		{"mod": "free_strike", "target": "class:warrior"},
		{"mod": "heal_after_win", "amount": 0.1, "scope": "run"},
	]
	var sc: Node = await Gate.spawn(self, NO_SPECS, {"fight_mods": fm})
	ok(sc._fight_mods.size() == fm.size(), "§5: the fight reads every modifier laid (%d)" % sc._fight_mods.size())
	ok(int(sc.malice) >= 75, "§5: Malice opens at 50%% of its cap, and the free strike's blow fills it on from there (got %d)" % int(sc.malice))
	ok(int(sc.resolve) == 75, "§5: Resolve opens at 75 (got %d)" % int(sc.resolve))
	var war: BattleUnit = sc.heroes[0]
	ok(is_equal_approx(float(war.dmg_bonus), ctl_dmg[0] + 0.2) and is_equal_approx(float(sc.heroes[1].dmg_bonus), ctl_dmg[1]),
		"§5: the Warrior deals 20%% more (dmg_bonus %.2f over %.2f), the Mage nothing more" % [war.dmg_bonus, ctl_dmg[0]])
	var gains_ok := true
	for i in 4:
		var h: BattleUnit = sc.heroes[i]
		var want := int(round(ctl_max[i] * 0.2))
		gains_ok = gains_ok and h.mod_hp_gained == want and h.max_hp == ctl_max[i] + want
	ok(gains_ok, "§5: every hero's maximum health is 20% higher for this fight")
	var mem := {}
	sc.heroes[1].sync_victory_state(mem)
	ok(int(mem["max_hp"]) == ctl_max[1] and int(mem["hp"]) <= ctl_max[1], "§5: the victory's sync writes the member's own maximum (%d)" % int(mem.get("max_hp", -1)))
	# The ward: one killing blow caught, the next one lands.
	var cler: BattleUnit = sc.heroes[2]
	cler.hp = 5
	cler.take_hit(9999, 0)
	ok(not cler.dead and cler.hp == 1 and int(sc._fm_wards) == 0, "§5: the ward catches a killing blow — the hero stands at 1")
	ok(int(_run.encounter.get(sc.FM_WARDS_SPENT, 0)) == 1, "§5: the spent ward is written on the encounter (%s)" % str(_run.encounter.get(sc.FM_WARDS_SPENT)))
	var on_disk := {}
	var sf := FileAccess.open(String(_run.save_path), FileAccess.READ)
	if sf != null:
		var d: Variant = sf.get_var(true)
		sf.close()
		if d is Dictionary:
			on_disk = (d as Dictionary).get("encounter", {})
	ok(int(on_disk.get(sc.FM_WARDS_SPENT, 0)) == 1, "§5: and saved as it lands, so a quit keeps it spent (on disk: %s)" % str(on_disk.get(sc.FM_WARDS_SPENT)))
	cler.take_hit(9999, 0)
	ok(cler.dead, "§5: the ward is spent: the next killing blow lands")
	ok(int(sc._fm_heroes_fell) == 1, "§5: the fall is counted for the tracking")
	# The spend lock.
	var e0: BattleUnit = sc.enemies[0]
	sc._fm_body_turns[e0] = 0
	ok(sc._fm_spend_locked(e0, 1) and sc._fm_spend_locked(e0, 2) and not sc._fm_spend_locked(e0, 3),
		"§5: the spend lock refuses the body's first two turns and not its third")
	# A resume: the same fight opened again on the encounter the save carries. The ward stays spent.
	var resumed_enc: Dictionary = _run.encounter.duplicate(true)
	sc.queue_free()
	await process_frame
	sc = await Gate.spawn(self, NO_SPECS, {"fight_mods": fm, "encounter": resumed_enc})
	ok(int(sc._fm_wards) == 0 and not sc.heroes[2].fight_ward_cb.is_valid(),
		"§5: a fight resumed after the ward was spent opens with no ward (wards %d)" % int(sc._fm_wards))
	# Hidden: a fresh spawn, the Cleric standing.
	sc.queue_free()
	await process_frame
	sc = await Gate.spawn(self, NO_SPECS, {"fight_mods": fm})
	ok(int(sc._fm_wards) == 1 and sc.heroes[2].fight_ward_cb.is_valid(), "§5: a fresh fight arms the ward again")
	cler = sc.heroes[2]
	var aim: Array = sc._fm_aimable(sc._hero_side())
	ok(sc._fm_hidden_now(cler) and not aim.has(cler) and aim.size() == sc._hero_side().size() - 1,
		"§5: the hidden Cleric is no enemy's aim in the first round")
	ok(cler.has_display_chip(sc.FM_CHIP_HIDDEN), "§5: and wears the Hidden chip")
	var aimed_at_her := 0
	for e in _alive(sc.enemies):
		for _i in 40:
			var d: Dictionary = sc._choose_enemy_action(e)
			if d.get("target") == cler:
				aimed_at_her += 1
	ok(aimed_at_her == 0, "§5: 40 choices a body never aim at her (got %d)" % aimed_at_her)
	ok(sc._fm_aimable([cler]) == [cler], "§5: a hero standing alone cannot hide")
	# The first round is every unit present at the opening having its turn: she stays hidden through the last of them,
	# and steps out as the next turn begins.
	var opening: Array = []
	for u in sc._hero_side() + sc.enemies:
		if not u.dead:
			opening.append(u)
	# The spawn runs to the first press, so the unit due first (the Tracker's Hunter) has already begun its turn.
	var begun := opening.filter(func(u): return int(sc._fm_body_turns.get(u, 0)) > 0)
	var waits_ok := begun.size() >= 1 and begun.all(func(u): return not sc._fm_round_left.has(u)) \
		and opening.filter(func(u): return not begun.has(u)).all(func(u): return sc._fm_round_left.has(u))
	ok(waits_ok, "§5: the first round waits on every unit at the opening that has not had its turn (%d waiting, %d begun, of %d)" % [sc._fm_round_left.size(), begun.size(), opening.size()])
	var saved_turns: Dictionary = sc._fm_body_turns.duplicate()
	var hid_through := true
	for u in opening:
		sc._fm_note_turn(u)
		hid_through = hid_through and sc._fm_hidden_now(cler)
	ok(hid_through and sc._fm_round_left.is_empty(), "§5: she is hidden through every opening unit's first turn, the last one's included")
	sc._fm_note_turn(opening[0])
	ok(not sc._fm_hidden_now(cler) and not cler.has_display_chip(sc.FM_CHIP_HIDDEN) and sc._fm_hidden.is_empty(),
		"§5: once every unit at the opening has acted she steps out as the next turn begins, her chip gone")
	sc._fm_body_turns = saved_turns
	# The turn order (read before any of these bodies has acted: the Hunter's turn waits on a press).
	var mage: BattleUnit = sc.heroes[1]
	ok(is_equal_approx(mage.next_time, -0.005), "§5: the Mage is placed at the front, behind only the Tracker (%.3f)" % mage.next_time)
	var e_first: BattleUnit = sc.enemies[0]
	var behind := true
	for u in sc.heroes + sc.enemies:
		if u != e_first and not u.dead and u.next_time < INF and u.next_time >= e_first.next_time:
			behind = false
	ok(behind, "§5: the first enemy is placed behind every other opening")
	# The free strike landed before the first turn.
	var hurt := 0
	for e in sc.enemies:
		hurt += int(e.max_hp) - int(e.hp)
	ok(hurt > 0 and sc._fm_strikers.is_empty(), "§5: the Warrior's free strike landed before the first turn (%d damage)" % hurt)
	# Heal after a win, and the fight's end.
	for m in _run.party:
		m["hp"] = 10
	var heal_line := FightMods.heal_after_win(_run, sc._fight_mods)
	var healed := (_run.party as Array).all(func(m): return int(m["hp"]) == mini(10 + int(round(int(m["max_hp"]) * 0.1)), int(m["max_hp"])))
	ok(heal_line.begins_with("HEALED: ") and healed, "§5: heal after a win heals every standing hero 10%% (%s)" % heal_line)
	var fights_before: int = _run.track("fights")
	sc._turns_taken = 17
	sc._fm_close()
	sc._fm_close()
	ok(_kinds_of(_run.fight_mods) == ["heal_after_win"], "§5: the fight's end spends all but the run modifier (%s)" % str(_kinds_of(_run.fight_mods)))
	ok(_run.track("fights") == fights_before + 1 and _run.track("fight_turns_last") == 17, "§5: and books the fight once, 17 turns long")
	sc.queue_free()
	await process_frame

	# An elite: an escort stays away, and the chief's first move is cancelled.
	sc = await Gate.spawn(self, NO_SPECS, {"encounter": ELITE, "fight_mods": [
		{"mod": "remove_escort", "count": 1}, {"mod": "cancel_intent", "target": "enemy:chief"}, {"mod": "malice_start", "amount": 0.5}]})
	ok(int(sc.malice) == 75, "§5: with no blow struck yet, Malice stands at exactly 50%% of its cap (75; got %d)" % int(sc.malice))
	var kinds: Array = sc.enemies.map(func(e): return String(e.enemy_kind))
	ok(kinds == ["chief", "raider", "raider"], "§5: the last escort stays away beside the chief (%s)" % str(kinds))
	var chief: BattleUnit = sc.enemies[0]
	ok(chief.intent.is_empty() and chief.has_display_chip(sc.FM_CHIP_CANCEL) and sc._fm_cancel.has(chief),
		"§5: the chief's first move is thrown away, its chip says so")
	ok(_run.track("intents_cancelled") >= 1, "§5: the cancelled move is counted (%d)" % _run.track("intents_cancelled"))
	var t_before: float = chief.next_time
	ok(sc._fm_lose_first_turn(chief) and not sc._fm_cancel.has(chief) and chief.next_time > t_before
		and not chief.has_display_chip(sc.FM_CHIP_CANCEL), "§5: its first turn is lost and the clock moves on")
	ok(not sc._fm_lose_first_turn(chief), "§5: only the first")
	ok(not sc._fm_lose_first_turn(sc.enemies[1]), "§5: a body the modifier did not name loses nothing")
	sc.queue_free()
	await process_frame
	# No chief: no escort to keep away.
	sc = await Gate.spawn(self, NO_SPECS, {"fight_mods": [{"mod": "remove_escort", "count": 1}]})
	ok(sc.enemies.size() == 3, "§5: a warband with no chief keeps every body")
	sc.queue_free()
	await process_frame


# ── §6 the tracking ──────────────────────────────────────────────────────────

func _s6_tracking() -> void:
	print("\n§6 the tracking")
	_new_run()
	for k in FightMods.TRACK_KEYS:
		ok(FightMods.TRACK_WORDS.has(k), "§6: %s has its words" % k)
	_run.track_add("fights", 0)
	_run.track_add("fights", -3)
	ok(_run.track("fights") == 0, "§6: a count never moves by nothing or below")
	_run.track_fight(30, 0)
	_run.track_fight(55, 2)
	_run.track_fight(12, 0)
	ok(_run.track("fights") == 3 and _run.track("fight_turns_total") == 97 and _run.track("fight_turns_longest") == 55
		and _run.track("fight_turns_last") == 12 and _run.track("hero_fell_last_fight") == 0
		and _run.track("fights_a_hero_fell") == 1 and _run.track("heroes_fallen") == 2,
		"§6: fight length, the longest, the last, and whether a hero fell")
	_run.add_wound(_run.party[0], "gash")
	_run.treat_one(_run.party[0])
	ok(_run.track("wounds_treated") == 1, "§6: a wound treated is counted at the one remover")
	# The doors a gate cannot press here, read in the source: each calls the one writer with its key.
	for pair in [["res://scripts/battle_menus.gd", "_use_item", "consumables_used"],
			["res://scripts/map_screen.gd", "_apply_item", "consumables_used"],
			["res://scripts/battle_warband.gd", "_discard_intent", "intents_cancelled"],
			["res://scripts/battle.gd", "_grade_skill_check", "sloppy_presses"],
			["res://scripts/battle_statuses.gd", "", "enemies_bled_out"],
			["res://scripts/shop_screen.gd", "_buy_item", "peddler_purchases"],
			["res://scripts/shop_screen.gd", "_buy_rune", "peddler_purchases"],
			["res://scripts/shop_screen.gd", "_ward_the_road", "peddler_purchases"],
			["res://scripts/shop_screen.gd", "_treat_a_wound", "peddler_purchases"]]:
		var text := ""
		if String(pair[1]) == "":
			text = FileAccess.get_file_as_string(String(pair[0]))
		else:
			text = _body_or_file(String(pair[0]), String(pair[1]))
		ok(text.contains('track_add("%s")' % pair[2]), "§6: %s %s counts %s" % [String(pair[0]).get_file(), pair[1], pair[2]])


# The function's body when the fixture finds it, else the whole file (a helper whose name moved still reads).
func _body_or_file(path: String, fn: String) -> String:
	var body := Gate.fn_body(path.trim_prefix("res://"), fn, _src)
	return body if body != "" else FileAccess.get_file_as_string(path)


# ── §7 the debug screen ──────────────────────────────────────────────────────

func _labels(n: Node, out: Array) -> void:
	if n is Label:
		out.append((n as Label).text)
	for c in n.get_children():
		_labels(c, out)


func _s7_screen() -> void:
	print("\n§7 the debug screen")
	_new_run()
	FightMods.add(_run, {"mod": "death_ward", "scope": "run", "source": "a test"})
	_run.track_add("sloppy_presses", 4)
	var panel: Control = load("res://scripts/fight_mods_panel.gd").new()
	root.add_child(panel)
	await process_frame
	await process_frame
	var texts: Array = []
	_labels(panel, texts)
	ok(texts.has("ACTIVE MODIFIERS (1)") and texts.any(func(t): return String(t).contains("once a fight, a killing blow")),
		"§7: the screen lists the modifier laid")
	var counted := 0
	for k in FightMods.TRACK_KEYS:
		if texts.has(String(FightMods.TRACK_WORDS[k])):
			counted += 1
	ok(counted == FightMods.TRACK_KEYS.size() and texts.has("4"), "§7: and every count (%d of %d)" % [counted, FightMods.TRACK_KEYS.size()])
	var btns: Array = []
	Gate.buttons(panel, btns, false)
	var arms := btns.filter(func(b): return String((b as Button).tooltip_text) != "" and (b as Button).text == (b as Button).tooltip_text)
	ok(arms.size() == FightMods.DEBUG_SAMPLES.size(), "§7: one arm button a sample (%d)" % arms.size())
	var inside := true
	for b in btns:
		var r: Rect2 = (b as Control).get_global_rect()
		inside = inside and r.position.x >= 0 and r.position.y >= 0 and r.end.x <= 1536.0 and r.end.y <= 864.0
	ok(inside, "§7: every button stands inside the 1536 x 864 frame")
	var was_debug: bool = _run.debug_used
	(arms[0] as Button).pressed.emit()
	await process_frame
	ok(_run.fight_mods.size() == 2 and String((_run.fight_mods as Array)[1]["source"]) == "the debug screen" and _run.debug_used,
		"§7: an arm button lays its sample on the next fight and marks the run")
	_run.debug_used = was_debug
	btns = []
	Gate.buttons(panel, btns, false)
	var removes := btns.filter(func(b): return (b as Button).text == "Remove")
	ok(removes.size() == 2, "§7: a Remove a modifier")
	(removes[0] as Button).pressed.emit()
	await process_frame
	ok(_kinds_of(_run.fight_mods) == [String(FightMods.DEBUG_SAMPLES[0]["mod"])], "§7: Remove lifts that one")
	panel.queue_free()
	await process_frame
	# The map's node hover.
	_new_run()
	var at := _upcoming("fight", 3)
	if not at.is_empty():
		_run.fight_mods.append({"uid": 7, "mod": "malice_start", "amount": 0.5, "scope": "node", "types": [],
			"zone": _run.zone_idx, "slot": int(at["slot"]), "node": int(at["node"]), "node_type": "fight", "target": ""})
		var map: Node = load("res://scripts/map_screen.gd").new()
		var note: String = map._fm_node_note(int(at["slot"]), int(at["node"]))
		ok(note.contains("This fight carries") and note.contains("The warband's Malice starts at 50%"),
			"§7: the node's hover names what it carries")
		ok(map._fm_node_note(int(at["slot"]), (int(at["node"]) + 1) % 9) == "" or (_run.map[int(at["slot"])] as Array).size() == 1,
			"§7: another node's hover names nothing")
		map.free()
	else:
		ok(false, "§7: no fight node within three columns (the fixture needs one)")


# ── §8 the player's files ────────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 the player's files")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		ok(had == now and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1]), "§8: %s is as this gate found it" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
