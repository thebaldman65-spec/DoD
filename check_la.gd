# BATCH LA — THE OVERRUN, THE WARBAND's FOURTH MALICE SPEND (the designer's *Elites and zone bosses* and *Flat 90*, 4 December;
# ruled at JK, its ruling 1, accepted at JL §0, and built here).
#
# What this gate asserts, section by section (`docs/reports/LA.md` has the working):
#
#   §1  THE DATA: the kinds holding an Overrun are the elites and the zone bosses — a boss of one roster — and no other, eight;
#       each calls its own roster's small body (`OVERRUN_KINDS`), a power-1 kind of that roster; the move is a spend
#       (`MALICE_SPENDS`), cast on its own side, dealing nothing and cooling not at all — it is once a fight; the price is the
#       designer's flat 90.
#   §2  THE PRICE AND THE POLICY: priced flat on every body; declared beside the caller's action on a board where a body of its
#       warband is down, and never with one point short; it names the fallen body of least maximum health and sets its price aside; never
#       with no body down, never twice a fight, never beside another declared Overrun; a Raise is asked first, and the two never
#       reach for one body.
#   §3  THE DOOR, DRIVEN: the caller buys it free on its turn; the zone's small body stands in the fallen one's place, index,
#       spot and plate, as strong as the same kind fielded at the opening — the bargain's stamp laid on it too, its glass wired
#       to the battle as the opening wires every body's; it comes after every unit now waiting, it declares at once, and the
#       pool pays; the fallen body is out of `enemies`, hidden and kept, and
#       no Raise, Overrun or neighbour finds it.
#   §4  ITS DEATH COUNTS LIKE ANY OTHER, AND IT IS ONCE A FIGHT: the called body's death fills the pool a kill's worth at the one
#       death door; the caller, its warband down again, declares no second Overrun, and one forged onto its turn is refused and
#       paid nothing; under Outpaced a called body still comes after every unit waiting, and it carries the runes' two flags
#       the body it replaced carried.
#   §5  THE TEXTS: every holder carries one card, the price off the constant, inside the ceiling (the elites are read move
#       by move against the Chief's list, so the body is named when it joins); the pool's hover
#       names the price; the state and the master document state what it buys and costs off the constants.
#   §6  The player's files are as this gate found them.
#
# What it drives of the door and what it does not: Rootbound's question is the one `_sync_rootbound` every door asks, and the
# pool's strip redrawn beside the re-laid stack is a screen element no headless drive reads; the door calls both.
# What it cannot assert, said so it is not mistaken for coverage: whether 90 is the right price, or how often a caller pays it —
# the designer's, and balancing waits until the core systems are in; the sim counts the Overrun and judges no figure.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
# THE RULE ON WHO CALLS (`la_ruled_overrun`, the designer's *Elites and zone bosses*), stated once in `check_jk` and read here.
const JK = preload("res://check_jk.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
# THE BOARD: five commons, two made callers by their kits (a Chief and a Bone Shepherd), a whelp standing at the opening to
# hold the called body to (*as strong as any body in that fight*), deep in the second zone so the scaling moves every figure.
const FOE := {"type": "fight", "theme": "Warband", "enemies": ["raider", "whelp", "raider", "brute", "raider"]}
const ZONE := 1
const SLOT := 9
const BARGAIN := "feverish"
const SCRATCH_PROFILE := "user://la_profile.json"
const SCRATCH_RELICS := "user://la_relics.json"
# THE DESIGNER's PRICE (*"Always 90 Malice"*), pinned: a re-tune is the designer's, and moves this with the constant.
const RULED_PRICE := 90
const RULED_HOLDERS := 8
const CEILING := 44
const SPENDS_HEAD := "### THE WARBAND's SPENDS"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _docs := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LA — THE OVERRUN, THE WARBAND's FOURTH MALICE SPEND")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH), "§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	var s: Node = await _board()
	var built := _built(s)
	ok(built, "§1: the battle holds no Overrun — no `malice_overrun` spend, no `_overrun_join`, no `MALICE_OVERRUN_PRICE`")
	_s1_the_data(s, built)
	await _s2_price_and_policy(s, built)
	await _s3_the_door(s, built)
	await _s4_death_and_once(s, built)
	_s5_the_texts(s, built)
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "")
	Engine.time_scale = 1.0
	_run.pending_modifier = ""
	_s6_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

