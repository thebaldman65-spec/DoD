# BATCH KT — THE HOLLOW CROWN IS BUILT TO ITS STRATEGY: HEED THE EDICT (the designer's ruling at KT, JW §0's value).
#
# What this gate asserts, section by section (`docs/reports/KT.md` has the working):
#
#   §1  THE DATA: the Crown holds Royal Edict — its own special, the ruled cooldown, a self-cast, Regalia's delay, at every rung — and
#       no other kind does; the toll's figure is the designer's; the move's words read it through its token; the Crown's
#       other six moves are as they stood.
#   §2  THE EDICT LAID: its cast sets the issuer's field and draws a display chip, never a status, and the Edict stands.
#   §3  THE TOLL, DRIVEN through `_resolve`: under an Edict an ability a hero uses costs that hero the share of its maximum
#       health; its basic attack costs nothing; with no Edict nothing; the price never fells; a counter pays nothing; a
#       Branded hero pays both.
#   §4  THE LAPSE: the Edict ends at its issuer's next turn — the call stands in the turn-start block, above the lost-turn
#       branches — and with its issuer's fall.
#   §5  THE CHOICE: the Crown issues the Edict whenever it is ready and none stands, ahead of Regalia and under a taunt too
#       (KT's reading, KL's shape); not while one stands, not while it cools (a taunted Crown then strikes); a Break throws a
#       declared Edict away unspent; under the Long Silence a spent Edict is passed by.
#   §6  THE BOT (a POLICY, DV41): while an Edict stands every hero's pick is its basic attack; with none, the policy picks nothing.
#   §7  THE RECORD: `CLAUDE.md`'s boss-strategy block names the Crown in a bullet built to the value, and none owed.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the fight is the right difficulty — the figures are
# the designer's first guesses, and balancing waits until the core systems are in — or whether a player reads the Edict in
# time; the sim's figures test the code only. Nor a live turn loop: §4 reads the lapse's call where the loop makes it and
# drives the function it calls.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const BOSS := "hollow_crown"
const EDICT := "Royal Edict"
const FOE := {"type": "endboss", "theme": "The Hollow Crown", "enemies": ["hollow_crown"]}
const SCRATCH_PROFILE := "user://kt_profile.json"
const SCRATCH_RELICS := "user://kt_relics.json"
# The designer's figures (*Heed the Edict*), held here as the ruling: the toll's share and the move's cooldown.
const RULED_PCT := 0.15
const RULED_COOLDOWN := 3
# The Crown's six other moves as they stood before KT, which the ruling kept: damage, Break damage, cooldown, rung.
const KEPT := {"Crown of Thorns": [46, 30, 0, 1], "Hollow Wail": [20, 22, 2, 1], "Regalia": [0, 0, 0, 1],
	"Sundering Decree": [34, 48, 0, 2], "The Long Dark": [30, 26, 4, 3], "Entrench": [0, 0, 3, 1]}
const BLOCK_HEAD := "## STANDING DESIGN RULE — EVERY BOSS FIGHT HAS A STRATEGY SPECIFIC TO IT"
const BUILT_WORDS := "BUILT TO IT"
const OWED_WORDS := "RULED, NOT BUILT"
const LAPSE_CALL := "if u.edict_standing:\n\t\t\t_edict_lapse(u)"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH KT — THE HOLLOW CROWN: HEED THE EDICT")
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
	await _s2_laid()
	await _s3_toll()
	await _s5_choice()
	await _s6_bot()
	await _s4_lapse()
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


func _battle() -> Node:
	_new_run()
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


func _pct(s: Node) -> float:
	# BATCH LR: the battle node's script is `battle_scene.gd`, whose own constant map is empty; the door merges the chain.
	return float(preload("res://battle_source.gd").constant_map(s.get_script()).get("EDICT_PCT", -1.0))


