# BATCH GS — AN ENGINE BRINGS ONLY WHAT IT CANNOT RUN WITHOUT.
#
#   §0  THE MINIMUM, PER ENGINE — for all twenty-four, what the rune's hero opens
#       with beyond a hero holding no engine is its enablers and nothing else, and
#       the enablers are the table GS §1 recorded (a change to it is a ruling); no
#       engine replaces the class basic; no lineage takes a slot, so every hero
#       opens on the kit's three
#   §1  NO CARD DELETED BY ACCIDENT — every card a lineage's definitions hold is an
#       enabler, a class-kit card, or on that lineage's shelf of the class pool, and
#       so is every basic that was a lineage's override; each returning card is in
#       its class pool once and resolves; the two deleted structures stay deleted
#   §2  WHO IS OFFERED THEM — every returning card cast on a hero of its class
#       holding NO engine: the ones the table gates are refused, every other one
#       resolves and moves the board; and the offer door agrees, both directions
#   §3  THE WARRIOR'S KIT — Crushing Blow, Pommel Strike, Mocking Blow; a Warrior
#       with no engine opens with exactly that in a live fight; a Berserker holds
#       Bloodlust once and pays no slot for it, a Warden holding the Berserker's rune
#       second too, and one who dropped it holds none; Pommel Strike reads no engine,
#       and the bot casts it
#   §4  THE RULE, WHEREVER A RUNE'S TEXT RENDERS — the door answers the rule for all
#       twenty-four, live even over an instance saved with the old words, and the
#       desc for every ordinary rune; the Peddler, the pouch, an offer and the hero
#       sheet drawn with each; no game script reads a rune's desc around the door;
#       and the fit, measured per surface and printed
#       BATCH LJ — the pouch is the hero window's Runes tab and the kit preview the
#       same window read-only (reached by its Runes tab button), each rune a TILE
#       (meta `hero_tile`); an offer is a tile of the one picks screen (bound
#       `_stage_draft_rune`). A tile draws the rule cut at a word to its lines, and
#       the WHOLE rule is its hover (the window) or the detail box (the picks screen);
#       so a surface shows the rule when its words are the rule's, cut or whole, and
#       its hover the whole, and neither the placeholder
#       BATCH LK — the bag is a window of tiles (meta `bag_window`), each rune a tile
#       asked as the hero window's is; the full-bag panel is gone, and the rune with no
#       room is a row of the picks screen: the row draws its name and its whole text is
#       the detail box's on hover, and each rune its hero holds is a tile of the row
#       (bound `_stage_road`), its foot the rule cut to a line and its hover the whole
#   §5  THE PLAYER'S FILES — as this gate found them
#
# ── WHY §0 PINS A TABLE ──────────────────────────────────────────────────────
# **WHICH CARD TRAVELS IS CONTENT.** Three rows are the designer's (the Berserker's
# Bloodlust, the Pyromancer's Flamewave, the Beastmaster's summons) and three were
# the batch's derivation, PROPOSED until the designer ruled them at GT (they stand).
# A table that moved without a line
# changing here would be a ruling nobody took, so the gate carries its own copy of
# `MINIMUM` on purpose — the one place a second copy is the point — and the
# derivation of what a rune ADDS is off the kit builder a fight reads, never off
# `PROTECTED_CORES`, so the two are compared rather than read twice.
#
# ── EVERY NEGATIVE ANCHOR HAS ITS POSITIVE ARM ───────────────────────────────
# No lineage slot beside the six enablers that take a bar entry; no card lost
# beside every card found once; a gated card refused beside every ungated one
# resolving; no Bloodlust for a Warrior without the Berserker's rune beside one
# Bloodlust for every Warrior with it; no placeholder on any surface beside the
# rule on every one of them, and the desc of an ordinary rune beside both.
#
# ── THE PLAYER'S FILES ───────────────────────────────────────────────────────
# `Run` writes its harness path under `--script` (FI); `Profile` and `Relics` are
# pointed at scratch files of this gate's own before a screen is drawn, and §5
# reads the player's three files byte for byte.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_gs.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const NO_LINEAGE := ["", "", "", ""]
const SCRATCH_PROFILE := "user://gs_profile.json"
const SCRATCH_RELICS := "user://gs_relics.json"

# **THE TABLE GS §1 RECORDED.** An engine not named here brings nothing. The
# Sharpshooter's enabler is Quick Shot, the Hunter's class basic, so it brings
# nothing a Hunter does not already hold and is not a row.
# **BATCH HB §3 — PACK BOND'S ROW IS GONE, RULED BY THE DESIGNER.** The three
# summons were GS's one stated exception; HB put the pet in every Hunter's CLASS
# KIT (Summon Companion), so Pack Bond brings nothing, and the table names five.
# **BATCH HL §1 — THE STANCES BRING GUARD CHANGE AGAIN, FROM PLAY.** GS sent it to
# the pool on the test *"does the engine pay without the card"* — Aggressive pays
# from the first blow — and the designer took the Stances and could not change
# stance: no Warrior basic or kit card does. A toggle nobody can press is missing,
# so the swap travels (PROPOSED — which card is the designer's), and the table
# names six.
const MINIMUM := {
	"bloodrage": ["Bloodlust"],                                  # ruled
	"overburn": ["Flamewave"],                                   # ruled
	"permafrost": ["Razor Ice"],                                 # ruled at GT
	"conviction": ["Divine Shield"],                             # ruled at GT
	"old_gods": ["Hex of Ruin"],                                 # ruled at GT
	"seasoned": ["Guard Change"],                                # PROPOSED at HL §1
}
const WARRIOR_KIT := ["Crushing Blow", "Pommel Strike", "Mocking Blow"]

var _g := Gate.new()
var _run: Node = null
var _player := {}
var _returning: Dictionary = {}   # card -> [class, lineage]


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH GS — AN ENGINE BRINGS ONLY WHAT IT CANNOT RUN WITHOUT")
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before anything is drawn")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_scratch_files()
	_s0_the_minimum()
	_s1_nothing_lost()
	await _s2_who_is_offered()
	await _s3_the_warrior_kit()
	await _s4_the_rule_everywhere()
	_s5_the_players_files()
	Engine.time_scale = 1.0
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────────

func _scratch_files() -> void:
	Profile.save_path = SCRATCH_PROFILE
	if FileAccess.file_exists(SCRATCH_PROFILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_PROFILE))
	Profile.loaded = false
	Profile.data = {}
	Relics.save_path = SCRATCH_RELICS
	var rf := FileAccess.open(SCRATCH_RELICS, FileAccess.WRITE)
	rf.store_string("[]")
	rf.close()
	Relics.loaded = false


func _names(abilities: Array) -> Array:
	return abilities.map(func(a): return a.display_name)


func _all_engines() -> Array:
	var out: Array = []
	for key in SEATS:
		for pid in Classes.class_engines(key):
			out.append(String(pid))
	return out


func _hero(s: Node, key: String) -> BattleUnit:
	for h in s.get("heroes"):
		if not h.is_companion and h.hero_key == key:
			return h
	return null


func _clear(s: Node) -> void:
	s.queue_free()
	for _i in 4:
		await process_frame


func _live(n: Node) -> bool:
	return n != null and not n.is_queued_for_deletion() \
		and (not (n is CanvasItem) or (n as CanvasItem).is_visible_in_tree())


func _labels(n: Node, out: Array) -> void:
	if not _live(n):
		return
	if n is Label or n is RichTextLabel:  # a rune's or a card's words are a RichTextLabel since LQ (its keywords drawn)
		out.append(n)
	for c in n.get_children():
		_labels(c, out)


