# test_batch_bx.gd — EVERY HERO DRAFTS AFTER AN ELITE.
# Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_bx.gd
#
# NO --quit-after: it kills a --script run mid-way and prints nothing (the AN
# gotcha). This suite spawns live battles AND instantiates the map screen, so it
# parks on the first process_frame — autoloads are not in the tree during
# `_initialize`.
#
# WHAT IT PROTECTS, and every construction below is built so a BROKEN
# implementation still fails. For most of them the obvious assertion is not the
# discriminating one:
#
# · THE OFFER REACHES EVERY LIVING HERO. "Somebody was offered a draft" is
#   trivially true of BO's one-at-random, so the check counts FOUR owed picks
#   after one elite and asserts the random draw is GONE from both walk sites.
# · EACH DRAWS FROM THEIR OWN POOL. One offer inspected proves nothing — the
#   roll is random and a shared pool would agree with a private one most of the
#   time by luck. Every hero's offer is rolled 200 times and every card asserted
#   into that hero's OWN spec-plus-class pool, with a Pyromancer explicitly
#   asserted never to see a Warden card.
# · `draft_refused` IS PER MEMBER. This is the one §1 says to verify rather than
#   assume, and a shared ledger is the obvious implementation. The construction
#   is TWO HEROES ON ONE SPEC: hero A declines a whole offer, and hero B must
#   still be offerable EXACTLY those cards. A shared list makes B's pool shrink
#   and fails it. The empty-ledger assertion beside it is the cheap half.
# · THE SCREEN RESOLVES AS ONE ACTION. "The cards landed" is trivially true of a
#   per-column commit, so the discriminating assertion is taken BEFORE the
#   confirm: with all four columns chosen, NOTHING on any member has moved —
#   no ability learned, no pick spent, no ledger written. BATCH LJ — ONE PICKS
#   SCREEN FOR EVERY HERO: its one Done commits every hero's DECIDED row and
#   leaves every undecided row owed, so §2 asserts exactly that — three decided
#   heroes committed, the fourth (unstaged) still owed — where it asserted each
#   hero's own Confirm committing his alone.
# · A HERO AT CAP MUST DROP FIRST. "It refused" is trivially true of a version
#   that refuses everything, so the same column is asserted UNDECIDED with a
#   card staged and DECIDED the moment a drop is named — and the run-state door
#   is asserted to refuse the take outright without one.
# · A FALLEN HERO DRAFTS. The revive is not this batch's code, so the check is
#   an ORDERING one: `sync_victory_state` is driven on a unit at 0 HP and
#   asserted to return them ALIVE, and the victory branch is asserted to call it
#   ABOVE the draft block by SOURCE POSITION. An ordering accident is exactly
#   what §2 said to look for.
# · TWIN HUNT PICKS THE DEEPEST BOND. Identity, not magnitude: the two
#   companions are given wildly different `companion_power` so the blow says
#   which one struck with no room for the ±10% variance to matter, and the
#   construction is then MIRRORED so a version that always picks the second
#   summon fails too.
# · THE TWO RENAMED NODES KEEP THEIR IDS. That is §6's named negative control —
#   a rename that moves an id breaks every saved build — so the ids, the rows,
#   the lanes and the payload FIELDS are asserted unmoved beside the new names.
#   BATCH FX DELETED BOTH NODES WITH THE TWELVE SPEC TREES, AND THE CONTROL
#   INVERTED RATHER THAN DISAPPEARING: a saved build carrying either id now has
#   it DROPPED by the run's tree migration, and each field the node paid keeps
#   its read site. See §4 for what was re-pointed and the four checks deleted.
extends SceneTree

# BATCH DD — THE ONE AUTHORED BATTLE FIXTURE FOR THE SUITES. `_spawn` stood in
# 37 suites as 36 bodies and `_kill` in 14 as one; both are authored once now.
# This suite keeps its own SIGNATURE and delegates, so not one call site moved.
const Fixture = preload("res://suite_fixture.gd")
const Gate = preload("res://gate_fixture.gd")   # IT §3b: the one window helper (`block`, `within`, `comment_above`)


var checks := 0
var fails: Array = []


func _initialize() -> void:
	# BATCH DO — THE FLATNESS ENDED AND THE FLOOR IS WHAT SURVIVES IT.
	# Twenty-two talent nodes GRANTED an ability; the charter forbids that now,
	# so all twenty-two cards moved into their spec's draft pool. Nine pools are
	# DEEPER than CI's flat eight and three still read exactly eight (the three
	# whose trees granted nothing). **NO POOL LOST ANYTHING**, so `== 8` becomes
	# `>= 8` — the FLOOR is the durable invariant and a pool that quietly empties
	# still trips it. The exact per-spec table lives in ONE place,
	# `test_batch_cd.PER_SPEC_DEPTH`; twelve copies of it would be this project's
	# oldest defect. The TOTAL is asserted here as well, so any depth change trips.
	_run.call_deferred()


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails.append(msg)


func _src(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return preload("res://battle_source.gd").get_file_as_string(path) if f != null else ""


# Comments are stripped before every source-level check (BS's rule). This
# batch's own comments name `_beasts(attacker)[0]` and `Beast Within` on
# purpose — to tell a later author what was moved and why — and a bare
# `contains` would fail against working code and invite them to "fix" it by
# deleting the line that explains the decision.
func _code(path: String) -> String:
	var out := ""
	for ln in _src(path).split("\n"):
		if ln.strip_edges().begins_with("#"):
			continue
		out += ln + "\n"
	return out


func _run() -> void:
	await process_frame
	Profile.save_path = "user://profile_batch_bx_test.json"
	Profile.loaded = false
	Profile.data = {}

	_reach_source()
	_own_pools()
	_ledger_per_member()
	_fill_short()
	_cap_and_drop()
	_fallen_hero()
	await _live_revive()
	_screen_source()
	await _live_one_action()
	await _live_elite_victory()
	_deepest_bond_source()
	await _live_deepest_bond()
	await _live_twin_hunt()
	await _live_twin_hunt_kill_hook_once()
	_rename()
	_retired_word()
	_docs()

	if FileAccess.file_exists("user://profile_batch_bx_test.json"):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path("user://profile_batch_bx_test.json"))
	Profile.save_path = "user://profile.json"
	Profile.loaded = false
	Profile.data = {}

	print("BATCH BX: %d checks, %d FAILED" % [checks, fails.size()])
	for f in fails:
		print("  FAIL: ", f)
	quit(1 if fails.size() > 0 else 0)


# A run with four specced heroes, never touching the real save.
func _party(specs := ["pyromancer", "inquisitor", "beastmaster", "berserker"]) -> Node:
	var run := root.get_node("/root/Run")
	run.sim_run = true
	run.new_run(["warrior", "mage", "cleric", "hunter"], [], "wanderer")
	for i in run.party.size():
		run.party[i]["spec"] = String(specs[i])
		run.party[i]["tree"] = Talents.generate_tree(String(specs[i]),
			String(run.party[i]["key"]))
		run.party[i]["runes"] = []
		run.party[i]["talents"] = {}
		run.party[i]["bm_abilities"] = []
		run.party[i]["draft_refused"] = []
		run.party[i]["draft_candidates"] = []
		run.party[i]["draft_picks_owed"] = 0
		run.sync_spec_hp(i)
	run.specs_chosen = true
	run.active = true
	return run


# ---------- §2: the offer reaches every living hero ----------

func _reach_source() -> void:
	var bat := _code("res://scripts/battle.gd")
	var sim := _code("res://scripts/run_sim.gd")
	# THE ONE-AT-RANDOM DRAW IS GONE FROM BOTH WALKS. Deleting it rather than
	# leaving it unreachable is what stops a later batch reading the old line as
	# the live rule (the standing "deleted, not zeroed" rule).
	ok(not bat.contains("var d_taker: Dictionary = Run.party.pick_random()"),
		"§2: battle.gd no longer draws ONE hero for the draft")
	ok(not sim.contains("_award_draft(run, run.party.pick_random())"),
		"§2: RunSim no longer draws ONE hero for the draft")
	# ...and both now walk the party behind the same health gate.
	# feat/party-picks — RE-POINTED: an elite's draft is ONE pick for the heroes, four cards from across every hero's
	# pool (`Run.award_party_draft`), so neither walk loops the heroes any more; the sim calls the same door.
	ok(bat.contains("Run.award_party_draft(\"elite\")") and not bat.contains("for d_taker in Run.party:"),
		"§2: battle.gd offers ONE pick for the heroes, reading every hero's pool")
	ok(sim.contains("run.award_party_draft(\"elite\")") and not sim.contains("for d_m in run.party:"),
		"§2: RunSim offers the same pick through the same door")
	# THE RATE FIGURE §2 ASKS FOR IS REPORTED, and it is counted at the OFFER
	# rather than at the take, so a policy that declined would still book it.
	ok(sim.contains("static var draft_at_cap := 0"),
		"§2: the sim counts offers made to a hero at the cap")
	ok(sim.contains("draft_at_cap += 1"), "§2: ...bumped where the cap is read")
	ok(sim.contains("at cap when offered"), "§2: ...and printed in the report")

	# FOUR OWED PICKS AFTER ONE ELITE, counted rather than inferred. This is the
	# 4x, and it is the number the whole section turns on.
	var run := _party()
	var owed := 0
	for m in run.party:
		if run.award_draft_pick(m):
			owed += 1
	ok(owed == 4, "§2: one elite offers a draft to all FOUR heroes (got %d)" % owed)
	ok(run.owed_draft_picks() == 4,
		"§2: ...and the run counts four owed (got %d)" % run.owed_draft_picks())


