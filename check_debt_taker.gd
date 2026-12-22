# THE DEBT-TAKER (feat/event-debt-taker): Event 7 of the event designs — one loan now, a ledger that grows each map step up to
# double, settled at any node in gold, runes, wounds or the Decay, and collected before the run's final boss.
#
# What this gate asserts, section by section (`scripts/debts.gd`'s header is the rules' reference):
#
#   §0  This process writes the harness save, never the player's.
#   §1  THE DATA IS THE DESIGN'S: the four loans (what each gives, its base price), the decline, the interest (+10% of base a
#       step, capped at double), the payment thresholds (two runes or wounds from +50%; Decay 10 at base to 20 at the cap),
#       the settle and reckoning pages, and the event offered once a zone.
#   §2  THE LEDGER: a price step by step to its cap, the doubling at +50% and not before, the Decay's rise, a step taken
#       through `Run.advance` growing every open debt, and two debts keeping their own ledgers.
#   §3  THE LOANS: each loan's own effect lands and a debt opens at its base price; Strength's damage binds every fight and
#       its hero alone; Mercy treats every wound and greys with none to treat; declining opens nothing.
#   §4  PAYING: gold takes the price; a rune (two once doubled) goes from where it was held and a core rune is never offered;
#       a wound (two once doubled) lands on the chosen hero, never on one at the limit; the Decay is always payable; a
#       refused payment moves nothing; settling Strength lifts its damage.
#   §5  THE DRAW: once seen the event is offered again in a later zone and never twice in one.
#   §6  THE RECKONING: due only with a debt open, in the final zone, just before the final boss; the map's arrival arms it.
#   §7  THE SCREEN: the debug door opens the loan; a loan taken; the map's "Settle the debt" button; a debt settled on its
#       page; a rune chosen to pay; the reckoning collecting two debts and ending the event.
#   §8  THE SAVE: the debts come back from the save as they were, at version 21.
#   §9  THE BOT pays every debt at the reckoning.
#   §10 The player's files are as this gate found them.
#
# What it cannot assert: how the ledger reads to a player, and whether the design's figures are right (they are the designer's).
extends SceneTree

const Gate := preload("res://gate_fixture.gd")
const Debts := preload("res://scripts/debts.gd")
const EV := "debt_taker"
const SEATS := ["warrior", "mage", "cleric", "hunter"]
const ENGINES := ["bloodrage", "overburn", "mercy", "pack"]
const SCRATCH_PROFILE := "user://debt_taker_profile.json"
const SCRATCH_RELICS := "user://debt_taker_relics.json"

var _g := Gate.new()
var _run: Node = null
var _player := {}


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	print("check_debt_taker — the Debt-Taker, a loan and its ledger")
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
	_s2_ledger()
	_s3_loans()
	_s4_paying()
	_s5_draw()
	_s6_reckoning()
	await _s7_screen()
	_s8_save()
	_s9_bot()
	_s10_the_players_files()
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


func _new_run() -> void:
	_run.sim_run = false
	_run.new_run(SEATS, [], "standard")
	for i in _run.party.size():
		_run.awaken(i, Runes.engine_rune_id(String(ENGINES[i])))
	_run.specs_chosen = true
	_run.active = true
	_run.gold = 500


# The offer page's choice whose label starts with `prefix`, or the strength page's.
func _choice(prefix: String, step := "") -> Dictionary:
	for c in Events.step_cfg(EV, step).get("choices", []):
		if String(c.get("label", "")).begins_with(prefix):
			return c
	return {}


func _take(choice: Dictionary) -> Array:
	var lines: Array = []
	for fx in choice.get("effects", []):
		lines.append(Events.apply(_run, fx))
	return lines


# A debt opened by its loan's own verb, `steps` steps old.
func _debt(prefix: String, steps := 0, step := "") -> Dictionary:
	_take(_choice(prefix, step))
	var d: Dictionary = _run.debts.back()
	d["steps"] = steps
	return d


func _probe_runes(member: Dictionary, names: Array) -> void:
	for nm in names:
		(member["runes"] as Array).append({"name": nm, "equipped": false})


func _wounds() -> int:
	var n := 0
	for m in _run.party:
		n += _run.wounds_of(m).size()
	return n


# ── §1 ───────────────────────────────────────────────────────────────────────