# The toll a hero of `max_hp` pays — the door's own arithmetic, held here to read the door against.
func _toll(max_hp: int, pct: float) -> int:
	return maxi(int(round(max_hp * pct)), 1)


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the Crown holds Royal Edict at every rung, and nothing else does; its other six moves as they stood")
	var data: Dictionary = Enemies._load()
	var rec: Dictionary = data.get(BOSS, {})
	var ed := {}
	var regalia := {}
	for a in (rec.get("abilities", []) as Array):
		if String((a as Dictionary).get("display_name", "")) == EDICT:
			ed = a
		if String((a as Dictionary).get("display_name", "")) == "Regalia":
			regalia = a
	ok(not ed.is_empty(), "§1: the Crown holds no %s" % EDICT)
	ok(String(ed.get("special", "")) == "royal_edict" and String(ed.get("target", "")) == "ally",
		"§1: Royal Edict's special is %s, its target %s — want royal_edict, ally (a self-cast)" % [str(ed.get("special")), str(ed.get("target"))])
	ok(int(ed.get("cooldown", 0)) == RULED_COOLDOWN, "§1: Royal Edict cools %d — the ruling is %d" % [int(ed.get("cooldown", 0)), RULED_COOLDOWN])
	ok(not ed.has("rung") and not ed.has("damage") and not ed.has("pressure") and not ed.has("applies_status"),
		"§1: Royal Edict carries a rung, a blow or a status: %s" % str(ed.keys()))
	ok(float(ed.get("delay", -1.0)) == float(regalia.get("delay", -2.0)),
		"§1: Royal Edict's delay %s is not Regalia's %s (a figure parked until balancing)" % [str(ed.get("delay")), str(regalia.get("delay"))])
	for r in [1, 2, 3]:
		var names: Array = (Enemies.config(BOSS, r)["abilities"] as Array).map(func(x): return (x as Ability).display_name)
		ok(names.has(EDICT), "§1: rung %d's Crown holds no Royal Edict: %s" % [r, str(names)])
	var others: Array = []
	var moves := 0
	for k in data:
		for a in ((data[k] as Dictionary).get("abilities", []) as Array):
			moves += 1
			if String((a as Dictionary).get("special", "")) == "royal_edict" and String(k) != BOSS:
				others.append(String(k))
	ok(others.is_empty(), "§1: other kinds carry the Edict: %s" % str(others))
	for name in KEPT:
		var v := {}
		for a in (rec.get("abilities", []) as Array):
			if String((a as Dictionary).get("display_name", "")) == name:
				v = a
		var kept: Array = KEPT[name]
		ok(not v.is_empty() and int(v.get("damage", 0)) == kept[0] and int(v.get("pressure", 0)) == kept[1]
			and int(v.get("cooldown", 0)) == kept[2] and int(v.get("rung", 1)) == kept[3],
			"§1: the Crown's %s moved: %s" % [name, str([v.get("damage"), v.get("pressure"), v.get("cooldown"), v.get("rung")])])
	var loaded: Ability = null
	for a in (Enemies.config(BOSS).get("abilities", []) as Array):
		if (a as Ability).display_name == EDICT:
			loaded = a
	var words := loaded.description if loaded != null else ""
	ok(words.contains("%d%% of its maximum health" % int(round(RULED_PCT * 100))) and not words.contains("{="),
		"§1: Royal Edict's words do not read the figure through its token: '%s'" % words)
	var long: Array = Array(words.split("\n")).filter(func(l): return String(l).length() > 44)
	ok(long.is_empty(), "§1: Royal Edict's words cross the 44-character line: %s" % str(long))
	print("    CHECKED %d kinds, %d moves: the Edict's data, its rungs, no other carrier, its words, the six kept" % [data.size(), moves])


# ── §2 — THE EDICT LAID ──────────────────────────────────────────────────────