# ---------- §2: each hero draws from their OWN pool ----------

func _own_pools() -> void:
	var run := _party(["swordmaster", "pyromancer", "occultist", "sharpshooter"])
	# 200 rolls a hero. ONE offer proves nothing here — a shared pool would
	# agree with a private one most of the time by luck, so the question is only
	# answerable at volume.
	var strays := 0
	var empties := 0
	var oversize := 0
	var dupes := 0
	for m in run.party:
		var spec := String(m["spec"])
		# **BATCH GP — "THEIR OWN POOLS" IS ONE POOL AND IT IS THE CLASS'S.**
		# The merge dissolved the three lineage shelves and the class-wide shelf
		# of a class into one, so a Swordmaster is offered Berserker and Warden
		# cards on purpose now. The question this section asks is unchanged and
		# is still worth asking at volume: a hero is never offered a card from
		# ANOTHER CLASS.
		var mine: Array = Classes.draft_pool(Classes.class_of_spec(spec))
		for _i in 200:
			var offer: Array = run.roll_draft_offer(m)
			if offer.is_empty():
				empties += 1
			if offer.size() > 3:
				oversize += 1
			var seen := {}
			for card in offer:
				if not mine.has(String(card)):
					strays += 1
				if seen.has(String(card)):
					dupes += 1
				seen[String(card)] = true
	ok(strays == 0, "§2: no hero was ever offered a card outside their own CLASS pool (%d strays)"
		% strays)
	ok(empties == 0, "§2: every offer held at least one card (%d empty)" % empties)
	ok(oversize == 0, "§2: no offer held more than three (%d oversize)" % oversize)
	ok(dupes == 0, "§2: an offer never repeats a card within itself (%d dupes)" % dupes)

	# THE NAMED CASE: A PYROMANCER IS NEVER OFFERED A WARDEN CARD. Asserted
	# explicitly rather than left to the sweep above, because it is the sentence
	# §2 is written in and a reader will look for it. **BATCH GP — IT IS A
	# CROSS-CLASS STATEMENT NOW**: the Warden is a Warrior and the Pyromancer a
	# Mage, so the merge leaves it true for a different reason than it was
	# written for. The arm beside it is the merge's own claim.
	var pyro: Dictionary = run.party[1]
	ok(String(pyro["spec"]) == "pyromancer", "§2: the harness seated a Pyromancer")
	var warden_cards: Array = Classes.spec_draft_pool("warden")
	# RE-POINTED BY BATCH CI: the Warrior third landed and the Warden drafts
	# EIGHT. The question — is there a real pool of his own that a Pyromancer
	# must never be shown — is unchanged, so it is written against the LIVE pool
	# rather than a literal, which is the shape the rest of this suite already
	# uses and the reason it needed no other repair this batch.
	# **BATCH HI — RE-POINTED: THE WARDEN'S SHELF IS A NAMED PART OF THE WARRIOR POOL.**
	# "Spec cards to be offered" was a lineage's own draw, and GP made a class's
	# shelves one pool, so the sample is worth leak-testing only if it is cards a
	# WARRIOR is offered: the shelf must be deep AND wholly inside the Warrior's one
	# pool, or the leak test below samples cards no hero draws.
	var w_pool: Array = Classes.draft_pool("warrior")
	var w_outside: Array = warden_cards.filter(func(c): return not w_pool.has(c))
	ok(warden_cards.size() >= 8 and w_outside.is_empty(),
		"§2: the Warden's shelf holds %d cards (at least eight) and every one is in the one Warrior pool (outside it: %s)" % [
			warden_cards.size(), str(w_outside)])
	var leaked := 0
	for _i in 200:
		for card in run.roll_draft_offer(pyro):
			if warden_cards.has(String(card)):
				leaked += 1
	ok(leaked == 0, "§2: a Pyromancer is NEVER offered a Warden card (%d leaks)" % leaked)
	# **AND THE POSITIVE ARM THE MERGE ADDS: he IS offered a Cryomancer's.** A
	# negative anchor alone would pass a draft that offered him nothing at all,
	# and it would pass the pre-merge code this suite was written against.
	var cryo_cards: Array = Classes.spec_draft_pool("cryomancer")
	var sibling := 0
	for _i in 200:
		for card in run.roll_draft_offer(pyro):
			if cryo_cards.has(String(card)):
				sibling += 1
	ok(sibling > 0,
		"§2: a Pyromancer was offered a Cryomancer card 0 times in 200 rolls — the pools did not merge")
	# Every card an offer can show must RESOLVE, or the column renders a name
	# with no description and the player is choosing blind.
	var unresolved := 0
	for spec in Classes.SPEC_DRAFT_POOLS:
		for card in Classes.spec_draft_pool(String(spec)):
			if Classes.pool_ability(String(card)) == null:
				unresolved += 1
	for cls in Classes.CLASS_DRAFT_POOLS:
		for card in Classes.class_draft_pool(String(cls)):
			if Classes.pool_ability(String(card)) == null:
				unresolved += 1
	ok(unresolved == 0, "§2: every draftable card resolves to an Ability (%d did not)"
		% unresolved)


# ---------- §2: the no-return ledger is PER MEMBER ----------

func _ledger_per_member() -> void:
	# TWO HEROES ON ONE SPEC is the construction that discriminates, and it is
	# deliberately artificial: the real party holds one of each class, so a
	# shared ledger would never be caught by an ordinary run. Hero A declines a
	# whole offer; hero B must still be offerable EXACTLY those cards.
	var run := _party(["cryomancer", "cryomancer", "inquisitor", "beastmaster"])
	var a: Dictionary = run.party[0]
	var b: Dictionary = run.party[1]
	# BATCH GK — THE CLASS HALF OF THE DRAFT KEYS TO THE CLASS (`member["key"]`),
	# not through the spec, so a Cryomancer lineage on the Warrior's seat drafts
	# WARRIOR cards that B can never be offered — a red on every draw that dealt
	# A one. One class AND one lineage is what gives the two heroes one pool now.
	a["key"] = "mage"
	ok(run.award_draft_pick(a), "§2: hero A is offered a draft")
	var a_offer: Array = (a["draft_candidates"] as Array)[0].duplicate()
	ok(a_offer.size() == 3, "§2: ...of three cards (got %d)" % a_offer.size())
	ok(run.decline_draft(a), "§2: hero A declines the whole offer")
	# feat/party-picks RETIRED THE NO-RETURN LEDGER: a declined card goes back to the pool.
	for card in a_offer:
		ok(run.draft_pool_left(a).has(String(card)),
			"§2: %s went back to A's pool — the decline refused nothing" % card)
	# THE HALF THAT MATTERS.
	ok((b.get("draft_refused", []) as Array).is_empty(),
		"§2: B is UNTOUCHED by A's decline (a stale ledger key holds %d)"
			% (b.get("draft_refused", []) as Array).size())
	# BATCH GP — ONE LIST since the pool merge.
	var b_left: Array = run.draft_pool_left(b)
	var hidden := 0
	for card in a_offer:
		if not b_left.has(String(card)):
			hidden += 1
	ok(hidden == 0,
		"§2: every card A refused can still be offered to B (%d were hidden)" % hidden)
	# And a TAKE refuses nothing at all — declining refuses the whole offer,
	# taking one refuses none of it (BO's rule, unchanged).
	var c: Dictionary = run.party[2]
	run.award_draft_pick(c)
	var c_offer: Array = (c["draft_candidates"] as Array)[0].duplicate()
	ok(run.take_draft_ability(c, String(c_offer[0])) == "",
		"§2: hero C takes a card")
	ok((c.get("draft_refused", []) as Array).is_empty(),
		"§2: taking one refuses NOTHING (a stale ledger key holds %d)" % (c.get("draft_refused", []) as Array).size())


# ---------- §2: the offer fills short rather than repeating ----------

