# THE ASH MARKET (feat/event-ash-market): Event 6 of the event designs — a sealed-bid market for three lots against three
# rival crews whose rules never change, the covered lot about one market in three, and the class and core rune readings.
#
# What this gate asserts, section by section (`scripts/event_auction.gd`'s header is the rules' reference):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE DATA IS THE DESIGN'S: zone-locked to the Scarlands, the three rivals' purses, words and rules, the three lots in
#       order, the covered lot (1 in 3, in lot 1's place, three contents), the four readings' requirements.
#   §2  THE DEAL: over 3000 seeded deals the covered lot comes about 1 in 3 and each content about a third of those; every
#       purse lands inside its range, both ends reached; the debug door deals it on demand.
#   §3  THE RIVALS' RULES, lot by lot: the Widow only on the relic and with her whole purse, never on the covered lot; the
#       Brothers 50 on every lot; Old Scratch everything on the cheapest lot (the covered lot when it is dealt).
#   §4  THE SALE: the highest bid wins and pays exactly its bid; a tie goes to the rival, to the heroes with the Arbiter; a
#       bid over the gold held is clamped; no bid at all leaves a lot unsold; winning pays the lot (consumables, a rune pick
#       owed, a relic; under the cloth, its contents); only the winning bid is announced.
#   §5  THE READINGS: each greys without its hero or core; spy tells the exact purse, once; stare sits one crew out of one
#       lot; appraise says what is under the cloth before the bidding, and only while it is unsold.
#   §6  THE SCREEN: the debug door opens the market with the covered lot; the three crews, the lot, the sealed-bid box and
#       the walk-away are drawn; a sealed bid sells the lot and the result is announced; the last sale ends the event.
#   §7  THE SAVE: a market half sold comes back from the save as it was (lot, purses, covered contents, results).
#   §8  THE BOT leaves the market without spending.
#   §9  The player's files are as this gate found them.
#
# What it cannot assert: how the market reads to a player, and whether the design's figures are right (they are the designer's).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const EventAuction := preload("res://scripts/event_auction.gd")
const EV := "ash_market"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
# The plain party: no reading's core. The readers' party: the Arcanist, the Arbiter and the Ambusher.
const PLAIN := ["bloodrage", "overburn", "mercy", "pack"]
const READERS := ["bloodrage", "resonance", "judgment", "ambusher"]
const SCRATCH_PROFILE := "user://ash_market_profile.json"
const SCRATCH_RELICS := "user://ash_market_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_ash_market — the Ash Market, a sealed-bid market")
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
	_s2_deal()
	_s3_rules()
	_s4_sale()
	_s5_readings()
	await _s6_screen()
	_s7_save()
	_s8_bot()
	_s9_the_players_files()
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


# A market dealt fresh: `covered` 1 or 0, and the purses set to known figures so every bid below is exact.
func _market(covered: int, purses := {"widow": 200, "brothers": 150, "scratch": 70}) -> Dictionary:
	_run.pending_event = EV
	_run.event_state = {}
	var a := EventAuction.state(_run, EV, covered)
	for rid in purses:
		a["purses"][rid] = int(purses[rid])
	return a


func _ints(a: Array) -> Array:
	return a.map(func(v): return int(v))