# The words a label shows: a Label's text, a RichTextLabel's parsed text (its keywords' marks aside).
func _shown(l: Control) -> String:
	return String((l as RichTextLabel).get_parsed_text()) if l is RichTextLabel else String(l.get("text"))


func _label_with(n: Node, needle: String) -> Control:
	var ls: Array = []
	_labels(n, ls)
	for l in ls:
		if _shown(l).contains(needle):
			return l
	return null


# A `static func`'s body out of comment-stripped source, to the next function or const — this gate's own reader of
# `classes.gd`, whose every function is static (`Gate.returning_bodies` reads statics too since JX, and drops void ones).
func _static_body(code: String, fname: String) -> String:
	var lines := code.split("\n")
	var out := ""
	var inside := false
	for l in lines:
		if String(l).begins_with("static func %s(" % fname):
			inside = true
		elif inside and (String(l).begins_with("static func ") or String(l).begins_with("func ") \
				or String(l).begins_with("const ")):
			break
		if inside:
			out += String(l) + "\n"
	return out


func _panel_of(n: Node) -> Control:
	var p: Node = n
	while p != null and not (p is PanelContainer):
		p = p.get_parent()
	return p


# A fresh member of `key`, awakened, holding `engines` (ids) and nothing earned.
func _member(key: String, lineage: String, engines: Array) -> Dictionary:
	var m := {"key": key, "spec": lineage, "awakened": true, "bm_abilities": [],
		"runes": [], "engines": []}
	for pid in engines:
		var r: Dictionary = Runes.build(Runes.engine_rune_id(String(pid)))
		r["equipped"] = true
		m["engines"].append(r)
	return m


# ── §0 — THE MINIMUM, PER ENGINE ────────────────────────────────────────────

func _s0_the_minimum() -> void:
	print("\n§0 — what each engine brings, and nothing else")
	var carrying := 0
	var engines := _all_engines()
	# BATCH LW — 24 -> 25, the Warrior's Avenger; every count below reads this list. BATCH LY — 25 -> 26, his Butcher.
	# BATCH LZ — 26 -> 27, the Cleric's Mender.
	ok(engines.size() == 27, "§0: the classes hold %d engines, not twenty-seven" % engines.size())
	for key in SEATS:
		var bare: Array = _names(Classes.opening_kit(key, "", []))
		var basic := String(Classes.kit(key)[0].display_name)
		ok(bare.size() == 4 and bare[0] == basic,
			"§0: a %s with no engine opens with %s — not his basic and his kit of three" % [key, str(bare)])
		for pid in Classes.class_engines(key):
			var lineage := Classes.engine_spec(String(pid))
			var own: Array = _names(Classes.opening_kit(key, lineage, [pid]))
			var adds: Array = own.filter(func(n): return not bare.has(n))
			var want: Array = MINIMUM.get(String(pid), [])
			ok(adds == want,
				"§0: the %s rune brings %s — the minimum recorded for it is %s" % [pid, str(adds), str(want)])
			if not want.is_empty():
				carrying += 1
			# NOTHING BARE IS TAKEN AWAY, AND THE CLASS BASIC STANDS IN SLOT 0 —
			# BUT ONE ENGINE TAKES THE PET AWAY (HB §4, ruled): the Sharpshooter's
			# Lethal Aim dismisses Summon Companion, and nothing else is ever taken.
			for n in bare:
				if String(n) == Classes.PET_CARD and Classes.dismisses_pet([pid]):
					ok(not own.has(n), "§0: the %s rune dismisses the pet and still opens with %s" % [pid, n])
				else:
					ok(own.has(n), "§0: the %s rune takes %s away from the bare kit" % [pid, n])
			ok(own[0] == basic,
				"§0: the %s rune replaces the class basic with %s" % [pid, own[0]])
			# WHAT TRAVELS IS WHAT THE TABLE NAMES, SECOND SLOT OR FIRST.
			var en: Array = Classes.engine_enablers(String(pid))
			if String(pid) == "lethal_aim":
				ok(en == [basic], "§0: the Sharpshooter's enabler is not the Hunter's own basic (%s)" % str(en))
			else:
				ok(en == want, "§0: `engine_enablers(%s)` is %s against the table's %s" % [pid, str(en), str(want)])
	ok(carrying == 6, "§0: %d engines bring a card — the table names six (HB took Pack Bond's summons into the class kit; HL §1 gave the Stances Guard Change)" % carrying)
	print("    %d of %d engines bring a card; the other %d bring nothing" % [carrying, engines.size(), engines.size() - carrying])
	# NO LINEAGE TAKES A SLOT: the authored `slots` is the enablers' bar entries,
	# so the lineage's term is zero — and the five that carry a card take one entry
	# (six until HB, when the Beastmaster's summons became the class kit's card).
	# **BATCH HH §2 — `check_dv` §2's Holy slot tripwire was retired onto the second
	# arm of this loop**, which asks of every lineage what that tripwire asked of the
	# Holy: HG's control c4 moved her authored slots 0 -> 1 and both went red.
	# Retiring or narrowing it re-opens that tripwire.
	var entries := 0
	for spec in Classes.all_specs():
		ok(Classes.lineage_slots(String(spec)) == 0,
			"§0: the %s lineage takes %d slots" % [spec, Classes.lineage_slots(String(spec))])
		ok(Classes.core_slots(String(spec)) == Classes.enabler_slots(String(spec)),
			"§0: %s's authored slots (%d) are not its enablers' bar entries (%d)" % [
				spec, Classes.core_slots(String(spec)), Classes.enabler_slots(String(spec))])
		entries += Classes.enabler_slots(String(spec))
	ok(entries == 6, "§0: %d lineages' enablers take a bar entry — the six that carry a card (five until HL §1)" % entries)
	# EVERY HERO OPENS ON THE KIT'S THREE, and one earned card is a fourth — **AND
	# THE SHARPSHOOTER ON TWO (HB §4)**: his engine dismisses the pet, and the slot
	# it held is his for a drafted card. The one engine that dismisses is counted
	# apart, so the ones that do not still have to read three each.
	var threes := 0
	var twos := 0
	for key in SEATS:
		for pid in Classes.class_engines(key):
			var m := _member(key, Classes.engine_spec(String(pid)), [pid])
			var want_slots := 2 if Classes.dismisses_pet([pid]) else 3
			if int(_run.ability_slots_used(m)) == want_slots:
				if want_slots == 3:
					threes += 1
				else:
					twos += 1
			else:
				ok(false, "§0: a %s holding %s opens using %d slots, not the %d his kit takes" % [
					key, pid, _run.ability_slots_used(m), want_slots])
		var none := _member(key, "", [])
		ok(int(_run.ability_slots_used(none)) == 3, "§0: a %s holding no engine opens off three slots" % key)
		var pool: Array = Classes.draft_pool(key)
		none["bm_abilities"] = [pool[0]]
		ok(int(_run.ability_slots_used(none)) == 4, "§0: one earned card is not a fourth slot for a %s" % key)
	ok(threes == engines.size() - 1 and twos == 1,
		"§0: %d of %d engines open on three slots and %d on two — all but the Sharpshooter's one" % [threes, engines.size(), twos])


# ── §1 — NO CARD DELETED BY ACCIDENT ────────────────────────────────────────