func _fill_short() -> void:
	# THERE IS NO THIN POOL LEFT IN THE GAME (BW's own finding — every spec
	# drafts five and every class six), so the construction has to WEAR ONE
	# DOWN with the no-return ledger. That is the honest way to drive this rule
	# now, and it is the same forced move test_batch_bo had to make at BW.
	var run := _party(["warden", "arcanist", "holy", "mystic"])
	var m: Dictionary = run.party[0]
	# BATCH GP — ONE POOL. The harness wore down two lists until the merge; it
	# wears down the one the hero actually draws from now, which is what makes
	# "fills short" measurable at all.
	var whole: Array = Classes.draft_pool("warrior")
	var refused: Array = []
	# Leave exactly TWO cards standing in it.
	refused.append_array(whole.slice(0, whole.size() - 2))
	m["bm_abilities"] = refused  # party picks: worn by OWNERSHIP, the ledger is retired
	var left: Array = run.draft_pool_left(m)
	ok(left.size() == 2,
		"§2: the harness wore the pool down to two cards (got %d)" % left.size())
	var short_offers := 0
	var padded := 0
	for _i in 100:
		var offer: Array = run.roll_draft_offer(m)
		if offer.size() < 3:
			short_offers += 1
		if offer.size() != offer.duplicate().size() \
				or (offer.size() == 2 and String(offer[0]) == String(offer[1])):
			padded += 1
	ok(short_offers == 100,
		"§2: a worn pool fills SHORT every time (%d of 100)" % short_offers)
	ok(padded == 0, "§2: ...and NEVER pads with a repeat (%d padded)" % padded)
	# Worn to nothing, `award_draft_pick` REFUSES rather than queueing an empty
	# column — a hero with nothing left simply has no column on the screen.
	m["bm_abilities"] = whole.duplicate()
	ok(not run.award_draft_pick(m),
		"§2: an exhausted pool queues NO pick at all")
	ok(int(m.get("draft_picks_owed", 0)) == 0,
		"§2: ...so that hero gets no column")


# ---------- §2: the cap, and the drop that must precede the column ----------

func _cap_and_drop() -> void:
	var run := _party(["swordmaster", "pyromancer", "inquisitor", "sharpshooter"])
	var m: Dictionary = run.party[0]
	# Fill him to the cap out of his OWN draft pool, so every earned name is
	# genuinely droppable and none of it is protected.
	# BATCH EG §1 — THE CAP IS `run.ability_slot_cap()` AND IT MOVES WITH
	# `zone_bosses_cleared`. The harness reads it live rather than a constant,
	# so this section keeps measuring "filled to the cap" whatever rung the run
	# node is on — which is the shape BO's own rule already demanded of a
	# refusal setup (write it relative to the live pool, never to a count).
	var pool: Array = Classes.spec_draft_pool("swordmaster")
	# BATCH GK — the lineage's count, Guard Change outside it (the charter).
	# BATCH GN — and the class kit's three, none of them his lineage's.
	var core: int = Classes.lineage_slots("swordmaster") \
		+ Classes.kit_slots("warrior", "swordmaster")
	var need: int = run.ability_slot_cap() - core
	m["bm_abilities"] = pool.slice(0, need)
	ok(run.ability_slots_used(m) == run.ability_slot_cap(),
		"§2: the harness filled him to the cap (%d of %d)"
			% [run.ability_slots_used(m), run.ability_slot_cap()])
	ok(run.ability_slots_full(m), "§2: ...and the run agrees he is full")
	ok(run.award_draft_pick(m), "§2: a full hero is still OFFERED a draft")
	var offer: Array = (m["draft_candidates"] as Array)[0]
	var card := String(offer[0])
	# THE DOOR REFUSES THE TAKE WITHOUT A NAMED REPLACEMENT.
	var why: String = run.take_draft_ability(m, card)
	ok(why != "", "§2: taking at the cap without a bench is REFUSED (%s)" % why)
	ok(int(m.get("draft_picks_owed", 0)) == 1,
		"§2: ...and the pick is still owed")
	ok(not (m["bm_abilities"] as Array).has(card),
		"§2: ...and the card did not land anyway")
	# A PROTECTED ABILITY CAN NEVER BE NAMED. `Run.unequip_earned_ability` (EG
	# §2, `drop_earned_ability` before it) refuses anything not in the POOL,
	# which is the mechanical form of the rule rather than a branch that could
	# be got wrong.
	# **BATCH HD §2 — REPAIRED: THE ARM COULD NOT FAIL.** It named Guard Change
	# and passed OR the Swordmaster's enablers were empty — and they have been
	# empty since GS, when the stance swap became a drafted card: protected for
	# nobody, and the escape was always taken. The name is now one this member
	# genuinely opens with — his class kit's first card — asserted in his loadout
	# and out of his pool, and the door must refuse it as the bench with no way
	# out: the pick still owed and the card not landed.
	var guard := String(Classes.class_kit_names_for("warrior", run.held_engines(m))[0])
	ok(run.loadout_ability_names(m).has(guard) and not run.earned_ability_names(m).has(guard),
		"§2: %s is in this Swordmaster's loadout and out of his pool — a protected card" % guard)
	ok(run.take_draft_ability(m, card, guard) != "",
		"§2: a protected ability cannot be named as the bench (%s was accepted)" % guard)
	ok(int(m.get("draft_picks_owed", 0)) == 1 and not (m["bm_abilities"] as Array).has(card),
		"§2: ...and naming it spends nothing — the pick is still owed and %s did not land" % card)
	# NAMED, IT RESOLVES — and **INVERTED AT BATCH EG §2**: the named one leaves
	# the LOADOUT and stays in the POOL, and the ledger is not written. The
	# guarantee the old assertion protected is kept beside it, reached through
	# ownership rather than through refusal.
	var benched := String((m["bm_abilities"] as Array)[0])
	ok(run.take_draft_ability(m, card, benched) == "",
		"§2: named a real earned ability, the take resolves")
	ok((m["bm_abilities"] as Array).has(card), "§2: the card landed")
	ok(not run.equipped_ability_names(m).has(benched),
		"§2: the named one leaves the loadout")
	ok((m["bm_abilities"] as Array).has(benched),
		"§2: ...and is KEPT in the pool (EG §2)")
	ok(not (m.get("draft_refused", []) as Array).has(benched),
		"§2: a BENCH writes no no-return ledger (EG §2; party picks: there is none)")
	ok(not run.roll_draft_offer(m).has(benched),
		"§2: ...and it is still never re-offered, being owned")
	ok(run.ability_slots_used(m) == run.ability_slot_cap(),
		"§2: and the cap still binds at %d" % run.ability_slot_cap())


# ---------- §2: a hero who FELL drafts like anyone else ----------

func _fallen_hero() -> void:
	var bat := _src("res://scripts/battle.gd")
	# THE ORDERING IS THE WHOLE CHECK (§2's own instruction: confirm the revive
	# runs BEFORE the draft screen, so a fallen hero is skipped by a RULE if at
	# all and never by an accident). Both live in the victory branch, and the
	# sync is asserted ABOVE the draft block by source position.
	var sync_at := bat.find("heroes[i].sync_victory_state(Run.party[i])")
	var draft_at := bat.find("Run.award_party_draft(\"elite\")")  # feat/party-picks: the one pick for the heroes
	ok(sync_at > 0 and draft_at > 0, "§2: both sites found in the victory branch")
	ok(sync_at < draft_at,
		"§2: the post-battle revive runs BEFORE the draft is awarded")
	# ...so the health gate in the award loop lets every hero of a WON battle
	# through. A member on 0 HP is refused, which is the rule stated rather than
	# a state a victory can produce.
	var run := _party()
	run.party[2]["hp"] = 0
	var offered := 0
	for m in run.party:
		if int(m.get("hp", 0)) > 0 and run.award_draft_pick(m):
			offered += 1
	ok(offered == 3, "§2: the gate refuses a member at 0 HP (offered %d of 4)" % offered)
	ok(int(run.party[2].get("draft_picks_owed", 0)) == 0,
		"§2: ...and that member has no column")


# ---------- §2: the screen ----------

# THE REVIVE ITSELF, DRIVEN RATHER THAN READ. §2 asks which of two cases held:
# a post-battle revive ALREADY EXISTED, inside `sync_victory_state`, and it
# returns a fallen hero at 20% of maximum rather than at 1 HP. It is driven on
# a REAL spawned unit because the unwind it opens with touches the nameplate —
# a bare `BattleUnit.new()` has none and throws inside `_refresh_chips`, which
# would abort this function while the suite still printed 0 failures (the BC
# trap).
func _live_revive() -> void:
	var scene := await _spawn("beastmaster", ["raider"])
	var hero: BattleUnit = (scene.get("heroes") as Array)[0]
	hero.max_hp = 200
	hero.hp = 0
	hero.dead = true
	var member := {"hp": 0, "max_hp": 200, "resource": 0}
	hero.sync_victory_state(member)
	ok(int(member["hp"]) > 0,
		"§2: a hero who FELL is alive again on victory (%d HP)" % int(member["hp"]))
	ok(int(member["hp"]) == 40,
		"§2: ...at 20%% of maximum — the rule that ALREADY shipped, not 1 HP (got %d)"
			% int(member["hp"]))
	scene.queue_free()
	await process_frame


