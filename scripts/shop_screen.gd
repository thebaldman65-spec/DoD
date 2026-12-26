# Shop node: spend gold on consumables and class runes (run-long ability
# and stat modifiers, one copy each), and on Ward the Road, which lowers the
# Decay once a visit (BATCH LC, `Run.ward_the_road`).
#
# BATCH HK §3 — THE PEDDLER BUYS AND SELLS (ruled). A rune is 150g (the data's
# price, read at `Run.rune_price`) and goes into the BAG, never onto a hero —
# equipping is a separate act, on the map. He buys a rune back out of the bag for
# a third (`Run.rune_sell_value`: 50g at list), two presses like the pouch's Sell,
# because selling is a decision rather than free money and the Peddler is where a
# player fixes the luck of a drop he cannot choose. **One rune is still rolled for
# every hero through the same gates** (GV's engine gate holds at his door), never
# one the party already holds, and a full bag greys every Buy and says why.
extends Node2D

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
# BATCH LN §2 — the screen wears the look of LJ's hero window (`scripts/look.gd`: the ground, the cards, the buttons, the colours).
const Look := preload("res://scripts/look.gd")
# BATCH LQ — THE KEYWORD DOOR: a label here that shows an ability's or a rune's text is `Keywords.rich`, such a hover
# `Keywords.give_tip` (`scripts/keywords.gd`).
const Keywords := preload("res://scripts/keywords.gd")
const Oaths := preload("res://scripts/oaths.gd")  # feat/event-oath-stone — the oath a purchase or a treatment can break

# BATCH GT §1 — the rune column's bounds. It starts where it always did (x 620,
# clear of the Sell buttons that end at 604), runs to the screen's right margin,
# and ends above the Leave button at y 768; a panel leaves the scrollbar room.
const RUNE_COLUMN_W := 768
const RUNE_COLUMN_BOTTOM := 758
const RUNE_PANEL_W := 744
# BATCH LN §2 — a rune card's words and the gap between cards: in the look each offer is a card with an inner margin
# (`Look.CARD_PAD`), and four ordinary offers — every seat's longest — still fit the column unscrolled (`check_gt` §2).
const RUNE_WORDS_SIZE := 13
const RUNE_CARD_GAP := 6
const RUNE_BUY_H := 30
# The rule under the top band: below Treat a Wound and Ward the Road (y 84 to 116), above the columns' headings (y 130).
const RULE_Y := 146

# BATCH CT: the prices and the sell fraction moved to `Run`, beside ITEM_INFO
# and the stack caps — §6's "single place these numbers are written" covers a
# price as much as a heal. `run_sim.gd` kept a hand-copied mirror of the table
# that would have crashed the moment §4 added three ids; both read the one
# table now, at runtime, through the run node each already holds.

# Rune generation lives in Run (shared with elite drops); runes are run-scoped
# and only offered for classes present in the current party.
var offers: Array = []  # [{member_idx, rune}]
# BATCH FM §2 — WHICH HEROES THE PEDDLER HAD NOTHING FOR, kept beside the
# offers rather than derived at draw time from `Run.party.size() - offers.size()`
# — a hero can also be absent because the roll came back a duplicate, and the
# two are different sentences.
var _spent: Array = []  # member indices whose authored pool is exhausted
# BATCH CT §2: which Sell button is armed, if any. Session state on the screen
# rather than on the run — leaving the shop with a button armed and coming back
# must not find it still armed.
var _sell_pending := ""
# BATCH HK §3 — which bag rune's Sell is armed, by the rune's name, or "". Its own
# state beside the pouch's, because arming one must not arm the other.
var _rune_sell_pending := ""
# feat/event-oath-stone — the line the oath's break said here, kept on the screen until the party leaves.
var _oath_news := ""


func _ready() -> void:
	if not Run.active:
		get_tree().change_scene_to_file.call_deferred("res://scenes/main_menu.tscn")
		return
	Music.play("map")
	Look.wear(self)
	_roll_offers()
	_draw_screen()
	# BATCH MA — a trade paid for before the game was closed is answered first.
	if not Run.pending_trade.is_empty():
		_open_trade()


