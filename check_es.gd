# BATCH ES — THE RUNE LAYER'S NEW SHAPE.
#
#   §1  RARITY IS GONE, as a POPULATION and as a BEHAVIOUR — no file names the
#       surface, no entry carries the key, and the offer is FLAT across zones
#   §2  SCOPE IS THE SURVIVING AXIS, and nothing was stealth-retired by it
#   §3  THE LABEL WENT AND THE COSTS STAYED — driven live, before and after
#   §4  A RUNE CAN COUNT ITS HOLDER'S EQUIPPED CARDS BY TAG, and the count
#       moves on a SWAP
#   §5  A SPLASH PAYS FOR BREADTH
#
# **WHY THIS BATCH EARNS A GATE.** A gate encodes a RULING, and ES carries
# four: rarity is removed entirely, scope is the axis that survives, the
# Scarred label goes while every cost clause stays, and a rune reads its
# holder's EQUIPPED cards. Three of those four decay silently.
#
#   §1 DECAYS SILENTLY because a tier is the easiest thing in this project to
#     re-invent: it is one dictionary and one weighted roll, and the offer
#     distribution is the only place a re-invention would show. §1 MEASURES the
#     distribution at three zone slots rather than reading the source.
#   §3 DECAYS SILENTLY AND IS THE DANGEROUS ONE. `Runes.is_cost` is what holds a
#     negative term at its authored value under the sim's power arm, and it is
#     now the ONLY thing that knows a rune charges anything — the flag that used
#     to say so is gone. A cost that stopped being recognised would be scaled by
#     the arm and the rune would become pure upside with nothing red.
#   §4 IS DS's HEADS DOWN SHAPE OUTRIGHT. A tag count that is correct in the
#     source and never recomputes on a swap passes every static check in the
#     tree, and the swap is the entire lever. **IT IS DRIVEN.**
#
# §2 is the one that does NOT encode a ruling and says so: the five universals'
# classes are the designer's and are unmade, so §2 asserts that nothing was
# retired while the decision waits, and PRINTS the depth table the decision
# needs. A gate that asserted a class would be encoding a ruling nobody made.
#
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script check_es.gd
extends SceneTree

const Gate = preload("res://gate_fixture.gd")

var _g := Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	seed(20260903)
	print("BATCH ES — THE RUNE LAYER'S NEW SHAPE")
	_s1_rarity_is_gone()
	_s2_scope_is_the_axis()
	_s3_costs_survived_the_label()
	_s4_tags_are_read()
	_s5_breadth()
	_g.report(self)


# ── §1 — RARITY IS GONE ─────────────────────────────────────────────────────
#
# **THE SURFACE, AS A POPULATION.** Every `.gd` in the repo is swept
# comment-stripped for any name the rarity machinery went by, and the set that
# still carries one must be EMPTY. `check_ek` §3's shape: a rule that only
# forbade the one table would be blind to a second one under a new name, so the
# list is every identifier the old machinery exported.
#
# **THE MARKS ARE JOINED AT RUNTIME, NOT HELD AS LITERALS — `check_da` §3's own
# scar, paid again on the first run of this gate.** A gate whose source contains
# its own fingerprint accuses itself, and the fix that suggests itself the
# morning after is to exempt the file, which blinds the sweep to a real
# re-invention arriving here later.
func _rarity_marks() -> Array:
	var up := "RARIT"
	var lo := "rarit"
	var sc := "SCARR" + "ED_"
	return [up + "IES", up + "Y_WEIGHTS", up + "Y_KEYS",
		lo + "y_weights", lo + "y_color", "_roll_" + lo + "y",
		sc + "PREFIX", sc + "COLOR"]

# The zone slots the offer is measured at. THREE, because the old weights were
# authored for exactly these and the formula drifted epic-ward past them.
const ZONE_SLOTS := [1, 2, 3]
const OFFER_DRAWS := 900
# §1's flatness triple is SEEDED rather than banded — see the block at the
# arm. The value is arbitrary and only has to be the same for all three loops.
const FLAT_SEED := 20260906


func _all_gd() -> Array:
	var out: Array = []
	var d := DirAccess.open("res://")
	if d == null:
		return out
	d.list_dir_begin()
	var n := d.get_next()
	while n != "":
		if n.ends_with(".gd"):
			out.append(n)
		n = d.get_next()
	d.list_dir_end()
	var sd := DirAccess.open("res://scripts")
	if sd != null:
		sd.list_dir_begin()
		var m := sd.get_next()
		while m != "":
			if m.ends_with(".gd"):
				out.append("scripts/" + m)
			m = sd.get_next()
		sd.list_dir_end()
	out.sort()
	return out


