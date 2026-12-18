# BATCH LI — THE SPECIAL PATH's SHARED DOOR (the designer's *fix special path*, 10 December: the kit review's D2 (a), LE's
# rulings 1 (a) and 4 (a)). A card that carries a `special` resolves in its own arm of `_resolve_special` and never reaches the
# strike loop, so until LI its blow was paid almost none of the general terms a strike is. The strike loop's general lines are
# functions now (`_blow_lead` and its kin), the strike loop calls them where the lines stood, and a `special`'s blow calls the
# same ones (`_special_raw`, `_special_bd`, `_special_landed`).
#
# What this gate asserts, section by section (the batch's report has the working):
#
#   §1  THE DIVERT: `_resolve` sends a `special` to its arm unless the card strikes first (`Ability.STRIKES_FIRST`), whose arm
#       runs after the strike loop; every member of that list carries its own `damage`, and none is a `DAMAGE_SPECIALS` arm.
#   §2  THE DOOR, BY SOURCE, over every arm of `_resolve_special` (comments stripped): no arm reads a body's armor or its
#       resistances raw (`_blow_armor`, `_blow_resist`); every arm that lands a damage figure through `take_hit` routes it
#       through `_special_raw`, but the one bill that is a cost and not a blow (`BILLS`, named with its reason); every arm of
#       `DAMAGE_SPECIALS` that calls `take_hit` runs `_special_landed`; and the strike loop and `_special_raw` call the five
#       damage doors in one order.
#   §3  THE DOOR, DRIVEN: three cards of three classes through `_resolve`, each twice on the same dice, bare and with Surge on
#       the caster: the second lands its blows 20% harder. The arm alone, outside a cast (a warband spend's road), is paid
#       nothing — the same with Surge as without — and no cast leaves its state behind.
#   §4  THE CAST's SPENDS: Exhortation spent ONCE a cast, at the first blow, and paid on every blow (Cinderfall's three);
#       Berserk doubling one damaging blow and its Break, one charge a blow.
#   §5  THE BREAK DOOR: a card that deals Break alone (Breaking Darkness), with *You Break Harder* worn, deals that talent's
#       share more Break through a cast than through its arm alone.
#   §6  WHEELING CUT STRIKES FIRST: every enemy loses health and takes Break, then the guard or the edge is laid, once.
#   §7  THE OCCULTIST's FOUR (LE's ruling 4 (a)): Mass Hysteria, Umbral Sigil, Penance and Breaking Darkness each mark Ruin
#       when their caster holds the Old Gods, and none does when the caster does not.
#   §8  THE HOVER: a `special` card's damage line multiplies Surge, as its blow is paid.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert, said so it is not mistaken for coverage: whether any figure is right — the designer's, and balancing
# waits until the core systems are in. §3 drives three of the fifteen damaging arms; §2's census holds the other twelve to the
# same door by their source, and a new arm that lands a blow raw reds there.
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script check_li.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SPECS := ["swordmaster", "pyromancer", "occultist", "mystic"]
const SCRATCH_PROFILE := "user://li_profile.json"
const SCRATCH_RELICS := "user://li_relics.json"
const SEED := 20261210
# The one arm that lands a figure through `take_hit` and is not a blow: Blood Price's rune bills the payer's own debt (its
# handler says so: *it is not a strike*), so no damage term pays on it.
const BILLS := ["blood_price"]
# The five damage doors a blow passes, in the strike loop's order.
const DOORS := ["_blow_lead(", "_blow_marks(", "_blow_spends(", "_blow_guard(", "_blow_ward("]

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _cache := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH LI — THE SPECIAL PATH's SHARED DOOR")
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
	_s1_the_divert()
	_s2_the_door_by_source()
	var s: Node = await Gate.spawn(self, SPECS, {"deterministic": true, "party": {2: {"talents": {"tn_break": 1}}}})
	var built: bool = s.has_method("_special_raw") and s.has_method("_blow_armor")
	ok(built, "§3: the battle holds no shared door — no `_special_raw`, no `_blow_armor`")
	if built:
		for e in _foes(s):
			(e as BattleUnit).stability = 100000
		await _s3_the_door_driven(s)
		await _s4_the_spends(s)
		await _s5_the_break_door(s)
		await _s6_wheeling_cut(s)
		await _s7_the_old_gods(s)
		_s8_the_hover(s)
	Engine.time_scale = 1.0
	_s9_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────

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


