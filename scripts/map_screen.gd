# The run map (Batch BK): a GENERATED 3-ROW LATTICE of 16 slots for the
# current zone, rendered LEFT TO RIGHT — column 1 on the left edge, the boss
# on the right, with the drawn edges between them. Batch AN's fixed line is
# gone and so is AO's two-constant flip; the direction is still left to right,
# and it is now a property of the lattice loop rather than of a sign.
#
# WHAT THE SCREEN HAS TO SHOW, and every layout decision below follows from
# it: the WHOLE zone, before the first step. A route is only planned if it can
# be read, so the lattice scrolls horizontally inside a clipped viewport and
# nothing about a node is hidden — type, warband, and (the part that makes
# foreclosure legible at all) WHETHER IT IS STILL REACHABLE FROM WHERE THE
# PARTY STANDS. A node a step has closed off is drawn nearly out, which is the
# only way a player sees the cost of the step they just took.
#
# THIS SCREEN IS ALSO THE PARTY SCREEN. All four hero stat cards live here
# rather than behind a Party button — HP, resource, three rune slots, unspent
# points — and the potion inventory is INTERACTIVE. §5 moves the cards to the
# LEFT EDGE, stacked, so the whole right two thirds belongs to the map.
# Clicking a card opens that hero's sheet (talents, abilities, runes); clicking
# a rune slot opens the pouch; an owed pick opens its own overlay, because a
# compact card has no room for three choice buttons and an overlay is the
# pattern the pouch already set.
extends Node2D

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
# BATCH LQ — THE KEYWORD DOOR (the designer's *whenever the word "Bleed" appears in ability text or runes make it bold and red*):
# every label here that shows an ability's or a rune's text is `Keywords.rich`, every such hover `Keywords.give_tip`.
const Keywords := preload("res://scripts/keywords.gd")

const NODE_LABELS := {
	"fight": "Fight", "elite": "ELITE", "boss": "BOSS", "miniboss": "MINI-BOSS",
	# BATCH GJ §4 — IT READ "WARDEN", the word the Withered Warden, the Warden
	# spec and the second difficulty rung also carry: four things, one word, and
	# the Warden the zone's readout names stands two columns along. MINI-BOSS is
	# the plain voice the END BOSS label below was confirmed in.
	"blacksmith": "Smith", "merchant": "Trade", "event": "???",
	# BATCH GI — PROPOSED, AND THE DESIGNER CONFIRMS IT: the name the glossary,
	# the framing card and the run summary already give this node.
	"endboss": "END BOSS",
}
const NODE_COLORS := {
	"fight": Color(0.75, 0.72, 0.65), "elite": Color(0.95, 0.55, 0.3),
	"boss": Color(0.9, 0.3, 0.35),
	# Between the elite's orange and the boss's red, because that is exactly
	# where the slot sits.
	"miniboss": Color(0.95, 0.42, 0.32),
	"blacksmith": Color(0.85, 0.68, 0.35),
	"merchant": Color(0.45, 0.82, 0.55),
	# §4: ONE icon and ONE colour for all three event kinds. A tradeoff, a
	# boon and a bane are indistinguishable on the board on purpose — a
	# visibly-bad node is a wall with extra steps, not a gamble.
	"event": Color(0.72, 0.55, 0.95),
	# BATCH GI — the zone boss's red, because it is a boss: the last one.
	"endboss": Color(0.9, 0.3, 0.35),
}

# BATCH MA — what an ordinary fight pays, said on its node (`Run.fight_reward_of`): the hover's line (the designer's words), and
# above the node a shape, a colour and a word, so the three are told apart without a hover (`scripts/reward_badge.gd`).
const REWARD_LINES := {"gold": "Reward: gold", "ability": "Reward: choose an ability", "rune": "Reward: choose a rune"}
const RewardBadge := preload("res://scripts/reward_badge.gd")

# The lattice geometry. Column c sits at LAT_X0 + c * LAT_X_STEP inside the
# scrolled content; row r at LAT_Y0 + r * LAT_Y_STEP. The content is wider
# than the viewport by design — see _draw_lattice.
const LAT_X0 := 53.0
const LAT_X_STEP := 94.0
const LAT_Y0 := 55.0
const LAT_Y_STEP := 154.0
const NODE_W := 60.0
const NODE_H := 34.0
# fix/1080p-polish — A WHOLE ZONE ON THE SCREEN: the columns close up until the board fits the viewport, centred in it
# (`_lat_step`, `_lat_x0`); `LAT_X_STEP` is the widest they stand, `LAT_FIT_PAD` the room kept at each end. A node's
# words are `NODE_FONT` whatever its state, and the dimmed states stay readable (`NODE_TINT_*`).
const LAT_FIT_PAD := 8.0
const NODE_FONT := 13
const NODE_TINT_VISITED := Color(0.60, 0.82, 0.60)
const NODE_TINT_AHEAD := Color(0.80, 0.78, 0.88)
const NODE_TINT_CUT := Color(0.50, 0.48, 0.56)
const NODE_WORDS := Color(0.93, 0.90, 0.82)
const NODE_FONT_MIN := 10
# The viewport the lattice is clipped to: the right two thirds, above the
# potion footer.
const VIEW_X := 379.0
const VIEW_Y := 101.0
const VIEW_W := 1147.0
const VIEW_H := 542.0
# BATCH CT §1: the pouch row, sized so SIX slots fit inside the 1280 viewport.
# VIEW_W is exactly the space from VIEW_X to the right edge, so the pitch is
# derived from it rather than guessed: 6 * 158 = 948, and the last button ends
# at VIEW_X + 4 + 5 * 158 + 150 = 1265. The old 190/182 pair fit five and ran
# the sixth 172px off-screen — see the note in the footer for the whole story.
const POUCH_PITCH := 190.0
const POUCH_BTN_W := 180.0

# How far the lattice is scrolled, kept across the redraws a pick or a potion
# triggers — a screen that jumped back to column 1 every time a point was
# spent would be unusable. NEGATIVE means "not placed yet": the first draw of
# a scene centres on the party's own column, and every redraw after it holds
# where the player left it.
var _map_scroll := -1.0
# Every lattice control, with the content x-range it occupies. `clip_contents`
# clips DRAWING and nothing else: a button scrolled out of the viewport is
# invisible but still takes clicks and still shows its tooltip, in a strip
# beside the hero cards where nothing appears to be. Input is clipped by hand
# in _clip_lattice_input, called on every scroll.
var _lattice_controls: Array = []

# Debug-only-reachable slots (Batch AC) wear this outline — a colour no
# slot type and no slot state uses.
const DEBUG_OUTLINE := Color(1.0, 0.35, 0.85)
# Burger ids: 0-3 are the real entries, 10-16 the pre-AC debug block,
# 20-26 the summon block, and 100+ one per event in the picker.
const PICKER_ID_BASE := 100
const FIGHT_MODS_PANEL := preload("res://scripts/fight_mods_panel.gd")
# feat/event-caravan — the event the Test a node menu starts directly (id 27).
const CARAVAN_EVENT := "ice_locked_caravan"
# feat/event-ossuary — the Ossuary Descent, straight away, wherever the party stands.
const OSSUARY_EVENT := "ossuary_descent"
# feat/event-forge-bell — the smith, straight away (Test a node id 45).
const FORGE_BELL_EVENT := "forge_bell"
# feat/event-oath-stone — the stone the Test a node menu starts directly (id 42), and the oath's rules (43, 44; the header line).
const OATH_EVENT := "oath_stone"
const Oaths := preload("res://scripts/oaths.gd")
# THE ASH MARKET — the market's rules, for the debug door that deals it (`_summon_market`).
const EventAuction := preload("res://scripts/event_auction.gd")
# THE DEBT-TAKER — the ledger, for the "Settle the debt" buttons and the debug doors (`_draw_debts`).
const Debts := preload("res://scripts/debts.gd")
# THE STRANGER'S THREAD — the Test a node menu's ids 34-40: each part started directly, the run set up as the earlier parts
# would have left it (`_summon_stranger`).
const STRANGER_EVENTS := ["stranger_meeting", "stranger_hunters", "stranger_reckoning"]
const STRANGER_ITEMS := {
	34: [1, 0, "The Stranger's Thread 1: the Meeting"],
	35: [2, 1, "The Stranger's Thread 2: the Deserter's hunters"],
	36: [2, 2, "The Stranger's Thread 2: the Heretic's hunters"],
	37: [2, 3, "The Stranger's Thread 2: the Cutthroat's hunters"],
	38: [3, 1, "The Stranger's Thread 3: Savior"],
	39: [3, 2, "The Stranger's Thread 3: Sacrifice"],
	40: [3, 3, "The Stranger's Thread 3: Traitor"],
}
# feat/event-ridge-watch — the event the Test a node menu starts directly (id 41), on the nearest elite ahead.
const RIDGE_WATCH_EVENT := "ridge_watch"
const RidgeWatch := preload("res://scripts/ridge_watch.gd")
# feat/event-duel — the event the Test a node menu starts directly (id 46), and the Essences' words for the hero card.
const DUEL_EVENT := "duel_at_the_cairn"
const MiniGames := preload("res://scripts/minigames.gd")

# Which hero's pouch is open on the rune overlay, or -1.
# (Since LJ §2: whose hero window is up on its Runes tab.)
var _rune_panel_for := -1
# BATCH HK §2 — whether the bag's own panel is open, and which bag rune's Drop is
# armed there (by name, "" for none): a drop from the bag is for good, so it takes
# two presses, the shop's Sell shape.
var _bag_panel_open := false
var _bag_drop_armed := ""
# BATCH HR §1 — the hero's panel's Drop, armed by the rune's name, as the bag's is.
var _held_drop_armed := ""

# BATCH EG §2 — the same, for the loadout panel. Its own flag rather than a
# shared one: the two overlays are opened from two buttons on the same card and
# a shared guard would make one refuse to open because the other had been.
# Since LJ §2 the two are the hero window's two tabs, and each flag names the hero whose window is up on it.
var _loadout_panel_for := -1


func _ready() -> void:
	if not Run.active:
		get_tree().change_scene_to_file.call_deferred("res://scenes/main_menu.tscn")
		return
	# Every summoned node that leaves the map comes back HERE, so this is
	# where the summon flag is put down.
	Run.debug_summon = false
	# THE EVENT ENGINE — a returning event that came due on the way here opens before the map does (`Run.arm_due_event`).
	if not Run.sim_run and Run.pending_event == "" and Run.arm_due_event():
		Run.save_run()
		get_tree().change_scene_to_file.call_deferred("res://scenes/event.tscn")
		return
	Music.play("map")
	_draw_screen()
	_announce_arrival()
	# BATCH IB §1 — A RETURN FROM THE HERO SHEET OR THE TALENTS IS NOT AN ARRIVAL
	# (`Run.map_reentry`), so what the party carried here is opened once, when it came.
	var arrived := not Run.map_reentry
	Run.map_reentry = false
	_arrived_here = arrived
	# The walk never opens under the framing card: it starts only when the card is not
	# up — a screen over an orientation card is the failure this order is written to
	# prevent. **BATCH KD — AND DISMISSING THE CARD STARTS IT, ON AN ARRIVAL**: the card
	# shows only before the run's first step, and since KD something is owed then — the
	# held relics, handed on the first map after the classes are chosen (JY's ruling 12).
	if not _maybe_show_framing() and arrived:
		_begin_arrival()


# ══ BATCH HR §2 — THE DROP'S TOAST NAMES THE HERO ════════════════════════════════
#
# **ONE CHOICE IS NEVER TWO THINGS WITH NO ANNOUNCEMENT (HO's rule), AND A DROP IS
# SAID ON THE MAP AGAINST THE HERO WHOSE IT IS**: the rune, the nameplate it went to
# — the name on the card whose marker just moved — and that it waits unworn. A
# crest rune is said against the bag, whose marker moved instead. `Run.last_drop`
# is the drop as `drop_after_fight` put it down; it is read once and cleared, so a
# redraw never says it twice. And what a load had to tell the player
# (`Run.load_notes`: a rune kept in the bag with no hero to hold it) is said here
# too, once.
func _announce_arrival() -> void:
	var lines := PackedStringArray()
	for note in Run.load_notes:
		lines.append(String(note))
	Run.load_notes = []
	var drop: Dictionary = Run.last_drop
	Run.last_drop = {}
	if not drop.is_empty():
		lines.append(drop_toast_text(drop))
	if not lines.is_empty():
		_toast("   ·   ".join(lines))


# The words, apart so a gate can ask them of a drop it did not have to fight for.
func drop_toast_text(drop: Dictionary) -> String:
	var rune: Dictionary = drop.get("rune", {})
	var nm := String(rune.get("name", ""))
	var where := String(drop.get("where", ""))
	var hi := int(drop.get("hero", -1))
	var who := ""
	if hi >= 0 and hi < Run.party.size():
		who = "the %s" % Run.nameplate(Run.party[hi])
	if Runes.is_party_rune(rune) or who == "":
		match where:
			"bag":
				return "%s drops for the crest — it waits in the bag." % nm
			"pending":
				return "%s drops for the crest — the bag is full: choose below." % nm
		return "%s drops — it waits in the bag." % nm
	if where == "pending":
		return "%s drops for %s — every place he holds is taken: choose below." % [nm, who]
	return "%s drops for %s — held, not worn: equip it from the card.%s" % [nm, who,
		pet_clause(Run.party[hi], rune)]


# ══ BATCH HZ §3 — THE SHARPSHOOTER'S TOAST NAMES THE PET (HW's ruling 2: name it) ═══
#
# A core rune taken after class selection waits unworn on the hero until it is slotted
# (HL §1: one pick is never two things). When it is one that DISMISSES THE PET and the
# hero still fields one, slotting it takes the pet's card out of the kit — so the toast
# that says the rune is waiting says that too. **Read off the data, never typed here**:
# which runes dismiss the pet (`Classes.dismisses_pet`) and the card the pet comes from
# (`Classes.PET_CARD`). Empty for every other rune, and for a hero already without one.
func pet_clause(member: Dictionary, rune: Dictionary) -> String:
	var eng := String(rune.get("engine", ""))
	if eng == "" or not Classes.dismisses_pet([eng]) \
			or Classes.dismisses_pet(Run.held_engines(member)) \
			or not Run.opening_kit_names(member).has(Classes.PET_CARD):
		return ""
	return " Slotted, it sends the companion away: %s leaves the kit." % Classes.PET_CARD


# First-run orientation (Batch Z): a skippable framing card between the
# draft and the first map — what a run IS. Once ever (Profile flag, set on
# dismissal so quitting mid-card re-shows it). Sims never load this scene.
func _maybe_show_framing() -> bool:
	if Run.slot_idx >= 0 or Run.zone_idx > 0 or Run.sim_run \
			or Profile.flag("run_framing_seen"):
		return false
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.72)
	dim.z_index = 90
	add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(372, 180)
	panel.z_index = 91
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "THE ROAD"
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var body := Label.new()
	body.text = ("A run is 49 encounters — three zones of sixteen, and then\nthe end boss. A zone is a\n" +
		"MAP, not a road: up to three ways forward, reading LEFT TO\n" +
		"RIGHT, converging on the MINI-BOSS in the middle and the BOSS at\n" +
		"the end. Scroll it and read the whole zone before you step.\n\n" +
		"Nothing is guaranteed on a route. Step down a row and the corridor\n" +
		"above you is closed for the next few columns — that IS the choice.\n\n" +
		"Every FIGHT drops a rune for one of the heroes. ELITES pay a draft\n" +
		"pick and a rune cache, and cost you health. The SMITH sells ability\n" +
		"upgrades for gold. TRADE is the Peddler. ??? is something standing\n" +
		"on the road, and you will not know what until you stand on it.\n\n" +
		"Before every elite, and every mini-boss but Ruin's, THREE BARGAINS:\n" +
		"a condition on the coming battle, and what clearing\n" +
		"it pays — one always the safer deal. Ruin's mini-boss fights unpaid.\n\n" +
		"Winning any fight heals every hero standing %d%%. There is no resting.\n" % int(round(Run.SLOT_HEAL_PCT * 100)) +
		"Death ends the run and takes everything, but every boss you fell\n" +
		"leaves a RELIC behind, unlocked forever, and every zone boss a\n" +
		"talent point for each class among the heroes, banked as it falls.")
	body.add_theme_font_size_override("font_size", 15)
	body.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	vbox.add_child(body)
	var btn := Button.new()
	btn.text = "Take the road"
	btn.custom_minimum_size = Vector2(220, 44)
	btn.pressed.connect(Music.click)
	btn.pressed.connect(func():
		Profile.set_flag("run_framing_seen")
		dim.queue_free()
		panel.queue_free()
		# BATCH KD — the arrival the card covered goes on behind it (the held relics' hand-out first).
		if _arrived_here:
			_begin_arrival.call_deferred())
	vbox.add_child(btn)
	# BATCH IR — THE CARD IS PLACED BY ITS OWN HEIGHT, SO ITS BUTTON IS ON THE SCREEN. It stood at y=150
	# and measured 660 px tall, so "Take the road" — the one way past it — sat below the 720-px screen on a
	# first run. Centred on what it holds (GT §1: make room for the text first, shrink nothing).
	panel.position.y = maxf((864.0 - panel.get_combined_minimum_size().y) * 0.5, 0.0)
	return true


# Where a node sits INSIDE the scrolled content. The mini-boss and the boss
# hold one node each and are drawn on the middle row; a branching slot's node
# uses its stored `row`, so a pruned column keeps the gaps that make the
# lattice read as authored rather than as a grid.
func _node_pos(slot: int, node: Dictionary) -> Vector2:
	return Vector2(_lat_x0() + slot * _lat_step(),
		LAT_Y0 + int(node.get("row", 1)) * LAT_Y_STEP)


# The column pitch that fits the board handed in the viewport, never wider than `LAT_X_STEP`.
func _lat_step() -> float:
	var n: int = maxi(Run.map.size(), 2)
	return minf(LAT_X_STEP, (VIEW_W - 2.0 * LAT_FIT_PAD - NODE_W) / float(n - 1))


# Where column 0 stands, so the board is centred in the viewport.
func _lat_x0() -> float:
	var span: float = (maxi(Run.map.size(), 1) - 1) * _lat_step() + NODE_W
	return maxf((VIEW_W - span) * 0.5, LAT_FIT_PAD)


func _draw_screen() -> void:
	# BATCH HR §2 — A TOAST OUTLIVES A REDRAW: the drop's toast is put up as the map
	# opens, and the chain that follows (the relics, the picks screen and its rows
	# with no room) can redraw the board under it. It frees itself when it fades.
	for child in get_children():
		if child.has_meta("toast"):
			continue
		child.queue_free()
	_rune_panel_for = -1
	_loadout_panel_for = -1
	_bag_panel_open = false
	# The draft overlay is a child too, so a redraw takes it with it. The
	# STAGED CHOICES deliberately survive (`_draft_stage` is not cleared here):
	# nothing was committed, so reopening from the card's CHOOSE button puts
	# the player back where they were rather than making them start over.
	_draft_overlay = null
	_hero_draft_for = -1

	var bg := ColorRect.new()
	bg.size = Vector2(1536, 864)
	bg.color = Color(0.08, 0.06, 0.10)
	add_child(bg)
	var zone_backgrounds := {
		"Forest of Old": "res://assets/backgrounds/node_background_forest.png",
		"The Scarlands": "res://assets/backgrounds/node_background_scarlands.png",
		# BATCH JS §1 — A PLACEHOLDER, NAMED: the Frozen Plains has no node art yet and wears the Forest's (its battle art its own since KM).
		"The Frozen Plains": "res://assets/backgrounds/node_background_forest.png",
		# BATCH JW §1 — A PLACEHOLDER, NAMED: the Drowned Barrow has no node art yet and wears the Forest's (its battle art its own since KM).
		"The Drowned Barrow": "res://assets/backgrounds/node_background_forest.png",
	}
	var art_tex: Texture2D = load(zone_backgrounds.get(Run.zone_name,
		"res://assets/backgrounds/node_background_forest.png"))
	var art := TextureRect.new()
	art.texture = art_tex
	# BATCH KL — a zone on the Forest's art wears its own colour (`Run.PLACEHOLDER_TINT`).
	art.modulate = Run.PLACEHOLDER_TINT.get(Run.zone_name, Color.WHITE)
	art.size = Vector2(1536, 864)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0.05, 0.04, 0.08, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	_draw_header()
	_draw_lattice()
	_draw_hero_cards()
	_draw_footer()


func _draw_header() -> void:
	var title := Label.new()
	title.text = Run.zone_name
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
	title.position = Vector2(0, 12)
	title.size = Vector2(1536, 46)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	# The readout says where the party is in the ZONE and in the RUN — the
	# line is 36 slots long and a player should never have to count dots.
	# BATCH GI — AND IT NAMES WHAT THE NEXT STEP FIGHTS. Past the final zone's
	# boss the next node is the end boss and the zone's boss is already down, so
	# "the Withered Warden waits" would name a corpse.
	var waits_kind: String = Run.END_BOSS_KIND if _next_is_end_boss() \
		else Run.boss_kind()
	var boss_name: String = Enemies.name_after_the(waits_kind)
	var subtitle := Label.new()
	var here := Run.slot_idx + 1
	if here < 1:
		subtitle.text = "Zone %d of %d — 16 encounters to the %s" % [
			Run.zone_idx + 1, Run.SLOT_COUNT, boss_name]
	else:
		subtitle.text = "Zone %d of %d — encounter %d of %d (%d of %d) — the %s waits" % [
			Run.zone_idx + 1, Run.SLOT_COUNT, here, Run.map.size(),
			Run.run_slot_number(), Run.total_slots(), boss_name]
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.72, 0.64, 0.52))
	subtitle.position = Vector2(0, 67)
	subtitle.size = Vector2(1536, 20)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(subtitle)

	var burger := MenuButton.new()
	burger.text = "☰"
	burger.custom_minimum_size = Vector2(52, 40)
	burger.position = Vector2(24, 17)
	burger.flat = false
	var bpop := burger.get_popup()
	# BATCH LK §4 — the battle's ☰'s words, in the map's own order (Quit to Desktop is the map's alone): Settings joins
	# it (a window drawn as the battle's is), *Restart Run* asks first, and the way out is *Exit to Main Menu* on both (it
	# was *Quit to Main Menu* here).
	bpop.add_item("Glossary", 3)
	bpop.add_item("Settings", 4)
	bpop.add_item("Restart Run", 0)
	bpop.add_item("Exit to Main Menu", 1)
	bpop.add_item("Quit to Desktop", 2)
	if Run.debug_enabled():
		bpop.add_separator("DEBUG")
		bpop.add_item("+200 Gold", 10)
		bpop.add_item("Talent Points to 60 (all)", 11)
		bpop.add_item("Full Heal Standing Heroes", 12)
		bpop.add_item("Jump to Boss Slot", 13)
		bpop.add_item("Advance to Next Zone", 14)
		bpop.add_item("Send Run to the Frozen Plains", 17)
		bpop.add_item("Reroll Specs", 15)
		bpop.add_check_item("All Class Abilities Unlocked", 16)
		bpop.set_item_checked(bpop.get_item_index(16), Run.debug_grant_all)
		bpop.add_item("Fight Modifiers and Tracking", 18)
		bpop.add_check_item("Free Travel", 20)
		bpop.set_item_checked(bpop.get_item_index(20), Run.debug_free_travel)
		var summon := PopupMenu.new()
		summon.name = "TestANode"
		summon.add_item("Shop", 21)
		summon.add_item("??? Event", 23)
		summon.add_item("Fight", 24)
		summon.add_item("Elite", 25)
		summon.add_item("Mini-boss", 26)
		# feat/event-caravan — the Ice-Locked Caravan straight away, wherever the party stands.
		summon.add_item("The Ice-Locked Caravan", 27)
		# THE ASH MARKET — straight into the market, with the covered lot dealt or rolled as a run rolls it.
		summon.add_item("The Ash Market", 28)
		summon.add_item("The Ash Market (covered lot)", 29)
		# feat/event-ossuary — the Ossuary Descent dealt fresh; and the Silt Crown with a wound on every hero, to see every
		# treatment greyed and naming it.
		summon.add_item("The Ossuary Descent", 30)
		summon.add_item("The Silt Crown, and a wound on every hero", 31)
		# THE DEBT-TAKER — the loan straight away; and the reckoning now, on whatever debts are open.
		summon.add_item("The Debt-Taker", 32)
		summon.add_item("The Debt-Taker: the reckoning now", 33)
		# THE STRANGER'S THREAD — each part directly: Part 2 as each identity, Part 3 as each outcome.
		for sid in STRANGER_ITEMS:
			summon.add_item(String(STRANGER_ITEMS[sid][2]), int(sid))
		# feat/event-ridge-watch — Ridge Watch on the nearest elite fight ahead (it needs one on the path).
		summon.add_item("Ridge Watch", 41)
		# feat/event-oath-stone — the stone straight away (any oath sworn before is forgotten first), and the oath's tiers.
		summon.add_item("The Oath-Stone", 42)
		summon.add_item("The Oath-Stone: a zone boss killed under oath (+1 tier)", 43)
		summon.add_item("The Oath-Stone: break the oath", 44)
		# THE FORGE-BELL — straight to the smith, wherever the party stands.
		summon.add_item("The Forge-Bell", 45)
		# feat/event-duel — the Duel at the Cairn straight away, wherever the party stands.
		summon.add_item("The Duel at the Cairn", 46)
		# "Rest" is gone with the rest nodes (Batch AN §6) — there is no
		# longer a thing for it to summon.
		summon.id_pressed.connect(_on_burger)
		# The submenu PARENT needs an explicit id: left to auto-assign it
		# takes its item INDEX, which lands on a debug entry.
		bpop.add_submenu_node_item("Test a node", summon, 9)
	bpop.id_pressed.connect(_on_burger)
	add_child(burger)
	_draw_decay_meter()
	_draw_oath_line()


# ══ feat/event-oath-stone — THE OATH UNDER THE DECAY's GAUGE ═════════════════════════════════════════════════════════════
# The oath sworn and its tier (or that it was broken), its promise, tiers and curse on the hover; and a break that happened
# off this screen said once, as a toast.
const OATH_LINE_POS := Vector2(1196.0, 76.0)
const OATH_LINE_SIZE := Vector2(320.0, 20.0)


func _draw_oath_line() -> void:
	var news := Oaths.take_news(Run)
	if news != "":
		_toast.call_deferred(news)
	var line := Oaths.status_line(Run)
	if line == "":
		return
	var lab := Label.new()
	lab.text = "Oath: " + line
	lab.add_theme_font_size_override("font_size", 14)
	lab.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62) if Oaths.holding(Run) else Color(0.62, 0.38, 0.32))
	lab.position = OATH_LINE_POS
	lab.size = OATH_LINE_SIZE
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lab.tooltip_text = Oaths.status_tip(Run)
	lab.mouse_filter = Control.MOUSE_FILTER_PASS
	lab.set_meta("oath_line", true)
	add_child(lab)


# ══ BATCH LC — THE DECAY's METER, ON THE HEADER's TOP RIGHT ══════════════════════════════════════════════════════════════
# The clock as a gauge, its three marks drawn on it, its count above it, and its rule on the hover with every figure read
# off a constant (`Run.decay_words`). The fill takes a new tint at each mark passed (`DECAY_METER_TINTS`).
# fix/1080p-polish — A GAUGE OF ITS OWN: a framed box on the header's right, the count over a trough, the fill in the
# mark's tint, a notch at each mark with its number beneath. The count's label covers the box, so the rule reads on
# hover anywhere on it.
const DECAY_METER_POS := Vector2(1196.0, 12.0)     # the box
const DECAY_METER_BOX := Vector2(320.0, 60.0)
const DECAY_METER_PAD := 12.0
const DECAY_METER_W := 296.0                        # the trough
const DECAY_METER_H := 12.0
const DECAY_METER_BAR_Y := 26.0                     # the trough's top, inside the box
const DECAY_METER_TINTS := [Color(0.42, 0.50, 0.40), Color(0.55, 0.52, 0.30), Color(0.62, 0.38, 0.26), Color(0.56, 0.22, 0.36)]


func _decay_rect(at: Vector2, size: Vector2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = at
	r.size = size
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r


func _draw_decay_meter() -> void:
	var frame := Panel.new()
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.07, 0.06, 0.09, 0.92)
	fsb.border_color = Color(0.30, 0.28, 0.35)
	fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", fsb)
	frame.position = DECAY_METER_POS
	frame.size = DECAY_METER_BOX
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	var bar := DECAY_METER_POS + Vector2(DECAY_METER_PAD, DECAY_METER_BAR_Y)
	var tint: Color = DECAY_METER_TINTS[clampi(Run.decay_mark(), 0, DECAY_METER_TINTS.size() - 1)]
	_decay_rect(bar - Vector2.ONE, Vector2(DECAY_METER_W, DECAY_METER_H) + Vector2.ONE * 2.0, Color(0.30, 0.28, 0.35))
	_decay_rect(bar, Vector2(DECAY_METER_W, DECAY_METER_H), Color(0.12, 0.11, 0.14))
	var frac := clampf(float(Run.decay) / float(Run.DECAY_MAX), 0.0, 1.0)
	_decay_rect(bar, Vector2(DECAY_METER_W * frac, DECAY_METER_H), tint)
	# a lighter line along the fill's top, so the fill reads as a gauge's
	_decay_rect(bar, Vector2(DECAY_METER_W * frac, 2.0), tint.lightened(0.35))
	for m in Run.DECAY_MARKS:
		var x := DECAY_METER_W * float(m) / float(Run.DECAY_MAX)
		_decay_rect(bar + Vector2(x - 1.0, -3.0), Vector2(2.0, DECAY_METER_H + 6.0), Color(0.9, 0.85, 0.7, 0.85))
		var num := Label.new()
		num.text = str(int(m))
		num.add_theme_font_size_override("font_size", 9)
		num.add_theme_color_override("font_color", Color(0.80, 0.76, 0.68) if Run.decay >= int(m) else Color(0.55, 0.53, 0.58))
		num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(num)
		num.position = bar + Vector2(x - 15.0, DECAY_METER_H + 2.0)
		num.size = Vector2(30.0, 12.0)
	var lbl := Label.new()
	lbl.text = "Decay %d / %d" % [Run.decay, Run.DECAY_MAX]
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.93, 0.9))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	lbl.tooltip_text = Run.decay_words()
	lbl.mouse_filter = Control.MOUSE_FILTER_STOP
	lbl.set_meta("decay_meter", true)
	add_child(lbl)
	lbl.position = DECAY_METER_POS + Vector2(DECAY_METER_PAD, 4.0)
	lbl.size = DECAY_METER_BOX - Vector2(DECAY_METER_PAD * 2.0, 8.0)


# BATCH GI — whether the node the next step reaches is the end boss, read off
# the board rather than off the zone number: only the final board carries one,
# and only that board's boss leads to it.
func _next_is_end_boss() -> bool:
	var nxt: int = Run.slot_idx + 1
	return nxt >= 0 and nxt < Run.map.size() and not Run.map[nxt].is_empty() \
		and String(Run.map[nxt][0].get("type", "")) == "endboss"


# ---------- the lattice ----------