func _s1_rarity_is_gone() -> void:
	print("\n§1 — rarity is gone")
	var marks := _rarity_marks()
	var carriers: Array = []
	var walked := 0
	for path in _all_gd():
		var src := Gate.strip_comments(preload("res://battle_source.gd").get_file_as_string("res://" + path))
		if src == "":
			continue
		walked += 1
		for word in marks:
			if src.contains(String(word)):
				carriers.append("%s (%s)" % [path, word])
				break
	# **THE SWEEP ASSERTS ITS OWN POPULATION** (EA §5): a walk that read nothing
	# would report a clean tree.
	ok(walked >= 80, "§1: the rarity sweep read a real population (%d .gd files)" % walked)
	ok(carriers.is_empty(),
		"§1: no file may name the rarity surface — found %s" % [carriers])

	# **THE DATA, AND BOTH RETIRED KEYS.** A key nothing reads is a key a later
	# batch re-keys something to.
	var data: Dictionary = JSON.parse_string(
		preload("res://battle_source.gd").get_file_as_string("res://data/runes.json"))
	var with_rarity: Array = []
	var with_scarred: Array = []
	for id in data:
		if (data[id] as Dictionary).has("rarity"):
			with_rarity.append(String(id))
		if (data[id] as Dictionary).has("scarred"):
			with_scarred.append(String(id))
	# **BATCH EZ: 65 -> 86.** ET §1 retired all 65 and left the pool empty; EZ
	# authors the first twenty-one under the new charter. The pin is MOVED, not
	# loosened to a `>=` — the count is what says a rune arrived or left without
	# anybody writing it down (CV's idiom, EY's `WANT_PROFILE` precedent).
	# **BATCH FC: 86 -> 87.** §3 retires Split Tongue and authors the Rune of the
	# Shared Ruin in its place; the ENTRY is kept (the Melted Armor contract), so
	# a one-out-one-in replacement grows the file by one and leaves the LIVE
	# count at twenty-one. **THIS GATE OWNS THE TOTAL AND `check_et` §1 PRINTS
	# IT** — two gates pinning one growing number is the second-copy defect, and
	# `check_ez` §0 pins it too, which is why both were moved in one pass.
	# **BATCH FK MOVED IT 87 -> 126**: thirty-nine entries authored across the
	# eight specs that held none. A count of a growing population, and the rules
	# this section actually holds — every entry resolves, nothing is deleted —
	# are asserted over the whole file rather than against this number.
	# **BATCH FO: 126 -> 127.** §2 retires the Wide Watch and authors the Shared
	# Mark in its place — the identical one-out-one-in shape FC's note above
	# describes, and it leaves the LIVE count at sixty for the same reason.
	# **BATCH GK: 127 -> 142.** The fifteen ENGINE runes (the charter) are authored
	# entries: class-scoped, the flat 100g, and an empty payload — the engine is
	# what they do.
	# **BATCH GO: 142 -> 151.** The designer's nine rule engines, authored as
	# engine runes on GK's shape — the charter's six a class.
	# **BATCH HF: 151 -> 166.** Fifteen runes written for their class that read no
	# engine (the designer's, HF §1-§4), live, at the flat 100g.
	# **BATCH HO: 166 -> 168.** The first two CREST runes (the designer's, HO §3):
	# scope `party`, live, at the flat price, a payload apiece.
	# **BATCH HP: 168 -> 171.** Three more crest runes, each paying a stat while a
	# condition on who stands holds as the fight runs (the designer's, HP §2), and
	# Fellowship retired rather than deleted (HP §3, ET's contract) — so the file
	# grows by the three and keeps the one.
	# **BATCH JG: 171 -> 172.** Communion.
	# **BATCH KB: 172 -> 174.** Volley's and the Ambusher's engine runes.
	# **BATCH LP: 174 -> 177.** Red Sacrament, Seared Veins and Pale Prey, class runes that feed on Bleed.
	# **BATCH LV: 177 -> 183.** Five class runes (Hunter one, Cleric two, Warrior two) and the crest's Breaking Tide.
	# **BATCH LW: 183 -> 184.** The Avenger's engine rune. **BATCH LY: 184 -> 185.** The Butcher's.
	# **BATCH LZ: 185 -> 186.** The Mender's.
	ok(data.size() == 186, "§1: the authored pool is %d entries, expected 186" % data.size())
	ok(with_rarity.is_empty(), "§1: %s still carry a `rarity` key" % [with_rarity])
	ok(with_scarred.is_empty(), "§1: %s still carry a `scarred` key" % [with_scarred])

	# **AND THE NAME IS THE AUTHORED NAME.** `display_name` prepended a tier
	# prefix or the Scarred one at eleven call sites; a survivor would put a
	# retired vocabulary back on a shop row.
	var prefixed: Array = []
	for id2 in data:
		if Runes.display_name(data[id2]) != String((data[id2] as Dictionary)["name"]):
			prefixed.append(String(id2))
	ok(prefixed.is_empty(), "§1: %s still wear a prefix" % [prefixed])

	# ── THE BEHAVIOUR, MEASURED RATHER THAN READ ──────────────────────────────
	# **THE OFFER IS FLAT ACROSS THE RUN.** This is the half a source sweep
	# cannot reach: a re-invented tier would be a new table and a new roll, and
	# the only place it shows is the distribution. The same member is drawn at
	# each of the three zone slots the old weights were authored for; the share
	# of draws that are generated stat sticks must be the SAME at all three,
	# where it used to run 50% / 33% / 21%. **BATCH FM §1 TOOK THAT FAMILY OUT
	# OF THE OFFER ENTIRELY, so the share is a flat ZERO** — the distribution
	# is still the instrument and the figure it reports has changed.
	# **BATCH FG §3 — THE SAMPLE WAS A BERSERKER AND THIS ARM HAD NEVER ONCE
	# FIRED.** ET §1 emptied the pool, the block below printed DORMANT and
	# promised to wake with the first authored rune, and **EZ authored
	# twenty-one four batches ago.** It did not wake: the sample member was a
	# Berserker, one of the EIGHT specs with no authored rune, so `eligible_ids`
	# returned nothing and the share stayed 100% for a second reason nobody had
	# written down. **THE GATE WAS NOT WRONG AND ITS SAMPLE WAS** — and a check
	# that has stopped asking its question while printing that it knows it has
	# is the worst of both. **A SAMPLE IS PART OF AN ASSERTION'S TERRITORY.**
	#
	# The member is a WARDEN now: the same class key, so `_template_markers`'
	# warrior exclusion is untouched and the generated family is the same five,
	# against the five runes EZ authored for the spec. The other three authored
	# specs read 55% / 50% / 60% and any of them would do; the Warden is chosen
	# because it needs no other field in this dictionary to move.
	var member := {"key": "warrior", "spec": "warden", "runes": [],
		"bm_abilities": []}
	# **AND THE VACUITY IS AN ASSERTION NOW RATHER THAN A PRINT.** The reason
	# this went four batches is that DORMANT was a `print`, and **a battery
	# cannot go red on a print.** These two arms fail the day the sample spec
	# has no authored rune again, and the day the offer is all one family — so
	# the condition that made this arithmetic instead of evidence is a check.
	var elig: Array = Runes.eligible_ids(member, [])
	ok(not elig.is_empty(),
		"§1: the sample spec has NO authored rune, so the flatness arm below is arithmetic rather than evidence")
	# **THE BAND IS GONE AND THE TRIPLE IS SEEDED, WHICH IS THE PROJECT'S OWN
	# RULE FOR THIS AND NOT A LOOSENING.** Awake, the share is p ≈ 0.50, so one
	# slot's 900 draws carry a standard error of 1.67 points and the RANGE of
	# three lands outside the old 4.5-point band **13.6% of the time** — the
	# arm would have become a coin flip the moment it started measuring
	# anything. *A margin only works if it is WIDER than the noise it sits on*,
	# and *if the propagated noise is wider than the band the question needs,
	# THE BAND IS NOT AVAILABLE: seed the pair and assert exactly.* **DO NOT
	# WIDEN THE BAND TO SWALLOW THIS — that deletes the check.**
	#
	# The zone slot is an UNREAD parameter, so three identically-seeded loops
	# must draw the identical SEQUENCE. The comparison is the whole sequence
	# rather than the stat-stick share, so a zone that changed WHICH authored
	# rune came up fails here even if the share happened to coincide.
	var shares: Array = []
	var seqs: Array = []
	for z in ZONE_SLOTS:
		seed(FLAT_SEED)
		var tpl := 0
		var drawn := PackedStringArray()
		for i in OFFER_DRAWS:
			var id := String(Runes.generate(member, int(z)).get("id", ""))
			drawn.append(id)
			if id.begins_with("tpl_"):
				tpl += 1
		shares.append(100.0 * tpl / OFFER_DRAWS)
		seqs.append(",".join(drawn))
	# The global RNG is left where the rest of this gate found it.
	randomize()
	print("    stat-stick share of the offer by zone slot: %.1f%% / %.1f%% / %.1f%%" % [
		shares[0], shares[1], shares[2]])
	print("    sample: %s, %d authored runes eligible against %d stat-stick templates" % [
		member["spec"], elig.size(), Runes.TEMPLATES.size() - 1])
	# ══ BATCH FM §1 — THE STAT-STICK SHARE IS ZERO NOW, AND THE ARM THAT
	#    MEASURED IT SPLITS IN TWO RATHER THAN WIDENING ══════════════════════
	#
	# This asserted `shares[0] > 0.0 and shares[0] < 100.0` — *"the offer is
	# 100% one family; a tier cannot show in a pool with only one kind in it"*.
	# **FM §1 removes the generated family from every offer, so the share is
	# EXACTLY ZERO and the offer IS one family again — the other one.** The
	# assertion is false and repairing it to the code would mean deleting it.
	#
	# **IT WAS DOING TWO JOBS AND ONLY ONE OF THEM WAS ABOUT THE FAMILY.** The
	# real job is a VACUITY GUARD for the flatness arm below: three identically
	# seeded sequences can only be evidence about the zone slot if the pool they
	# are drawn from holds more than one thing. That job survives FM untouched
	# and is asserted directly now, on DISTINCT ids drawn rather than on the
	# presence of a second family. The other job — the family's share — is FM's
	# ruling and is asserted as the equality it now is.
	#
	# **THE SHARE ARM IS NOT REDUNDANT WITH `check_fm` §1b.** That one drives
	# `Runes.generate` at every pouch depth; this one measures the share ES
	# itself measured, at the same three zone slots, on the same seeded draw —
	# so the figure this gate has printed since ES is still comparable, and the
	# line that reported "a flat ~30%" now reports a flat 0%.
	ok(is_zero_approx(shares[0]),
		"§1: the generated stat family is %.1f%% of the offer — FM §1 removed it from every offer path" % shares[0])
	var distinct := {}
	for id2 in String(seqs[0]).split(","):
		distinct[String(id2)] = true
	ok(distinct.size() > 1,
		"§1: the sample drew %d distinct rune(s) — the flatness arm below is arithmetic rather than evidence" % distinct.size())
	ok(seqs[0] == seqs[1] and seqs[1] == seqs[2],
		"§1: the zone slot CHANGES the offer — three identically-seeded runs of %d draws gave different sequences" % OFFER_DRAWS)
	# AND THE ZONE ARGUMENT IS INERT RATHER THAN ABSENT, which is the claim the
	# signature makes. A parameter that had quietly started being read again
	# would show as a spread above and as a non-empty body here.
	var rsrc := Gate.strip_comments(
		preload("res://battle_source.gd").get_file_as_string("res://scripts/runes.gd"))
	ok(rsrc.contains("static func generate(member: Dictionary, _zone_slot: int,"),
		"§1: `generate` still takes the zone slot as an UNREAD parameter")


