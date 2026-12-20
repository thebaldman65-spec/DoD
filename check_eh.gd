# BATCH EH — THE THIRD TIER, AND A SWEEP FOR PRECEDENT THAT WAS NEVER TRUE.
#
#   §1  the award chain's two tiers, DRIVEN LIVE on real zone bosses (three arms)
#   §2  every class's depth across both tiers, under a FULLY-HELD loadout, per engine set held
#   §3  the three things EG left on the record, re-derived rather than quoted
#   §4  the `master.html` sweep — is any useful subset mechanically checkable?
#
# **WHY §1 DRIVES A BATTLE INSTEAD OF READING THE CHAIN.** EA's own gate says
# it: the defect the chain exists to close was not a weak grant, it was
# SILENCE — `award_ability_pick` returned false and `_award_ability_picks`
# skipped the hero, so a boss died and the victory card said nothing about
# them. A third tier that resolved correctly and announced nothing would pass
# every static check in this project: the roller is right, the filter is right,
# the chain order is right, and the card stays quiet. **§1 empties two pools on
# four real heroes, resolves a real zone boss, and reads the announcement off
# the end card's own Label** — and it reads the QUEUED OFFER back to prove the
# card that was paid came from the tier the arm was set up to reach, because an
# announcement alone cannot tell the tiers apart.
#
# AND IT IS THREE ARMS RATHER THAN ONE, BECAUSE THE ORDER IS THE RULING. A
# chain that reached the class-wide pool FIRST would pay a weaker card on every
# award and would satisfy any arm that only asked "did something arrive".
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_eh.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

const SCRATCH_PROFILE := "user://profile_check_eh.json"

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	seed(20260831)
	Profile.save_path = SCRATCH_PROFILE
	Profile.loaded = false
	Profile.data = {}

	print("BATCH EH — THE THIRD TIER, AND A SWEEP FOR PRECEDENT THAT WAS NEVER TRUE")
	_s2_depth_fully_held()
	_s3_the_record()
	_s4_sweep_instrument()
	await _s1_chain_live()

	if FileAccess.file_exists(SCRATCH_PROFILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SCRATCH_PROFILE))
	_g.report(self)


# ── §1 — THE CHAIN'S THREE TIERS, ON REAL ZONE BOSSES ───────────────────────
# ARM A holds nothing: the offer must come out of the SPEC BOSS pool.
# ARM B holds the whole boss pool: the offer must come out of the SPEC DRAFT
#   pool, which is EA's tier and is asserted here so a repair to the third tier
#   cannot quietly swallow the second.
# ARM C holds both: the offer must come out of the CLASS-WIDE pool, the award
#   must be OWED, and the victory card must NAME the hero. **This is the arm
#   the batch exists for, and it is the one a static check cannot make.**
#   **BATCH HJ — ARM C IS THE LAST LIVE TIER NEARLY DRY** (below).
func _s1_chain_live() -> void:
	print("\n§1 — the award chain's two tiers, driven on real zone bosses")
	var run: Node = root.get_node("/root/Run")
	var party := ["swordmaster", "cryomancer", "inquisitor", "mystic"]
	# **BATCH GP — THREE ARMS FOR TWO TIERS, AND THAT IS DELIBERATE.** The pool
	# merge put the spec draft pool and the class-wide pool into one, so B and C
	# now read the SAME tier — B with the class pool untouched, C with the
	# hero's own lineage shelf held as well. C is what EH §1's third tier was
	# for: the arm where the cards a hero's lineage could reach are gone and the
	# award must still pay. It pays out of the sibling lineages' shelves now
	# instead of out of a tier of its own.
	# **BATCH HJ — RE-POINTED ONTO THE TWO LIVE TIERS.** "The lineage's reach is
	# gone" was a tier GP deleted: a hero draws his class's one pool, so holding
	# his own shelf leaves the tier nearly whole and C read exactly what B read.
	# What EH's third tier was FOR — the LAST tier pays when everything above it
	# is dry, and pays what it has — is asked of the last live tier now: C holds
	# the boss pool and every card the class tier can offer him but TWO, so the
	# award must still pay, be announced, and offer those two, which is the
	# fill-short rule on the tier a hero ends on.
	await _arm(run, "A", party, false, false, "spec boss pool")
	await _arm(run, "B", party, true, false, "CLASS pool")
	await _arm(run, "C", party, true, true, "CLASS pool, all but two of what it can offer held")


