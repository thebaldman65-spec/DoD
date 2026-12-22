# BATCH HC — THE RUNES LEAVE THEIR SPECS.
#
#   §1  THE SCOPE'S DOORS — `_scope_ok` passes a rune's own class and universal and
#       refuses a `spec:` entry and another class's; and a stale band reaches no
#       screen — HC's `shown_scope` read it off the data; since HE §4 no screen shows
#       a band at all, none reads one off an instance or asks for one, and a rune
#       built today carries none
#   §2  LAYERED AEGIS AT A CACHE'S ANSWER — rolled with Conviction slotted and
#       answered with it out: nothing handed over and all three kept stored; slotted
#       again, all three handed back; and it sits out without the engine
#   §3  THE EVENT VERB PREFERS AN ORDINARY RUNE — a Warrior holding no engine is
#       granted ordinary runes and no engine rune while one is eligible; a Cleric
#       holding none, with no ordinary rune eligible, is still granted a rune (since
#       HF a Cleric carrying every ordinary rune he could be offered, and one
#       carrying nothing is granted ordinary runes, HF's five)
#   §4  THE PITY METER COUNTS CASTS — an area attack on three enemies, a multi-hit
#       of three and a single shot each climb it ONE step; a crit resets it
#   §5  THE ZONE BOSS'S FIRST TIER ASKS THE PET — no companion card rolled while
#       Lethal Aim is slotted, in either order, and some with Pack Bond alone; a
#       stored triple is held back at the answer, kept, and handed back when Lethal
#       Aim leaves the slots
#   §6  PACK BOND BESIDE LETHAL AIM SITS OUT, VISIBLY — the predicate in both
#       orders and not with either out; the pairing still offered; GX's sentence,
#       word for word, on the hero window's Runes tile, the map card's Loadout button
#       and its hover, the read-only window's Runes tab and the battle log's roll
#       call — and none of it with Lethal Aim out. BATCH LJ — the surfaces moved: the
#       pouch's engine row is the Runes tab's tile (amber, its rule replaced by the
#       sentence, the sentence on its hover, no ○ in the window); the card's Runes
#       button (the engine line until IH §2) is Loadout (`○ Loadout`, amber); the kit
#       preview's line (the sheet's state column until IH §3) is the read-only
#       window, opened from a draft, on its own Runes tab
#   §7  THE PLAYER'S FILES
#
# **EVERY NEGATIVE ANCHOR HAS ITS POSITIVE ARM**, the brief's rule: a door that
# refuses is asked the same question where it must pass, on the same member, so a
# door wired shut reads red rather than green.
#
# **WHAT THIS GATE DOES NOT ASK, AND WHERE IT IS ASKED.** What a hero of each class
# can be offered — with no engine, each engine and every pair — is `check_gv` §3;
# the rows themselves are `check_gv` §0-§1; that no script reads `written_for` is
# `test_runes`. This gate asks what HC built beside them.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_hc.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SCRATCH_PROFILE := "user://hc_profile.json"
const SCRATCH_RELICS := "user://hc_relics.json"
const AEGIS_TRIPLE := ["layered_aegis", "fourth_stack", "deep_absorb"]
const PET_TRIPLE := ["Bestial Wrath", "Spirit Bond", "Primal Surge"]
const AMBER := Color(0.85, 0.7, 0.45)

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("BATCH HC — THE RUNES LEAVE THEIR SPECS")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH),
		"§0: this process would write the PLAYER's run save — stopping before a step is taken")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	_s1_the_scope()
	_s2_layered_aegis()
	_s3_the_event_verb()
	await _s4_the_pity_meter()
	_s5_the_boss_offer()
	await _s6_pack_beside_lethal()
	_s7_the_players_files()
	print("\n    runtime %.1f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	_g.report(self)


# ── helpers ─────────────────────────────────────────────────────────────────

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


func _eng(pid: String, on := true) -> Dictionary:
	var r: Dictionary = Runes.build(Runes.engine_rune_id(pid))
	r["equipped"] = on
	return r


func _names(runes: Array) -> Array:
	return runes.map(func(c): return String((c as Dictionary).get("name", "")))


func _hero(s: Node, key: String) -> BattleUnit:
	for h in s.get("heroes"):
		if not h.is_companion and h.hero_key == key:
			return h
	return null


func _foes(s: Node) -> Array:
	return s.get("enemies").filter(func(e): return not e.dead)


func _clear(s: Node) -> void:
	Engine.time_scale = 1.0
	s.queue_free()
	for _i in 4:
		await process_frame


func _labels(n: Node, out: Array) -> void:
	if n is Label:
		out.append(n)
	for c in n.get_children():
		_labels(c, out)


func _labels_with(n: Node, needle: String) -> Array:
	var all: Array = []
	_labels(n, all)
	return all.filter(func(l): return String((l as Label).text).contains(needle))


# BATCH LJ §2 — the hero window's tiles: every Control it draws with the `hero_tile` meta (its value the name), and the
# tile's own two labels — the name, then the text cut to the tile — read in the order the window adds them.
func _tiles(ov: Node) -> Array:
	var out: Array = []
	if ov == null:
		return out
	for c in ov.get_children():
		if c is Control and (c as Control).has_meta("hero_tile") and not c.is_queued_for_deletion():
			out.append(c)
	return out


# A tile's words under its name are a RichTextLabel since LQ (its keywords drawn): kept in the list, read by `_shown`.
func _tile_labels(t: Node) -> Array:
	return t.get_children().filter(func(k): return k is Label or k is RichTextLabel)


# What a label shows: a Label's text, or a RichTextLabel's parsed text (a RichTextLabel since LQ, its keywords drawn;
# its `.text` is BBCode).
func _shown(c: Control) -> String:
	return String((c as RichTextLabel).get_parsed_text()) if c is RichTextLabel else String(c.get("text"))


# A tile's text shows `want`: whole, or cut at a word with the ellipsis the window's clip adds.
func _shows(text: String, want: String) -> bool:
	if text == want:
		return true
	return text.ends_with("…") and text.length() > 12 and want.begins_with(text.trim_suffix("…"))


# The read-only window the map holds on `tab` (BATCH LJ §2: `hero_window_ro`, z 90).
func _ro_window(mp: Node, tab: String) -> Node:
	var found: Node = null
	for c in mp.get_children():
		if c is Control and (c as Control).has_meta("hero_window_ro") and not c.is_queued_for_deletion() \
				and String((c as Control).get_meta("tab", "")) == tab:
			found = c
	return found


# A party of four seated on the map with nothing slotted, and the Hunter's seat
# holding `engines`.
func _seat_party(hunter_engines: Array) -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.party[i]["awakened"] = true
		_run.party[i]["spec"] = ""
		_run.party[i]["engines"] = []
		_run.party[i]["runes"] = []
	_run.party[3]["spec"] = "beastmaster"
	_run.party[3]["engines"] = hunter_engines
	_run.specs_chosen = true
	_run.active = true


# ── §1 — THE SCOPE'S DOORS ──────────────────────────────────────────────────

func _s1_the_scope() -> void:
	print("\n§1 — the scope's doors: two bands, read off the data")
	var w := {"key": "warrior", "spec": "berserker"}
	ok(Runes._scope_ok({"scope": "class:warrior"}, w),
		"§1: `_scope_ok` refuses a Warrior his own class's rune")
	ok(Runes._scope_ok({"scope": "universal"}, w),
		"§1: `_scope_ok` refuses a Warrior a universal rune")
	ok(not Runes._scope_ok({"scope": "class:mage"}, w),
		"§1: `_scope_ok` passes a Warrior a Mage rune")
	ok(not Runes._scope_ok({"scope": "spec:berserker"}, w),
		"§1: `_scope_ok` passes a `spec:` entry for its own lineage — the spec branch is back, and a scope is read as a spec after the data stopped being one")
	# AN INSTANCE CACHED BEFORE HC carries `Spec` in its own band fields, and HC's
	# door (`shown_scope`) read the band off the data so no screen showed it.
	# **BATCH HE §4 — NO SCREEN SHOWS A BAND AT ALL (ruled), SO THE QUESTION IS
	# REPAIRED TO WHAT IT WAS FOR: A STALE BAND REACHES NO SURFACE.** The door is
	# deleted with the band; what keeps an old instance's `Spec` off the screens is
	# that none reads its band fields (below), none asks a band door, and a rune
	# built today carries no band to go stale.
	var fresh: Dictionary = Runes.build("bared_plate")
	ok(not fresh.has("scope_label") and not fresh.has("scope_color"),
		"§1: a rune built today still carries a band (%s) — it would ride the save and go stale as HC's did" % str(fresh.keys()))
	# NO SCREEN READS A BAND OFF AN INSTANCE, AND NONE ASKS FOR ONE; ALL THREE DRAW
	# A RUNE IN THE ONE TINT — the positive arm, so a screen that stopped drawing
	# runes cannot pass for one that stopped drawing bands.
	var readers: Array = []
	var askers := 0
	var tinted := 0
	# BATCH IH §3 — the hero sheet draws no rune since IH §3; the kit preview, which lists a hero's
	# runes read-only as the sheet's block did, is the third screen read for a band in its place. It
	# draws its lines in their state's colours (HZ §1b), so the tint is the two others'.
	for f in ["scripts/shop_screen.gd", "scripts/map_screen.gd", "scripts/kit_preview.gd"]:
		var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + String(f)))
		ok(src != "", "§1: %s read back empty" % f)
		if src.contains("[\"scope_label\"]") or src.contains("[\"scope_color\"]") \
				or src.contains(".get(\"scope_label\"") or src.contains(".get(\"scope_color\""):
			readers.append(f)
		if src.contains("shown_scope(") or src.contains("scope_band("):
			askers += 1
		if src.contains("Runes.RUNE_TINT") and not String(f).ends_with("kit_preview.gd"):
			tinted += 1
	ok(readers.is_empty(), "§1: %s read a rune's band off the instance, which rides the save" % [readers])
	ok(askers == 0, "§1: %d of the three screens ask for a rune's band — HE §4 dropped it from every surface" % askers)
	ok(tinted == 2, "§1: %d of the two tinted screens draw a rune in `Runes.RUNE_TINT` — the band's tint went, the rune did not" % tinted)


