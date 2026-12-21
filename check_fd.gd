# BATCH FD — THE CACHE RE-ASKS, BREAK IS SECONDARY-ONLY, AND THE SHARED RUIN
# IS RENAMED.
#
#   §1  EVERY OFFER SITE, ENUMERATED AND DRIVEN — the roll doors were never the
#       hole; the RESOLUTION door was, and it is one door now
#   §2  NO CARD CARRIES BREAK AS ITS PRIMARY, and what that does to the two
#       conditions, derived rather than asserted from a stored number
#   §3  THE SHARED RUIN'S NAME, and the BR §1 sweep on the shortened form
#
# **WHY THIS BATCH EARNS A GATE, AND §1 IS THE WHOLE ARGUMENT.** The designer
# reported retired runes still being offered. `check_et` §2 drives five doors
# on twelve specs and reads clean — and both reports were true at once, because
# **`roll_rune_candidates` does not roll at the offer.** It rolls at the DROP,
# stores its triple on the member, and the triple rides the save until the
# player answers it. Between those two moments a rune can be retired and a rune
# can be bought, and nothing re-asked. `Runes.is_retired` had ZERO callers in
# the game.
#
#   §1 IS DRIVEN THROUGH THE REAL SCREEN, not through a re-implementation of
#     it. A gate that inlines the pick's body proves its own copy correct
#     and says nothing about the one the player presses — so the map screen is
#     instantiated, a poisoned triple is queued, the hero's draft screen is OPENED
#     (the rune cache's since IB §2) and its rendered button labels are read, and
#     the pick is taken through the screen's own rune button and Confirm. BATCH LJ —
#     the screen is the one picks screen: the cache is the hero's row, its runes
#     tiles found by binding and read by the name each shows; the Confirm is Done.
#   §2 DECAYS SILENTLY IN ONE DIRECTION ONLY. Nothing gates on BREAK today, so
#     the demotion is free today; the day a rune is authored against a BREAK
#     threshold it can never be met, and the assertion that says so is here.
#   §3 IS ONE STRING and is asserted with its collision sweep beside it,
#     because BR §1's rule is that a name is swept against the whole roster.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_fd.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	seed(20260906)
	print("BATCH FD — THE CACHE RE-ASKS, BREAK IS SECONDARY-ONLY, THE SHARED RUIN IS RENAMED")
	_s1_the_offer_sites()
	await _s1e_the_live_screen()
	_s1f_the_merchant_sells_no_draft()
	_s2_break_is_secondary_only()
	_s3_the_rename()
	_g.report(self)


# BATCH GV — A LINEAGE HERO HOLDS HIS ENGINE RUNE, EQUIPPED (GK's rule for a
# hand-built seat). Since GV a rune that reads an engine is offered only while it
# is equipped, so a member built without one is offered no row at all, and §1c's
# triples — Keen Focus and Heavy Bolts, both Lethal Aim's — were answered with
# a rune the gate rightly sat out rather than the repair this gate is about.
func _member(class_key: String, spec: String) -> Dictionary:
	return {"key": class_key, "spec": spec, "runes": [], "abilities": [],
		"earned_abilities": [], "bm_abilities": [],
		"engines": Runes.engine_pouch_for_spec(spec)}


# ── §1 — EVERY OFFER SITE, ENUMERATED AND DRIVEN ────────────────────────────
#
# **THE POPULATION IS DERIVED FROM THE WRITE, NOT FROM A LIST.** A rune reaches
# the party exactly where something rolls one and puts it down — onto a hero, or
# since HK into the bag (`Run.hold_rune`, `Run.bag_rune`) — and there are five
# such sites in the shipped game. Each is pinned by the CALL it makes, so a sixth
# site — or one of these re-pointed at a pool of its own — has to move a line here.
#
#   THE PEDDLER            `shop_screen._roll_offers` → `Run.peddler_rune`
#   THE ELITE CACHE        `battle.gd` victory → `Run.roll_rune_candidates`
#   THE BARGAIN (a rung)   `run_state._resolve_bargain` → the same
#   THE EVENT VERB         `events.gd` → `Run.grant_rune`
#   THE DROP (HK §1)       `battle.gd` victory, a normal fight → `Run.drop_after_fight`
#
# **BATCH HK — THE PEDDLER'S PIN MOVED WITH HIS CALL, AND THE DROP IS THE FIFTH.**
# He passes what is already on his counter (`on_counter`), so a crest rune that
# rolls for every hero is offered to one; the table is a list of pairs because
# `battle.gd` now holds two of the sites.
# **BATCH HL §1b — AND AGAIN: HE SELLS NO CORE RUNE.** His call is
# `Run.peddler_rune`, which is `generate_rune` with every core rune's name added
# to the same `on_counter` exclusion, so the roll is the door it always was and
# the Peddler is the one site that withholds the engine runes the others carry.
#
# The spec-choice screen offers NO rune (AN deleted the opening pick), boss
# trophies award ABILITIES, and no relic grants one — all three asserted below
# as absences, because "this site is fine" and "this site does not exist" are
# different claims and only the second one stays true on its own.
const OFFER_SITES := [
	["scripts/shop_screen.gd", "Run.peddler_rune(member, on_counter)"],
	# feat/party-picks — the elite's cache and the bargain's rune are caches for the heroes now (`roll_party_runes`).
	["scripts/battle.gd", "Run.award_party_runes(\"elite\")"],
	["scripts/run_state.gd", "award_party_runes(\"bargain\")"],
	["scripts/events.gd", "run.grant_rune(taker)"],
	["scripts/battle.gd", "Run.drop_after_fight()"],
]