# The whole zone, drawn once, inside a clipped viewport that scrolls. Order
# matters: edges first so nodes sit on top of them, then the nodes, then the
# scrollbar outside the clip.
func _draw_lattice() -> void:
	_lattice_controls = []
	var view := Control.new()
	view.position = Vector2(VIEW_X, VIEW_Y)
	view.size = Vector2(VIEW_W, VIEW_H)
	# The one line that makes horizontal scrolling possible without the
	# lattice drawing over the hero cards.
	view.clip_contents = true
	view.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(view)
	var inner := Node2D.new()
	view.add_child(inner)

	# BATCH GI — THE LATTICE DRAWS THE BOARD IT IS HANDED, NOT A CONSTANT. Every
	# zone is `SLOTS_PER_ZONE` wide and the final one is one wider — the end boss
	# is appended after its boss (`Run._build_lattice`) — so the width, and both
	# loops below, read `Run.map.size()`. They read the constant from BK to GI,
	# and the seventeenth column was never drawn: the edge to the end boss was,
	# because the edge loop reads `map[s + 1]`, and the node itself was not.
	var content_w: float = _lat_x0() * 2.0 + (Run.map.size() - 1) * _lat_step() \
		+ NODE_W
	var max_scroll: float = maxf(content_w - VIEW_W, 0.0)
	# Centre the party's own column on entry, then hold wherever the player
	# left it. A fresh zone opens at the left edge, which is where column 1 is.
	if _map_scroll < 0.0:
		_map_scroll = clampf(_lat_x0() + maxi(Run.slot_idx, 0) * _lat_step()
			- VIEW_W * 0.5, 0.0, max_scroll)
	_map_scroll = clampf(_map_scroll, 0.0, max_scroll)
	inner.position = Vector2(-_map_scroll, 0.0)

	# WHAT IS STILL REACHABLE from where the party stands. Before the first
	# step every entry node is; after it, this is the set a step has left —
	# and everything outside it is what the step cost.
	var live := {}
	if Run.slot_idx < 0:
		for j in Run.map[0].size():
			live["0,%d" % j] = true
			_merge_reach(live, Run.reachable_from(0, j))
	else:
		live = Run.reachable_from(Run.slot_idx, Run.node_idx)
	var next_slot: int = Run.slot_idx + 1
	var free_travel: bool = Run.debug_enabled() and Run.debug_free_travel
	var reach: Array = Run.reachable()

	for s in Run.map.size():
		for j in Run.map[s].size():
			var node: Dictionary = Run.map[s][j]
			var from_pos := _node_pos(s, node) + Vector2(NODE_W * 0.5, NODE_H * 0.5)
			for t in node.get("next", []):
				var target: Dictionary = Run.map[s + 1][int(t)]
				var edge := Line2D.new()
				edge.add_point(from_pos)
				edge.add_point(_node_pos(s + 1, target)
					+ Vector2(NODE_W * 0.5, NODE_H * 0.5))
				var walked: bool = bool(node["visited"]) and bool(target["visited"])
				var open_edge: bool = live.has("%d,%d" % [s, j])
				edge.width = 4.0 if walked else 2.0
				if walked:
					edge.default_color = Color(0.85, 0.72, 0.35, 0.85)
				elif open_edge:
					edge.default_color = Color(0.42, 0.38, 0.5, 0.75)
				else:
					edge.default_color = Color(0.2, 0.19, 0.24, 0.5)
				inner.add_child(edge)

	for s in Run.map.size():
		for j in Run.map[s].size():
			_draw_node(inner, s, j, s == next_slot, reach, live, free_travel)

	if max_scroll > 0.0:
		var bar := HScrollBar.new()
		bar.position = Vector2(VIEW_X, VIEW_Y + VIEW_H + 2.0)
		bar.custom_minimum_size = Vector2(VIEW_W, 14)
		bar.size = Vector2(VIEW_W, 14)
		bar.min_value = 0.0
		bar.max_value = content_w
		bar.page = VIEW_W
		bar.value = _map_scroll
		bar.value_changed.connect(func(v: float):
			_map_scroll = v
			inner.position = Vector2(-v, 0.0)
			_clip_lattice_input())
		add_child(bar)
	_clip_lattice_input()

	if free_travel:
		var marker := Label.new()
		marker.text = "DEBUG: FREE TRAVEL"
		marker.add_theme_font_size_override("font_size", 13)
		marker.add_theme_color_override("font_color", DEBUG_OUTLINE)
		marker.add_theme_constant_override("outline_size", 3)
		marker.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		marker.position = Vector2(VIEW_X, 62)
		marker.z_index = 40
		add_child(marker)


func _merge_reach(into: Dictionary, from: Dictionary) -> void:
	for k in from:
		into[k] = true


# A control scrolled entirely out of the viewport stops taking input. Partly
# visible keeps it: the half a player can see is the half they can click, and
# refusing input to a node they can plainly see would be the worse bug.
func _clip_lattice_input() -> void:
	for entry in _lattice_controls:
		var ctrl: Control = entry["ctrl"]
		if not is_instance_valid(ctrl):
			continue
		var left: float = float(entry["x0"]) - _map_scroll
		var right: float = float(entry["x1"]) - _map_scroll
		ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE \
			if right <= 0.0 or left >= VIEW_W else Control.MOUSE_FILTER_STOP


# FOUR STATES, four clearly separate reads, and the fourth is the new one:
# cleared is history (dim green), a node the party may step onto is THE option
# (full colour, bigger), the road ahead recedes into the dark, and a node this
# route can no longer reach is nearly gone.
func _draw_node(inner: Node2D, s: int, j: int, is_next: bool, reach: Array,
		live: Dictionary, free_travel: bool) -> void:
	var node: Dictionary = Run.map[s][j]
	var ty := String(node["type"])
	var at := _node_pos(s, node)
	var open_now: bool = is_next and (reach.has(j) or free_travel)
	var debug_only: bool = free_travel and is_next and not reach.has(j)
	var reachable_still: bool = live.has("%d,%d" % [s, j])

	var btn := Button.new()
	btn.text = String(NODE_LABELS.get(ty, ty))
	var w: float = NODE_W + 6.0 if open_now else NODE_W
	btn.position = at - Vector2((w - NODE_W) * 0.5, 0.0)
	btn.custom_minimum_size = Vector2(w, NODE_H)
	btn.size = Vector2(w, NODE_H)
	btn.disabled = not open_now
	btn.add_theme_font_size_override("font_size", NODE_FONT)
	# fix/1080p-polish — a shut node's words in the words' own colour: its tint alone says its state, and it stays legible.
	btn.add_theme_color_override("font_disabled_color", NODE_WORDS)
	if node["visited"]:
		btn.modulate = NODE_TINT_VISITED
	elif debug_only:
		btn.modulate = _debug_tint(NODE_COLORS.get(ty, Color.WHITE))
	elif open_now:
		btn.modulate = NODE_COLORS.get(ty, Color.WHITE)
	elif reachable_still:
		btn.modulate = NODE_TINT_AHEAD
	else:
		btn.modulate = NODE_TINT_CUT
	btn.pressed.connect(Music.click)
	btn.pressed.connect(_on_node_pressed.bind(j))
	btn.tooltip_text = _node_tooltip(node, s, reachable_still) + _fm_node_note(s, j)
	if debug_only:
		btn.tooltip_text = "[DEBUG] " + btn.tooltip_text
	inner.add_child(btn)
	_fit_node_words(btn, w)
	_lattice_controls.append({"ctrl": btn, "x0": btn.position.x,
		"x1": btn.position.x + w})
	if debug_only:
		_add_debug_outline_at(inner, btn.position, Vector2(w, NODE_H))

	# BATCH MA — the reward an ordinary fight still ahead carries, above its node; dimmed where the road there is closed.
	if ty == "fight" and not bool(node["visited"]):
		var badge := RewardBadge.new()
		badge.setup(Run.fight_reward_of(node), Vector2(NODE_W, RewardBadge.H))
		badge.position = at - Vector2(0, RewardBadge.H + 3.0)
		badge.modulate = Color.WHITE if open_now or reachable_still else NODE_TINT_CUT
		inner.add_child(badge)

	# The column number under each node: sixteen slots and three rows want a
	# ruler, and "which encounter is this" is the first thing a player asks.
	var num := Label.new()
	num.text = str(s + 1)
	num.add_theme_font_size_override("font_size", 11)
	num.add_theme_color_override("font_color",
		Color(0.85, 0.80, 0.72) if open_now else Color(0.62, 0.60, 0.66))
	num.position = at + Vector2(0, NODE_H + 2.0)
	num.size = Vector2(NODE_W, 12)
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(num)


# fix/1080p-polish — a node's words shrink, a point at a time down to `NODE_FONT_MIN`, until they stand inside its width
# (MINI-BOSS and END BOSS in a closed-up column); the rest keep `NODE_FONT`.
func _fit_node_words(btn: Button, w: float) -> void:
	var font: Font = btn.get_theme_font("font")
	var sb: StyleBox = btn.get_theme_stylebox("normal")
	var room: float = w - sb.get_margin(SIDE_LEFT) - sb.get_margin(SIDE_RIGHT)
	var fs := NODE_FONT
	while fs > NODE_FONT_MIN and font.get_string_size(btn.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	btn.add_theme_font_size_override("font_size", fs)
	btn.size = Vector2(w, NODE_H)


# What a node says on hover. Combat nodes reveal their warband and what it
# resists / crumples to — mini-bosses and the boss show their TYPE but not
# their identity, because learning which pair you drew by fighting the
# mini-boss is the point. The three EVENT kinds share one line: an event that
# announced itself as a bane would never be walked onto.
# feat/fight-modifiers — a node an event laid a modifier on says so on its hover.
func _fm_node_note(s: int, j: int) -> String:
	var lines := PackedStringArray()
	for m in FightMods.on_node(Run, s, j):
		var d := FightMods.describe(m)
		lines.append("• " + d.left(1).to_upper() + d.substr(1))
	return "" if lines.is_empty() else "\n\nThis fight carries what an event laid on it:\n" + "\n".join(lines)


func _node_tooltip(node: Dictionary, s: int, reachable_still: bool) -> String:
	var ty := String(node["type"])
	var closed := "" if reachable_still or bool(node["visited"]) \
		else "\n\nNo longer reachable from where the heroes stand."
	if ty in ["miniboss", "boss"]:
		var what := "A mini-boss holds the middle of the zone." if ty == "miniboss" \
			else "The zone's boss. Nothing goes around it."
		# BATCH IR §1a — on a rung that arms a fixed modifier the mini-boss offers no bargain,
		# so the line says what the node does instead, asked through the one predicate.
		var tail := ""
		if ty == "miniboss":
			tail = "\n\nA bargain is offered before it." if Run.offers_bargain(ty) \
				else "\n\nIt fights under a modifier the road chooses, and no bargain is offered."
		# The zone's boss is fixed by the zone and the header already names it, so only
		# the mini-boss keeps its identity back.
		var know := "You will not know which until you meet it." if ty == "miniboss" \
			else "It is the %s." % Enemies.name_after_the(Run.boss_kind())
		return "%s\n%s%s" % [what, know, tail]
	# BATCH GI — PROPOSED, AND THE DESIGNER CONFIRMS IT. The zone boss's two
	# sentences, for the one boss that is always the same creature (its node is
	# never composed) and after which there is no road.
	if ty == "endboss":
		return "The END BOSS. Nothing goes around it.\nIt is always the %s, and the road ends here." \
			% Enemies.name_after_the(Run.END_BOSS_KIND)
	# BATCH GI — the zone's own length, as the header and the run summary print
	# it: sixteen, or seventeen on the final board.
	var head := "Encounter %d of %d" % [s + 1, Run.map.size()]
	match ty:
		"blacksmith":
			return ("%s — THE BLACKSMITH\nThree ability upgrades on the counter, " +
				"gold only.\nOne purchase and the visit is over. %d gold here.%s") % [
					head, Run.blacksmith_price(), closed]
		# BATCH FG §3 — IT READ "to each hero who has a free slot" AND THE SHOP
		# HAS NEVER ASKED. `shop_screen._roll_offers` walks EVERY party member
		# and calls `Run.rune_slots()` nowhere; `_buy_rune` does not either, so
		# a rune bought with three worn goes into the pouch unequipped. The cap
		# is enforced where a rune is WORN (this file's own toggle, and the
		# elite pick's auto-equip), and the sim's "13.6 refusals a run for no
		# free slot" is the BOT's buying policy rather than the shop's.
		# BATCH HK §3 — HE SELLS RUNES AND BUYS THEM BACK. HR §1 — a rune bought goes to
		# the hero it is for (a crest rune to the bag), and he buys back any rune
		# nobody wears.
		"merchant":
			return ("%s — THE PEDDLER\nPotions, and one rune offered to every hero. He buys\n" +
				"back a rune nobody wears for a third.\nWard the Road lowers the Decay by %d for %dg,\n" +
				"once a visit.%s") % [head, Run.DECAY_WARD, Run.decay_ward_price(), closed]
		"event":
			return ("%s — ???\nSomething stands on the road. It may want to trade, " +
				"it\nmay be a gift, and it may simply cost you.%s") % [head, closed]
	var bargain := ""
	if ty == "elite":
		head += " — ELITE"
		bargain = "\n\nA bargain is offered before this fight."
		# RIDGE WATCH — a raided camp's warband hunts the heroes (`RidgeWatch.hunt_step`): it meets them at their next step.
		if bool(node.get(RidgeWatch.HUNT_KEY, false)):
			bargain += "\n\nThe heroes raided this camp. Its warband is hunting them,\nand meets them wherever they step next."
	# BATCH HK §1 — a normal fight won drops a rune, and the node says so. HR §1 —
	# for the hero whose class it is, or the bag for a crest rune.
	elif ty == "fight":
		bargain = "\n\n%s\nWin it and a rune drops for one of the heroes." % REWARD_LINES[Run.fight_reward_of(node)]
	return "%s\n%s%s%s" % [head, _warband_tooltip(node), bargain, closed]


func _add_debug_outline_at(parent: Node, at: Vector2, size: Vector2) -> void:
	var frame := Panel.new()
	frame.position = at - Vector2(3, 3)
	frame.size = size + Vector2(6, 6)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.set_border_width_all(2)
	sb.border_color = DEBUG_OUTLINE
	sb.set_corner_radius_all(4)
	frame.add_theme_stylebox_override("panel", sb)
	parent.add_child(frame)


# The slot's own colour, pulled toward grey and dimmed: readable as "this is
# an elite", never readable as "this is an option".
func _debug_tint(c: Color) -> Color:
	var grey := (c.r + c.g + c.b) / 3.0
	return Color(lerpf(c.r, grey, 0.65) * 0.82, lerpf(c.g, grey, 0.65) * 0.82,
		lerpf(c.b, grey, 0.65) * 0.82)


# ---------- the hero cards ----------

# Batch BK §5: STACKED DOWN THE LEFT EDGE, not spread along the bottom. The
# card lost 74 pixels of height in the move and gave them to the map; what it
# gave up is the inline pick row, which is a screen now (the hero's own,
# `_open_hero_draft`, since ID §1 for every kind) — three choice buttons never fit
# a 152-tall card and a card that scrolled would be worse than a click.
const CARD_W := 340.0
const CARD_H := 152.0
const CARD_X := 20.0
const CARD_Y := 101.0
const CARD_STEP := 186.0
# BATCH IH §6 — the card's lines, each as tall as the line its text needs (measured at IH, Open Sans
# SemiBold: font 14 → 20 px, font 11 → 16, font 8 → 12).
const CARD_NAME_H := 20.0
const CARD_HP_BAR_H := 16.0
const CARD_RES_BAR_H := 12.0
# The bars start under the name's line (the ✦ marker's 26-px button at y 4 until LJ §3 moved the count to the row
# under the rune slots; the rows did not move).
const CARD_HP_Y := 31.0
const CARD_RES_Y := 49.0
func _draw_hero_cards() -> void:
	for i in Run.party.size():
		_draw_hero_card(i, Vector2(CARD_X, CARD_Y + i * CARD_STEP))
	_party_pick_button()


# feat/party-picks — THE PARTY's PICKS WAITING, under the hero cards: ◆, how many, and the one picks screen on a press.
func _party_pick_button() -> void:
	var n := Run.party_picks.size()
	if n <= 0:
		return
	var b := Button.new()
	b.text = "The heroes' pick — %d waiting" % n
	var drafts := Run.party_picks.filter(func(p): return String((p as Dictionary)["kind"]) == "draft").size()
	var words := PackedStringArray()
	if drafts > 0:
		words.append("%d new %s" % [drafts, "ability" if drafts == 1 else "abilities"])
	if n - drafts > 0:
		words.append("%d rune%s from the cache" % [n - drafts, "" if n - drafts == 1 else "s"])
	b.tooltip_text = "Waiting for the heroes: %s." % _joined(words, "and")
	b.position = Vector2(CARD_X, CARD_Y + 4 * CARD_STEP - 26)
	b.custom_minimum_size = Vector2(CARD_W, 30)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	b.set_meta("pp_pick_button", n)
	b.pressed.connect(Music.click)
	b.pressed.connect(_open_picks_screen)
	add_child(b)


func _draw_hero_card(idx: int, at: Vector2) -> void:
	# BATCH IH §6 — every control this card draws is tagged with its seat (`hero_card`), so a check can
	# hold the card's own parts to the rule that nothing on it is drawn over anything else on it.
	var first_child := get_child_count()
	_draw_hero_card_parts(idx, at)
	for k in range(first_child, get_child_count()):
		get_child(k).set_meta("hero_card", idx)


# BATCH IH §6 — NOTHING ON A CARD IS DRAWN OVER ANYTHING ELSE ON IT (the designer's rule). The portrait
# keeps its 44-px column (expand mode before size: it drew at its texture's own size, the Berserker's
# 64-px bust over his name and his Rage line); every label is parented before it is sized (sized first
# it takes the default font's 22-px line); a bar's value is drawn in a bar as tall as its line.
# BATCH LD — the wound mark's room at the badge row's right: three tags at font 12 (`check_ld` measures the widest).
const WOUND_MARK_W := 70


func _draw_hero_card_parts(idx: int, at: Vector2) -> void:
	var member: Dictionary = Run.party[idx]
	var key := String(member["key"])
	var spec := String(member.get("spec", ""))
	var owed_runes := int(member.get("rune_picks_owed", 0))
	var owed_abs := int(member.get("bm_picks_owed", 0))
	var owed_ups := int(member.get("up_picks_owed", 0))
	var owed_draft := int(member.get("draft_picks_owed", 0))  # BATCH BO §3

	var panel := Panel.new()
	panel.position = at
	panel.size = Vector2(CARD_W, CARD_H)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.08, 0.92)
	sb.set_corner_radius_all(6)
	sb.set_border_width_all(2)
	# The border carries the loudest unspent thing: rune purple > pick gold >
	# nothing. BATCH BM dropped the talent-gold rung — there is nothing to
	# spend in a run any more, so a card can no longer owe a talent pick.
	sb.border_color = Color(0.24, 0.22, 0.28)
	if owed_runes > 0:
		sb.border_color = Color(0.75, 0.45, 1.0)
	elif owed_abs > 0 or owed_ups > 0 or owed_draft > 0:
		sb.border_color = Color(0.95, 0.85, 0.4)
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	# The whole card is the button that opens the talent tree — laid under
	# the readouts so the rune slots and the held count can sit on top and take
	# their own clicks.
	var open := Button.new()
	open.position = at
	open.size = Vector2(CARD_W, CARD_H)
	open.flat = true
	open.tooltip_text = "Open %s's talents and full sheet." % Run.nameplate(member)
	# BATCH KD — and the relics he holds, each with its words: the card's own place for them (the hand-out's buttons name them too).
	for rid in Run.hero_relics(idx):
		open.tooltip_text += "\n\nRelic held: %s\n%s" % [String(Relics.POOL.get(String(rid), {}).get("name", rid)),
			Relics.desc_of(String(rid))]
	# feat/event-duel — and the Essences won at the Duel at the Cairn, each with its chance.
	var ess_lines := MiniGames.essences_lines(member) if idx < Run.party.size() else ""
	if ess_lines != "":
		open.tooltip_text += "\n\n" + ess_lines
	open.pressed.connect(Music.click)
	open.pressed.connect(_open_hero.bind(idx))
	add_child(open)

	var portrait := TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = Classes.class_icon(key, spec)
	portrait.position = at + Vector2(8, 8)
	portrait.custom_minimum_size = Vector2(44, 44)
	portrait.size = Vector2(44, 44)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# BATCH II §0.3 — the shared crop, tinted by seat, for every lineage (the Berserker's bust is kept and drawn nowhere).
	portrait.modulate = Classes.HERO_TINTS[idx % Classes.HERO_TINTS.size()]
	add_child(portrait)

	var name_lbl := Label.new()
	name_lbl.text = Run.nameplate(member) if spec != "" or bool(member.get("awakened", false)) \
		else "%s — Unawakened" % key.capitalize()
	name_lbl.add_theme_font_size_override("font_size", 14)
	name_lbl.add_theme_color_override("font_color", Color(0.9, 0.86, 0.76))
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(name_lbl)
	name_lbl.position = at + Vector2(58, 5)
	name_lbl.size = Vector2(CARD_W - 108, CARD_NAME_H)
	# BATCH HR §2's count of runes he holds unworn is read here and drawn on the row under the rune slots (LJ §3), so
	# the name keeps its whole width.
	var waiting: int = Run.held_count(member)
	# BATCH IH §6 — A NAME LONGER THAN ITS BOX TAKES A SIZE DOWN (font 12, a 17-px line, inside the 20),
	# so it is read whole rather than cut: *Warrior — Unawakened* beside a ✦ marker is 160 px at 14.
	if name_lbl.get_theme_font("font").get_string_size(name_lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x \
			> name_lbl.size.x:
		name_lbl.add_theme_font_size_override("font_size", 12)

	# HP bar with numbers, then the resource bar under it.
	var hp: int = int(member["hp"])
	var max_hp: int = maxi(int(member["max_hp"]), 1)
	_bar(at + Vector2(58, CARD_HP_Y), CARD_W - 66, CARD_HP_BAR_H,
		float(hp) / float(max_hp),
		Color(0.75, 0.25, 0.28) if hp > 0 else Color(0.35, 0.2, 0.22),
		"%d / %d" % [hp, max_hp], 11)
	var cfg := Classes.hero_config(key)
	var res_name := String(cfg.get("resource_name", "Mana"))
	if res_name == "Mana":
		_bar(at + Vector2(58, CARD_RES_Y), CARD_W - 66, CARD_RES_BAR_H,
			float(member["mana"]) / float(maxi(int(member["max_mana"]), 1)),
			Color(0.3, 0.45, 0.85), "%s %d" % [res_name, int(member["mana"])], 8)
	else:
		# Rage and its kin build in combat and carry nothing between fights;
		# an empty bar every time would be a lie about the resource.
		var res_lbl := Label.new()
		res_lbl.text = "%s — builds in combat" % res_name
		res_lbl.add_theme_font_size_override("font_size", 10)
		res_lbl.add_theme_color_override("font_color", Color(0.6, 0.57, 0.55))
		res_lbl.position = at + Vector2(58, CARD_RES_Y - 1)
		res_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(res_lbl)

	# Three rune slots, filled or empty (flat 3 from run start). Each is its
	# own button: clicking one opens this hero's pouch.
	var runes: Array = member.get("runes", [])
	var worn: Array = runes.filter(func(r): return r.get("equipped", false))
	# BATCH GX — the same door the pouch and the sheet ask.
	var sitting_runes: Array = Run.sitting_out_rune_names(member)
	for sl in Run.rune_slots():
		var rune: Dictionary = worn[sl] if sl < worn.size() else {}
		var slot_btn := Button.new()
		slot_btn.position = at + Vector2(8 + sl * 96, 62)
		slot_btn.custom_minimum_size = Vector2(92, 26)
		slot_btn.add_theme_font_size_override("font_size", 10)
		slot_btn.flat = true  # BATCH LJ §3 — a chip on the card, still the shortcut to the Runes tab
		if rune.is_empty():
			slot_btn.text = "— empty —"
			# BATCH HR §1 — an unworn rune is held on the hero again (HK put it in
			# the bag), so the count is his own ordinary runes he does not wear.
			var wearable_n := 0
			for rr in Run.rune_rows(member):
				if not bool(rr["worn"]):
					wearable_n += 1
			slot_btn.tooltip_text = "An empty rune slot. Click to open the runes\nhe holds (%d)." % wearable_n
			slot_btn.add_theme_color_override("font_color", Color(0.45, 0.43, 0.48))
		else:
			slot_btn.text = String(rune["name"])
			slot_btn.tooltip_text = "%s\n%s\n\nClick to open %s's runes." % [
				rune["name"], Runes.shown_desc(rune), Run.nameplate(member)]
			Keywords.give_tip(slot_btn)
			slot_btn.add_theme_color_override("font_color",
				Runes.RUNE_TINT)  # HE §4 — no scope band; one tint
			# BATCH GX — A FILLED SLOT THAT PAYS NOTHING SAYS SO ON THE MAP
			# ITSELF, which is the only surface the player reads without
			# opening anything. **THE MARKER IS IN THE
			# TEXT, NOT ONLY IN THE COLOUR** — a colour is not a tell, and this
			# button is where the eye lands before a fight. **IT IS A MARKER
			# RATHER THAN A WORD BECAUSE NO WORD FITS, MEASURED**: the widest
			# gated name is 74 px of the 92-px slot at font 10, which leaves
			# room for one glyph and for none of `(out)` 99, `— out` 105 or
			# `— sits out` 124. The 92 is a MINIMUM, so a longer face grows
			# the button, and the three slots are pitched 96 apart — an
			# overflowing one would lie over its neighbour rather than clip.
			# `check_gx` §2 re-measures all four forms and the drawn button.
			# **The sentence itself is the pouch's and the kit preview's own,
			# in the tooltip, which has the room.**
			if sitting_runes.has(String(rune["name"])):
				slot_btn.text = "○ %s" % String(rune["name"])
				slot_btn.tooltip_text = "%s\n\n%s\n\nClick to open %s's runes." % [
					rune["name"],
					Run.rune_sits_out_note(String(rune.get("id", "")), Run.held_engines(member),
						Run.worn_rune_ids(member), member),
					Run.nameplate(member)]
				slot_btn.add_theme_color_override("font_color", Color(0.85, 0.7, 0.45))
		slot_btn.pressed.connect(Music.click)
		slot_btn.pressed.connect(_open_rune_panel.bind(idx))
		add_child(slot_btn)

	var has_kit := spec != "" or bool(member.get("awakened", false))

	# Batch AQ §5C: the ability-upgrade count, sitting alongside the rune slots
	# — runes already get exactly this treatment here and upgrades got nothing,
	# which is the asymmetry worth closing. A full run awards three to every
	# hero (and BK's blacksmith sells more) and before AQ they were discoverable
	# only by hovering an ability button mid-fight. IT DOES NOT TAKE A CLICK: it
	# is a child of the card button with MOUSE_FILTER_PASS, so it carries its
	# own tooltip while the press falls through to the card.
	var ups: Array = member.get("upgrades", [])
	if not ups.is_empty():
		var up_lines := PackedStringArray()
		for up in ups:
			up_lines.append("%s — %s" % [String(up.get("ability", "")),
				Run.upgrade_name(String(up.get("id", "")))])
		var up_badge := Label.new()
		# BATCH IC §3 — ◆ MEANS A DECISION WAITS (the designer's, at IC §0.4), so a HOLDING
		# takes another mark: ↑, which nothing else in the game draws. The word does not fit
		# here, measured: this corner is 40 px at font 12 and "3 upgrades" is 65 (`check_ic`
		# §3 re-measures it); the tooltip below names every one.
		up_badge.text = "↑%d" % ups.size()
		up_badge.add_theme_font_size_override("font_size", 12)
		up_badge.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
		up_badge.tooltip_text = "Ability upgrades\n%s" % "\n".join(up_lines)
		up_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		up_badge.mouse_filter = Control.MOUSE_FILTER_PASS
		open.add_child(up_badge)
		up_badge.position = Vector2(CARD_W - 48, 4)
		up_badge.size = Vector2(40, 18)

	# BATCH LD — LASTING WOUNDS: a mark per wound on this row's right (`Run.WOUND_INFO`'s letters, the battle chip's),
	# its hover naming each. A child of the card button that passes the press through, as the ↑ badge is; the held
	# count gives up its room while it shows (IH §6: nothing on a card drawn over anything else).
	var wounds: Array = Run.wounds_of(member)
	if not wounds.is_empty():
		var tags := PackedStringArray()
		for wk in wounds:
			tags.append(String(Run.WOUND_INFO[String(wk)][1]))
		var wmark := Label.new()
		wmark.add_theme_font_size_override("font_size", 12)
		wmark.text = " ".join(tags)
		wmark.add_theme_color_override("font_color", Color(0.9, 0.42, 0.38))
		wmark.tooltip_text = Run.wound_words(member)
		wmark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		wmark.mouse_filter = Control.MOUSE_FILTER_PASS
		wmark.set_meta("wound_mark", idx)
		open.add_child(wmark)
		wmark.position = Vector2(CARD_W - 8 - WOUND_MARK_W, 92)
		wmark.size = Vector2(WOUND_MARK_W, 18)
	# BATCH LJ §3 — THE HELD COUNT (HR §2's, read off his holding at every draw) on the row the pick badges held: the
	# Choose button below says what is owed now, so the badges are gone, and the count is a word, not a door — Loadout
	# is the door.
	if waiting > 0:
		var held_lbl := Label.new()
		held_lbl.text = "✦ %d held, not worn" % waiting
		held_lbl.add_theme_font_size_override("font_size", 12)
		held_lbl.add_theme_color_override("font_color", Color(0.85, 0.6, 1.0))
		held_lbl.tooltip_text = "%d rune%s held, not worn. Wear %s from the %s's Loadout, on its Runes tab." % [
			waiting, "" if waiting == 1 else "s", "it" if waiting == 1 else "them", Run.nameplate(member)]
		held_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		held_lbl.set_meta("held_marker", waiting)
		add_child(held_lbl)
		held_lbl.position = at + Vector2(8, 92)
		held_lbl.size = Vector2(CARD_W - 16 - ((WOUND_MARK_W + 4) if not wounds.is_empty() else 0.0), 18)

	# BATCH LJ §3 — THE CARD's TWO BUTTONS. **◆ Choose** when anything is owed — how many, on its face; it opens the one
	# picks screen (LJ §1) on this hero's rows. **Loadout** on every hero with a spec or awakened — the hero window (LJ §2), on its Abilities tab — and it
	# carries HC §5's tell the Runes button carried since IH §2: a slotted core rune that sits out marks its face (○),
	# turns it amber and puts the sentence on its hover.
	var owed_n := owed_abs + owed_draft + owed_ups + owed_runes
	if owed_n > 0:
		var owed_words := PackedStringArray()
		if owed_draft + owed_abs > 0:
			owed_words.append("%d new %s" % [owed_draft + owed_abs, "ability" if owed_draft + owed_abs == 1 else "abilities"])
		if owed_ups > 0:
			owed_words.append("%d ability %s" % [owed_ups, "upgrade" if owed_ups == 1 else "upgrades"])
		if owed_runes > 0:
			owed_words.append("%d rune%s from the cache" % [owed_runes, "" if owed_runes == 1 else "s"])
		var pick_btn := Button.new()
		# ◆ MEANS A DECISION WAITS (IC §0.4, the designer's): the badges' glyph, on the one door to the decision now.
		pick_btn.text = "◆ Choose — %d waiting" % owed_n
		pick_btn.tooltip_text = "Waiting: %s." % _joined(owed_words, "and")
		pick_btn.position = at + Vector2(8, 114)
		pick_btn.custom_minimum_size = Vector2(CARD_W - 16 - ((LOADOUT_BTN_W + ROW_BTN_GAP) if has_kit else 0.0), 30)
		pick_btn.add_theme_font_size_override("font_size", 12)
		pick_btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
		pick_btn.set_meta("choose_button", idx)
		pick_btn.pressed.connect(Music.click)
		pick_btn.pressed.connect(_open_hero_draft.bind(idx))
		add_child(pick_btn)
	if has_kit:
		_loadout_button(idx, member, at)


# ══ BATCH IH §2 — THE RUNES BUTTON, BESIDE KIT ═══════════════════════════════════════════════
# **RETIRED AT LJ §3: the Loadout button below replaced it and ID §4's Kit. What follows is its record.**
#
# **`Runes n/6`, mirroring `Kit n/m`**: n the runes he wears — his slotted core runes and his worn
# ordinary ones — and 6 the two slot counts the panel heads (CORE and WORN). The panel tells the two
# apart; the button does not have to. It is the way into his rune panel that is always there; the
# ✦ marker on his nameplate stays the glance that says something waits, and each rune slot above
# still opens the same panel. **HC §5's tell rides it now**: a slotted core rune that sits out marks
# the face (○), turns it amber and puts the sentence on its hover — the map's one place a core rune
# that pays nothing is said without opening anything, which the core-rune line was until IH.
# `runes_button` meta: `check_gx` §3 reads every other `_open_rune_panel` button as a rune slot.


# ══ BATCH LJ §3 — THE LOADOUT BUTTON (it replaced IH §2's Runes and ID §4's Kit) ══════════════════════════════
#
# **One door into the hero window (LJ §2)**, at the card's bottom-right on the Choose row. Its hover counts what the two
# buttons counted — the ability slots carried, the core runes and runes worn, the runes held unworn — and **HC §5's
# tell rides it**: a slotted core rune that sits out marks the face (○), turns it amber and puts the sentence on its
# hover, the map's one place a core rune that pays nothing is said without opening anything.
const LOADOUT_BTN_W := 96.0
# The gap between Choose and Loadout: at 4 the two dark faces read as one box on the real screen (IH §2).
const ROW_BTN_GAP := 6.0


func _loadout_button(idx: int, member: Dictionary, at: Vector2) -> Button:
	var held: Array = Runes.held_engines(member)
	var sits: Array = Run.sitting_out_rune_names(member)
	var note := ""
	for er in member.get("engines", []):
		var erd: Dictionary = er
		if bool(erd.get("equipped", false)) and sits.has(String(erd.get("name", ""))):
			note = Run.rune_sits_out_note(String(erd.get("id", "")), held)
			break
	var b := Button.new()
	b.add_theme_font_size_override("font_size", 12)
	b.text = ("○ " if note != "" else "") + "Loadout"
	b.position = at + Vector2(CARD_W - 8 - LOADOUT_BTN_W, 114)
	b.custom_minimum_size = Vector2(LOADOUT_BTN_W, 30)
	b.tooltip_text = "%s carries %d of %d ability slots, wears %d of %d core runes and %d of %d runes, and holds %d unworn.\nClick to see and change them." % [
		Run.nameplate(member), Run.ability_slots_used(member), Run.ability_slot_cap(), Run.engines_worn(member),
		Run.ENGINE_SLOTS, Run.runes_worn(member), Run.rune_slots(), Run.held_count(member)]
	b.add_theme_color_override("font_color", Color(0.78, 0.76, 0.72))
	if note != "":
		b.tooltip_text += "\n\n%s" % note
		b.add_theme_color_override("font_color", Color(0.85, 0.7, 0.45))
	b.set_meta("loadout_button", idx)
	b.pressed.connect(Music.click)
	b.pressed.connect(_open_loadout_panel.bind(idx))
	add_child(b)
	return b


func _bar(at: Vector2, w: float, h: float, frac: float, fill: Color,
		text: String, font_px: int) -> void:
	var back := ColorRect.new()
	back.position = at
	back.size = Vector2(w, h)
	back.color = Color(0.12, 0.11, 0.14)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var bar := ColorRect.new()
	bar.position = at
	bar.size = Vector2(w * clampf(frac, 0.0, 1.0), h)
	bar.color = fill
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	var lbl := Label.new()
	lbl.text = text
	# BATCH IH §6 — THE VALUE's FONT IS NAMED BY THE CALLER, whose bar is as tall as its line (it was
	# `h - 4`: a font-11 line of 16 px in a 15-px bar), and the label is parented before it is sized.
	lbl.add_theme_font_size_override("font_size", font_px)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.93, 0.9))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(lbl)
	lbl.position = at
	lbl.size = Vector2(w, h)


