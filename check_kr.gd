# BATCH KR — THE ASH-WROUGHT TYRANT IS BUILT TO ITS STRATEGY: BREAK THE VERDICT (the designer's ruling at KR, JW §0's value).
#
# What this gate asserts, section by section (`docs/reports/KR.md` has the working):
#
#   §1  THE DATA: the Tyrant's Verdict lands on every ally and carries `overheat` at the designer's figure; its other figures
#       stand as they stood; no other move of any kind carries `overheat`; `Ability` declares the field.
#   §2  THE DOOR, DRIVEN: while the Verdict is the Tyrant's declaration, the Break damage a blow lays on it is raised by the
#       share once, after Constitution and Breaking Darkness — not while another move is declared, nor with none, nor on a hero
#       whose declaration were the Verdict; the reducers that reach an enemy (Muffled, Deadened) still answer it.
#   §3  THE CHIP, DRIVEN: written through the one funnel (`_refresh_intent_plate`), a display chip — never a status — laid with
#       the declaration, its tag read off the move, its words naming the move and the figure; lifted when the declaration is
#       thrown away, re-read on the body's turn or replaced; laid in a sim too.
#   §4  A BREAK SPENDS IT: thrown away by the Broken branch, the Verdict's cooldown starts and the body cannot declare it again;
#       a stun throws it away unspent; a Break spends no move that does not overheat. The Broken branch calls the door.
#   §5  THE BLOW: the Verdict as declared lands on every living ally — each hero and each companion — and lays its Sunder.
#   §6  THE BOT (a POLICY, DV39): while the Verdict is declared the bot's mark pool is the Tyrant alone, and every hero's bot
#       pick that aims at the warband aims at it; with nothing declared the pool is every pickable body.
#   §7  THE RECORD: `CLAUDE.md`'s boss-strategy block names the Tyrant in a bullet built to the value, and in no owed bullet.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether the fight is the right difficulty — the figure is
# the designer's, and balancing waits until the core systems are in — or whether a player reads the chip and saves Break for
# it; the sim's figures test the code only. Nor the Broken branch in a live turn loop: §4 drives the door it calls and reads
# the call at source.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENG4 := ["bloodrage", "overburn", "mercy", "pack"]
const BOSS := "ash_tyrant"
const MOVE := "Tyrant's Verdict"
const FOE := {"type": "boss", "theme": "Boss Escort", "enemies": ["ash_tyrant", "shieldmaster", "totemist"]}
const SCRATCH_PROFILE := "user://kr_profile.json"
const SCRATCH_RELICS := "user://kr_relics.json"
# The designer's figure (*Break the Verdict*), held here as the ruling.
const RULED := 0.5
# The Verdict's figures as they stood before KR, which the ruling kept: damage, Break damage, cooldown, cost, Sunder's turns
# and chance.
const KEPT := {"damage": 44, "pressure": 40, "cooldown": 2, "cost": 20, "turns": 2, "chance": 0.7}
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
	print("BATCH KR — THE ASH-WROUGHT TYRANT: BREAK THE VERDICT")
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
	await _s2_door()
	await _s3_chip()
	await _s4_spent()
	await _s5_blow()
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


func _tyrant(s: Node) -> BattleUnit:
	for e in s.get("enemies"):
		if (e as BattleUnit).unit_name == Enemies.unit_name(BOSS):
			return e
	return null


func _move(u: BattleUnit, name: String) -> Ability:
	for a in u.abilities:
		if (a as Ability).display_name == name:
			return a
	return null


# Write `ab` as `u`'s declaration through the one funnel, as `_declare_intent` writes one.
func _declare(s: Node, u: BattleUnit, ab: Ability) -> void:
	u.intent = {} if ab == null else {"ability": ab, "target": null, "turns": 1, "support": false, "malice": 0,
		"message": "", "logs": [], "category": String(s.call("_intent_category", u, ab))}
	s.call("_refresh_intent_plate", u)


# The Break damage one 100-damage blow carrying 40 lays, the body's health, meter and Broken state put back after.
func _blow_bd(u: BattleUnit) -> int:
	var before := u.hp
	u.pressure = 0
	u.broken = false
	u.broken_pending = false
	var bd := int(u.take_hit(100, 40)["bd"])
	u.hp = before
	u.pressure = 0
	u.broken = false
	u.broken_pending = false
	return bd


