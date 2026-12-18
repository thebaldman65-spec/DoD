extends RefCounted
# BATCH LR — THE BATTLE SCRIPT IS ELEVEN FILES, AND AN INSTRUMENT READS IT AS ONE TEXT, THROUGH THIS DOOR.
#
# `scripts/battle.gd` was split at LR, by the designer's shape, into a chain of `extends`: `battle.gd` (every constant,
# variable and signal, the ledgers and the reports) at the bottom, `battle_scene.gd` (the script `scenes/battle.tscn`
# attaches) at the top, and nine files between. Nothing inside a function moved, so a needle a gate pins into
# `battle.gd` is still in the battle script: it is in one of its eleven files.
#
# **SO `get_file_as_string("res://scripts/battle.gd")` IS THE ELEVEN FILES JOINED, LOWEST FIRST**, and every gate and suite reads the
# battle script through here: LR replaced each `FileAccess.get_file_as_string(` with
# `preload("res://battle_source.gd").get_file_as_string(`, one for one, so no line of any instrument moved, and the
# name the pin manifest and `check_ed` find a read by is still the name they find. **A PART READ BY ITS OWN PATH IS EMPTY**: its text is already inside `battle.gd`'s,
# and a sweep that walks `scripts/` and reads every file would otherwise see the battle script twice. Every other path
# is the file, as `FileAccess.get_file_as_string` reads it.
#
# **A gate that needs one part's own text reads it with `FileAccess` directly, and says why.** `build_pin_manifest.py`
# reads the battle script the same way (`BATTLE_PARTS` there is this list), and `check_lr` holds the two lists equal
# and holds this list to the chain the files themselves declare.
#
# **REFACTOR battle-resolve — AND SIXTEEN SINCE.** The arms of `_resolve_special`'s `match ab.special:` moved, each whole and
# two tabs shallower, into functions `_special_<name>` in five files by class pool, `battle_specials_warrior.gd` to
# `battle_specials_enemy.gd`, which sit between `battle_cast.gd` and `battle_bot.gd`; `SPECIAL_ARMS` (battle.gd) names each.

const BATTLE := "res://scripts/battle.gd"
const PARTS := ["battle", "battle_warband", "battle_rules", "battle_display", "battle_statuses", "battle_strike",
	"battle_cast", "battle_specials_warrior", "battle_specials_mage", "battle_specials_cleric", "battle_specials_hunter",
	"battle_specials_enemy", "battle_bot", "battle_end", "battle_menus", "battle_scene"]


static func get_file_as_string(path: String) -> String:
	var p := path if path.begins_with("res://") else "res://" + path
	if p == BATTLE:
		var out := PackedStringArray()
		for part in PARTS:
			out.append(FileAccess.get_file_as_string("res://scripts/%s.gd" % part))
		return "\n".join(out)
	for part in PARTS:
		if part != "battle" and p == "res://scripts/%s.gd" % part:
			return ""
	return FileAccess.get_file_as_string(path)


# **AND A SCRIPT's CONSTANTS ARE ITS OWN AND EVERY FILE's BELOW IT.** `get_script_constant_map()` lists the constants a
# file declares and none it inherits, so on the battle node — whose script is `battle_scene.gd` since LR — it lists none:
# they are all `battle.gd`'s. An instrument asks this instead, which walks the chain lowest first; a script that extends
# nothing of the game's reads exactly what `get_script_constant_map()` reads. (`node.CONST` and `Script.CONST` already
# reach an inherited constant: only the map is a file's own.)
static func constant_map(script: Script) -> Dictionary:
	var chain: Array = []
	var s := script
	while s != null:
		chain.push_front(s)
		s = s.get_base_script()
	var out := {}
	for c in chain:
		out.merge((c as Script).get_script_constant_map(), true)
	return out


# **AND A WINDOW BETWEEN TWO FUNCTIONS IS NO LONGER A REGION OF ONE FILE.** A gate that took the text from `func A` to
# `func B` read the functions that stood between them in the one file; since LR the two can sit in two files, and the
# window would take everything between. Such a gate names the functions it means and reads each here: the text from
# its `func` line to the next top-level `func` or `static func` of its own file, or to that file's end. A name the
# battle script does not define reads "".
static func function_text(fn_name: String) -> String:
	var out := _function_text_own(fn_name)
	for piece in composed_of(fn_name):
		out += "\n" + _function_text_own(String(piece))
	return out


# **REFACTOR battle-resolve — A FUNCTION WHOSE BODY WAS MOVED INTO PIECES IS READ AS ITSELF AND ITS PIECES, IN ORDER.**
# `_resolve_special`'s arms were its text, one `match` arm each, until they moved whole into `_special_<name>` functions in
# the five `battle_specials_*.gd` files; a gate that asks for `_resolve_special`'s text is asking for the code that resolves
# a special, so it reads the dispatcher and then every arm `SPECIAL_ARMS` names, in the order the arms stood in the match.
# This lists the pieces; `function_text` here and `Gate.fn_body` join them. A function not split reads only itself.
# `_resolve` is read the same way since its stages (below).
static func composed_of(fn_name: String) -> Array:
	if fn_name == "_resolve_special":
		return (load(BATTLE) as Script).get_script_constant_map()["SPECIAL_ARMS"].values()
	# AND `_resolve` HANDS ITS CAST TO STAGES, each a function called with the cast's `ResolveCtx` (`_resolve_cost(ctx)`), in
	# the order the cast runs: its pieces are those, in the order its code calls them, a stage that calls stages of its own
	# (the blow, which hands on to the strike's five) followed by them — which is the order their lines stood in `_resolve`.
	var out: Array = []
	var rx := RegEx.create_from_string("\\b(_\\w+)\\(ctx\\)")
	for line in _function_text_own(fn_name).split("\n"):
		if line.strip_edges().begins_with("#"):
			continue
		for m in rx.search_all(line):
			var piece := m.get_string(1)
			if piece != fn_name and not out.has(piece):
				out.append(piece)
				out.append_array(composed_of(piece))
	return out


# **AND THE OTHER WAY ROUND: A PIECE IS COUNTED AS THE FUNCTION IT WAS MOVED OUT OF.** A census keyed by function names a
# site by the function it stood in when it was taken, and a site in an arm of `_resolve_special` stood in
# `_resolve_special`. A gate that walks the battle's lines and names each line's function asks here what the function
# was: `{piece: whole}` for every piece of every function in `WHOLES`, so a walk says `owners.get(name, name)`.
const WHOLES := ["_resolve_special", "_resolve"]


static func piece_owners() -> Dictionary:
	var out := {}
	for whole in WHOLES:
		for piece in composed_of(whole):
			out[String(piece)] = whole
	return out


static func _function_text_own(fn_name: String) -> String:
	for part in PARTS:
		var src := FileAccess.get_file_as_string("res://scripts/%s.gd" % part)
		var at := -1
		for head in ["\nfunc %s(" % fn_name, "\nstatic func %s(" % fn_name]:
			at = src.find(head)
			if at >= 0:
				break
		if at < 0:
			continue
		at += 1
		var stop := src.length()
		for head in ["\nfunc ", "\nstatic func "]:
			var n := src.find(head, at + 1)
			if n >= 0 and n < stop:
				stop = n
		return src.substr(at, stop - at)
	return ""