func _s1_nothing_lost() -> void:
	print("\n§1 — every card that stopped travelling is in a pool")
	var overrides := 0
	# **BATCH HI §3 — A SECOND DEFINITION IS NAMED AS ONE.** HH's control c9a wrote a
	# second Aegis Wall into the Warden's table and this section went red on its count
	# with *"31 cards returned to a pool"* — true arithmetic, and the wrong problem: the
	# card had not returned from anywhere, it had been defined twice, and the resolver
	# chain was answering the first copy. The two FAIL lines below now say so, naming
	# every site the card is written at, off the one census (`Gate.definition_sites`,
	# which `check_hi` §0 asserts over every card). Neither condition moved.
	var defs: Dictionary = Gate.definition_sites()
	var twice_note := func(nm: String, not_what: String) -> String:
		var at: Array = defs.get(nm, [])
		if at.size() < 2:
			return ""
		return " — and %s is DEFINED %d TIMES (%s): a second definition, not %s (check_hi §0)" % [
			nm, at.size(), ", ".join(PackedStringArray(at)), not_what]
	for key in SEATS:
		var kit: Array = Classes.class_kit_names(key)
		var pool: Array = Classes.draft_pool(key)
		for spec in Classes.SPEC_IDS[key]:
			var shelf: Array = Classes.spec_draft_pool(String(spec))
			var en: Array = Classes.core_enablers(String(spec))
			for ab in Classes.spec_abilities(String(spec)):
				var n := String(ab.display_name)
				# BATCH HB §1 — A FOURTH HOME: A CALL OF THE KIT'S PET CARD. The
				# three summons keep their one definition here and are the three
				# calls Summon Companion chooses between at the cast, so a summon
				# whose card is in the kit is housed; one whose card is not is not.
				var call := int(kit.has(Classes.PET_CARD) and Classes.companion_call(
					String(n).get_slice(" ", 1).to_lower()) != null and n.begins_with("Summon "))
				var homes := int(en.has(n)) + int(kit.has(n)) + int(shelf.has(n)) + call
				# **BATCH HH §2 — `test_batch_ah`'s "left the kit" arm was retired onto
				# this one**: HG's control c1 wrote War Stomp back into the Warden's
				# definitions and both went red ("0 homes"). Retiring or narrowing it
				# re-opens that arm.
				ok(homes == 1, "§1: %s (the %s's) has %d homes among enabler, kit, shelf and the pet's calls — one%s" % [
					n, spec, homes, twice_note.call(n, "a card that lost its home")])
				if not en.has(n) and not kit.has(n) and call == 0:
					_returning[n] = [key, String(spec)]
			# THE BASICS THAT WERE A LINEAGE'S OVERRIDE, found on its shelf by the
			# one resolver that defines them.
			for n2 in shelf:
				if Classes.basic_override_ability(String(n2)) != null:
					_returning[String(n2)] = [key, String(spec)]
					overrides += 1
		for n3 in _returning:
			if String(_returning[n3][0]) != key:
				continue
			ok(pool.count(n3) == 1, "§1: %s is in the %s pool %d times — once" % [n3, key, pool.count(n3)])
			var ab3: Ability = Classes.pool_ability(String(n3))
			ok(ab3 != null and ab3.display_name == String(n3), "§1: %s does not resolve through the pool resolver" % n3)
			ok(not Classes.spec_pool(String(_returning[n3][1])).has(n3),
				"§1: %s is in a zone-boss pool as well" % n3)
	ok(overrides == 4, "§1: %d of the four former basic-attack overrides are on a shelf" % overrides)
	# GS §1's twenty-nine and HB §2's Tripwire, which left the class kit when
	# Summon Companion took its slot and landed on the Survivalist's shelf.
	var doubled := PackedStringArray()
	for n6 in _returning:
		var note6: String = twice_note.call(String(n6), "a card that returned")
		if note6 != "":
			doubled.append(note6.trim_prefix(" — and "))
	doubled.sort()
	# BATCH HL §1: Guard Change went back to travelling — an enabler, in no pool —
	# so it left this population, and GS's twenty-nine and HB's Tripwire are 29.
	ok(_returning.size() == 29, "§1: %d cards returned to a pool — GS §1 counted twenty-nine, HB's Tripwire the thirtieth, and HL §1 took Guard Change back to the Stances%s" % [
		_returning.size(), "" if doubled.is_empty() else "; " + "; ".join(doubled)])
	var per := {}
	for n4 in _returning:
		per[_returning[n4][0]] = int(per.get(_returning[n4][0], 0)) + 1
	var depths := PackedStringArray()
	for key in SEATS:
		depths.append("%s %d (+%d)" % [key, Classes.draft_pool(key).size(), int(per.get(key, 0))])
	print("    %d returning cards; class pools: %s" % [_returning.size(), ", ".join(depths)])
	# THE ENABLERS ARE IN NO POOL — the failure BO's table exists to prevent.
	# **BATCH HH §2 — `test_batch_bw`'s BO enabler arm was retired onto this one and
	# onto `test_batch_bp` §5's.** This asks five of its six enablers more strictly —
	# not in the CLASS pool — and `MINIMUM` leaves out the sixth, the Sharpshooter's,
	# because it is the Hunter's class basic: HG's control c3 put Bloodlust and Quick
	# Shot on their own shelves and this caught Bloodlust alone, so Quick Shot is `bp`
	# §5's to ask. Retiring or narrowing this re-opens that arm.
	for pid in MINIMUM:
		for n5 in MINIMUM[pid]:
			var cls := Classes.engine_class(String(pid))
			ok(not Classes.draft_pool(cls).has(n5), "§1: the enabler %s is in the %s draft pool" % [n5, cls])
	# DELETED, NOT ZEROED — and the names that replaced them are live. The names are
	# split so this file's own source never spells them whole.
	var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/classes.gd"))
	for dead in ["ENGINE_" + "BOUND", "engine_" + "bound(", "apply_kit_" + "overrides(", "_carry_" + "enablers("]:
		ok(not src.contains(dead), "§1: `%s` still has code in `classes.gd`" % dead)
	for live in ["static func lineage_opening(", "static func basic_override_ability("]:
		ok(src.contains(live), "§1: `%s` is gone from `classes.gd`" % live)
	var builder := _static_body(src, "opening_kit")
	ok(builder.contains("lineage_opening("),
		"§1: the kit builder no longer reads `lineage_opening` — a lineage opens with something else")
	ok(not builder.contains("spec_abilities("),
		"§1: the kit builder reads a lineage's whole definition table again")


# ── §2 — WHO IS OFFERED THEM ────────────────────────────────────────────────

func _board() -> Node:
	var over := {}
	for seat in 4:
		over[seat] = {"engines": []}
	return await Gate.spawn(self, NO_LINEAGE, {"deterministic": true, "party": over})


func _dress(s: Node, caster: BattleUnit) -> void:
	for e in s.get("enemies"):
		if e.dead:
			continue
		e.max_hp = 100000
		e.hp = int(e.max_hp * 0.5)
		e.pressure = 30
		s._apply_status(e, "burn", 5, 12, 0, caster)
		s._apply_status(e, "chilled", 5, 0, 0, caster)
		s._apply_status(e, "poison", 5, 12, 0, caster)
	for h in s.get("heroes"):
		if h.is_companion:
			continue
		h.hp = maxi(int(h.max_hp * 0.5), 1)
		h.resource = 99999
		h.max_resource = 99999
		h.cooldowns.clear()


func _snap(s: Node) -> String:
	var parts := PackedStringArray()
	for h in s.get("heroes"):
		parts.append("%d|%d|%s|%s|%s" % [h.hp, h.resource, str(h.stance), h.second_resource,
			str(h.statuses.map(func(x): return String(x.id)))])
	for e in s.get("enemies"):
		parts.append("%d|%d|%s" % [e.hp, e.pressure, str(e.statuses.map(func(x): return String(x.id)))])
	return "/".join(parts)