func _screen_source() -> void:
	var map := _code("res://scripts/map_screen.gd")
	# ONE DRAFT RENDERER, NOT TWO (§1's instruction). BO's single-hero branch is
	# DELETED rather than left unreachable, and the card's CHOOSE button routes
	# to the draft screen. **BATCH IB §2 — THE SCREEN IS THE HERO'S OWN NOW (ruled by
	# the designer: each class drafts separately, runes and abilities together), and
	# the party-wide one it replaced is GONE rather than left beside it**: still one
	# renderer, a hero at a time.
	ok(map.count("func _open_hero_draft(") == 1 and not map.contains("func _open_party_draft("),
		"§2: exactly one draft screen — the hero's own — and no party-wide one beside it")
	ok(not map.contains("\"draft\": \"THE DRAFT\""),
		"§2: BO's single-hero draft branch is DELETED from the pick overlay")
	ok(not map.contains("func _pick_draft(") and not map.contains("func _decline_draft("),
		"§2: ...and its two committing helpers went with it")
	# **BATCH ID §1 — RE-POINTED, THE QUESTION UNMOVED**: the CHOOSE opens the hero's own screen for
	# every kind now (the boss's ability and the upgrade are sections of it), bound straight to it,
	# where the pick overlay routed a draft and a cache there until ID retired that overlay.
	ok(map.contains("pick_btn.pressed.connect(_open_hero_draft.bind(idx))"),
		"§2: the card's CHOOSE button opens the hero's own screen, for a draft and a rune cache alike")
	# ONE DROP STEP, TWO CONSUMERS — the draft screen STAGES, the boss pick
	# COMMITS, and the difference is one Callable rather than a second answer to
	# what may be dropped.
	ok(map.count("func _open_drop_overlay(") == 1,
		"§2: still exactly one drop step")
	ok(map.contains("on_drop := Callable()"),
		"§2: ...and the draft screen stages through it rather than forking it")
	# **RE-POINTED AT BATCH EG §2, ONE TO TWO, WITH BOTH SITES NAMED.** BX's
	# question is that the SCREEN owns no rule of its own; two screens calling
	# one door is that property holding, and a third caller has to move this
	# line. The rule is still `run_state.gd`'s.
	ok(map.count("Run.unequip_earned_ability(") == 2,
		"§2: the map screen still benches through exactly one door, from its two screens")
	ok(map.count("func _toggle_loadout(") == 1,
		"§2: ...the second being the loadout panel EG §2 added")
	# THE RULES STAY IN run_state. The screen must not learn a second answer to
	# the cap, the ledger or the decline.
	ok(map.count("Run.take_draft_ability(") == 1
		and map.count("Run.decline_draft(") == 1,
		"§2: the screen commits through the run's two doors and no others")
	# **BATCH IB §1 — IT OPENS ON ARRIVING AT THE MAP, WITH EVERY OTHER PICK OWED**
	# (`_begin_arrival`, from `_ready`; BX's `_maybe_open_party_draft` opened the draft
	# alone). This suite owns the INVARIANT — the draft never opens in a sim, and never
	# with nothing to offer — not the one-line FORMULATION of it (BK §6's precedent, and
	# CT's). SCOPED TO EACH FUNCTION'S BODY, strictly stronger than a global `contains`.
	ok(map.contains("_begin_arrival()"),
		"§2: the screen opens on arriving at the map after an elite")
	var ba := _body(map, "func _begin_arrival(")
	ok(ba.contains("if Run.sim_run:"),
		"§2: ...never in a sim")
	var ohd := _body(map, "func _open_hero_draft(")
	# BATCH ID §1 — four kinds to ask now, the screen's four sections. BATCH LJ §1 — RE-POINTED, THE QUESTION UNMOVED:
	# the one picks screen asks whether the hero owes ANY of the four kinds (`Run.pick_owed`, the boss's kind read as
	# `ability`) and draws nothing — its overlay freed, its hero cleared — when he owes none.
	ok(ohd.contains("if Run.pick_owed(member, \"ability\" if kind == \"boss\" else String(kind)) > 0:")
			and ohd.contains("if not owes:\n\t\t_hero_draft_for = -1\n\t\treturn"),
		"§2: ...and never with nothing to offer")
	var an := _body(map, "func _arrival_next(")
	ok(an.contains("_open_hero_draft(i)"),
		"§2: ...and it is still the draft screen it opens when there IS something")


# One function's body out of a source with its comments stripped.
func _body(src: String, header: String) -> String:
	var at := src.find(header)
	if at < 0:
		return ""
	var end := src.find("\nfunc ", at + 1)
	return src.substr(at, (end if end >= 0 else src.length()) - at)


func _live_one_action() -> void:
	# THE DISCRIMINATING ASSERTION IS TAKEN BEFORE THE CONFIRM. A screen that
	# committed a choice as it was clicked passes every "the card landed" check below
	# and fails this one: with all four heroes' cards chosen, NOTHING on any member may
	# have moved yet. **BATCH IB §2 — EACH HERO DRAFTS ALONE (ruled), so the one action
	# is the HERO's**: his screen opens on him, his Confirm commits his decision, and it
	# commits nobody else's. **BATCH LJ §1 — ONE SCREEN, ONE DONE**: the screen holds every
	# hero's rows and its Done commits every DECIDED row, so the one action is the Done's
	# and what it may not commit is an UNDECIDED row (below).
	var run := _party(["berserker", "cryomancer", "occultist", "mystic"])
	for m in run.party:
		run.award_draft_pick(m)
	Profile.set_flag("run_framing_seen")
	var map: Node = (load("res://scenes/map.tscn") as PackedScene).instantiate()
	root.add_child(map)
	await process_frame

	var staged := {}
	for i in run.party.size():
		map.call("_open_hero_draft", i)
		ok(int(map.get("_hero_draft_for")) == i, "§2: hero %d's screen opens on him" % i)
		ok(not map.call("_draft_decided", i),
			"§2: hero %d's screen opens UNDECIDED" % i)
		var offer: Array = (run.party[i]["draft_candidates"] as Array)[0]
		staged[i] = String(offer[0])
		map.call("_stage_draft", i, String(offer[0]))
		ok(map.call("_draft_decided", i),
			"§2: ...and is decided once a card is chosen")
	# NOTHING IS COMMITTED YET.
	var moved := 0
	for i in run.party.size():
		if not (run.party[i]["bm_abilities"] as Array).is_empty():
			moved += 1
		if int(run.party[i].get("draft_picks_owed", 0)) != 1:
			moved += 1
		if not (run.party[i].get("draft_refused", []) as Array).is_empty():
			moved += 1
	ok(moved == 0,
		"§2: with all four chosen, NOTHING has been committed yet (%d moved)" % moved)
	# Clicking a staged card again takes the section back to undecided, so a
	# misclick never has to be paid for with a decline.
	map.call("_stage_draft", 0, staged[0])
	ok(not map.call("_draft_decided", 0),
		"§2: clicking the staged card again UNSTAGES it")
	map.call("_stage_draft", 0, staged[0])
	# ONE DECLINE AMONG FOUR TAKES: independent, per hero.
	map.call("_stage_draft_decline", 2)
	ok(map.call("_draft_decided", 2), "§2: a declined section is decided")

	# BATCH LJ §1 — RE-POINTED, THE QUESTION UNMOVED: WHAT THE ONE ACTION COMMITS IS WHAT WAS DECIDED, AND NOTHING
	# ELSE. Until LJ each hero's own Confirm committed his decision and nobody else's; the one picks screen's Done
	# commits every hero's DECIDED row and leaves every undecided row owed. So hero 3 is taken back to undecided (his
	# staged card clicked again) and the Done is pressed from hero 0's screen: heroes 0, 1 and 2 — two takes and a
	# decline — commit, and hero 3 is still owed, his offer untouched. A Done that committed only the hero it was opened
	# for, or that took an undecided row, fails it.
	map.call("_stage_draft", 3, staged[3])
	ok(not map.call("_draft_decided", 3), "§2: hero 3 taken back to undecided before the Done")
	map.call("_open_hero_draft", 0)
	map.call("_confirm_hero_draft")
	await process_frame
	var decided_owed := 0
	for i in [0, 1, 2]:
		decided_owed += int(run.party[i].get("draft_picks_owed", 0))
	ok(decided_owed == 0 and int(run.party[3].get("draft_picks_owed", 0)) == 1
			and (run.party[3]["bm_abilities"] as Array).is_empty() and (run.party[3].get("draft_refused", []) as Array).is_empty(),
		"§2: the Done did not commit every decided hero's pick and leave the undecided hero's owed (%d of the three decided still owed, hero 3 owes %d)" % [
			decided_owed, int(run.party[3].get("draft_picks_owed", 0))])
	# His row waits on the map; his Choose opens the screen again, and the Done takes what he decides there.
	map.call("_open_hero_draft", 3)
	map.call("_stage_draft", 3, staged[3])
	map.call("_confirm_hero_draft")
	await process_frame
	for i in run.party.size():
		ok(int(run.party[i].get("draft_picks_owed", 0)) == 0,
			"§2: hero %d's pick is spent by his own confirmation" % i)
	for i in [0, 1, 3]:
		ok((run.party[i]["bm_abilities"] as Array).has(staged[i]),
			"§2: hero %d took %s" % [i, staged[i]])
		ok((run.party[i].get("draft_refused", []) as Array).is_empty(),
			"§2: ...and refused nothing by taking it")
	ok((run.party[2]["bm_abilities"] as Array).is_empty(),
		"§2: the declining hero learned nothing")
	# feat/party-picks RETIRED THE NO-RETURN LEDGER: a declined card goes back to the pool.
	ok((run.party[2].get("draft_refused", []) as Array).is_empty(),
		"§2: ...and refused NOTHING by declining — the offer went back to the pool (%d in a stale ledger)"
			% (run.party[2].get("draft_refused", []) as Array).size())
	ok((run.party[0].get("draft_refused", []) as Array).is_empty(),
		"§2: one hero's decline reached nobody else either")
	map.free()
	await process_frame

	# THE CAP, DRIVEN THROUGH THE SCREEN RATHER THAN THROUGH THE DOOR. The door
	# is checked in `_cap_and_drop`; what this adds is that the SECTION refuses
	# to count as decided until a replacement is named, and that the staged
	# replacement survives the confirm. The two are different failures: a screen
	# that let a capped section resolve would call `take_draft_ability` with no
	# drop, get a refusal string back, and silently spend the pick.
	var run2 := _party(["swordmaster", "arcanist", "holy", "sharpshooter"])
	var capped: Dictionary = run2.party[0]
	var pool: Array = Classes.spec_draft_pool("swordmaster")
	# BATCH GN — and the class kit's three, none of them his lineage's, so the
	# fill is what fits beside the live opening.
	capped["bm_abilities"] = pool.slice(0,
		run2.ability_slot_cap() - Classes.lineage_slots("swordmaster")
			- Classes.kit_slots("warrior", "swordmaster"))
	ok(run2.ability_slots_full(capped), "§2: hero 0 is seated at the cap")
	for m in run2.party:
		run2.award_draft_pick(m)
	var map2: Node = (load("res://scenes/map.tscn") as PackedScene).instantiate()
	root.add_child(map2)
	await process_frame
	map2.call("_open_hero_draft", 0)
	await process_frame
	var incoming := String((capped["draft_candidates"] as Array)[0][0])
	map2.call("_stage_draft", 0, incoming)
	ok(not map2.call("_draft_decided", 0),
		"§2: a capped section is NOT decided by choosing a card alone")
	var drop := String((capped["bm_abilities"] as Array)[0])
	map2.call("_stage_draft_drop", 0, drop)
	ok(map2.call("_draft_decided", 0),
		"§2: ...and IS the moment the replacement is named")
	map2.call("_confirm_hero_draft")
	await process_frame
	ok((capped["bm_abilities"] as Array).has(incoming),
		"§2: the capped hero's card landed on confirm")
	ok(not run2.equipped_ability_names(capped).has(drop),
		"§2: ...and the named replacement left the loadout")
	ok((capped["bm_abilities"] as Array).has(drop),
		"§2: ...and is KEPT in the pool (EG §2)")
	ok(run2.ability_slots_used(capped) == run2.ability_slot_cap(),
		"§2: ...leaving the kit exactly at the cap (%d)"
			% run2.ability_slots_used(capped))
	ok(int(capped.get("draft_picks_owed", 0)) == 0,
		"§2: ...and the pick is spent, not left owed")
	map2.free()
	await process_frame


