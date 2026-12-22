# The event screen: presents Run.pending_event, greys out choices whose
# requirements fail, applies the chosen effects through the Events
# dispatch table, then shows the outcome + effect summary and returns to
# the map. All UI built in code like every other screen.
#
# THE EVENT ENGINE (feat/event-engine): the screen draws the page the event stands on (`Events.session`), with the
# counters line under its text and the last choice's outcome above it; a choice with a `next` turns the page and saves,
# one with none ends the event as every event always ended. A `schedule {at: "choose"}` puts a pick of the nodes ahead
# up instead of the choices. An event with no pages and no counters draws exactly what it drew before.
#
# THE MINI-GAMES (feat/minigames): a `press_sequence` puts the press bar on the page in place of the choices — a press
# button and a stop button between presses, the grades so far under the bar — and a `duel` opens the duel screen over
# the page. Each goes on to the page its result names (`scripts/minigames.gd`).
# THE ASH MARKET (feat/event-ash-market): an event with an `auction` block draws its market (`scripts/auction_panel.gd`) above its
# choices on a wider panel; the market's last sale ends the event through `_go_on`, as a choice with no `next` does.
# THE DEBT-TAKER (feat/event-debt-taker): a page with `ledger` draws the debts to pay (`scripts/debt_panel.gd`) above its
# choices on the same wider panel; the last debt paid ends the event through `_go_on`.
# RIDGE WATCH (feat/event-ridge-watch): a page marked `scout` draws the watch (scripts/ridge_watch.gd) left of the page — the
# scouted elite's warband, each body's first move and the opening order — and a page's choices are read through
# `Events.page_choices`, so one made per escort is drawn and taken like any other.
extends Node2D

const NAME_FONT := preload("res://assets/fonts/PirataOne-Regular.ttf")
# THE MINI-GAMES, reached by preload (no global class names).
const MiniGames := preload("res://scripts/minigames.gd")
const PressBar := preload("res://scripts/press_bar.gd")
const DuelScreen := preload("res://scripts/duel_screen.gd")
const EventAuction := preload("res://scripts/event_auction.gd")
const AuctionPanel := preload("res://scripts/auction_panel.gd")
const DebtPanel := preload("res://scripts/debt_panel.gd")
const RidgeWatch := preload("res://scripts/ridge_watch.gd")
const Oaths := preload("res://scripts/oaths.gd")  # feat/event-oath-stone

var _resolved := false
var _outcome_shown := false
# THE MINI-GAMES — the press bar on the page while a sequence runs, and the duel screen while a duel runs.
var _bar: Control = null
var _press_btn: Button = null
var _stop_btn: Button = null
var _duel: Control = null


func _ready() -> void:
	if not Run.active or Run.pending_event == "":
		get_tree().change_scene_to_file.call_deferred("res://scenes/map.tscn")
		return
	Music.play("map")
	_draw_screen()