func _raised(cold: int, share: float) -> int:
	return cold + int(round(cold * share))


# ── §1 — THE DATA ────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the Verdict lands on every ally and carries the designer's figure; nothing else carries the field")
	var data: Dictionary = Enemies._load()
	var v := {}
	for a in ((data.get(BOSS, {}) as Dictionary).get("abilities", []) as Array):
		if String((a as Dictionary).get("display_name", "")) == MOVE:
			v = a
	ok(not v.is_empty(), "§1: the Tyrant holds no %s" % MOVE)
	ok(bool(v.get("aoe", false)), "§1: the Verdict does not land on every ally")
	ok(is_equal_approx(float(v.get("overheat", 0.0)), RULED), "§1: the Verdict's overheat is %s — the ruling is %s" % [str(v.get("overheat", "absent")), str(RULED)])
	ok(String(v.get("special", "")) == "", "§1: the Verdict carries a special (%s) — it is an ordinary declared move" % String(v.get("special", "")))
	var st: Dictionary = v.get("applies_status", {})
	ok(int(v.get("damage", -1)) == KEPT["damage"] and int(v.get("pressure", -1)) == KEPT["pressure"]
		and int(v.get("cooldown", -1)) == KEPT["cooldown"] and int(v.get("cost", -1)) == KEPT["cost"],
		"§1: the Verdict's damage, Break damage, cooldown or cost moved: %s" % str([v.get("damage"), v.get("pressure"), v.get("cooldown"), v.get("cost")]))
	ok(String(st.get("id", "")) == "sunder" and int(st.get("turns", -1)) == KEPT["turns"]
		and is_equal_approx(float(v.get("status_chance", -1.0)), KEPT["chance"]),
		"§1: the Verdict's Sunder moved: %s at %s" % [str(st), str(v.get("status_chance"))])
	var others: Array = []
	var moves := 0
	for k in data:
		for a in ((data[k] as Dictionary).get("abilities", []) as Array):
			moves += 1
			if (a as Dictionary).has("overheat") and not (String(k) == BOSS and String((a as Dictionary).get("display_name", "")) == MOVE):
				others.append("%s's %s" % [k, (a as Dictionary).get("display_name", "")])
	ok(others.is_empty(), "§1: moves other than the Verdict carry overheat: %s" % str(others))
	# Read with `get`, so a field undeclared reads null and the arm fails rather than throws.
	var mk: Variant = Ability.make({"overheat": 0.25}).get("overheat")
	var mk0: Variant = Ability.make({}).get("overheat")
	ok(mk != null and is_equal_approx(float(mk), 0.25), "§1: Ability does not declare overheat — make() drops the key")
	ok(mk0 != null and float(mk0) == 0.0, "§1: an ability with no overheat reads %s" % str(mk0))
	print("    CHECKED %d kinds, %d moves: the Verdict's figure, its kept figures, no other carrier, the field" % [data.size(), moves])


# ── §2 — THE DOOR ────────────────────────────────────────────────────────────