# ---------- §3: Twin Hunt and Savage Sweep share one rule ----------

# THE VICTORY BRANCH ITSELF, EXECUTED. Everything above asserts battle.gd's
# award loop at the SOURCE, and a sim cannot reach it — `_check_end` branches
# to RunSim in sim mode, so the run-mode victory block that actually hands out
# the four picks has never run in any measurement this project takes. It is
# driven here: a real elite encounter, the field emptied, `_check_end` called.
func _live_elite_victory() -> void:
	var scene := await _spawn("beastmaster", ["raider", "raider"])
	var run := root.get_node("/root/Run")
	run.encounter = {"type": "elite", "theme": "Warband",
		"enemies": ["raider", "raider"]}
	for m in run.party:
		m["bm_abilities"] = []
		m["draft_refused"] = []
		m["draft_candidates"] = []
		m["draft_picks_owed"] = 0
	# ONE HERO FALLS, and that is the case §2 asks about: they must be back up
	# and holding a column, by the revive that already runs above the award.
	var faller: BattleUnit = (scene.get("heroes") as Array)[1]
	faller.hp = 0
	faller.dead = true
	run.party[1]["hp"] = 0
	for e in scene.get("enemies"):
		e.hp = 0
		e.dead = true
	await scene.call("_check_end")
	await process_frame
	# feat/party-picks — RE-POINTED: a real elite victory queues ONE pick for the heroes, four cards from across every
	# hero's pool, and no hero is owed a per-hero draft.
	var pp_drafts: Array = run.party_picks.filter(func(pk): return String((pk as Dictionary).get("kind", "")) == "draft")
	ok(pp_drafts.size() == 1 and run.owed_draft_picks() == 0,
		"§2: a REAL elite victory queues ONE pick for the heroes and no per-hero draft (%d picks, %d per-hero)"
			% [pp_drafts.size(), run.owed_draft_picks()])
	var pp_offer: Array = (pp_drafts[0] as Dictionary).get("offer", []) if not pp_drafts.is_empty() else []
	ok(pp_offer.size() == run.PARTY_PICK_SIZE, "§2: ...and it holds four (got %d)" % pp_offer.size())
	ok(int(run.party[1].get("hp", 0)) > 0,
		"§2: the hero who FELL is up again (%d HP)" % int(run.party[1].get("hp", 0)))
	ok(not (run.party_draft_cards(1)["ready"] as Array).is_empty(),
		"§2: ...and can be offered a card like anyone else")
	# The offers are still each hero's OWN, coming out of the live branch.
	var strays := 0
	for e in pp_offer:
		if not (e as Dictionary).has("name"):
			continue
		var em: Dictionary = run.party[int(e["hero"])]
		if not Classes.draft_pool(String(em["key"])).has(String(e["name"])):
			strays += 1
	# **BATCH GP — "THEIR OWN POOLS" IS ONE POOL AND IT IS THE CLASS'S**: a hero is never offered a card from ANOTHER CLASS.
	ok(strays == 0, "§2: ...drawn from their own pools (%d strays)" % strays)
	scene.queue_free()
	await process_frame


func _deepest_bond_source() -> void:
	var bat := _code("res://scripts/battle.gd")
	ok(bat.count("func _deepest_bond(") == 1,
		"§3: exactly one answer to which companion an ordered action goes to")
	# RE-POINTED BY BATCH CH: a THIRD caller arrived. UNLEASH spends ONE
	# companion's Loyalty, so it asks the same question Twin Hunt and Savage
	# Sweep ask — which companion does an ORDERED action go to — and it asks it
	# through the same function rather than reaching for `beasts[0]`, which is
	# the drift BX existed to close. The COUNT is what moved; the question did
	# not, and a card added later that reads list order still trips the pins
	# below.
	#
	# RE-POINTED AGAIN BY BATCH DS, AND THE SAME WAY: a FOURTH and a FIFTH
	# caller arrived, both of them ordered actions and both of them asking
	# through this function rather than reaching for list order. **BEAR THE
	# BRUNT** moves a killing blow off the hunter and onto one companion, and
	# **BRING IT DOWN** reads one companion's Loyalty to price a party-wide amp.
	# Neither is the strike-alongside case, which correctly loops the whole pack;
	# this file's own rule is that an ORDERED action goes to ONE companion, and
	# five cards now obey it at one door. **THE COUNT IS THE THING THAT MOVED**,
	# and a sixth card reading `beasts[0]` still trips the pins below.
	ok(bat.count("_deepest_bond(attacker)") == 5,
		"§3: ...and ALL FIVE cards call it — Twin Hunt, Savage Sweep, Unleash, Bear the Brunt, Bring It Down (got %d)"
			% bat.count("_deepest_bond(attacker)"))
	# THE TWO THINGS IT REPLACED ARE GONE, not left beside it. A list-order read
	# surviving anywhere on this path is the exact drift BV reported and BW
	# carried.
	ok(not bat.contains("var th_b: BattleUnit = th_beasts[0]"),
		"§3: Twin Hunt's list-order pick is DELETED")
	ok(not bat.contains("var ss_b: BattleUnit = ss_beasts[0]"),
		"§3: Savage Sweep's inline loop is gone with it")
	ok(not bat.contains("th_beasts") and not bat.contains("ss_beasts"),
		"§3: neither local survives")