# ══ BATCH FM §2 — AN EMPTY COLUMN IS RECORDED, NOT JUST SKIPPED ═════════════
#
# `Run.generate_rune` returning `{}` used to mean one thing — runes are off —
# and `continue` was the whole handling. FM §1 gives it a second meaning that a
# real run reaches: **the hero has seen every rune written for his spec** — his
# CLASS since HC §1, less what the gates withhold — with nothing universal left to
# fall back on. Skipping that
# silently leaves the merchant's rune column holding a header and white space,
# which is FE's finding wearing a different coat — a correct refusal that leaves
# the screen lying.
#
# So the indices are KEPT and `_draw_screen` says the sentence.
func _roll_offers() -> void:
	offers = []
	_spent = []
	for i in Run.party.size():
		var member: Dictionary = Run.party[i]
		# The member dict (Batch X): eligibility reads spec, trophies, and
		# the owned pouch. Empty = runes off (DOD_SIM_RUNES), or — since FM §1
		# — the hero's authored pool is spent.
		# BATCH HK §4 — AND NOT A RUNE ALREADY ON THE COUNTER FOR ANOTHER HERO: a
		# party rune rolls for every hero, so without this two heroes could be
		# offered the same one. It rides `exclude_names`, the channel a triple's
		# own candidates already use, and it excludes nothing a class-scoped
		# offer could have drawn.
		# BATCH MA — nor one a paid trade has on offer.
		var on_counter: Array = Run.pending_trade.get("offer", []).filter(func(e): return e.has("rune")).map(
			func(e): return String(e["rune"]["name"]))
		for o in offers:
			on_counter.append(String((o["rune"] as Dictionary)["name"]))
		# BATCH HL §1 — `peddler_rune`, NOT `generate_rune`: the counter never holds
		# a core rune (ruled). Everything else about the roll is `generate_rune`'s.
		var rune: Dictionary = Run.peddler_rune(member, on_counter)
		if rune.is_empty():
			_spent.append(i)
			continue
		# BATCH HP §6 — NO RE-ROLL FOR A RUNE HE ALREADY OWNS: the roll never draws one.
		# Four attempts stood here from Batch X; since HK every roll leaves out what the
		# party holds (`Run.generate_rune` → `party_rune_names`, his own list among it),
		# so the loop's one question — is this a name he owns — was always no.
		offers.append({"member_idx": i, "rune": rune})