func _s2_laid() -> void:
	print("\n§2 — the Edict's cast sets its issuer's field and draws a display chip; the Edict stands")
	var s: Node = await _battle()
	var c := _kind(s, BOSS)
	ok(c != null and c.is_boss, "§2: the fight fielded no Crown")
	if c == null:
		return
	var ed := _move(c, EDICT)
	ok(ed != null and ed.special == "royal_edict" and ed.target == Ability.Target.ALLY, "§2: the spawned Crown holds no Royal Edict cast on its own side")
	if ed == null:
		return
	ok(absf(_pct(s) - RULED_PCT) < 0.0001, "§2: the toll's figure is %s — the ruling is %s" % [str(_pct(s)), str(RULED_PCT)])
	ok(not c.edict_standing and not bool(s.call("_edict_stands")) and not c.has_display_chip("royal_edict"),
		"§2: an Edict stood before any was issued")
	await s.call("_resolve", c, ed, c, "good")
	ok(c.edict_standing, "§2: the cast left the Crown's edict_standing false")
	ok(bool(s.call("_edict_stands")), "§2: the cast left no Edict standing")
	ok(c.has_display_chip("royal_edict"), "§2: the Crown wears no Edict chip")
	ok(not c.has_status("royal_edict") and (s.call("_dispellable_buffs", c) as Array).filter(
		func(x): return String((x as Dictionary).get("id", "")) == "royal_edict").is_empty(),
		"§2: the Edict is a status, or a dispel would lift it — it is a display chip")
	print("    CHECKED the field %s, the chip %s, standing %s" % [str(c.edict_standing), str(c.has_display_chip("royal_edict")), str(s.call("_edict_stands"))])


# ── §3 — THE TOLL ────────────────────────────────────────────────────────────

func _s3_toll() -> void:
	print("\n§3 — under the Edict an ability costs its hero the share of its maximum health; the basic attack costs nothing")
	var s: Node = await _battle()
	var c := _kind(s, BOSS)
	var mg := _hero(s, "mage")
	if c == null or mg == null:
		ok(false, "§3: the fight fielded no Crown or no Mage")
		return
	var ed := _move(c, EDICT)
	var ward := _move(mg, "Nexus Ward")
	var bolt: Ability = mg.abilities[0]
	ok(ward != null and ward != bolt, "§3: the Mage holds no Nexus Ward beside the basic")
	if ward == null or ed == null:
		return
	# THE CASTER's HEALTH MOVES BY THE TOLL ALONE: Nexus Ward wards and deals nothing, and the Mage's basic is a ranged bolt the
	# Crown cannot parry, so every figure below is the door's work, never a coin (HR §6).
	print("    the Mage is ranged (%s): the Crown cannot parry the bolt; Nexus Ward deals nothing" % str(mg.is_ranged))
	var want := _toll(mg.max_hp, RULED_PCT)
	await s.call("_resolve", c, ed, c, "good")
	mg.hp = mg.max_hp
	mg.resource = mg.max_resource
	await s.call("_resolve", mg, ward, mg, "good")
	ok(mg.max_hp - mg.hp == want, "§3: Nexus Ward under the Edict cost the Mage %d health — want %d" % [mg.max_hp - mg.hp, want])
	mg.hp = mg.max_hp
	await s.call("_resolve", mg, bolt, c, "good")
	ok(mg.hp == mg.max_hp, "§3: the basic attack under the Edict cost the Mage %d health — want none" % (mg.max_hp - mg.hp))
	mg.hp = mg.max_hp
	await s.call("_resolve", mg, ward, mg, "good", true)
	ok(mg.hp == mg.max_hp, "§3: a counter under the Edict cost the Mage %d health — want none" % (mg.max_hp - mg.hp))
	mg.hp = 2
	await s.call("_resolve", mg, ward, mg, "good")
	ok(mg.hp == 1 and not mg.dead, "§3: the toll from 2 health left %d, dead %s — want 1, standing (the price never fells)" % [mg.hp, str(mg.dead)])
	# A Branded hero pays both prices, each the share of the same maximum.
	var brand := float(preload("res://battle_source.gd").constant_map(s.get_script()).get("BRAND_PCT", 0.0))
	mg.hp = mg.max_hp
	s.call("_apply_status", mg, "branded", 3, 0, 0, c)
	await s.call("_resolve", mg, ward, mg, "good")
	ok(mg.has_status("branded") and mg.max_hp - mg.hp == want + _toll(mg.max_hp, brand),
		"§3: Branded under the Edict cost %d — want %d (the Edict's %d and the Brand's %d)" % [mg.max_hp - mg.hp, want + _toll(mg.max_hp, brand), want, _toll(mg.max_hp, brand)])
	mg.remove_status("branded")
	# NO EDICT, NO TOLL.
	s.call("_edict_lapse", c)
	mg.hp = mg.max_hp
	await s.call("_resolve", mg, ward, mg, "good")
	ok(mg.hp == mg.max_hp, "§3: with no Edict standing Nexus Ward cost the Mage %d health — want none" % (mg.max_hp - mg.hp))
	mg.hp = mg.max_hp
	print("    CHECKED the toll %d of %d maximum health, the basic, a counter, the floor, Branded beside it, no Edict" % [want, mg.max_hp])