# ── §2 — SCOPE IS THE SURVIVING AXIS ────────────────────────────────────────
#
# **AND THE FIVE UNIVERSALS ARE STILL REACHABLE, WHICH IS THE ASSERTION THAT
# MATTERS.** ES §2 rules that scope becomes spec-and-class only and that the
# five are RE-SCOPED, not retired — and the class each lands on is content and
# is the designer's. So the live property while that decision waits is that
# nothing was lost: `universal` still resolves, all five still roll for all
# twelve specs, and the depth table the decision needs is PRINTED.
#
# **A ONE-LINE DATA EDIT CLOSES IT AND THIS GATE SAYS SO**: the day the five
# carry a `class:` scope, the count below moves to zero and this section is the
# thing that has to be re-pointed, which is where the ruling gets recorded.
func _s2_scope_is_the_axis() -> void:
	print("\n§2 — scope is the surviving axis")
	var data: Dictionary = JSON.parse_string(
		preload("res://battle_source.gd").get_file_as_string("res://data/runes.json"))
	# **BATCH HC §1 — TWO BANDS, AND THE SPEC BAND IS GONE WITH ITS SCOPE.** Every
	# rune a spec scoped is its class's now (the lineage kept in `written_for`,
	# history the game never reads), and `_scope_ok` resolves `universal` and
	# `class:` and refuses anything else. So the arm asks the same question of
	# the two that are left: a scope that is not `universal` and not a real
	# class is a rune that rolls for nobody — a stray `spec:` included.
	#
	# **BATCH HO §3 — A THIRD BAND, AND THE SAME QUESTION OF IT.** HK ruled the `party`
	# scope (the crest's) and built it over no rune; HO authored the first two, and
	# this table indexed a band it had no key for — HEAD's copy THREW here on HO's
	# data and ran five checks short, which is how it was found. `_scope_ok` passes
	# the crest's scope for every hero, so it is a scope something resolves; a scope
	# that is none of the three still rolls for nobody and is still named.
	var bands := {"universal": 0, "class": 0, "party": 0}
	var bad: Array = []
	for id in data:
		var scope := String((data[id] as Dictionary).get("scope", "universal"))
		var band := Runes.scope_band(scope)
		bands[band] = int(bands.get(band, 0)) + 1
		if scope != "universal" and not Runes.is_party_scope(scope) and not (scope.begins_with("class:")
				and Classes.SPEC_IDS.has(scope.trim_prefix("class:"))):
			bad.append("%s -> %s" % [id, scope])
	ok(bad.is_empty(), "§2: %s name a scope nothing resolves" % [bad])
	print("    scope bands: universal %d, class %d, the crest's %d" % [
		int(bands["universal"]), int(bands["class"]), int(bands["party"])])

	# THE FIVE, REACHABLE BY EVERY SPEC. Driven through the live door.
	var universals: Array = []
	for id2 in data:
		if String((data[id2] as Dictionary).get("scope", "universal")) == "universal":
			universals.append(String(id2))
	universals.sort()
	ok(universals.size() == int(bands["universal"]),
		"§2: the universal count disagrees with itself")
	# **BATCH ET §1 SUPERSEDED THE RULING THIS ARM WAS WRITTEN FOR, AND THE
	# ALARM IT WAS REALLY MAKING IS KEPT RATHER THAN DELETED.**
	#
	# ES §2 ruled the five universals were RE-SCOPED and NOT retired, so this
	# required all five to roll for all twelve specs. **ET §1 retires all 53
	# offerable entries, the five included**, and against that ruling the old
	# form fired sixty times and would have had to be deleted to get green.
	#
	# **WHAT ES §2 WAS ACTUALLY GUARDING WAS NARROWER THAN THE FORM IT TOOK: a
	# STEALTH retirement through an ELIGIBILITY RULE.** A rune made undrawable
	# by a scope that stops resolving, a class key that names nothing, or a
	# filter that quietly excludes it is a retirement nobody wrote down and
	# nobody can find. **A DECLARED retirement is the opposite of that** — it is
	# a string in the entry saying what is lost, which is the whole of ET.
	#
	# So the arm asks the question that survives both rulings: **every entry a
	# spec cannot draw must be undrawable BECAUSE IT IS RETIRED.** One that
	# falls out of `eligible_ids` for any other reason still fires, on the five
	# and on all sixty-five — which is a WIDER population than ES §2 watched,
	# not a narrower one. The day a rune is authored it is covered on arrival.
	var unreachable: Array = []
	var specs_walked := 0
	for ckey in Classes.SPEC_IDS:
		for spec in Classes.SPEC_IDS[ckey]:
			specs_walked += 1
			# BATCH GV — each lineage seated with its engine rune equipped (GK's
			# rule for a hand-built seat), for the reason the whole-file arm
			# below gives.
			var mine := {"key": String(ckey), "spec": String(spec), "runes": [],
				"bm_abilities": [], "engines": Runes.engine_pouch_for_spec(String(spec))}
			var ids: Array = Runes.eligible_ids(mine, [])
			for u in universals:
				if not ids.has(u) and not Runes.is_retired(u):
					unreachable.append("%s/%s" % [spec, u])
	ok(specs_walked == 12, "§2: walked %d specs, expected 12" % specs_walked)
	ok(unreachable.is_empty(),
		"§2: %s are undrawable and carry no `retired` string — a retirement wearing an eligibility rule" % [unreachable])

	# AND THE SAME QUESTION OVER THE WHOLE FILE, WHICH IS THE HALF ES §2 COULD
	# NOT ASK WHILE ONLY TWELVE ENTRIES WERE RETIRED. Every entry in scope for a
	# spec is either drawable or carries its own retirement string; nothing is
	# silently absent from the pool.
	var silent: Array = []
	for ckey3 in Classes.SPEC_IDS:
		for spec3 in Classes.SPEC_IDS[ckey3]:
			# BATCH GV — SEATED WITH HIS ENGINE RUNE EQUIPPED. Since GV a rune that
			# reads an engine is offered only while it is equipped
			# (`Runes.ENGINE_READ`), so a member built with none was offered no
			# row, and thirty rows read here as silently absent. They are not
			# silent: each carries its engine and a `why` in that table, and
			# `check_gv` §2 asserts they are withheld unequipped and rolled
			# equipped. The question this arm asks — is anything missing for a
			# reason nobody wrote down — is asked of the hero class selection
			# makes, which is a lineage holding its engine.
			var mine3 := {"key": String(ckey3), "spec": String(spec3), "runes": [],
				"bm_abilities": [], "engines": Runes.engine_pouch_for_spec(String(spec3))}
			var ids3: Array = Runes.eligible_ids(mine3, [])
			for id4 in data:
				var e4: Dictionary = data[id4]
				if not _in_scope(String(e4.get("scope", "universal")),
						String(ckey3), String(spec3)):
					continue
				if String(e4.get("requires_ability", "")) != "":
					continue
				# BATCH GV — AND THE ENGINE RUNE HE HOLDS IS NOT SILENT EITHER: it is
				# his, and `eligible_ids` excludes an engine rune a hero already
				# holds by GK's written rule. Seating the engine above is what put
				# one in his hands.
				var held_here: Array = (mine3["engines"] as Array).map(
					func(r): return String((r as Dictionary).get("id", "")))
				if held_here.has(String(id4)):
					continue
				# **BATCH HC §1 — A ROW OF ANOTHER LINEAGE'S ENGINE IS WITHHELD FOR A
				# REASON THAT IS WRITTEN DOWN.** At the spec scope a lineage's hero
				# was in scope only for his own lineage's runes, so every row he could
				# see was his engine's; at the class scope he is in scope for his
				# whole class's, and a row reading another engine of the class is
				# withheld by `Runes.offerable` — whose table carries the engine and a
				# `why` (or, for a companion rune, `COMPANION_READ`). That is the gate
				# talking, not silence; a withheld rune the tables do NOT name still
				# lands below.
				var eq_here: Array = Runes.held_engines(mine3)
				if not Runes.offerable(String(id4), eq_here) and (
						String((Runes.ENGINE_READ.get(String(id4), {}) as Dictionary).get("why", "")) != ""
						or Runes.COMPANION_READ.has(String(id4))):
					continue
				# feat/shared-mechanics (LU) — AND A RUNE THAT PAYS OFF A MECHANIC OUTSIDE ITS CLASS's ACCESS IS WITHHELD FOR A
				# REASON WRITTEN DOWN: `Classes.CLASS_ACCESS` (the design's table) against the mechanics the rune feeds on
				# (`Runes.rune_feeds`; no access means no payoffs, the designer, 23 Dec), asked by `Runes.access_ok` in `eligible_ids`.
				if not Runes.access_ok(String(id4), String(ckey3)) \
						and not Classes.out_of_access(String(ckey3), Runes.rune_feeds(String(id4))).is_empty():
					continue
				if not ids3.has(String(id4)) and not Runes.is_retired(String(id4)):
					silent.append("%s/%s" % [spec3, id4])
	ok(silent.is_empty(),
		"§2: %s are in scope for a spec, are not offered, and say nothing about why" % [silent])

	# THE DEPTH TABLE THE DECISION NEEDS, PRINTED. It is a report and not an
	# assertion, because how thin a pool may get is a ruling nobody has made.
	print("    OFFERABLE DEPTH PER SPEC (empty pouch, through the live door)")
	print("      spec            total  universal  class")
	for ckey2 in Classes.SPEC_IDS:
		for spec2 in Classes.SPEC_IDS[ckey2]:
			# BATCH GV — the same seat as the arm above: his engine equipped.
			var mine2 := {"key": String(ckey2), "spec": String(spec2), "runes": [],
				"bm_abilities": [], "engines": Runes.engine_pouch_for_spec(String(spec2))}
			var ids2: Array = Runes.eligible_ids(mine2, [])
			var u2 := 0
			var c2 := 0
			for id3 in ids2:
				var sc := Runes.scope_band(String(Runes.config(String(id3)).get("scope", "")))
				if sc == "universal":
					u2 += 1
				elif sc == "class":
					c2 += 1
			# BATCH HO — the total carries the crest's runes, which every hero is
			# offered; the two columns beside it are the bands they always were.
			print("      %-15s %-6d %-10d %d" % [spec2, ids2.size(), u2, c2])


