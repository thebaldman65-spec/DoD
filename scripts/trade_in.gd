# ══ BATCH MA — TRADE IN, AT THE PEDDLER (`DoD/design/draft-and-builds.md` §1, the designer's, 26 Dec) ══════════════════════
#
# The heroes give up one ability or rune a hero owns and take one of three in its place: an ability for an ability, a rune for
# a rune, from the same class and for the same hero. This file holds the rules; `Run` holds the state (`trades_made`,
# `pending_trade`, both saved) and `scripts/trade_panel.gd` draws it on the Peddler's screen.
#   · **Paid first, seen after.** `pay` takes the gold, takes the piece and rolls the three; `take` answers. Between the two the
#     trade waits on `Run.pending_trade`, saved as it is paid, so a quit comes back to the same three and no trade is a free look.
#   · **What was given up goes back to the pool** and is never among the three. An opening card is written on the member
#     (`GIVEN`): the kit is built without it (`Classes.opening_kit`), its slot is free, and the picks may offer it again.
#   · **A core rune and a crest rune are never given up or offered**, and neither is the class basic (every fight's fallback,
#     `abilities[0]`) nor Summon Companion (the one card a companion comes from).
#   · **At most one of the three waits on something nobody here has**, labelled as a pick labels it (`Run.party_pick_waits_label`).
# It names no autoload: `run` is passed in, so a `--script` gate compiles it.
extends RefCounted

const PRICE := 50       # the first trade of a run (the designer's starting value)
const PRICE_STEP := 25  # what each trade after it adds
const SIZE := 3
const GIVEN := "traded_in"  # the member's key: every ability name he has given up this run


# What the next trade costs: the figure, less the discount every listed price honours.
static func price(run: Node) -> int:
	var base: int = PRICE + PRICE_STEP * int(run.get("trades_made"))
	return maxi(int(round(base * (1.0 - float(run.call("relic_add", "shop_discount"))))), 1)


static func given(member: Dictionary) -> Array:
	return member.get(GIVEN, [])


# The core rune (engine id) hero `member` wears that brings opening card `card`, or "".
static func brought_by(member: Dictionary, card: String) -> String:
	for pid in Runes.held_engines(member):
		if Classes.engine_enablers(String(pid)).has(card):
			return String(pid)
	return ""


# The opening cards he gave up that the picks may offer him again: a kit card always, a core rune's card while he wears that
# core (it does little without it). Any other card is in its own pool already.
static func opening_back(member: Dictionary) -> Array:
	return given(member).filter(func(n): return Classes.class_kit_holds(String(member.get("key", "")), String(n)) \
		or brought_by(member, String(n)) != "")


# The ability rune `id` works on, when this hero gave it up and does not have it back; else "".
static func missing_card(member: Dictionary, id: String) -> String:
	var req := String(Runes.config(id).get("requires_ability", ""))
	if req == "" or not given(member).has(req) or Runes.kit_names(member).has(req):
		return ""
	return req


# Everything hero `i` could be asked to give up, in the order his panel lists it: {kind, name, state, why}. `why` is "" when
# he can. Core runes are not listed, nor is the crest.
static func pieces(run: Node, i: int, exclude: Array = []) -> Array:
	var m: Dictionary = (run.get("party") as Array)[i]
	var out: Array = []
	var carried: Array = run.call("equipped_ability_names", m)
	for n in (run.call("opening_kit_names", m) as Array):
		out.append({"kind": "ability", "name": String(n), "state": "opening"})
	for n in (run.call("earned_ability_names", m) as Array):
		out.append({"kind": "ability", "name": String(n), "state": "" if carried.has(n) else "benched"})
	for r in m.get("runes", []):
		out.append({"kind": "rune", "name": String(r["name"]), "state": "worn" if bool(r.get("equipped", false)) else "held"})
	for p in out:
		p["why"] = refusal(run, i, String(p["kind"]), String(p["name"]), exclude)
	return out


# Why this piece cannot be traded, or "". The purse is not asked here (`pay` asks it).
static func refusal(run: Node, i: int, kind: String, name: String, exclude: Array = []) -> String:
	var m: Dictionary = (run.get("party") as Array)[i]
	if kind == "ability":
		if String(Classes.kit(String(m["key"]))[0].display_name) == name:
			return "%s is the class's basic attack: every hero keeps it." % name
		if name == Classes.PET_CARD:
			return "%s is where the Hunter's companion comes from: it stays." % name
	if left(run, i, kind, name, exclude) == 0:
		return "Nothing is left to offer in its place."
	return ""


# How many the Peddler could show for this piece: three, or what there is.
static func left(run: Node, i: int, kind: String, name: String, exclude: Array = []) -> int:
	var p := pool(run, i, kind, name, exclude)
	return mini(SIZE, (p["ready"] as Array).size() + mini(1, (p["needs"] as Array).size()))


