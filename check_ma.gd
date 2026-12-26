# feat/map-rewards-trades — THE MAP'S REWARDS AND THE PEDDLER'S TRADE (`docs/reports/MA.md`).
#
#   §1  THE MAP: every ordinary fight carries one of three rewards and nothing else does; over many maps of each zone the counts are the
#       nearest to a half, a quarter and a quarter; no two ordinary fights at one fork are alike; the hover and the badge say which.
#   §2  WHAT A FIGHT PAYS, fought live: gold as before, or a pick and no gold; an elite and a fight with no reward written pay as before;
#       the sims pay the same; Ridge-Watch's moved elite leaves no reward behind it.
#   §3  THE TRADE: the price and its climb, the pieces a hero can give and why the others cannot go, ability for ability and rune for rune,
#       the same class and hero, no core and no crest rune, one of three, the given one never among them, one at most that waits.
#   §4  AN OPENING ABILITY traded in is out of the kit on every surface and in the fight, and can come back by a pick.
#   §5  FEWER THAN THREE LEFT, AND NONE.
#   §6  THE OATH OF POVERTY breaks on a trade, and the Peddler says so before it.
#   §7  THE SAVE: map rewards, the price, and a trade paid for and not yet answered; an older save.
#   §8  THE PEDDLER'S SCREEN, pressed through.
#   §9  the player's files.
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const TradeIn := preload("res://scripts/trade_in.gd")
const Oaths := preload("res://scripts/oaths.gd")
const RidgeWatch := preload("res://scripts/ridge_watch.gd")

const SCRATCH_PROFILE := "user://ma_profile.json"
const SCRATCH_RELICS := "user://ma_relics.json"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const SPECS := ["berserker", "arcanist", "holy", "beastmaster"]
const MAPS := 120  # a zone

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	print("check_ma — the map's rewards and the Peddler's trade")
	Engine.max_fps = 0
	_run = root.get_node("/root/Run")
	for p in [String(_run.SAVE_PATH), String(Profile.save_path), String(Relics.SAVE_PATH)]:
		var had := FileAccess.file_exists(p)
		_player[p] = [had, FileAccess.get_file_as_bytes(p) if had else PackedByteArray()]
	ok(String(_run.save_path) != String(_run.SAVE_PATH), "§0: this process would write the PLAYER's run save — stopping")
	if String(_run.save_path) == String(_run.SAVE_PATH):
		_g.report(self)
		return
	_fresh_meta()
	_s1_map()
	await _s1_screen()
	await _s2_pays()
	_s3_trade()
	await _s4_opening()
	_s5_few()
	_s6_oath()
	_s7_save()
	await _s8_screen()
	_s9_the_players_files()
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


func _new_run(gold := 1000) -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(Classes.engine_of_spec(String(SPECS[i]))))
	_run.specs_chosen = true
	_run.active = true
	_run.pending_event = ""
	_run.event_state = {}
	_run.gold = gold


# A rune this hero can hold, neither a core nor a crest rune, that needs nothing: the first the pool has ready.
func _give_rune(i: int, worn := true) -> String:
	var ids: Array = (_run.party_rune_ids(i)["ready"] as Array).filter(func(x): return not Runes.is_engine_rune(String(x)))
	var r: Dictionary = Runes.build(String(ids[0]))
	r["equipped"] = worn
	_run.party[i]["runes"] = _run.party[i].get("runes", []) + [r]
	return String(r["name"])


func _why(i: int, kind: String, name: String) -> String:
	for p in TradeIn.pieces(_run, i):
		if p["kind"] == kind and p["name"] == name:
			return String(p["why"])
	return "not listed"


