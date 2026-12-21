# THE DUEL AT THE CAIRN (feat/event-duel): Event 2 of the event designs — the Forest of Old's duel against one of three
# fixed champion ghosts, revealed before a hero is sent, and the three Essences a win keeps for the run.
#
# What this gate asserts, section by section (`scripts/minigames.gd` has the duel's glue and the Essences' grant,
# `scripts/battle_cast.gd` `_essence_roll` the three battle doors):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE DATA IS THE DESIGN'S: an authored event locked to the Forest of Old, a duel with a champion drawn from the
#       three, a walk-away; each champion's Essence at 5%, of the design's kind, in the design's words.
#   §2  THE ZONE: drawn in the Forest of Old, refused in the other three zones.
#   §3  THE GRANT: a win gives the duelling hero that champion's Essence and says so; a loss gives none and leaves a wound;
#       a walk-away changes nothing; the same Essence won twice is held once; two different ones are both held.
#   §4  THE BATTLE: the spawn copies a hero's Essences onto the unit; each door fires at a chance of 1 and not at 0 —
#       an enemy blow negated whole, a physical attack (the basic one included) made twice, a magic ability (not the
#       basic attack) used twice — and no door fires for the wrong kind; a hero without an Essence draws no die.
#   §5  THE RATE: at the event's 5%, 40000 rolls land inside four standard deviations of 2000.
#   §6  THE SCREEN through the debug door: the event opens on its page, the pick names the Essence's figure, the
#       solver's line wins, the win page follows and the hero holds the Essence; the hero card's hover names it.
#   §7  THE SAVE: a hero's Essences come back from the save.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert: how the duel reads to a player, and whether 5% is right (the designer's figure).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const Duel := preload("res://scripts/duel.gd")
const MiniGames := preload("res://scripts/minigames.gd")
const DUEL_SCREEN_PATH := "res://scripts/duel_screen.gd"
const EV := "duel_at_the_cairn"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const BARE := ["warden", "pyromancer", "occultist", "sharpshooter"]
const SCRATCH_PROFILE := "user://event_duel_profile.json"
const SCRATCH_RELICS := "user://event_duel_relics.json"
# The design's three Essences, as the event must carry them.
const DESIGN := {
	"oakbound_knight": ["negate_attack", "5% chance to negate an attack"],
	"bloodied_worgen": ["physical_twice", "5% chance for a physical attack to strike twice"],
	"astral_sage": ["magic_twice", "5% chance to duplicate any magic ability"],
}

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_event_duel — the Duel at the Cairn and its three Essences")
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
	_s2_zone()
	_s3_grant()
	await _s4_battle()
	await _s6_screen()
	_s7_save()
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
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(ENG4[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.slot_idx = 4
	_run.node_idx = 0


# The duel effect the event's first choice carries.
func _duel_fx() -> Dictionary:
	for ch in Events.config(EV).get("choices", []):
		for fx in (ch as Dictionary).get("effects", []):
			if String((fx as Dictionary).get("effect", "")) == "duel":
				return fx
	return {}


func _essence(champion: String, chance: float) -> Dictionary:
	var e: Dictionary = (_duel_fx().get("essences", {}) as Dictionary).get(champion, {}).duplicate(true)
	e["champion"] = champion
	e["chance"] = chance
	return e


func _hero(scene: Node, key: String) -> BattleUnit:
	for h in scene.get("heroes"):
		if String((h as BattleUnit).hero_key) == key and not (h as BattleUnit).is_companion:
			return h
	return null


func _log_text(scene: Node) -> String:
	return (scene.get("history") as RichTextLabel).get_parsed_text()


func _press(scene: Node, method: String, prefix: String) -> bool:
	for b in Gate.bound_buttons(scene, method):
		var said := (b as Button).text if (b as Button).text != "" else String((b as Button).get_meta("words", ""))
		if said.begins_with(prefix) and not (b as Button).disabled:
			(b as Button).pressed.emit()
			return true
	return false


func _duel_screen(scene: Node) -> Control:
	for c in scene.get_children():
		if c.get_script() == load(DUEL_SCREEN_PATH) and not c.is_queued_for_deletion():
			return c
	return null


func _labels_text(n: Node) -> String:
	var out := PackedStringArray()
	var stack: Array = [n]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd is Label:
			out.append((nd as Label).text)
		stack.append_array(nd.get_children())
	return "\n".join(out)


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the data is the design's")
	var cfg := Events.config(EV)
	ok(Events.ids().has(EV) and not Events.is_test(EV), "§1: the duel is not an authored event")
	ok(cfg.get("requires", {}).get("zone", []) == ["forest"], "§1: the duel is not locked to the Forest of Old: %s" % [cfg.get("requires")])
	var fx := _duel_fx()
	ok(String(fx.get("champion", "")) == "random", "§1: the duel does not draw its champion (%s)" % fx.get("champion"))
	ok(String(fx.get("win_step", "")) != "" and String(fx.get("lose_step", "")) != ""
		and (cfg.get("steps", {}) as Dictionary).has(String(fx.get("win_step", "")))
		and (cfg.get("steps", {}) as Dictionary).has(String(fx.get("lose_step", ""))),
		"§1: the duel's win and loss pages are not the event's")
	var walk := false
	for ch in cfg.get("choices", []):
		walk = walk or ((ch as Dictionary).get("effects", []) as Array).is_empty()
	ok(walk, "§1: the event has no walk-away that costs nothing")
	var ess: Dictionary = fx.get("essences", {})
	ok(ess.size() == 3 and Duel.champion_ids().size() == 3, "§1: %d Essences for %d champions" % [ess.size(), Duel.champion_ids().size()])
	for cid in DESIGN:
		var e: Dictionary = ess.get(cid, {})
		ok(not Duel.champion(cid).is_empty(), "§1: %s is no champion of data/duel.json" % cid)
		ok(String(e.get("kind", "")) == String(DESIGN[cid][0]) and is_equal_approx(float(e.get("chance", 0.0)), 0.05),
			"§1: %s's Essence is %s at %s — want %s at 0.05" % [cid, e.get("kind"), e.get("chance"), DESIGN[cid][0]])
		ok(MiniGames.essence_effect_words(e) == String(DESIGN[cid][1]),
			"§1: %s's Essence reads '%s' — want '%s'" % [cid, MiniGames.essence_effect_words(e), DESIGN[cid][1]])
		ok(String(e.get("name", "")).begins_with("Essence of ") and String(e.get("name", "")).ends_with(
			String(Duel.champion(cid).get("name", "")).trim_prefix("The ")),
			"§1: %s's Essence is named '%s'" % [cid, e.get("name")])


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_zone() -> void:
	print("\n§2 — the Forest of Old only")
	_new_run()
	for z in _run.ZONE_ORDER:
		_run.zone_draw = [String(z), String(z), String(z)]
		_run.zone_idx = 0
		var held := Events._eligible(_run, []).has(EV)
		ok(held == (String(z) == "forest"), "§2: the duel is %s in %s" % ["drawn" if held else "not drawn", z])
	_run.zone_draw = []


# ── §3 ───────────────────────────────────────────────────────────────────────

func _finish(champion: String, outcome: String, hero: int, hp := -1.0) -> Dictionary:
	_run.pending_event = EV
	_run.event_state = {}
	var fx := _duel_fx().duplicate(true)
	fx["champion"] = champion
	MiniGames.duel_open(_run, fx)
	var res := {"outcome": outcome, "hero": hero}
	if hp >= 0.0:
		res["hp"] = hp
	return MiniGames.duel_finish(_run, EV, res)


func _held(m: Dictionary) -> Array:
	return (m.get("essences", []) as Array).map(func(e): return String((e as Dictionary).get("champion", "")))


func _s3_grant() -> void:
	print("\n§3 — the grant")
	_new_run()
	var m: Dictionary = _run.party[1]
	var out := _finish("oakbound_knight", "won", 1, float(m["max_hp"]))
	ok(_held(m) == ["oakbound_knight"] and _held(_run.party[0]).is_empty(),
		"§3: a win did not give the duelling hero alone the Knight's Essence (%s)" % [_held(m)])
	ok(String(out["next"]) == "won" and "\n".join(out["lines"]).contains("Essence of the Oakbound Knight (5% chance to negate an attack)"),
		"§3: the win does not say the Essence (%s)" % ["\n".join(out["lines"])])
	out = _finish("oakbound_knight", "won", 1, float(m["max_hp"]))
	ok(_held(m) == ["oakbound_knight"] and "\n".join(out["lines"]).contains("already hold"),
		"§3: the same Essence won twice is not held once (%s)" % [_held(m)])
	_finish("astral_sage", "won", 1, float(m["max_hp"]))
	ok(_held(m) == ["oakbound_knight", "astral_sage"], "§3: a second champion's Essence is not held beside the first (%s)" % [_held(m)])
	var w: Dictionary = _run.party[2]
	var wounds: int = _run.wounds_of(w).size()
	out = _finish("bloodied_worgen", "lost", 2)
	ok(_held(w).is_empty() and int(w["hp"]) == 1 and _run.wounds_of(w).size() == wounds + 1 and String(out["next"]) == "lost",
		"§3: a loss gave an Essence or left no wound (%s, hp %d)" % [_held(w), int(w["hp"])])
	var before: Array = _run.party.map(func(x): return [int(x["hp"]), _held(x)])
	out = _finish("bloodied_worgen", "declined", -1)
	ok(_run.party.map(func(x): return [int(x["hp"]), _held(x)]) == before and String(out["next"]) == "declined",
		"§3: a walk-away changed a hero or missed the decline page")
	# The duel demo gives no Essence: its duel carries none.
	_run.pending_event = "test_duel_demo"
	_run.event_state = {}
	MiniGames.duel_open(_run, {"effect": "duel", "champion": "astral_sage"})
	MiniGames.duel_finish(_run, "test_duel_demo", {"outcome": "won", "hero": 3, "hp": 10.0})
	ok(_held(_run.party[3]).is_empty(), "§3: a duel with no Essences gave one")
	_run.pending_event = ""
	_run.event_state = {}


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_battle() -> void:
	print("\n§4 — the battle's three doors")
	var all1 := [_essence("oakbound_knight", 1.0), _essence("bloodied_worgen", 1.0), _essence("astral_sage", 1.0)]
	var s: Node = await Gate.spawn(self, BARE, {"deterministic": true, "party": {
		"0": {"essences": all1}, "1": {"essences": all1}, "2": {"essences": [_essence("oakbound_knight", 0.0)]}}})
	Engine.time_scale = 100.0
	var war := _hero(s, "warrior")
	var mage := _hero(s, "mage")
	var cler := _hero(s, "cleric")
	var hunt := _hero(s, "hunter")
	ok(war.essences.size() == 3 and mage.essences.size() == 3 and cler.essences.size() == 1 and hunt.essences.is_empty(),
		"§4: the spawn did not copy each hero's Essences (%d, %d, %d, %d)" % [war.essences.size(), mage.essences.size(),
		cler.essences.size(), hunt.essences.size()])
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return not (e as BattleUnit).dead)
	var f: BattleUnit = foes[0]
	f.max_hp = 999999
	f.hp = 999999
	# Negate: the foe's blow on the Mage (chance 1) lands for nothing; on the Cleric (chance 0) and the Hunter (none) it lands.
	var hit := {}
	for h in [mage, cler, hunt]:
		(s.get("history") as RichTextLabel).clear()
		h.hp = h.max_hp
		await s._resolve(f, f.abilities[0], h, "good")
		hit[h.hero_key] = h.max_hp - h.hp
		h.hp = h.max_hp
	var said := _log_text(s)
	ok(int(hit["mage"]) == 0 and int(hit["cleric"]) > 0 and int(hit["hunter"]) > 0,
		"§4: negate — the Mage took %d (want 0), the Cleric %d and the Hunter %d (want more)" % [hit["mage"], hit["cleric"], hit["hunter"]])
	(s.get("history") as RichTextLabel).clear()
	mage.hp = mage.max_hp
	await s._resolve(f, f.abilities[0], mage, "good")
	ok(_log_text(s).contains("Essence of the Oakbound Knight negates"), "§4: a negated blow is not said in the log")
	# Physical twice: the Warrior's basic attack, with the Essence at 1 and with none.
	var basic: Ability = war.abilities[0]
	ok(basic.dmg_type == "physical" and basic.damage > 0, "§4: the Warrior's basic attack is not a physical attack")
	var dealt := {}
	for armed in [true, false]:
		war.essences = all1.duplicate(true) if armed else []
		(s.get("history") as RichTextLabel).clear()
		f.hp = f.max_hp
		seed(77)
		await s._resolve(war, basic, f, "good")
		dealt[armed] = f.max_hp - f.hp
		said = _log_text(s)
		ok(said.contains("Essence of the Bloodied Worgen: %s strikes twice" % basic.display_name) == armed,
			"§4: physical twice — the basic attack %s twice with the Essence %s" % ["struck" if not armed else "did not strike",
			"off" if not armed else "on"])
		ok(not said.contains("is cast again"), "§4: a physical attack rolled the Sage's Essence")
	print("    physical: %d dealt with the Essence, %d without (the same dice)" % [dealt[true], dealt[false]])
	ok(int(dealt[true]) > int(dealt[false]) and int(dealt[false]) > 0,
		"§4: physical twice — %d dealt with the Essence against %d without, on the same dice" % [dealt[true], dealt[false]])
	# Magic twice: a Mage ability whose school is not physical is used again; the basic attack is not.
	var spell: Ability = null
	for ab in mage.abilities.slice(1):
		if (ab as Ability).dmg_type != "physical" and (ab as Ability).target == Ability.Target.ENEMY and (ab as Ability).damage > 0 \
				and not (ab as Ability).aoe and (ab as Ability).special == "":
			spell = ab
			break
	ok(spell != null, "§4: the Mage holds no plain magic ability to cast")
	if spell != null:
		for armed in [true, false]:
			mage.essences = all1.duplicate(true) if armed else []
			mage.resource = mage.max_resource
			(s.get("history") as RichTextLabel).clear()
			f.hp = f.max_hp
			seed(78)
			await s._resolve(mage, spell, f, "good")
			dealt[armed] = f.max_hp - f.hp
			said = _log_text(s)
			ok(said.contains("Essence of the Astral Sage: %s is cast again" % spell.display_name) == armed,
				"§4: magic twice — %s %s again with the Essence %s" % [spell.display_name, "was cast" if not armed else "was not cast",
				"off" if not armed else "on"])
			ok(not said.contains("strikes twice"), "§4: a magic ability rolled the Worgen's Essence")
		print("    magic (%s): %d dealt with the Essence, %d without (the same dice)" % [spell.display_name, dealt[true], dealt[false]])
		ok(int(dealt[true]) > int(dealt[false]) and int(dealt[false]) > 0,
			"§4: magic twice — %d dealt with the Essence against %d without" % [dealt[true], dealt[false]])
		ok(mage.resource == mage.max_resource - spell.cost or spell.cost == 0,
			"§4: the copy charged a second price (%d of %d left, the cast costs %d)" % [mage.resource, mage.max_resource, spell.cost])
	var mbasic: Ability = mage.abilities[0]
	mage.essences = all1.duplicate(true)
	(s.get("history") as RichTextLabel).clear()
	f.hp = f.max_hp
	await s._resolve(mage, mbasic, f, "good")
	said = _log_text(s)
	ok(mbasic.dmg_type != "physical" and not said.contains("is cast again") and not said.contains("strikes twice"),
		"§4: the Mage's basic attack (%s, %s) was made again — it is no ability, and not physical" % [mbasic.display_name, mbasic.dmg_type])
	# A magic heal on an ally is duplicated too: the Cleric's Heal with the Sage's Essence.
	var heal: Ability = null
	for ab in cler.abilities:
		if (ab as Ability).display_name == "Heal":
			heal = ab
	ok(heal != null, "§4: the Cleric holds no Heal")
	if heal != null:
		cler.essences = [_essence("astral_sage", 1.0)]
		cler.resource = cler.max_resource
		war.hp = 1
		(s.get("history") as RichTextLabel).clear()
		await s._resolve(cler, heal, war, "good")
		ok(_log_text(s).contains("Essence of the Astral Sage: Heal is cast again"), "§4: the Cleric's Heal was not cast again")
		war.hp = war.max_hp
	# No die for a hero without an Essence: the dice after the door are the dice before it.
	seed(4242)
	var want := randf()
	seed(4242)
	var rolled: bool = s._essence_roll(hunt, "negate_attack")
	ok(not rolled and is_equal_approx(randf(), want), "§4: a hero with no Essence drew a die at the door")
	_rate(s, hunt)
	s.queue_free()
	Engine.time_scale = 1.0
	await process_frame


# ── §5 ───────────────────────────────────────────────────────────────────────

func _rate(s: Node, u: BattleUnit) -> void:
	print("\n§5 — the rate is the event's")
	for cid in DESIGN:
		var e: Dictionary = (_duel_fx().get("essences", {}) as Dictionary).get(cid, {})
		u.essences = [e]
		var n := 0
		seed(9001)
		for _i in 40000:
			if s._essence_roll(u, String(e.get("kind", ""))):
				n += 1
		print("    %s: %d of 40000 (%.2f%%)" % [cid, n, n / 400.0])
		ok(absi(n - 2000) <= 4 * 44, "§5: %s's Essence fired %d times in 40000 — want about 2000" % [cid, n])
	u.essences = []


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_screen() -> void:
	print("\n§6 — the screen, through the debug door")
	_new_run()
	_run.pending_event = ""
	_run.event_state = {}
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	var map := current_scene
	ok(map.get("DUEL_EVENT") == EV and String(map._debug_action_name(46)).ends_with("The Duel at the Cairn"),
		"§6: the debug item does not name the duel")
	_run.debug_used = false
	map._on_burger(46)
	await Gate.frames(self, 4)
	var s := current_scene
	ok(String(_run.pending_event) == EV and Gate.scene_name(self) == "Event", "§6: the debug item does not start the duel")
	ok(_press(s, "_choose", "Approach the cairn"), "§6: Approach the cairn did not press")
	await Gate.frames(self, 3)
	s = current_scene
	var ds := _duel_screen(s)
	ok(ds != null and ds.stage == "pick", "§6: the duel screen did not open on the pick")
	if ds == null:
		return
	var cid := String(ds.champ_id)
	ok(DESIGN.has(cid), "§6: the champion drawn (%s) is not one of the three" % cid)
	ok(_labels_text(ds).contains(String(DESIGN.get(cid, ["", "?"])[1])), "§6: the pick does not name the Essence's figure")
	var m: Dictionary = _run.party[0]
	m["hp"] = int(m["max_hp"])
	(Gate.bound_buttons(ds, "_pick")[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	var c := Duel.champion(cid)
	for mv in Duel.cheapest_win(c, ds.state)["line"]:
		ds.choose(String(mv))
	await Gate.frames(self, 2)
	ok(ds.stage == "end" and String(ds.state["over"]) == "won", "§6: the solver's line did not win")
	_press(ds, "_continue", "Continue")
	await Gate.frames(self, 3)
	ok(String(_run.event_state.get("step", "")) == "won" and _held(m) == [cid],
		"§6: the win did not reach the win page with the Essence held (step %s, %s)" % [_run.event_state.get("step", ""), _held(m)])
	_run.pending_event = ""
	_run.event_state = {}
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	var tip := false
	var stack: Array = [current_scene]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd is Button and (nd as Button).tooltip_text.contains(String((_duel_fx()["essences"] as Dictionary)[cid]["name"]) + ": " +
				String(DESIGN[cid][1])):
			tip = true
		stack.append_array(nd.get_children())
	ok(tip, "§6: the hero card's hover does not name the Essence")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_save() -> void:
	print("\n§7 — the save")
	_new_run()
	_run.party[2]["essences"] = [_essence("bloodied_worgen", 0.05)]
	_run.save_run()
	_run.party[2]["essences"] = []
	ok(_run.load_run(), "§7: the run did not load")
	var held: Array = _run.party[2].get("essences", [])
	ok(held.size() == 1 and String(held[0].get("kind", "")) == "physical_twice" and is_equal_approx(float(held[0].get("chance", 0)), 0.05),
		"§7: the Essence did not come back from the save (%s)" % [held])
	_run.active = false


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§8: %s is not as this gate found it" % p)