# A card by its name, off the one enumeration (`Classes.ability_corpus()`): two of the Occultist's four are not draft cards.
func _card(nm: String) -> Ability:
	for ab in Classes.ability_corpus():
		if String(ab.display_name) == nm:
			return ab
	return null


func _foes(s: Node) -> Array:
	return s.get("enemies") as Array


func _hero(s: Node, seat: int) -> BattleUnit:
	return (s.get("heroes") as Array)[seat]


# Every status off a body, through its own door.
func _clear(u: BattleUnit) -> void:
	for st in u.statuses.duplicate():
		u.remove_status(String(st["id"]), "the gate")


# The board as each cast finds it: every enemy whole, unbroken, its meter empty and nothing on it; the caster bare.
func _reset(s: Node, caster: BattleUnit) -> void:
	for e in _foes(s):
		var b: BattleUnit = e
		b.hp = b.max_hp
		b.pressure = 0
		b.broken = false
		b.broken_pending = false
		_clear(b)
	_clear(caster)
	caster.berserk_strikes = 0


# A cast through `_resolve` (or through the arm alone) on the same dice, and what each enemy lost: [health, Break].
func _cast(s: Node, caster: BattleUnit, ab: Ability, t: BattleUnit, arm_only := false) -> Array:
	var before := []
	for e in _foes(s):
		before.append([(e as BattleUnit).hp, (e as BattleUnit).pressure])
	seed(SEED)
	if arm_only:
		await s.call("_resolve_special", caster, ab, t, "good", 1.0)
	else:
		await s.call("_resolve", caster, ab, t, "good")
	var out := []
	var foes := _foes(s)
	for i in foes.size():
		var b: BattleUnit = foes[i]
		out.append([int(before[i][0]) - b.hp, b.pressure - int(before[i][1])])
	return out


func _sum(rows: Array, col: int) -> int:
	var n := 0
	for r in rows:
		n += int(r[col])
	return n


# ── §1 — THE DIVERT ─────────────────────────────────────────────────────

func _s1_the_divert() -> void:
	print("\n§1 — the divert: a `special` goes to its arm, but a card that strikes first")
	var first: Array = Ability.STRIKES_FIRST
	print("    `Ability.STRIKES_FIRST`: %s" % str(first))
	ok(first.has("wheeling_cut"), "§1: Wheeling Cut is not in `Ability.STRIKES_FIRST` — its card's blow is never struck")
	for sp in first:
		var card: Ability = null
		for ab in Classes.ability_corpus():
			if String(ab.special) == String(sp):
				card = ab
		ok(card != null and card.damage > 0 and not Ability.DAMAGE_SPECIALS.has(sp),
			"§1: `%s` strikes first but its card carries no `damage` of its own, or its arm is a `DAMAGE_SPECIALS` blow" % sp)
	var res := Gate.fn_body("scripts/battle.gd", "_resolve", _cache)
	var divert := res.find("if ab.special != \"\" and not Ability.STRIKES_FIRST.has(ab.special):")
	var after := res.find("if Ability.STRIKES_FIRST.has(ab.special):")
	var arm_after := res.find("await _resolve_special(attacker, ab, target, grade, dmg_mult)", after)
	var loop := res.find("_blow_lead(")
	print("    `_resolve`: the divert at %d, the strike loop's first door at %d, the strike-first arm at %d (its call at %d)" % [
		divert, loop, after, arm_after])
	ok(divert > 0 and loop > divert and after > loop and arm_after > after,
		"§1: `_resolve` does not divert a `special` before the strike loop and run a strike-first card's arm after it")


# ── §2 — THE DOOR, BY SOURCE ────────────────────────────────────────────

func _arms() -> Dictionary:
	# REFACTOR battle-resolve — RE-POINTED: each arm of `_resolve_special` is its own function now, `_special_<name>`, that
	# `SPECIAL_ARMS` names; an arm's text is its function's body, read whole, where it was the match's text from its case
	# label to the next.
	var arms: Dictionary = (load("res://scripts/battle.gd") as Script).get_script_constant_map()["SPECIAL_ARMS"]
	var out := {}
	for id in arms:
		out[String(id)] = Gate.fn_body("scripts/battle.gd", String(arms[id]), _cache)
	return out