# ── §4 — THE LAPSE ───────────────────────────────────────────────────────────

func _s4_lapse() -> void:
	print("\n§4 — the Edict ends at its issuer's next turn, in the turn-start block, and with its issuer's fall")
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var at := src.find(LAPSE_CALL)
	var stun_at := src.find("is stunned and loses their turn")
	var froze_at := src.find("is frozen solid and loses their turn")
	var fk_at := src.find("u.free_action_taken = false")
	ok(at > 0 and src.count(LAPSE_CALL) == 1, "§4: the turn-start block makes no lapse call (or makes it twice)")
	ok(at > fk_at and fk_at > 0 and at < stun_at and at < froze_at,
		"§4: the lapse call is not in the turn-start block above the lost-turn branches (at %d; FK %d, stunned %d, frozen %d)" % [at, fk_at, stun_at, froze_at])
	var s: Node = await _battle()
	var c := _kind(s, BOSS)
	if c == null:
		ok(false, "§4: the fight fielded no Crown")
		return
	var ed := _move(c, EDICT)
	await s.call("_resolve", c, ed, c, "good")
	ok(bool(s.call("_edict_stands")), "§4: the cast left no Edict standing")
	s.call("_edict_lapse", c)
	ok(not c.edict_standing and not bool(s.call("_edict_stands")) and not c.has_display_chip("royal_edict"),
		"§4: the lapse left the field %s, standing %s, the chip %s — want all gone" % [str(c.edict_standing), str(s.call("_edict_stands")), str(c.has_display_chip("royal_edict"))])
	# THE FALL ENDS IT (last, as a fall ends the fight).
	await s.call("_resolve", c, ed, c, "good")
	c.hp = 0
	c._die()
	ok(not c.edict_standing and not bool(s.call("_edict_stands")), "§4: the Crown fell and its Edict stands %s — want ended" % str(s.call("_edict_stands")))
	print("    CHECKED the call's place, the lapse, the fall")


# ── §5 — THE CHOICE ──────────────────────────────────────────────────────────

func _chosen(s: Node, c: BattleUnit) -> Ability:
	var act: Dictionary = s.call("_choose_enemy_action", c, 1)
	return act.get("ability") if not act.is_empty() else null