# ---------- the owed-pick overlay: RETIRED AT BATCH ID §1 ----------
#
# **ONE SCREEN WHERE THERE WERE TWO (IC §0.1, the designer's).** From BK to IC the zone boss's
# ability and the mini-boss's upgrade opened on an overlay of their own here — choose one of
# three, *Not yet* — while the draft and the rune cache opened on the hero's own screen (IB §2).
# Two screens doing one job, chosen by which enemy fell, is the rot; **both picks are sections of
# the hero's screen now** (`_open_hero_draft`): the boss's ability an offer in ABILITIES beside
# the draft, the upgrade its own UPGRADES section. Its census was those two picks and nothing
# else (IC premise 4, re-read at ID before the deletion). What it used that stays: the bench step
# (`_open_drop_overlay`), its choice buttons (`_pick_button`) and the two commit doors
# (`_pick_ability`, `_pick_upgrade`), which the screen's one Confirm calls.
# *Since LJ §1 both picks are rows of the one picks screen (`_open_hero_draft`), and its Done calls the two doors.*

# One choice: its name on the button, its full text under it. **Since ID §1 the bench step is
# its one caller** — the pick overlay that drew the boss's and the upgrade's choices with it is
# retired.
#
# BATCH IB §6a — **THE GAME MARKS ITS CHOICE BUTTONS** (`choice`: the handler's name
# and its bound arguments). The press goes through a closure that frees the overlay,
# so the handler is not on the button's own connection and a walker cannot find it
# by binding; HZ's one new button on the old pick overlay stopped four roads that found
# choices by elimination. A walker asks for the buttons this meta marks, never for
# the ones whose words are not "Back".
func _pick_button(box: VBoxContainer, label: String, desc: String,
		tint: Color, action: Callable, overlay: Control) -> void:
	var b := Button.new()
	b.text = label
	b.set_meta("choice", [action.get_method(), action.get_bound_arguments()])
	b.custom_minimum_size = Vector2(600, 32)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", tint)
	b.pressed.connect(Music.click)
	b.pressed.connect(func():
		overlay.queue_free()
		action.call())
	box.add_child(b)
	if desc == "":
		return
	var text := Keywords.rich(12, Color(0.68, 0.65, 0.62))
	Keywords.set_words(text, desc)
	text.custom_minimum_size = Vector2(600, 0)
	box.add_child(text)


# THE BENCH STEP (Batch BO §2, renamed at EG §2). At the cap an offer becomes
# take-one-and-bench-one: the player picks the incoming ability and THEN names
# which one it replaces. Only EARNED abilities are listed — a protected one can
# never appear here, which is what makes the cap unable to break a passive.
#
# **BATCH EG §2 — IT LISTS THE LOADOUT, NOT THE POOL, AND THAT IS THE ONE LINE
# THE SPLIT MOVED HERE.** `earned_ability_names` is the POOL now and it holds
# benched cards, which are not carried and cannot be benched again — listing
# them would put a button on the screen that `unequip_earned_ability` correctly
# refuses and that therefore does nothing. `equipped_ability_names` is a subset
# of the pool by construction (both doors check it), so this is still "only
# earned abilities" and is now also "only ones he is actually carrying".
#
# BATCH BX §2 — ONE STEP, TWO CONSUMERS. `on_drop` is what the party-wide
# draft screen passes: that screen resolves as one confirmation, so it STAGES
# the replacement instead of committing it, and the difference between the two
# consumers is exactly one Callable rather than a second list of what may be
# benched.
#
# **BATCH ID §1 — ONE CONSUMER, THE HERO'S SCREEN, AND TWO OFFERS ON IT.** The boss pick that
# committed here retired with the pick overlay, so every bench STAGES (`on_drop`), and `kind`
# says whose bench it is — `"draft"` or `"ability"`, the boss's. **A card one offer benches is
# not offered to the other** (`exclude`): one Confirm commits both, and a card benched once
# cannot be benched again.
# *Since LJ §1 the screen is the one picks screen and the Confirm its Done; the bench still stages.*
func _open_drop_overlay(idx: int, kind: String, incoming: String,
		on_drop := Callable(), exclude: Array = []) -> void:
	if not on_drop.is_valid():
		return
	var member: Dictionary = Run.party[idx]
	var droppable := Run.equipped_ability_names(member).filter(
		func(n): return not exclude.has(String(n)))
	if droppable.is_empty():
		# Nothing carried to bench and the kit still reads full — the protected
		# core alone cannot exceed the cap, so this is unreachable today. It
		# refuses rather than silently exceeding the cap.
		_toast("%s has nothing that can be benched." % Run.nameplate(member))
		return
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	# ABOVE the party-wide draft screen (z 62), which is what it is opened over
	# when a column is at the cap. Below it the modal would render behind the
	# columns and still take clicks.
	overlay.z_index = 64
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.82)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(448, 216)
	panel.custom_minimum_size = Vector2(640, 300)
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)

	var title := Label.new()
	title.text = "%s replaces which ability?" % incoming
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(0.95, 0.6, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var note := Label.new()
	note.text = "The kit is full at %d slots. Protected abilities cannot be benched,\nand a benched one is KEPT — swap it back from the hero card." % Run.ability_slot_cap()
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.6, 0.58, 0.55))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)

	var spec := String(member.get("spec", ""))
	for name in droppable:
		var ab: Ability = Classes.spec_pool_ability(spec, String(name))
		_pick_button(box, "Bench %s" % String(name),
			Classes.resolve_values(ab.description) if ab != null else "",
			Color(0.9, 0.7, 0.6), on_drop.bind(idx, String(name)), overlay)

	# Over the hero's screen, always (ID §1): Back returns to it, the card still staged.
	var back := Button.new()
	back.text = "Back"
	back.custom_minimum_size = Vector2(200, 30)
	back.pressed.connect(Music.click)
	back.pressed.connect(overlay.queue_free)
	box.add_child(back)


# **BATCH ID §1 — THE ZONE BOSS'S ABILITY, COMMITTED BY THE HERO'S CONFIRM.** It took its
# pick and redrew the map from the pick overlay; the overlay is retired, so this is the door the
# screen's one Confirm calls for the boss's offer, beside `Run.take_draft_ability` for the draft.
# It returns "" when the card is taken, or why it was refused, as that door does. At the cap it
# benches the card the screen staged and refuses without one — it no longer opens the bench step
# itself, because the screen stages the bench before the Confirm can be pressed.
# *Since LJ §1 the screen is the one picks screen and the Confirm its Done.*
func _pick_ability(idx: int, pool_name: String, bench_name := "") -> String:
	var member: Dictionary = Run.party[idx]
	# BATCH FE §2 — RE-ASKED HERE TOO, AND THE OLD GUARD IS WHY.
	# This used to refuse `pool_name in member["bm_abilities"]` and return,
	# which popped nothing and decremented nothing — so a name the hero had
	# taken since the triple was rolled stayed on screen as a button that did
	# NOTHING when pressed (604 of them over 240 driven runs), and where the
	# boss pool was smaller than the number of deferred picks EVERY button was
	# dead and the pick could never be answered at all (the Inquisitor's pool
	# is two: 20 of 20 driven runs stranded the third pick for good).
	# `ability_choice` is idempotent — it writes its repair back — so calling it
	# here re-reads the array the buttons were built from rather than repairing
	# a second time, and a triple that repaired to NOTHING is refused here
	# rather than being taken.
	var live: Array = Run.ability_choice(member)
	if int(member.get("bm_picks_owed", 0)) < 1:
		return "no pick is owed"
	if live.is_empty() or not live.has(pool_name):
		return "that card is not in the offer"
	# BATCH BO §2: THE CAP BINDS THE BOSS PICK TOO. §3 leaves the boss OFFER
	# unchanged — same source, same timing, same SPEC_POOLS draw — but the
	# cap is a rule about a KIT, not about one pool, and a boss pick that could
	# walk past it would not be a cap at all (a Beastmaster's five spec-pool
	# entries alone reach eight).
	#
	# BATCH EG §2: the step it opens BENCHES rather than drops. The named
	# ability stays in the pool and is swappable back from the hero card, and
	# the no-return ledger is not written — `Run.unequip_earned_ability` is the
	# one door, and it refuses a protected name by the same absence
	# `drop_earned_ability` refused it by.
	#
	# BATCH ID §1 — the bench is named on the hero's screen before its Confirm, so at the cap
	# a take with none is refused here, in `take_draft_ability`'s words; below the cap a name
	# handed in is not benched — nothing needs the room.
	if Run.ability_slots_full(member):
		if bench_name == "":
			return "the kit is full — name an ability to bench"
		if not Run.unequip_earned_ability(member, bench_name):
			return "%s cannot be benched" % bench_name
	# Spend the triple this pick came from: the other two are gone, not
	# banked for the next award.
	var queue: Array = member.get("bm_candidates", [])
	if not queue.is_empty():
		queue.pop_front()
		member["bm_candidates"] = queue
	Run.hold_ability(member, pool_name, true)
	member["bm_picks_owed"] = int(member.get("bm_picks_owed", 0)) - 1
	return ""


# ---------- BATCH IB §2: EACH HERO DRAFTS ALONE, ON HIS OWN SCREEN ----------
#
# **SUPERSEDED AT LJ §1, AND KEPT AS ITS RECORD** (the designer's *Build all three*, 11 December): one screen holds
# every hero's owed picks, a row a hero and kind, with no Later, and Done takes what is chosen and leaves the rest owed
# (`_open_hero_draft`'s header). What follows down to the arrival walk is IB's and ID's screen; the doors it names
# are the one screen's still.
#
# **ONE SCREEN A HERO, AND ON IT EVERY CHOICE OF ONE OF THREE HE IS OWED FROM A FIGHT:
# THE ABILITY THE DRAFT OFFERS AND THE RUNE THE CACHE HOLDS.** From BX to IA a draft
# was one party screen of four columns and a rune cache this file's pick overlay; the
# designer asked for each class to draft separately, runes and abilities together. The
# columns were already four picks — each hero his own offer, his own pool, his own
# no-return ledger, his own take at the confirm (`Run.take_draft_ability` per member) —
# so this is a LAYOUT and moves no reward: one hero's column on a screen of his own,
# beside his rune, and a Confirm a hero.
#
# **A SECTION WITH NOTHING OWED IS ABSENT, NOT EMPTY.** The elite pays a draft to every
# living hero and its cache to one of them, so one hero an elite carries both, and the
# others only the draft; a bargain's rune comes alone. **ONE CONFIRM COMMITS THE HERO'S
# WHOLE DECISION** — every section on the screen decided, as BX's screen waited on
# every column — and **LATER LEAVES BOTH OWED**, marked on his card.
#
# THE RULES ALL LIVE IN `run_state.gd` AND THIS SCREEN OWNS NONE OF THEM. The cap, the
# bench, the no-return ledger and the re-asked offers are `Run.take_draft_ability`,
# `Run.decline_draft`, `Run.draft_choice`, `Run.rune_choice` and `Run.hold_rune`,
# exactly as the screens before it used them — a second layout, never a second
# implementation.
#
# ══ BATCH ID §1 — AND EVERY PICK HE IS OWED IS A SECTION OF IT (IC §0.1 and ID §0.5, the
#    designer's) ════════════════════════════════════════════════════════════════════
#
# **THE ZONE BOSS'S ABILITY AND THE MINI-BOSS'S UPGRADE FOLDED IN, AND THE PICK OVERLAY
# RETIRED.** Four sections, each present only while its pick is owed, each answering the head
# of its own queue: **ABILITIES** — the draft's offer and the zone boss's, **two labelled offers
# in one section**, because a draft and a boss's card are one kind of decision (pick a card) and
# two sections would teach the player otherwise; **UPGRADES**, its own, because an upgrade
# changes a card he holds rather than adding one; **RUNES**, unchanged. One Confirm still
# commits the hero's whole decision.
#
# **ONE COLUMN AN OFFER, AND THE ABILITIES SECTION SPANS ITS OFFERS.** BX's column is the
# offer's renderer — the boss's cards draw through it exactly as the draft's do (tag line,
# description, computed block), the reason §0.5 gives for one section given for one renderer
# too — so the widest screen, a hero owed all four, is four columns, 1,220 px of 1,280, and
# each column's text scrolls in its own bounded scroller with Godot's bar, as BX's column always
# did (§1b measured three cards at 358–896 px against the 388-px viewport). **The Confirm and
# Later sit outside every scroller** (IB §2e; GT §1's rule).
#
# **ONE CONFIRM, TWO TAKES, ONE CAP.** The draft's card and the boss's can both be staged, so
# the cap is counted across them in the order the Confirm commits (`_bench_needed`): the draft
# first, then the boss's; and a card one offer benches is not offered to the other. **A section
# with nothing he can take now — a boss's offer every card of which waits on an engine — does
# not hold the Confirm**: it says why and stays owed, as the pick overlay's *Not yet* left it.

# ══ BATCH IB §1 — WHAT A HERO CARRIES OUT OF A FIGHT OPENS ITSELF WHEN THE PARTY ARRIVES ══
#
# **THE DESIGNER'S WORDS: *any applicable draft screens should automatically appear
# after a battle or event ends and the player arrives at the node map.*** BX opened the
# draft so from the start; the zone boss's ability, the mini-boss's upgrade and the
# rune cache waited behind a card's CHOOSE button, which is what read as *difficult to
# determine*. **Every owed pick opens now, one after another, in the order it was earned**
# (`Run.pending_picks`); the pouch's offers and the full holdings were windows after it until LK §2 made them its rows.
# **SINCE LJ §1 THEY OPEN AS ONE SCREEN**, every hero's rows on it; its Done hands the walk each kind it answered that is
# still owed, which opens the screen again, and a Done that hands it none ends the walk.
#
# **THE THREE RULES THE FEATURE OBEYS, EACH A LINE BELOW:**
# - **AN UNMADE PICK, NEVER AN UNEQUIPPED HOLDING.** A rune held and not worn is a
#   standing choice, and HR's ✦ N says so at a glance; were it to open a screen, the
#   screen would open at every arrival for the rest of the run. `Run.pending_picks`
#   reads the four pick counters and nothing else.
# - **DISMISSING LOSES NOTHING, AND IT IS ONCE AN ARRIVAL.** Later leaves every pick on the
#   screen owed, marked on the card, answered from its CHOOSE; and nothing dismissed opens
#   again until the party arrives again — not when it comes back from the hero sheet
#   (`Run.map_reentry`), and not when another screen closes.
#   **Since LJ §1 there is no Later**: Done leaves every undecided row owed, counted on the card's Choose.
# - **IT NEVER COVERS A CHOICE ALREADY MADE.** It runs from `_ready`, after the map has
#   drawn and before any press can land, and every next step waits until no overlay is
#   open (`_modal_open`): a step onto a node changes the scene, and a scene that is gone
#   opens nothing.
var _arrival_queue: Array = []
var _arrival_live := false
# BATCH KD — whether this visit to the map is an arrival (`_ready`), for the framing card's dismissal.
var _arrived_here := false
# The overlays a step of the walk, or what it chains to, can put up; nothing opens over
# one. The framing card and the kit preview (90) and the debug pickers (95) count too.
# BATCH KD — and 66, the relics' hand-out. BATCH LK — 72 and 74 (the pouch's and the full holding's windows) are drawn by
# nothing now, rows of the picks screen; 95 is the restart question's and the settings window's too.
const ARRIVAL_MODALS := [60, 62, 64, 66, 70, 80, 90, 91, 95]


func _begin_arrival() -> void:
	if Run.sim_run:
		return
	# feat/party-picks — the party's picks first, in the order they came, then every hero's.
	_arrival_queue = []
	for p in Run.party_picks:
		_arrival_queue.append({"party": int((p as Dictionary)["serial"]), "hero": -1, "kind": "party"})
	_arrival_queue.append_array(Run.pending_picks())
	_arrival_live = true
	_arrival_next()


func _modal_open() -> bool:
	for c in get_children():
		if c is Control and not c.is_queued_for_deletion() \
				and ARRIVAL_MODALS.has((c as Control).z_index):
			return true
	return false


# The next pick still owed, on the one screen that answers every kind (ID §1: the boss's
# ability and the upgrade opened on the pick overlay until then); when none is left, the
# screen once more for the rows with no room alone (LK §2: the pouch's offers and the full holdings are its rows).
func _arrival_next() -> void:
	if not _arrival_live or _modal_open():
		return
	# BATCH KD — THE HELD RELICS FIRST: they were carried before any pick was earned (the draft's, or an event's on the
	# way here), and every pick after them is a hero's, which a relic's holder may bear on.
	if not Run.relics_owed().is_empty():
		_open_relic_handout()
		return
	_settle_road()   # BATCH LK §2
	while not _arrival_queue.is_empty():
		var t: Dictionary = _arrival_queue.pop_front()
		if t.has("party"):
			if Run.party_pick(int(t["party"])).is_empty():
				continue
			_open_picks_screen()
			return
		var i := int(t["hero"])
		var kind := String(t["kind"])
		if i < 0 or i >= Run.party.size() or Run.pick_owed(Run.party[i], kind) <= 0:
			continue
		_open_hero_draft(i)
		return
	_arrival_live = false
	# BATCH LK §2 — the screen once more for rows with no room alone: a pick left undecided never brings it back.
	if _has_road():
		_open_picks_screen()


# ── THE HERO'S DRAFT SCREEN ──────────────────────────────────────────────────────
#
# What he has staged, by hero: `card`, `drop` and `declined` for the draft's offer in the
# ABILITIES section (BX's three), `bcard` and `bdrop` for the zone boss's offer beside it (ID
# §1: no decline — a zone-boss award always pays), `upgrade` for the UPGRADES section (the
# upgrade's id), `rune_set` and `rune` for the RUNES section (a rune's name, or "" to let an
# empty cache go). Nothing here has touched `Run` — `_confirm_hero_draft` is the only thing
# that does. A redraw keeps it; a close or a confirm clears his.
var _draft_stage: Dictionary = {}
var _draft_overlay: Control = null
var _hero_draft_for := -1


func _stage_of(idx: int) -> Dictionary:
	var st: Dictionary = _draft_stage.get(idx, {})
	for k in ["card", "drop", "rune", "bcard", "bdrop", "upgrade"]:
		if not st.has(k):
			st[k] = ""
	for k in ["declined", "rune_set", "bspent", "uspent"]:
		if not st.has(k):
			st[k] = false
	_draft_stage[idx] = st
	return st


# The DRAFT's offer is DECIDED when the player has either declined it or chosen a card AND,
# where the cap needs it, named what that card replaces. (BATCH EG §1: the cap is a ladder and
# this predicate never named the number — it asks the run; ID §1: `_bench_needed` asks it.)
func _draft_decided(idx: int) -> bool:
	var st := _stage_of(idx)
	if bool(st["declined"]):
		return true
	if String(st["card"]) == "":
		return false
	if _bench_needed(idx, "draft"):
		return String(st["drop"]) != ""
	return true


# The ZONE BOSS's offer is DECIDED when a card is chosen and, where the cap needs it, its
# bench named. It has no decline: a zone-boss award always pays (EA §1).
func _boss_decided(idx: int) -> bool:
	var st := _stage_of(idx)
	if bool(st["bspent"]):
		return true
	if String(st["bcard"]) == "":
		return false
	if _bench_needed(idx, "boss"):
		return String(st["bdrop"]) != ""
	return true


# The UPGRADES section is DECIDED when an upgrade is chosen; it has no decline (the pick overlay
# had none).
func _upgrade_decided(idx: int) -> bool:
	return String(_stage_of(idx)["upgrade"]) != "" or bool(_stage_of(idx)["uspent"])


# The RUNES section is DECIDED when a rune is chosen, or an empty cache is let go.
func _rune_decided(idx: int) -> bool:
	return bool(_stage_of(idx)["rune_set"])


# ══ BATCH ID §1 — ONE CONFIRM, TWO TAKES, ONE CAP ══════════════════════════════════════
#
# **Does the offer `which` ("draft" or "boss") need a bench named before the Confirm?** The two
# ability offers commit in the Confirm's order — the draft, then the boss's — so the free slots
# are counted the way the commits will spend them: the draft's card takes a free slot, and when
# none is free it benches one and the count does not move; the boss's card then finds what is
# left. A bench is asked of an offer only when its card has nowhere else to go, so a card staged
# with a slot free is never benched by accident.
func _bench_needed(idx: int, which: String) -> bool:
	var member: Dictionary = Run.party[idx]
	var st := _stage_of(idx)
	var free: int = Run.ability_slot_cap() - Run.ability_slots_used(member)
	var draft_takes: bool = Run.pick_owed(member, "draft") > 0 \
		and String(st["card"]) != "" and not bool(st["declined"])
	if which == "draft":
		return draft_takes and free <= 0
	if Run.pick_owed(member, "ability") <= 0 or String(st["bcard"]) == "":
		return false
	if draft_takes and free > 0:
		free -= 1
	return free <= 0


# The bench an offer will commit with: its staged one when the cap needs it, else none — a bench
# named for a card that no longer needs the room is not spent.
func _bench_for(idx: int, which: String) -> String:
	if not _bench_needed(idx, which):
		return ""
	return String(_stage_of(idx)["drop" if which == "draft" else "bdrop"])


# ══ BATCH IE §5 — A PICK THAT CANNOT BE ANSWERED AND CANNOT BECOME ANSWERABLE IS SPENT ══════════
#
# **◆ MAY NOT STAND ON A PICK THAT CANNOT BE ANSWERED AND CANNOT BECOME ANSWERABLE** (IE §0.3, the
# designer's). Measured at IE: an offer re-asked to nothing is written back empty, and every later
# re-ask returns the empty list unchanged — `Run.ability_choice` and `Run.upgrade_choice` top up only
# for a candidate they DROP — so neither the zone boss's nor the mini-boss's can refill, whatever
# the hero equips or drafts after. Such a pick is SPENT in FM §3's shape (*Let it go*), as the rune
# cache's is. **A boss's offer HELD BACK is not empty**: its cards are stored and an engine or the
# pet brings them back, so it stays owed and says so.
func _boss_spent(idx: int) -> bool:
	var member: Dictionary = Run.party[idx]
	return Run.pick_owed(member, "ability") > 0 and Run.ability_choice(member).is_empty() \
		and Run.ability_choice_withheld(member).is_empty()


func _upgrade_spent(idx: int) -> bool:
	var member: Dictionary = Run.party[idx]
	return Run.pick_owed(member, "upgrade") > 0 and Run.upgrade_choice(member).is_empty()


# The zone boss's pick, let go: it asks the same doors first (`_boss_spent`), so a spend can never
# eat a pick with a card left in it or one held back. Returns the toast's words.
const BOSS_SPENT_NOTE := "The zone boss's offer holds nothing this hero can take — every card it held is already this hero's, and none is left to draw.\nThe pick is spent rather than held: nothing can arrive to fill it."
const UPGRADE_SPENT_NOTE := "The mini-boss's offer holds nothing this hero can take — every upgrade it held is taken, and none left fits a card this hero holds.\nThe pick is spent rather than held: nothing can arrive to fill it."


func _spend_boss_pick(idx: int) -> String:
	if not _boss_spent(idx):
		return ""
	var member: Dictionary = Run.party[idx]
	var queue: Array = member.get("bm_candidates", [])
	if not queue.is_empty():
		queue.pop_front()
		member["bm_candidates"] = queue
	member["bm_picks_owed"] = int(member.get("bm_picks_owed", 0)) - 1
	return "%s: the zone boss had nothing left to offer. The pick is spent." % Run.nameplate(member)


func _spend_upgrade_pick(idx: int) -> String:
	if not _upgrade_spent(idx):
		return ""
	var member: Dictionary = Run.party[idx]
	var queue: Array = member.get("up_candidates", [])
	if not queue.is_empty():
		queue.pop_front()
		member["up_candidates"] = queue
	member["up_picks_owed"] = int(member.get("up_picks_owed", 0)) - 1
	return "%s: the mini-boss had nothing left to offer. The pick is spent." % Run.nameplate(member)


# **WHAT HE CAN ANSWER NOW.** A section is ANSWERABLE when the Confirm could commit it today: the
# draft always (Decline is always a button), the runes always (an empty cache is let go), the
# boss's offer and the upgrade while their live list holds a choice — **and since IE §5 while it
# holds nothing at all, which is let go** (`_boss_spent`, `_upgrade_spent`). A boss's offer
# whose every card is HELD BACK for an engine or the pet says so on the screen and stays owed;
# it does not hold the Confirm.
func _answerable(idx: int) -> Array:
	var member: Dictionary = Run.party[idx]
	var out: Array = []
	if Run.pick_owed(member, "draft") > 0:
		out.append("draft")
	if Run.pick_owed(member, "ability") > 0 and (not Run.ability_choice(member).is_empty() \
			or _boss_spent(idx)):
		out.append("boss")
	if Run.pick_owed(member, "upgrade") > 0 and (not Run.upgrade_choice(member).is_empty() \
			or _upgrade_spent(idx)):
		out.append("upgrade")
	if Run.pick_owed(member, "rune") > 0:
		out.append("rune")
	return out


# ID's joiner, one place: *A*, *A and B*, *A, B and C* — the title and the owed line both ask it.
static func _joined(items: PackedStringArray, and_word: String) -> String:
	if items.size() <= 1:
		return "" if items.is_empty() else items[0]
	return "%s %s %s" % [", ".join(items.slice(0, items.size() - 1)), and_word, items[items.size() - 1]]


# ══ BATCH LJ §1 — ONE PICKS SCREEN FOR EVERY HERO (the designer's *Build all three*, 11 Dec) ═══════════════
#
# **THE DESIGNER'S WORDS: *ability and rune drafting just feels like burden between fights that takes too long.***
# Until LJ the map opened one hero's screen after another (ID §1's screen, IB §1's walk), each a column per kind of
# full stat blocks in a scrolling frame, and its Confirm waited until EVERY section was decided. **One screen now holds
# every hero's owed picks, one row a hero and kind**: a row's offer is up to three small cards (the name, the tag line, the
# text cut to three lines (two under a tag line), the cost and cooldown), the whole of a card is read in the box at the right when the pointer
# is over it, and one click stages it. **ONE Done commits every decided row of every hero and leaves the rest owed**
# (`_confirm_hero_draft`): nothing has to be decided before anything else can be, and what is left waits on the map,
# answered from the hero card's Choose or the next arrival; in an arrival, a kind answered and still owed opens again at
# once. A screen whose rows outgrow it PAGES by whole heroes (HU §1: a list of cards
# pages, it never scrolls). The staging is ID's and unchanged — `_draft_stage` by hero, nothing touching `Run` until
# the Done — so every refusal, bench and spend reads as it did; only what draws it and what commits it moved.
# **A COMMENT WRITTEN BEFORE LJ** calls this screen *the hero's screen*, a row a *section* and Done *the Confirm*: the
# doors it names are this screen's, unchanged.
const PK_BACK := Color(0.05, 0.045, 0.065, 1.0)
const PK_KINDS := ["draft", "boss", "upgrade", "rune"]
const PK_ROWS_PER_PAGE := 5
const PK_ROWS_Y := 98.0
const PK_ROW_H := 134.0
const PK_LABEL_X := 19.0
const PK_LABEL_W := 211.0
const PK_TILES_X := 240.0
const PK_TILE_W := 257.0
const PK_TILE_H := 126.0
const PK_TILE_GAP := 10.0
const PK_ACT_X := 1039.0
const PK_ACT_W := 134.0
# The detail box's text is 258 px at font 11 — the width and the size the text standard's 44-character line was measured
# in (the draft card's label until LJ §1; `check_cl_width`), so a description read in full here breaks where it was
# written to break.
const PK_DETAIL_TEXT_W := 258.0
const PK_DETAIL_RECT := Rect2(1186, 98, PK_DETAIL_TEXT_W + 24, 662)
const PK_DESC_LINES := 3
const PK_COUNT_WORDS := ["a", "two", "three", "four", "five", "six", "seven", "eight"]
var _picks_page := 0
var _picks_detail_head: Label = null
var _picks_detail_body: RichTextLabel = null


# Every row the screen holds: one a hero and kind he owes, in seat order, the kinds in ID's order. A kind owed whose
# offer is empty is still a row (its note says why, and Let it go where the pick can be spent).
func _picks_rows() -> Array:
	var out: Array = []
	for p in Run.party_picks:   # feat/party-picks — one row a party pick, first
		out.append({"hero": -1, "kind": "party", "serial": int((p as Dictionary)["serial"])})
	for i in Run.party.size():
		var m: Dictionary = Run.party[i]
		for kind in PK_KINDS:
			if Run.pick_owed(m, "ability" if kind == "boss" else String(kind)) > 0:
				out.append({"hero": i, "kind": String(kind)})
	out.append_array(_road_rows())   # BATCH LK §2 — then every row with no room
	return out