func _s2_door() -> void:
	print("\n§2 — while the Verdict is declared, the Break damage that reaches the Tyrant lands the share harder")
	var s: Node = await _battle()
	var t := _tyrant(s)
	ok(t != null and t.is_boss, "§2: the fight fielded no Tyrant")
	if t == null:
		return
	var verdict := _move(t, MOVE)
	var cleave := _move(t, "Cinder Cleave")
	ok(verdict != null and cleave != null, "§2: the spawned Tyrant holds no Verdict or no Cinder Cleave")
	if verdict == null or cleave == null:
		return
	ok(is_equal_approx(verdict.overheat, RULED), "§2: the spawned Verdict's overheat is %.3f — want %.3f" % [verdict.overheat, RULED])
	_declare(s, t, null)
	var none := _blow_bd(t)
	_declare(s, t, cleave)
	var other := _blow_bd(t)
	_declare(s, t, verdict)
	ok(is_equal_approx(t.overheat_share(), RULED), "§2: the Tyrant's share with the Verdict declared is %.3f" % t.overheat_share())
	var hot := _blow_bd(t)
	print("    a blow's Break damage on the Tyrant: %d with nothing declared, %d with Cinder Cleave, %d with the Verdict" % [none, other, hot])
	ok(none > 0 and other == none, "§2: with Cinder Cleave declared the blow laid %d, with nothing %d — want the same, and more than 0" % [other, none])
	ok(hot == _raised(none, RULED), "§2: with the Verdict declared the blow laid %d — want %d, the share once" % [hot, _raised(none, RULED)])
	# THE FIGURE IS READ OFF THE MOVE: a moved share moves the Break.
	verdict.overheat = 0.2
	var hot2 := _blow_bd(t)
	verdict.overheat = RULED
	ok(hot2 == _raised(none, 0.2), "§2: at a 0.2 share the blow laid %d — want %d; the door does not read the move" % [hot2, _raised(none, 0.2)])
	# AFTER BREAKING DARKNESS, COMPOUNDED.
	t.add_status("breaking_darkness", "Breaking Darkness", "Dk!", Color.WHITE, 3, "", 25)
	_declare(s, t, null)
	var dk := _blow_bd(t)
	_declare(s, t, verdict)
	var dk_hot := _blow_bd(t)
	t.remove_status("breaking_darkness")
	ok(dk > none and dk_hot == _raised(dk, RULED), "§2: under Breaking Darkness the blow laid %d cold and %d hot — want %d hot" % [dk, dk_hot, _raised(dk, RULED)])
	# THE REDUCERS THAT REACH AN ENEMY STILL ANSWER IT: Muffled after the raise, Deadened whole.
	var was_mult: int = t.mod_bd_mult
	t.mod_bd_mult = 50
	var muffled := _blow_bd(t)
	t.mod_bd_mult = was_mult
	ok(muffled == _raised(none, RULED) * 50 / 100, "§2: Muffled on the Overheated Tyrant laid %d — want %d, the reducer after the raise" % [muffled, _raised(none, RULED) * 50 / 100])
	var was_nb: bool = t.mod_no_break
	t.mod_no_break = true
	var dead_bd := _blow_bd(t)
	t.mod_no_break = was_nb
	ok(dead_bd == 0, "§2: Deadened on the Overheated Tyrant laid %d — want 0" % dead_bd)
	# A HERO NEVER: a hero whose declaration were the Verdict takes no share.
	var h: BattleUnit = (s.get("heroes") as Array)[0]
	h.intent = {"ability": verdict}
	ok(h.overheat_share() == 0.0, "§2: a hero holding the Verdict as a declaration reads a share of %.3f" % h.overheat_share())
	h.intent = {}
	_declare(s, t, null)
	print("    CHECKED nothing, another move, the Verdict, a moved share, Breaking Darkness, Muffled, Deadened, a hero")


# ── §3 — THE CHIP ────────────────────────────────────────────────────────────