func _bids() -> Array:
	return [EventAuction.rival_bid(_run, EV, "widow"), EventAuction.rival_bid(_run, EV, "brothers"),
		EventAuction.rival_bid(_run, EV, "scratch")]


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the data is the design's")
	var cfg := Events.config(EV)
	var a := EventAuction.cfg(EV)
	ok(Events.ids().has(EV) and not Events.is_test(EV), "§1: the market is not an authored event")
	ok(cfg.get("requires", {}).get("zone", []) == ["scarlands"], "§1: the market is not locked to the Scarlands")
	var rv: Array = a.get("rivals", [])
	ok(rv.size() == 3, "§1: %d rivals" % rv.size())
	if rv.size() == 3:
		ok(String(rv[0]["name"]) == "The Ash Widow" and _ints(rv[0]["purse"]) == [180, 220] and String(rv[0]["hint"]) == "bulging"
			and String(rv[0]["rule"]) == "kind_only" and rv[0]["kinds"] == ["relic"], "§1: the Widow is not the design's: %s" % [rv[0]])
		ok(String(rv[1]["name"]) == "The Cinder Brothers" and _ints(rv[1]["purse"]) == [150, 150] and String(rv[1]["hint"]) == "heavy"
			and String(rv[1]["rule"]) == "flat" and int(rv[1]["amount"]) == 50, "§1: the Brothers are not the design's: %s" % [rv[1]])
		ok(String(rv[2]["name"]) == "Old Scratch" and _ints(rv[2]["purse"]) == [60, 80] and String(rv[2]["hint"]) == "light"
			and String(rv[2]["rule"]) == "all_on_cheapest", "§1: Old Scratch is not the design's: %s" % [rv[2]])
	var kinds: Array = []
	for lot in a.get("lots", []):
		kinds.append(String(lot.get("kind", "")))
	ok(kinds == ["consumables", "rune", "relic"], "§1: the lots in order are %s" % [kinds])
	var cov: Dictionary = a.get("covered", {})
	ok(int(cov.get("one_in", 0)) == 3 and int(cov.get("replaces", -1)) == 0 and String(cov.get("kind", "")) == "covered",
		"§1: the covered lot is not 1 in 3 in lot 1's place: %s" % [cov])
	var holds: Array = []
	for c in cov.get("contents", []):
		holds.append(String(c.get("id", "")))
	ok(holds == ["scrap", "bundle", "relic"], "§1: the covered lot holds %s" % [holds])
	var scrap: Array = cov.get("contents", [{}])[0].get("effects", [])
	ok(scrap.size() == 1 and String(scrap[0].get("effect", "")) == "gold" and int(scrap[0].get("amount", 0)) == 20,
		"§1: the scrap is not worth 20 gold: %s" % [scrap])
	var rd: Dictionary = a.get("readings", {})
	ok(rd.get("spy", {}).get("requires", {}) == {"core_worn": ["ambusher"]}
		and rd.get("appraise", {}).get("requires", {}) == {"core_worn": ["resonance"]}
		and rd.get("stare", {}).get("requires", {}) == {"class_present": ["warrior"]}
		and rd.get("ties", {}).get("requires", {}) == {"core_worn": ["judgment"]},
		"§1: a reading's requirement is not the design's: %s" % [rd])
	ok(Events.VERBS.has("rune_pick"), "§1: the rune pick verb is not in the vocabulary")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_deal() -> void:
	print("\n§2 — the deal")
	seed(6006)
	var n := 3000
	var covered := 0
	var held := {}
	var lo := {"widow": 999, "scratch": 999, "brothers": 999}
	var hi := {"widow": 0, "scratch": 0, "brothers": 0}
	var bad_place := 0
	for _i in n:
		var d := EventAuction._deal(EV, -1)
		if String(d["covered"]) != "":
			covered += 1
			held[d["covered"]] = int(held.get(d["covered"], 0)) + 1
			if d["lots"] != ["covered", "rune", "relic"]:
				bad_place += 1
		elif d["lots"] != ["bundle", "rune", "relic"]:
			bad_place += 1
		for rid in lo:
			lo[rid] = mini(int(lo[rid]), int(d["purses"][rid]))
			hi[rid] = maxi(int(hi[rid]), int(d["purses"][rid]))
	var share := float(covered) / n
	print("    covered %d of %d (%.3f); contents %s; purses %s to %s" % [covered, n, share, held, lo, hi])
	ok(share > 0.30 and share < 0.367, "§2: the covered lot came %.3f of markets, not about 1 in 3" % share)
	var even := true
	for k in ["scrap", "bundle", "relic"]:
		var s := float(held.get(k, 0)) / maxf(covered, 1)
		even = even and s > 0.28 and s < 0.39
	ok(even, "§2: the contents are not equally likely: %s" % [held])
	ok(bad_place == 0, "§2: %d deals put the lots out of place" % bad_place)
	ok(lo["widow"] == 180 and hi["widow"] == 220, "§2: the Widow's purse ran %d to %d" % [lo["widow"], hi["widow"]])
	ok(lo["brothers"] == 150 and hi["brothers"] == 150, "§2: the Brothers' purse ran %d to %d" % [lo["brothers"], hi["brothers"]])
	ok(lo["scratch"] == 60 and hi["scratch"] == 80, "§2: Old Scratch's purse ran %d to %d" % [lo["scratch"], hi["scratch"]])
	ok(String(EventAuction._deal(EV, 1)["covered"]) != "" and String(EventAuction._deal(EV, 0)["covered"]) == "",
		"§2: the debug door does not deal (or withhold) the covered lot")


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_rules() -> void:
	print("\n§3 — the rivals' rules")
	_new_run()
	_market(0)
	ok(_bids() == [0, 50, 70], "§3: on the consumables the bids are %s — want the Widow 0, the Brothers 50, Scratch all 70" % [_bids()])
	EventAuction.sell(_run, EV, 0)
	ok(_bids() == [0, 50, 0], "§3: on the rune pick the bids are %s — want 0, 50, 0" % [_bids()])
	EventAuction.sell(_run, EV, 0)
	ok(_bids() == [200, 50, 0], "§3: on the relic the bids are %s — want the Widow's whole 200, 50, 0" % [_bids()])
	_market(1)
	ok(_bids() == [0, 50, 70], "§3: on the covered lot the bids are %s — want the Widow 0 (she cannot see a relic), 50, Scratch all 70" % [_bids()])
	# A Widow short of purse, and Brothers who keep bidding 50 after a win.
	_market(0, {"widow": 180, "brothers": 150, "scratch": 60})
	EventAuction.sell(_run, EV, 0)
	ok(EventAuction.purse(_run, EV, "scratch") == 0 and EventAuction.purse(_run, EV, "brothers") == 150,
		"§3: Scratch's 60 beat the Brothers' 50 and paid it")
	EventAuction.sell(_run, EV, 0)
	ok(EventAuction.purse(_run, EV, "brothers") == 100 and _bids() == [180, 50, 0],
		"§3: after the Brothers won the rune pick: purse %d, bids %s" % [EventAuction.purse(_run, EV, "brothers"), _bids()])


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_sale() -> void:
	print("\n§4 — the sale")
	_new_run()
	_market(0)
	# Under the top rival: the rival wins and pays its own bid; the heroes pay nothing.
	var r := EventAuction.sell(_run, EV, 60)
	ok(String(r["winner"]) == "scratch" and int(r["price"]) == 70 and _run.gold == 500,
		"§4: a bid of 60 against Scratch's 70: %s, gold %d" % [r, _run.gold])
	ok(EventAuction.announce(EV, (EventAuction.state(_run, EV)["log"] as Array)[0]) == "A bundle of consumables: Old Scratch wins it for 70 gold.",
		"§4: the announcement reads '%s'" % EventAuction.announce(EV, (EventAuction.state(_run, EV)["log"] as Array)[0]))
	# Over it: the heroes win and pay exactly their bid; the rune pick is owed.
	# feat/party-picks — the rune pick verb queues one pick of runes for the heroes (`Run.party_picks`), not a hero's triple.
	var owed_before: int = (_run.party_picks as Array).size()
	r = EventAuction.sell(_run, EV, 51)
	var owed_after: int = (_run.party_picks as Array).size()
	ok(String(r["winner"]) == "heroes" and int(r["price"]) == 51 and _run.gold == 449,
		"§4: a bid of 51 against the Brothers' 50: %s, gold %d" % [r, _run.gold])
	ok(owed_after == owed_before + 1, "§4: winning the rune pick owed %d picks (was %d)" % [owed_after, owed_before])
	ok(String(r["lines"][0]).begins_with("RUNE: the "), "§4: the rune pick's line reads %s" % [r["lines"]])
	# A tie on the relic goes to the Widow.
	r = EventAuction.sell(_run, EV, 200)
	ok(String(r["winner"]) == "widow" and _run.gold == 449 and EventAuction.done(_run, EV),
		"§4: a tie at 200 went to %s, gold %d" % [r["winner"], _run.gold])
	ok(EventAuction.sell(_run, EV, 10).is_empty(), "§4: a market sold out sold again")
	# The same tie with the Arbiter goes to the heroes, and the relic joins the run.
	_new_run(READERS)
	_market(0)
	EventAuction.sell(_run, EV, 0)
	EventAuction.sell(_run, EV, 0)
	var relics_before: int = (_run.active_relics as Array).size()
	r = EventAuction.sell(_run, EV, 200)
	ok(String(r["winner"]) == "heroes" and _run.gold == 300 and (_run.active_relics as Array).size() == relics_before + 1,
		"§4: with the Arbiter a tie at 200 went to %s, gold %d, relics %d → %d" % [r["winner"], _run.gold, relics_before,
			(_run.active_relics as Array).size()])
	# A bid over the purse is clamped to it; consumables land in the pouch.
	_new_run()
	_market(0)
	_run.gold = 90
	_run.items = {}
	r = EventAuction.sell(_run, EV, 900)
	var got := 0
	for k in _run.items:
		got += int(_run.items[k])
	ok(String(r["winner"]) == "heroes" and int(r["price"]) == 90 and _run.gold == 0 and got == 2,
		"§4: a bid of 900 with 90 gold: %s, gold %d, items %d" % [r, _run.gold, got])
	# Nobody bids: the Brothers stared down on the rune pick, the heroes pass — unsold.
	_market(0)
	EventAuction.sell(_run, EV, 0)
	EventAuction.state(_run, EV)["sits_out"]["brothers"] = 1
	r = EventAuction.sell(_run, EV, 0)
	ok(String(r["winner"]) == "" and EventAuction.announce(EV, r).ends_with("nobody bid, and it goes back under the counter."),
		"§4: a lot nobody bid on: %s" % [r])
	# The covered lot won pays what is under it.
	_market(1)
	EventAuction.state(_run, EV)["covered"] = "scrap"
	_run.gold = 100
	r = EventAuction.sell(_run, EV, 71)
	ok(String(r["winner"]) == "heroes" and _run.gold == 49 and String(r["lines"][0]) == "Under the cloth: scrap worth about 20 gold."
		and String(r["lines"][1]) == "+20 gold", "§4: the covered lot paid %s, gold %d" % [r, _run.gold])


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_readings() -> void:
	print("\n§5 — the readings")
	_new_run(PLAIN)
	_run.party = (_run.party as Array).filter(func(m): return String(m["key"]) != "warrior")
	_market(1)
	for key in ["spy", "stare", "appraise", "ties"]:
		ok(not EventAuction.has_reading(_run, EV, key), "§5: %s is had without its hero or core" % key)
	ok(EventAuction.reading_refusal(_run, EV, "spy") == "Needs a hero wearing the Ambusher core rune."
		and EventAuction.reading_refusal(_run, EV, "stare") == "Needs a Warrior among the heroes.",
		"§5: the refusals read '%s' / '%s'" % [EventAuction.reading_refusal(_run, EV, "spy"), EventAuction.reading_refusal(_run, EV, "stare")])
	ok(EventAuction.spy(_run, EV, "widow") == -1 and not EventAuction.stare(_run, EV, "widow") and EventAuction.appraise(_run, EV).is_empty(),
		"§5: a reading the party lacks still worked")
	_new_run(READERS)
	_market(1)
	EventAuction.state(_run, EV)["covered"] = "relic"
	ok(EventAuction.spy(_run, EV, "widow") == 200, "§5: spying on the Widow did not tell her 200")
	ok(EventAuction.spy(_run, EV, "scratch") == -1, "§5: spy worked twice")
	ok(String(EventAuction.appraise(_run, EV).get("id", "")) == "relic" and EventAuction.appraised(_run, EV),
		"§5: appraising did not tell the relic under the cloth")
	ok(EventAuction.stare(_run, EV, "scratch") and _bids() == [0, 50, 0], "§5: Scratch stared down still bids: %s" % [_bids()])
	ok(not EventAuction.stare(_run, EV, "brothers"), "§5: stare worked twice")
	EventAuction.sell(_run, EV, 0)
	ok(String(EventAuction.state(_run, EV)["log"][0]["winner"]) == "brothers", "§5: the Brothers did not take the lot Scratch sat out")
	ok(_bids() == [0, 50, 0], "§5: the stare lasted past its lot: %s" % [_bids()])
	_market(1)
	EventAuction.sell(_run, EV, 0)
	ok(not EventAuction.can_use(_run, EV, "appraise"), "§5: appraise is open with the covered lot sold")


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_screen() -> void:
	print("\n§6 — the screen")
	_new_run(READERS)
	_run.gold = 300
	_run.debug_summon = true
	_run.event_state = {}
	_run.pending_event = EV
	var dealt: Dictionary = EventAuction.state(_run, EV, 1)
	dealt["purses"]["scratch"] = 70
	dealt["covered"] = "bundle"
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	var s: Node = current_scene
	var shown := Gate.texts(s)
	ok(shown.has("The Ash Widow") and shown.has("The Cinder Brothers") and shown.has("Old Scratch"), "§6: the three crews are not drawn")
	ok(shown.has("Purse at the start: bulging") and shown.has("Purse at the start: light"), "§6: the purse words are not drawn")
	ok(shown.has("Lot 1 of 3: The covered lot"), "§6: the covered lot is not up: %s" % [shown])
	ok(shown.has("Leave the market") and shown.has("Seal the bid") and shown.has("Bid nothing"), "§6: the walk-away or the bid buttons are missing")
	ok(shown.has("Spy on a crew (Ambusher)") and shown.has("Stare a crew down (Warrior)") and shown.has("Appraise the covered lot (Arcanist)"),
		"§6: the readings are not offered")
	var spin: SpinBox = _find_spin(s)
	ok(spin != null and int(spin.max_value) == 300, "§6: the sealed-bid box is missing or not capped at the gold")
	if spin == null:
		return
	spin.value = 75
	ok(Gate.press(s, ["Seal the bid"]) == "Seal the bid", "§6: Seal the bid would not press")
	await Gate.frames(self, 3)
	s = current_scene
	shown = Gate.texts(s)
	ok(_run.gold == 225 and shown.has("Lot 2 of 3: A rune pick"), "§6: the sale did not take 75 and move to lot 2 (gold %d)" % _run.gold)
	ok(shown.has("The covered lot: the heroes win it for 75 gold."), "§6: the winning bid is not announced")
	Gate.press(s, ["Bid nothing"])
	await Gate.frames(self, 3)
	Gate.press(current_scene, ["Bid nothing"])
	await Gate.frames(self, 3)
	shown = Gate.texts(current_scene)
	ok(_run.pending_event == "" and shown.has(String(EventAuction.cfg(EV).get("end_text", ""))) and shown.has("Continue"),
		"§6: the last sale did not end the event: %s" % [shown])
	_run.debug_summon = false