func _s1_data() -> void:
	print("\n§1 — the data is the design's")
	var cfg := Events.config(EV)
	ok(Events.ids().has(EV) and not Events.is_test(EV), "§1: the Debt-Taker is not an authored event")
	ok(bool(cfg.get("once_per_zone", false)) and not cfg.has("requires"), "§1: the Debt-Taker is not any zone, once a zone")
	var lg: Dictionary = cfg.get("terms", {})
	ok(is_equal_approx(float(lg.get("interest_per_step", 0)), 0.1) and is_equal_approx(float(lg.get("cap", 0)), 2.0)
		and is_equal_approx(float(lg.get("double_at", 0)), 0.5) and int(lg.get("decay_at_base", 0)) == 10
		and int(lg.get("decay_at_cap", 0)) == 20, "§1: the ledger's figures are not the design's: %s" % [lg])
	var want := {"Gold": [180, "gold"], "A rune": [200, "rune_pick"], "Mercy": [200, "treat_wound"]}
	for prefix in want:
		var fx: Dictionary = (_choice(prefix).get("effects", [{}]) as Array)[0]
		var inner: Array = fx.get("effects", [])
		ok(String(fx.get("effect", "")) == "debt" and int(fx.get("price", 0)) == int(want[prefix][0])
			and inner.size() == 1 and String(inner[0].get("effect", "")) == String(want[prefix][1]),
			"§1: the %s loan is not the design's: %s" % [prefix, fx])
	var gold_fx: Dictionary = _choice("Gold")["effects"][0]["effects"][0]
	ok(int(gold_fx.get("amount", 0)) == 150, "§1: the Gold loan does not lend 150")
	var mercy: Dictionary = _choice("Mercy")
	ok(bool(mercy["effects"][0]["effects"][0].get("all", false)) and String(mercy.get("requires", {}).get("wounded", "")) == "party",
		"§1: Mercy does not treat every wound, or does not grey without one")
	ok(String(_choice("Strength").get("next", "")) == "strength", "§1: Strength does not ask which hero")
	var heroes: Array = Events.step_cfg(EV, "strength").get("choices", [])
	var right := heroes.size() == 4
	for i in heroes.size():
		var fx2: Dictionary = heroes[i]["effects"][0]
		var fm: Dictionary = fx2["effects"][0]
		right = right and int(fx2.get("price", 0)) == 150 and String(fm.get("mod", "")) == "hero_damage" \
			and String(fm.get("scope", "")) == "run" and is_equal_approx(float(fm.get("amount", 0)), 0.25) \
			and String(fm.get("target", "")) == "class:" + String(SEATS[i]) and bool(heroes[i].get("hide_unmet", false))
	ok(right, "§1: Strength is not +25% damage on one hero of the player's choice at 150")
	var decline := _choice("Decline")
	ok(not decline.is_empty() and (decline.get("effects", []) as Array).is_empty() and not decline.has("next"),
		"§1: declining does not simply end the event")
	ok(String(Events.step_cfg(EV, "settle").get("ledger", "")) == "settle"
		and String(Events.step_cfg(EV, "reckoning").get("ledger", "")) == "reckoning", "§1: the settle or reckoning page is missing")
	ok(Events.VERBS.has("debt"), "§1: the debt verb is not in the vocabulary")


# ── §2 ───────────────────────────────────────────────────────────────────────

func _s2_ledger() -> void:
	print("\n§2 — the ledger")
	var d := {"uid": 1, "loan": "Strength", "base": 150, "steps": 0}
	var prices: Array = []
	var decays: Array = []
	var twice: Array = []
	for s in 13:
		d["steps"] = s
		prices.append(Debts.price(d))
		decays.append(Debts.decay_cost(d))
		twice.append(Debts.count_owed(d))
	ok(prices == [150, 165, 180, 195, 210, 225, 240, 255, 270, 285, 300, 300, 300], "§2: Strength's prices: %s" % [prices])
	ok(twice == [1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2], "§2: two runes or wounds not from +50%%: %s" % [twice])
	ok(decays == [10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 20, 20], "§2: the Decay's rise: %s" % [decays])
	for base in [180, 200]:
		var e := {"base": base, "steps": 4}
		ok(Debts.price(e) == base + 4 * base / 10 and Debts.cap_price(e) == base * 2 and Debts.count_owed(e) == 1,
			"§2: a %d debt at 4 steps is %d" % [base, Debts.price(e)])
		e["steps"] = 99
		ok(Debts.price(e) == base * 2, "§2: a %d debt is not capped at double" % base)
	_new_run()
	var a := _debt("Gold")
	_run.advance(0)
	var b := _debt("A rune")
	_run.advance(0)
	ok(int(a["steps"]) == 2 and int(b["steps"]) == 1 and Debts.price(a) == 216 and Debts.price(b) == 220,
		"§2: two debts do not keep their own ledgers through Run.advance (%d / %d steps)" % [int(a["steps"]), int(b["steps"])])