# What could stand in its place: `ready`, and `needs` (what waits on a core nobody wears, or a builder nobody seats). Asked
# as the party would stand with the piece gone, on a copy of the hero, so the count before the payment is the roll's own.
static func pool(run: Node, i: int, kind: String, name: String, exclude: Array = []) -> Dictionary:
	var party: Array = run.get("party")
	var was: Dictionary = party[i]
	party[i] = was.duplicate(true)
	_give_up(run, party[i], kind, name)
	var got: Dictionary = _pool_now(run, i, kind, name, exclude)
	party[i] = was
	return got


static func _pool_now(run: Node, i: int, kind: String, name: String, exclude: Array) -> Dictionary:
	var both: Dictionary = run.call("party_draft_cards" if kind == "ability" else "party_rune_ids", i)
	var out := {}
	for side in ["ready", "needs"]:
		out[side] = (both[side] as Array).filter(func(x):
			var nm := String(x) if kind == "ability" else Runes.display_name(Runes.config(String(x)))
			return nm != name and not exclude.has(nm) and (kind == "ability" or not Runes.is_engine_rune(String(x))))
	return out


# The piece leaves the hero. Returns how it stood: {equipped, at}.
static func _give_up(run: Node, m: Dictionary, kind: String, name: String) -> Dictionary:
	if kind == "rune":
		var runes: Array = m.get("runes", [])
		for at in runes.size():
			if String(runes[at]["name"]) == name:
				var worn := bool((runes[at] as Dictionary).get("equipped", false))
				runes.remove_at(at)
				return {"equipped": worn, "at": at}
		return {}
	var earned: Array = run.call("earned_ability_names", m)
	var carried: Array = run.call("equipped_ability_names", m)
	var on := carried.has(name) or not earned.has(name)
	if earned.has(name):
		earned.erase(name)
		carried.erase(name)
		m["bm_abilities"] = earned
		m["bm_equipped"] = carried
	if not given(m).has(name):
		m[GIVEN] = given(m) + [name]
	return {"equipped": on, "at": -1}


# Pay for the trade: the gold goes, the piece goes, the three are rolled and wait on `Run.pending_trade`. Returns why not, or
# "". A trade is a purchase (`peddler_purchases`), so it breaks the Oath of Poverty.
static func pay(run: Node, i: int, kind: String, name: String, exclude: Array = []) -> String:
	if not (run.get("pending_trade") as Dictionary).is_empty():
		return "A trade is waiting."
	var party: Array = run.get("party")
	if i < 0 or i >= party.size() \
			or not pieces(run, i, exclude).any(func(p): return p["kind"] == kind and p["name"] == name):
		return "That is not the hero's to give."
	var why := refusal(run, i, kind, name, exclude)
	if why != "":
		return why
	var cost := price(run)
	if int(run.get("gold")) < cost:
		return "Needs %d gold (the heroes have %d)." % [cost, int(run.get("gold"))]
	run.set("gold", int(run.get("gold")) - cost)
	run.call("tally_add", "gold_spent", cost)
	run.set("trades_made", int(run.get("trades_made")) + 1)
	var stood := _give_up(run, party[i], kind, name)
	var both := _pool_now(run, i, kind, name, exclude)
	var entries: Array = []
	for side in ["ready", "needs"]:
		for x in both[side]:
			var e := {"hero": i, "needs": side == "needs"}
			e["name" if kind == "ability" else "id"] = String(x)
			entries.append(e)
	var offer: Array = []
	for e in run.call("_draw_party_offer", entries, SIZE):
		offer.append({"hero": i, "name": e["name"]} if kind == "ability" \
			else {"hero": i, "rune": run.call("_apply_rune_power", Runes.build(String(e["id"])))})
	run.set("pending_trade", {"hero": i, "kind": kind, "gave": name, "equipped": stood["equipped"], "at": stood["at"],
		"offer": offer})
	run.call("track_add", "peddler_purchases")
	return ""


# Take the `k`-th of the three: it stands where the given piece stood — carried or worn if that was, and an ability that finds
# no free slot (it replaced a core rune's card, which takes none) is benched. Returns {hero, name, on}, or {} for a bad `k`.
static func take(run: Node, k: int) -> Dictionary:
	var t: Dictionary = run.get("pending_trade")
	var offer: Array = t.get("offer", [])
	if k < 0 or k >= offer.size():
		return {}
	var e: Dictionary = offer[k]
	var m: Dictionary = (run.get("party") as Array)[int(e["hero"])]
	var on := bool(t.get("equipped", false))
	run.set("pending_trade", {})
	if e.has("name"):
		on = on and not bool(run.call("ability_slots_full", m))
		run.call("hold_ability", m, String(e["name"]), on)
		return {"hero": int(e["hero"]), "name": String(e["name"]), "on": on}
	var rune: Dictionary = e["rune"]
	rune["equipped"] = on
	var runes: Array = m.get("runes", [])
	runes.insert(clampi(int(t.get("at", runes.size())), 0, runes.size()), rune)
	m["runes"] = runes
	return {"hero": int(e["hero"]), "name": String(rune["name"]), "on": on}