func _s3_chip() -> void:
	print("\n§3 — the chip follows the declaration through the one funnel")
	var s: Node = await _battle()
	var t := _tyrant(s)
	var verdict := _move(t, MOVE) if t != null else null
	if verdict == null:
		ok(false, "§3: the fight fielded no Tyrant holding the Verdict")
		return
	_declare(s, t, null)
	ok(not t.has_display_chip("overheated"), "§3: the Tyrant wears Overheated with nothing declared")
	_declare(s, t, verdict)
	var chip: Dictionary = t.display_chip("overheated")
	ok(not chip.is_empty(), "§3: the Verdict declared laid no Overheated chip")
	ok(not t.has_status("overheated"), "§3: Overheated is a status — a dispel could take it")
	ok(String(chip.get("short", "")) == "+%d%%" % int(round(RULED * 100.0)), "§3: the chip's tag is %s" % String(chip.get("short", "")))
	ok(String(chip.get("desc", "")).contains(MOVE) and String(chip.get("desc", "")).contains("%d%%" % int(round(RULED * 100.0))),
		"§3: the chip's words do not name the move and the figure: %s" % String(chip.get("desc", "")))
	# THE TAG IS READ OFF THE MOVE.
	verdict.overheat = 0.3
	s.call("_refresh_intent_plate", t)
	ok(String(t.display_chip("overheated").get("short", "")) == "+30%", "§3: at a 0.3 share the tag reads %s — not read off the move" % String(t.display_chip("overheated").get("short", "")))
	verdict.overheat = RULED
	s.call("_refresh_intent_plate", t)
	# LIFTED: thrown away, re-read on the body's turn, replaced.
	s.call("_discard_intent", t, "stunned")
	ok(not t.has_display_chip("overheated"), "§3: the chip stood after the declaration was thrown away")
	_declare(s, t, verdict)
	var decl: Dictionary = s.call("_revalidate_intent", t)
	ok(not t.has_display_chip("overheated"), "§3: the chip stood after the body's turn re-read the declaration")
	ok(decl.get("ability") == verdict, "§3: the re-read declaration is %s — want the Verdict, to resolve" % str(decl.get("ability")))
	_declare(s, t, verdict)
	_declare(s, t, _move(t, "Cinder Cleave"))
	ok(not t.has_display_chip("overheated"), "§3: the chip stood after the declaration was replaced")
	# IN A SIM TOO: the funnel returns early in a sim, and the chip is read above that return.
	var was_sim: bool = s.get("sim")
	s.set("sim", true)
	_declare(s, t, verdict)
	var in_sim := t.has_display_chip("overheated")
	_declare(s, t, null)
	var lifted_in_sim := not t.has_display_chip("overheated")
	s.set("sim", was_sim)
	ok(in_sim and lifted_in_sim, "§3: in a sim the chip was laid %s and lifted %s — want both" % [str(in_sim), str(lifted_in_sim)])
	print("    CHECKED laid, tag and words off the move, a moved share, thrown away, re-read, replaced, a sim")


# ── §4 — A BREAK SPENDS IT ───────────────────────────────────────────────────

func _s4_spent() -> void:
	print("\n§4 — a Break throws the Verdict away and spends it; a stun throws it away unspent")
	var s: Node = await _battle()
	var t := _tyrant(s)
	var verdict := _move(t, MOVE) if t != null else null
	var cleave := _move(t, "Cinder Cleave") if t != null else null
	if verdict == null or cleave == null:
		ok(false, "§4: the fight fielded no Tyrant holding the Verdict and Cinder Cleave")
		return
	t.cooldowns = {}
	_declare(s, t, verdict)
	s.call("_discard_intent", t, "stunned")
	ok(int(t.cooldowns.get(MOVE, 0)) == 0, "§4: a stun spent the Verdict — its cooldown reads %d" % int(t.cooldowns.get(MOVE, 0)))
	_declare(s, t, verdict)
	s.call("_discard_intent", t, "broken")
	ok(t.intent.is_empty() and not t.has_display_chip("overheated"), "§4: the Broken discard left a declaration or the chip")
	ok(int(t.cooldowns.get(MOVE, 0)) == verdict.cooldown + 1, "§4: after a Break the Verdict's cooldown reads %d — want %d, spent as a cast" % [int(t.cooldowns.get(MOVE, 0)), verdict.cooldown + 1])
	ok(not bool(s.call("_intent_ability_usable", t, verdict)), "§4: the spent Verdict is still usable")
	t.resource = t.max_resource
	for i in 6:
		s.call("_declare_intent", t)
		ok(t.intent.get("ability") != verdict, "§4: the Tyrant declared the spent Verdict again (try %d)" % i)
	t.cooldowns = {}
	_declare(s, t, cleave)
	s.call("_discard_intent", t, "broken")
	ok(int(t.cooldowns.get("Cinder Cleave", 0)) == 0, "§4: a Break spent Cinder Cleave, which does not overheat")
	_declare(s, t, null)
	# THE BROKEN BRANCH CALLS THE DOOR, as written: the source line the turn loop reaches when a Broken body's turn comes.
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var at := src.find("if u.broken_pending:\n\t\t\tu.broken_pending = false")
	ok(at >= 0 and src.substr(at, 400).contains("_discard_intent(u, \"broken\")"), "§4: the turn loop's Broken branch no longer calls _discard_intent(u, \"broken\")")
	print("    CHECKED a stun unspent, a Break spent, the re-declaration, a move that does not overheat, the branch's call")