# The files that must grant NO rune. `spec_choice_screen.gd` is the one that
# used to and no longer does.
const NO_RUNE_GRANT := ["scripts/spec_choice_screen.gd", "scripts/relics.gd",
	"scripts/blacksmith_screen.gd", "scripts/offer_screen.gd",
	"scripts/party_screen.gd"]

# What a file that grants a rune writes or calls (§1a). The last five are HO's: the
# three put-down doors, and an append to the bag's list or the crest's.
const NO_GRANT_NEEDLES := ["[\"runes\"] =", "generate_rune", "grant_rune",
	"hold_rune(", "bag_rune(", "buy_rune(", "rune_bag.append(", "party_runes.append("]

const TRIALS := 400
# BATCH HB — the rows AUTHORED into `["OFFENSE", "BREAK"]` since FD, which did
# not move and so are not FD's 53 (§2). Pinned at its size, and each name is
# asserted to read the shape, so a stale or a vacuous entry reds.
const AUTHORED_SINCE_FD := ["Summon Companion", "Read the Tell"]  # JQ: Read the Tell, authored into the shape


func _s1_the_offer_sites() -> void:
	print("\n§1 — every offer site, enumerated and driven")
	var run: Node = root.get_node("/root/Run")
	var had_sim: bool = run.sim_run
	run.sim_run = false
	run.new_run(["warrior", "mage", "cleric", "hunter"], [], "standard")

	# ── (a) THE POPULATION ──────────────────────────────────────────────────
	var missing: Array = []
	for site in OFFER_SITES:
		var path := String(site[0])
		var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + path))
		if not src.contains(String(site[1])):
			missing.append("%s: %s" % [path, site[1]])
	ok(missing.is_empty(),
		"§1a: an offer site stopped calling the door it is pinned on — %s" % [missing])
	# **BATCH HO §1 — THE FINGERPRINT NAMES EVERY PLACE A RUNE IS PUT DOWN.** It read a
	# hero's list and two roll doors; since HK a rune can be handed to the bag, and
	# since HO one exists that is worn in the crest, and a file doing either matched
	# none of the three. The doors and the two lists' writes are needles now.
	var granting: Array = []
	for path2 in NO_RUNE_GRANT:
		var src2 := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + path2))
		for needle in NO_GRANT_NEEDLES:
			if src2.contains(String(needle)):
				granting.append("%s (%s)" % [path2, needle])
	ok(granting.is_empty(),
		"§1a: a file that must grant no rune now grants one — %s" % [granting])
	# ...and the needles are live: the file that DOES put runes down holds the doors.
	var rs_src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/run_state.gd"))
	var dead: Array = NO_GRANT_NEEDLES.filter(func(n): return not rs_src.contains(String(n)))
	ok(dead.is_empty(),
		"§1a: `run_state.gd` itself holds no %s — a needle that matches nothing there guards nothing here" % [dead])

	# ── (b) EVERY ROLL DOOR, DRIVEN, ON THE DESIGNER'S OWN FOUR SPECS AND ON
	#        ALL TWELVE. This is ET §2's property and it was never the hole —
	#        it is re-driven because a gate that only tests the repair cannot
	#        tell a fixed leak from a leak that moved.
	var leaked: Array = []
	var drawn := 0
	var live_seen := {}
	for ckey in Classes.SPEC_IDS:
		for spec in Classes.SPEC_IDS[ckey]:
			var m := _member(String(ckey), String(spec))
			# **THIRTY DRAWS A SPEC, NOT ONE, AND THE REASON IS THE FLOOR
			# BELOW.** Eight of the twelve specs have no live rune at all, and
			# the four that do draw against six template markers as well — so
			# one draw a spec reached TWO distinct live runes and twelve reached
			# ten, and the floor read as a broken walk when it was a thin
			# sample. Thirty is chosen off the arithmetic rather than by
			# raising it until it passed: eleven entries in the richest pool,
			# so 30 draws leave a (10/11)^30 = 5.7% chance of missing any one.
			for _d in 30:
				var one: Dictionary = run.generate_rune(m)
				drawn += 1
				if Runes.is_retired(String(one.get("id", ""))):
					leaked.append("%s/shop -> %s" % [spec, one.get("id", "")])
				elif not String(one.get("id", "")).begins_with("tpl_"):
					live_seen[String(one["id"])] = true
			var granted: Dictionary = run.grant_rune(_member(String(ckey), String(spec)))
			drawn += 1
			if Runes.is_retired(String(granted.get("id", ""))):
				leaked.append("%s/grant -> %s" % [spec, granted.get("id", "")])
			for _t in 8:
				var trip: Array = run.roll_rune_candidates(_member(String(ckey), String(spec)))
				drawn += 1
				for c in trip:
					if Runes.is_retired(String((c as Dictionary).get("id", ""))):
						leaked.append("%s/cache -> %s" % [spec, c.get("id", "")])
	# **BATCH HK §1 — AND THE FIFTH DOOR, THE DROP**, driven on the party §1 opened
	# with: it draws from what every hero could be offered, through the same
	# `eligible_ids`, so a retirement holds at it as at the other four.
	# feat/party-picks — AND THE CACHE FOR THE HEROES, driven on the party §1 opened with: it draws through the same
	# `eligible_ids` (`Run.party_rune_ids`), so a retirement holds at it as at the other doors.
	for _pp in 40:
		for pe in run.roll_party_runes():
			drawn += 1
			var pr: Dictionary = (pe as Dictionary).get("rune", {})
			if Runes.is_retired(String(pr.get("id", ""))):
				leaked.append("party cache -> %s" % pr.get("id", ""))
	var drops := 0
	for _dd in 60:
		var dr: Dictionary = run.roll_fight_drop()
		drawn += 1
		if dr.is_empty():
			continue
		drops += 1
		if Runes.is_retired(String(dr.get("id", ""))):
			leaked.append("drop -> %s" % dr.get("id", ""))
	ok(drops > 30, "§1b: the drop door rolled %d runes in 60 draws — it was not asked" % drops)
	ok(drawn > 100, "§1b: only %d draws were taken — the drive read nothing" % drawn)
	ok(leaked.is_empty(), "§1b: a RETIRED entry reached a rolled offer — %s" % [leaked])
	# **THE FLOOR IS ON THE LIVE HALF BECAUSE THE RETIRED HALF IS UNREACHABLE BY
	# CONSTRUCTION** (ET §1's own reasoning): "nothing retired came out" is
	# exactly what a walk that read nothing would print, so the live count is
	# the only thing that can prove the drive ran. A FLOOR rather than an
	# equality — which specs get authored next is content.
	ok(live_seen.size() >= 15,
		"§1b: the shop drive reached %d distinct LIVE runes — it lost its population"
			% live_seen.size())
	print("    %d draws through four roll doors; 0 retired, %d live runes reached"
		% [drawn, live_seen.size()])

	# ── (c) `Run.rune_choice` — THE RESOLUTION DOOR, WHICH IS WHERE THE HOLE
	#        WAS. Four properties, each armed on a triple that carries the
	#        fault: a retired entry, a rune the hero wears, a duplicate inside
	#        the triple, and a triple with nothing wrong with it.
	var poisoned := _member("hunter", "sharpshooter")
	poisoned["rune_candidates"] = [[Runes.build("keen_focus"),
		Runes.build("deep_sight"), Runes.build("narrow_gap")]]
	poisoned["rune_picks_owed"] = 1
	var fixed: Array = run.rune_choice(poisoned)
	var still: Array = []
	for c in fixed:
		if Runes.is_retired(String((c as Dictionary).get("id", ""))):
			still.append(c["name"])
	ok(still.is_empty(),
		"§1c: a queued triple still offers a RETIRED rune after the re-ask — %s" % [still])
	ok(fixed.size() == 3,
		"§1c: the repaired triple is %d long — the top-up did not refill it" % fixed.size())
	# **AND THE REPAIR IS WRITTEN BACK.** A repair that is recomputed on every
	# open is a REROLL, which is the thing BATCH X ruled against; a repair that
	# is not stored means the screen and the handler can disagree about which
	# rune index 1 is.
	var head: Array = (poisoned["rune_candidates"] as Array)[0]
	ok(str(head.map(func(r): return r["name"]))
			== str(fixed.map(func(r): return r["name"])),
		"§1c: the repair was not written back onto the member")

	var worn := _member("hunter", "sharpshooter")
	worn["runes"] = [Runes.build("heavy_bolts")]
	worn["rune_candidates"] = [[Runes.build("heavy_bolts"),
		Runes.build("keen_focus"), Runes.build("keen_focus")]]
	worn["rune_picks_owed"] = 1
	var fixed2: Array = run.rune_choice(worn)
	var names := {}
	var bad: Array = []
	for c in fixed2:
		var nm := String((c as Dictionary)["name"])
		if nm == "Heavy Bolts" or names.has(nm):
			bad.append(nm)
		names[nm] = true
	ok(bad.is_empty(),
		"§1c: the re-ask left a rune the hero WEARS, or a repeat, in the triple — %s" % [bad])
	ok(fixed2.size() == 3, "§1c: ...and refilled it to three (%d)" % fixed2.size())
	# IDEMPOTENT — the render calls it and then the handler calls it, and the
	# second call must not move the array the buttons were built from.
	var again: Array = run.rune_choice(worn)
	ok(str(again.map(func(r): return r["name"]))
			== str(fixed2.map(func(r): return r["name"])),
		"§1c: a second call moved the triple — the buttons and the handler can disagree")
	# A CLEAN TRIPLE IS RETURNED UNTOUCHED. Without this the section passes on a
	# function that simply rerolls, which would satisfy every arm above and
	# break the rule the cache is built on.
	var clean_m := _member("hunter", "sharpshooter")
	var rolled: Array = run.roll_rune_candidates(clean_m)
	clean_m["rune_candidates"] = [rolled]
	clean_m["rune_picks_owed"] = 1
	var same: Array = run.rune_choice(clean_m)
	ok(str(same.map(func(r): return r["name"]))
			== str(rolled.map(func(r): return r["name"])),
		"§1c: a triple with nothing wrong with it was rerolled — that is not the repair")
	ok((run.rune_choice(_member("hunter", "sharpshooter")) as Array).is_empty(),
		"§1c: a member with no queue must get an empty choice, not a fresh roll")

	# ── (d) THE MEASUREMENT THE REPAIR IS FOR, RE-DRIVEN. Two caches queued
	#        before either is answered roll against the same pouch; the raw
	#        collision rate is the finding and the post-repair rate is the fix.
	var raw := 0
	var after := 0
	var crest_first := 0
	var bag0: Array = run.rune_bag.duplicate()
	var crest0: Array = run.party_runes.duplicate()
	var wait0: Array = run.pending_rune_drops.duplicate()
	for _t2 in TRIALS:
		var mm := _member("hunter", "sharpshooter")
		var t1: Array = run.roll_rune_candidates(mm)
		var t2: Array = run.roll_rune_candidates(mm)
		var n1 := {}
		for c in t1:
			n1[String(c["name"])] = true
		for c in t2:
			if n1.has(String(c["name"])):
				raw += 1
				break
		mm["rune_candidates"] = [t1, t2]
		mm["rune_picks_owed"] = 2
		var a: Array = run.rune_choice(mm)
		# **BATCH HO §1 — THE FIRST PICK IS PUT DOWN AS THE MAP PUTS IT DOWN.** It was
		# written straight onto the hero's list, so a crest rune (two of his pool,
		# every hero's) was hand-landed where no run can put one and the exclusion
		# proved was the pouch's. `map_screen._take_rune_pick` asks for every kind but a
		# core rune and hands it to `Run.hold_rune`: a class rune is worn, a crest
		# rune fills the crest, a core rune waits in the bag — and the second offer
		# must leave out all three.
		var first: Dictionary = a[0]
		first["equipped"] = String(first.get("engine", "")) == ""
		run.hold_rune(mm, first)
		if Runes.is_party_rune(first):
			crest_first += 1
		(mm["rune_candidates"] as Array).pop_front()
		var b: Array = run.rune_choice(mm)
		for c2 in b:
			if String((c2 as Dictionary)["name"]) == String(a[0]["name"]):
				after += 1
				break
		# What the pick left in the bag or the crest goes with the trial, so every
		# trial rolls against the same party.
		run.rune_bag = bag0.duplicate()
		run.party_runes = crest0.duplicate()
		run.pending_rune_drops = wait0.duplicate()
	# BATCH HW §1c — RE-POINTED, THE COUNT UNMOVED. Since HO this arm asked that a crest rune be among
	# the first picks, so the crest's route was driven; HW ruled that a hero's own cache holds none (a
	# class rune draft is not a roll), so it now holds that count at zero — over a pool whose live crest
	# runes every other roll still deals. The repair it guards is unchanged: the second offer leaves out
	# whatever the first pick put down, class or core.
	ok(crest_first == 0,
		"§1d: %d first picks of %d were a crest rune — a hero's own cache holds none since HW §1c" % [crest_first, TRIALS])
	ok(raw > TRIALS / 4,
		"§1d: only %d of %d raw triple pairs collided — the arm is not armed" % [raw, TRIALS])
	ok(after == 0,
		"§1d: the second pick still offered the first pick's rune %d times of %d"
			% [after, TRIALS])
	print("    two queued caches, %d trials: raw collisions %d, after the re-ask %d (%d first picks a crest rune)"
		% [TRIALS, raw, after, crest_first])
	run.sim_run = had_sim