# ONE ARM. `hold_boss` and `hold_draft` say which pools the party walks in
# holding, which is the only thing that differs between the three — a shared
# body rather than three copies, so an assertion added to one is added to all.
# It returns nothing (`-> void`): §3b's rule is about functions that RETURN a
# corpus, and this reads three ability families.
func _arm(run: Node, arm: String, party: Array, hold_boss: bool,
		hold_draft: bool, expect: String) -> void:
	var scene: Node = await Gate.spawn(self, party)
	ok(Gate.flags_are_inert(scene),
		"§1%s: the fixture's headless premise still holds" % arm)
	run.zone_bosses_cleared = 0
	for m in run.party:
		var sp := String(m["spec"])
		var held: Array = []
		if hold_boss:
			held.append_array(Classes.boss_pool(Classes.class_of_spec(sp)))  # LS: the class's
		if hold_draft:
			# BATCH HJ — every card the class tier can offer him, but two. It held
			# the lineage's own shelf until HJ (the tier GP deleted, above).
			var can: Array = Classes.offerable(
				Classes.draft_pool(Classes.class_of_spec(sp)), run.held_engines(m))
			held.append_array(can.slice(0, maxi(can.size() - 2, 0)))
		m["bm_abilities"] = held.duplicate()
		m.erase("bm_equipped")
		m["bm_candidates"] = []
		m["bm_picks_owed"] = 0
	# THE ARM'S PREMISE, ASSERTED BEFORE IT IS DRIVEN. An arm whose earlier
	# tiers are not actually dry proves nothing about the tier it names.
	for m2 in run.party:
		var sp2 := String(m2["spec"])
		ok((run.roll_spec_ability_offer(m2) as Array).is_empty() == hold_boss,
			"§1%s: %s's boss pool is not in the state the arm requires" % [arm, sp2])
		# BATCH GP — the fallback reads the CLASS pool, which holding one
		# lineage shelf can no longer empty: the premise for arm C is that the
		# lineage's own cards are gone, not that the tier is dry.
		ok(not (run.roll_draft_fallback_offer(m2) as Array).is_empty(),
			"§1%s: %s's class draft pool is dry — the arm cannot be read" % [arm, sp2])
	scene.call("_resolve_boss", 120, false)
	await process_frame

	# (1) THE ANNOUNCEMENT, OFF THE CARD'S OWN LABEL.
	var txt := _label_text(scene, "NEW ABILITY")
	ok(txt != "",
		"§1%s: the victory card does not announce the award — this is the SILENCE the chain exists to end" % arm)
	for m3 in run.party:
		ok(txt.contains(String(scene.call("_hero_label", m3))),
			"§1%s: the card does not name the %s" % [arm, m3["spec"]])
		ok(int(m3.get("bm_picks_owed", 0)) == 1,
			"§1%s: %s was not owed the pick the card just promised" % [arm, m3["spec"]])

	# (2) AND THE CARD THAT WAS PAID CAME OUT OF THE TIER THIS ARM REACHES.
	# The announcement cannot tell the tiers apart; the queued offer can.
	for m4 in run.party:
		var sp4 := String(m4["spec"])
		var q: Array = m4.get("bm_candidates", [])
		ok(q.size() == 1 and (q[0] as Array).size() > 0,
			"§1%s: %s's offer was never queued" % [arm, sp4])
		if q.size() != 1:
			continue
		var wanted: Array = Classes.boss_pool(Classes.class_of_spec(sp4))  # LS: the class's
		if hold_boss:
			wanted = Classes.draft_pool(Classes.class_of_spec(sp4))
		var stray: Array = []
		for n in q[0]:
			if not wanted.has(String(n)):
				stray.append(String(n))
		ok(stray.is_empty(),
			"§1%s: %s was paid %s, which is not in the %s the arm reaches" % [
				arm, sp4, stray, expect])
		# **THE OFFER IS THREE, OR IT IS EVERYTHING THE TIER HAD.** Written as
		# a full three first and repaired to intent: the Devout's boss pool is
		# TWO cards, so arm A's tier fills SHORT — which is AP §3's shipped rule
		# ("fill short rather than pad with repeats") doing exactly its job, not
		# a defect. Asserting a flat 3 would have made the one spec this whole
		# thread was written for the one spec the gate could not measure.
		# **BATCH HJ — WHAT THE TIER HAD IS WHAT IT CAN OFFER HIM.** Both tiers ask
		# the offer door (`Classes.offerable`, the boss since HE §3), so a card that
		# reads an engine he does not hold, or a companion he has dismissed, is not
		# one the tier had for him; this counted the raw pool until HJ, and the day
		# a hero stands without an engine the rule's own fill-short read as a defect.
		var left := 0
		for w in Classes.offerable(wanted, run.held_engines(m4)):
			if not (m4["bm_abilities"] as Array).has(String(w)):
				left += 1
		ok(int((q[0] as Array).size()) == mini(3, left),
			"§1%s: %s was offered %d cards out of a tier holding %d — the offer is neither full nor short-by-the-rule" % [
				arm, sp4, int((q[0] as Array).size()), left])
	print("    %s: %s → %s offered %s" % [arm, expect,
		run.party[0]["spec"], run.party[0].get("bm_candidates", [[]])[0]])
	scene.queue_free()
	await process_frame
	await process_frame


