# ══ THE DEBT-TAKER (feat/event-debt-taker) — EVENT 7: A LOAN NOW, A LEDGER THAT GROWS, A RECKONING BEFORE THE END ══════
#
# The event (`data/events.json`, `debt_taker`) offers four loans; each is a choice whose one effect is the `debt` verb,
# which opens a DEBT on the run and applies the loan's own effects (its `effects`, ordinary verbs). Every figure is the
# event's data: the loan's base price on the verb, the interest, its cap and the payment thresholds in the event's
# `terms` block. This file holds only what data cannot say: the ledger itself.
#
# A DEBT is {uid, loan, base, steps, now, zone} on `Run.debts` (saved, v21): `steps` counts the map steps since it was
# taken (`tick`, from `Run.advance`, the one place a step is taken), `now` is what the loan gave, in words, for the ledger.
#   price      base + base x `interest_per_step` x steps, never more than base x `cap`
#   doubled    interest has reached `double_at` of base: a rune or a wound is paid twice
#   decay      `decay_at_base` at base, rising in step with the interest to `decay_at_cap` at the cap
# A FIGHT MODIFIER a loan lays (Strength's damage) is tagged `debt:<uid>` and lifted when that debt is settled.
#
# PAYING (`pay`), per debt, the player's choice: gold (the price), a held rune (two once doubled), a Lasting Wound on a hero
# of the player's choice (two once doubled; a hero at the wound limit cannot be chosen), or the Decay. The Decay can always
# be paid, so no party is left unable to settle.
#
# SETTLING: the map offers "Settle the debt" for each open debt at every node (the event's `settle` page, one debt); THE
# RECKONING: every debt still open is collected on the map just before the run's final boss (`reckoning_due`, read by
# `Run.arm_due_event`; the event's `reckoning` page, all of them).
extends RefCounted

const EVENT := "debt_taker"
const SETTLE_STEP := "settle"
const RECKONING_STEP := "reckoning"
const METHODS := ["gold", "rune", "wound", "decay"]


static func ledger_cfg() -> Dictionary:
	return Events.config(EVENT).get("terms", {})


static func _f(key: String, fallback: float) -> float:
	return float(ledger_cfg().get(key, fallback))


# ── OPENING A DEBT (the `debt` verb) ──────────────────────────────────────────────────────────────────────────────────

# The verb: a debt opened at the loan's base price, then the loan's own effects applied, any fight modifier among them
# tagged to this debt. The lines the event screen prints.
static func take(run: Node, fx: Dictionary) -> Array:
	run.set("debt_seq", int(run.get("debt_seq")) + 1)
	var uid := int(run.get("debt_seq"))
	var lines: Array = []
	var now := PackedStringArray()
	for e in fx.get("effects", []):
		var inner: Dictionary = (e as Dictionary).duplicate(true)
		if String(inner.get("effect", "")) == "fight_mod":
			inner["tag"] = tag(uid)
		var said := Events.apply(run, inner)
		if said != "":
			lines.append(said)
			now.append(said)
	var d := {"uid": uid, "loan": String(fx.get("loan", "A loan")), "base": int(fx.get("price", 0)), "steps": 0,
		"now": "; ".join(now), "zone": int(run.get("zone_idx"))}
	(run.get("debts") as Array).append(d)
	lines.append("DEBT: %s — %d now, +%d a step, at most %d. Settle it on the map." % [String(d["loan"]), price(d),
		step_rise(d), cap_price(d)])
	return lines


static func tag(uid: int) -> String:
	return "debt:%d" % uid


# ── THE LEDGER ────────────────────────────────────────────────────────────────────────────────────────────────────────

# One map step on: every open debt's interest grows by one step.
static func tick(run: Node) -> void:
	for d in run.get("debts"):
		d["steps"] = int(d.get("steps", 0)) + 1


static func open_debts(run: Node) -> Array:
	return run.get("debts")


static func find(run: Node, uid: int) -> Dictionary:
	for d in run.get("debts"):
		if int(d.get("uid", -1)) == uid:
			return d
	return {}


static func step_rise(d: Dictionary) -> int:
	return int(round(int(d.get("base", 0)) * _f("interest_per_step", 0.1)))


static func cap_price(d: Dictionary) -> int:
	return int(round(int(d.get("base", 0)) * _f("cap", 2.0)))


static func price(d: Dictionary) -> int:
	var base := int(d.get("base", 0))
	return mini(base + int(round(base * _f("interest_per_step", 0.1) * int(d.get("steps", 0)))), cap_price(d))


# The interest as a share of the base price (0.0 at the loan, `cap` - 1 at the cap).
static func interest(d: Dictionary) -> float:
	var base := int(d.get("base", 0))
	return 0.0 if base <= 0 else float(price(d) - base) / float(base)