# One card cast by a hero of its class holding no engine: [usable, moved].
func _cast_bare(card: String, key: String, call_companion: bool) -> Array:
	var s: Node = await _board()
	var u: BattleUnit = _hero(s, key)
	if u == null:
		await _clear(s)
		return [false, false]
	for h in s.get("heroes"):
		h.engines = []
	_dress(s, u)
	var foes: Array = s.get("enemies").filter(func(e): return not e.dead)
	if call_companion:
		await s._resolve(u, Classes.pool_ability("Call the Wilds"), foes[0], "good")
	u.resource = 99999
	u.cooldowns.clear()
	var ab: Ability = Classes.pool_ability(card)
	var target: BattleUnit = u if ab.target == Ability.Target.ALLY else foes[0]
	seed(20260918)
	var before := _snap(s)
	var usable := bool(s._ability_usable(u, ab))
	if usable:
		await s._resolve(u, ab, target, "good")
	var moved := _snap(s) != before
	await _clear(s)
	return [usable, moved]


func _s2_who_is_offered() -> void:
	print("\n§2 — who is offered a returning card")
	var gated := 0
	var working := 0
	var ruled := 0
	for card in _returning:
		var key := String(_returning[card][0])
		var eng := Classes.engine_read(String(card))
		var r: Array = await _cast_bare(String(card), key, false)
		# **BATCH HD §1 — A RETURNING CARD GATED BY RULING, NOT BY WHAT A CAST
		# SHOWS.** Guard Change came back to the Swordmaster's shelf at GS and is a
		# row of the card gate since HD, by the designer's ruling — and it still
		# casts without the Stances, which is WHY it is a ruling and not one of the
		# three rows GS's cast derived. So it is not the arm below (refused without
		# its engine), and it is not counted in GS's three: it is asserted castable
		# and moving the board with no engine, and counted apart. Its offer is
		# asked below with every other row's, both directions.
		if eng != "" and Classes.engine_read_ruled(String(card)) != "":
			ruled += 1
			ok(bool(r[0]) and bool(r[1]),
				"§2: %s is a RULED row (%s) and a %s holding no engine can no longer cast it — the cast test would find it now (usable %s, moved %s)" % [
					card, Classes.engine_read_ruled(String(card)), key, r[0], r[1]])
			continue
		if eng != "":
			gated += 1
			ok(not bool(r[0]), "§2: %s is gated on %s and a %s holding none can cast it" % [card, eng, key])
			# A ROW FOR KILL COMMAND WOULD PASS THE LINE ABOVE ON A BARE BOARD, so its
			# gated arm is driven with the companion an earned Call the Wilds calls —
			# the door that opens without an engine, and the reason it is not a row.
			if String(card) == "Kill Command":
				var rk: Array = await _cast_bare(String(card), key, true)
				ok(not bool(rk[0]),
					"§2: Kill Command is a row of `ENGINE_READ` and opens on an earned Call the Wilds with no engine — it is conditional on a card, not an engine")
		else:
			# KILL COMMAND IS THE ONE THAT NEEDS A BODY ON THE FIELD, AND AN EARNED
			# CALL THE WILDS SUMMONS ONE WITH NO ENGINE — the arm is that, not a bare
			# board, which is exactly why it is not a row.
			if String(card) == "Kill Command":
				ok(not bool(r[0]), "§2: Kill Command cast with no companion standing")
				r = await _cast_bare(String(card), key, true)
			ok(bool(r[0]) and bool(r[1]),
				"§2: %s is offered to a %s holding no engine and does nothing for him (usable %s, moved %s)" % [
					card, key, r[0], r[1]])
			if bool(r[0]) and bool(r[1]):
				working += 1
	print("    %d refused without their engine (rows of `ENGINE_READ`), %d work with none, %d gated by ruling (HD §1)" % [
		gated, working, ruled])
	ok(gated == 3, "§2: %d returning cards are gated by what a cast shows — GS derived three" % gated)
	# **BATCH HL §1 — THE RULED BRANCH ABOVE HAS NO MEMBER NOW, AND THIS SAYS SO.**
	# Guard Change was its one card; it travels with the Stances again and is no
	# returning card, so the branch is kept for the next ruled row and its count is
	# asserted, so a card arriving there is a line moved on purpose.
	ok(ruled == 0, "§2: %d returning cards are gated by ruling — HL §1 took Guard Change back to the Stances, and none is left" % ruled)
	ok(gated + working + ruled == _returning.size(), "§2: %d of %d returning cards were driven" % [
		gated + working + ruled, _returning.size()])
	# THE OFFER DOOR, BOTH DIRECTIONS: offered to none exactly when ungated, and
	# offered to the holder when gated.
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.party[i]["awakened"] = true
		_run.party[i]["spec"] = ""
		_run.party[i]["engines"] = []
	_run.specs_chosen = true
	for card in _returning:
		var key2 := String(_returning[card][0])
		var m: Dictionary = _run.party[SEATS.find(key2)]
		var eng2 := Classes.engine_read(String(card))
		var bare: Array = _run.draft_pool_left(m)
		# feat/shared-mechanics (LU): a card that pays off a mechanic outside its class's access is offered to nobody of the
		# class (none today: no access means no payoffs, the designer, 23 Dec), so the ungated arm asks access too.
		ok(bare.has(card) == (eng2 == "" and Classes.access_ok(String(card))),
			"§2: a %s holding no engine is %s %s" % [key2, "offered" if bare.has(card) else "not offered", card])
		if eng2 != "":
			m["engines"] = [{"engine": eng2, "equipped": true}]
			ok((_run.draft_pool_left(m) as Array).has(card) == Classes.access_ok(String(card)),
				"§2: a %s holding %s is not offered %s (or is, a payoff outside his access)" % [key2, eng2, card])
			m["engines"] = []


# ── §3 — THE WARRIOR'S KIT ──────────────────────────────────────────────────