# BATCH LK §1 — the victory card is rows (a label and its line in a two-column grid), read by the fixture's one reader,
# `Gate.card_lines`: the first text holding the needle, a row read as *LABEL: line*, so the announcement is still read
# off the card's own words, label and line together.
func _label_text(n: Node, needle: String) -> String:
	for t in Gate.card_lines(n):
		if String(t).contains(needle):
			return String(t)
	return ""


# ── §2 — EVERY CLASS'S DEPTH ACROSS BOTH TIERS, FULLY HELD ──────────────────
# **DERIVED THROUGH THE LIVE ROLLERS RATHER THAN OFF A TABLE.** `check_ea` §1
# measures the depth arithmetically and asserts the LOADOUT bound; this asks
# the same question of the functions themselves, on a member dict built to the
# worst case the brief names — a hero who holds his entire boss pool AND his
# entire lineage shelf. A table can be right about a pool the code no longer
# reads; a roller cannot.
#
# **BATCH GP — TWO TIERS, AND THE WORST CASE IS THE SAME QUESTION.** The pool
# merge made the second tier the whole class pool, so holding a lineage shelf no
# longer empties it: the fallback pays out of the sibling lineages' shelves and
# the class-wide cards together. **AND IT STATES THE ANSWER PLAINLY, WHICH IS
# THE HALF THE BRIEF ASKED FOR.** Under a fully-held loadout the fallback pays a
# full three to every class × engine seat (BATCH HJ; it was every one of the twelve
# lineages until the loadout was re-derived below). Under a fully-held POOL — the same hero
# having also taken every card of his class — the chain pays nothing, and that
# state is REACHABLE rather than impossible. It is asserted in both directions,
# because "this tier closes the table" is exactly the shape of claim EA made
# about the one before it and had to give back a batch later.
func _s2_depth_fully_held() -> void:
	print("\n§2 — every class's depth across both tiers, under a fully-held loadout, per engine set held")
	var run: Node = root.get_node("/root/Run")
	# The LAST rung of the slot ladder: the most a loadout can carry.
	var cap: int = int(run.ABILITY_SLOTS_BY_BOSS[run.ABILITY_SLOTS_BY_BOSS.size() - 1])
	var paid_all := 0
	var seats := 0
	var starved := 0
	for cls in Classes.SPEC_IDS:
		var wide: Array = Classes.draft_pool(String(cls))
		for spec in Classes.SPEC_IDS[cls]:
			# `key` IS THE CLASS AND IT IS NOT OPTIONAL: `owned_ability_names`
			# reaches `Runes.kit_names`, which builds the hero's config from it.
			# A member without one throws rather than measuring a shallower
			# pool, which is the failure mode worth having.
			var m := {"key": String(cls), "spec": spec, "bm_abilities":
				Classes.boss_pool(String(cls)).duplicate()
				+ Classes.spec_draft_pool(spec).duplicate()}
			var t1: Array = run.roll_spec_ability_offer(m)
			ok(t1.is_empty(), "§2: %s's boss tier is not dry under a fully-held loadout" % spec)
			# AND THE STATE THE FALLBACK DOES *NOT* CLOSE.
			var m2 := {"key": String(cls), "spec": spec, "bm_abilities":
				(m["bm_abilities"] as Array).duplicate() + wide.duplicate()}
			var t2b: Array = run.roll_draft_fallback_offer(m2)
			ok(t2b.is_empty(),
				"§2: %s's class tier still pays a hero who holds every card in it — the filter is not reading the pool" % spec)
			if t2b.is_empty():
				starved += 1
			print("    %-13s holding its boss pool → the boss tier offers %d; +the whole class pool held → the class tier offers %d" % [
				spec, t1.size(), t2b.size()])
		# **BATCH HJ — THE CLASS TIER'S THREE IS ASKED PER CLASS × ENGINE SET, NOT PER
		# LINEAGE.** It was asked of each lineage holding "its boss pool AND its own
		# SHELF" — EH's worst case while the shelf was a tier of its own. GP made the
		# shelves one pool, so a hero's shelf is only where his cards were authored,
		# and his loadout can be full of ANY of them; and the tier asks the engine
		# gate, so what drains it is what the door would have offered him. **The
		# fully-held LOADOUT is his loadout full of the cards the tier can offer him**
		# — the cap less the slots he opens using, with the engines he holds (the
		# pet a dismisser loses frees one) — for every set of engines a hero of the
		# class can hold slotted, each driven through the live roller on a hero who
		# took a spine (no lineage, awakened), the seat the tier cannot tell apart
		# from any other: the tier reads his class and his engines, never a lineage.
		for held in Gate.engine_sets(Classes.class_engines(String(cls)), int(run.ENGINE_SLOTS)):
			seats += 1
			var slotted: Array = []
			for pid in held:
				var rune: Dictionary = Runes.build(Runes.engine_rune_id(String(pid)))
				rune["equipped"] = true
				slotted.append(rune)
			var can: Array = Classes.offerable(wide, held)
			var earn: int = cap - (Classes.lineage_slots("")
				+ Classes.kit_slots(String(cls), "", held))
			var seat := {"key": String(cls), "spec": "", "awakened": true,
				"engines": slotted, "bm_abilities": can.slice(0, earn)}
			var t2: Array = run.roll_draft_fallback_offer(seat)
			ok(t2.size() == 3,
				"§2: a %s holding %s, his loadout full of %d of the %d cards the class tier can offer him, is paid %d cards, not three" % [
					String(cls), str(held), mini(earn, can.size()), can.size(), t2.size()])
			if t2.size() == 3:
				paid_all += 1
	ok(seats > 0 and paid_all == seats,
		"§2: only %d of the %d class × engine seats are paid a full three under a fully-held loadout" % [paid_all, seats])
	ok(starved == 12,
		"§2: only %d of the twelve go quiet when the class pool is held too — the worst case is not what this gate thinks it is" % starved)
	print("  PLAINLY: under a fully-held LOADOUT no hero can be paid nothing — all %d class × engine seats are offered a full three off the class tier." % seats)
	print("  PLAINLY: under a fully-held POOL every hero CAN still be paid nothing. The third tier deepens the floor; it does not remove it.")


