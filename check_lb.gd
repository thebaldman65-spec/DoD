# BATCH LB — RESOLVE, THE HEROES' POOL (the designer's *Party Resolve*, 4 December: filled by the heroes' feats, spent on three
# moves any hero calls free beside its action, one a turn, empty at every fight's start; Malice's own figures).
#
# What this gate asserts, section by section (`docs/reports/LB.md` has the working):
#
#   §1  THE FIGURES AND THE STATUS: the designer's figures on their constants; three moves, each named; the pool empty at the
#       opening; `stand_together` a status of its own, its chip `Tg` no other status shows, its words read off the cut.
#   §2  THE FILL DOORS, DRIVEN: a body of the warband struck down fills a kill's worth, at the one death door; a hero's death
#       fills nothing; a body Broken fills a Break's worth, at `take_hit`'s one Break line, and a hero Broken nothing; a Perfect
#       brace fills a Perfect press's worth and a plain one nothing; the cap refuses the rest and the ledger counts it wasted.
#       A cast graded Perfect is held at its line in `_player_turn` (after the grade, before `_resolve`), not driven.
#   §3  THE MOVES, DRIVEN THROUGH THE ONE DOOR (`_resolve_call`), a companion called first (the Beastmaster's), so the checks
#       that a move reaches no companion each read one: Stand Together lays its status on every standing hero for its turns
#       and on nobody else, is refused a second time a turn and refused when nothing improves, and cuts a blow by
#       its figure (the same blow, the same dice, with and without); Press On pulls every other standing hero's next turn by
#       its own share of a swing, never before now, and owes the caller's until its action has set it; Rise Again stands the
#       fallen hero up at its figure, its turn a basic swing after the caller's, once a fight; every refusal says why.
#   §4  THE BUTTON AND THE PICKER: the action bar's Resolve button is dark with its reason when nothing can be called; the
#       picker lists the three moves in order, each dark exactly when the door refuses it, each hover the move's words; a move
#       pressed is called through the door and the action bar comes back; the item picker, opened after it, closes it (one list
#       at a time, each over its own button since LM §1), and the summon picker closes it too, held at its line; the bar with
#       the button in it fits the screen, measured.
#   §5  THE BOT: its policy (Rise Again while a hero is down, and nothing else while it waits; Stand Together while none holds it
#       and one is hurt; Press On at the cap), its call through the player's door, and its place in the turn — a run sim's
#       only, after its potion and before it picks its action — held at the line; and the caller's owed pull is paid after
#       its action resolves, held at the line too (the drive in §3 calls it by hand), and the turn bar's preview takes that
#       owed pull off the caller's next turn, held at its line.
#   §6  THE COLUMN (BATCH LM §2 — a row and a bar above the plates until LM): Malice's mirror — a column at the screen's left
#       edge, as wide as Malice's and as far from its edge, from the heroes' stack's top to the last hero's plate's foot (never
#       shorter than Malice's floor), the heroes' plates a gap to its right as the warband's stand a gap to Malice's left; the
#       RESOLVE row over it, below the turn strip and the forfeit line, above the crest strip; the fill rises from the foot
#       and the count follows the pool; the hover is the rule, every figure off its constant, inside the ceiling, and never
#       says *party*.
#   §7  THE DOCUMENTS: the state and the master document state what Resolve fills by, holds, and buys at what price, off the
#       constants; the master's status roster states Stand Together's cut and turns off them too.
#   §8  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether any figure is right — the designer's, and balancing
# waits until the core systems are in; the sim counts the calls and judges no figure. And the player's pick among two fallen
# heroes waits on a click no headless drive sends (`_pick_target`); the bot's pick, the first fallen, is driven.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SPECS := ["warden", "pyromancer", "occultist", "beastmaster"]
const SCRATCH_PROFILE := "user://lb_profile.json"
const SCRATCH_RELICS := "user://lb_relics.json"
# THE DESIGNER's FIGURES (*"Malice's own figures"* and *"Mirror the warband's"*, 4 December), pinned: a re-tune is the designer's,
# and moves these with the constants.
const RULED := {"RESOLVE_CAP": 150, "RESOLVE_PER_KILL": 25, "RESOLVE_PER_BREAK": 25, "RESOLVE_PER_PERFECT": 10,
	"RESOLVE_STAND_CUT": 0.25, "RESOLVE_STAND_TURNS": 3, "RESOLVE_STAND_PRICE": 40, "RESOLVE_PRESS_SWING": 0.5,
	"RESOLVE_PRESS_PRICE": 30, "RESOLVE_RISE_PCT": 0.40, "RESOLVE_RISE_PRICE": 90}
const NAMES := {"stand": "Stand Together", "press": "Press On", "rise": "Rise Again"}
const CEILING := 44
const SEED := 7
const BRACES := 25
const STATE_HEAD := "Heroes' Resolve"

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _docs := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LB — RESOLVE, THE HEROES' POOL")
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
	var s: Node = await Gate.spawn(self, SPECS, {"deterministic": true})
	var built := _built(s)
	ok(built, "§1: the battle holds no Resolve — no `_resolve_call`, no `_resolve_fill`, no `RESOLVE_CAP`")
	_s1_figures(s, built)
	if built:
		await _s2_fills(s)
		await _s3_moves(s)
		await _s4_button(s)
		await _s5_bot(s)
		_s6_bar(s)
		_s7_documents(s)
	Engine.time_scale = 1.0
	OS.set_environment("DOD_ENEMIES_OFF", "")
	_s8_the_players_files()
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


# A state bullet by its bold label (`- **Label** — ...`), to the end of its line.
func _bullet(text: String, label: String) -> String:
	var at := text.find("\n- **" + label + "**")
	if at < 0:
		return ""
	var end := text.find("\n", at + 1)
	return text.substr(at, end - at) if end > at else text.substr(at)

# A function's body in the battle's source, from its `func` line to the next.
func _body(name: String) -> String:
	var src := _doc("res://scripts/battle.gd")
	var at := src.find("\nfunc %s(" % name)
	if at < 0:
		return ""
	var end := src.find("\nfunc ", at + 1)
	return src.substr(at, (end if end >= 0 else src.length()) - at)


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