static func doubled(d: Dictionary) -> bool:
	return interest(d) >= _f("double_at", 0.5) - 0.0001


static func decay_cost(d: Dictionary) -> int:
	var lo := _f("decay_at_base", 10.0)
	var hi := _f("decay_at_cap", 20.0)
	var span := maxf(_f("cap", 2.0) - 1.0, 0.0001)
	return int(round(lo + (hi - lo) * clampf(interest(d) / span, 0.0, 1.0)))


# How many runes or wounds the debt asks for now.
static func count_owed(d: Dictionary) -> int:
	return 2 if doubled(d) else 1


# The ledger's line for one debt.
static func describe(d: Dictionary) -> String:
	var s := "%s — owed now: %d (base %d, %d step%s of interest" % [String(d.get("loan", "")), price(d), int(d.get("base", 0)),
		int(d.get("steps", 0)), "" if int(d.get("steps", 0)) == 1 else "s"]
	s += ", at the cap)" if price(d) >= cap_price(d) else ", at most %d)" % cap_price(d)
	if String(d.get("now", "")) != "":
		s += "\nLent: %s" % String(d["now"])
	return s


# ── PAYING ────────────────────────────────────────────────────────────────────────────────────────────────────────────

# The runes a debt may take: every rune a hero holds, worn or not (his class runes; never a core rune, which carries his
# cards), the crest's and the bag's. Each {label, src, who, at}.
static func rune_options(run: Node) -> Array:
	var out: Array = []
	var party: Array = run.get("party")
	for i in party.size():
		var own: Array = (party[i] as Dictionary).get("runes", [])
		for j in own.size():
			out.append({"label": "%s (%s, %s)" % [String(own[j].get("name", "")), String(run.nameplate(party[i])),
				"worn" if bool(own[j].get("equipped", false)) else "held"], "src": "hero", "who": i, "at": j})
	var crest: Array = run.get("party_runes")
	for j in crest.size():
		out.append({"label": "%s (the crest)" % String(crest[j].get("name", "")), "src": "crest", "who": -1, "at": j})
	var bag: Array = run.get("rune_bag")
	for j in bag.size():
		out.append({"label": "%s (the bag)" % String(bag[j].get("name", "")), "src": "bag", "who": -1, "at": j})
	return out


# The heroes a wound may go on, given the wounds already picked for this payment ([member index, ...]).
static func wound_options(run: Node, picked: Array = []) -> Array:
	var out: Array = []
	var party: Array = run.get("party")
	for i in party.size():
		if run.wounds_of(party[i]).size() + picked.count(i) < int(run.WOUND_LIMIT):
			out.append(i)
	return out


static func _wound_room(run: Node) -> int:
	var room := 0
	for m in run.get("party"):
		room += maxi(int(run.WOUND_LIMIT) - run.wounds_of(m).size(), 0)
	return room


# Why a method cannot pay this debt now, or "".
static func refusal(run: Node, d: Dictionary, method: String) -> String:
	var n := count_owed(d)
	match method:
		"gold":
			if int(run.get("gold")) < price(d):
				return "Needs %d gold (the heroes have %d)." % [price(d), int(run.get("gold"))]
		"rune":
			var have := rune_options(run).size()
			if have < n:
				return "Needs %d rune%s to give up (the heroes hold %d; a core rune cannot be given)." % [n,
					"" if n == 1 else "s", have]
		"wound":
			if _wound_room(run) < n:
				return "Every hero already carries %d wounds." % int(run.WOUND_LIMIT) if n == 1 \
					else "The heroes have room for fewer than two more wounds."
	return ""


# The button's words for a method.
static func method_label(d: Dictionary, method: String) -> String:
	var n := count_owed(d)
	match method:
		"gold":
			return "Pay %d gold" % price(d)
		"rune":
			return "Give a rune" if n == 1 else "Give two runes"
		"wound":
			return "Take a Lasting Wound" if n == 1 else "Take two Lasting Wounds"
		"decay":
			return "Pay in Decay (+%d)" % decay_cost(d)
	return method


