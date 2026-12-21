# PARTY PICKS (feat/party-picks): `DoD/design/draft-and-builds.md` §1–§3, the designer's (20 Dec). A draft reward is one
# pick for the party — four cards from across the party's classes, one taken for the hero of its class, the rest back in the
# pool — and a rune cache is the same with runes; engine requirements are labels; a draft's party pick sometimes holds a core.
#
# What this gate asserts, section by section (`scripts/run_state.gd`'s PARTY PICKS block is the rules' reference):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE DRAW: over seeded rolls an offer holds at most four, never a card its hero owns, never one card twice, each in its
#       hero's class pool; every seat is drawn; at most one entry needs a missing core, and such entries do come.
#   §2  THE CORE RUNE: a draft's pick sometimes holds one, of its hero's class, only for a hero with a free core slot; the
#       Peddler never sells one; a rune cache's offer holds at most one rune needing a missing core.
#   §3  THE DOORS: an elite, an event's draft grant, the bargain's rune and the rune-pick verb each queue one party pick and owe
#       no hero a per-hero pick; the victory card's zone boss queues two (read off the battle script, `battle_end.gd` its part).
#   §4  THE TAKE: a card goes to its hero, carried; the other three stay in the pool (no ledger); Pass sends all four back; a
#       hero at the cap needs a bench, and a bench keeps the card benched; a card taken once is gone from the choice.
#   §5  THE LABEL: a card needing a core its hero does not wear says `Needs: <core> core`, sits out when taken, and is seated
#       the moment the core is worn; a rune taken that way is worn and sits out.
#   §6  THE CORE TAKEN: a core rune from a party pick is slotted in a free core slot.
#   §7  THE SAVE: queued party picks come back from the save, at the save's version; a removed card or an entry naming
#       no seat leaves a saved offer as it loads.
#   §8  The player's files are as this gate found them.
#   §9  THE SCREEN: a queued pick is one row of the picks screen — four tiles, the waiting card's tile labelled with its
#       `Needs: <core> core`, the tiles left of the Pass button and the row inside the 1536-unit grid; a tile staged and
#       Done pressed gives that card to its hero, and the card waiting on a core is back in the pool.
#
# What it cannot assert: how the picks screen reads to a player, and whether the core rune's one-in-four is right (the
# designer's figure).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const PLAIN := ["bloodrage", "overburn", "mercy", "pack"]
const SCRATCH_PROFILE := "user://party_picks_profile.json"
const SCRATCH_RELICS := "user://party_picks_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_party_picks — one pick for the party, engine labels, core runes in a pick")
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
	_s1_draw()
	_s2_core()
	_s3_doors()
	_s4_take()
	_s5_label()
	_s6_core_taken()
	_s7_save()
	await _s9_screen()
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


