# THE ASH MARKET (feat/event-ash-market) — a sealed-bid market, played from an event's `auction` block in data/events.json.
#
# The data holds everything a designer would tune: the rivals (name, purse range, the purse word shown, and which rule
# they follow), the lots in their order (name, kind, rank, what winning pays as event verbs), the covered lot (how often,
# what it replaces, what may be under it), the class and core rune readings (each one an ordinary requirement) and the
# closing line. This file holds only what data cannot say: the three rival rules, the deal, and the sale.
#
# THE RULES, as `auction.rivals[].rule` names them (design: Event 6, the rivals' table):
#   kind_only        bids its whole remaining purse on a lot whose SHOWN kind is in `kinds`, nothing on any other. A
#                    covered lot shows the kind "covered", so a relic under the cloth is not seen.
#   flat             bids `amount` (or what is left, if less) on every lot.
#   all_on_cheapest  bids its whole purse on the cheapest lot of the market as dealt (the lowest `rank`; the covered lot
#                    carries rank 0, so it is the cheapest when it is dealt), nothing on any other.
# A rival stared down sits out the lot it was stared down on, and bids nothing there.
#
# THE SALE: every bidder makes one sealed bid; the highest wins and pays exactly its bid. A tie between the heroes and a
# rival goes to the rival, unless the `ties` reading's requirement holds. Rivals that tie with each other: the first in
# the table's order. A bid of 0 is no bid, and a lot nobody bids on goes unsold. Only the winning bid is announced.
#
# THE STATE rides `Run.event_state.auction` (saved wholesale with the event, v19): the dealt lots, the covered lot's
# hidden contents, each rival's purse, who sits out where, which readings were used, and the announced results.
extends RefCounted


static func cfg(id: String) -> Dictionary:
	return Events.config(id).get("auction", {})


static func is_auction(id: String) -> bool:
	return not cfg(id).is_empty()


# The market in progress, dealt the first time it is asked for. `force_covered` is the debug door's: 1 deals the covered
# lot, 0 deals none, -1 rolls it as a run does.
static func state(run: Node, id: String, force_covered := -1) -> Dictionary:
	var st := Events.session(run, id)
	if not (st.get("auction") is Dictionary):
		st["auction"] = _deal(id, force_covered)
	return st["auction"]


static func _deal(id: String, force_covered: int) -> Dictionary:
	var a := cfg(id)
	var lots: Array = []
	for lot in a.get("lots", []):
		lots.append(String(lot.get("id", "")))
	var covered := ""
	var cov: Dictionary = a.get("covered", {})
	if not cov.is_empty():
		var one_in := maxi(int(cov.get("one_in", 0)), 0)
		var dealt := force_covered == 1 or (force_covered == -1 and one_in > 0 and randi_range(1, one_in) == 1)
		var contents: Array = cov.get("contents", [])
		if dealt and not contents.is_empty():
			lots[clampi(int(cov.get("replaces", 0)), 0, lots.size() - 1)] = String(cov.get("id", "covered"))
			covered = String((contents.pick_random() as Dictionary).get("id", ""))
	var purses := {}
	for rv in a.get("rivals", []):
		var span: Array = rv.get("purse", [0, 0])
		purses[String(rv["id"])] = randi_range(int(span[0]), int(span[span.size() - 1]))
	return {"lots": lots, "covered": covered, "at": 0, "purses": purses, "sits_out": {}, "used": {}, "log": []}


# The lot `lot_id` as the market shows it: an entry of `lots`, or the covered lot.
static func lot_cfg(id: String, lot_id: String) -> Dictionary:
	var a := cfg(id)
	var cov: Dictionary = a.get("covered", {})
	if not cov.is_empty() and lot_id == String(cov.get("id", "covered")):
		return cov
	for lot in a.get("lots", []):
		if String(lot.get("id", "")) == lot_id:
			return lot
	return {}


static func is_covered(id: String, lot_id: String) -> bool:
	var cov: Dictionary = cfg(id).get("covered", {})
	return not cov.is_empty() and lot_id == String(cov.get("id", "covered"))


# What is under the cloth: one entry of the covered lot's `contents`.
static func covered_contents(run: Node, id: String) -> Dictionary:
	var want := String(state(run, id).get("covered", ""))
	for c in cfg(id).get("covered", {}).get("contents", []):
		if String(c.get("id", "")) == want:
			return c
	return {}


static func done(run: Node, id: String) -> bool:
	var s := state(run, id)
	return int(s.get("at", 0)) >= (s.get("lots", []) as Array).size()


static func current_lot(run: Node, id: String) -> String:
	var s := state(run, id)
	return "" if done(run, id) else String((s["lots"] as Array)[int(s["at"])])


static func rival_cfg(id: String, rid: String) -> Dictionary:
	for rv in cfg(id).get("rivals", []):
		if String(rv.get("id", "")) == rid:
			return rv
	return {}


static func purse(run: Node, id: String, rid: String) -> int:
	return int((state(run, id).get("purses", {}) as Dictionary).get(rid, 0))


# The index, in the market as dealt, of its cheapest lot (the lowest rank; the first of equals).
static func cheapest_index(run: Node, id: String) -> int:
	var lots: Array = state(run, id).get("lots", [])
	var best := -1
	var best_rank := 0
	for i in lots.size():
		var r := int(lot_cfg(id, String(lots[i])).get("rank", i + 1))
		if best == -1 or r < best_rank:
			best = i
			best_rank = r
	return best