func _offered(t: Dictionary) -> Array:
	return (t.get("offer", []) as Array).map(func(e): return String(e["name"]) if e.has("name") else String(e["rune"]["name"]))


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_map() -> void:
	print("\n§1 — the map")
	_new_run()
	ok(_run.FIGHT_REWARD_MIX == {"gold": 0.5, "ability": 0.25, "rune": 0.25}, "§1: the mix is not a half, a quarter, a quarter")
	for z in 3:
		_run.zone_idx = z
		var sum := {"gold": 0, "ability": 0, "rune": 0}
		var unset := 0
		var stray := 0
		var far := 0
		var forks := 0
		var alike := 0
		for _k in MAPS:
			_run._generate_map()
			var c := {"gold": 0, "ability": 0, "rune": 0}
			for s in _run.map.size():
				for n in _run.map[s]:
					if String(n["type"]) != "fight":
						stray += 1 if n.has("reward") else 0
					elif c.has(n.get("reward", "")):
						c[n["reward"]] += 1
					else:
						unset += 1
				var steps: Array = [range(_run.map[0].size())] if s == 0 else _run.map[s - 1].map(func(n): return n["next"])
				for ways in steps:
					var seen: Array = (ways as Array).map(func(j): return _run.map[s][j]).filter(
						func(n): return String(n["type"]) == "fight").map(func(n): return n["reward"])
					if seen.size() < 2:
						continue
					forks += 1
					for r in seen:
						if seen.count(r) > 1:
							alike += 1
							break
			var total: int = c["gold"] + c["ability"] + c["rune"]
			for r in c:
				sum[r] += c[r]
				if absf(c[r] - total * float(_run.FIGHT_REWARD_MIX[r])) >= 1.0:
					far += 1
		var fights: int = sum["gold"] + sum["ability"] + sum["rune"]
		print("    zone %d: %d fights, gold %.1f%% ability %.1f%% rune %.1f%%; %d forks of ordinary fights, %d alike" % [z + 1, fights,
			100.0 * sum["gold"] / fights, 100.0 * sum["ability"] / fights, 100.0 * sum["rune"] / fights, forks, alike])
		ok(unset == 0 and stray == 0, "§1: zone %d: %d fights carry no reward and %d other nodes carry one" % [z + 1, unset, stray])
		ok(far == 0, "§1: zone %d: on %d counts a map's reward stands a whole fight off the mix" % [z + 1, far])
		ok(forks > 0 and alike == 0, "§1: zone %d: %d of %d forks show two ordinary fights alike" % [z + 1, alike, forks])
	_run.zone_idx = 0
	ok(_run.fight_reward_of({"type": "fight"}) == "gold" and _run.fight_reward_of({"type": "elite", "reward": "rune"}) == "",
		"§1: a fight with no reward written is not a gold fight, or an elite reads one")


func _s1_screen() -> void:
	_new_run()
	_run.pending_event = ""
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	var map := current_scene
	var lines := {"gold": "Reward: gold", "ability": "Reward: choose an ability", "rune": "Reward: choose a rune"}
	for r in lines:
		var tip: String = map._node_tooltip({"type": "fight", "enemies": ["raider"], "theme": "Warband", "visited": false, "next": [],
			"row": 0, "reward": r}, 0, true)
		ok(tip.contains(lines[r]), "§1: the hover of a %s fight does not say '%s' (%s)" % [r, lines[r], tip])
	var want := 0
	for s in _run.map:
		for n in s:
			want += 1 if String(n["type"]) == "fight" and not bool(n["visited"]) else 0
	var badges := map.find_children("*", "Control", true, false).filter(func(c): return c.has_meta("fight_reward") and not c.is_queued_for_deletion())
	var looks: Dictionary = load("res://scripts/reward_badge.gd").LOOKS
	ok(want > 0 and badges.size() == want, "§1: %d badges stand over %d ordinary fights" % [badges.size(), want])
	ok(looks.values().map(func(l): return l["word"]) == ["Gold", "Ability", "Rune"], "§1: the badges' words are not the three rewards'")
	ok(badges.all(func(b): return b.mouse_filter == Control.MOUSE_FILTER_IGNORE), "§1: a badge takes the mouse from its node")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _enter(encounter: Dictionary) -> Node:
	OS.set_environment("DOD_AUTOPLAY", "")
	OS.set_environment("DOD_ENEMIES_OFF", "1")
	Gate.enter_battle(self, encounter)
	await Gate.frames(self, 8)
	return current_scene