func _find_spin(n: Node) -> SpinBox:
	if n is SpinBox:
		return n
	for c in n.get_children():
		var f := _find_spin(c)
		if f != null:
			return f
	return null


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_save() -> void:
	print("\n§7 — the save")
	_new_run()
	_market(1)
	EventAuction.state(_run, EV)["covered"] = "bundle"
	EventAuction.sell(_run, EV, 0)
	var want := JSON.stringify(EventAuction.state(_run, EV))
	_run.save_run()
	_run.event_state = {}
	_run.pending_event = ""
	ok(bool(_run.load_run()), "§7: the load failed")
	ok(_run.pending_event == EV and JSON.stringify(EventAuction.state(_run, EV)) == want,
		"§7: the market came back as %s — want %s" % [JSON.stringify(_run.event_state.get("auction", {})), want])
	ok(EventAuction.current_lot(_run, EV) == "rune" and EventAuction.purse(_run, EV, "scratch") == 0,
		"§7: the market resumed on %s with Scratch at %d" % [EventAuction.current_lot(_run, EV), EventAuction.purse(_run, EV, "scratch")])


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_bot() -> void:
	print("\n§8 — the bot")
	_new_run()
	_run.sim_run = true
	var gold_before: int = _run.gold
	var fought: bool = RunSim._play_event(_run, EV)
	ok(not fought and _run.gold == gold_before and (_run.event_state as Dictionary).is_empty(),
		"§8: the bot did not leave the market clean (fought %s, gold %d → %d)" % [fought, gold_before, _run.gold])
	_run.sim_run = false


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_the_players_files() -> void:
	print("\n§9 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§9: %s is not as this gate found it" % p)