# ── §5 — THE BLOW ────────────────────────────────────────────────────────────

func _s5_blow() -> void:
	print("\n§5 — the Verdict lands on every living ally, companions with the heroes, and lays its Sunder")
	var s: Node = await _battle()
	var t := _tyrant(s)
	var verdict := _move(t, MOVE) if t != null else null
	if verdict == null:
		ok(false, "§5: the fight fielded no Tyrant holding the Verdict")
		return
	# Every living ally: the heroes and the companions (`heroes` does not hold the companions; `companions` does — DJ §1).
	var heroes: Array = ((s.get("heroes") as Array) + (s.get("companions") as Array)).filter(func(h): return not (h as BattleUnit).dead)
	var hp0 := {}
	for h in heroes:
		(h as BattleUnit).remove_status("sunder")
		hp0[h] = (h as BattleUnit).hp
	var chance := verdict.status_chance
	verdict.status_chance = 1.0
	await s.call("_resolve", t, verdict, heroes[0], "good")
	verdict.status_chance = chance
	var hit := 0
	var sundered := 0
	for h in heroes:
		var hu := h as BattleUnit
		if hu.hp < int(hp0[h]) or hu.dead:
			hit += 1
		if hu.has_status("sunder"):
			sundered += 1
	var comp := heroes.filter(func(h): return (h as BattleUnit).is_companion).size()
	ok(hit == heroes.size(), "§5: the Verdict struck %d of %d living allies" % [hit, heroes.size()])
	ok(sundered == heroes.size(), "§5: the Verdict at a certain chance Sundered %d of %d allies" % [sundered, heroes.size()])
	print("    CHECKED %d allies struck and Sundered, %d of them companions" % [hit, comp])


# ── §6 — THE BOT ─────────────────────────────────────────────────────────────

func _s6_bot() -> void:
	print("\n§6 — the bot's mark takes the Overheated Tyrant first (DV39)")
	var s: Node = await _battle()
	var t := _tyrant(s)
	var verdict := _move(t, MOVE) if t != null else null
	if verdict == null:
		ok(false, "§6: the fight fielded no Tyrant holding the Verdict")
		return
	var foes: Array = (s.get("enemies") as Array).filter(func(e): return bool(s.call("_pickable", e)))
	_declare(s, t, null)
	var cold: Array = s.call("_bot_mark_pool", foes)
	ok(cold.size() == foes.size(), "§6: with nothing declared the pool is %d of %d bodies" % [cold.size(), foes.size()])
	_declare(s, t, verdict)
	var pool: Array = s.call("_bot_mark_pool", foes)
	ok(pool.size() == 1 and pool[0] == t, "§6: with the Verdict declared the pool is %s — want the Tyrant alone" % str(pool.map(func(e): return e.unit_name)))
	# The Tyrant made the healthiest body, so a mark by health alone would pass it: every hero's bot pick aims at it.
	t.hp = t.max_hp
	for e in foes:
		if e != t:
			(e as BattleUnit).hp = maxi(int((e as BattleUnit).max_hp * 0.2), 1)
	var aimed := 0
	for h in s.get("heroes"):
		var hu := h as BattleUnit
		if hu.is_companion or hu.dead:
			continue
		var pick: Array = s.call("_autoplay_pick", hu)
		if pick.size() >= 2 and pick[1] is BattleUnit and not (pick[1] as BattleUnit).is_hero:
			aimed += 1
			ok(pick[1] == t, "§6: %s's bot aimed %s at %s, not the Overheated Tyrant" % [hu.unit_name, (pick[0] as Ability).display_name, (pick[1] as BattleUnit).unit_name])
	ok(aimed >= 1, "§6: no hero's bot pick aimed at the warband — the arm reads nothing")
	_declare(s, t, null)
	print("    CHECKED the pool cold and Overheated, and %d hero picks aimed at the Tyrant" % aimed)


# ── §7 — THE RECORD ──────────────────────────────────────────────────────────

func _s7_record() -> void:
	print("\n§7 — CLAUDE.md names the Tyrant built to the boss-strategy value")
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