func _built(s: Node) -> bool:
	for m in ["_resolve_fill", "_resolve_pay", "_resolve_call", "_resolve_refusal", "_resolve_press_settle", "_on_unit_broke",
			"_bot_resolve_pick", "_bot_resolve", "_build_resolve_menu", "_open_resolve_picker", "_resolve_words", "_resolve_move_words"]:
		if not s.has_method(m):
			return false
	return _const(s, "RESOLVE_CAP") != null


func _const(s: Node, name: String) -> Variant:
	return preload("res://battle_source.gd").constant_map(s.get_script()).get(name)


func _ci(s: Node, name: String) -> int:
	var v: Variant = _const(s, name)
	return int(v) if v != null else -1


func _cf(s: Node, name: String) -> float:
	var v: Variant = _const(s, name)
	return float(v) if v != null else -1.0


func _heroes(s: Node) -> Array:
	return s.get("heroes") as Array


func _foes(s: Node) -> Array:
	return s.get("enemies") as Array


func _pool(s: Node, n: int, used := false) -> void:
	s.set("resolve", n)
	s.set("resolve_used", used)


func _ledger(s: Node, key: String) -> int:
	return int((s.get("resolve_ledger") as Dictionary).get(key, 0))


func _calls(s: Node, move: String) -> int:
	return int((s.get("resolve_calls") as Dictionary).get(move, 0))


# A body struck through the one damage door by no hero's hand: `amount` of health and `bd` of Break damage.
func _hit(s: Node, u: BattleUnit, amount: int, bd: int) -> void:
	s.call("_dmg_frame", null, "")
	u.take_hit(amount, bd)


func _fell(s: Node, u: BattleUnit) -> void:
	if u.dead:
		return
	u.hp = 1
	_hit(s, u, 5, 0)


func _break(s: Node, u: BattleUnit) -> void:
	u.pressure = u.stability - 1
	_hit(s, u, 0, 5)


# A blow the warband's body deals through the strike loop: its first move with damage and no handler.
func _blow(u: BattleUnit) -> Ability:
	for a in u.abilities:
		if (a as Ability).damage > 0 and String((a as Ability).special) == "":
			return a
	return null


func _tg_turns(h: BattleUnit) -> int:
	var st: Dictionary = h.get_status("stand_together")
	return -1 if st.is_empty() else BattleUnit.status_turns_left(st)


func _clear_tg(s: Node) -> void:
	for h in _heroes(s) + (s.get("companions") as Array):
		if (h as BattleUnit).has_status("stand_together"):
			(h as BattleUnit).remove_status("stand_together", "the gate")


func _pull(s: Node, h: BattleUnit) -> float:
	return _cf(s, "BASIC_DELAY") * _cf(s, "RESOLVE_PRESS_SWING") * 100.0 / h.effective_speed()


# ── §1 — THE FIGURES AND THE STATUS ───────────────────────────────────────────

func _s1_figures(s: Node, built: bool) -> void:
	print("\n§1 — the figures, the three moves, the status, the pool at the opening")
	var off: Array = []
	for k in RULED:
		var v: Variant = _const(s, k)
		if v == null or absf(float(v) - float(RULED[k])) > 0.0001:
			off.append("%s %s (the designer's %s)" % [k, str(v), str(RULED[k])])
	print("    CHECKED %d figures against the designer's" % RULED.size())
	ok(built and off.is_empty(), "§1: a figure is not the designer's: %s" % [off])
	var moves: Variant = _const(s, "RESOLVE_MOVES")
	var names: Variant = _const(s, "RESOLVE_NAMES")
	ok(moves is Array and (moves as Array) == ["stand", "press", "rise"] and names is Dictionary and (names as Dictionary) == NAMES,
		"§1: the moves are not Stand Together, Press On and Rise Again, in that order: %s %s" % [str(moves), str(names)])
	if not built:
		return
	ok(int(s.get("resolve")) == 0 and _ledger(s, "generated") == 0 and _ledger(s, "spent") == 0 and not bool(s.get("_resolve_rose")),
		"§1: the pool is not empty at the opening: %d, %s" % [int(s.get("resolve")), str(s.get("resolve_ledger"))])
	var info: Dictionary = _const(s, "STATUS_INFO")
	var row: Array = info.get("stand_together", [])
	var cut := int(round(_cf(s, "RESOLVE_STAND_CUT") * 100))
	ok(row.size() == 4 and String(row[0]) == "Stand Together" and String(row[1]) == "Tg"
		and String(row[3]).contains("%d%% less damage from blows" % cut),
		"§1: `stand_together` is not a status of its own, chip `Tg`, its words the cut off the constant: %s" % [str(row)])
	var same: Array = []
	for id in info:
		var r: Array = info[id]
		if String(id) != "stand_together" and r.size() > 1 and String(r[1]).to_lower() == "tg":
			same.append(String(id))
	print("    CHECKED %d statuses for the chip `Tg`" % info.size())
	ok(same.is_empty(), "§1: another status shows the chip `Tg`: %s" % [same])
	ok(not String(row[3] if row.size() == 4 else "").to_lower().contains("party"), "§1: the status's words say *party*")


# ── §2 — THE FILL DOORS ───────────────────────────────────────────────────────