# ── §2 — LAYERED AEGIS AT A CACHE'S ANSWER ──────────────────────────────────

func _s2_layered_aegis() -> void:
	print("\n§2 — Layered Aegis: its card leaves with Conviction, so the answer asks the engine")
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	ok(Runes.engine_read("layered_aegis") == "conviction",
		"§2: Layered Aegis is not a Conviction row (`Runes.ENGINE_READ`)")
	var c := {"key": "cleric", "spec": "", "runes": [], "bm_abilities": [],
		"engines": [_eng("conviction")], "awakened": true}
	# THE ROLL, ITS POSITIVE ARM: with Conviction slotted it is in the pool.
	ok(Runes.eligible_ids(c, []).has("layered_aegis"),
		"§2: with Conviction slotted Layered Aegis is not in the pool — the arms below prove nothing")
	c["rune_candidates"] = [AEGIS_TRIPLE.map(func(i): return Runes.build(String(i)))]
	c["rune_picks_owed"] = 1
	var want: Array = AEGIS_TRIPLE.map(func(i): return String(Runes.config(String(i)).get("name", "")))
	var slotted: Array = _names(_run.rune_choice(c))
	ok(slotted == want, "§2: answered with Conviction slotted the cache hands over %s, not %s" % [slotted, want])
	(c["engines"][0] as Dictionary)["equipped"] = false
	var out_now: Array = _names(_run.rune_choice(c))
	ok(out_now.is_empty(),
		"§2: answered with Conviction out the cache hands over %s — Layered Aegis's card left with the engine" % [out_now])
	ok(_names(_run.rune_choice_withheld(c)) == want,
		"§2: ...and the overlay's held-back list is %s, not the three" % [_names(_run.rune_choice_withheld(c))])
	ok(_names((c["rune_candidates"] as Array)[0]) == want,
		"§2: ...and the stored triple was changed (%s) — a state the player can undo is filtered, never repaired away" % [
			_names((c["rune_candidates"] as Array)[0])])
	(c["engines"][0] as Dictionary)["equipped"] = true
	ok(_names(_run.rune_choice(c)) == want,
		"§2: Conviction slotted again, the cache does not hand the three back (%s)" % [_names(_run.rune_choice(c))])
	ok(Runes.sits_out("layered_aegis", []) and not Runes.sits_out("layered_aegis", ["conviction"]),
		"§2: Layered Aegis does not sit out without Conviction, or sits out with it")
	print("    rolled with Conviction in, answered with it out: 0 handed over, 3 kept; back in: %s" % [want])