# Does this scope string admit this class/spec pair? The same cases
# `Runes._scope_ok` reads, without needing a member dict to ask — TWO since HC §1,
# which deleted the spec branch with the scope: a stray `spec:` admits nobody
# (and §2's first arm names it). `spec` is kept for the callers' shape.
#
# **BATCH HO §3 — THREE: THE CREST'S SCOPE ADMITS EVERY HERO**, as `_scope_ok` has
# passed it since HK §4. With no crest rune in the file the case was never met; with
# two, leaving it out would skip them in the silent-absence arm — the one population
# every hero is offered, asked of nobody.
func _in_scope(scope: String, class_key: String, _spec: String) -> bool:
	if scope.begins_with("class:"):
		return scope.trim_prefix("class:") == class_key
	if Runes.is_party_scope(scope):
		return true
	return scope == "universal"

# ── §3 — THE LABEL WENT AND THE COSTS STAYED ────────────────────────────────
#
# **THE POPULATION IS DERIVED FROM `Runes.is_cost` AND PINNED AS A NAMED SET**,
# because with the flag gone that function is the only thing in the project that
# knows a rune charges anything. A count would let one entry lose its term while
# another gained one; the SET is what says which.
#
# **AND THE FLAG AND THE BEHAVIOUR HAD NEVER AGREED, WHICH IS THIS SECTION'S
# FINDING.** Both were 17 and they were different 17s — `exsanguination` was
# flagged and has no payload term to find (its cost and its promise are two
# behaviours of one field at one read site), and `anchor` carries a real
# −10 Speed and was never flagged because the old schema forbade a "scarred
# common" and it is the one common in the file. **A RARITY RULE WAS HIDING A
# COST**, and removing rarity is what surfaced it.
# **BATCH HF ADDED ONE: `grudge`.** Grudge's -20% against every enemy but the
# last one that struck him is a real payload term (`rune_grudge_rest` -0.20), so
# `is_cost` reads it. HF's other two tradeoffs are behaviours with no term — Vow
# of Silence's silence and Profligate's doubled price — and are not in this set;
# they are not `COST_WITHOUT_A_TERM` either, which names the one flagged entry
# whose cost the old flag once recorded (its reason is below).
const COSTED := ["anchor", "bared_guard", "burning_censer", "carrion_wake",
	"glass", "grudge", "hollow_chalice", "iron_promise", "killing_cold", "long_draw",
	"loosened_straps", "martyr", "reckless_channeling", "sleepless_vigil",
	"unquiet_mind", "vampiric", "white_flame", "wolfs_hunger"]