func _draw_screen() -> void:
	var cfg := Events.config(Run.pending_event)
	var st := Events.session(Run, Run.pending_event)
	var page := Events.step_cfg(Run.pending_event, String(st.get("step", "")))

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
	var art := TextureRect.new()
	art.texture = load(zone_backgrounds.get(Run.zone_name,
		"res://assets/backgrounds/node_background_forest.png"))
	# BATCH KL — a zone on the Forest's art wears its own colour (`Run.PLACEHOLDER_TINT`).
	art.modulate = Run.PLACEHOLDER_TINT.get(Run.zone_name, Color.WHITE)
	art.size = Vector2(1536, 864)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	var dim := ColorRect.new()
	dim.size = Vector2(1536, 864)
	dim.color = Color(0.05, 0.04, 0.08, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title := Label.new()
	title.text = String(cfg.get("title", "A Strange Encounter"))
	title.add_theme_font_override("font", NAME_FONT)
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.85, 0.78, 0.62))
	title.position = Vector2(0, 84)
	title.size = Vector2(1536, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var market: bool = EventAuction.is_auction(Run.pending_event) and not st.has("choose")
	var ledger: bool = page.has("ledger")
	var panel := PanelContainer.new()
	panel.position = Vector2(408, 168)
	panel.custom_minimum_size = Vector2(720, 0)
	if market or ledger:
		panel.position = Vector2(168, 150)
		panel.custom_minimum_size = Vector2(1200, 0)
	# RIDGE WATCH — a scouting page stands right of the watch's column, wider, so its sabotages read whole on one line.
	elif bool(page.get("scout", false)):
		panel.position = SCOUT_PAGE_POS
		panel.custom_minimum_size = Vector2(SCOUT_PAGE_WIDTH, 0)
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	# THE EVENT ENGINE — what the last choice did, when it turned a page rather than ending the event.
	var prev: Dictionary = st.get("prev", {})
	if not prev.is_empty():
		var was := Label.new()
		var said := PackedStringArray([String(prev.get("outcome", ""))])
		for ln in prev.get("lines", []):
			said.append(String(ln))
		was.text = "\n".join(said).strip_edges()
		was.add_theme_font_size_override("font_size", 14)
		was.add_theme_color_override("font_color", Color(0.9, 0.85, 0.6))
		was.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		was.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		was.custom_minimum_size = Vector2(680, 0)
		was.set_meta("event_prev", true)
		if was.text != "":
			vbox.add_child(was)
	var text := Label.new()
	text.text = Events.reveal(Run, page, "text")
	text.add_theme_font_size_override("font_size", 17)
	text.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(text)
	# RIDGE WATCH — the camp below, as the heroes see it, in its own column left of the page.
	if bool(page.get("scout", false)):
		_draw_watch()
	# THE EVENT ENGINE — the event's own counters, every one not marked hidden.
	var counted := Events.counters_line(Run)
	if counted != "":
		var cl := Label.new()
		cl.text = counted
		cl.add_theme_font_size_override("font_size", 15)
		cl.add_theme_color_override("font_color", Color(0.7, 0.82, 0.9))
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.set_meta("event_counters", true)
		vbox.add_child(cl)
	# BATCH LC — THE DECAY GROWS THIS ROAD's COSTS, said once above the choices; each choice below is drawn as the Decay
	# makes it (`Events.choice_now`), its figure, its requirement and its greyed reason the grown ones.
	var mult: float = Run.decay_event_mult()
	# THE ASH MARKET — a bid is the heroes' own figure, paid exactly as bid (the design), so the Decay grows nothing here.
	# THE DEBT-TAKER — a debt's price is the ledger's (the design's figures), so the Decay grows nothing on its pages either.
	if mult > 1.0 and not market and not ledger:
		var dk := Label.new()
		dk.text = "The Decay presses on this road (mark %d): every gold cost and all damage here is %d%% greater." % [
			Run.decay_mark(), int(round((mult - 1.0) * 100.0))]
		dk.add_theme_font_size_override("font_size", 14)
		dk.add_theme_color_override("font_color", Color(0.78, 0.6, 0.66))
		dk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dk.custom_minimum_size = Vector2(680, 0)
		dk.set_meta("decay_line", true)
		vbox.add_child(dk)

	if st.has("choose"):
		_draw_node_pick(vbox, st["choose"])
	var playing: bool = st.has("choose") or st.has("press") or st.has("duel")
	if st.has("press"):
		_draw_press(vbox)
	if market:
		var auction: VBoxContainer = AuctionPanel.new()
		vbox.add_child(auction.call("setup", Run.pending_event))
		auction.connect("changed", _redraw)
		auction.connect("finished", func(outcome: String, lines: Array): _go_on("", outcome, PackedStringArray(lines)))
	if ledger:
		var debts: VBoxContainer = DebtPanel.new()
		vbox.add_child(debts.call("setup", Run.pending_event))
		debts.connect("changed", _redraw)
		debts.connect("finished", func(outcome: String, lines: Array): _go_on("", outcome, PackedStringArray(lines)))
	# THE FORGE-BELL — through `Events.page_choices` too, so a choice drawn for each hero is a button per hero.
	for raw in ([] if playing else Events.page_choices(Run, page)):
		var choice: Dictionary = Events.reveal_choice(Run, raw)
		var now: Dictionary = Events.choice_now(Run, choice)
		var btn := Button.new()
		btn.text = String(now["label"])
		btn.custom_minimum_size = Vector2(680, 46)
		var req: Dictionary = now.get("requires", {})
		var fail := Events.failed_reason(Run, req)
		# THE ICE-LOCKED CARAVAN — a choice marked `hide_unmet` is not drawn while it is closed (a core rune's own way).
		if fail != "" and bool(now.get("hide_unmet", false)):
			btn.free()
			continue
		if fail != "":
			btn.disabled = true
			btn.tooltip_text = fail
		else:
			btn.pressed.connect(Music.click)
			btn.pressed.connect(_choose.bind(choice))
		vbox.add_child(btn)
		# feat/event-ossuary — a treatment a relic bars (the Silt Crown, `Run.treat_barred`) is drawn greyed with the reason
		# under it, naming the relic: never silently hidden, and not only in the hover.
		if fail != "" and fail == Run.treat_barred():
			var bar := Label.new()
			bar.text = "Unavailable: %s" % fail
			bar.add_theme_font_size_override("font_size", 13)
			bar.add_theme_color_override("font_color", Color(0.78, 0.6, 0.66))
			bar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bar.set_meta("treat_barred", true)
			vbox.add_child(bar)

	var status := Label.new()
	status.text = "Gold: %d" % Run.gold
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_color", Color(0.75, 0.72, 0.65))
	status.position = Vector2(0, 830)
	status.size = Vector2(1536, 20)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(status)
	if st.has("duel"):
		# A duel quit mid-fight comes back as a loss; one quit after it ended, as its result (`duel_quit_result`).
		var quit := MiniGames.duel_quit_result(Run)
		if quit.is_empty():
			_open_duel()
		else:
			_on_duel_finished.call_deferred(quit)


func _choose(choice: Dictionary) -> void:
	if _resolved:
		return
	_resolved = true
	var lines := PackedStringArray()
	# BATCH LC — applied as the Decay makes it, the figure the button showed.
	for fx in Events.choice_now(Run, choice).get("effects", []):
		var line := Events.apply(Run, fx)
		if line != "":
			lines.append(line)
	# feat/event-oath-stone — an oath the choice broke (a wound treated under the Oath of the Scarred) says so here.
	var os_news := Oaths.take_news(Run)
	if os_news != "":
		lines.append(os_news)
	_go_on(Events.next_step(Run, Run.pending_event, choice), String(choice.get("outcome", "")), lines)


# THE EVENT ENGINE — after a choice: a node pick put up by `schedule`, the next page, or the end. A pick waits with the
# page it leads to (`then`) and the outcome it will show. Every page turn saves, so a quit resumes on it.
func _go_on(next: String, outcome: String, lines: PackedStringArray) -> void:
	var st := Events.session(Run, Run.pending_event)
	# A `fight` the choice decided: the event waits for the win (`Run.start_event_fight`), straight into the battle — an
	# event's fight offers no bargain.
	if st.has("fight") and Run.start_event_fight(outcome, Array(lines)):
		Run.save_run()
		get_tree().change_scene_to_file("res://scenes/battle.tscn")
		return
	# THE MINI-GAMES — a sequence waits with the page it leads to; a duel names its own pages by its result.
	if st.has("press") and not (st["press"] as Dictionary).has("then"):
		st["press"]["then"] = next
		st["prev"] = {"outcome": outcome, "lines": Array(lines)}
		Run.save_run()
		_redraw()
		return
	if st.has("duel"):
		st["prev"] = {"outcome": outcome, "lines": Array(lines)}
		Run.save_run()
		_redraw()
		return
	if st.has("choose") and not st.has("then"):
		st["then"] = next
		st["prev"] = {"outcome": outcome, "lines": Array(lines)}
		Run.save_run()
		_redraw()
		return
	if next != "":
		st["step"] = next
		st["prev"] = {"outcome": outcome, "lines": Array(lines)}
		Run.save_run()
		_redraw()
		return
	Run.pending_event = ""
	Run.event_state = {}
	Run.save_run()
	_show_outcome(outcome, lines)


func _redraw() -> void:
	for child in get_children():
		child.queue_free()
	_resolved = false
	_bar = null
	_press_btn = null
	_stop_btn = null
	_duel = null
	_draw_screen()


# ── THE MINI-GAMES ───────────────────────────────────────────────────────────────────────────────────────────────────

# The press bar on the page: which press this is, the grades so far, the bar, and Press / Stop.
func _draw_press(vbox: VBoxContainer) -> void:
	var p := MiniGames.press(Run)
	var cfg: Dictionary = p.get("cfg", {})
	var done := int(p.get("done", 0))
	var head := Label.new()
	head.text = "%s %d of %d" % [String(cfg.get("press_label", "Press")), done + 1, MiniGames.press_total(Run)]
	head.add_theme_font_size_override("font_size", 18)
	head.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.set_meta("press_head", true)
	vbox.add_child(head)
	if done > 0:
		var so_far := Label.new()
		so_far.text = "So far: " + MiniGames.grade_words(p.get("grades", []))
		so_far.add_theme_font_size_override("font_size", 15)
		so_far.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
		so_far.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		so_far.set_meta("press_grades", true)
		vbox.add_child(so_far)
	var holder := CenterContainer.new()
	vbox.add_child(holder)
	_bar = PressBar.new()
	_bar.graded.connect(_on_press_graded)
	holder.add_child(_bar)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	vbox.add_child(row)
	_press_btn = Button.new()
	_press_btn.text = "%s  (Space)" % String(cfg.get("press_label", "Press"))
	_press_btn.custom_minimum_size = Vector2(330, 46)
	_press_btn.set_meta("press_go", true)
	_press_btn.pressed.connect(Music.click)
	_press_btn.pressed.connect(_press_start)
	row.add_child(_press_btn)
	_stop_btn = Button.new()
	_stop_btn.text = String(cfg.get("stop_label", "Stop here"))
	_stop_btn.custom_minimum_size = Vector2(330, 46)
	_stop_btn.set_meta("press_stop", true)
	_stop_btn.pressed.connect(Music.click)
	_stop_btn.pressed.connect(_press_stop)
	row.add_child(_stop_btn)


# The bar starts its sweep at this press's speed; Space or a click on the bar grades it.
func _press_start() -> void:
	if _bar == null or _bar.active or _resolved:
		return
	_press_btn.disabled = true
	_stop_btn.disabled = true
	_press_btn.text = "SPACE or CLICK!"
	_bar.sweep(MiniGames.next_profile(Run))


func _on_press_graded(grade: String) -> void:
	var lines := MiniGames.press_record(Run, grade)
	var st := Events.session(Run, Run.pending_event)
	st["prev"] = {"outcome": "%s!" % grade.capitalize(), "lines": Array(lines)}
	Run.save_run()
	if MiniGames.press_over(Run):
		_press_end(lines)
	else:
		_redraw()


func _press_stop() -> void:
	if _bar == null or _bar.active or _resolved:
		return
	_press_end(PackedStringArray())


func _press_end(lines: PackedStringArray) -> void:
	_resolved = true
	var grades: Array = MiniGames.press(Run).get("grades", [])
	var said := "%s: %s" % [String((MiniGames.press(Run).get("cfg", {}) as Dictionary).get("press_label", "Press")),
		MiniGames.grade_words(grades)] if not grades.is_empty() else "You stop before the first."
	_go_on(MiniGames.press_finish(Run, Run.pending_event), said, lines)


# The duel screen over the page; its result names the page the event goes to.
func _open_duel() -> void:
	_duel = DuelScreen.new()
	_duel.setup(Run, String(MiniGames.duel(Run).get("champion", "")))
	_duel.z_index = 50
	_duel.finished.connect(_on_duel_finished)
	add_child(_duel)


func _on_duel_finished(result: Dictionary) -> void:
	if _resolved:
		return
	_resolved = true
	var out := MiniGames.duel_finish(Run, Run.pending_event, result)
	var said: String = {"won": "The duel is won.", "lost": "The duel is lost."}.get(String(result.get("outcome", "")),
		"You walk away from the duel.")
	if bool(result.get("quit", false)):
		said = "The duel was left mid-fight, and is lost."
	_go_on(String(out["next"]), said, out["lines"])


# RIDGE WATCH — the watch: the camp's name and distance, then each body with its first move, then the opening order. Left
# of the page panel, which a scouting page moves right and widens (48 px margins either side of the 1536 x 864 frame).
const WATCH_POS := Vector2(48, 168)
const WATCH_WIDTH := 360
const SCOUT_PAGE_POS := Vector2(432, 168)
const SCOUT_PAGE_WIDTH := 1056


func _draw_watch() -> void:
	var lines := RidgeWatch.watch_lines(Run)
	var box := PanelContainer.new()
	box.position = WATCH_POS
	box.custom_minimum_size = Vector2(WATCH_WIDTH, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.08, 0.85)
	sb.border_color = Color(0.55, 0.45, 0.3)
	sb.set_border_width_all(1)
	sb.set_content_margin_all(12)
	box.add_theme_stylebox_override("panel", sb)
	box.set_meta("ridge_watch", true)
	add_child(box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	box.add_child(col)
	for i in lines.size():
		var ln := Label.new()
		ln.text = lines[i]
		ln.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ln.custom_minimum_size = Vector2(WATCH_WIDTH - 24, 0)
		ln.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if i == 0 else HORIZONTAL_ALIGNMENT_LEFT
		ln.add_theme_font_size_override("font_size", 16 if i == 0 else 15)
		ln.add_theme_color_override("font_color", Color(0.95, 0.82, 0.55) if i == 0 else Color(0.82, 0.8, 0.74))
		col.add_child(ln)


# The nodes ahead a `schedule {at: "choose"}` offers, one button each: the event comes due on the one taken.
func _draw_node_pick(vbox: VBoxContainer, pick: Dictionary) -> void:
	var ask := Label.new()
	ask.text = "Choose where on the road ahead this will find the heroes again."
	ask.add_theme_font_size_override("font_size", 15)
	ask.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(ask)
	for opt in pick.get("options", []):
		var btn := Button.new()
		btn.text = "%d steps ahead: %s" % [int(opt["slot"]) - Run.slot_idx, String(opt["type"]).capitalize()]
		btn.custom_minimum_size = Vector2(680, 40)
		btn.pressed.connect(Music.click)
		btn.pressed.connect(_pick_node.bind(String(pick.get("event", "")), int(opt["slot"]), int(opt["node"])))
		vbox.add_child(btn)


func _pick_node(ev: String, slot: int, node: int) -> void:
	if _resolved:
		return
	_resolved = true
	var st := Events.session(Run, Run.pending_event)
	Run.schedule_at_node(ev, slot, node)
	var prev: Dictionary = st.get("prev", {})
	var then := String(st.get("then", ""))
	st.erase("choose")
	st.erase("then")
	st.erase("prev")
	var lines := PackedStringArray()
	for ln in prev.get("lines", []):
		lines.append(String(ln))
	_go_on(then, String(prev.get("outcome", "")), lines)


func _show_outcome(outcome: String, lines: PackedStringArray) -> void:
	for child in get_children():
		child.queue_free()
	_resolved = false
	_outcome_shown = true
	var bg := ColorRect.new()
	bg.size = Vector2(1536, 864)
	bg.color = Color(0.08, 0.06, 0.10)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)
	var text := Label.new()
	text.text = outcome
	text.add_theme_font_size_override("font_size", 19)
	text.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(text)
	if not lines.is_empty():
		var fx_label := Label.new()
		fx_label.text = "\n".join(lines)
		fx_label.add_theme_font_size_override("font_size", 16)
		fx_label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.6))
		fx_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox.add_child(fx_label)
	var btn := Button.new()
	btn.text = "Continue"
	btn.custom_minimum_size = Vector2(240, 44)
	btn.pressed.connect(Music.click)
	# Batch BK: the event is a map node now, so leaving is nearly always the
	# map — but the bargain's bought merchant can still be pending, so the run
	# is still asked rather than assumed.
	btn.pressed.connect(_leave)
	vbox.add_child(btn)