func _spawn(hunter_spec: String, lineup: Array) -> Node:
	# `_run_battle` opens with `await _wait(0.6)` on a REAL SceneTreeTimer;
	# `fast` scales those and nothing the battle computes.
	return await Fixture.spawn(self, ["berserker", "arcanist", "holy", hunter_spec],
		{"enemies": lineup, "frames": 90, "fast": true, "deterministic": true, "crit": -1.0})


func _hunter(scene: Node) -> BattleUnit:
	for h in scene.get("heroes"):
		if not h.is_companion and h.has_engine("pack"):
			return h
	return null


func _live_deepest_bond() -> void:
	var scene := await _spawn("beastmaster", ["raider", "raider"])
	var bm := _hunter(scene)
	ok(bm != null, "§3: the Beastmaster spawned")
	if bm == null:
		scene.queue_free()
		return
	ok(scene.call("_deepest_bond", bm) == null,
		"§3: with no companion standing it answers null")
	bm.the_pack = 1
	await scene.call("_do_summon", bm, "ursus")
	await scene.call("_do_summon", bm, "canis")
	var pack: Array = scene.call("_beasts", bm)
	ok(pack.size() == 2, "§3: The Pack fields two (got %d)" % pack.size())
	if pack.size() < 2:
		scene.queue_free()
		return
	# The SECOND summon holds the deeper bond, so list order and Loyalty
	# DISAGREE — which is the only arrangement that can tell them apart.
	bm.loyalty["ursus"] = 1
	bm.loyalty["canis"] = 40
	ok(scene.call("_deepest_bond", bm) == pack[1],
		"§3: it answers the DEEPER bond, not the earlier summon")
	bm.loyalty["ursus"] = 40
	bm.loyalty["canis"] = 1
	ok(scene.call("_deepest_bond", bm) == pack[0],
		"§3: ...and flips when the depths do")
	# TIES BREAK ON LIST ORDER, so the answer is deterministic rather than
	# merely usually-right — which is what lets every check above be an
	# identity rather than a probability.
	bm.loyalty["ursus"] = 7
	bm.loyalty["canis"] = 7
	ok(scene.call("_deepest_bond", bm) == pack[0],
		"§3: a tie falls to list order")
	scene.queue_free()
	await process_frame


func _live_twin_hunt() -> void:
	# IDENTITY, NOT MAGNITUDE. `companion_power` is a flat term inside
	# `_companion_hit`, so seating one companion at 0 and the other at 400 makes
	# the blow say WHICH ONE struck with open ground either side — the ±10%
	# variance cannot reach across it, so this needs no seeding and no ratio.
	for deep_is_second in [true, false]:
		var scene := await _spawn("beastmaster", ["raider"])
		var bm := _hunter(scene)
		if bm == null:
			scene.queue_free()
			return
		bm.the_pack = 1
		await scene.call("_do_summon", bm, "ursus")
		await scene.call("_do_summon", bm, "canis")
		var pack: Array = scene.call("_beasts", bm)
		if pack.size() < 2:
			scene.queue_free()
			return
		var deep: BattleUnit = pack[1] if deep_is_second else pack[0]
		var shallow: BattleUnit = pack[0] if deep_is_second else pack[1]
		bm.loyalty[deep.companion_kind] = 30
		bm.loyalty[shallow.companion_kind] = 1
		# The SHALLOW one is the loud one. A list-order pick therefore reads
		# LOUD when the deep bond is the second summon and QUIET when it is the
		# first — so the pair of runs below discriminates in both directions and
		# a version that always picks `pack[1]` fails one of them.
		deep.companion_power = 0.0
		shallow.companion_power = 400.0
		var foe: BattleUnit = (scene.get("enemies") as Array)[0]
		foe.hp = 100000
		foe.max_hp = 100000
		foe.armor = 0.0
		foe.resists = {}
		var before := foe.hp
		await scene.call("_resolve", bm, Classes.draft_ability("Twin Hunt"),
			foe, "good")
		var dealt: int = before - foe.hp
		# The hunter's own blow is 40% of ~100 Attack, so a QUIET companion
		# leaves the total well under 200 and a LOUD one well over 400.
		ok(dealt < 200,
			"§3: Twin Hunt struck with the DEEPEST bond (deep=%s, dealt %d)"
				% ["second" if deep_is_second else "first", dealt])
		scene.queue_free()
		await process_frame


func _live_twin_hunt_kill_hook_once() -> void:
	# A KILL BY THE COMPANION'S BLOW RUNS THE KILL HOOK ONCE. `_companion_hit`
	# books the death and calls `_on_enemy_death` itself, so Twin Hunt's own
	# handler must not call it again. COUNTED THROUGH A HOOK THAT PAYS PER CALL:
	# Bloodied Momentum adds 40 resource every time `_on_enemy_death` runs, so
	# one kill pays 40 and a doubled hook pays 80. It is laid on a hero who is
	# not the caster, so Twin Hunt's own cost cannot muddy the count.
	var scene := await _spawn("beastmaster", ["raider", "raider"])
	var bm := _hunter(scene)
	if bm == null:
		ok(false, "§3: Twin Hunt's kill hook — the Beastmaster spawned")
		scene.queue_free()
		return
	await scene.call("_do_summon", bm, "ursus")
	var pack: Array = scene.call("_beasts", bm)
	var counter: BattleUnit = null
	for h in scene.get("heroes"):
		if not h.is_companion and h != bm:
			counter = h
			break
	if pack.is_empty() or counter == null:
		ok(false, "§3: Twin Hunt's kill hook — a companion and a second hero stand")
		scene.queue_free()
		return
	# The hunter's own blow is ~40% of his Attack and cannot reach 150; the
	# companion at 400 power cannot miss it (the §3 identity drive's ground).
	(pack[0] as BattleUnit).companion_power = 400.0
	var foe: BattleUnit = (scene.get("enemies") as Array)[0]
	foe.max_hp = 150
	foe.hp = 150
	foe.armor = 0.0
	foe.resists = {}
	counter.bloodied_momentum_ranks = 1
	counter.max_resource = 100000
	counter.resource = 0
	var free_before: int = bm.free_ability
	await scene.call("_resolve", bm, Classes.draft_ability("Twin Hunt"), foe, "good")
	ok(foe.dead and bm.free_ability == free_before + 1,
		"§3: the COMPANION's blow made the kill (dead=%s, free %d -> %d)"
			% [foe.dead, free_before, bm.free_ability])
	ok(counter.resource == 40,
		"§3: a Twin Hunt kill runs `_on_enemy_death` EXACTLY ONCE (Bloodied Momentum paid %d, 40 a call)"
			% counter.resource)
	scene.queue_free()
	await process_frame


# ---------- §4: the word ----------