# Settles debt `uid` by `method`; `picks` are the runes ({src, who, at}) or the heroes (member indices) the player chose.
# The lines the screen prints; [] when the payment is refused (nothing moves).
static func pay(run: Node, uid: int, method: String, picks: Array = []) -> Array:
	var d := find(run, uid)
	if d.is_empty() or not METHODS.has(method) or refusal(run, d, method) != "":
		return []
	var n := count_owed(d)
	var lines: Array = []
	match method:
		"gold":
			var p := price(d)
			run.set("gold", int(run.get("gold")) - p)
			run.tally_add("gold_spent", p)
			lines.append("The %s debt is paid: %d gold." % [String(d["loan"]), p])
		"rune":
			var refs: Array = []
			for pk in picks.slice(0, n):
				var r := _rune_at(run, pk)
				if r.is_empty() or refs.any(func(x): return is_same(x[1], r)):
					return []
				refs.append([pk, r])
			if refs.size() < n:
				return []
			var names := PackedStringArray()
			for pr in refs:
				_remove_rune(run, pr[0], pr[1])
				names.append(String(pr[1].get("name", "")))
			lines.append("The %s debt is paid: %s given up." % [String(d["loan"]), " and ".join(names)])
		"wound":
			var who: Array = []
			for pk in picks.slice(0, n):
				if not wound_options(run, who).has(int(pk)):
					return []
				who.append(int(pk))
			if who.size() < n:
				return []
			var said := PackedStringArray()
			var party: Array = run.get("party")
			for i in who:
				var kind := String(run.WOUND_KINDS.pick_random())
				run.add_wound(party[i], kind)
				said.append("%s takes a %s (%s)" % [String(run.nameplate(party[i])), String(run.WOUND_INFO[kind][0]),
					String(run.wound_cut_words(kind, party[i]))])
			lines.append("The %s debt is paid in blood: %s." % [String(d["loan"]), "; ".join(said)])
		"decay":
			var moved: int = run.add_decay(decay_cost(d))
			lines.append("The %s debt is paid in Decay: %+d (%d of %d)." % [String(d["loan"]), moved, int(run.get("decay")),
				int(run.DECAY_MAX)])
	var lifted := FightMods.remove(run, {"tag": tag(uid)})
	if lifted > 0:
		lines.append("What the %s loan gave is taken back." % String(d["loan"]))
	(run.get("debts") as Array).erase(d)
	return lines


static func _rune_at(run: Node, pk: Dictionary) -> Dictionary:
	var at := int(pk.get("at", -1))
	var list: Array = []
	match String(pk.get("src", "")):
		"hero":
			var party: Array = run.get("party")
			var who := int(pk.get("who", -1))
			if who < 0 or who >= party.size():
				return {}
			list = (party[who] as Dictionary).get("runes", [])
		"crest":
			list = run.get("party_runes")
		"bag":
			list = run.get("rune_bag")
	if at < 0 or at >= list.size():
		return {}
	return list[at]


static func _remove_rune(run: Node, pk: Dictionary, rune: Dictionary) -> void:
	var list: Array = []
	match String(pk.get("src", "")):
		"hero":
			list = (run.get("party")[int(pk["who"])] as Dictionary).get("runes", [])
		"crest":
			list = run.get("party_runes")
		"bag":
			list = run.get("rune_bag")
	for i in list.size():
		if is_same(list[i], rune):
			list.remove_at(i)
			return


# ── SETTLING AND THE RECKONING ───────────────────────────────────────────────────────────────────────────────────────

# The event opened on its settle page for one debt (the map's "Settle the debt").
static func open_settle(run: Node, uid: int) -> void:
	run.set("pending_event", EVENT)
	run.set("event_state", {"id": EVENT, "step": SETTLE_STEP, "counters": {}, "debt": uid})


# The event opened on its reckoning page, every open debt on it.
static func open_reckoning(run: Node) -> void:
	run.set("pending_event", EVENT)
	run.set("event_state", {"id": EVENT, "step": RECKONING_STEP, "counters": {}})


# Whether the reckoning is due: a debt is open and the party stands just before the run's final boss (the final zone's
# boss behind it, the end boss next).
static func reckoning_due(run: Node) -> bool:
	return not (run.get("debts") as Array).is_empty() and not run.has_next_zone() \
		and int(run.get("slot_idx")) >= int(run.END_BOSS_SLOT) - 1 and Events.exists(EVENT)


# The debts a ledger page shows: the one the settle page was opened for, or all of them at the reckoning.
static func on_page(run: Node) -> Array:
	var st: Dictionary = run.get("event_state")
	if String(st.get("step", "")) == SETTLE_STEP:
		var d := find(run, int(st.get("debt", -1)))
		return [] if d.is_empty() else [d]
	return (run.get("debts") as Array).duplicate()


# THE SIM's BOT at the reckoning: each debt paid in gold while the gold lasts, otherwise in Decay (a policy).
static func bot_pay_all(run: Node) -> int:
	var n := 0
	for d in (run.get("debts") as Array).duplicate():
		var how := "gold" if refusal(run, d, "gold") == "" else "decay"
		if not pay(run, int(d["uid"]), how).is_empty():
			n += 1
	return n