# ── §3 — THE EVENT VERB PREFERS AN ORDINARY RUNE ────────────────────────────

func _s3_the_event_verb() -> void:
	print("\n§3 — the event verb: an ordinary rune wherever one is eligible")
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	var wm := {"key": "warrior", "spec": "", "runes": [], "bm_abilities": [], "engines": [],
		"awakened": true}
	var ordinary := 0
	var engine := 0
	for _i in 60:
		var g: Dictionary = _run.grant_rune(wm)
		if g.is_empty():
			continue
		if Runes.is_engine_rune(String(g.get("id", ""))):
			engine += 1
		else:
			ordinary += 1
	ok(engine == 0 and ordinary == 60,
		"§3: a Warrior holding no engine was granted %d engine runes and %d ordinary of 60 — the verb no longer prefers an ordinary rune" % [
			engine, ordinary])
	# **BATCH HF — A CLERIC HOLDING NO ENGINE IS OFFERED ORDINARY RUNES NOW** (HF
	# §1's five, which read no engine), so he is the Warrior's case: the verb hands
	# him ordinary runes. The fall-back's premise — nothing ordinary eligible — is
	# built instead: the same Cleric already carrying every ordinary rune he could be
	# offered. The arm's question is unchanged: with nothing ordinary left, the
	# verb still pays.
	var cn := {"key": "cleric", "spec": "", "runes": [], "bm_abilities": [], "engines": [],
		"awakened": true}
	var c_ordinary := 0
	for _k in 20:
		var g3: Dictionary = _run.grant_rune(cn)
		if not g3.is_empty() and not Runes.is_engine_rune(String(g3.get("id", ""))):
			c_ordinary += 1
	ok(c_ordinary == 20,
		"§3: a Cleric holding no engine was granted %d ordinary runes of 20 — HF's five read no engine, so the verb prefers one" % c_ordinary)
	var cm := {"key": "cleric", "spec": "", "runes": [], "bm_abilities": [], "engines": [],
		"awakened": true}
	# **BATCH HO §3 — EVERY RUNE IS PUT DOWN WHERE THE GAME PUTS IT, AND THE FLOOR
	# COUNTS HIS CLASS'S OWN.** The Cleric is offered the crest's two beside his
	# class's five now, and a crest rune is never on a hero: it is worn in the crest
	# or waits in the bag. Seating all seven on his own list built a state no run
	# reaches, and let `>= 5` pass on three class runes. Each goes through
	# `Run.hold_rune`, the door every taken rune is put down at, and what he owns is
	# what the verb itself reads: his list and everything the party holds.
	var cm_class := 0
	for e in Runes.eligible_ids(cm, []):
		if Runes.is_engine_rune(String(e)):
			continue
		var put: Dictionary = Runes.build(String(e))
		put["equipped"] = true
		_run.hold_rune(cm, put)
		if Runes.rune_class(put) == "cleric":
			cm_class += 1
	var cm_owned: Array = Runes.owned_names(cm, _run.party_rune_names())
	ok(not (cm["runes"] as Array).any(func(r): return Runes.is_party_rune(r)),
		"§3: a crest rune was put down on the Cleric's own list — `hold_rune` sends one to the crest or the bag")
	ok(cm_class >= 5
			and Runes.eligible_ids(cm, cm_owned).all(func(i): return Runes.is_engine_rune(String(i))),
		"§3: the Cleric carrying every ordinary rune he could be offered (%d of his class's, %d held in all) is still eligible for an ordinary one (%s)" % [
			cm_class, cm_owned.size(), Runes.eligible_ids(cm, cm_owned).filter(func(i): return not Runes.is_engine_rune(String(i)))])
	var c_engine := 0
	for _j in 20:
		var g2: Dictionary = _run.grant_rune(cm)
		if Runes.is_engine_rune(String(g2.get("id", ""))):
			c_engine += 1
	ok(c_engine == 20,
		"§3: a Cleric holding no engine — no ordinary rune eligible — was granted %d runes of 20; the fall-back stopped paying" % c_engine)
	print("    a no-engine Warrior: %d ordinary of 60; a no-engine Cleric: %d ordinary of 20, and holding his class's %d and the crest's %d: %d engine runes of 20" % [
		ordinary, c_ordinary, cm_class, cm_owned.size() - cm_class, c_engine])
	# The stand-in's runes leave the run with him: nothing below reads the bag or the crest.
	_run.rune_bag = []
	_run.party_runes = []


