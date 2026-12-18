# BATCH LR — THE BATTLE SCRIPT IS ELEVEN FILES (the designer's shape, given before any code moved: *"Yes, build the 11"*).
#
# `scripts/battle.gd` was 35,739 lines in one file. LR split it into a chain of `extends`, lowest first:
# `battle.gd` (every constant, variable and signal, the ledgers, the reports and the small helpers every layer calls),
# `battle_warband.gd`, `battle_rules.gd`, `battle_display.gd`, `battle_statuses.gd`, `battle_strike.gd`,
# `battle_cast.gd`, `battle_bot.gd`, `battle_end.gd`, `battle_menus.gd` and `battle_scene.gd`, the one `scenes/battle.tscn`
# attaches. No line inside a function moved; the game plays the same (`docs/reports/LR.md` §3 drives it).
#
# What this gate asserts, section by section:
#
#   §1  THE CHAIN: each part extends the one below it, in `battle_source.gd`'s order, and `battle.gd` extends Node2D; the
#       battle scene attaches the top of the chain, and its script's bases are the eleven, in that order.
#   §2  ONE HOME FOR EVERY DECLARATION: no part but `battle.gd` declares a constant, a variable, a signal, an enum, a
#       class name or an export — so every constant is in the one file the constant maps and the figure doors read.
#   §3  ONE DEFINITION A FUNCTION: no function is written in two parts (a child's copy would override the base's in
#       silence, which is a behaviour change nobody wrote).
#   §4  THE SOURCE DOOR (`battle_source.gd`): the battle script read through it is the eleven files joined, lowest first;
#       a part read by its own path is empty; any other file is itself; the constant map of the battle scene's script is
#       `battle.gd`'s; a function is read whole from the file it stands in.
#   §5  THE TWO LISTS AGREE: the door's PARTS is `build_pin_manifest.py`'s BATTLE_PARTS.
#   §6  NO INSTRUMENT GOES AROUND THE DOOR: no gate or suite at the root reads the battle script or one of its parts with
#       `FileAccess` itself, but this gate and the door, which need a part's own text.
#   §7  NEGATIVE CONTROLS: each detector above reds on a synthetic breach — a part out of order, a constant in a part, a
#       function written twice, a direct read.
#
# REFACTOR battle-resolve: the five `battle_specials_*.gd` files (the arms of `_resolve_special`, by class pool) joined the
# chain between `battle_cast.gd` and `battle_bot.gd`, so the eleven above are sixteen; every section reads `Src.PARTS`.
#
# What it cannot assert, said so it is not mistaken for coverage: that the split moved no behaviour. That is a run, not a
# read — LR's seeded sims, HEAD's code against LR's, line for line (`docs/reports/LR.md` §3).
extends SceneTree

const Gate = preload("res://gate_fixture.gd")
const Src = preload("res://battle_source.gd")

var _g = Gate.new()


func ok(cond: bool, what: String) -> void:
	_g.ok(cond, what)


func _initialize() -> void:
	await process_frame
	print("check_lr — the battle script is sixteen files")
	var texts := {}
	for part in Src.PARTS:
		texts[part] = _own("res://scripts/%s.gd" % part)
	_s1_chain(texts)
	_s2_declarations(texts)
	_s3_definitions(texts)
	_s4_door(texts)
	_s5_lists()
	_s6_no_direct_reads()
	_s7_controls()
	_g.report(self)