# The rows laid on pages of at most PK_ROWS_PER_PAGE, never splitting a hero's rows across two (four kinds at most,
# so a hero always fits one page).
func _picks_pages() -> Array:
	var pages: Array = []
	var cur: Array = []
	var rows := _picks_rows()
	# feat/party-picks — the party's rows first, one at a time: a page breaks between any two of them.
	for r in rows.filter(func(r): return String((r as Dictionary)["kind"]) == "party"):
		if cur.size() >= PK_ROWS_PER_PAGE:
			pages.append(cur)
			cur = []
		cur.append(r)
	for i in Run.party.size():
		var mine: Array = rows.filter(func(r): return int(r["hero"]) == i)
		if mine.is_empty():
			continue
		if not cur.is_empty() and cur.size() + mine.size() > PK_ROWS_PER_PAGE:
			pages.append(cur)
			cur = []
		cur.append_array(mine)
	# BATCH LK §2 — the rows with no room after the heroes', one at a time: a page breaks between any two of them.
	for r in rows.filter(func(r): return (r as Dictionary).has("road")):
		if cur.size() >= PK_ROWS_PER_PAGE:
			pages.append(cur)
			cur = []
		cur.append(r)
	if not cur.is_empty():
		pages.append(cur)
	return pages


# Whether a row's choice is made — the per-kind questions ID asked, one place.
func _row_decided(idx: int, kind: String) -> bool:
	match kind:
		"draft":
			return _draft_decided(idx)
		"boss":
			return _boss_decided(idx)
		"upgrade":
			return _upgrade_decided(idx)
		"rune":
			return _rune_decided(idx)
	return false


# **THE TITLE NAMES WHAT IS ON THE SCREEN** (IC §0.2, the designer's), over every hero now: *THE DRAFT* whenever a draft
# is on it, otherwise the kinds on it joined — HEAD's one-hero rule (gone at LJ), asked of each hero and merged.
func _screen_name_all() -> String:
	var kinds := PackedStringArray()
	for p in Run.party_picks:
		if String((p as Dictionary)["kind"]) == "draft":
			return "THE DRAFT"
	if not Run.party_picks.is_empty():
		kinds.append("THE CACHE")
	for i in Run.party.size():
		var m: Dictionary = Run.party[i]
		if Run.pick_owed(m, "draft") > 0:
			return "THE DRAFT"
		if Run.pick_owed(m, "ability") > 0 and not kinds.has("THE ABILITY"):
			kinds.append("THE ABILITY")
	for i in Run.party.size():
		if Run.pick_owed(Run.party[i], "upgrade") > 0 and not kinds.has("THE UPGRADE"):
			kinds.append("THE UPGRADE")
	for i in Run.party.size():
		if Run.pick_owed(Run.party[i], "rune") > 0 and not kinds.has("THE CACHE"):
			kinds.append("THE CACHE")
	if kinds.is_empty():
		# BATCH LK §2 — a screen of rows with no room alone.
		if not Run.pending_item_offers.is_empty() and Run.pending_rune_drops.is_empty():
			return "THE POUCH IS FULL"
		if _has_road():
			return "NO ROOM"
		return "THE CACHE"
	return _joined(kinds, "AND")


# The owed line over every hero: each kind its count and noun, joined as a sentence joins a list, then the tail.
const OWED_TAIL := "One click picks a card; whatever you leave waits on the map."


func _owed_line_all() -> String:
	var abilities := 0
	var upgrades := 0
	var runes := 0
	for r in _picks_rows():
		match String(r["kind"]):
			"party":
				if String(Run.party_pick(int(r["serial"])).get("kind", "")) == "draft":
					abilities += 1
				else:
					runes += 1
			"draft", "boss":
				abilities += 1
			"upgrade":
				upgrades += 1
			"rune":
				runes += 1
	var items := PackedStringArray()
	if abilities > 0:
		items.append("%s new %s" % [PK_COUNT_WORDS[clampi(abilities, 1, 8) - 1],
			"ability" if abilities == 1 else "abilities"])
	if upgrades > 0:
		items.append("%s ability %s" % ["an" if upgrades == 1 else PK_COUNT_WORDS[clampi(upgrades, 1, 8) - 1],
			"upgrade" if upgrades == 1 else "upgrades"])
	if runes > 0:
		items.append("%s from the cache" % ("a rune" if runes == 1 else "%s runes" % PK_COUNT_WORDS[clampi(runes, 1, 8) - 1]))
	# BATCH LK §2 — and what has no room, with the tail that says where an unchosen one goes.
	var pouch := Run.pending_item_offers.size()
	var room := Run.pending_rune_drops.size()
	var no_room := PackedStringArray()
	if pouch > 0:
		no_room.append("an item" if pouch == 1 else "%s items" % PK_COUNT_WORDS[clampi(pouch, 1, 8) - 1])
	if room > 0:
		no_room.append("a rune" if room == 1 else "%s runes" % PK_COUNT_WORDS[clampi(room, 1, 8) - 1])
	if not no_room.is_empty():
		items.append("%s with no room" % " and ".join(no_room))
	var tail := OWED_TAIL_ROAD if pouch + room > 0 else OWED_TAIL
	var said := _joined(items, "and")
	if said == "":
		return tail
	return "%s. %s" % [said[0].to_upper() + said.substr(1), tail]


# The Done's words: how many of the screen's answerable rows are decided. A row with nothing to take now (an empty
# offer that cannot be spent) is not counted — it can only wait.
func _confirm_text(_idx := -1) -> String:
	var total := 0
	var done := 0
	for r in _picks_rows():
		if (r as Dictionary).has("road"):   # BATCH LK §2 — always answerable; decided once staged
			total += 1
			done += int(_road_stage.has(_road_key(r)))
			continue
		if String(r["kind"]) == "party":   # feat/party-picks — always answerable: Pass is always a button
			total += 1
			done += int(_party_decided(int(r["serial"])))
			continue
		var i := int(r["hero"])
		var kind := String(r["kind"])
		if not _answerable(i).has(kind):
			continue
		total += 1
		if _row_decided(i, kind):
			done += 1
	if total == 0 or done == total:
		return "Done"
	return "Done — %d of %d chosen" % [done, total]


func _open_hero_draft(idx: int) -> void:
	if idx < 0 or idx >= Run.party.size():
		return
	var member: Dictionary = Run.party[idx]
	var owes := false
	for kind in PK_KINDS:
		if Run.pick_owed(member, "ability" if kind == "boss" else String(kind)) > 0:
			owes = true
	if _draft_overlay != null and is_instance_valid(_draft_overlay):
		_draft_overlay.queue_free()
	_draft_overlay = null
	if not owes:
		_hero_draft_for = -1
		return
	_hero_draft_for = idx
	var pages := _picks_pages()
	_picks_page = 0
	for p in pages.size():
		if (pages[p] as Array).any(func(r): return int(r["hero"]) == idx):
			_picks_page = p
			break
	_draw_picks()


func _picks_turn(delta: int) -> void:
	_picks_page += delta
	_draw_picks()


func _draw_picks() -> void:
	var pages := _picks_pages()
	if _draft_overlay != null and is_instance_valid(_draft_overlay):
		_draft_overlay.queue_free()
	_draft_overlay = null
	if pages.is_empty():
		_hero_draft_for = -1
		return
	_picks_page = clampi(_picks_page, 0, pages.size() - 1)
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 62
	overlay.set_meta("hero_draft", _hero_draft_for)
	add_child(overlay)
	_draft_overlay = overlay
	var back := ColorRect.new()
	back.size = Vector2(1536, 864)
	back.color = PK_BACK
	overlay.add_child(back)
	var title := Label.new()
	title.text = _screen_name_all()
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	title.position = Vector2(0, 10)
	title.size = Vector2(1536, 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(title)
	var sub := Label.new()
	sub.text = _owed_line_all()
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.66, 0.63, 0.58))
	sub.position = Vector2(0, 62)
	sub.size = Vector2(1536, 18)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(sub)
	_picks_detail(overlay)
	var page: Array = pages[_picks_page]
	for r in page.size():
		if (page[r] as Dictionary).has("road"):
			_pk_road_row(overlay, page[r], PK_ROWS_Y + r * PK_ROW_H)
		elif String((page[r] as Dictionary)["kind"]) == "party":
			_pk_party_row(overlay, page[r], PK_ROWS_Y + r * PK_ROW_H)
		else:
			_picks_row(overlay, page[r], PK_ROWS_Y + r * PK_ROW_H)
	if pages.size() > 1:
		var prev := Button.new()
		prev.text = "◀"
		prev.position = Vector2(19, 780)
		prev.custom_minimum_size = Vector2(44, 40)
		prev.disabled = _picks_page == 0
		prev.pressed.connect(Music.click)
		prev.pressed.connect(_picks_turn.bind(-1))
		overlay.add_child(prev)
		var marker := Label.new()
		marker.text = "%d of %d" % [_picks_page + 1, pages.size()]
		marker.add_theme_font_size_override("font_size", 14)
		marker.position = Vector2(79, 792)
		marker.size = Vector2(70, 20)
		marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		overlay.add_child(marker)
		var next := Button.new()
		next.text = "▶"
		next.position = Vector2(170, 780)
		next.custom_minimum_size = Vector2(44, 40)
		next.disabled = _picks_page >= pages.size() - 1
		next.pressed.connect(Music.click)
		next.pressed.connect(_picks_turn.bind(1))
		overlay.add_child(next)
	var confirm := Button.new()
	confirm.text = _confirm_text()
	confirm.position = Vector2(618, 780)
	confirm.custom_minimum_size = Vector2(300, 44)
	confirm.add_theme_font_size_override("font_size", 17)
	confirm.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	confirm.set_meta("picks_done", true)
	confirm.pressed.connect(Music.click)
	confirm.pressed.connect(_confirm_hero_draft)
	overlay.add_child(confirm)
	var hint := Label.new()
	hint.text = "Done takes what you chose. A pick left waits on the map; an item or a rune with no room is left on the road." \
		if _has_road() else "Done takes what you chose. Anything left waits on the hero's card."
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.55, 0.53, 0.5))
	hint.position = Vector2(0, 838)
	hint.size = Vector2(1536, 16)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay.add_child(hint)


# The box at the right that reads a card in full: what the pointer is over, or the opening hint.
func _picks_detail(overlay: Control) -> void:
	var panel := Panel.new()
	panel.position = PK_DETAIL_RECT.position
	panel.size = PK_DETAIL_RECT.size
	panel.clip_contents = true
	panel.add_theme_stylebox_override("panel", _pk_box(Color(0.09, 0.08, 0.11), Color(0.26, 0.24, 0.3), 1))
	panel.set_meta("picks_detail", true)
	overlay.add_child(panel)
	# Parented, then sized, then given its words (IH §6's three Godot facts).
	var head := Label.new()
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_theme_font_size_override("font_size", 15)
	head.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	panel.add_child(head)
	head.position = Vector2(12, 10)
	head.custom_minimum_size = Vector2(PK_DETAIL_TEXT_W, 0)
	head.size = Vector2(PK_DETAIL_TEXT_W, 0)
	head.text = "Read a card"
	var body := Keywords.rich(11, Color(0.8, 0.77, 0.7))
	body.position = Vector2(12, 40)
	panel.add_child(body)
	body.custom_minimum_size = Vector2(PK_DETAIL_TEXT_W, 0)
	body.size = Vector2(PK_DETAIL_TEXT_W, 0)
	Keywords.set_words(body, "Point at a card to read all of it here: its full text, its numbers, and anything the offer holds back.")
	_picks_detail_head = head
	_picks_detail_body = body


func _picks_show(head: String, body: String) -> void:
	if _picks_detail_head == null or not is_instance_valid(_picks_detail_head):
		return
	_picks_detail_head.text = head
	Keywords.set_words(_picks_detail_body, body)
	_picks_detail_body.position.y = _picks_detail_head.position.y + _picks_detail_head.get_minimum_size().y + 10


func _pk_box(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(6)
	return sb


# A text cut to `lines` lines of `width` at `size`, by whole words, with an ellipsis where it was cut.
func _pk_clip(font: Font, text: String, width: float, size: int, lines: int) -> String:
	var line_h: float = font.get_height(size)
	var fits := func(t: String) -> bool:
		return font.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, width, size).y <= line_h * lines + 0.5
	var flat := text.replace("\n", " ")
	if fits.call(flat):
		return flat
	var words := flat.split(" ")
	var n := words.size()
	while n > 1:
		n -= 1
		var t := " ".join(words.slice(0, n)) + "…"
		if fits.call(t):
			return t
	return words[0] + "…"


# One card of an offer: a button whose own text is the card's name (the top line), the tag line, the text cut to
# PK_DESC_LINES, and a foot (cost and cooldown, or what holds it back). Its whole reads in the detail box on hover.
# feat/party-picks — A CARD TILE'S TEXT, BUILT ONCE for every row that shows a card (a hero's draft or trophy row and the
# heroes' pick row): its description, its computed block, the cost-and-cooldown foot, and its tag line (`card_tag_line`, which
# check_ek holds to one caller here).
func _pk_card_text(card_name: String, res_name: String) -> Dictionary:
	var ab: Ability = Classes.pool_ability(card_name)
	var block := "" if ab == null else Classes.computed_block(ab, 0, res_name)
	var foot_bits := PackedStringArray()
	for line in block.split("\n"):
		if line.begins_with("Costs") or line.begins_with("Cooldown"):
			foot_bits.append(line)
	return {"desc": "" if ab == null else Classes.resolve_values(ab.description), "block": block,
		"foot": " · ".join(foot_bits), "tag": Classes.card_tag_line(card_name)}


func _pk_tile(parent: Control, at: Vector2, name_text: String, tag: String, desc: String, foot: String,
		chosen: bool, taken: String, on_press: Callable, head: String, detail: String,
		name_color: Color, w := PK_TILE_W, foot_color := Color(0.6, 0.62, 0.56)) -> Button:
	var b := Button.new()
	# The button's own text is the old screen's — the name, ▸ when chosen — clipped and drawn clear: what a reader of the
	# button finds is what it always found, and the name the eye reads is the label below, cut to the card.
	b.text = ("▸ " if chosen else "") + name_text
	b.clip_text = true
	for fc in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color",
			"font_disabled_color"]:
		b.add_theme_color_override(fc, Color(0, 0, 0, 0))
	b.position = at
	b.size = Vector2(w, PK_TILE_H)
	b.custom_minimum_size = Vector2(w, PK_TILE_H)
	var gold := Color(1.0, 0.9, 0.5)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := _pk_box(Color(0.16, 0.14, 0.09) if chosen else Color(0.11, 0.1, 0.13),
			gold if chosen else (Color(0.5, 0.47, 0.56) if state == "hover" else Color(0.27, 0.25, 0.31)),
			2 if chosen else 1)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		# The button's own text is drawn clear, so its margins only have to leave the tile its declared height: a bottom
		# margin that reached the foot added the text's line to it and grew every tile 3 px past PK_TILE_H.
		sb.content_margin_top = 5
		sb.content_margin_bottom = 0
		if state == "focus":
			sb.draw_center = false
		b.add_theme_stylebox_override(state, sb)
	b.disabled = taken != ""
	b.set_meta("pick_tile", name_text)
	b.set_meta("chosen", chosen)
	b.pressed.connect(Music.click)
	b.pressed.connect(on_press)
	b.mouse_entered.connect(_picks_show.bind(head, detail))
	parent.add_child(b)
	var font: Font = b.get_theme_font("font", "Label")
	# The name is a label of its own, cut to the card: a button's own text grows the button past its 214 px.
	var nm := Label.new()
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_font_size_override("font_size", 13)
	nm.add_theme_color_override("font_color", gold if chosen else name_color)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nm)
	nm.text = ("▸ " if chosen else "") + name_text
	nm.position = Vector2(8, 4)
	nm.size = Vector2(w - 16, 19)
	b.set_meta("tile_name", nm)
	var y := 25.0
	# BATCH LT — THE BREAKER MARK (`Classes.is_breaker`), on the tag's row at its right edge, drawn as Break's keyword; the tag
	# is cut to the room it leaves. The hover carries it too, as the block's line (`Classes.computed_block`).
	var mark_w := 0.0
	if Classes.is_breaker(name_text):
		var mk := Keywords.rich(10, null, false)
		b.add_child(mk)
		mark_w = font.get_string_size(Classes.BREAKER_MARK, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + Keywords.slack(Classes.BREAKER_MARK, 10)
		mk.custom_minimum_size = Vector2(mark_w, 0)
		mk.size = Vector2(mark_w, 14)
		mk.position = Vector2(w - 8 - mark_w, y)
		Keywords.set_words(mk, Classes.BREAKER_MARK)
		mk.set_meta("breaker_mark", name_text)
		mark_w += 6.0
	if tag != "":
		var t := Label.new()
		t.text = _pk_clip(font, tag, w - 16 - mark_w, 10, 1)
		t.position = Vector2(8, y)
		t.size = Vector2(w - 16 - mark_w, 14)
		t.add_theme_font_size_override("font_size", 10)
		t.add_theme_color_override("font_color", Color(0.75, 0.62, 0.9) if chosen else Color(0.62, 0.55, 0.72))
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(t)
	if tag != "" or mark_w > 0.0:
		y += 15.0
	var d := Keywords.rich(11, Color(0.82, 0.78, 0.68) if chosen else Color(0.66, 0.64, 0.6))
	b.add_child(d)
	# Parented, then sized, then given its words (IH §6), so its rect is the words' and not a character-wide column's.
	d.custom_minimum_size = Vector2(w - 16, 0)
	d.position = Vector2(8, y)
	d.size = Vector2(w - 16, 0)
	# The cut measures plain words and the keywords draw bold, a little wider: it measures `Keywords.slack` narrower, so a bold
	# word never wraps onto a line the cut did not count.
	Keywords.set_words(d, _pk_clip(font, desc, w - 16 - Keywords.slack(desc, 11), 11, PK_DESC_LINES - (0 if tag == "" and mark_w == 0.0 else 1)))
	var f := Label.new()
	f.text = taken if taken != "" else _pk_clip(font, foot, w - 16, 10, 1)
	f.position = Vector2(8, PK_TILE_H - 19)
	f.size = Vector2(w - 16, 14)
	f.add_theme_font_size_override("font_size", 10)
	f.add_theme_color_override("font_color", Color(0.85, 0.6, 0.45) if taken != "" else foot_color)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(f)
	return b


# A small button in a row's action column (Decline, Let it go, the bench step).
func _pk_action(overlay: Control, at: Vector2, text: String, lit: bool, on_press: Callable, tall := false) -> Button:
	var b := Button.new()
	b.text = text
	b.position = at
	b.custom_minimum_size = Vector2(PK_ACT_W, 40.0 if tall else 28.0)
	b.size = b.custom_minimum_size
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5) if lit else Color(0.75, 0.72, 0.68))
	b.pressed.connect(Music.click)
	b.pressed.connect(on_press)
	overlay.add_child(b)
	return b


# What a row says it came from, in the kind's own noun.
func _pk_kind_words(idx: int, kind: String) -> String:
	match kind:
		"draft":
			return "New ability · %s" % _offer_source(idx, "draft")
		"boss":
			return "New ability · %s" % _offer_source(idx, "boss")
		"upgrade":
			return "Upgrade · from the mini-boss"
	return "Rune · from the cache"


func _picks_row(overlay: Control, row: Dictionary, y: float) -> void:
	var idx := int(row["hero"])
	var kind := String(row["kind"])
	var member: Dictionary = Run.party[idx]
	var box := Panel.new()
	box.position = Vector2(PK_LABEL_X, y)
	box.size = Vector2(PK_LABEL_W, PK_TILE_H)
	box.add_theme_stylebox_override("panel", _pk_box(Color(0.08, 0.075, 0.1), Color(0.22, 0.2, 0.26), 1))
	box.set_meta("pick_row", "%d:%s" % [idx, kind])
	overlay.add_child(box)
	var portrait := TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = Classes.class_icon(String(member["key"]), String(member.get("spec", "")))
	portrait.position = Vector2(6, 6)
	portrait.size = Vector2(28, 28)
	portrait.modulate = Classes.HERO_TINTS[idx % Classes.HERO_TINTS.size()]
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(portrait)
	var nm := Label.new()
	nm.text = Run.nameplate(member)
	nm.position = Vector2(40, 8)
	nm.size = Vector2(PK_LABEL_W - 96, 20)
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_font_size_override("font_size", 14)
	nm.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	box.add_child(nm)
	var kit := Button.new()
	kit.text = "Kit"
	kit.position = Vector2(PK_LABEL_W - 52, 6)
	kit.custom_minimum_size = Vector2(46, 22)
	kit.size = kit.custom_minimum_size
	kit.add_theme_font_size_override("font_size", 11)
	kit.tooltip_text = "Read the %s's abilities and runes. Nothing there changes while you choose." % Run.nameplate(member)
	kit.set_meta("kit_preview", idx)
	kit.pressed.connect(Music.click)
	kit.pressed.connect(_open_kit_preview.bind(idx))
	box.add_child(kit)
	var from := Label.new()
	from.text = _pk_kind_words(idx, kind)
	from.position = Vector2(8, 40)
	from.size = Vector2(PK_LABEL_W - 16, 16)
	from.clip_text = true
	from.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	from.add_theme_font_size_override("font_size", 11)
	from.add_theme_color_override("font_color", Color(0.85, 0.75, 0.5))
	box.add_child(from)
	# An ability row states the slot ledger before the choice rather than letting the bench step discover it (BO §2's
	# rule, the old ABILITIES section's line): one cap, whichever offer fills it, and what taking will cost while the
	# row is undecided — once a pick is staged its state names what it benches.
	var state_y := 60.0
	if kind == "draft" or kind == "boss":
		var used := Run.ability_slots_used(member)
		var free: int = Run.ability_slot_cap() - used
		var owed_rows := int(int(member.get("draft_picks_owed", 0)) > 0) + int(int(member.get("bm_picks_owed", 0)) > 0)
		var cost := ""
		if not _row_decided(idx, kind):
			if free <= 0:
				cost = "  —  taking one means benching one"
			elif owed_rows == 2 and free == 1:
				cost = "  —  taking both means benching one"
		var slots := Label.new()
		box.add_child(slots)
		slots.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		slots.add_theme_font_size_override("font_size", 11)
		slots.position = Vector2(8, 56)
		slots.size = Vector2(PK_LABEL_W - 16, 14)
		slots.add_theme_color_override("font_color",
			Color(0.95, 0.6, 0.45) if (cost != "" or free <= 0) else Color(0.6, 0.58, 0.55))
		slots.text = "Ability slots %d of %d%s" % [used, Run.ability_slot_cap(), cost]
		state_y = 56.0 + (32.0 if cost != "" else 16.0)
	var state := Label.new()
	box.add_child(state)
	state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	state.add_theme_font_size_override("font_size", 11)
	state.position = Vector2(8, state_y)
	state.size = Vector2(PK_LABEL_W - 16, PK_TILE_H - 4 - state_y)
	var notes := PackedStringArray()
	match kind:
		"draft", "boss":
			notes = _pk_ability_row(overlay, idx, kind, y, state)
		"upgrade":
			notes = _pk_upgrade_row(overlay, idx, y, state)
		"rune":
			notes = _pk_rune_row(overlay, idx, y, state)
	state.add_theme_color_override("font_color",
		Color(0.6, 0.85, 0.6) if _row_decided(idx, kind) else Color(0.58, 0.56, 0.53))
	if not notes.is_empty():
		from.tooltip_text = "\n".join(notes)
		from.mouse_filter = Control.MOUSE_FILTER_PASS


# A row's note, in the tile spaces its offer leaves empty from `from_tile` on — the whole row when it offers nothing. A card
# held back always leaves a space, so why it is held back is read on the row's face, not only on a card's hover; a note longer
# than its space ends in an ellipsis, and the whole of it is on its own hover.
func _pk_note(overlay: Control, y: float, text: String, from_tile := 0) -> void:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.tooltip_text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(0.7, 0.66, 0.6))
	overlay.add_child(lbl)
	# Parented, then sized, then given its words (IH §6), so its width holds and the text wraps inside its space.
	lbl.position = Vector2(_pk_tile_x(from_tile) + 6, y + 6)
	lbl.size = Vector2((3 - from_tile) * PK_TILE_W + (2 - from_tile) * PK_TILE_GAP - 16, PK_TILE_H - 12)
	lbl.text = text


func _pk_tile_x(k: int) -> float:
	return PK_TILES_X + k * (PK_TILE_W + PK_TILE_GAP)


# The ABILITIES kinds — the draft's offer (`draft`) and the zone boss's (`boss`) — as ID's `_ability_offer` built
# them: the same offer, the same held-back counts, the same bench step, Decline and Let it go, the same state words.
func _pk_ability_row(overlay: Control, idx: int, which: String, y: float, state: Label) -> PackedStringArray:
	var member: Dictionary = Run.party[idx]
	var st := _stage_of(idx)
	var is_draft := which == "draft"
	var staged := String(st["card" if is_draft else "bcard"])
	var staged_drop := String(st["drop" if is_draft else "bdrop"])
	var declined := is_draft and bool(st["declined"])
	var needs_bench := staged != "" and not declined and _bench_needed(idx, which)
	var other := ""
	if is_draft:
		other = String(st["bcard"]) if Run.pick_owed(member, "ability") > 0 else ""
	elif Run.pick_owed(member, "draft") > 0 and not bool(st["declined"]):
		other = String(st["card"])
	var other_from := _offer_source(idx, "boss" if is_draft else "draft")
	var res_name := String(Classes.hero_config(String(member["key"])).get("resource_name", "Mana"))
	var queue: Array = member.get("draft_candidates" if is_draft else "bm_candidates", [])
	var stored: Array = queue[0] if not queue.is_empty() else []
	var offer: Array = Run.draft_choice(member) if is_draft else Run.ability_choice(member)
	var held_back: Array = Run.draft_choice_withheld(member) if is_draft \
		else Run.ability_choice_withheld(member)
	var slots_now: Array = Run.held_engines(member)
	var hb_owned: Array = held_back.filter(func(n):
		return is_draft and Run.owned_ability_names(member).has(String(n)))
	var hb_eng: Array = held_back.filter(func(n):
		var e := Classes.engine_read(String(n))
		return not hb_owned.has(n) and e != "" and not slots_now.has(e))
	var hb_pet: Array = held_back.filter(func(n):
		return not hb_owned.has(n) and not hb_eng.has(n))
	var notes := PackedStringArray()
	if not hb_eng.is_empty():
		notes.append("The offer holds %d more that wait%s on %s being equipped.%s" % [
			hb_eng.size(), "s" if hb_eng.size() == 1 else "",
			Runes.cards_wait_on(hb_eng),
			"\nEquip it and they return." if not is_draft and offer.is_empty() else ""])
	if not hb_pet.is_empty():
		notes.append("The offer holds %d more that need%s a companion, which the %s dismisses.%s" % [
			hb_pet.size(), "s" if hb_pet.size() == 1 else "",
			Runes.dismisser_name(slots_now),
			"\nUnequip it and they return." if not is_draft and offer.is_empty() else ""])
	if not hb_owned.is_empty():
		notes.append("The offer holds %d this hero already knows." % hb_owned.size())
	if is_draft and offer.is_empty() and not held_back.is_empty():
		notes.append("Nothing in this offer can be taken now. Leaving it keeps the pick owed; declining clears the pick."
			if hb_owned.size() < held_back.size()
			else "Nothing in this offer is new to this hero. Declining clears the pick.")
	var boss_spent := not is_draft and _boss_spent(idx)
	if (is_draft and stored.size() < 3) or boss_spent:
		if boss_spent:
			notes.append(BOSS_SPENT_NOTE)
		else:
			notes.append("Nothing further left to offer this run." if stored.is_empty() \
				else "The pool holds no more to offer this run.")
	var tail := "" if notes.is_empty() else "\n\n" + "\n".join(notes)
	for k in offer.size():
		var card_name := String(offer[k])
		# feat/party-picks — one builder of a card tile's text, shared with the heroes' pick row (`_pk_card_text`).
		var ct := _pk_card_text(card_name, res_name)
		var desc := String(ct["desc"])
		var block := String(ct["block"])
		var tag := String(ct["tag"])
		var taken := ("chosen %s" % other_from) if card_name == other else ""
		_pk_tile(overlay, Vector2(_pk_tile_x(k), y), card_name, tag, desc, String(ct["foot"]),
			card_name == staged and not declined, taken,
			(_stage_draft if is_draft else _stage_boss).bind(idx, card_name),
			card_name, "\n\n".join(PackedStringArray([tag, desc, block].filter(func(s): return s != ""))) + tail,
			Color(0.9, 0.87, 0.8))
	if offer.is_empty():
		_pk_note(overlay, y, "\n".join(notes) if not notes.is_empty() else "Nothing to take now.")
	elif not notes.is_empty() and offer.size() < 3:
		_pk_note(overlay, y, "\n".join(notes), offer.size())
	var ay := y
	if needs_bench:
		var other_bench := _bench_for(idx, "boss" if is_draft else "draft")
		var bb := _pk_action(overlay, Vector2(PK_ACT_X, ay),
			"benches %s  (change)" % staged_drop if staged_drop != "" else "Choose what %s replaces" % staged,
			staged_drop != "", _open_drop_overlay.bind(idx, "draft" if is_draft else "ability",
				staged, _stage_draft_drop if is_draft else _stage_boss_drop,
				[other_bench] if other_bench != "" else []), true)
		if staged_drop == "":
			bb.add_theme_color_override("font_color", Color(0.95, 0.6, 0.45))
		ay += 46
	if boss_spent:
		var let_b := _pk_action(overlay, Vector2(PK_ACT_X, ay),
			("▸ " if bool(st["bspent"]) else "") + "Let it go", bool(st["bspent"]),
			_stage_spend.bind(idx, "bspent"))
		let_b.set_meta("let_go", "boss")
		ay += 34
	if is_draft:
		_pk_action(overlay, Vector2(PK_ACT_X, ay), "▸ Declined" if declined else "Decline", declined,
			_stage_draft_decline.bind(idx))
	if declined:
		state.text = "keeps the kit as it is"
	elif boss_spent:
		state.text = "lets the pick go" if bool(st["bspent"]) else "— undecided —"
	elif not is_draft and offer.is_empty():
		state.text = "nothing to take now — the pick stays owed"
	elif staged == "":
		state.text = "— undecided —"
	elif needs_bench and staged_drop == "":
		state.text = "name what it replaces"
	elif needs_bench:
		state.text = "takes %s, benching %s" % [staged, staged_drop]
	else:
		state.text = "takes %s" % staged
	return notes


# The UPGRADES kind, as ID's `_upgrade_section` built it.
func _pk_upgrade_row(overlay: Control, idx: int, y: float, state: Label) -> PackedStringArray:
	var member: Dictionary = Run.party[idx]
	var st := _stage_of(idx)
	var staged := String(st["upgrade"])
	var offer: Array = Run.upgrade_choice(member)
	var picked: Dictionary = {}
	for k in offer.size():
		var up: Dictionary = offer[k]
		var uid := String(up.get("id", ""))
		if staged == uid:
			picked = up
		var name_text := "%s: %s" % [String(up.get("ability", "")), Run.upgrade_name(uid)]
		var what := Run.upgrade_desc(uid)
		var moves := Run.upgrade_preview(member, up)
		_pk_tile(overlay, Vector2(_pk_tile_x(k), y), name_text, "", what, moves.split("\n")[0] if moves != "" else "",
			staged == uid, "", _stage_upgrade.bind(idx, uid), name_text,
			what + ("\n\n" + moves if moves != "" else ""), Color(0.9, 0.87, 0.8))
	var u_spent := bool(st["uspent"])
	var notes := PackedStringArray()
	if offer.is_empty():
		notes.append(UPGRADE_SPENT_NOTE)
		_pk_note(overlay, y, UPGRADE_SPENT_NOTE)
		var let_u := _pk_action(overlay, Vector2(PK_ACT_X, y), ("▸ " if u_spent else "") + "Let it go", u_spent,
			_stage_spend.bind(idx, "uspent"))
		let_u.set_meta("let_go", "upgrade")
	if offer.is_empty():
		state.text = "lets the pick go" if u_spent else "— undecided —"
	elif picked.is_empty():
		state.text = "— undecided —"
	else:
		state.text = "takes %s: %s" % [String(picked.get("ability", "")), Run.upgrade_name(staged)]
	return notes