# ── §4 — THE PITY METER COUNTS CASTS ────────────────────────────────────────
#
# **THE CRIT IS FORCED THROUGH THE METER ITSELF**, which the roll reads into the
# same total it spends: nothing else on the hero is set. The deterministic fixture
# keeps every other crit off.

func _s4_the_pity_meter() -> void:
	print("\n§4 — the pity meter: one step a cast that lands without a critical")
	var step := BattleUnit.PITY_CRIT_STEP
	for card in ["Called Volley", "Triple Shot", "Quick Shot"]:
		for crit_on in [false, true]:
			var over := {3: {"bm_abilities": ["Called Volley", "Triple Shot"],
				"bm_equipped": ["Called Volley", "Triple Shot"], "engines": [_eng("lethal_aim")]}}
			var s: Node = await Gate.spawn(self, ["", "", "", "sharpshooter"],
				{"party": over, "deterministic": true})
			var u: BattleUnit = _hero(s, "hunter")
			var foes := _foes(s)
			for e in foes:
				e.max_hp = 100000
				e.hp = 50000
			u.crit_pity = 5.0 if crit_on else 0.0
			u.resource = 9999
			u.cooldowns.clear()
			var ab: Ability = s._find_ability(u, String(card))
			ok(ab != null, "§4: %s is not on the Sharpshooter's bar" % card)
			if ab == null:
				await _clear(s)
				continue
			var hp_before: Array = foes.map(func(e): return e.hp)
			Engine.time_scale = 50.0
			await s._resolve(u, ab, foes[0], "good")
			Engine.time_scale = 1.0
			var struck := 0
			for i in foes.size():
				if foes[i].hp < int(hp_before[i]):
					struck += 1
			if crit_on:
				ok(is_zero_approx(u.crit_pity),
					"§4: %s critted and the meter reads %+.0f%% — a crit resets it" % [card, u.crit_pity * 100.0])
			else:
				ok(is_equal_approx(u.crit_pity, step),
					"§4: %s (%d struck, %d hits) climbed the meter to %+.0f%% — one cast is ONE step, %+.0f%%" % [
						card, struck, maxi(ab.multi_hits, 1), u.crit_pity * 100.0, step * 100.0])
				# THE POSITIVE ARMS: the cast really was what its row says it is.
				if card == "Called Volley":
					ok(struck >= 3, "§4: Called Volley struck %d enemies — the area arm did not reach three" % struck)
				elif card == "Triple Shot":
					ok(ab.multi_hits >= 3 and struck >= 1,
						"§4: Triple Shot is %d hits on %d struck — the multi-hit arm is not one" % [ab.multi_hits, struck])
			print("    %-13s crit %-3s  struck %d, hits %d   meter %+.0f%%" % [card, "ON" if crit_on else "off",
				struck, maxi(ab.multi_hits, 1), u.crit_pity * 100.0])
			await _clear(s)


