# BATCH KS — THE ICEWROUGHT TITAN IS BUILT TO ITS STRATEGY: THAW THE ENTOMBED (the designer's ruling at KS, JW §0's value).
#
# What this gate asserts, section by section (`docs/reports/KS.md` has the working):
#
#   §1  THE DATA: Glacier Fist lays a stack of Chilled and Entomb two, their other figures as they stood; the Titan's data
#       carries `cold_aim` and `entombs`, and no other kind does; no other move lays more than one stack; `Ability` declares
#       `status_stacks` (1 when absent) and the enemy loader reads it as a whole number.
#   §2  THE STACKS, DRIVEN: Entomb landing on a hero lays two stacks, each through the door; a stack that freezes ends the
#       landing, and a hero already frozen takes both; Glacier Fist lays one.
#   §3  THE AIM, DRIVEN: the Titan's blows aim at the hero with the most Chilled stacks — every one of them on a tie, the
#       whole side when no hero is Chilled; a taunt still wins; an escort's aim is not narrowed.
#   §4  ENTOMBED, DRIVEN: the Titan's chill that freezes a hero freezes it until thawed — never on its own — marked, its hover
#       saying so, its chill down to one stack; a freeze another body lays, or a fallen Titan's, stays one turn; no enemy and
#       no companion is Entombed; the length is read off the freeze's one authored copy (`_freeze_turns`).
#   §5  THE THAW: each of the three cleanses the option names — every Cleric's Unburden, the Mage's Dispel, a Cleansing
#       Draught — thaws an Entombed hero; Returned Burden sends the freeze back as an ordinary one; and the Titan's fall thaws
#       every hero he Entombed.
#   §6  THE BOT (a POLICY, DV40): a hero holding a castable Unburden or Dispel casts it on an Entombed hero first; with none
#       Entombed the thaw picks nothing.
#   §7  THE RECORD: `CLAUDE.md`'s boss-strategy block names the Titan in a bullet built to the value, and in no owed bullet.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the fight is the right difficulty — the figures are
# the designer's first guesses, and balancing waits until the core systems are in — or whether a player reads the aim and
# thaws in time; the sim's figures test the code only. Nor a live turn loop's frozen branch on an Entombed hero: §4 ticks
# the clock that branch ticks.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const BOSS := "icewrought_titan"
const FIST := "Glacier Fist"
const TOMB := "Entomb"
const FOE := {"type": "boss", "theme": "Boss Escort", "enemies": ["icewrought_titan", "icebound_bulwark", "hoarfrost_warden"]}
const SCRATCH_PROFILE := "user://ks_profile.json"
const SCRATCH_RELICS := "user://ks_relics.json"
# The designer's figures (*Thaw the Entombed*), held here as the ruling: the stacks each blow lays.
const RULED := {"Glacier Fist": 1, "Entomb": 2}
# The two blows' figures as they stood before KS, which the ruling kept: damage, Break damage, cooldown, and Entomb's clock.
const KEPT := {"Glacier Fist": [44, 24, 0], "Entomb": [60, 40, 2]}
const CHILL_TURNS := 3
const BLOCK_HEAD := "## STANDING DESIGN RULE — EVERY BOSS FIGHT HAS A STRATEGY SPECIFIC TO IT"
const BUILT_WORDS := "BUILT TO IT"
const OWED_WORDS := "RULED, NOT BUILT"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KS — THE ICEWROUGHT TITAN: THAW THE ENTOMBED")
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
	await _s2_stacks()
	await _s3_aim()
	await _s4_entombed()
	await _s5_thaw()
	await _s6_bot()
	_s7_record()
	Engine.time_scale = 1.0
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
	Profile.set_flag("skill_check_taught")
	Profile.set_flag("defensive_check_taught")
	Relics.save_path = SCRATCH_RELICS
	var f := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	f.store_string("[]")
	f.close()
	Relics.loaded = false
	Relics.unlocked = []
	Relics.load_data()