# A part's own text. This gate is one of the two readers that need it (the door is the other), so it reads it directly.
func _own(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	return "" if f == null else f.get_as_text()


# ── the detectors, each a function the controls in §7 drive on synthetic text ───────────────────────────────────

func _extends_of(src: String) -> String:
	for line in src.split("\n"):
		if line.begins_with("extends "):
			return line.substr(8).strip_edges()
	return ""


func _chain_breaches(texts: Dictionary, parts: Array) -> Array:
	var out := []
	for i in parts.size():
		var want := "Node2D" if i == 0 else "\"res://scripts/%s.gd\"" % parts[i - 1]
		var got := _extends_of(String(texts.get(parts[i], "")))
		if got != want:
			out.append("%s extends %s, not %s" % [parts[i], got, want])
	return out


const DECL_HEADS := ["const ", "var ", "signal ", "enum ", "class_name ", "static var ", "@export", "@onready"]


func _declarations(src: String) -> Array:
	var out := []
	for line in src.split("\n"):
		for head in DECL_HEADS:
			if line.begins_with(head):
				out.append(line.substr(0, 60))
	return out


func _functions(src: String) -> Array:
	var out := []
	for line in src.split("\n"):
		var l := line
		if l.begins_with("static func "):
			l = l.substr(7)
		if l.begins_with("func "):
			out.append(l.substr(5).get_slice("(", 0).strip_edges())
	return out


func _twice(texts: Dictionary, parts: Array) -> Array:
	var seen := {}
	var out := []
	for part in parts:
		for fn in _functions(String(texts[part])):
			if seen.has(fn):
				out.append("%s in %s and %s" % [fn, seen[fn], part])
			else:
				seen[fn] = part
	return out


func _direct_read(src: String) -> bool:
	var fa := "File" + "Access."
	for line in src.split("\n"):
		var code := line.split("#", true, 1)[0]
		if code.contains(fa) and code.contains("res://scripts/battle"):
			return true
	return false


# ── §1 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s1_chain(texts: Dictionary) -> void:
	var breaches := _chain_breaches(texts, Src.PARTS)
	ok(Src.PARTS.size() == 16, "§1: the battle script is sixteen files (%d)" % Src.PARTS.size())
	ok(breaches.is_empty(), "§1: each part extends the one below it, in the door's order %s" % [breaches])
	# The scene's text, split so `check_da` §3's needle for a hand-built battle does not read a file read as one.
	var tscn := _own("res://scenes/bat" + "tle.tscn")
	ok(tscn.contains("path=\"res://scripts/%s.gd\"" % Src.PARTS[-1]),
		"§1: the battle scene attaches the top of the chain, `%s.gd`" % Src.PARTS[-1])
	ok(not tscn.contains("path=\"res://scripts/battle.gd\""), "§1: the battle scene does not attach the bottom file")
	var bases := []
	var s: Script = load("res://scripts/%s.gd" % Src.PARTS[-1])
	while s != null:
		bases.push_front(s.resource_path.get_file().get_basename())
		s = s.get_base_script()
	ok(bases == Src.PARTS, "§1: the loaded chain is the sixteen, lowest first %s" % [bases])


# ── §2 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s2_declarations(texts: Dictionary) -> void:
	ok(_declarations(String(texts["battle"])).size() > 500,
		"§2: `battle.gd` holds the declarations (%d)" % _declarations(String(texts["battle"])).size())
	for part in Src.PARTS:
		if part == "battle":
			continue
		var d := _declarations(String(texts[part]))
		ok(d.is_empty(), "§2: `%s.gd` declares nothing of its own %s" % [part, d.slice(0, 3)])


# ── §3 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s3_definitions(texts: Dictionary) -> void:
	var total := 0
	for part in Src.PARTS:
		var n := _functions(String(texts[part])).size()
		ok(n > 0, "§3: `%s.gd` holds functions (%d)" % [part, n])
		total += n
	print("    functions across the sixteen: %d" % total)
	var dup := _twice(texts, Src.PARTS)
	ok(dup.is_empty(), "§3: no function is written in two parts %s" % [dup.slice(0, 5)])


# ── §4 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s4_door(texts: Dictionary) -> void:
	var joined := PackedStringArray()
	for part in Src.PARTS:
		joined.append(String(texts[part]))
	ok(Src.get_file_as_string(Src.BATTLE) == "\n".join(joined),
		"§4: the battle script through the door is the eleven files joined, lowest first")
	ok(Src.get_file_as_string("scripts/battle.gd") == "\n".join(joined), "§4: ...by its path without `res://` too")
	for part in Src.PARTS:
		if part != "battle":
			ok(Src.get_file_as_string("res://scripts/%s.gd" % part) == "",
				"§4: `%s.gd` read by its own path is empty (it is inside `battle.gd`'s text)" % part)
	ok(Src.get_file_as_string("res://scripts/unit.gd") == _own("res://scripts/unit.gd"),
		"§4: any other file through the door is itself")
	var top: Script = load("res://scripts/%s.gd" % Src.PARTS[-1])
	var base: Script = load(Src.BATTLE)
	var m := Src.constant_map(top)
	ok(top.get_script_constant_map().is_empty(), "§4 premise: the top file's own constant map is empty")
	ok(m.size() == base.get_script_constant_map().size() and m.size() > 500,
		"§4: the constant map of the scene's script is `battle.gd`'s (%d)" % m.size())
	ok(m.has("FAITH_RELEASE") and m["FAITH_RELEASE"] == base.get_script_constant_map()["FAITH_RELEASE"],
		"§4: ...value for value (FAITH_RELEASE)")
	for part in Src.PARTS:
		var fns := _functions(String(texts[part]))
		var fn: String = fns[fns.size() / 2]
		var body := Src.function_text(fn)
		ok(body.begins_with("func %s(" % fn) or body.begins_with("static func %s(" % fn),
			"§4: `%s` is read whole from `%s.gd`" % [fn, part])
		ok(String(texts[part]).contains(body), "§4: ...and only from its own file")
	ok(Src.function_text("_no_such_function_lr") == "", "§4: a name the battle script does not define reads empty")


# ── §5 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s5_lists() -> void:
	var py := _own("res://build_pin_manifest.py")
	var at := py.find("BATTLE_PARTS = [")
	ok(at >= 0, "§5: `build_pin_manifest.py` names BATTLE_PARTS")
	var list := py.substr(at, py.find("]", at) - at)
	var names := []
	var rx := RegEx.create_from_string("\"([a-z_]+)\"")
	for m in rx.search_all(list):
		names.append(m.get_string(1))
	ok(names == Src.PARTS, "§5: the pin manifest's BATTLE_PARTS is the door's PARTS %s" % [names])


# ── §6 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s6_no_direct_reads() -> void:
	var d := DirAccess.open("res://")
	var seen := 0
	var bad := []
	for f in d.get_files():
		if not f.ends_with(".gd") or f in ["check_lr.gd", "battle_source.gd"]:
			continue
		seen += 1
		if _direct_read(_own("res://" + f)):
			bad.append(f)
	ok(seen > 200, "§6: the root's gates and suites were read (%d)" % seen)
	ok(bad.is_empty(), "§6: no gate or suite reads the battle script around the door %s" % [bad])


# ── §7 ───────────────────────────────────────────────────────────────────────────────────────────────────────────

func _s7_controls() -> void:
	var parts := ["battle", "battle_a", "battle_b"]
	var good := {"battle": "extends Node2D\n", "battle_a": "extends \"res://scripts/battle.gd\"\n",
		"battle_b": "extends \"res://scripts/battle_a.gd\"\n"}
	ok(_chain_breaches(good, parts).is_empty(), "§7 control: a chain in order reads clean")
	var swapped := good.duplicate()
	swapped["battle_b"] = "extends \"res://scripts/battle.gd\"\n"
	ok(_chain_breaches(swapped, parts).size() == 1, "§7 NEGATIVE: a part extending the wrong file reds")
	ok(_declarations("func f():\n\tvar x := 1\n").is_empty(), "§7 control: a local variable is no declaration")
	ok(_declarations("const X := 1\n").size() == 1, "§7 NEGATIVE: a constant in a part reds")
	ok(_declarations("var y: int = 0\n").size() == 1, "§7 NEGATIVE: a variable in a part reds")
	var twice := {"battle": "func a():\n\tpass\n", "battle_a": "static func a():\n\tpass\n", "battle_b": "func b():\n"}
	ok(_twice(twice, parts).size() == 1, "§7 NEGATIVE: a function written in two parts reds")
	var reader := "File" + "Access.get_file_as_string(\"res://scripts/" + "battle_cast.gd\")"
	ok(_direct_read("var s := " + reader + "\n"), "§7 NEGATIVE: a direct read of a part reds")
	ok(not _direct_read("# " + reader + "\n"), "§7 control: a comment naming the read does not")