# ── §5 — THE ZONE BOSS'S FIRST TIER ASKS THE PET ────────────────────────────

func _s5_the_boss_offer() -> void:
	print("\n§5 — the zone boss's first tier: the pet half of the gate, and not the engine half")
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for arm in [["pack"], ["pack", "lethal_aim"], ["lethal_aim", "pack"]]:
		var m := {"key": "hunter", "spec": "beastmaster", "runes": [], "bm_abilities": [],
			"engines": arm.map(func(p): return _eng(String(p))), "awakened": true}
		var draws := 0
		var comp := 0
		for _i in 200:
			for n in _run.roll_spec_ability_offer(m):
				draws += 1
				if Classes.reads_companion(String(n)):
					comp += 1
		if arm.has("lethal_aim"):
			ok(comp == 0 and draws > 0,
				"§5: with %s slotted the first tier rolled %d companion cards in %d draws" % [arm, comp, draws])
		else:
			ok(comp > 0, "§5: with Pack Bond alone the first tier rolled no companion card in %d draws — the arm above proves nothing" % draws)
		print("    engines %-24s %d draws, %d of them companion cards" % [str(arm), draws, comp])
	# THE ANSWER: a triple stored with the pet present.
	var h := {"key": "hunter", "spec": "beastmaster", "runes": [], "bm_abilities": [],
		"engines": [_eng("pack"), _eng("lethal_aim", false)], "awakened": true,
		"bm_candidates": [PET_TRIPLE.duplicate()], "bm_picks_owed": 1}
	# BATCH LT — THE ANSWER IS THE TRIPLE LESS WHAT ACCESS CLOSES TO THE HUNTER (Spirit
	# Bond is Renewal, closed to him): a stored triple is answered through the offer's door.
	var pet_open: Array = PET_TRIPLE.filter(func(n): return Classes.offer_ok_for_class("hunter", String(n)))
	ok(pet_open.size() == 2, "§5: access closes %d of the pet triple to the Hunter — LT closed Spirit Bond alone" % (PET_TRIPLE.size() - pet_open.size()))
	ok(_run.ability_choice(h) == pet_open,
		"§5: with the pet present the stored triple answers %s" % [_run.ability_choice(h)])
	(h["engines"][1] as Dictionary)["equipped"] = true
	ok((_run.ability_choice(h) as Array).is_empty() and _run.ability_choice_withheld(h) == PET_TRIPLE,
		"§5: with Lethal Aim slotted the answer hands over %s and holds back %s" % [
			_run.ability_choice(h), _run.ability_choice_withheld(h)])
	ok((h["bm_candidates"] as Array)[0] == PET_TRIPLE,
		"§5: ...and the stored triple was changed (%s)" % [(h["bm_candidates"] as Array)[0]])
	(h["engines"][1] as Dictionary)["equipped"] = false
	ok(_run.ability_choice(h) == pet_open,
		"§5: Lethal Aim out of the slots again, the three are not handed back (%s)" % [_run.ability_choice(h)])