func _draw_screen() -> void:
	for child in get_children():
		if not child.has_meta("trade_panel"):  # BATCH MA — it stands over the screen while the counter under it is redrawn
			child.queue_free()

	var bg := ColorRect.new()
	bg.size = Vector2(1536, 864)
	bg.color = Look.GROUND
	add_child(bg)

	var title := Label.new()
	title.text = "The Wandering Peddler"
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Look.TITLE_GOLD)
	title.position = Vector2(0, 26)
	title.size = Vector2(1536, 52)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var gold_label := Label.new()
	gold_label.text = "Gold: %d" % Run.gold
	gold_label.add_theme_font_size_override("font_size", 20)
	gold_label.add_theme_color_override("font_color", Look.TITLE_GOLD)
	gold_label.position = Vector2(0, 96)
	gold_label.size = Vector2(1536, 24)
	gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(gold_label)
	# feat/event-oath-stone — an oath this counter can break says so under the gold; once broken, the break says so.
	var os_news := Oaths.take_news(Run)
	if os_news != "":
		_oath_news = os_news
	var os_text := _oath_news if _oath_news != "" else Oaths.warning(Run, ["peddler_purchases", "wounds_treated"])
	if os_text != "":
		var os_label := Label.new()
		os_label.text = os_text
		os_label.add_theme_font_size_override("font_size", 13)
		os_label.add_theme_color_override("font_color", Color(0.95, 0.55, 0.45) if _oath_news != "" else Look.TITLE_GOLD)
		os_label.position = Vector2(TREAT_POS.x + TREAT_W + 8, 122)
		os_label.size = Vector2(WARD_POS.x - 8 - (TREAT_POS.x + TREAT_W + 8), 22)
		os_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		os_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		os_label.tooltip_text = os_text
		os_label.mouse_filter = Control.MOUSE_FILTER_PASS
		os_label.set_meta("oath_line", true)
		add_child(os_label)
	# LN §2 — a one-pixel rule under the top band, as under the hero window's header. It takes no clicks.
	var rule := ColorRect.new()
	rule.position = Vector2(24, RULE_Y)
	rule.size = Vector2(1488, 1)
	rule.color = Look.RULE
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rule)

	# ── BATCH LC — WARD THE ROAD: the Decay lowered for a price, once a visit ──
	# The one door is `Run.ward_the_road`; a greyed button says why (`Run.ward_refusal`). On the top band's right, clear of
	# the gold line, the title and the rune column's header below it.
	var ward := Button.new()
	ward.text = "Ward the Road — %dg   (the Decay -%d)" % [Run.decay_ward_price(), Run.DECAY_WARD]
	ward.custom_minimum_size = Vector2(WARD_W, 32)
	ward.position = WARD_POS
	ward.add_theme_font_size_override("font_size", 13)
	var ward_why: String = Run.ward_refusal()
	ward.tooltip_text = "Lower the Decay by %d, once a visit. It stands at %d of %d.%s" % [
		Run.DECAY_WARD, Run.decay, Run.DECAY_MAX, ("\n\n" + ward_why) if ward_why != "" else ""]
	ward.disabled = ward_why != ""
	ward.set_meta("ward_the_road", true)
	ward.pressed.connect(_ward_the_road)
	add_child(ward)

	# ── BATCH LD — TREAT A WOUND: the oldest wound of the hero carrying the most, as often as the gold allows ──
	# The one door is `Run.treat_wound`; the button names whom and which before it is pressed, and a greyed one says why
	# (`Run.treat_refusal`). On the top band's left, mirroring Ward the Road on its right.
	var treat := Button.new()
	var treat_who: String = Run.treat_words()
	treat.text = "Treat a Wound — %dg%s" % [Run.wound_treat_price(), ("   (%s)" % treat_who) if treat_who != "" else ""]
	treat.custom_minimum_size = Vector2(TREAT_W, 32)
	treat.position = TREAT_POS
	treat.add_theme_font_size_override("font_size", 13)
	var treat_why: String = Run.treat_refusal()
	treat.tooltip_text = "Treat one lasting wound: the oldest wound of the hero\ncarrying the most, the first in the line-up on a tie.%s" % [
		("\n\n" + treat_why) if treat_why != "" else ""]
	treat.disabled = treat_why != ""
	# feat/event-ossuary — barred by a relic (the Silt Crown), the button says so on its face, naming it, not only in its hover.
	if Run.treat_barred() != "":
		treat.text = "Treat a Wound — barred by %s" % Run.treat_bar_name()
	treat.set_meta("treat_a_wound", true)
	treat.pressed.connect(_treat_a_wound)
	add_child(treat)

	# Consumables column.
	#
	# BATCH CT: EIGHT ITEM TYPES, NOT FIVE, AND THE OLD PITCH DOES NOT HOLD THEM.
	# At 56 apart and 46 tall, row 6 lands at y=442 and row 8 ends at y=600 —
	# straight through the DRAFT header at 452 and its four buttons below it.
	# Nothing in the brief flagged this (its only layout note is about the map
	# pouch), so it is measured rather than assumed: 8 rows at a 36 pitch and 32
	# tall run 162..446, which clears 452 with six pixels to spare and moves
	# nothing else on the screen.
	#
	# **BATCH FD §1 — THE THING IT WAS CLEARING IS GONE AND THE PITCH STAYS.**
	# The draft column below y=452 is removed, so nothing now bounds this column
	# from underneath. **THE 36 PITCH IS NOT WIDENED BACK**: the ninth item type
	# is the next thing to arrive here and it lands at 450 under this pitch and
	# at 610 under the old one, so the measured layout is the one that survives
	# growth. **The left column is empty from 542 to the Leave button at 768
	# now** — a cosmetic consequence of the ruling, reported and not redesigned.
	#
	# EVERY TYPE IS LISTED, HELD OR NOT. The shop is where a type you do not own
	# is acquired, so a slot-less pouch greys the button and says which wall it
	# hit — a missing row would read as "the merchant is out", which is a
	# different and untrue statement.
	var items_header := Label.new()
	items_header.text = "SUPPLIES  (pouch: %d/%d slots)" % [
		Run.slots_used(), Run.item_slots()]
	items_header.add_theme_font_size_override("font_size", 17)
	items_header.add_theme_color_override("font_color", Look.HEAD_AMBER)
	items_header.position = Vector2(168, 156)
	add_child(items_header)
	var row := 0
	for id in Run.ITEM_IDS:
		var price := _price(Run.ITEM_PRICES[id])
		var have := int(Run.items.get(id, 0))
		var cap: int = Run.item_stack_cap(id)
		var full: bool = Run.item_full(id)
		# §3's distinction, at the shop door: NO SLOT is a wall here rather than
		# an offer — a purchase is a thing the player initiates, so the honest
		# answer is "not until you free a slot", and the Sell button beside it is
		# how they do that. The swap OFFER exists for grants the player did not
		# ask for and cannot otherwise take.
		var no_slot: bool = Run.needs_slot(id)
		var btn := Button.new()
		btn.text = "%s — %dg   (have %d/%d)%s" % [Run.ITEM_INFO[id][0], price,
			have, cap, "  FULL" if full else ("  NO SLOT" if no_slot else "")]
		btn.custom_minimum_size = Vector2(432, 32)
		btn.position = Vector2(168, 194 + row * 36)
		btn.add_theme_font_size_override("font_size", 13)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Batch AN §6: a full stack greys the button rather than taking the
		# gold. Refusing at the door is the honest half of the cap — refusing
		# after payment would be theft with a message attached.
		var why := ""
		if full:
			why = "\n\nThe heroes can carry %d of these, and already do." % cap
		elif no_slot:
			why = "\n\nThe pouch is full at %d kinds. Sell or discard\na stack to make room." % \
				Run.item_slots()
		btn.tooltip_text = Run.ITEM_INFO[id][1] + why
		btn.disabled = Run.gold < price or full or no_slot
		btn.pressed.connect(_buy_item.bind(id))
		add_child(btn)
		# §2: sell back, for a fraction. Only for a type actually held — the slot
		# is what is being sold as much as the stack, and both go together.
		if Run.items.has(id):
			var sell := Button.new()
			var value := _sell_value(id)
			# TWO PRESSES, NOT ONE. This button sits inches from the BUY button and
			# destroys a whole stack — losing six Health Potions to a misclick
			# mid-run is not a mistake the 12 gold back makes up for. The map's
			# Discard asks first for the same reason; here the ask fits inside the
			# button rather than needing an overlay the shop has none of.
			var armed: bool = _sell_pending == id
			sell.text = "Sure? +%dg" % value if armed else "Sell +%dg" % value
			sell.custom_minimum_size = Vector2(96, 32)
			sell.position = Vector2(610, 194 + row * 36)
			sell.add_theme_font_size_override("font_size", 12)
			if armed:
				sell.add_theme_color_override("font_color", Color(0.95, 0.75, 0.4))
			sell.tooltip_text = "Sell the whole stack (%d %s) and free the slot.\nWorth %dg of the %dg they cost — a sale is a loss.\n%s" % [
				have, Run.ITEM_INFO[id][0], value, price,
				"Press again to confirm." if armed else "Press twice to sell."]
			sell.pressed.connect(_sell_item.bind(id))
			add_child(sell)
		row += 1

	# ── BATCH FD §1 — THE MERCHANT NO LONGER SELLS A DRAFT PICK ──────────────
	#
	# **RULED BY THE DESIGNER. IT WAS NOT A BUG AND THE RECORD SAYS SO** —
	# BATCH BO §3 built this deliberately, as the third of four draft sources:
	# *"an elite always gives one, an event may trade one, and this is the one
	# you can simply BUY."* It asked the same door every other source asks
	# (`Run.draft_pool_left` for what is left, `Run.award_draft_pick` to roll
	# the offer onto the hero's card), so it shares NO cause with FD §1's rune
	# hole; the two arrived on one screen and were reported as one symptom.
	#
	# **WHAT GOES WITH IT, STATED RATHER THAN DISCOVERED LATER.** The other
	# three sources stand untouched, so a draft pick is now earned and never
	# bought. `Run.draft_price()` keeps its 120g-per-zone ladder and is KEPT
	# with no game-side caller — the Melted Armor contract this project already
	# uses for a retired rune, so a later batch that wants a paid draft back
	# does not have to re-derive the price. **`run_sim` never bought one**
	# (its shop policy buys items and runes only), so no measured figure in the
	# economy report moves.

	# Rune offers column.
	var rune_header := Label.new()
	# BATCH HR §1 — a rune bought goes to the hero it is for, a crest rune to the bag.
	rune_header.text = "RUNES  (one of each, %dg — each to the hero it is for)" % _price_line()
	rune_header.add_theme_font_size_override("font_size", 17)
	rune_header.add_theme_color_override("font_color", Look.HEAD_GREEN)
	rune_header.position = Vector2(744, 156)
	add_child(rune_header)
	# ══ BATCH GT §1 — THE OFFERS STACK, THE COLUMN SCROLLS, LEAVE STAYS PUT ═══
	#
	# **THE POUCH'S DEFECT ON A SECOND SURFACE, AND THE SAME FIX.** The offers
	# were laid 130 pixels apart whatever their text, and an engine rune's rule
	# runs far past that: with each hero offered his class's longest rule, the
	# first three Buy buttons were drawn UNDER the next hero's panel and the
	# fourth below the screen — none of the four could be bought — and with the
	# shortest, one of four was covered. The cause is the pouch's (a stack whose
	# height is its text, laid at fixed positions), and so is the fix: the offers
	# stack at their own heights inside ONE bounded scroller that ends above the
	# Leave button, and Leave stays where it always was, outside the scroller.
	# The column is wider than it was (to the screen's right margin), which is
	# what lets four ordinary offers — every seat's longest — fit unscrolled.
	# Nothing was shrunk or cut; `docs/reports/GT.md` §1 has the measurements.
	var rune_scroll := ScrollContainer.new()
	rune_scroll.position = Vector2(744, 194)
	rune_scroll.size = Vector2(RUNE_COLUMN_W, RUNE_COLUMN_BOTTOM - 194)
	rune_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rune_scroll)
	var rune_list := VBoxContainer.new()
	rune_list.add_theme_constant_override("separation", RUNE_CARD_GAP)
	rune_scroll.add_child(rune_list)
	# BATCH HK §3 — A FULL HOLDING SAYS SO, not only on the greyed Buy's tooltip:
	# CO §3's rule is that a darkened button owes its reason, and a reason only a
	# hover can find is one most players never read. **HR §1 — PER OFFER, IN ITS OWN
	# ROW** (`Run.buy_refusal`): each rune goes to its own hero's holding, so one full
	# holding refuses one row, and the row says whose.
	for i in offers.size():
		var offer: Dictionary = offers[i]
		var member: Dictionary = Run.party[offer["member_idx"]]
		var rune: Dictionary = offer["rune"]
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(RUNE_PANEL_W, 0)
		rune_list.add_child(panel)
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 6)
		panel.add_child(vbox)
		var label := Keywords.rich(RUNE_WORDS_SIZE, Runes.RUNE_TINT)
		# BATCH HE §4 — NO SCOPE BAND (ruled). The row read "<name>  [Class]" on
		# every rune, because a hero is offered only his own class's; the label
		# told nobody anything and it is gone, with the band's tint.
		#
		# BATCH HO §1 — A CREST RUNE IS ROLLED AGAINST ONE HERO AND IS NOT HIS. Every
		# roll asks a hero, so a crest rune reaches the counter in somebody's row,
		# and the row named that hero — the one false word on the route. It says
		# whom the rune is for, the word the Sell rows beside it already use
		# (`Run.rune_for_label`).
		var for_whom: String = "%s %d" % [Run.nameplate(member), offer["member_idx"] + 1]
		var lands := "held by him; equip it on the map"
		if Runes.is_party_rune(rune):
			for_whom = Run.rune_for_label(rune)
			lands = "into the bag; equip it on the map"
		var refused: String = Run.buy_refusal(rune, member)
		Keywords.set_words(label, "%s  (for %s)\n%s — %s%s" % [rune["name"], for_whom,
			Runes.shown_desc(rune), lands,
			("\n" + refused.replace("\n", " ")) if refused != "" else ""])
		vbox.add_child(label)
		var buy := Button.new()
		buy.text = "Buy — %dg" % Run.rune_price(rune)
		# LN §2 — Buy stands at the card's right at its own width, a little under the supplies' rows (30 against their 32),
		# as a card's button does in the hero window.
		buy.custom_minimum_size = Vector2(140, RUNE_BUY_H)
		buy.add_theme_font_size_override("font_size", 14)
		buy.size_flags_horizontal = Control.SIZE_SHRINK_END
		# BATCH HK §3 — A FULL HOLDING IS A WALL AT THE COUNTER, NOT AN OFFER. A
		# purchase is something the player starts, so the honest answer is "not until
		# there is room" — the Sell rows on the left are how he makes it (the pouch's
		# NO SLOT at this same counter, CT §3). HR §1: the holding is the hero's.
		buy.disabled = Run.gold < Run.rune_price(rune) or refused != ""
		if refused != "":
			buy.tooltip_text = refused
		buy.pressed.connect(_buy_rune.bind(i))
		vbox.add_child(buy)

	# ── BATCH FM §2 — THE COLUMN SAYS WHY IT IS SHORT ────────────────────────
	#
	# **A HEADER OVER WHITE SPACE READS AS A BUG AND THE DESIGNER WILL HIT
	# THIS.** With the generated stat family out of the offer (FM §1) the pool
	# is authored-only and finite — it was spec-scoped and **four to six a hero,
	# of which three to six are reachable at spawn** at FM §2's census, and since
	# HC §1 it is the hero's class set less what the gates withhold
	# (`docs/reports/HC.md` §3 counts it) — so a hero can draw nothing inside an
	# ordinary run with no fault anywhere.
	# CO §3's rule is that a refusal with no reason reads as a bug, and this is
	# that rule applied to an offer that is simply absent rather than darkened.
	#
	# **RUNES-OFF IS NOT THIS SENTENCE.** Under `DOD_SIM_RUNES=off` the rune
	# layer does not exist and there is nothing to explain, so `_spent` is
	# announced only in `full` and `stats` — CO §3's own "two genuinely
	# different causes get two sentences", where the second sentence is
	# deliberately silence.
	# **ONE LINE PER HERO, NOT ONE LINE FOR THE COLUMN**, because the reason is
	# per-hero: a Warden who has bought all five and a Pyromancer whose last two
	# wait on Funeral Pyre and Firedraw are in different positions, and only one
	# of them can do anything about it.
	if Run.runes_mode() != "off":
		for si in _spent.size():
			var mi: int = int(_spent[si])
			var spent_label := Label.new()
			# BATCH HL §1 — A FIFTH CAUSE, AND IT IS THIS COUNTER'S ALONE: what is
			# left is core runes, which he does not sell (`Run.peddler_rune`). The
			# shared sentence would say the hero carries every rune written for the
			# class, which is false while a core rune is still to be found in play.
			var spent_why := Runes.empty_offer_reason(Run.party[mi], Run.party_rune_names(), Run.party_builds())
			if Run.peddler_withholds_only_core(Run.party[mi]):
				spent_why = "the runes left for that class are core runes, which are found in play and never sold"
			spent_label.text = "The Peddler has nothing for %s — %s." % [
				_hero_label(mi), spent_why]
			spent_label.add_theme_font_size_override("font_size", 14)
			spent_label.add_theme_color_override("font_color", Look.QUIET)
			# GT §1 — in the column's own stack, under the offers.
			spent_label.custom_minimum_size = Vector2(RUNE_PANEL_W, 0)
			spent_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rune_list.add_child(spent_label)

	_draw_bag_sale()

	# BATCH HZ §1b — THE KIT PREVIEW, from the Peddler: the purse is the party's, so it
	# opens on the first hero and walks all four (`scripts/kit_preview.gd`, read-only,
	# LOADED — it names the `Run` autoload). In the empty run of the supplies column
	# beside Leave, which does not move.
	var kits := Button.new()
	kits.text = "See the heroes' kits"
	kits.custom_minimum_size = Vector2(220, 48)
	kits.position = Vector2(348, 768)
	kits.set_meta("kit_preview", -1)
	kits.pressed.connect(func():
		var kp: Control = load("res://scripts/kit_preview.gd").new()
		kp.setup(0, true)
		add_child(kp))
	add_child(kits)

	var leave := Button.new()
	leave.text = "Leave the Shop"
	leave.custom_minimum_size = Vector2(220, 48)
	leave.position = Vector2(636, 768)
	leave.add_theme_color_override("font_color", Look.GOLD)
	leave.pressed.connect(_leave)
	add_child(leave)

	# BATCH MA — TRADE IN: one ability or rune given up for one of three (`scripts/trade_panel.gd`, LOADED: it names `Run`).
	var trade := Button.new()
	trade.text = "Trade In — %dg" % Run.TradeIn.price(Run)
	trade.custom_minimum_size = Vector2(220, 48)
	trade.position = Vector2(924, 768)
	trade.set_meta("trade_in", true)
	trade.pressed.connect(_open_trade)
	add_child(trade)