# The one whose cost is a BEHAVIOUR rather than a term. Named, never suppressed.
const COST_WITHOUT_A_TERM := "exsanguination"


func _s3_costs_survived_the_label() -> void:
	print("\n§3 — the label went, the costs stayed")
	var data: Dictionary = JSON.parse_string(
		preload("res://battle_source.gd").get_file_as_string("res://data/runes.json"))
	var costed: Array = []
	for id in data:
		var pay: Dictionary = (data[id] as Dictionary).get("payload", {})
		var charges := false
		for field in pay.get("stat", {}):
			var v = pay["stat"][field]
			if (v is float or v is int) and Runes.is_cost(String(field), float(v)):
				charges = true
		for field2 in pay.get("add", {}):
			var v2 = pay["add"][field2]
			if (v2 is float or v2 is int) and float(v2) < 0.0 \
					and not Runes.INVERTED_AB_FIELDS.has(String(field2)):
				charges = true
		if charges:
			costed.append(String(id))
	costed.sort()
	ok(costed == COSTED,
		"§3: the costed set is %s, not the recorded %s" % [costed, COSTED])
	ok(data.has(COST_WITHOUT_A_TERM) and not costed.has(COST_WITHOUT_A_TERM),
		"§3: `%s` is the named exception — a cost that is a behaviour, not a term" % COST_WITHOUT_A_TERM)

	# ── THE BEHAVIOUR, DRIVEN ON A REAL HERO ─────────────────────────────────
	# **A COST CLAUSE THAT STOPPED BEING RECOGNISED IS A RUNE THAT QUIETLY BECAME
	# PURE UPSIDE.** Measured through `scale_payload` at the arm's own multiplier:
	# the UPSIDE must move and the COST must not, on an entry of each shape.
	#   glass  — a POSITIVE number that IS the cost (`dmg_taken_bonus`)
	#   anchor — a NEGATIVE number on an ordinary field (`speed`), and the entry
	#            the old flag never covered
	for pair in [["glass", "crit_bonus", "dmg_taken_bonus"],
			["anchor", "armor", "speed"]]:
		var id3 := String(pair[0])
		var base: Dictionary = Runes.build(id3)["payload"]["stat"]
		var big: Dictionary = Runes.scale_payload(
			Runes.build(id3)["payload"], 3.0)["stat"]
		var up := String(pair[1])
		var cost := String(pair[2])
		ok(not is_equal_approx(float(base[up]), float(big[up])),
			"§3: %s's upside (%s) did not move under the arm" % [id3, up])
		ok(is_equal_approx(float(base[cost]), float(big[cost])),
			"§3: %s's COST (%s) was scaled — it became pure upside (%s -> %s)" % [
				id3, cost, base[cost], big[cost]])
	# AND ON A LIVE UNIT, because a payload that is right and never lands is the
	# same defect one layer down. The cost must reach the hero's own field.
	var cfg: Dictionary = Classes.hero_config("warrior")
	Talents.apply_payload(cfg, Runes.build("anchor")["payload"], 1, {})
	ok(is_equal_approx(float(cfg.get("speed", 0.0)) + 10.0,
			float(Classes.hero_config("warrior").get("speed", 0.0))),
		"§3: the Anchor Rune's −10 Speed did not land on a real hero config")