# ── §6 — PACK BOND BESIDE LETHAL AIM SITS OUT, VISIBLY ──────────────────────

func _s6_pack_beside_lethal() -> void:
	print("\n§6 — the Rune of the Beastmaster beside the Rune of the Sharpshooter")
	var bm_name := String(Runes.config("engine_beastmaster").get("name", ""))
	ok(bm_name != "", "§6: the Rune of the Beastmaster did not resolve")
	# THE PREDICATE: both orders sit out; Lethal Aim held but out, or absent, does not.
	var arms := [[[["pack", true], ["lethal_aim", true]], true], [[["lethal_aim", true], ["pack", true]], true],
		[[["pack", true], ["lethal_aim", false]], false], [[["pack", true]], false]]
	for a in arms:
		var engs: Array = (a[0] as Array).map(func(x): return _eng(String(x[0]), bool(x[1])))
		var m := {"key": "hunter", "spec": "beastmaster", "runes": [], "engines": engs}
		var out: bool = (_run.sitting_out_rune_names(m) as Array).has(bm_name)
		ok(out == bool(a[1]), "§6: engines %s — the Rune of the Beastmaster %s" % [
			str(a[0]), "does not sit out" if bool(a[1]) else "sits out"])
	# RULED LEGAL: still offered, and not a row of the offer's pet table.
	ok(Runes.offerable("engine_beastmaster", ["lethal_aim"]),
		"§6: the Rune of the Beastmaster is withheld from a Lethal Aim holder — the pairing was ruled legal")
	ok(not Runes.reads_companion("engine_beastmaster"),
		"§6: the Rune of the Beastmaster is a `COMPANION_READ` row — that table is the OFFER's")
	var held := ["pack", "lethal_aim"]
	var note: String = _run.rune_sits_out_note("engine_beastmaster", held)
	# GX's sentence is hand-broken at 44 characters for the tooltips that do not
	# wrap, so it is read flattened.
	var flat := note.replace("\n", " ")
	# BATCH HL §2: the dismisser's name wears "(core)", read off the data.
	ok(flat.begins_with("Sits out of every fight while the Rune of the Sharpshooter (core) is equipped"),
		"§6: the note does not open with GX's clause naming the dismisser: %s" % flat)
	ok(flat.contains("Still worn: the slot stays filled.") and flat.contains("Unequipping the rune frees the slot."),
		"§6: the note is not GX's rune sentence: %s" % flat)
	# THE SURFACES, ON THE REAL SCREENS, BOTH WAYS.
	for lethal_in in [true, false]:
		var tag := "Lethal Aim in" if lethal_in else "Lethal Aim out"
		_seat_party([_eng("pack"), _eng("lethal_aim", lethal_in)])
		change_scene_to_file("res://scenes/map.tscn")
		await Gate.frames(self, 6)
		var mp: Node = current_scene
		# THE MAP CARD's LOADOUT BUTTON — BATCH LJ §3: IH §2's Runes button is gone, and HC §5's tell rides the
		# card's one door into the hero window, Loadout (`loadout_button` meta, bound `_open_loadout_panel`): the
		# ○ in its face, the amber, and the sentence on its hover (below).
		var seen := {"card": "none", "row": "none"}
		var line: Button = null
		for b0 in Gate.bound_buttons(mp, "_open_loadout_panel"):
			if (b0 as Button).has_meta("loadout_button") and int((b0 as Button).get_meta("loadout_button")) == 3 \
					and Gate.bound_args(b0, "_open_loadout_panel") == [3]:
				line = b0
		ok(line != null, "§6 (%s): the Hunter's card drew no Loadout button" % tag)
		if line != null:
			var marked: bool = String(line.text) == "○ Loadout"
			var plain: bool = String(line.text) == "Loadout"
			var amber: bool = line.get_theme_color("font_color").is_equal_approx(AMBER)
			ok((marked if lethal_in else plain) and amber == lethal_in,
				"§6 (%s): the card's Loadout button reads '%s' (marked %s, amber %s)" % [tag, line.text, marked, amber])
			seen["card"] = "marked, amber" if marked and amber else ("plain" if plain and not amber else "mixed")
		# ITS HOVER — and the one hover that carries it is Loadout's.
		var hover := 0
		var btns: Array = []
		Gate.buttons(mp, btns, false)
		for b in btns:
			if String((b as Button).tooltip_text).ends_with(note):
				hover += 1
		ok(hover == (1 if lethal_in else 0) and (not lethal_in or (line != null and String(line.tooltip_text).ends_with("\n\n" + note))),
			"§6 (%s): %d card hovers carry the sentence" % [tag, hover])
		# THE RUNES TAB's TILE — BATCH LJ §2: the pouch's engine row until LJ. The tile is the rune's (`hero_tile` meta,
		# its name), its rule replaced by the sentence and its name amber when it sits out, the sentence on its hover;
		# the ○ marks the way in (the card's slot, Loadout), never the thing, so the window draws none.
		mp._open_rune_panel(3)
		await Gate.frames(self, 2)
		var ov: Node = Gate.overlay(mp, 60)
		var row: Control = null
		var on_tab := ov != null and (ov as Control).has_meta("hero_window") and String((ov as Control).get_meta("tab", "")) == "runes"
		if on_tab:
			for t0 in _tiles(ov):
				if String((t0 as Control).get_meta("hero_tile")) == bm_name:
					row = t0
		ok(row != null, "§6 (%s): the Runes tab drew no tile for the Rune of the Beastmaster" % tag)
		if row != null:
			var tl: Array = _tile_labels(row)
			var desc: String = _shown(tl[1]) if tl.size() > 1 else ""
			var rule := ""
			for e0 in _run.party[3]["engines"]:
				if String((e0 as Dictionary).get("name", "")) == bm_name:
					rule = Runes.shown_desc(e0)
			var says: bool = desc.begins_with("Sits out") and _shows(desc, note.replace("\n", " "))
			var own: bool = rule != "" and _shows(desc, rule.replace("\n", " "))
			var hangs: bool = String(row.tooltip_text).contains("\n\n" + note)
			var want_c: Color = AMBER.darkened(0.35) if row is Button and (row as Button).disabled else AMBER
			var amber2: bool = tl.size() > 0 and (tl[0] as Label).get_theme_color("font_color").is_equal_approx(want_c)
			ok((says and hangs and amber2) if lethal_in else (own and not says and not hangs and not amber2),
				"§6 (%s): the Runes tab's tile reads '%s' (the sentence %s, on its hover %s, amber %s)" % [tag, desc, says, hangs, amber2])
			seen["row"] = "the sentence, amber" if says and hangs and amber2 else ("the rule" if own and not hangs and not amber2 else "mixed")
		var glyph: Array = Gate.texts(ov).filter(func(x): return String(x).contains("○")) if on_tab else []
		ok(on_tab and glyph.is_empty(), "§6 (%s): the hero window marks a rune with ○ — the glyph is the way in's, never the rune's: %s" % [tag, glyph])
		if ov != null:
			ov.queue_free()
		mp.set("_rune_panel_for", -1)
		await Gate.frames(self, 2)
		# THE READ-ONLY WINDOW — BATCH LJ §2: the kit preview's line until LJ (the hero sheet's state column until IH
		# §3). Opened from a draft it is the hero window, read-only, on Abilities; its own Runes tab draws the tile that
		# says it sits out, with the sentence on its hover, and nothing in it is pressed.
		var kp: Node = mp.call("_open_kit_preview", 3)
		await Gate.frames(self, 2)
		ok(kp != null and (kp as Control).has_meta("hero_window_ro") and String((kp as Control).get_meta("tab", "")) == "abilities",
			"§6 (%s): the kit preview is not the read-only hero window on its Abilities tab" % tag)
		var rt: Button = Gate.bound_button(kp, "_hw_switch", [3, "runes", true, kp]) if kp != null else null
		# The press frees the window it sits in, the tab with it: whether there was one is read before it.
		var had_tab := rt != null
		if had_tab:
			rt.emit_signal("pressed")
			await Gate.frames(self, 2)
		var kr: Node = _ro_window(mp, "runes")
		ok(had_tab and kr != null, "§6 (%s): the read-only window's Runes tab did not open from its own tab" % tag)
		var state_n := 0
		var pressable: Array = []
		for t3 in _tiles(kr):
			var tl3: Array = _tile_labels(t3)
			if t3 is Button:
				pressable.append(String((t3 as Control).get_meta("hero_tile")))
			if String((t3 as Control).get_meta("hero_tile")) == bm_name and tl3.size() > 1 \
					and _shown(tl3[1]).begins_with("Sits out") \
					and (tl3[0] as Label).get_theme_color("font_color").is_equal_approx(AMBER) \
					and String((t3 as Control).tooltip_text).ends_with("\n\n" + note):
				state_n += 1
		ok(state_n == (1 if lethal_in else 0), "§6 (%s): the read-only window's Runes tab says it sits out, with the sentence, %d times" % [tag, state_n])
		ok(kr != null and not _tiles(kr).is_empty() and pressable.is_empty(),
			"§6 (%s): the read-only window draws a tile that can be pressed: %s" % [tag, pressable])
		for c3 in mp.get_children():
			if c3 is Control and (c3 as Control).has_meta("hero_window_ro"):
				c3.queue_free()
		await Gate.frames(self, 1)
		_run.active = false
		# THE BATTLE LOG'S ROLL CALL.
		var over := {3: {"engines": [_eng("pack"), _eng("lethal_aim", lethal_in)]}}
		var s: Node = await Gate.spawn(self, ["", "", "", "beastmaster"], {"party": over, "deterministic": true})
		# BATCH HL §2 — THE NOTE'S FIRST SENTENCE, NOT ITS FIRST TWO LINES: a core
		# rune's name wears "(core)" and takes a line of its own, so the dismisser
		# sentence runs five lines now. Re-derived here — the lines, joined, up to
		# the first that ends a sentence — never read off the battle's own helper.
		var lines := note.split("\n")
		var first := PackedStringArray()
		for piece in lines:
			first.append(String(piece))
			if String(piece).ends_with("."):
				break
		var want_tail := "%s — %s" % [bm_name, " ".join(first)]
		var called := 0
		for rc in s.get("_rune_roll_call"):
			if String(rc).ends_with(want_tail):
				called += 1
		ok(called == (1 if lethal_in else 0), "§6 (%s): the roll call said it %d times" % [tag, called])
		print("    %s: card's Loadout button %s, hover %d, Runes tab tile %s, read-only Runes tab %d, roll call %d" % [tag,
			seen["card"], hover, seen["row"], state_n, called])
		await _clear(s)


# ── §7 — THE PLAYER'S FILES ─────────────────────────────────────────────────

func _s7_the_players_files() -> void:
	print("\n§7 — the player's files")
	for p in _player:
		var was: Array = _player[p]
		var has := FileAccess.file_exists(p)
		ok(has == bool(was[0]), "§7: %s exists as it did before the gate (%s)" % [p, has])
		var now := FileAccess.get_file_as_bytes(p) if has else PackedByteArray()
		ok(now == PackedByteArray(was[1]), "§7: %s is byte for byte as this gate found it" % p)