func _s2_fills(s: Node) -> void:
	print("\n§2 — the fill doors: a kill, a Break, a Perfect brace, a Perfect cast's line, the cap")
	var hs := _heroes(s)
	var fs := _foes(s)
	var occ: BattleUnit = hs[2]
	var bm: BattleUnit = hs[3]
	var warden: BattleUnit = hs[0]
	# A HERO's DEATH FILLS NOTHING, AND NO HERO DOWN IS RISE AGAIN's REFUSAL (asked first, while all four stand).
	_pool(s, _ci(s, "RESOLVE_RISE_PRICE"))
	var none_down := String(s.call("_resolve_refusal", warden, "rise"))
	ok(none_down == "No hero has fallen.", "§2: with every hero standing, Rise Again is not refused for it: '%s'" % none_down)
	_pool(s, 0)
	_fell(s, occ)
	print("    the Occultist struck down: dead %s, the pool %d" % [str(occ.dead), int(s.get("resolve"))])
	ok(occ.dead and int(s.get("resolve")) == 0, "§2: a hero's death filled the heroes' Resolve: %d" % int(s.get("resolve")))
	# A KILL: a body of the warband struck down, by no hero's hand, fills a kill's worth at the one death door.
	var r1: BattleUnit = fs[0]
	_fell(s, r1)
	print("    a Raider struck down: dead %s, the pool %d (a kill's worth %d)" % [str(r1.dead), int(s.get("resolve")), _ci(s, "RESOLVE_PER_KILL")])
	ok(r1.dead and int(s.get("resolve")) == _ci(s, "RESOLVE_PER_KILL"), "§2: a body of the warband struck down did not fill a kill's worth: %d" % int(s.get("resolve")))
	# A BREAK: a body of the warband Broken fills a Break's worth, once; struck again while Broken, nothing.
	var r2: BattleUnit = fs[1]
	_pool(s, 0)
	_break(s, r2)
	var after_break := int(s.get("resolve"))
	_hit(s, r2, 0, 5)
	var again := int(s.get("resolve"))
	print("    a Raider Broken: broken %s, the pool %d (a Break's worth %d); struck again while Broken: %d" % [
		str(r2.broken), after_break, _ci(s, "RESOLVE_PER_BREAK"), again])
	ok(r2.broken and after_break == _ci(s, "RESOLVE_PER_BREAK"), "§2: a body of the warband Broken did not fill a Break's worth: %d" % after_break)
	ok(again == after_break, "§2: a Broken body struck again filled the pool a second time: %d" % again)
	# A HERO BROKEN FILLS NOTHING.
	_pool(s, 0)
	_break(s, bm)
	var hero_broke := bm.broken
	print("    the Beastmaster Broken: broken %s, the pool %d" % [str(hero_broke), int(s.get("resolve"))])
	ok(hero_broke and int(s.get("resolve")) == 0, "§2: a hero Broken filled the heroes' Resolve (or did not break): %s, %d" % [str(hero_broke), int(s.get("resolve"))])
	bm.recover_from_break()
	# A PERFECT BRACE: the Warden's bar rolls as the bot's does (no hand to press it here); each Perfect fills a Perfect press's
	# worth, and a plain brace nothing.
	var archer: BattleUnit = fs[2]
	var blow := _blow(archer)
	_pool(s, 0)
	seed(SEED)
	var braced := 0
	for i in BRACES:
		if bool(await s.call("_defensive_brace", archer, blow, warden, false)):
			braced += 1
	var got := int(s.get("resolve"))
	print("    %d braces rolled: %d Perfect, the pool %d (a Perfect press %d)" % [BRACES, braced, got, _ci(s, "RESOLVE_PER_PERFECT")])
	ok(braced > 0 and braced < BRACES and got == braced * _ci(s, "RESOLVE_PER_PERFECT"),
		"§2: the Perfect braces did not fill a Perfect press's worth each, and the plain ones nothing: %d of %d, the pool %d" % [braced, BRACES, got])
	# A CAST GRADED PERFECT, HELD AT ITS LINE: after the grade is decided — the bar's or the bot's roll — and before `_resolve`.
	var pt := _body("_player_turn")
	var at := pt.find("if grade == \"perfect\":\n\t\t_resolve_fill(RESOLVE_PER_PERFECT)")
	var graded := pt.find("grade = await _run_skill_check(")
	var resolved := pt.find("await _resolve(u, ab, target, grade)")
	print("    `_player_turn`: the grade decided at %d, the Perfect fill at %d, `_resolve` at %d" % [graded, at, resolved])
	ok(at > 0 and graded > 0 and resolved > 0 and graded < at and at < resolved,
		"§2: a cast graded Perfect does not fill a Perfect press's worth between the grade and `_resolve`")
	# THE CAP: a Break at five under it banks five and wastes the rest, counted.
	_pool(s, _ci(s, "RESOLVE_CAP") - 5)
	var gen0 := _ledger(s, "generated")
	var bank0 := _ledger(s, "banked")
	var waste0 := _ledger(s, "wasted")
	_break(s, archer)
	var gen := _ledger(s, "generated") - gen0
	var bank := _ledger(s, "banked") - bank0
	var waste := _ledger(s, "wasted") - waste0
	print("    a Break at %d: the pool %d; generated %d, banked %d, wasted %d" % [_ci(s, "RESOLVE_CAP") - 5, int(s.get("resolve")), gen, bank, waste])
	ok(int(s.get("resolve")) == _ci(s, "RESOLVE_CAP") and gen == _ci(s, "RESOLVE_PER_BREAK") and bank == 5 and waste == gen - 5,
		"§2: the cap did not refuse the rest of a fill, counted wasted: %d; %d / %d / %d" % [int(s.get("resolve")), gen, bank, waste])
	archer.recover_from_break()
	r2.recover_from_break()
	_pool(s, 0)


# ── §3 — THE MOVES ────────────────────────────────────────────────────────────