# ── §1e — THE LIVE SCREEN ───────────────────────────────────────────────────
#
# **THE ONLY ARM THAT COVERS WHAT THE PLAYER PRESSES.** Everything above drives
# `Run.rune_choice`; this drives `map_screen`, which is where the defect was
# reported. The overlay's own buttons are read for their labels — a repair that
# fixed the handler and not the render would show a retired rune and hand over
# a different one, which is worse than the fault it replaces. BATCH LJ — the
# cache is a row of the one picks screen: its tiles are found by their binding
# (`_stage_draft_rune(idx, name)`) and read by the name each one shows.
func _s1e_the_live_screen() -> void:
	print("\n§1e — the pick overlay, driven on the real map screen")
	var run: Node = root.get_node("/root/Run")
	run.sim_run = true            # never touch the player's save
	run.new_run()
	for i in run.party.size():
		run.party[i]["spec"] = ["berserker", "cryomancer", "inquisitor",
			"beastmaster"][i]
	run.specs_chosen = true
	# `sim_run` is what skips the orientation card (`_maybe_show_framing`
	# refuses under it), so this gate sets NO Profile flag — `gate_fixture`'s
	# header is explicit that a gate writing `user://profile.json` is the
	# opposite of what `check_ct` promises.
	# The Sharpshooter is the spec with live runes to collide with; the hunter
	# slot is index 3.
	run.party[3]["spec"] = "sharpshooter"
	var member: Dictionary = run.party[3]
	# BATCH GV — with his engine rune equipped, as `_member` seats it above.
	member["engines"] = Runes.engine_pouch_for_spec("sharpshooter")
	member["runes"] = [Runes.build("heavy_bolts")]
	member["rune_candidates"] = [[Runes.build("heavy_bolts"),
		Runes.build("deep_sight"), Runes.build("keen_focus")]]
	member["rune_picks_owed"] = 1

	var screen: Node = load("res://scenes/map.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	await process_frame
	# BATCH ID §1 — the card's CHOOSE door is the hero's own screen (`_open_hero_draft`); the pick
	# overlay that routed a cache there until ID is retired.
	screen.call("_open_hero_draft", 3)
	await process_frame
	var labels: Array = []
	_button_labels(screen, labels)
	# **BATCH HE §4 — A RUNE'S BUTTON IS ITS NAME AND NOTHING ELSE.** This read the
	# pick buttons off their `"  [<band>]"` suffix, and the band is gone from every
	# surface (ruled), so it found none and read the overlay as empty. A button is
	# found by being ANY rune's name — never by the triple, which the overlay's own
	# re-ask has already repaired by now, so a locator built off it could not see
	# the worn or retired rune the two arms below exist to catch.
	var rune_names: Array = []
	for rid in Runes.ids():
		rune_names.append(Runes.display_name(Runes.config(String(rid))))
	# **BATCH HO §1 — A CREST RUNE'S BUTTON SAYS WHOSE IT IS** (`<name>  (for the
	# crest)`), so a label is a rune's when the words before that suffix are a rune's
	# name. The exact match read a crest candidate as no button at all, and the two
	# absence arms below could not have seen one; the count arm holds the locator to
	# every button the overlay was handed.
	# **BATCH LJ §1 — THE ROW's TILES, FOUND BY WHAT THEY DO, READ BY WHAT THE PLAYER SEES.** The cache is a row of the
	# one picks screen now: each rune is a tile, a button bound `_stage_draft_rune(idx, name)`, whose own text is drawn
	# clear and whose visible name is a label on it (the tile's `tile_name`). So the locator is every tile of THIS hero's
	# row by its binding — whatever it shows, so a worn or retired rune's tile is still found — and what it reads is
	# the visible name, held to being a rune's (the count arm) and to the name the tile hands the handler (a render that
	# showed one rune and handed over another is the fault this arm was written for). `labels` above is the screen's
	# whole button text, its count printed beside the read.
	var offered: Array = []
	var shown_vs_bound: Array = []
	var tiles: Array = Gate.hero_buttons(Gate.hero_draft(screen), "_stage_draft_rune", 3)
	for t in tiles:
		var seen := ""
		if (t as Button).has_meta("tile_name") and (t as Button).get_meta("tile_name") is Label:
			seen = String(((t as Button).get_meta("tile_name") as Label).text).trim_prefix("▸ ")
		var s := seen.get_slice("  (for ", 0)
		if rune_names.has(s):
			offered.append(s)
		var bound := String(Gate.bound_args(t, "_stage_draft_rune")[1])
		if s != bound:
			shown_vs_bound.append([s, bound])
	ok(not offered.is_empty(),
		"§1e: the hero's screen drew NO rune buttons — the drive read nothing")
	ok(shown_vs_bound.is_empty() and not tiles.is_empty(),
		"§1e: a rune tile shows one name and hands the handler another (shown, bound): %s" % [shown_vs_bound])
	var handed: Array = (run.rune_choice(member) as Array).map(func(r): return String(r["name"]))
	ok(offered.size() == handed.size(),
		"§1e: the screen was handed %s and the drive read %s — a button the locator cannot read" % [handed, offered])
	ok(not offered.has("Heavy Bolts"),
		"§1e: the screen OFFERED a rune the hero is wearing — %s" % [offered])
	ok(not offered.has("Rune of the Deep Sight"),
		"§1e: the screen OFFERED a retired rune — %s" % [offered])
	print("    the screen drew: %s (%d tiles bound `_stage_draft_rune` for the Hunter, %d buttons on the screen)" % [
		offered, tiles.size(), labels.size()])

	# AND THE PICK ITSELF, THROUGH THE REAL SCREEN. BATCH IB §2 — the rune cache is the
	# hero's own draft screen: the rune is its button there, found by its binding
	# (`_stage_draft_rune`), and the pick is the screen's Confirm (`_confirm_hero_draft`),
	# which takes the rune through `_take_rune_pick` — the handler `_pick_rune` was. BATCH LJ §1 —
	# the Confirm is the one picks screen's Done, and the tile pressed is the Hunter's own (`hero_buttons`).
	var rb: Array = Gate.hero_buttons(Gate.hero_draft(screen), "_stage_draft_rune", 3)
	ok(not rb.is_empty(), "§1e: the hero's draft screen drew no rune button to press")
	if not rb.is_empty():
		(rb[0] as Button).emit_signal("pressed")
		await process_frame
	var conf: Array = Gate.bound_buttons(Gate.hero_draft(screen), "_confirm_hero_draft")
	ok(not conf.is_empty(), "§1e: the rune was chosen and the hero's screen would not confirm")
	if not conf.is_empty():
		(conf[0] as Button).emit_signal("pressed")
	await process_frame
	var pouch: Array = []
	for r in member.get("runes", []):
		pouch.append(String(r["name"]))
	ok(pouch.size() == 2, "§1e: the pick did not land (pouch %s)" % [pouch])
	ok(pouch[0] != pouch[1],
		"§1e: the pick put a SECOND copy of a rune in the pouch — %s" % [pouch])
	ok(not pouch.has("Rune of the Deep Sight"),
		"§1e: the pick handed over a RETIRED rune — %s" % [pouch])
	ok(int(member.get("rune_picks_owed", 0)) == 0,
		"§1e: the owed pick was not spent (%d)" % int(member.get("rune_picks_owed", 0)))
	print("    after the pick the pouch reads: %s" % [pouch])
	screen.queue_free()
	await process_frame


func _button_labels(node: Node, out: Array) -> void:
	if node is Button:
		out.append(String((node as Button).text))
	for c in node.get_children():
		_button_labels(c, out)


# ── §1f — THE MERCHANT SELLS NO DRAFT ───────────────────────────────────────
#
# **RE-POINTED, NOT DELETED, AND IN THE OPPOSITE DIRECTION.** `test_batch_bo`
# §3 pinned three needles proving the Peddler sold a draft pick; the designer
# has ruled it does not, so those three become their own negatives here and
# there. **The other three sources are asserted STILL PRESENT in the same
# breath**, because "the merchant stopped selling one" and "the draft still
# arrives" are different claims and a batch can satisfy the first by breaking
# the second.
func _s1f_the_merchant_sells_no_draft() -> void:
	print("\n§1f — the merchant sells no draft pick")
	var shop := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/shop_screen.gd"))
	ok(not shop.contains("Run.draft_price()"),
		"§1f: the merchant still prices a draft")
	ok(not shop.contains("Run.award_draft_pick("),
		"§1f: the merchant still sells the offer")
	ok(not shop.contains("draft_pool_left"),
		"§1f: the merchant still reads what is left of the pool")
	# THE PRICE IS KEPT AND IS REACHED BY NOTHING — the Melted Armor contract.
	var run: Node = root.get_node("/root/Run")
	run.zone_idx = 0
	ok(int(run.draft_price()) == 120,
		"§1f: `draft_price` was deleted with its caller (reads %d)" % int(run.draft_price()))
	var callers: Array = []
	for path in ["scripts/shop_screen.gd", "scripts/map_screen.gd",
			"scripts/events.gd", "scripts/battle.gd", "scripts/run_sim.gd",
			"scripts/run_state.gd"]:
		var s := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + path))
		if s.contains("draft_price()") and not s.contains("func draft_price()"):
			callers.append(path)
	ok(callers.is_empty(),
		"§1f: `draft_price` has a game-side caller again — %s" % [callers])
	# THE THREE SOURCES THAT REMAIN.
	var bat := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	var ev := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://scripts/events.gd"))
	# feat/party-picks — RE-POINTED, THE QUESTION UNMOVED: the elite and the zone boss award PARTY picks now.
	ok(bat.contains("Run.award_party_draft(\"elite\")"),
		"§1f: an elite no longer offers a draft — the ruling took a source it did not name")
	ok(ev.contains("\"ability_draft\""), "§1f: the event verb is gone too")
	ok(Events.VERBS.has("ability_draft"), "§1f: ...and out of the vocabulary")
	ok(bat.contains("Run.award_party_draft(\"boss\")"),
		"§1f: the zone-boss pick is gone too")