func _s2_the_door_by_source() -> void:
	print("\n§2 — the door, by source: every arm of `_resolve_special`")
	var arms := _arms()
	var body := Gate.fn_body("scripts/battle.gd", "_resolve_special", _cache)
	ok(arms.size() >= 150, "§2: `_resolve_special` split into %d arms — the census reads no handler" % arms.size())
	var raw_reads := []
	for id in arms:
		var a: String = arms[id]
		if a.contains(".effective_armor()") or a.contains(".resists.get("):
			raw_reads.append(id)
	print("    arms that read armor or resistance raw: %s" % str(raw_reads))
	ok(raw_reads.is_empty(), "§2: these arms read a body's armor or resistance raw rather than at `_blow_armor` / `_blow_resist`: %s" % str(raw_reads))
	var hit := RegEx.new()
	hit.compile("\\.take_hit\\(\\s*([^,]+),\\s*([^)]+)\\)")
	var blows := 0
	var paid := 0
	var raw_blows := []
	var unlanded := []
	for id in arms:
		var a: String = arms[id]
		var dealt := false
		for m in hit.search_all(a):
			if m.get_string(1).strip_edges() != "0":
				dealt = true
		if dealt and not BILLS.has(id):
			blows += 1
			if a.contains("_special_raw("):
				paid += 1
			else:
				raw_blows.append(id)
		if Ability.DAMAGE_SPECIALS.has(id) and a.contains(".take_hit(") and not a.contains("_special_landed("):
			unlanded.append(id)
	for id in BILLS:
		ok(arms.has(id) and String(arms[id]).contains(".take_hit("),
			"§2: `%s` is named a bill and its arm lands nothing through `take_hit` — the exception names no arm" % id)
	print("    CHECKED %d of %d arms; %d land a damage figure, %d of them through `_special_raw`; bills %s" % [
		arms.size(), arms.size(), blows, paid, str(BILLS)])
	ok(blows >= 15 and raw_blows.is_empty(),
		"§2: these arms land a damage figure without the shared door (`_special_raw`): %s (%d blows read)" % [str(raw_blows), blows])
	ok(unlanded.is_empty(), "§2: these `DAMAGE_SPECIALS` arms land a blow and never run `_special_landed`: %s" % str(unlanded))
	ok(not body.contains("_special_cast = "), "§2: an arm writes the cast's state (`_special_cast`), which only `_resolve` sets and puts back")
	var res := Gate.fn_body("scripts/battle.gd", "_resolve", _cache)
	var sr := Gate.fn_body("scripts/battle.gd", "_special_raw", _cache)
	var last_r := -1
	var last_s := -1
	var ordered := true
	for d in DOORS:
		var at_r := res.find(d)
		var at_s := sr.find(d)
		ordered = ordered and at_r > last_r and at_s > last_s and res.count(d) == 1 and sr.count(d) == 1
		last_r = at_r
		last_s = at_s
	print("    the five damage doors, once each and in one order, in the strike loop and in `_special_raw`: %s" % str(ordered))
	ok(ordered, "§2: the strike loop and `_special_raw` do not call %s once each in one order" % str(DOORS))


# ── §3 — THE DOOR, DRIVEN ───────────────────────────────────────────────

func _s3_the_door_driven(s: Node) -> void:
	print("\n§3 — the door, driven: the same cast on the same dice, bare and with Surge on the caster")
	var cases := [[0, "Shield Slam"], [1, "Cinderfall"], [2, "Suffering"]]
	for c in cases:
		var caster := _hero(s, int(c[0]))
		var ab: Ability = _card(String(c[1]))
		var t: BattleUnit = _foes(s)[0]
		_reset(s, caster)
		var bare := await _cast(s, caster, ab, t)
		_reset(s, caster)
		s.call("_apply_status", caster, "surge", 3, 0, 0, caster)
		var surged := await _cast(s, caster, ab, t)
		_reset(s, caster)
		var arm0 := await _cast(s, caster, ab, t, true)
		_reset(s, caster)
		s.call("_apply_status", caster, "surge", 3, 0, 0, caster)
		var arm := await _cast(s, caster, ab, t, true)
		var hits := 0
		var close := true
		for i in bare.size():
			var d0 := int(bare[i][0])
			if d0 <= 0:
				continue
			hits += 1
			close = close and absf(float(surged[i][0]) - 1.2 * d0) <= 1.5
		print("    %s (%s): %s bare, %s with Surge; through the arm alone %s bare, %s with Surge" % [
			ab.display_name, caster.unit_name, str(bare.map(func(r): return r[0])),
			str(surged.map(func(r): return r[0])), str(arm0.map(func(r): return r[0])),
			str(arm.map(func(r): return r[0]))])
		ok(hits > 0 and close, "§3: %s's blows are not paid Surge's 20%% through a cast: %s bare, %s with it" % [
			ab.display_name, str(bare), str(surged)])
		ok(_sum(arm0, 0) > 0 and _sum(arm, 0) == _sum(arm0, 0),
			"§3: %s through its arm alone, outside a cast, is paid Surge: %d with it against %d without" % [
				ab.display_name, _sum(arm, 0), _sum(arm0, 0)])
		ok((s.get("_special_cast") as Dictionary).is_empty(), "§3: %s's cast left its state behind (`_special_cast`)" % ab.display_name)
	_reset(s, _hero(s, 2))