func _s3_moves(s: Node) -> void:
	print("\n§3 — the moves, through the one door")
	var hs := _heroes(s)
	# A COMPANION STANDS, so the three checks that a move reaches none of them read one (the fixture opens with none).
	if (s.get("companions") as Array).is_empty():
		await s.call("_do_summon", hs[3], "ursus")
	var comps: Array = s.get("companions") as Array
	print("    CHECKED %d companions beside the moves" % comps.size())
	ok(not comps.is_empty(), "§3: no companion stands — the checks that a move reaches none would count nothing")
	var warden: BattleUnit = hs[0]
	var pyro: BattleUnit = hs[1]
	var occ: BattleUnit = hs[2]
	var bm: BattleUnit = hs[3]
	var stand := _ci(s, "RESOLVE_STAND_PRICE")
	# ── STAND TOGETHER ──
	_clear_tg(s)
	_pool(s, stand)
	var spent0 := _ledger(s, "spent")
	var did := bool(await s.call("_resolve_call", warden, "stand"))
	var laid: Array = []
	var wrong: Array = []
	for h in hs:
		var u: BattleUnit = h
		if u.dead:
			if u.has_status("stand_together"):
				wrong.append(u.unit_name + " (fallen)")
		elif _tg_turns(u) == u.laid_turns(_ci(s, "RESOLVE_STAND_TURNS")):
			laid.append(u.unit_name)
		else:
			wrong.append("%s (%d turns)" % [u.unit_name, _tg_turns(u)])
	for c in comps:
		if (c as BattleUnit).has_status("stand_together"):
			wrong.append((c as BattleUnit).unit_name + " (a companion)")
	print("    Stand Together called: %s; laid on %s; the pool %d, spent %d; %d companions stand" % [str(did), str(laid), int(s.get("resolve")),
		_ledger(s, "spent") - spent0, comps.size()])
	ok(did and laid.size() == 3 and wrong.is_empty(), "§3: Stand Together is not laid for its turns on every standing hero and on nobody else: %s, %s" % [laid, wrong])
	ok(int(s.get("resolve")) == 0 and _ledger(s, "spent") - spent0 == stand and _calls(s, "stand") == 1 and bool(s.get("resolve_used")),
		"§3: Stand Together's call did not pay its price through the pool, counted, one call this turn")
	_pool(s, _ci(s, "RESOLVE_CAP"), true)
	var twice := String(s.call("_resolve_refusal", warden, "stand"))
	var twice_did := bool(await s.call("_resolve_call", warden, "stand"))
	ok(twice == "Already called this turn." and not twice_did and int(s.get("resolve")) == _ci(s, "RESOLVE_CAP"),
		"§3: a second call in one turn is not refused, unpaid: '%s'" % twice)
	_pool(s, _ci(s, "RESOLVE_CAP"))
	var nothing := String(s.call("_resolve_refusal", warden, "stand"))
	pyro.remove_status("stand_together", "the gate")
	var gains := String(s.call("_resolve_refusal", warden, "stand"))
	print("    a second call this turn: '%s'; every hero holding it: '%s'; one not: '%s'" % [twice, nothing, gains])
	ok(nothing == "Every hero already stands together." and gains == "", "§3: Stand Together's refusal is not exact — refused when nothing improves, called when one hero gains")
	# THE CUT: the same blow on the Pyromancer, the same dice, without the status and with it.
	var archer: BattleUnit = _foes(s)[2]
	var blow := _blow(archer)
	pyro.hp = pyro.max_hp
	pyro.pressure = 0
	seed(SEED)
	await s.call("_resolve", archer, blow, pyro, "good")
	var bare := pyro.max_hp - pyro.hp
	pyro.hp = pyro.max_hp
	pyro.pressure = 0
	s.call("_apply_status", pyro, "stand_together", _ci(s, "RESOLVE_STAND_TURNS"), 0, 0, warden)
	seed(SEED)
	await s.call("_resolve", archer, blow, pyro, "good")
	var cut_dealt := pyro.max_hp - pyro.hp
	pyro.hp = pyro.max_hp
	var want := float(bare) * (1.0 - _cf(s, "RESOLVE_STAND_CUT"))
	print("    the %s's %s on the Pyromancer: %d bare, %d standing together (%.1f is the cut)" % [archer.unit_name, blow.display_name, bare, cut_dealt, want])
	ok(bare > 0 and cut_dealt < bare and absf(float(cut_dealt) - want) <= 1.0,
		"§3: Stand Together does not cut a blow by its figure: %d bare, %d with it, %.1f wanted" % [bare, cut_dealt, want])
	# ── PRESS ON ──
	# The timeline's own units: a hero's pull is its own share of a swing, so one hero waits far off and one inside its pull.
	var clock := 50.0
	s.set("_clock", clock)
	var far := 10.0 * _pull(s, pyro)
	var near := 0.5 * _pull(s, bm)
	warden.next_time = clock
	pyro.next_time = clock + far
	bm.next_time = clock + near
	var occ_t := occ.next_time
	var comp_t: Array = comps.map(func(c): return (c as BattleUnit).next_time)
	var pulls := {"warden": _pull(s, warden), "pyro": _pull(s, pyro)}
	_pool(s, _ci(s, "RESOLVE_PRESS_PRICE"))
	did = bool(await s.call("_resolve_call", warden, "press"))
	var owed := float(s.get("_resolve_press_owed"))
	print("    Press On called: %s; the Pyromancer %.2f → %.2f (pull %.2f), the Beastmaster %.2f → %.2f (now %.2f), the caller %.2f, owed %.2f" % [
		str(did), clock + far, pyro.next_time, pulls["pyro"], clock + near, bm.next_time, clock, warden.next_time, owed])
	ok(did and absf(pyro.next_time - (clock + far - float(pulls["pyro"]))) < 0.001, "§3: Press On does not pull a standing hero's next turn by its own share of a swing")
	ok(absf(bm.next_time - clock) < 0.001, "§3: Press On pulls a hero's next turn before now: %.2f, now %.2f" % [bm.next_time, clock])
	ok(absf(warden.next_time - clock) < 0.001 and absf(owed - float(pulls["warden"])) < 0.001,
		"§3: the caller's pull is not owed whole until its action: its turn %.2f, owed %.2f of %.2f" % [warden.next_time, owed, float(pulls["warden"])])
	var still := occ.next_time == occ_t
	for i in comps.size():
		still = still and (comps[i] as BattleUnit).next_time == comp_t[i]
	ok(still, "§3: Press On moved a fallen hero's or a companion's turn")
	warden.next_time = clock + far
	s.call("_resolve_press_settle", warden)
	print("    the caller's action sets its turn %.2f; settled %.2f, owed %.2f" % [clock + far, warden.next_time, float(s.get("_resolve_press_owed"))])
	ok(absf(warden.next_time - (clock + far - float(pulls["warden"]))) < 0.001 and float(s.get("_resolve_press_owed")) == 0.0,
		"§3: the caller's owed pull is not paid on the turn its action set: %.2f" % warden.next_time)
	_pool(s, _ci(s, "RESOLVE_PRESS_PRICE"))
	warden.next_time = clock
	await s.call("_resolve_call", warden, "press")
	warden.next_time = clock + 0.5 * float(pulls["warden"])
	s.call("_resolve_press_settle", warden)
	ok(absf(warden.next_time - clock) < 0.001, "§3: the caller's owed pull lands before now: %.2f" % warden.next_time)
	# ── RISE AGAIN ──
	_pool(s, _ci(s, "RESOLVE_RISE_PRICE"))
	warden.next_time = clock
	did = bool(await s.call("_resolve_call", warden, "rise"))
	var hp_want := maxi(int(occ.max_hp * _cf(s, "RESOLVE_RISE_PCT")), 1)
	var t_want := clock + _cf(s, "BASIC_DELAY") * 100.0 / occ.effective_speed()
	print("    Rise Again called: %s; the Occultist dead %s, %d of %d health (%d wanted), its turn %.2f (%.2f wanted); the pool %d" % [str(did),
		str(occ.dead), occ.hp, occ.max_hp, hp_want, occ.next_time, t_want, int(s.get("resolve"))])
	ok(did and not occ.dead and occ.hp == hp_want and absf(occ.next_time - t_want) < 0.001 and int(s.get("resolve")) == 0 and bool(s.get("_resolve_rose")),
		"§3: Rise Again does not stand the fallen hero up at its figure, its turn a basic swing after the caller's, paid")
	_fell(s, occ)
	_pool(s, _ci(s, "RESOLVE_CAP"))
	var once := String(s.call("_resolve_refusal", warden, "rise"))
	var once_did := bool(await s.call("_resolve_call", warden, "rise"))
	print("    the Occultist down again: '%s'" % once)
	ok(once == "Already called this fight." and not once_did and occ.dead and int(s.get("resolve")) == _ci(s, "RESOLVE_CAP"),
		"§3: Rise Again is called a second time in one fight: '%s'" % once)
	# ── THE REFUSALS SAY WHY ──
	var why := {}
	why["dead"] = String(s.call("_resolve_refusal", occ, "press"))
	if not comps.is_empty():
		why["companion"] = String(s.call("_resolve_refusal", comps[0], "press"))
	for m in ["stand", "press", "rise"]:
		_pool(s, int(s.call("_resolve_price", m)) - 1)
		why["short " + m] = String(s.call("_resolve_refusal", warden, m))
	_pool(s, _ci(s, "RESOLVE_CAP"))
	s.set("battle_over", true)
	why["over"] = String(s.call("_resolve_refusal", warden, "press"))
	s.set("battle_over", false)
	print("    refusals: %s" % str(why))
	var only := "Only a hero calls Resolve, on its own turn."
	ok(why["dead"] == only and String(why.get("companion", only)) == only, "§3: a fallen hero or a companion is not refused a call")
	ok(why["short stand"] == "Needs %d Resolve." % _ci(s, "RESOLVE_STAND_PRICE") and why["short press"] == "Needs %d Resolve." % _ci(s, "RESOLVE_PRESS_PRICE")
		and why["short rise"] == "Needs %d Resolve." % _ci(s, "RESOLVE_RISE_PRICE"), "§3: a move a point short is not refused with its price")
	ok(why["over"] == "The fight is over.", "§3: a call after the fight is not refused")
	_clear_tg(s)
	_pool(s, 0)