# Win a fight of this type and reward; what it paid: {gold, picks, words}.
func _won(type: String, reward: String) -> Dictionary:
	_new_run(100)
	_run.party_picks = []
	var enc := {"type": type, "theme": "Warband", "enemies": ["raider"]}
	if reward != "":
		enc["reward"] = reward
	var s := await _enter(enc)
	for e in s.get("enemies"):
		if not (e as BattleUnit).dead:
			(e as BattleUnit).take_hit(999999, 0)
	s._check_end()
	await Gate.frames(self, 6)
	var words := ""
	for l in s.find_children("*", "Label", true, false):
		words += (l as Label).text + "\n"
	for l in s.find_children("*", "RichTextLabel", true, false):
		words += (l as RichTextLabel).get_parsed_text() + "\n"
	return {"gold": int(_run.gold) - 100, "picks": (_run.party_picks as Array).duplicate(true), "words": words}


func _s2_pays() -> void:
	print("\n§2 — what a fight pays")
	for r in ["gold", ""]:
		var g := await _won("fight", r)
		ok(int(g["gold"]) >= 45 and int(g["gold"]) <= 60 and (g["picks"] as Array).is_empty(),
			"§2: a fight with reward '%s' paid %d gold and %d picks" % [r, g["gold"], (g["picks"] as Array).size()])
	var a := await _won("fight", "ability")
	ok(int(a["gold"]) == 0 and (a["picks"] as Array).size() == 1, "§2: an ability fight paid %d gold and %d picks" % [a["gold"], (a["picks"] as Array).size()])
	var ap: Dictionary = (a["picks"] as Array)[0] if not (a["picks"] as Array).is_empty() else {}
	# One seat of the four may hold a core rune: the party pick's own rule (`Run.roll_party_draft`), at every door that gives one.
	ok(ap.get("source", "") == "fight" and ap.get("kind", "") == "draft" and (ap.get("offer", []) as Array).size() == 4
		and (ap["offer"] as Array).filter(func(e): return e.has("rune")).size() <= 1, "§2: an ability fight does not owe a pick of four (%s)" % str(ap).left(200))
	ok(String(a["words"]).contains("one new ability of 4") and not String(a["words"]).contains("+0 gold"),
		"§2: an ability fight's card does not say its pick, or says +0 gold")
	var b := await _won("fight", "rune")
	var bp: Dictionary = (b["picks"] as Array)[0] if not (b["picks"] as Array).is_empty() else {}
	ok(int(b["gold"]) == 0 and (b["picks"] as Array).size() == 1 and (bp.get("offer", []) as Array).size() == 4
		and (bp["offer"] as Array).all(func(e): return e.has("rune")), "§2: a rune fight did not pay one pick of four runes and no gold")
	ok(String(b["words"]).contains("choose one of 4"), "§2: a rune fight's card does not say its pick")
	var e := await _won("elite", "")
	ok(int(e["gold"]) > 0 and (e["picks"] as Array).size() == 2, "§2: an elite no longer pays its gold and its two picks")
	# The sims' own end pays the same.
	for r in ["gold", "ability"]:
		_new_run(100)
		_run.party_picks = []
		_run.encounter = {"type": "fight", "theme": "Warband", "enemies": ["raider"], "reward": r}
		ok(_run.won_fight_reward() == r, "§2: the won fight does not read its own reward")
	var sim := Gate.strip_comments(Gate.fn_body("scripts/run_sim.gd", "on_battle_end", {}))
	ok(sim.contains("won_fight_reward()") and sim.contains("award_fight_pick(ma_reward)"), "§2: the sims do not pay the map's reward")
	# With nothing left to offer, the pick is refused, and the victory pays its gold in place of it.
	_new_run(100)
	_run.sim_run = true
	OS.set_environment("DOD_SIM_RUNES", "off")
	ok(not _run.award_fight_pick("rune") and (_run.party_picks as Array).is_empty(), "§2: a rune pick was owed with no rune to offer")
	OS.set_environment("DOD_SIM_RUNES", "")
	_run.sim_run = false


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_trade() -> void:
	print("\n§3 — the trade")
	_new_run(1000)
	ok(TradeIn.PRICE == 50 and TradeIn.PRICE_STEP == 25 and TradeIn.SIZE == 3, "§3: the figures are not 50, 25 and three")
	var said: Array = []
	for _k in 3:
		said.append(TradeIn.price(_run))
		var held := _run.earned_ability_names(_run.party[0]) as Array
		var name := String(held[0]) if not held.is_empty() else "Crushing Blow"
		var before := int(_run.gold)
		ok(TradeIn.pay(_run, 0, "ability", name) == "" and before - int(_run.gold) == said.back(), "§3: a trade did not cost the price shown")
		TradeIn.take(_run, 0)
	ok(said == [50, 75, 100] and TradeIn.price(_run) == 125, "§3: the price does not climb 50, 75, 100, 125 (%s)" % str(said))
	# What cannot go, and why.
	_new_run()
	ok(_why(0, "ability", "Strike") != "", "§3: the basic attack can be given up")
	ok(_why(3, "ability", "Summon Companion") != "", "§3: Summon Companion can be given up")
	for n in ["Crushing Blow", "Pommel Strike", "Mocking Blow", "Bloodlust"]:
		ok(_why(0, "ability", n) == "", "§3: the opening ability %s cannot be given up (%s)" % [n, _why(0, "ability", n)])
	var core := String((_run.party[0]["engines"] as Array)[0]["name"])
	ok(_why(0, "rune", core) == "not listed" and TradeIn.pay(_run, 0, "rune", core) != "", "§3: a core rune can be given up")
	ok(int(_run.gold) == 1000 and int(_run.trades_made) == 0, "§3: a refused trade cost something")
	_run.gold = 49
	ok(TradeIn.pay(_run, 0, "ability", "Crushing Blow") != "" and _run.pending_trade.is_empty()
		and _run.opening_kit_names(_run.party[0]).has("Crushing Blow"), "§3: a trade was made with 49 gold")
	# Forty trades of each kind: the three are the hero's class's, new to him, never the given one; no core, no crest; one waits at most.
	var crest: Array = _run.crest_rune_names()
	var bad: Array = []
	for k in 40:
		for kind in ["ability", "rune"]:
			_new_run()
			var i := k % 4
			var given := _give_rune(i) if kind == "rune" else String(Classes.class_kit_names(String(SEATS[i]))[0])
			var had: Array = _run.owned_ability_names(_run.party[i]) + _run.party_rune_names()
			var m: Dictionary = _run.party[i]
			TradeIn.pay(_run, i, kind, given)
			var t: Dictionary = _run.pending_trade
			var names := _offered(t)
			if names.size() != 3 or names.has(given) or names.any(func(n): return had.has(n)):
				bad.append("%s for %s: %s" % [kind, given, str(names)])
			if (t["offer"] as Array).filter(func(e): return _run.party_pick_waits_label(e) != "").size() > 1:
				bad.append("two wait: %s" % str(names))
			for e in t["offer"]:
				if int(e["hero"]) != i:
					bad.append("another hero's")
				if kind == "ability" and (not e.has("name") or not Classes.draft_pool(String(m["key"])).has(e["name"])):
					bad.append("not of his class: %s" % str(e))
				if kind == "rune" and (not e.has("rune") or crest.has(e["rune"]["name"]) or Runes.is_engine_rune(String(e["rune"]["id"]))):
					bad.append("a core or crest rune, or no rune: %s" % str(e).left(80))
			if TradeIn.pay(_run, i, kind, given) == "":
				bad.append("paid twice")
			var got := TradeIn.take(_run, k % 3)
			var now: Array = _run.equipped_ability_names(m) if kind == "ability" \
				else (m["runes"] as Array).filter(func(r): return r["equipped"]).map(func(r): return r["name"])
			if not now.has(names[k % 3]) or now.has(given) or not bool(got["on"]) or not _run.pending_trade.is_empty():
				bad.append("taken, not in its place: %s" % str(got))
	ok(bad.is_empty(), "§3: over 80 trades: %s" % str(bad.slice(0, 4)))
	# A piece not in use is replaced out of use.
	_new_run()
	var loose := _give_rune(1, false)
	TradeIn.pay(_run, 1, "rune", loose)
	ok(not bool(TradeIn.take(_run, 0)["on"]) and (_run.party[1]["runes"] as Array).size() == 1, "§3: an unworn rune's replacement is worn")
	ok(TradeIn.take(_run, 0).is_empty(), "§3: a trade was answered twice")
	# A rune the counter shows is never among the three, so the party cannot be sold what it was just given.
	_new_run()
	var have := _give_rune(1)
	var pool: Dictionary = TradeIn.pool(_run, 1, "rune", have)
	var shown := Runes.display_name(Runes.config(String((pool["ready"] as Array)[0])))
	ok(not (TradeIn.pool(_run, 1, "rune", have, [shown])["ready"] as Array).any(
		func(x): return Runes.display_name(Runes.config(String(x))) == shown), "§3: a rune on the counter can be among the three")


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_opening() -> void:
	print("\n§4 — an opening ability")
	_new_run()
	var m: Dictionary = _run.party[0]
	var used: int = _run.ability_slots_used(m)
	TradeIn.pay(_run, 0, "ability", "Crushing Blow")
	ok(_run.ability_slots_used(m) == used - 1, "§4: giving up a kit ability does not free its slot")
	ok(not _run.owned_ability_names(m).has("Crushing Blow") and not Runes.kit_names(m).has("Crushing Blow"), "§4: the hero still knows it")
	ok(not (_run.hero_live_config(m)["cfg"]["abilities"] as Array).any(func(a): return a.display_name == "Crushing Blow"), "§4: his sheet still carries it")
	ok(not _offered(_run.pending_trade).has("Crushing Blow") and _run.draft_pool_left(m).has("Crushing Blow"),
		"§4: what was given up is among the three, or is not back in the pool")
	# One that waits on nothing: a card that waits on a core is carried and sits out of the fight below.
	var ready_at := 0 if _run.party_pick_waits_label(_run.pending_trade["offer"][0]) == "" else 1
	var took: String = TradeIn.take(_run, ready_at)["name"]
	ok(_run.ability_slots_used(m) == used and _run.equipped_ability_names(m).has(took), "§4: its replacement does not stand in the freed slot")
	var s := await _enter({"type": "fight", "theme": "Warband", "enemies": ["raider"]})
	var names: Array = (s.get("heroes")[0] as BattleUnit).abilities.map(func(a): return a.display_name)
	ok(not names.has("Crushing Blow") and names.has(took) and names[0] == "Strike", "§4: the fight's kit is not the traded one (%s)" % str(names))
	# Back by a pick: known again, once.
	_run.hold_ability(m, "Crushing Blow", false)
	ok(_run.owned_ability_names(m).count("Crushing Blow") == 1 and not _run.draft_pool_left(m).has("Crushing Blow"),
		"§4: an ability that came back is not known once")
	# A core rune's own ability: the core stays, the card goes, and a worn rune that works on it sits out and says why.
	_new_run()
	m = _run.party[0]
	TradeIn.pay(_run, 0, "ability", "Bloodlust")
	ok(not _run.opening_kit_names(m).has("Bloodlust") and Runes.held_engines(m).size() == 1, "§4: a core rune's ability did not go alone")
	TradeIn.take(_run, 0)
	var needing := ""
	for id in Runes.ids():
		if String(Runes.config(String(id)).get("requires_ability", "")) in ["Crushing Blow", "Pommel Strike", "Mocking Blow", "Bloodlust"] \
				and not Runes.is_retired(String(id)) and needing == "":
			needing = String(id)
	if needing == "":
		print("    no live Warrior rune works on an opening ability; the note is read on a member written by hand")
	for id in Runes.ids():
		var req := String(Runes.config(String(id)).get("requires_ability", ""))
		if req != "" and not Runes.is_retired(String(id)):
			var who := {"key": "warrior", "spec": "", "engines": [], "bm_abilities": [], "traded_in": [req], "runes": []}
			ok(TradeIn.missing_card(who, String(id)) == req and _run.rune_sits_out_note(String(id), [], [], who).contains(req),
				"§4: %s does not say it sits out without %s" % [id, req])
			who["bm_abilities"] = [req]
			ok(TradeIn.missing_card(who, String(id)) == "", "§4: %s sits out with %s back" % [id, req])
			break


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_few() -> void:
	print("\n§5 — fewer than three left, and none")
	_new_run()
	var m: Dictionary = _run.party[2]
	var pool: Array = Classes.draft_pool("cleric")
	var ready: Array = _run.party_draft_cards(2)["ready"]
	# Every card but two of the ready ones is his already.
	var keep: Array = ready.slice(0, 2)
	m["bm_abilities"] = pool.filter(func(n): return not keep.has(n))
	m["bm_equipped"] = []
	ok(TradeIn.left(_run, 2, "ability", "Heal") == 2, "§5: with two left, %d would be shown" % TradeIn.left(_run, 2, "ability", "Heal"))
	ok(TradeIn.pay(_run, 2, "ability", "Heal") == "", "§5: with two left, the trade is refused")
	var names := _offered(_run.pending_trade)
	names.sort()
	keep.sort()
	ok(names == keep, "§5: with two left, the Peddler does not show those two (%s)" % str(names))
	_new_run()
	m = _run.party[2]
	m["bm_abilities"] = pool.duplicate()
	m["bm_equipped"] = []
	var gold := int(_run.gold)
	ok(_why(2, "ability", "Heal") == "Nothing is left to offer in its place.", "§5: with none left, he does not say why (%s)" % _why(2, "ability", "Heal"))
	ok(TradeIn.pay(_run, 2, "ability", "Heal") != "" and int(_run.gold) == gold and _run.opening_kit_names(m).has("Heal"),
		"§5: with none left, the trade took something")


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_oath() -> void:
	print("\n§6 — the Oath of Poverty")
	_new_run()
	Oaths.swear(_run, "poverty", "oath_stone")
	ok(Oaths.warning(_run, ["peddler_purchases"]).contains("Oath of Poverty"), "§6: no warning stands before the trade")
	TradeIn.pay(_run, 0, "ability", "Crushing Blow")
	ok(not Oaths.holding(_run) and Oaths.take_news(_run).contains("Oath of Poverty"), "§6: a trade kept the Oath of Poverty")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_save() -> void:
	print("\n§7 — the save")
	_new_run()
	TradeIn.pay(_run, 0, "ability", "Pommel Strike")
	TradeIn.take(_run, 0)
	var worn := _give_rune(1)
	TradeIn.pay(_run, 1, "rune", worn)
	var rewards: Array = _run.map.map(func(s): return s.map(func(n): return n.get("reward", "")))
	var offer := _offered(_run.pending_trade)
	_run.save_run()
	_run.trades_made = 0
	_run.pending_trade = {}
	_run._generate_map()
	ok(_run.load_run(), "§7: the save does not load")
	ok(_run.map.map(func(s): return s.map(func(n): return n.get("reward", ""))) == rewards, "§7: the map's rewards did not come back")
	ok(int(_run.trades_made) == 2 and TradeIn.price(_run) == 100, "§7: the price did not come back (%d)" % TradeIn.price(_run))
	ok(_offered(_run.pending_trade) == offer and offer.size() == 3, "§7: the three did not come back")
	ok(not _run.opening_kit_names(_run.party[0]).has("Pommel Strike"), "§7: a traded opening ability came back with the save")
	ok(String(_run.resume_scene()).get_file() == "shop.tscn", "§7: a trade not answered does not resume at the Peddler")
	TradeIn.take(_run, 1)
	ok((_run.party[1]["runes"] as Array).any(func(r): return r["name"] == offer[1] and r["equipped"]), "§7: the loaded trade does not pay")
	# A save from before MA.
	_run.save_run()
	var f := FileAccess.open(_run.save_path, FileAccess.READ)
	var data: Dictionary = f.get_var(true)
	f.close()
	ok(int(data["version"]) >= 24, "§7: the save is below version 24")
	data["version"] = 23
	data.erase("trades_made")
	data.erase("pending_trade")
	for s in data["map"]:
		for n in s:
			n.erase("reward")
	f = FileAccess.open(_run.save_path, FileAccess.WRITE)
	f.store_var(data, true)
	f.close()
	ok(_run.load_run() and TradeIn.price(_run) == 50 and _run.pending_trade.is_empty(), "§7: a v23 save does not load with no trade made")
	ok(_run.map.all(func(s): return s.all(func(n): return String(n["type"]) != "fight" or _run.fight_reward_of(n) == "gold")),
		"§7: a v23 map's fights do not pay gold")