# ── §3 — THE THREE THINGS EG LEFT ON THE RECORD ─────────────────────────────
# Confirmed, not reopened — and re-derived here rather than quoted, which is
# the difference between a record and a rumour.
func _s3_the_record() -> void:
	print("\n§3 — the three things EG left on the record")
	var run: Node = root.get_node("/root/Run")

	# (1) THE TWO NUMBERS DISAGREE ON ALL TWELVE, AND THE LADDER READS
	# `core_slots`. EG established the disagreement; what was owed is WHICH one
	# the ladder reads and that nothing else reads the other.
	#
	# **RETIRED BY BATCH HH §1 — ITS SUBJECT IS GONE, KEPT AND SAID TO BE KEPT.** The
	# arm here asserted that all twelve disagree, because only a disagreement tells a
	# reader WHICH number the ladder reads. **GK and GS §1 removed that question's
	# subject**: the cap reads `lineage_slots` (asserted just below), and GS §1 made
	# that term zero for every lineage — a lineage opens with its engine's enablers
	# alone, outside the count — so neither number reaches a slot, and the twelve
	# disagree by construction (`core_slots` is an enabler's bar entry, 0 or 1;
	# `protected_names` is the basic, the enablers and the class kit). The
	# disagreement is still counted and PRINTED as the record; **what is asserted is
	# the fact that retired it**: no lineage takes a slot. The day one does, which of
	# the two numbers the ladder reads matters again, and this goes red saying so.
	# (`ability_slots_used` is the door that lineage card would pass through — HA §1g
	# — and `check_gn` §0's slot arm pins it; that arm is HI's.)
	var disagree := 0
	var walked := 0
	var slotted: Array = []
	for cls in Classes.SPEC_IDS:
		for spec in Classes.SPEC_IDS[cls]:
			walked += 1
			if Classes.core_slots(spec) != Classes.protected_names(spec).size():
				disagree += 1
			if Classes.lineage_slots(String(spec)) != 0:
				slotted.append("%s (%d)" % [spec, Classes.lineage_slots(String(spec))])
	ok(walked == 12 and slotted.is_empty(),
		"§3: a lineage takes a slot again (%s; %d of 12 walked) — EG's question, which of `core_slots` and `protected_names` the ladder reads, is live again (retired at HH §1)" % [
			", ".join(PackedStringArray(slotted)), walked])
	print("    [record] EG's disagreement, retired at HH §1: %d of the twelve disagree between `core_slots` and `protected_names`, by construction since GS §1" % disagree)
	var rs := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/run_state.gd"))
	var used := rs.find("func ability_slots_used")
	ok(used >= 0, "§3: `ability_slots_used` is gone — the cap has moved")
	var ubody := rs.substr(used, 220)
	# **BATCH GK — THE LADDER READS `lineage_slots` NOW**: `core_slots` less the
	# enablers the lineage's engine needs, which sit outside the count (the
	# charter). Still a SLOT count, never the name count below.
	ok(ubody.contains("Classes.lineage_slots("),
		"§3: the CAP no longer reads `lineage_slots` — the lineage's core less its engine's enablers (GK)")
	ok(not ubody.contains("protected_names"),
		"§3: the CAP reads `protected_names` now — it is a NAME count and the cap is a SLOT count")
	var capf := rs.find("func ability_slot_cap")
	# BATCH IT §3b — RE-POINTED: every fixed slice here ran past its function (this one 66 into `note_zone_boss_cleared`,
	# `decline_draft`'s 114 through `DRAFT_PRICES` into `draft_price`). Each is the function's own block now, and says so.
	var cbody := Gate.block(rs, capf)
	ok(Gate.within(rs, capf, cbody), "§3: the ladder's slice ends inside `ability_slot_cap`")
	ok(not cbody.contains("core_slots") and not cbody.contains("protected_names"),
		"§3: the LADDER reads a core count — it is indexed by zone bosses cleared and nothing else")
	# AND THE READERS OF THE OTHER ARE A NAMED SET. It was TWO live readers from
	# EH to ER — the definition and the loadout panel's CORE rows, the list that
	# cannot be benched, which is what a NAME count is for.
	#
	# **BATCH ES §4 ADDED THE THIRD AND IT IS THE SAME KIND OF USE.**
	# `Run.loadout_ability_names` is the hero's whole bar — the protected core
	# plus the equipped earned cards — which is what `battle.gd`'s spawn
	# assembles and what a tag census is taken over. **It wants NAMES, not
	# SLOTS**, which is this section's own distinction applied rather than
	# violated: `core_slots` is 3 for a Beastmaster holding SIX protected names,
	# and a census off the slot count would miss three of his cards.
	# The list is asserted rather than the count for the reason it always was —
	# a fourth reader has to come here and say what it is doing.
	var readers: Array = []
	var dir := DirAccess.open("res://scripts")
	if dir != null:
		for f in dir.get_files():
			if not f.ends_with(".gd"):
				continue
			var src := Gate.strip_comments(
				preload("res://battle_source.gd").get_file_as_string("res://scripts/" + f))
			if src.contains("protected_names("):
				readers.append(f)
	readers.sort()
	# BATCH GK MOVED THE LOADOUT PANEL AND THE LOADOUT LIST to `Run.opening_kit_names`
	# — the kit a hero's held engines leave him — so the definition's file is the
	# one reader left.
	ok(readers == ["classes.gd"],
		"§3: `protected_names` is read by %s, not by its definition's file alone" % [readers])

	# (2) ALL SEVEN ENABLERS ARE PROTECTED — AND THE TWO CORRECTED REASONS ARE
	# ASSERTED AS FACTS, NOT LEFT IN PROSE. A right conclusion resting on a
	# wrong reason is the next brief's false precedent, so the reasons are
	# pinned where they can go red.
	var enablers := 0
	# BATCH GS — the lineages that name any enabler at all, counted beside the
	# names, because GS's ruling is a claim about both: nine cards, seven engines.
	var enabler_lineages := 0
	for cls2 in Classes.SPEC_IDS:
		for spec2 in Classes.SPEC_IDS[cls2]:
			var prot: Array = Classes.protected_names(spec2)
			if not Classes.core_enablers(spec2).is_empty():
				enabler_lineages += 1
			for e in Classes.core_enablers(spec2):
				enablers += 1
				ok(prot.has(String(e)),
					"§3: %s's enabler %s is NOT in `protected_names` — it is a live brick" % [
						spec2, e])
	# **AND THE POPULATION IS 16, NOT THE SEVEN ON RECORD — WHICH IS THE THIRD
	# TIME THIS SHAPE HAS FIRED.** EG's record reads "all seven named enablers
	# are in `protected_names` for their spec", and every word of that is true:
	# it audited Quick Shot, Consecrated Ground, Heal, the three summons and
	# Guard Change, the seven the brief named. **`PROTECTED_CORES` names SIXTEEN
	# across NINE specs** — Fireball, Detonation, Frostbolt, Ice Lance, Arcane
	# Explosion, Hymn of Hope, Divine Shield, Shadowrend and Hex of Ruin were
	# outside the list and so outside the audit. All sixteen are protected, so
	# the CONCLUSION held; what did not is the sweep. `CLAUDE.md`'s own rule
	# names the shape: **a named list cannot audit itself — run the sweep over
	# the whole population, not over the names the brief supplies.** Pinned as
	# the derived count so a seventeenth enabler joins the audit by being
	# authored.
	# **BATCH GS §1 — NINE ACROSS SEVEN, AND THE SWEEP ABOVE IS WHAT STILL AUDITS
	# THEM.** An engine brings only what it cannot run without: Bloodlust,
	# Flamewave, Razor Ice, Divine Shield, Hex of Ruin, the three summons and the
	# Sharpshooter's Quick Shot. Every other card of the sixteen is on its
	# lineage's shelf, and five lineages name none. Re-pinned to the table GS
	# left, so a tenth enabler — or an eighth engine carrying one — is a decision
	# this line has to be moved for.
	# **BATCH HB §3 — SIX ACROSS SIX, RULED BY THE DESIGNER.** The three summons
	# were GS's one stated exception; HB made them the Hunter's class-kit card
	# (Summon Companion), so Pack Bond names no enabler and the Beastmaster is
	# the sixth lineage that names none. Re-pinned for GS's reason: a seventh
	# enabler, or a seventh engine carrying one, is a decision this line has to
	# be moved for.
	# **BATCH HL §1 — SEVEN ACROSS SEVEN, FOUND IN PLAY.** The designer took the
	# Stances and could not change stance: no Warrior basic or kit card does. So
	# the Stances bring Guard Change again (PROPOSED), and the Swordmaster is the
	# seventh lineage that names an enabler. Re-pinned for GS's reason.
	ok(enablers == 7 and enabler_lineages == 7,
		"§3: %d named enablers across %d lineages, not the seven across seven HL left the table holding" % [
			enablers, enabler_lineages])
	# REASON ONE: Heal is one of FIVE Mercy outlets, not Mercy's only outlet.
	var bs := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd"))
	var emp := bs.find("func _consume_empower")
	ok(emp >= 0, "§3: `_consume_empower` is gone — the Mercy-outlet count is unmeasured")
	var ebody := bs.substr(emp, 900)
	var outlets := 0
	for sid in ["holy_heal", "renewal", "hymn", "resurrection", "divine_plea"]:
		if ebody.contains("\"%s\"" % sid):
			outlets += 1
	ok(outlets == 5,
		"§3: `_consume_empower` accepts %d Mercy outlets, not the 5 EG corrected the brief to" % outlets)
	# REASON TWO: every single-target attack the Sharpshooter makes generates
	# Focus — the generator is the RESOURCE NAME and the safe-list, never the
	# card. Quick Shot is his only FREE every-turn one, which is a different
	# claim and is the one `PROTECTED_CORES` already makes.
	var sf := bs.find("func _sharpshooter_focus")
	ok(sf >= 0, "§3: `_sharpshooter_focus` is gone — the Focus reason is unmeasured")
	var sbody := bs.substr(sf, 700)
	ok(not sbody.contains("Quick Shot"),
		"§3: the Focus generator names Quick Shot — the brief's wrong reason has become the code")

	# (3) `decline_draft` IS THE LEDGER'S ONLY WRITER, AND BENCHING WRITES NO
	# LEDGER. Driven on a real member rather than read off the source: a bench
	# that wrote the ledger would keep the card off every future offer, which is
	# the exact behaviour EG §2 removed.
	ok(rs.count("_refuse_draft(") == 2,
		"§3: `_refuse_draft` has %d mentions in the stripped source — one definition and one caller is the rule" % rs.count("_refuse_draft("))
	var dec := rs.find("func decline_draft")
	var dbody := Gate.block(rs, dec)
	ok(Gate.within(rs, dec, dbody), "§3: the decline's slice ends inside `decline_draft`")
	ok(dbody.contains("_refuse_draft("),
		"§3: `decline_draft` no longer writes the ledger")
	var m3 := {"key": "warrior", "spec": "berserker",
		"bm_abilities": [], "bm_equipped": []}
	var card := String(Classes.spec_draft_pool("berserker")[0])
	# BATCH IN §4 — THE PICK, NAMED (IM §0.8): the card is the FIRST on the
	# Berserker's shelf in authored order, so a shelf edit re-selects it in
	# silence; every FAIL line about it names the card it took.
	var pick_s := "the card is %s, the first on the Berserker's shelf" % (
		card if card != "" else "none")
	run.hold_ability(m3, card, true)
	ok(run.equipped_ability_names(m3).has(card), "§3: the card was not taken — %s" % pick_s)
	ok(run.unequip_earned_ability(m3, card), "§3: the card could not be benched — %s" % pick_s)
	ok(run.draft_refused(m3).is_empty(),
		"§3: BENCHING wrote the no-return ledger — a benched card is being refused, not kept — %s"
			% pick_s)
	ok((m3["bm_abilities"] as Array).has(card),
		"§3: benching removed the card from the POOL — a bench is a drop again — %s" % pick_s)
	ok(run.owned_ability_names(m3).has(card),
		"§3: a benched card is no longer OWNED — it can be offered back as new — %s" % pick_s)