# ── §2 — NO CARD CARRIES BREAK AS ITS PRIMARY ───────────────────────────────
func _s2_break_is_secondary_only() -> void:
	print("\n§2 — BREAK is a secondary tag only")
	var primary := {}
	for t in Classes.TAG_ORDER:
		primary[String(t)] = 0
	var break_first: Array = []
	var lost_break: Array = []
	var only_break: Array = []
	for name in Classes.CARD_TAGS:
		var tags: Array = Classes.CARD_TAGS[name]
		var p := String(tags[0])
		primary[p] = int(primary[p]) + 1
		if p == "BREAK":
			break_first.append(String(name))
			if tags.size() == 1:
				only_break.append(String(name))
	ok(break_first.is_empty(),
		"§2: %d cards still carry BREAK as their PRIMARY — %s" % [
			break_first.size(), break_first.slice(0, 6)])
	ok(only_break.is_empty(),
		"§2: %s carry BREAK as their ONLY tag" % [only_break])
	# BATCH GN — AGAINST THE CORPUS, NOT A LITERAL. Magic Burst took the corpus
	# to 228 and this read 227; the question was always whether the transform
	# moved a row, which is a table the size of the corpus it tags.
	ok(Classes.CARD_TAGS.size() == Classes.ability_corpus().size(),
		"§2: the table is %d rows against a corpus of %d — the transform moved a row"
			% [Classes.CARD_TAGS.size(), Classes.ability_corpus().size()])
	# **THE COUNT IS A FLOOR, NOT AN EQUALITY.** 54 rows moved to
	# `["OFFENSE", "BREAK"]`; a card authored later may join them, and OFFENSE
	# is where a BREAK card now lives. A floor says "the demotion happened"
	# without pinning a number content will move.
	ok(int(primary["OFFENSE"]) >= 54,
		"§2: OFFENSE carries %d primaries — the 54 that moved are not there"
			% int(primary["OFFENSE"]))
	var secondary := 0
	for name2 in Classes.CARD_TAGS:
		var t2: Array = Classes.CARD_TAGS[name2]
		if t2.size() > 1 and String(t2[1]) == "BREAK":
			secondary += 1
	ok(secondary >= 53,
		"§2: only %d cards carry BREAK at all — a straight REMOVAL is what was rejected"
			% secondary)
	var line := ""
	for t3 in Classes.TAG_ORDER:
		line += "%s %d   " % [t3, int(primary[String(t3)])]
	print("    primary spread over %d cards: %s" % [Classes.CARD_TAGS.size(), line])
	print("    cards carrying BREAK as a SECONDARY: %d" % secondary)

	# ── WHAT IT DOES TO THE TWO CONDITIONS, DERIVED ─────────────────────────
	#
	# **THRESHOLD IS UNTOUCHED AND THAT IS PROVABLE WITHOUT A STORED "BEFORE".**
	# The transform moved cards from BREAK to OFFENSE and touched no other
	# column, so a threshold's count can only move if it names one of those two
	# words. No live rune names either — asserted here, both ways, so the day a
	# rune is authored against a BREAK threshold this section says the condition
	# can never be met rather than shipping a dead rune.
	# ── BATCH FN — THE CENSUS INVERTED, AND THE REASON IS NOT THAT IT PASSES ─
	# It read "at least eight live runes carry a condition" as its population
	# assertion — the walk's own EA §5 guard — and then asserted none of them
	# names BREAK or OFFENSE. **FN retired THRESHOLD and BREADTH and ungated the
	# eight**, so the population is ZERO by ruling and the two negatives below
	# are true for a stronger reason than the one they were written for. The
	# population arm is inverted rather than dropped: a rune re-gated on
	# anything at all turns it red here as well as in `check_fn` §1b.
	# ── BATCH HP §5 — THE INVERTED POPULATION IS THE TAG CONDITIONS ─────────
	# HP §5 answered FN with the magnitude — a conditioned rune pays more than
	# the bare equivalent, `check_fn` §1b's relation — and re-opened a condition
	# on WHO STANDS, the `heroes_…` keys, and nothing else. So the population held
	# at zero is the one FN retired: a condition on a TAG, EZ's two keys. The
	# conditions that ARE carried are counted beside it, and each must read who
	# stands and nothing else, so a rune re-gated on anything but the four heroes
	# still turns this red — and the walk is shown to see a condition at all.
	var gated: Array = []
	var on_who_stands: Array = []
	var on_other: Array = []
	var on_break: Array = []
	var on_offense: Array = []
	for id in Runes.ids():
		if Runes.is_retired(String(id)):
			continue
		var cond: Dictionary = (Runes.config(String(id)).get("payload", {}) as Dictionary) \
			.get("condition", {})
		if cond.is_empty():
			continue
		if cond.has("tag_threshold") or cond.has("tag_breadth"):
			gated.append(String(id))
		# Each key is sorted once, so each defect names itself: a tag key is the arm
		# above's, a key that is neither a tag nor who stands is the next one's, and a
		# rune reading who stands is counted whatever else it carries.
		var other_keys: Array = []
		var reads_who := false
		for ck in cond.keys():
			if String(ck).begins_with("heroes_"):
				reads_who = true
			elif not ["tag_threshold", "tag_breadth"].has(String(ck)):
				other_keys.append(String(ck))
		if not other_keys.is_empty():
			on_other.append("%s: %s" % [id, other_keys])
		if reads_who:
			on_who_stands.append(String(id))
		var tag := String(cond.get("tag_threshold", ""))
		if tag == "BREAK":
			on_break.append(String(id))
		elif tag == "OFFENSE":
			on_offense.append(String(id))
	ok(gated.is_empty(),
		"§2: %d live runes carry a tag condition — FN retired both gated secondaries (%s)"
			% [gated.size(), gated])
	ok(on_other.is_empty(),
		"§2: a live rune's condition reads something other than who stands — HP §5 re-opened the `heroes_…` keys alone (%s)"
			% [on_other])
	ok(on_who_stands.size() >= 3,
		"§2: the walk saw %d live runes whose condition reads who stands, not HP's three — the zero above is a blind walk's"
			% on_who_stands.size())
	ok(on_break.is_empty(),
		"§2: %s gate on a BREAK threshold, which NO CARD can now contribute to" % [on_break])
	ok(on_offense.is_empty(),
		"§2: %s gate on an OFFENSE threshold — the 54 that moved changed its count" % [on_offense])
	print("    %d live runes are gated on a tag; %d name BREAK, %d name OFFENSE; %d read who stands (%s)"
		% [gated.size(), on_break.size(), on_offense.size(), on_who_stands.size(), on_who_stands])
	# **AND THE WALK ITSELF STILL READS A REAL POOL**, which is what stops the
	# three zeroes above being what an empty `Runes.ids()` prints.
	var live_seen := 0
	for id_l in Runes.ids():
		if not Runes.is_retired(String(id_l)):
			live_seen += 1
	ok(live_seen >= 55,
		"§2: the condition walk read %d live runes — the zeroes above are the walk's, not the pool's"
			% live_seen)

	# **THE TRANSFORM IS STILL RECONSTRUCTED EXACTLY, AND THAT IS WHAT SURVIVES
	# BATCH FN.** Before FD **no row read `["OFFENSE", "BREAK"]`** — the three
	# cards that carried both had them the other way round — so every row
	# reading exactly that pair today is one of the 53 that moved. The count is
	# the reconstruction's own population check: a table somebody rewrote
	# wholesale reads a different number here before any claim below is made.
	#
	# **WHAT WENT AT FN IS THE CONSUMER, NOT THE RECONSTRUCTION.** The drive
	# under this used it to show that the fold can only ever make BREADTH
	# harder; BREADTH is retired and its predicate is deleted, so there is
	# nothing left to be harder. See the block below.
	# **BATCH HB — THE FIRST ROW AUTHORED INTO THAT SHAPE SINCE FD.** Summon
	# Companion, the Hunter's class-kit card, leads with OFFENSE and carries
	# BREAK second, as two of its three calls do. It did not MOVE, so it is not
	# one of the 53: the reconstruction counts the rows in the shape less the
	# rows authored into it since (`AUTHORED_SINCE_FD`), and that list is held
	# to its size and to each row reading the shape, beside it.
	var moved := 0
	var since := 0
	for nm3 in Classes.CARD_TAGS:
		var t4: Array = Classes.CARD_TAGS[nm3]
		if t4.size() == 2 and String(t4[0]) == "OFFENSE" and String(t4[1]) == "BREAK":
			if AUTHORED_SINCE_FD.has(String(nm3)):
				since += 1
			else:
				moved += 1
	ok(moved == 53,
		"§2: %d rows read `[OFFENSE, BREAK]`, not the 53 that moved into that shape — the reconstruction is not exact"
			% moved)
	ok(since == AUTHORED_SINCE_FD.size() and AUTHORED_SINCE_FD.size() == 2,
		"§2: %d of the %d rows authored into `[OFFENSE, BREAK]` since FD read that shape — HB's Summon Companion and JQ's Read the Tell are the two"
			% [since, AUTHORED_SINCE_FD.size()])
	# **AND THE FIFTY-FOURTH IS FEINT, WHICH IS THE ONE PER-CARD JUDGEMENT IN
	# §2 AND IS ASSERTED RATHER THAN LEFT IN PROSE.** EL §2 ruled that Feint
	# carries MARK second (it marks on one of its two stance branches), so the
	# second slot was already owned by a ruling. FD §2's binding half is that
	# no card carries BREAK FIRST; the retained-secondary half loses to EL
	# here, and **Feint is the one card of the 54 where the demotion became a
	# removal.** `check_el` asserts the MARK half from its own side.
	ok(str(Classes.card_tags("Feint")) == str(["OFFENSE", "MARK"] as Array),
		"§2: Feint reads %s — it is the one card where EL §2 owns the second slot"
			% [Classes.card_tags("Feint")])
	# ── BATCH FN — THE BREADTH DRIVE STOOD HERE AND ITS SUBJECT IS GONE ─────
	#
	# **IT DROVE `breadth_met_fraction` OVER EVERY SPEC'S REAL LOADOUT AT 4, 5
	# AND 7 DRAFTED CARDS** and asserted that the fold never LOWERS the primary
	# peak, so BREADTH could only ever get harder — FD's own asymmetry, measured
	# rather than argued. **FN retired BREADTH and removed both
	# `Runes.breadth_met_fraction` and `Classes.primary_tag_peak`**, so the arm
	# has no predicate left to drive and its claim has no consumer.
	#
	# **IT IS REMOVED RATHER THAN RE-IMPLEMENTED IN THE GATE.** A gate carrying
	# its own copy of a retired predicate, asserting a property of a fold that
	# now moves nothing but a screen, is a check that can only pass — and the
	# measurement itself is kept where measurements belong, in
	# `docs/reports/FD.md` §2. The half of §2 that is about the CARDS is
	# untouched above, and it is the half FD's ruling actually binds.

	# **`RUNE_TAGS` WAS PINNED AT FIVE SO THE DAY IT WAS RULED ON THIS LINE WOULD
	# MOVE, AND AT BATCH FE IT DID.** The designer ruled that no RUNE carries
	# BREAK as its primary either, and all five rows FD reported now read
	# `["OFFENSE", "BREAK"]`. **RE-POINTED IN PLACE, WITH ITS REASON, RATHER
	# THAN DELETED** — FD's ruling named CARDS and this line is what recorded
	# that the runes had not followed; it records that they have now, and it is
	# still the thing that goes red if a sixth row is ever authored BREAK-first.
	# **`check_fe` §1 owns the population and the retention** (that all five
	# kept BREAK second); this arm stays deliberately narrow, on the one claim
	# FD's own section made.
	var rune_break: Array = []
	for rid in Runes.RUNE_TAGS:
		var rt: Array = Runes.RUNE_TAGS[rid]
		if not rt.is_empty() and String(rt[0]) == "BREAK":
			rune_break.append(String(rid))
	rune_break.sort()
	ok(rune_break.is_empty(),
		"§2: %d rune rows carry BREAK first — FE §1 ruled that none may (%s)" % [
			rune_break.size(), rune_break])
	print("    RUNE_TAGS rows primary-BREAK: %d (ruled to zero at FE §1)" % rune_break.size())