func _s3_the_warrior_kit() -> void:
	print("\n§3 — Crushing Blow, Pommel Strike, Mocking Blow")
	ok(Classes.class_kit_names("warrior") == WARRIOR_KIT,
		"§3: the Warrior kit is %s" % str(Classes.class_kit_names("warrior")))
	for key in SEATS:
		ok(not Classes.class_kit_names(key).has("Bloodlust"), "§3: Bloodlust is in the %s kit" % key)
		ok(not Classes.draft_pool(key).has("Bloodlust") and not Classes.draft_pool(key).has("Pommel Strike"),
			"§3: Bloodlust or Pommel Strike is in the %s draft pool" % key)
	ok(Classes.core_enablers("berserker") == ["Bloodlust"], "§3: Bloodlust is not the Berserker's enabler")
	ok(Classes.engine_read("Pommel Strike") == "", "§3: Pommel Strike is gated on an engine")
	# A WARRIOR WITH NO ENGINE, IN A LIVE FIGHT.
	var s: Node = await Gate.spawn(self, NO_LINEAGE, {"party": {0: {"engines": []}}})
	var w: BattleUnit = _hero(s, "warrior")
	var got: Array = _names(w.abilities) if w != null else []
	ok(got == ["Strike"] + WARRIOR_KIT, "§3: a Warrior with no engine opens a fight with %s" % str(got))
	print("    a Warrior with no engine opens with: %s" % ", ".join(PackedStringArray(got)))
	await _clear(s)
	# BLOODLUST ONCE, AND NO SLOT FOR IT — three routes to it, and one without it.
	var cases := [
		["the Berserker", "berserker", ["bloodrage"], 1],
		["the Berserker with the Warden's rune second", "berserker", ["bloodrage", "heavy_plating"], 1],
		["a Warden with the Berserker's rune second", "warden", ["heavy_plating", "bloodrage"], 1],
		["a Berserker who dropped his rune", "berserker", [], 0],
		["a Warden", "warden", ["heavy_plating"], 0],
	]
	for c in cases:
		var m := _member("warrior", String(c[1]), c[2])
		var kit: Array = _run.opening_kit_names(m)
		ok(kit.count("Bloodlust") == int(c[3]),
			"§3: %s holds Bloodlust %d times (%s)" % [c[0], kit.count("Bloodlust"), str(kit)])
		ok(int(_run.ability_slots_used(m)) == 3, "§3: %s opens using %d slots" % [c[0], _run.ability_slots_used(m)])
		# THE SPAWN AGREES WITH THE BUILDER.
		var over := {0: {"spec": String(c[1]), "engines": m["engines"]}}
		var s2: Node = await Gate.spawn(self, [String(c[1]), "", "", ""], {"party": over})
		var w2: BattleUnit = _hero(s2, "warrior")
		var live: Array = _names(w2.abilities) if w2 != null else []
		ok(live.count("Bloodlust") == int(c[3]) and live == kit,
			"§3: in a fight %s holds %s against the builder's %s" % [c[0], str(live), str(kit)])
		await _clear(s2)
	# POMMEL STRIKE READS NO ENGINE: its Stun lands from a Warrior holding none.
	var s3: Node = await _board()
	var w3: BattleUnit = _hero(s3, "warrior")
	_dress(s3, w3)
	var foe: BattleUnit = s3.get("enemies").filter(func(e): return not e.dead and not e.is_boss)[0]
	foe.remove_status("stunned")
	w3.resource = 999
	await s3._resolve(w3, Classes.pool_ability("Pommel Strike"), foe, "good")
	ok(foe.has_status("stunned"), "§3: Pommel Strike from a Warrior holding no engine lays no Stun")
	# THE BOT CASTS IT — once the taunt is up, at a mark the Stun can land on.
	w3.cooldowns.clear()
	w3.resource = 999
	for e in s3.get("enemies"):
		e.remove_status("stunned")
		s3._apply_status(e, "mocked", 4, s3.get("heroes").find(w3))
	var pick: Array = s3._bot_class_kit_pick(w3)
	ok(not pick.is_empty() and pick[0].display_name == "Pommel Strike",
		"§3: the bot's class-kit branch does not cast Pommel Strike (%s)" % (
			"nothing" if pick.is_empty() else pick[0].display_name))
	for e2 in s3.get("enemies"):
		e2.remove_status("mocked")
	var pick2: Array = s3._bot_class_kit_pick(w3)
	ok(not pick2.is_empty() and pick2[0].display_name == "Mocking Blow",
		"§3: with no enemy held to him the bot's first kit card is not the taunt (%s)" % (
			"nothing" if pick2.is_empty() else pick2[0].display_name))
	await _clear(s3)


# ── §4 — THE RULE, WHEREVER A RUNE'S TEXT RENDERS ───────────────────────────

func _s4_the_rule_everywhere() -> void:
	print("\n§4 — an engine rune shows its rule, and nothing else")
	var ids: Array = []
	for pid in _all_engines():
		ids.append(Runes.engine_rune_id(pid))
	# THE DOOR.
	var door := 0
	for id in ids:
		var pid2 := String(Runes.config(String(id))["engine"])
		var rule: String = Runes.engine_text(pid2)
		var ph := String(Runes.config(String(id))["desc"])
		var r: Dictionary = Runes.build(String(id))
		ok(Runes.shown_desc(r) == rule, "§4: the door does not answer %s's rule" % id)
		ok(not Runes.shown_desc(r).contains(ph), "§4: %s shows its placeholder" % id)
		ok(rule.length() > ph.length() * 2, "§4: %s's rule text is no longer than its placeholder (%s)" % [id, rule])
		# LIVE, NOT OFF THE INSTANCE: an instance saved with GK's words still shows the rule.
		var stale := r.duplicate()
		stale["desc"] = "%s %s" % [ph, rule]
		ok(Runes.shown_desc(stale) == rule, "§4: a saved %s shows the words it was saved with" % id)
		door += 1
	var ordinary := 0
	for rid in Runes.ids():
		if Runes.is_engine_rune(String(rid)) or Runes.is_retired(String(rid)):
			continue
		var o: Dictionary = Runes.build(String(rid))
		ok(Runes.shown_desc(o) == String(o["desc"]), "§4: the door rewrites the ordinary rune %s" % rid)
		ordinary += 1
	ok(door == _all_engines().size() and ordinary >= 20, "§4: the door was asked of %d engine runes and %d ordinary ones" % [door, ordinary])
	print("    the door: %d engine runes answer their rule; %d ordinary runes their own desc" % [door, ordinary])
	# NO GAME SCRIPT READS A RUNE'S DESC AROUND IT. Every rune a screen shows is
	# named `rune`, `er`, `r` or `offer["rune"]` at its render site; the positive
	# arm is the door's own six calls.
	var calls := 0
	# BATCH IH §3 — the hero sheet's rune block left it, and the kit preview — which shows a rune's
	# text read-only, as that block did — is the fourth screen swept in its place.
	for f in ["shop_screen.gd", "map_screen.gd", "kit_preview.gd", "spec_choice_screen.gd"]:
		var code := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f))
		calls += code.count("Runes.shown_desc(")
		for needle in ['rune["desc"]', 'er["desc"]', 'rune.get("desc"', 'er.get("desc"']:
			ok(not code.contains(needle), "§4: `%s` reads a rune's desc around the door (%s)" % [f, needle])
	# **BATCH HK — THIRTEEN, NOT SIX: THE BAG ADDED SEVEN SURFACES THAT SHOW A RUNE'S TEXT**,
	# and each asks the door: the Peddler's sale rows (`shop_screen`), and on the map the
	# crest button's tooltip, the bag panel's crest rows and its bag rows, the full-bag
	# panel's drop and its twenty, and the swap chooser. Still an equality, so an eighth
	# surface — or one of these reading `desc` around the door — moves a line here; §4b
	# drives the three that show a rune an engine rune can be (the bag, the full-bag
	# panel, the sale rows) with all twenty-four.
	# **BATCH LJ §2 — FIFTEEN CALLS, STILL THIRTEEN SURFACES.** The rune panel's two rows (a core rune's and a rune's)
	# became the hero window's two tiles, and each tile asks the door twice: once for the words it draws and once for
	# its hover, which carries the whole rule the tile cuts (`_hw_engine_tile_args`, `_hw_rune_tile_args`). No surface
	# was added or lost; the picks screen's rune card is the draft screen's rune section, one call as it was.
	# **BATCH LK §2/§3 — SIXTEEN CALLS, STILL THIRTEEN SURFACES.** Four calls went: the bag panel's crest row and its bag
	# rows (`_open_bag_panel`, one each) and the full-bag panel's drop and its twenty (`_check_rune_drops`, removed). Five
	# came: the bag window's tile (`_bag_tile_args`, its words and its hover — one builder for the crest's tiles and the
	# bag's, so those two surfaces ask twice between them), the waiting rune on a row with no room (`_pk_road_row`, its
	# whole for the detail box) and each rune its hero holds, a tile of that row (its foot and its hover, twice). The
	# crest's tooltip is the one bag door's now (`_draw_bag_row`), one call as it was.
	# **feat/party-picks — SEVENTEEN CALLS, FOURTEEN SURFACES**: a pick of runes for the heroes is a row of tiles
	# (`_pk_party_row`), each rune tile's words and its detail drawn from one call.
	ok(calls == 17, "§4: the four screens ask the door %d times — fourteen surfaces render a rune's text, the hero window's two tiles twice each (their words and their hover) and a held rune's tile on a row with no room twice (its foot and its hover), the bag window's crest and bag tiles one builder's two, a rune tile of a pick for the heroes once: seventeen" % calls)
	await _s4b_the_surfaces(ids)


