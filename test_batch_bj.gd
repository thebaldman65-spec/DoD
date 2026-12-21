# test_batch_bj.gd — THE FULL AUDIT: dead code deleted (not left unreachable),
# the victory sync deduplicated, the signature-payoff instrument, and the
# tooltip corrections. Run:
#   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
#       --script test_batch_bj.gd
#
# THE BA PATTERN THROUGHOUT §1: a deleted field is asserted to NOT EXIST —
# never to be empty — so a later batch cannot quietly write one back. The
# deliberate keeps are asserted PRESENT for the same reason in reverse: this
# batch decided them, and a later "cleanup" that deletes one should trip a
# test and read the decision first.
#
# Source checks only need file reads; the one runtime section (the shared
# victory sync) drives BattleUnit math directly and never spawns a scene, so
# the whole suite is safe in _initialize (no autoload is touched — the AN
# gotcha does not apply).
extends SceneTree

var checks := 0
var fails := 0


func ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL: " + msg)


func _initialize() -> void:
	var usrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/unit.gd")
	var bsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/battle.gd")
	var rsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/run_state.gd")
	var ssrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/run_sim.gd")
	var nsrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/runes.gd")
	var csrc := preload("res://battle_source.gd").get_file_as_string("res://scripts/classes.gd")

	# ---------- §1: the five dead fields DO NOT EXIST ----------
	ok(not usrc.contains("var below_half_last"),
		"§1: below_half_last (no writer, no reader) is deleted")
	ok(not usrc.contains("var was_frozen"),
		"§1: was_frozen (written, never read since AS) is deleted")
	ok(not bsrc.contains("was_frozen = true"),
		"§1: ...and its one write site went with it")
	ok(not usrc.contains("var companion_hp_bonus"),
		"§1: companion_hp_bonus (read, no writer since AY) is deleted")
	ok(not bsrc.contains("companion_hp_bonus\n") or not bsrc.contains("+ hunter.companion_hp_bonus"),
		"§1: ...and its +0 arithmetic went with it")
	ok(not usrc.contains("var infusion_ranks"),
		"§1: infusion_ranks (Dark Infusion died in the AX re-author) is deleted")
	ok(not bsrc.contains("attacker.infusion_ranks"),
		"§1: ...and its dead branch went with it")
	ok(not usrc.contains("var chain_reaction_ranks"),
		"§1: chain_reaction_ranks (vault family member whose read site was already gone) is deleted")

	# ---------- §1: the six uncalled functions DO NOT EXIST ----------
	for fname in ["func relic_active", "func slot_type", "func owed_rune_picks",
			"func modifier_name", "func owed_upgrade_picks"]:
		ok(not rsrc.contains(fname),
			"§1: run_state.gd's %s (zero callers) is deleted" % fname)
	ok(not nsrc.contains("func generate_spec"),
		"§1: Runes.generate_spec (stranded by AN's spec-opening retirement) is deleted")

	# ---------- §1: the never-applied status row and the rests survivors ----------
	var battle_script: GDScript = load("res://scripts/battle.gd")
	ok(not battle_script.STATUS_INFO.has("bleed"),
		"§1: STATUS_INFO has no 'bleed' row (never applied; the chip is synthesized from bleed_buildup)")
	ok(not rsrc.contains("\"rests\": 0"),
		"§1: the run tally template has no 'rests' key (no writer existed)")
	ok(not bsrc.contains("Rests taken: %d"),
		"§1: the run summary no longer prints a rests line that could only read 0 (the comment naming the deletion is the record and stays)")
	ok(not ssrc.contains("\"miniboss\", \"rest\","),
		"§1: the report's taken-vs-offered loop no longer iterates a type the line cannot deal")

	# ---------- §1: the deliberate keeps are PRESENT (decisions, not oversights) ----------
	ok(bsrc.contains("const CONVICTION_NO_CONSUME_SHARE := 0.5"),
		"§1 KEEP: the AY §9 half-growth rule stands (test_batch_ay drives it; revived by any future partial-consume release)")
	# **BATCH DY §3 — THE KEEP BECAME A DELETION, AND THIS IS THE SITE THAT
	# RECORDS IT.** BJ swept for dead symbols and DELIBERATELY KEPT
	# `CLASS_POOLS`, on the stated reason that it "stands ready for the day the
	# class draw reopens". That reason stood for eighteen batches while the
	# container held SEVEN abilities reachable by nothing — DV named them, DX
	# priced the options, DY ruled. **A KEEP IS A DECISION AND IT CAN EXPIRE**;
	# BJ's assertion is inverted rather than deleted, so this file still records
	# what happened to a symbol it once protected.
	ok(not csrc.contains("const CLASS_POOLS"),
		"§1 KEEP EXPIRED: CLASS_POOLS is DELETED (DY §3) — the seven it alone listed were re-homed first")
	# **AND THE SEVEN ARE NOT JUST 'STANDING' ANY MORE — THEY ARE REACHABLE.**
	# BJ's message read "reachable only through the dead class draw", which was
	# the true and damning half of the keep. Each one is now in a live pool, and
	# THAT is the claim worth pinning: a vault entry with no pool is the state
	# this project spent eighteen batches paying for.
	var dy_homes := {
		"Rallying Shout": "warden", "Arcane Surge": "arcanist",
		"Reality Fracture": "arcanist", "Divine Wrath": "inquisitor",
	}
	for vname in dy_homes:
		ok(csrc.contains("\"%s\":" % vname),
			"§1 KEEP: vault entry %s still holds the ONE def of a live card" % vname)
		ok(Classes.spec_draft_pool(String(dy_homes[vname])).has(vname),
			"§1+DY: ...and it is DRAFTABLE from the %s pool" % dy_homes[vname])
	ok(Classes.class_draft_pool("mage").has("Mana Shield"),
		"§1+DY: Mana Shield is drawn class-wide by every Mage spec")
	for bossname in ["Dawnbreak", "Sanctuary"]:
		ok(csrc.contains("\"%s\":" % bossname),
			"§1 KEEP: vault entry %s still holds the ONE def of a live card" % bossname)
		ok(Classes.spec_pool("holy").has(bossname),
			"§1+DY: ...and Holy earns it from a zone boss")
	ok(usrc.contains("var icy_veins_charge"),
		"§1 KEEP: the AS vault-pattern cryo family stands (documented keeps)")
	ok(usrc.contains("var pyromaniac_ranks"),
		"§1 KEEP: pyromaniac_ranks stands (the White Flame's inert clause, pinned by test_batch_ar)")

	# ---------- §1: the victory sync is ONE implementation ----------
	ok(usrc.contains("func sync_victory_state"),
		"§1: BattleUnit.sync_victory_state exists")
	ok(bsrc.contains("heroes[i].sync_victory_state(Run.party[i])"),
		"§1: battle.gd's victory branch calls it")
	ok(ssrc.contains("battle.heroes[i].sync_victory_state(run.party[i])"),
		"§1: RunSim's victory path calls the same one")
	ok(not bsrc.contains("- heroes[i].conviction_hp_gained")
		and not ssrc.contains("- h.conviction_hp_gained"),
		"§1: neither old copy of the three-field arithmetic survives")

	# The sync's math, driven directly (the three signs, the 20% return floor,
	# the clamp, the Mana write) — deliberately different magnitudes so a sign
	# error cannot hide in a cancellation (test_batch_bb's rule).
	# A BARE `BattleUnit.new()` HAS NO NAMEPLATE, AND THAT IS WHERE BJ'S THREE
	# SCRIPT ERRORS CAME FROM (repaired by Batch CD). `sync_victory_state`
	# opens with `expire_fortified_spirit`, which calls `remove_status`
	# UNCONDITIONALLY — idempotence is what makes the unconditional call safe —
	# and `remove_status` refreshes the chip row, whose `_chips_root` only
	# exists once a plate is built. Three drives, three throws.
	#
	# THEY ABORTED ONLY `_refresh_chips`, not this function, so bj's own count
	# never moved and all three were harmless stderr noise (BX reproduced them
	# on unmodified HEAD and recorded exactly that). THEY ARE STILL REPAIRED,
	# because a suite that spews throws is a suite nobody reads the stderr of —
	# and the seventh throw in this battery is the one that WAS eating checks.
	#
	# THE FIX IS BX'S OWN LESSON, WHICH IS THAT UNIT-SIDE CODE WANTS A REAL
	# UNIT: build the plate. It costs one detached Node2D and needs no scene,
	# no autoload and no battle, so this suite stays safe in `_initialize`.
	var plate := Node2D.new()
	var u := BattleUnit.new()
	u.build_plate(plate)
	u.max_hp = 300
	u.hp = 0
	u.tenacity_hp_gained = 45
	u.conviction_hp_gained = 30
	u.rot_hp_lost = 100
	u.resource_name = "Mana"
	u.resource = 61
	var member := {}
	u.sync_victory_state(member)
	ok(int(member["max_hp"]) == 325,
		"§1: save_max = 300 - 45 - 30 + 100 = 325 (got %s)" % str(member.get("max_hp")))
	ok(int(member["hp"]) == 65,
		"§1: a fallen hero returns at 20%% of the restored max (got %s)" % str(member.get("hp")))
	ok(int(member["mana"]) == 61,
		"§1: the Mana pool follows the hero out of the fight")
	u.hp = 9999
	u.sync_victory_state(member)
	ok(int(member["hp"]) == 325,
		"§1: hp is clamped under the restored maximum in the same step")
	var plate2 := Node2D.new()
	var u2 := BattleUnit.new()
	u2.build_plate(plate2)
	u2.max_hp = 200
	u2.hp = 150
	u2.resource_name = "Rage"
	u2.resource = 40
	var member2 := {}
	u2.sync_victory_state(member2)
	ok(not member2.has("mana"),
		"§1: a Rage hero writes no mana key")
	# The plates are siblings, not children (battle.gd's rule), so they are
	# freed alongside rather than with the units.
	u.free()
	u2.free()
	plate.free()
	plate2.free()

	# ---------- §3a: the signature instrument ----------
	ok(battle_script.signature_report_block({}) == "",
		"§3a: signature_report_block is \"\" when nothing was banked (the report-line rule)")
	var one := {"sigb_conviction_trash": 10.0, "sig_conviction_trash": 7.0}
	var blk: String = battle_script.signature_report_block(one)
	ok(blk.contains("Devout releases/battle: trash 0.70"),
		"§3a: a banked row renders its trash rate (got: %s)" % blk)
	ok(blk.contains("boss 0.00 (n=0)"),
		"§3a: an unmet boss half reads n=0 rather than pretending a rate was measured")
	ok(not blk.contains("Cryomancer"),
		"§3a: specs that never stood print no row")
	var two := {"sigb_permafrost_boss": 4.0, "sig_permafrost_boss": 8.0,
		"sig2_permafrost_boss": 2.0}
	var blk2: String = battle_script.signature_report_block(two)
	ok(blk2.contains("freezes/battle: trash 0.00 (n=0) | boss 2.00 (n=4)")
		and blk2.contains("holds >=3 turns: trash 0.00 | boss 0.50"),
		"§3a: the second moment renders beside the first (got: %s)" % blk2)
	ok(battle_script.SIG_LABELS.size() == 12,
		"§3a: all twelve specs carry a signature label")
	ok(bsrc.contains("func _sig(") and bsrc.contains("if sim:\n\t\t_b_sig["),
		"§3a: the slice helper exists and books only under sim")
	ok(ssrc.contains("signature_report_block"),
		"§3a: RunSim's report prints the table (a run is the standard source — only a run meets a boss)")

	# ---------- §2: the tooltip corrections hold ----------
	# **BATCH FX — THREE OF BJ's TOOLTIP CORRECTIONS ARE DELETED WITH THEIR
	# SUBJECT (DG §2), AND THIS IS THE SITE THAT RECORDS IT. 3 CHECKS REMOVED.**
	# BJ pinned three corrections it had made to TALENT NODES, each read out of
	# the deleted spec trees: (1) Unbroken Watch (`bm_unbroken`) paying the +1
	# its gate-only read site grants — its payload and its `scale.step` both 1,
	# where the tooltip had said +2; (2) the Warden's row-1 node (`wd_ricochet`)
	# spelled Ricochet, where it had read Richocet; and (3) Kiln-Forged
	# (`py_undying_flame`, re-pointed there by BS §3 when Cauterise stopped
	# reading a drain) stating the board gate its read site enforces — "3 or
	# more enemies are Burning". Each asked what ONE NODE'S AUTHORED TEXT said,
	# and FX deleted the twelve spec trees and all 324 of their nodes, so there
	# is no node, name, desc or scale left to read. NONE OF THE THREE HAS A
	# SUCCESSOR: no node of the one tree writes `unbroken_watch`,
	# `ricochet_ranks` or `kiln_forged_at`, and no rune does either, so there is
	# no live text to re-point them at. THE READ SITES STAND (dormant, not
	# deleted), and the one BJ pinned as a SHAPE is still pinned just below.
	ok(bsrc.contains("if u.unbroken_watch > 0 and not tick_b.damaged_since_turn:"),
		"§2: Unbroken Watch's read site is still the gate-only shape BJ corrected its desc to (dormant since FX)")
	# Reality Fracture's perfect was INERT and pinned as such (the White Flame
	# pattern): implementing it is a design decision a later batch must make
	# against this check, not a drive-by. **RE-POINTED AT IJ §2, WHICH RULED EVERY
	# DISAGREEMENT REPAIRED**: the +1 Resonance is paid at every grade, so the words
	# moved to the Perfect the strike does pay — the grade's harder blow. A Perfect of
	# its own is still the designer's to make (IJ's report names the card).
	# **AND IK §3b MADE IT, BY RULING — THE LATER DECISION THIS PIN WAS WAITING FOR.** The Perfect
	# banks the engine's grant a second time, so the pin is re-pointed to the decision: the words
	# say it, and battle.gd's Resonance block carries the one line that pays it, on a Perfect only.
	var rf_perfect := _card_words("Reality Fracture", true)
	ok(rf_perfect.contains("Arcanist") and rf_perfect.contains("Resonance"),
		"§2 PINNED: Reality Fracture's perfect states the Resonance it banks (IK §3b)...")
	ok(bsrc.contains('if ab.display_name == "Reality Fracture" and is_perfect:'),
		"§2 PINNED: ...and battle.gd pays it on a Perfect, and only there (IK §3b)")
	# The ability descs corrected toward the code.
	# Since IJ §2 the drip's figure is a token, so the words are read as the card shows them.
	ok(_card_words("Consecrated Ground", false).contains("kindled 1 Faith"),
		"§2: Consecrated Ground's tooltip states its Faith drip")
	# BATCH CQ §3 — CL's LIVE VALUES, NOT A FOLD. Explosive Shot still runs a
	# check and still states a perfect; CL replaced the authored "12% of
	# Attack" with the `{atk:12}` token that `Classes.resolve_values` expands
	# at render time, so the unit is stated by the RESOLVER now. The card is
	# not one of CN's 105 — its perfect survives.
	ok(csrc.contains("\"perfect_text\": \"Deals {atk:12}\""),
		"§2: Explosive Shot's perfect states its unit through CL's token")
	ok(_card_words("Shrapnel Charge", false).contains("20% of Attack as nature"),
		"§2: Shrapnel Charge states its unit")
	# RE-POINTED AT BATCH BX §4 (prose only — "beasts" became "companions").
	# BJ's question survives whole: the desc must not go back to claiming 15%
	# for the ones that are STANDING, which is the doc drift BJ found.
	# RE-POINTED AT BATCH LG (prose only — the pronoun went, so the clause names each companion).
	ok(csrc.contains("each living\\ncompanion makes its own strike"),
		"§2: Call of the Wild no longer claims 15% for present companions")
	# The rune descs corrected toward their payloads.
	var runes_json := preload("res://battle_source.gd").get_file_as_string("res://data/runes.json")
	ok(runes_json.contains("leaves Poison AND Cripple behind"),
		"§2: the Weeping Wound states its Cripple carrier")
	ok(runes_json.contains("swells his maximum Mana 10%"),
		"§2: the Wide Current states its Mana clause")
	# BATCH DP — THE NEEDLE FOLLOWED ITS TEXT, WHICH IS DM's `test_batch_al`
	# REPAIR IN A SECOND PLACE. The assertion is that the rune STATES the Ruin
	# it marks, and it still does; what moved is who catches it. Spread of
	# Madness was re-pointed off PSYCHOSIS (no guaranteed applier) onto the
	# passive's own mark, so there is no "newly maddened" left to name. The
	# needle names the CLAUSE rather than a bare number, for AL's reason.
	ok(runes_json.contains("which catches 1 Ruin"),
		"§2: the Whispering Dark states the Ruin mark AX said it must")
	ok(runes_json.contains("drinks 6% more per stack"),
		"§2: the Hollow Chalice states its true per-stack rate")
	ok(runes_json.contains("her instant heals can CRIT"),
		"§2: the Open Hand states the heal-crit gate it unlocks")
	# The glossary corrected toward the code.
	var glossary := preload("res://battle_source.gd").get_file_as_string("res://data/glossary.json")
	# BATCH BM RE-POINTED THESE TWO. BJ's question — does the glossary describe
	# the LIVE economy rather than a dead one — is exactly the right question
	# and is unchanged; BM replaced the economy underneath it, so the strings
	# move with it. A cell costs by TIER now, and nothing in a run pays a point.
	# **BATCH FX RE-POINTED THE FIRST AGAIN, FOR BM's OWN REASON.** BM's tier
	# was a band of three ROWS ("rows 1-3 cost 1 point"); the one tree has no
	# rows, and `talent_cost` prices the TIER itself now. Same question, same
	# label — the needle moved with the economy's new noun.
	# Since IJ §2 the tier prices are tokens `Glossary._load` resolves, so this one is read as shown.
	var gloss_shown := ""
	for ge in Glossary.entries():
		gloss_shown += String(ge.get("short", "")) + "\n" + String(ge.get("long", "")) + "\n"
	ok(gloss_shown.contains("tier 1 cells cost 1 point"),
		"§2: talent_cost describes the TIER pricing")
	ok(not glossary.contains("ceil(N/3)"),
		"§2: ...and the AI-era curve is gone from it")
	ok(glossary.contains("NOTHING IN A RUN AWARDS ONE"),
		"§2: talent_points describes the META schedule")
	ok(glossary.contains("three slots per hero"),
		"§2: the runes entry describes the flat 3 slots")
	ok(not glossary.contains("restored by rests"),
		"§2: res_mana no longer promises rests")
	# feat/party-picks — the per-hero trophy became two picks for the heroes; the class's trophy pool (LS: the three lineages'
	# shelves as one) is named in its own sentence.
	ok(glossary.contains("A class's trophies are its three lineages' shelves together"),
		"§2: boss_trophies covers all twelve pools")

	print("test_batch_bj: %d checks, %d failures" % [checks, fails])
	quit(1 if fails > 0 else 0)


# A card's words as a surface shows them (its tokens resolved at `Ability.make`), line breaks read as spaces.
func _card_words(card: String, perfect: bool) -> String:
	for ab in Classes.ability_corpus():
		if ab.display_name == card:
			return String(ab.perfect_text if perfect else ab.description).replace("\n", " ")
	return ""