# ── §4 — A RUNE CAN COUNT ITS HOLDER'S EQUIPPED CARDS BY TAG ────────────────
#
# **DRIVEN, BECAUSE THIS IS DS's HEADS DOWN SHAPE.** A count that is correct in
# the source and never recomputes when the loadout moves passes every static
# check in the tree, and the swap is the entire lever the design rests on. Every
# assertion below reads the count through the same door a rune would.
func _s4_tags_are_read() -> void:
	print("\n§4 — the tag count, driven live")
	var run: Node = root.get_node("/root/Run")

	# (1) THE LIST IS THE FIGHT'S LIST. A census taken over names the spawn does
	# not use is a number about nothing, so the spawn's own non-earned kit is
	# re-derived for all twelve and required to be `protected_names` name for
	# name — the half `loadout_ability_names` contributes before anything is
	# drafted.
	var mismatched: Array = []
	for ckey in Classes.SPEC_IDS:
		for spec in Classes.SPEC_IDS[ckey]:
			# BATCH GN — THE SPAWN'S KIT IS `Classes.opening_kit`, READ THROUGH THE
			# DOOR THE SPAWN READS IT THROUGH, WITH THE LINEAGE'S OWN ENGINE HELD. The
			# copy this replaced was the spawn's kit as it stood before GK, and it
			# missed the class kit the day there was one: every spec read as a
			# disagreement while the two real builders agreed.
			var spawned := {}
			for ab in Classes.opening_kit(String(ckey), String(spec),
					[Classes.engine_of_spec(String(spec))]):
				spawned[ab.display_name] = true
			var prot := {}
			for n in Classes.protected_names(String(spec)):
				prot[String(n)] = true
			if spawned.keys().size() != prot.keys().size():
				mismatched.append(String(spec))
				continue
			for k in spawned:
				if not prot.has(k):
					mismatched.append(String(spec))
					break
	ok(mismatched.is_empty(),
		"§4: %s — the spawn's kit and `protected_names` disagree, so the census counts the wrong cards" % [mismatched])

	# (2) THE CORE BASELINE, PRINTED EVERY RUN. **A THRESHOLD'S MAGNITUDE HAS TO
	# BE CHOSEN AGAINST THIS TABLE OR IT IS ON FROM THE FIRST FIGHT AND NO SWAP
	# CAN TURN IT OFF** — the flat increment the equipped/owned distinction exists
	# to avoid, arriving through the cores instead of through the pool. It is a
	# REPORT: what a rune may ask for is content and is the designer's.
	print("    CORE-KIT TAG CENSUS PER SPEC — the baseline before a card is drafted")
	var hdr := "      spec           "
	for t in Classes.TAG_ORDER:
		hdr += String(t).substr(0, 4).rpad(6)
	print(hdr + "cards breadth")
	var met_at_two := {}
	for t2 in Classes.TAG_ORDER:
		met_at_two[String(t2)] = 0
	for ckey2 in Classes.SPEC_IDS:
		for spec2 in Classes.SPEC_IDS[ckey2]:
			var names: Array = Classes.protected_names(String(spec2))
			var census: Dictionary = Classes.tag_census(names)
			var line := "      %-15s" % spec2
			for t3 in Classes.TAG_ORDER:
				line += ("%d" % int(census[String(t3)])).rpad(6)
				if int(census[String(t3)]) >= 2:
					met_at_two[String(t3)] = int(met_at_two[String(t3)]) + 1
			print(line + "%-6d%d" % [names.size(), Classes.tag_breadth(names)])
	var summary: Array = []
	for t4 in Classes.TAG_ORDER:
		summary.append("%s %d" % [t4, int(met_at_two[String(t4)])])
	print("    specs meeting a 2+ threshold on the CORE KIT ALONE, of 12:  %s"
		% "  ".join(summary))
	_s4_documents_agree(met_at_two)

	# (3) THE CENSUS IS COMPLETE AND ITS ZEROS ARE REAL. A census that omitted an
	# absent tag would make "you hold none of this" indistinguishable from "this
	# tag was retired", which is what a threshold's off-state has to say.
	var empty: Dictionary = Classes.tag_census([])
	ok(empty.size() == Classes.TAG_ORDER.size(),
		"§4: an empty census has %d rows against %d tags" % [
			empty.size(), Classes.TAG_ORDER.size()])
	var all_zero := true
	for t5 in Classes.TAG_ORDER:
		if int(empty[String(t5)]) != 0:
			all_zero = false
	ok(all_zero, "§4: an empty loadout does not census to zero")
	ok(Classes.tag_breadth([]) == 0, "§4: an empty loadout has non-zero breadth")

	# (4) BOTH TAGS ON A CARD COUNT. Counting the primary alone would make every
	# secondary decorative, which is the opposite of why the secondary exists.
	var two_tagged := ""
	for nm in Classes.CARD_TAGS:
		if Array(Classes.CARD_TAGS[nm]).size() == 2:
			two_tagged = String(nm)
			break
	ok(two_tagged != "", "§4: no two-tag card in the table to measure against")
	if two_tagged != "":
		var pair: Array = Classes.card_tags(two_tagged)
		var two_pick := "'%s' %s, the first two-tag card in CARD_TAGS order" % [two_tagged, pair]
		ok(Classes.tag_count([two_tagged], String(pair[0])) == 1
				and Classes.tag_count([two_tagged], String(pair[1])) == 1,
			("§4: '%s' carries %s but does not count on both" % [two_tagged, pair]) + " — %s" % two_pick)
		ok(Classes.tag_breadth([two_tagged]) == 2,
			("§4: a two-tag card reads breadth %d" % Classes.tag_breadth([two_tagged])) + " — %s" % two_pick)

	# ── (5) THE SWAP, DRIVEN THROUGH THE REAL DOORS ──────────────────────────
	# **THE COUNT MUST MOVE BY EXACTLY THE SWAPPED CARD'S OWN TAGS, IN BOTH
	# DIRECTIONS.** A cached count would read the same before and after; a count
	# that recomputed off the POOL rather than the LOADOUT would also read the
	# same, which is the specific defect §4 rules against. Both fail here.
	run.sim_run = true
	run.new_run(["warrior", "mage", "cleric", "hunter"])
	for i in run.party.size():
		run.party[i]["spec"] = ["berserker", "cryomancer", "inquisitor",
			"beastmaster"][i]
	run.specs_chosen = true
	var m: Dictionary = run.party[0]
	var spec3 := String(m["spec"])
	# A card with at least one tag, taken off the hero's own draft pool so the
	# swap is one a player could actually make.
	# **BATCH HJ — RE-POINTED: "HIS OWN DRAFT POOL" IS HIS CLASS'S ONE POOL, AS THE
	# DOOR OFFERS IT TO HIM.** It read the Berserker's SHELF, which since GP is
	# where a card was authored, not what a player draws: a Warrior is offered
	# every shelf of his class, less what reads an engine he does not hold
	# (`Classes.offerable`, the one door the draft asks). A card off his shelf the
	# gate withholds is a swap no player could make; a card off a sibling's shelf
	# the door offers is one he could.
	var card := ""
	var offered_pool: Array = Classes.offerable(
		Classes.draft_pool(String(m["key"])), run.held_engines(m))
	for n2 in offered_pool:
		if not Classes.card_tags(String(n2)).is_empty():
			card = String(n2)
			break
	ok(card != "", "§4: no tagged card the %s's draft offer could hold to swap (%d offered)" % [
		spec3, offered_pool.size()])
	var card_pick := "'%s' %s, the first tagged card of the %s's offered class pool (%d offered, draft_pool order)" % [
		card, Classes.card_tags(card), spec3, offered_pool.size()]
	run.hold_ability(m, card, true)
	var carried: Dictionary = Classes.tag_census(run.loadout_ability_names(m))
	ok(run.loadout_ability_names(m).has(card),
		"§4: the carried card is not in the loadout list" + " — %s" % card_pick)

	run.unequip_earned_ability(m, card)
	var benched: Dictionary = Classes.tag_census(run.loadout_ability_names(m))
	ok(not run.loadout_ability_names(m).has(card),
		"§4: a BENCHED card is still in the loadout list" + " — %s" % card_pick)
	ok(run.earned_ability_names(m).has(card),
		"§4: benching removed the card from the POOL — a bench is not a drop" + " — %s" % card_pick)

	var moved: Array = []
	for t6 in Classes.TAG_ORDER:
		var d: int = int(carried[String(t6)]) - int(benched[String(t6)])
		if d != 0:
			moved.append("%s %+d" % [t6, d])
	var expect: Array = []
	for t7 in Classes.card_tags(card):
		expect.append("%s +1" % t7)
	ok(moved == expect,
		("§4: benching '%s' (%s) moved the census by %s, expected %s" % [
			card, Classes.card_tags(card), moved, expect]) + " — %s" % card_pick)

	run.equip_earned_ability(m, card)
	var again: Dictionary = Classes.tag_census(run.loadout_ability_names(m))
	ok(again == carried,
		("§4: carrying '%s' again did not restore the census" % card) + " — %s" % card_pick)
	print("    swap drive: '%s' %s — census moved %s and came back" % [
		card, Classes.card_tags(card), moved])

	# ── (6) THE TWO SHAPES A RUNE ASKS THROUGH ──────────────────────────────
	# The predicates, on the loadout that is standing. A threshold at the live
	# count must be MET and one above it must not, in both directions, so a
	# predicate wired to a constant fails here.
	var lo_names: Array = run.loadout_ability_names(m)
	var live: Dictionary = Classes.tag_census(lo_names)
	var probe := ""
	for t8 in Classes.TAG_ORDER:
		if int(live[String(t8)]) > 0:
			probe = String(t8)
			break
	ok(probe != "", "§4: the standing loadout carries no tag at all")
	if probe != "":
		var n3: int = int(live[probe])
		ok(Runes.tag_threshold_met(lo_names, probe, n3),
			"§4: a threshold AT the live count (%s %d) is not met" % [probe, n3])
		ok(not Runes.tag_threshold_met(lo_names, probe, n3 + 1),
			"§4: a threshold ABOVE the live count (%s %d) reads as met" % [probe, n3 + 1])
	ok(not Runes.tag_threshold_met(lo_names, "NOT_A_TAG", 1),
		"§4: a threshold on a word that is not a tag reads as met")