func _s4b_the_surfaces(ids: Array) -> void:
	# THE PEDDLER. One offer at a time, so the height read is this rune's alone.
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.party[i]["awakened"] = true
		_run.party[i]["spec"] = ""
		_run.party[i]["engines"] = []
	_run.specs_chosen = true
	_run.active = true
	_run.gold = 999
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 8)
	var shop: Node = current_scene
	ok(Gate.scene_name(self) == "Shop", "§4: the Peddler is not on screen (%s)" % Gate.scene_name(self))
	var fit := {"shop": [], "pouch": [], "offer": []}
	var shown := {"shop": 0, "pouch": 0, "offer": 0, "preview": 0, "bag": 0, "room": 0, "held": 0, "sale": 0}
	for id in ids:
		var cls := Classes.engine_class(String(Runes.config(String(id))["engine"]))
		var r: Dictionary = Runes.build(String(id))
		shop.offers = [{"member_idx": SEATS.find(cls), "rune": r}]
		shop._draw_screen()
		await Gate.frames(self, 3)
		# **BATCH HE §4 — THE ROW LOST ITS `[Class]` BAND**, the word this arm found
		# it by; it reads `<name>  (for <class> <n>)` now, so the arm finds it by that.
		var l: Control = _label_with(shop, String(r["name"]) + "  (for ")
		if _shows(l, String(id), "the Peddler"):
			shown["shop"] += 1
			fit["shop"].append([String(id), int(_panel_of(l).size.y)])
	# THE POUCH AND AN OFFER, ON THE MAP.
	# **BATCH LJ §2 — THE POUCH IS THE HERO WINDOW'S RUNES TAB** (`_open_rune_panel` opens it there): the engine he wears
	# is a tile in a CORE RUNES slot, found by the meta the game marks it with (`hero_tile`, its name). Its fit is read
	# against the tile's own rect — nothing scrolls — where it was read against the screen's foot.
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 10)
	var mp: Node = current_scene
	ok(Gate.scene_name(self) == "Map", "§4: the map is not on screen (%s)" % Gate.scene_name(self))
	for id2 in ids:
		var cls2 := Classes.engine_class(String(Runes.config(String(id2))["engine"]))
		var idx := SEATS.find(cls2)
		var r2: Dictionary = Runes.build(String(id2))
		r2["equipped"] = true
		_run.party[idx]["engines"] = [r2]
		_close_overlays(mp)
		await Gate.frames(self, 2)
		mp._open_rune_panel(idx)
		await Gate.frames(self, 3)
		var ov2: Node = Gate.overlay(mp, 60)
		var t2: Control = _tile_named(ov2, String(r2["name"])) if ov2 != null and String(ov2.get_meta("tab", "")) == "runes" else null
		if _shows_tile(t2, String(t2.tooltip_text) if t2 != null else "", String(id2), "the pouch"):
			shown["pouch"] += 1
			fit["pouch"].append([String(id2), int(t2.get_global_rect().end.y), _fits(t2),
				_shown(_tile_desc(t2)) != Runes.engine_text(String(r2["engine"])).replace("\n", " ")])
		_run.party[idx]["engines"] = []
	_close_overlays(mp)
	# **BATCH LJ §1 — AN OFFER IS A ROW OF THE ONE PICKS SCREEN**, opened by the same CHOOSE door: each rune a card (a
	# Button bound `_stage_draft_rune(idx, name)`, found by that binding) whose words are the rule cut to its lines; the
	# whole rule is the detail box's (meta `picks_detail`) when the pointer is over the card — driven by the card's own
	# `mouse_entered`. The screen is shut without committing (`_shut_hero_draft`) before the next offer.
	for key in SEATS:
		var idx2 := SEATS.find(key)
		var six: Array = Classes.class_engines(key).map(func(p): return Runes.engine_rune_id(String(p)))
		for h in ceili(six.size() / 3.0):  # BATCH LW — threes, and a class of seven one card more
			var trip: Array = []
			for rid in six.slice(h * 3, h * 3 + 3):
				trip.append(Runes.build(String(rid)))
			_run.party[idx2]["rune_candidates"] = [trip]
			_run.party[idx2]["rune_picks_owed"] = 1
			_close_overlays(mp)
			await Gate.frames(self, 2)
			mp._open_hero_draft(idx2)  # BATCH ID §1 — the CHOOSE door; the pick overlay is retired
			await Gate.frames(self, 3)
			var pov: Node = Gate.hero_draft(mp)
			var bottom := 0
			for rr in trip:
				var card: Button = Gate.bound_button(pov, "_stage_draft_rune", [idx2, String(rr["name"])]) \
					if pov != null else null
				var whole := ""
				if card != null:
					card.emit_signal("mouse_entered")
					await Gate.frames(self, 1)
					whole = _detail_text(pov)
				if _shows_tile(card, whole, String(rr["id"]), "an offer"):
					shown["offer"] += 1
					bottom = maxi(bottom, int(card.get_global_rect().end.y))
			fit["offer"].append(["%s %d" % [key, h], bottom])
			mp._shut_hero_draft()
			_run.party[idx2]["rune_picks_owed"] = 0
			_run.party[idx2]["rune_candidates"] = []
	_close_overlays(mp)
	# THE KIT PREVIEW — the read-only list of a hero's runes; the hero sheet was this surface
	# until IH §3 took its rune block off it (the panels show what he wears).
	# **BATCH LJ §2 — THE HERO WINDOW, READ-ONLY** (`_open_kit_preview`, opened on its Abilities tab): its runes are on its
	# Runes tab, reached through the tab button the window binds (`_hw_switch(idx, "runes", true, window)`), which opens
	# the read-only window again on that tab; the engine is its tile there.
	for id4 in ids:
		var cls4 := Classes.engine_class(String(Runes.config(String(id4))["engine"]))
		var idx4 := SEATS.find(cls4)
		var r4: Dictionary = Runes.build(String(id4))
		r4["equipped"] = true
		_run.party[idx4]["engines"] = [r4]
		var kp: Node = mp.call("_open_kit_preview", idx4)
		await Gate.frames(self, 3)
		var tab: Button = Gate.bound_button(kp, "_hw_switch", [idx4, "runes", true, kp]) if kp != null else null
		var kr: Node = null
		if tab != null:
			tab.emit_signal("pressed")
			await Gate.frames(self, 3)
			for c4 in mp.get_children():
				if c4.has_meta("hero_window_ro") and not c4.is_queued_for_deletion() \
						and String(c4.get_meta("tab", "")) == "runes":
					kr = c4
		var t4: Control = _tile_named(kr, String(r4["name"])) if kr != null else null
		if _shows_tile(t4, String(t4.tooltip_text) if t4 != null else "", String(id4), "the kit preview"):
			shown["preview"] += 1
		for c5 in mp.get_children():
			if c5.has_meta("hero_window_ro"):
				c5.queue_free()
		await Gate.frames(self, 1)
		_run.party[idx4]["engines"] = []
	# ── BATCH HK §2/§3 — THE BAG'S THREE SURFACES, ASKED THE SAME QUESTION ─────
	# An engine rune in the bag, one waiting on the full-bag panel, and one on the
	# Peddler's sale rows each show the engine's RULE and never its placeholder.
	# **EACH INSTANCE CARRIES A STALE `desc` — THE ENTRY'S PLACEHOLDER — ON PURPOSE.**
	# A fresh build's `desc` IS the rule (`Runes._engine_fields`), so a surface reading
	# it around the door shows the right words and a drive of fresh builds cannot tell
	# the two apart (HK's control G8 read §4's count red and this green). The door
	# exists for the instance that rides a save while the rule moves; this is that
	# instance, constructed, so a read around the door shows the placeholder here.
	# **BATCH LK §3 — THE BAG IS A WINDOW OF TILES** (`_open_bag_panel`, meta `bag_window`): its row of `<name>  (for …)`
	# words, which this arm found it by, is a tile now (`_hw_rune_tile`, meta `hero_tile` its name), the rule cut at a word
	# to its lines and whole on its hover (its tooltip) — asked as the hero window's tile is (`_shows_tile`).
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 8)
	var mpb: Node = current_scene
	for id5 in ids:
		var r5: Dictionary = Runes.build(String(id5))
		r5["desc"] = String(Runes.config(String(id5))["desc"])
		_run.rune_bag = [r5]
		_run.pending_rune_drops = []
		_close_overlays(mpb)
		mpb._bag_panel_open = false
		await Gate.frames(self, 2)
		mpb._open_bag_panel()
		await Gate.frames(self, 3)
		var bw: Array = _with_meta(mpb, "bag_window")
		var t5: Control = _tile_named(bw[0], String(r5["name"])) if bw.size() == 1 else null
		if _shows_tile(t5, String(t5.tooltip_text) if t5 != null else "", String(id5), "the bag"):
			shown["bag"] += 1
	_close_overlays(mpb)
	mpb._bag_panel_open = false
	# BATCH HR §1 — THE PANEL IS HIS HOLDING'S: an engine rune waits on its hero's panel
	# when he holds all he can, so his own class's runes fill his eight (named runes on a
	# hero who can wear them) where HK filled the bag's twenty.
	# **BATCH LK §2 — NO ROOM IS A ROW OF THE PICKS SCREEN.** The full-holding window is gone: the waiting rune is a row
	# (`_pk_road_row`, meta `pick_row` "room:<k>") of the one picks screen, opened by the arrival walk's door
	# (`_open_picks_screen`). The row draws the rune's NAME; its whole text, the rule, is the detail box's when the pointer
	# is over the row (`_picks_show`, driven by the row's own `mouse_entered`). Each rune he holds is a tile of that row
	# (`_pk_road_tile`, bound `_stage_road("room:<k>", "drop:<name>")`), its foot the rune's text cut to a line and its
	# hover the whole — a surface HK's panel had too (*its twenty*) and this arm never drove: so one of his eight is a
	# second instance of the same engine rune, held unworn and as stale as the waiting one, and its tile is asked as well.
	for id6 in ids:
		var r6: Dictionary = Runes.build(String(id6))
		r6["desc"] = String(Runes.config(String(id6))["desc"])
		var h6: Dictionary = Runes.build(String(id6))
		h6["desc"] = String(Runes.config(String(id6))["desc"])
		h6["equipped"] = false
		var hi6: int = _run.holder_index(r6)
		var his: Array = []
		for fid2 in Runes.ids():
			var fe2: Dictionary = Runes.config(String(fid2))
			if his.size() < int(_run.HERO_HOLD_CAP) - 1 and not Runes.is_retired(String(fid2)) \
					and not Runes.is_engine_rune(String(fid2)) and hi6 >= 0 \
					and String(fe2.get("scope", "")) == "class:%s" % String(_run.party[hi6]["key"]):
				his.append(Runes.build(String(fid2)))
		if hi6 >= 0:
			_run.party[hi6]["runes"] = his
			_run.party[hi6]["engines"] = [h6]
		_run.rune_bag = []
		_run.pending_rune_drops = [r6]
		mpb._shut_hero_draft()
		_close_overlays(mpb)
		await Gate.frames(self, 2)
		mpb._open_picks_screen()
		await Gate.frames(self, 3)
		var pov6: Node = Gate.hero_draft(mpb)
		var rows6: Array = _with_meta(pov6, "pick_row").filter(func(n): return String(n.get_meta("pick_row")) == "room:0")
		var row6: Control = rows6[0] if rows6.size() == 1 else null
		var whole6: String = await _hover_detail(pov6, row6)
		if _shows_whole(row6, whole6, String(id6), "the row with no room"):
			shown["room"] += 1
		var t6: Button = Gate.bound_button(pov6, "_stage_road", ["room:0", "drop:" + String(h6["name"])]) \
			if pov6 != null else null
		var whole7: String = await _hover_detail(pov6, t6)
		if _shows_cut(t6, _road_foot(t6), whole7, String(id6), "a held rune's tile on that row"):
			shown["held"] += 1
		mpb._shut_hero_draft()
		if hi6 >= 0:
			_run.party[hi6]["runes"] = []
			_run.party[hi6]["engines"] = []
	_run.pending_rune_drops = []
	await Gate.frames(self, 2)
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 8)
	var shop2: Node = current_scene
	shop2.offers = []
	# BATCH HR §1 — THE SALE ROW OF A RUNE ITS HERO HOLDS (`held by <hero>`), the rows'
	# population since the bag split: the rune on his engine list, unworn.
	for id8 in ids:
		var r8: Dictionary = Runes.build(String(id8))
		r8["desc"] = String(Runes.config(String(id8))["desc"])
		var hi8: int = _run.holder_index(r8)
		var keep8: Array = (_run.party[hi8]["engines"] as Array).duplicate() if hi8 >= 0 else []
		if hi8 >= 0:
			_run.party[hi8]["engines"] = keep8 + [r8]
		_run.rune_bag = []
		shop2._draw_screen()
		await Gate.frames(self, 3)
		if _shows(_label_with(shop2, String(r8["name"]) + "  (held by "), String(id8), "the Peddler's sale rows"):
			shown["sale"] += 1
		if hi8 >= 0:
			_run.party[hi8]["engines"] = keep8
	_run.rune_bag = []
	var all_n := _all_engines().size()
	for k in shown:
		ok(int(shown[k]) == all_n, "§4: %s showed the rule for %d of %d engine runes" % [k, shown[k], all_n])
	print("    the rule, and no placeholder: the Peddler %d, the hero window's Runes tab %d, an offer on the picks screen %d, the kit preview's Runes tab %d, the bag's window %d, a row with no room %d, a held rune's tile on it %d, the Peddler's sale rows %d — of %d each" % [
		shown["shop"], shown["pouch"], shown["offer"], shown["preview"], shown["bag"], shown["room"], shown["held"],
		shown["sale"], all_n])
	# THE FIT, MEASURED AND PRINTED — the brief asked for the measurement, not a repair.
	var over_shop := 0
	var worst_shop := ["", 0]
	for e in fit["shop"]:
		if int(e[1]) > 130:
			over_shop += 1
		if int(e[1]) > int(worst_shop[1]):
			worst_shop = e
	# BATCH LJ §2 — the pouch's tile: its bottom on the screen, whether its words are drawn inside it, and whether the
	# rule was cut to it (read whole on its hover).
	var over_pouch := 0
	var worst_pouch := ["", 0]
	var spill_pouch: Array = []
	var cut_pouch := 0
	for e2 in fit["pouch"]:
		if int(e2[1]) > 864:
			over_pouch += 1
		if int(e2[1]) > int(worst_pouch[1]):
			worst_pouch = e2
		if not bool(e2[2]):
			spill_pouch.append(String(e2[0]))
		if bool(e2[3]):
			cut_pouch += 1
	var worst_offer := 0
	for e3 in fit["offer"]:
		worst_offer = maxi(worst_offer, int(e3[1]))
	print("    FIT — the Peddler: %d of %d rune panels outgrow their 130 px row (the tallest %s, %d px, %d over)" % [
		over_shop, all_n, worst_shop[0], worst_shop[1], int(worst_shop[1]) - 130])
	print("    FIT — the hero window's Runes tab, one engine worn: %d of %d tiles run past the 864-unit screen (the lowest %s, bottom %d, %d over); %d draw their words past their tile%s; %d rules cut to the tile, read whole on hover" % [
		over_pouch, all_n, worst_pouch[0], worst_pouch[1], int(worst_pouch[1]) - 864, spill_pouch.size(),
		"" if spill_pouch.is_empty() else " (%s)" % ", ".join(PackedStringArray(spill_pouch)), cut_pouch])
	print("    FIT — an offer of three on the picks screen: the lowest card ends at %d of 864" % worst_offer)
	var offers_n := 0
	for ck in SEATS:
		offers_n += ceili(Classes.class_engines(ck).size() / 3.0)
	ok(fit["shop"].size() == all_n and fit["pouch"].size() == all_n and fit["offer"].size() == offers_n,
		"§4: the fit was measured on %d / %d / %d surfaces" % [fit["shop"].size(), fit["pouch"].size(), fit["offer"].size()])