# The RUNES kind — the cache's offer — as ID's `_draft_rune_section` built it.
func _pk_rune_row(overlay: Control, idx: int, y: float, state: Label) -> PackedStringArray:
	var member: Dictionary = Run.party[idx]
	var st := _stage_of(idx)
	var rune_set := bool(st["rune_set"])
	var staged := String(st["rune"])
	var triple: Array = Run.rune_choice(member)
	var withheld: Array = Run.rune_choice_withheld(member)
	var wh_held: Array = Run.held_engines(member)
	var wh_pet: Array = withheld.filter(func(c): return Runes.pet_holds_back(
		String((c as Dictionary).get("id", "")), wh_held))
	# BATCH LP §4 — A RUNE THE MECHANIC GATE HOLDS BACK (its engine half passes; nobody here builds what it feeds on) is named
	# apart: the engine's sentence would send the player looking for a core rune it does not need.
	var wh_builds: Array = Run.party_builds()
	var wh_mech: Array = withheld.filter(func(c): return (Runes.offerable(String((c as Dictionary).get("id", "")), wh_held)
		and not Runes.mechanic_ok(String((c as Dictionary).get("id", "")), wh_builds)))
	var wh_engine: Array = withheld.filter(func(c): return not wh_mech.has(c) and not Runes.pet_holds_back(
		String((c as Dictionary).get("id", "")), wh_held))
	var waits_on: String = Runes.waited_on(wh_engine.map(
		func(c): return String((c as Dictionary).get("id", ""))))
	var pet_line := "The cache holds %d more that need%s a companion, which the %s dismisses." % [
		wh_pet.size(), "s" if wh_pet.size() == 1 else "", Runes.dismisser_name(wh_held)]
	var mech_line := "The cache holds %d more that wait%s on someone here equipping a card or core rune that builds %s." % [
		wh_mech.size(), "s" if wh_mech.size() == 1 else "", Runes.mechanics_waited_on(wh_mech.map(
			func(c): return String((c as Dictionary).get("id", ""))))]
	var notes := PackedStringArray()
	if not triple.is_empty():
		if not wh_engine.is_empty():
			notes.append("The cache holds %d more that wait%s on %s being equipped." % [
				wh_engine.size(), "s" if wh_engine.size() == 1 else "", waits_on])
		if not wh_pet.is_empty():
			notes.append(pet_line)
		if not wh_mech.is_empty():
			notes.append(mech_line)
	elif not withheld.is_empty():
		if wh_engine.is_empty() and wh_pet.is_empty():
			notes.append("The cache holds nothing this hero can take while no one here has a card or core rune equipped that builds %s.\nEquip one and the cache's runes return; letting the pick go spends it." % \
				Runes.mechanics_waited_on(wh_mech.map(func(c): return String((c as Dictionary).get("id", "")))))
		elif wh_engine.is_empty():
			notes.append("The cache holds nothing this hero can take while the %s is equipped, which dismisses the companion they need.\nUnequip it and the cache's runes return; letting the pick go spends it." % \
				Runes.dismisser_name(wh_held))
		else:
			notes.append("The cache holds nothing this hero can take while %s is not equipped.\nEquip it and the cache's runes return; letting the pick go spends it." % \
				waits_on)
			if not wh_pet.is_empty():
				notes.append(pet_line)
		if not wh_mech.is_empty() and not (wh_engine.is_empty() and wh_pet.is_empty()):
			notes.append(mech_line)
	else:
		notes.append("The cache holds nothing this hero can take — %s.\nThe pick is spent rather than held: nothing can arrive to fill it." % \
			Runes.empty_offer_reason(member, Run.party_rune_names(), Run.party_builds()))
	var tail := "" if notes.is_empty() else "\n\n" + "\n".join(notes)
	for k in triple.size():
		var rune: Dictionary = triple[k]
		var nm := String(rune["name"])
		var label := nm
		if Runes.is_party_rune(rune):
			label = "%s  (for %s)" % [nm, Run.rune_for_label(rune)]
		var desc := Runes.shown_desc(rune)
		_pk_tile(overlay, Vector2(_pk_tile_x(k), y), label,
			"Core rune" if String(rune.get("engine", "")) != "" else "", desc, "",
			rune_set and staged == nm, "", _stage_draft_rune.bind(idx, nm), label, desc + tail, Runes.RUNE_TINT)
	if triple.is_empty():
		_pk_note(overlay, y, "\n".join(notes))
		_pk_action(overlay, Vector2(PK_ACT_X, y), ("▸ " if rune_set else "") + "Let it go", rune_set,
			_stage_draft_rune.bind(idx, ""))
	elif not notes.is_empty() and triple.size() < 3:
		_pk_note(overlay, y, "\n".join(notes), triple.size())
	if not rune_set:
		state.text = "— undecided —"
	elif staged == "":
		state.text = "lets the cache go"
	else:
		state.text = "takes %s" % staged
	return notes


# ══ feat/party-picks — THE PARTY's PICK: ONE ROW, FOUR CARDS FROM ACROSS THE PARTY's CLASSES ═════════════════════════════
#
# **`draft-and-builds.md` §1–§3, the designer's (20 Dec).** A party pick is one row: four tiles, each naming the hero it is
# for; one click stages it, the same press again unstages it, and **Pass** sends all four back to the pool (nothing is
# refused). A card for a hero at the cap names its bench first, as a hero's draft did. A tile that waits on a core the hero
# does not wear says `Needs: <core> core` on its foot; a core rune says so on its tag line. Staged by the pick's serial
# (`_party_stage`), committed at Done before any hero's row (`_commit_party_picks`), each in the order it came.
const PP_TILE_W := 190.0
var _party_stage: Dictionary = {}


func _pp_stage(serial: int) -> Dictionary:
	var st: Dictionary = _party_stage.get(serial, {})
	if not st.has("k"):
		st["k"] = -1
	if not st.has("bench"):
		st["bench"] = ""
	if not st.has("passed"):
		st["passed"] = false
	_party_stage[serial] = st
	return st


# The staged entry of pick `serial`, or {} when none is staged.
func _pp_entry(serial: int) -> Dictionary:
	var st := _pp_stage(serial)
	var offer: Array = Run.party_pick(serial).get("offer", [])
	var k := int(st["k"])
	return offer[k] if k >= 0 and k < offer.size() else {}


# Whether the staged card needs a bench: its hero's free slots, less one for each card an earlier party pick in this Done
# hands him into a free slot.
func _pp_bench_needed(serial: int) -> bool:
	var e := _pp_entry(serial)
	if e.is_empty() or not e.has("name") or bool(_pp_stage(serial)["passed"]):
		return false
	var i := int(e["hero"])
	var member: Dictionary = Run.party[i]
	var free: int = Run.ability_slot_cap() - Run.ability_slots_used(member)
	for p in Run.party_picks:
		var s2 := int((p as Dictionary)["serial"])
		if s2 == serial:
			break
		var e2 := _pp_entry(s2)
		if not e2.is_empty() and e2.has("name") and int(e2["hero"]) == i and not bool(_pp_stage(s2)["passed"]) \
				and free > 0:
			free -= 1
	return free <= 0


# The cards earlier party picks in this Done bench from hero `i`: never offered to a later bench.
func _pp_benched_before(serial: int, i: int) -> Array:
	var out: Array = []
	for p in Run.party_picks:
		var s2 := int((p as Dictionary)["serial"])
		if s2 == serial:
			break
		var e2 := _pp_entry(s2)
		if not e2.is_empty() and int(e2.get("hero", -1)) == i and String(_pp_stage(s2)["bench"]) != "" \
				and _pp_bench_needed(s2):
			out.append(String(_pp_stage(s2)["bench"]))
	return out


func _party_decided(serial: int) -> bool:
	var st := _pp_stage(serial)
	if bool(st["passed"]):
		return true
	if _pp_entry(serial).is_empty():
		return false
	return not _pp_bench_needed(serial) or String(st["bench"]) != ""


func _stage_party(serial: int, k: int) -> void:
	var st := _pp_stage(serial)
	st["k"] = -1 if int(st["k"]) == k else k
	st["bench"] = ""
	st["passed"] = false
	_draw_picks()


func _stage_party_bench(_idx: int, drop_name: String, serial: int) -> void:
	_pp_stage(serial)["bench"] = drop_name
	_draw_picks()


func _stage_party_pass(serial: int) -> void:
	var st := _pp_stage(serial)
	st["passed"] = not bool(st["passed"])
	st["k"] = -1
	st["bench"] = ""
	_draw_picks()


func _pp_source_words(pick: Dictionary) -> String:
	var src := String(pick.get("source", ""))
	var from: String = {"elite": "from the elite", "boss": "from the zone boss", "event": "from an event",
		"bargain": "from the bargain", "market": "from the market", "fight": "from the fight"}.get(src, "")
	var what := "New ability" if String(pick.get("kind", "")) == "draft" else "Rune · from the cache"
	if what == "New ability":
		return "%s · %s" % [what, from] if from != "" else what
	return "Rune · %s" % from if src != "elite" and from != "" else what


# What an entry is called on its tile and in the toast.
func _pp_entry_name(e: Dictionary) -> String:
	return String(e["name"]) if e.has("name") else String((e.get("rune", {}) as Dictionary).get("name", ""))


func _pk_party_row(overlay: Control, row: Dictionary, y: float) -> void:
	var serial := int(row["serial"])
	var pick := Run.party_pick(serial)
	var st := _pp_stage(serial)
	var box := Panel.new()
	box.position = Vector2(PK_LABEL_X, y)
	box.size = Vector2(PK_LABEL_W, PK_TILE_H)
	box.add_theme_stylebox_override("panel", _pk_box(Color(0.08, 0.075, 0.1), Color(0.22, 0.2, 0.26), 1))
	box.set_meta("pick_row", "pp:%d" % serial)
	overlay.add_child(box)
	var nm := Label.new()
	nm.text = "The heroes"
	nm.position = Vector2(8, 8)
	nm.size = Vector2(PK_LABEL_W - 16, 20)
	nm.add_theme_font_size_override("font_size", 14)
	nm.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	box.add_child(nm)
	var from := Label.new()
	from.text = _pp_source_words(pick)
	from.position = Vector2(8, 32)
	from.size = Vector2(PK_LABEL_W - 16, 16)
	from.clip_text = true
	from.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	from.add_theme_font_size_override("font_size", 11)
	from.add_theme_color_override("font_color", Color(0.85, 0.75, 0.5))
	box.add_child(from)
	var hint := Label.new()
	box.add_child(hint)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.6, 0.58, 0.55))
	hint.position = Vector2(8, 50)
	hint.size = Vector2(PK_LABEL_W - 16, 30)
	hint.text = "Take one, for the hero it names. The rest go back to the pool."
	var state := Label.new()
	box.add_child(state)
	state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	state.add_theme_font_size_override("font_size", 11)
	state.position = Vector2(8, 84)
	state.size = Vector2(PK_LABEL_W - 16, PK_TILE_H - 88)
	var live := Run.party_pick_choice(serial)
	var offer: Array = pick.get("offer", [])
	var shown := 0
	for k in offer.size():
		var e: Dictionary = offer[k]
		if not live.any(func(x): return is_same(x, e)):
			continue
		var i := int(e["hero"])
		var member: Dictionary = Run.party[i]
		var who := Run.nameplate(member)
		var needs := Run.party_pick_waits_label(e)
		var needs_line := ""
		if Run.party_pick_needs(e) != "":
			needs_line = "%s: taken now, it sits out of every fight until the %s core is equipped." % [
				needs, Runes.core_name(Run.party_pick_needs(e))]
		elif needs != "":
			# feat/shared-mechanics (the designer, 23 Dec) — a payoff rune nobody here builds for, offered labelled.
			needs_line = "%s: taken now, it sits out of every fight until a hero seats a card or core that builds %s." % [
				needs, String(Classes.MECHANICS.get(Run.party_pick_waits_on_mechanic(e), ""))]
		var name_text := _pp_entry_name(e)
		var tag := ""
		var desc := ""
		var foot := ""
		var detail := ""
		var tint := Color(0.9, 0.87, 0.8)
		if e.has("name"):
			var ct := _pk_card_text(name_text,
				String(Classes.hero_config(String(member["key"])).get("resource_name", "Mana")))
			desc = String(ct["desc"])
			var block := String(ct["block"])
			var tags := String(ct["tag"])
			tag = "for the %s%s" % [who, (" · " + tags) if tags != "" else ""]
			foot = String(ct["foot"])
			detail = "\n\n".join(PackedStringArray(["For the %s." % who, needs_line, tags, desc, block].filter(
				func(t): return t != "")))
		else:
			var rune: Dictionary = e["rune"]
			desc = Runes.shown_desc(rune)
			var core := String(rune.get("engine", "")) != ""
			tag = "for the %s%s" % [who, " · Core rune" if core else ""]
			tint = Runes.RUNE_TINT
			detail = "\n\n".join(PackedStringArray(["For the %s%s." % [who,
				" — a core rune, slotted when a core slot is free" if core else ""], needs_line, desc].filter(
				func(t): return t != "")))
		if needs != "":
			foot = needs
		var tile := _pk_tile(overlay, Vector2(PK_TILES_X + shown * (PP_TILE_W + PK_TILE_GAP), y), name_text, tag, desc,
			foot, int(st["k"]) == k and not bool(st["passed"]), "", _stage_party.bind(serial, k), name_text, detail,
			tint, PP_TILE_W, Color(0.95, 0.62, 0.42) if needs != "" else Color(0.6, 0.62, 0.56))
		tile.set_meta("pp_entry", k)
		if needs != "":
			tile.set_meta("needs", needs)
		shown += 1
	if shown == 0:
		var note := Label.new()
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_font_size_override("font_size", 11)
		note.add_theme_color_override("font_color", Color(0.7, 0.66, 0.6))
		overlay.add_child(note)
		note.position = Vector2(PK_TILES_X + 6, y + 6)
		note.size = Vector2(4 * PP_TILE_W + 3 * PK_TILE_GAP - 12, PK_TILE_H - 12)
		note.text = "Nothing in this offer can be taken now: every card or rune in it is already the heroes'. Pass clears the pick."
	var ay := y
	var e_st := _pp_entry(serial)
	var needs_bench := _pp_bench_needed(serial)
	var bench := String(st["bench"])
	if needs_bench:
		var i := int(e_st["hero"])
		var bb := _pk_action(overlay, Vector2(PK_ACT_X, ay),
			"benches %s  (change)" % bench if bench != "" else "Choose what %s replaces" % _pp_entry_name(e_st),
			bench != "", _open_drop_overlay.bind(i, "draft", _pp_entry_name(e_st), _stage_party_bench.bind(serial),
				_pp_benched_before(serial, i)), true)
		if bench == "":
			bb.add_theme_color_override("font_color", Color(0.95, 0.6, 0.45))
		ay += 46
	var pass_b := _pk_action(overlay, Vector2(PK_ACT_X, ay), "▸ Passed" if bool(st["passed"]) else "Pass",
		bool(st["passed"]), _stage_party_pass.bind(serial))
	pass_b.set_meta("pp_pass", serial)
	if bool(st["passed"]):
		state.text = "passes: all of it goes back to the pool"
	elif e_st.is_empty():
		state.text = "— undecided —"
	else:
		var who2 := Run.nameplate(Run.party[int(e_st["hero"])])
		if needs_bench and bench == "":
			state.text = "name what it replaces"
		elif needs_bench:
			state.text = "the %s takes %s, benching %s" % [who2, _pp_entry_name(e_st), bench]
		else:
			state.text = "the %s takes %s" % [who2, _pp_entry_name(e_st)]
	state.add_theme_color_override("font_color",
		Color(0.6, 0.85, 0.6) if _party_decided(serial) else Color(0.58, 0.56, 0.53))


# Every decided party pick, in the order they came; an undecided one stays owed. Returns the toast's words.
func _commit_party_picks() -> PackedStringArray:
	var said := PackedStringArray()
	var serials: Array = Run.party_picks.map(func(p): return int((p as Dictionary)["serial"]))
	var benches := {}
	for serial in serials:
		if _party_stage.has(serial) and _party_decided(serial):
			benches[serial] = String(_pp_stage(serial)["bench"]) if _pp_bench_needed(serial) else ""
	for serial in serials:
		if not benches.has(serial):
			continue
		var st := _pp_stage(serial)
		if bool(st["passed"]):
			Run.pass_party_pick(serial)
			said.append("The heroes pass")
			continue
		var took: Dictionary = Run.take_party_pick(serial, int(st["k"]), String(benches[serial]))
		if took.has("refused"):
			said.append("The heroes: %s" % String(took["refused"]))
			continue
		var who := Run.nameplate(Run.party[int(took["hero"])])
		if took.has("name"):
			var b := String(benches[serial])
			said.append("The %s takes %s%s" % [who, String(took["name"]), (", benching %s" % b) if b != "" else ""])
		else:
			var where := ""
			match String(took.get("landed", "")):
				"held":
					where = " — held, not worn"
				"pending":
					where = " — every place he holds is taken: choose on the map"
			said.append("The %s takes %s%s" % [who, String((took["rune"] as Dictionary).get("name", "")), where])
	return said


# ══ BATCH LK §2 — NO ROOM: THE POUCH's OFFER AND THE FULL HOLDING ARE ROWS OF THIS SCREEN ═════════════════════════════
#
# **UNTIL LK they were two more windows after this one**, each opened by the one before and each answering one item or one
# rune before the next could open (CT §3's pouch offer, HK §2's and HR §1's full holding). **Each is a row here now**, after
# the heroes' picks: what has no room in the label box, what it would replace as small tiles (the pouch's stacks, the runes
# a hero holds unworn, or the bag's), one click staging which one goes, and Leave it. **No count moves**: CT §3's and HK
# §2's rules are the rows' — taking one always gives one up, declining is always a button, a room made on the way takes it
# in without asking (`_settle_road`) — and **a row left undecided at Done is left on the road**, which is what Leave it
# does, because a choice that waited on the map would hold an item or a rune past the cap the pouch and the holding set.
# The row says so before Done. Staged by name (`_road_stage`) and committed at Done before any pick, each in the order it
# came (`_commit_road`); a rune pick the Done takes into a full holding makes a new row, and the screen opens again for it.
const PK_ROAD_COLS := 4
const PK_ROAD_TILE_W := 192.0
const PK_ROAD_TILE_H := 48.0
const ROAD_LEFT := "— left on the road unless chosen —"
const OWED_TAIL_ROAD := "One click chooses. A pick you leave waits; what has no room is left on the road."
var _road_stage: Dictionary = {}


# The rows with no room, in the order they came: the pouch's offers, then the runes waiting on a full holding.
func _road_rows() -> Array:
	var out: Array = []
	for k in Run.pending_item_offers.size():
		out.append({"hero": -1, "kind": "pouch", "k": k, "road": true})
	for k in Run.pending_rune_drops.size():
		out.append({"hero": -1, "kind": "room", "k": k, "road": true,
			"holder": Run.pending_holder(Run.pending_rune_drops[k])})
	return out


func _has_road() -> bool:
	return not Run.pending_item_offers.is_empty() or not Run.pending_rune_drops.is_empty()


# A room made on the way here takes the waiting item or rune in without asking (CT §3's rule, and HR §1's per holding):
# an offer to give something up when nothing has to be given up is a question with one answer.
func _settle_road() -> void:
	var said := PackedStringArray()
	var keep: Array = []
	for id in Run.pending_item_offers:
		if Run.needs_slot(String(id)):
			keep.append(id)
		elif Run.add_item(String(id)) > 0:
			said.append("+1 %s" % Run.ITEM_INFO[String(id)][0])
	var moved: bool = keep.size() != Run.pending_item_offers.size()
	Run.pending_item_offers = keep
	if Run.settle_pending_drops() > 0:
		said.append("There is room now: the waiting rune goes in.")
		moved = true
	if moved:
		Run.save_run()
		_draw_screen()
	if not said.is_empty():
		_toast(" · ".join(said))


# The screen opened for whatever it holds — rows with no room alone, or after a Done made one: the first page.
func _open_picks_screen() -> void:
	_settle_road()
	if _picks_rows().is_empty():
		return
	if _draft_overlay != null and is_instance_valid(_draft_overlay) and not _draft_overlay.is_queued_for_deletion():
		_draw_picks()
		return
	_hero_draft_for = 0
	for i in Run.party.size():
		if _picks_rows().any(func(r): return int(r["hero"]) == i):
			_hero_draft_for = i
			break
	_picks_page = 0
	_draw_picks()


func _road_key(row: Dictionary) -> String:
	return "%s:%d" % [String(row["kind"]), int(row["k"])]


# One click stages a choice; a second on the same one takes it back (`_stage_draft_rune`'s way).
func _stage_road(key: String, choice: String) -> void:
	if String(_road_stage.get(key, "")) == choice:
		_road_stage.erase(key)
	else:
		_road_stage[key] = choice
	_draw_picks()


func _pk_road_row(overlay: Control, row: Dictionary, y: float) -> void:
	var key := _road_key(row)
	var staged := String(_road_stage.get(key, ""))
	var k := int(row["k"])
	var box := Panel.new()
	box.position = Vector2(PK_LABEL_X, y)
	box.size = Vector2(PK_LABEL_W, PK_TILE_H)
	box.add_theme_stylebox_override("panel", _pk_box(Color(0.08, 0.075, 0.1), Color(0.4, 0.3, 0.24), 1))
	box.set_meta("pick_row", key)
	overlay.add_child(box)
	var head := Label.new()
	head.position = Vector2(8, 6)
	head.size = Vector2(PK_LABEL_W - 16, 20)
	head.clip_text = true
	head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head.add_theme_font_size_override("font_size", 14)
	head.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	box.add_child(head)
	var count := Label.new()
	count.position = Vector2(8, 28)
	count.size = Vector2(PK_LABEL_W - 16, 16)
	count.add_theme_font_size_override("font_size", 11)
	count.add_theme_color_override("font_color", Color(0.85, 0.75, 0.5))
	box.add_child(count)
	var incoming_lbl := Label.new()
	incoming_lbl.position = Vector2(8, 46)
	incoming_lbl.size = Vector2(PK_LABEL_W - 16, 18)
	incoming_lbl.clip_text = true
	incoming_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	incoming_lbl.add_theme_font_size_override("font_size", 13)
	box.add_child(incoming_lbl)
	var in_name := ""
	var whole := ""
	var choices: Array = []
	if String(row["kind"]) == "pouch":
		var id := String(Run.pending_item_offers[k])
		in_name = String(Run.ITEM_INFO[id][0])
		head.text = "The pouch is full"
		count.text = "%d of %d kinds · new:" % [Run.slots_used(), Run.item_slots()]
		incoming_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
		whole = "%s\n\nThe pouch holds %d kinds and every one is taken. Give a stack up to take it, or leave it on the road." % [
			String(Run.ITEM_INFO[id][1]), Run.item_slots()]
		for held_id in Run.ITEM_IDS.filter(func(i): return Run.items.has(i)):
			var held_name := String(Run.ITEM_INFO[held_id][0])
			choices.append({"name": held_name, "foot": "×%d · give it up" % int(Run.items.get(held_id, 0)),
				"color": Color(0.9, 0.87, 0.8), "head": "Give up %s  (×%d)" % [held_name, int(Run.items.get(held_id, 0))],
				"body": "%s\n\nThe whole stack goes, and the %s takes its slot." % [String(Run.ITEM_INFO[held_id][1]), in_name],
				"stage": "give:" + String(held_id)})
	else:
		var incoming: Dictionary = Run.pending_rune_drops[k]
		var hi := int(row["holder"])
		in_name = String(incoming.get("name", ""))
		var pool: Array = []
		if hi >= 0:
			var holder: Dictionary = Run.party[hi]
			head.text = Run.nameplate(holder)
			count.text = "holds %d of %d unworn · new:" % [Run.held_count(holder), Run.HERO_HOLD_CAP]
			pool = Run.held_rows(holder).map(func(hr): return hr["rune"])
		else:
			head.text = "The bag is full"
			count.text = "%d of %d in the bag · new:" % [Run.rune_bag.size(), Run.BAG_CAP]
			pool = Run.rune_bag.duplicate()
		incoming_lbl.add_theme_color_override("font_color", Color(0.45, 0.9, 0.5))
		whole = "%s  (for %s)\n%s\n\nThere is no room for it: drop one to take it, or leave it on the road." % [
			in_name, ("the %s" % Run.nameplate(Run.party[hi])) if hi >= 0 else Run.rune_for_label(incoming),
			Runes.shown_desc(incoming)]
		for r in pool:
			var rn := String((r as Dictionary).get("name", ""))
			choices.append({"name": rn, "foot": Runes.shown_desc(r), "color": Runes.RUNE_TINT,
				"head": rn, "body": "%s\n%s\n\nDrop it for good, and take %s in its place." % [
					Run.rune_for_label(r).capitalize() if hi < 0 else "Held, not worn",
					Runes.shown_desc(r) + _stray_note(r), in_name],
				"stage": "drop:" + rn})
	incoming_lbl.text = in_name
	box.mouse_entered.connect(_picks_show.bind(in_name, whole))
	var state := Label.new()
	box.add_child(state)
	state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	state.add_theme_font_size_override("font_size", 11)
	state.position = Vector2(8, 68)
	state.size = Vector2(PK_LABEL_W - 16, PK_TILE_H - 72)
	if staged == "":
		state.text = ROAD_LEFT
		state.add_theme_color_override("font_color", Color(0.95, 0.6, 0.45))
	elif staged == "leave":
		state.text = "leaves it on the road"
		state.add_theme_color_override("font_color", Color(0.6, 0.85, 0.6))
	else:
		var gone := staged.get_slice(":", 1) if staged.begins_with("drop:") \
			else String(Run.ITEM_INFO.get(staged.trim_prefix("give:"), [staged])[0])
		state.text = "takes it; %s goes" % gone
		state.add_theme_color_override("font_color", Color(0.6, 0.85, 0.6))
	for c in choices.size():
		var ch: Dictionary = choices[c]
		var at := Vector2(PK_TILES_X + (c % PK_ROAD_COLS) * (PK_ROAD_TILE_W + PK_TILE_GAP),
			y + int(c / PK_ROAD_COLS) * (PK_ROAD_TILE_H + PK_TILE_GAP))
		_pk_road_tile(overlay, at, ch, staged == String(ch["stage"]), _stage_road.bind(key, String(ch["stage"])))
	_pk_action(overlay, Vector2(PK_ACT_X, y), ("▸ " if staged == "leave" else "") + "Leave it", staged == "leave",
		_stage_road.bind(key, "leave"))


# One small tile of a row with no room: the name, and one line under it; the whole reads in the detail box on hover.
# Chosen, it is marked as the one that goes.
func _pk_road_tile(overlay: Control, at: Vector2, ch: Dictionary, chosen: bool, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = String(ch["name"])
	b.clip_text = true
	for fc in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color",
			"font_disabled_color"]:
		b.add_theme_color_override(fc, Color(0, 0, 0, 0))
	b.position = at
	b.size = Vector2(PK_ROAD_TILE_W, PK_ROAD_TILE_H)
	b.custom_minimum_size = b.size
	var gone := Color(0.95, 0.55, 0.4)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := _pk_box(Color(0.17, 0.09, 0.08) if chosen else Color(0.11, 0.1, 0.13),
			gone if chosen else (Color(0.5, 0.47, 0.56) if st == "hover" else Color(0.27, 0.25, 0.31)), 2 if chosen else 1)
		sb.content_margin_top = 4
		sb.content_margin_bottom = 0
		if st == "focus":
			sb.draw_center = false
		b.add_theme_stylebox_override(st, sb)
	b.set_meta("road_tile", String(ch["stage"]))
	b.set_meta("chosen", chosen)
	b.pressed.connect(Music.click)
	b.pressed.connect(on_press)
	b.mouse_entered.connect(_picks_show.bind(String(ch["head"]), String(ch["body"])))
	overlay.add_child(b)
	var font: Font = b.get_theme_font("font", "Label")
	var nm := Label.new()
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_font_size_override("font_size", 12)
	nm.add_theme_color_override("font_color", gone if chosen else Color(ch["color"]))
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nm)
	nm.text = ("✕ " if chosen else "") + String(ch["name"])
	nm.position = Vector2(8, 4)
	nm.size = Vector2(PK_ROAD_TILE_W - 16, 18)
	var f := Keywords.rich(10, Color(0.62, 0.6, 0.56), false)
	b.add_child(f)
	f.position = Vector2(8, 24)
	f.size = Vector2(PK_ROAD_TILE_W - 16, 16)
	Keywords.set_words(f, "goes, for the new one" if chosen else _pk_clip(font, String(ch["foot"]),
		PK_ROAD_TILE_W - 16 - Keywords.slack(String(ch["foot"]), 10), 10, 1))
	return b


# The Done's first work: every row with no room, in the order it came. A staged give-up or drop takes the new one in its
# place; Leave it, an undecided row, or a choice the run refuses leaves it on the road. Returns what it said.
func _commit_road() -> PackedStringArray:
	var said := PackedStringArray()
	var offers: Array = Run.pending_item_offers.duplicate()
	Run.pending_item_offers = []
	for k in offers.size():
		var id := String(offers[k])
		var nm := String(Run.ITEM_INFO[id][0])
		var st := String(_road_stage.get("pouch:%d" % k, ""))
		var give := st.trim_prefix("give:")
		if not Run.needs_slot(id):
			if Run.add_item(id) > 0:
				said.append("+1 %s" % nm)
		elif st.begins_with("give:") and Run.swap_item(give, id):
			said.append("The %s goes. +1 %s" % [String(Run.ITEM_INFO[give][0]), nm])
		else:
			said.append("The %s is left on the road" % nm)
	var drops: Array = Run.pending_rune_drops.duplicate()
	for k in drops.size():
		var incoming: Dictionary = drops[k]
		if Run.pending_rune_drops.is_empty() or not is_same(Run.pending_rune_drops[0], incoming):
			continue
		var in_name := String(incoming.get("name", ""))
		var st := String(_road_stage.get("room:%d" % k, ""))
		var gone := st.trim_prefix("drop:")
		var hi: int = Run.pending_holder(incoming)
		var at := -1
		if st.begins_with("drop:"):
			var pool: Array = Run.rune_bag if hi < 0 else Run.held_rows(Run.party[hi]).map(func(hr): return hr["rune"])
			for i in pool.size():
				if String((pool[i] as Dictionary).get("name", "")) == gone:
					at = i
					break
		if at >= 0 and Run.take_pending_drop(at):
			said.append(("%s is dropped. The %s holds %s now" % [gone, Run.nameplate(Run.party[hi]), in_name]) if hi >= 0
				else "%s is dropped. %s goes into the bag" % [gone, in_name])
		else:
			Run.decline_pending_drop()
			said.append("%s is left on the road" % in_name)
	_road_stage.clear()
	return said


# The screen shut with nothing committed, and the arrival's walk ended — every pick on it stays owed, marked on its
# hero's card, answered from its Choose. No button calls it since LJ §1 took Later away (Done commits what is chosen);
# the gates that leave the screen unanswered do.
func _close_hero_draft() -> void:
	_shut_hero_draft()
	_arrival_queue.clear()
	_arrival_next.call_deferred()


func _shut_hero_draft() -> void:
	if _draft_overlay != null and is_instance_valid(_draft_overlay):
		_draft_overlay.queue_free()
	_draft_overlay = null
	_draft_stage.clear()
	_road_stage.clear()
	_party_stage.clear()
	_hero_draft_for = -1
	_picks_detail_head = null
	_picks_detail_body = null


# **THE DONE: EVERY DECIDED ROW OF EVERY HERO, IN SEAT ORDER; AN UNDECIDED ROW STAYS OWED.** Each hero's rows commit
# through `_commit_hero_picks`, ID's confirm body asked of the decided kinds only, so the draft still commits before
# the zone boss's ability, and that before the upgrade and the rune. **A KIND ANSWERED AND STILL OWED COMES STRAIGHT
# BACK** (two of it earned, or one left from an arrival before): the arrival's walk opens the screen again for it, as
# the walk before LJ opened a hero's screen for each pick he owed; a row left undecided never brings the screen back, a
# commit the run refused brings it back once with that row undecided, and a screen a card's Choose opened outside an
# arrival does not come back (`_arrival_next` waits on `_arrival_live`).
func _confirm_hero_draft() -> void:
	if _hero_draft_for < 0:
		return
	# BATCH LK §2 — the rows with no room first, in the order they came, then the party's picks, then every hero's.
	var said := _commit_road()
	said.append_array(_commit_party_picks())
	var again: Array = []
	for i in Run.party.size():
		var out := _commit_hero_picks(i)
		said.append_array(out["said"])
		for k in out["kinds"]:
			again.append({"hero": i, "kind": "ability" if String(k) == "boss" else String(k)})
	_shut_hero_draft()
	Run.save_run()
	_draw_screen()
	if not said.is_empty():
		_toast(" · ".join(said))
	_arrival_queue = again
	# A rune pick taken into a full holding made a new row with no room: the screen opens again for it, in an arrival or not.
	if _has_road():
		_open_picks_screen.call_deferred()
	else:
		_arrival_next.call_deferred()