# ── §4 — THE BUTTON AND THE PICKER ────────────────────────────────────────────

func _s4_button(s: Node) -> void:
	print("\n§4 — the action bar's Resolve button and its picker")
	var warden: BattleUnit = _heroes(s)[0]
	var was: Variant = s.get("current_hero")
	s.set("current_hero", warden)
	(s.get("action_panel") as Control).visible = true
	var dark := s.call("_build_resolve_menu", warden) as Button
	_pool(s, _ci(s, "RESOLVE_STAND_PRICE"))
	var lit := s.call("_build_resolve_menu", warden) as Button
	_pool(s, _ci(s, "RESOLVE_STAND_PRICE"), true)
	var used := s.call("_build_resolve_menu", warden) as Button
	print("    the button: empty pool %s '%s'; %d Resolve %s; called this turn %s '%s'" % ["dark" if dark.disabled else "lit",
		dark.tooltip_text.get_slice("\n", 0), _ci(s, "RESOLVE_STAND_PRICE"), "dark" if lit.disabled else "lit", "dark" if used.disabled else "lit",
		used.tooltip_text.get_slice("\n", 0)])
	ok(dark.disabled and dark.tooltip_text.begins_with("Nothing can be called now.") and not lit.disabled
		and used.disabled and used.tooltip_text.begins_with("Already called this turn."),
		"§4: the Resolve button is not dark with its reason exactly when nothing can be called")
	for b in [dark, lit, used]:
		(b as Button).free()
	# THE PICKER, at the cap: Stand Together and Press On callable, Rise Again refused — it is spent this fight.
	_pool(s, _ci(s, "RESOLVE_CAP"))
	s.call("_open_resolve_picker")
	var pk: Variant = s.get("_resolve_picker")
	var rows: Array = []
	var bad: Array = []
	if pk is PanelContainer:
		for c in ((pk as PanelContainer).get_child(0) as VBoxContainer).get_children():
			if c is Button and (c as Button).has_meta("resolve_move"):
				var m := String((c as Button).get_meta("resolve_move"))
				rows.append(m)
				var refused := String(s.call("_resolve_refusal", warden, m)) != ""
				var words := "\n".join(s.call("_resolve_move_words", m) as PackedStringArray)
				# BATCH LL §2 — a picker row's words are the detail box's, read through the one door (`_card_text`).
				if (c as Button).disabled != refused or not String(s.call("_card_text", c)).begins_with(words):
					bad.append(m)
	print("    the picker lists %s; dark where refused, its hover the move's words: %s" % [str(rows), "yes" if bad.is_empty() else str(bad)])
	ok(rows == ["stand", "press", "rise"] and bad.is_empty(), "§4: the picker does not list the three moves, each dark exactly when refused, its hover the move's words: %s %s" % [rows, bad])
	s.call("_close_resolve_picker")
	ok(s.get("_resolve_picker") == null, "§4: the picker does not close")
	# THE ITEM PICKER OPENED AFTER IT CLOSES IT: one list stands at a time (each over its own button since LM §1).
	s.call("_open_resolve_picker")
	s.call("_open_item_picker")
	var items_open: bool = s.get("_item_picker") != null
	var both: bool = items_open and s.get("_resolve_picker") != null
	print("    the Resolve picker open, then the item picker: %s" % ("the item picker did not open" if not items_open else ("both open, one over the other" if both else "the Resolve picker closed")))
	ok(items_open and not both, "§4: opening the item picker leaves the Resolve picker open beside it (the item picker open: %s)" % items_open)
	s.call("_close_item_picker")
	s.call("_close_resolve_picker")
	# AND THE SUMMON PICKER: opened by its group popup or its hotkey, with no ability button pressed to close the Resolve picker first.
	var sp := _body("_open_summon_picker")
	print("    `_open_summon_picker` closes the Resolve picker: %s" % ("yes" if sp.contains("_close_resolve_picker()") else "no"))
	ok(sp.contains("_close_resolve_picker()"), "§4: opening the summon picker leaves the Resolve picker open beside it")
	# A MOVE PRESSED: through the door, and the action bar comes back.
	var paid0 := _ledger(s, "spent")
	await s.call("_on_resolve_move", "press")
	print("    Press On pressed: spent %d, called this turn %s, the action bar %s" % [_ledger(s, "spent") - paid0, str(s.get("resolve_used")),
		"back" if (s.get("action_panel") as Control).visible else "gone"])
	ok(_ledger(s, "spent") - paid0 == _ci(s, "RESOLVE_PRESS_PRICE") and bool(s.get("resolve_used")) and (s.get("action_panel") as Control).visible,
		"§4: a move pressed is not called through the door with the action bar back")
	# THE ROW STILL FITS, MEASURED: the action bar with the Resolve button in it, every hero's, against the screen's 1536.
	var widest := 0.0
	for h in _heroes(s):
		if not (h as BattleUnit).dead:
			s.call("_show_actions", h)
			await process_frame
			widest = maxf(widest, (s.get("action_panel") as Control).get_combined_minimum_size().x)
	print("    the action bar at its widest, the Resolve button in it: %.0f of 1536 px" % widest)
	ok(widest > 0.0 and widest <= 1536.0, "§4: the action bar with the Resolve button in it runs past the screen: %.0f px" % widest)
	s.set("current_hero", warden)
	s.call("_show_actions", warden)
	s.call("_resolve_press_settle", warden)
	s.set("current_hero", was)
	_pool(s, 0)