# A FILE READ ONCE, BY ITS FULL `res://` PATH — written at the call, so `build_pin_manifest.py` binds the holder.
func _doc(path: String) -> String:
	if not _docs.has(path):
		_docs[path] = preload("res://battle_source.gd").get_file_as_string(path)
	return _docs[path]


func _flat(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("\\s+")
	return rx.sub(s, " ", true)


func _untagged(s: String) -> String:
	var rx := RegEx.new()
	rx.compile("<[^>]+>")
	return _flat(rx.sub(s, "", true))


# A `## ` or `### ` block by its heading, to the next heading of the same depth or shallower.
func _block(text: String, head: String) -> String:
	var at := text.find("\n" + head)
	if at < 0:
		return ""
	var depth := head.split(" ")[0].length()
	var next := text.find("\n#", at + 1)
	while next >= 0:
		var hashes := 0
		while text[next + 1 + hashes] == "#":
			hashes += 1
		if hashes <= depth and text[next + 1 + hashes] == " ":
			return text.substr(at, next - at)
		next = text.find("\n#", next + 1)
	return text.substr(at)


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


# THE ONE DOOR EVERY DRIVE ENTERS BY: the real battle scene, a run in the second zone under a bargain that moves the warband's
# Attack, the enemies' own turns held off so only this gate moves the pool.
func _board() -> Node:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(Classes.class_engines(String(SEATS[i]))[0])))
	_run.specs_chosen = true
	_run.active = true
	_run.items = {}
	_run.zone_idx = ZONE
	_run.slot_idx = SLOT
	_run.pending_modifier = BARGAIN
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Gate.enter_battle(self, FOE.duplicate(true))
	await Gate.frames(self, 8)
	return current_scene


func _built(s: Node) -> bool:
	for m in ["_overrun_join", "_overrun_holds", "_overrun_kind", "_field_enemy", "_warband_spend", "_warband_free_spend"]:
		if not s.has_method(m):
			return false
	var sp: Variant = _const(s, "MALICE_SPENDS")
	return sp is Array and (sp as Array).has("malice_overrun") and _const(s, "MALICE_OVERRUN_PRICE") != null


func _const(s: Node, name: String) -> Variant:
	return preload("res://battle_source.gd").constant_map(s.get_script()).get(name)


func _const_i(s: Node, name: String) -> int:
	var v: Variant = _const(s, name)
	return int(v) if v != null else -1


func _all(s: Node) -> Array:
	return (s.get("enemies") as Array)


# One foe made a kind for a drive: that kind's kit and name, full health, nothing cooling, declared or laid.
func _as_kind(f: BattleUnit, kind: String) -> void:
	var cfg := Enemies.config(kind)
	f.abilities = cfg["abilities"]
	f.enemy_kind = kind
	f.cooldowns = {}
	f.hp = f.max_hp
	f.intent = {}
	f.enemy_role = String(cfg.get("enemy_role", f.enemy_role))


func _spend_of(u: BattleUnit, special: String) -> Ability:
	for a in u.abilities:
		if String((a as Ability).special) == special:
			return a
	return null


func _pool(s: Node, n: int) -> void:
	s.set("malice", n)
	s.set("_malice_dealt", 0)


# A body struck down through the one death door, by no hero's hand.
func _fell(s: Node, u: BattleUnit) -> void:
	if u.dead:
		return
	u.hp = 1
	s.call("_dmg_frame", null, "")
	u.take_hit(5, 0)


# The spend a foe's declaration carries, {} where none rides: the declaration made afresh, then cleared.
func _spend_chosen(s: Node, f: BattleUnit) -> Dictionary:
	f.intent = {}
	s.call("_declare_intent", f)
	var sp: Variant = f.intent.get("spend", {})
	f.intent = {}
	return sp if sp is Dictionary and (sp as Dictionary).get("ability") is Ability else {}


func _special_of(sp: Dictionary) -> String:
	return String((sp["ability"] as Ability).special) if not sp.is_empty() else ""