func _shows(l: Control, id: String, where: String) -> bool:
	if l == null:
		ok(false, "§4: %s draws no line for %s" % [where, id])
		return false
	var pid := String(Runes.config(id)["engine"])
	var rule: String = Runes.engine_text(pid)
	var ph := String(Runes.config(id)["desc"])
	var good := _shown(l).contains(rule) and not _shown(l).contains(ph)
	ok(good, "§4: %s shows %s as `%s`" % [where, id, _shown(l).left(90)])
	return good


# ── BATCH LJ — A TILE OF THE HERO WINDOW OR OF THE PICKS SCREEN ─────────────
# A tile draws a rune's rule cut at a word to its lines (`_pk_clip`); the whole rule is its hover — the tile's tooltip
# in the hero window, the detail box on the picks screen — passed in as `whole`. It shows the rule when its words are
# the rule's (whole, or cut with an ellipsis), its hover holds the whole rule, and neither holds the placeholder.
func _shows_tile(t: Control, whole: String, id: String, where: String) -> bool:
	return _shows_cut(t, _tile_desc(t), whole, id, where)


# The same question of a tile whose cut words are `d` — the hero window's wrapping label, or (BATCH LK §2) the one-line
# foot of a held rune's tile on a row with no room.
func _shows_cut(t: Control, d: Control, whole: String, id: String, where: String) -> bool:
	if t == null or d == null:
		ok(false, "§4: %s draws no line for %s" % [where, id])
		return false
	var pid := String(Runes.config(id)["engine"])
	var rule: String = Runes.engine_text(pid)
	var ph := String(Runes.config(id)["desc"])
	var good := _cut_of(_shown(d), rule) and not _shown(d).contains(ph) \
		and whole.contains(rule) and not whole.contains(ph)
	ok(good, "§4: %s shows %s as `%s` (its hover `%s`)" % [where, id, _shown(d).left(90), whole.left(60)])
	return good