# ── §3 — THE SHARED RUIN'S NAME ─────────────────────────────────────────────
func _s3_the_rename() -> void:
	print("\n§3 — the Shared Ruin's name")
	var cfg: Dictionary = Runes.config("shared_ruin")
	ok(not cfg.is_empty(), "§3: `shared_ruin` is not in the pool")
	ok(String(Runes.display_name(cfg)) == "Shared Ruin",
		"§3: the rune reads `%s`" % Runes.display_name(cfg))
	ok(String(cfg.get("retired", "")) == "",
		"§3: the rename retired it")
	# BR §1 — SWEPT AGAINST THE WHOLE ROSTER. Abilities, the whole rune pool
	# (live AND retired), and the generated template family.
	var collide: Array = []
	for k in Classes.CARD_TAGS:
		if String(k) == "Shared Ruin":
			collide.append("ability:" + String(k))
	var seen := 0
	for id in Runes.ids():
		var nm := String(Runes.display_name(Runes.config(String(id))))
		seen += 1
		if nm == "Shared Ruin" and String(id) != "shared_ruin":
			collide.append("rune:" + String(id))
	for t in Runes.TEMPLATES:
		if "Rune of %s" % t["noun"] == "Shared Ruin":
			collide.append("template:" + String(t["noun"]))
	ok(seen == Runes.ids().size() and seen > 80,
		"§3: the name sweep read %d of %d entries" % [seen, Runes.ids().size()])
	ok(collide.is_empty(), "§3: `Shared Ruin` collides with %s" % [collide])
	# **AND NO LIVE RUNE WEARS THE RETIRED POOL'S SHAPE**, which is the reason
	# the rename was taken at all. A floor on the retired side proves the shape
	# is really the retired pool's rather than a coincidence of five names.
	var live_long: Array = []
	var retired_long := 0
	var engine_long := 0
	for id2 in Runes.ids():
		var nm2 := String(Runes.display_name(Runes.config(String(id2))))
		if not nm2.begins_with("Rune of "):
			continue
		if Runes.is_retired(String(id2)):
			retired_long += 1
		elif Runes.is_engine_rune(String(id2)):
			engine_long += 1
		else:
			live_long.append(nm2)
	ok(live_long.is_empty(),
		"§3: a LIVE ordinary rune still wears the retired pool's `Rune of…` shape — %s" % [live_long])
	# BATCH GK — THE ENGINE RUNES WEAR IT BY THE BRIEF: "Rune of the Berserker"
	# and the rest are the designer's names, and none is any other entry's name
	# (GK's sweep). Asserted as the whole set, and not none.
	var engines_n := 0
	for id3 in Runes.ids():
		if Runes.is_engine_rune(String(id3)):
			engines_n += 1
	ok(engines_n > 0 and engine_long == engines_n,
		"§3: ...and every engine rune wears `Rune of the …` — the charter's names (%d of %d)" % [engine_long, engines_n])
	ok(retired_long >= 60,
		"§3: only %d retired runes wear that shape — the premise is not what it was"
			% retired_long)
	print("    live runes named `Rune of…`: 0; retired: %d of %d"
		% [retired_long, Runes.ids().size()])