func _open_trade() -> void:
	var tp: Control = load("res://scripts/trade_panel.gd").new()
	tp.set_meta("trade_panel", true)
	add_child(tp.setup(offers.map(func(o): return String((o["rune"] as Dictionary)["name"]))))
	tp.changed.connect(func():
		_sell_pending = ""
		_rune_sell_pending = ""
		_draw_screen())


# BATCH FM §2 — the hero as the player reads them on the map:
# "Class · Core" (`Run.nameplate`, the lineage ruling), and always the party
# slot, because two Hunters in one party is an ordinary opening.
func _hero_label(idx: int) -> String:
	var member: Dictionary = Run.party[idx]
	return "%s %d" % [Run.nameplate(member), idx + 1]


# Peddler's Lodestone and kin: every listed price honors the discount.
func _price(base: int) -> int:
	return maxi(int(round(base * (1.0 - Run.relic_add("shop_discount")))), 1)


# BATCH LC — Ward the Road's place on the top band, and its press (the one door decides; a refusal costs nothing).
const WARD_POS := Vector2(1172, 101)
const WARD_W := 340


func _ward_the_road() -> void:
	if not Run.ward_the_road():
		return
	Run.track_add("peddler_purchases")  # feat/fight-modifiers
	_sell_pending = ""
	_rune_sell_pending = ""
	_draw_screen()