# What rival `rid` bids on the lot now up. Its rule, its purse, and whether it was stared down on this lot.
static func rival_bid(run: Node, id: String, rid: String) -> int:
	var s := state(run, id)
	if done(run, id):
		return 0
	var at := int(s["at"])
	if s.get("sits_out", {}).has(rid) and int(s["sits_out"][rid]) == at:
		return 0
	var rv := rival_cfg(id, rid)
	var have := purse(run, id, rid)
	var lot := lot_cfg(id, current_lot(run, id))
	match String(rv.get("rule", "")):
		"kind_only":
			return have if (rv.get("kinds", []) as Array).has(String(lot.get("kind", ""))) else 0
		"flat":
			return mini(int(rv.get("amount", 0)), have)
		"all_on_cheapest":
			return have if at == cheapest_index(run, id) else 0
	push_warning("EventAuction: unknown rival rule '%s'" % String(rv.get("rule", "")))
	return 0


# A reading (spy, appraise, stare, ties): "" when the party has it, otherwise why not. A reading the data does not hold
# is never had.
static func reading_refusal(run: Node, id: String, reading: String) -> String:
	var r: Dictionary = cfg(id).get("readings", {}).get(reading, {})
	if r.is_empty():
		return "The market has no such reading."
	return Events.failed_reason(run, r.get("requires", {}))


static func has_reading(run: Node, id: String, reading: String) -> bool:
	return reading_refusal(run, id, reading) == ""


# Whether a reading the party has can still be used: once each, a market. Appraise only while the covered lot is unsold;
# stare only on a lot not yet sold.
static func can_use(run: Node, id: String, reading: String) -> bool:
	if not has_reading(run, id, reading) or done(run, id):
		return false
	var s := state(run, id)
	if (s.get("used", {}) as Dictionary).has(reading):
		return false
	if reading == "appraise":
		return String(s.get("covered", "")) != "" and _covered_unsold(run, id)
	return reading == "spy" or reading == "stare"


static func _covered_unsold(run: Node, id: String) -> bool:
	var s := state(run, id)
	var lots: Array = s.get("lots", [])
	for i in range(int(s.get("at", 0)), lots.size()):
		if is_covered(id, String(lots[i])):
			return true
	return false


# Spy: the crew's exact remaining purse, learned now and kept on the market (the purse the spy saw).
static func spy(run: Node, id: String, rid: String) -> int:
	if not can_use(run, id, "spy") or rival_cfg(id, rid).is_empty():
		return -1
	var s := state(run, id)
	s["used"]["spy"] = rid
	s["spied"] = {"rival": rid, "purse": purse(run, id, rid), "at": int(s["at"])}
	return purse(run, id, rid)


# Stare: the crew sits out the lot now up.
static func stare(run: Node, id: String, rid: String) -> bool:
	if not can_use(run, id, "stare") or rival_cfg(id, rid).is_empty():
		return false
	var s := state(run, id)
	s["used"]["stare"] = rid
	s["sits_out"][rid] = int(s["at"])
	return true


# Appraise: what is under the cloth, said before the bidding.
static func appraise(run: Node, id: String) -> Dictionary:
	if not can_use(run, id, "appraise"):
		return {}
	state(run, id)["used"]["appraise"] = true
	return covered_contents(run, id)


static func appraised(run: Node, id: String) -> bool:
	return (state(run, id).get("used", {}) as Dictionary).has("appraise")


# The lot now up is sold. `bid` is the heroes' sealed bid (0 is no bid; it is clamped to the gold they hold). Returns the
# result as announced — {lot, winner ("heroes", a rival id, or "" unsold), price, lines (what winning paid)} — and moves
# the market to its next lot. The heroes' price leaves `Run.gold`; a rival's leaves its purse.
static func sell(run: Node, id: String, bid: int) -> Dictionary:
	if done(run, id):
		return {}
	var s := state(run, id)
	bid = clampi(bid, 0, int(run.get("gold")))
	var lot_id := current_lot(run, id)
	var top_rid := ""
	var top := 0
	for rv in cfg(id).get("rivals", []):
		var b := rival_bid(run, id, String(rv["id"]))
		if b > top:
			top = b
			top_rid = String(rv["id"])
	var party_wins := bid > 0 and (bid > top or (bid == top and has_reading(run, id, "ties")))
	var result := {"lot": lot_id, "at": int(s["at"]), "winner": "", "price": 0, "lines": []}
	if party_wins:
		result["winner"] = "heroes"
		result["price"] = bid
		run.set("gold", int(run.get("gold")) - bid)
		var pays: Array = (covered_contents(run, id) if is_covered(id, lot_id) else lot_cfg(id, lot_id)).get("effects", [])
		var lines: Array = []
		if is_covered(id, lot_id):
			lines.append("Under the cloth: %s." % String(covered_contents(run, id).get("text", "")))
		for fx in pays:
			var line := Events.apply(run, fx)
			if line != "":
				lines.append(line)
		result["lines"] = lines
	elif top > 0:
		result["winner"] = top_rid
		result["price"] = top
		s["purses"][top_rid] = purse(run, id, top_rid) - top
	s["log"].append({"lot": lot_id, "winner": result["winner"], "price": result["price"]})
	s["at"] = int(s["at"]) + 1
	return result


# The announcement of a sale, as the market says it: only the winning bid.
static func announce(id: String, entry: Dictionary) -> String:
	var lot_name := String(lot_cfg(id, String(entry.get("lot", ""))).get("name", "A lot"))
	var who := String(entry.get("winner", ""))
	if who == "":
		return "%s: nobody bid, and it goes back under the counter." % lot_name
	var price := int(entry.get("price", 0))
	if who == "heroes":
		return "%s: the heroes win it for %d gold." % [lot_name, price]
	var rv := rival_cfg(id, who)
	return "%s: %s win%s it for %d gold." % [lot_name, String(rv.get("name", who)),
		"" if bool(rv.get("plural", false)) else "s", price]