# ── §4 — THE `master.html` SWEEP: COULD IT BE AN INSTRUMENT? ────────────────
# **A REPORT. IT ASSERTS NOTHING ABOUT THE DOCUMENT AND RULES ON NOTHING.**
# §2 of the brief asks whether any useful SUBSET of "claims of fact about how
# the game works" is mechanically checkable, and the honest answer is a
# measurement rather than an opinion: how many of the document's uniqueness
# claims name something the code can be asked about, and how many are prose a
# machine cannot settle.
#
# THE TWO NUMBERS PRINTED HERE ARE THE WHOLE ANSWER. EB declined to gate the
# header sweep at 118 rows for 16 defects; the ratio below is this sweep's
# equivalent, and it is measured on the repaired document so it is a floor for
# what a gate would have to wade through rather than a count of today's bugs.
func _s4_sweep_instrument() -> void:
	print("\n§4 — the `master.html` sweep as a candidate instrument (REPORT ONLY)")
	var doc := preload("res://battle_source.gd").get_file_as_string("res://docs/master.html")
	ok(doc != "", "§4: `master.html` is readable")
	# Every ability display name in the game, so "does this claim name something
	# the code knows about" can be asked at all.
	var known := {}
	for ab in Classes.ability_corpus():
		known[String(ab.display_name)] = true
	var claim := RegEx.new()
	claim.compile("(?i)(the only|no other|nothing else|the sole|the first and only)")
	var tag := RegEx.new()
	tag.compile("<[^>]*>")
	var total := 0
	var named := 0
	for raw in doc.split("\n"):
		var line := tag.sub(String(raw), " ", true)
		for m in claim.search_all(line):
			total += 1
			var a: int = maxi(0, m.get_start() - 120)
			var window := line.substr(a, 320)
			for nm in known:
				if window.contains(nm):
					named += 1
					break
	print("  %d uniqueness claims in the document; %d name a live ability the code can be asked about" % [
		total, named])
	print("  RULED ON NOTHING. A claim naming an identifier is checkable; a claim about a DESIGN")
	print("  relation ('the only Break lever the class has') names one too and is not, which is why")
	print("  the ratio above is an upper bound on a gate's signal and not its yield.")