# BATCH LD — Treat a Wound's place on the top band, and its press (the one door decides; a refusal costs nothing).
const TREAT_POS := Vector2(24, 101)
const TREAT_W := 380


func _treat_a_wound() -> void:
	if not Run.treat_wound():
		return
	Run.track_add("peddler_purchases")  # feat/fight-modifiers
	_sell_pending = ""
	_rune_sell_pending = ""
	_draw_screen()


func _buy_item(id: String) -> void:
	var price := _price(Run.ITEM_PRICES[id])
	# BOTH caps are checked BEFORE the gold moves, so a purchase that cannot
	# land never costs anything (the button is greyed too — this is the
	# second gate, for the hotkey and the test that fires it directly).
	if Run.gold < price or Run.item_full(id) or Run.needs_slot(id):
		return
	if Run.add_item(id) < 1:
		return
	Run.gold -= price
	Run.tally_add("gold_spent", price)
	Run.track_add("peddler_purchases")  # feat/fight-modifiers
	# Buying is the opposite intent to selling: an armed Sell is stale now.
	_sell_pending = ""
	_draw_screen()


# BATCH CT §2 — what a stack sells for. Read off the SAME `_price` the buy
# button shows, so a Peddler's Lodestone discount cuts the sale as well as the
# purchase and the two can never be arbitraged against each other. Always at
# least 1g, and always strictly less than the purchase price: SELL_FRACTION is
# 0.4, and 0.4 of the cheapest item in the table (30g) is 12g, so the floor
# never collides with the price.
func _sell_value(id: String) -> int:
	return maxi(int(round(_price(Run.ITEM_PRICES[id]) * Run.SELL_FRACTION)), 1)