func _new_run(engines: Array = PLAIN) -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(engines[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.gold = 500


func _per_hero_owed() -> int:
	var n := 0
	for m in _run.party:
		for k in ["draft_picks_owed", "rune_picks_owed", "bm_picks_owed"]:
			n += int((m as Dictionary).get(k, 0))
	return n


# The first card of seat `i`'s draft pool that reads a core he does not wear, and no pet holds back.
func _waiting_card(i: int) -> String:
	var cards: Dictionary = _run.party_draft_cards(i)
	return String(cards["needs"][0]) if not (cards["needs"] as Array).is_empty() else ""


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_draw() -> void:
	print("\n§1 — the draw")
	_new_run()
	seed(2012)
	var over := 0
	var owned_bad := 0
	var dup := 0
	var foreign := 0
	var two_needs := 0
	var needs_seen := 0
	var seats := {}
	var n := 400
	for _r in n:
		var offer: Array = _run.roll_party_draft()
		if offer.size() > int(_run.PARTY_PICK_SIZE):
			over += 1
		var names: Array = []
		var needs := 0
		for e in offer:
			var entry: Dictionary = e
			var i := int(entry["hero"])
			seats[i] = true
			if not entry.has("name"):
				continue
			var nm := String(entry["name"])
			var m: Dictionary = _run.party[i]
			if _run.owned_ability_names(m).has(nm):
				owned_bad += 1
			if names.has(nm):
				dup += 1
			names.append(nm)
			if not Classes.draft_pool(String(m["key"])).has(nm):
				foreign += 1
			if _run.party_pick_needs(entry) != "":
				needs += 1
		if needs > 1:
			two_needs += 1
		needs_seen += int(needs > 0)
	ok(over == 0, "§1: %d offers held more than four" % over)
	ok(owned_bad == 0 and dup == 0 and foreign == 0,
		"§1: owned %d, a card twice %d, outside its hero's class pool %d" % [owned_bad, dup, foreign])
	ok(seats.size() == 4, "§1: the draw reached %d of the four seats" % seats.size())
	ok(two_needs == 0, "§1: %d offers held two entries needing a missing core" % two_needs)
	ok(needs_seen > 0 and needs_seen < n, "§1: an entry needing a missing core came in %d of %d offers" % [needs_seen, n])
	# §1b — A ZONE BOSS'S PICK reads each hero's draft pool and his CLASS's boss pool (`Classes.boss_pool`, the lineage
	# ruling's), and nothing else; a boss card that is in no draft pool is reached, or the boss read is not there.
	var boss_foreign := 0
	var boss_only := 0
	for _r2 in 200:
		for e2 in _run.roll_party_draft(true):
			if not (e2 as Dictionary).has("name"):
				continue
			var key2 := String((_run.party[int(e2["hero"])] as Dictionary)["key"])
			var nm2 := String(e2["name"])
			var in_draft: bool = Classes.draft_pool(key2).has(nm2)
			if not in_draft and not Classes.boss_pool(key2).has(nm2):
				boss_foreign += 1
			boss_only += int(not in_draft)
	print("    a zone boss's pick: %d boss-only cards over 200 offers, %d outside the two pools" % [boss_only, boss_foreign])
	ok(boss_foreign == 0, "§1b: a zone boss's pick offered %d cards outside its hero's draft and class boss pools" % boss_foreign)
	ok(boss_only > 0, "§1b: a zone boss's pick never offered a card from the class boss pool alone")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_core() -> void:
	print("\n§2 — the core rune")
	_new_run()
	seed(2013)
	var cores := 0
	var wrong_class := 0
	var two := 0
	var n := 400
	for _r in n:
		var offer: Array = _run.roll_party_draft()
		var here := 0
		for e in offer:
			if bool((e as Dictionary).get("core", false)):
				here += 1
				var rune: Dictionary = e["rune"]
				if Runes.rune_class(rune) != String(_run.party[int(e["hero"])]["key"]) \
						or String(rune.get("engine", "")) == "":
					wrong_class += 1
		cores += int(here > 0)
		two += int(here > 1)
	ok(cores > n / 10 and cores < n / 2, "§2: a core rune came in %d of %d draft picks (one in four is %.2f)" % [
		cores, n, float(_run.PARTY_PICK_CORE_CHANCE)])
	ok(wrong_class == 0 and two == 0, "§2: a core of another class or not a core %d; two cores in one offer %d" % [wrong_class, two])
	# A hero with every core slot full is never offered one.
	var w: Dictionary = _run.party[0]
	var ids: Array = Runes.eligible_ids(w, Runes.owned_names(w, _run.party_rune_names()), _run.party_builds()).filter(
		func(id): return Runes.is_engine_rune(String(id)))
	for id in ids.slice(0, 2):
		var r: Dictionary = Runes.build(String(id))
		r["equipped"] = true
		_run.hold_rune(w, r)
	ok(_run.engines_worn(w) == int(_run.ENGINE_SLOTS), "§2: the Warrior wears %d cores, not three" % _run.engines_worn(w))
	var to_full := 0
	for _r in 300:
		for e in _run.roll_party_draft():
			if bool((e as Dictionary).get("core", false)) and int(e["hero"]) == 0:
				to_full += 1
	ok(to_full == 0, "§2: a hero with every core slot full was offered a core rune %d times" % to_full)
	# The Peddler never sells one.
	var sold := 0
	for _r in 300:
		for m in _run.party:
			var pr: Dictionary = _run.peddler_rune(m)
			if not pr.is_empty() and String(pr.get("engine", "")) != "":
				sold += 1
	ok(sold == 0, "§2: the Peddler offered a core rune %d times" % sold)
	# A cache's offer: at most one rune needing a missing core; such runes come.
	_new_run()
	var two_needs := 0
	var needs_seen := 0
	for _r in 300:
		var offer: Array = _run.roll_party_runes()
		var needs := 0
		for e in offer:
			needs += int(_run.party_pick_needs(e) != "")
		two_needs += int(needs > 1)
		needs_seen += int(needs > 0)
	ok(two_needs == 0 and needs_seen > 0, "§2: caches with two runes needing a missing core %d; with one %d of 300" % [
		two_needs, needs_seen])


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_doors() -> void:
	print("\n§3 — the doors")
	_new_run()
	var before: int = _run.party_picks.size()
	ok(_run.award_party_draft("elite") and _run.party_picks.size() == before + 1
		and String(_run.party_picks.back()["kind"]) == "draft" and (_run.party_picks.back()["offer"] as Array).size() == 4,
		"§3: an elite's party pick is not one draft of four: %s" % [_run.party_picks.back() if not _run.party_picks.is_empty() else {}])
	var line := Events.apply(_run, {"effect": "ability_draft", "target": "random"})
	ok(_run.party_picks.size() == before + 2 and String(_run.party_picks.back()["source"]) == "event"
		and line.begins_with("THE DRAFT: the heroes"), "§3: the event's draft grant: '%s', %d queued" % [line, _run.party_picks.size()])
	line = Events.apply(_run, {"effect": "rune_pick"})
	ok(_run.party_picks.size() == before + 3 and String(_run.party_picks.back()["kind"]) == "rune",
		"§3: the rune-pick verb: '%s'" % line)
	_run.pending_reward = {"kind": "rune"}
	var claimed: Dictionary = _run.claim_reward()
	ok(_run.party_picks.size() == before + 4 and String(_run.party_picks.back()["source"]) == "bargain",
		"§3: the bargain's rune: %s" % [claimed])
	ok(_per_hero_owed() == 0, "§3: the doors owed %d per-hero picks" % _per_hero_owed())
	var src := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	ok(src.count("Run.award_party_draft(\"boss\")") == 2 and src.count("Run.award_party_draft(\"elite\")") == 1
		and src.count("Run.award_party_runes(\"elite\")") == 1 and not src.contains("Run.award_draft_pick(")
		and not src.contains("Run.award_ability_pick(") and not src.contains("Run.queue_rune_pick("),
		"§3: the victory card's doors are not one elite pick, one elite cache and two zone-boss picks")
	# THE GLOSSARY'S *FOUR* IS THE CONSTANT'S: these figures left `check_ij` §3's pins (whose code side named a literal three in
	# the per-hero rolls); the words are held to `Run.PARTY_PICK_SIZE` here, as `check_it` §2 holds a figure to its constant.
	var words := {4: "four", 3: "three", 5: "five"}
	var four := String(words.get(int(_run.PARTY_PICK_SIZE), "?"))
	var gloss := FileAccess.get_file_as_string("res://data/glossary.json")
	for needle in ["chosen for the heroes, %s cards at a time" % four, "an elite leaves a cache - %s runes from across" % four,
			"a pick for the heroes - %s abilities from across" % four, "and a rune cache, %s runes chosen the same way" % four,
			"Each pick offers %s cards drawn from across" % four.to_upper()]:
		ok(gloss.contains(needle), "§3: the glossary does not say the pick's size as the constant holds it: '%s'" % needle)


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_take() -> void:
	print("\n§4 — the take")
	_new_run()
	seed(2014)
	_run.award_party_draft("elite")
	var p: Dictionary = _run.party_picks.back()
	var serial := int(p["serial"])
	var offer: Array = p["offer"]
	var k := -1
	for j in offer.size():
		if (offer[j] as Dictionary).has("name") and _run.party_pick_needs(offer[j]) == "":
			k = j
			break
	ok(k >= 0, "§4: the offer holds no plain card: %s" % [offer])
	if k < 0:
		return
	var e: Dictionary = offer[k]
	var m: Dictionary = _run.party[int(e["hero"])]
	var took: Dictionary = _run.take_party_pick(serial, k)
	ok(String(took.get("name", "")) == String(e["name"]) and (m["bm_abilities"] as Array).has(String(e["name"]))
		and _run.equipped_ability_names(m).has(String(e["name"])) and _run.party_pick(serial).is_empty(),
		"§4: the card did not go to its hero, carried: %s" % [took])
	var left_back := 0
	for j in offer.size():
		var o: Dictionary = offer[j]
		if j != k and o.has("name"):
			var oi := int(o["hero"])
			left_back += int((_run.draft_pool_left(_run.party[oi]) as Array).has(String(o["name"]))
				or _run.party_pick_needs(o) != "")
	ok(left_back == offer.filter(func(o): return (o as Dictionary).has("name")).size() - 1,
		"§4: the cards not taken are not all back in the pool (%d)" % left_back)
	_run.award_party_draft("elite")
	var p2 := int(_run.party_picks.back()["serial"])
	ok(_run.pass_party_pick(p2) and _run.party_pick(p2).is_empty() and not m.has("draft_refused"),
		"§4: Pass did not clear the pick, or wrote a ledger")
	# At the cap: refused without a bench, taken with one, the bench kept.
	var w: Dictionary = _run.party[0]
	var pool: Array = _run.draft_pool_left(w)
	while not _run.ability_slots_full(w) and not pool.is_empty():
		_run.hold_ability(w, String(pool.pop_front()), true)
	ok(_run.ability_slots_full(w), "§4: the Warrior's kit did not fill")
	var fill_card := String(pool[0]) if not pool.is_empty() else ""
	_run.queue_party_pick("draft", "elite", [{"hero": 0, "name": fill_card}])
	var s3 := int(_run.party_picks.back()["serial"])
	var bench := String(_run.equipped_ability_names(w)[0])
	ok(_run.take_party_pick(s3, 0).has("refused"), "§4: a card for a full kit was taken without a bench")
	var t3: Dictionary = _run.take_party_pick(s3, 0, bench)
	ok(String(t3.get("name", "")) == fill_card and not _run.equipped_ability_names(w).has(bench)
		and (w["bm_abilities"] as Array).has(bench), "§4: the bench: %s, %s still carried %s" % [
			t3, bench, _run.equipped_ability_names(w).has(bench)])
	_run.queue_party_pick("draft", "elite", [{"hero": 0, "name": fill_card}])
	var s4 := int(_run.party_picks.back()["serial"])
	ok(_run.party_pick_choice(s4).is_empty() and _run.take_party_pick(s4, 0, bench).has("refused"),
		"§4: a card already taken is still in the choice")
	_run.pass_party_pick(s4)


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_label() -> void:
	print("\n§5 — the label")
	_new_run()
	var at := -1
	var card := ""
	for i in _run.party.size():
		card = _waiting_card(i)
		if card != "":
			at = i
			break
	ok(at >= 0, "§5: no seat's pool holds a card needing a core he does not wear")
	if at < 0:
		return
	var m: Dictionary = _run.party[at]
	_run.queue_party_pick("draft", "elite", [{"hero": at, "name": card}])
	var serial := int(_run.party_picks.back()["serial"])
	var entry: Dictionary = _run.party_picks.back()["offer"][0]
	var eng := Classes.engine_read(card)
	var label: String = _run.party_pick_needs_label(entry)
	ok(label == "Needs: %s core" % Runes.core_name(eng) and label.begins_with("Needs: ") and not label.contains("(core)"),
		"§5: %s's label reads '%s'" % [card, label])
	_run.take_party_pick(serial, 0, String(_run.equipped_ability_names(m)[0]) if _run.ability_slots_full(m) else "")
	ok(_run.equipped_ability_names(m).has(card) and not _run.seated_ability_names(m).has(card),
		"§5: %s taken without its core is seated (or not carried)" % card)
	var r: Dictionary = Runes.build(Runes.engine_rune_id(eng))
	r["equipped"] = true
	var where: String = _run.hold_rune(m, r)
	ok(where == "worn" and _run.seated_ability_names(m).has(card), "§5: %s is not seated once its core is worn (%s)" % [card, where])
	# A rune that needs a missing core is worn and sits out.
	_new_run()
	var rid := ""
	var seat := -1
	for i in _run.party.size():
		var ids: Dictionary = _run.party_rune_ids(i)
		if not (ids["needs"] as Array).is_empty():
			rid = String(ids["needs"][0])
			seat = i
			break
	ok(rid != "", "§5: no seat could be offered a rune needing a missing core")
	if rid == "":
		return
	_run.queue_party_pick("rune", "elite", [{"hero": seat, "rune": Runes.build(rid)}])
	var rs := int(_run.party_picks.back()["serial"])
	ok(_run.party_pick_needs_label(_run.party_picks.back()["offer"][0]).begins_with("Needs: "),
		"§5: the rune %s carries no label" % rid)
	var took: Dictionary = _run.take_party_pick(rs, 0)
	ok(String(took.get("landed", "")) == "worn" and _run.sitting_out_rune_names(_run.party[seat]).has(String(took["rune"]["name"])),
		"§5: the rune needing a missing core: %s, sitting out %s" % [took.get("landed", ""), _run.sitting_out_rune_names(_run.party[seat])])


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_core_taken() -> void:
	print("\n§6 — the core taken")
	_new_run()
	var m: Dictionary = _run.party[1]
	var ids: Array = Runes.eligible_ids(m, Runes.owned_names(m, _run.party_rune_names()), _run.party_builds()).filter(
		func(id): return Runes.is_engine_rune(String(id)))
	ok(not ids.is_empty(), "§6: the Mage has no core left to be offered")
	if ids.is_empty():
		return
	var worn_before: int = _run.engines_worn(m)
	_run.queue_party_pick("draft", "elite", [{"hero": 1, "rune": Runes.build(String(ids[0])), "core": true}])
	var took: Dictionary = _run.take_party_pick(int(_run.party_picks.back()["serial"]), 0)
	ok(String(took.get("landed", "")) == "worn" and _run.engines_worn(m) == worn_before + 1,
		"§6: the core rune landed '%s', %d cores worn" % [took.get("landed", ""), _run.engines_worn(m)])


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_save() -> void:
	print("\n§7 — the save")
	_new_run()
	_run.award_party_draft("elite")
	_run.award_party_runes("elite")
	var queued: Array = _run.party_picks.duplicate(true)
	_run.save_run()
	var f := FileAccess.open(String(_run.save_path), FileAccess.READ)
	var data: Dictionary = f.get_var(true) if f != null else {}
	if f != null:
		f.close()
	ok(int(data.get("version", 0)) == int(_run.SAVE_VERSION) and (data.get("shared_picks", []) as Array).size() == 2,
		"§7: the save holds %d party picks at version %d" % [(data.get("shared_picks", []) as Array).size(), int(data.get("version", 0))])
	_run.party_picks = []
	ok(_run.load_run() and _run.party_picks.size() == 2
		and str(_run.party_picks) == str(queued), "§7: the party picks did not come back from the save as they were")
	# THE LOAD DOOR (`Run._shared_picks_door`): a card the game removed (Observance, CG §1) and an entry naming no seat leave
	# the offer as it loads; the rest stay.
	if _run.party_picks.size() == 2:
		var p0: Dictionary = _run.party_picks[0]
		var n0: int = (p0["offer"] as Array).size()
		(p0["offer"] as Array).append({"hero": 0, "name": "Observance"})
		(p0["offer"] as Array).append({"hero": 9, "name": "Observance"})
		_run.save_run()
		_run.party_picks = []
		ok(_run.load_run() and _run.party_picks.size() == 2 and (_run.party_picks[0]["offer"] as Array).size() == n0
				and not str(_run.party_picks[0]["offer"]).contains("Observance"),
			"§7: a removed card or an entry naming no seat came back in a saved pick: %s" % str(_run.party_picks))
	_run.clear_save()


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_the_players_files() -> void:
	print("\n§8 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var had: bool = _player[p][0]
		var same: bool = FileAccess.file_exists(p) == had and (not had or FileAccess.get_file_as_bytes(p) == _player[p][1])
		ok(same, "§8: %s is not as this gate found it" % p)


# ── §9 ───────────────────────────────────────────────────────────────────────

# Every Control under `n` carrying `key` as meta, in tree order.
func _with_meta(n: Node, key: String) -> Array:
	var out: Array = []
	for c in n.get_children():
		if c is Control and (c as Control).has_meta(key):
			out.append(c)
		out.append_array(_with_meta(c, key))
	return out


func _s9_screen() -> void:
	print("\n§9 — the picks screen")
	_new_run()
	_run.party_picks = []
	var wait := _waiting_card(1)
	var offer: Array = []
	for i in [0, 2, 3]:
		var ready: Array = _run.party_draft_cards(i)["ready"]
		if not ready.is_empty():
			offer.append({"hero": i, "name": String(ready[0])})
	ok(wait != "" and offer.size() == 3,
		"§9: the fixture found no card waiting on a core for the Mage, or no plain card for the others (%s, %s)" % [wait, offer])
	if wait == "" or offer.size() < 3:
		return
	offer.insert(1, {"hero": 1, "name": wait})
	_run.queue_party_pick("draft", "elite", offer)
	var serial := int((_run.party_picks.back() as Dictionary)["serial"])
	var mp: Node = (load("res://scenes/map.tscn") as PackedScene).instantiate()
	root.add_child(mp)
	await Gate.frames(self, 2)
	mp.call("_open_picks_screen")
	await Gate.frames(self, 2)
	var tiles := _with_meta(mp, "pp_entry")
	ok(tiles.size() == 4, "§9: the row drew %d tiles, not four" % tiles.size())
	var needs := _with_meta(mp, "needs")
	var want := String(_run.party_pick_needs_label(offer[1]))
	ok(needs.size() == 1 and String((needs[0] as Control).get_meta("needs")) == want
			and want.begins_with("Needs: ") and want.ends_with(" core"),
		"§9: the waiting card's tile is not the one labelled '%s' (%d labelled)" % [want, needs.size()])
	var right := 0.0
	for t in tiles:
		right = maxf(right, (t as Control).position.x + (t as Control).size.x)
	var passes := _with_meta(mp, "pp_pass")
	ok(passes.size() == 1 and (passes[0] as Control).position.x >= right
			and (passes[0] as Control).position.x + (passes[0] as Control).size.x <= 1536.0,
		"§9: the tiles (right edge %.0f) and the Pass button are not laid out in the 1536-unit grid" % right)
	mp.call("_stage_party", serial, 0)
	mp.call("_confirm_hero_draft")
	await Gate.frames(self, 2)
	var m0: Dictionary = _run.party[int(offer[0]["hero"])]
	ok(_run.party_pick(serial).is_empty() and (m0["bm_abilities"] as Array).has(String(offer[0]["name"])),
		"§9: Done with a tile staged did not give %s to its hero" % String(offer[0]["name"]))
	ok((_run.party_draft_cards(1)["needs"] as Array).has(wait),
		"§9: %s, passed over, is not back in the pool waiting on its core" % wait)
	mp.queue_free()
	await Gate.frames(self, 2)