# BATCH KI §2 — ESCAPE LEAVES, AS THE SCREEN's OWN WAY OUT DOES (the designer's word: *"I want to be able to return to the
# map screen from the trade, smith, ???, and character stats screen by pressing escape"*). One key, through the one door the
# screen's leave button already uses, so nothing it saves or asks is skipped. On the outcome it is Continue. On the choice it takes the walk-away — the choice
# that does nothing, through `_choose` as its button would — and leaves; an event with no walk-away and one choice takes that
# one, as there is nothing else to do there; an event with no walk-away and several choices waits for one.
func _unhandled_input(event: InputEvent) -> void:
	# THE MINI-GAMES — Space starts the next press while the bar waits (the bar itself grades a running sweep).
	if _bar != null and not _bar.active and not _resolved and event is InputEventKey and event.pressed \
			and not event.is_echo() and (event as InputEventKey).keycode == KEY_SPACE:
		get_viewport().set_input_as_handled()
		_press_start()
		return
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	get_viewport().set_input_as_handled()
	if _outcome_shown:
		_leave()
		return
	# THE MINI-GAMES — Escape stops a sequence between presses; a duel is left by its own walk-away.
	if _duel != null:
		return
	if _bar != null:
		_press_stop()
		return
	var choice := _walk_away()
	if choice.is_empty() or _resolved:
		return
	_choose(choice)
	# THE EVENT ENGINE — a walk-away that turns a page stays on the event.
	if _outcome_shown:
		_leave()