# ── §4(2b) — AND THE DOCUMENTS THAT QUOTE THAT TABLE MUST AGREE WITH IT ─────
#
# **BATCH FS. THE CENSUS ABOVE HAS BEEN PRINTED EVERY BATTERY SINCE ES AND
# ASSERTED BY NOTHING**, and this gate's own comment said so: *"It is a
# REPORT."* FR found *"DEBUFF for seven"* — the census says **five**, and seven
# is the OFFENSE column — standing in `master.html`, in `CLAUDE.md` AND in
# `docs/state.md`, having drifted in all three. **The number the battery was
# already computing was three feet away from the sentence that disagreed with
# it.** One arm closes that, and it would have caught the slip the day it moved.
#
# **THE POPULATION IS EVERY CURRENT-TRUTH DOCUMENT, NOT THE TWO FR HAPPENED TO
# CHECK.** FR corrected `master.html` and one of `state.md`'s two copies and
# reported the sweep clean; FS found the figure still stale in `CLAUDE.md` and
# in `state.md`'s OTHER copy, which wraps `DEBUFF for` and `seven` across a line
# break and is invisible to a line-anchored read. Everything below is matched on
# a WHITESPACE-FLATTENED copy for that reason.
#
# **WHAT IS DELIBERATELY OUT OF THE POPULATION, AND WHY:** `docs/changelog.html`
# and `docs/design-notes.md` are DATED, PER-BATCH RECORDS — what a batch found
# and why it ruled as it did, newest first. They carry this figure too, as ES
# and FR wrote it at the time. **Correcting a dated entry is rewriting history**,
# which is the same reason `docs/talent-audit.html` and `docs/rune-audit.html`
# are kept as written. A record of a measurement is not a claim about today.
#
# **AND WHAT THIS ARM CANNOT SEE:** it reads the `TAG for <number>` shape. A
# document that states the same fact in another form — a table, a percentage, a
# sentence that names no tag — is not reached, and the liveness arm below is the
# only thing standing between that and a silent zero.
# **THE TWO THAT MUST STATE IT AND THE ONE THAT MAY.** `master.html` §6c states
# it as current truth and `docs/design-rules.md` carries it as a standing rule (the
# old `CLAUDE.md`'s copy moved there at the docs cleanup, 18 Dec), so a window
# missing from either is the extractor breaking rather than the claim going
# away. `docs/state.md` is REWRITTEN EVERY BATCH and its own rule is that it
# points at this gate instead of carrying a second copy — so it is swept if it
# has one and is not required to.
const CENSUS_DOCS_REQUIRED := ["res://docs/master.html", "res://docs/design-rules.md"]
const CENSUS_DOCS_SWEPT := ["res://docs/state.md"]


func _small_number(word: String) -> int:
	const W := {
		"zero": 0, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5,
		"six": 6, "seven": 7, "eight": 8, "nine": 9, "ten": 10,
		"eleven": 11, "twelve": 12,
	}
	var w := word.to_lower().strip_edges()
	if W.has(w):
		return int(W[w])
	if w.is_valid_int():
		return int(w)
	return -1


func _s4_documents_agree(met_at_two: Dictionary) -> void:
	var flat_rx := RegEx.new()
	flat_rx.compile("\\s+")
	# `TAG for <word>` inside a window opened by the phrase the claim is made in.
	var claim := RegEx.new()
	# A FIXED WINDOW, GREEDY AND BOUNDED. The claim runs ~70 characters from the
	# phrase; 200 covers it with room and is short enough that two claims in one
	# file cannot fall inside one window and hide the second — which is how a
	# greedy window loses a conjunction.
	# BATCH IT §3b — RE-POINTED: in `master.html` the claim's sentence ends 122 characters from the phrase and the fixed 200
	# ran 78 into the next one, so the pairs were also read in text the claim does not make. The window ends at the claim's
	# own sentence — the first full stop within 200 characters — and only a sentence longer than that keeps the cap, which
	# still ends inside it; each document asserts no window holds a sentence break short of its end.
	claim.compile("2\\+ threshold(.{0,200}?\\.(?= |<|$)|.{0,200})")
	var pair := RegEx.new()
	pair.compile("([A-Z]{4,8}) for ([a-zA-Z]+)")
	# **ONE ASSERTION PER DOCUMENT, NOT ONE PER FIGURE, AND THE REASON IS THIS
	# GATE'S CHECK COUNT.** `docs/state.md` is REWRITTEN EVERY BATCH and is inside
	# the swept population; a count that rose and fell with how many times that
	# file happened to state the claim would be a baseline nothing could hold,
	# and it would move in the batch AFTER the one that caused it, because
	# `state.md` is written after the verification run. **The arms below are a
	# fixed ten regardless of what the documents say.** The per-figure detail is
	# in the failure message, which is where it is useful anyway.
	var checked := 0
	var total_windows := 0
	for path in CENSUS_DOCS_REQUIRED + CENSUS_DOCS_SWEPT:
		var raw := preload("res://battle_source.gd").get_file_as_string(String(path))
		ok(raw.length() > 0, "§4: %s is missing or empty, so its census claims are unread" % path)
		if raw.length() == 0:
			continue
		var flat := flat_rx.sub(raw, " ", true)
		var here := 0
		var read_here := 0
		var wrong: Array = []
		for w in claim.search_all(flat):
			here += 1
			for m in pair.search_all(w.get_string(1)):
				var tag := m.get_string(1)
				if not met_at_two.has(tag):
					continue
				var said := _small_number(m.get_string(2))
				if said < 0:
					continue
				checked += 1
				read_here += 1
				if said != int(met_at_two[tag]):
					wrong.append("%s for %s (the census says %d)"
						% [tag, m.get_string(2), int(met_at_two[tag])])
		total_windows += here
		var spill := 0
		for w2 in claim.search_all(flat):
			var t2 := w2.get_string(1)
			var brk := t2.find(". ")
			if brk >= 0 and brk < t2.length() - 1:
				spill += 1
		ok(spill == 0, "§4: %d claim windows in %s run past the claim's own sentence" % [spill, path])
		ok(wrong.is_empty(),
			"§4: %s disagrees with the census THIS GATE JUST PRINTED: %s"
				% [path, ", ".join(PackedStringArray(wrong))])
		if CENSUS_DOCS_REQUIRED.has(String(path)):
			ok(here >= 1,
				"§4: %s no longer states the core-kit threshold claim — it is a document that carries it by rule, so this is the extractor breaking rather than the claim going away"
					% path)
		print("      %-28s %d claim window(s), %d figure(s) read" % [
			String(path).trim_prefix("res://"), here, read_here])
	# THE LIVENESS ARM, AND IT IS THE WHOLE OF WHAT MAKES THE ZERO ABOVE WORTH
	# ANYTHING. This sweep passes by finding no disagreement, which is what a
	# sweep that has stopped matching also does. **A window that opens on a
	# phrase can be closed by a rewording nobody thinks of as a change**, and
	# that failure prints a clean zero.
	ok(checked >= 4,
		"§4: only %d tag figures were compared against the printed census; a sweep matching nothing reads exactly like a clean one"
			% checked)
	ok(_small_number("five") == 5 and _small_number("ten") == 10 and _small_number("nope") == -1,
		"§4: the word reader is not reading words")
	print("    CHECKED %d stated tag figures in %d claim windows across %d documents"
		% [checked, total_windows, CENSUS_DOCS_REQUIRED.size() + CENSUS_DOCS_SWEPT.size()])