# ── §3 ───────────────────────────────────────────────────────────────────────

func _s3_loans() -> void:
	print("\n§3 — the loans")
	_new_run()
	_run.gold = 0
	var lines := _take(_choice("Gold"))
	ok(_run.gold == 150 and _run.debts.size() == 1 and Debts.price(_run.debts[0]) == 180 and String(_run.debts[0]["loan"]) == "Gold",
		"§3: the Gold loan did not lend 150 against 180 (gold %d, debts %s)" % [_run.gold, _run.debts])
	ok(" ".join(PackedStringArray(lines)).contains("DEBT: Gold — 180 now, +18 a step, at most 360"), "§3: the loan's line: %s" % [lines])
	_new_run()
	_take(_choice("The Mage", "strength"))
	var fm: Array = _run.fight_mods
	ok(fm.size() == 1 and String(fm[0].get("tag", "")) == Debts.tag(int(_run.debts[0]["uid"])) and String(fm[0]["scope"]) == "run"
		and String(fm[0]["target"]) == "class:mage", "§3: Strength did not lay a run modifier on the Mage tagged to its debt: %s" % [fm])
	for ty in ["fight", "elite", "boss", "endboss"]:
		_run.encounter = {"type": ty}
		ok(FightMods.for_fight(_run).size() == 1, "§3: Strength does not bind a %s" % ty)
	_run.encounter = {}
	ok(FightMods.heroes_of(_run, String(fm[0]["target"])).size() == 1, "§3: Strength's damage reaches more than its one hero")
	_new_run()
	# feat/party-picks — the rune loan is the heroes' rune cache: one row of four runes on the picks screen.
	var rune_rows := func() -> int: return (_run.party_picks as Array).filter(func(p): return String((p as Dictionary).get("kind", "")) == "rune").size()
	var owed_before: int = rune_rows.call()
	_take(_choice("A rune"))
	ok(int(rune_rows.call()) == owed_before + 1 and Debts.price(_run.debts[0]) == 200, "§3: the rune loan did not owe the heroes a rune cache against 200")
	_new_run()
	ok(Events.failed_reason(_run, _choice("Mercy").get("requires", {})) != "", "§3: Mercy is open with no wound to treat")
	_run.add_wound(_run.party[0], "gash")
	_run.add_wound(_run.party[0], "hand")
	_run.add_wound(_run.party[2], "leg")
	ok(Events.failed_reason(_run, _choice("Mercy").get("requires", {})) == "", "§3: Mercy is closed with wounds to treat")
	_take(_choice("Mercy"))
	ok(_wounds() == 0 and Debts.price(_run.debts[0]) == 200, "§3: Mercy left %d wounds" % _wounds())
	# THE SILT CROWN (feat/event-ossuary) — Mercy goes through the one treatment check, `Run.treat_barred`: while the Crown is
	# held, Mercy greys with the Crown's sentence, and its treatment, applied anyway, treats nothing.
	_new_run()
	_run.add_wound(_run.party[0], "gash")
	_run.add_wound(_run.party[2], "leg")
	_run.active_relics = ["silt_crown"]
	var barred := String(_run.treat_barred())
	ok(barred != "" and Events.failed_reason(_run, _choice("Mercy").get("requires", {})) == barred,
		"§3: Mercy is not greyed by the Silt Crown: '%s'" % Events.failed_reason(_run, _choice("Mercy").get("requires", {})))
	_take(_choice("Mercy"))
	ok(_wounds() == 2, "§3: Mercy treated %d wounds past the Silt Crown" % (2 - _wounds()))
	_new_run()
	_take(_choice("Decline"))
	ok(_run.debts.is_empty() and _run.fight_mods.is_empty(), "§3: declining opened a debt")