# ── §8 ───────────────────────────────────────────────────────────────────────

func _by_meta(scene: Node, key: String) -> Array:
	return scene.find_children("*", "Control", true, false).filter(func(c): return c.has_meta(key) and not c.is_queued_for_deletion())


func _s8_screen() -> void:
	print("\n§8 — the Peddler's screen")
	_new_run(200)
	Oaths.swear(_run, "poverty", "oath_stone")
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 4)
	var shop := current_scene
	(_by_meta(shop, "trade_in")[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	var rule := _by_meta(shop, "trade_rule")
	ok(rule.size() == 1 and (rule[0] as Label).text == "Trade in: give up an ability or rune and choose one of three from the same class. Costs 50 gold. Each trade this run costs 25 more than the last.",
		"§8: the panel does not state the trade and its price")
	var oath := _by_meta(shop, "trade_oath")
	ok(oath.size() == 1 and (oath[0] as Label).text.contains("Oath of Poverty"), "§8: the panel does not warn under the Oath of Poverty")
	var rows := _by_meta(shop, "trade_piece")
	var basics := rows.filter(func(b): return b.get_meta("trade_piece")["name"] in ["Strike", "Summon Companion"])
	ok(rows.size() > 12 and basics.size() == 2 and basics.all(func(b): return b.disabled), "§8: the pieces are not listed, or a kept one can be pressed")
	var pick: Array = rows.filter(func(b): return b.get_meta("trade_piece")["name"] == "Crushing Blow")
	(pick[0] as Button).pressed.emit()
	await Gate.frames(self, 3)
	ok(int(_run.gold) == 200, "§8: choosing a piece took gold")
	var pay := _by_meta(shop, "trade_pay")
	ok(pay.size() == 1 and (pay[0] as Button).text == "Pay 50 gold and give up Crushing Blow", "§8: the payment does not name its price and piece")
	ok(_by_meta(shop, "trade_take").is_empty(), "§8: the three are shown before the payment")
	(pay[0] as Button).pressed.emit()
	await Gate.frames(self, 3)
	var takes := _by_meta(shop, "trade_take")
	ok(int(_run.gold) == 150 and takes.size() == 3, "§8: paying did not take 50 and show three (%d, %d)" % [int(_run.gold), takes.size()])
	ok(_by_meta(shop, "trade_oath").any(func(l): return l.text.begins_with("OATH BROKEN")), "§8: the broken oath is not said")
	var panel: Control = _by_meta(shop, "trade_panel")[0]
	panel.close_preview()
	await Gate.frames(self, 2)
	ok(_by_meta(shop, "trade_panel").size() == 1, "§8: Escape closes a trade that was paid for")
	var inside := true
	for b in _by_meta(shop, "trade_take"):
		var r := (b as Control).get_global_rect()
		inside = inside and r.position.x >= 0 and r.end.x <= 1536 and r.end.y <= 864
	ok(inside, "§8: a take button lies outside the frame")
	# The game closed and opened again on the three.
	change_scene_to_file("res://scenes/shop.tscn")
	await Gate.frames(self, 4)
	shop = current_scene
	takes = _by_meta(shop, "trade_take")
	ok(takes.size() == 3, "§8: the Peddler does not open on a trade that waits")
	(takes[0] as Button).pressed.emit()
	await Gate.frames(self, 3)
	ok(_run.pending_trade.is_empty() and (_by_meta(shop, "trade_rule")[0] as Label).text.contains("Costs 75 gold"),
		"§8: taking one does not return to the pieces at the next price")
	(_by_meta(shop, "trade_back")[0] as Button).pressed.emit()
	await Gate.frames(self, 2)
	ok(_by_meta(shop, "trade_panel").is_empty() and (_by_meta(shop, "trade_in")[0] as Button).text == "Trade In — 75g",
		"§8: the counter does not show the next price")


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]), "§9: %s is not as this gate found it" % p)