# The whole stack and the slot together — §2 is explicit that a partial stack
# cannot be split across slots, so there is no "sell three of six".
#
# A SALE PAYS EVEN ON AN EMPTY SLOT, and it pays the same. The slot is the
# thing with the value here: it is what the cap rations, and a player who
# drank their last Bomb should not have to DISCARD the empty slot for nothing
# when a merchant is standing right there. `have` is reported in the toastless
# redraw below rather than gating the sale.
func _sell_item(id: String) -> void:
	if not Run.items.has(id):
		_sell_pending = ""
		return
	# First press ARMS, second press sells. Arming a different row disarms the
	# one before it, so only ever one button is hot.
	if _sell_pending != id:
		_sell_pending = id
		_rune_sell_pending = ""
		_draw_screen()
		return
	_sell_pending = ""
	var value := _sell_value(id)
	if not Run.discard_item(id):
		return
	Run.gold += value
	Run.tally_add("gold_earned", value)
	_draw_screen()


func _buy_rune(offer_idx: int) -> void:
	if offer_idx < 0 or offer_idx >= offers.size():
		return
	var offer: Dictionary = offers[offer_idx]
	var rune: Dictionary = offer["rune"]
	# BATCH HK §3 — `Run.buy_rune` is the one door: it refuses on a full holding or an
	# empty purse before any gold moves, and a rune bought is held unworn — on the
	# hero it was rolled for (HR §1), a crest rune in the bag.
	if not Run.buy_rune(rune, Run.party[int(offer["member_idx"])]):
		return
	Run.track_add("peddler_purchases")  # feat/fight-modifiers
	offers.remove_at(offer_idx)
	_draw_screen()