# ── §1 — THE DATA ─────────────────────────────────────────────────────────────

func _s1_the_data(s: Node, built: bool) -> void:
	print("\n§1 — the data: who holds an Overrun, the body each calls, the move and the price")
	var data: Dictionary = Enemies._load()
	var holders: Array = []
	var off_rule: Array = []
	var bodies: Array = []
	var moves: Array = []
	var kinds: Dictionary = _const(s, "OVERRUN_KINDS") if _const(s, "OVERRUN_KINDS") != null else {}
	for kind in data:
		var v: Dictionary = data[kind]
		var held: Dictionary = {}
		for a in v["abilities"]:
			if String(a.get("special", "")) == "malice_overrun":
				held = a
		if not held.is_empty():
			holders.append(String(kind))
			if int(held.get("cooldown", 0)) != 0 or int(held.get("damage", 0)) != 0 or int(held.get("pressure", 0)) != 0 \
					or String(held.get("target", "")) != "ally" or String(held.get("display_name", "")) != "Overrun":
				moves.append("%s: %s" % [kind, str(held)])
			var called := ""
			for r in v.get("zones", []):
				if kinds.has(int(r)):
					called = String(kinds[int(r)])
			var ck: Dictionary = data.get(called, {})
			var ck_zones: Array = (ck.get("zones", []) as Array).map(func(z): return int(z))
			var own := int((v.get("zones", [0]) as Array)[0])
			if called == "" or ck.is_empty() or int(ck.get("power", 0)) != 1 or not ck_zones.has(own):
				bodies.append("%s calls '%s'" % [kind, called])
			else:
				print("    %-20s calls a %s (power %d, roster %s)" % [kind, String(ck.get("unit_name", "")), int(ck.get("power", 0)), str(v["zones"])])
		if (not held.is_empty()) != JK.la_ruled_overrun(v):
			off_rule.append("%s holds %s, the rule %s" % [kind, "one" if not held.is_empty() else "none", "one" if JK.la_ruled_overrun(v) else "none"])
	print("    CHECKED %d kinds; %d hold an Overrun: %s" % [data.size(), holders.size(), str(holders)])
	ok(holders.size() == RULED_HOLDERS and off_rule.is_empty(), "§1: the kinds holding an Overrun are not the elites and the zone bosses, %d of them: %s" % [RULED_HOLDERS, off_rule])
	ok(bodies.is_empty(), "§1: a holder calls no small body of its own roster: %s" % [bodies])
	ok(moves.is_empty() and holders.size() > 0, "§1: an Overrun is not a spend cast on its own side, dealing nothing and cooling not at all: %s" % [moves])
	ok(not holders.has("hollow_crown"), "§1: the end boss holds an Overrun — the answer named the four zone bosses")
	ok(built and _const_i(s, "MALICE_OVERRUN_PRICE") == RULED_PRICE, "§1: the Overrun is not priced at the designer's %d: %d" % [RULED_PRICE, _const_i(s, "MALICE_OVERRUN_PRICE")])


# ── §2 — THE PRICE AND THE POLICY ─────────────────────────────────────────────