func _commit_hero_picks(idx: int) -> Dictionary:
	var out := {"said": PackedStringArray(), "pending": false, "kinds": []}
	if idx < 0 or idx >= Run.party.size() or not _draft_stage.has(idx):
		return out
	var member: Dictionary = Run.party[idx]
	var st := _stage_of(idx)
	var who := Run.nameplate(member)
	var can: Array = _answerable(idx).filter(func(k): return _row_decided(idx, String(k)))
	if can.is_empty():
		return out
	out["kinds"] = can
	var draft_bench := _bench_for(idx, "draft")
	var boss_bench := _bench_for(idx, "boss")
	var said := PackedStringArray()
	if can.has("draft"):
		if bool(st["declined"]):
			Run.decline_draft(member)
			said.append("%s keeps the kit as it is" % who)
		else:
			var card := String(st["card"])
			var refused := Run.take_draft_ability(member, card, draft_bench)
			said.append("%s: %s" % [who, refused] if refused != "" else "%s takes %s" % [who, card])
	if can.has("boss") and bool(st["bspent"]) and _boss_spent(idx):
		said.append(_spend_boss_pick(idx))
	elif can.has("boss"):
		var bcard := String(st["bcard"])
		var refused_b := _pick_ability(idx, bcard, boss_bench)
		if refused_b != "":
			said.append("%s: %s" % [who, refused_b])
		elif boss_bench != "":
			said.append("%s carries %s instead of %s" % [who, bcard, boss_bench])
		else:
			said.append("%s learns %s" % [who, bcard])
	if can.has("upgrade") and bool(st["uspent"]) and _upgrade_spent(idx):
		said.append(_spend_upgrade_pick(idx))
	elif can.has("upgrade"):
		var live: Array = Run.upgrade_choice(member)
		var at := -1
		for i in live.size():
			if String((live[i] as Dictionary).get("id", "")) == String(st["upgrade"]):
				at = i
		var up: Dictionary = live[at] if at >= 0 else {}
		var refused_u := _pick_upgrade(idx, at)
		said.append("%s: %s" % [who, refused_u] if refused_u != "" else "%s: %s is now %s" % [
			who, String(up.get("ability", "")), Run.upgrade_name(String(up.get("id", "")))])
	if can.has("rune"):
		var took: Dictionary = _spend_rune_pick(idx) if String(st["rune"]) == "" \
			else _take_rune_pick(idx, String(st["rune"]))
		out["pending"] = String(took.get("landed", "")) == "pending"
		if String(took.get("text", "")) != "":
			said.append(String(took["text"]))
	out["said"] = said
	return out


# Where the offer `which` came from, in the words its section labels it with (ID §1): the zone
# boss's always the zone boss; a draft the elite's spoils or an event's verb, by the record
# `Run.award_draft_pick` keeps — and, where there is none (a pick from before ID), both doors.
func _offer_source(idx: int, which: String) -> String:
	if which == "boss":
		return "from the zone boss"
	var src := Run.pick_source(Run.party[idx], "draft")
	if src == "elite":
		return "from the elite"
	if src == "event":
		return "from an event"
	return "from an elite or an event"


# Clicking the staged card again UNSTAGES it, so a section can be taken back to
# undecided without declining — declining is a real decision with a real cost (the whole
# offer goes back to the pool, feat/party-picks) and must never be the only way out of a
# misclick. Each stage writes its own section's keys and leaves the other's alone — and a card the
# OTHER ability offer has staged is not staged here (ID §1: its button is drawn and cannot be
# pressed; one Confirm takes a card once).
func _stage_draft(idx: int, card: String) -> void:
	var st := _stage_of(idx)
	if card != "" and card == String(st["bcard"]) and Run.pick_owed(Run.party[idx], "ability") > 0:
		return
	if String(st["card"]) == card and not bool(st["declined"]):
		st["card"] = ""
	else:
		st["card"] = card
	st["drop"] = ""
	st["declined"] = false
	_open_hero_draft(idx)


func _stage_draft_drop(idx: int, drop_name: String) -> void:
	_stage_of(idx)["drop"] = drop_name
	_open_hero_draft(idx)


func _stage_draft_decline(idx: int) -> void:
	var st := _stage_of(idx)
	st["declined"] = not bool(st["declined"])
	st["card"] = ""
	st["drop"] = ""
	_open_hero_draft(idx)


# BATCH ID §1 — the zone boss's offer, staged as the draft's is: the same press again unstages,
# a card the draft's offer has staged is not staged here, and choosing a card clears its bench.
func _stage_boss(idx: int, card: String) -> void:
	var st := _stage_of(idx)
	if card == String(st["card"]) and not bool(st["declined"]) \
			and Run.pick_owed(Run.party[idx], "draft") > 0:
		return
	st["bcard"] = "" if String(st["bcard"]) == card else card
	st["bdrop"] = ""
	_open_hero_draft(idx)


func _stage_boss_drop(idx: int, drop_name: String) -> void:
	_stage_of(idx)["bdrop"] = drop_name
	_open_hero_draft(idx)


# BATCH ID §1 — the mini-boss's upgrade, by its id; the same press again unstages it.
func _stage_upgrade(idx: int, uid: String) -> void:
	var st := _stage_of(idx)
	st["upgrade"] = "" if String(st["upgrade"]) == uid else uid
	_open_hero_draft(idx)


# BATCH IE §5 — an empty boss or upgrade offer let go (`key` "bspent" or "uspent"); the same
# press again unstages it.
func _stage_spend(idx: int, key: String) -> void:
	var st := _stage_of(idx)
	st[key] = not bool(st[key])
	_open_hero_draft(idx)


# A rune by its name, or "" to let an empty cache go; the same press again unstages it.
func _stage_draft_rune(idx: int, rune_name: String) -> void:
	var st := _stage_of(idx)
	if bool(st["rune_set"]) and String(st["rune"]) == rune_name:
		st["rune_set"] = false
		st["rune"] = ""
	else:
		st["rune_set"] = true
		st["rune"] = rune_name
	_open_hero_draft(idx)


# ══ BATCH FM §3 — SPENDING A PICK THAT HAS NOTHING TO SPEND ON ══════════════
#
# The counterpart to `_take_rune_pick`, and it asks the SAME door first for the same
# reason: `rune_choice` is what decides whether this triple has anything left, so a
# spend that did not ask it could eat a live pick. The screen draws the button that
# stages it only when the triple came back empty. Returns what the toast says.
func _spend_rune_pick(idx: int) -> Dictionary:
	var member: Dictionary = Run.party[idx]
	# BATCH IV §1a — the run's door (`Run.spend_rune_pick`), which the sim lets a cache go through too.
	if not Run.spend_rune_pick(member):
		return {}
	return {"landed": "spent", "text": "%s: the cache had nothing left to offer. The pick is spent." % \
		Run.nameplate(member)}


# The rune cache's pick, answered: the rune by its name, out of the list the screen drew
# (`Run.rune_choice`, FD §1 — idempotent, so the door re-reads the same array rather than
# repairing a second time, and a triple that repaired to nothing is refused there).
# Returns where it landed and what the toast says.
#
# **BATCH IV §1a — THE ANSWER IS THE RUN's DOOR NOW (`Run.take_rune_pick`)**, so the sim answers a cache
# through the same lines a player's Confirm does; this function says what happened.
func _take_rune_pick(idx: int, rune_name: String) -> Dictionary:
	var member: Dictionary = Run.party[idx]
	# BATCH GV — THE LIST THE BUTTONS WERE BUILT FROM, NOT THE STORED TRIPLE: a candidate
	# reading an engine he has not equipped SITS OUT of what `rune_choice` returns and
	# stays stored.
	var took: Dictionary = Run.take_rune_pick(member, rune_name)
	if took.is_empty():
		return {}
	var rune: Dictionary = took["rune"]
	# Auto-equip while a slot is free — the pick already happens here; save the extra
	# click. **BATCH HK §2 — ASKED, AND `hold_rune` DECIDES BY KIND**: an ordinary rune
	# takes one of his three slots, a party rune the party slot, each only while one is
	# free; anything else is held unworn — on him (HR §1), or in the bag for a crest rune
	# — and a full holding queues it, a row with no room on the picks screen (LK §2).
	#
	# **BATCH HL §1 — A CORE RUNE IS NOT ASKED FOR.** A slotted engine brings its enabler,
	# so asking here put a card in the kit beside the rune the player chose: one pick, two
	# things. It is held unworn, and its card joins the kit when he slots it on the hero's
	# panel — an act of his own, as HK made every other equip.
	var is_core := String(rune.get("engine", "")) != ""
	# BATCH GK — THE ONE DOOR (`Run.hold_rune`, asked inside `Run.take_rune_pick` since IV §1a).
	var landed := String(took["landed"])
	var text := ""
	if landed == "held" and is_core:
		# THE WORDS HL §1 PROPOSED, RULED AT HN §2 — and since HR §1 the rune waits on the
		# hero, not in the bag, so the place in them is his.
		text = "%s waits with the %s — slot it on the hero's rune panel to use it.%s" % [
			String(rune["name"]), Run.nameplate(member), pet_clause(member, rune)]
	elif landed == "held":
		text = "%s waits with the %s — every slot it fits is filled." % [
			String(rune["name"]), Run.nameplate(member)]
	elif landed == "bag":
		# HO §1's words for a crest rune with the crest filled.
		text = "%s goes into the bag — every slot it fits is filled." % String(rune["name"])
	elif landed == "worn" and Runes.is_party_rune(rune):
		# BATCH HO §1 — A PICK FROM ONE HERO'S CACHE THAT EVERY HERO NOW WEARS IS SAID.
		text = "%s fills the crest — every hero wears it." % String(rune["name"])
	return {"landed": landed, "text": text}


# **BATCH ID §1 — THE MINI-BOSS'S UPGRADE, COMMITTED BY THE HERO'S CONFIRM**: the door the
# screen's UPGRADES section is answered through, as `_pick_ability` is the boss's; "" when it is
# taken, or why it was refused.
func _pick_upgrade(idx: int, choice: int) -> String:
	var member: Dictionary = Run.party[idx]
	# BATCH FE §2 — THE SAME DOOR THE OVERLAY DREW FROM, CALLED AGAIN.
	# This path had NO guard of any kind: it indexed the stored offer and
	# appended it, so a hero could take one upgrade twice — AP's once-per-run
	# rule is enforced only by the ROLL's `has_upgrade` filter, and six of the
	# eight upgrades stamp a field that is not idempotent (Honed 25 -> 38 ->
	# 57, Weighted's pressure x2 -> x4, Quickened -2 -> -4 turns). Two queued
	# triples shared an id in 376 of 400 trials and the same (ability, id) pair
	# in 247 of 400.
	var live: Array = Run.upgrade_choice(member)
	var queue: Array = member.get("up_candidates", [])
	if int(member.get("up_picks_owed", 0)) < 1 or queue.is_empty():
		return "no pick is owed"
	if live.is_empty() or choice < 0 or choice >= live.size():
		return "that upgrade is not in the offer"
	queue.pop_front()
	var offer: Array = live
	member["up_candidates"] = queue
	var up: Dictionary = offer[choice]
	member["upgrades"] = member.get("upgrades", []) + [up.duplicate()]
	member["up_picks_owed"] = int(member.get("up_picks_owed", 0)) - 1
	return ""


# ---------- the rune pouch overlay ----------

# BATCH HR §1 — the Drop on a held row, whose width the row's label gives up.
const HELD_DROP_W := 64


# ══ BATCH LJ §2 — ONE HERO WINDOW, TWO TABS (the designer's *Build all three*, 11 Dec) ═══════════════════════
#
# **THE DESIGNER'S WORDS: *the rune and ability info screens on the character nameplate … just feel clunky and
# awkward.*** Until LJ a hero's kit was three surfaces: the Kit panel (`Kit n/7`, the loadout), the rune panel (the ✦
# mark, each rune slot and `Runes n/6` all opened it) and, from the draft, the read-only kit preview — three layouts,
# three titles (*Berserker*, *Warrior — RUNES*, *Pyromancer 2 — the kit*) for one hero. **One window now, two tabs,
# Abilities and Runes, under the hero's one name (`Run.nameplate`)**: every card and rune is a tile, its text cut to
# what fits and read whole on hover; **a click on a tile is the move** — a worn rune comes off, a held one goes on
# (the swap chooser where its slots are full), a carried card is benched and a benched one carried — and Drop, the
# only move that loses anything, keeps its two presses. `_open_rune_panel` opens it on Runes and `_open_loadout_panel`
# on Abilities, so every door and every action (`_toggle_rune`, `_toggle_engine`, `_drop_held`, `_do_swap`,
# `_toggle_loadout`) is the one it was. **Opened from the picks screen it is READ-ONLY** (`_open_kit_preview`, z 90):
# HZ §1's reason stands — a preview that could equip would lose the staged choice under it — so it draws the same
# tiles with nothing pressable. IB §0.1's sectioned scroller and HZ §1's separate flat list are retired by the
# designer's word; the shop's Peddler still opens `scripts/kit_preview.gd`.
const HW_BACK := Color(0.05, 0.045, 0.065, 1.0)
const HW_X := 48.0
const HW_W := 1440.0
const HW_BODY_Y := 110.0
const HW_GAP := 14.0
const HW_SLOT_H := 120.0
const HW_HELD_COLS := 4
const HW_HELD_H := 110.0
const HW_HELD_PAGE := 8
const HW_AB_COLS := 5
const HW_AB_H := 70.0
var _hero_window: Control = null
var _hw_held_page := 0


func _open_rune_panel(idx: int) -> void:
	if _rune_panel_for == idx:
		return
	_open_hero_window(idx, "runes")


func _open_loadout_panel(idx: int) -> void:
	if _loadout_panel_for == idx:
		return
	_open_hero_window(idx, "abilities")


# From the picks screen: the same window, read-only, above the screen it was opened from.
func _open_kit_preview(idx: int) -> Control:
	return _open_hero_window(idx, "abilities", true)


func _close_hero_window() -> void:
	if _hero_window != null and is_instance_valid(_hero_window):
		_hero_window.queue_free()
	_hero_window = null
	_rune_panel_for = -1
	_loadout_panel_for = -1


func _open_hero_window(idx: int, tab: String, read_only := false) -> Control:
	if idx < 0 or idx >= Run.party.size():
		return null
	if read_only:
		for c in get_children():
			if c is Control and (c as Control).has_meta("hero_window_ro"):
				c.queue_free()
	else:
		_close_hero_window()
		_rune_panel_for = idx if tab == "runes" else -1
		_loadout_panel_for = idx if tab == "abilities" else -1
	var member: Dictionary = Run.party[idx]
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 90 if read_only else 60
	overlay.set_meta("hero_window", idx)
	overlay.set_meta("tab", tab)
	if read_only:
		overlay.set_meta("hero_window_ro", idx)
	else:
		_hero_window = overlay
	add_child(overlay)
	var back := ColorRect.new()
	back.size = Vector2(1536, 864)
	back.color = HW_BACK
	overlay.add_child(back)
	var portrait := TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture = Classes.class_icon(String(member["key"]), String(member.get("spec", "")))
	portrait.position = Vector2(HW_X, 16)
	portrait.size = Vector2(52, 52)
	portrait.modulate = Classes.HERO_TINTS[idx % Classes.HERO_TINTS.size()]
	overlay.add_child(portrait)
	var title := Label.new()
	title.text = Run.nameplate(member)
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	title.position = Vector2(HW_X + 64, 10)
	overlay.add_child(title)
	var sub := Label.new()
	sub.text = "%s · %d / %d health%s" % [Run.nameplate(member), int(member["hp"]),
		int(member["max_hp"]), " · read only while you choose" if read_only else ""]
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.62, 0.6, 0.56))
	sub.position = Vector2(HW_X + 66, 62)
	overlay.add_child(sub)
	var tabs := [["abilities", "Abilities  %d / %d" % [Run.ability_slots_used(member), Run.ability_slot_cap()]],
		["runes", "Runes  %d / %d" % [Run.engines_worn(member) + Run.runes_worn(member),
			Run.ENGINE_SLOTS + Run.rune_slots()]]]
	for t in tabs.size():
		var key := String(tabs[t][0])
		var tb := Button.new()
		tb.text = String(tabs[t][1])
		tb.position = Vector2(840 + t * 221, 24)
		tb.custom_minimum_size = Vector2(211, 40)
		tb.add_theme_font_size_override("font_size", 15)
		var on := key == tab
		tb.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5) if on else Color(0.7, 0.68, 0.65))
		tb.add_theme_stylebox_override("normal", _pk_box(Color(0.16, 0.14, 0.1) if on else Color(0.1, 0.09, 0.12),
			Color(0.95, 0.85, 0.4) if on else Color(0.27, 0.25, 0.31), 2 if on else 1))
		tb.set_meta("hero_tab", key)
		tb.pressed.connect(Music.click)
		if not on:
			tb.pressed.connect(_hw_switch.bind(idx, key, read_only, overlay))
		overlay.add_child(tb)
	var close := Button.new()
	close.text = "Close"
	close.position = Vector2(1306, 24)
	close.custom_minimum_size = Vector2(182, 40)
	close.add_theme_font_size_override("font_size", 15)
	close.set_meta("hero_close", true)
	close.pressed.connect(Music.click)
	if read_only:
		close.pressed.connect(overlay.queue_free)
	else:
		close.pressed.connect(_close_hero_window)
	overlay.add_child(close)
	var rule := ColorRect.new()
	rule.position = Vector2(HW_X, 78)
	rule.size = Vector2(HW_W, 1)
	rule.color = Color(0.3, 0.28, 0.34)
	overlay.add_child(rule)
	if tab == "runes":
		_hw_runes(overlay, idx, read_only)
	else:
		_hw_abilities(overlay, idx, read_only)
	return overlay


func _hw_switch(idx: int, tab: String, read_only: bool, overlay: Control) -> void:
	_hw_held_page = 0
	if read_only:
		overlay.queue_free()
	_open_hero_window(idx, tab, read_only)


func _hw_head(overlay: Control, y: float, text: String, color: Color, note := "") -> void:
	var head := Label.new()
	head.text = text
	head.position = Vector2(HW_X, y)
	head.add_theme_font_size_override("font_size", 14)
	head.add_theme_color_override("font_color", color)
	overlay.add_child(head)
	if note != "":
		var n := Label.new()
		n.text = note
		n.position = Vector2(HW_X + head.get_minimum_size().x + 14, y + 2)
		n.add_theme_font_size_override("font_size", 11)
		n.add_theme_color_override("font_color", Color(0.58, 0.56, 0.53))
		overlay.add_child(n)


# One tile of the window: a button when it can be pressed, a panel when it cannot (read-only, or a card that is
# never benched); its own text the name, then the text cut to `lines`, and the whole on hover.
func _hw_tile(overlay: Control, at: Vector2, size: Vector2, name_text: String, desc: String, lines: int,
		name_color: Color, border: Color, tip: String, on_press: Callable, disabled_why := "") -> Control:
	var pressable := on_press.is_valid()
	var t: Control
	if pressable:
		var b := Button.new()
		# Its own text is the name, clipped and drawn clear (the label below is what the eye reads), so a reader of the
		# button finds the rune or the card by its name.
		b.text = name_text
		b.clip_text = true
		for fc in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color",
				"font_disabled_color"]:
			b.add_theme_color_override(fc, Color(0, 0, 0, 0))
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			var sb := _pk_box(Color(0.11, 0.1, 0.13), border.lightened(0.25) if state == "hover" else border, 1)
			sb.content_margin_left = 8
			sb.content_margin_right = 8
			sb.content_margin_top = 4
			sb.content_margin_bottom = 0
			if state == "focus":
				sb.draw_center = false
			b.add_theme_stylebox_override(state, sb)
		b.disabled = disabled_why != ""
		b.pressed.connect(Music.click)
		b.pressed.connect(on_press)
		t = b
	else:
		var p := Panel.new()
		p.add_theme_stylebox_override("panel", _pk_box(Color(0.1, 0.09, 0.12), border, 1))
		t = p
	# The name is a label of its own, cut to the tile (a button's own text grows the button).
	var nm := Label.new()
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.add_theme_font_size_override("font_size", 13)
	nm.add_theme_color_override("font_color", name_color.darkened(0.35) if disabled_why != "" else name_color)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_child(nm)
	nm.text = name_text
	nm.position = Vector2(8, 4)
	nm.size = Vector2(size.x - 16, 19)
	t.position = at
	t.size = size
	t.custom_minimum_size = size
	t.tooltip_text = tip if disabled_why == "" else "%s\n\n%s" % [tip, disabled_why]
	Keywords.give_tip(t)
	t.mouse_filter = Control.MOUSE_FILTER_STOP if pressable else Control.MOUSE_FILTER_PASS
	t.set_meta("hero_tile", name_text)
	overlay.add_child(t)
	if desc != "" and lines > 0:
		var d := Keywords.rich(11, Color(0.68, 0.66, 0.62))
		t.add_child(d)
		# Parented, then sized, then given its words (IH §6), so its rect is the words' and not a character-wide column's.
		d.custom_minimum_size = Vector2(size.x - 16, 0)
		d.position = Vector2(8, 24)
		d.size = Vector2(size.x - 16, 0)
		Keywords.set_words(d, _pk_clip(t.get_theme_font("font", "Label"), desc, size.x - 16 - Keywords.slack(desc, 11), 11, lines))
	return t


# ── THE RUNES TAB: the core slots, the rune slots, then what he holds unworn ──
func _hw_runes(overlay: Control, idx: int, ro: bool) -> void:
	var member: Dictionary = Run.party[idx]
	var rows: Array = Run.rune_rows(member)
	var erows: Array = Run.engine_rows(member)
	var sitting: Array = Run.sitting_out_rune_names(member)
	var worn_e: int = Run.engines_worn(member)
	var worn_r: int = Run.runes_worn(member)
	var y := HW_BODY_Y
	_hw_head(overlay, y, "CORE RUNES — %d of %d slots" % [worn_e, Run.ENGINE_SLOTS], Color(0.95, 0.75, 0.45),
		"" if ro else "Click a worn rune to take it off.")
	y += 24
	var worn_eidx: Array = []
	for ei in erows.size():
		if bool(erows[ei]["worn"]):
			worn_eidx.append(ei)
	_hw_slot_row(overlay, y, Run.ENGINE_SLOTS, worn_eidx.map(func(ei): return _hw_engine_tile_args(idx, member,
		erows, int(ei), worn_e, sitting, overlay, ro)),
		"No core rune held. Core runes are found in play, alongside the others." if erows.is_empty() else "")
	y += HW_SLOT_H + 14
	_hw_head(overlay, y, "RUNES — %d of %d slots" % [worn_r, Run.rune_slots()], Color(0.45, 0.9, 0.5))
	y += 24
	var worn_ridx: Array = []
	for i in rows.size():
		if bool(rows[i]["worn"]):
			worn_ridx.append(i)
	_hw_slot_row(overlay, y, Run.rune_slots(), worn_ridx.map(func(i): return _hw_rune_tile_args(idx, member,
		rows, int(i), worn_r, sitting, overlay, ro)), "")
	y += HW_SLOT_H + 14
	var held: Array = []
	for ei in erows.size():
		if not bool(erows[ei]["worn"]):
			held.append(_hw_engine_tile_args(idx, member, erows, ei, worn_e, sitting, overlay, ro))
	for i in rows.size():
		if not bool(rows[i]["worn"]):
			held.append(_hw_rune_tile_args(idx, member, rows, i, worn_r, sitting, overlay, ro))
	_hw_head(overlay, y, "HELD, NOT WORN — %d of %d" % [Run.held_count(member), Run.HERO_HOLD_CAP],
		Color(0.85, 0.6, 1.0), "" if ro else "Click one to wear it. A rune taken off stays with the hero; Drop lets one go for good.")
	y += 24
	if held.is_empty():
		var none := Label.new()
		none.text = "Nothing held. A rune drops after every normal fight, and the Peddler sells them."
		none.position = Vector2(HW_X, y + 6)
		none.add_theme_font_size_override("font_size", 12)
		none.add_theme_color_override("font_color", Color(0.6, 0.57, 0.55))
		overlay.add_child(none)
		return
	var pages: int = int(ceil(float(held.size()) / HW_HELD_PAGE))
	_hw_held_page = clampi(_hw_held_page, 0, pages - 1)
	var w: float = (HW_W - (HW_HELD_COLS - 1) * HW_GAP) / HW_HELD_COLS
	var first: int = _hw_held_page * HW_HELD_PAGE
	for k in range(first, mini(first + HW_HELD_PAGE, held.size())):
		var at := Vector2(HW_X + ((k - first) % HW_HELD_COLS) * (w + HW_GAP),
			y + int((k - first) / HW_HELD_COLS) * (HW_HELD_H + 10))
		_hw_rune_tile(overlay, at, Vector2(w, HW_HELD_H), held[k], 3)
	if pages > 1:
		var py := y + 2 * (HW_HELD_H + 10) + 2
		var prev := Button.new()
		prev.text = "◀"
		prev.position = Vector2(HW_X, py)
		prev.custom_minimum_size = Vector2(40, 30)
		prev.disabled = _hw_held_page == 0
		prev.pressed.connect(_hw_held_turn.bind(idx, -1, ro, overlay))
		overlay.add_child(prev)
		var mk := Label.new()
		mk.text = "%d of %d" % [_hw_held_page + 1, pages]
		mk.position = Vector2(HW_X + 48, py + 6)
		overlay.add_child(mk)
		var next := Button.new()
		next.text = "▶"
		next.position = Vector2(HW_X + 110, py)
		next.custom_minimum_size = Vector2(40, 30)
		next.disabled = _hw_held_page >= pages - 1
		next.pressed.connect(_hw_held_turn.bind(idx, 1, ro, overlay))
		overlay.add_child(next)


func _hw_held_turn(idx: int, delta: int, ro: bool, overlay: Control) -> void:
	_hw_held_page += delta
	if ro:
		overlay.queue_free()
	else:
		_close_hero_window()
	_open_hero_window(idx, "runes", ro)


# A slot row: `n` slots across, the worn tiles first, an empty slot after them.
func _hw_slot_row(overlay: Control, y: float, n: int, worn: Array, none_note: String) -> void:
	var w: float = (HW_W - (n - 1) * HW_GAP) / maxi(n, 1)
	for s in n:
		var at := Vector2(HW_X + s * (w + HW_GAP), y)
		if s < worn.size():
			_hw_rune_tile(overlay, at, Vector2(w, HW_SLOT_H), worn[s], 4)
			continue
		var empty := Panel.new()
		empty.position = at
		empty.size = Vector2(w, HW_SLOT_H)
		var sb := _pk_box(Color(0.07, 0.065, 0.085), Color(0.22, 0.21, 0.25), 1)
		empty.add_theme_stylebox_override("panel", sb)
		empty.set_meta("hero_slot_empty", true)
		overlay.add_child(empty)
		# Parented, then wrapped and sized, then given its words (IH §6): sized first, a long note kept its one-line width
		# and ran past the slot.
		var lbl := Label.new()
		empty.add_child(lbl)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color(0.5, 0.48, 0.52))
		lbl.position = Vector2(10, 0)
		lbl.size = Vector2(w - 20, HW_SLOT_H)
		lbl.text = none_note if none_note != "" and s == 0 else "— empty —"


# What a rune's tile says and does — built apart from where it is laid, so a worn rune and a held one share it.
func _hw_engine_tile_args(idx: int, member: Dictionary, erows: Array, ei: int, worn_e: int, sitting: Array,
		overlay: Control, ro: bool) -> Dictionary:
	var row: Dictionary = erows[ei]
	var er: Dictionary = row["rune"]
	var on: bool = bool(row["worn"])
	var a := {"name": String(er["name"]), "desc": Runes.shown_desc(er), "color": Color(0.95, 0.75, 0.45) if on
		else Color(0.78, 0.7, 0.6), "border": Color(0.5, 0.4, 0.25) if on else Color(0.3, 0.28, 0.32),
		"press": Callable(), "why": "", "drop": Callable(), "drop_name": "", "armed": false}
	# One that sits out says so in place of its rule, in amber, and on its hover (GX's sentence) — the row's own words, as
	# the rune panel's row said them; the sits-out glyph stays on the way in (the map card's slot and Loadout), never on the thing itself.
	var sits_note := ""
	if on and sitting.has(String(er["name"])):
		sits_note = Run.rune_sits_out_note(String(er.get("id", "")), Run.held_engines(member))
		a["desc"] = sits_note.replace("\n", " ")
		a["color"] = Color(0.85, 0.7, 0.45)
	a["tip"] = "%s\n%s" % [String(er["name"]), Runes.shown_desc(er)] + ("\n\n%s" % sits_note if sits_note != "" else "")
	if ro:
		return a
	if not on and worn_e >= Run.ENGINE_SLOTS:
		a["press"] = _open_swap_chooser.bind(idx, "engines", ei, overlay)
		a["tip"] += "\n\nEvery core slot is filled. Click to swap it for one slotted."
	else:
		a["press"] = _toggle_engine.bind(idx, ei, overlay)
		a["why"] = Run.engine_toggle_refusal(member, ei)
		a["tip"] += "\n\nClick to take it off." if on else "\n\nClick to wear it."
	if not on:
		a["drop"] = _drop_held.bind(idx, "engines", int(row["at"]), overlay)
		a["drop_name"] = String(er["name"])
	return a


func _hw_rune_tile_args(idx: int, member: Dictionary, rows: Array, i: int, worn_r: int, sitting: Array,
		overlay: Control, ro: bool) -> Dictionary:
	var row: Dictionary = rows[i]
	var rune: Dictionary = row["rune"]
	var on: bool = bool(row["worn"])
	var a := {"name": String(rune["name"]), "desc": Runes.shown_desc(rune),
		"color": Color(0.45, 0.9, 0.5) if on else Runes.RUNE_TINT,
		"border": Color(0.25, 0.45, 0.3) if on else Color(0.3, 0.28, 0.32),
		"press": Callable(), "why": "", "drop": Callable(), "drop_name": "", "armed": false}
	var sits_note := ""
	if on and sitting.has(String(rune["name"])):
		sits_note = Run.rune_sits_out_note(String(rune.get("id", "")), Run.held_engines(member),
			Run.worn_rune_ids(member), member)
		a["desc"] = sits_note.replace("\n", " ")
		a["color"] = Color(0.85, 0.7, 0.45)
	a["tip"] = "%s\n%s" % [String(rune["name"]), Runes.shown_desc(rune)] + ("\n\n%s" % sits_note if sits_note != "" else "")
	if ro:
		return a
	if not on and worn_r >= Run.rune_slots():
		a["press"] = _open_swap_chooser.bind(idx, "runes", i, overlay)
		a["tip"] += "\n\nEvery rune slot is filled. Click to swap it for one worn."
	else:
		a["press"] = _toggle_rune.bind(idx, i, overlay)
		a["why"] = Run.rune_toggle_refusal(member, i)
		a["tip"] += "\n\nClick to take it off." if on else "\n\nClick to wear it."
	if not on:
		a["drop"] = _drop_held.bind(idx, "runes", int(row["at"]), overlay)
		a["drop_name"] = String(rune["name"])
	return a