# ── §4 — THE CAST's SPENDS ──────────────────────────────────────────────

func _s4_the_spends(s: Node) -> void:
	print("\n§4 — the cast's spends: Exhortation once a cast, Berserk one blow a charge")
	var pyro := _hero(s, 1)
	var cl := _hero(s, 2)
	var cf: Ability = _card("Cinderfall")
	var t: BattleUnit = _foes(s)[0]
	_reset(s, pyro)
	var bare := await _cast(s, pyro, cf, t)
	_reset(s, pyro)
	s.call("_apply_status", pyro, "exhorted", -1, 25, 0, cl)
	var share := pyro.status_power("exhorted")
	var exh := await _cast(s, pyro, cf, t)
	var left := pyro.status_power("exhorted") if pyro.has_status("exhorted") else 0
	var every := true
	var hits := 0
	for i in bare.size():
		if int(bare[i][0]) <= 0:
			continue
		hits += 1
		every = every and absf(float(exh[i][0]) - (1.0 + 0.01 * share) * int(bare[i][0])) <= 1.5
	print("    Cinderfall: %s bare, %s Exhorted (%d%%); Exhortation's share after the cast %d" % [
		str(bare.map(func(r): return r[0])), str(exh.map(func(r): return r[0])), share, left])
	ok(share > 0 and hits >= 2 and every, "§4: Exhortation is not paid on every blow of one cast: %s bare, %s with %d%%" % [
		str(bare), str(exh), share])
	ok(left <= 0, "§4: Exhortation was not spent by the cast it paid: %d left" % left)
	var sw := _hero(s, 0)
	var ss: Ability = _card("Shield Slam")
	_reset(s, sw)
	var one := await _cast(s, sw, ss, t)
	_reset(s, sw)
	sw.berserk_strikes = 2
	var two := await _cast(s, sw, ss, t)
	var spent := 2 - sw.berserk_strikes
	print("    Shield Slam: %d health and %d Break bare; %d and %d with Berserk; %d charge spent" % [
		int(one[0][0]), int(one[0][1]), int(two[0][0]), int(two[0][1]), spent])
	ok(int(one[0][0]) > 0 and absf(float(two[0][0]) - 2.0 * int(one[0][0])) <= 2.0 and int(two[0][1]) == 2 * int(one[0][1]),
		"§4: Berserk does not land one blow of a `special` twice, health and Break: %s bare, %s with it" % [str(one[0]), str(two[0])])
	ok(spent == 1, "§4: Berserk spent %d charges on one blow" % spent)
	_reset(s, sw)


# ── §5 — THE BREAK DOOR ─────────────────────────────────────────────────

func _s5_the_break_door(s: Node) -> void:
	print("\n§5 — the Break door: Breaking Darkness, *You Break Harder* worn, through a cast and through its arm alone")
	var occ := _hero(s, 2)
	var ranks := occ.broken_will_ranks
	var bd: Ability = _card("Breaking Darkness")
	var t: BattleUnit = _foes(s)[0]
	_reset(s, occ)
	var arm := await _cast(s, occ, bd, t, true)
	_reset(s, occ)
	var cast := await _cast(s, occ, bd, t)
	var want := int(round(int(arm[0][1]) * (1.0 + 0.01 * ranks)))
	print("    the talent's ranks on the Occultist %d; Break %d through the arm alone, %d through a cast (%d wanted)" % [
		ranks, int(arm[0][1]), int(cast[0][1]), want])
	ok(ranks > 0, "§5: the Occultist does not wear *You Break Harder* — the spawn's talent never reached the fight")
	ok(int(arm[0][1]) > 0 and int(cast[0][1]) == want and want > int(arm[0][1]),
		"§5: a Break-only `special` is not paid the general Break terms through a cast: %d alone, %d cast, %d wanted" % [
			int(arm[0][1]), int(cast[0][1]), want])
	_reset(s, occ)