func _s2_price_and_policy(s: Node, built: bool) -> void:
	print("\n§2 — the price, flat, and the policy: declared beside the action where a body is down, a Raise asked first")
	if not built:
		for w in ["§2: an Overrun is not priced flat — no Overrun", "§2: no Overrun is declared on a board that wants one — no Overrun",
				"§2: an Overrun is declared where it must not be — no Overrun", "§2: a Raise is not asked before the Overrun — no Overrun"]:
			ok(false, w)
		return
	var all := _all(s)
	var chief: BattleUnit = all[0]
	var shep: BattleUnit = all[3]
	_as_kind(chief, "chief")
	_as_kind(shep, "bone_shepherd")
	var ov := _spend_of(chief, "malice_overrun")
	var price := _const_i(s, "MALICE_OVERRUN_PRICE")
	var seen := {}
	for e in all:
		seen[int(s.call("_malice_price", chief, ov, e))] = true
	print("    an Overrun priced on every body: %s (the constant %d)" % [str(seen.keys()), price])
	ok(ov != null and seen.keys() == [price], "§2: an Overrun is not priced flat at %d on every body: %s" % [price, str(seen.keys())])
	# NO BODY DOWN: no Overrun.
	_pool(s, _const_i(s, "MALICE_CAP"))
	var none := _special_of(_spend_chosen(s, chief))
	# TWO BODIES DOWN, OF DIFFERENT HEALTH: the Chief names the lesser, at the price and not one point short.
	var big: BattleUnit = all[2]
	var small: BattleUnit = all[4]
	small.max_hp = maxi(big.max_hp - 20, 10)
	_fell(s, big)
	_fell(s, small)
	_pool(s, price - 1)
	var short := _special_of(_spend_chosen(s, chief))
	_pool(s, price)
	chief.intent = {}
	s.call("_declare_intent", chief)
	var sp: Dictionary = chief.intent.get("spend", {})
	var named: Variant = sp.get("target")
	var held := int(sp.get("malice", -1))
	var took := _special_of(sp if sp.get("ability") is Ability else {})
	print("    no body down: '%s'; one point short: '%s'; at the price: '%s' on %s, %d set aside" % [none, short, took,
		(named as BattleUnit).unit_name if named is BattleUnit else "nothing", held])
	ok(none != "malice_overrun", "§2: an Overrun is declared with no body of the warband down")
	ok(short != "malice_overrun", "§2: an Overrun is declared with the pool a point short of its price")
	ok(took == "malice_overrun" and named == small and held == price,
		"§2: on a board with two bodies down the Chief does not declare an Overrun on the lesser, its price set aside: '%s', %s, %d" % [took, str(named), held])
	# BESIDE ANOTHER DECLARED OVERRUN: none; ONCE A FIGHT: none from a caller that has called.
	_pool(s, _const_i(s, "MALICE_CAP"))
	var second: BattleUnit = all[1]
	_as_kind(second, "chief")
	var beside := _special_of(_spend_chosen(s, second))
	chief.intent = {}
	(s.get("_overrun_called") as Array).append(second)
	var again := _special_of(_spend_chosen(s, second))
	(s.get("_overrun_called") as Array).erase(second)
	print("    beside a declared Overrun: '%s'; a caller that has called: '%s'" % [beside, again])
	ok(beside != "malice_overrun", "§2: a second caller declares an Overrun beside one already declared")
	ok(again != "malice_overrun", "§2: a caller that has called this fight declares an Overrun again")
	# A RAISE IS ASKED FIRST: the Shepherd raises the larger body; with its Raise cooling, it overruns.
	var raise := _spend_of(shep, "malice_raise")
	var first := _spend_chosen(s, shep)
	shep.cooldowns[raise.display_name] = 3 if raise != null else 0
	var then := _spend_chosen(s, shep)
	shep.cooldowns = {}
	print("    the Bone Shepherd: '%s' on %s; its Raise cooling: '%s'" % [_special_of(first),
		(first.get("target") as BattleUnit).unit_name if first.get("target") is BattleUnit else "nothing", _special_of(then)])
	ok(raise != null and _special_of(first) == "malice_raise" and first.get("target") == big,
		"§2: the Bone Shepherd does not raise the larger fallen body first: '%s'" % _special_of(first))
	ok(_special_of(then) == "malice_overrun" and then.get("target") == small,
		"§2: with its Raise cooling the Bone Shepherd does not call an Overrun into the lesser body's place: '%s'" % _special_of(then))
	# THE TWO NEVER REACH FOR ONE BODY: the Shepherd's Raise declared on the larger, the Chief's Overrun takes the lesser; with
	# only the larger down, the Chief declares none. THE POOL MUST PAY BOTH: a declared Raise sets aside the health it stands
	# its body up with, so the two bodies are made small enough for the cap to hold that reserve and the Overrun's price (the
	# first run's red: the Raise's reserve left the Chief under the price, and it rallied — the pool's rule, not the exclusion).
	_pool(s, _const_i(s, "MALICE_CAP"))
	big.max_hp = 60
	small.max_hp = 40
	shep.intent = {}
	s.call("_declare_intent", shep)
	var dec_raise: Dictionary = shep.intent.get("spend", {})
	var free_after := int(s.call("_malice_free", chief))
	var ch := _spend_chosen(s, chief)
	var both_ok: bool = _special_of(dec_raise if dec_raise.get("ability") is Ability else {}) == "malice_raise" and dec_raise.get("target") == big \
		and _special_of(ch) == "malice_overrun" and ch.get("target") == small
	small.revive(1.0)
	var only := _special_of(_spend_chosen(s, chief))
	print("    the Shepherd's '%s' on the %s (%d health); %d Malice free beside it; the Chief's '%s' on the %s (%d health); only the larger down: '%s'" % [
		_special_of(dec_raise if dec_raise.get("ability") is Ability else {}), "larger" if dec_raise.get("target") == big else "other",
		big.max_hp, free_after, _special_of(ch), "lesser" if ch.get("target") == small else "other", small.max_hp, only])
	ok(both_ok and only != "malice_overrun", "§2: a declared Raise and an Overrun reach for one fallen body")
	shep.intent = {}
	chief.intent = {}
	second.intent = {}
	_pool(s, 0)