# ── §5 — THE BOT ──────────────────────────────────────────────────────────────

func _s5_bot(s: Node) -> void:
	print("\n§5 — the bot: its policy, the player's door, its place in the turn")
	var hs := _heroes(s)
	var warden: BattleUnit = hs[0]
	var pyro: BattleUnit = hs[1]
	var occ: BattleUnit = hs[2]
	_clear_tg(s)
	var picks := {}
	# A hero down, Rise Again unspent: Rise Again at its price; below it, nothing — not even a Stand Together a hurt hero could use.
	s.set("_resolve_rose", false)
	pyro.hp = int(pyro.max_hp * 0.3)
	_pool(s, _ci(s, "RESOLVE_RISE_PRICE"))
	picks["down"] = String(s.call("_bot_resolve_pick", warden))
	_pool(s, _ci(s, "RESOLVE_RISE_PRICE") - 1)
	picks["down, short"] = String(s.call("_bot_resolve_pick", warden))
	# Rise Again spent: a hurt hero and none holding it, Stand Together; one holding it, Press On at the cap.
	s.set("_resolve_rose", true)
	_pool(s, _ci(s, "RESOLVE_CAP"))
	picks["hurt"] = String(s.call("_bot_resolve_pick", warden))
	s.call("_apply_status", pyro, "stand_together", _ci(s, "RESOLVE_STAND_TURNS"), 0, 0, warden)
	picks["hurt, held"] = String(s.call("_bot_resolve_pick", warden))
	_clear_tg(s)
	pyro.hp = pyro.max_hp
	picks["full"] = String(s.call("_bot_resolve_pick", warden))
	_pool(s, _ci(s, "RESOLVE_CAP") - 1)
	picks["below the cap"] = String(s.call("_bot_resolve_pick", warden))
	print("    the policy: %s" % str(picks))
	ok(occ.dead and picks["down"] == "rise" and picks["down, short"] == "", "§5: with a hero down the bot does not call Rise Again, and nothing else while it waits: %s" % str(picks))
	ok(picks["hurt"] == "stand" and picks["hurt, held"] == "press", "§5: the bot does not call Stand Together for a hurt hero while none holds it: %s" % str(picks))
	ok(picks["full"] == "press" and picks["below the cap"] == "", "§5: the bot does not call Press On at the cap only: %s" % str(picks))
	# THROUGH THE PLAYER's DOOR.
	_pool(s, _ci(s, "RESOLVE_CAP"))
	var calls0 := _calls(s, "press")
	await s.call("_bot_resolve", warden)
	print("    the bot at the cap: Press On calls %d → %d, the pool %d, called this turn %s" % [calls0, _calls(s, "press"), int(s.get("resolve")), str(s.get("resolve_used"))])
	ok(_calls(s, "press") == calls0 + 1 and int(s.get("resolve")) == _ci(s, "RESOLVE_CAP") - _ci(s, "RESOLVE_PRESS_PRICE") and bool(s.get("resolve_used")),
		"§5: the bot's call does not pass the player's door at the player's price, one a turn")
	s.call("_resolve_press_settle", warden)
	# ITS PLACE IN THE TURN, HELD AT THE LINE: a run sim's only, after the potion, before the bot picks its action.
	var pt := _body("_player_turn")
	var potion := pt.find("RunSim.items_used += 1")
	var at := pt.find("if autoplay and RunSim.active and not battle_over:\n\t\tawait _bot_resolve(u)")
	var pick := pt.find("var pick := _autoplay_pick(u)")
	var reset := pt.find("resolve_used = false")
	var first_await := pt.find("await ")
	print("    `_player_turn`: the reset at %d (the first await at %d), the potion at %d, the bot's call at %d, its pick at %d" % [reset, first_await, potion, at, pick])
	ok(potion > 0 and at > potion and pick > at, "§5: the bot does not call Resolve in a run sim after its potion and before it picks its action")
	ok(reset > 0 and reset < first_await and pt.find("_resolve_press_owed = 0.0") < first_await,
		"§5: a hero's turn does not open with no call made and no pull owed")
	var acted := pt.rfind("await _resolve(u, ab, target, grade)")
	var settle := pt.find("_resolve_press_settle(u)")
	print("    `_player_turn`: the action resolves at %d, the owed pull is paid at %d" % [acted, settle])
	ok(acted > 0 and settle > acted, "§5: the caller's owed pull is not paid after its action resolves in `_player_turn`")
	# AND THE TURN BAR's PREVIEW SHOWS IT: the caller's next turn drawn where the settle will put it, not half a swing late.
	var tb := _body("_rebuild_turn_bar")
	var spd := tb.find("* 100.0 / preview_unit.effective_speed()")
	var owed := tb.find("entry.t = maxf(entry.t - _resolve_press_owed, _clock)")
	print("    `_rebuild_turn_bar`: the previewed delay at %d, the owed pull taken off at %d" % [spd, owed])
	ok(spd > 0 and owed > spd, "§5: the turn bar's preview does not take the caller's owed Press On pull off its next turn")
	_pool(s, 0)