# The choice Escape takes on the choice page: the first open one marked `walk_away`, else the first that does nothing and is
# open, or the only one.
func _walk_away() -> Dictionary:
	# THE EVENT ENGINE — the page the event stands on; a node pick has no walk-away.
	var st := Events.session(Run, Run.pending_event)
	if st.has("choose"):
		return {}
	var choices: Array = Events.page_choices(Run, Events.step_cfg(Run.pending_event, String(st.get("step", ""))))
	# THE STRANGER'S THREAD — a choice marked `walk_away` is the walk-away though it does something: the Meeting's Walk on
	# ends the thread (the designer, 21 Dec) and is still the way past the stranger.
	for c in choices:
		if bool((c as Dictionary).get("walk_away", false)) \
				and Events.failed_reason(Run, Events.choice_now(Run, c).get("requires", {})) == "":
			return Events.reveal_choice(Run, c)
	# THE ICE-LOCKED CARAVAN — a choice that does nothing and ENDS the event is the walk-away first; a page whose
	# do-nothing choices only turn pages (the caravan's crates) is left by its own leave, not by its first crate.
	for c in choices:
		if (c as Dictionary).get("effects", []).is_empty() and String((c as Dictionary).get("next", "")) == "" \
				and Events.failed_reason(Run, Events.choice_now(Run, c).get("requires", {})) == "":
			return Events.reveal_choice(Run, c)
	for c in choices:
		if (c as Dictionary).get("effects", []).is_empty() \
				and Events.failed_reason(Run, Events.choice_now(Run, c).get("requires", {})) == "":
			return Events.reveal_choice(Run, c)
	if choices.size() == 1 and Events.failed_reason(Run, Events.choice_now(Run, choices[0]).get("requires", {})) == "":
		# THE STRANGER'S THREAD — as the button would take it: revealed, so a choice's `effects_if` is the one applied (the
		# Reckoning's one choice does all its work there).
		return Events.reveal_choice(Run, choices[0])
	return {}


func _leave() -> void:
	# Batch BK: the event is a map node now, so leaving is nearly always the
	# map — but the bargain's bought merchant can still be pending, so the run
	# is still asked rather than assumed.
	var next := Run.next_after_scene()
	Run.save_run()
	get_tree().change_scene_to_file(next)