func _s5_choice() -> void:
	print("\n§5 — the Crown issues the Edict when it is ready and none stands, ahead of Regalia and under a taunt too; a Break throws a declared one away unspent")
	var s: Node = await _battle()
	var c := _kind(s, BOSS)
	var w := _hero(s, "warrior")
	if c == null or w == null:
		ok(false, "§5: the fight fielded no Crown or no Warrior")
		return
	var ed := _move(c, EDICT)
	var regalia := _move(c, "Regalia")
	var nm := func(a: Ability) -> String: return a.display_name if a != null else "nothing"
	c.cooldowns.erase(EDICT)
	c.remove_status("shielded")
	var got := _chosen(s, c)
	ok(got == ed, "§5: with Royal Edict and Regalia both ready the Crown chose %s — want Royal Edict" % nm.call(got))
	c.edict_standing = true
	got = _chosen(s, c)
	ok(got != ed and got == regalia, "§5: with an Edict standing and no ward the Crown chose %s — want Regalia, not a second Edict" % nm.call(got))
	c.edict_standing = false
	c.start_cooldown(ed)
	got = _chosen(s, c)
	ok(got != ed and got == regalia, "§5: with the Edict cooling and no ward the Crown chose %s — want Regalia" % nm.call(got))
	# UNDER A TAUNT (KT's reading, KL's shape): the Edict is issued; a taunt draws the blows and holds back the support half.
	c.cooldowns.erase(EDICT)
	s.call("_apply_status", c, "mocked", 2, (s.get("heroes") as Array).find(w), 0, w)
	got = _chosen(s, c)
	ok(c.has_status("mocked") and got == ed, "§5: a taunted Crown with the Edict ready chose %s — want Royal Edict (issued under a taunt)" % nm.call(got))
	c.start_cooldown(ed)
	got = _chosen(s, c)
	ok(got != null and got != ed and got != regalia and got.damage > 0, "§5: a taunted Crown with the Edict cooling chose %s — want a blow" % nm.call(got))
	c.remove_status("mocked")
	# THE LONG SILENCE (the close-read's L2): a spent Edict is passed by, and the Crown chooses on — here Regalia, unspent.
	c.cooldowns.erase(EDICT)
	c.mod_silence = true
	c.silence_spent[EDICT] = true
	got = _chosen(s, c)
	ok(got != ed and got == regalia, "§5: under the Long Silence a spent Edict was chosen again (%s) — want Regalia, the Crown choosing on" % nm.call(got))
	c.mod_silence = false
	c.silence_spent.erase(EDICT)
	# A BREAK THROWS A DECLARED EDICT AWAY UNSPENT (KT's reading, unlike the Tyrant's Verdict): no cooldown starts, so it is chosen again.
	c.cooldowns.erase(EDICT)
	c.intent = {"ability": ed, "target": c, "support": true, "message": "", "logs": []}
	s.call("_discard_intent", c, "broken")
	got = _chosen(s, c)
	ok(c.intent.is_empty() and not c.cooldowns.has(EDICT) and got == ed,
		"§5: a Break threw the declared Edict away — cooling %s, chosen next %s — want unspent and chosen again" % [str(c.cooldowns.has(EDICT)), nm.call(got)])
	print("    CHECKED ready, standing, cooling, the taunt both ways, the Long Silence, the Break")


# ── §6 — THE BOT ─────────────────────────────────────────────────────────────

func _s6_bot() -> void:
	print("\n§6 — while an Edict stands every hero's pick is its basic attack (a POLICY, DV41)")
	var s: Node = await _battle()
	var c := _kind(s, BOSS)
	if c == null:
		ok(false, "§6: the fight fielded no Crown")
		return
	var heroes := _heroes(s)
	for h in heroes:
		ok((s.call("_bot_edict_pick", h) as Array).is_empty(), "§6: with no Edict standing the policy picked for %s" % h.unit_name)
	await s.call("_resolve", c, _move(c, EDICT), c, "good")
	var basics := 0
	for h in heroes:
		var hu := h as BattleUnit
		hu.resource = hu.max_resource
		var pick: Array = s.call("_autoplay_pick", hu)
		var is_basic: bool = not pick.is_empty() and pick[0] == hu.abilities[0] and pick[1] is BattleUnit and not (pick[1] as BattleUnit).is_hero
		if is_basic:
			basics += 1
		ok(is_basic, "§6: under the Edict %s picked %s — want its basic attack at a foe" % [hu.unit_name, (pick[0] as Ability).display_name if not pick.is_empty() else "nothing"])
	print("    CHECKED %d heroes: %d picked the basic under the Edict" % [heroes.size(), basics])


# ── §7 — THE RECORD ──────────────────────────────────────────────────────────

func _s7_record() -> void:
	print("\n§7 — CLAUDE.md names the Crown built to the boss-strategy value")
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