# ── §3 — THE DOOR, DRIVEN ─────────────────────────────────────────────────────

func _s3_the_door(s: Node, built: bool) -> void:
	print("\n§3 — the door: the zone's small body in the fallen one's place, at the back of the order, as strong as any")
	if not built:
		for w in ["§3: no body joins the warband in a fallen one's place — no Overrun", "§3: the called body is not as strong as the opening's — no Overrun",
				"§3: the called body does not come after every unit waiting — no Overrun", "§3: the fallen body is not out of reach — no Overrun"]:
			ok(false, w)
		return
	var all := _all(s)
	var chief: BattleUnit = all[0]
	var opener: BattleUnit = all[1]
	var shep: BattleUnit = all[3]
	var fallen: BattleUnit = all[2]
	var idx := all.find(fallen)
	var n := all.size()
	var layout: Array = (_const(s, "ENEMY_LAYOUTS") as Dictionary)[clampi(n, 1, 6)]
	var spot: Vector2 = layout[idx]
	_as_kind(opener, "whelp")
	_pool(s, _const_i(s, "MALICE_CAP"))
	var spent0 := int((s.get("malice_ledger") as Dictionary).get("spent", 0))
	var pool0 := int(s.get("malice"))
	chief.intent = {}
	s.call("_declare_intent", chief)
	var sp: Dictionary = chief.intent.get("spend", {})
	ok(_special_of(sp if sp.get("ability") is Ability else {}) == "malice_overrun" and sp.get("target") == fallen,
		"§3: the premise — the Chief declares no Overrun into the fallen Raider's place")
	await s.call("_warband_free_spend", chief, sp)
	chief.intent = {}
	all = _all(s)
	var u: BattleUnit = all[idx] if idx < all.size() else null
	var joined := u != null and u != fallen and u.enemy_kind == "whelp" and not u.dead and u.hp == u.max_hp
	print("    the place %d: %s (%s), %d of %d health, %d Attack; the opening's whelp %d health, %d Attack" % [idx,
		u.unit_name if u != null else "nothing", u.enemy_kind if u != null else "", u.hp if u != null else 0, u.max_hp if u != null else 0,
		u.attack if u != null else 0, opener.max_hp, opener.attack])
	ok(joined and all.size() == n, "§3: no Orc Whelp stands whole in the fallen Raider's place, the warband %d bodies: %s" % [n, str(u)])
	if not joined:
		return
	ok(u.max_hp == opener.max_hp and u.attack == opener.attack and opener.max_hp > Enemies.config("whelp")["max_hp"],
		"§3: the called whelp is not as strong as the whelp the opening fielded — %d / %d health, %d / %d Attack" % [u.max_hp, opener.max_hp, u.attack, opener.attack])
	ok(u.position.distance_to(spot) < 0.5, "§3: the called whelp does not stand at the fallen body's spot: %s, not %s" % [str(u.position), str(spot)])
	ok(u.glass_cb.is_valid(), "§3: the called whelp's glass is not wired to the battle (`glass_cb`), as the opening wires every body's")
	var latest := -1.0
	for w in (s.get("heroes") as Array) + all + (s.get("companions") as Array):
		if w != u and not (w as BattleUnit).dead and (w as BattleUnit).next_time < INF:
			latest = maxf(latest, (w as BattleUnit).next_time)
	print("    its first turn at %.2f, the latest of every other unit waiting %.2f" % [u.next_time, latest])
	ok(u.next_time > latest, "§3: the called whelp does not come after every unit waiting: %.2f, the latest %.2f" % [u.next_time, latest])
	ok(not u.intent.is_empty(), "§3: the called whelp declared nothing as it joined")
	ok(pool0 - int(s.get("malice")) == _const_i(s, "MALICE_OVERRUN_PRICE") and int((s.get("malice_ledger") as Dictionary).get("spent", 0)) - spent0 == _const_i(s, "MALICE_OVERRUN_PRICE"),
		"§3: the pool did not pay the Overrun's price: %d → %d" % [pool0, int(s.get("malice"))])
	ok((s.get("_overrun_called") as Array).has(chief), "§3: the caller is not marked as having called this fight")
	var gone := is_instance_valid(fallen) and not fallen.visible and not all.has(fallen) and (s.get("_overrun_gone") as Array).has(fallen)
	ok(gone, "§3: the fallen Raider is not out of the warband, hidden and kept")
	var reach: Array = []
	if bool(s.call("_raise_holds", fallen, shep)):
		reach.append("a Raise")
	if bool(s.call("_overrun_holds", fallen, chief)):
		reach.append("an Overrun")
	for e in all:
		if (s.call("_adjacent_enemies", e) as Array).has(fallen):
			reach.append("%s's neighbour" % (e as BattleUnit).unit_name)
	ok(reach.is_empty(), "§3: the fallen Raider is still found by %s — gone for good" % [reach])
	var raise := _spend_of(shep, "malice_raise")
	_pool(s, _const_i(s, "MALICE_CAP"))
	var sh := _spend_chosen(s, shep)
	ok(raise != null and sh.get("target") != fallen, "§3: the Bone Shepherd declares a Raise on the body an Overrun replaced")
	_pool(s, 0)