func _hw_rune_tile(overlay: Control, at: Vector2, size: Vector2, a: Dictionary, lines: int) -> void:
	var drop: Callable = a["drop"]
	# A tile that carries Drop at its foot keeps its words a line clear of it; the whole reads on the hover.
	var t := _hw_tile(overlay, at, size, String(a["name"]), String(a["desc"]), lines - 1 if drop.is_valid() else lines,
		a["color"], a["border"], String(a["tip"]), a["press"], String(a["why"]))
	if not drop.is_valid():
		return
	var nm := String(a["drop_name"])
	var armed: bool = _held_drop_armed == nm or bool(a.get("armed", false))
	var db := Button.new()
	db.text = "Sure?" if armed else "Drop"
	db.position = Vector2(size.x - HELD_DROP_W - 6, size.y - 26)
	db.custom_minimum_size = Vector2(HELD_DROP_W, 22)
	db.add_theme_font_size_override("font_size", 11)
	db.add_theme_color_override("font_color", Color(0.95, 0.75, 0.4) if armed else Color(0.78, 0.55, 0.5))
	db.tooltip_text = "Drop %s for good.\n%s" % [nm, "Press again to confirm." if armed else "Press twice to drop it."]
	db.set_meta("held_drop", nm)
	db.pressed.connect(Music.click)
	db.pressed.connect(drop)
	t.add_child(db)


# ── THE ABILITIES TAB: what is always carried, what is carried, what is benched ──
func _hw_abilities(overlay: Control, idx: int, ro: bool) -> void:
	var member: Dictionary = Run.party[idx]
	var earned: Array = Run.earned_ability_names(member)
	var carried: Array = Run.equipped_ability_names(member)
	var sitting: Array = Run.sitting_out_names(member)
	var live: Dictionary = Run.hero_live_config(member)
	var enabler_names: Array = []
	for pid in Runes.held_engines(member):
		enabler_names.append_array(Classes.engine_enablers(String(pid)))
	var kit_core: Array = []
	var kit_enablers: Array = []
	var traded_openers: Array = Run.TradeIn.given(member).filter(func(n): return enabler_names.has(String(n)))  # BATCH MA
	for pname in Run.opening_kit_names(member):
		if enabler_names.has(String(pname)):
			kit_enablers.append(String(pname))
		else:
			kit_core.append(String(pname))
	var on_names: Array = earned.filter(func(n): return carried.has(n))
	var off_names: Array = earned.filter(func(n): return not carried.has(n))
	var y := HW_BODY_Y
	var note := Label.new()
	note.text = "%d of %d ability slots carried. Benching is free, and a benched card is kept for the rest of the run; the starting kit is always carried. Slots grow on every zone boss." % [
		Run.ability_slots_used(member), Run.ability_slot_cap()]
	note.position = Vector2(HW_X, y)
	note.size = Vector2(HW_W, 18)
	note.add_theme_font_size_override("font_size", 12)
	note.add_theme_color_override("font_color", Color(0.62, 0.6, 0.56))
	overlay.add_child(note)
	y += 20
	var census: Dictionary = Classes.tag_census(Run.loadout_ability_names(member))
	var held: Array = []
	for tag in Classes.TAG_ORDER:
		held.append("%s %d" % [String(tag), int(census[String(tag)])])
	var tag_line := Label.new()
	tag_line.text = "CARRIED BY TAG   %s        breadth %d of %d" % [
		"   ".join(held), Classes.tag_breadth(Run.loadout_ability_names(member)), Classes.TAG_ORDER.size()]
	tag_line.position = Vector2(HW_X, y)
	tag_line.add_theme_font_size_override("font_size", 11)
	tag_line.add_theme_color_override("font_color", Color(0.72, 0.68, 0.85))
	overlay.add_child(tag_line)
	y += 26
	y = _hw_ab_section(overlay, idx, member, y, "STARTING KIT — always carried", Color(0.55, 0.62, 0.85),
		kit_core, "kit", sitting, live, ro, "No card in the starting kit.", overlay)
	y = _hw_ab_section(overlay, idx, member, y, "FROM CORE RUNES — carried while the rune is worn", Color(0.55, 0.62, 0.85),
		kit_enablers, "kit", sitting, live, ro, "None: no slotted core rune brings a card." if traded_openers.is_empty() \
			else "None: %s was traded in." % " and ".join(PackedStringArray(traded_openers)), overlay)
	y = _hw_ab_section(overlay, idx, member, y, "CARRIED — %d%s" % [on_names.size(), "" if ro else "   (click to bench)"],
		Color(0.45, 0.9, 0.5), on_names, "on", sitting, live, ro,
		"Nothing earned yet. A card is drafted after an elite or at an event,\nand a zone boss pays a pick of up to three."
			if earned.is_empty() else "Nothing carried. A benched card is carried again from below.", overlay)
	_hw_ab_section(overlay, idx, member, y, "BENCHED — %d, kept for the run%s" % [off_names.size(),
		"" if ro else "   (click to carry)"], Color(0.62, 0.6, 0.57), off_names, "off", sitting, live, ro,
		"Nothing benched.", overlay)


func _hw_ab_section(overlay: Control, idx: int, member: Dictionary, y: float, head: String, color: Color,
		names: Array, kind: String, sitting: Array, live: Dictionary, ro: bool, none: String, parent: Control) -> float:
	_hw_head(overlay, y, head, color)
	y += 22
	if names.is_empty():
		var n := Label.new()
		n.text = none
		n.position = Vector2(HW_X, y)
		n.add_theme_font_size_override("font_size", 12)
		n.add_theme_color_override("font_color", Color(0.6, 0.57, 0.55))
		overlay.add_child(n)
		return y + n.get_minimum_size().y + 12
	var w: float = (HW_W - (HW_AB_COLS - 1) * HW_GAP) / HW_AB_COLS
	for k in names.size():
		var aname := String(names[k])
		var at := Vector2(HW_X + (k % HW_AB_COLS) * (w + HW_GAP), y + int(k / HW_AB_COLS) * (HW_AB_H + 8))
		var ab: Ability = Classes.pool_ability(aname)
		var desc := "" if ab == null else Classes.resolve_values(ab.description)
		var color_n := Color(0.72, 0.78, 0.9)
		var tip := Run.ability_hover(member, aname, live)
		if kind == "on":
			color_n = Color(0.45, 0.9, 0.5)
		elif kind == "off":
			color_n = Color(0.66, 0.64, 0.6)
		var label := _upgraded_mark(member, aname, live) + aname
		if kind == "on" and sitting.has(aname):
			desc = Run.sits_out_note(aname, Run.held_engines(member)).replace("\n", " ")
			color_n = Color(0.85, 0.7, 0.45)
		var press := Callable()
		var why := ""
		if not ro and kind != "kit":
			press = _toggle_loadout.bind(idx, aname, parent)
			if kind == "off" and Run.ability_slots_full(member):
				why = "Every slot is carried. Bench one first."
			tip += "\n\nClick to bench it." if kind == "on" else "\n\nClick to carry it."
		_hw_tile(overlay, at, Vector2(w, HW_AB_H), label, desc, 2, color_n, Color(0.27, 0.25, 0.31), tip, press, why)
	var rows_n: int = int(ceil(float(names.size()) / HW_AB_COLS))
	return y + rows_n * (HW_AB_H + 8) + 8


# BATCH GK — drop or swap one engine rune. The rule is `Run.toggle_engine`'s; a
# refusal (every core slot full, or — since HB — the pet with no slot to come back
# to, or — since HK — a full holding to unequip into) is the disabled button, never a
# silent no-op here.
func _toggle_engine(idx: int, engine_idx: int, overlay: Control) -> void:
	if not Run.toggle_engine(Run.party[idx], engine_idx):
		return
	Run.save_run()
	overlay.queue_free()
	_rune_panel_for = -1
	_draw_screen()
	_open_rune_panel(idx)


# BATCH HK §2 — equip from the bag, and unequip back into it, through `Run`'s one
# door; a refusal is the disabled button above.
func _toggle_rune(idx: int, rune_idx: int, overlay: Control) -> void:
	if not Run.toggle_rune(Run.party[idx], rune_idx):
		return
	Run.save_run()
	overlay.queue_free()
	_rune_panel_for = -1
	_draw_screen()
	_open_rune_panel(idx)


func _drop_held(idx: int, key: String, at: int, overlay: Control) -> void:
	var member: Dictionary = Run.party[idx]
	var hi := -1
	var rows: Array = Run.held_rows(member)
	for i in rows.size():
		if String(rows[i]["key"]) == key and int(rows[i]["at"]) == at:
			hi = i
	if hi < 0:
		_held_drop_armed = ""
		return
	var nm := String((rows[hi]["rune"] as Dictionary).get("name", ""))
	overlay.queue_free()
	_rune_panel_for = -1
	if _held_drop_armed != nm:
		_held_drop_armed = nm
		_open_rune_panel(idx)
		return
	_held_drop_armed = ""
	Run.drop_held_rune(member, hi)
	# A rune waiting on his full holding may fit now.
	Run.settle_pending_drops()
	Run.save_run()
	_draw_screen()
	_toast("%s is dropped. The %s holds %d unworn." % [nm, Run.nameplate(member),
		Run.held_count(member)])
	_open_rune_panel(idx)


# ══ BATCH HK §2 — THE SWAP CHOOSER ═══════════════════════════════════════════
#
# **WITH EVERY SLOT FULL, A BAG RUNE GOES ON IN PLACE OF A WORN ONE**, and this is
# where the player says which. It is also the only way to change what a hero wears
# while the bag is full: a swap moves one rune each way, so the bag's count does
# not move. `kind` is "runes", "engines" or "party"; `bag_row` indexes the rows the
# panel drew. An engine swap asks `Run.swap_engine_refusal` per choice — taking the
# pet's dismisser out owes the pet a slot (HB §4) — and a refused choice is a
# disabled button with the sentence on it. Cancel sits below the list.
func _open_swap_chooser(idx: int, kind: String, bag_row: int, parent: Control) -> void:
	var member: Dictionary = Run.party[idx] if idx >= 0 else {}
	var rows: Array = Run.party_rune_rows() if kind == "party" \
		else (Run.engine_rows(member) if kind == "engines" else Run.rune_rows(member))
	if bag_row < 0 or bag_row >= rows.size():
		return
	var incoming: Dictionary = rows[bag_row]["rune"]
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 80
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.6)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(468, 240)
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var head := Label.new()
	head.text = "Wear %s in place of:" % String(incoming.get("name", ""))
	head.add_theme_font_size_override("font_size", 17)
	head.add_theme_color_override("font_color", Color(0.9, 0.85, 0.7))
	box.add_child(head)
	for wi in rows.size():
		if not bool(rows[wi]["worn"]):
			continue
		var out_rune: Dictionary = rows[wi]["rune"]
		var b := Button.new()
		# HR §1 — a hero's swapped-out rune stays with him, unworn; the crest's goes
		# back into the bag.
		b.text = "%s  — %s" % [String(out_rune.get("name", "")),
			"back into the bag" if kind == "party" else "kept, unworn"]
		b.custom_minimum_size = Vector2(600, 30)
		b.add_theme_font_size_override("font_size", 12)
		var why := Run.swap_engine_refusal(member, bag_row, wi) if kind == "engines" else ""
		b.disabled = why != ""
		b.tooltip_text = why if why != "" else Runes.shown_desc(out_rune)
		Keywords.give_tip(b)
		b.pressed.connect(Music.click)
		b.pressed.connect(_do_swap.bind(idx, kind, bag_row, wi, overlay, parent))
		box.add_child(b)
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.custom_minimum_size = Vector2(600, 30)
	cancel.pressed.connect(Music.click)
	cancel.pressed.connect(overlay.queue_free)
	box.add_child(cancel)


func _do_swap(idx: int, kind: String, bag_row: int, worn_row: int, overlay: Control,
		parent: Control) -> void:
	var done := false
	match kind:
		"engines":
			done = Run.swap_engine(Run.party[idx], bag_row, worn_row)
		"party":
			done = Run.swap_party_rune(bag_row, worn_row)
		_:
			done = Run.swap_rune(Run.party[idx], bag_row, worn_row)
	overlay.queue_free()
	if not done:
		return
	Run.save_run()
	if is_instance_valid(parent):
		parent.queue_free()
	_rune_panel_for = -1
	_bag_panel_open = false
	_draw_screen()
	if kind == "party":
		_open_bag_panel()
	else:
		_open_rune_panel(idx)


# BATCH IH §5 — ↑ when an upgrade LANDED on the card (`Run.ability_landed`), as the sheet's chip
# wore it until IH §3 and the battle's button wears it (ID §3: ↑ names an upgrade wherever one appears).
func _upgraded_mark(member: Dictionary, card_name: String, live: Dictionary) -> String:
	return "↑ " if not Run.ability_landed(member, card_name, live).is_empty() else ""


# The overlay defaults to null so the panel can be driven without one —
# `check_map_screen` toggles both directions to prove the Callable binds, and a
# hard `overlay.queue_free()` would make that a crash rather than a check. The
# real caller always passes the live overlay.
func _toggle_loadout(idx: int, name: String, overlay: Control = null) -> void:
	var member: Dictionary = Run.party[idx]
	if Run.equipped_ability_names(member).has(name):
		Run.unequip_earned_ability(member, name)
	elif not Run.equip_earned_ability(member, name):
		return
	Run.save_run()
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
	_loadout_panel_for = -1
	_draw_screen()
	_open_loadout_panel(idx)


# ---------- the footer: gold and the (now usable) potions ----------

func _draw_footer() -> void:
	var gold_lbl := Label.new()
	gold_lbl.text = "Gold: %d" % Run.gold
	gold_lbl.add_theme_font_size_override("font_size", 18)
	gold_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	gold_lbl.position = Vector2(VIEW_X + 4, 667)
	add_child(gold_lbl)

	# §6: potions are usable HERE, not only in battle. Each item is a button;
	# pressing it asks which hero, then applies the effect on the map.
	#
	# BATCH CT §1 — THE ROW IS THE SLOT LIST. It draws the types the party
	# HOLDS (up to `Run.item_slots()`), not every id that exists, and an empty
	# held slot is drawn greyed rather than vanishing — a slot is only freed by
	# a discard or a sale.
	#
	# **THE BRIEF'S LAYOUT CLAIM IS WRONG AND THIS IS THE FIX IT SAID WAS NOT
	# NEEDED.** §1: "Six buttons fit the existing row... The slot cap removes the
	# layout problem rather than requiring a fix for it." At the old pitch they
	# do not. `VIEW_X + 4 + i * 190` puts button 6 (i = 5) at x = 1270 with a
	# width of 182, so it spans 1270..1452 on a viewport that is 1280 wide — 172
	# pixels of it off the screen, and the whole of its label. FIVE fit at that
	# pitch and no more. The pitch and width below are sized from the space that
	# actually exists: VIEW_X + 4 to the right edge is 956px, so six buttons at a
	# 158 pitch and 150 wide end at 1265, inside the edge with room to spare.
	var slot_cap := Run.item_slots()
	var hint := Label.new()
	hint.text = "Pouch  %d/%d slots (a slot holds one kind — discard to free it)" % [
		Run.slots_used(), slot_cap]
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.6, 0.57, 0.55))
	hint.position = Vector2(VIEW_X + 120, 671)
	add_child(hint)
	# ITEM_IDS order, so the row does not reshuffle as the pouch changes shape.
	var held: Array = Run.ITEM_IDS.filter(func(i): return Run.items.has(i))
	for i in held.size():
		var id: String = held[i]
		var have := int(Run.items.get(id, 0))
		var btn := Button.new()
		btn.text = "%s  x%d" % [Run.ITEM_INFO[id][0].replace(" Potion", ""), have]
		btn.custom_minimum_size = Vector2(POUCH_BTN_W, 32)
		btn.position = Vector2(VIEW_X + 4 + i * POUCH_PITCH, 700)
		btn.add_theme_font_size_override("font_size", 12)
		btn.tooltip_text = _map_item_tooltip(id)
		btn.disabled = have < 1 or not _usable_on_map(id)
		if have >= Run.item_stack_cap(id):
			btn.add_theme_color_override("font_color", Color(0.95, 0.75, 0.4))
		btn.pressed.connect(Music.click)
		btn.pressed.connect(_use_item.bind(id))
		add_child(btn)
		# §2 — DISCARD, FROM THE POUCH, ANY TIME. A wasted purchase has to be
		# recoverable or one mistake at the shop follows the player for the whole
		# run. It is its own small button rather than a gesture on the one above,
		# because the button above is DISABLED for every battle-only item and for
		# every empty stack — which is exactly when a player most wants the slot
		# back.
		var drop := Button.new()
		drop.text = "Discard"
		drop.custom_minimum_size = Vector2(POUCH_BTN_W, 20)
		drop.position = Vector2(VIEW_X + 4 + i * POUCH_PITCH, 742)
		drop.add_theme_font_size_override("font_size", 10)
		drop.add_theme_color_override("font_color", Color(0.78, 0.55, 0.5))
		drop.tooltip_text = "Give up the slot and everything in it (%d %s).\nThe stack is lost." % [
			have, Run.ITEM_INFO[id][0]]
		drop.pressed.connect(Music.click)
		drop.pressed.connect(_confirm_discard.bind(id))
		add_child(drop)
	# The free slots, drawn as empty frames so the cap is visible BEFORE the
	# player is standing in a shop wondering why a button is greyed.
	for i in range(held.size(), slot_cap):
		var empty := Label.new()
		empty.text = "— empty slot —"
		empty.custom_minimum_size = Vector2(POUCH_BTN_W, 32)
		empty.position = Vector2(VIEW_X + 4 + i * POUCH_PITCH, 708)
		empty.add_theme_font_size_override("font_size", 11)
		empty.add_theme_color_override("font_color", Color(0.42, 0.40, 0.38))
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.size = Vector2(POUCH_BTN_W, 32)
		add_child(empty)
	_draw_bag_row()
	_draw_debts()


# ══ THE DEBT-TAKER (feat/event-debt-taker) — "SETTLE THE DEBT", AT EVERY NODE, FOR EACH OPEN DEBT ═══════════════════════
# One button a debt, beside the bag row on the footer's right, its price now on it and its ledger line on the hover. A
# press opens the Debt-Taker on its settle page for that debt (`Debts.open_settle`); "Not now" there comes back here.
const DEBT_ROW_X := 1046.0
const DEBT_ROW_W := 470.0
const DEBT_ROW_H := 26.0
const DEBT_ROW_PITCH := 28.0


func _draw_debts() -> void:
	var open: Array = Debts.open_debts(Run)
	for i in open.size():
		var d: Dictionary = open[i]
		var b := Button.new()
		b.text = "Settle the debt: %s (%d owed)" % [String(d.get("loan", "")), Debts.price(d)]
		b.custom_minimum_size = Vector2(DEBT_ROW_W, DEBT_ROW_H)
		b.size = Vector2(DEBT_ROW_W, DEBT_ROW_H)
		b.position = Vector2(DEBT_ROW_X, BAG_ROW_Y + i * DEBT_ROW_PITCH)
		b.add_theme_font_size_override("font_size", 12)
		b.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
		b.tooltip_text = Debts.describe(d)
		b.set_meta("settle_debt", int(d["uid"]))
		b.pressed.connect(Music.click)
		b.pressed.connect(_settle_debt.bind(int(d["uid"])))
		add_child(b)


func _settle_debt(uid: int) -> void:
	if Run.pending_event != "":
		return
	Debts.open_settle(Run, uid)
	Run.save_run()
	get_tree().change_scene_to_file("res://scenes/event.tscn")


# ══ BATCH HK §2/§4 — THE BAG AND THE PARTY SLOT, ON THE MAP ═══════════════════
#
# **ONE ROW UNDER THE POUCH**, in the strip from y 644 to the screen's foot that
# nothing on this screen used. Two buttons, both opening the bag's panel: the bag's
# count (and a drop waiting on it), and the party slot — what it holds, or that it
# is empty. **Since HR §1 the bag is the crest's**, and **HR §2 puts the crest's own
# marker on it**: the count of crest runes waiting in the bag, read off the bag at
# every draw, as a hero's is read off his holding.
const BAG_ROW_Y := 778.0


func _draw_bag_row() -> void:
	# BATCH LK §3 — ONE DOOR: the crest and the bag were two buttons side by side, *Rune bag n/m* and *Crest: …*, each
	# opening the same panel. One button says both now, and opens the one window.
	var bag_btn := Button.new()
	var waiting: int = 0
	for pr in Run.pending_rune_drops:
		if Run.pending_holder(pr) < 0:
			waiting += 1
	var crest_waiting: int = 0
	for br in Run.rune_bag:
		if Runes.is_party_rune(br):
			crest_waiting += 1
	var worn_party: Array = Run.party_runes
	bag_btn.text = "Crest: %s   ·   Bag %d/%d%s%s" % [
		String((worn_party[0] as Dictionary).get("name", "")) if not worn_party.is_empty() else "— empty —",
		Run.rune_bag.size(), Run.BAG_CAP,
		"  ✦ %d" % crest_waiting if crest_waiting > 0 else "",
		"  (+%d waiting)" % waiting if waiting > 0 else ""]
	bag_btn.set_meta("crest_marker", crest_waiting)
	bag_btn.set_meta("bag_door", true)
	bag_btn.custom_minimum_size = Vector2(648, 30)
	bag_btn.position = Vector2(VIEW_X + 4, BAG_ROW_Y)
	bag_btn.add_theme_font_size_override("font_size", 12)
	bag_btn.add_theme_color_override("font_color", Color(0.85, 0.6, 1.0))
	bag_btn.tooltip_text = "%s\n\nThe bag keeps the crest's runes that nobody wears (%d here); it holds %d.\nClick to fill the crest, take a rune off, or drop one." % [
		("The crest: %s — %s" % [String((worn_party[0] as Dictionary).get("name", "")), Runes.shown_desc(worn_party[0])])
			if not worn_party.is_empty() else "The crest: one rune worn by every hero at once. It is empty.",
		crest_waiting, Run.BAG_CAP]
	Keywords.give_tip(bag_btn)
	bag_btn.pressed.connect(Music.click)
	bag_btn.pressed.connect(_open_bag_panel)
	add_child(bag_btn)


# ══ BATCH LK §3 — THE CREST AND THE BAG, ONE WINDOW IN THE HERO WINDOW's SHAPE ══════════════════════════════════════════
#
# **THE PANEL WAS SEE-THROUGH** — a scroller of rule-length rows on the theme's translucent panel, the hero cards showing
# through it, *Equip* and *Drop* in a column of their own. It is the hero window's frame now (`_open_hero_window`, LJ §2):
# an opaque window, the crest's slots as tiles (`_hw_slot_row`) and every rune in the bag as a tile (`_hw_rune_tile`), the
# rule cut on the tile and whole on its hover. **One click acts**: a worn crest rune comes off into the bag; a crest rune
# in the bag goes into the crest, or — the crest filled — asks which to replace (`_open_swap_chooser`, the hero window's
# chooser); a rune no hero here can wear (`_stray_note`) is not pressable. Drop is the tile's own button, pressed twice,
# as on the hero window. The doors behind the tiles are IF §3's, by `Run.party_rune_rows()`'s index.
func _open_bag_panel() -> void:
	if _bag_panel_open:
		return
	_bag_panel_open = true
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 60
	overlay.set_meta("bag_window", true)
	add_child(overlay)
	var back := ColorRect.new()
	back.size = Vector2(1536, 864)
	back.color = HW_BACK
	overlay.add_child(back)
	var title := Label.new()
	title.text = "The Crest and the Bag"
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.85, 0.6, 1.0))
	title.position = Vector2(HW_X, 10)
	overlay.add_child(title)
	var sub := Label.new()
	sub.text = "A crest rune is worn in the crest, by every hero at once. A rune dropped from here is gone for good."
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.62, 0.6, 0.56))
	sub.position = Vector2(HW_X + 2, 52)
	overlay.add_child(sub)
	var close := Button.new()
	close.text = "Close"
	close.position = Vector2(1306, 24)
	close.custom_minimum_size = Vector2(182, 40)
	close.add_theme_font_size_override("font_size", 15)
	close.set_meta("bag_close", true)
	close.pressed.connect(Music.click)
	close.pressed.connect(func():
		_bag_panel_open = false
		_bag_drop_armed = ""
		overlay.queue_free())
	overlay.add_child(close)
	var rule := ColorRect.new()
	rule.position = Vector2(HW_X, 78)
	rule.size = Vector2(HW_W, 1)
	rule.color = Color(0.3, 0.28, 0.34)
	overlay.add_child(rule)
	var prows: Array = Run.party_rune_rows()
	var bag_at := {}
	var worn: Array = []
	for pi in prows.size():
		var pr_d: Dictionary = prows[pi]
		if bool(pr_d["worn"]):
			worn.append(_bag_tile_args(pi, pr_d["rune"], -1, true, overlay))
		else:
			bag_at[int(pr_d["at"])] = pi
	var y := HW_BODY_Y
	_hw_head(overlay, y, "THE CREST — %d of %d filled" % [Run.party_runes.size(), Run.PARTY_RUNE_SLOTS],
		Color(0.95, 0.75, 0.45), "Click a worn crest rune to take it off.")
	y += 24
	_hw_slot_row(overlay, y, Run.PARTY_RUNE_SLOTS, worn,
		"No crest rune held. A rune in the crest is worn by every hero at once." if prows.is_empty() else "")
	y += HW_SLOT_H + 14
	_hw_head(overlay, y, "IN THE BAG — %d of %d" % [Run.rune_bag.size(), Run.BAG_CAP], Color(0.85, 0.6, 1.0),
		"Click a crest rune to wear it in the crest; Drop lets one go for good.")
	y += 24
	if Run.rune_bag.is_empty():
		var none := Label.new()
		none.text = "The bag is empty. A crest rune that drops or is bought waits here; every other rune goes to its hero."
		none.position = Vector2(HW_X, y + 6)
		none.add_theme_font_size_override("font_size", 12)
		none.add_theme_color_override("font_color", Color(0.6, 0.57, 0.55))
		overlay.add_child(none)
		return
	var w: float = (HW_W - (HW_HELD_COLS - 1) * HW_GAP) / HW_HELD_COLS
	for bi in Run.rune_bag.size():
		var at := Vector2(HW_X + (bi % HW_HELD_COLS) * (w + HW_GAP), y + int(bi / HW_HELD_COLS) * (HW_HELD_H + 10))
		_hw_rune_tile(overlay, at, Vector2(w, HW_HELD_H),
			_bag_tile_args(int(bag_at.get(bi, -1)), Run.rune_bag[bi], bi, false, overlay), 3)


# One tile's arguments for `_hw_rune_tile`: a crest rune worn (`pi` its `party_rune_rows()` index), or a rune in the bag
# (`bi` its bag index, `pi` -1 for a rune no crest slot takes).
func _bag_tile_args(pi: int, r: Dictionary, bi: int, on: bool, overlay: Control) -> Dictionary:
	var nm := String(r.get("name", ""))
	var stray := _stray_note(r)
	var stray_says := stray.trim_prefix(" — ")
	var a := {"name": nm, "desc": (stray_says.left(1).to_upper() + stray_says.substr(1) + ". " if stray != "" else "")
		+ Runes.shown_desc(r),
		"color": Color(0.45, 0.9, 0.5) if on else Runes.RUNE_TINT,
		"border": Color(0.25, 0.45, 0.3) if on else Color(0.3, 0.28, 0.32),
		"press": Callable(), "why": "", "drop": Callable(), "drop_name": "", "armed": false}
	a["tip"] = "%s  (for %s%s)\n%s" % [nm, Run.rune_for_label(r).trim_prefix("the "), stray, Runes.shown_desc(r)]
	if pi >= 0:
		if not on and Run.party_runes.size() >= Run.PARTY_RUNE_SLOTS:
			a["press"] = _open_swap_chooser.bind(-1, "party", pi, overlay)
			a["tip"] += "\n\nThe crest is filled. Click to swap it for the one it holds."
		else:
			a["press"] = _toggle_party_rune.bind(pi, overlay)
			a["why"] = Run.party_toggle_refusal(pi)
			a["tip"] += "\n\nClick to take it off." if on else "\n\nClick to wear it in the crest."
	if bi >= 0:
		a["drop"] = _drop_from_bag.bind(bi, overlay)
		a["drop_name"] = nm
		a["armed"] = _bag_drop_armed == nm
	return a



# BATCH HR §1 — a rune in the bag that is not a crest rune is a save's whose class
# no hero in this party is (`Run.bag_strays`): kept, and said so beside its name.
func _stray_note(r: Dictionary) -> String:
	if Runes.is_party_rune(r) or Run.holder_index(r) >= 0:
		return ""
	var ck := Runes.rune_class(r)
	return " — no hero here is a %s" % ck.capitalize() if ck != "" else " — no hero here can wear it"


func _reopen_bag_panel(overlay: Control) -> void:
	Run.save_run()
	overlay.queue_free()
	_bag_panel_open = false
	_draw_screen()
	_open_bag_panel()


func _toggle_party_rune(i: int, overlay: Control) -> void:
	if not Run.toggle_party_rune(i):
		return
	_reopen_bag_panel(overlay)


# First press arms, second drops — keyed by the rune's name, the Sell rows' shape.
func _drop_from_bag(bag_idx: int, overlay: Control) -> void:
	if bag_idx < 0 or bag_idx >= Run.rune_bag.size():
		_bag_drop_armed = ""
		return
	var nm := String((Run.rune_bag[bag_idx] as Dictionary).get("name", ""))
	if _bag_drop_armed != nm:
		_bag_drop_armed = nm
		overlay.queue_free()
		_bag_panel_open = false
		_open_bag_panel()
		return
	_bag_drop_armed = ""
	Run.drop_bag_rune(bag_idx)
	_toast("%s is dropped from the bag." % nm)
	# A rune waiting on the full bag may fit now.
	Run.settle_pending_drops()
	_reopen_bag_panel(overlay)


# BATCH CT §4: four items now have no meaning outside a fight. Each stays in
# the pouch with a DISABLED button and a tooltip saying why, rather than being
# silently absent from the row — which is the BOMB's idiom.
#
# §4 said to do this "exactly as the Bomb and Defense Potion already do", and
# those are two different mechanisms, not one. The Bomb is refused HERE, by
# `_usable_on_map`, so its button never lights up. The Defense Potion's button
# is ENABLED and refuses inside `_use_item` with a toast AFTER the press. The
# Bomb's is the one that actually reads — a button you cannot press, that says
# why on hover, beats a button that looks live and then declines — so the
# three new ones follow it. The Defense Potion is left exactly as it was:
# changing it is not in this batch.
# BATCH JD §4 — THE REVIVE POTION JOINS THEM (JD §0.2, the designer's): no hero stands at 0 between fights and none ever
# will, so its map path could only answer that nobody needed it. It works in a fight.
const MAP_REFUSAL := {
	"bomb": "Nothing here to throw it at — battle only.",
	"revive": "No one lies fallen between fights — battle only.",
	"cleanse": "Nothing to cleanse between fights — battle only.",
	"visage": "There is no one here to curse — battle only.",
	"hourglass": "Nothing is waiting on a turn out here — battle only.",
}


func _usable_on_map(id: String) -> bool:
	return not MAP_REFUSAL.has(id)


func _map_item_tooltip(id: String) -> String:
	var base: String = Run.ITEM_INFO[id][1]
	if not _usable_on_map(id):
		return "%s\n\n%s" % [base, MAP_REFUSAL.get(id, "Battle only.")]
	if int(Run.items.get(id, 0)) < 1:
		return "%s\n\nNone carried — the slot is still held.\nDiscard it to free the slot." % base
	if int(Run.items.get(id, 0)) >= Run.item_stack_cap(id):
		return "%s\n\nCarrying the maximum (%d)." % [base, Run.item_stack_cap(id)]
	return "%s\n\nClick to use it now." % base


# Picking the target: every hero living.
func _use_item(id: String) -> void:
	if int(Run.items.get(id, 0)) < 1 or not _usable_on_map(id):
		return
	var eligible: Array = []
	for i in Run.party.size():
		if int(Run.party[i]["hp"]) > 0:
			eligible.append(i)
	if id == "defense":
		# Party-wide and battle-scoped: there is no "3 turns" on the map, so
		# it is refused here rather than half-applied.
		_toast("The %s only means something in a fight." % Run.ITEM_INFO["defense"][0])
		return
	if eligible.is_empty():
		_toast("No one to use the %s on." % Run.ITEM_INFO[id][0])
		return
	_open_target_picker(id, eligible)