# ── §4 ───────────────────────────────────────────────────────────────────────

func _s4_paying() -> void:
	print("\n§4 — paying")
	_new_run()
	var d := _debt("Gold", 2)
	_run.gold = 100
	ok(Debts.refusal(_run, d, "gold") != "" and Debts.pay(_run, int(d["uid"]), "gold").is_empty() and _run.debts.size() == 1
		and _run.gold == 100, "§4: a debt was paid in gold the heroes did not have")
	_run.gold = 300
	ok(not Debts.pay(_run, int(d["uid"]), "gold").is_empty() and _run.gold == 300 - 216 and _run.debts.is_empty(),
		"§4: paying in gold did not take the price (gold %d)" % _run.gold)
	# Runes: one at base, two from +50%; the core rune is never on the list.
	_new_run()
	var core_names: Array = []
	for m in _run.party:
		for e in m.get("engines", []):
			core_names.append(String(e.get("name", "")))
	var listed: Array = Debts.rune_options(_run).map(func(o): return String(o["label"]))
	ok(listed.all(func(l): return not core_names.any(func(c): return c != "" and l.begins_with(c + " ("))),
		"§4: a core rune is offered as payment: %s" % [listed])
	var r := _debt("A rune", 0)
	ok(Debts.refusal(_run, r, "rune") != "", "§4: a rune is asked of a party holding none")
	_probe_runes(_run.party[1], ["Probe A", "Probe B"])
	var opts: Array = Debts.rune_options(_run)
	ok(opts.size() == 2, "§4: the held runes are not offered: %s" % [opts])
	r["steps"] = 5
	ok(Debts.method_label(r, "rune") == "Give two runes" and Debts.pay(_run, int(r["uid"]), "rune", [opts[0]]).is_empty(),
		"§4: one rune paid a debt at +50%")
	ok(not Debts.pay(_run, int(r["uid"]), "rune", [opts[0], opts[1]]).is_empty() and (_run.party[1]["runes"] as Array).is_empty()
		and _run.debts.is_empty(), "§4: two runes did not pay a debt at +50%")
	_new_run()
	_probe_runes(_run.party[0], ["Probe C"])
	(_run.party[0]["runes"] as Array)[0]["equipped"] = true
	var r2 := _debt("Gold", 4)
	var o2: Array = Debts.rune_options(_run)
	ok(o2.size() == 1 and String(o2[0]["label"]).contains("worn"), "§4: a worn rune is not offered")
	ok(not Debts.pay(_run, int(r2["uid"]), "rune", [o2[0]]).is_empty() and (_run.party[0]["runes"] as Array).is_empty(),
		"§4: one rune did not pay a debt under +50%")
	# Wounds: on the chosen hero, never one at the limit; two from +50%.
	_new_run()
	for k in ["gash", "hand", "leg"]:
		_run.add_wound(_run.party[0], k)
	var w := _debt("Gold", 6)
	ok(not Debts.wound_options(_run).has(0) and Debts.wound_options(_run).size() == 3, "§4: a hero at the limit can be chosen")
	ok(Debts.pay(_run, int(w["uid"]), "wound", [0, 1]).is_empty() and _run.debts.size() == 1, "§4: a wound landed on a hero at the limit")
	ok(not Debts.pay(_run, int(w["uid"]), "wound", [2, 2]).is_empty() and _run.wounds_of(_run.party[2]).size() == 2
		and _run.debts.is_empty(), "§4: two wounds did not land on the chosen hero at +50%")
	_new_run()
	for m in _run.party:
		for k in ["gash", "hand", "leg"]:
			_run.add_wound(m, k)
	var full := _debt("Gold", 0)
	ok(Debts.refusal(_run, full, "wound") != "", "§4: a wound is asked of a party with no room")
	# The Decay, always.
	_run.gold = 0
	var dec_before: int = _run.decay
	ok(Debts.refusal(_run, full, "decay") == "" and not Debts.pay(_run, int(full["uid"]), "decay").is_empty()
		and _run.decay == mini(dec_before + 10, int(_run.DECAY_MAX)), "§4: the Decay did not pay +10 at base")
	# Settling Strength lifts its damage.
	_new_run()
	_take(_choice("The Warrior", "strength"))
	var s: Dictionary = _run.debts[0]
	ok(_run.fight_mods.size() == 1, "§4: Strength laid no modifier")
	var said := Debts.pay(_run, int(s["uid"]), "decay")
	ok(_run.fight_mods.is_empty() and " ".join(PackedStringArray(said)).contains("taken back"),
		"§4: settling Strength did not lift its damage: %s" % [_run.fight_mods])