# ── §4 — ITS DEATH, AND ONCE A FIGHT ──────────────────────────────────────────

func _s4_death_and_once(s: Node, built: bool) -> void:
	print("\n§4 — the called body's death counts like any other, and a caller calls once a fight")
	if not built:
		for w in ["§4: the called body's death does not fill the pool — no Overrun", "§4: a caller calls twice a fight — no Overrun",
				"§4: under Outpaced the called body does not come after every unit waiting — no Overrun",
				"§4: the called body does not carry the runes' flags of the body it replaced — no Overrun"]:
			ok(false, w)
		return
	var all := _all(s)
	var chief: BattleUnit = all[0]
	var u: BattleUnit = all[2]
	_pool(s, 0)
	var dead0 := u.dead
	_fell(s, u)
	var filled := int(s.get("malice"))
	print("    the called whelp struck down: the pool %d (a kill's worth %d)" % [filled, _const_i(s, "MALICE_PER_KILL")])
	ok(not dead0 and u.dead and filled == _const_i(s, "MALICE_PER_KILL"), "§4: the called whelp's death did not fill the pool a kill's worth: %d" % filled)
	_pool(s, _const_i(s, "MALICE_CAP"))
	var again := _special_of(_spend_chosen(s, chief))
	ok(u.dead and again != "malice_overrun", "§4: the Chief, its warband down again, declares a second Overrun: '%s'" % again)
	var ov := _spend_of(chief, "malice_overrun")
	var before := int(s.get("malice"))
	var at := all.find(u)
	await s.call("_warband_free_spend", chief, {"ability": ov, "target": u, "malice": _const_i(s, "MALICE_OVERRUN_PRICE")})
	chief.cooldowns = {}
	ok(int(s.get("malice")) == before and _all(s)[at] == u, "§4: an Overrun forged onto a caller that has called was bought: the pool %d → %d" % [before, int(s.get("malice"))])
	# THE BACK OF THE ORDER UNDER OUTPACED, AND THE RUNES' FLAGS (the blocks' reader): Outpaced puts the warband first within a span,
	# so the called body's first turn is the span after every unit waiting; and it carries the two flags the opening stamped on the
	# body it replaces. The Chief's once-a-fight mark is taken off for this one drive and the fight's bargain put back after it.
	(s.get("_overrun_called") as Array).erase(chief)
	_run.pending_modifier = "outpaced"
	u.burn_clock_held = true
	u.chill_uncapped = true
	chief.cooldowns = {}
	_pool(s, _const_i(s, "MALICE_CAP"))
	await s.call("_warband_free_spend", chief, {"ability": ov, "target": u, "malice": _const_i(s, "MALICE_OVERRUN_PRICE")})
	_run.pending_modifier = BARGAIN
	chief.cooldowns = {}
	var v: BattleUnit = _all(s)[at]
	var ahead := 0
	var behind: Array = []
	for w in (s.get("heroes") as Array) + _all(s):
		if w == v or (w as BattleUnit).dead or (w as BattleUnit).next_time >= INF:
			continue
		if bool(s.call("_turn_precedes", w, (w as BattleUnit).next_time, v, v.next_time, true)):
			ahead += 1
		else:
			behind.append((w as BattleUnit).unit_name)
	print("    under Outpaced: the called %s's first turn at %.2f, %d units waiting before it, %d after; Long Fuse's flag %s, Deep Cold's %s" % [
		v.enemy_kind, v.next_time, ahead, behind.size(), str(v.burn_clock_held), str(v.chill_uncapped)])
	ok(v != u and ahead > 0 and behind.is_empty(), "§4: under Outpaced the called body does not come after every unit waiting: %s stand behind it" % [behind])
	ok(v != u and v.burn_clock_held and v.chill_uncapped, "§4: the called body does not carry the runes' flags of the body it replaced")
	_pool(s, 0)