# The list price every rune on the counter shows, for the column's header: the
# price of the first offer, or of a live rune if the counter is bare. Every live
# rune shares it (`check_ez` §0), so one figure is true of the column.
func _price_line() -> int:
	if not offers.is_empty():
		return Run.rune_price(offers[0]["rune"])
	for id in Runes.ids():
		if not Runes.is_retired(String(id)):
			return Run.rune_price(Runes.build(String(id)))
	return 0


# ══ BATCH HK §3 — THE PEDDLER BUYS RUNES OUT OF THE BAG ══════════════════════
#
# **THE LEFT COLUMN UNDER THE SUPPLIES, WHICH HAS STOOD EMPTY SINCE FD §1 TOOK THE
# DRAFT PICK OFF THE COUNTER** (y 452 to the Leave button). One row per rune nobody
# wears, each with its own Sell at a third of its price — two presses, the pouch's
# Sell shape, because one press would destroy a rune the player meant to keep.
# **BATCH HR §1 — EVERY HERO'S HELD RUNES, THEN THE BAG'S**: a class or core rune is
# held on its hero now, so the rows walk the party (`Run.held_rows`, each named for
# its hero) and then the bag (crest runes, and a stray no hero here can hold).
# **Worn runes are not listed**: unequipping one on the map keeps it held, and it is
# sold from there. The rows live in ONE bounded scroller that ends above Leave (GT
# §1: text never moves the way out).
const SALE_TOP := 542
const SALE_W := 556


