# RIDGE WATCH (feat/event-ridge-watch): Event 3 of the event designs — the party scouts the elite fight nearest ahead on its
# path and either sabotages it (an easier fight, paid in Decay) or raids its camp (its spoils now, a harder fight that pays
# nothing); everything it does to that fight is a fight modifier laid on the elite's node.
#
# What this gate asserts, section by section (`scripts/ridge_watch.gd`'s header is the scout's reference):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE DATA IS THE DESIGN'S: an unlocked tradeoff that needs an elite ahead; the five sabotages with their Decay (3, 3,
#       3, 6, 3) and their modifiers on the elite's node; the third spotted (Malice 25%); at most three; the Raid's spoils
#       and its three modifiers (no spoils, Malice 25%, the elite at the front).
#   §2  WHERE IT APPEARS: with an elite ahead the event can be drawn; with none ahead it greys with its sentence and the draw
#       never deals it.
#   §3  THE SCOUT: the event's opening pins the nearest elite's opening on its node — every body and hero in the order, the
#       Tracker first, a first move for each body from its own blows — once; the watch names the elite, the moves, the order.
#   §4  THE SABOTAGES, through the screen's doors: each lays its modifier on the elite's node and adds its Decay; one taken
#       greys as done; a third lays the spotted Malice; a fourth greys; Thin the escort offers one choice per escort kind and
#       keeps the chosen kind away; Back to the ridge only before the first sabotage; Leave lays nothing.
#   §5  THE RAID: the elite purse, an item, a draft for every hero (the elite's door) and a rune pick, all now; the three
#       modifiers on the elite's node. THE HUNT (the designer's ruling on PR #22): the raided camp is marked; the next step,
#       onto any other node, makes that node the elite fight (its warband, its pin, the three modifiers, which the fight
#       there reads) and the camp an ordinary fight with a warband of its own; a step onto the camp itself changes nothing.
#   §6  IN THE FIGHT: on the scouted node the opening order is the pinned one; a body declares its pinned move when it can
#       pay for it and keeps its own when it cannot; the chosen escort kind stays away and the elite stays; the Raid's fight
#       opens with Malice 25% full, the elite in front, and pays no purse and no elite spoils; a control fight on the same
#       node with no Raid pays the purse; a summoned elite reads no pin.
#   §7  THE SCREEN: the debug door is in the map's Test a node menu; the event opens on the ridge with the watch drawn in its
#       own column, and every panel and button of each page lies inside the 1536 x 864 frame (1920 x 1080 at 1.25).
#   §8  THE BOT plays it to the end inside its page bound, and lays at most three sabotages.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert: how the event reads to a player, and whether the design's figures are right (they are the designer's).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const RidgeWatch := preload("res://scripts/ridge_watch.gd")
const EV := "ridge_watch"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const NO_SPECS := ["", "", "", ""]
const PLAIN := ["bloodrage", "overburn", "mercy", "pack"]
const WARBAND := ["chief", "raider", "raider", "archer"]
const SCRATCH_PROFILE := "user://ridge_watch_profile.json"
const SCRATCH_RELICS := "user://ridge_watch_relics.json"
const SABOTAGES := {"cut_sleep": 3, "foul_opening": 3, "war_horn": 3, "thin_escort": 6, "ambush": 3}

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_ridge_watch — Ridge Watch, the elite scouted ahead")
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
	_s1_data()
	_s2_appears()
	_s3_scout()
	_s4_sabotage()
	_s5_raid()
	await _s6_fight()
	await _s7_screen()
	_s8_bot()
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


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(PLAIN[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.gold = 500
	_run.pending_event = EV
	_run.event_state = {}


# The nearest elite ahead of the run's start, its warband set to WARBAND; {slot, node} or {}.
func _set_warband(run: Node) -> Dictionary:
	var at := RidgeWatch.elite_ahead(run)
	if not at.is_empty():
		run.map[int(at["slot"])][int(at["node"])]["enemies"] = WARBAND.duplicate()
		run.map[int(at["slot"])][int(at["node"])].erase("scout")
	return at


func _node_at(at: Dictionary) -> Dictionary:
	return _run.map[int(at["slot"])][int(at["node"])]


func _page(step: String) -> Dictionary:
	return Events.step_cfg(EV, step)


# A page's choice by the start of its label as authored.
func _choice(step: String, starts: String) -> Dictionary:
	for c in Events.page_choices(_run, _page(step)):
		if String((c as Dictionary).get("label", "")).begins_with(starts):
			return c
	return {}


# A choice taken as the screen takes it: revealed, priced, greyed or applied, and the page turned. "" when taken, else why not.
func _take(choice: Dictionary) -> String:
	var now: Dictionary = Events.choice_now(_run, Events.reveal_choice(_run, choice))
	var why := Events.failed_reason(_run, now.get("requires", {}))
	if why != "":
		return why
	for fx in now.get("effects", []):
		Events.apply(_run, fx)
	var st := Events.session(_run, EV)
	st["step"] = Events.next_step(_run, EV, choice)
	return ""


func _mods_on(at: Dictionary) -> Array:
	return FightMods.on_node(_run, int(at["slot"]), int(at["node"]))


func _mod_kinds(at: Dictionary) -> Array:
	return _mods_on(at).map(func(m): return String(m["mod"]))


func _effects_of(c: Dictionary) -> Array:
	return (c.get("effects", []) as Array).map(func(fx): return String(fx.get("effect", "")) + ":" + String(fx.get("mod", "")))


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the data is the design's")
	var cfg := Events.config(EV)
	ok(Events.ids().has(EV) and not Events.is_test(EV) and String(cfg.get("kind", "")) == "tradeoff",
		"§1: Ridge Watch is not an authored tradeoff event")
	ok((cfg.get("requires", {}) as Dictionary).get("node_ahead", {}).get("type", "") == "elite" and not cfg["requires"].has("zone"),
		"§1: it is not unlocked-but-for-an-elite-ahead: %s" % [cfg.get("requires")])
	ok(bool(cfg.get("scout", false)) and String(cfg.get("start", "")) == "ridge", "§1: it does not scout as it opens, on the ridge")
	var sab: Array = _page("sabotage").get("choices", [])
	var seen := {}
	for c in sab + [_page("thin").get("for_each_escort", {})]:
		var effects: Array = (c as Dictionary).get("effects", [])
		var key := ""
		var decay := 0
		var laid: Dictionary = {}
		for fx in effects:
			if String(fx.get("effect", "")) == "counter" and String(fx.get("name", "")) != "sabotages":
				key = String(fx["name"])
			if String(fx.get("effect", "")) == "decay":
				decay = int(fx["amount"])
			if String(fx.get("effect", "")) == "fight_mod":
				laid = fx
		if key == "":
			continue
		seen[key] = true
		ok(decay == int(SABOTAGES.get(key, -1)), "§1: %s costs %d Decay, not the design's %d" % [key, decay, int(SABOTAGES.get(key, -1))])
		ok(String(laid.get("scope", "")) == "node" and String(laid.get("node_type", "")) == "elite"
			and int(laid.get("within", 0)) == RidgeWatch.WITHIN, "§1: %s is not laid on the elite ahead: %s" % [key, laid])
		var spotted: Array = ((c as Dictionary).get("effects_if", [{}])[0] as Dictionary).get("value", [])
		ok(spotted.size() == effects.size() + 1 and String(spotted.back().get("mod", "")) == "malice_start"
			and is_equal_approx(float(spotted.back().get("amount", 0)), 0.25)
			and int(c["effects_if"][0]["requires"]["counter_min"]["sabotages"]) == 2,
			"§1: %s as the third does not get the party spotted (Malice 25%%)" % key)
		ok(int(c.get("requires", {}).get("counter_max", {}).get("sabotages", -1)) == 2,
			"§1: %s can be laid past the third" % key)
		match key:
			"cut_sleep":
				ok(laid.get("mod") == "turn_order" and laid.get("target") == "enemy:chief" and laid.get("place") == "back",
					"§1: Cut their sleep does not put the elite at the back: %s" % [laid])
			"foul_opening":
				ok(laid.get("mod") == "cancel_intent" and laid.get("target") == "enemy:chief",
					"§1: Foul their opening does not cancel the elite's first intent: %s" % [laid])
			"war_horn":
				ok(laid.get("mod") == "spend_lock" and laid.get("target") == "enemy:chief" and int(laid.get("turns", 0)) == 3,
					"§1: Steal the war-horn does not hold the elite's Malice spend for 3 turns: %s" % [laid])
			"thin_escort":
				ok(laid.get("mod") == "remove_escort" and laid.get("target") == "enemy:kind:{escort_kind}" and int(laid.get("count", 0)) == 1,
					"§1: Thin the escort does not keep the chosen escort away: %s" % [laid])
			"ambush":
				ok(laid.get("mod") == "hidden_hero", "§1: Lay an ambush does not hide a hero: %s" % [laid])
	ok(seen.size() == 5, "§1: %d sabotages, not five: %s" % [seen.size(), seen.keys()])
	ok(int(Events.config(EV)["counters"]["sabotages"]["max"]) == 3, "§1: the sabotage count is not held at three")
	var raid := _choice("ridge", "Raid the camp")
	var r: Array = raid.get("effects", [])
	var got := {}
	for fx in r:
		got[String(fx.get("effect", "")) + ":" + String(fx.get("mod", ""))] = fx
	ok(String(got.get("gold:", {}).get("purse", "")) == "elite", "§1: the Raid does not pay the elite's purse")
	ok(got.has("random_item:") and String(got["random_item:"].get("relic_extra", "")) == "loot_extra",
		"§1: the Raid does not pay the elite's item (and the Lantern's)")
	ok(String(got.get("ability_draft:", {}).get("target", "")) == "party" and String(got["ability_draft:"].get("source", "")) == "elite",
		"§1: the Raid does not draft every hero at the elite's door")
	ok(got.has("rune_pick:"), "§1: the Raid does not pay the elite's rune cache")
	ok(got.has("fight_mod:no_reward") and is_equal_approx(float(got.get("fight_mod:malice_start", {}).get("amount", 0)), 0.25)
		and got.get("fight_mod:turn_order", {}).get("place") == "front" and got.get("fight_mod:turn_order", {}).get("target") == "enemy:chief",
		"§1: the Raid's fight is not the design's (no spoils, Malice 25%%, the elite at the front): %s" % [got.keys()])
	var leave := _choice("ridge", "Leave")
	ok(not leave.is_empty() and (leave.get("effects", []) as Array).is_empty() and String(leave.get("next", "")) == "",
		"§1: Leave is not a walk-away that changes nothing")
	ok(Events.VERBS.has("fight_mod") and FightMods.KINDS.has("no_reward"), "§1: the no-spoils modifier is not a kind")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_appears() -> void:
	print("\n§2 — where it appears")
	_new_run()
	var req: Dictionary = Events.config(EV).get("requires", {})
	ok(not RidgeWatch.elite_ahead(_run).is_empty() and Events.failed_reason(_run, req) == "",
		"§2: with an elite ahead the event is closed: %s" % Events.failed_reason(_run, req))
	ok(Events._eligible(_run, []).has(EV), "§2: with an elite ahead the draw cannot deal it")
	for col in _run.map:
		for node in col:
			if String(node.get("type", "")) == "elite":
				node["type"] = "fight"
	var why := Events.failed_reason(_run, req)
	ok(why == "Only when an elite fight lies ahead on the heroes' path.", "§2: with none ahead it says %s" % why)
	ok(not Events._eligible(_run, []).has(EV), "§2: with no elite ahead the draw can deal it")
	var dealt := false
	seed(303)
	for _i in 400:
		if Events.pick(_run) == EV:
			dealt = true
	ok(not dealt, "§2: 400 draws with no elite ahead dealt it")


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_scout() -> void:
	print("\n§3 — the scout")
	_new_run()
	var at := _set_warband(_run)
	ok(not at.is_empty(), "§3: no elite ahead to scout")
	if at.is_empty():
		return
	Events.session(_run, EV)
	var pin: Dictionary = _node_at(at).get("scout", {})
	var order: Array = pin.get("order", [])
	var want := ["h:0", "h:1", "h:2", "h:3"] + RidgeWatch.tokens(WARBAND)
	var sorted_order := order.duplicate()
	sorted_order.sort()
	want.sort()
	ok(sorted_order == want, "§3: the pinned order is not every hero and body once: %s" % [order])
	ok(not order.is_empty() and String(order[0]) == "h:3", "§3: the Tracker does not open the pinned order: %s" % [order])
	var moves_ok := true
	var intents: Dictionary = pin.get("intents", {})
	for j in WARBAND.size():
		var tok: String = RidgeWatch.tokens(WARBAND)[j]
		var names: Array = (Enemies._load()[WARBAND[j]]["abilities"] as Array).map(func(a): return String(a.get("display_name", "")))
		moves_ok = moves_ok and names.has(String(intents.get(tok, "")))
	ok(moves_ok and intents.size() == WARBAND.size(), "§3: a body's first move is not one of its own: %s" % [intents])
	ok(String(intents.get("e:chief#1", "")) == "Strike", "§3: the chief opens with %s, not its one blow it can pay for" % intents.get("e:chief#1"))
	var again := RidgeWatch.scout(_run)
	ok(again == pin, "§3: a second look re-rolled the pin")
	_run.event_state = {}
	Events.session(_run, EV)
	ok(_node_at(at).get("scout", {}) == pin, "§3: the event opened again re-rolled the pin")
	var lines := RidgeWatch.watch_lines(_run)
	var text := "\n".join(lines)
	ok(text.contains("Orc Chief (the elite) — opens with Strike") and text.contains("Turn order: ")
		and lines.size() == WARBAND.size() + 2, "§3: the watch does not name the elite, its move and the order:\n%s" % text)
	print("    " + text.replace("\n", "\n    "))


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_sabotage() -> void:
	print("\n§4 — the sabotages")
	_new_run()
	var at := _set_warband(_run)
	if at.is_empty():
		ok(false, "§4: no elite ahead")
		return
	Events.session(_run, EV)
	ok(_take(_choice("ridge", "Sabotage the camp")) == "" and String(Events.session(_run, EV)["step"]) == "sabotage",
		"§4: Sabotage does not open the sabotage page")
	ok(not _choice("sabotage", "Back to the ridge").is_empty()
		and Events.failed_reason(_run, _choice("sabotage", "Back to the ridge")["requires"]) == "",
		"§4: Back to the ridge is not open before the first sabotage")
	var d0 := int(_run.decay)
	ok(_take(_choice("sabotage", "Cut their sleep")) == "", "§4: Cut their sleep is closed")
	ok(int(_run.decay) == d0 + 3 and _mod_kinds(at) == ["turn_order"], "§4: Cut their sleep laid %s, Decay %d -> %d" % [_mod_kinds(at), d0, _run.decay])
	var m0: Dictionary = _mods_on(at)[0] if not _mods_on(at).is_empty() else {}
	ok(m0.get("target") == "enemy:chief" and m0.get("place") == "back" and String(m0.get("node_type", "")) == "elite",
		"§4: the order modifier is not the elite's, at the back, on the elite's node: %s" % [m0])
	var again := _take(_choice("sabotage", "Cut their sleep"))
	ok(again == "Done already.", "§4: Cut their sleep taken twice says %s" % again)
	ok(String(Events.reveal_choice(_run, _choice("sabotage", "Cut their sleep"))["label"]) == "Cut their sleep — done",
		"§4: a sabotage taken does not read as done")
	ok(Events.failed_reason(_run, _choice("sabotage", "Back to the ridge")["requires"]) != "",
		"§4: Back to the ridge is still open after a sabotage")
	ok(_take(_choice("sabotage", "Foul their opening")) == "" and _mod_kinds(at) == ["turn_order", "cancel_intent"],
		"§4: Foul their opening laid %s" % [_mod_kinds(at)])
	var warned := Events.reveal(_run, _page("sabotage"), "text")
	ok(warned.contains("A third is allowed, but it gets the heroes") and warned.contains("Malice 25% full"),
		"§4: with two laid the page does not say the third gets the party spotted: %s" % warned)
	ok(_take(_choice("sabotage", "Steal the war-horn")) == "" and _mod_kinds(at) == ["turn_order", "cancel_intent", "spend_lock", "malice_start"],
		"§4: the third laid %s" % [_mod_kinds(at)])
	var spotted: Dictionary = _mods_on(at).back()
	ok(is_equal_approx(float(spotted.get("amount", 0)), 0.25), "§4: spotted, the Malice opens at %s" % spotted.get("amount"))
	var horn: Dictionary = _mods_on(at)[2]
	ok(int(horn.get("turns", 0)) == 3 and horn.get("target") == "enemy:chief", "§4: the war-horn lock is %s" % [horn])
	ok(int(_run.decay) == d0 + 9, "§4: three sabotages cost %d Decay, not 9" % (int(_run.decay) - d0))
	var fourth := _take(_choice("sabotage", "Lay an ambush"))
	ok(fourth == "Three sabotages are all the night allows.", "§4: a fourth says %s" % fourth)
	ok(_take(_choice("sabotage", "Slip away")) == "" and String(Events.session(_run, EV)["step"]) == "",
		"§4: Slip away does not end the event")
	# Thin the escort: one choice per escort kind, the chosen kind kept away.
	_new_run()
	at = _set_warband(_run)
	Events.session(_run, EV)
	_take(_choice("ridge", "Sabotage the camp"))
	ok(_take(_choice("sabotage", "Thin the escort")) == "" and String(Events.session(_run, EV)["step"]) == "thin",
		"§4: Thin the escort does not open the pick")
	var picks := Events.page_choices(_run, _page("thin"))
	var labels: Array = picks.map(func(c): return String(c["label"]))
	ok(labels == ["Orc Raider (one of 2): stays away from the fight (+6 Decay)", "Orc Archer: stays away from the fight (+6 Decay)",
		"None of them — back to the camp"], "§4: the pick offers %s" % [labels])
	d0 = int(_run.decay)
	ok(_take(picks[1]) == "" and int(_run.decay) == d0 + 6 and String(Events.session(_run, EV)["step"]) == "sabotage",
		"§4: the Archer pick did not cost 6 Decay and return to the sabotages")
	var thin: Dictionary = _mods_on(at)[0] if not _mods_on(at).is_empty() else {}
	ok(thin.get("mod") == "remove_escort" and thin.get("target") == "enemy:kind:archer",
		"§4: the pick laid %s" % [thin])
	ok(FightMods.describe(thin) == "one Orc Archer stays away", "§4: the modifier says %s" % FightMods.describe(thin))
	ok(_take(_choice("sabotage", "Thin the escort")) == "Done already.", "§4: the escort can be thinned twice")
	# Leave lays nothing.
	_new_run()
	at = _set_warband(_run)
	Events.session(_run, EV)
	d0 = int(_run.decay)
	ok(_take(_choice("ridge", "Leave")) == "" and _mods_on(at).is_empty() and int(_run.decay) == d0,
		"§4: Leave laid %s" % [_mod_kinds(at)])


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_raid() -> void:
	print("\n§5 — the raid")
	_new_run()
	var at := _set_warband(_run)
	Events.session(_run, EV)
	var g0 := int(_run.gold)
	var items0 := 0
	for k in _run.items:
		items0 += int(_run.items[k])
	ok(_take(_choice("ridge", "Raid the camp")) == "", "§5: the Raid is closed")
	var paid := int(_run.gold) - g0
	ok(paid >= 80 and paid <= 100, "§5: the Raid paid %d gold, not the elite's 80-100" % paid)
	var items1 := 0
	for k in _run.items:
		items1 += int(_run.items[k])
	var pending: Array = _run.pending_item_offers  # an item with no slot waits here (MA: the seeded road deals one)
	ok(items1 == items0 + 1 or pending.size() == 1, "§5: the Raid paid no item (%d -> %d)" % [items0, items1])
	# feat/party-picks — the elite's spoils are one pick for the heroes (four cards) and one rune cache (four runes), each
	# a row of the heroes' picks, the draft at the elite's door.
	var drafts := _party_picks("draft")
	var elite_door := drafts.all(func(p): return String((p as Dictionary).get("source", "")) == "elite")
	ok(drafts.size() == 1 and elite_door, "§5: the Raid queued %d picks for the heroes (elite door %s)" % [drafts.size(), elite_door])
	ok(_party_picks("rune").size() == 1, "§5: the Raid owes %d rune caches, not the cache's one" % _party_picks("rune").size())
	ok(_mod_kinds(at) == ["no_reward", "malice_start", "turn_order"], "§5: the Raid laid %s" % [_mod_kinds(at)])
	var front: Dictionary = _mods_on(at)[2] if _mods_on(at).size() > 2 else {}
	ok(front.get("place") == "front" and front.get("target") == "enemy:chief", "§5: the elite is not put at the front: %s" % [front])
	_s5_hunt()


# THE HUNT: the raided elite comes for the heroes at their next step, whichever path they take.
func _s5_hunt() -> void:
	# A step onto another node: from the run's start, any node of the first column but the camp.
	_new_run()
	var at := _set_warband(_run)
	Events.session(_run, EV)
	_take(_choice("ridge", "Raid the camp"))
	var camp := _node_at(at)
	ok(bool(camp.get(RidgeWatch.HUNT_KEY, false)), "§5: the raided camp is not marked as hunting the heroes")
	var pinned: Dictionary = camp.get("scout", {})
	var step := -1
	for j in (_run.map[0] as Array).size():
		if not (int(at["slot"]) == 0 and j == int(at["node"])):
			step = j
			break
	ok(step >= 0, "§5: the first column holds no node but the camp, so the hunt went unchecked")
	if step < 0:
		return
	_run.advance(step)
	var here: Dictionary = _run.current_node()
	ok(String(here.get("type", "")) == "elite" and Array(here.get("enemies", [])) == WARBAND,
		"§5: the hunt did not meet the heroes at their next step: %s %s" % [here.get("type"), here.get("enemies")])
	var pin: Dictionary = here.get("scout", {})
	ok(not pinned.is_empty() and pin.get("order") == pinned.get("order") and int(pin.get("slot", -1)) == 0 \
		and int(pin.get("node", -1)) == step, "§5: the scout's pin did not travel with the hunt: %s" % [pin])
	ok(_mod_kinds({"slot": 0, "node": step}) == ["no_reward", "malice_start", "turn_order"] and _mod_kinds(at).is_empty(),
		"§5: the raid's terms did not travel with the hunt: here %s, the camp %s" % [_mod_kinds({"slot": 0, "node": step}), _mod_kinds(at)])
	_run.encounter = {"type": "elite", "enemies": WARBAND.duplicate(), "theme": "Warband"}
	ok(FightMods.for_fight(_run).map(func(m): return String(m["mod"])) == ["no_reward", "malice_start", "turn_order"] \
		and not RidgeWatch.pin_for_fight(_run).is_empty(), "§5: the fight at the next step does not read the raid's terms and pin")
	ok(String(camp.get("type", "")) == "fight" and not Array(camp.get("enemies", [])).is_empty() and not camp.has("scout") \
		and not camp.has(RidgeWatch.HUNT_KEY), "§5: the camp is not an ordinary fight once its elite left: %s" % [camp])
	print("    the raided elite met the heroes at column 1, node %d; its camp (column %d) holds an ordinary fight: %s" % [
		step + 1, int(at["slot"]) + 1, camp.get("enemies")])
	# A step onto the camp itself: nothing moves.
	_new_run()
	at = _set_warband(_run)
	Events.session(_run, EV)
	_take(_choice("ridge", "Raid the camp"))
	_run.slot_idx = int(at["slot"]) - 1
	_run.advance(int(at["node"]))
	camp = _node_at(at)
	ok(String(camp.get("type", "")) == "elite" and Array(camp.get("enemies", [])) == WARBAND \
		and not camp.has(RidgeWatch.HUNT_KEY) and _mod_kinds(at).size() == 3,
		"§5: a step onto the camp itself moved the hunt: %s, terms %s" % [camp, _mod_kinds(at)])


# ── §6 ───────────────────────────────────────────────────────────────────────

# A fight on the scouted node: the run made, the warband set, scouted from the start, `lay` modifiers laid on the elite's
# node, then the party stood on it, as the map stands it there.
func _fight(lay: Array, summoned := false) -> Node:
	var opts := {"before_spawn": func(run: Node):
		var at := _set_warband(run)
		RidgeWatch.scout(run)
		for fx in lay:
			var f: Dictionary = fx.duplicate()
			f.merge({"scope": "node", "node_type": "elite", "within": RidgeWatch.WITHIN})
			FightMods.add(run, f)
		run.slot_idx = int(at["slot"])
		run.node_idx = int(at["node"])
		run.encounter = {"type": "elite", "enemies": WARBAND.duplicate(), "theme": "Warband"}
		run.debug_summon = summoned}
	return await Gate.spawn(self, NO_SPECS, opts)


func _s6_fight() -> void:
	print("\n§6 — in the fight")
	var sc: Node = await _fight([])
	var pin := RidgeWatch.pin_for_fight(_run)
	ok(not pin.is_empty(), "§6: the fight on the scouted node reads no pin")
	var by_tok: Dictionary = sc._rw_tokens()
	var times: Array = []
	for tok in pin.get("order", []):
		if by_tok.has(tok):
			times.append(float(by_tok[tok].next_time))
	var ascending := times.size() == 8
	for i in range(1, times.size()):
		ascending = ascending and times[i] >= times[i - 1]
	ok(ascending, "§6: the opening is not in the pinned order: %s -> %s" % [pin.get("order"), times])
	# The pinned move: restored over another declaration; not forced when the body cannot pay for it.
	var chief: BattleUnit = by_tok.get("e:chief#1")
	if chief != null and not chief.intent.is_empty():
		var other: Ability = sc._find_ability(chief, "Rally")
		chief.intent["ability"] = other
		sc._rw_pin_intents()
		ok(String((chief.intent["ability"] as Ability).display_name) == "Strike", "§6: the chief does not declare its pinned Strike")
		_node_here()["scout"]["intents"]["e:chief#1"] = "Heavy Strike"
		sc._rw_pin_intents()
		ok(String((chief.intent["ability"] as Ability).display_name) == "Strike",
			"§6: a pinned move the chief cannot pay for was forced (resource %d)" % chief.resource)
	else:
		ok(false, "§6: the chief declared nothing to check")
	sc.queue_free()
	await process_frame
	# Thin the escort: the archer kept away, the elite fielded.
	sc = await _fight([{"mod": "remove_escort", "target": "enemy:kind:archer", "count": 1}])
	var kinds: Array = sc.enemies.map(func(e): return e.enemy_kind)
	ok(kinds.size() == 3 and not kinds.has("archer") and kinds.has("chief"), "§6: the warband fielded %s" % [kinds])
	sc.queue_free()
	await process_frame
	# The Raid's fight, and a control.
	var raid := [{"mod": "no_reward"}, {"mod": "malice_start", "amount": 0.25},
		{"mod": "turn_order", "target": "enemy:chief", "place": "front"}]
	sc = await _fight(raid)
	ok(int(sc.malice) == int(round(sc.MALICE_CAP * 0.25)), "§6: the Raid's fight opens with Malice %d, not 25%% of %d" % [sc.malice, sc.MALICE_CAP])
	var c2: BattleUnit = sc._rw_tokens().get("e:chief#1")
	var ahead := 0
	for u in sc.heroes + sc.enemies:
		if u != c2 and not u.dead and u.next_time < c2.next_time:
			ahead += 1
	ok(ahead <= 1, "§6: %d units open ahead of the raided elite (the Tracker alone may)" % ahead)
	var paid := await _win(sc)
	ok(paid[0] == 0 and paid[1] == 0, "§6: the raided fight paid %d gold and %d drafts" % paid)
	sc = await _fight([])
	paid = await _win(sc)
	ok(paid[0] >= 80 and paid[1] > 0, "§6: the control fight paid %d gold and %d drafts" % paid)
	sc = await _fight([], true)
	ok(RidgeWatch.pin_for_fight(_run).is_empty(), "§6: a summoned elite reads the pin")
	sc.queue_free()
	await process_frame


func _node_here() -> Dictionary:
	return _run.current_node()



# feat/party-picks — the heroes' picks of one kind ("draft" or "rune") queued on the run.
func _party_picks(kind: String) -> Array:
	return (_run.party_picks as Array).filter(func(p): return String((p as Dictionary).get("kind", "")) == kind)


# Drafts owed: the heroes' picks of cards, and any per-hero pick an older door still owes.
func _drafts_owed() -> int:
	var n := _party_picks("draft").size()
	for m in _run.party:
		n += int(m.get("draft_picks_owed", 0))
	return n


# Every enemy down and the end booked: [gold paid, drafts owed]. Frees the scene.
func _win(sc: Node) -> Array:
	var g0 := int(_run.gold)
	var d0 := _drafts_owed()
	for e in sc.enemies:
		e.hp = 0
		e.dead = true
	sc._check_end()
	for _i in 5:
		await process_frame
	var d1 := _drafts_owed()
	var out := [int(_run.gold) - g0, d1 - d0]
	sc.queue_free()
	await process_frame
	return out


# ── §7 ───────────────────────────────────────────────────────────────────────

func _inside(c: Control) -> bool:
	var r := c.get_global_rect()
	return r.position.x >= 0 and r.position.y >= 0 and r.end.x <= 1536.5 and r.end.y <= 864.5


func _s7_screen() -> void:
	print("\n§7 — the screen")
	var src := FileAccess.get_file_as_string("res://scripts/map_screen.gd")
	ok(src.contains("summon.add_item(\"Ridge Watch\", 41)") and src.contains("_summon_event(RIDGE_WATCH_EVENT)"),
		"§7: the map's Test a node menu has no Ridge Watch")
	_new_run()
	_set_warband(_run)
	for step in ["ridge", "sabotage", "thin"]:
		_run.event_state = {}
		Events.session(_run, EV)["step"] = step
		var scr: Node = load("res://scenes/event.tscn").instantiate()
		root.add_child(scr)
		for _i in 4:
			await process_frame
		var watch: Control = null
		var buttons: Array = []
		var panels: Array = []
		for n in scr.find_children("*", "Control", true, false):
			if n.has_meta("ridge_watch"):
				watch = n
			if n is Button:
				buttons.append(n)
			if n is PanelContainer:
				panels.append(n)
		ok(watch != null, "§7: the %s page draws no watch" % step)
		var all_in := true
		var worst := ""
		for c in panels + buttons:
			if not _inside(c) or (c is Button and (c as Button).get_global_rect().size.x > 1057):
				all_in = false
				worst = "%s %s %s" % [c.get_class(), c.get_global_rect(), (c as Button).text if c is Button else ""]
		ok(all_in, "§7: on the %s page something lies outside the frame: %s" % [step, worst])
		var overlap := false
		if watch != null:
			for p in panels:
				if p != watch and not p.is_ancestor_of(watch) and not watch.is_ancestor_of(p) and p.get_global_rect().intersects(watch.get_global_rect()):
					overlap = true
		ok(not overlap, "§7: on the %s page the watch overlaps the page" % step)
		print("    %s: %d buttons, watch %s" % [step, buttons.size(), watch.get_global_rect() if watch != null else "none"])
		scr.queue_free()
		await process_frame
	# The page as it stands with two sabotages laid: the spotted warning above the choices, everything inside the frame.
	_run.event_state = {}
	var st := Events.session(_run, EV)
	st["step"] = "sabotage"
	st["counters"]["sabotages"] = 2
	var scr2: Node = load("res://scenes/event.tscn").instantiate()
	root.add_child(scr2)
	for _i in 4:
		await process_frame
	var wide_ok := true
	for b in scr2.find_children("*", "Button", true, false):
		if not _inside(b) or (b as Button).get_global_rect().size.x > 1057:
			wide_ok = false
			print("    too wide: %s %s" % [(b as Button).text, (b as Button).get_global_rect()])
	ok(wide_ok, "§7: with two sabotages laid a button lies outside the page or the frame")
	scr2.queue_free()
	await process_frame


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_bot() -> void:
	print("\n§8 — the bot")
	_new_run()
	var at := _set_warband(_run)
	_run.sim_run = true
	var started: bool = RunSim._play_event(_run, EV)
	_run.sim_run = false
	ok(not started and _run.event_state.is_empty(), "§8: the bot did not play the event to its end")
	var n := 0
	for m in _mods_on(at):
		if String(m["mod"]) != "malice_start":
			n += 1
	ok(n >= 1 and n <= 3, "§8: the bot laid %d sabotages" % n)


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		ok(had == now and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1]), "§9: %s changed" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