# ── §5 — THE TEXTS ────────────────────────────────────────────────────────────

func _s5_the_texts(s: Node, built: bool) -> void:
	print("\n§5 — the texts: one card on every caller, the price off the constant")
	var price := _const_i(s, "MALICE_OVERRUN_PRICE")
	var data: Dictionary = Enemies._load()
	var wrong: Array = []
	var long_lines: Array = []
	var raws := {}
	var read := 0
	for kind in data:
		for a in Enemies.config(String(kind))["abilities"]:
			var ab: Ability = a
			if String(ab.special) != "malice_overrun":
				continue
			read += 1
			var raw := ""
			for a0 in data[kind]["abilities"]:
				if String(a0.get("special", "")) == "malice_overrun":
					raw = String(a0.get("description", ""))
			raws[raw] = true
			if not raw.contains("{=Battle.MALICE_OVERRUN_PRICE}") or not ab.description.contains("%d Malice" % price):
				wrong.append("%s: '%s'" % [kind, ab.description.replace("\n", " ")])
			for l in ab.description.split("\n"):
				if String(l).length() > CEILING:
					long_lines.append(l)
	print("    CHECKED %d cards, %d texts among them" % [read, raws.size()])
	# One row on every caller: the elites are read move by move against the Chief's list, so the body is named when it joins.
	ok(read == RULED_HOLDERS and wrong.is_empty() and raws.size() == 1, "§5: the callers' cards are not one text with the price off the constant: %s (%d texts)" % [wrong, raws.size()])
	ok(long_lines.is_empty(), "§5: a card's line runs past %d characters: %s" % [CEILING, long_lines])
	var words := String(s.call("_malice_words")).replace("\n", " ") if built else ""
	ok(words.contains("an Overrun %d" % price), "§5: the pool's hover does not state the Overrun's price off the constant: '%s'" % words.left(240))
	var sentence := "An Overrun calls the zone's own small body into a fallen body's place, at the back of the turn order, once a caller a fight, for %d Malice." % price
	ok(_flat(_block(_doc("res://docs/state.md"), SPENDS_HEAD)).contains(sentence), "§5: the state does not state what an Overrun buys and costs off the constant: '%s'" % sentence)
	ok(_untagged(_doc("res://docs/master.html")).contains(sentence), "§5: the master document does not state what an Overrun buys and costs off the constant: '%s'" % sentence)


# ── §6 — THE PLAYER's FILES ───────────────────────────────────────────────────

func _s6_the_players_files() -> void:
	print("\n§6 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§6: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