# Every rune the counter will buy, in the order the rows draw: `{rune, hero, at}` —
# `hero` the party index and `at` his `held_rows` index, or `hero` -1 and `at` the
# bag's index.
func _sale_rows() -> Array:
	var out: Array = []
	for hi in Run.party.size():
		var held: Array = Run.held_rows(Run.party[hi])
		for i in held.size():
			out.append({"rune": held[i]["rune"], "hero": hi, "at": i})
	for bi in Run.rune_bag.size():
		out.append({"rune": Run.rune_bag[bi], "hero": -1, "at": bi})
	return out


func _draw_bag_sale() -> void:
	var rows_d := _sale_rows()
	var head := Label.new()
	head.text = "SELL A RUNE NOBODY WEARS  (%d — a third of the price back)" % rows_d.size()
	head.add_theme_font_size_override("font_size", 15)
	head.add_theme_color_override("font_color", Look.HEAD_VIOLET)
	head.position = Vector2(168, SALE_TOP)
	add_child(head)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(168, SALE_TOP + 24)
	scroll.size = Vector2(SALE_W, RUNE_COLUMN_BOTTOM - SALE_TOP - 24)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	scroll.add_child(rows)
	if rows_d.is_empty():
		var none := Label.new()
		none.text = "Nobody holds a rune he does not wear. A rune taken off\nis held by its hero, and sold from here."
		none.add_theme_font_size_override("font_size", 12)
		none.add_theme_color_override("font_color", Look.QUIET)
		rows.add_child(none)
	for ri in rows_d.size():
		var r: Dictionary = rows_d[ri]["rune"]
		var hi: int = int(rows_d[ri]["hero"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		rows.add_child(row)
		var nm := String(r.get("name", ""))
		var armed: bool = _rune_sell_pending == nm
		var sell := Button.new()
		var value: int = Run.rune_sell_value(r)
		sell.text = "Sure? +%dg" % value if armed else "Sell +%dg" % value
		sell.custom_minimum_size = Vector2(96, 26)
		sell.add_theme_font_size_override("font_size", 11)
		if armed:
			sell.add_theme_color_override("font_color", Color(0.95, 0.75, 0.4))
		sell.tooltip_text = "Sell %s for %dg of the %dg it costs.\n%s" % [nm, value,
			Run.rune_price(r), "Press again to confirm." if armed else "Press twice to sell."]
		sell.pressed.connect(_sell_rune.bind(ri))
		row.add_child(sell)
		var lbl := Keywords.rich(11, Runes.RUNE_TINT)
		var whose := ("held by %s" % _hero_label(hi)) if hi >= 0 \
			else "in the bag, for %s" % Run.rune_for_label(r).trim_prefix("the ")
		Keywords.set_words(lbl, "%s  (%s) — %s" % [nm, whose, Runes.shown_desc(r)])
		lbl.custom_minimum_size = Vector2(SALE_W - 120, 0)
		row.add_child(lbl)


# First press ARMS, second press sells — keyed by the rune's name, so a redraw
# that reorders nothing keeps the armed row, and arming another disarms it.
func _sell_rune(sale_idx: int) -> void:
	var rows_d := _sale_rows()
	if sale_idx < 0 or sale_idx >= rows_d.size():
		_rune_sell_pending = ""
		return
	var nm := String((rows_d[sale_idx]["rune"] as Dictionary).get("name", ""))
	if _rune_sell_pending != nm:
		_rune_sell_pending = nm
		_sell_pending = ""
		_draw_screen()
		return
	_rune_sell_pending = ""
	var hi: int = int(rows_d[sale_idx]["hero"])
	if hi >= 0:
		Run.sell_held_rune(Run.party[hi], int(rows_d[sale_idx]["at"]))
	else:
		Run.sell_bag_rune(int(rows_d[sale_idx]["at"]))
	_draw_screen()

# BATCH KI §2 — ESCAPE LEAVES, AS THE SCREEN's OWN WAY OUT DOES (the designer's word: *"I want to be able to return to the
# map screen from the trade, smith, ???, and character stats screen by pressing escape"*). One key, through the one door the
# screen's leave button already uses, so nothing it saves or asks is skipped. An open overlay (the kits' preview) takes the key first, as its own close
# would.
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	for c in get_children():
		if c is Control and c.has_method("close_preview"):
			c.call("close_preview")
			return
	_leave()


func _leave() -> void:
	# Batch BK: the merchant is a map node now, so leaving is nearly always
	# the map — but the bargain's bought merchant can still be pending, so
	# the run is still asked rather than assumed.
	var next := Run.next_after_scene()
	Run.save_run()
	get_tree().change_scene_to_file(next)