# ── §5 — A SPLASH PAYS FOR BREADTH ──────────────────────────────────────────
#
# **THE MACHINERY, AND NOT ONE SPLASH IS AUTHORED.** ES §5 redefines the
# category: a normal rune pays for DEPTH in one tag, a splash for BREADTH across
# tags. The live census of what a splash IS today is PRINTED — that is a report,
# because which specs should have one is content.
func _s5_breadth() -> void:
	print("\n§5 — a splash pays for breadth")
	var data: Dictionary = JSON.parse_string(
		preload("res://battle_source.gd").get_file_as_string("res://data/runes.json"))
	# ── BATCH EZ RE-POINTED THIS DERIVATION AND THE OLD ONE WAS STALE, NOT
	# BROKEN ────────────────────────────────────────────────────────────────
	# **A SPLASH USED TO BE "A SPEC RUNE WITH NO `lane`"**, which was exact
	# while every authored rune carried a lane: the old rule was one rune per
	# talent lane PLUS ONE SPLASH, so the empty field WAS the splash. ES §5
	# severed the lane rule, and **EZ's twenty-one carry no `lane` at all** —
	# under the old derivation all twenty-one read as splashes and the count
	# went 12 -> 33. The gate was reporting the absence of a retired field.
	#
	# **THE NEW DERIVATION IS ES §5's OWN DEFINITION: A SPLASH PAYS FOR
	# BREADTH.** It reads `RUNE_SHAPES`' secondary, which is the axis EZ §0
	# authors, so the two halves of "what a splash is" can never disagree again.
	# The RETIRED population keeps the `lane` reading, because that is the rule
	# those entries were authored under and re-deriving them under a rule they
	# never saw would be inventing history.
	var live: Array = []
	var retired: Array = []
	for id in data:
		var e: Dictionary = data[id]
		# BATCH HC §1 — a rune WRITTEN FOR a lineage, which is what the spec
		# scope said until the scope became the class (`written_for`, history).
		if String(e.get("written_for", "")) == "":
			continue
		if String(e.get("retired", "")) != "":
			# **BATCH FC — A RETIREMENT AFTER EZ IS NOT ONE OF THE TWELVE.** The
			# retired half keeps the `lane` reading because that is the rule
			# those entries were authored under — and FC §3 retires Split
			# Tongue, which was authored under the SHAPES charter instead and
			# carries no lane, so it read as a thirteenth splash for a
			# retirement doing exactly the right thing. **`RUNE_SHAPES`
			# MEMBERSHIP IS THE VINTAGE**: the 65 predate EZ §0's vocabulary and
			# carry no row, everything authored at EZ or since carries one, and
			# retiring a rune does not take its row away. Same repair as
			# `test_runes`' coverage walk, same reason, no vintage list.
			if not (Runes.rune_shape(String(id)) as Array).is_empty():
				continue
			if String(e.get("lane", "")) != "":
				continue
			retired.append(String(e["written_for"]))
		else:
			if not (Runes.rune_shape(String(id)) as Array).has("BREADTH"):
				continue
			live.append(String(e["written_for"]))
	live.sort()
	retired.sort()
	ok(retired.size() == 12,
		"§5: %d retired splashes, expected one per spec" % retired.size())
	# **THE FLOOR WAS THERE TO STOP THE SHAPE GOING QUIETLY EXTINCT, AND AT
	# BATCH FN IT WENT EXTINCT LOUDLY.** FK retired BREADTH going forward and FN
	# took it off the four runes that still carried it, so the live count is ZERO
	# by ruling rather than by neglect — which is the one case the floor was
	# never guarding against.
	#
	# **IT INVERTS RATHER THAN BEING DELETED, AND THE INVERSION IS THE STRONGER
	# CHECK.** A floor at four asked "has somebody let this rot?"; an equality at
	# zero asks "has somebody authored one against the ruling?", and that is a
	# question with a live answer. **ES §5's machinery is untouched below** —
	# `Runes.breadth_met` is kept and is still driven, because what was retired
	# is EZ §0's FRACTION over the drafted half, not ES §5's absolute count over
	# the bar, and the two were never the same question.
	ok(live.is_empty(),
		"§5: %d live runes carry a BREADTH label — FK retired the shape and FN took it off the last four (%s)"
			% [live.size(), live])
	print("    splashes: %d live (%s)" % [live.size(), ", ".join(live)])
	print("    splashes: %d retired (%s)" % [retired.size(), ", ".join(retired)])

	# THE PREDICATE, on a list whose breadth is known by construction. Both
	# directions, so a `breadth_met` wired to true fails here.
	var one_of_each: Array = []
	for t in Classes.TAG_ORDER:
		for nm in Classes.CARD_TAGS:
			if Array(Classes.CARD_TAGS[nm]).size() == 1 \
					and String(Array(Classes.CARD_TAGS[nm])[0]) == String(t):
				one_of_each.append(String(nm))
				break
	var want: int = one_of_each.size()
	var probe_pick := "%s, the first single-tag card of each tag in TAG_ORDER, in CARD_TAGS order" % [one_of_each]
	ok(want >= 3, "§5: only %d tags have a single-tag card to build a probe from" % want)
	ok(Classes.tag_breadth(one_of_each) == want,
		("§5: %d single-tag cards read breadth %d" % [
			want, Classes.tag_breadth(one_of_each)]) + " — %s" % probe_pick)
	ok(Runes.breadth_met(one_of_each, want),
		"§5: a breadth test AT the live spread is not met" + " — %s" % probe_pick)
	ok(not Runes.breadth_met(one_of_each, want + 1),
		"§5: a breadth test ABOVE the live spread reads as met" + " — %s" % probe_pick)
	ok(not Runes.breadth_met([], 1), "§5: an empty loadout meets a breadth test")