# ── §6 — THE COLUMN (LM §2; the bar above the plates until LM) ─────────────────

func _s6_bar(s: Node) -> void:
	print("\n§6 — the column behind the heroes' plates")
	var strip: Variant = s.get("_resolve_strip")
	ok(strip is Node2D and is_instance_valid(strip), "§6: no Resolve strip is drawn in a fight the player sees")
	if not (strip is Node2D):
		return
	var x := _cf(s, "RESOLVE_BAR_X")
	var w := _cf(s, "RESOLVE_BAR_W")
	var head_y := _cf(s, "RESOLVE_HEAD_Y")
	var frame: ColorRect = null
	for c in (strip as Node2D).get_children():
		if c is ColorRect and (c as ColorRect).color == (_const(s, "RESOLVE_FRAME_COLOR") as Color):
			frame = c
	var head: Label = null
	for c in (strip as Node2D).get_children():
		if c is Label and (c as Label).text == "RESOLVE":
			head = c
	# The stack it stands beside: the first hero's plate's top to the last hero's plate's foot, read off the plates themselves.
	var heroes: Array = s.get("heroes")
	var top := INF
	var foot := -INF
	var plate_xs: Array = []
	for u in heroes:
		var pr: Node2D = (u as BattleUnit)._plate_root
		if pr == null:
			continue
		top = minf(top, pr.position.y)
		foot = maxf(foot, pr.position.y + (u as BattleUnit).plate_height())
		plate_xs.append(pr.position.x)
	var want_h := maxf(foot - top, _cf(s, "MALICE_BAR_MIN_H"))
	print("    the column x %.0f, %.0f wide, %s; the heroes' stack %.0f–%.0f, their plates at x %s" % [x, w,
		str(frame.get_rect()) if frame != null else "none", top, foot, plate_xs])
	ok(frame != null and frame.position == Vector2(x, top) and absf(frame.size.x - w) < 0.01 and absf(frame.size.y - want_h) < 0.5,
		"§6: the column does not stand at the left edge beside the heroes' stack, as tall as it")
	# Malice's mirror: as wide as its column, as far from the left edge as Malice's from the right, the plates a gap away.
	var malice_x := _cf(s, "MALICE_BAR_X")
	ok(absf(w - _cf(s, "MALICE_BAR_W")) < 0.01 and absf(x - (1536.0 - malice_x - _cf(s, "MALICE_BAR_W"))) < 0.01
		and absf(_cf(s, "HERO_PLATE_X") - (x + w + _cf(s, "RESOLVE_BAR_GAP"))) < 0.01
		and absf(_cf(s, "RESOLVE_BAR_GAP") - _cf(s, "MALICE_BAR_GAP")) < 0.01
		and plate_xs.size() == heroes.size() and plate_xs.all(func(px): return absf(float(px) - _cf(s, "HERO_PLATE_X")) < 0.01),
		"§6: the column is not Malice's mirror — its width, its edge, or the plates' gap beside it")
	ok(head != null and head.position == Vector2(x, head_y), "§6: the RESOLVE row does not stand over the column at the left edge")
	var turn_panel := (s.get("turn_bar") as Control).get_parent() as Control
	var turn_foot := turn_panel.position.y + turn_panel.size.y
	var nudge := s.get("_forfeit_nudge") as Control
	var nudge_foot := nudge.position.y + nudge.size.y
	var crest: Variant = s.get("_crest_strip")
	var crest_top: float = (crest as Node2D).position.y if crest is Node2D and is_instance_valid(crest) else _cf(s, "PLATE_TOP") - 16.0
	var row_foot := head_y + _cf(s, "RESOLVE_HEAD_H")
	print("    the turn strip's foot %.0f, the forfeit line's %.0f; the row %.0f–%.0f; the crest strip's top %.0f%s; the plates' %.0f" % [
		turn_foot, nudge_foot, head_y, row_foot, crest_top, "" if crest is Node2D else " (none drawn: PLATE_TOP less 16)", _cf(s, "PLATE_TOP")])
	ok(head_y >= turn_foot and head_y >= nudge_foot and row_foot <= crest_top and row_foot <= _cf(s, "PLATE_TOP"),
		"§6: the RESOLVE row overlaps the turn strip, the forfeit line, the crest strip or the plates")
	# THE FILL AND THE COUNT FOLLOW THE POOL, AND THE HOVER IS THE RULE.
	_pool(s, 0)
	s.call("_resolve_fill", _ci(s, "RESOLVE_PER_KILL"))
	var fill := s.get("_resolve_fill_rect") as ColorRect
	var track := s.get("_resolve_track") as ColorRect
	var want := track.size.y * float(_ci(s, "RESOLVE_PER_KILL")) / _ci(s, "RESOLVE_CAP")
	var count := (s.get("_resolve_count") as Label).text
	var hover := (s.get("_resolve_hover") as Control).tooltip_text
	var words := String(s.call("_resolve_words"))
	var fill_foot := fill.position.y + fill.size.y
	var track_foot := track.position.y + track.size.y
	print("    %d of %d: the fill %.1f of %.1f (%.1f wanted), its foot %.1f on the track's %.1f, the count '%s'" % [_ci(s, "RESOLVE_PER_KILL"),
		_ci(s, "RESOLVE_CAP"), fill.size.y, track.size.y, want, fill_foot, track_foot, count])
	ok(absf(fill.size.y - want) < 0.5 and absf(fill_foot - track_foot) < 0.5 and absf(fill.size.x - track.size.x) < 0.01
		and count == "%d/%d" % [_ci(s, "RESOLVE_PER_KILL"), _ci(s, "RESOLVE_CAP")] and hover == words,
		"§6: the fill does not rise from the foot, or the count or the hover does not follow the pool")
	var flat := words.replace("\n", " ")
	var need := ["by %d when a body of the warband falls, by %d when one is Broken, and by %d for a Perfect press" % [
		_ci(s, "RESOLVE_PER_KILL"), _ci(s, "RESOLVE_PER_BREAK"), _ci(s, "RESOLVE_PER_PERFECT")],
		"Stand Together (%d Resolve): every hero takes %d%% less damage from blows for %d turns." % [_ci(s, "RESOLVE_STAND_PRICE"),
			int(round(_cf(s, "RESOLVE_STAND_CUT") * 100)), _ci(s, "RESOLVE_STAND_TURNS")],
		"Press On (%d Resolve): every hero's next turn comes %d%% of a basic swing sooner." % [_ci(s, "RESOLVE_PRESS_PRICE"),
			int(round(_cf(s, "RESOLVE_PRESS_SWING") * 100))],
		"Rise Again (%d Resolve): a fallen hero stands up at %d%% of its maximum health. Once a fight." % [_ci(s, "RESOLVE_RISE_PRICE"),
			int(round(_cf(s, "RESOLVE_RISE_PCT") * 100))]]
	var missing: Array = need.filter(func(n): return not flat.contains(n))
	var long_lines: Array = Array(words.split("\n")).filter(func(l): return String(l).length() > CEILING)
	print("    the hover: %d lines, %d needles" % [words.split("\n").size(), need.size()])
	ok(missing.is_empty(), "§6: the hover does not state the rule off the constants: %s" % [missing])
	ok(long_lines.is_empty(), "§6: a hover line runs past %d characters: %s" % [CEILING, long_lines])
	ok(not flat.to_lower().contains("party"), "§6: the hover says *party*")
	_pool(s, 0)