# ── §5 ───────────────────────────────────────────────────────────────────────

func _s5_draw() -> void:
	print("\n§5 — the draw")
	_new_run()
	_run.zone_idx = 0
	ok(Events._eligible(_run, [EV]).has(EV), "§5: the Debt-Taker is not offered once seen in another zone")
	_run.run_flags[Events.zone_seen_flag(_run, EV)] = true
	ok(not Events._eligible(_run, []).has(EV), "§5: the Debt-Taker is offered twice in one zone")
	_run.zone_idx = 1
	ok(Events._eligible(_run, [EV]).has(EV), "§5: the Debt-Taker is not offered in the next zone")
	# The draw books the zone it was drawn in.
	_new_run()
	var booked := false
	for _i in 400:
		if Events.pick(_run) == EV:
			booked = Events.run_flag(_run, Events.zone_seen_flag(_run, EV))
			break
	ok(booked, "§5: a drawn Debt-Taker is not booked against its zone")
	var again := 0
	for _i in 400:
		if Events.pick(_run) == EV:
			again += 1
	ok(again == 0, "§5: the Debt-Taker was drawn %d more times in the same zone" % again)


# ── §6 ───────────────────────────────────────────────────────────────────────

func _s6_reckoning() -> void:
	print("\n§6 — the reckoning")
	_new_run()
	_debt("Gold")
	_run.zone_idx = 0
	_run.slot_idx = int(_run.END_BOSS_SLOT) - 1
	ok(not Debts.reckoning_due(_run), "§6: the reckoning is due before the final zone")
	_run.zone_idx = int(_run.SLOT_COUNT) - 1
	_run.slot_idx = int(_run.END_BOSS_SLOT) - 2
	ok(not Debts.reckoning_due(_run), "§6: the reckoning is due before the final zone's boss is behind the party")
	_run.slot_idx = int(_run.END_BOSS_SLOT) - 1
	ok(Debts.reckoning_due(_run), "§6: the reckoning is not due just before the final boss")
	_run.encounter = {}
	_run.pending_event = ""
	ok(bool(_run.arm_due_event()) and _run.pending_event == EV and String(_run.event_state.get("step", "")) == "reckoning",
		"§6: the map's arrival did not arm the reckoning")
	_run.pending_event = ""
	_run.event_state = {}
	_run.debts.clear()
	ok(not Debts.reckoning_due(_run) and not bool(_run.arm_due_event()), "§6: the reckoning is due with no debt open")


# ── §7 ───────────────────────────────────────────────────────────────────────