var _rb_worn := ""


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(ENG4[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.rune_bag = []
	_run.pending_rune_drops = []
	_run.party_runes = []
	_run.pending_item_offers = []
	_run.items = {}


func _battle(rb_cleric := false) -> Node:
	_new_run()
	_rb_worn = ""
	if rb_cleric:
		# The rune is put down at the door every taken rune is put down at, on the Cleric's member, and the spawn
		# applies it — never a figure written on the built unit (check_gw §2's shape).
		var put: Dictionary = Runes.build("returned_burden")
		put["equipped"] = true
		_rb_worn = _run.hold_rune(_run.party[SEATS.find("cleric")], put)
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Gate.enter_battle(self, FOE.duplicate(true))
	await Gate.frames(self, 8)
	Engine.time_scale = 1.0
	return current_scene


func _kind(s: Node, kind: String) -> BattleUnit:
	for e in s.get("enemies"):
		if (e as BattleUnit).unit_name == Enemies.unit_name(kind):
			return e
	return null


func _move(u: BattleUnit, name: String) -> Ability:
	for a in u.abilities:
		if (a as Ability).display_name == name:
			return a
	return null


func _heroes(s: Node) -> Array:
	return (s.get("heroes") as Array).filter(func(h): return not (h as BattleUnit).dead and not (h as BattleUnit).is_companion)


func _hero(s: Node, key: String) -> BattleUnit:
	for h in _heroes(s):
		if (h as BattleUnit).hero_key == key:
			return h
	return null


# Every hero clean: no Chilled, no freeze, full health.
func _clean(s: Node) -> void:
	for h in _heroes(s):
		var hu := h as BattleUnit
		for id in ["chilled", "frozen", "unburdened"]:
			hu.remove_status(id)
		hu.hp = hu.max_hp


# `n` stacks of the Titan's own chill on `h`, each through the door.
func _chill(s: Node, h: BattleUnit, n: int, src: BattleUnit) -> void:
	for i in n:
		s.call("_apply_status", h, "chilled", CHILL_TURNS, 0, 0, src)


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — Glacier Fist lays a stack and Entomb two; the Titan presses the cold and entombs; nothing else carries the fields")
	var data: Dictionary = Enemies._load()
	var rec: Dictionary = data.get(BOSS, {})
	ok(bool(rec.get("cold_aim", false)) and bool(rec.get("entombs", false)), "§1: the Titan's data carries cold_aim %s and entombs %s — want both" % [str(rec.get("cold_aim")), str(rec.get("entombs"))])
	for name in RULED:
		var v := {}
		for a in (rec.get("abilities", []) as Array):
			if String((a as Dictionary).get("display_name", "")) == name:
				v = a
		ok(not v.is_empty(), "§1: the Titan holds no %s" % name)
		var st: Dictionary = v.get("applies_status", {})
		ok(String(st.get("id", "")) == "chilled" and int(st.get("turns", -1)) == CHILL_TURNS and float(v.get("status_chance", 1.0)) == 1.0,
			"§1: %s lays %s at %s — want Chilled, %d turns, always" % [name, str(st), str(v.get("status_chance", 1.0)), CHILL_TURNS])
		ok(int(v.get("status_stacks", 1)) == int(RULED[name]), "§1: %s lays %d stacks — the ruling is %d" % [name, int(v.get("status_stacks", 1)), int(RULED[name])])
		var kept: Array = KEPT[name]
		ok(int(v.get("damage", -1)) == kept[0] and int(v.get("pressure", -1)) == kept[1] and int(v.get("cooldown", 0)) == kept[2],
			"§1: %s's damage, Break damage or cooldown moved: %s" % [name, str([v.get("damage"), v.get("pressure"), v.get("cooldown", 0)])])
	var others: Array = []
	var moves := 0
	for k in data:
		if String(k) != BOSS and ((data[k] as Dictionary).has("cold_aim") or (data[k] as Dictionary).has("entombs")):
			others.append(String(k))
		for a in ((data[k] as Dictionary).get("abilities", []) as Array):
			moves += 1
			if int((a as Dictionary).get("status_stacks", 1)) != 1 and not (String(k) == BOSS and String((a as Dictionary).get("display_name", "")) == TOMB):
				others.append("%s's %s" % [k, (a as Dictionary).get("display_name", "")])
	ok(others.is_empty(), "§1: other kinds or moves carry the fields: %s" % str(others))
	# Read with `get`, so a field undeclared reads null and the arm fails rather than throws.
	var mk: Variant = Ability.make({"status_stacks": 3}).get("status_stacks")
	var mk0: Variant = Ability.make({}).get("status_stacks")
	ok(mk != null and int(mk) == 3, "§1: Ability does not declare status_stacks — make() drops the key")
	ok(mk0 != null and int(mk0) == 1, "§1: an ability with no status_stacks reads %s — want 1" % str(mk0))
	var tomb: Ability = null
	for a in (Enemies.config(BOSS).get("abilities", []) as Array):
		if (a as Ability).display_name == TOMB:
			tomb = a
	ok(tomb != null and typeof(tomb.get("status_stacks")) == TYPE_INT and int(tomb.get("status_stacks")) == 2,
		"§1: the loaded Entomb's status_stacks is %s — want the whole number 2" % (str(tomb.get("status_stacks")) if tomb != null else "absent"))
	print("    CHECKED %d kinds, %d moves: the two blows' stacks and kept figures, the kind's two fields, no other carrier, the field" % [data.size(), moves])


# ── §2 — THE STACKS ──────────────────────────────────────────────────────────

func _s2_stacks() -> void:
	print("\n§2 — Entomb lays two stacks through the door, and a stack that freezes ends the landing; Glacier Fist lays one")
	var s: Node = await _battle()
	var t := _kind(s, BOSS)
	ok(t != null and t.is_boss and t.cold_aim and t.entombs, "§2: the fight fielded no Titan carrying its two fields")
	if t == null:
		return
	var fist := _move(t, FIST)
	var tomb := _move(t, TOMB)
	ok(fist != null and tomb != null and tomb.status_stacks == 2, "§2: the spawned Titan holds no Glacier Fist, or no Entomb laying two")
	if fist == null or tomb == null:
		return
	var h := _hero(s, "warrior")
	# THE DICE OUT OF THE LANDING (HR §6): the blows cannot miss — No Cover, the game's own bypass of the miss roll and the
	# mirror's dodge — and the struck hero cannot block, so every stack below is the status door's work, never a coin.
	t.no_cover = 1
	h.block_chance = 0.0
	print("    the Titan's blows cannot miss (no_cover %d, miss chance %s); the Warrior cannot block (block_chance %s)"
		% [t.no_cover, str(s.call("_miss_chance", t, h)), str(h.block_chance)])
	_clean(s)
	h.hp = h.max_hp
	await s.call("_resolve", t, tomb, h, "good")
	ok(h.status_stacks("chilled") == 2 and not h.has_status("frozen"), "§2: Entomb on a clean hero left %d stacks, frozen %s — want 2, not frozen" % [h.status_stacks("chilled"), str(h.has_status("frozen"))])
	_clean(s)
	h.hp = h.max_hp
	await s.call("_resolve", t, fist, h, "good")
	ok(h.status_stacks("chilled") == 1, "§2: Glacier Fist on a clean hero left %d stacks — want 1" % h.status_stacks("chilled"))
	_clean(s)
	_chill(s, h, 2, t)
	h.hp = h.max_hp
	await s.call("_resolve", t, tomb, h, "good")
	ok(h.has_status("frozen") and h.status_stacks("chilled") == 1, "§2: Entomb on a hero at 2 stacks left frozen %s at %d stacks — want frozen at 1" % [str(h.has_status("frozen")), h.status_stacks("chilled")])
	_clean(s)
	_chill(s, h, 3, t)
	h.hp = h.max_hp
	await s.call("_resolve", t, tomb, h, "good")
	ok(h.has_status("frozen") and h.status_stacks("chilled") == 1, "§2: Entomb on a hero at 3 stacks left frozen %s at %d stacks — want frozen at 1, the second stack not laid" % [str(h.has_status("frozen")), h.status_stacks("chilled")])
	# A HERO ALREADY FROZEN TAKES BOTH: only a stack that freezes the body ends the landing.
	h.hp = h.max_hp
	await s.call("_resolve", t, tomb, h, "good")
	ok(h.has_status("frozen") and h.status_stacks("chilled") == 3, "§2: Entomb on an Entombed hero at 1 stack left %d stacks — want 3, both laid (standing %s)" % [h.status_stacks("chilled"), str(not h.dead)])
	_clean(s)
	print("    CHECKED Entomb on 0, 2 and 3 stacks and on a frozen hero, Glacier Fist on 0")


# ── §3 — THE AIM ─────────────────────────────────────────────────────────────

func _aims(s: Node, u: BattleUnit, n: int) -> Array:
	var out: Array = []
	for i in n:
		var d: Dictionary = s.call("_choose_enemy_action", u, 1)
		if d.is_empty() or bool(d.get("support", false)) or not (d.get("target") is BattleUnit):
			continue
		out.append(d["target"])
	return out


func _s3_aim() -> void:
	print("\n§3 — the Titan's blows aim at the most Chilled hero")
	var s: Node = await _battle()
	var t := _kind(s, BOSS)
	var esc := _kind(s, "icebound_bulwark")
	if t == null or esc == null:
		ok(false, "§3: the fight fielded no Titan or no Icebound Bulwark")
		return
	t.cooldowns = {"Entrench": 99}
	esc.cooldowns = {}
	for a in esc.abilities:
		if (a as Ability).damage <= 0:
			esc.cooldowns[(a as Ability).display_name] = 99
	_clean(s)
	var side: Array = s.call("_hero_side")
	var whole: Array = s.call("_cold_aim_pool", side)
	ok(whole.size() == side.size(), "§3: with no body Chilled the pool is %d of %d — want the whole side" % [whole.size(), side.size()])
	var a := _hero(s, "mage")
	var b := _hero(s, "hunter")
	_chill(s, a, 2, t)
	_chill(s, b, 1, t)
	var one: Array = s.call("_cold_aim_pool", side)
	ok(one.size() == 1 and one[0] == a, "§3: with the Mage at 2 and the Hunter at 1 the pool is %s — want the Mage alone" % str(one.map(func(x): return x.unit_name)))
	# The Mage made the healthiest, so an aim by health alone would pass him.
	for h in _heroes(s):
		(h as BattleUnit).hp = maxi(int((h as BattleUnit).max_hp * 0.3), 1)
	a.hp = a.max_hp
	var aimed := _aims(s, t, 24)
	ok(aimed.size() >= 12 and aimed.all(func(x): return x == a), "§3: the Titan aimed %d blows, %d of them at the Mage — want every one" % [aimed.size(), aimed.filter(func(x): return x == a).size()])
	_chill(s, b, 1, t)
	var tie: Array = s.call("_cold_aim_pool", side)
	ok(tie.size() == 2 and tie.has(a) and tie.has(b), "§3: on a tie at 2 the pool is %s — want the Mage and the Hunter" % str(tie.map(func(x): return x.unit_name)))
	var tie_aims := _aims(s, t, 24)
	ok(tie_aims.size() >= 12 and tie_aims.all(func(x): return x == a or x == b), "§3: on a tie the Titan aimed outside the two")
	# A TAUNT STILL WINS.
	var w := _hero(s, "warrior")
	t.add_status("mocked", "Mocked", "Mk", Color.WHITE, 2, "", (s.get("heroes") as Array).find(w))
	var mocked := _aims(s, t, 12)
	t.remove_status("mocked")
	ok(mocked.size() >= 6 and mocked.all(func(x): return x == w), "§3: under a taunt the Titan aimed %d blows, %d at the Warrior — want every one" % [mocked.size(), mocked.filter(func(x): return x == w).size()])
	# AN ESCORT's AIM IS NOT NARROWED.
	ok(not esc.cold_aim, "§3: the Icebound Bulwark carries cold_aim")
	var esc_aims := _aims(s, esc, 40)
	ok(esc_aims.size() >= 20 and esc_aims.any(func(x): return x != a and x != b), "§3: the Bulwark aimed %d blows, all at the two most Chilled — its aim was narrowed" % esc_aims.size())
	_clean(s)
	print("    CHECKED the whole side, one body, a tie, a taunt, an escort: %d, %d, %d, %d aims" % [aimed.size(), tie_aims.size(), mocked.size(), esc_aims.size()])


# ── §4 — ENTOMBED ────────────────────────────────────────────────────────────

func _s4_entombed() -> void:
	print("\n§4 — the Titan's chill that freezes a hero entombs it; any other freeze stays one turn")
	var s: Node = await _battle()
	var t := _kind(s, BOSS)
	var esc := _kind(s, "icebound_bulwark")
	if t == null or esc == null:
		ok(false, "§4: the fight fielded no Titan or no Icebound Bulwark")
		return
	_clean(s)
	var h := _hero(s, "warrior")
	_chill(s, h, 4, t)
	var ice: Dictionary = h.get_status("frozen")
	ok(not ice.is_empty() and int(ice.get("turns", 0)) < 0, "§4: the Titan's fourth stack froze the Warrior for %s turns — want until thawed" % str(ice.get("turns", "none")))
	ok(bool(s.call("_is_entombed", h)) and int(ice.get("entombed_by", 0)) == t.get_instance_id(), "§4: the freeze carries no mark of the Titan")
	ok(String(ice.get("desc", "")).contains("Entombed") and String(ice.get("desc", "")).contains(t.unit_name), "§4: the freeze's words do not say Entombed by the Titan: %s" % String(ice.get("desc", "")))
	ok(h.status_stacks("chilled") == 1, "§4: the Entombed Warrior keeps %d stacks — want 1" % h.status_stacks("chilled"))
	for i in 6:
		h.tick_statuses()
	ok(h.has_status("frozen"), "§4: six ticks of the Warrior's clock thawed the Entombed freeze")
	# ANOTHER BODY's FREEZE STAYS ONE TURN.
	var m := _hero(s, "mage")
	_chill(s, m, 4, esc)
	ok(m.has_status("frozen") and int(m.get_status("frozen").get("turns", 0)) == 1 and not bool(s.call("_is_entombed", m)),
		"§4: the Bulwark's chill froze the Mage for %s turns, Entombed %s — want 1, not Entombed" % [str(m.get_status("frozen").get("turns")), str(s.call("_is_entombed", m))])
	m.tick_statuses()
	ok(not m.has_status("frozen"), "§4: a one-turn freeze did not thaw on its clock")
	# A FALLEN TITAN's CHILL ENTOMBS NO ONE.
	var c := _hero(s, "cleric")
	t.dead = true
	_chill(s, c, 4, t)
	t.dead = false
	ok(c.has_status("frozen") and not bool(s.call("_is_entombed", c)), "§4: a fallen Titan's chill Entombed the Cleric")
	# NO ENEMY AND NO COMPANION IS ENTOMBED: a companion takes no turn to lose.
	ok(not bool(s.call("_entombs", esc, t)) and bool(s.call("_entombs", h, t)), "§4: _entombs reads an enemy %s and a hero %s — want false, true" % [str(s.call("_entombs", esc, t)), str(s.call("_entombs", h, t))])
	h.is_companion = true
	var comp_tomb: bool = s.call("_entombs", h, t)
	h.is_companion = false
	ok(not comp_tomb, "§4: _entombs reads a companion as Entombed")
	ok(int(s.call("_freeze_turns", h, t)) == -1 and int(s.call("_freeze_turns", h)) == 1, "§4: _freeze_turns reads %d with the Titan and %d with no body — want -1 and 1" % [int(s.call("_freeze_turns", h, t)), int(s.call("_freeze_turns", h))])
	_clean(s)
	print("    CHECKED the Titan's freeze, its mark, words and stacks, six ticks, another body's, a fallen Titan's, an enemy, a companion, the length's one copy")


# ── §5 — THE THAW ────────────────────────────────────────────────────────────

func _entomb(s: Node, t: BattleUnit, h: BattleUnit) -> bool:
	_clean(s)
	_chill(s, h, 4, t)
	return bool(s.call("_is_entombed", h))


func _s5_thaw() -> void:
	print("\n§5 — Unburden, Dispel, a Cleansing Draught and the Titan's fall each thaw the Entombed; Returned Burden sends one turn back")
	var s: Node = await _battle()
	var t := _kind(s, BOSS)
	if t == null:
		ok(false, "§5: the fight fielded no Titan")
		return
	var w := _hero(s, "warrior")
	var cl := _hero(s, "cleric")
	var mg := _hero(s, "mage")
	var unburden := _move(cl, "Unburden")
	ok(unburden != null, "§5: the Cleric's kit holds no Unburden")
	if unburden != null and _entomb(s, t, w):
		await s.call("_resolve", cl, unburden, w, "good")
		ok(not w.has_status("frozen"), "§5: Unburden left the Warrior Entombed")
	var dispel: Ability = Classes.draft_ability("Dispel")
	ok(dispel != null and dispel.special == "dispel", "§5: the Mage's Dispel is not built")
	if dispel != null and _entomb(s, t, w):
		await s.call("_resolve", mg, dispel, w, "good")
		ok(not w.has_status("frozen"), "§5: Dispel left the Warrior Entombed")
	if _entomb(s, t, w):
		var items: Dictionary = s.get("items")
		items["cleanse"] = [Run.ITEM_INFO["cleanse"][0], 1, Run.ITEM_INFO["cleanse"][1]]
		s.set("item_used", false)
		await s.call("_use_item", "cleanse")
		ok(not w.has_status("frozen"), "§5: a Cleansing Draught left the Warrior Entombed")
		ok(int((s.get("items") as Dictionary)["cleanse"][1]) == 0, "§5: the Draught was not spent")
	# THE FALL THAWS EVERY HERO HE ENTOMBED.
	_clean(s)
	_chill(s, w, 4, t)
	_chill(s, cl, 4, t)
	ok(bool(s.call("_is_entombed", w)) and bool(s.call("_is_entombed", cl)), "§5: the two were not Entombed before the fall")
	t.hp = 0
	t._die()
	ok(not w.has_status("frozen") and not cl.has_status("frozen"), "§5: the Titan fell and the Warrior frozen %s, the Cleric %s — want both thawed" % [str(w.has_status("frozen")), str(cl.has_status("frozen"))])
	_clean(s)
	# RETURNED BURDEN SENDS A LIFTED ENTOMBED FREEZE BACK AS AN ORDINARY ONE: on a Broken Titan, one turn, never the fight.
	# Its own fight, the Cleric wearing the rune (a second fight frees the first, so it comes last).
	var s2: Node = await _battle(true)
	var t2 := _kind(s2, BOSS)
	var w2 := _hero(s2, "warrior")
	var cl2 := _hero(s2, "cleric")
	var unburden2 := _move(cl2, "Unburden") if cl2 != null else null
	print("    Returned Burden put down on the Cleric: %s; the built Cleric carries rune_returned_burden %s"
		% [_rb_worn, str(cl2.rune_returned_burden) if cl2 != null else "none"])
	if t2 != null and w2 != null and unburden2 != null and _entomb(s2, t2, w2):
		t2.broken = true
		await s2.call("_resolve", cl2, unburden2, w2, "good")
		var back: Dictionary = t2.get_status("frozen")
		ok(not w2.has_status("frozen") and not back.is_empty() and int(back.get("turns", 0)) == 1,
			"§5: Returned Burden sent the Entombed freeze back to the Broken Titan for %s turns — want 1 (the rune %s, the Cleric's figure %s)"
			% [str(back.get("turns", "none")), _rb_worn, str(cl2.rune_returned_burden)])
		t2.remove_status("frozen")
		t2.broken = false
	else:
		ok(false, "§5: the Returned Burden fight fielded no Titan, Warrior or Unburden, or the Warrior was not Entombed")
	_clean(s2)
	print("    CHECKED Unburden, Dispel, the Draught, Returned Burden, the fall")


# ── §6 — THE BOT ─────────────────────────────────────────────────────────────

func _s6_bot() -> void:
	print("\n§6 — the bot thaws an Entombed hero first (DV40)")
	var s: Node = await _battle()
	var t := _kind(s, BOSS)
	if t == null:
		ok(false, "§6: the fight fielded no Titan")
		return
	var w := _hero(s, "warrior")
	var cl := _hero(s, "cleric")
	_clean(s)
	cl.resource = cl.max_resource
	cl.cooldowns = {}
	var none: Array = s.call("_bot_thaw_pick", cl)
	ok(none.is_empty(), "§6: with no body Entombed the bot's thaw picked %s" % str(none))
	# The Warrior made the healthiest, so a pick by health alone would pass him.
	for h in _heroes(s):
		(h as BattleUnit).hp = maxi(int((h as BattleUnit).max_hp * 0.3), 1)
	_chill(s, w, 4, t)
	w.hp = w.max_hp
	var pick: Array = s.call("_autoplay_pick", cl)
	ok(pick.size() >= 2 and pick[0] is Ability and (pick[0] as Ability).display_name == "Unburden" and pick[1] == w,
		"§6: with the Warrior Entombed the Cleric's bot picked %s — want Unburden on the Warrior" % str(pick.map(func(x): return x.display_name if x is Ability else (x.unit_name if x is BattleUnit else str(x)))))
	# AND A HERO HOLDING DISPEL.
	var mg := _hero(s, "mage")
	mg.abilities.append(Classes.draft_ability("Dispel"))
	mg.resource = mg.max_resource
	mg.cooldowns = {}
	var mp: Array = s.call("_bot_thaw_pick", mg)
	ok(mp.size() >= 2 and (mp[0] as Ability).display_name == "Dispel" and mp[1] == w, "§6: the Mage holding Dispel did not pick it on the Entombed Warrior")
	_clean(s)
	print("    CHECKED none Entombed, the Cleric's Unburden, the Mage's Dispel")


# ── §7 — THE RECORD ──────────────────────────────────────────────────────────

func _s7_record() -> void:
	print("\n§7 — CLAUDE.md names the Titan built to the boss-strategy value")
	var cm := preload("res://battle_source.gd").get_file_as_string("res://CLAUDE.md")
	var at := cm.find(BLOCK_HEAD)
	var end := cm.find("\n## ", at + 4) if at >= 0 else -1
	var block := cm.substr(at, end - at).replace("\n", " ") if at >= 0 and end > at else ""
	ok(block.length() > 500, "§7: CLAUDE.md's boss-strategy block is gone")
	var name := Enemies.unit_name(BOSS).to_upper()
	var built := false
	var owed := false
	for bullet in block.split(" - **"):
		var up := String(bullet).to_upper()
		if String(bullet).contains(BUILT_WORDS) and not String(bullet).contains(OWED_WORDS) and up.contains(name):
			built = true
		if String(bullet).contains(OWED_WORDS) and up.contains(name):
			owed = true
	ok(built, "§7: no bullet of the block names the %s built to the value" % name)
	ok(not owed, "§7: the %s is still named in a bullet marked owed" % name)
	print("    CHECKED the block: built %s, owed %s" % [str(built), str(owed)])


# ── §8 — THE PLAYER's FILES ──────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files are as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var bytes: PackedByteArray = _player[p][1]
		if had:
			ok(FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p) == bytes, "§8: %s was rewritten" % p)
		else:
			ok(not FileAccess.file_exists(p), "§8: %s was created" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