# ── §7 — THE DOCUMENTS ────────────────────────────────────────────────────────

func _s7_documents(s: Node) -> void:
	print("\n§7 — the state and the master document, off the constants")
	var sentence := ("Resolve fills by %d when a body of the warband falls, by %d when one is Broken and by %d for a Perfect press, and holds %d; "
		+ "Stand Together cuts the damage every hero takes from blows by %d%% for %d turns, for %d Resolve; Press On brings every hero's next "
		+ "turn %d%% of a basic swing sooner, for %d; Rise Again stands a fallen hero up at %d%% of its maximum health, once a fight, for %d.") % [
		_ci(s, "RESOLVE_PER_KILL"), _ci(s, "RESOLVE_PER_BREAK"), _ci(s, "RESOLVE_PER_PERFECT"), _ci(s, "RESOLVE_CAP"),
		int(round(_cf(s, "RESOLVE_STAND_CUT") * 100)), _ci(s, "RESOLVE_STAND_TURNS"), _ci(s, "RESOLVE_STAND_PRICE"),
		int(round(_cf(s, "RESOLVE_PRESS_SWING") * 100)), _ci(s, "RESOLVE_PRESS_PRICE"), int(round(_cf(s, "RESOLVE_RISE_PCT") * 100)),
		_ci(s, "RESOLVE_RISE_PRICE")]
	var state_md := _doc("res://docs/state.md")
	var master := _doc("res://docs/master.html")
	var st_bullet := _bullet(state_md, STATE_HEAD)
	var st_need: Array = ["pool of %d (`RESOLVE_CAP`)" % _ci(s, "RESOLVE_CAP"),
		"fills +%d kill, +%d Break, +%d Perfect press" % [_ci(s, "RESOLVE_PER_KILL"), _ci(s, "RESOLVE_PER_BREAK"), _ci(s, "RESOLVE_PER_PERFECT")],
		"Stand Together −%d%% blow damage %d turns for %d" % [int(round(_cf(s, "RESOLVE_STAND_CUT") * 100)), _ci(s, "RESOLVE_STAND_TURNS"),
			_ci(s, "RESOLVE_STAND_PRICE")],
		"Press On next turn %d%% of a basic swing sooner for %d" % [int(round(_cf(s, "RESOLVE_PRESS_SWING") * 100)), _ci(s, "RESOLVE_PRESS_PRICE")],
		"Rise Again revive at %d%% once a fight for %d" % [int(round(_cf(s, "RESOLVE_RISE_PCT") * 100)), _ci(s, "RESOLVE_RISE_PRICE")]]
	var st_missing: Array = st_need.filter(func(n): return not st_bullet.contains(n))
	ok(st_missing.is_empty(), "§7: the state does not state what Resolve fills by and buys off the constants: '%s'" % [st_missing])
	ok(_untagged(master).contains(sentence), "§7: the master document does not state what Resolve fills by and buys off the constants: '%s'" % sentence)
	var row := "<tr><td>Stand Together</td><td>Takes %d%% less damage from blows: every standing hero, when a hero calls Stand Together with the heroes' Resolve (&sect;4.11), for %d turns." % [
		int(round(_cf(s, "RESOLVE_STAND_CUT") * 100)), _ci(s, "RESOLVE_STAND_TURNS")]
	ok(master.contains(row), "§7: the master's status roster does not state Stand Together's cut and turns off the constants: '%s'" % row)


# ── §8 — THE PLAYER's FILES ───────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§8: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