func _s7_screen() -> void:
	print("\n§7 — the screen")
	_new_run()
	_run.gold = 0
	_run.debug_summon = true
	_run.event_state = {}
	_run.pending_event = EV
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	var shown := Gate.texts(current_scene)
	ok(shown.has("The Debt-Taker") and shown.any(func(t): return String(t).begins_with("Strength:"))
		and shown.any(func(t): return String(t).begins_with("Mercy:")) and shown.has("Decline"), "§7: the loans are not drawn: %s" % [shown])
	ok(not shown.has("No debt is open.") and not shown.has("Continue"), "§7: the loan page draws a ledger: %s" % [shown])
	ok(Gate.press(current_scene, ["Gold:"]).begins_with("Gold:"), "§7: the Gold loan would not press")
	await Gate.frames(self, 3)
	ok(_run.gold == 150 and _run.debts.size() == 1 and _run.pending_event == "" and Gate.texts(current_scene).has("Continue"),
		"§7: the Gold loan was not taken on the screen")
	_run.debug_summon = false
	_probe_runes(_run.party[3], ["Probe D"])
	# The map's button, and the settle page.
	_run.slot_idx = 0
	_run.map_reentry = true
	change_scene_to_file("res://scenes/map.tscn")
	await Gate.frames(self, 4)
	ok(Gate.texts(current_scene).has("Settle the debt: Gold (180 owed)"), "§7: the map offers no Settle the debt")
	ok(Gate.press(current_scene, ["Settle the debt"]) != "", "§7: Settle the debt would not press")
	await Gate.frames(self, 4)
	shown = Gate.texts(current_scene)
	ok(_run.pending_event == EV and shown.has("Pay 180 gold") and shown.has("Pay in Decay (+10)") and shown.has("Not now"),
		"§7: the settle page does not show the debt's ways to pay: %s" % [shown])
	var pay_btn := _button(current_scene, "Pay 180 gold")
	ok(pay_btn != null and pay_btn.disabled, "§7: paying 180 gold is open with 150 held")
	Gate.press(current_scene, ["Give a rune"])
	await Gate.frames(self, 3)
	ok(Gate.texts(current_scene).has("Choose the rune to give up:"), "§7: a rune payment does not ask which")
	ok(Gate.press(current_scene, ["Probe D"]) != "", "§7: the held rune is not offered")
	await Gate.frames(self, 3)
	shown = Gate.texts(current_scene)
	ok(_run.debts.is_empty() and _run.pending_event == "" and shown.has("The figure strikes a line through the debt.")
		and (_run.party[3]["runes"] as Array).is_empty(), "§7: the rune did not settle the debt: %s" % [shown])
	# The reckoning, two debts, each paid in Decay.
	_new_run()
	_debt("Gold", 3)
	_debt("A rune", 8)
	_run.gold = 0
	Debts.open_reckoning(_run)
	change_scene_to_file("res://scenes/event.tscn")
	await Gate.frames(self, 4)
	shown = Gate.texts(current_scene)
	ok(shown.has("Pay in Decay (+13)") and shown.has("Pay in Decay (+18)") and shown.has("Give two runes"),
		"§7: the reckoning does not list both debts at their prices: %s" % [shown])
	Gate.press(current_scene, ["Pay in Decay"])
	await Gate.frames(self, 3)
	ok(_run.debts.size() == 1 and _run.pending_event == EV, "§7: the first payment ended the reckoning early")
	Gate.press(current_scene, ["Pay in Decay"])
	await Gate.frames(self, 3)
	ok(_run.debts.is_empty() and _run.pending_event == "" and Gate.texts(current_scene).has("The figure closes its ledger for good and is gone."),
		"§7: the reckoning did not end with every debt paid")


func _button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text:
		return n
	for c in n.get_children():
		var f := _button(c, text)
		if f != null:
			return f
	return null


# ── §8 ───────────────────────────────────────────────────────────────────────

func _s8_save() -> void:
	print("\n§8 — the save")
	ok(int(_run.SAVE_VERSION) >= 21, "§8: the save version is %d, below 21 (the debts ride v21 on)" % int(_run.SAVE_VERSION))
	_new_run()
	_take(_choice("The Cleric", "strength"))
	_debt("Gold", 4)
	var want := JSON.stringify(_run.debts)
	var seq: int = _run.debt_seq
	_run.save_run()
	_run.debts = []
	_run.debt_seq = 0
	ok(bool(_run.load_run()), "§8: the load failed")
	ok(JSON.stringify(_run.debts) == want and _run.debt_seq == seq and _run.fight_mods.size() == 1,
		"§8: the debts came back as %s — want %s" % [JSON.stringify(_run.debts), want])


# ── §9 ───────────────────────────────────────────────────────────────────────

func _s9_bot() -> void:
	print("\n§9 — the bot")
	_new_run()
	_run.sim_run = true
	_debt("Gold", 0)
	_debt("A rune", 10)
	_run.gold = 200
	Debts.open_reckoning(_run)
	var fought: bool = RunSim._play_event(_run, EV)
	ok(not fought and _run.debts.is_empty() and _run.gold == 20, "§9: the bot did not pay every debt (gold %d, debts %d)" % [
		_run.gold, _run.debts.size()])
	_run.sim_run = false


# ── §10 ──────────────────────────────────────────────────────────────────────

func _s10_the_players_files() -> void:
	print("\n§10 — the player's files")
	_remove(SCRATCH_PROFILE)
	_remove(SCRATCH_RELICS)
	for p in _player:
		var was: Array = _player[p]
		var had := FileAccess.file_exists(p)
		ok(had == bool(was[0]) and (not had or FileAccess.get_file_as_bytes(p) == was[1]),
			"§10: %s is not as this gate found it" % p)