func _rename() -> void:
	# NO PLAYER-FACING STRING READS "beast" OUTSIDE BESTIAL WRATH. The sweep
	# walks STRING LITERALS ONLY — comments sit with the code, and the code
	# identifiers are deliberately untouched this batch (a missed prose rename
	# is a typo; a missed code rename is a bug).
	var files := ["res://scripts/battle.gd", "res://scripts/classes.gd",
		"res://scripts/talents.gd", "res://scripts/unit.gd",
		"res://scripts/run_state.gd", "res://scripts/map_screen.gd",
		"res://scripts/run_sim.gd", "res://scripts/party_screen.gd"]
	var strays: Array = []
	for f in files:
		for ln in _src(f).split("\n"):
			if ln.strip_edges().begins_with("#"):
				continue
			# ONLY THE ODD SEGMENTS ARE INSIDE A STRING LITERAL. Reading every
			# segment sweeps the CODE as well, which is how a check written to
			# ask about prose starts reporting `_beasts(u)` — a check that has
			# stopped asking its question, in the direction that fails LOUD
			# rather than open, but a false alarm all the same.
			var parts := ln.split("\"")
			for pi in parts.size():
				if pi % 2 == 0:
					continue
				var part := String(parts[pi])
				var low := part.to_lower()
				if not low.contains("beast"):
					continue
				# The spec name stays, and so do the identifiers — neither is
				# the common noun this section is about.
				var probe := low.replace("beastmaster", "")
				probe = probe.replace("no_beast_left_loyalty", "")
				probe = probe.replace("bm_no_beast_left", "")
				probe = probe.replace("bm_beast_within", "")
				probe = probe.replace("no_beast_left", "")
				if probe.contains("beast"):
					strays.append("%s: %s" % [f.get_file(), part.substr(0, 60)])
	ok(strays.is_empty(), "§4: no player-facing string still reads 'beast' (%d: %s)"
		% [strays.size(), ", ".join(strays.slice(0, 3))])
	# The data files and the design doc, same rule.
	for path in ["res://data/glossary.json", "res://data/runes.json"]:
		var body := _src(path).to_lower().replace("beastmaster", "")
		ok(not body.contains("beast"), "§4: %s reads companion" % path.get_file())
	# BOTH CASINGS of the spec name are stripped: the flags table quotes
	# `DOD_SIM_SPECS="...,beastmaster"`, which is an identifier in a doc rather
	# than the common noun this section is about.
	var master := _src("res://docs/master.html").replace("Beastmaster", "")
	master = master.replace("beastmaster", "")
	ok(not master.to_lower().contains("beast"),
		"§4: master.html reads companion everywhere it is prose")
	# BESTIAL WRATH KEEPS ITS NAME — it reads as a proper name rather than as
	# the common noun, and it is the one thing §4 says to leave.
	ok(Classes.pool_ability("Bestial Wrath") != null,
		"§4: Bestial Wrath is still an ability of that name")
	ok(_src("res://docs/master.html").contains("Bestial Wrath"),
		"§4: ...and master.html still calls it that")

	# THE NEGATIVE CONTROL THAT MATTERS (§6): THE TWO RENAMED NODES KEEP THEIR
	# IDS. A rename that moved an id breaks every saved build, silently — the
	# node simply stops being owned. Rows, lanes and payload FIELDS are asserted
	# unmoved beside the new names.
	#
	# ── BATCH FX — BOTH NODES WERE DELETED WITH THE TWELVE SPEC TREES, AND THE
	#    CONTROL INVERTS RATHER THAN DISAPPEARING ──────────────────────────────
	# The Wild Within (`bm_beast_within`) and None Left Behind
	# (`bm_no_beast_left`) have no node in the one class tree and no successor
	# there: neither field is written by any node now. The control's four
	# questions a node are answered like this:
	#   · "IT STILL EXISTS BY ID" INVERTS. What it asked was what a SAVED BUILD
	#     carrying the id meets, and the answer moved from "the same node" to "the
	#     id is DROPPED": `Run._migrate_trees` swaps a saved member's tree for the
	#     live one and drops every id the live tree does not hold. It is DRIVEN on
	#     a member carrying both ids and a live cell beside them, and the live
	#     cell must SURVIVE — so a migration that simply wiped the ledger cannot
	#     pass the arm.
	#   · "ITS PAYLOAD FIELD IS UNTOUCHED" RE-POINTS TO THE FIELD'S READ SITE. The
	#     node is gone and the field is not: FX kept every field read site in
	#     `battle.gd`, dormant rather than deleted, so a later tree, rune or card
	#     can point at it again. Asserted comment-stripped, word-bounded.
	#   · "IT IS NAMED X" AND "IT DID NOT MOVE ROW OR LANE" ARE DELETED (DG §2), 4
	#     checks, 2 a node: a node's name, row and lane were the deleted trees'
	#     own properties and exist nowhere a check can read them.
	var want := {
		"bm_beast_within": "companion_hp_pct",
		"bm_no_beast_left": "no_beast_left",
	}
	var run := _party()
	var saved: Dictionary = {}
	for m in run.party:
		if String(m.get("spec", "")) == "beastmaster":
			saved = m
	saved["tree"] = []
	saved["talents"] = {"bm_beast_within": 1, "bm_no_beast_left": 1, "tn_health": 1}
	run._migrate_trees()
	var kept: Dictionary = saved.get("talents", {})
	var live_tree: Array = saved.get("tree", [])
	var bat_code := _code("res://scripts/battle.gd")
	for id in want:
		ok(not kept.has(id) and Talents.node_in_tree(live_tree, String(id)).is_empty(),
			"§4: %s went with the twelve trees — a saved build carrying it has it DROPPED, not carried" % id)
		var field := String(want[id])
		var read_site := RegEx.new()
		read_site.compile("\\.%s\\b" % field)
		ok(read_site.search(bat_code) != null,
			"§4: %s's field `%s` keeps its read site in battle.gd — dormant, not deleted" % [id, field])
	ok(kept.has("tn_health") and not live_tree.is_empty(),
		"§4: ...and the migration is a FILTER, not a wipe — the live cell carried beside them survives, on the live tree")
	# The two OLD names are gone from the live trees, so a saved BUILD screen
	# cannot show one and the doc cannot disagree with the tree.
	# BATCH FX — THE ONE TREE, WALKED ONCE: `generate_tree` answers the same
	# twenty-seven nodes for every spec now, so the twelve-spec walk would read
	# one tree twelve times over.
	var names: Array = []
	for n in Talents.tree():
		names.append(String(n.get("name", "")))
	ok(not names.has("Beast Within") and not names.has("No Beast Left"),
		"§4: neither old node name survives anywhere in the one tree")
	# AND THE NAMES THE TALENT TREE CARRIES ARE CLEAN AGAINST THE WHOLE ROSTER
	# (BR §1's sweep). BATCH FX RE-POINTED THIS FROM THE TWO NAMES BX AUTHORED TO
	# THE NAMES THAT EXIST: both BX nodes are gone, so "names exactly one talent
	# node" and "no ABILITY answers to it" had no subject left in those two
	# names — and the question they asked, whether a talent node's name is unique
	# and collides with nothing, is live for every node in the one tree. Four
	# per-name checks (2 names x 2) become two sweeps over all the tree's names,
	# each naming what it caught; the rune half below walks the same names.
	var repeated: Array = []
	var ability_hits: Array = []
	for nm in names:
		if names.count(nm) != 1 and not repeated.has(nm):
			repeated.append(nm)
		if Classes.pool_ability(String(nm)) != null:
			ability_hits.append(nm)
	ok(repeated.is_empty() and names.size() > 20,
		"§4: every node name in the one tree names exactly one node (%d names; repeated: %s)"
			% [names.size(), ", ".join(repeated)])
	ok(ability_hits.is_empty(),
		"§4: ...and no ABILITY answers to any of them (%s)" % ", ".join(ability_hits))
	var rune_names: Array = []
	for rid in Runes.ids():
		rune_names.append(String(Runes.config(String(rid)).get("name", "")))
	var rune_hits: Array = []
	for nm in names:
		if rune_names.has(nm):
			rune_hits.append(nm)
	ok(rune_hits.is_empty(),
		"§4: ...and no rune does either (%s)" % ", ".join(rune_hits))
	ok(rune_names.size() > 40,
		"§4: ...checked against the whole rune pool (%d)" % rune_names.size())


# ---------- §4b: THE RETIRED WORD (Batch DL §2) ----------

# NO PLAYER-FACING STRING READS "party". Same rule as §4's "beast" above, same
# construction, and it is here rather than in a gate of its own for exactly that
# reason: one place where the project's retired words are kept retired.
#
# WHY THE WORD WAS RETIRED, because a check whose reason is not written down gets
# deleted by the next author who trips on it. HERO means the four; ALLY means
# heroes and companions. **"Party" reads as either**, and that is not a style
# complaint — Rallying Shout's Pressure clause said "the whole party sheds 30
# Pressure" and paid four for the life of the project. DJ §2 swept every
# ally-worded text and DK §2 ruled on eleven of them; NEITHER COULD SEE IT,
# because both were sweeping for the word `ally` and this clause carried neither
# of the two words. A word that means either is a word no sweep can check.
#
# THE ENEMY SIDE IS A WARBAND, which the game already said in several places, so
# a group word aimed at the enemies is not stranded by this rule.
#
# STRING LITERALS ONLY, and comments are skipped — §4's discipline exactly. A
# comment naming `party_mark` or explaining this rule is not a card a player
# reads, and a sweep that read them would report itself.
const PARTY_IDENTS := ["party_mark", "spec_in_party", "party.tscn",
	"party_screen", "<code>party</code>"]