# ── BATCH LK §2 — A ROW WITH NO ROOM ─────────────────────────────────────────
# The row draws the waiting rune's name and no words of it: its whole text is the detail box's alone, on the row's
# hover. It shows the rule when that hover holds the rule and not the placeholder.
func _shows_whole(row: Control, whole: String, id: String, where: String) -> bool:
	if row == null:
		ok(false, "§4: %s draws no line for %s" % [where, id])
		return false
	var rule: String = Runes.engine_text(String(Runes.config(id)["engine"]))
	var ph := String(Runes.config(id)["desc"])
	var good := whole.contains(rule) and not whole.contains(ph)
	ok(good, "§4: %s shows %s as `%s`" % [where, id, whole.left(90)])
	return good


# A held rune's tile on that row draws its name, then its foot under it: the foot is the label drawn after the name.
func _road_foot(t: Node) -> Control:
	if t == null:
		return null
	var labels: Array = t.get_children().filter(func(c): return c is Label or c is RichTextLabel)
	return labels[1] if labels.size() == 2 else null


# The detail box's words once the pointer enters `c` — the box wiped first, so words an earlier hover left there (the
# waiting rune and a held copy of it carry the same rule) are never read as this one's.
func _hover_detail(ov: Node, c: Control) -> String:
	if ov == null or c == null:
		return ""
	for box in _with_meta(ov, "picks_detail"):
		for l in (box as Node).get_children():
			if l is Label or l is RichTextLabel:  # the body a RichTextLabel since LQ
				l.set("text", "")
	c.emit_signal("mouse_entered")
	await Gate.frames(self, 1)
	return _detail_text(ov)


func _with_meta(n: Node, key: String) -> Array:
	var out: Array = []
	_collect_meta(n, key, out)
	return out


func _collect_meta(n: Node, key: String, out: Array) -> void:
	if n == null or n.is_queued_for_deletion():
		return
	if n.has_meta(key):
		out.append(n)
	for c in n.get_children():
		_collect_meta(c, key, out)


func _tile_named(n: Node, nm: String) -> Control:
	for t in _with_meta(n, "hero_tile"):
		if String((t as Node).get_meta("hero_tile")) == nm:
			return t
	return null


# The label a tile draws its words in: the one that wraps (the name, the tag and the foot are one line each).
func _tile_desc(t: Node) -> Control:
	if t == null:
		return null
	for c in t.get_children():
		if (c is Label or c is RichTextLabel) and int(c.get("autowrap_mode")) != TextServer.AUTOWRAP_OFF:
			return c
	return null


func _cut_of(shown: String, whole: String) -> bool:
	var flat := whole.replace("\n", " ")
	if shown == flat:
		return true
	if not shown.ends_with("…"):
		return false
	var head := shown.trim_suffix("…")
	return head != "" and flat.begins_with(head + " ")


# The picks screen's detail box (meta `picks_detail`): its words, head and body, as the pointer left them.
func _detail_text(ov: Node) -> String:
	var box: Array = _with_meta(ov, "picks_detail")
	if box.is_empty():
		return ""
	var parts := PackedStringArray()
	for c in (box[0] as Node).get_children():
		if c is Label or c is RichTextLabel:  # the body a RichTextLabel since LQ
			parts.append(_shown(c))
	return "\n".join(parts)


# A tile's words drawn inside it: from the label's top, as tall as its wrapped lines (its minimum height at the width it
# has — a label shaped before its width is set has a rect far past the tile, so the rect is never what is read).
func _fits(t: Control) -> bool:
	var d: Control = _tile_desc(t)
	return d != null and t.get_global_rect().encloses(Rect2(d.global_position, Vector2(d.size.x, d.get_minimum_size().y)))


func _close_overlays(mp: Node) -> void:
	for c in mp.get_children():
		if c is Control and c.z_index == 60:
			c.queue_free()
	mp._rune_panel_for = -1
	mp._loadout_panel_for = -1


# ── §5 — THE PLAYER'S FILES ─────────────────────────────────────────────────

func _s5_the_players_files() -> void:
	for p in _player:
		var was: Array = _player[p]
		var has := FileAccess.file_exists(p)
		ok(has == bool(was[0]), "§5: %s exists as it did before the gate (%s)" % [p, has])
		ok(not has or FileAccess.get_file_as_bytes(p) == was[1],
			"§5: %s is byte for byte what it was" % p)