# ── §6 — WHEELING CUT STRIKES FIRST ─────────────────────────────────────

func _s6_wheeling_cut(s: Node) -> void:
	print("\n§6 — Wheeling Cut: every enemy struck, then the guard or the edge laid, once")
	var sw := _hero(s, 0)
	var wc: Ability = _card("Wheeling Cut")
	var t: BattleUnit = _foes(s)[0]
	_reset(s, sw)
	var was := sw.stance
	var rows := await _cast(s, sw, wc, t)
	var laid := int(sw.has_status("wheeling_guard")) + int(sw.has_status("wheeling_edge"))
	var struck := 0
	for r in rows:
		if int(r[0]) > 0 and int(r[1]) > 0:
			struck += 1
	print("    %d enemies; struck (health and Break) %d: %s; laid %d of guard and edge; the stance %s → %s" % [
		rows.size(), struck, str(rows), laid, was, sw.stance])
	ok(struck == _foes(s).size(), "§6: Wheeling Cut does not strike every enemy for health and Break: %s" % str(rows))
	ok(laid == 1 and sw.stance != was, "§6: Wheeling Cut's arm did not run once after its strike: %d gifts laid, the stance %s → %s" % [
		laid, was, sw.stance])
	_reset(s, sw)


# ── §7 — THE OCCULTIST's FOUR ───────────────────────────────────────────

func _s7_the_old_gods(s: Node) -> void:
	print("\n§7 — the Occultist's four mark Ruin under the Old Gods, and not without them")
	var occ := _hero(s, 2)
	var pyro := _hero(s, 1)
	ok(occ.has_engine("old_gods") and not pyro.has_engine("old_gods"),
		"§7: the fixture is not the case — the Occultist without the Old Gods, or the Pyromancer with them")
	for nm in ["Mass Hysteria", "Umbral Sigil", "Penance", "Breaking Darkness"]:
		var ab: Ability = _card(nm)
		var t: BattleUnit = _foes(s)[0]
		_reset(s, occ)
		await _cast(s, occ, ab, t)
		var marked := t.status_stacks("ruin")
		_reset(s, pyro)
		await _cast(s, pyro, ab, t)
		var bare := t.status_stacks("ruin")
		print("    %s: Ruin %d cast by the Occultist, %d by the Pyromancer" % [nm, marked, bare])
		ok(marked > 0, "§7: %s laid its debuff under the Old Gods and marked no Ruin" % nm)
		ok(bare == 0, "§7: %s marked Ruin without the Old Gods: %d" % [nm, bare])
		_reset(s, pyro)


# ── §8 — THE HOVER ──────────────────────────────────────────────────────

func _s8_the_hover(s: Node) -> void:
	print("\n§8 — the hover: a `special` card's damage line pays Surge")
	var pyro := _hero(s, 1)
	var cf: Ability = _card("Cinderfall")
	_clear(pyro)
	var bare := String(s.call("_damage_line", pyro, cf))
	s.call("_apply_status", pyro, "surge", 3, 0, 0, pyro)
	var surged := String(s.call("_damage_line", pyro, cf))
	_clear(pyro)
	var base := float(cf.damage) * 0.01 * pyro.attack
	var want := "Damage: %d–%d" % [int(base * 0.9 * 1.2), int(round(base * 1.1 * 1.2))]
	print("    bare: %s\n    with Surge: %s (wanted %s)" % [bare, surged, want])
	ok(surged.begins_with(want) and surged != bare, "§8: Cinderfall's hover does not pay Surge: %s, wanted %s" % [surged, want])


# ── §9 — THE PLAYER's FILES ─────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files, as this gate found them")
	for p in _player:
		var had: bool = _player[p][0]
		var now := FileAccess.file_exists(p)
		var same: bool = now == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§9: %s changed under this gate" % p)
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