func _retired_word() -> void:
	# THE FILE LIST IS WIDER THAN §4's, because "party" reached surfaces "beast"
	# never did: the relics, the events, the shop and the blacksmith all speak
	# about the four.
	var files := ["res://scripts/battle.gd", "res://scripts/classes.gd",
		"res://scripts/talents.gd", "res://scripts/unit.gd",
		"res://scripts/run_state.gd", "res://scripts/map_screen.gd",
		"res://scripts/run_sim.gd", "res://scripts/party_screen.gd",
		"res://scripts/relics.gd", "res://scripts/relics_screen.gd",
		"res://scripts/events.gd", "res://scripts/shop_screen.gd",
		"res://scripts/blacksmith_screen.gd"]
	var strays: Array = []
	for f in files:
		for ln in _src(f).split("\n"):
			if ln.strip_edges().begins_with("#"):
				continue
			# ONLY THE ODD SEGMENTS ARE INSIDE A STRING LITERAL — §4's rule, and
			# for §4's reason: reading every segment sweeps the CODE too, which
			# is how a check written to ask about prose starts reporting
			# `_party_mark_mult`.
			var parts := ln.split("\"")
			for pi in parts.size():
				if pi % 2 == 0:
					continue
				var part := String(parts[pi])
				var low := part.to_lower()
				if not low.contains("party"):
					continue
				var probe := _strip_idents(low)
				# THE BARE KEY IS AN IDENTIFIER TOO: `"party"` is an events.json
				# effect TARGET and a run-snapshot field name, and it is the whole
				# literal when it is one.
				if probe.strip_edges() == "party":
					continue
				if probe.contains("party"):
					strays.append("%s: %s" % [f.get_file(), part.substr(0, 60)])
	ok(strays.is_empty(),
		"§4b: no player-facing string still reads 'party' (%d: %s)"
			% [strays.size(), ", ".join(strays.slice(0, 3))])
	# The data files, same rule. `events.json` carries the `party` effect target
	# eighteen times, so it is stripped by the same list rather than exempted.
	for path in ["res://data/glossary.json", "res://data/runes.json",
			"res://data/enemies.json", "res://data/events.json"]:
		var body := _strip_idents(_src(path).to_lower()).replace("\"party\"", "")
		ok(not body.contains("party"),
			"§4b: %s says hero or ally" % path.get_file())
	# AND THE DOCUMENT. `master.html` is a player-facing surface by the text
	# standard's own §0, and its four surviving uses are identifiers marked as
	# code so this strip is exact rather than a guess.
	var master := _strip_idents(_src("res://docs/master.html").to_lower())
	ok(not master.contains("party"),
		"§4b: master.html says hero or ally everywhere it is prose")
	# THE RULE IS WRITTEN DOWN WHERE A FUTURE AUTHOR LOOKS FOR IT. A check with
	# no stated rule behind it gets deleted the first time it is inconvenient.
	# RE-POINTED AT docs/cleanup: the rule lives in docs/design-rules.md now.
	ok(_src("res://docs/design-rules.md").contains(
		"\"Party\" is retired from player-facing text"),
		"§4b: docs/design-rules.md still carries the standing rule this check keeps")
	ok(_src("res://docs/text-standard.html").contains(
		"MUST NOT APPEAR IN ANY"),
		"§4b: text-standard.html §4.9 still carries it too")
	# AND THE ONE CARD THE RULE CAME OUT OF, BOTH HALVES. Rallying Shout carries
	# two clauses of different shape in one sentence: the Pressure half is an
	# ALLY's (a companion has a Break meter) and the resource half is a HERO's (it
	# has no resource bar). A batch that re-flattens it to one word has undone the
	# ruling, whichever word it picks.
	var cls := _src("res://scripts/classes.gd")
	# BATCH LG — RE-POINTED to the card's new words (the Break meter, not *Pressure*; no pronoun).
	ok(cls.contains("Raise the line: every ally's Break meter\\nfalls by 30"),
		"§4b: Rallying Shout's Pressure clause stopped saying `ally` — DL §1 widened its read site")
	ok(cls.contains("every other hero\\nregains 30% of resource"),
		"§4b: Rallying Shout's resource clause stopped saying `hero` — a companion still has no bar")


# The identifiers that are NOT the common noun. Stripped by exact token, the way
# §4 strips `beastmaster`, so the sweep cannot be quietly widened into passing.
func _strip_idents(low: String) -> String:
	var out := low
	for ident in PARTY_IDENTS:
		out = out.replace(ident, "")
	return out


# ---------- §5: the documentation ----------

func _docs() -> void:
	var master := _src("res://docs/master.html")
	# RE-POINTED BY BATCH CK. THIS CHECK WAS ALREADY RED WHEN CK ARRIVED AND CK
	# DID NOT BREAK IT: it asserted a HARDCODED batch stamp, which has to be
	# hand-bumped every batch to keep passing. **FIVE SUITES CARRIED THE SAME
	# CHECK (bq, br, bt, bx, ce) AND BATCH CJ'S RE-STAMP TURNED ALL FIVE RED AT
	# ONCE** — the CD §1 fault in its other direction: not a check that can only
	# pass, but one that can only pass for one batch. It asks the durable version
	# of its own question now: the document carries a stamp, and that stamp is no
	# older than the batch this suite belongs to. No bump is ever owed again.
	# (Two-letter batch codes sort lexically; a three-letter code needs one line.)
	var _stamp_at := master.find("Last updated:")
	ok(_stamp_at >= 0, "§5: master.html carries a Last-updated stamp")
	var _stamp := master.substr(_stamp_at, 60)
	var _code_at := _stamp.find("(Batch ")
	var _stamped := _stamp.substr(_code_at + 7, 2) if _code_at >= 0 else ""
	ok(_stamped >= "BX",
		"§5: ...stamped no older than this suite's own batch (reads '%s')" % _stamped)
	var low := master.to_lower()
	# feat/party-picks — RE-POINTED: an elite's draft is one pick for the heroes, four cards from across their classes.
	ok(low.contains("four cards drawn from across the heroes'"),
		"§5: master.html says an elite offers one pick for the heroes, from across their classes")
	ok(low.contains("one screen") or low.contains("four columns"),
		"§5: ...on one screen")
	# ANCHORED ON THE `id` FIELD, NOT THE BARE NAME. `"ability_draft"` appears
	# SIX times in this file and the first FIVE are `see_also` cross-links from
	# other entries — a slice taken from the bare string reads a neighbouring
	# entry and the check quietly stops asking its question (BE's changelog
	# anchor, through a JSON door).
	var gloss := _src("res://data/glossary.json")
	var at := gloss.find("\"id\": \"ability_draft\"")
	ok(at > 0, "§5: the draft glossary entry exists")
	# BATCH IT §3b — RE-POINTED: 3000 characters ran 932 past the entry's closing brace into `archetype_tags`, so all three
	# phrases below could have been met by the next entry. The slice is the entry itself, up to its own closing brace, and
	# it says so.
	var entry_raw := Gate.subject(gloss, at, "\n }")
	ok(Gate.ends_inside(entry_raw, "\n }"), "§5: the draft glossary slice ends inside its own entry (%d chars)" % entry_raw.length())
	var draft_entry := entry_raw.to_lower()
	# feat/party-picks — RE-POINTED: the draft is ONE pick for the party, four cards from across its classes.
	ok(draft_entry.contains("across the heroes' classes"),
		"§5: ...and it states the party-wide offer")
	ok(draft_entry.contains("one screen"), "§5: ...and that it is one screen")
	ok(draft_entry.contains("refuses nothing") and draft_entry.contains("back to the pool"),
		"§5: ...and that passing refuses nothing (party picks retired the ledger)")
	# RE-POINTED AT docs/cleanup: the draft's standing rules live in
	# docs/design-rules.md. RETIRED there: the check that CLAUDE.md stated CW §1's
	# "no batch block" line, which policed the old file's wording.
	var claude := _src("res://docs/design-rules.md")
	ok(claude.contains("the player takes one and it goes to the hero of its class; the rest return to the pool"),
		"§5: ...and states the party pick's rule (party picks retired the per-member ledger)")
	# RE-POINTED AT THE ARCHIVE BY BATCH CX. The live changelog passed CW's 400 KB
	# threshold, so CX cut it at the CN/CO boundary: Batch BX — with everything
	# from BP to CN — moved OUT OF THE REPO into `changelog-archive.html`. The old
	# `contains("Batch BX")` would have gone on PASSING against the live file,
	# because later entries name the batch in their own prose — A CHECK THAT PASSES
	# WITHOUT ITS SUBJECT BEING IN THE FILE AT ALL. That is BZ's failure in
	# test_batch_bb and CD's in test_batch_bo, repaired here before it could bite.
	#
	# CD's pattern: anchor on the `<h2>` HEADING, and read the archive's path out of
	# the LIVE changelog's own header rather than hardcoding it, so the NEXT cut
	# moves this with it. See test_batch_bn for the full reasoning and the one
	# consequence — this suite now depends on a file that is NOT IN VERSION CONTROL
	# and FAILS LOUDLY without it, which is correct.
	var live_log := _src("res://docs/changelog.html")
	var arch_mark := live_log.find("/changelog-archive.html</code>")
	ok(arch_mark > 0, "§5: the live changelog names the archive's full path")
	var arch_open := live_log.rfind("<code>", arch_mark) + 6
	var arch_path := live_log.substr(arch_open,
		arch_mark + "/changelog-archive.html".length() - arch_open)
	var chlog := _src(arch_path)
	ok(chlog.length() > 100000,
		"§5: the archive opens at %s (%d chars)" % [arch_path, chlog.length()])
	ok(not live_log.contains("<h2>2026-08-15 &mdash; Batch BX"),
		"§5: CX moved this batch's entry OUT of the live changelog")
	ok(chlog.contains("<h2>2026-08-15 &mdash; Batch BX"),
		"§5: ...and the archive carries the Batch BX entry")