func _open_target_picker(id: String, eligible: Array) -> void:
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 70
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.75)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(568, 288)
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Use the %s on…" % Run.ITEM_INFO[id][0]
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.9, 0.85, 0.7))
	box.add_child(title)
	for i in eligible:
		var member: Dictionary = Run.party[int(i)]
		var b := Button.new()
		b.text = "%s — %d/%d HP" % [Run.nameplate(member),
			int(member["hp"]), int(member["max_hp"])]
		b.custom_minimum_size = Vector2(320, 34)
		b.pressed.connect(Music.click)
		b.pressed.connect(_apply_item.bind(id, int(i), overlay))
		box.add_child(b)
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.custom_minimum_size = Vector2(320, 32)
	cancel.pressed.connect(overlay.queue_free)
	box.add_child(cancel)


# ---------- BATCH CT §2: discarding a slot ----------
#
# CONFIRMED, NOT INSTANT. The stack is lost and the button sits directly under
# a button the player presses to DRINK a potion, so a misclick here would cost
# a whole stack for a one-pixel error. Every other irreversible thing on this
# screen asks first.
func _confirm_discard(id: String) -> void:
	var have := int(Run.items.get(id, 0))
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 70
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.75)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(568, 317)
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Discard the %s?" % Run.ITEM_INFO[id][0]
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color(0.9, 0.85, 0.7))
	box.add_child(title)
	var body := Label.new()
	body.text = "The slot comes free. %s is lost." % (
		"All %d of them" % have if have > 1 else
		("The one you carry" if have == 1 else "Nothing"))
	body.add_theme_font_size_override("font_size", 13)
	body.add_theme_color_override("font_color", Color(0.75, 0.72, 0.68))
	box.add_child(body)
	var yes := Button.new()
	yes.text = "Discard it"
	yes.custom_minimum_size = Vector2(320, 34)
	yes.pressed.connect(Music.click)
	yes.pressed.connect(func():
		overlay.queue_free()
		if Run.discard_item(id):
			Run.save_run()
			_draw_screen()
			_toast("The %s is gone. A slot comes free." % Run.ITEM_INFO[id][0]))
	box.add_child(yes)
	var no := Button.new()
	no.text = "Keep it"
	no.custom_minimum_size = Vector2(320, 32)
	no.pressed.connect(overlay.queue_free)
	box.add_child(no)


# ══ BATCH KD — THE RELICS' HAND-OUT ═══════════════════════════════════════════════════════════════════════════════
#
# **A RELIC BELONGS TO ONE HERO, HANDED AFTER THE CLASSES ARE CHOSEN, ON THE MAP (JY's ruling 12, the designer's).** A
# relic on a holder hook pays only the hero it is handed to; this overlay is where it is handed, one relic at a time in
# the order carried, a button a hero naming the relics he already holds. **No Later**: a held relic handed to nobody
# pays nobody, so the question has no answer that waits (KD's reading). The door is `Run.hand_relic`, the bot's too.
func _open_relic_handout() -> void:
	var owed: Array = Run.relics_owed()
	if owed.is_empty():
		_arrival_next.call_deferred()
		return
	var id := String(owed[0])
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 66
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.8)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(536, 180)
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title := Label.new()
	title.text = "A RELIC FOR ONE HERO — %s" % String(Relics.POOL[id]["name"])
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(0.95, 0.85, 0.4))
	box.add_child(title)
	var body := Label.new()
	body.text = "%s\n\nIt pays only the hero holding it, for the rest of the run.\nHand it to which hero?" % Relics.desc_of(id)
	body.add_theme_font_size_override("font_size", 13)
	body.add_theme_color_override("font_color", Color(0.75, 0.72, 0.68))
	body.custom_minimum_size = Vector2(400, 0)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body)
	for i in Run.party.size():
		var b := Button.new()
		var holds := PackedStringArray()
		for rid in Run.hero_relics(i):
			holds.append(String(Relics.POOL.get(String(rid), {}).get("name", rid)))
		b.text = Run.nameplate(Run.party[i]) + ("  — holds %s" % ", ".join(holds) if not holds.is_empty() else "")
		b.custom_minimum_size = Vector2(400, 32)
		b.add_theme_font_size_override("font_size", 13)
		b.set_meta("relic_hero", i)
		b.pressed.connect(Music.click)
		b.pressed.connect(func():
			overlay.queue_free()
			if Run.hand_relic(id, i):
				_toast("%s goes to the %s." % [String(Relics.POOL[id]["name"]), Run.nameplate(Run.party[i])])
			Run.save_run()
			_draw_screen()
			# The next relic owed, or the heroes' picks after the last.
			_arrival_next.call_deferred())
		box.add_child(b)


# The map-side effects mirror the battle item table. BATCH CT §6 made the
# numbers percentages, and both sides now call the SAME `Run` helpers rather
# than each repeating a literal — which is what "Run.ITEM_INFO stays the
# single place these numbers are written" has to mean in practice, because
# the old comment claimed the two read the same 40 while each spelled it out
# separately and nothing stopped them drifting.
func _apply_item(id: String, idx: int, overlay: Control) -> void:
	overlay.queue_free()
	if int(Run.items.get(id, 0)) < 1:
		return
	var member: Dictionary = Run.party[idx]
	var line := ""
	match id:
		"health":
			var before := int(member["hp"])
			member["hp"] = mini(before + Run.health_potion_heal(int(member["max_hp"])),
				int(member["max_hp"]))
			line = "%s recovers %d HP." % [Run.nameplate(member),
				int(member["hp"]) - before]
		"mana":
			if String(member["key"]) not in ["mage", "cleric", "hunter"]:
				_toast("%s has no Mana to restore." % Run.nameplate(member))
				return
			var mana_was := int(member["mana"])
			member["mana"] = mini(
				mana_was + Run.mana_potion_restore(int(member["max_mana"])),
				int(member["max_mana"]))
			line = "%s recovers %d Mana." % [Run.nameplate(member),
				int(member["mana"]) - mana_was]
		_:
			return
	Run.items[id] = int(Run.items.get(id, 0)) - 1
	Run.track_add("consumables_used")  # feat/fight-modifiers — the run's tracking
	Run.save_run()
	_draw_screen()
	_toast(line)


# ---------- travel ----------

func _open_hero(idx: int) -> void:
	# The hero sheet is the old Party screen with its LIST view deleted: it
	# opens straight onto one hero, because the map is the party list now.
	# Set the target BEFORE the scene change — change_scene_to_file is
	# deferred, but ordering a write after it is the kind of thing that works
	# until it does not.
	Run.hero_screen_idx = idx
	Run.save_run()
	get_tree().change_scene_to_file("res://scenes/party.tscn")


# Stepping onto a node. `j` indexes the NEXT slot's node array — the slot is
# never a choice, only which of its nodes.
func _on_node_pressed(j: int) -> void:
	# Nothing a harness drives may travel the board (Batch AC). RunSim walks
	# Run directly and never loads this scene.
	if Run.sim_run:
		return
	Run.advance(j)
	var node: Dictionary = Run.current_node()
	var ty := String(node["type"])
	# Batch BK §3/§4: three node types resolve WITHOUT a battle. They still
	# take the step — the node is spent, and the party has walked past whatever
	# stood in the columns it can no longer reach.
	match ty:
		"blacksmith":
			Run.save_run()
			get_tree().change_scene_to_file("res://scenes/blacksmith.tscn")
			return
		"merchant":
			Run.save_run()
			get_tree().change_scene_to_file("res://scenes/shop.tscn")
			return
		"event":
			if not Run.begin_event_node():
				# The pool is spent AND every survivor is gated out. Walking on
				# beats an empty screen; the node stays marked visited.
				Run.save_run()
				_draw_screen()
				_toast("The road is quiet here.")
				return
			Run.save_run()
			get_tree().change_scene_to_file("res://scenes/event.tscn")
			return
	var warband: Array = node.get("enemies", [])
	if warband.is_empty():
		warband = Run.compose(ty, Run.slot_idx + 1)
		node["theme"] = Run.last_theme
	Run.encounter = {"type": ty, "enemies": warband,
		"theme": node.get("theme", "Warband")}
	if ty == "fight":
		Run.encounter["reward"] = Run.fight_reward_of(node)  # BATCH MA — what the map showed is what the victory pays
	Run.arm_fixed_modifier(ty)  # BATCH BM §5: rung 3's second twist
	Run.arm_decay_twist(ty)  # BATCH LC — the Decay's twist, past a mark, where no bargain is offered
	Run.save_run()
	# Batch AO §2: the offer is an EVENT, not a toll booth — fights and bosses
	# walk straight in, elites and mini-bosses are preceded by the bargain.
	# BATCH GF: the list is `Run.BARGAIN_NODES`, which `Run.resume_scene` reads too.
	# BATCH IR §1a — asked through `Run.offers_bargain`: a node that armed its fixed modifier
	# above (Ruin's mini-boss) offers no bargain, and walks straight in.
	if Run.offers_bargain(ty):
		get_tree().change_scene_to_file("res://scenes/offer.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/battle.tscn")


var _burger_id_this_frame := -1
var _picker: Control = null


# ══ BATCH LK §4 — RESTART RUN ASKS FIRST; THE MAP's SETTINGS ═════════════════════════════════════════════════════════════
#
# The battle's window in the battle's words (`battle.gd`'s `_open_restart_confirm`), drawn over the map at z 95: one press
# used to clear the save and open the hero draft. *Settings* is the battle's small window too: volume and fullscreen,
# saved as they move; the map had no door to them but the main menu.
const RESTART_TITLE := "RESTART THIS RUN?"
const RESTART_BODY := "This run ends here, and a new one begins at the draft.\nIt cannot be undone."
var _restart_panel: Control = null


func _open_restart_confirm() -> void:
	if _restart_panel != null and is_instance_valid(_restart_panel):
		return
	var overlay := Control.new()
	overlay.size = Vector2(1536, 864)
	overlay.z_index = 95
	overlay.set_meta("restart_confirm", true)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.7)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.size = Vector2(1536, 864)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _lk_window_box(Color(0.5, 0.3, 0.3)))
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = RESTART_TITLE
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.9, 0.45, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var body := Label.new()
	body.text = RESTART_BODY
	body.add_theme_font_size_override("font_size", 14)
	body.add_theme_color_override("font_color", Color(0.78, 0.74, 0.66))
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(body)
	var go := Button.new()
	go.text = "Restart the run"
	go.custom_minimum_size = Vector2(360, 38)
	go.pressed.connect(Music.click)
	go.pressed.connect(_do_restart)
	vbox.add_child(go)
	var keep := Button.new()
	keep.text = "Keep playing"
	keep.custom_minimum_size = Vector2(360, 42)
	keep.pressed.connect(Music.click)
	keep.pressed.connect(_close_restart_confirm)
	vbox.add_child(keep)
	add_child(overlay)
	_restart_panel = overlay


# The opaque frame LK's small windows wear: the picks screen's back, a one-pixel border, and room inside it.
func _lk_window_box(border: Color) -> StyleBoxFlat:
	var sb := _pk_box(PK_BACK, border, 1)
	for side in [SIDE_LEFT, SIDE_RIGHT]:
		sb.set_content_margin(side, 24)
	for side in [SIDE_TOP, SIDE_BOTTOM]:
		sb.set_content_margin(side, 16)
	return sb


func _close_restart_confirm() -> void:
	if _restart_panel != null and is_instance_valid(_restart_panel):
		_restart_panel.queue_free()
	_restart_panel = null


func _do_restart() -> void:
	_close_restart_confirm()
	Run.clear_save()
	Run.active = false
	get_tree().change_scene_to_file("res://scenes/draft.tscn")


func _open_settings_overlay() -> void:
	var overlay := Control.new()
	overlay.size = Vector2(1536, 864)
	overlay.z_index = 95
	overlay.set_meta("settings_window", true)
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.55)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(568, 264)
	panel.custom_minimum_size = Vector2(400, 240)
	panel.add_theme_stylebox_override("panel", _lk_window_box(Color(0.3, 0.28, 0.34)))
	overlay.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "Settings"
	title.add_theme_font_size_override("font_size", 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var vol_label := Label.new()
	vol_label.text = "Master Volume"
	vbox.add_child(vol_label)
	var vol := HSlider.new()
	vol.min_value = 0.0
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = Settings.volume
	vol.custom_minimum_size = Vector2(360, 30)
	vol.value_changed.connect(func(v: float):
		Settings.volume = v
		Settings.apply()
		Settings.save())
	vbox.add_child(vol)
	var fs := CheckBox.new()
	fs.text = "Fullscreen"
	fs.button_pressed = Settings.fullscreen
	fs.toggled.connect(func(on: bool):
		Settings.fullscreen = on
		Settings.apply()
		Settings.save())
	vbox.add_child(fs)
	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(160, 40)
	close.pressed.connect(Music.click)
	close.pressed.connect(overlay.queue_free)
	vbox.add_child(close)


func _on_burger(id: int) -> void:
	# One press must never resolve twice: Godot may or may not deliver a
	# SUBMENU press to the parent popup as well, and both are connected here.
	if id == _burger_id_this_frame:
		return
	_burger_id_this_frame = id
	set_deferred("_burger_id_this_frame", -1)
	# THE honesty write site for the whole map DEBUG block (Batch AC). Every
	# debug id passes through this one dispatch, so a debug item added later
	# cannot forget to mark the run. It is also the second gate: firing an id
	# straight into this function has to fail the way the missing menu does.
	if id >= 10:
		if not Run.debug_enabled() or Run.sim_run:
			return
		Run.debug_used = true
		# BATCH IH §0.2 — the readout is told, naming the action, before it runs.
		Run.note_debug(_debug_action_name(id), "on the map")
	match id:
		0:
			_open_restart_confirm()
		4:
			_open_settings_overlay()
		1:
			Run.save_run()
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		2:
			Run.save_run()
			get_tree().quit()
		3:
			GlossaryPanel.open(self)
		10:
			Run.gold += 200
			_draw_screen()
		11:
			# BATCH BM: there is no in-run purse to fill. The tester's
			# equivalent is a META grant — 60 points to every class (FX: the
			# purse keys to the class), past the 54 the whole tree costs —
			# plus every tier's end-boss gate open (the spend gate still applies).
			Profile.debug_grant_meta()
			_draw_screen()
			_toast("DEBUG: 60 talent points to every class, every tier's end-boss gate open")
		12:
			Run.heal_party(1.0)
			Run.restore_mana(1.0)
			_draw_screen()
		13:
			# Walk the board forward, taking the first reachable node each
			# column, until the boss is the next pick. On a lattice there is no
			# "set slot_idx" — advance() is the only mover, and a debug entry
			# that bypassed it would place the party on a node nothing links to.
			while Run.slot_idx < Run.BOSS_SLOT - 1:
				var step: Array = Run.reachable()
				if step.is_empty():
					break
				Run.advance(int(step[0]))
			_map_scroll = -1.0
			_draw_screen()
		14:
			# After JS — the last zone has no next one: advancing past it ran the zone index off the run ("Zone 6 of 3")
			# while the screen kept reading the last slot under a stale name.
			if not Run.has_next_zone():
				_toast("DEBUG: this is the last zone — there is no next one")
				return
			Run.advance_zone()
			Run.save_run()
			_draw_screen()
		17:
			# After JS, JX §1's shape — the stage the party stands in begins again in the Frozen Plains, and a later stage
			# that held it takes the zone it replaced (`Run.debug_force_zone`).
			var restarted: bool = Run.debug_force_zone("frozen_plains")
			Run.save_run()
			_map_scroll = -1.0
			_draw_screen()
			_toast("DEBUG: %s" % ("this stage begins again in the Frozen Plains" if restarted
				else "the heroes already stand in the Frozen Plains"))
		15:
			_debug_reroll_specs()
		16:
			Run.debug_grant_all = not Run.debug_grant_all
			_draw_screen()
			# BATCH HJ §3: it grants each hero his CLASS's one draft pool and
			# his class's boss pool (the lineage ruling; it was his lineage's
			# alone from AU §5 until then).
			_toast("DEBUG: each hero's class pool and boss cards %s" % (
				"UNLOCKED for every battle" if Run.debug_grant_all else "gated again"))
		20:
			Run.debug_free_travel = not Run.debug_free_travel
			_draw_screen()
			_toast("DEBUG: free travel %s" % ("ON — every node in the next column is clickable"
				if Run.debug_free_travel else "off"))
		18:
			_open_fight_mods_panel()
		21:
			_summon("shop")
		23:
			_open_event_picker()
		24:
			_summon("fight")
		25:
			_summon("elite")
		26:
			_summon("miniboss")
		27:
			_summon_event(CARAVAN_EVENT)
		28:
			_summon_market(-1)
		29:
			_summon_market(1)
		30:
			Run.event_state = {}
			_summon_event(OSSUARY_EVENT)
		31:
			_debug_silt_crown()
		32:
			Run.event_state = {}
			_summon_event(Debts.EVENT)
		33:
			Debts.open_reckoning(Run)
			_summon_event(Debts.EVENT)
		34, 35, 36, 37, 38, 39, 40:
			_summon_stranger(int(STRANGER_ITEMS[id][0]), int(STRANGER_ITEMS[id][1]))
		41:
			if RidgeWatch.elite_ahead(Run).is_empty():
				_toast("DEBUG: Ridge Watch needs an elite fight ahead on the heroes' path — none lies ahead")
				return
			_summon_event(RIDGE_WATCH_EVENT)
		42:
			var forgot := Oaths.debug_forget(Run)
			Run.event_state = {}
			if forgot:
				_toast("DEBUG: the oath sworn before is forgotten")
			_summon_event(OATH_EVENT)
		43:
			_toast("DEBUG: " + Oaths.debug_raise(Run))
			Run.save_run()
			_draw_screen()
		44:
			_toast("DEBUG: " + Oaths.debug_break(Run))
			Run.save_run()
			_draw_screen()
		45:
			_summon_event(FORGE_BELL_EVENT)
		46:
			_summon_event(DUEL_EVENT)
		_:
			if id >= PICKER_ID_BASE:
				var ids := _event_picker_ids()
				var pick := id - PICKER_ID_BASE
				if pick < ids.size():
					_summon_event(String(ids[pick]))


# BATCH IH §0.2 — THE MAP's DEBUG ITEMS BY WHAT EACH DOES, for the readout — the talent grant by
# its toast's words, a check item by the state it moves to (read before the dispatch flips it).
func _debug_action_name(id: int) -> String:
	match id:
		10:
			return "+200 Gold"
		11:
			return "60 talent points to every class, every tier's end-boss gate open"
		12:
			return "Full Heal Heroes"
		13:
			return "Jump to Boss Slot"
		14:
			return "Advance to Next Zone"
		15:
			return "Reroll Specs"
		17:
			return "Send Run to the Frozen Plains"
		18:
			return "Fight Modifiers and Tracking (the list)"
		16:
			return "All Class Abilities Unlocked: %s" % ("off" if Run.debug_grant_all else "on")
		20:
			return "Free Travel: %s" % ("off" if Run.debug_free_travel else "on")
		21:
			return "Test a node: Shop"
		23:
			return "Test a node: ??? Event (the picker)"
		24:
			return "Test a node: Fight"
		25:
			return "Test a node: Elite"
		26:
			return "Test a node: Mini-boss"
		27:
			return "Test a node: event %s" % String(Events.config(CARAVAN_EVENT).get("title", CARAVAN_EVENT))
		28:
			return "Test a node: The Ash Market"
		29:
			return "Test a node: The Ash Market (covered lot)"
		30:
			return "Test a node: event %s" % String(Events.config(OSSUARY_EVENT).get("title", OSSUARY_EVENT))
		31:
			return "Test a node: the Silt Crown, and a wound on every hero"
		32:
			return "Test a node: The Debt-Taker"
		33:
			return "Test a node: The Debt-Taker's reckoning"
		41:
			return "Test a node: event %s" % String(Events.config(RIDGE_WATCH_EVENT).get("title", RIDGE_WATCH_EVENT))
		42:
			return "Test a node: The Oath-Stone"
		43:
			return "Test a node: The Oath-Stone, +1 tier"
		44:
			return "Test a node: The Oath-Stone, break the oath"
		45:
			return "Test a node: event %s" % String(Events.config(FORGE_BELL_EVENT).get("title", FORGE_BELL_EVENT))
		46:
			return "Test a node: event %s" % String(Events.config(DUEL_EVENT).get("title", DUEL_EVENT))
	if STRANGER_ITEMS.has(id):
		return "Test a node: %s" % String(STRANGER_ITEMS[id][2])
	if id >= PICKER_ID_BASE:
		var ids := _event_picker_ids()
		var pick := id - PICKER_ID_BASE
		if pick < ids.size():
			return "Test a node: event %s" % String(Events.config(ids[pick]).get("title", ids[pick]))
	return "debug item %d" % id


# Debug spec swap: clear the specs and re-awaken. BATCH BM removed the refund
# arithmetic with the purse it refunded into — a spec's talents are its META
# loadout now, so re-awakening simply re-equips whatever the profile holds.
func _debug_reroll_specs() -> void:
	for member in Run.party:
		member["spec"] = ""
		member.erase("class_core")
		member["talents"] = {}
		member["tree"] = []
		# BATCH GK — the engines were the choice, so they are what a reroll undoes.
		member["engines"] = []
		member["awakened"] = false
		member.erase("engine_offer")
	Run.specs_chosen = false
	Run.save_run()
	get_tree().change_scene_to_file("res://scenes/spec_choice.tscn")


# ---------- Batch AC: summoning a node in place ----------

# A summoned node is entered IN PLACE and runs for real: the party does not
# move, slot_idx is untouched and nothing is marked visited, so the board is
# exactly as it was when the tester comes back.
func _summon(node_type: String) -> void:
	var next := _begin_summon(node_type)
	if next != "":
		get_tree().change_scene_to_file(next)


# Arms the summoned node and returns the scene it needs, or "" when it
# resolved in place. Split from the scene change so a headless test can
# prove the arming inside a tree that has no current scene to swap.
func _begin_summon(node_type: String) -> String:
	Run.debug_summon = true
	if node_type == "shop":
		Run.save_run()
		return "res://scenes/shop.tscn"
	# The SAME call the map generator makes to roll a slot warband, at the
	# current slot by default — so a summoned fight is budgeted and scaled
	# exactly like the one the party is standing in front of, and there is
	# still exactly one warband generator in the project.
	Run.encounter = {"type": node_type, "enemies": Run.compose(node_type),
		"theme": Run.last_theme}
	return "res://scenes/battle.tscn"


# Alphabetical by title — the list will grow, and a designer looking for one
# event should not have to know its id first.
func _event_picker_ids() -> Array:
	var ids: Array = Events.ids().duplicate()
	ids.sort_custom(func(a, b): return String(Events.config(a).get("title", a)) \
		< String(Events.config(b).get("title", b)))
	# THE EVENT ENGINE — the test events (`data/events_test.json`) at the foot: the picker is the one door to them.
	var tests: Array = Events.test_ids().duplicate()
	tests.sort()
	return ids + tests


# feat/fight-modifiers — THE DEBUG SCREEN: every modifier the events have laid, the run's tracking, and an arm button for
# each kind at a test figure (`scripts/fight_mods_panel.gd`).
func _open_fight_mods_panel() -> void:
	if _picker != null and is_instance_valid(_picker):
		return
	_picker = FIGHT_MODS_PANEL.new()
	_picker.redraw_map = _draw_screen
	add_child(_picker)


func _open_event_picker() -> void:
	# One picker at a time: a second stacked on the first reads as a frozen
	# screen, and a tester would rightly report it as a bug.
	if _picker != null and is_instance_valid(_picker):
		return
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 95
	_picker = overlay
	add_child(overlay)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0, 0, 0, 0.82)
	overlay.add_child(dim)
	var panel := PanelContainer.new()
	panel.position = Vector2(186, 48)
	panel.custom_minimum_size = Vector2(1164, 768)
	overlay.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "DEBUG — TEST AN EVENT"
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", DEBUG_OUTLINE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	var note := Label.new()
	note.text = ("Every event in the game. Requirement-failing events are "
		+ "selectable on purpose — testing the greyed-out branches is the point, "
		+ "and the event screen still runs its own guards.\nNothing here is "
		+ "recorded: the draw pool is not burned and the chronicle is not told.")
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.78, 0.75, 0.68))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(note)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1124, 620)
	vbox.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.custom_minimum_size = Vector2(1104, 0)
	scroll.add_child(list)
	var ids := _event_picker_ids()
	for idx in ids.size():
		var eid: String = ids[idx]
		var cfg := Events.config(eid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		list.add_child(row)
		var btn := Button.new()
		btn.text = String(cfg.get("title", eid))
		btn.custom_minimum_size = Vector2(320, 34)
		btn.tooltip_text = "id: %s" % eid
		btn.pressed.connect(Music.click)
		btn.pressed.connect(overlay.queue_free)
		btn.pressed.connect(_on_burger.bind(PICKER_ID_BASE + idx))
		row.add_child(btn)
		var id_label := Label.new()
		id_label.text = eid
		id_label.custom_minimum_size = Vector2(180, 0)
		id_label.add_theme_font_size_override("font_size", 12)
		id_label.add_theme_color_override("font_color", Color(0.6, 0.58, 0.55))
		id_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(id_label)
		# Pass/fail comes from the SAME check that filters the real draw, so
		# this column can never disagree with the game.
		var fail := Events.failed_reason(Run, cfg.get("requires", {}))
		var state := Label.new()
		state.text = "requirements met" if fail == "" else "FAILS: %s" % fail
		state.add_theme_font_size_override("font_size", 12)
		state.add_theme_color_override("font_color",
			Color(0.5, 0.8, 0.55) if fail == "" else Color(0.95, 0.6, 0.45))
		state.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		state.custom_minimum_size = Vector2(400, 0)
		row.add_child(state)

	var close := Button.new()
	close.text = "Cancel"
	close.custom_minimum_size = Vector2(200, 40)
	close.pressed.connect(Music.click)
	close.pressed.connect(overlay.queue_free)
	vbox.add_child(close)


# feat/event-ossuary — the Silt Crown handed over as the Sleeper's Hall hands it (`relic_grant {id}`), and one wound of a
# random kind on every hero (`wound`), so the Peddler, the events and a zone boss can be seen barred by it.
func _debug_silt_crown() -> void:
	Events.apply(Run, {"effect": "relic_grant", "id": "silt_crown"})
	Events.apply(Run, {"effect": "wound", "target": "party"})
	Run.save_run()
	_toast("The Silt Crown is held, and every hero carries a wound.")
	_draw_screen()


# A summoned event runs through the normal event screen so its own guards
# behave exactly as they would in play. What it does NOT do is book
# anything: no Run.seen_events append and no Profile.note_event.
func _summon_event(id: String) -> void:
	Run.debug_summon = true
	Run.pending_event = id
	get_tree().change_scene_to_file("res://scenes/event.tscn")


# THE ASH MARKET — the market summoned in place, as the picker summons an event, dealt fresh: `covered` 1 deals the covered
# lot, -1 rolls it as a run does (1 market in 3).
func _summon_market(covered: int) -> void:
	Run.event_state = {}
	Run.pending_event = "ash_market"
	EventAuction.state(Run, "ash_market", covered)
	_summon_event("ash_market")


# THE STRANGER'S THREAD — part `part` started directly, wherever the party stands. The thread's flags, modifiers and
# scheduled parts are cleared first; then the run is set up by replaying the data's own choices — the Meeting's Rescue as
# identity `which` (Part 3: a random identity) and the Warrior carrying them, and for Part 3 the Past's choice for outcome
# `which` (1 Savior: pay; 2 Sacrifice: let them choose; 3 Traitor: hand them over) — taking only their flags and
# modifiers: no gold moves and nothing is scheduled. Part 1 deals its identity as a run would.
func _summon_stranger(part: int, which: int) -> void:
	for fl in (Run.run_flags as Dictionary).keys():
		if String(fl).begins_with("stranger_"):
			(Run.run_flags as Dictionary).erase(fl)
	for tag in ["stranger_passive", "stranger_burden", "stranger_reckoning"]:
		FightMods.remove(Run, {"tag": tag})
	Run.scheduled_events = (Run.scheduled_events as Array).filter(
		func(e): return not STRANGER_EVENTS.has(String((e as Dictionary).get("event", ""))))
	Run.events_due = (Run.events_due as Array).filter(func(e): return not STRANGER_EVENTS.has(String(e)))
	Run.event_state = {}
	if part >= 2:
		var who := which if part == 2 else randi_range(1, 3)
		Run.pending_event = STRANGER_EVENTS[0]
		Events.session(Run, STRANGER_EVENTS[0])["counters"]["identity"] = who
		_stranger_replay(STRANGER_EVENTS[0], "", "Rescue")
		_stranger_replay(STRANGER_EVENTS[0], "carry", "The Warrior")
		if part == 3:
			_stranger_replay(STRANGER_EVENTS[1], "", ["Protect them: pay", "Let them choose", "Hand them over"][which - 1])
		Run.event_state = {}
	Run.pending_event = STRANGER_EVENTS[part - 1]
	_summon_event(STRANGER_EVENTS[part - 1])


# One choice of the Thread's data, applied as the debug set-up needs it: its flags and fight modifiers only.
func _stranger_replay(ev: String, step: String, prefix: String) -> void:
	for raw in Events.step_cfg(ev, step).get("choices", []):
		var c: Dictionary = Events.reveal_choice(Run, raw)
		if String(c.get("label", "")).begins_with(prefix):
			for fx in c.get("effects", []):
				if ["flag", "unflag", "fight_mod", "fight_mod_remove"].has(String(fx.get("effect", ""))):
					Events.apply(Run, fx)
			return


# The hover card for a combat slot: theme, lineup, and the warband's damage
# type identity — how many units resist a type and how many are vulnerable
# ("Resists: Nature x3 / Soft to: Fire x2").
func _warband_tooltip(slot: Dictionary) -> String:
	var kinds: Array = slot.get("enemies", [])
	if kinds.is_empty():
		return "Scouts have not returned."
	var counts := {}
	for kind in kinds:
		counts[kind] = int(counts.get(kind, 0)) + 1
	var name_parts := PackedStringArray()
	for kind in counts:
		var label: String = Enemies.unit_name(kind)
		if counts[kind] > 1:
			label = "%dx %s" % [counts[kind], label]
		name_parts.append(label)
	# Units resisting / vulnerable per damage type, counted so one odd member
	# never masquerades as the whole band's identity. Token trims (the 5-15%
	# physical hides) stay off the card — only resists that change a fight
	# plan (25%+) count; every vulnerability counts.
	var resist_units := {}
	var vuln_units := {}
	for kind in kinds:
		var res: Dictionary = Enemies.resists_for(kind)
		for dtype in res:
			if float(res[dtype]) >= 0.2:
				resist_units[dtype] = int(resist_units.get(dtype, 0)) + 1
			elif float(res[dtype]) < 0.0:
				vuln_units[dtype] = int(vuln_units.get(dtype, 0)) + 1
	var text := "%s\n%s" % [String(slot.get("theme", "Warband")),
		", ".join(name_parts)]
	var hard := _type_counts_line(resist_units)
	if hard != "":
		text += "\nResists: %s" % hard
	var soft := _type_counts_line(vuln_units)
	if soft != "":
		text += "\nSoft to: %s" % soft
	return text


# "Nature x3, Shadow x2" — biggest cluster first, bare name for singles.
func _type_counts_line(units_by_type: Dictionary) -> String:
	var types: Array = units_by_type.keys()
	types.sort_custom(func(a, b): return units_by_type[a] > units_by_type[b])
	var parts := PackedStringArray()
	for dtype in types:
		var label: String = String(dtype).capitalize()
		if units_by_type[dtype] > 1:
			label += " x%d" % units_by_type[dtype]
		parts.append(label)
	return ", ".join(parts)


# BATCH IS §2a — A TOAST WRAPS. It was one line, 1,280 px wide with no wrap, so a sentence past the screen's width
# was cut at both ends — and the arrival toast joins every note a load had to say (`_announce_arrival`), which is
# where a card the game no longer has is said. A short toast reads as it always did; a long one takes a second
# line instead of losing its ends (GT §1: make room, shrink nothing). IH §0's order: parent it, size it, then words.
func _toast(text: String) -> void:
	var label := Label.new()
	label.set_meta("toast", true)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.6))
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 50
	add_child(label)
	label.position = Vector2(48, 120)
	label.size = Vector2(1440, 26)
	label.text = text
	var tween := create_tween()
	tween.tween_interval(1.4)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(label.queue_free)
