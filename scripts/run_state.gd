# Run-level state (autoload "Run"): the party, shared inventory, and the
# run's generated zone map. Persists across scene switches within one run.
extends Node
# THE DEBT-TAKER (feat/event-debt-taker) — the ledger of the run's debts, reached by preload.
const Debts := preload("res://scripts/debts.gd")
# RIDGE WATCH (feat/event-ridge-watch) — a raided elite's hunt, moved at each step (`advance`), reached by preload.
const RidgeWatch := preload("res://scripts/ridge_watch.gd")
# BATCH MA — TRADE IN: an ability or a rune given up at the Peddler for one of three (`trade_in.gd`), reached by preload.
const TradeIn := preload("res://scripts/trade_in.gd")

# BATCH BK: A RUN IS A BRANCHING MAP AGAIN — 3 zones x 16 slots + 1 = 49
# encounters, the slot after the third zone's boss being the end boss. (§1 says 49; 3 x 16
# is 48, and the brief's own "was 36" was 3 x 12 by the same construction, so
# the slip is in the brief and the figure everywhere here was 48.)
# Batch AN deleted the OLD
# branching generator and put a LINE in its place; this is not that generator
# coming back. What AN deleted guaranteed routes (`_ensure_key_route` /
# `_route_satisfied` / `_guarantee_inbound`) and carried an edge-column
# adjacency rule whose comment said 70% and whose code did 53% — it needed
# deleting, not fixing. The mechanism here is the opposite one: NOTHING is
# guaranteed on a route, and commitment comes from SPARSE NON-CROSSING
# GEOMETRY rather than from a rule. A step down a row forecloses the corridor
# above it for two to four columns because no edge climbs back fast enough.
#
# THE SHAPE (§1): slots 1-7 branch three wide, slot 8 is the mini-boss and
# every path converges on it, slots 9-15 branch again, slot 16 is the zone
# boss. 14 branching columns x 3 rows = 42 node positions; pruning takes a
# few of them out, so a column is 2 or 3 wide and the real mean is ~39.7.
const SLOTS_PER_ZONE := 16
const ROWS := 3
const MINI_SLOT := 7        # 0-based: the mini-boss, where the first half converges
const BOSS_SLOT := SLOTS_PER_ZONE - 1
const BRANCH_COLUMNS := 14  # 1-based columns 1..14; the mini-boss sits between 7 and 8

# BATCH BM §6 — THE FOURTH BOSS. Three ZONE bosses pay a meta talent point
# each; the END BOSS pays a relic and gates the talent tree's tiers. It is
# ONE EXTRA SLOT appended to the FINAL zone only, index SLOTS_PER_ZONE, so
# the run is 3 x 16 + 1 = 49 encounters (BK settled on 48).
# It is FIXED, not drawn from a pool, so it can be learned.
const END_BOSS_SLOT := SLOTS_PER_ZONE
const END_BOSS_KIND := "hollow_crown"

# HOW MANY OF EACH TYPE A ZONE HOLDS (§1). Fights are not listed because
# they are the FILLER: every position no other type claimed is a fight, so
# the four counts below plus the surviving-position count fix the map. A
# route walks 14 of them, which is where §1's expected-walked column comes
# from — 6 elites over 14 columns, one per column, at a mean column width of
# ~2.8, is 6/2.8 = 2.1 elites on a route that does not steer.
const NODE_COPIES := {"elite": 6, "blacksmith": 6, "merchant": 5, "event": 5}

# ══ BATCH HR §3 — NO PEDDLER AND NO SMITH IN THE FIRST NODES OF A RUN (ruled) ══
#
# **THE DESIGNER'S REASON IS THE GOLD: *the player will never have enough*.** A run
# opens with 60 gold and a rune and the smith's first pairing each cost 150; before
# HR the generator put a Peddler in column 1 of a third of all first maps and a smith
# in another third (roomiest first — column 1 is always three wide), and a route
# policy that ranks the smith first met one at node 1 in every run. **The gate is on
# the RUN's first nodes, not every zone's** (ruled): by zone 2 the gold is there. It
# is the constant below, read as columns of the first zone — column c of zone 1 is
# the c-th node a run steps on — and the figure is the measured one
# (`docs/reports/HR.md` §3).
#
# **AND NO EVENT STANDS THERE EITHER (HS §0, ruled on HR §3c's measurement).** The
# generator places events after the trade nodes, roomiest column first, so with the
# trade nodes kept out of the first columns those columns took most of a zone's
# events — and an event pays no gold, which was most of what still left a run short
# of 150 at its first trade node. Kept out too, every run can pay 150 there. **The
# second reason is the better one: the run's first three nodes now teach COMBAT
# before they offer shopping** — fights and elites only. The bargain's bought
# merchant is gated at the same nodes (`roll_offer`).
# `GATED_NODE_TYPES` REPLACES HR's `SHOP_NODE_TYPES` (the two trade kinds), whose one
# reader was the line that now reads this — deleted, not left standing unread.
const SHOP_GATE_NODES := 3
const GATED_NODE_TYPES := ["merchant", "blacksmith", "event"]

# THE TWO GENERATION WEIGHTS, and they are the whole feel of the map.
# Every legal edge-set for a column is enumerated (see _edge_candidates) and
# drawn WEIGHTED — never rejected and re-rolled, because a retry budget is a
# thing that quietly starts failing when the table's shape changes (Batch AN's
# severity floor made the same call). FULL_COVER_WEIGHT favours a step that
# strands no row, so most columns stay 3 wide; BRANCH_WEIGHT favours a step
# with more edges, which is what puts a second option under the player's
# cursor. Raising either one flattens foreclosure — measured at 2.25 columns
# with these, against §2's "two to four".
const FULL_COVER_WEIGHT := 3.0
const BRANCH_WEIGHT := 1.5
# No draw may leave the next column below this. A one-node column is a step
# with no decision on it, and the headline this batch exists to move is
# decisions per run. Guaranteed BY CONSTRUCTION: candidates that would strand
# a column at one node are never in the bag, rather than being rolled and
# thrown back.
const MIN_COLUMN := 2

# All item metadata lives here; battle and map both read it.
#
# BATCH CT §6 — THE FLAT NUMBERS ARE GONE FROM THE THREE THAT HAD THEM. The
# free healing scaled and the paid healing did not: clearing a slot heals
# SLOT_HEAL_PCT (15%) of maximum and heroes gain +2% base HP per win, so a
# flat 40 decayed against the party carrying it while the shop kept charging
# 30 gold. Health and Mana are percentages now and the Bomb rides the same
# +2%-per-win rate the heroes do. Revive (50%) and Defense (+10% armor) were
# already percentages and are UNTOUCHED.
#
# THIS TABLE IS WHERE THESE NUMBERS ARE WRITTEN. Battle and map both
# read it, and both read the constants below rather than repeating a literal,
# so the two can never drift.
const HEALTH_POTION_PCT := 0.20   # of the target's MAXIMUM health
# FLAGGED (§6 asked for the figure to be flagged): 40% of a base 100
# max_resource is the old flat 40 exactly, so a run opens unchanged on
# this one. Every hero starts at max_resource 100 (BattleUnit.max_resource),
# which is what makes the match exact rather than approximate.
const MANA_POTION_PCT := 0.40     # of the target's MAXIMUM resource
const BOMB_BASE_DAMAGE := 50      # unchanged at zero wins, scaled by the rate below
const BOMB_WIN_SCALE := 0.02      # +2% per combat win — the heroes' own rate

const ITEM_IDS := ["health", "mana", "bomb", "revive", "defense",
	"cleanse", "visage", "hourglass"]
const ITEM_INFO := {
	"health": ["Health Potion", "Restores %d%% of one hero's maximum health."
		% [int(round(HEALTH_POTION_PCT * 100))]],
	"mana": ["Mana Potion", "Restores %d%% of one hero's maximum Mana (or Rage)."
		% [int(round(MANA_POTION_PCT * 100))]],
	"bomb": ["Bomb", "Deals %d damage to all enemies, +%d%% per victory this run."
		% [BOMB_BASE_DAMAGE, int(round(BOMB_WIN_SCALE * 100))]],
	"revive": ["Revive Potion", "Revives a fallen hero at 50% HP."],
	"defense": ["Defense Potion", "+10% armor to every living hero for 3 turns."],
	# BATCH CT §4 — the three new ones. All BATTLE ONLY: on the map they sit
	# in the pouch with a disabled button that says why, which is the BOMB's
	# idiom (`_usable_on_map`), not the Defense Potion's (that one is enabled
	# and refuses with a toast on press). The brief called those one pattern;
	# they are two, and the Bomb's is the one that actually reads.
	"cleanse": ["Cleansing Draught",
		"Removes every debuff from one chosen hero. Battle only."],
	"visage": ["Cursed Visage",
		"Hexes every living enemy for the rest of the battle (-15% damage dealt). Battle only."],
	"hourglass": ["Resonating Hourglass",
		"One chosen hero acts next, ahead of the whole queue. Battle only."],
}
# Potions drop more often than the heavy items. BATCH CT §7: `cleanse` joins
# at a LIGHT weight (one entry against the potions' two). The Cursed Visage
# and the Resonating Hourglass are deliberately absent — shop-only, so what
# they cost is what they are worth.
const LOOT_POOL := ["health", "health", "mana", "mana", "bomb", "revive",
	"defense", "cleanse"]
# Batch AN §6: six of each item type, and that is the whole stack. A
# purchase or a drop above the cap is REFUSED with a message rather than
# swallowed — a reward that silently evaporates reads as a bug, and the
# shop must be able to grey the button rather than take the gold.
# BATCH CT keeps this as the DEFAULT and adds per-type exceptions below.
const ITEM_CAP := 6
# BATCH CT §4: the heavy new items carry their own, smaller stack caps.
# Anything absent uses ITEM_CAP.
const ITEM_STACK_CAPS := {"cleanse": 4, "visage": 2, "hourglass": 2}

# ---------- BATCH CT: THE PRICES LIVE HERE, WITH THE REST OF THE ITEM TABLE ----------
#
# They were a `const` in `shop_screen.gd` with a HAND-COPIED MIRROR in
# `run_sim.gd`, and the mirror indexes itself by `ITEM_IDS` — so the day §4
# added three ids the sim became a missing-key crash, which no parse gate can
# see. §6 says this table is the single place the item numbers are written, and
# a price is an item number.
#
# **IT MUST LIVE HERE AND NOT BE `preload`ed FROM `shop_screen.gd`.** That was
# tried and it broke the entire run harness: `shop_screen.gd` names the `Run`
# AUTOLOAD at compile time, autoloads are not registered when a `--script`
# SceneTree compiles its dependency chain, and `run_sim.gd` preloading it took
# `test_run_harness.gd` down with it ("Identifier not found: Run"). Reading a
# const off the autoload's OWN script has no such problem: every consumer
# already holds the run node and reads it at RUNTIME.
#
# The five original prices are unchanged (§7); the three new ones are listings.
const ITEM_PRICES := {"health": 30, "mana": 30, "bomb": 45, "revive": 80,
	"defense": 40, "cleanse": 35, "visage": 100, "hourglass": 90}

# BATCH CT §2 — SELL BACK, AND IT MUST BE A LOSS. An even trade would make the
# shop a free locker: buy everything, park the overflow with the merchant,
# collect it next visit, and the slot cap stops meaning anything at all. Two
# fifths is enough that a wasted purchase is recoverable and not enough that
# round-tripping is a strategy.
const SELL_FRACTION := 0.4
# BATCH HK §3 — AND A RUNE SELLS BACK FOR A THIRD (ruled: 150g bought, 50g sold).
# A third rather than the pouch's two fifths, and for the same reason made
# sharper: **selling is a decision rather than free money**, and the Peddler is
# where a player fixes his luck, since the drop cannot be chosen. Written as the
# fraction and never as the 50 it comes to, so the relation survives a price move.
const RUNE_SELL_FRACTION := 1.0 / 3.0

# ---------- BATCH CT §1: THE POUCH IS SLOTTED ----------
#
# A SLOT HOLDS ONE ITEM TYPE AND ITS WHOLE STACK — six Health Potions are one
# slot, not six. The cap is the design and not a limitation: items cost no
# turn, so until now the shop only ever asked "can you afford it", and the
# answer was yes to everything in reach. A slot cap turns that into WHAT DO
# YOU MAKE ROOM FOR.
#
# THE BRIEF'S NAMED PRECEDENT DOES NOT EXIST. §1 says to follow the rune
# equip-slot ladder "exactly — it already grows 2 -> 3 -> 4 by zone and
# announces each new slot on the zone-victory screen". It does not: Batch AN
# §9 DELETED that ladder and `rune_slots()` has returned a flat 3 ever since,
# with the reason written above it — a growth ladder means a run that dies in
# zone 2 never owns the last slot. There was no announcement to copy either,
# so this batch WRITES one (see battle.gd `_resolve_boss`).
#
# The ladder is still right HERE, and for the opposite reason it was wrong for
# runes: rune slots growing was dilution, because an empty slot is dead weight
# you cannot fill on demand. A pouch slot is filled the moment you reach a
# merchant, so growth is the tradeoff LOOSENING as the party's income does —
# which is the arc, not a dilution of it.
const ITEM_SLOTS_BY_ZONE := [4, 5, 6]

# A STACK FALLING TO ZERO DOES NOT FREE ITS SLOT. The key stays in `items`
# until the type is DISCARDED or SOLD (§2). Otherwise the cap stops binding
# the moment a stack empties — which is exactly when it should be biting —
# and the tradeoff evaporates. This is why every count-of-slots question below
# reads `items.size()` and never "how many types hold a positive count".

var active := false
var specs_chosen := false  # locked in during the pre-run awakening
var gold := 0
# Node scaling: combat victories this run. Heroes gain +2% of base Attack
# and HP per win (linear; applied at battle spawn; never touches armor/
# resists/speed/constitution/crit/block/parry).
var combat_wins := 0

const SAVE_PATH := "user://run_save.bin"

# BATCH FI — THE PLAYER'S PATH IS OPT-IN, AND ONLY THE SHIPPED GAME OPTS IN.
#
# `SAVE_PATH` above is still a `const` and still the player's file, because
# gates read it to MEAN exactly that. What moved is which path the four
# file operations below actually use: `save_path`, a var, the shape
# `Profile.save_path` has had since Batch 40.
#
# **AND NOTHING HAS TO REMEMBER TO SWAP IT.** A target that must remember is a
# target that will forget — that is how twenty-four battery targets came to
# delete a real run in progress, and why a wrapper script was the wrong answer:
# a wrapper is bypassed by running one gate alone, which is exactly how the
# save went missing. The redirect is a property of the PROCESS instead, decided
# once in `_init()` from how the process was launched, so a gate run by hand
# gets the harness path on the same terms as a gate run by the battery.
const TEST_SAVE_PATH := "user://run_save_harness.bin"

var save_path := SAVE_PATH


# **`_init`, NOT `_ready`, AND THAT DISTINCTION WAS MEASURED RATHER THAN
# REASONED.** The first draft did this in `_ready()` and `test_batch_ah` deleted
# a real save straight through it: **some targets do not use the autoload
# at all** — they `load("res://scripts/run_state.gd").new()` and drive the
# instance directly, which is never added to a tree, so `_ready()` never fires
# and the instance kept the player's path. `_init()` runs on `.new()` and on the
# autoload alike, so there is no way to obtain a `Run` that has not decided.
func _init() -> void:
	if save_path_is_harness(OS.get_cmdline_args(),
			String(ProjectSettings.get_setting("application/run/main_scene", ""))):
		save_path = TEST_SAVE_PATH


# **THE ARGUMENTS ARE PASSED IN SO BOTH DIRECTIONS CAN BE ASSERTED.** A
# resolver that reads `OS.get_cmdline_args()` itself can only ever be tested in
# the one process the test happens to run in — which is a harness process, so
# the player's arm would never execute. `check_fi` §3 drives four argvs through
# `argv_is_harness` below and pins two TRUE and two FALSE.
#
# THE THREE SHAPES A NON-PLAYER PROCESS HAS, ALL MEASURED RATHER THAN ASSUMED
# (the engine strips `--headless`, `--path` and `--quit-after` from
# `get_cmdline_args()`; it does not strip these):
#   `--script X.gd`      every suite and every gate the battery runs
#   `res://X.tscn`       the two scene targets, where the scene is NOT the
#                        project's main scene — an explicit launch of the main
#                        scene is a player and is excluded by name
#   a headless display   no player runs headless; a gate run by hand without
#                        `--script` still cannot reach the player's file
# **THE FALSE POSITIVE IS CHEAP AND THE FALSE NEGATIVE IS NOT.** Running a
# single non-main scene from the editor resolves to the harness path, so the
# designer's in-progress run is not offered on that screen; that is visible,
# recoverable and deliberate. The other direction destroys the run.
func save_path_is_harness(args: PackedStringArray, main_scene: String) -> bool:
	return DisplayServer.get_name() == "headless" or argv_is_harness(args, main_scene)


# **SPLIT OUT SO IT CAN BE ASSERTED IN BOTH DIRECTIONS, AND NOT COPIED TO DO
# IT.** Every process that could run the assertion is headless, so the clause
# above short-circuits and the argv reading below would never execute under
# test. The alternative was for the gate to re-implement these six lines
# beside its own assertions, which is the second copy of a helper that this
# project has paid for more than once. `check_fi` §3 calls THIS.
func argv_is_harness(args: PackedStringArray, main_scene: String) -> bool:
	for a in args:
		if a == "--script":
			return true
		if (a.ends_with(".tscn") or a.ends_with(".scn")) and a != main_scene:
			return true
	return false


# BATCH IF §1 — THE READOUT'S STATE FOR THIS RUN, AND IT IS NEVER SAVED. Which file the
# run's fights are appended to (`path`), whether the run began in this process
# (`fresh` — a resumed run appends to the file the pointer names), and how many
# fights it has written. `save_run` names its keys one by one and this is not one
# of them, so the save does not carry a byte of it (IF §1b).
var readout := {}


# Whether a battle in this process writes the readout: the player's own game, unless
# `DOD_READOUT=0`; a harness only when `DOD_READOUT=1` asks (`scripts/readout.gd`).
func readout_wanted() -> bool:
	return bool(load("res://scripts/readout.gd").wanted(
		OS.get_environment("DOD_READOUT"), active, readout_is_player()))


# The player's process is the one whose save path is the player's (`_init`).
func readout_is_player() -> bool:
	return save_path == SAVE_PATH


# BATCH IH §0.2 — A DEBUG ACTION, TOLD TO THE READOUT BY NAME, at the two dispatches that write
# `debug_used` (which stay its only writers). `taken` says where: "on the map" or "in the fight".
# The readout keeps it in `readout` and, once the run's file exists, writes its line at once.
func note_debug(action: String, taken: String) -> void:
	load("res://scripts/readout.gd").note_debug(self, action, taken)

# THE STAGES (BATCH JX §1, the designer's): a run is SLOT_COUNT stages and then the end boss, and each stage draws ONE
# zone. A zone is for variety: every zone can stand at every stage, and the stage scales what a fight asks of the heroes — the
# multiplier `_zone_ladder` reads at the stage and the tier ladder inside it — whichever zone stands there, the zone's boss and
# kinds bringing their own base figures. JX's choices, accepted as taken (JX's rulings 2 and 3): `draw_zones`
# deals three DIFFERENT zones out of `ZONE_ORDER`, one a stage, and a zone fields its ONE roster wherever it stands, so a run
# takes one of 24 shapes. Every zone runs the same SLOTS_PER_ZONE tiers. A zone def carries its display name (art + save key),
# its boss kind and its roster id — the id the "zones" tags in enemies.json mean. `DOD_ZONE_ROTATION=0` holds a SIM to the
# order's first three zones, and a player's run never reads it (IW §0.3: a flag that changes what a run contains is the sim's).
# Adding a zone = ZONE_DEFS entry + ZONE_ORDER + roster tags in enemies.json (its own kinds only, KF §2: no other zone's kind
# but the Hollow Crown, and an elite of its own since KG §1; since KH §1 the Forest of Old and the Scarlands share none either,
# `CLAUDE.md`'s A ZONE FIELDS ITS OWN KINDS) + zone_name keys in the background dicts — the
# battle's, the map's and the event screen's; each falls back to the Forest's art — and a `zone` key on each event written for
# one zone alone.
const SLOT_COUNT := 3
const ZONE_DEFS := {
	"forest": {"name": "Forest of Old", "boss": "withered_warden", "roster": 1},
	"scarlands": {"name": "The Scarlands", "boss": "ash_tyrant", "roster": 2},
	"frozen_plains": {"name": "The Frozen Plains", "boss": "icewrought_titan", "roster": 4},
	"drowned_barrow": {"name": "The Drowned Barrow", "boss": "bone_shepherd", "roster": 6},
}
const ZONE_ORDER := ["forest", "scarlands", "frozen_plains", "drowned_barrow"]
# BATCH KL — THE TWO ZONES THAT WEAR THE FOREST's ART (JS §1, JW §1) WEAR IT IN THEIR OWN COLOUR, so neither is taken for the
# Forest of Old — since KM on the map and the event screen alone, each fighting on its own battle art (the designer's images);
# a zone that gains its own node art leaves this list.
const PLACEHOLDER_TINT := {"The Frozen Plains": Color(0.70, 0.84, 1.0), "The Drowned Barrow": Color(0.72, 0.86, 0.74)}
var active_relics: Array = []  # up to 3 relic ids chosen at the draft
# BATCH KD — WHO HOLDS A RELIC (CX's ruling; JY's ruling 12, answered at JZ): {relic id: party index}, for a HELD relic
# (`Relics.is_held`) only: a holder is made only through `hand_relic`, and a load restores the saved ones (`_repair_relic_holders`). A held relic in `active_relics` with no entry is OWED
# (`relics_owed`): it pays nobody until the map's hand-out gives it to a hero. A relic that is not held has no entry.
var relic_holders: Dictionary = {}
var zone_idx := 0
# BATCH EG §1 — HOW MANY ZONE BOSSES THIS RUN HAS PUT DOWN, AND WHY IT IS NOT
# `zone_idx`. The ability slot ladder grants on a ZONE BOSS, and the third zone
# boss is followed by the END BOSS on the same board (BM §6) — `has_next_zone()`
# is already false when it dies, so `advance_zone()` never runs and `zone_idx`
# stays 2. A ladder read off `zone_idx` would therefore grant TWICE in a run
# that beats all three, which is the pouch ladder's shape and the wrong one
# here: `ITEM_SLOTS_BY_ZONE` is indexed by the zone you are STANDING IN and
# deliberately holds three values for three zones. This counts the EVENT the
# brief names.
var zone_bosses_cleared := 0
var zone_name := "Forest of Old"
var zone_draw: Array = []  # this run's drawn zone ids, one per slot
var party: Array = []      # [{key, hp, max_hp}] snapshots between battles
var items := {}            # item id -> count (shared inventory)
# Batch BK: the lattice. map[slot] is an ARRAY of node dicts — 2 or 3 of them
# on a branching slot, exactly one on the mini-boss and the boss. A node is
# {type, visited, row, next, enemies, theme}, where `next` holds INDICES INTO
# map[slot + 1] (not row numbers: rows get pruned, indices do not shift under
# you). The party's position is the pair (slot_idx, node_idx).
var map: Array = []
var slot_idx := -1         # -1 = zone not entered; 0..16 = standing on that slot
var node_idx := 0          # which node of map[slot_idx] the party stands on
var encounter := {}        # {"type": ..., "enemies": ["raider", ...]} for the next battle
var seen_events: Array = []  # event ids drawn this run (non-repeating pool)
# The modifier the player accepted at the offer screen, live for exactly
# one battle (§3). Cleared when that battle resolves.
#
# BATCH GF — AND ALL FOUR OF THESE ARE SAVED NOW: `encounter` (with the bargain
# rolled for it, the one taken, and `resolved` once the fight is won), the two
# below, and `pending_event`. None was. The save the node writes as the party
# steps onto it already carries the step, so a quit anywhere between that save
# and the fight's end resumed PAST the fight — and at a zone boss, onto a road
# with nothing on it. `resume_scene` is where a resumed run is placed.
var pending_modifier := ""
var pending_reward := {}   # the reward the accepted option pays on victory
# BATCH LC — THE DECAY, ONE CLOCK FOR THE WHOLE RUN (the designer's). Its constants and doors stand beside the fixed
# modifier's (`DECAY_MAX`); these two are the run's state, saved since v18.
var decay := 0
# The run slot (`run_slot_number`, 1 to 49, so the next zone's Peddler at the same column is a new visit) Ward the Road
# was last bought at: once a visit. It greys the button for the rest of the visit, and it is saved with the run;
# the shop saves only as it is left, so a resumed visit comes back from before any ward bought in it.
var decay_ward_slot := -1
# BATCH LD — the wounds a zone boss's fall treated, [member index, kind] pairs, for the boss card's line
# (`note_zone_boss_cleared` writes it; nothing saves it — the card is said once).
var zone_boss_treated: Array = []
# BATCH GF — THE NODES A BARGAIN PRECEDES, written once because two places ask:
# the map's step onto a node, and the resume that puts a party back in front of
# one. A second copy of this list is how the two would come to disagree.
const BARGAIN_NODES := ["elite", "miniboss"]
# BATCH CT §3 — DROPS THAT HAVE NO SLOT, WAITING FOR THE MAP TO ASK.
# A drop, an elite cache or an event can hand the party a type it has no slot
# for. That is NOT the refusal a full stack gets: it is a CHOICE, offered as
# "take it and give up a stack, or decline". The grant happens in BATTLE (the
# victory screen) or in an EVENT, and neither of those is a place to put a
# five-button overlay, so the offer QUEUES here and the MAP resolves it — the
# same shape `rune_picks_owed` and the draft picks already use, which is the
# pattern map_screen.gd's header calls "an owed pick opens its own overlay".
#
# THE BRIEF NAMED A DIFFERENT PATTERN AND IT IS NOT THE RIGHT ONE. §3 says to
# reuse "the elite cache and rune offer pattern". There is no elite cache —
# the elite spoils call it a RUNE CACHE, and that IS the owed-pick overlay
# used here. The "rune offer" is the merchant's rune column, and the OFFER
# SCREEN (offer_screen.gd) is the pre-fight bargain, which says in its own
# header "There is NO decline" — so it cannot be the model for an interaction
# whose §3 requires a decline button. The owed-pick overlay can, and is.
#
# SAVED WITH THE RUN: an offer is a reward already earned, and quitting
# between the victory screen and the map must not eat it.
var pending_item_offers: Array = []  # item ids awaiting a swap-or-decline

# ══ BATCH HR §1 — THE BAG IS FOR THE CREST; A CLASS RUNE LIVES WITH ITS HERO (ruled) ══
#
# **A CLASS RUNE AND A CORE RUNE BELONG TO A HERO**, held unworn on the hero: an
# ordinary rune in his `runes` with `equipped` false, a core rune in his `engines`
# with `equipped` false — the shape every rune had until HK pooled them, so the
# readers that still asked `equipped` on a hero's lists read it again. **He holds
# `HERO_HOLD_CAP` unworn, both kinds counted together**, beside his three slots and
# his `ENGINE_SLOTS` core slots, which do not count against it. **The shared bag holds crest
# runes only** — and a rune no hero in this party can hold (a save's, its class
# absent: kept rather than destroyed, `_hand_out_the_bag`). The reason is the
# designer's, met in play: *"I cannot tell whose rune this is."* Pooling lost the
# ownership; a rune on its hero cannot lose it. `hold_rune` routes by scope.
#
# (HK §2's bag held every rune nobody wore, twenty of them, and a worn rune never
# counted against the cap because the slots held twenty-one. The worn-runes half
# stands for both holdings: a worn rune is in neither count.)
#
# **A RUNE THAT LANDS ON A FULL HOLDING IS NOT LOST AND NOT SOLD** (HK's ruling,
# kept): it waits on `pending_rune_drops`, and the map shows it beside the holding
# it is bound for — that hero's unworn runes, or the bag — until the player drops
# one of them to take it, or lets it go, which is always a button. A grant queues,
# the map answers. **All three ride the save** (v15, the version block in
# `save_run`).
#
# **THE BAG'S CAP IS SIX (proposed at HR §1, RULED AT HS §0)**: five crest runes
# exist, and the party holds one of each, so the bag can hold five at most today;
# six is the pool and one of headroom. It binds only once seven crest runes exist.
const BAG_CAP := 6
# **EIGHT UNWORN A HERO (proposed at HR §1 and measured there, RULED AT HS §0): a net,
# not a constraint** — it never fills from what a run hands a hero, and only buying
# reaches it. Both kinds count: an unworn class rune and an unworn core rune are
# each one of the eight.
const HERO_HOLD_CAP := 8
# **ONE PARTY SLOT, AND THE CAP IS THIS ONE CONSTANT** (ruled: a party rune
# reaches four heroes at once, so it is worth roughly four of anything else, and
# with one slot which one the party carries is an identity for the run — the
# designer expects to raise it later). Every reader asks this name.
const PARTY_RUNE_SLOTS := 1
var rune_bag: Array = []            # crest runes held, worn by nobody (HR §1)
var party_runes: Array = []         # the party slot: party runes worn
var pending_rune_drops: Array = []  # runes waiting on a full holding's no-room row (LK §2)
# BATCH HR §2 — THE LAST DROP, FOR THE MAP'S TOAST: `{rune, where, hero}` as
# `drop_after_fight` put it down, read once by the map and cleared there. Session-
# scoped and never saved: the victory card names the drop too, and the nameplate's
# marker is read off the holding, so a quit before the map loses one toast and no
# fact. `load_notes` is the same shape for what a load has to tell the player.
var last_drop: Dictionary = {}
var load_notes: Array = []
# BATCH IB §1 — WHETHER THE MAP IS ENTERED AS A RETURN, NOT AN ARRIVAL. The map opens
# every pick a hero carries when the party ARRIVES — from a fight, an event, a shop or
# a load — and the two screens a player visits from the map and comes back from (the
# hero sheet, the talents) are not an arrival: a pick dismissed on this arrival is not
# put back in front of him because he went to read his sheet. Each sets this as it
# returns and the map clears it as it reads it, so any other way into the map is an
# arrival by default. Session-scoped, never saved: a load is an arrival.
var map_reentry := false
# Which hero the sheet opens onto (Batch AN: the map cards ARE the party
# list, so the sheet is always entered for a specific hero). Session-scoped
# — a resumed run opens the map, never a sheet.
var hero_screen_idx := 0
# Debug (map burger, "All Class Abilities Unlocked"): pre-grant, at battle
# spawn, every card of the hero's class pool and of his lineage's boss pool
# (BATCH HJ §3 — it was one lineage's shelf and boss pool until the draft
# pools merged). Session-scoped, never saved; DOD_SIM_GRANT_ALL=1 arms it
# for headless full-kit runs. Default OFF so tests measure gated kits.
var debug_grant_all := false

# THE HONESTY FLAG (Batch AC). Batch Z built the run summary so a tester
# can paste a wipe report straight back as feedback. The moment a run has
# had +200 gold poured into it or has teleported to a shop, that summary
# is not a data point — and nothing on it would say so. Saved with the
# run (v5); once true it never clears, because a run that was
# debug-touched stays debug-touched. Written in exactly TWO places, both
# at the top of a debug dispatch: map_screen._on_burger and
# battle._on_debug_menu. Sims can never set it.
var debug_used := false

# Free Travel (Batch AC, map burger check item): while on, every node in
# the next slot is clickable, ignoring links. Session-scoped,
# never saved. The click still runs the normal path, so the run advances
# honestly — debug_used above is what marks the run, not a fake board.
var debug_free_travel := false

# Node summoning (Batch AC): set for the duration of a summoned node and
# cleared when it resolves. A summoned node is entered IN PLACE and runs
# for real, but it must not corrupt the two records testers and sims
# read — so this flag switches OFF the run ledger (tally_add /
# tally_damage below) and a Profile booking a summoned node can
# reach (battle.gd's wipe branch). Never saved.
var debug_summon := false
var pending_event := ""    # event id the event screen resolves (not saved:
                           # quitting mid-event forfeits it, node stays spent)
# ══ THE EVENT ENGINE (feat/event-engine) — what an event leaves on the run ══════════════════════════════════════════
# `run_flags`: named flags a choice sets (`flag`) or clears (`unflag`), held to the run's end; `flags` / `not_flags`
# read them, on a choice or on a whole event. `scheduled_events`: returning events not yet due, each
# {event, steps} (due after that many steps), {event, zone, slot} (any node of that column — the last before a boss)
# or {event, zone, slot, node} (the node the player chose). `advance` counts them down and moves what comes due to
# `events_due`, which the map opens one at a time when the party arrives back on it (`arm_due_event`).
# `event_state`: the event in progress — its page, its counters, a node pick waiting (`Events.session`). All four ride
# the save (v19); a resume puts the party back on the page it left.
var run_flags := {}
var scheduled_events: Array = []
var events_due: Array = []
var event_state := {}
# The event a fight interrupted (`fight` verb): {id, step, counters, prev}, waiting for the fight to be won. The map's
# arrival after the win reopens it on `step` (`arm_due_event`); a lost fight ends the run, and a new run clears it.
var event_fight := {}
# ══ feat/fight-modifiers — WHAT AN EVENT LAYS ON THE FIGHTS AHEAD, AND WHAT THE RUN HAS SEEN ═════════════════════════
# `fight_mods`: the modifiers events have laid (`FightMods`, scripts/fight_mods.gd, holds the kinds, the scopes and every
# rule): each {uid, mod, scope, ...}, where scope "run" binds every fight until removed, "next" the next fight (of the
# types it names), and "node" the fight on one map node. `fight_mod_seq` numbers them. `run_track`: counts an event can
# read (`FightMods.TRACK_KEYS`; the `track_min` / `track_max` conditions). All three ride the save (v20).
var fight_mods: Array = []
var fight_mod_seq := 0
var run_track := {}
# ══ THE DEBT-TAKER (feat/event-debt-taker) — THE RUN's OPEN DEBTS ═══════════════════════════════════════════════════
# `debts`: each loan not yet settled, {uid, loan, base, steps, now, zone} (`scripts/debts.gd` holds the ledger's rules);
# `debt_seq` numbers them. Both ride the save (v21).
var debts: Array = []
var debt_seq := 0
# ══ BATCH MA — TRADE IN (`scripts/trade_in.gd` holds the rules) ══════════════════════════════════════════════════════════
# `trades_made`: the trades this run has paid for, which the price counts. `pending_trade`: a trade paid for and not yet
# answered, {hero, kind, gave, equipped, at, offer}; {} when none waits. Both ride the save (v24).
const TRADE_PRICE := TradeIn.PRICE            # the glossary reads the two figures here
const TRADE_PRICE_STEP := TradeIn.PRICE_STEP
var trades_made := 0
var pending_trade := {}
# ══ feat/event-oath-stone — THE OATH THE PARTY SWORE (Event 9) ═════════════════════════════════════════════════════════
# `oath`: {} until an oath is sworn, then {id, event, tier, broken, sworn_base, fight_base, news} (`Oaths`,
# scripts/oaths.gd, holds the rules; the event's data holds the oaths, the tiers and the curse). Rides the save (v23).
const Oaths := preload("res://scripts/oaths.gd")
var oath := {}
# RunSim harness (Batch S): simulated runs live entirely in memory — while
# set, save_run/clear_save are no-ops so a sim can never touch (or delete)
# the player's real save file.
var sim_run := false

# The run ledger (Batch Z): everything the end-of-run summary reports,
# accumulated across battles and map nodes. It lives here because the
# battle scene reloads between fights — anything scene-local dies with
# the fight. Keys are created on demand (tally_add) so pre-Z saves load
# clean. RunSim never reads it, and under sim_run it can only ever be an
# in-memory scratch (save_run is a no-op there), so sim purity holds.
var tally := {}


# BATCH BL §2 — THE BOUND, and it is a real one rather than a comment. An
# unbounded (hero x ability) map is fine today — a hero owns a handful of
# abilities and meets a handful of enemy kinds — but it is a map keyed on
# AUTHORED CONTENT that goes into the save file, and a later ability draft with
# 150 entries would grow every save quietly and forever. Past the bound, further
# distinct keys fold into one "(other)" row rather than being dropped: the
# per-hero TOTAL stays exact and only the breakdown gets coarser, which is the
# right way round when the panel reports a top 5.
const TALLY_KEYS_PER_HERO := 24
const TALLY_KILLS_MAX := 12
const TALLY_OTHER := "(other)"


func reset_tally() -> void:
	# `dealt`/`taken` are hero -> key -> amount; `taken_total` is the exact
	# per-hero sum (never folded, so the "(other)" row can never make the
	# breakdown disagree with the total); `kills` is the killing-blow list; and
	# `final` holds the LAST battle's own copy of all four. Overwriting `final`
	# every battle is what makes it the FINAL battle when the run ends.
	tally = {"damage": {}, "gold_earned": 0, "gold_spent": 0,
		"elites": 0, "battles": 0,
		"dealt": {}, "taken": {}, "taken_total": {}, "kills": [],
		"final": {"dealt": {}, "taken": {}, "taken_total": {}, "kills": []}}


func tally_add(key: String, amount := 1) -> void:
	# Batch AC: a debug-summoned node never happened as far as the ledger
	# is concerned. Its gold, battles and elites stay out, so a
	# summoned shop cannot silently inflate the economy line of a summary
	# a tester pastes back as feedback.
	if debug_summon:
		return
	if tally.is_empty():
		reset_tally()
	tally[key] = int(tally.get(key, 0)) + amount


# Per-hero damage across the whole run, keyed by battle unit_name ("Class ·
# Core" since the lineage ruling) — the same naming space the sim
# reports use, banked once per battle from the battle scene.
func tally_damage(hero_name: String, amount: float) -> void:
	if debug_summon:
		return
	if tally.is_empty():
		reset_tally()
	var dmg: Dictionary = tally.get("damage", {})
	dmg[hero_name] = float(dmg.get(hero_name, 0.0)) + amount
	tally["damage"] = dmg


# BATCH BL §2 — THE ONE BOUNDED WRITER, shared by the dealt map and the taken
# map so the cap cannot be honoured by one and forgotten by the other. `book` is
# hero -> key -> amount; a key already present always lands on its own row, so
# the bound bites only on the 24th DISTINCT key a hero ever sees.
func _tally_book(book: Dictionary, hero_name: String, key: String,
		amount: float) -> void:
	var rows: Dictionary = book.get(hero_name, {})
	# The bound counts the "(other)" row itself, so a hero's map NEVER holds
	# more than TALLY_KEYS_PER_HERO entries — "at most 24 rows" rather than
	# "24 rows plus one more".
	if not rows.has(key) and rows.size() >= TALLY_KEYS_PER_HERO - 1:
		key = TALLY_OTHER
	rows[key] = float(rows.get(key, 0.0)) + amount
	book[hero_name] = rows


# Damage a hero DEALT, split by the ability that dealt it (Batch BL §2). The
# whole-run `damage` total above is written separately and stays authoritative:
# these rows answer "with what", never "how much".
func tally_dealt(hero_name: String, ability: String, amount: float) -> void:
	if debug_summon or amount <= 0.0:
		return
	if tally.is_empty():
		reset_tally()
	_tally_book(tally.get("dealt", {}), hero_name, ability, amount)


# Damage a hero TOOK, keyed by "<source> / <ability>" — the source being an
# enemy KIND (three Shieldmasters aggregate into one row) or the hero themself
# for a self-inflicted cost. `taken_total` is kept beside it and is never folded
# into "(other)", so the total is exact whatever the bound does to the rows.
func tally_taken(hero_name: String, source_key: String, amount: float) -> void:
	if debug_summon or amount <= 0.0:
		return
	if tally.is_empty():
		reset_tally()
	_tally_book(tally.get("taken", {}), hero_name, source_key, amount)
	var totals: Dictionary = tally.get("taken_total", {})
	totals[hero_name] = float(totals.get(hero_name, 0.0)) + amount
	tally["taken_total"] = totals


# One killing blow: who fell, to what, from whom, for how much, and the health
# it landed against. Bounded like everything else here — a run cannot record
# more than TALLY_KILLS_MAX of them, and the oldest is the one kept because the
# first death in a run is the one that explains the rest.
func tally_kill(record: Dictionary) -> void:
	if debug_summon:
		return
	if tally.is_empty():
		reset_tally()
	var kills: Array = tally.get("kills", [])
	if kills.size() < TALLY_KILLS_MAX:
		kills.append(record)
	tally["kills"] = kills


# The battle that just ended, banked whole so the recap can report it on its
# own. Overwritten each time: when the run ends, this holds the final battle.
func tally_bank_final(dealt: Dictionary, taken: Dictionary,
		taken_total: Dictionary, kills: Array) -> void:
	if debug_summon:
		return
	if tally.is_empty():
		reset_tally()
	tally["final"] = {"dealt": dealt.duplicate(true), "taken": taken.duplicate(true),
		"taken_total": taken_total.duplicate(true), "kills": kills.duplicate(true)}


# A member's opening bar. His health is NOT here: it is his class's stat block
# (`Classes.CLASS_STATS`, LS), read by `new_run`, so the run and the fight agree.
const HERO_BASE := {
	"warrior": {"mana": 0},
	"mage": {"mana": 100},
	"cleric": {"mana": 100},
	"hunter": {"mana": 100},
}


# Debug tooling is always available in dev (unexported) builds; exported
# builds need DOD_DEBUG=1 explicitly. DOD_DEBUG=0 forces the gate SHUT in
# a dev build (Batch AC) — the only way a headless test can stand where
# an exported build stands and prove every debug entry is unreachable.
func debug_enabled() -> bool:
	var env := OS.get_environment("DOD_DEBUG")
	if env == "0":
		return false
	return OS.is_debug_build() or env == "1"


# Aggregated relic hooks (see the vocabulary audit atop relics.gd):
# scalar hooks sum, dict hooks merge, across this run's active relics.
# BATCH KD — AN EVERY-HERO HOOK ONLY. A holder hook read here would pay every hero what one holds, which is the
# party-wide relic the ruling retired, so it is refused and said (`hero_relic_add` is its reader).
func relic_add(hook: String) -> float:
	if Relics.HOLDER_HOOKS.has(hook):
		push_error("Run.relic_add: '%s' pays a relic's holder alone — read it with hero_relic_add" % hook)
		return 0.0
	return Relics.hook_add(active_relics, hook)


func relic_dict(hook: String) -> Dictionary:
	if Relics.HOLDER_HOOKS.has(hook):
		push_error("Run.relic_dict: '%s' pays a relic's holder alone — read it with hero_relic_dict" % hook)
		return {}
	return Relics.hook_dict(active_relics, hook)


# ══ BATCH KD — A RELIC BELONGS TO ONE HERO ═══════════════════════════════════════════════════════════════════════
#
# **THE RULING (CX's, its two questions answered at JZ — JY's ruling 12, the designer's)**: a relic on a holder hook
# (`Relics.HOLDER_HOOKS`, the battle-spawn stats) pays only the hero it is handed to, and each is handed after the classes
# are chosen, on the map (`map_screen`'s hand-out, first in the arrival walk). The four ambiguous hooks — the victory heal
# and Mana, a fallen hero's recovery and Bottled Storm's floor — stay every hero's, as their words say, with the six that
# set up the run; so a relic on those has no holder and is handed to nobody (KD's reading: a hand-out with one answer is
# a click that can only say yes). **One hero may hold several; a holder is kept for the run** (KD's readings, NEEDS A
# RULING in `docs/reports/KD.md`).

# The held relics carried and handed to nobody, in the order carried: the hand-out's queue, and what a spawn pays nobody.
func relics_owed() -> Array:
	return active_relics.filter(func(id): return Relics.is_held(String(id)) and not relic_holders.has(String(id)))


# THE ONE DOOR A HOLDER IS WRITTEN THROUGH — the hand-out's buttons and the bot's policy both. Refused (false, nothing
# written) for a relic not carried, not held or already handed, and for an index that is no hero's.
func hand_relic(id: String, idx: int) -> bool:
	if not active_relics.has(id) or not Relics.is_held(id) or relic_holders.has(id):
		return false
	if idx < 0 or idx >= _relic_hero_count():
		return false
	relic_holders[id] = idx
	return true


# Four outside a run: a standalone sim fields the four default heroes with no party (`battle._spawn_units`).
func _relic_hero_count() -> int:
	return party.size() if not party.is_empty() else 4


# The relics hero `idx` holds, in the order carried.
func hero_relics(idx: int) -> Array:
	return active_relics.filter(func(id): return relic_holders.has(String(id)) and int(relic_holders[String(id)]) == idx)


# What hero `idx`'s relics pay on a hook: the holder's own sum, through the aggregators every read uses.
func hero_relic_add(idx: int, hook: String) -> float:
	return Relics.hook_add(hero_relics(idx), hook)


func hero_relic_dict(idx: int, hook: String) -> Dictionary:
	return Relics.hook_dict(hero_relics(idx), hook)


# A loaded or fixture-written map repaired: an entry for a relic not carried, not held, or for an index that is no hero's
# goes, and is said; a held relic left with no holder is owed, and the next arrival hands it.
func _repair_relic_holders(raw: Variant) -> void:
	relic_holders = {}
	if not (raw is Dictionary):
		return
	for k in (raw as Dictionary):
		var id := String(k)
		var idx := int((raw as Dictionary)[k])
		if active_relics.has(id) and Relics.is_held(id) and idx >= 0 and idx < _relic_hero_count():
			relic_holders[id] = idx
		elif active_relics.has(id) and Relics.is_held(id):
			load_notes.append("%s had no hero to hold it: it is handed again on the map." % String(
				Relics.POOL.get(id, {}).get("name", id)))
		else:
			load_notes.append("%s is not a relic one hero holds in this run: its holder was dropped." % String(
				Relics.POOL.get(id, {}).get("name", id)))


func new_run(keys := ["warrior", "mage", "cleric", "hunter"], relics: Array = [],
		diff := "wanderer") -> void:
	active = true
	specs_chosen = false
	difficulty = difficulty_id(diff)
	active_relics = relics.slice(0, 3)
	relic_holders = {}  # BATCH KD — handed on the first map, after the classes are chosen
	readout = {"fresh": true}
	clear_save()
	party = []
	for key in keys:
		var base: Dictionary = HERO_BASE[key]
		# BATCH BM: no in-run talent purse. `talents` is the EQUIPPED loadout,
		# copied off Profile the moment a spec is confirmed and locked for the
		# rest of the run (equip_spec_talents).
		var class_hp := int(Classes.CLASS_STATS[key]["max_hp"])
		party.append({"key": key, "hp": class_hp, "max_hp": class_hp,
			"mana": base["mana"], "max_mana": 100, "spec": "",
			"talents": {}, "runes": [], "engines": []})
	# ZONE FIRST, THEN THE POUCH. `add_item` reads `item_slots()`, which reads
	# `zone_idx` — and this used to be assigned forty lines further down, so a
	# SECOND run started in the same session would have sized the opening pouch
	# off the PREVIOUS run's zone (six slots deep into a zone-3 death, not four).
	# Nothing read the slot count before this batch, so the stale read was
	# harmless until now. It is not harmless now.
	zone_idx = 0
	# BATCH EG §1 — AND THE ABILITY LADDER IS THE SAME TRAP, RESET IN THE SAME
	# PLACE FOR THE SAME REASON. A second run in one session would otherwise
	# open every hero at a cap of TEN off the previous run's three dead bosses.
	# CT's scar above is the whole argument; this is it applied rather than
	# re-learned.
	zone_bosses_cleared = 0
	# BATCH CT §1 — THE RESOLUTION, WRITTEN DOWN AS THE BRIEF REQUIRED.
	# Five starting TYPES against four slots at zone 1 does not fit, and §1
	# gave two ways out: drop the opening to four types, or make the player
	# pick four before the first map. **THE OPENING DROPS TO FOUR TYPES**, and
	# the type dropped is the DEFENSE POTION.
	#
	# Why that one and why not the picker: a choose-four screen before the run
	# has begun asks the player to price five items they have never used, which
	# is a decision with no information in it — the shop asks the same question
	# later, with a run's worth of context behind it. And of the five, Defense
	# is the one whose absence costs least: it is the only one that is purely a
	# hedge (+10% armor for 3 turns), where Health, Mana and Revive answer
	# states a party cannot otherwise leave and the Bomb is the pouch's only
	# offense. It is still sold at every merchant from the first one.
	#
	# NOTHING STARTS OVER CAPACITY, and that is checked rather than assumed —
	# see the loop below.
	items = {"health": 2, "mana": 1, "bomb": 1, "revive": 1}
	# Relic start_items go through `add_item` now, which enforces BOTH walls:
	# the per-type stack cap AND the slot cap. §7 flagged that a relic can push
	# the opening pouch over its slot cap and asked that it resolve through §3's
	# offer rather than silently — but §3's offer is a MAP overlay and there is
	# no map yet at `new_run`, so the honest resolution here is that a relic
	# cannot overflow the opening in the first place.
	#
	# WITH TODAY'S TWO RELICS IT CANNOT: Waystone Shard grants health/mana/bomb
	# and Packmother's Satchel grants health/mana — every one of those types is
	# already in the opening four, so neither needs a slot and neither is
	# refused. The guard is here for the relic that is not written yet, and if
	# one ever is, this is the line that will refuse it (visibly, in the count)
	# rather than the pouch silently going five wide at zone 1.
	for id in relic_dict("start_items"):
		add_item(id, int(relic_dict("start_items")[id]))
	gold = 60 + int(relic_add("start_gold"))
	combat_wins = 0
	# zone_idx is set above, before the pouch is filled — see the note there.
	draw_zones()
	_enter_zone()
	slot_idx = -1
	node_idx = 0
	encounter = {}
	seen_events = []
	pending_event = ""
	run_flags = {}
	scheduled_events = []
	events_due = []
	event_state = {}
	event_fight = {}
	fight_mods = []
	fight_mod_seq = 0
	run_track = {}
	debts = []
	debt_seq = 0
	trades_made = 0
	pending_trade = {}
	oath = {}
	pending_modifier = ""
	pending_reward = {}
	pending_item_offers = []
	# BATCH LC — the Decay opens every run at 0, unwarded.
	decay = 0
	decay_ward_slot = -1
	# BATCH HK §2 — a fresh run opens with an empty bag, an empty party slot and
	# nothing waiting on a full holding's no-room row (HR §1: and no drop to toast).
	rune_bag = []
	party_runes = []
	pending_rune_drops = []
	party_picks = []
	last_drop = {}
	load_notes = []
	pending_shop = false
	# A fresh run starts clean, and starts un-summoned and un-travelled.
	debug_used = false
	debug_summon = false
	debug_free_travel = false
	reset_tally()
	_generate_map()


# ---------- the branching map (Batch BK) ----------

# The branching slots, in walking order. 7 and 15 are missing on purpose:
# those are the mini-boss and the boss, one node each, and every path
# converges on them.
const BRANCH_SLOTS := [0, 1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14]
# The pairs an edge draw runs between. 6 -> 7 and 14 -> 15 are absent because
# they converge, and 7 -> 8 is absent because the mini-boss fans out to
# everything: the second half is a fresh entry, which is what makes 8 the
# other column whose whole width is choosable.
const EDGE_PAIRS := [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6],
	[8, 9], [9, 10], [10, 11], [11, 12], [12, 13], [13, 14]]


# The slot a 1-based column number lives on. Columns run 1..14 straight
# through the mini-boss, which is why an elite in column 7 forbids one in
# column 8: elite -> MINI-BOSS -> elite is three hard fights back to back,
# and the adjacency rule exists to stop exactly that.
func column_slot(column: int) -> int:
	return column - 1 if column <= 7 else column


# THE GENERATOR. Edges first, types onto whatever positions survive — never
# the other way round, because a type placed before pruning can be pruned.
func _generate_map() -> void:
	var alive := {}    # slot -> Array of surviving row numbers
	var out_rows := {} # slot -> {row: Array of target rows in the next branch slot}
	for s in BRANCH_SLOTS:
		alive[s] = [0, 1, 2]
		out_rows[s] = {}
	for pair in EDGE_PAIRS:
		_draw_edges(int(pair[0]), int(pair[1]), alive, out_rows)
	_prune(alive, out_rows)
	_build_lattice(alive, out_rows)
	_assign_node_types()
	_compose_warbands()
	_assign_fight_rewards()


# One column's edges. Every legal assignment is enumerated and ONE is drawn
# weighted — see FULL_COVER_WEIGHT / BRANCH_WEIGHT. Rows that nothing points
# at are dropped from the next column right here; the prune below only has
# the knock-on effects left to chase.
func _draw_edges(from_slot: int, to_slot: int, alive: Dictionary,
		out_rows: Dictionary) -> void:
	var rows: Array = alive[from_slot]
	var cands := _edge_candidates(rows)
	var total := 0.0
	for c in cands:
		total += float(c["w"])
	var roll := randf() * total
	var picked: Array = cands[cands.size() - 1]["iv"]
	for c in cands:
		roll -= float(c["w"])
		if roll <= 0.0:
			picked = c["iv"]
			break
	var covered := {}
	for k in rows.size():
		var iv: Array = picked[k]
		var targets: Array = []
		for r in range(int(iv[0]), int(iv[1]) + 1):
			targets.append(r)
			covered[r] = true
		out_rows[from_slot][int(rows[k])] = targets
	var kept: Array = []
	for r in alive[to_slot]:
		if covered.has(int(r)):
			kept.append(int(r))
	alive[to_slot] = kept


# EVERY legal edge assignment for one column, as {iv, w}. `iv[k]` is the
# INTERVAL [lo, hi] of target rows the k-th surviving source row reaches.
#
# THE THREE RULES, all enforced here rather than checked afterwards:
#   adjacency   an interval lives inside [row - 1, row + 1]
#   no crossing lo of one row is at or above hi of the row above it — that
#               IS §2's "if row i reaches row j and row i+1 reaches row k
#               then k >= j", written as the constraint that generates it
#   min width   an assignment covering fewer than MIN_COLUMN target rows is
#               never in the bag
# Out-degree is hi - lo + 1, so 1..3 falls out of the interval shape; in-degree
# is how many intervals contain a row, which is at most one per source row.
func _edge_candidates(rows: Array) -> Array:
	var out: Array = []
	_extend_candidates(rows, 0, [], out)
	return out


func _extend_candidates(rows: Array, k: int, chosen: Array, out: Array) -> void:
	if k >= rows.size():
		var covered := {}
		var extra := 0
		for iv in chosen:
			for r in range(int(iv[0]), int(iv[1]) + 1):
				covered[r] = true
			extra += int(iv[1]) - int(iv[0])
		if covered.size() < MIN_COLUMN:
			return
		var w: float = pow(BRANCH_WEIGHT, extra)
		if covered.size() == ROWS:
			w *= FULL_COVER_WEIGHT
		out.append({"iv": chosen.duplicate(true), "w": w})
		return
	var row := int(rows[k])
	var lo_min := maxi(0, row - 1)
	var hi_max := mini(ROWS - 1, row + 1)
	if k > 0:
		lo_min = maxi(lo_min, int(chosen[k - 1][1]))  # no crossing
	for lo in range(lo_min, hi_max + 1):
		for hi in range(lo, hi_max + 1):
			chosen.append([lo, hi])
			_extend_candidates(rows, k + 1, chosen, out)
			chosen.pop_back()


# Nodes with no way in or no way out are REMOVED, to a fixpoint — killing one
# can strand its neighbours in either direction. Slots 0 and 8 are exempt from
# the way-in rule (0 is the zone entry, 8 is fed by the mini-boss) and slots 6
# and 14 from the way-out rule (they converge on the mini-boss and the boss).
func _prune(alive: Dictionary, out_rows: Dictionary) -> void:
	var changed := true
	while changed:
		changed = false
		for i in range(EDGE_PAIRS.size() - 1, -1, -1):
			var from_slot := int(EDGE_PAIRS[i][0])
			var to_slot := int(EDGE_PAIRS[i][1])
			var kept: Array = []
			for r in alive[from_slot]:
				var live: Array = []
				for t in out_rows[from_slot].get(int(r), []):
					if alive[to_slot].has(int(t)):
						live.append(int(t))
				if live.is_empty():
					out_rows[from_slot].erase(int(r))
					changed = true
				else:
					out_rows[from_slot][int(r)] = live
					kept.append(int(r))
			alive[from_slot] = kept
		for pair in EDGE_PAIRS:
			var from_slot := int(pair[0])
			var to_slot := int(pair[1])
			var inbound := {}
			for r in alive[from_slot]:
				for t in out_rows[from_slot].get(int(r), []):
					inbound[int(t)] = true
			var kept2: Array = []
			for r in alive[to_slot]:
				if inbound.has(int(r)):
					kept2.append(int(r))
				else:
					out_rows[to_slot].erase(int(r))
					changed = true
			alive[to_slot] = kept2


# Turn surviving rows + row-edges into the saved shape: an Array per slot,
# each node carrying its row (for drawing) and `next` as INDICES into the
# following slot's array.
func _build_lattice(alive: Dictionary, out_rows: Dictionary) -> void:
	map = []
	for s in SLOTS_PER_ZONE:
		map.append([])
	for s in BRANCH_SLOTS:
		for r in alive[s]:
			map[s].append({"type": "fight", "visited": false, "row": int(r),
				"next": []})
	map[MINI_SLOT].append({"type": "miniboss", "visited": false, "row": 1,
		"next": []})
	map[BOSS_SLOT].append({"type": "boss", "visited": false, "row": 1,
		"next": []})
	for pair in EDGE_PAIRS:
		var from_slot := int(pair[0])
		var to_slot := int(pair[1])
		for node in map[from_slot]:
			var links: Array = []
			for t in out_rows[from_slot].get(int(node["row"]), []):
				for j in map[to_slot].size():
					if int(map[to_slot][j]["row"]) == int(t):
						links.append(j)
			node["next"] = links
	# The three converging edges. Column 7 and column 14 have one way on;
	# the mini-boss opens the whole of column 8.
	for node in map[MINI_SLOT - 1]:
		node["next"] = [0]
	for node in map[BOSS_SLOT - 1]:
		node["next"] = [0]
	var after_mini: Array = []
	for j in map[MINI_SLOT + 1].size():
		after_mini.append(j)
	map[MINI_SLOT][0]["next"] = after_mini
	# BATCH BM §6: the final zone carries ONE MORE SLOT after its boss — the
	# end boss. Appended LAST, after every edge above is wired, because the
	# converging-edge block writes `next` on the boss slot's neighbours and a
	# link set before it would be overwritten.
	if not has_next_zone():
		map.append([{"type": "endboss", "visited": false, "row": 1, "next": []}])
		map[BOSS_SLOT][0]["next"] = [0]


# Types onto the surviving positions. CONSTRUCTIVE, not sampled-and-checked:
# every constraint below is a restriction on what the draw may pick from.
#
#   elites      6 columns out of 2..14 with no two adjacent. Drawn through
#               the standard bijection — pick 6 distinct from {2..9}, sort,
#               add the index — so an illegal spread is not merely rejected,
#               it cannot be named. That is also what caps a greedy route: 6
#               elites in 6 non-adjacent columns, one node each, is 3.4
#               walked at the greediest policy rather than 6.
#   the rest    one blacksmith / merchant / event per column at most, into
#               columns that still have a free position, roomiest first —
#               and, in the run's first zone, never a blacksmith, a merchant or
#               an event in its first SHOP_GATE_NODES columns (HR §3, HS §0).
#   fights      everything left. Never counted, always the remainder.
func _assign_node_types() -> void:
	var free := {}       # column -> Array of free node indices
	var used := {}       # column -> Dictionary of types already placed there
	for c in range(1, BRANCH_COLUMNS + 1):
		var s := column_slot(c)
		var idxs: Array = []
		for j in map[s].size():
			idxs.append(j)
		free[c] = idxs
		used[c] = {}
	var base: Array = [2, 3, 4, 5, 6, 7, 8, 9]
	base.shuffle()
	base = base.slice(0, int(NODE_COPIES["elite"]))
	base.sort()
	for k in base.size():
		_place_type(int(base[k]) + k, "elite", free, used)
	for ty in ["blacksmith", "merchant", "event"]:
		var cols: Array = []
		for c in range(1, BRANCH_COLUMNS + 1):
			if shop_gated(c) and GATED_NODE_TYPES.has(ty):
				continue
			if not used[c].has(ty) and not free[c].is_empty():
				cols.append(c)
		# Roomiest column first, so the deal can never paint itself into a
		# corner: 22 non-fight nodes against a floor of 28 positions.
		cols.sort_custom(func(a, b): return free[a].size() > free[b].size())
		var want := int(NODE_COPIES[ty])
		for i in mini(want, cols.size()):
			_place_type(int(cols[i]), ty, free, used)


# BATCH HR §3 — whether column `column` of the board being dealt is one of the run's
# first `SHOP_GATE_NODES` nodes: the first zone's columns 1..N, and no other zone's.
func shop_gated(column: int) -> bool:
	return zone_idx == 0 and column >= 1 and column <= SHOP_GATE_NODES


func _place_type(column: int, ty: String, free: Dictionary,
		used: Dictionary) -> void:
	var idxs: Array = free[column]
	if idxs.is_empty():
		return
	var pick := int(idxs[randi() % idxs.size()])
	map[column_slot(column)][pick]["type"] = ty
	idxs.erase(pick)
	used[column][ty] = true


# Warbands are pre-rolled at map birth, exactly as Batch AN's line did it:
# every combat node carries its enemies + theme, so hovering a node can show
# what resists what BEFORE the player commits. Scouting resists is
# counterplay, not a spoiler. Non-combat nodes carry no warband at all.
func _compose_warbands() -> void:
	for s in map.size():
		for node in map[s]:
			var ty := String(node["type"])
			if not ty in ["fight", "elite", "miniboss", "boss", "endboss"]:
				continue
			# BATCH BM §6: the end boss is FIXED, not composed — a single
			# authored encounter, so it can be learned. It is the one node on
			# the board whose lineup does not come out of the budget system.
			if ty == "endboss":
				node["enemies"] = [END_BOSS_KIND]
				node["theme"] = "The Hollow Crown"
				continue
			node["enemies"] = compose(ty, s + 1)
			node["theme"] = last_theme


# ══ BATCH MA — EVERY ORDINARY FIGHT CARRIES ONE REWARD, SET AT MAP BIRTH (`draft-and-builds.md` §1, the designer's, 26 Dec) ══
#
# `node["reward"]` is "gold", "ability" (a party pick) or "rune" (a rune cache's pick), shown on the map before the step and
# paid at the victory. It rides the map, so it rides the save. Two rules, both held exactly and neither re-rolled:
#   · **ordinary fights that stand side by side at one fork show different rewards**, all of them (three rewards, and a column
#     holds at most three nodes, so this can always be met);
#   · **the zone's counts are the nearest to `FIGHT_REWARD_MIX` that the first rule allows**, and among every deal that is
#     equally near, one is drawn evenly. A walk column by column counts the deals behind each running total, and the draw reads
#     that count backwards.
const FIGHT_REWARDS := ["gold", "ability", "rune"]
const FIGHT_REWARD_MIX := {"gold": 0.50, "ability": 0.25, "rune": 0.25}


# The reward an ordinary fight's node carries, or "" for any other node. A map made before MA carries none, and its fights
# pay what they always paid: gold.
static func fight_reward_of(node: Dictionary) -> String:
	if String(node.get("type", "")) != "fight":
		return ""
	var r := String(node.get("reward", "gold"))
	return r if FIGHT_REWARDS.has(r) else "gold"


func _assign_fight_rewards() -> void:
	var columns: Array = []  # [slot, [node indices], [[reward per fight, as indices into FIGHT_REWARDS], ...]]
	var total := 0
	for s in map.size():
		var fights: Array = range((map[s] as Array).size()).filter(func(j): return String(map[s][j]["type"]) == "fight")
		if fights.is_empty():
			continue
		total += fights.size()
		columns.append([s, fights, _reward_deals(fights, _fork_pairs(s, fights))])
	# ways[c][Vector2i(gold, ability)] — how many deals of the first c columns hold that many of each.
	var ways: Array = [{Vector2i.ZERO: 1.0}]
	for col in columns:
		var next := {}
		for at in ways.back():
			for deal in col[2]:
				var to: Vector2i = at + Vector2i(deal.count(0), deal.count(1))
				next[to] = float(next.get(to, 0.0)) + float(ways.back()[at])
		ways.append(next)
	var best: Array = []
	var best_off := INF
	for at in ways.back():
		var off: float = pow(at.x - total * float(FIGHT_REWARD_MIX["gold"]), 2) \
			+ pow(at.y - total * float(FIGHT_REWARD_MIX["ability"]), 2) \
			+ pow(total - at.x - at.y - total * float(FIGHT_REWARD_MIX["rune"]), 2)
		if off < best_off - 0.0001:
			best_off = off
			best = []
		if off < best_off + 0.0001:
			best.append(at)
	var here: Vector2i = _weighted_key(best, ways.back())
	for c in range(columns.size() - 1, -1, -1):
		var col: Array = columns[c]
		var fits: Array = col[2].filter(func(d): return ways[c].has(here - Vector2i(d.count(0), d.count(1))))
		var weights := {}
		for k in fits.size():
			weights[k] = ways[c][here - Vector2i(fits[k].count(0), fits[k].count(1))]
		var deal: Array = fits[_weighted_key(weights.keys(), weights)]
		for k in (col[1] as Array).size():
			map[col[0]][int(col[1][k])]["reward"] = FIGHT_REWARDS[int(deal[k])]
		here -= Vector2i(deal.count(0), deal.count(1))


# The pairs of `fights` in column `slot` that one step can choose between: both are ways on from one node of the column
# before, or the column is the zone's first, whose every node is open.
func _fork_pairs(slot: int, fights: Array) -> Array:
	var out: Array = []
	for a in fights.size():
		for b in range(a + 1, fights.size()):
			if slot == 0 or (map[slot - 1] as Array).any(func(n):
					return n["next"].has(fights[a]) and n["next"].has(fights[b])):
				out.append([a, b])
	return out


# Every way to give each of `fights` one of the three rewards with no pair of `pairs` alike.
func _reward_deals(fights: Array, pairs: Array) -> Array:
	var out: Array = [[]]
	for i in fights.size():
		var longer: Array = []
		for deal in out:
			for r in FIGHT_REWARDS.size():
				longer.append(deal + [r])
		out = longer
	return out.filter(func(d): return not pairs.any(func(p): return d[p[0]] == d[p[1]]))


func _weighted_key(keys: Array, weights: Dictionary) -> Variant:
	var sum := 0.0
	for k in keys:
		sum += float(weights[k])
	var roll := randf() * sum
	for k in keys:
		roll -= float(weights[k])
		if roll < 0.0:
			return k
	return keys.back()


# The nodes the player may enter next, as INDICES into map[slot_idx + 1].
# Before the first step that is the whole of column 1; on the mini-boss it is
# the whole of column 8; everywhere else it is the current node's own edges.
# Empty once the boss is behind them.
func reachable() -> Array:
	if slot_idx < 0:
		var entry: Array = []
		for j in map[0].size():
			entry.append(j)
		return entry
	# BATCH BM §6: the boss slot leads on to the END BOSS in the final zone,
	# and nowhere at all in every other. Reading `next` covers both, because
	# only the final zone's boss has a link out.
	if slot_idx >= map.size() - 1:
		return []
	return Array(current_node().get("next", []))


# ONE argument still, and it is the NODE index within the next slot — the
# slot is never a choice, only which of its nodes.
func advance(node: int) -> void:
	slot_idx += 1
	node_idx = clampi(node, 0, maxi(map[slot_idx].size() - 1, 0))
	map[slot_idx][node_idx]["visited"] = true
	# BATCH LC — EVERY STEP FEEDS THE DECAY, a blacksmith, a merchant and an event as much as a fight: this is the one
	# mover, so the map, its debug walk and the sim all pay it.
	add_decay(DECAY_PER_STEP)
	# THE EVENT ENGINE — every step counts the returning events down, the one place a step is taken.
	_tick_scheduled_events()
	# RIDGE WATCH — a raided elite that hunts the heroes meets them on the node they just stepped onto. Before
	# `drop_passed`, so the raid's terms laid on its camp move with it even when the camp stood in this column.
	RidgeWatch.hunt_step(self)
	# feat/fight-modifiers — and a modifier laid on a node the party has passed goes with it.
	FightMods.drop_passed(self)
	# THE DEBT-TAKER — and every open debt's interest grows by a step.
	Debts.tick(self)


# Each scheduled event, one step on: a count of steps falls by one and comes due at zero; a column comes due when the
# party stands in it (on its node, when one was chosen) and is dropped once the party is past it on another branch or in
# a later zone. What comes due waits in `events_due` for the next arrival on the map.
func _tick_scheduled_events() -> void:
	if scheduled_events.is_empty():
		return
	var keep: Array = []
	for e in scheduled_events:
		var due := false
		var passed := false
		if (e as Dictionary).has("steps"):
			e["steps"] = int(e["steps"]) - 1
			due = int(e["steps"]) <= 0
		elif int(e.get("zone", -1)) == zone_idx:
			if slot_idx == int(e.get("slot", -1)) and (not e.has("node") or node_idx == int(e["node"])):
				due = true
			elif slot_idx >= int(e.get("slot", -1)):
				passed = true
		elif int(e.get("zone", -1)) < zone_idx:
			passed = true
		if due:
			events_due.append(String(e.get("event", "")))
		elif not passed:
			keep.append(e)
	scheduled_events = keep


# A choice's `schedule` verb (`Events.apply`). `at: "choose"` does not schedule yet: it puts the nodes ahead on
# `event_state.choose`, the screen asks the player which (`schedule_at_node`), and with no node ahead it falls back to
# the next step.
func schedule_event(fx: Dictionary) -> void:
	var ev := String(fx.get("event", ""))
	if not Events.exists(ev):
		push_warning("Run.schedule_event: no event '%s' — nothing scheduled" % ev)
		return
	match String(fx.get("at", "steps")):
		"before_boss":
			# The NEXT boss: this zone's while the party is short of its last column, the next zone's from there on.
			var z := zone_idx if slot_idx < BOSS_SLOT - 1 else zone_idx + 1
			scheduled_events.append({"event": ev, "zone": z, "slot": BOSS_SLOT - 1})
		# THE STRANGER'S THREAD — the next zone, on its column `slot` (its first by default); and the run's final boss: the
		# final zone's boss column, so the event opens when the party is back on the map after that fight, with the end
		# boss still ahead. With no next zone, `next_zone` falls back to the next step.
		"next_zone":
			if has_next_zone():
				scheduled_events.append({"event": ev, "zone": zone_idx + 1,
					"slot": clampi(int(fx.get("slot", 0)), 0, BOSS_SLOT - 1)})
			else:
				scheduled_events.append({"event": ev, "steps": 1})
		"before_end_boss":
			scheduled_events.append({"event": ev, "zone": SLOT_COUNT - 1, "slot": BOSS_SLOT})
		"choose":
			var options := upcoming_nodes(int(fx.get("within", Events.CHOOSE_WITHIN)))
			if options.is_empty():
				scheduled_events.append({"event": ev, "steps": 1})
			else:
				event_state["choose"] = {"event": ev, "options": options}
		_:
			scheduled_events.append({"event": ev, "steps": maxi(int(fx.get("steps", 1)), 1)})


# A choice's `fight` verb: the fight is decided now and put on `event_state.fight`; the screen (or the sim) starts it
# once the choice is applied (`start_event_fight`). The group is the named kinds, else one composed from the zone's
# roster at the party's depth — an elite's when `group` is "elite" or an `elite` is named, the named kind standing in
# for the composed chief.
func begin_event_fight(fx: Dictionary) -> void:
	var named_elite := String(fx.get("elite", ""))
	var ty := "elite" if named_elite != "" or String(fx.get("group", "")) == "elite" else "fight"
	var kinds: Array = []
	for k in fx.get("enemies", []):
		if Enemies._load().has(String(Enemies.RETIRED.get(String(k), String(k)))):
			kinds.append(String(k))
	var theme := String(fx.get("theme", ""))
	if kinds.is_empty():
		kinds = compose(ty, maxi(slot_idx, 0) + 1)
		if theme == "":
			theme = last_theme
		if named_elite != "" and Enemies._load().has(named_elite):
			var at := -1
			for i in kinds.size():
				if ((Enemies._load()[String(kinds[i])] as Dictionary).get("roles", []) as Array).has("elite"):
					at = i
					break
			if at >= 0:
				kinds[at] = named_elite
			else:
				kinds.insert(0, named_elite)
	event_state["fight"] = {"type": ty, "enemies": kinds, "theme": theme if theme != "" else "Warband",
		"win_step": String(fx.get("win_step", "")), "win_text": String(fx.get("win_text", ""))}


# The fight a choice decided, started: the event steps aside (it is no longer pending, so a quit resumes into the fight)
# and waits on `event_fight`; the encounter is armed through the map's own doors. False when no fight was decided.
func start_event_fight(outcome: String, lines: Array) -> bool:
	var f: Dictionary = event_state.get("fight", {})
	if f.is_empty():
		return false
	event_fight = {"id": pending_event, "step": String(f.get("win_step", "")),
		"counters": (event_state.get("counters", {}) as Dictionary).duplicate(true),
		"prev": {"outcome": String(f.get("win_text", "")) if String(f.get("win_text", "")) != "" else outcome,
			"lines": lines}}
	var ty := String(f.get("type", "fight"))
	encounter = {"type": ty, "enemies": f.get("enemies", []), "theme": String(f.get("theme", "Warband")),
		"from_event": pending_event}
	pending_event = ""
	event_state = {}
	arm_fixed_modifier(ty)
	arm_decay_twist(ty)
	return true


# The pick the screen took off `event_state.choose`: the event comes due on that node.
func schedule_at_node(ev: String, slot: int, node: int) -> void:
	scheduled_events.append({"event": ev, "zone": zone_idx, "slot": slot, "node": node})


# The nodes the party can still reach in this zone's next `within` columns, as {slot, node, type}, nearest first.
func upcoming_nodes(within: int) -> Array:
	var reach := {}
	if map.is_empty():
		return []
	if slot_idx < 0:
		for j in (map[0] as Array).size():
			reach.merge(reachable_from(0, j))
	else:
		reach = reachable_from(slot_idx, node_idx)
	var out: Array = []
	for key in reach:
		var s := int(String(key).get_slice(",", 0))
		var j := int(String(key).get_slice(",", 1))
		if s > slot_idx and s <= slot_idx + within and s < map.size():
			out.append({"slot": s, "node": j, "type": String(map[s][j].get("type", ""))})
	out.sort_custom(func(a, b): return int(a["slot"]) < int(b["slot"]) \
		or (int(a["slot"]) == int(b["slot"]) and int(a["node"]) < int(b["node"])))
	return out


# The next returning event that is due and whose requirement holds, armed as the event in progress. False when none is;
# one whose requirement fails is dropped. The map calls this as the party arrives; the sim, at the top of its walk.
func arm_due_event() -> bool:
	# An event a won fight interrupted comes back first, on the page its choice named.
	if not event_fight.is_empty() and not encounter_pending():
		var f: Dictionary = event_fight
		event_fight = {}
		var back := String(f.get("id", ""))
		if String(f.get("step", "")) != "" and Events.exists(back) \
				and not Events.step_cfg(back, String(f["step"])).is_empty():
			pending_event = back
			event_state = {"id": back, "step": String(f["step"]), "counters": f.get("counters", {}),
				"prev": f.get("prev", {})}
			return true
	# THE DEBT-TAKER — just before the run's final boss, every debt still open is collected (`Debts.reckoning_due`).
	if Debts.reckoning_due(self) and not encounter_pending():
		Debts.open_reckoning(self)
		return true
	while not events_due.is_empty():
		var id := String(events_due.pop_front())
		if not Events.exists(id) or not Events.requires_met(self, Events.config(id).get("requires", {})):
			continue
		pending_event = id
		event_state = {}
		if not sim_run and not Events.is_test(id):
			Profile.note_event(id)
		return true
	return false


func current_node() -> Dictionary:
	if slot_idx < 0 or slot_idx >= map.size() or map[slot_idx].is_empty():
		return {}
	return map[slot_idx][clampi(node_idx, 0, map[slot_idx].size() - 1)]


# Where the party stands in the WHOLE run, 1-49 — the readout the zone
# header wants. 0 before the first slot is entered.
# BATCH BM: 49, not 48. The final zone carries a seventeenth slot.
func run_slot_number() -> int:
	if slot_idx < 0:
		return zone_idx * SLOTS_PER_ZONE
	return zone_idx * SLOTS_PER_ZONE + slot_idx + 1


func total_slots() -> int:
	return SLOT_COUNT * SLOTS_PER_ZONE + 1


# BATCH BM §6: the end boss is its OWN slot after the final zone's boss, not
# the final zone's boss itself. A zone boss — including the third — opens
# what follows it; only this one ends the run.
func is_end_boss_slot(slot: int) -> bool:
	return slot == END_BOSS_SLOT and not has_next_zone()


# Every node reachable from (slot, node), as a Dictionary of "slot,index"
# keys. The map screen greys what a step has closed off, and the
# test asserts the entry guarantee against it.
func reachable_from(slot: int, node: int) -> Dictionary:
	var seen := {}
	var frontier: Array = [[slot, node]]
	while not frontier.is_empty():
		var cur: Array = frontier.pop_back()
		var s := int(cur[0])
		var j := int(cur[1])
		var key := "%d,%d" % [s, j]
		if seen.has(key) or s < 0 or s >= map.size() or j >= map[s].size():
			continue
		seen[key] = true
		for t in map[s][j].get("next", []):
			frontier.append([s + 1, int(t)])
	return seen


# ---------- themed encounter generation (the budget system) ----------

# Every enemy carries a power value; every battle rolls a power budget and
# SPENDS IT EXACTLY. Generation is two-step: pick a THEME (a cohesive
# warband, not a random mob), then fill its roles until the budget is gone.
# The field holds at most 6 enemies. CHIEFS ONLY APPEAR IN ELITE FIGHTS.
const MAX_FIELD := 6

# THEMES ARE ROLE-BASED (Batch 34): pool keys are ROLES — any enemy tagged
# with the role (and legal in the current zone) is eligible, so a new
# enemy joins every theme that wants its role automatically. pool: role ->
# max units drawn from it. mins: role -> required units. Optional checks:
# min_units / max_units, min_kinds (distinct KINDS), min_weak (units of
# power <= 1 — fixed from the old "Raiders + Archers" wording), majority
# (that role fills at least half the slots). nodes: node types the theme
# can appear on. Role vocabulary: skirmisher (cheap melee), sniper
# (ranged damage), bulwark (tank/warder), mender (healer), hexer
# (debuff caster), brute (heavy power-3 muscle), elite (chief tier),
# boss.
const THEMES := {
	"Warband": {"pool": {"skirmisher": 3, "sniper": 3, "bulwark": 2, "mender": 2},
		"min_kinds": 3, "nodes": ["fight"]},
	"Swarm": {"pool": {"skirmisher": 5, "sniper": 5, "bulwark": 2, "mender": 2},
		"min_weak": 3, "min_units": 3, "nodes": ["fight"]},
	"Monster Den": {"pool": {"brute": 2, "skirmisher": 2, "hexer": 1, "mender": 1},
		"mins": {"brute": 1}, "nodes": ["fight"]},
	"Cursed Company": {"pool": {"hexer": 3, "bulwark": 2, "skirmisher": 2, "sniper": 2},
		"mins": {"hexer": 2}, "nodes": ["fight"]},
	"Honor Guard": {"pool": {"elite": 1, "bulwark": 3, "skirmisher": 2, "sniper": 2},
		"mins": {"elite": 1, "bulwark": 2}, "nodes": ["elite"]},
	"Ritual": {"pool": {"mender": 3, "hexer": 2, "bulwark": 3, "skirmisher": 2},
		"mins": {"mender": 2, "bulwark": 1}, "nodes": ["fight"]},
	"Poison Volley": {"pool": {"sniper": 4, "hexer": 2, "skirmisher": 1, "bulwark": 2,
		"mender": 1}, "mins": {"sniper": 3}, "majority": "sniper", "nodes": ["fight"]},
	"Lightning Storm": {"pool": {"mender": 4, "hexer": 2, "bulwark": 2, "skirmisher": 2,
		"sniper": 2}, "mins": {"mender": 2}, "nodes": ["fight"]},
	"Rage Company": {"pool": {"elite": 2, "brute": 2, "skirmisher": 4, "sniper": 2},
		"mins": {"elite": 1, "skirmisher": 2}, "nodes": ["elite"]},
	"Guardian Circle": {"pool": {"bulwark": 5, "mender": 1, "skirmisher": 2, "sniper": 2},
		"mins": {"bulwark": 3}, "nodes": ["fight"]},
	"Elite Patrol": {"pool": {"elite": 2, "bulwark": 2, "mender": 2, "brute": 1,
		"skirmisher": 1, "sniper": 1},
		"mins": {"elite": 1, "bulwark": 1, "mender": 1},
		"max_units": 4, "nodes": ["elite"]},
	"Boss Escort": {"pool": {"boss": 1, "bulwark": 2, "mender": 2, "brute": 2,
		"skirmisher": 2, "sniper": 2}, "mins": {"boss": 1}, "nodes": ["boss"]},
}

var last_theme := ""  # theme of the most recently composed encounter


# Test hook (DOD_SIM_THEME): one warband of the named theme at an exact
# budget and roster, ignoring run state. Empty array when nothing fits.
func compose_test(theme_name: String, budget: int, roster := 1) -> Array:
	if not THEMES.has(theme_name):
		return []
	var warband := _theme_pick(THEMES[theme_name], budget, roster)
	if warband.is_empty():
		return []
	last_theme = theme_name
	warband.shuffle()
	return warband


# Sweep hook (DOD_SIM_SWEEP): one warband at an EXACT budget, drawn from a
# random fight-node theme — the real map's draw minus the budget roll.
# Ignores run state. Empty array when no fight theme can spend the budget.
func compose_budget(budget: int, roster := 1) -> Array:
	var candidates: Array = []
	for theme_name in THEMES:
		if THEMES[theme_name]["nodes"].has("fight"):
			candidates.append(theme_name)
	candidates.shuffle()
	for theme_name in candidates:
		var warband := _theme_pick(THEMES[theme_name], budget, roster)
		if warband.is_empty():
			continue  # theme can't spend this budget — try another
		last_theme = theme_name
		warband.shuffle()
		return warband
	return []


# The budget scales across EACH ZONE (tier = the floor within the zone,
# 1-16 with the boss on 16) as a continuous ramp (Batch T): the old three
# bands (3-6 / 6-9 / 10-12) put a cliff exactly at tier 4, and 40 of 50
# simulated wipes landed on it. Every stage restarts the ladder (BATCH JX §1: the
# zone standing at a stage fields its one roster, and the stage's multiplier below
# carries the escalation).
# Enemy stat scaling is zone-local (Batch 36): every zone replays the
# 1..16 tier ladder and its position in the run applies a flat base
# multiplier. Keyed by the STAGE, never the zone (BATCH JX §1, the designer's: a
# zone's enemies take their stage's stats) — any zone is x1.0 at the first stage
# and x2.2 at the third — so adding a zone is data work, never formula work: it
# takes the multiplier of whatever stage it stands at (a fourth stage, were
# SLOT_COUNT raised, would continue the ~x1.5 step).
const ZONE_BASE_MULTS := [1.0, 1.5, 2.2]

# BATCH BM §5 — THE DIFFICULTY LADDER. Three rungs, and the ladder is what
# tiers 2 and 3 of the talent tree are FOR: vertical progression with nothing
# absorbing it means the game only ever gets easier.
#
# `difficulty` was Batch Y's alpha testing lever — a String var, saved with
# the run, armable from the draft and from DOD_SIM_DIFFICULTY, folded into
# ONE multiplier at zone_base_mult. THE FIELD IS REUSED, NOT SHADOWED: every
# one of those properties is what the ladder needs, so the change is to the
# TABLE it keys into, not to the plumbing. Y's two ids still resolve
# (LEGACY_DIFFICULTY below) so a saved run and every old sim script load.
#
# EVERY SCALING NUMBER HERE IS PROVISIONAL AND SAID SO. Balance is deferred
# by designer decision; the STRUCTURE is what ships.
#   rung 1 "Wanderer"  x0.50  — DELIBERATELY BELOW the present balance,
#                               because this is the rung played with ZERO
#                               talents and it is the gate the whole meta
#                               layer sits behind. BATCH BN CHOSE THIS FLOAT
#                               BY MEASUREMENT RATHER THAN BY GUESS: BM
#                               inherited Batch Y's 0.70 from the Wanderer
#                               affordance, which is a number picked for a
#                               different job, and an untalented party
#                               completed 12-13% at it — eight attempts
#                               before the first unlock, with nothing banked
#                               in between. Untalented completion, balanced
#                               route, n=100 a row:
#                                   x0.70  13%   x0.60  28%
#                                   x0.50  83%   x0.40  95%
#                               70% (a first run won in one or two attempts)
#                               is the target and 0.50 is the closest of the
#                               four. THE CURVE IS A CLIFF between 0.60 and
#                               0.50 and 70% sits inside that unsampled gap,
#                               so the honest reading is "the nearest
#                               sampled value", not "the right number to
#                               three figures" — a later playtest may move it.
#   rung 2 "Warden"    x1.00  — the present balance, byte-for-byte. BK's
#                               39.3/43.3/21.3% completions were measured
#                               here, so nothing about that row moves.
#   rung 3 "Ruin"      x1.30  — provisional.
#
# EACH RUNG ABOVE 1 ADDS A NAMED TWIST as well as scaling, on the
# ascension-ladder principle: stat inflation alone is a wall, a named twist
# is a ladder. Both twists REUSE existing machinery rather than building new.
#   safe_band /     — the two severity bands a bargain is dealt from, each
#   gamble_band       [lowest, highest] and inclusive: roll_offer draws the
#                     safe slot from the first and the two gambles from the
#                     second. Rung by rung the safe slot gets less mild.
#   fixed_modifier  — the mini-boss, the zone bosses and the end boss carry
#                     a modifier.
#
# BATCH IM §1 — TWO BANDS A RUNG, AND NO FALLBACK. The ladder carried ONE
# field here, `severity_floor`, and it did two jobs: it said what the safe slot
# draws from (severity <= N) and where the gambles start (severity > N). At Ruin
# the floor was the table's top, so no gamble stood above it, both gambles fell
# back to the whole table, and the hardest rung dealt the mildest bargains in
# the game (2.30 against Warden's 3.29 — IL §2). Each rung now names both bands,
# every band is non-empty over MODIFIERS by construction (`check_im` §1 holds it),
# and nothing falls back. Wanderer's and Warden's bands are the floor's own split,
# so their offers are dealt exactly as before; Ruin's safe slot is drawn from the
# band Warden's gambles come out of and the band below it — AT RUIN THERE IS NO
# MILD OPTION.
#
# BATCH IN §1 — RUIN's GAMBLES ARE SEVERITY 5, AND NO OTHER RUNG's BANDS REACH IT.
# Three bargains stand at severity 5 — whichever three the measurement grades hardest
# (four until IP §1b) — so a severity-5 modifier is one Wanderer and Warden are never
# offered; Ruin's safe slot stays 3–4. The band holds three and two are drawn without
# replacement.
const DIFFICULTIES := {
	"wanderer": {"rung": 1, "name": "Wanderer", "mult": 0.50,
		"blurb": "The rung lays no twist of its own.",
		"safe_band": [1, 2], "gamble_band": [3, 4], "fixed_modifier": false},
	"warden": {"rung": 2, "name": "Warden", "mult": 1.00,
		"blurb": "The guaranteed mild bargain gets less mild.",
		"safe_band": [1, 3], "gamble_band": [4, 4], "fixed_modifier": false},
	"ruin": {"rung": 3, "name": "Ruin", "mult": 1.30,
		"blurb": "Harsher bargains, and fixed encounters carry a modifier.",
		"safe_band": [3, 4], "gamble_band": [5, 5], "fixed_modifier": true},
}
const DIFFICULTY_ORDER := ["wanderer", "warden", "ruin"]
# Batch Y's two ids, kept resolvable so a saved run and every DOD_SIM_
# DIFFICULTY script still loads. "standard" WAS the present balance and maps
# to rung 2; "wanderer" kept its own id and its own multiplier.
const LEGACY_DIFFICULTY := {"standard": "warden"}
var difficulty := "wanderer"


func difficulty_id(raw: String) -> String:
	if DIFFICULTIES.has(raw):
		return raw
	return String(LEGACY_DIFFICULTY.get(raw, "wanderer"))


func difficulty_def() -> Dictionary:
	return DIFFICULTIES[difficulty_id(difficulty)]


# The rung number 1-3 — what the end boss unlocks on Profile, and the only
# thing outside this block that should read the ladder as a number.
func difficulty_rung() -> int:
	return int(difficulty_def()["rung"])


func difficulty_mult() -> float:
	return float(difficulty_def()["mult"])


# The zone ladder ALONE — position, not identity, and no rung in it. Factored
# out at BATCH EO §2 so the two spawn-time multipliers can disagree about the
# rung while agreeing about the zone. Bit-identical to what the two callers
# below used to compute inline: same operands, same association.
func _zone_ladder(slot: int) -> float:
	if slot <= ZONE_BASE_MULTS.size():
		return ZONE_BASE_MULTS[maxi(slot, 1) - 1]
	return ZONE_BASE_MULTS[ZONE_BASE_MULTS.size() - 1] \
		* pow(1.5, slot - ZONE_BASE_MULTS.size())


# THE ATTACK PATH, and the rung's whole magnitude. Unchanged.
func zone_base_mult(slot: int) -> float:
	return _zone_ladder(slot) * difficulty_mult()


# BATCH EO §2 — THE HEALTH PATH, AND THE RUNG IS FLOORED OUT OF IT.
#
# The ladder's multiplier used to discount enemy HEALTH as well as enemy
# damage, and health is not forgiveness — it is the fight's LENGTH, and length
# is the only thing that lets an enemy ask a question. Stability is a flat 100
# at every rung and `ab.pressure` is flat too, so the Break gate needs the SAME
# number of hero turns at rung 1 as at rung 3; halving the pool ended the fight
# before the party could reach it. The same half took the 2.5-4.0 delay
# telegraphs, the statuses worth cleansing and the turn of pressure an item is
# for. Measured untalented at EO §1: 5.7 rounds a trash fight at rung 1 against
# 7.8 at rung 2 — two rounds of questions the rung never got to pose.
#
# **THE FLOOR AT 1.0 IS WHAT KEEPS THIS RUNG 1'S CHANGE ALONE.** Rung 2
# multiplies by 1.00 and rung 3 by 1.30; `maxf` returns both untouched, so the
# product is bit-identical above rung 1 and no higher rung moves. The rung
# still forgives — it forgives on DAMAGE, which is where a wrong answer is paid
# for, rather than by never asking.
func zone_base_mult_hp(slot: int) -> float:
	return _zone_ladder(slot) * maxf(difficulty_mult(), 1.0)


# BATCH GJ §3 — THE END BOSS IS NOT DISCOUNTED BY THE RUNG (ruled by the designer).
#
# Rung 1's x0.50 reached the final fight, and a party with every hero at 1
# health beat the end boss on it (GI's drive): a last boss that cannot kill a
# party on the floor teaches nothing, and rung 1 exists to teach. So the end
# boss's two multipliers are one, and it is the health path's — the zone ladder
# with the rung FLOORED AT 1.0. The Crown carries authored numbers
# (`data/enemies.json`) and meets every rung with them unscaled by a discount,
# which at rung 1 means rung 2's values.
#
# **A FLOOR, NOT A REMOVAL, AND THE BRIEF'S OWN CHECK IS WHY.** Taking the rung
# term off outright would also take rung 3's x1.30 off the end boss — 23% less
# health and attack on the rung built to be hardest — and the ruling came with
# "rungs 2 and 3 must not move". `maxf` returns x1.00 and x1.30 untouched, so
# above rung 1 this is bit-identical to what the spawn computed before and only
# rung 1's end boss moves. The other reading is one line and is owed a ruling
# (`docs/reports/GJ.md`, NEEDS A RULING).
func end_boss_mult(slot: int) -> float:
	return _zone_ladder(slot) * maxf(difficulty_mult(), 1.0)


# The tier is the SLOT NUMBER (1-16). Batch T's ramp was fitted against slot
# DEPTH and Batch AN kept it byte-for-byte on a 12-slot line; BATCH BK §5
# RESCALES IT ACROSS 16 AND CHANGES NOTHING ELSE. Both ENDS are held exactly
# where AN left them — slot 1 still opens at 3-5 and the last slot before the
# boss still tops out at 8-10 — so the slope falls from 0.5 a slot to 5/14,
# and the boss band is untouched. Keeping the old SLOPE instead would have run
# the pre-boss slot to 10-12 and collided with the boss's own band, which is
# difficulty tuning wearing a rescale's clothes; §7 forbids it.
#   t1:3-5  t4:4-6  t8:5-7 (mini-boss)  t12:6-8  t15:8-10  t16:10-12 (boss)
func battle_budget(tier := -1) -> int:
	if tier <= 0:
		tier = slot_idx + 1
	tier = clampi(tier, 1, SLOTS_PER_ZONE)
	if tier >= SLOTS_PER_ZONE:
		# The boss slot keeps its band: the Escort composition (boss 7 +
		# power 3-5 of company) is authored content, not the fight ladder.
		return randi_range(10, 12)
	var lo := 3 + int(floor((tier - 1) * 5.0 / 14.0))
	return randi_range(lo, lo + 2)


func compose(node_type: String, tier := -1) -> Array:
	var budget := battle_budget(tier)
	# The ramp's tier-6 roll can dip to 4, but the cheapest elite theme
	# (Rage Company) needs 6 in every roster — below that an elite node
	# would silently degrade to the plain-mob fallback while still paying
	# elite rewards. Floor it; elite means elite.
	if node_type in ["elite", "miniboss"]:
		budget = maxi(budget, 6)
	# The mini-boss draws from the ELITE themes (Batch AH: "elite stats with
	# a boss-tier health pool" — the composition is an elite's, and the
	# health multiplier that makes it a mini-boss is applied at spawn).
	var theme_key := "elite" if node_type == "miniboss" else node_type
	# BATCH GI — A ZONE BOSS NODE FIELDS THE BOSS ITS ZONE NAMES. The escort's
	# `boss` role used to resolve to every kind the roster tags `boss`, and the
	# END boss's kind carries all three rosters, so about one zone boss in seven
	# was the Hollow Crown while the map, the profile's tally and the zone's own
	# art named the zone's boss. `ZONE_DEFS` gives a zone ONE boss, and that is
	# the node's identity; the creature follows it. The end boss stays the one
	# node that is never composed at all (`_compose_warbands`).
	var named_boss := boss_kind() if node_type == "boss" else ""
	var candidates: Array = []
	for theme_name in THEMES:
		if THEMES[theme_name]["nodes"].has(theme_key):
			candidates.append(theme_name)
	candidates.shuffle()
	for theme_name in candidates:
		var warband := _theme_pick(THEMES[theme_name], budget, -1, named_boss)
		if warband.is_empty():
			continue  # theme can't spend this budget — try another
		last_theme = theme_name
		warband.shuffle()
		return warband
	# Nothing fit — plain mob fallback (kept as a safety net).
	last_theme = "Warband"
	var fb_kinds := Enemies.kinds_for_roster(active_roster() if active else 1) \
		.filter(func(k): return Enemies.power(k) <= 2)
	if fb_kinds.is_empty():
		fb_kinds = ["raider"]
	var fallback: Array = []
	for i in clampi(budget / 2, 2, 5):
		fallback.append(fb_kinds.pick_random())
	return fallback


# Every exact-budget warband a theme can field (arrays of enemy kinds), in
# the walk's order. **NO GAME PATH CALLS THIS SINCE JV §1**: a fight draws
# through `_theme_pick`, which counts this list and takes one warband from it
# without building it. The list stays the door for what reads the list itself
# — `check_jr` §1's and `check_js` §1's derivations over every warband — and
# the reference `check_jv` holds the draw to.
func _theme_combos(spec: Dictionary, budget: int, roster := -1,
		named_boss := "") -> Array:
	if roster <= 0:
		roster = active_roster() if active else 1
	var role_kinds := _role_kinds(spec, roster, named_boss)
	# BATCH JU §1 — THE WALK CUTS A BRANCH THAT CANNOT SPEND ITS BUDGET, AND COPIES NOTHING UNTIL A WARBAND IS FOUND. Every kind a
	# role holds multiplies this walk, and until JV §1 the map walked it for every fight node of a zone as it was built, so four
	# kinds in the Forest's two rosters made a Forest map three to four times slower to compose (the map draws through `_theme_pick` now). A branch is cut only when what is left of its budget is
	# more than its role's remaining slots at that role's dearest remaining kind, plus every later role's slots at its own dearest
	# (`caps`), or more than its free field slots at the dearest power still to come (`dear`): such a branch can never end at zero,
	# so the walk returns the same warbands in the same order and no die moves (JU's probe hashed the whole output on both codes).
	var roles: Array = spec["pool"].keys()
	var caps: Array = []
	var dear: Array = []
	var rest := {}
	caps.resize(roles.size() + 1)
	dear.resize(roles.size() + 1)
	caps[roles.size()] = 0
	dear[roles.size()] = 0
	for i in range(roles.size() - 1, -1, -1):
		var ks: Array = role_kinds[roles[i]]
		var suffix: Array = []
		suffix.resize(ks.size())
		var mp := 0
		for j in range(ks.size() - 1, -1, -1):
			mp = maxi(mp, Enemies.power(ks[j]))
			suffix[j] = mp
		rest[i] = suffix
		caps[i] = int(caps[i + 1]) + int(spec["pool"][roles[i]]) * mp
		dear[i] = maxi(int(dear[i + 1]), mp)
	var results: Array = []
	_combo_walk(spec, roles, role_kinds, 0, budget, [], {}, results, {"caps": caps, "dear": dear, "rest": rest})
	return results


# The kinds each of a theme's roles draws from on a roster — the one answer the
# list and the draw both read. Roles resolve to the kinds legal on the roster;
# a kind with two role tags is claimed by the first pooled role that wants it,
# so pool caps never double-count.
func _role_kinds(spec: Dictionary, roster: int, named_boss: String) -> Dictionary:
	var zone_kinds := Enemies.kinds_for_roster(roster)
	var role_kinds := {}
	var claimed := {}
	for role in spec["pool"]:
		var lst: Array = []
		# BATCH GI — on a zone boss node the `boss` role is the zone's named boss
		# and nothing else (`compose` says why). Every other caller passes none
		# and resolves the role against the roster as it always did.
		if role == "boss" and named_boss != "":
			lst.append(named_boss)
			claimed[named_boss] = true
		else:
			for kind in zone_kinds:
				if not claimed.has(kind) and Enemies.roles(kind).has(role):
					lst.append(kind)
					claimed[kind] = true
		role_kinds[role] = lst
	return role_kinds


# BATCH JV §1 — THE DRAW COUNTS THE LIST AND NEVER BUILDS IT (the designer's
# decision: a roster's kind count stops setting the cost of building a map).
# `_theme_combos` lists every warband a theme can field at a budget, and every
# kind a roster holds multiplied that list (JU §1). The draw COUNTS the
# warbands the same walk would reach from each state instead — memoised on
# what the leaf test reads: the role and the kind, the role's slots left, the
# budget left, the units so far, the majority role's units, the weak units and
# the distinct kinds (those two capped where the test stops caring) and the
# menders — so its work grows with those states, not with the warbands. It then walks
# down the branches, by their counts, to the warband the die names.
# **ONE DIE, THE SAME DIE**: `pick_random()` is `arr[randi() % arr.size()]`
# and spends one `randi()` (JV's probe on Godot 4.7), so the draw takes
# `randi() % count` and returns the warband the list holds at that index — a
# seed draws the warband it drew before and leaves the same die behind, and a
# theme that cannot spend its budget spends none, as an empty list spent none.
# `check_jv` holds the count and the order to the list's on every theme and
# every roster the zones name, at budgets 1 to two past the game's top.
func _theme_pick(spec: Dictionary, budget: int, roster := -1,
		named_boss := "") -> Array:
	var dw := _draw_frame(spec, budget, roster, named_boss)
	var total := _draw_total(dw)
	if total <= 0:
		return []
	return _draw_unrank(dw, randi() % total)


# How many warbands `_theme_combos` would list, counted without listing them.
func _theme_count(spec: Dictionary, budget: int, roster := -1,
		named_boss := "") -> int:
	return _draw_total(_draw_frame(spec, budget, roster, named_boss))


# The warband `_theme_combos` would list at `index`, found without listing (no
# die: the index is given). Empty when the index is past the count.
func _theme_at(spec: Dictionary, budget: int, index: int, roster := -1,
		named_boss := "") -> Array:
	var dw := _draw_frame(spec, budget, roster, named_boss)
	if index < 0 or index >= _draw_total(dw):
		return []
	return _draw_unrank(dw, index)


# What one draw reads, built once a call: each role's kinds with their power,
# weakness and mender tag, the pool's caps and floors, the leaf test's terms,
# the radices the memo's key packs the state in, and the memo.
func _draw_frame(spec: Dictionary, budget: int, roster: int, named_boss: String) -> Dictionary:
	if roster <= 0:
		roster = active_roster() if active else 1
	var role_kinds := _role_kinds(spec, roster, named_boss)
	var roles: Array = spec["pool"].keys()
	var mins: Dictionary = spec.get("mins", {})
	# A floor on a role the pool never draws can never be met: `_combo_ok`
	# reads its count as 0, so no warband passes.
	var nothing_fits := budget < 0
	for role in mins:
		if not role_kinds.has(role) and int(mins[role]) > 0:
			nothing_fits = true
	var kinds: Array = []
	var powers: Array = []
	var weak: Array = []
	var mender: Array = []
	var caps: Array = []
	var floors: Array = []
	var kmax := 0
	var pmax := 0
	for role in roles:
		var ks: Array = role_kinds[role]
		var ps: Array = []
		var ws: Array = []
		var ms: Array = []
		for kind in ks:
			ps.append(Enemies.power(kind))
			ws.append(Enemies.power(kind) <= 1)
			ms.append(Enemies.roles(kind).has("mender"))
		kinds.append(ks)
		powers.append(ps)
		weak.append(ws)
		mender.append(ms)
		caps.append(int(spec["pool"][role]))
		floors.append(int(mins.get(role, 0)))
		kmax = maxi(kmax, ks.size())
		pmax = maxi(pmax, int(spec["pool"][role]))
	var mu: int = spec.get("max_units", MAX_FIELD)
	var wcap := int(spec.get("min_weak", 0)) if spec.has("min_weak") else 0
	var kcap := int(spec.get("min_kinds", 0)) if spec.has("min_kinds") else 0
	return {"n": roles.size(), "kinds": kinds, "powers": powers, "weak": weak,
		"mender": mender, "caps": caps, "floors": floors, "nothing_fits": nothing_fits,
		"budget": maxi(budget, 0), "max_units": mu,
		"min_units": int(spec.get("min_units", 1)),
		"maj": roles.find(spec["majority"]) if spec.has("majority") else -1,
		"has_maj": spec.has("majority"), "wcap": maxi(wcap, 0), "kcap": maxi(kcap, 0),
		"rk": kmax + 1, "rp": pmax + 1, "rb": maxi(budget, 0) + 1, "ru": mu + 1,
		"memo": {}}


func _draw_total(dw: Dictionary) -> int:
	if dw["nothing_fits"]:
		return 0
	var first := int(dw["caps"][0]) if int(dw["n"]) > 0 else 0
	return _draw_count(dw, 0, 0, first, int(dw["budget"]), 0, 0, 0, 0, 0)


# `_combo_ok` at a leaf, on the state's terms. The floors (`mins`) are read as
# each role is left, so they are not here; a mender past the ceiling is cut as
# it is picked (`_menders_ok`), so neither is that.
func _draw_leaf(dw: Dictionary, units: int, maj: int, weak: int, dist: int) -> bool:
	if units < int(dw["min_units"]):
		return false
	if weak < int(dw["wcap"]):
		return false
	if bool(dw["has_maj"]) and maj * 2 < units:
		return false
	if dist < int(dw["kcap"]):
		return false
	return true


# How many warbands the walk reaches from a state: role `r`, its kind `k`, `rl`
# of its slots left, `left` of the budget, `units` fielded, `maj` of the
# majority role, `weak` units of power 1 or less (capped at the floor), `dist`
# distinct kinds (capped at the floor) and `mend` mender-tagged units.
func _draw_count(dw: Dictionary, r: int, k: int, rl: int, left: int, units: int,
		maj: int, weak: int, dist: int, mend: int) -> int:
	var n_roles: int = dw["n"]
	if r == n_roles:
		return 1 if left == 0 and _draw_leaf(dw, units, maj, weak, dist) else 0
	var ks: Array = dw["kinds"][r]
	if k == ks.size() or rl == 0:
		if int(dw["caps"][r]) - rl < int(dw["floors"][r]):
			return 0
		var next_cap := int(dw["caps"][r + 1]) if r + 1 < n_roles else 0
		return _draw_count(dw, r + 1, 0, next_cap, left, units, maj, weak, dist, mend)
	var ru: int = dw["ru"]
	var key: int = r * int(dw["rk"]) + k
	key = key * int(dw["rp"]) + rl
	key = key * int(dw["rb"]) + left
	key = key * ru + units
	key = key * ru + maj
	key = key * (int(dw["wcap"]) + 1) + weak
	key = key * (int(dw["kcap"]) + 1) + dist
	key = key * ru + mend
	var memo: Dictionary = dw["memo"]
	if memo.has(key):
		return memo[key]
	var kp: int = dw["powers"][r][k]
	var is_weak: bool = dw["weak"][r][k]
	var is_mender: bool = dw["mender"][r][k]
	var is_maj := r == int(dw["maj"])
	var mu: int = dw["max_units"]
	var wcap: int = dw["wcap"]
	var kcap: int = dw["kcap"]
	var tot := 0
	for n in range(0, rl + 1):
		if kp * n > left or units + n > mu:
			break
		var m2 := mend + (n if is_mender else 0)
		if not _menders_ok(m2):
			break
		tot += _draw_count(dw, r, k + 1, rl - n, left - kp * n, units + n,
			maj + (n if is_maj else 0), mini(wcap, weak + (n if is_weak else 0)),
			mini(kcap, dist + (1 if n > 0 else 0)), m2)
	memo[key] = tot
	return tot


# The warband at `index` in the walk's order: at each kind, the branches in the
# walk's own order (none of it, then one, then two …), the one whose count holds
# what is left of the index taken.
func _draw_unrank(dw: Dictionary, index: int) -> Array:
	var picked: Array = []
	var n_roles: int = dw["n"]
	var mu: int = dw["max_units"]
	var wcap: int = dw["wcap"]
	var kcap: int = dw["kcap"]
	var r := 0
	var k := 0
	var rl := int(dw["caps"][0]) if n_roles > 0 else 0
	var left: int = dw["budget"]
	var units := 0
	var maj := 0
	var weak := 0
	var dist := 0
	var mend := 0
	while r < n_roles:
		var ks: Array = dw["kinds"][r]
		if k == ks.size() or rl == 0:
			r += 1
			k = 0
			rl = int(dw["caps"][r]) if r < n_roles else 0
			continue
		var kp: int = dw["powers"][r][k]
		var is_weak: bool = dw["weak"][r][k]
		var is_mender: bool = dw["mender"][r][k]
		var is_maj := r == int(dw["maj"])
		var took := -1
		for n in range(0, rl + 1):
			if kp * n > left or units + n > mu:
				break
			var m2 := mend + (n if is_mender else 0)
			if not _menders_ok(m2):
				break
			var u2 := units + n
			var j2 := maj + (n if is_maj else 0)
			var w2 := mini(wcap, weak + (n if is_weak else 0))
			var d2 := mini(kcap, dist + (1 if n > 0 else 0))
			var c := _draw_count(dw, r, k + 1, rl - n, left - kp * n, u2, j2, w2, d2, m2)
			if index < c:
				took = n
				units = u2
				maj = j2
				weak = w2
				dist = d2
				mend = m2
				break
			index -= c
		if took < 0:
			push_error("Run._draw_unrank: the index ran past the count — the draw and its count disagree")
			return []
		for _x in took:
			picked.append(ks[k])
		rl -= took
		left -= kp * took
		k += 1
	return picked


func _combo_walk(spec: Dictionary, roles: Array, role_kinds: Dictionary,
		r_idx: int, left: int, picked: Array, role_counts: Dictionary,
		results: Array, cut := {}) -> void:
	if r_idx == roles.size():
		if left == 0 and _combo_ok(spec, picked, role_counts):
			results.append(picked.duplicate())
		return
	var role: String = roles[r_idx]
	_role_walk(spec, roles, role_kinds, r_idx, role_kinds[role], 0,
		int(spec["pool"][role]), left, picked, role_counts, results, cut)


# Chooses how many of each kind fill one role's slots (the pool value caps
# the ROLE total, not each kind). `picked` and `role_counts` are grown and put
# back as the walk goes (JU §1), so a copy is made only of a warband found.
func _role_walk(spec: Dictionary, roles: Array, role_kinds: Dictionary,
		r_idx: int, kinds: Array, k_idx: int, role_left: int, left: int,
		picked: Array, role_counts: Dictionary, results: Array, cut := {}) -> void:
	if k_idx == kinds.size() or role_left == 0:
		_combo_walk(spec, roles, role_kinds, r_idx + 1, left, picked,
			role_counts, results, cut)
		return
	var max_units: int = spec.get("max_units", MAX_FIELD)
	if not cut.is_empty():
		var here: int = int((cut["rest"][r_idx] as Array)[k_idx])
		var reach: int = mini(role_left * here + int(cut["caps"][r_idx + 1]),
			(max_units - picked.size()) * maxi(here, int(cut["dear"][r_idx + 1])))
		if left > reach:
			return
	var kind: String = kinds[k_idx]
	var role: String = roles[r_idx]
	var kp := Enemies.power(kind)
	var base := picked.size()
	var had_key := role_counts.has(role)
	var had := int(role_counts.get(role, 0))
	for n in range(0, role_left + 1):
		var cost: int = kp * n
		if cost > left or base + n > max_units:
			break
		if n > 0:
			picked.append(kind)
		role_counts[role] = had + n
		_role_walk(spec, roles, role_kinds, r_idx, kinds, k_idx + 1,
			role_left - n, left - cost, picked, role_counts, results, cut)
	picked.resize(base)
	if had_key:
		role_counts[role] = had
	else:
		role_counts.erase(role)


func _combo_ok(spec: Dictionary, picked: Array, role_counts: Dictionary) -> bool:
	if picked.size() < int(spec.get("min_units", 1)):
		return false
	for role in spec.get("mins", {}):
		if int(role_counts.get(role, 0)) < int(spec["mins"][role]):
			return false
	# min_weak counts units of power <= 1 (not any hardcoded kind list).
	if spec.has("min_weak"):
		var weak := 0
		for kind in picked:
			if Enemies.power(kind) <= 1:
				weak += 1
		if weak < int(spec["min_weak"]):
			return false
	if spec.has("majority") \
			and int(role_counts.get(spec["majority"], 0)) * 2 < picked.size():
		return false
	if spec.has("min_kinds"):
		var distinct := {}
		for kind in picked:
			distinct[kind] = true
		if distinct.size() < int(spec["min_kinds"]):
			return false
	# Healers stack into walls (Batch V): cap mender-TAGGED kinds at 2 per
	# warband no matter which pool claimed them — a Grave Totem drawn
	# through a hexer pool still heals, and two heals plus a cleanse is a
	# wall rather than a question.
	var menders := 0
	for kind in picked:
		if Enemies.roles(kind).has("mender"):
			menders += 1
	if not _menders_ok(menders):
		return false
	return true


# The mender ceiling, one answer for the list's test and the draw's (JV §1). It
# is a ceiling — a count past it fails, and so does every larger one — so the
# draw stops a kind's branches at the first count past it.
func _menders_ok(menders: int) -> bool:
	return menders <= 2


func heal_party(pct: float, fell_pct := -1.0) -> void:
	for member in party:
		if member["hp"] > 0:
			var heal: float = fell_pct if fell_pct >= 0.0 and member.get(BattleUnit.FELL_LAST_FIGHT, false) else pct
			member["hp"] = mini(member["hp"] + int(member["max_hp"] * heal), member["max_hp"])


# BATCH JD §2, RESIZED AT JE §1 — THE CLEARING HEAL, AND WHAT A FALL COSTS OUT OF IT (JE §0.1, the designer's): A HERO WHO
# FALLS WALKS OUT AT THE FLOOR AND THE RELICS REACH HIM; WHAT THE FALL COSTS IS THE BASE CLEARING HEAL, FIXED. A gap that
# widened with every relic was a penalty on earning rewards. He stood above the floor until JD only because this heal
# runs after `sync_victory_state`'s floor and `heal_party` read `hp > 0`. **`BattleUnit.FELL_LAST_FIGHT` is the door**:
# his health no longer says who fell, the battle's bodies are gone by the map, and the readout is a read, off in a sim
# and on no save. Both victory branches call this, so the two cannot differ.
func clearing_heal() -> void:
	heal_party(victory_heal_pct(), fallen_heal_pct())


# What a hero still down when the fight ended takes: every relic's add and not the base. Cairnmoss Poultice buys the
# base back, so he takes what everyone takes and nothing of its own.
func fallen_heal_pct() -> float:
	return victory_heal_pct() if relic_add("fallen_recover") > 0.0 else relic_add("victory_heal_pct")


# What the victory card adds to *the heroes recover*, which is not the figure of a hero the base passed by.
func clearing_heal_note() -> String:
	if relic_add("fallen_recover") > 0.0:
		return ""
	for member in party:
		if member.get(BattleUnit.FELL_LAST_FIGHT, false):
			var pct := int(round(fallen_heal_pct() * 100))
			return " A hero left down recovers %d%%." % pct if pct > 0 else " A hero left down does not."
	return ""


# Awakening HP sync (Batch T). A lineage's stat block used to raise max HP at awakening;
# since the lineage ruling the class carries the one block, so a member made from his class
# config already has it. Kept as the one door that lifts a member whose snapshot is below
# his class's health (a save written before the ruling): it raises max and current HP by the
# same amount, never to full, so any damage already taken is kept.
func sync_spec_hp(idx: int) -> void:
	var member: Dictionary = party[idx]
	if String(member.get("spec", "")) == "" and not bool(member.get("awakened", false)):
		return
	var class_hp := int(Classes.CLASS_STATS.get(String(member.get("key", "")), {}).get("max_hp", 0))
	var delta := class_hp - int(member["max_hp"])
	if delta > 0 and int(member["hp"]) > 0:
		member["max_hp"] = class_hp
		member["hp"] = int(member["hp"]) + delta


# Restores spirit: every hero who holds Mana.
#
# BATCH IF §0.1b — THE HUNTER WAS LEFT OUT BY A GUARD THAT OUTLIVED ITS PREMISE. The
# Mage-and-Cleric test was written when the Hunter ran on Focus; Batch 28 put him on
# Mana and the guard was never moved, so the Cracked Hourglass — whose card says
# *every hero* — refilled two of the three Mana heroes. The test is the class's own
# opening bar now (`HERO_BASE`: the Warrior's is 0, he holds Rage). **AND IT NEVER
# TAKES MANA AWAY**: a bar above the member's `max_mana` is left where it stands rather
# than cut to the cap, so *recovers* is never a loss. BATCH IG §4 — the member carries
# the bar's true maximum from his first fight's end (`sync_victory_state`), so a +20
# node's bar is restored against 120, not cut at 100; the guard stays for any bar a
# later door carries past it.
func restore_mana(pct: float) -> void:
	for member in party:
		if int((HERO_BASE.get(String(member["key"]), {}) as Dictionary).get("mana", 0)) <= 0:
			continue
		var held := int(member["mana"])
		member["mana"] = maxi(held, mini(held + int(member["max_mana"] * pct), int(member["max_mana"])))


func random_loot() -> String:
	return LOOT_POOL.pick_random()


# ---------- rune generation (shared by the Peddler and elite drops) ----------

# ---------- Batch AD: the two experiment arms (MEASUREMENT ONLY) ----------
#
# Three batches authored the rune pool and twice the measurement came back
# "the authored pool at current power does not move completions beyond
# noise". Two hypotheses were named and never separated: the entries are
# too WEAK, or they never ARRIVE (acquisition is ~0.55-0.7 runes per hero
# per run, out of the four written for that spec). These two flags move one
# variable each so the next measurement can tell them apart.
#
# NEITHER SHIPS AS A DEFAULT, and both are gated on `sim_run` as well as on
# the env var — that gate is the load-bearing half: a player with a stale
# export in their shell would otherwise silently be in an experiment arm,
# and these two cannot be, because a real run never sets sim_run. Asserted
# in test_runes.gd, not just intended. **Since IV §2 every sim-family flag
# is gated the same way** — `DOD_SIM_RUNES` beside these two, and at the
# battle the full-kit grant, the standalone relic loadout and the forced
# lineup — and `check_iv` §2 holds every environment read, one row each.
const RICH_SLOTS := 4  # DOD_SIM_RUNE_ECON=rich: a fourth slot, which no real run has


# "rich" = acquisition raised, authored content untouched.
func rune_econ() -> String:
	if not sim_run:
		return "normal"
	return "rich" if OS.get_environment("DOD_SIM_RUNE_ECON") == "rich" else "normal"


# A blanket multiplier on authored rune magnitudes, acquisition untouched.
# 1.0 = off. Junk or non-positive values fall back to 1.0 rather than
# quietly zeroing every payload in the pool.
func rune_power() -> float:
	if not sim_run:
		return 1.0
	var raw := OS.get_environment("DOD_SIM_RUNE_POWER")
	if raw == "":
		return 1.0
	var m := raw.to_float()
	return m if m > 0.0 else 1.0


# Batch AN §9: THREE SLOTS, FLAT, FROM RUN START. The 2/3/4 growth ladder
# is gone — it was a structural half of rune dilution (a run that died in
# zone 2 never owned a third slot), and with the line the growth is one
# fewer moving part between the player and a build they can plan. Heroes
# still begin with NO runes; the slots start empty.
func rune_slots() -> int:
	if rune_econ() == "rich":
		return RICH_SLOTS
	return 3


# ══ BATCH GK — THE ENGINE SLOTS, AND CLASS SELECTION ═════════════════════════
#
# **DEDICATED SLOTS THAT DO NOT COMPETE WITH THE THREE ABOVE** (the engine rune
# charter, `CLAUDE.md`). A held engine rune lives in `member["engines"]` with its
# own `equipped` flag, so the ordinary pouch and every count of it is untouched.
# **The slot state rides the party dict** — saved wholesale, as `bm_equipped` and
# GH's `companions_standing` do — so it moves NO save version; `load_run` hands a
# member written before the engines moved his spec's rune.
#
# **BATCH IA §2 — THREE, RULED BY THE DESIGNER TWICE** (GK's two; found in play: *I
# was only able to equip two*). **The count is this constant and nothing else**: no
# save carries it — a save holds each rune's `equipped` flag, never a slot count — so
# a save written with two slotted opens here with three slots and the third empty, and
# raising it moved no save version. Every reader asks it by name (`hold_rune`, the
# refusal below, the hero's panel, the sheet's header, the gates' engine sets).
const ENGINE_SLOTS := 3


func held_engines(member: Dictionary) -> Array:
	return Runes.held_engines(member)


func engines_worn(member: Dictionary) -> int:
	var n := 0
	for r in member.get("engines", []):
		if bool((r as Dictionary).get("equipped", false)):
			n += 1
	return n


# THE DRAFT OF THREE AT CLASS SELECTION. Dealt ONCE and frozen on the member —
# FD §1's rule that what a screen shows again is frozen on the run and never
# rolled by the screen — so redrawing the screen for the next hero does not
# re-deal this one. **A class holding fewer than three engines is dealt what it
# has** (BO's fill-short rule). Every class holds six or more since GO, so every
# deal is three.
func deal_engines(member: Dictionary) -> Array:
	var dealt: Array = member.get("engine_offer", [])
	if not dealt.is_empty():
		return dealt
	var pool: Array = []
	for pid in Classes.class_engines(String(member["key"])):
		var id := Runes.engine_rune_id(String(pid))
		if id != "" and not Runes.is_retired(id):
			pool.append(id)
	pool.shuffle()
	dealt = pool.slice(0, 3)
	member["engine_offer"] = dealt
	return dealt


# THE ONE DOOR A HERO IS AWAKENED THROUGH — the class-selection screen and the
# run sim both come here. It slots the one engine taken, and sets the LINEAGE
# the unmerged layers still read (the opening kit, the stat block, the boss pool
# — the draft pools merged at GP and the runes at HC §1) to the spec that engine
# carried: "" for a spine, whose hero opens with his class kit.
func awaken(idx: int, rune_id: String) -> void:
	if idx < 0 or idx >= party.size() or not Runes.is_engine_rune(rune_id):
		return
	var member: Dictionary = party[idx]
	var rune := Runes.build(rune_id)
	rune["equipped"] = true
	member["engines"] = [rune]
	member["spec"] = Classes.engine_spec(String(rune["engine"]))
	# LS — the core taken here names the hero while he holds it (`Classes.member_title`).
	member["class_core"] = String(rune["engine"])
	member["tree"] = Talents.tree()
	member["awakened"] = true
	member.erase("engine_offer")
	sync_spec_hp(idx)
	equip_spec_talents(idx)


# THE ONE PLACE A TAKEN RUNE IS PUT DOWN — the elite cache, the bargain, the event
# verb, the drop, the Peddler's Buy and the sim all hand their rune here.
#
# **BATCH HR §1 — ROUTED BY SCOPE.** A CREST rune is worn in the crest when its
# caller asks and the crest is free, and otherwise goes into the bag (HO §1,
# unchanged). A CLASS rune and a CORE rune go to the hero whose class they are —
# `member` when he can wear it, else the first hero who can (`holder_index`) — and
# are worn there when the caller asks and a slot of their kind is free, or held
# unworn on him otherwise (`hold_on_hero`), which on a full holding queues the rune
# for that hero's panel. A rune no hero here can hold goes into the bag and is kept.
# Returns where it went: "worn", "held" (unworn on a hero), "bag" or "pending" — ""
# for nothing handed over. `member` may be `{}` (the drop: nobody rolled it).
#
# **BATCH HL §1 — AN ENGINE RUNE IS SLOTTED ONLY WHEN ITS CALLER ASKS, LIKE EVERY
# OTHER KIND.** GK slotted one whatever the caller asked, and a slotted engine
# brings its enabler: a core rune taken from an elite's cache put a CARD in the kit
# beside the rune, one pick handing over two things — the only mechanism the game
# has for the designer's *"two cards from one pick"* (`docs/reports/HL.md` §1). The
# player's cache and bargain answer no longer asks for an engine rune
# (`map_screen._take_rune_pick`), so a core rune taken there waits unworn on the hero,
# and its card reaches the kit only when he slots it. The sim still asks (its policy).
func hold_rune(member: Dictionary, rune: Dictionary) -> String:
	if rune.is_empty():
		return ""
	var asked := bool(rune.get("equipped", false))
	if Runes.is_party_rune(rune):
		if asked and party_runes.size() < PARTY_RUNE_SLOTS:
			rune["equipped"] = true
			party_runes.append(rune)
			return "worn"
		return bag_rune(rune)
	var holder: Dictionary = member if not member.is_empty() and Runes.wearable_by(rune, member) \
		else holder_of(rune)
	if holder.is_empty():
		return bag_rune(rune)
	if String(rune.get("engine", "")) == "":
		if asked and runes_worn(holder) < rune_slots():
			rune["equipped"] = true
			holder["runes"] = holder.get("runes", []) + [rune]
			return "worn"
	elif asked and engines_worn(holder) < ENGINE_SLOTS:
		rune["equipped"] = true
		holder["engines"] = holder.get("engines", []) + [rune]
		return "worn"
	return hold_on_hero(holder, rune)


# ══ BATCH HR §1 — WHOSE RUNE IT IS, AND WHERE IT IS HELD ═══════════════════════
#
# **THE HERO WHO HOLDS A CLASS OR CORE RUNE**: the first in party order who can wear
# it (`Runes.wearable_by` — his class's scope) and has room, else the first who can
# wear it at all, so a full holding queues against a named hero. -1 for a crest
# rune, and for a rune no hero in this party can wear — the bag keeps that one.
# One hero of each class is every real party, so this is "the hero of its class";
# a fixture seating two of one class is handed the first with room.
func holder_index(rune: Dictionary) -> int:
	if rune.is_empty() or Runes.is_party_rune(rune):
		return -1
	var first := -1
	for i in party.size():
		if Runes.wearable_by(rune, party[i]):
			if not holding_full(party[i]):
				return i
			if first < 0:
				first = i
	return first


func holder_of(rune: Dictionary) -> Dictionary:
	var i := holder_index(rune)
	return party[i] if i >= 0 else {}


# How many runes this hero holds and does not wear — both kinds, the count
# `HERO_HOLD_CAP` caps. A worn rune and a slotted core rune are not in it.
func held_count(member: Dictionary) -> int:
	var n := 0
	for key in ["runes", "engines"]:
		for r in member.get(key, []):
			if not bool((r as Dictionary).get("equipped", false)):
				n += 1
	return n


func holding_full(member: Dictionary) -> bool:
	return held_count(member) >= HERO_HOLD_CAP


# **HIS UNWORN RUNES AS ROWS** `{rune, key, at}` — `key` the list it lies in
# ("runes" or "engines"), `at` its index there: his ordinary runes first, in held
# order, then his core runes. The full-holding panel, the Drop on his own panel and
# the Peddler's Sell rows all index this one list.
func held_rows(member: Dictionary) -> Array:
	var out: Array = []
	for key in ["runes", "engines"]:
		var own: Array = member.get(key, [])
		for i in own.size():
			if not bool((own[i] as Dictionary).get("equipped", false)):
				out.append({"rune": own[i], "key": key, "at": i})
	return out


# **THE ONE DOOR A RUNE IS HELD UNWORN ON A HERO THROUGH.** With room it lands in
# the list of its kind, unworn; with none it waits on `pending_rune_drops` for the
# picks screen's no-room row (LK §2), shown beside his `HERO_HOLD_CAP` (HK's full-bag panel, made his).
# The waiting rune is still the party's, so `party_rune_names` holds it and nothing
# offers it twice. Returns "held" or "pending".
func hold_on_hero(member: Dictionary, rune: Dictionary) -> String:
	rune["equipped"] = false
	if holding_full(member):
		pending_rune_drops.append(rune)
		return "pending"
	_put_on_hero(member, rune)
	return "held"


func _put_on_hero(member: Dictionary, rune: Dictionary) -> void:
	rune["equipped"] = false
	var key := "engines" if String(rune.get("engine", "")) != "" else "runes"
	member[key] = member.get(key, []) + [rune]


# The holding a waiting rune is bound for: a hero's index, or -1 for the bag.
func pending_holder(rune: Dictionary) -> int:
	return holder_index(rune)


# The bag's runes that are not crest runes: a save's, whose class no hero in this
# party is (`_hand_out_the_bag` keeps them rather than destroying them). Dropped or
# sold from the bag like any rune; worn by nobody.
func bag_strays() -> Array:
	return rune_bag.filter(func(r): return not Runes.is_party_rune(r))


# How many ordinary runes this hero wears — the count `rune_slots()` caps.
func runes_worn(member: Dictionary) -> int:
	var n := 0
	for r in member.get("runes", []):
		if bool((r as Dictionary).get("equipped", false)):
			n += 1
	return n


# ══ BATCH HK §2 — THE BAG'S DOORS (the crest's since HR §1) ════════════════════
#
# **THE ONE DOOR A RUNE ENTERS THE BAG THROUGH** — a crest rune, or a rune no hero
# here can hold (`hold_rune`). With room it lands unworn; with none it waits on
# `pending_rune_drops` for the picks screen's no-room row — shown the drop beside the bag, the
# player drops one of them to take it or lets it go (ruled: never lost silently,
# never auto-sold). The waiting rune is still the party's until it is let go, so it
# is in `party_rune_names` and nothing offers it twice.
func bag_rune(rune: Dictionary) -> String:
	if rune.is_empty():
		return ""
	rune["equipped"] = false
	if bag_full():
		pending_rune_drops.append(rune)
		return "pending"
	rune_bag.append(rune)
	return "bag"


func bag_full() -> bool:
	return rune_bag.size() >= BAG_CAP


# EVERY RUNE THE PARTY HOLDS, BY NAME: the bag, the party slot, a rune waiting on
# a full holding's no-room row, and every hero's runes and engine runes, worn or held.
# **The one list every roll excludes** (`generate_rune`, `grant_rune`, the drop,
# the cache's re-ask), so the Peddler never sells, a cache never offers and a drop
# never hands over a rune the party already has — FD §1's "one of each", read
# across the party.
func party_rune_names() -> Array:
	var every: Array = rune_bag + party_runes + pending_rune_drops
	for m in party:
		every = every + (m as Dictionary).get("runes", []) + (m as Dictionary).get("engines", [])
	var out: Array = []
	for r in every:
		var nm := String((r as Dictionary).get("name", ""))
		if nm != "" and not out.has(nm):
			out.append(nm)
	return out


# ── THE ROWS A HERO'S RUNE PANEL LISTS, AND THE ONE DOOR EACH BUTTON ASKS ─────
#
# A row is `{rune, worn, src, at}`: his own list (`runes`, or `engines`) at index
# `at`, in its own order — what he wears and what he holds unworn, side by side.
# **BATCH HR §1 — THE BAG'S ROWS ARE GONE FROM A HERO'S PANEL**: the bag holds crest
# runes, which no hero wears, and a stray no hero here can wear. `src` is "hero" on
# every row; the field stays because the crest's rows (`party_rune_rows`) carry
# "party" and "bag" in it, and the swap chooser reads both shapes.
func rune_rows(member: Dictionary) -> Array:
	return _rows_for(member, "runes")


func engine_rows(member: Dictionary) -> Array:
	return _rows_for(member, "engines")


func _rows_for(member: Dictionary, list_key: String) -> Array:
	var out: Array = []
	var own: Array = member.get(list_key, [])
	for i in own.size():
		out.append({"rune": own[i], "src": "hero", "at": i,
			"worn": bool((own[i] as Dictionary).get("equipped", false))})
	return out


# The party slot's rows: the party runes the party wears, then the bag's.
func party_rune_rows() -> Array:
	var out: Array = []
	for i in party_runes.size():
		out.append({"rune": party_runes[i], "src": "party", "at": i, "worn": true})
	for i in rune_bag.size():
		if Runes.is_party_rune(rune_bag[i]):
			out.append({"rune": rune_bag[i], "src": "bag", "at": i, "worn": false})
	return out


# The refusal sentences the holdings add, each hand-broken at 44 for the tooltip
# that shows it (GX's reason: a tooltip does not wrap).
const BAG_FULL_NOTE := "The bag is full. Drop or sell a rune to\nmake room, or swap this one for one\nin the bag."
const RUNE_SLOTS_FULL_NOTE := "Every rune slot is filled. Unequip one,\nor swap it for this one."
const PARTY_SLOT_FULL_NOTE := "The crest is filled. Unequip its rune,\nor swap it for this one."


# BATCH HR §1 — a hero's holding is full: why an unequip is refused on his panel.
func held_full_note() -> String:
	return "He holds %d unworn runes, the most he can.\nDrop or sell one to make room, or swap\nthis one for one he holds." % HERO_HOLD_CAP


# ORDINARY RUNES — equip one he holds, and unequip one he wears back into his
# holding (HR §1; the bag until then).
func toggle_rune(member: Dictionary, i: int) -> bool:
	var rows := rune_rows(member)
	if i < 0 or i >= rows.size() or rune_toggle_refusal(member, i) != "":
		return false
	return _toggle_row(member, "runes", rows[i])


func rune_toggle_refusal(member: Dictionary, i: int) -> String:
	var rows := rune_rows(member)
	if i < 0 or i >= rows.size():
		return ""
	if bool(rows[i]["worn"]):
		return held_full_note() if holding_full(member) else ""
	return RUNE_SLOTS_FULL_NOTE if runes_worn(member) >= rune_slots() else ""


# BATCH HR §1 — BOTH HALVES OF A TOGGLE HAPPEN WHERE THE RUNE LIES: a worn rune is
# taken off and stays on his list unworn, and a held rune is put on where it lies.
# (HK's bag took the unequipped rune off his list and gave it back on equip.)
func _toggle_row(_member: Dictionary, _list_key: String, row: Dictionary) -> bool:
	var r: Dictionary = row["rune"]
	r["equipped"] = not bool(row["worn"])
	return true


# THE SWAP, FOR A HERO WHOSE SLOTS ARE FULL — and the only way to change what he
# wears while his holding is full too, because a swap moves one rune each way and
# the count he holds unworn does not change. `bag_i` and `worn_i` index the same
# rows the panel draws (`bag_i` a rune he holds unworn — the name is HK's, from the
# day it was the bag's): the held rune goes on in the worn one's place, and the
# worn one takes the held rune's place on his list, unworn.
func swap_rune(member: Dictionary, bag_i: int, worn_i: int) -> bool:
	return _swap_rows(member, "runes", rune_rows(member), bag_i, worn_i)


func swap_engine(member: Dictionary, bag_i: int, worn_i: int) -> bool:
	var rows := engine_rows(member)
	if swap_engine_refusal(member, bag_i, worn_i) != "":
		return false
	return _swap_rows(member, "engines", rows, bag_i, worn_i)


func _swap_rows(member: Dictionary, list_key: String, rows: Array, bag_i: int,
		worn_i: int) -> bool:
	if bag_i < 0 or bag_i >= rows.size() or worn_i < 0 or worn_i >= rows.size():
		return false
	var incoming: Dictionary = rows[bag_i]
	var outgoing: Dictionary = rows[worn_i]
	if bool(incoming["worn"]) or not bool(outgoing["worn"]):
		return false
	var in_rune: Dictionary = incoming["rune"]
	var out_rune: Dictionary = outgoing["rune"]
	in_rune["equipped"] = true
	out_rune["equipped"] = false
	var own: Array = member[list_key]
	own[int(outgoing["at"])] = in_rune
	own[int(incoming["at"])] = out_rune
	return true


# An engine swap still owes HB §4's refusal: taking the pet's dismisser out puts
# Summon Companion back in the kit, which counts. "" when the swap may go ahead.
func swap_engine_refusal(member: Dictionary, bag_i: int, worn_i: int) -> String:
	var rows := engine_rows(member)
	if bag_i < 0 or bag_i >= rows.size() or worn_i < 0 or worn_i >= rows.size():
		return ""
	var out_pid := String((rows[worn_i]["rune"] as Dictionary).get("engine", ""))
	var in_pid := String((rows[bag_i]["rune"] as Dictionary).get("engine", ""))
	var after: Array = held_engines(member).filter(func(p): return String(p) != out_pid)
	after.append(in_pid)
	return _pet_return_refusal(member, after)


# DROP AND SWAP, INCLUDING TO NOTHING. Unslotting an engine takes the engine and
# its enablers out of the next fight and keeps the rune; slotting one is refused
# only when every core slot is full. **Zero engines is a legal state.**
#
# **BATCH HB §4 — AND UNSLOTTING THE ONE ENGINE THAT DISMISSES THE PET IS REFUSED
# WHILE THE KIT HAS NO ROOM TO TAKE IT BACK.** The Sharpshooter's freed slot is
# his for a drafted card; unslot Lethal Aim and Summon Companion returns to his
# kit, which counts, so a hero who filled the freed slot would open the next
# fight over the cap — a cap one route can walk past is not a cap (EG). **The
# answer is the player's, and it is one press**: bench a card, then unslot.
# `engine_toggle_refusal` says why in one sentence and the pouch shows it on the
# disabled button, so the refusal is never a silent no-op (GK's rule).
#
# **"KEEPS THE RUNE" MEANS ON THE HERO AGAIN SINCE HR §1** (HK put it in the bag): an
# unslotted engine rune stays on his `engines`, unworn, one of his held runes, and
# `i` indexes `engine_rows`. Unslotting into a full holding is refused as any
# unequip is, and a swap is the way through.
func toggle_engine(member: Dictionary, i: int) -> bool:
	var rows := engine_rows(member)
	if i < 0 or i >= rows.size():
		return false
	if engine_toggle_refusal(member, i) != "":
		return false
	return _toggle_row(member, "engines", rows[i])


# Why the pouch's engine toggle `i` is refused right now, or "" when it is not.
# THE ONE ANSWER: `toggle_engine` refuses on it and the pouch disables the button
# with it. Three causes: every core slot is full (slotting one more, GK), unslotting the
# pet's dismisser into a kit with no free slot for the pet (HB §4), and unslotting
# into a full holding (HK §2's full bag, the hero's own since HR §1).
func engine_toggle_refusal(member: Dictionary, i: int) -> String:
	var rows := engine_rows(member)
	if i < 0 or i >= rows.size():
		return ""
	var r: Dictionary = rows[i]["rune"]
	if not bool(rows[i]["worn"]):
		return "Every core slot is filled." if engines_worn(member) >= ENGINE_SLOTS else ""
	var after: Array = held_engines(member).filter(
		func(p): return String(p) != String(r.get("engine", "")))
	var pet := _pet_return_refusal(member, after)
	if pet != "":
		return pet
	return held_full_note() if holding_full(member) else ""


# HB §4's refusal, asked of the engines a change would leave slotted: "" unless the
# change takes the pet's dismisser out and every slot is full for the pet to return.
func _pet_return_refusal(member: Dictionary, after: Array) -> String:
	if not Classes.dismisses_pet(held_engines(member)) or Classes.dismisses_pet(after):
		return ""
	var key := String(member.get("key", ""))
	var spec := String(member.get("spec", ""))
	var used_after: int = Classes.lineage_slots(spec) + Classes.kit_slots(key, spec, after, TradeIn.given(member)) \
		+ equipped_ability_names(member).size()
	if used_after <= ability_slot_cap():
		return ""
	return "Unequipping it returns %s to the kit,\nand every slot is full. Bench a card\nfirst." % Classes.PET_CARD


# ── THE PARTY SLOT (HK §4) — the same three doors, on `party_runes` ──────────
func toggle_party_rune(i: int) -> bool:
	var rows := party_rune_rows()
	if i < 0 or i >= rows.size() or party_toggle_refusal(i) != "":
		return false
	var row: Dictionary = rows[i]
	var r: Dictionary = row["rune"]
	if bool(row["worn"]):
		party_runes.remove_at(int(row["at"]))
		r["equipped"] = false
		rune_bag.append(r)
		return true
	rune_bag.remove_at(int(row["at"]))
	r["equipped"] = true
	party_runes.append(r)
	return true


func party_toggle_refusal(i: int) -> String:
	var rows := party_rune_rows()
	if i < 0 or i >= rows.size():
		return ""
	if bool(rows[i]["worn"]):
		return BAG_FULL_NOTE if bag_full() else ""
	return PARTY_SLOT_FULL_NOTE if party_runes.size() >= PARTY_RUNE_SLOTS else ""


func swap_party_rune(bag_i: int, worn_i: int) -> bool:
	var rows := party_rune_rows()
	if bag_i < 0 or bag_i >= rows.size() or worn_i < 0 or worn_i >= rows.size():
		return false
	if String(rows[bag_i]["src"]) != "bag" or not bool(rows[worn_i]["worn"]):
		return false
	var in_rune: Dictionary = rows[bag_i]["rune"]
	var out_rune: Dictionary = rows[worn_i]["rune"]
	in_rune["equipped"] = true
	out_rune["equipped"] = false
	party_runes[int(rows[worn_i]["at"])] = in_rune
	rune_bag[int(rows[bag_i]["at"])] = out_rune
	return true


# ── LETTING A RUNE GO, AND THE FULL-HOLDING PANEL'S ANSWERS ───────────────────
#
# **A DROP FROM THE BAG IS GONE FOR GOOD** — the map's Drop, two presses, the
# pouch's Discard shape. Returns the rune let go, or {} for a bad index.
func drop_bag_rune(i: int) -> Dictionary:
	if i < 0 or i >= rune_bag.size():
		return {}
	var r: Dictionary = rune_bag[i]
	rune_bag.remove_at(i)
	return r


# BATCH HR §1 — AND FROM A HERO'S HOLDING, the same two presses on his own panel:
# `i` indexes `held_rows(member)`. A worn rune is never dropped from here — it is
# unequipped first, which the full-holding refusal already guards.
func drop_held_rune(member: Dictionary, i: int) -> Dictionary:
	var rows := held_rows(member)
	if i < 0 or i >= rows.size():
		return {}
	var row: Dictionary = rows[i]
	(member[String(row["key"])] as Array).remove_at(int(row["at"]))
	return row["rune"]


# Take the rune waiting at the head of the queue, dropping rune `drop_i` of the
# holding it is bound for to make room: the waiting rune takes its place. The
# holding is the bag for a crest rune (`drop_i` indexes `rune_bag`) and its hero's
# for a class or core rune (`drop_i` indexes his `held_rows`) — HR §1; the bag's
# alone until then. Refused with nothing waiting or a bad index.
func take_pending_drop(drop_i: int) -> bool:
	if pending_rune_drops.is_empty():
		return false
	var incoming: Dictionary = pending_rune_drops[0]
	var hi := pending_holder(incoming)
	if hi < 0:
		if drop_i < 0 or drop_i >= rune_bag.size():
			return false
		pending_rune_drops.pop_front()
		incoming["equipped"] = false
		rune_bag[drop_i] = incoming
		return true
	var member: Dictionary = party[hi]
	if drop_i < 0 or drop_i >= held_rows(member).size():
		return false
	pending_rune_drops.pop_front()
	drop_held_rune(member, drop_i)
	_put_on_hero(member, incoming)
	return true


# Let the rune waiting at the head of the queue go. Always allowed (ruled): the
# drop itself may be declined.
func decline_pending_drop() -> Dictionary:
	if pending_rune_drops.is_empty():
		return {}
	return pending_rune_drops.pop_front()


# A rune waiting on a no-room row that its holding now has room for — a sale or a drop
# on the way here made it — goes straight in: an offer to give something up when
# nothing has to be given up is a question with one answer (CT §3's rule for the
# pouch, at the map's `_settle_road` since LK §2). **Each waiting rune asks its own holding** (HR
# §1): a crest rune the bag, a class rune its hero, so room for one does not move
# another, and the ones left wait in the order they came. Returns how many went in.
func settle_pending_drops() -> int:
	var n := 0
	var keep: Array = []
	for r in pending_rune_drops:
		var rd: Dictionary = r
		var hi := pending_holder(rd)
		if hi < 0 and not bag_full():
			rd["equipped"] = false
			rune_bag.append(rd)
			n += 1
		elif hi >= 0 and not holding_full(party[hi]):
			_put_on_hero(party[hi], rd)
			n += 1
		else:
			keep.append(rd)
	pending_rune_drops = keep
	return n


# ── BATCH HK §3 — THE PEDDLER BUYS AND SELLS ──────────────────────────────────
#
# **A RUNE COSTS 150g AND SELLS BACK FOR A THIRD** (ruled): `Runes.price_of` is the
# price, read live off the data, and the relic discount moves it here exactly as it
# moves an item's — so the discount cuts the sale as well as the purchase and the
# two can never be arbitraged (CT §2's reason for reading one `_price`).
func rune_price(rune: Dictionary) -> int:
	return maxi(int(round(Runes.price_of(rune) * (1.0 - relic_add("shop_discount")))), 1)


func rune_sell_value(rune: Dictionary) -> int:
	return maxi(int(round(rune_price(rune) * RUNE_SELL_FRACTION)), 1)


# THE PEDDLER'S BUY: to the holding the rune is for, never worn — equipping is a
# separate act. **HR §1 — ROUTED AS EVERY RUNE IS** (`hold_rune`, asked for no
# slot): a crest rune into the bag, a class rune onto the hero it was rolled for
# (`member`, the counter's row) or the hero of its class. **Refused while that
# holding is full** (`buy_refusal`): a purchase is something the player starts, so
# the honest answer is "not until there is room", and the Peddler's own Sell rows
# are how he makes it (the pouch's NO SLOT at the same counter, CT §3). Refused
# unaffordable too; either way no gold moves.
func buy_rune(rune: Dictionary, member: Dictionary = {}) -> bool:
	if rune.is_empty() or buy_refusal(rune, member) != "":
		return false
	var price := rune_price(rune)
	if gold < price:
		return false
	gold -= price
	tally_add("gold_spent", price)
	rune["equipped"] = false
	hold_rune(member, rune)
	return true


# Why the counter will not sell `rune` right now for want of room, or "" — the
# holding it would land in is full. One sentence, so the Buy's tooltip and the
# row's own line say the same thing.
func buy_refusal(rune: Dictionary, member: Dictionary = {}) -> String:
	if rune.is_empty():
		return ""
	var holder: Dictionary = {}
	if not Runes.is_party_rune(rune):
		holder = member if not member.is_empty() and Runes.wearable_by(rune, member) \
			else holder_of(rune)
	if holder.is_empty():
		return "The bag is full at %d. Sell a rune from it\n(on the left) to make room." % BAG_CAP \
			if bag_full() else ""
	if holding_full(holder):
		return "%s holds %d unworn runes, the most he\ncan. Sell one (on the left) to make room." % [
			nameplate(holder), HERO_HOLD_CAP]
	return ""


# THE PEDDLER'S SALE: a rune in the bag, for a third of what he would charge for it.
# Worn runes are not sold from the counter; unequipping keeps one held.
func sell_bag_rune(i: int) -> int:
	if i < 0 or i >= rune_bag.size():
		return 0
	var value := rune_sell_value(rune_bag[i])
	rune_bag.remove_at(i)
	gold += value
	tally_add("gold_earned", value)
	return value


# BATCH HR §1 — AND A RUNE A HERO HOLDS UNWORN: `i` indexes `held_rows(member)`.
func sell_held_rune(member: Dictionary, i: int) -> int:
	var rows := held_rows(member)
	if i < 0 or i >= rows.size():
		return 0
	var value := rune_sell_value(rows[i]["rune"])
	drop_held_rune(member, i)
	gold += value
	tally_add("gold_earned", value)
	return value


# The opening kit this hero holds, by display name — `Classes.opening_kit`'s.
func opening_kit_names(member: Dictionary) -> Array:
	var out: Array = []
	for ab in Classes.opening_kit(String(member["key"]),
			String(member.get("spec", "")), held_engines(member), TradeIn.given(member)):
		out.append(ab.display_name)
	return out


# What `Profile`'s chronicle books a hero under: his lineage, or his class when
# he has none (a spine taken at class selection).
func chronicle_keys() -> Array:
	var out: Array = []
	for m in party:
		var sp := String(m.get("spec", ""))
		out.append(sp if sp != "" else String(m.get("key", "")))
	return out

# Runes mode (sim matrix flag, Batch X): full = the authored pool
# (default), stats = the generated stat family only (approximately the
# pre-Batch-X behaviour), off = no runes generated, offered, or dropped.
# (BATCH ES §1: that family used to be called the "Common family" after the
# rarity tier it sat on. There are no tiers; the family is unchanged.)
#
# **BATCH IV §2 — A SIM'S ARM, AND ONLY A SIM'S (DV32; FOUND AT GB).** It read the environment with no `sim_run`
# gate, so *stats* or *off* left exported in a player's shell changed a real run and nothing said so, where `rich`
# and `power` beside it were gated. It is gated as they are now, on the flag a real run never sets; `check_iv` §2
# holds every environment read in the game's scripts, one row each.
func runes_mode() -> String:
	if not sim_run:
		return "full"
	var m := OS.get_environment("DOD_SIM_RUNES")
	return m if m in ["off", "stats"] else "full"


# Takes the MEMBER dict (Batch X) so eligibility can read the spec, the
# trophies, and the owned pouch. The pool lives in data/runes.json (Runes).
#
# ══ BATCH FM §1 — `{}` IS NO LONGER ONLY "RUNES ARE OFF" ════════════════════
#
# It used to read *"returns {} when runes are off — every call site skips
# empties"*, and both halves have changed. **`Runes.generate` returns `{}` on an
# EXHAUSTED POOL now**, which a real run reaches: the authored pool is finite,
# so a hero who has seen his class's set (spec's, until HC §1) draws nothing. Skipping an
# empty is what made the failure invisible, so the four offer sites ANNOUNCE it
# instead (FM §2) — an empty panel that says nothing reads as a bug, and the
# designer will hit this inside a run.
#
# **AND THIS IS THE ONE PLACE THE GENERATED STAT FAMILY IS STILL REACHABLE**,
# reported rather than left to be found: the `"stats"` branch below hands back a
# `Runes.template_rune` directly. It is behind `DOD_SIM_RUNES`, an environment
# variable no player sets, and the flag's whole documented purpose is to run the sim on
# exactly that family. **Closing it would delete a measurement arm rather than
# an offer**, so it stands and is named here.
# exclude_names: names this draw may not return even though the hero does
# not own them — the candidates already in the triple being rolled. Empty
# for every ordinary single-rune caller (shop, `grant_rune`), so their
# behaviour is untouched.
#
# **BATCH HK §2 — AND NEVER A RUNE THE PARTY ALREADY HOLDS.** Every draw excludes
# `party_rune_names()` — the bag, the party slot, a rune waiting on a full holding's
# panel and every hero's runes, worn or held (HR §1) — on the same channel
# `exclude_names` already was, because it is the same question: a rune in the bag or
# held by another hero is exactly as unavailable as one already worn. With the bag
# empty and nothing held elsewhere the list is the hero's own runes, which the draw
# already excluded, so a pre-HK roll reads as it did.
func generate_rune(member: Dictionary, exclude_names: Array = []) -> Dictionary:
	var excl: Array = exclude_names.duplicate()
	for nm in party_rune_names():
		if not excl.has(nm):
			excl.append(nm)
	match runes_mode():
		"off":
			return {}
		"stats":
			return Runes.template_rune(String(member["key"]), "", excl)
	return _apply_rune_power(Runes.generate(member, zone_idx + 1, excl, party_builds()))


# ══ BATCH HL §1 — THE PEDDLER NEVER SELLS A CORE RUNE (ruled) ═══════════════
#
# **A CORE RUNE IS DEALT AT CLASS SELECTION AND FOUND IN PLAY; THE SHOP DOES NOT
# SELL ONE.** The designer met one on the counter. HK rebuilt his stock and did not
# close it: his roll is `generate_rune` → `Runes.generate` → `eligible_ids`, which
# admits every class engine rune the hero does not hold, because GK's charter mixes
# the second engine into the ORDINARY pool — and that half stands: a cache, the
# bargain and the drop still carry them. **So the exclusion is the counter's own,
# and it rides `exclude_names`**, the channel the counter already used for a rune on
# offer to another hero: every engine rune's name, so nothing else about the roll
# moves. The event verb prefers an ordinary rune (`grant_rune`); its fallback can
# draw a core rune once his ordinary pool is spent, and holds it unworn (IA §2).
func peddler_rune(member: Dictionary, exclude_names: Array = []) -> Dictionary:
	var excl: Array = exclude_names.duplicate()
	for id in Runes.ids():
		if Runes.is_engine_rune(String(id)):
			var nm := Runes.display_name(Runes.config(String(id)))
			if not excl.has(nm):
				excl.append(nm)
	return generate_rune(member, excl)


# True when the Peddler has nothing for this hero only because what is left for
# his class is core runes: the ordinary roll is not empty, and every rune in it is
# an engine rune. The counter's sentence names that cause (`shop_screen`).
func peddler_withholds_only_core(member: Dictionary) -> bool:
	if runes_mode() != "full":
		return false
	var left: Array = Runes.eligible_ids(member, Runes.owned_names(member, party_rune_names()), party_builds())
	if left.is_empty():
		return false
	for id in left:
		if not Runes.is_engine_rune(String(id)):
			return false
	return true


# The single choke point for the power arm: generate_rune and grant_rune are the only paths
# that turn an authored entry into a rune instance a hero can wear, so
# scaling here covers the Peddler, the elite cache and the rich arm's
# grants at once. Generated stat sticks (tpl_*) are NOT authored content
# and are deliberately left alone — the hypothesis under test is about the
# authored pool, and moving the filler family too would blur the arms.
func _apply_rune_power(rune: Dictionary) -> Dictionary:
	var mult := rune_power()
	if rune.is_empty() or is_equal_approx(mult, 1.0) \
			or String(rune.get("id", "")).begins_with("tpl_"):
		return rune
	rune["payload"] = Runes.scale_payload(rune["payload"], mult)
	return rune


# DOD_SIM_RUNE_ECON=rich: the crudest probe that answers "what happens when
# the runes actually arrive" — an eligible authored rune handed over rather
# than shopped for. **THE EVENT VERB `rune_grant` CALLS IT TOO**, so it is a
# player's door as well as a sim arm. Prefers an ORDINARY rune — one written
# for the hero, never one of his class's engine runes, which ride the same roll
# — because those are the entries the dilution question is actually about;
# falls back to the ordinary roll, engine runes and all, when they are spent.
# Honours DOD_SIM_RUNES (nothing under off, stat sticks under stats) so the arms
# still compose with the Batch X matrix flag.
#
# **BATCH HC §1 — IT PREFERRED `spec:<his lineage>` AND THERE IS NO SUCH SCOPE
# NOW.** Read as it stood, it would have matched nothing for every hero and
# fallen through to the plain roll every time, handing an event's rune to an
# engine as often as the roll draws one — the preference gone in silence. The
# spec runes were the ordinary runes a lineage could be offered, and an
# ordinary rune is what `eligible_ids` hands this hero that is not an engine
# rune, so that is the preference it keeps.
func grant_rune(member: Dictionary) -> Dictionary:
	if runes_mode() != "full":
		return generate_rune(member)
	# BATCH HK §2 — what the party holds, not only his pouch (`party_rune_names`).
	var owned: Array = Runes.owned_names(member, party_rune_names())
	var ordinary_ids: Array = []
	for id in Runes.eligible_ids(member, owned, party_builds()):
		if not Runes.is_engine_rune(String(id)):
			ordinary_ids.append(id)
	if ordinary_ids.is_empty():
		return generate_rune(member)
	return _apply_rune_power(Runes.build(String(ordinary_ids.pick_random())))


# Elite pick-of-3 (Batch X): the three candidates are rolled AT DROP TIME
# and stored on the member — they never reroll on a screen open, and they
# ride the party dict into the save. Empty when runes are off.
#
# BATCH AN deleted the `guarantee_spec` parameter along with Batch AF's
# starting rune: it had exactly one caller (the opening pick) and nothing
# else ever passed true, so with the opening pick gone the flag was a
# parameter no reachable path could set. `_generate_spec_rune`,
# `start_rune_enabled`, `spec_opening_enabled` and `grant_start_runes` went
# with it — heroes now begin with no runes and three empty slots.
#
# **BATCH HW §1c — A HERO'S OWN PICK OF THREE IS HIS CLASS'S DRAFT, AND A CREST
# RUNE IS NOT IN IT (ruled: a scoping error, not HO's routing).** This is the one
# roll a hero answers on his own card — the elite's rune cache and the bargain's
# rune reward — and the playtest met a crest rune in it. The crest's runes still
# reach the party through every other roll (the drop, the Peddler, the event
# verb: HO §1). They are left out BY NAME (`crest_rune_names`), the channel
# `peddler_rune` uses for the core runes, so nothing else about the draw moves.
func roll_rune_candidates(member: Dictionary) -> Array:
	var out: Array = []
	var crest := crest_rune_names()
	while out.size() < 3:
		# Draw WITHOUT REPLACEMENT: everything already in the triple is
		# excluded from the pool this draw picks out of, so a duplicate is
		# not merely unlikely, it is unreachable. (This used to roll and
		# retry four times on a collision and then append the fourth
		# result unchecked — which on a small per-rarity pool emitted the
		# same rune twice roughly one triple in a hundred.)
		var taken: Array = crest.duplicate()
		for c in out:
			taken.append(String(c["name"]))
		var rune := generate_rune(member, taken)
		# ── BATCH FM §2 — A SHORT TRIPLE, NOT A DISCARDED ONE ────────────────
		#
		# **THIS WAS `return []` AND THAT LINE WOULD HAVE SHIPPED A REWARD THAT
		# SILENTLY PAYS NOTHING.** It was correct while the generated family
		# floored every draw — the loop could not fail to reach three, so the
		# early return was unreachable. FM §1 makes it the ordinary case, and it
		# fires on a pool that is NOT empty: measured at FM §2, a Pyromancer
		# reaches three of his five at spawn, so **one rune bought from the
		# first Peddler leaves two — and `return []` threw both away**, printed
		# no spoils line, incremented no owed pick, and read exactly like an
		# elite that never carried a cache.
		#
		# A `break` offers what there is. The fully-empty case is unchanged and
		# still returns `[]` on the first draw — including under
		# `DOD_SIM_RUNES=off`, where nothing is ever queued.
		if rune.is_empty():
			break
		out.append(rune)
	return out


# BATCH HW §1c — every crest rune's name: what a hero's own pick of three leaves out,
# at its roll (`roll_rune_candidates`), at its answer (`rune_choice`) and where the
# bargain asks who it can pay. Read off the scope, so a crest rune authored later is
# left out by doing nothing.
# feat/event-ossuary — THE SLEEPER's HALL's OUT-OF-CLASS RUNE: the ids of every rune written for a class no hero in the
# party belongs to (design: "drawn from the classes not in the party"). Ordinary runes only, as the event grant prefers: not
# retired, not refused, no core rune (it would bring its class's card) and none that needs a card of its class's kit. Empty
# while every class is among the heroes, which the draft makes every party today (`docs/reports` for this branch).
func absent_class_rune_ids() -> Array:
	var present: Array = []
	for m in party:
		present.append(String(m.get("key", "")))
	var out: Array = []
	for id in Runes.ids():
		var e: Dictionary = Runes.config(String(id))
		var scope := String(e.get("scope", ""))
		if not scope.begins_with("class:") or present.has(scope.trim_prefix("class:")):
			continue
		if String(e.get("retired", "")) != "" or Runes.is_refused(e) or Runes.is_engine_rune(String(id)) \
				or String(e.get("requires_ability", "")) != "":
			continue
		if party_rune_names().has(Runes.display_name(e)):
			continue
		out.append(String(id))
	return out


func crest_rune_names() -> Array:
	var out: Array = []
	for id in Runes.ids():
		var cfg: Dictionary = Runes.config(String(id))
		if Runes.is_party_scope(String(cfg.get("scope", ""))):
			var nm := Runes.display_name(cfg)
			if not out.has(nm):
				out.append(nm)
	return out


# ══ BATCH HK §1 — A RUNE DROPS AFTER EVERY NORMAL FIGHT, AND NOBODY CHOOSES IT ══
#
# **ONE RUNE AFTER EVERY NORMAL FIGHT, RANDOM, INTO THE BAG** (ruled). A NORMAL
# fight is the `fight` node — `battle._check_end`'s victory branch asks this once
# for it and for nothing else: an elite already pays a rune cache, a draft, an item
# and gold, a mini-boss an upgrade pick and a zone boss a relic, a pick and a slot,
# and the ruling names normal fights, so none of the three drops one
# (`docs/reports/HK.md` §1).
#
# **ITS CLASS IS ONE OF THE PARTY'S** (ruled: only classes present). The draw is
# the union of what every hero in the party could be offered — `eligible_ids` for
# each, so GV's engine gate, a rune's required card and HB's pet gate all hold at
# this door as at every roll — less everything the party already holds, deduped
# by id, and ONE is picked from it flat. **Flat over runes, not over classes**: a
# party rune is one entry in the same pool as every other (ruled: the same
# source), where a class-first draw would hand the one party rune a fifth of every
# drop. A party of one hero of each class meets the ruling's "every drop is useful
# to someone" by construction, and a party of two of one class would share that
# class's runes once, which is the rule holding if parties vary.
#
# Returns the rune, or {} when runes are off or nothing is left to drop.
func roll_fight_drop() -> Dictionary:
	var held := party_rune_names()
	# Runes off drops nothing; the `stats` arm drops a stat stick through
	# `generate_rune`, the ONE reach into the generated family (FM §1, which
	# `check_fm` §1a counts), for a hero picked at random.
	match runes_mode():
		"off":
			return {}
		"stats":
			if party.is_empty():
				return {}
			return generate_rune(party.pick_random())
	var pool: Array = []
	for m in party:
		for id in Runes.eligible_ids(m, Runes.owned_names(m, held), party_builds()):
			if not pool.has(id):
				pool.append(id)
	if pool.is_empty():
		return {}
	return _apply_rune_power(Runes.build(String(pool.pick_random())))


# The drop, rolled and put down: `{rune, where, hero}`. **HR §1 — ROUTED BY SCOPE**
# (`hold_rune`, asked for no slot): `where` is "held" (unworn on the hero of its
# class, `hero` his index), "bag" (a crest rune, `hero` -1) or "pending" (that
# holding is full: the map shows it beside it); {} when nothing dropped. The map's
# toast reads the same record (`last_drop`, §2).
func drop_after_fight() -> Dictionary:
	var rune := roll_fight_drop()
	if rune.is_empty():
		return {}
	rune["equipped"] = false
	var hi := holder_index(rune)
	var drop := {"rune": rune, "where": hold_rune({}, rune), "hero": hi}
	last_drop = drop
	return drop


# The hero a rune is for, as the victory card and the picks screen's no-room row name him:
# "the Warrior", or "the crest" for a crest rune. Read off the rune's class, so a
# rune in the bag names its class whoever it was rolled against.
func rune_for_label(rune: Dictionary) -> String:
	if Runes.is_party_rune(rune):
		return "the crest"
	var ck := Runes.rune_class(rune)
	return "the %s" % ck.capitalize() if ck != "" else "any hero"


# BATCH HR §2 — THE NAME ON A HERO'S NAMEPLATE, which the drop's toast names so the
# player looks at the card the marker is on: "Class · Core" since the lineage ruling
# (`Classes.member_title`), the class alone with no core.
func nameplate(member: Dictionary) -> String:
	return Classes.member_title(member)


# ══ BATCH LP §3–§4 — WHO HERE BUILDS A SHARED MECHANIC, AND WHO FEEDS ON IT ══════════════════════════════════════════════
#
# **WHAT THE NEXT FIGHT SEATS, NEVER WHAT HE OWNS** (`_fight_card_names`: the opening kit and the earned cards that do not sit
# out; `check_es` §4 holds the opening-kit half): a benched builder builds nothing, and a lineage's opening cards leave with its engine; and
# the core runes he has EQUIPPED (`held_engines`), for Volley's Bleed. THE ONE ANSWER for the party, which the rune gate's every door (`Runes.MECHANIC_READ`) and the picks screen's
# note read; `battle._mech_builds` derives the fight's own off the units, and `check_lp` §4 holds the two
# equal on a bare group and on one carrying a builder card.
func party_builds() -> Array:
	var names: Array = []
	var engines: Array = []
	for m in party:
		names.append_array(_fight_card_names(m))
		engines.append_array(held_engines(m))
	return Classes.builds_of(names, engines)


# The cards the next fight seats for this hero: his opening kit and his earned cards that do not sit out — the bar the spawn
# builds (`check_es` §4 holds the two halves to it).
func _fight_card_names(member: Dictionary) -> Array:
	var out: Array = opening_kit_names(member)
	for n in seated_ability_names(member):
		if not out.has(n):
			out.append(n)
	return out


# ══ BATCH FD §1 — THE CACHE'S OFFER IS RE-ASKED AT PICK TIME, NOT ONLY ROLLED
#    AT DROP TIME ═══════════════════════════════════════════════════════════
#
# **`eligible_ids` IS THE ONE DOOR AND EVERY SITE THAT *ROLLS* AN OFFER GOES
# THROUGH IT — THE HOLE WAS THAT THE CACHE DOES NOT ROLL AT THE OFFER.**
# `roll_rune_candidates` runs at DROP time and stores its triple on the member,
# where it rides the save until the player answers it. Before FD, the screen
# that showed it and the pick that answered it both read that stored array straight,
# so between the drop and the pick NOTHING re-asked the pool anything — and two facts can
# move in that window:
#
#   * **A RUNE CAN BE RETIRED.** `Runes.is_retired` had ZERO callers in the
#     game (only `eligible_ids`' own inline read), so a triple queued before a
#     retirement batch goes on offering the retired entry for the life of the
#     run. That is why ET §2's live drive read clean while the designer was
#     looking at the opposite: that drive rolls, and this path replays.
#   * **THE HERO CAN ALREADY OWN IT.** Two caches queued before either is
#     answered roll against the SAME pouch, and the Peddler's offer is rolled
#     against a pouch the queued triple is not in. Measured at FD §1: two
#     queued triples share a name in **265 of 400** trials and a queued
#     candidate is also the shop's offer in **127 of 400**. The designer's own
#     save carried the symptom — one hero wearing Heavy Bolts TWICE, both
#     equipped — against a shop header that promises *"one of each"*.
#
# **THE REPAIR IS ONE DOOR AND IT IS NOT A REROLL.** BATCH X's rule is that a
# cache does not reroll when a screen opens, and that rule stands: this drops
# only candidates that are no longer legal, tops the triple back to three
# through `generate_rune` (which reaches `eligible_ids`, so the top-up cannot
# reintroduce either fault), and WRITES THE REPAIR BACK. A repaired triple is
# repaired once and is stable across every later open — the render and the pick
# read the same array, so the index a button carries still names the rune the
# button showed.
#
# **THE TOP-UP COULD NOT COME BACK EMPTY IN A REAL RUN UNTIL FM §1.** `generate_rune`
# returned `{}` only under `DOD_SIM_RUNES=off`, and under that flag `roll_rune_candidates`
# returns `[]` and nothing is ever queued — so a non-empty queue means runes
# were on when it was written. The loop still breaks rather than spinning, and
# `_take_rune_pick` refuses an empty triple, because "cannot happen" is not the same
# as "is not guarded".
func rune_choice(member: Dictionary) -> Array:
	var queue: Array = member.get("rune_candidates", [])
	if queue.is_empty():
		return []
	var triple: Array = queue[0]
	var owned: Array = []
	# BATCH GK — an engine rune in the engine slots is owned too.
	for r in member.get("runes", []) + member.get("engines", []):
		owned.append(String(r["name"]))
	# BATCH HK §2 — AND WHAT THE PARTY HOLDS: a cache rolled before the same rune
	# dropped (into the bag, or onto its hero since HR §1) must not hand over a
	# second copy (FD §1's owned candidate, read across the party). Permanent for this
	# answer — a held rune stays the party's until it is let go — so it is repaired
	# away like one.
	for nm in party_rune_names():
		if not owned.has(nm):
			owned.append(nm)
	# BATCH HW §1c — AND A CREST RUNE: a hero's own pick of three is his class's draft,
	# so one queued before HW is repaired away as a retired one is (its scope never
	# moves, so this is permanent), and the top-up below draws none.
	var crest := crest_rune_names()
	var kept: Array = []
	var taken: Array = crest.duplicate()
	for c in triple:
		if Runes.is_retired(String((c as Dictionary).get("id", ""))):
			continue
		var nm := String((c as Dictionary).get("name", ""))
		if owned.has(nm) or taken.has(nm):
			continue
		kept.append(c)
		taken.append(nm)
	if kept.size() == triple.size():
		return _engine_seated(member, triple)
	while kept.size() < 3:
		var fresh := generate_rune(member, taken)
		if fresh.is_empty():
			break
		kept.append(fresh)
		taken.append(String(fresh.get("name", "")))
	queue[0] = kept
	member["rune_candidates"] = queue
	return _engine_seated(member, kept)


# ══ BATCH GV — A QUEUED RUNE WHOSE ENGINE IS NOT EQUIPPED SITS OUT OF THE ANSWER,
#    AND IT IS NOT REPAIRED AWAY ═══════════════════════════════════════════════
#
# **THE GATE HOLDS AT THE ANSWER, NOT ONLY AT THE ROLL** — FD §1's rule, and the
# reason is the brief's: a cache rolled while the engine was equipped is answered
# a node later, and the pouch's door can take the engine out in between. A
# candidate that reads an engine the hero's slots do not hold now is not handed
# over.
#
# **BUT IT IS NOT WRITTEN BACK, AND THAT IS THE DIFFERENCE FROM A RETIRED OR AN
# OWNED CANDIDATE.** Those two are permanent — the pool only ever shrinks for a
# hero — so FD repairs them away and stores the repair. An unequipped engine is
# the player's own reversible choice: repairing its runes out of the triple would
# let one toggle before an answer cost the cache for good, and store that loss.
# So the stored triple keeps them and this filter reads the slots each time the
# answer is asked; re-equip the engine and they are offered again. **IT IS NOT A
# REROLL**, which is what FD's write-back exists to stop: nothing is drawn here,
# the same candidates come back in the same order, and the render and the pick
# both read this same list (`map_screen._take_rune_pick` finds its rune in it). GT §3's ruling
# for a card that cannot be cast without its engine — it sits out while the
# engine is gone and returns when it is slotted — applied to an offer.
func _engine_seated(member: Dictionary, triple: Array) -> Array:
	var equipped: Array = held_engines(member)
	# BATCH LP §4 — AND A RUNE THAT FEEDS ON A MECHANIC NOBODY HERE BUILDS SITS OUT OF THE ANSWER THE SAME WAY: not written back,
	# so equipping a card that builds it brings it back.
	var builds: Array = party_builds()
	return triple.filter(func(c): return Runes.offerable(
		String((c as Dictionary).get("id", "")), equipped) and Runes.mechanic_ok(String((c as Dictionary).get("id", "")), builds))


# The queued candidates the engine gate is holding back from the head triple, for
# the overlay's sentence: what the cache still holds for this hero once the
# engine is equipped. Asks `rune_choice` first, so the FD repair has run.
func rune_choice_withheld(member: Dictionary) -> Array:
	var live: Array = rune_choice(member)
	var queue: Array = member.get("rune_candidates", [])
	if queue.is_empty():
		return []
	var live_ids: Array = live.map(func(c): return String((c as Dictionary).get("id", "")))
	var out: Array = []
	for c in queue[0]:
		if not live_ids.has(String((c as Dictionary).get("id", ""))):
			out.append(c)
	return out


# ══ BATCH IV §1a — A RUNE CACHE's ANSWER IS ONE DOOR, THE PLAYER's AND THE BOT's ═════
#
# **THE BOT MAY PLAY WORSE THAN A PLAYER. IT MAY NOT PLAY BY DIFFERENT RULES (IU §0.2)** — and the answer to a
# rune cache lived in `map_screen._take_rune_pick`, a screen the sim cannot reach, so the sim never answered a
# bargain's cache (DV26: 0.8–1.15 runes a hero a run, FOUND AT HR) and answered the elite's at the roll, a core
# rune slotted before the draft was rolled (DV27). **The mechanics are here now, and the screen and the sim both
# ask them**: the rune by its name out of `rune_choice`'s live list (FD §1 — the list the screen's buttons were
# built from), the head triple spent, a core rune HELD UNWORN (HL §1: one pick hands over one thing) and any other
# worn while a slot it fits is free (`hold_rune` decides by kind), the owed pick paid. **Which rune is the
# player's choice, or the bot's policy; the door is the rule and does not differ.** Returns where the rune landed
# and the rune, or `{}` when the answer is refused — no pick owed, or a name the live list does not hold.
func take_rune_pick(member: Dictionary, rune_name: String) -> Dictionary:
	var live: Array = rune_choice(member)
	var queue: Array = member.get("rune_candidates", [])
	var choice := -1
	for i in live.size():
		if String((live[i] as Dictionary).get("name", "")) == rune_name:
			choice = i
	if int(member.get("rune_picks_owed", 0)) < 1 or queue.is_empty() or choice < 0:
		return {}
	queue.pop_front()
	member["rune_candidates"] = queue
	var rune: Dictionary = live[choice]
	rune["equipped"] = String(rune.get("engine", "")) == ""
	var landed: String = hold_rune(member, rune)
	member["rune_picks_owed"] = int(member.get("rune_picks_owed", 0)) - 1
	return {"landed": landed, "rune": rune}


# The cache let go: allowed only while `rune_choice` hands over nothing (FM §3 — a spend that did not ask it could
# eat a live pick), the head triple spent and the owed pick paid. True when it was spent.
func spend_rune_pick(member: Dictionary) -> bool:
	var queue: Array = member.get("rune_candidates", [])
	if int(member.get("rune_picks_owed", 0)) < 1 or queue.is_empty():
		return false
	if not rune_choice(member).is_empty():
		return false
	queue.pop_front()
	member["rune_candidates"] = queue
	member["rune_picks_owed"] = int(member.get("rune_picks_owed", 0)) - 1
	return true


# ══ BATCH FE §2 — THE OTHER TWO FROZEN QUEUES ARE RE-ASKED TOO ═══════════════
#
# FD §1 repaired `rune_candidates` and REPORTED two more queues wearing the same
# roll-store-answer idiom, explicitly without driving their reachability. **BOTH
# ARE REACHABLE, AND THE POPULATION IS FIVE RATHER THAN FOUR.** Derived off what
# a rolled offer is STORED on, not off a list of screens:
#
#   `rune_candidates`     elite cache / bargain -> `_take_rune_pick` RE-ASKED (FD)
#   `draft_candidates`    elite victory        -> `take_draft_ability`  RE-ASKED
#                         (ownership only, until HE §3 re-asked the card gate —
#                         `draft_choice`, the list the screen draws)
#   `pending_item_offers` loot / relic / event -> `_commit_road` (LK §2) RE-ASKED
#   `bm_candidates`       ZONE BOSS            -> `_pick_ability`       RE-ASKED (FE)
#   `up_candidates`       MINI-BOSS            -> `_pick_upgrade`       RE-ASKED (FE)
#
# `pending_item_offers` is the fifth and FD did not have it; it re-asks the
# POUCH at resolution (`if not Run.needs_slot(id)`) and says so in as many
# words. The shop and the blacksmith are NOT in this population: both roll into
# a screen-local `offers` (the blacksmith's is `offer`) in `_ready` and neither is saved.
#
# **REACHABILITY IS STRUCTURAL, NOT INCIDENTAL.** `MINI_SLOT` and `BOSS_SLOT`
# are FIXED slots — one mini-boss and one zone boss per zone, three zones, and
# the mini-boss is where the first half of the map converges, so no route
# avoids either. Both award to EVERY member, and **nothing forces the answer**:
# the pick waits on the hero card behind a badge. Three of each per run can be
# queued before one is answered.
#
# **THE TWO FAULTS ARE NOT THE SAME FAULT, AND ONE OF FD'S TWO CLAIMS IS
# WRONG.** Measured before either was touched:
#
#   * **`bm_candidates` CANNOT PRODUCE A DUPLICATE ABILITY.** `_pick_ability`
#     already refuses `pool_name in member["bm_abilities"]`, and `bm_abilities`
#     is the ONLY term of `owned_ability_names` that moves during a run — the
#     kit is fixed, kit overrides are fixed, and BM's ruling locks `talents`
#     for the run. **But it refuses by RETURNING**, which pops nothing and
#     decrements nothing, so the stale name is still drawn as a button that
#     silently does nothing: **604 dead buttons over 240 driven runs.** And
#     where the boss pool is smaller than the number of deferred picks the pick
#     becomes UNANSWERABLE — the Inquisitor's pool is TWO, so three deferred
#     picks strand the third **in 20 of 20 driven runs**, with `bm_picks_owed`
#     stuck at 1 and every button dead for the rest of the run.
#   * **`up_candidates` HAS NO GUARD AT ALL AND IT IS A BALANCE FAULT.**
#     `_pick_upgrade` indexes the raw stored offer and appends it. Two queued
#     triples share an upgrade id in **376 of 400** trials — that is AP's
#     ONCE-PER-RUN rule, whose only enforcement is the roll's `has_upgrade`
#     filter — and share the SAME (ability, upgrade) PAIR in **247 of 400**.
#     **`_stamp_upgrade` IS NOT IDEMPOTENT FOR SIX OF THE EIGHT**: Honed 25 ->
#     38 -> 57, Weighted's pressure x2 -> x4, Quickened -2 -> -4 turns, Widened
#     +1 -> +2 hits, Piercing 0.5 -> a full 1.0, Swift x0.75 -> x0.5625. Only
#     Effortless and Certain set a constant and survive being taken twice.
#
# **THE REPAIR IS FD's REPAIR, TWICE, AND IT IS NOT A REROLL.** Each drops only
# what is no longer legal, tops back up through the SAME door the roll uses, and
# **writes the repair back** — so a triple with nothing wrong with it is returned
# untouched (BATCH X's no-reroll rule) and a repaired one is repaired once, which
# is what keeps the button's index and the handler's index the same offer.


# The zone-boss triple, re-asked. Drops any candidate the hero has since
# ACQUIRED — which is what turns a dead button into a live one — and tops back
# up through the same three-tier cascade `award_ability_pick` rolls through.
#
# **THE TIERING IS PRESERVED EXACTLY RATHER THAN FLATTENED.** `award_ability_pick`
# reads the spec draft pool only when the BOSS pool comes back empty, and the
# class pool only when both do. A top-up that walked all three would hand a hero
# a draft-pool card while his boss pool still had one in it, which is a different
# offer from the one the roll would make today. **So a repaired triple can be
# SHORTER than three, and that is the correct outcome**, on
# `roll_upgrade_offer`'s own stated principle: the picker shows what exists
# rather than padding.
func ability_choice(member: Dictionary) -> Array:
	var queue: Array = member.get("bm_candidates", [])
	if queue.is_empty():
		return []
	var triple: Array = queue[0]
	var owned: Array = owned_ability_names(member)
	var kept: Array = []
	for c in triple:
		var nm := String(c)
		if owned.has(nm) or kept.has(nm):
			continue
		kept.append(nm)
	if kept.size() == triple.size():
		return _card_seated(member, triple)
	while kept.size() < 3:
		var fresh := _ability_topup(member, kept)
		if fresh == "":
			break
		kept.append(fresh)
	queue[0] = kept
	member["bm_candidates"] = queue
	return _card_seated(member, kept)


# ══ BATCH HC §5 — THE PET GATE HOLDS AT THE BOSS OFFER'S ANSWER, NOT ONLY AT ITS
#    ROLL, AND IT FILTERS RATHER THAN REPAIRS ═════════════════════════════════
#
# **FD §1's RULE AND GV's SHAPE, ONE DOOR OVER.** The triple is rolled at the
# zone boss and answered on the map, and the pouch can slot the engine that
# dismisses the pet in between — so a companion card rolled for a Hunter who
# still had one would reach him after it went. It is not written back: slotting
# an engine is the player's own reversible choice (GV's `_engine_seated` for the
# rune cache), so the stored triple keeps the card and this re-reads the slots at
# every answer — unslot the dismisser and it is offered again. Nothing is drawn,
# so it is not a reroll. **The render and the pick read this same list**, and
# `_pick_ability` refuses a name that is not in it.
#
# **BATCH HE §3 — AND THE ENGINE HALF, AT THE ANSWER AS AT THE ROLL (ruled).** It
# was `_pet_seated` and asked `Classes.pet_withholds` alone; it asks the whole of
# `Classes.offerable` now, because the roll does (`roll_spec_ability_offer`) and a
# door that asks at the roll and not at the answer is FD's hole. A Lunge rolled
# while the Stances were slotted is held back once they are unslotted, and stays
# stored: slot them again and it returns.
func _card_seated(member: Dictionary, names: Array) -> Array:
	return Classes.offerable(names, held_engines(member))


# The queued names the card gate is holding back from the head triple, for the
# overlay's sentence — the pet half, and since HE §3 the engine half. Asks
# `ability_choice` first, so FE's repair has run.
func ability_choice_withheld(member: Dictionary) -> Array:
	var live: Array = ability_choice(member)
	var queue: Array = member.get("bm_candidates", [])
	if queue.is_empty():
		return []
	var out: Array = []
	for c in queue[0]:
		if not live.has(String(c)):
			out.append(String(c))
	return out


# The first name the tier `award_ability_pick` would read TODAY offers that is
# not already in this triple. Each tier already filters `owned_ability_names`,
# so the only thing left to exclude is the triple's own survivors.
func _ability_topup(member: Dictionary, taken: Array) -> String:
	var tier: Array = roll_spec_ability_offer(member)
	if tier.is_empty():
		tier = roll_draft_fallback_offer(member)
	for n in tier:
		if not taken.has(String(n)):
			return String(n)
	return ""


# The mini-boss triple, re-asked against AP's once-per-run rule — the same
# `has_upgrade` filter `roll_upgrade_offer` applies at the roll, applied again
# at the answer, which is the whole of FD §1's rule.
#
# **THE PAIRED ABILITY IS DELIBERATELY NOT RE-ASKED.** An entry names an
# `ability` as well as an `id`, and a hero can BENCH that ability between the
# roll and the answer (EG §2 benches rather than drops). `apply_upgrades` skips
# an entry whose ability is not in the resolved list *in silence*, and its own
# header says that is not an error — the card stays in the pool and the upgrade
# returns with it. Dropping the candidate would DESTROY a pick over a reversible
# state, so the pairing stands and only the once-per-run rule is enforced.
func upgrade_choice(member: Dictionary) -> Array:
	var queue: Array = member.get("up_candidates", [])
	if queue.is_empty():
		return []
	var offer: Array = queue[0]
	var kept: Array = []
	var taken: Array = []
	for c in offer:
		var uid := String((c as Dictionary).get("id", ""))
		if uid == "" or has_upgrade(member, uid) or taken.has(uid):
			continue
		kept.append(c)
		taken.append(uid)
	if kept.size() == offer.size():
		return offer
	while kept.size() < 3:
		var fresh := _upgrade_topup(member, taken)
		if fresh.is_empty():
			break
		kept.append(fresh)
		taken.append(String(fresh.get("id", "")))
	queue[0] = kept
	member["up_candidates"] = queue
	return kept


# One {id, ability} the hero has not taken and that is not already in this
# triple. `roll_upgrade_offer` applies `has_upgrade` and the AP §3 pairing
# filter, so this adds only the triple's own survivors to the exclusion.
func _upgrade_topup(member: Dictionary, taken: Array) -> Dictionary:
	for c in roll_upgrade_offer(member):
		if not taken.has(String((c as Dictionary).get("id", ""))):
			return c
	return {}


# Ability picks (zone bosses) waiting to be chosen, across the party.
func owed_ability_picks() -> int:
	var n := 0
	for member in party:
		n += int(member.get("bm_picks_owed", 0))
	return n


# Every ability display name the hero already owns: core kit + spec kit
# + kit-override renames + earned picks, PLUS anything a learned talent node
# grants. Without the talent half a Berserker who bought Battle Shout in the
# tree could have been offered it again as a pick that did nothing, until DO
# moved it out of the tree.
# THE implementation lives in Talents.ability_names (Batch AI) so a node's
# `condition` can read it — autoload identifiers do not resolve inside a
# class_name script, so the list had to live on the class side of the fence.
func owned_ability_names(member: Dictionary) -> Array:
	return Talents.ability_names(member)


# Queue one ability award on a hero: the offer is rolled NOW and stored, so
# the pick waiting on the hero card is the pick that dropped — re-asked, never
# rerolled, by `ability_choice` when it is answered. Returns false
# when nothing is left to offer (BOTH tiers exhausted, or a member not yet
# awakened — it was three tiers until the GP pool merge collapsed the second
# and third into one, and it no longer needs a spec).
#
# BATCH AN §4 re-pointed this at the SPEC POOL ONLY — the 1-spec-plus-2-class
# draw Batch AH built is dropped, because abilities were spec-locked then.
#
# **AND BATCH DY §3 DELETED THE OTHER HALF OF THAT DRAW.** This comment used to
# end "`Classes.CLASS_POOLS` / `class_pool()` are left standing and still
# resolve ... re-opening the class draw is a one-line change if the designer
# wants it back." Both are gone. The one-line claim was true of the CODE and
# was always the smallest part of the price: the container held 61 curated
# entries against twelve specs, 56 of the 183 hero-and-entry pairs a reopened
# draw could offer duplicated something that hero can already reach, and 27 of
# those were the hero's own PROTECTED CORE. **RE-OPENING A CLASS DRAW IS A
# DESIGN DECISION WITH A CURATION BILL, NOT A ONE-LINE CHANGE**, and if it is
# ever taken it reads `Classes.CLASS_DRAFT_POOLS` — which is live and curated —
# rather than a second dict rebuilt from scratch. The award below was
# SPEC_POOLS-only then, and that was the standing ruling until EA §1 and EH §1
# widened it into the chain below.
func award_ability_pick(member: Dictionary) -> bool:
	var offer := roll_spec_ability_offer(member)
	if offer.is_empty():
		# **BATCH EA §1 — A ZONE-BOSS AWARD ALWAYS PAYS.** The line above is
		# the boss pool and it is UNCHANGED; this is what happens when that
		# pool comes back empty. It used to `return false`, and
		# `battle._award_ability_picks` then skipped the hero without a word,
		# so a boss died and the victory card said nothing about them —
		# **the baseline was not a weak reward, it was silence.** DZ §1
		# measured the cost: EIGHT of the twelve specs can empty their boss
		# pool and **14 of the game's 36 zone-boss awards could pay nothing**,
		# because both channels write the same `bm_abilities` list, so a
		# drafted card removes itself from the boss offer. The Devout is the
		# sharp case, not Holy: his boss pool is 2 and BOTH entries are
		# draftable, so all three of his awards could pay nothing.
		#
		# **BATCH GP — THE CHAIN IS TWO TIERS NOW AND IT USED TO BE THREE.**
		# EH §1's third tier was the CLASS-WIDE pool, read after the spec draft
		# pool; the merge put those two into one, so this line already offers
		# everything that tier held and `roll_class_fallback_offer` is DELETED
		# rather than left standing as a second reader of the same names.
		# **EH's reasoning is kept in full below**, because it is what forbids
		# this tier ever being narrowed back — the widening EH bought with an
		# extra tier is the first fallback's own depth now.
		#
		# **BATCH EH §1 — THE THIRD TIER, AND EA PRICED IT. ITS POOL IS THE TIER
		# THIS LINE READS SINCE GP; the reasoning is kept, not the tier.** EA chose the
		# spec-draft card above SPECIFICALLY BECAUSE THAT POOL FLOORED AT SIX
		# AND COULD NOT ITSELF EMPTY: a hero carried at most
		# `ABILITY_SLOT_CAP - core_slots(spec)` earned cards — four, or three
		# for Holy — against pools of ten to thirteen, and what he CARRIED was
		# what he HELD. **EG BROKE BOTH TERMS ONE BATCH LATER.** The cap is a
		# ladder to ten, so the loadout bound alone takes that floor as low as
		# 3, and to 2 for the Occultist; and a benched card is KEPT, so
		# `owned_ability_names` reads a pool the slot cap does not bound at all
		# and the true worst case floors at ZERO. **EA's ruling is overturned
		# in its second tier only and not in its reasoning: a zone-boss award
		# must always pay something real, and the baseline it replaced was
		# SILENCE** — `_award_ability_picks` skipped the hero with no
		# acknowledgement at all, so a boss died and the victory card did not
		# name them. That requirement carries here unchanged: the fallback pays
		# a real card and is announced like any other award.
		offer = roll_draft_fallback_offer(member)
	if offer.is_empty():
		return false
	note_pick_earned(member, "ability")
	member["bm_candidates"] = member.get("bm_candidates", []) + [offer]
	member["bm_picks_owed"] = int(member.get("bm_picks_owed", 0)) + 1
	return true


# ---------- THE ABILITY DRAFT (Batch BO §2/§3, rewired by BATCH EG) ----------
#
# ABILITY SLOTS GROW ON A ZONE BOSS, AND THE PROTECTED CORE COUNTS AGAINST
# THEM — so most specs open on 3 protected and 4 draftable and end a full run
# on 3 and 7 (Holy opens on 4 and 3 and ends on 4 and 6; see
# `Classes.PROTECTED_CORES` for the twelve-core table and why the Beastmaster's
# five opening abilities are three slots).
#
# **BATCH EG §1 — WHY THE LADDER, AND WHY IT IS THE POUCH'S SHAPE AND NOT THE
# RUNES'.** Four draftable slots against roughly thirty offers a run made the
# draft over after zone one: every offer after that was refuse-or-swap, and a
# swap cost the card for the rest of the run. **AN §9 DELETED THE RUNE LADDER
# FOR A REASON THAT LOOKS LIKE AN OBJECTION TO THIS ONE** — "a run that died in
# zone 2 never owned a third slot" — and CT §1 kept the POUCH ladder against
# the same objection, on the ground that a pouch slot is FILLED THE MOMENT YOU
# REACH A MERCHANT, so growth loosens a tradeoff rather than diluting a reward.
# **AN ABILITY SLOT IS THE POUCH CASE AND NOT THE RUNE CASE**: a draft offer
# lands at every elite and a boss award at every zone boss, so a slot opened
# here is filled almost immediately, and it is never dead weight. (The brief
# named "the rune equip ladder" as a second precedent to follow. THERE IS NO
# SUCH LADDER — `rune_slots()` has returned a flat 3 since AN §9, and CT §1's
# own header records its brief making the identical claim.)
#
# THE ONE AUTHORED COPY OF THE LADDER. Indexed by ZONE BOSSES CLEARED, never
# by `zone_idx` — see `zone_bosses_cleared` for why those two part company on
# the third boss.
const ABILITY_SLOTS_BY_BOSS := [7, 8, 9, 10]


# The cap RIGHT NOW. Clamped at both ends so a fourth zone boss (or a save
# written by a build with a longer ladder) reads the last rung rather than off
# the end — `item_slots()`'s idiom, one function per ladder.
func ability_slot_cap() -> int:
	return int(ABILITY_SLOTS_BY_BOSS[clampi(zone_bosses_cleared, 0,
		ABILITY_SLOTS_BY_BOSS.size() - 1)])


# BATCH EG §1 — THE GRANT, AND IT IS ITS OWN EVENT. Called from
# `battle._resolve_boss` on a ZONE boss only (never the end boss: nothing
# follows it), and called BEFORE `_award_ability_picks` so the hero the boss is
# about to pay has the new slot to receive it into. The cap is derived from the
# count rather than written, so this function cannot drift from the ladder.
func note_zone_boss_cleared() -> void:
	zone_bosses_cleared += 1
	# BATCH LD — AND ITS FALL TREATS EVERY HERO's OLDEST WOUND (one on every hero, the designer's; the oldest, the batch's
	# rule), here and nowhere else: the game and the sim call this once a zone boss, and a resume from the boss card re-enters
	# `leave_zone_boss`, never this, so a quit and a resume cannot pay it twice.
	zone_boss_treated = []
	# feat/event-ossuary — through the one check: while the Silt Crown is held the fall treats nothing, and its card says so
	# (`wound_treated_line`).
	if treat_barred() != "":
		return
	for zi in party.size():
		var zkind := treat_one(party[zi])
		if zkind != "":
			zone_boss_treated.append([zi, zkind])


# ---------- BATCH EG §2 — THE POOL AND THE LOADOUT ARE TWO SETS ----------
#
# `bm_abilities` IS THE POOL AND KEEPS ITS NAME. It is what the hero has
# EARNED — boss picks and drafted cards alike, in the one list both channels
# have always written — and **nothing ever leaves it during a run.** Every
# question of the form "does this hero already own that card" reads it, through
# `owned_ability_names` -> `Talents.ability_names` -> `Runes.kit_names`, and
# that is why the pool and not the loadout is the set those readers want: a
# card benched on the map screen is still owned, and re-offering it would be
# a duplicate.
#
# `bm_equipped` IS THE LOADOUT AND IS NEW. It is the subset the hero actually
# carries into a fight, and it is what the slot cap binds. **IT DEFAULTS TO THE
# WHOLE POOL**, which is what makes every pre-EG member dict — a v11 save, and
# the ninety-odd suite fixtures that stuff `bm_abilities` directly — mean
# exactly what it meant before: everything earned is equipped until something
# unequips it.
#
# EVERY UNEQUIP DECISION IS AMONG EARNED ABILITIES. Protected ones are not in
# the pool at all, so there is no branch to get wrong — which is what makes the
# cap unable to break a passive, the failure mode this whole section exists to
# prevent.
func earned_ability_names(member: Dictionary) -> Array:
	return member.get("bm_abilities", []).duplicate()


# What the hero fights with: the pool minus whatever is benched. A member that
# has never taken or benched a card since EG carries no `bm_equipped` key and
# reads its pool.
func equipped_ability_names(member: Dictionary) -> Array:
	return member.get("bm_equipped", member.get("bm_abilities", [])).duplicate()


# ── BATCH ES §4 — THE WHOLE BAR: what this hero actually carries into a fight.
#
# **THE PROTECTED CORE PLUS THE EQUIPPED EARNED CARDS, IN THAT ORDER**, which
# is exactly what `battle.gd`'s spawn assembles and exactly the 7-to-10 the slot
# cap counts (`ability_slots_used` is the opening kit's slots — the lineage's
# less its enablers, and the class kit's less what the lineage already counts
# (GN) — plus this function's second half). `equipped_ability_names` alone is NOT the loadout — it is the earned
# subset, and a hero who has drafted nothing carries a full bar through it that
# reads EMPTY.
#
# **IT READS NO TAG AND MUST NOT.** This is the list; what the list MEANS is
# `Classes.tag_census`'s question.
# Keeping the two apart is what keeps `run_state.gd` out of `check_ek` §3's
# tag population, which is asserted at zero for this file by name.
#
# **AND THE TWO HALVES ARE VERIFIED EQUAL TO THE SPAWN'S, NOT ASSUMED**:
# `check_es` §4 re-derives the spawn's own non-earned kit for all twelve specs
# and requires it to be `protected_names` name for name, because a census taken
# over a list the fight does not use is a number about nothing.
func loadout_ability_names(member: Dictionary) -> Array:
	# BATCH GK — the opening kit is the ENGINES' as well as the lineage's, so the
	# list comes off the one builder rather than `protected_names(spec)`.
	var out: Array = opening_kit_names(member)
	out.append_array(equipped_ability_names(member))
	return out


# Benched: held, and not carried. The map's Kit button and panel and the run
# summary read it.
func benched_ability_names(member: Dictionary) -> Array:
	var carried: Array = equipped_ability_names(member)
	return earned_ability_names(member).filter(
		func(n): return not carried.has(n))


# ── BATCH GT §3 — WHAT THE NEXT FIGHT SEATS, AND WHAT SITS OUT OF IT ─────────
#
# **A THIRD QUESTION, AND IT IS ASKED IN ONE PLACE.** EG's two were *what can
# he cast* (the loadout) and *what does he own* (the pool). Since GT a carried
# card that cannot be cast without an engine the hero no longer holds SITS OUT
# (`Classes.SITS_OUT`, ruled), so what the next fight seats is the loadout less
# those cards — and the battle spawn and the hero sheet, which must agree card
# for card, both ask HERE.
#
# **NOTHING IS WRITTEN.** The card stays in `bm_abilities` and `bm_equipped`, so
# it is still owned (never re-offered), still carried (its slot still counted)
# and still the player's to bench; the only state that decides it is the
# engine's own `equipped` flag in `member["engines"]`, which the pouch's door
# writes. Re-slot the engine and the card is seated at the next fight, because
# nothing was ever taken away.
func seated_ability_names(member: Dictionary) -> Array:
	var held: Array = held_engines(member)
	return equipped_ability_names(member).filter(
		func(n): return not Classes.sits_out(String(n), held))


# The carried cards the next fight will NOT seat, for the screens that say why.
func sitting_out_names(member: Dictionary) -> Array:
	var held: Array = held_engines(member)
	return equipped_ability_names(member).filter(
		func(n): return Classes.sits_out(String(n), held))


# **THE ONE SENTENCE, BECAUSE SEVERAL SCREENS SAY IT** (the map's Kit panel, on the
# row and its hover, and the kit preview — the hero sheet's chip until IH §3): which
# rune brings the card back, and what it still costs. A card that vanishes from the
# bar with no reason reads as a bug (CO §3). Broken by hand at 44 characters,
# because a tooltip shows it and a tooltip does not wrap.
#
# **BATCH HB §4 — AND A SECOND CAUSE, WITH THE SAME OPENING CLAUSE.** A card that
# needs a companion sits out while the hero holds the engine that dismisses the
# pet, so the rune that brings it back is one to UNEQUIP rather than equip. The
# clause is GT's word for word and only the middle lines change, which is what
# `engines` is for: the hero's SLOTTED engines, so the sentence names the cause
# that holds. Left empty it reads the engine cause alone, as it always did.
#
# **BATCH HE §2 — AND A THIRD CAUSE: THE CARD'S ENGINE IS SLOTTED AND SITS OUT.**
# Mark of the Hunt sits out with Pack Bond (ruled), and beside the Rune of the
# Sharpshooter Pack Bond is EQUIPPED and sitting out — so the engine's words
# (*"is not equipped"*) would be false, and the pet's (*"the companion it
# needs"*) would say the card needs a companion, which it does not. The middle
# names the chain; the opening clause and the two closing lines are GT's.
func sits_out_note(card_name: String, engines: Array = []) -> String:
	var eng := Classes.sits_out_engine(card_name)
	# BATCH HF §7 — `companion_seat`: Mark of the Hunt sits out beside a dismisser
	# though its door opens, and takes the pet's sentence (without Pack Bond its
	# working half IS the companion's; with Pack Bond, Pack Bond sits out there).
	if (eng == "" or engines.has(eng)) and Classes.companion_seat(card_name) \
			and Classes.dismisses_pet(engines):
		return "Sits out of every fight while the\n%s\nStill carried: the slot stays counted.\nBenching the card frees the slot." % _dismisser_clause(engines)
	if eng != "" and engines.has(eng) and Classes.engine_needs_pet(eng) \
			and Classes.dismisses_pet(engines):
		var own_rid := Runes.engine_rune_id(eng)
		return "Sits out of every fight while the\n%s\nsits out beside the\n%s, which\ndismisses the companion it needs.\nStill carried: the slot stays counted.\nBenching the card frees the slot." % [
			String(Runes.config(own_rid).get("name", "core rune it needs")),
			Runes.dismisser_name(engines)]
	var rid := Runes.engine_rune_id(eng)
	var rune_name := String(Runes.config(rid).get("name", "")) if rid != "" else ""
	if rune_name == "":
		rune_name = "core rune it needs"
	return "Sits out of every fight while the\n%s\nis not equipped.\nStill carried: the slot stays counted.\nBenching the card frees the slot." % rune_name


# The middle of the pet's sentence (HB §4): which equipped rune dismissed the
# companion the card or rune needs, broken at 44 for the tooltip.
func _dismisser_clause(engines: Array) -> String:
	return "%s is equipped,\nwhich dismisses the companion it needs." % Runes.dismisser_name(engines)


# ══ BATCH IH §5 — THE HERO's LIVE CONFIG AND AN ABILITY's HOVER, MOVED OFF THE SHEET ══════
#
# **THE SHEET's PROLOGUE, MOVED HERE UNCHANGED**, so the screens that show a hero's numbers
# outside a fight read one builder: the hero sheet's stats, and the ability hover the sheet's
# chips carried until IH §3 took them off it — on the map's Kit panel now (IH §5) and on the
# kit preview. Its order is the battle spawn's (kit, passive, spec stats, earned cards, tree,
# runes, the crest's rune, upgrades LAST, Ashen Skin, max-health, Toughness, node scaling): the
# sheet's promise is that its numbers are the fight's, and that promise moved with it. **The
# battle spawn keeps its own copy** — CK §1's owed helper is that one, and it is not this batch's.
#
# `extra_seated` seats cards the fight would not (a benched one), so its hover reads what it
# would do carried, through the same doors. Returns the config and what the sheet read beside it.
func hero_live_config(member: Dictionary, extra_seated: Array = []) -> Dictionary:
	var key: String = member["key"]
	var cfg := Classes.hero_config(key)
	var base_hp: int = cfg["max_hp"]  # node scaling works off the base
	var spec: String = member.get("spec", "")
	var awake: bool = spec != "" or bool(member.get("awakened", false))
	# BATCH GK — THE OPENING KIT IS THE ENGINES' AS WELL AS THE LINEAGE'S, off the
	# one builder the battle spawn reads, so the sheet and the fight cannot
	# disagree about what an enabler that travelled or left has done to the kit.
	var engines: Array = Runes.held_engines(member)
	cfg["engines"] = engines
	cfg["abilities"] = Classes.opening_kit(key, spec, engines, TradeIn.given(member))
	# LINEAGE RULING — the class carries the stat block; a held core adds its Block or parry,
	# through the SAME helper the battle spawn calls, so sheet and nameplate cannot drift.
	cfg["unit_name"] = Classes.member_title(member)
	Classes.apply_core_stats(cfg, engines)
	if awake:
		# Earned abilities (Batch AH) — BEFORE the tree, exactly as the battle
		# spawn orders them, so a talent that modifies a pool-bought ability shows
		# the same numbers here that it will in the fight. BATCH EG §2 — THE
		# LOADOUT, NOT THE POOL; BATCH GT §3 — AND LESS WHAT SITS OUT, THROUGH THE
		# SAME DOOR THE SPAWN ASKS (`seated_ability_names`).
		for bm_name in seated_ability_names(member) + extra_seated:
			var bm_ab := Classes.spec_pool_ability(spec, String(bm_name))
			if bm_ab != null and not cfg["abilities"].any(
					func(a): return a.display_name == bm_ab.display_name):
				cfg["abilities"] = cfg["abilities"] + [bm_ab]
		Talents.apply_from_tree(cfg, member.get("tree", []), member.get("talents", {}),
			member)
	# BATCH HL §6 — the four in the ctx, exactly as the spawn hands them, so a
	# payload's party condition reads the same party here as in the fight.
	var pay_ctx := {"learned": member.get("talents", {}), "member": member, "party": party}
	for rune in member.get("runes", []):
		if rune.get("equipped", false):
			Talents.apply_payload(cfg, rune["payload"], 1, pay_ctx)
	# BATCH HK §4 — AND THE PARTY SLOT'S RUNE, ON EVERY HERO, EXACTLY AS THE SPAWN
	# APPLIES IT: the sheet shows the numbers the fight will use.
	for pr in party_runes:
		if (pr as Dictionary).get("equipped", false):
			Talents.apply_payload(cfg, (pr as Dictionary).get("payload", {}), 1, pay_ctx)
	# Mini-boss ability upgrades (Batch AP), LAST — same order as the battle
	# spawn: a talent that SETS a field would otherwise overwrite the upgrade.
	# Batch AQ §5A: the RETURN names what actually LANDED, so the ↑ carries the
	# battle tooltip's guarantee; Batch AU §1's talent fallbacks ride the same call.
	var landed_upgrades: Dictionary = apply_upgrades(member, cfg["abilities"],
		cfg.get(Talents.FALLBACK_KEY, []))
	# Ashen Skin (Pyromancer, BATCH BS §3): mirrors the battle spawn, because the
	# Resistances row reads cfg["resists"].
	if int(cfg.get("ashen_skin", 0)) > 0:
		var ash_res: Dictionary = cfg.get("resists", {})
		ash_res["fire"] = float(ash_res.get("fire", 0.0)) \
			+ 0.01 * int(cfg["ashen_skin"])
		cfg["resists"] = ash_res
	cfg["max_hp"] = int(round(cfg["max_hp"] * (1.0 + cfg.get("max_hp_pct", 0.0))))
	# Toughness (Warden talent): Constitution grows with bulk — same order as
	# battle spawn (after every max-HP bonus has landed).
	if cfg.get("toughness_ranks", 0) > 0:
		cfg["constitution"] = int(cfg.get("constitution", 100)
			+ 0.05 * cfg["toughness_ranks"] * cfg["max_hp"])
	# Node scaling (mirrors battle spawn): +2% of base Attack & HP per win.
	var base_attack: int = cfg.get("attack", 100)
	if combat_wins > 0:
		cfg["attack"] = int(round(base_attack * (1.0 + 0.02 * combat_wins)))
		cfg["max_hp"] = int(cfg["max_hp"]) \
			+ int(round(base_hp * 0.02 * combat_wins))
	# BATCH LD — and the hero's lasting wounds, as the spawn takes them (`apply_wounds`), so the sheet's wound cut is the fight's.
	apply_wounds(cfg, member)
	return {"cfg": cfg, "base_attack": base_attack, "landed": landed_upgrades,
		"engines": engines, "awake": awake, "spec": spec}


# **THE HOVER, ONE BUILDER (IH §5): the hero sheet's chip tooltip, moved, not copied.** The
# ability's own words resolved against the hero's live numbers, `Classes.computed_block` at his
# live Attack (CK §1's shared block), the scaling line the sheet kept outside the block, and the
# names of the upgrades that landed. A carried card that sits out reads its sentence instead
# (GT §3's, the sheet's sits-out chip). `live` is `hero_live_config(member)` when the caller has
# it; a card the live config does not seat (a benched one) is read seated, through the same doors.
# "" for a name that is no ability of his.
func ability_hover(member: Dictionary, card_name: String, live: Dictionary = {}) -> String:
	if live.is_empty():
		live = hero_live_config(member)
	if bool(live.get("awake", false)) and sitting_out_names(member).has(card_name):
		return sits_out_note(card_name, held_engines(member))
	var seat: Dictionary = _seated_for(member, card_name, live)
	if seat.is_empty():
		return ""
	var ab: Ability = _live_ability(seat, card_name)
	var cfg: Dictionary = seat["cfg"]
	# BATCH CL §1 — the tokens resolve against the post-prologue config, and `member` adds the
	# live current health the config cannot carry.
	var vctx := Classes.value_ctx_from_config(cfg, member)
	var tip := Classes.resolve_values(ab.description, vctx)
	tip += "\n%s" % Classes.computed_block(ab, int(cfg.get("attack", 100)),
		String(cfg.get("resource_name", "Mana")), vctx)
	# THE SCALING LINE STAYS OUTSIDE THE BLOCK (CK §1): the range and what produced it. The Rage dump deals a flat figure a
	# point of Rage (JN §0.2) and never reads Attack, so it states none — its block states its figure.
	if ab.damage > 0 and not Classes.is_rage_dump(ab):
		tip += "\nScaling: %d%% of Attack" % ab.damage
	# Trailing line, names only — the battle button's tooltip puts it in the same place.
	var ups: Array = (seat["landed"] as Dictionary).get(ab.display_name, [])
	if not ups.is_empty():
		tip += "\n%s" % " · ".join(PackedStringArray(ups))
	return tip


# The upgrades that LANDED on a card of his, by name, read where its hover reads them (AQ §5A: a
# mark that can only say what applied). The ↑ beside a Kit-panel row is this list's (IH §5).
func ability_landed(member: Dictionary, card_name: String, live: Dictionary = {}) -> Array:
	if live.is_empty():
		live = hero_live_config(member)
	var seat: Dictionary = _seated_for(member, card_name, live)
	return [] if seat.is_empty() else (seat["landed"] as Dictionary).get(card_name, [])


# The live config in which `card_name` is seated: his own when the fight seats it, one with it
# seated when he holds it benched, {} when it is no ability of his or it sits out.
func _seated_for(member: Dictionary, card_name: String, live: Dictionary) -> Dictionary:
	if _live_ability(live, card_name) != null:
		return live
	if bool(live.get("awake", false)) and earned_ability_names(member).has(card_name) \
			and not sitting_out_names(member).has(card_name):
		var benched := hero_live_config(member, [card_name])
		if _live_ability(benched, card_name) != null:
			return benched
	return {}


func _live_ability(live: Dictionary, card_name: String) -> Ability:
	for a in (live["cfg"] as Dictionary).get("abilities", []):
		if a != null and String((a as Ability).display_name) == card_name:
			return a
	return null


# ══ BATCH GX — AND THE SAME THING ONE LAYER UP, FOR A RUNE ══════════════════
#
# **GV GATED THE OFFER AND LEFT THE SLOT UNSAID.** Thirty-five runes are offered
# only to a hero whose slots hold their engine (`Runes.ENGINE_READ`), and a rune
# bought while the engine was in is already past that door: unequip the engine
# afterwards and the rune sits in one of the three ordinary slots paying
# nothing. **GT's defect exactly, one layer up** — a card that vanishes from the
# bar with no reason reads as a bug (CO §3), and so does a rune that stops
# paying with no reason.
#
# **NOTHING IS WRITTEN, AS NOTHING IS WRITTEN FOR A CARD.** The rune stays in
# `member["runes"]`, stays `equipped`, still fills its slot and is still the
# player's to unequip or sell; the only state that decides it is the engine's
# own `equipped` flag in `member["engines"]`, which the pouch's door writes.
# Re-slot the engine and it pays at the next read, because nothing was taken
# away. **The payload is still applied at the spawn** — the refusal is inside
# each read site, where GV put it — so this pair of functions is a TELL and
# changes no magnitude.
#
# **BATCH HC §5 — AND A SLOTTED ENGINE RUNE THAT SITS OUT IS NAMED HERE TOO**: the
# Rune of the Beastmaster beside the Rune of the Sharpshooter (ruled legal and
# visible). Its slot is one of the core slots rather than one of the three,
# and every surface that marks a rune by name off this list marks it the same way.
func sitting_out_rune_names(member: Dictionary) -> Array:
	var held: Array = held_engines(member)
	var worn: Array = worn_rune_ids(member)
	var out: Array = []
	for r in member.get("runes", []) + member.get("engines", []):
		var rd: Dictionary = r
		if bool(rd.get("equipped", false)) \
				and (Runes.sits_out(String(rd.get("id", "")), held, worn, party_builds()) \
					or TradeIn.missing_card(member, String(rd.get("id", ""))) != ""):
			out.append(String(rd.get("name", "")))
	return out


# BATCH HF §5 — the ids of the ORDINARY runes he has equipped: what a rune that
# another rune cancels asks (`Runes.CANCELLED_BY`). Worn, not owned — a rune in
# the pouch and off his slots cancels nothing.
func worn_rune_ids(member: Dictionary) -> Array:
	var out: Array = []
	for r in member.get("runes", []):
		var rd: Dictionary = r
		if bool(rd.get("equipped", false)):
			out.append(String(rd.get("id", "")))
	return out


# **THE ONE SENTENCE, BECAUSE FOUR SURFACES SAY IT** (the pouch's row, the
# map's rune slot, the kit preview's line and the battle log's opening roll call,
# which takes its first two lines): which engine rune brings it back,
# and what it still costs him. **It is GT's sentence with the nouns its own
# surfaces use** — a rune is WORN rather than carried and UNEQUIPPED rather than
# benched, and the pouch counts slots FILLED rather than counted — because a
# second phrasing of the same idea is a second thing to keep in step. Broken by
# hand at 44 characters, for GT's reason: a tooltip shows it and a tooltip does
# not wrap.
#
# **BATCH HB §4 — THE PET'S CAUSE, ON THE RUNE'S NOUNS.** `engines` is the card
# note's argument above, for the same reason.
#
# **BATCH HC §5 — THE ENGINE RUNE THAT NEEDS THE PET TAKES THE PET'S SENTENCE, WORD
# FOR WORD** (`Runes.needs_companion`): an engine slot is WORN and FILLED and freed
# by UNEQUIPPING exactly as an ordinary slot is, so no third phrasing is owed.
#
# **BATCH MA — A FIFTH CAUSE: the ability the rune works on was given up at the Peddler** (`member`, whose rune it is).
func rune_sits_out_note(rune_id: String, engines: Array = [], worn: Array = [], member: Dictionary = {}) -> String:
	var lost := TradeIn.missing_card(member, rune_id)
	if lost != "":
		return "Sits out of every fight without\n%s, which was traded in.\nStill worn: the slot stays filled.\nUnequipping the rune frees the slot." % lost
	# BATCH HF §5 — A THIRD CAUSE, ON THE SAME SENTENCE: another rune he wears
	# forbids what this one does (Vow of Silence, beside Burning Ground). GX's
	# opening clause and closing lines are word for word; only the middle names
	# the rune that cancels it and why, so the note never says an engine is
	# missing when none is. Broken at 44 for the tooltip.
	var canc := Runes.cancelled_by(rune_id, worn)
	if canc != "":
		return "Sits out of every fight while the\n%s is worn, which forbids\nthe damage it deals.\nStill worn: the slot stays filled.\nUnequipping the rune frees the slot." % String(
			Runes.config(canc).get("name", "the rune that cancels it"))
	var eng := Runes.engine_read(rune_id)
	# BATCH LP §4 — A FOURTH CAUSE, ON THE SAME SENTENCE: it feeds on a mechanic nobody here has a card or core rune equipped to build. GX's
	# opening clause and closing lines word for word; broken at 44 for the tooltip.
	if (eng == "" or engines.has(eng)) and not Runes.mechanic_ok(rune_id, party_builds()):
		return "Sits out of every fight while no\none here has a card or core rune\nequipped that builds %s.\nStill worn: the slot stays filled.\nUnequipping the rune frees the slot." % \
			String(Classes.MECHANICS.get(Runes.mechanic_read(rune_id), "it"))
	if (eng == "" or engines.has(eng)) and Runes.needs_companion(rune_id) \
			and Classes.dismisses_pet(engines):
		return "Sits out of every fight while the\n%s\nStill worn: the slot stays filled.\nUnequipping the rune frees the slot." % _dismisser_clause(engines)
	var rid := Runes.engine_rune_id(eng)
	var rune_name := String(Runes.config(rid).get("name", "")) if rid != "" else ""
	if rune_name == "":
		rune_name = "core rune it needs"
	return "Sits out of every fight while the\n%s\nis not equipped.\nStill worn: the slot stays filled.\nUnequipping the rune frees the slot." % rune_name


# **BATCH HL §2 — WHAT A ONE-LINE SURFACE QUOTES OF A NOTE: ITS FIRST SENTENCE.** The
# battle log's roll call took a note's first two lines, which were its first
# sentence while every rune name fitted beside "is not equipped." on one line. A
# core rune's name carries "(core)" since HL and no longer does — the 44-character
# break puts the name on a line of its own — so the log reads the lines up to the
# first that ends a sentence, joined, and says what the note says.
func note_first_sentence(note: String) -> String:
	var out := PackedStringArray()
	for line in note.split("\n"):
		out.append(String(line))
		if String(line).ends_with("."):
			break
	return " ".join(out)


func ability_slots_used(member: Dictionary) -> int:
	# BATCH GK — AN ENABLER SITS OUTSIDE THE SLOT COUNT (the charter), so the
	# lineage's opening abilities count LESS their enablers.
	# BATCH GN — THE CLASS KIT IS INSIDE IT: three slots, less any kit card the
	# lineage's own slots already count (`Classes.kit_slots`), so a hero with no
	# lineage opens at three and a Warden, whose kit holds two of the three, at
	# four.
	# BATCH HB §4 — AND THE KIT IS THE ONE HE HOLDS, SO IT READS HIS SLOTTED
	# ENGINES: a Sharpshooter opens without Summon Companion and its slot is his
	# for a drafted card (`Classes.kit_slots` counts two).
	var spec := String(member.get("spec", ""))
	return Classes.lineage_slots(spec) \
		+ Classes.kit_slots(String(member.get("key", "")), spec, held_engines(member), TradeIn.given(member)) \
		+ equipped_ability_names(member).size()


func ability_slots_full(member: Dictionary) -> bool:
	return ability_slots_used(member) >= ability_slot_cap()


# BATCH EG §2 — THE TWO DOORS A LOADOUT MOVES THROUGH, AND NEITHER TOUCHES THE
# NO-RETURN LEDGER. `drop_earned_ability` stood here until EG and did two
# things at once: it took the card out of the kit AND wrote `draft_refused`, so
# a swap cost the card for the rest of the run. Benching is free and reversible
# now, and the card cannot come back as an offer for the ordinary reason — it
# is still in the pool, so `owned_ability_names` already blocks it. **THE
# LEDGER WAS UNCHANGED; ITS ONE WRITER WAS `decline_draft`** — retired since feat/party-picks (below).
func unequip_earned_ability(member: Dictionary, name: String) -> bool:
	var carried: Array = equipped_ability_names(member)
	if not carried.has(name):
		return false
	# A protected ability is not in the POOL, so it can never be benched even
	# though it is always carried — the absence is the rule.
	if not earned_ability_names(member).has(name):
		return false
	carried.erase(name)
	member["bm_equipped"] = carried
	return true


func equip_earned_ability(member: Dictionary, name: String) -> bool:
	if not earned_ability_names(member).has(name):
		return false
	var carried: Array = equipped_ability_names(member)
	if carried.has(name):
		return false
	if ability_slots_full(member):
		return false
	carried.append(name)
	member["bm_equipped"] = carried
	return true


# THE ONE PLACE A CARD ENTERS THE POOL, FROM EITHER CHANNEL, so the pool and
# the loadout can never be written half-way by one caller and not the other.
# `take_draft_ability` calls it for the draft and `map_screen._pick_ability`
# for the boss pick — the two channels that have always written `bm_abilities`,
# through one writer now instead of two.
func hold_ability(member: Dictionary, name: String, equip: bool) -> void:
	var carried: Array = equipped_ability_names(member)
	member["bm_abilities"] = member.get("bm_abilities", []) + [name]
	if equip:
		carried.append(name)
	member["bm_equipped"] = carried


# THE NO-RETURN LEDGER IS RETIRED (feat/party-picks, the designer's, 20 Dec): a card declined or passed on goes back to
# the pool and may be offered again. `draft_refused` and its writer are gone; a save that carries the key keeps it
# unread on the member.


# ══ BATCH GP — WHAT THIS HERO COULD STILL BE OFFERED: **ONE LIST** ══════════
#
# **IT RETURNED `{"spec": [...], "class": [...]}` UNTIL THE POOL MERGE AND IT
# RETURNS AN ARRAY NOW**, because there is one pool. The two-sided shape was the
# structure of the thing it described, and keeping it would have left every
# caller free to go on believing a hero's lineage decides half his draw.
# Changing the TYPE is deliberate: a caller that still reads `["spec"]` breaks
# loudly instead of reading an empty side as an empty pool.
#
# Nothing in it may be something already owned (from ANY source — kit, talent
# grant, boss pick or an earlier draft). Nothing is refused for the run (feat/party-picks).
#
# **AND THE ENGINE GATE IS HERE, AT THE ONE DOOR** (GP §2, ruled). A card that
# READS an engine is offered only to a hero holding it: `Classes.offerable` is
# the one answer, and the zone-boss fallback below asks it too, so the draft
# offer, the fallback and the bot cannot disagree about what a hero may be shown.
#
# BATCH GK — IT KEYS TO THE CLASS, NOT THROUGH THE SPEC: a hero who took a spine
# at class selection has no lineage and still drafts. A member NOT YET AWAKENED
# — before class selection — drafts nothing.
func draft_pool_left(member: Dictionary) -> Array:
	var spec := String(member.get("spec", ""))
	if spec == "" and not bool(member.get("awakened", false)):
		return []
	var blocked: Array = owned_ability_names(member)
	# BATCH MA — and an opening card he gave up at the Peddler (`TradeIn.opening_back`): what is given up goes back to the pool.
	var left: Array = (Classes.draft_pool(String(member.get("key", ""))) + TradeIn.opening_back(member)).filter(
		func(n): return not blocked.has(n))
	return Classes.offerable(left, held_engines(member))


# EVERY OFFER IS 3 CARDS. If the pool cannot fill three,
# IT FILLS SHORT RATHER THAN PADDING WITH REPEATS. That is AP §3's existing
# rule for upgrade offers, applied unchanged.
#
# **BATCH GP — ONE POOL, SO THERE IS NOTHING LEFT TO RATION.** `draft_card_is_class`
# and `Classes.CLASS_DRAFT_SHARE` stood here and went with the merge: the
# one-in-four seam existed to keep a six-card class shelf reachable beside a
# twelve-card spec one, and a single shuffled list has no sides to weight.
func roll_draft_offer(member: Dictionary) -> Array:
	var left: Array = draft_pool_left(member)
	left.shuffle()
	return left.slice(0, 3)


# Queue one draft offer on a hero. The offer is ROLLED NOW and stored, so the
# cards waiting on the hero card are the cards that dropped — the same promise
# `award_ability_pick` makes for the boss pick. Returns false when there is
# nothing left to offer, which is a fact the roll knows and no caller has to
# guess at.
#
# **BATCH ID §1 — AND IT SAYS WHERE IT CAME FROM** (`source`, kept with the pick's serial by
# `note_pick_earned`): the hero's screen labels each offer in its ABILITIES section with
# its door, and a draft has two — the elite's spoils (the default, the battle's call) and
# the event verb (`"event"`).
func award_draft_pick(member: Dictionary, source := "elite") -> bool:
	var offer := roll_draft_offer(member)
	if offer.is_empty():
		return false
	note_pick_earned(member, "draft", source)
	member["draft_candidates"] = member.get("draft_candidates", []) + [offer]
	member["draft_picks_owed"] = int(member.get("draft_picks_owed", 0)) + 1
	return true


# ══ PARTY PICKS (feat/party-picks — `DoD/design/draft-and-builds.md` §1–§3, the designer's, 20 Dec) ══════════════════
#
# **A DRAFT REWARD IS ONE PICK FOR THE PARTY, NOT ONE A HERO.** Four cards are drawn from across the party's classes; the
# player takes one and it goes to the hero of its class; the rest go back to the pool and may be offered again (the
# no-return ledger is retired: passing refuses nothing). An elite gives one party pick, a zone boss two, an event's draft
# grant one; each is one row of the picks screen. **A rune cache works the same way**: four runes from across the party's
# classes, one taken (the elite's cache, the bargain's rune, the Ash Market's pick).
# - **A card or rune that needs a core rune its hero does not wear may be offered, labelled** (`party_pick_needs`, the
#   screen's `Needs: <core> core`); taken, it sits out until that core is worn (`Classes.sits_out`). **At most one of the
#   four needs a missing core**, at the roll. (feat/shared-mechanics, the designer, 23 Dec: a payoff rune nobody here builds
#   for is offered the same way, `Needs: a <mechanic> builder`, and is that one; `party_pick_waits_label`.)
# - **A draft's party pick may sometimes offer a core rune** (`core`): one of the hero's class's cores he does not hold,
#   only while he has a free core slot; taken, it is slotted. The Peddler still never sells one (`peddler_rune`).
# - A zone boss's pick reads each hero's class boss pool (`Classes.boss_pool`, LS) beside his draft pool, so no card the zone boss awarded is lost.
# Kept on the run (`party_picks`, saved since v22): `{kind, source, serial, offer}`; an offer entry is `{hero, name}` for a
# card, `{hero, rune}` for a rune (`core: true` for a core rune). `hero` is the party seat. The per-hero draft, zone-boss
# and cache doors below are no longer awarded by any game door; they stay only to answer a pick an older save carries.
const PARTY_PICK_SIZE := 4
# How often a draft's party pick holds a core rune: a figure, so the designer's (NEEDS A RULING, feat/party-picks).
const PARTY_PICK_CORE_CHANCE := 0.25
var party_picks: Array = []


# The seats a party pick draws for: every hero past class selection.
func party_pick_seats() -> Array:
	var out: Array = []
	for i in party.size():
		var m: Dictionary = party[i]
		if String(m.get("spec", "")) != "" or bool(m.get("awakened", false)):
			out.append(i)
	return out


# The core (engine id) card `card_name` waits on for a hero wearing `held`, or "": a card that reads a core he does not wear,
# and that no dismissed pet holds back as well.
static func card_waits_on(card_name: String, held: Array) -> String:
	var eng := Classes.engine_read(card_name)
	if eng == "" or held.has(eng) or Classes.pet_withholds(card_name, held):
		return ""
	return eng


# What seat `i` could be offered by a party draft: `ready` (what `Classes.offerable` passes for the cores he wears) and
# `needs` (what waits only on a core of his class he does not wear). Owned cards are never offered.
func party_draft_cards(i: int, boss := false) -> Dictionary:
	var m: Dictionary = party[i]
	var owned: Array = owned_ability_names(m)
	var names: Array = Classes.draft_pool(String(m.get("key", ""))) + TradeIn.opening_back(m)  # BATCH MA
	# LINEAGE RULING (LS) — a zone boss's pick reads his CLASS's boss pool (`Classes.boss_pool`), as the per-hero award
	# `roll_spec_ability_offer` does, whichever core he took; and only once he has a lineage or is awakened, as there.
	if boss and (String(m.get("spec", "")) != "" or bool(m.get("awakened", false))):
		names = names + Classes.boss_pool(String(m.get("key", "")))
	var pool: Array = []
	for n in names:
		if not owned.has(String(n)) and not pool.has(String(n)):
			pool.append(String(n))
	var held: Array = held_engines(m)
	var ready: Array = Classes.offerable(pool, held)
	var needs: Array = pool.filter(func(n): return not ready.has(n) and card_waits_on(String(n), held) != "")
	return {"ready": ready, "needs": needs}


# What seat `i` could be offered by a party rune cache: `ready` (`Runes.eligible_ids`) and `needs` (the runes it holds back
# only for a core he does not wear). The crest's runes stay out, as the cache's triple left them out (HW §1c).
func party_rune_ids(i: int) -> Dictionary:
	var m: Dictionary = party[i]
	var owned: Array = Runes.owned_names(m, party_rune_names()) + crest_rune_names()
	return {"ready": Runes.eligible_ids(m, owned, party_builds()), "needs": Runes.eligible_ids(m, owned, party_builds(), true)}


# Four of `entries` (`size`: a trade's three, MA) at random, no key twice, at most one that `needs` a missing core.
static func _draw_party_offer(entries: Array, size := PARTY_PICK_SIZE) -> Array:
	entries.shuffle()
	var out: Array = []
	var keys: Array = []
	var needs_in := false
	for e in entries:
		if out.size() >= size:
			break
		var key := String(e.get("name", e.get("id", "")))
		if keys.has(key):
			continue
		if bool(e.get("needs", false)):
			if needs_in:
				continue
			needs_in = true
		keys.append(key)
		out.append(e)
	return out


func roll_party_draft(boss := false) -> Array:
	var entries: Array = []
	for i in party_pick_seats():
		var cards := party_draft_cards(i, boss)
		for n in cards["ready"]:
			entries.append({"hero": i, "name": String(n)})
		for n in cards["needs"]:
			entries.append({"hero": i, "name": String(n), "needs": true})
	var offer: Array = _draw_party_offer(entries)
	for e in offer:
		(e as Dictionary).erase("needs")
	# A core rune rides INSIDE a draft's offer, never as an offer of its own: a pick with no card left holds none.
	if not offer.is_empty() and runes_mode() == "full" and randf() < PARTY_PICK_CORE_CHANCE:
		var core := _party_core_entry()
		if not core.is_empty():
			if offer.size() >= PARTY_PICK_SIZE:
				offer.pop_back()
			offer.insert(randi() % (offer.size() + 1), core)
	return offer


# One core rune a seat with a free core slot could take: a core of his class he does not hold.
func _party_core_entry() -> Dictionary:
	var choices: Array = []
	for i in party_pick_seats():
		var m: Dictionary = party[i]
		if engines_worn(m) >= ENGINE_SLOTS:
			continue
		for id in Runes.eligible_ids(m, Runes.owned_names(m, party_rune_names()), party_builds()):
			if Runes.is_engine_rune(String(id)):
				choices.append([i, String(id)])
	if choices.is_empty():
		return {}
	var pick: Array = choices.pick_random()
	return {"hero": int(pick[0]), "rune": _apply_rune_power(Runes.build(String(pick[1]))), "core": true}


func roll_party_runes() -> Array:
	match runes_mode():
		"off":
			return []
		"stats":
			var out: Array = []
			var taken: Array = []
			for i in party_pick_seats():
				var r := generate_rune(party[i], taken)
				if not r.is_empty() and out.size() < PARTY_PICK_SIZE:
					out.append({"hero": i, "rune": r})
					taken.append(String(r.get("name", "")))
			return out
	var entries: Array = []
	for i in party_pick_seats():
		var ids := party_rune_ids(i)
		for id in ids["ready"]:
			entries.append({"hero": i, "id": String(id)})
		for id in ids["needs"]:
			entries.append({"hero": i, "id": String(id), "needs": true})
	var offer: Array = []
	for e in _draw_party_offer(entries):
		offer.append({"hero": int(e["hero"]), "rune": _apply_rune_power(Runes.build(String(e["id"])))})
	return offer


# Queue a party pick: `kind` "draft" or "rune", `source` its door ("elite", "boss", "event", "bargain", "market", "fight").
# Returns false, queueing nothing, when the offer is empty.
func queue_party_pick(kind: String, source: String, offer: Array) -> bool:
	if offer.is_empty():
		return false
	var top := 0
	for p in party_picks:
		top = maxi(top, int((p as Dictionary).get("serial", 0)))
	party_picks.append({"kind": kind, "source": source, "serial": top + 1, "offer": offer})
	return true


func award_party_draft(source := "elite") -> bool:
	return queue_party_pick("draft", source, roll_party_draft(source == "boss"))


func award_party_runes(source := "elite") -> bool:
	return queue_party_pick("rune", source, roll_party_runes())


func party_pick(serial: int) -> Dictionary:
	for p in party_picks:
		if int((p as Dictionary).get("serial", 0)) == serial:
			return p
	return {}


# The entries of pick `serial` that can still be taken (the stored dictionaries, never copies): a card its hero does not
# own, a rune the party does not hold and that is not retired, a core rune only while its hero has a free core slot.
# A choice rolled at one moment and answered at another is re-asked at the answer (FD §1); nothing is rerolled.
func party_pick_choice(serial: int) -> Array:
	var p := party_pick(serial)
	var out: Array = []
	if p.is_empty():
		return out
	var held_names: Array = party_rune_names()
	for e in p.get("offer", []):
		var entry: Dictionary = e
		var i := int(entry.get("hero", -1))
		if i < 0 or i >= party.size():
			continue
		var m: Dictionary = party[i]
		if entry.has("name"):
			if owned_ability_names(m).has(String(entry["name"])):
				continue
			# feat/shared-mechanics — the access gate at the answer as at the roll (FD §1): a pick an older build rolled is re-asked.
			if not Classes.access_ok(String(entry["name"])):
				continue
		else:
			var rune: Dictionary = entry.get("rune", {})
			if rune.is_empty() or Runes.is_retired(String(rune.get("id", ""))):
				continue
			if not Runes.access_ok(String(rune.get("id", "")), String(m.get("key", ""))):
				continue
			var nm := String(rune.get("name", ""))
			if Runes.owned_names(m, held_names).has(nm):
				continue
			var held_ids: Array = (m.get("engines", []) as Array).map(func(r): return String((r as Dictionary).get("id", "")))
			if held_ids.has(String(rune.get("id", ""))):
				continue
			if bool(entry.get("core", false)) and engines_worn(m) >= ENGINE_SLOTS:
				continue
		out.append(entry)
	return out


# The core (engine id) entry `entry` waits on now — "" when it waits on none. Read live, so equipping the core clears it.
func party_pick_needs(entry: Dictionary) -> String:
	var i := int(entry.get("hero", -1))
	if i < 0 or i >= party.size() or bool(entry.get("core", false)):
		return ""
	var held: Array = held_engines(party[i])
	if entry.has("name"):
		return card_waits_on(String(entry["name"]), held)
	var id := String((entry.get("rune", {}) as Dictionary).get("id", ""))
	var eng := Runes.engine_read(id)
	return eng if eng != "" and not held.has(eng) else ""


# The label the screen draws on such an entry: `Needs: Berserker core`.
func party_pick_needs_label(entry: Dictionary) -> String:
	var eng := party_pick_needs(entry)
	return "" if eng == "" else "Needs: %s core" % Runes.core_name(eng)


# feat/shared-mechanics (the designer, 23 Dec: *label payoffs instead of hiding them*) — the shared mechanic a payoff rune entry
# waits on: one nobody here builds (`party_builds`), or "". Read live, so seating a builder clears it.
func party_pick_waits_on_mechanic(entry: Dictionary) -> String:
	if entry.has("name") or bool(entry.get("core", false)):
		return ""
	var id := String((entry.get("rune", {}) as Dictionary).get("id", ""))
	return "" if Runes.mechanic_ok(id, party_builds()) else Runes.mechanic_read(id)


# THE ONE LABEL a pick's entry carries: the core it waits on, else the builder — `Needs: a Bleed builder`.
func party_pick_waits_label(entry: Dictionary) -> String:
	var core := party_pick_needs_label(entry)
	if core != "":
		return core
	var m := party_pick_waits_on_mechanic(entry)
	return "" if m == "" else "Needs: a %s builder" % String(Classes.MECHANICS.get(m, m))


# Take entry `k` of pick `serial`. A card at the cap benches `bench` (an earned card, kept in the pool). A rune is worn when
# a slot of its kind is free — a core rune in a free core slot (§3) — and held otherwise. Returns `{refused}` or what was
# taken: `{hero, name}` or `{hero, rune, landed}`.
func take_party_pick(serial: int, k: int, bench := "") -> Dictionary:
	var p := party_pick(serial)
	if p.is_empty():
		return {"refused": "no such pick is owed"}
	var offer: Array = p.get("offer", [])
	if k < 0 or k >= offer.size():
		return {"refused": "that is not in the offer"}
	var entry: Dictionary = offer[k]
	if not party_pick_choice(serial).any(func(e): return is_same(e, entry)):
		return {"refused": "that can no longer be taken"}
	var i := int(entry["hero"])
	var m: Dictionary = party[i]
	if entry.has("name"):
		var card := String(entry["name"])
		if ability_slots_full(m):
			if bench == "":
				return {"refused": "the kit is full — name an ability to bench"}
			if not unequip_earned_ability(m, bench):
				return {"refused": "%s cannot be benched" % bench}
		hold_ability(m, card, true)
		party_picks.erase(p)
		return {"hero": i, "name": card}
	var rune: Dictionary = (entry["rune"] as Dictionary).duplicate(true)
	rune["equipped"] = true
	var landed: String = hold_rune(m, rune)
	party_picks.erase(p)
	return {"hero": i, "rune": rune, "landed": landed}


# Pass on pick `serial`: every entry goes back to the pool, and nothing is refused.
func pass_party_pick(serial: int) -> bool:
	var p := party_pick(serial)
	if p.is_empty():
		return false
	party_picks.erase(p)
	return true


# ══ BATCH IB §1 — THE PICKS A HERO CARRIES TO THE MAP, IN THE ORDER HE EARNED THEM ═══
#
# **FOUR KINDS OF PICK ARE ROLLED AT ONE MOMENT AND ANSWERED ON THE MAP**: the draft
# (an elite, an event), the rune cache (an elite's spoils, a bargain), the zone boss's
# ability and the mini-boss's upgrade. Each is a counter and a queue of offers on the
# member, answered oldest first; nothing recorded which came first ACROSS kinds and
# heroes, and the map opens them in that order when the party arrives
# (`map_screen._begin_arrival`).
#
# **THE ORDER IS A SERIAL STAMPED ON A PICK AS IT IS EARNED** — one count over the
# party, the newest plus one — kept per kind on the member (`pick_serials`). It is an
# order and nothing more: the counters stay the truth of what is owed, so
# `pending_picks` keeps the newest `owed` serials of each kind (a pick is answered
# oldest first) and gives an owed pick with no serial — a save written before IB, a
# fixture that set a counter by hand — serial 0, which sorts it first. **It rides the
# member, which the save carries whole**, so an older build reads past it and writes
# it back: no key is written away, and no version moved (IA §0.2's principle).
const PICK_KINDS := ["draft", "rune", "ability", "upgrade"]
const PICK_OWED := {"draft": "draft_picks_owed", "rune": "rune_picks_owed",
	"ability": "bm_picks_owed", "upgrade": "up_picks_owed"}


func pick_owed(member: Dictionary, kind: String) -> int:
	return int(member.get(String(PICK_OWED.get(kind, "")), 0))


# Called by every door that awards a pick, BEFORE its counter rises.
#
# **BATCH ID §1 — `source` IS KEPT BESIDE THE SERIAL** (`pick_sources`, the serial's text
# its key), because the hero's screen labels an offer with the door it came from and a draft
# has two. A serial the counters no longer reach takes its source with it, so the record
# holds only what is owed. It rides the member, as the serial does: no version moved.
func note_pick_earned(member: Dictionary, kind: String, source := "") -> void:
	var serials: Dictionary = member.get("pick_serials", {})
	var mine: Array = serials.get(kind, [])
	mine = mine.slice(maxi(0, mine.size() - pick_owed(member, kind)))
	var top := 0
	for m in party:
		var ms: Dictionary = (m as Dictionary).get("pick_serials", {})
		for k in ms:
			for s in ms[k]:
				top = maxi(top, int(s))
	mine.append(top + 1)
	serials[kind] = mine
	member["pick_serials"] = serials
	var sources: Dictionary = member.get("pick_sources", {})
	var live := {}
	for k in serials:
		for s in serials[k]:
			live[str(int(s))] = true
	for key in sources.keys():
		if not live.has(String(key)):
			sources.erase(key)
	if source != "":
		sources[str(top + 1)] = source
	if not sources.is_empty() or member.has("pick_sources"):
		member["pick_sources"] = sources


# **BATCH ID §1 — WHERE THE PICK OF `kind` THE SCREEN SHOWS CAME FROM**: the oldest owed,
# which is the head of its queue. "" when the record cannot say — a pick stamped by a build
# before ID, or one a fixture set by hand (fewer serials than picks owed: the unstamped are
# the oldest, IB's own reading) — and the screen then names both of a draft's doors.
func pick_source(member: Dictionary, kind: String) -> String:
	var owed := pick_owed(member, kind)
	if owed <= 0:
		return ""
	var mine: Array = (member.get("pick_serials", {}) as Dictionary).get(kind, [])
	if mine.size() < owed:
		return ""
	mine = mine.slice(mine.size() - owed)
	return String((member.get("pick_sources", {}) as Dictionary).get(str(int(mine[0])), ""))


# Every pick owed, oldest first: `{hero, kind, serial}`.
func pending_picks() -> Array:
	var out: Array = []
	for i in party.size():
		var m: Dictionary = party[i]
		var serials: Dictionary = m.get("pick_serials", {})
		for k in PICK_KINDS.size():
			var kind: String = PICK_KINDS[k]
			var owed := pick_owed(m, kind)
			if owed <= 0:
				continue
			var mine: Array = serials.get(kind, [])
			mine = mine.slice(maxi(0, mine.size() - owed))
			for _n in owed - mine.size():
				out.append({"hero": i, "kind": kind, "serial": 0, "order": k})
			for s in mine:
				out.append({"hero": i, "kind": kind, "serial": int(s), "order": k})
	out.sort_custom(_earned_before)
	return out


static func _earned_before(a: Dictionary, b: Dictionary) -> bool:
	if int(a["serial"]) != int(b["serial"]):
		return int(a["serial"]) < int(b["serial"])
	if int(a["hero"]) != int(b["hero"]):
		return int(a["hero"]) < int(b["hero"])
	return int(a["order"]) < int(b["order"])


# The one door a rune cache's pick is queued through — the elite's spoils and the
# bargain's reward both, so neither can forget the order.
func queue_rune_pick(member: Dictionary, candidates: Array) -> void:
	note_pick_earned(member, "rune")
	member["rune_candidates"] = member.get("rune_candidates", []) + [candidates]
	member["rune_picks_owed"] = int(member.get("rune_picks_owed", 0)) + 1


func owed_draft_picks() -> int:
	var n := 0
	for member in party:
		n += int(member.get("draft_picks_owed", 0))
	return n


# ══ BATCH HE §3 — THE DRAFT'S ANSWER, RE-ASKED ═════════════════════════════
#
# **WHAT THE PARTY DRAFT SCREEN DRAWS AND WHAT `take_draft_ability` TAKES ARE ONE
# LIST**: the head triple, less what the hero now owns and what the card gate
# withholds from the engines he now has slotted (`Classes.offerable`, both
# halves). **IT FILTERS AND WRITES NOTHING BACK** — GV's rule for a state the
# player can undo: unslotting an engine is one press from being undone, so the
# withheld card stays in `draft_candidates` and returns the moment the engine
# does. Nothing is drawn, so it is not a reroll (BATCH X's rule). A card he owns
# can only leave (his pool never shrinks), and it is filtered here too, for FE's
# reason: a name the answer refuses must not be a button the screen draws — two
# triples queued before either is answered can share a card, and taking it from
# the first left it a dead button in the second.
func draft_choice(member: Dictionary) -> Array:
	var queue: Array = member.get("draft_candidates", [])
	if queue.is_empty():
		return []
	var owned: Array = owned_ability_names(member)
	var fresh: Array = (queue[0] as Array).filter(func(n): return not owned.has(String(n)))
	return Classes.offerable(fresh, held_engines(member))


# The head triple's names `draft_choice` holds back, for the screen's sentence.
func draft_choice_withheld(member: Dictionary) -> Array:
	var queue: Array = member.get("draft_candidates", [])
	if queue.is_empty():
		return []
	var live: Array = draft_choice(member)
	var out: Array = []
	for c in queue[0]:
		if not live.has(String(c)):
			out.append(String(c))
	return out


# Why `draft_choice` holds `name` back — the refusal `take_draft_ability` returns
# and the clause the screen prints — in the rune cache's and the zone boss's
# words: an engine to EQUIP, or a dismisser to UNEQUIP.
func draft_withheld_reason(member: Dictionary, name: String) -> String:
	if owned_ability_names(member).has(name):
		return "already known"
	var held: Array = held_engines(member)
	var eng := Classes.engine_read(name)
	if eng != "" and not held.has(eng):
		return "%s waits on %s being equipped" % [name, Runes.cards_wait_on([name])]
	if Classes.pet_withholds(name, held):
		return "%s needs a companion, which the %s dismisses" % [name,
			Runes.dismisser_name(held)]
	return ""


# TAKE ONE. At the cap this is take-one-AND-BENCH-ONE: the caller names the
# earned ability the incoming card displaces from the LOADOUT, and a name that
# is not an EARNED ability is refused outright — a protected ability can never
# be named here. **BATCH EG §2: THE BENCHED CARD IS KEPT.** It stays in the
# pool, it is swappable back on the map screen, and it does not enter the
# no-return ledger. The shape of the take is deliberately unchanged — at the
# cap you still choose — because the complaint the batch answers is that the
# choice was PERMANENT, not that it existed.
# Returns "" on success, or the reason it was refused.
#
# **BATCH HE §3 — IT RE-ASKS THE GATE AT THE PICK (ruled).** The triple is rolled
# at the elite through `Classes.offerable` and answered on the party draft
# screen, and the pouch can unslot an engine in between — so a Guard Change
# rolled while the Stances were slotted was handed over after they left (HD drove
# it), and then sat out or half-worked. The rune cache and the zone boss re-ask
# at the answer; this door did not. **FD's shape — roll at the drop, answer later
# — at the one door that never got the fix.** It asks `draft_choice`, the list
# the screen draws its buttons from, so a withheld card is refused here and is
# never a button there.
func take_draft_ability(member: Dictionary, name: String,
		bench_name := "") -> String:
	if int(member.get("draft_picks_owed", 0)) < 1:
		return "no pick is owed"
	var queue: Array = member.get("draft_candidates", [])
	if queue.is_empty() or not queue[0].has(name):
		return "that card is not in the offer"
	if owned_ability_names(member).has(name):
		return "already known"
	if not draft_choice(member).has(name):
		var held_why := draft_withheld_reason(member, name)
		return held_why if held_why != "" else "that card is held back"
	if ability_slots_full(member):
		if bench_name == "":
			return "the kit is full — name an ability to bench"
		if not unequip_earned_ability(member, bench_name):
			return "%s cannot be benched" % bench_name
	queue.pop_front()
	member["draft_candidates"] = queue
	hold_ability(member, name, true)
	member["draft_picks_owed"] = int(member.get("draft_picks_owed", 0)) - 1
	return ""


# DECLINING IS ALWAYS ALLOWED, at any point, full or not. A settled kit is a
# legitimate end state, and being forced to churn would make a good build worse
# as the run goes on. **feat/party-picks: it refuses nothing now** — the offer is cleared and its cards go back to the
# pool (the ledger is retired). What follows was the old reason: the WHOLE offer was refused, not just one card of it —
# otherwise the next offer keeps re-presenting exactly what was just turned
# down, which is the rule's stated reason for existing.
func decline_draft(member: Dictionary) -> bool:
	if int(member.get("draft_picks_owed", 0)) < 1:
		return false
	var queue: Array = member.get("draft_candidates", [])
	if not queue.is_empty():
		queue.pop_front()
		member["draft_candidates"] = queue
	member["draft_picks_owed"] = int(member.get("draft_picks_owed", 0)) - 1
	return true


# THE MERCHANT'S PRICE, by zone — the third pick source (§3) until FD §1
# withdrew it; kept with no game caller. Sits below the
# blacksmith's [150, 225, 300] on purpose: the smith buys a permanent upgrade
# to something you already hold, and BK measured it converting 41-47% of ALL
# run income. An ability is the cheaper, more frequent question.
const DRAFT_PRICES := [120, 180, 240]


func draft_price() -> int:
	var base: int = DRAFT_PRICES[clampi(zone_idx, 0, DRAFT_PRICES.size() - 1)]
	return maxi(int(round(base * (1.0 - relic_add("shop_discount")))), 1)


# BATCH IW §0.3 — A FLAG THAT CHANGES WHAT A RUN CONTAINS IS THE SIM's (the designer's): a player chooses
# his party and his build, never his zones, so the flag is read by a run sim only, beside the run
# sim's other arms (`runes_mode`, `rune_econ`, `rune_power`).
# BATCH JS §1 — THE DRAW IS THE GAME's, NOT THE FLAG's (JS's ruling 1): a player's run draws its zones, and so does a sim,
# which plays the player's game; since JX §1 every run draws three different zones of the four;
# the flag's one arm left is a sim's `DOD_ZONE_ROTATION=0`, which holds it to the order's first three zones (JX §1).
func rotation_enabled() -> bool:
	return not (sim_run and OS.get_environment("DOD_ZONE_ROTATION") == "0")


# BATCH JX §1 — THREE DIFFERENT ZONES, ONE A STAGE, OUT OF ALL FOUR: each stage draws among the zones not yet drawn (four, then
# three, then two) — three dice, as the per-stage pools spent before, so every later roll keeps its place in the stream — unless
# a sim's flag holds the order's first three.
func draw_zones() -> void:
	zone_draw = []
	var left: Array = ZONE_ORDER.duplicate()
	for slot in SLOT_COUNT:
		var z: String = left.pick_random() if rotation_enabled() else left[0]
		left.erase(z)
		zone_draw.append(z)


func current_zone_id() -> String:
	if zone_draw.is_empty():
		draw_zones()
	return zone_draw[clampi(zone_idx, 0, SLOT_COUNT - 1)]


func next_zone_name() -> String:
	if zone_idx + 1 >= SLOT_COUNT:
		return ""
	return ZONE_DEFS[zone_draw[zone_idx + 1]]["name"]


# The enemy pool this zone fields: its one roster, at whichever stage it stands (JX §1).
func active_roster() -> int:
	return int(ZONE_DEFS[current_zone_id()]["roster"])


func boss_kind() -> String:
	return ZONE_DEFS[current_zone_id()]["boss"]


func _enter_zone() -> void:
	zone_name = ZONE_DEFS[current_zone_id()]["name"]


func has_next_zone() -> bool:
	return zone_idx < SLOT_COUNT - 1


# BATCH JE §0.2 — THE REWARD FOR CLEANSING A ZONE, AND ALL THREE PAY IT (JE §0.2, the designer's). The third zone's boss has
# no zone after it, and `advance_zone` runs only while one follows: that condition, not a design, carried a hero onto the
# end boss at the floor. The mark goes with the wound: restored whole, a hero left down has nothing left for the Cairn.
func restore_party() -> void:
	for member in party:
		member["hp"] = member["max_hp"]
		member["mana"] = member["max_mana"]
		member.erase(BattleUnit.FELL_LAST_FIGHT)


# The way out of a zone boss's card: the card's button, the sim and a resume all come through here, so a quit on the
# third boss's card cannot duck the restore. It restores what is already whole if a resume comes through twice.
func leave_zone_boss() -> void:
	if has_next_zone():
		advance_zone()
	else:
		restore_party()


# DEBUG — A TESTER's WAY TO A ZONE (after JS, for the designer's playtest; JX §1's shape): the stage the party stands in takes
# `zone_id` and begins again in it — a new map, the party at its start, the boss the zone's own — and a later stage the draw
# had given it takes the zone it replaced, so no zone stands twice ahead of the party. The party is not restored: nothing is
# won. Returns whether the zone the party stands in changed. Reached only through the map's debug dispatch, which marks the
# run (`debug_used`) and names the action to the readout before it runs. The stage the party stands in is the one
# `current_zone_id` reads — `zone_idx` clamped to the run — so a run whose index ran past the last zone (the debug advance did
# that until it learned to stop) is put back on its last stage when the zone begins.
func debug_force_zone(zone_id: String) -> bool:
	if not ZONE_DEFS.has(zone_id):
		return false
	if zone_draw.is_empty():
		draw_zones()
	var at := clampi(zone_idx, 0, SLOT_COUNT - 1)
	var was := String(zone_draw[at])
	if was == zone_id:
		return false
	for slot in range(at + 1, SLOT_COUNT):
		if String(zone_draw[slot]) == zone_id:
			zone_draw[slot] = was
	zone_draw[at] = zone_id
	zone_idx = at
	_enter_zone()
	slot_idx = -1
	node_idx = 0
	encounter = {}
	pending_modifier = ""
	pending_reward = {}
	pending_shop = false
	_generate_map()
	return true


# Move to the next zone: fresh map, path reset; the party is fully
# restored as a reward for cleansing the zone.
# BATCH JW §0 — AND IT ASKS FOR A NEXT ZONE ITSELF. Every caller asks `has_next_zone` first (`check_jw` §5 derives them), and
# a caller that did not would have run the index off the run — the debug advance did, before it learned to ask (JT §0). At the last
# zone nothing moves: the index, the map and the zone's name stand, and the warning names the mistake.
func advance_zone() -> void:
	if not has_next_zone():
		push_warning("Run.advance_zone: zone %d of %d is the last — there is no next zone, and nothing moved." % [
			zone_idx + 1, SLOT_COUNT])
		return
	zone_idx += 1
	_enter_zone()
	slot_idx = -1
	node_idx = 0
	encounter = {}
	pending_modifier = ""
	pending_reward = {}
	pending_shop = false
	restore_party()
	_generate_map()


# ---------- persistence (saved after every completed node) ----------

func save_run() -> void:
	if not active or sim_run:
		return
	# BATCH HL §5 — THE CEILING'S TEETH, and they come before the file is opened:
	# `FileAccess.open(... WRITE)` truncates it. A save from a newer build is on
	# disk, so nothing is written — Profile's `_save()`, one file over.
	if run_save_newer():
		push_warning("Run: NOT saving — %s holds a run saved by a newer build (version %d); this build reads %d to %d." % [
			save_path, save_refused_version, MIN_SAVE_VERSION, SAVE_VERSION])
		return
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	# v2 (Batch 38): + seen_events, zone_draw. v3 (Batch Y): + difficulty.
	# v4 (Batch Z): + tally (the run ledger). v5 (Batch AC): + debug_used
	# (the honesty flag). v6 (Batch AI): the ROW tree — members carry
	# talent_flex and no talent_order, and anything older has its tree wiped
	# and its points re-issued on load (_migrate_trees). Loading stays
	# tolerant of the older saves load_run admits, via .get
	# defaults — never drop player state silently.
	# v7 (Batch AN): the LINE. v8 (BATCH BK): THE LATTICE. `map[slot]` is an
	# ARRAY of nodes and the position is the PAIR (slot_idx, node_idx), so a
	# v7 save's flat 12-slot line indexes into a structure that is not there.
	# Refused and cleared on load, for the same reason AN refused pre-v7 and
	# AI refused ranked purchases: the migration would have to INVENT a row
	# the party never stood in and a set of edges they never had, on a map
	# generated after the fact. A wipe that says so beats that.
	# v9 (BATCH BL §2): the recap's new ledgers — dealt-by-ability, taken-by-
	# source, taken totals, killing blows, and the final-battle copy of all
	# four. TOLERANT, unlike the v8 refusal above: these are counters, not
	# structure, so a v8 save loaded and simply started them mid-run at zero
	# until v10 refused it. A
	# recap that begins counting halfway through a resumed run is a smaller lie
	# than a wiped run, which is the test v8 failed and this one passes.
	# v10 (BATCH BM): talents are META now. `party[i]["talents"]` is the
	# EQUIPPED loadout copied off Profile at the awakening and locked for the
	# run — the same {id: 1} shape, but nothing in a run writes it any more,
	# and `talent_points` / `talent_flex` are gone from the member entirely.
	# The map gained a SEVENTEENTH slot in the final zone (the end boss), so a
	# v9 save's final-zone map has no position to walk onto after its boss.
	# REFUSED AND CLEARED on load, for the same reason BK refused pre-v8: the
	# migration would have to invent a slot the party never stood in, and a
	# wipe that says so beats that.
	# v11 (BATCH CT): the pouch is SLOTTED and `items` is the slot list — a key
	# present at count 0 is a HELD, EMPTY slot, which is a state no earlier save
	# could contain. TOLERANT, not refused: a v10 save's `items` is a legal slot
	# list already (every key it holds is a type the party owns), and if it holds
	# MORE keys than the zone's slot cap allows, the pouch is simply over
	# capacity until the player discards or sells one. That is a state the UI
	# renders honestly and the player can leave, so it beats wiping the run. The
	# only genuinely new field is `pending_item_offers`, which a v10 save has
	# none of and correctly loads empty.
	# v12 (BATCH EG): the ability slot cap is a LADDER and the loadout is a
	# subset of the pool. Two new pieces of state, and BOTH ARE TOLERANT — the
	# refusal threshold below is untouched at 10 and this version needs none of
	# its own.
	#   * `zone_bosses_cleared` (here). A v11 save has none, and the default is
	#     NOT zero: it is `zone_idx`, which is the correct count for every save
	#     except one written in the window between the third ZONE boss and the
	#     end boss. Defaulting to zero would silently take a resumed zone-3 run
	#     back to a cap of seven; defaulting to `zone_idx` is right for both
	#     earlier zones and one rung low for that last window, which loses a
	#     slot rather than three. **THE CAP ONLY EVER RISES, SO NO TOLERATED
	#     DEFAULT CAN PUT A HERO OVER IT** — seven is the ladder's floor and
	#     every v11 kit was built against seven.
	#   * `bm_equipped`, per member. It rides the member dict exactly as
	#     `draft_refused` has since BO, so it is saved and loaded with the party
	#     and needs no key here. A member without it reads its whole pool as its
	#     loadout, which is what a v11 member meant.
	# v13 (BATCH GF): THE STEP THE PARTY HAS TAKEN AND NOT FINISHED. `encounter`
	# (the warband stepped onto, the bargain rolled for it as `offer`, the one
	# taken as `bargain`, and `resolved` once the fight is won),
	# `pending_modifier`, `pending_reward` and `pending_event`. None was saved,
	# and the save `_on_node_pressed` writes as the party steps onto a node
	# already carries the step, so a quit anywhere between that save and the
	# fight's end — at the bargain, mid-fight, through the battle's own Exit to
	# Main Menu — resumed PAST the fight, and at a zone boss onto a board with
	# nothing left on it. TOLERANT, like v11 and v12: a v12 save carries no
	# record, loads exactly as a v12 build loaded it, and the refusal threshold
	# below does not move. **An older build reading a v13 save ignores the four
	# keys and loses only the record** — the defect it already has — so this
	# version needs no ceiling of the kind `Profile` carries; the first run-save
	# change an older build could misread destructively is the one that does.
	# BATCH GH MOVED NO VERSION. A fight now writes the party's losses while it
	# runs, into fields this version already carries — a member's `hp` (0 for a
	# hero who fell), its `mana`, and `items` — plus one member key,
	# `companions_standing`, which rides the party dict the way `bm_equipped` and
	# FK's two banks do. A GF build reading such a save restarts a fallen hero at
	# 1 HP and fields no beast, which is a softer restart and not a misreading.
	# v14 (BATCH HK §2): THE BAG. `rune_bag` (every rune the party holds that nobody
	# wears), `crest` (the party slot, `party_runes`, saved under its screen name
	# because "party" is retired from every string a sweep reads — DM §3) and
	# `pending_rune_drops` (runes waiting on a no-room row) — three run-level
	# keys, which is why a version moves where
	# GK's engines and GH's losses, riding the party dict, moved none. TOLERANT, like
	# v11–v13, and the refusal threshold below does not move: a v13 save loads with an
	# empty bag and an empty slot, and **`_bag_the_unworn` then moves every rune a hero
	# held and did not wear into the bag** — his unequipped pouch runes and his
	# unslotted engine runes — **and touches nothing he wears**, so a run in progress
	# comes back wearing exactly what it wore. The bag may open over its twenty: the
	# migration drops nothing, and the cap binds at intake from then on.
	# **AND THIS IS THE FIRST RUN-SAVE CHANGE AN OLDER BUILD MISREADS DESTRUCTIVELY**,
	# which the v13 paragraph above said would be the one that needs a ceiling: a v13
	# build reading a v14 save ignores the three keys, and its next save writes the
	# bag away. **No ceiling is written here** — the brief ruled that the existing
	# refusal path is followed and none invented, and a ceiling in this build could
	# only ever refuse a LATER build's save, never protect this one from an older
	# build. It is reported (`docs/reports/HK.md` §2) for the designer to rule.
	# **BATCH HL §5 — THE DESIGNER RULED THE CEILING AND IT IS BUILT** (`SAVE_VERSION`,
	# `run_save_newer`, below `has_save`): this build refuses a save a newer build
	# wrote, and neither writes nor deletes it while it is there. **It protects from
	# the NEXT version bump onward, and not from the hazard above**: an HJ or HK build
	# has no ceiling to refuse this save with, so an older build must not open it.
	# v15 (BATCH HR §1): THE BAG SPLITS. A class rune and a core rune are held on their
	# hero again — unworn in his `runes` and `engines`, which ride the party dict — and
	# `rune_bag` holds crest runes only. **The keys are v14's; what they MEAN moved**, and
	# that is why the version moves: a v14 build reading this save would find runes
	# unworn on a hero, which its `_bag_the_unworn` moves back into a bag of twenty —
	# so it is HL's ceiling this change is guarded by, not the keys. **A v14 save is
	# not refused**: `_hand_out_the_bag` gives each class rune in its bag to the hero
	# of its class, unworn, on load. The floor does not move.
	# **BATCH KB — v16** (the designer's renames and conversion): the kit card Ministration became Heal and Holy's
	# Heal became Greater Heal, so the name *Heal* means a different card on each side of 16; and the Tracker and the
	# Skirmisher became ordinary runes while Volley and the Ambusher took their core slots. A v15 build reading a v16
	# save would drop the two new cores and blank the two ordinary payloads — a key it would write away, so HL's
	# ceiling guards it. **A v15 save is not refused**: its cards are read by the names v16 gave them
	# (`RENAMED_CARDS_BY_VERSION`), and a rune whose engine field today's definition does not carry is rebuilt and,
	# if it is no core now, moved to its hero's ordinary runes (`_reseat_former_cores`). The floor does not move.
	file.store_var({
		"version": SAVE_VERSION, "party": party, "items": items, "gold": gold,
		"rune_bag": rune_bag, "crest": party_runes,
		"pending_rune_drops": pending_rune_drops,
		"encounter": encounter, "pending_modifier": pending_modifier,
		"pending_reward": pending_reward, "pending_event": pending_event,
		"zone_bosses_cleared": zone_bosses_cleared,
		"pending_item_offers": pending_item_offers,
		"tally": tally, "debug_used": debug_used,
		"difficulty": difficulty,
		"zone_idx": zone_idx, "zone_name": zone_name, "zone_draw": zone_draw,
		"slot_idx": slot_idx, "node_idx": node_idx, "seen_events": seen_events,
		"pending_shop": pending_shop, "specs_chosen": specs_chosen,
		"active_relics": active_relics, "relic_holders": relic_holders, "map": map,
		"combat_wins": combat_wins,
		"decay": decay, "decay_ward_slot": decay_ward_slot,
		"run_flags": run_flags, "scheduled_events": scheduled_events,
		"events_due": events_due, "event_state": event_state, "event_fight": event_fight,
		"fight_mods": fight_mods, "fight_mod_seq": fight_mod_seq, "run_track": run_track,
		"debts": debts, "debt_seq": debt_seq,
		"trades_made": trades_made, "pending_trade": pending_trade,
		"shared_picks": party_picks,
		"oath": oath,
	}, true)


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


# ══ BATCH HL §5 — THE RUN SAVE GETS A CEILING (ruled) ═══════════════════════
#
# **`Profile`'s SHAPE, WHICH FQ AUTHORED FOR EXACTLY THIS** (`profile.gd`, its
# ceiling block): a save written by a NEWER build is REFUSED — not loaded, not
# written over, and NOT DELETED. `save_run` and `clear_save` are no-ops while one
# is on disk, and `new_run` clears through `clear_save`, so starting a new game
# cannot delete it either; the main menu says why Continue is dark. **FQ's
# distinction holds**: a refused run save is one run, where a refused profile is
# every run ever finished — and a run save is still not deleted, because the build
# that wrote it can read it.
#
# **THE FLOOR IS A DIFFERENT QUESTION AND DOES NOT MOVE.** A save older than
# `MIN_SAVE_VERSION` (10: BK's lattice and BM's seventeenth slot) describes a board
# this build cannot walk, and it is still refused AND cleared in `load_run`. A
# NEWER save describes a run this build might misread; refusing it keeps it whole
# for the build that wrote it.
#
# **IT IS READ OFF THE DISK AT EVERY WRITE, NOT CACHED**: the file is what the
# ceiling protects, a check that trusted a cached answer could be stale by the
# time it mattered, and one read beside a write costs next to nothing.
# **BATCH KD — v17: THE RELICS' HOLDERS** (`relic_holders`). Without the bump a v16 build would read the save, keep every
# key it knows and write the holders away on its next save — the destructive case a bump is for (IB §0.2); with it, a v16
# build refuses the save and keeps it (HL §5). A v16 save loads here with its held relics owed. The floor does not move.
# **BATCH LC — v18: THE DECAY** (`decay`, `decay_ward_slot`). A v17 build would read the save and write the clock away on its
# next save — a key an older build drops, the case a bump is for (IB §0.2). A v17 save loads here at 0, unwarded. The floor
# does not move.
# **THE EVENT ENGINE — v19: THE RUN's FLAGS, ITS RETURNING EVENTS AND THE EVENT IN PROGRESS** (`run_flags`,
# `scheduled_events`, `events_due`, `event_state`). A v18 build would write all four away on its next save — a key an older
# build drops (IB §0.2). A v18 save loads here with none of them: no flags, nothing scheduled, and an event it was in the
# middle of opened again on its first page. The floor does not move. (And `event_fight`, the event a fight interrupted.)
# **feat/fight-modifiers — v20: THE FIGHT MODIFIERS EVENTS LAY AND THE RUN's TRACKING** (`fight_mods`, `fight_mod_seq`,
# `run_track`). A v19 build would write all three away on its next save — a key an older build drops (IB §0.2). A v19 save
# loads here with none: no modifier laid, every count at 0. The floor does not move.
# **feat/event-debt-taker — v21: THE RUN's OPEN DEBTS** (`debts`, `debt_seq`). A v20 build would write them away on its next
# save — a key an older build drops (IB §0.2). A v20 save loads here with no debt open. The floor does not move.
# **feat/party-picks — v22: THE HEROES' PICKS** (`party_picks`, saved as `shared_picks`). A v21 build would write them away
# on its next save — a key an older build drops (IB §0.2). An older save loads here with none queued; a per-hero pick it
# carries is still answered on its hero's row. The floor does not move.
# **feat/event-oath-stone — v23: THE OATH** (`oath`). A v22 build would write the oath away on its next save — a key an older
# build drops (IB §0.2). An older save loads here with no oath sworn. The floor does not move.
# **BATCH MA — v24: TRADE IN** (`trades_made`, `pending_trade`). A v23 build would write both away on its next save — a key an
# older build drops (IB §0.2). An older save loads here with no trade made; its map's fights carry no reward and pay gold, as
# they did. The floor does not move.
const SAVE_VERSION := 24
# The floor, for the refusal's sentence. `load_run` reads it as the literal
# `save_version < 10`, which three gates pin as it stands (`test_batch_bk`,
# `test_batch_bm`, `check_hk`); the two are the same number and neither moved.
const MIN_SAVE_VERSION := 10
var save_refused := false
var save_refused_version := 0


# True, and the refusal recorded, when the save on disk was written by a newer
# build; false for no save, an unreadable one, or one this build reads.
func run_save_newer() -> bool:
	save_refused = false
	save_refused_version = 0
	if not FileAccess.file_exists(save_path):
		return false
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return false
	var d: Variant = f.get_var(true)
	var v := int((d as Dictionary).get("version", 0)) if d is Dictionary else 0
	if v > SAVE_VERSION:
		save_refused = true
		save_refused_version = v
	return save_refused


# What the main menu tells the player, in Profile's words: the file, and that
# nothing was changed or deleted. "" when there is no refusal.
func save_refusal_message() -> String:
	if not run_save_newer():
		return ""
	return ("Your saved run could not be read — it was written by a NEWER build than this one (version %d), and this build reads %d to %d.\n"
		+ "NOTHING HAS BEEN CHANGED OR DELETED. The file is left exactly as it was, and this session will not write to it — a run started here is not saved.\n"
		+ "The file is: %s") % [save_refused_version, MIN_SAVE_VERSION, SAVE_VERSION,
			ProjectSettings.globalize_path(save_path)]


func load_run() -> bool:
	if not has_save():
		return false
	var file := FileAccess.open(save_path, FileAccess.READ)
	var data: Variant = file.get_var(true)
	if not (data is Dictionary):
		return false
	var save_version := int(data.get("version", 0))
	# BATCH HL §5 — THE CEILING: a save from a newer build is refused and KEPT.
	if save_version > SAVE_VERSION:
		save_refused = true
		save_refused_version = save_version
		push_warning("Run: REFUSED %s (version %d) — written by a newer build; nothing will be written to it or deleted." % [
			save_path, save_version])
		return false
	# Batch BK and BM: a pre-v10 save describes a board this build cannot render or
	# walk. Refuse it and delete it, rather than half-loading a run whose
	# every "next node" call would index a dictionary that is not there.
	if save_version < 10:
		clear_save()
		return false
	# BATCH IQ §4 — A HERO OF A CLASS THIS BUILD DOES NOT HAVE IS A PARTY IT CANNOT FIELD. Every other
	# key a save brings in that names something gone is dropped where the save is read (below); a hero
	# cannot be dropped and a class cannot be invented, so this save takes the floor's path above. No
	# class has ever been removed: it guards the day one is.
	for m in data["party"]:
		if not (m is Dictionary) or not HERO_BASE.has(String((m as Dictionary).get("key", ""))):
			clear_save()
			return false
	party = data["party"]
	items = data["items"]
	gold = data["gold"]
	zone_idx = data["zone_idx"]
	# BATCH EG §1 — see the version block in `save_run` for why the default is
	# `zone_idx` and not 0.
	zone_bosses_cleared = int(data.get("zone_bosses_cleared", zone_idx))
	zone_name = data["zone_name"]
	zone_draw = data.get("zone_draw", [])
	if zone_draw.is_empty():
		# Saves from before zone rotation ran Forest, Scarlands, Forest (none loads past the v10 floor); a
		# draw-less save takes the order's first three (JX §1).
		for slot in SLOT_COUNT:
			zone_draw.append(ZONE_ORDER[slot])
	slot_idx = int(data["slot_idx"])
	node_idx = int(data.get("node_idx", 0))
	pending_shop = bool(data.get("pending_shop", false))
	specs_chosen = data["specs_chosen"]
	active_relics = data["active_relics"]
	map = data["map"]
	combat_wins = int(data.get("combat_wins", 0))
	difficulty = difficulty_id(String(data.get("difficulty", "wanderer")))
	seen_events = data.get("seen_events", [])
	# Pre-Z saves carry no ledger: start one mid-run rather than crash the
	# summary — its counts just begin at the load point.
	tally = data.get("tally", {})
	if tally.is_empty():
		reset_tally()
	# BATCH BL §2: a v8 save carries a tally with none of the recap's new keys,
	# and the refusal above now stops one before this line. Seed the missing
	# ones rather than refusing the save — every writer above
	# assumes they exist, and a resumed run should lose the recap's history, not
	# the run.
	for k in ["dealt", "taken", "taken_total"]:
		if not (tally.get(k) is Dictionary):
			tally[k] = {}
	if not (tally.get("kills") is Array):
		tally["kills"] = []
	if not (tally.get("final") is Dictionary):
		tally["final"] = {"dealt": {}, "taken": {}, "taken_total": {}, "kills": []}
	# BATCH GK — A MEMBER WRITTEN BEFORE THE ENGINES MOVED holds his spec and no
	# engine rune. TOLERANT, as v11–v13 were, and no version moves: the honest
	# default is the engine that spec carried, slotted — what he was fighting with
	# when the file was written.
	for member in party:
		if not (member as Dictionary).has("engines"):
			member["engines"] = Runes.engine_pouch_for_spec(String(member.get("spec", "")))
			if String(member.get("spec", "")) != "":
				member["awakened"] = true
		# BATCH IQ §4 — A LINEAGE THIS BUILD DOES NOT HAVE is read again off the engines he holds, as
		# `awaken` read it, or he has none: eight readers take `SPEC_INFO[spec]` on trust (the map's
		# card first, every fight's spawn). His engines stay as he wore them.
		var lineage := String(member.get("spec", ""))
		if lineage != "" and not Classes.SPEC_INFO.has(lineage):
			member["spec"] = ""
			for e in member.get("engines", []):
				if e is Dictionary and Classes.SPEC_INFO.has(Classes.engine_spec(String((e as Dictionary).get("engine", "")))):
					member["spec"] = Classes.engine_spec(String((e as Dictionary).get("engine", "")))
					break
	_migrate_trees()
	# A pre-AC (v4) save loaded with the honesty flag false — it predated
	# every tool that could have set it — until the refusal above.
	# The session-scoped toggles are
	# never saved, so a resumed run always resumes with them off.
	debug_used = bool(data.get("debug_used", false))
	debug_summon = false
	debug_free_travel = false
	# BATCH GF — THE STEP IN FLIGHT IS RESTORED, NOT CLEARED. These four lines
	# set it to nothing, and nothing is what told the resume that the fight the
	# party had stepped into was over. A v12 save carries none of them and loads
	# exactly as it always did; `resume_scene` decides what the record means.
	pending_event = String(data.get("pending_event", ""))
	pending_modifier = String(data.get("pending_modifier", ""))
	# BATCH LC — THE DECAY, read with defaults: a v17 save carries neither key and opens at 0, unwarded.
	decay = clampi(int(data.get("decay", 0)), 0, DECAY_MAX)
	decay_ward_slot = int(data.get("decay_ward_slot", -1))
	# THE EVENT ENGINE — read with defaults: a v18 save carries none of the four. `_drop_stale_save_keys` drops what names
	# an event this build does not hold.
	var ee_flags: Variant = data.get("run_flags", {})
	run_flags = ee_flags if ee_flags is Dictionary else {}
	scheduled_events = _array_or_empty(data.get("scheduled_events", []))
	events_due = _array_or_empty(data.get("events_due", []))
	var ee_state: Variant = data.get("event_state", {})
	event_state = ee_state if ee_state is Dictionary else {}
	var ee_fight: Variant = data.get("event_fight", {})
	event_fight = ee_fight if ee_fight is Dictionary else {}
	# feat/fight-modifiers — read with defaults: a v19 save carries none of the three. `_drop_stale_save_keys` drops a
	# modifier whose kind this build does not hold.
	fight_mods = _array_or_empty(data.get("fight_mods", []))
	fight_mod_seq = maxi(int(data.get("fight_mod_seq", 0)), 0)
	var fm_track: Variant = data.get("run_track", {})
	run_track = fm_track if fm_track is Dictionary else {}
	# THE DEBT-TAKER — read with defaults: a v20 save carries no debts.
	debts = _array_or_empty(data.get("debts", [])).filter(func(d): return d is Dictionary and (d as Dictionary).has("uid"))
	debt_seq = maxi(int(data.get("debt_seq", 0)), 0)
	# BATCH MA — read with defaults: a v23 save carries neither. `_pending_trade_door` reads the trade's offer once the renames can.
	trades_made = maxi(int(data.get("trades_made", 0)), 0)
	var ma_trade: Variant = data.get("pending_trade", {})
	pending_trade = ma_trade if ma_trade is Dictionary else {}
	# feat/event-oath-stone — read with a default: a v20 or v21 save carries no oath.
	var os_oath: Variant = data.get("oath", {})
	oath = os_oath if os_oath is Dictionary else {}
	var saved_reward: Variant = data.get("pending_reward", {})
	pending_reward = saved_reward if saved_reward is Dictionary else {}
	var saved_encounter: Variant = data.get("encounter", {})
	encounter = saved_encounter if saved_encounter is Dictionary else {}
	_drop_stale_offer_options()
	# BATCH CT §3: a v10 save has no offers and loads with none, which is right —
	# it was written by a build that could not create one.
	pending_item_offers = data.get("pending_item_offers", [])
	_drop_stale_save_keys()
	# BATCH HK §2 — THE BAG, THE PARTY SLOT AND THE FULL-BAG QUEUE. A v13 save has
	# none of the three and loads with all three empty (the version block in
	# `save_run`).
	rune_bag = _array_or_empty(data.get("rune_bag", []))
	party_runes = _array_or_empty(data.get("crest", []))
	pending_rune_drops = _array_or_empty(data.get("pending_rune_drops", []))
	party_picks = _array_or_empty(data.get("shared_picks", []))
	# BATCH HR §1 — AND THE BAG IS HANDED OUT: every class and core rune in it goes to
	# the hero of its class, unworn. A v15 save's bag holds crest runes only, so on it
	# this is a no-op; a v13 save never had a bag, and its unworn runes stay where it
	# held them — on the hero, which is where an unworn rune lives again.
	load_notes = []
	# BATCH KB — every reader of a saved card's name below reads the save's version (`_card_now`), the bag's door included
	_loaded_save_version = save_version
	_hand_out_the_bag()
	_refresh_rune_names()
	_rebuild_stale_payloads()
	_reseat_former_cores()
	_rename_saved_cards()
	_shared_picks_door()
	_pending_trade_door()
	# BATCH KD — the holders, read with a default: a v16 save carries none, so its held relics are owed and the next map
	# arrival hands them (a load onto the map is one; a save resumed into a fight hands them after it — KD's reading 5).
	# After `load_notes` is cleared, so a dropped entry is said.
	_repair_relic_holders(data.get("relic_holders", {}))
	_loaded_save_version = SAVE_VERSION
	readout = {}
	active = true
	return true


func _array_or_empty(v: Variant) -> Array:
	return v if v is Array else []


# ══ BATCH IQ §4 — A REMOVAL OWES THE SAVE A GUARD, NOT A RE-ASK (the designer's) ══
#
# **A KEY THAT COMES OFF A SAVE IS A KEY THE CODE DID NOT CHOOSE.** A bargain's offer
# is rolled once for its encounter and saved with it (GF), so a save frozen on the offer
# screen carries three modifier ids from the deck it was rolled against — and a removal
# since (Famine and Cruel Order at IO, the Hungering Dark at IP, Dull Edge and Tinderbox at IZ) leaves an id the deck
# no longer holds, which the offer screen read straight into `MODIFIERS`.
# - **An option naming an id the deck does not hold is DROPPED**; the offer is dealt one
#   fewer, and the next save writes the repair back.
# - **An offer left with no option is dropped whole** — the degenerate re-ask, and the one
#   case that needs one: `encounter_offer` rolls it afresh when the screen opens.
# - **No die is spent and nothing is re-rolled otherwise**: a re-roll on load changes what
#   the player was shown while he was looking at it, in a path no seed covers.
# - **The bargain already TAKEN needs nothing**: `battle._active_modifier` asks the deck.
# **It runs where the save is read, and nowhere a key the code chose passes**: an offer
# rolled in this session never meets it, so a typo in the deck still fails loudly at the
# offer screen's read.
func _drop_stale_offer_options() -> void:
	var stored: Variant = encounter.get("offer")
	if not (stored is Array):
		return
	var kept: Array = []
	for option in stored:
		if option is Dictionary and MODIFIERS.has(String((option as Dictionary).get("modifier", ""))):
			kept.append(option)
	if kept.size() == (stored as Array).size():
		return
	if kept.is_empty():
		encounter.erase("offer")
	else:
		encounter["offer"] = kept


# **AND EVERY OTHER KEY THE RUN SAVE BRINGS IN THAT A TABLE IS READ BY (IQ §4's census).** None of
# these can be reached by a save that exists today — no item, zone or event has been removed since
# its field was saved — and each is guarded all the same, because the ruling is about the next
# removal, not the last: an id the table does not hold is dropped where the save is read.
# - `pending_item_offers`, which the map's swap offer reads into `ITEM_INFO` on arrival, and the
#   pouch's own keys, each a slot nothing draws and nothing can empty.
# - `zone_draw`, which four `ZONE_DEFS` reads take on trust (the map's header first): an unknown
#   zone takes the first zone of the order the draw does not hold (JX §1), and the zone's name follows.
# - `pending_event`: an id the event table does not hold opens a screen with no choice and no way
#   out, so it is cleared and the node stays spent.
func _drop_stale_save_keys() -> void:
	# BATCH KL — A RETIRED KIND ON A SAVED MAP OR IN A SAVED ENCOUNTER READS AS ITS STAND-IN (`Enemies.RETIRED`).
	for kl_slot in map:
		for kl_node in kl_slot:
			if kl_node is Dictionary and kl_node.has("enemies"):
				kl_node["enemies"] = (kl_node["enemies"] as Array).map(func(k): return String(Enemies.RETIRED.get(String(k), String(k))))
	if encounter.has("enemies"):
		encounter["enemies"] = (encounter["enemies"] as Array).map(func(k): return String(Enemies.RETIRED.get(String(k), String(k))))
	pending_item_offers = pending_item_offers.filter(func(id): return ITEM_INFO.has(String(id)))
	for id in items.keys():
		if not ITEM_INFO.has(String(id)):
			items.erase(id)
	var reseeded := false
	for slot in mini(zone_draw.size(), SLOT_COUNT):
		if not ZONE_DEFS.has(String(zone_draw[slot])):
			zone_draw[slot] = ZONE_ORDER.filter(func(z): return not zone_draw.has(z))[0]
			reseeded = true
	if reseeded:
		_enter_zone()
	if pending_event != "" and not Events.exists(pending_event):
		pending_event = ""
	# THE EVENT ENGINE — a returning event this build does not hold is dropped, and an event in progress is kept only while
	# it is the pending one and its page still exists (otherwise the screen opens the pending event on its first page).
	scheduled_events = scheduled_events.filter(func(e): return e is Dictionary and Events.exists(String((e as Dictionary).get("event", ""))))
	events_due = events_due.filter(func(e): return Events.exists(String(e)))
	if String(event_state.get("id", "")) != pending_event or pending_event == "" \
			or Events.step_cfg(pending_event, String(event_state.get("step", ""))).is_empty():
		event_state = {}
	if not event_fight.is_empty() and not Events.exists(String(event_fight.get("id", ""))):
		event_fight = {}
	# feat/fight-modifiers — a modifier of a kind this build does not hold is dropped, and a count is a number.
	fight_mods = fight_mods.filter(func(m): return m is Dictionary and FightMods.KINDS.has(String((m as Dictionary).get("mod", ""))))
	for fm_k in run_track.keys():
		run_track[fm_k] = maxi(int(run_track[fm_k]), 0)
	# feat/event-oath-stone — an oath whose event or oath this build does not hold is dropped (its tagged bonuses with it).
	if not oath.is_empty() and Oaths.def(self).is_empty():
		oath = {}
		FightMods.remove(self, {"tag": Oaths.TAG})
	# BATCH LD — a member's lasting wounds: a list of this build's kinds, the oldest first, no longer than the limit.
	for ld_m in party:
		if not (ld_m is Dictionary) or not (ld_m as Dictionary).has(WOUNDS):
			continue
		var ld_w: Variant = ld_m[WOUNDS]
		var ld_keep: Array = []
		if ld_w is Array:
			for ld_k in ld_w:
				if WOUND_KINDS.has(String(ld_k)) and ld_keep.size() < WOUND_LIMIT:
					ld_keep.append(String(ld_k))
		if ld_keep.is_empty():
			ld_m.erase(WOUNDS)
		else:
			ld_m[WOUNDS] = ld_keep


# ══ BATCH HR §1 — THE MIGRATION: THE BAG IS HANDED OUT ════════════════════════
#
# **IT RUNS ON EVERY LOAD BECAUSE IT IS A NO-OP ON A SAVE THIS BUILD WROTE.** A v14
# save's bag holds every rune nobody wore — crest runes and class and core runes
# alike — and since HR a class or core rune lives on its hero. So each one in the bag
# is handed to the hero who can wear it (`holder_index`: his class's scope), unworn,
# onto the list of its kind, in the order the bag held them; a crest rune stays.
# **Nothing worn is touched**, and nothing is dropped, sold or refused: **a hero may
# open over his `HERO_HOLD_CAP`**, and the cap binds at intake from then on (HK's
# rule for the bag, applied to his holding) — the next rune bound for him waits.
#
# **A RUNE NO HERO HERE CAN WEAR IS KEPT, IN THE BAG, AND THE PLAYER IS TOLD.** A
# drop rolls only the party's classes (HK) and the Peddler rolls per hero, so a v14
# bag should never hold one; a save edited by hand or a party that changed shape
# could. It is not destroyed: it stays in the bag (`bag_strays`), where it can be
# sold or dropped, and `load_notes` carries the sentence the map shows on arrival.
# Returns how many runes moved.
#
# (HK's `_bag_the_unworn` ran here and did the reverse — every unworn rune on a hero
# into the bag. It is deleted, not kept beside this: run after it, it would undo it.)
func _hand_out_the_bag() -> int:
	var kept: Array = []
	var moved := 0
	for r in rune_bag:
		var rd: Dictionary = r
		if Runes.is_party_rune(rd):
			kept.append(rd)
			continue
		var hi := -1
		for i in party.size():
			if Runes.wearable_by(rd, party[i]):
				hi = i
				break
		if hi < 0:
			kept.append(rd)
			var ck := Runes.rune_class(rd)
			load_notes.append("%s stays in the bag: no hero here is a %s to hold it. Sell it or drop it." % [
				String(rd.get("name", "")), ck.capitalize() if ck != "" else "match for it"])
			continue
		_put_on_hero(party[hi], rd)
		moved += 1
	rune_bag = kept
	return moved


# **BATCH HL §2 — A RUNE'S NAME IS THE DATA'S, SO A SAVED RUNE TAKES TODAY'S.** An
# instance carries the name it was built with, and the core runes were renamed
# (`(core)` appended, ruled): a run saved before would go on showing and matching
# the old name — the Peddler, the drop and the cache exclude by NAME
# (`party_rune_names`), so an old-named rune in the bag would not keep its
# renamed entry from being rolled again. Every rune in the save whose `id` is an
# authored entry takes that entry's name on load: worn, slotted, in the bag, in the
# crest, waiting on a no-room row, and in a queued cache. GS §3's rule for a rune's
# text (read live, never off the instance), one field over. Nothing else about an
# instance is touched, and no version moves: a name is not structure.
func _refresh_rune_names() -> int:
	var lists: Array = [rune_bag, party_runes, pending_rune_drops]
	for m in party:
		var md: Dictionary = m
		lists.append(md.get("runes", []))
		lists.append(md.get("engines", []))
		for triple in md.get("rune_candidates", []):
			lists.append(triple)
	var renamed := 0
	for lst in lists:
		for r in lst:
			if not (r is Dictionary):
				continue
			var rd: Dictionary = r
			var id := String(rd.get("id", ""))
			if id == "" or not Runes.ids().has(id):
				continue
			var nm := String(Runes.config(id).get("name", ""))
			if nm != "" and String(rd.get("name", "")) != nm:
				rd["name"] = nm
				renamed += 1
	return renamed


# ══ BATCH IS §2 — THE LOAD DOOR's FIVE ANSWERS (the designer's, IS's brief §0.3 and §0.4) ════════════
#
# **A DOOR's WHOLE VALUE IS THAT ITS ANSWERS ARE EXHAUSTIVE**, so the five are one population, named here,
# and every thing a save carries that names the game's content is sorted into one of them where the save
# is read: a card's name by `_card_answer`, a rune by `_rune_answer`. `check_is` §2 holds the five and reds
# on a sixth kind of thing a save can carry that nobody sorted.
const LOAD_DOOR_ANSWERS := {
	"take": "a name today's game has, or a payload whose every field today's definition names — read as it is",
	"translate": "a name the rename map translates — read by today's (IR §2)",
	"drop": "a name the removal map names, a rune today's game defines nowhere, or an id a deal holds that is no core rune now — dropped, its slot freed, and said where the player can see it",
	"keep": "a name in neither map and in no table — kept as saved and said out loud (IR §2: it is evidence)",
	"rebuild": "a payload naming a field today's definition does not name, or an engine today's definition does not carry — rebuilt from today's definition, and said",
}
# The places a save carries a card's name, on each member — the rename map's walk (IR §2), one more
# answer since IS — and the places it carries a rune or a rune's id. The two walks below name exactly these,
# and `check_is` §2 sorts every key a save carries against them, so a new place reds until it is walked.
const LOAD_DOOR_CARD_KEYS := ["bm_abilities", "bm_equipped", "draft_refused", "draft_candidates",
	"bm_candidates", "upgrades", "up_candidates"]
const LOAD_DOOR_RUNE_KEYS := ["runes", "engines", "rune_candidates", "engine_offer"]
var load_dropped_cards: Array = []   # [{hero, card}] — the instruments' record of every drop
var load_rebuilt_runes: Array = []   # [{hero, rune, stale}] — every payload rebuilt, and the paths that were stale
var load_dropped_runes: Array = []   # [{hero, rune}] — every rune today's game defines nowhere


# **A PAYLOAD TODAY's GAME CANNOT READ IS REBUILT FROM TODAY's DEFINITION, AND IT IS DERIVED, NOT MAPPED
# (IS's brief §0.4).** HR §0's rule stands for a payload the game can read — it rides the save as built, so
# the run you resume is the run you were playing, and a rune you took when it was weak does not turn strong
# under you. It never said anything about one the game cannot read: Deepening Hex wrote
# `rune_hex_threshold: 8` until FO renamed the field AND changed what it means (an installed threshold of 8;
# a subtraction of 2 now), so no name map can convert it, and `set()` drops the field — the rune paid
# nothing, in a bag, reported by nobody. **So the door asks today's definition**: a saved payload naming a
# field path `Runes.definition` does not name is rebuilt whole from it (`Runes.payload_fields`, keys and
# never values — a magnitude re-tuned since is not stale), and the rebuild is said where the player reads.
# **That catches the next one with no batch remembering to add a row.** A rune today's game defines nowhere
# is the removed card's case: dropped, and said. **IQ §4's `_drop_stale_payload_fields` stood here and is
# SUPERSEDED, not lost**: it dropped an `add` naming a property a card no longer has, and a property gone
# from `Ability` is gone from today's definition too, so every payload it repaired is stale by this test and
# is rebuilt — the whole payload from today's data, where it kept the rest as built.
func _rebuild_stale_payloads() -> void:
	load_rebuilt_runes = []
	load_dropped_runes = []
	rune_bag = _rebuilt_rune_list(rune_bag, "")
	party_runes = _rebuilt_rune_list(party_runes, "")
	pending_rune_drops = _rebuilt_rune_list(pending_rune_drops, "")
	for m in party:
		var md: Dictionary = m
		var who := nameplate(md)
		for key in ["runes", "engines"]:
			if md.get(key) is Array:
				md[key] = _rebuilt_rune_list(md[key], who)
		if md.get("rune_candidates") is Array:
			var queue: Array = md["rune_candidates"]
			for i in queue.size():
				if queue[i] is Array:
					queue[i] = _rebuilt_rune_list(queue[i], who)
		# The class-selection deal rides the member as engine rune IDS (`deal_engines`, frozen there) and
		# `Runes.build` reads each one on trust: an id today's game defines nowhere is dropped, and the deal
		# is three again the moment it is empty (`deal_engines` deals afresh only when nothing is frozen).
		if md.get("engine_offer") is Array:
			var dealt: Array = []
			for id in md["engine_offer"]:
				if bool(Runes.definition(String(id))["defined"]) and Runes.is_engine_rune(String(id)):
					dealt.append(id)
				elif bool(Runes.definition(String(id))["defined"]):
					# BATCH KB — a core ruled ordinary (the Tracker, the Skirmisher) is no card of this deal now.
					load_dropped_runes.append({"hero": who, "rune": String(id)})
					load_notes.append("%s is no longer a core rune: it leaves the %s's offer." % [
						String(Runes.config(String(id)).get("name", id)), who])
				else:
					load_dropped_runes.append({"hero": who, "rune": String(id)})
					load_notes.append("%s is no longer in the game: it leaves the %s's offer." % [String(id), who])
			md["engine_offer"] = dealt


func _rebuilt_rune_list(runes: Array, who: String) -> Array:
	var out: Array = []
	for r in runes:
		if not (r is Dictionary):
			out.append(r)
			continue
		var rd: Dictionary = r
		match _rune_answer(rd):
			"drop":
				load_dropped_runes.append({"hero": who, "rune": String(rd.get("id", ""))})
				load_notes.append("%s is no longer in the game: it is gone from %s." % [
					String(rd.get("name", rd.get("id", ""))), ("the %s's runes" % who) if who != "" else "the crest"])
				continue
			"rebuild":
				var stale := _stale_paths(rd)
				# BATCH KB — A RUNE WHOSE ENGINE TODAY's DEFINITION DOES NOT CARRY IS REBUILT WHOLE (the engine field with
				# the rest), its slot kept: a core ruled ordinary loses its engine here and leaves the core slot below.
				var rb_id := String(rd.get("id", ""))
				if String(rd.get("engine", "")) != String(Runes.config(rb_id).get("engine", "")):
					stale.append("engine")
					var rb_on := bool(rd.get("equipped", false))
					rd.clear()
					rd.merge(Runes.build(rb_id), true)
					rd["equipped"] = rb_on
				rd["payload"] = (Runes.definition(String(rd.get("id", "")))["payload"] as Dictionary).duplicate(true)
				# BATCH JH §1 — AND ITS CARD WITH IT: a payload rebuilt under the saved words pays today's rune and shows the one
				# the save was written with (a JG save's Communion paid 37% under JG's 11% card). The name is refreshed on load already.
				rd["desc"] = String(Runes.config(String(rd.get("id", ""))).get("desc", rd.get("desc", "")))
				load_rebuilt_runes.append({"hero": who, "rune": String(rd.get("id", "")), "stale": stale})
				load_notes.append("%s is rebuilt to work as it does now: the save held an older version." % \
					String(rd.get("name", rd.get("id", ""))))
		out.append(rd)
	return out


# A rune, sorted: a rune today's game defines nowhere is dropped; one whose payload names a field path
# today's definition does not is rebuilt; every other rides the save as built. No id is no question asked —
# every rune a save from the floor on carries was built with one (Batch X).
func _rune_answer(rune: Dictionary) -> String:
	var id := String(rune.get("id", ""))
	if id == "":
		return "take"
	if not bool(Runes.definition(id)["defined"]):
		return "drop"
	if String(rune.get("engine", "")) != String(Runes.config(id).get("engine", "")):
		return "rebuild"
	return "rebuild" if not _stale_paths(rune).is_empty() else "take"


# ══ BATCH KB — A RUNE THAT IS NO CORE NOW LEAVES THE CORE SLOT ══════════════════════════════════════════════════════════
# The Tracker and the Skirmisher became Common Foe and Pounce. Rebuilt by the door above, such a rune still sits in its
# hero's `engines`; it moves to his ordinary runes — worn if he wore it and an ordinary slot is free, held otherwise —
# and his core slot is left empty, which is a legal state (the hero sheet's). Said where the player reads. Derived, not
# mapped: it moves any instance in `engines` that carries no engine. No die.
func _reseat_former_cores() -> void:
	for m in party:
		var md: Dictionary = m
		if not (md.get("engines") is Array):
			continue
		var keep: Array = []
		var moved: Array = []
		for r in md["engines"]:
			if r is Dictionary and String((r as Dictionary).get("engine", "")) == "":
				moved.append(r)
			else:
				keep.append(r)
		if moved.is_empty():
			continue
		md["engines"] = keep
		for r2 in moved:
			var rd2: Dictionary = r2
			var was_worn := bool(rd2.get("equipped", false))
			rd2["equipped"] = was_worn and runes_worn(md) < rune_slots()
			md["runes"] = md.get("runes", []) + [rd2]
			load_notes.append("%s is an ordinary rune now: it %s among the %s's runes, and the core slot is empty." % [
				String(rd2.get("name", rd2.get("id", ""))), "is worn" if bool(rd2["equipped"]) else "waits",
				nameplate(md)])


# What makes a saved payload one today's game cannot read: every field path today's definition does not
# name, and every card it names that the removal map holds (today's definitions name none, so such a
# payload is not today's, whatever its fields).
func _stale_paths(rune: Dictionary) -> Array:
	var today := Runes.payload_fields(Runes.definition(String(rune.get("id", "")))["payload"])
	var stale: Array = []
	for path in Runes.payload_fields(rune.get("payload", {})):
		if not today.has(path):
			stale.append(String(path))
	_removed_cards_named(rune.get("payload", {}), stale)
	return stale


func _removed_cards_named(p: Variant, out: Array) -> void:
	if p is Dictionary:
		for k in (p as Dictionary).keys():
			var v: Variant = (p as Dictionary)[k]
			if v is String and String(k) in ["ability", "grant_ability", "owns_ability"] \
					and REMOVED_CARDS.has(_card_now(String(v))):
				out.append("%s: %s" % [String(k), String(v)])
			else:
				_removed_cards_named(v, out)
	elif p is Array:
		for v in p:
			_removed_cards_named(v, out)


# ══ BATCH IR §2 — THE RENAME MAP, AT THE LOAD DOOR (the designer's) ═══════════════════════════════
#
# **A CARD A SAVE NAMES BY A NAME IT HAS SINCE LOST IS READ BY ITS NAME TODAY.** A save carries the
# cards a hero holds, carries, was offered, refused and upgraded BY NAME, and a name renamed after BM's
# v10 floor reaches four reads straight — a queued offer's card (a blank takeable button), the slot
# count, `apply_upgrades` and `upgrade_choice` (an upgrade that never lands). **Nothing crashes, and
# that is the ruling's reason, not its comfort: an invisible wrong outlives a crash, because nobody
# reports it.** So every card name the save brings in is read through this map, where IQ's guards sit:
# a hero's pool and loadout, both queued offers, the draft's refusals, the upgrades queued and held,
# and the card a saved rune's payload names (`ability`, `grant_ability`, an `owns_ability` condition).
#
# **IT IS APPEND-ONLY, FOREVER**: a rename that crosses the save floor adds its row here, in the batch
# that renames (`CLAUDE.md`'s FD §1 block). The rows are every card renamed since the floor — derived
# from `classes.gd`'s history, not taken from a brief (IR's report, §2): CK's and GN's, and CG's three.
# A card REMOVED since the floor is no row here — it has no name today to be read by — and since IS it is a
# row of `REMOVED_CARDS`, below: the fourth answer this walk gives.
#
# **AND A NAME THAT WAS NEVER A CARD IS NOT SWALLOWED**: it is left exactly as the save holds it — no
# guess, no drop — and said out loud (`push_error`, and `load_unknown_cards` for the instruments), so
# a typo or a removal still fails where it is read, and loudly here. A row that read a name into a
# card the hero already holds keeps one copy.
const RENAMED_CARDS := {
	"Iron Will": "Ironclad",                     # CK §2
	"Anathema": "Breaking Darkness",             # CG §3
	"Jubilee": "Blessing of the Faithful",       # CG §2
	"Matins": "Divine Presence",                 # CG §1
	"Magic Barrier": "Nexus Ward",               # GN
}
# ══ BATCH KB — A RENAME THAT HANDS AN OLD NAME TO ANOTHER CARD IS TRANSLATED BY THE VERSION THAT MADE IT ══════════════
# KB gave Holy's *Heal* the name Greater Heal and the kit's Ministration the name *Heal*: on a save older than 16 *Heal*
# is Holy's card, on a v16 save the kit's. RENAMED_CARDS is read on every load, so a row there would turn every v16
# kit Heal into Greater Heal; these rows are read only for a save older than their key, both at once, one hop.
const RENAMED_CARDS_BY_VERSION := {
	16: {"Heal": "Greater Heal", "Ministration": "Heal"},   # KB
}
var _loaded_save_version := SAVE_VERSION  # the save being read; SAVE_VERSION outside a load


# The name a saved card answers to today: a version-keyed row for a save older than its key, else RENAMED_CARDS, else
# the name itself. Every reader of a saved card's name asks this one function.
func _card_now(name: String) -> String:
	for ver in RENAMED_CARDS_BY_VERSION:
		if _loaded_save_version < int(ver) and (RENAMED_CARDS_BY_VERSION[ver] as Dictionary).has(name):
			return String(RENAMED_CARDS_BY_VERSION[ver][name])
	return String(RENAMED_CARDS.get(name, name))
# ══ BATCH IS §2a — THE REMOVAL MAP (the designer's, IS's brief §0.3) ═════════════════════════════════
#
# **A REMOVED CARD IS A CARD THE PLAYER NO LONGER HAS EITHER WAY.** Kept, it holds a slot and shows a button
# that does nothing — the invisible wrong the rename map was built against — so it is DROPPED where the save
# is read: out of his pool and his loadout, which frees the slot (a loadout is a list, never a fixed array,
# so a drop leaves no hole), out of both queued offers (an offer dealt one fewer; one left with nothing is
# spent, as any offer emptied is), out of the draft's refusals, and every upgrade queued or held on it with
# it. **And the drop is said where the player can see it**: the map's arrival toast, the surface a load
# already speaks through (`load_notes`, HR §1). **It is a different case from IR's keep-and-say-out-loud,
# which stands**: IR could not tell a card removed on purpose from a name a defect wrote, so keeping it kept
# the evidence; a name this map holds is a removal the repository can point at a commit for, so there is no
# evidence to keep, and a name in neither map is still evidence and still kept.
#
# **THE ROWS ARE DERIVED, NOT TAKEN FROM A BRIEF**: every `display_name` gone from `classes.gd` since BM's v10
# floor — the walk widened to `battle.gd`, `talents.gd` and `data/runes.json` found the same seven — less the
# five the rename map translates. Each was read at the commit that removed it (IS's report, §2a). **A CARD
# REMOVED AFTER THE SAVE FLOOR ADDS ITS ROW HERE, IN THE BATCH THAT REMOVES IT — APPEND-ONLY, FOREVER**, as
# the rename map is. The value is the batch that removed it: provenance, never said to the player.
const REMOVED_CARDS := {
	"Flash Freeze": "DR §2",   # retired: Glacial Prison was the same three steps, cheaper (843e928)
	"Observance": "CG §1",     # deleted with its status; Vespers took its slot — a new card, not a rename (f99d282)
}
var load_unknown_cards: Array = []
var _card_names := {}
var _drop_hero := ""
var _dropped_here: Array = []


# One saved card name, sorted: TAKE (a card today), TRANSLATE (a rename row), DROP (a removal row) or
# KEEP (neither, and no table holds it). A rename that lands on a removed card is a drop.
func _card_answer(name: String) -> String:
	var now := _card_now(name)
	if REMOVED_CARDS.has(now):
		return "drop"
	if not _card_names.has(now):
		return "keep"
	return "translate" if now != name else "take"


func _rename_saved_cards() -> void:
	load_unknown_cards = []
	load_dropped_cards = []
	# Every card the game holds, by the one enumeration (`Classes.ability_corpus`, CZ §0) — the
	# class basics a rune's payload names (Strike, Smite, Quick Shot) are in it, and no pool has them.
	_card_names = {}
	for ab in Classes.ability_corpus():
		_card_names[String(ab.display_name)] = true
	for m in party:
		var md: Dictionary = m
		_drop_hero = nameplate(md)
		_dropped_here = []
		var carried: Array = equipped_ability_names(md)
		for key in ["bm_abilities", "bm_equipped", "draft_refused", TradeIn.GIVEN]:
			if md.get(key) is Array:
				md[key] = _renamed_names(md[key])
		for key in ["draft_candidates", "bm_candidates"]:
			if md.get(key) is Array:
				var queue: Array = md[key]
				for i in queue.size():
					if queue[i] is Array:
						queue[i] = _renamed_names(queue[i])
		if md.get("upgrades") is Array:
			md["upgrades"] = _renamed_upgrades(md["upgrades"])
		if md.get("up_candidates") is Array:
			var uq: Array = md["up_candidates"]
			for i in uq.size():
				if uq[i] is Array:
					uq[i] = _renamed_upgrades(uq[i])
		for gone in _dropped_here:
			load_dropped_cards.append({"hero": _drop_hero, "card": gone})
			load_notes.append("%s is no longer in the game: it is gone from the %s's cards%s." % [
				gone, _drop_hero, ", and its slot is free" if carried.has(gone) else ""])
	_drop_hero = ""
	var lists: Array = [rune_bag, party_runes, pending_rune_drops]
	for m in party:
		var md2: Dictionary = m
		lists.append(md2.get("runes", []))
		lists.append(md2.get("engines", []))
		for triple in md2.get("rune_candidates", []):
			lists.append(triple)
	for lst in lists:
		for r in lst:
			if r is Dictionary and (r as Dictionary).get("payload") is Dictionary:
				_rename_payload_cards((r as Dictionary)["payload"])


# feat/party-picks — THE SAVED PICKS FOR THE HEROES (`shared_picks`) THROUGH THE SAME DOORS (`check_is` §2 sorts the key): a
# card's name is read by `_renamed_card` (renamed, or dropped from the offer when removed — it was never the hero's, so no
# note), a rune by `_rune_answer` (dropped from the offer when today's game defines it nowhere, else rebuilt as the bag's
# are), and an entry naming no seat is dropped. A pick left with nothing in its offer is dropped whole.
# BATCH MA — a trade paid for and not yet answered reads its offer through the same door: a card or rune this build no longer
# holds is dropped from it, and a trade left with nothing to offer is over.
func _pending_trade_door() -> void:
	if pending_trade.is_empty():
		return
	var keep := party_picks
	party_picks = [pending_trade]
	_shared_picks_door()
	pending_trade = party_picks[0] if not party_picks.is_empty() else {}
	party_picks = keep


func _shared_picks_door() -> void:
	var kept: Array = []
	var was_dropped: Array = _dropped_here
	for p in party_picks:
		if not (p is Dictionary):
			continue
		var offer: Array = []
		for e in (p as Dictionary).get("offer", []):
			if not (e is Dictionary):
				continue
			var ed: Dictionary = e
			var hi := int(ed.get("hero", -1))
			if hi < 0 or hi >= party.size():
				continue
			if ed.has("name"):
				_dropped_here = []
				var now := _renamed_card(String(ed["name"]))
				if now == "":
					continue
				ed["name"] = now
			elif ed.get("rune") is Dictionary:
				if _rune_answer(ed["rune"]) == "drop":
					continue
				var rb: Array = _rebuilt_rune_list([ed["rune"]], nameplate(party[hi]))
				if rb.is_empty():
					continue
				ed["rune"] = rb[0]
				if (ed["rune"] as Dictionary).get("payload") is Dictionary:
					_rename_payload_cards((ed["rune"] as Dictionary)["payload"])
			else:
				continue
			offer.append(ed)
		if not offer.is_empty():
			(p as Dictionary)["offer"] = offer
			kept.append(p)
	_dropped_here = was_dropped
	party_picks = kept


# One saved card name, read today: a row's new name, or the name as it stands; "" for a removed card,
# which the caller drops; a name no table holds and no row maps is kept as it is and said out loud.
func _renamed_card(name: String) -> String:
	var answer := _card_answer(name)
	if answer == "drop":
		if not _dropped_here.has(_card_now(name)):
			_dropped_here.append(_card_now(name))
		return ""
	var now := _card_now(name)
	if answer == "keep" and not load_unknown_cards.has(now):
		load_unknown_cards.append(now)
		push_error("Run: the save names a card this build does not hold, and no rename row maps it: '%s'" % now)
	return now


func _renamed_names(names: Array) -> Array:
	var out: Array = []
	for n in names:
		var now := _renamed_card(String(n))
		if now != "" and not out.has(now):
			out.append(now)
	return out


func _renamed_upgrades(ups: Array) -> Array:
	var out: Array = []
	var seen := {}
	for u in ups:
		if not (u is Dictionary):
			out.append(u)
			continue
		var ud: Dictionary = u
		if ud.has("ability"):
			var now := _renamed_card(String(ud["ability"]))
			if now == "":
				continue   # an upgrade on a removed card goes with the card
			ud["ability"] = now
		var pair := "%s|%s" % [String(ud.get("id", "")), String(ud.get("ability", ""))]
		if seen.has(pair):
			continue
		seen[pair] = true
		out.append(ud)
	return out


# A payload's card, read today. A payload naming a REMOVED card never reaches here — `_rune_answer` sorts it
# REBUILD, because today's definitions name no removed card — so a removal row read here keeps the name.
func _rename_payload_cards(payload: Dictionary) -> void:
	for k in ["ability", "grant_ability"]:
		if payload.get(k) is String:
			var now := _renamed_card(String(payload[k]))
			if now != "":
				payload[k] = now
	var cond: Variant = payload.get("condition")
	if cond is Dictionary and (cond as Dictionary).get("owns_ability") is String:
		var own := _renamed_card(String((cond as Dictionary)["owns_ability"]))
		if own != "":
			(cond as Dictionary)["owns_ability"] = own
	for k in ["also", "upgrade"]:
		for extra in payload.get(k, []):
			if extra is Dictionary:
				_rename_payload_cards(extra)


# Trees are FIXED definitions in code: always swap the saved snapshot for
# the live tree so balance edits reach old saves.
#
# BATCH FX — AND THE LIVE TREE IS THE ONE CLASS TREE NOW, SO A RUN SAVED UNDER
# THE TWELVE LANDS HERE WITH EVERY ID GONE. Each is dropped by the loop below
# (none of the 324 exists in the new tree), so a resumed run wears nothing it
# did not buy in this tree — and no save version moves, because a member dict
# with fewer talents is a shape this build already reads.
#
# Batch AN dropped the pre-Batch-AI branch that used to live here: only v7
# saves reached this function then (load_run refused anything older), and every
# v7 save was written by a build whose trees are already rows. Ranks carry,
# and points in nodes that shrank or vanished were refunded until BM (below).
func _migrate_trees() -> void:
	for member in party:
		var spec: String = member.get("spec", "")
		# BATCH GK — a hero with no lineage (a spine taken at class selection)
		# still wears the class tree; only an unawakened member has none.
		if spec == "" and not bool(member.get("awakened", false)):
			continue
		var live_tree := Talents.tree()
		member["tree"] = live_tree
		# BATCH BM: there is no in-run purse to refund into any more. An id
		# the live tree no longer holds is simply DROPPED — the meta ledger
		# already refunded its cell when the tree changed under it, and a
		# member carrying a node that does not exist is the only real hazard.
		var learned: Dictionary = member.get("talents", {})
		for id in learned.keys():
			if Talents.node_in_tree(live_tree, id).is_empty():
				learned.erase(id)
		member["talents"] = learned


func clear_save() -> void:
	if sim_run:
		return
	# BATCH HL §5 — A REFUSED SAVE IS NOT DELETED: not by a wipe, a forfeit, the
	# end of a run, or a New Game (`new_run` clears through here).
	if run_save_newer():
		return
	if has_save():
		DirAccess.remove_absolute(save_path)


# BATCH MA — the reward the fight now being won carries: the map node's, put on `encounter` as the party stepped onto it.
# Gold for every other fight (an elite, a boss, a fight an event started), which pays as it always has.
func won_fight_reward() -> String:
	return fight_reward_of(encounter)


# Queue the pick a fight's reward promised ("ability" or "rune"), through the doors an elite's two picks go through.
# False when nothing is left to offer: the caller pays the fight's gold instead.
func award_fight_pick(reward: String) -> bool:
	return award_party_draft("fight") if reward == "ability" else award_party_runes("fight")


func award_gold(node_type: String) -> int:
	# Batch AO §2: a plain fight no longer charges a modifier for its pay, so
	# the eight bargains a zone lost are covered here — deliberately BELOW the
	# old bargain payout, because the fight is now unconditional.
	var amount := randi_range(45, 60)
	match node_type:
		"elite", "miniboss":
			# Elites pay out hard — seeking them out is how skilled players snowball.
			# The mini-boss matches them: its own spoil is the ability upgrade pick.
			amount = randi_range(80, 100)
		"boss":
			amount = randi_range(110, 130)
		"endboss":
			# Nothing follows it, so the gold is a flourish rather than a
			# budget — the relic is the reward (Batch BM §6).
			amount = randi_range(150, 180)
	# THE STRANGER'S THREAD — an event's `fight_gold` modifier joins the relics' share (`FightMods.gold_bonus`).
	amount = int(round(amount * (1.0 + relic_add("gold_find_mult") + FightMods.gold_bonus(self))))
	gold += amount
	tally_add("gold_earned", amount)
	return amount


# BATCH BM §6 — THERE IS NO IN-RUN TALENT POINT. `award_talent_points` and
# `award_spec_point` ARE DELETED, not zeroed, per the standing rule that dead
# things are deleted; so are `member["talent_points"]` and `talent_flex`.
# Fights, elites and mini-bosses award what they always did MINUS the point;
# a ZONE BOSS banks a META point to Profile instead — same trigger, different
# destination — and the END BOSS awards a relic and no points at all.
#
# EVERY HISTORICAL FIGURE THOSE SITES PRODUCED IS SUPERSEDED, including BK's
# 10.9 / 10.8 / 6.0 talent points per hero per run and every "nodes owned
# entering a boss" reading. Those measured a per-run purse that no longer
# exists; do not compare any post-BM number against them.

# 1 point per class per zone boss, to Profile, for the classes that were in the
# party. Called from `battle._resolve_boss`, and NEVER by
# a sim — a simulated run must not touch the player's ledger, so this function
# checks `sim_run` itself, exactly as save_run does.
func bank_zone_boss_points() -> void:
	if sim_run:
		return
	# BATCH GK — BY CLASS: a hero with no lineage has no spec to map from. A
	# member not yet AWAKENED banks nothing, for his class either (FX's rule):
	# `spec == ""` no longer means that, since a hero who took a spine has none.
	var keys: Array = []
	for m in party:
		if String(m.get("spec", "")) != "" or bool(m.get("awakened", false)):
			keys.append(String(m.get("key", "")))
	Profile.award_zone_boss_points(keys)


# THE HANDOFF FROM THE META LAYER INTO THE RUN, called the moment a spec is
# confirmed — from BOTH paths (the spec screen and RunSim.start_run), the
# sync_spec_hp pattern. It copies what the player bought BETWEEN runs onto the
# member, and from here it is locked: nothing in a run writes
# `member["talents"]` again.
# BATCH FX — WHAT IS COPIED IS THE CLASS's LEDGER. The tree keys to the class
# and a cell owned is a cell worn, so a Berserker walks in wearing every cell
# the Warrior's purse has bought. The name still says "spec" because the spec
# is what triggers it: an unawakened hero has no class tree to wear yet.
func equip_spec_talents(idx: int) -> void:
	if idx < 0 or idx >= party.size():
		return
	var member: Dictionary = party[idx]
	var spec := String(member.get("spec", ""))
	var key := String(member.get("key", ""))
	# BATCH GK — THE TREE IS THE CLASS'S (FX), so a hero wears it from the moment
	# he is awakened, lineage or none: a hero who took a spine at class selection
	# has no spec and still wears every cell his class owns.
	if spec == "" and not bool(member.get("awakened", false)):
		member["talents"] = {}
		return
	var probe := spec if spec != "" else String((Classes.SPEC_IDS.get(key, [""]) as Array)[0])
	member["talents"] = Profile.worn_talents(key) \
		if not sim_run else sim_equipped_talents(probe)


# The sim's own loadout source. A sim must never read Profile (it would make
# every baseline depend on whoever ran it), so RunSim installs the build it
# was asked for here and this returns it.
var sim_talents := {}   # spec -> {id: 1}


func sim_equipped_talents(spec: String) -> Dictionary:
	return (sim_talents.get(spec, {}) as Dictionary).duplicate()


# ---------- Batch AN §6: the item cap ----------

# Every grant of a consumable goes through here. Returns how many actually
# landed, so the caller can say "refused" instead of pretending.
#
# THERE ARE NOW TWO WALLS AND THEY MEAN DIFFERENT THINGS (BATCH CT §3):
#   * the STACK CAP is per ITEM TYPE — six Health Potions and six Bombs is
#     legal — and a grant over it is REFUSED with a message. That rule is
#     Batch AN's and it STANDS.
#   * the SLOT CAP is per POUCH, and a grant that has no slot is NOT refused:
#     it becomes a SWAP OFFER (§3). `add_item` still returns 0 for it, because
#     nothing landed — but callers must ask `needs_slot()` FIRST and route to
#     the offer instead of printing "cannot hold more". The two must never be
#     conflated: NO ROOM IS A CHOICE, A FULL STACK IS A WALL.
func add_item(id: String, count := 1) -> int:
	if not items.has(id) and slots_free() < 1:
		return 0
	var have := int(items.get(id, 0))
	var room := maxi(item_stack_cap(id) - have, 0)
	var landed := mini(count, room)
	if landed > 0:
		items[id] = have + landed
	return landed


# The stack cap for one type: the §4 exceptions, else Batch AN's six.
func item_stack_cap(id: String) -> int:
	return int(ITEM_STACK_CAPS.get(id, ITEM_CAP))


func item_full(id: String) -> bool:
	return int(items.get(id, 0)) >= item_stack_cap(id)


# ---------- BATCH CT §1/§2/§3: the slot cap ----------

# Slots grow 4 -> 5 -> 6 with the zone. Clamped at both ends so a zone index
# past the ladder (the end boss sits in the last zone) keeps the last value
# rather than reading off the end.
func item_slots() -> int:
	return int(ITEM_SLOTS_BY_ZONE[clampi(zone_idx, 0, ITEM_SLOTS_BY_ZONE.size() - 1)])


# A held type occupies its slot whether or not the stack has anything left
# in it — see the note on ITEM_SLOTS_BY_ZONE for why that is the load-bearing
# half of the whole cap.
func slots_used() -> int:
	return items.size()


func slots_free() -> int:
	return maxi(item_slots() - slots_used(), 0)


# True when this type would need a NEW slot and there is none — i.e. the §3
# swap-offer case, as distinct from a full stack.
func needs_slot(id: String) -> bool:
	return not items.has(id) and slots_free() < 1


# §2: both of these free the slot ENTIRELY. A partial stack cannot be split
# across slots, so there is no "discard three of six" — the type goes.
func discard_item(id: String) -> bool:
	if not items.has(id):
		return false
	items.erase(id)
	return true


# §3: take the offered type, giving up `drop_id` to make the room. One call so
# the erase and the add can never half-happen.
func swap_item(drop_id: String, take_id: String, count := 1) -> bool:
	if not items.has(drop_id) or items.has(take_id):
		return false
	items.erase(drop_id)
	return add_item(take_id, count) > 0


# §3: queue a grant that has no slot. Returns true when the offer was made,
# false when the type is at its STACK cap and there is nothing to offer — the
# two cases the brief insisted must not be conflated.
func offer_item(id: String) -> bool:
	if not needs_slot(id):
		return false
	pending_item_offers.append(id)
	return true


# ---------- BATCH CT §6: the item values, in one place ----------
#
# Battle and map both call these rather than repeating a literal. Every one
# is a percentage or scales with run depth, which is the standing rule this
# batch records: A FLAT NUMBER IN THE POUCH DECAYS AGAINST A PARTY THAT GROWS.

func health_potion_heal(max_hp: int) -> int:
	return maxi(int(round(max_hp * HEALTH_POTION_PCT)), 1)


func mana_potion_restore(max_resource: int) -> int:
	return maxi(int(round(max_resource * MANA_POTION_PCT)), 1)


# The Bomb rides the heroes' own +2%-per-win rate, so a run OPENS unchanged
# at 50 and keeps pace after. `combat_wins` is the same counter battle.gd
# scales hero Attack and HP off.
func bomb_damage() -> int:
	return int(round(BOMB_BASE_DAMAGE * (1.0 + BOMB_WIN_SCALE * combat_wins)))


# ---------- Batch AN §3: the offer ----------
#
# Before every ELITE and MINI-BOSS slot the player is shown three options and
# picks one. Each option is one MODIFIER plus one REWARD, both visible
# before choosing, and the reward is read off the modifier's SEVERITY —
# authoring a modifier is therefore authoring one number, not a pairing.
#
# SEVERITY IS FLAT and deliberately ignores party composition. A modifier
# that happens to be cheap for your build is a good deal you EARNED by
# building that way; a severity that read the party would quietly tax every
# build for being good at something.
#
# BATCH AQ AUTHORED THE POOL — 6 placeholders became 19, and the six
# originals are untouched (ids, severities and text all stand, so a save mid-
# run with a pending modifier still resolves).
#
# THE POOL IS WEIGHTED LOW, DELIBERATELY. Every offer's first draw comes from
# the rung's mild pool, so the safe slot on every card all run is served by
# that pool alone; the harsh end already rotates and the low end is what
# actually repeats. The counts are the scale's since IX §3 (below) and move with
# the costs; IO's 6 / 6 / 4 / 4 / 3 is retired with the rank it was cut at.
#
# **BATCH IO §2 — EVERY GRADE IN THE TABLE IS A MEASUREMENT (the designer's).** A
# modifier's severity is its rank by what it costs a party, not by how it reads: the
# twenty-four were forced one at a time on every bargain of a Ruin run, sorted by the
# party's health at a bargain fight's end (runs completed breaking a tie) and cut at the
# counts above, which do not change — the bands are built on them. Nineteen moved; which,
# and why each cut sits where it does, is IO's report (§2). **BATCH IP §1b — SEVERITY 5 IS
# THE CLIFF, THREE DEEP (the designer's)**: with the Hungering Dark gone the deck is
# twenty-three, the top grade holds the three the measurement sets a sixth of the party's
# health below the rest, and the grades the repaired bot could move were re-taken on it and
# the cuts that read as ties were measured again — six moved (IP's report, §1b and §2; two
# cuts are still ties, named in `docs/state.md`). The section headers below say
# where each modifier was AUTHORED, not where it is graded. A re-grade keeps the table's
# order, so the dice deal by the same positions.
#
# **BATCH IX §3 — A SEVERITY IS A COST BAND ON A NAMED PARTY, NOT A RANK AT A COUNT (the designer's); it supersedes the
# rank and IO's counts above.** A modifier's severity is what it costs THE REFERENCE PARTY's health at a bargain fight's
# end, against the same party with no modifier. **The reference party: the sim's default party — the Berserker, the
# Cryomancer, the Devout and the Beastmaster — untalented, at Wanderer (IX §0.2).** In points of that party's maximum
# health: **no severity under 0.48; 1 to 1.78; 2 to 3.74; 3 to 6.88; 4 to 12.22; 5 from 12.22** — the cuts are the
# midpoints between the costs of IW's eight levels against the *none* arm (IX §3's derivation, off
# `docs/reports/IW-ladder.tsv`; re-derived at IZ §1 with ten of the levels' twenty-three readings replaced by sharper
# readings of the same population, `docs/reports/IZ-scale.tsv`), and each row's grade falls out of its own reading by
# arithmetic, so the counts move with
# the costs. **A modifier that costs nothing has no severity (`"severity": 0`)**: no band reaches it, so no rung deals it
# and no fixed encounter draws it until it is re-authored. Every figure, every cost and the derivation printed:
# `docs/reports/IX-scale.tsv` and IX's report, §3.
#
# **BATCH IY §0.1 / §0.3 — THE TEST BINDS, AND THE GRADE TAKES THE HIGHER COST (the designer's).** **A GRADE's BAND MUST BE
# WIDER THAN THE INSTRUMENT THAT SETS IT**: a cost a paired reading cannot tell from none (inside two of its standard errors)
# is not a cost, whatever its midpoint says, so its modifier carries no severity — at sixty runs two standard errors are
# about 1.3 points, and grade 1 (centred at 0.93) is empty until the instrument resolves it. **A GRADE MAY OVERSTATE WHAT A
# MODIFIER COSTS; IT MAY NOT UNDERSTATE IT: THE GRADE IS THE HIGHEST COST THE PROJECT HAS MEASURED, ON ANY POPULATION** —
# the reference party's or the incumbent's, each paired against its own *none* arm — so a modifier that costs the talented
# incumbent more is graded by the incumbent. **Every row names the population and the batch its grade came from**
# (`graded`), which the scale now requires of every grade. Every reading, both populations: `docs/reports/IY-grades.tsv`.
# **BATCH IZ §0.1 — THE SHARPER READING OF ONE POPULATION REPLACES THE BLUNTER (the designer's).** Two readings of different
# populations are two facts and the grade takes the higher; two readings of the SAME population are two estimates of one fact,
# and the sharper instrument's replaces the other — keeping the higher of two estimates is a bias, a ratchet on every re-read.
# **BATCH JE §0.3 — TWO READINGS OF ONE QUANTITY ON ONE INSTRUMENT ARE POOLED, NOT CHOSEN BETWEEN (the designer's)**: the refinement, beside the rule it refines.
# **BATCH JF §0.1, IN JG §0.1's WORDS — TWO READINGS OF ONE POPULATION ON ONE SEED BLOCK ARE NAMED AS CORRELATED, AND WHERE SUCH A TIE DECIDES A GRADE THE COVARIANCE IS COMPUTED BEFORE THE GRADE IS WRITTEN (the designer's).**
# **BATCH JF §2 — A POINT IS A PERCENT OF THE HEALTH OF A PARTY THAT OPENED WITH NO RELIC (the designer's)**: every grade is a modifier against *none* on one tree, so the grades stand; the absolute scale is what rests on the default. The bot wears the first crest rune it draws (DV35), on the same answer.
# **AND A MODIFIER KEYED ON SOMETHING ONLY SOME BUILDS DO IS GRADED ON A BUILD THAT DOES IT; ONE KEYED ON SOMETHING EVERY
# BUILD DOES THAT STILL COSTS NOTHING HAS NO REACH AND LEAVES THE DECK (IZ §0.3)** — Dull Edge left at IZ §3, and Tinderbox
# at IZ §5, read on the party whose strikes carry the most fire and costing it nothing. Every grade's
# reading since IZ: `docs/reports/IZ-grades.tsv`.
#
# SEVERITY 4 IS FOUR AGAIN (Batch BB §5). `rot` — maximum health halved for
# everyone — was authored by AQ, implemented, and DROPPED there: the battle-end
# save sync writes `heroes[i].max_hp` straight back onto the party member, so a
# HALVED maximum survived the fight that charged for it and would have cost the
# party half its health for the rest of the run. AQ recorded the fix it needed
# (one field, added back at the victory sync) and Batch AW then BUILT EXACTLY
# THAT PATTERN FOR THE OPPOSITE SIGN — `conviction_hp_gained` accumulates growth
# and the sync subtracts it. `rot_hp_lost` accumulates the reduction and the
# sync ADDS it back. The one victory sync, `BattleUnit.sync_victory_state`
# (Batch BJ §1), carries all three fields now, and the ordering is stated there
# because this is the site with a five-figure
# max-HP runaway in its history (Batch W).
#
# BATCH IN §1 — FOUR BARGAINS ONLY RUIN EVER SEES (severity 5, the designer's).
# One sentence each, one system each, and NONE ZEROES A CLASS's KIT — a modifier
# that makes one hero's whole hand dead is not harsh, it is unplayable.
# **BATCH IO §1 RE-CUT THEM TO AQ's PROMISE (the designer's), WHICH JB §0.1 REPLACED: A BARGAIN MAY
# NOT PAY THE HEROES, AND WHETHER THE WARBAND FEELS IT TOO IS FLAVOUR, NOT FAIRNESS** (`CLAUDE.md`'s
# ladder block). Under the promise Famine (the pouch — enemies carry none) and Cruel Order
# (the warband first — *both sides first* is incoherent) are REMOVED, not disabled;
# their built shape and IN's measurements are in `docs/design-notes.md`. Wasting
# reaches both sides, and two two-sided rules replace the pair. **BATCH IP §1a — THE
# HUNGERING DARK IS REMOVED TOO, NOT DISABLED (the designer's)**: its payout landed on
# the party's health, in proportion to damage the heroes deal about six times over,
# so a bargain under it was a gift. Its shape and IO's measurements are in
# `docs/design-notes.md`.
# Every figure is read off a constant below (II §0.7: a figure the code holds is
# read, never retyped); each is a STARTING VALUE (CQ §6) and the designer's to tune.
#   wasting         a clock on the fight — `battle._wasting_tick`, at the end of every
#                   unit's turn, through the tick door: not a strike, so no ward, no
#                   armor and no Less Damage Taken reaches it, and it names nobody.
#                   Authored as ROT; the `rot` above holds the name (BR §1).
#   thin_veil       every blow         — Feverish's door, the Attack every damage reads:
#                   the harsh rung of the ladder Feverish starts, as Bloodless tops Miasma's
#   long_silence    the hand           — `BattleUnit.silenced`, asked by `ability_ready`
#                   and the enemy's re-validation; a unit's basic attack is exempt
const WASTING_PCT := 0.08
const THIN_VEIL_PCT := 0.5
# BATCH IY §2 — THE NINE HANDLES THAT COST NOTHING, EACH A CONSTANT — SEVEN SINCE IZ REMOVED DULL EDGE AND TINDERBOX (IU §0.4: a figure a batch re-tunes gets a
# constant then). Each was a literal in `battle._stamp_modifier`; each is read there bare, and the modifier's words below
# format it, so a re-tune moves one line and the words follow. **IY turned them toward a severity 2 to measure each
# one's slope** (IY's report §2: the old value and its cost, the new value and its cost, the slope); the placing in a band
# is the designer's against the slopes. A STARTING VALUE each (CQ §6).
#   PARCHED_SHARE          the share of a bar (and of a held meter) both parties may open a fight with
#   LEADEN_SPEED_ADD       what every unit's speed gains, ADDED (IZ §4 re-keyed it from a multiplier, which rescaled the timeline
#                          and moved no turn); 100 is the average speed, so the figure is the share its words read at the average;
#                          named for its card (IT §2a) since JA §1 renamed the card — LEADEN_SPEED_ADD read FRENZIED_SPEED_ADD at IZ
#   MUFFLED_BD_PCT         the share of Break damage that lands, an integer percent (the field's own unit)
#   FLEETING_TURNS         the turns every status applied loses (never below one)
#   HOARFROST_CHILL_TURNS  the turns of the Chilled every unit opens the fight under (Hoarfrost Armor's turns are Battle's own)
#   SLICK_DELAY            the initiative every ability gains
#   BLOODLETTING_BLEED     the Bleed every hit adds
const PARCHED_SHARE := 0.0
const LEADEN_SPEED_ADD := -30.0
const MUFFLED_BD_PCT := 50
const FLEETING_TURNS := 3
const HOARFROST_CHILL_TURNS := 9
const SLICK_DELAY := 0.5
const BLOODLETTING_BLEED := 15
# BATCH JB §2 — THE FOUR, ON THE AXES THE DECK LEFT SHALLOW (JA's axis table), EACH A CONSTANT ITS CARD READS. Two of the three
# starting values are priced off JA's census before the code existed; the grade follows the reading (JB §3).
#   AMBUSHED_WARBAND_TURNS   the turns the warband takes before any hero but the Hunter (the turn loop's `_ambush_left`)
#   FRACTURED_RECOVERY_MULT  the share of the meter a Broken body's recovery empties, which every other fight is the whole of
#   POROUS_BARRIER_MULT      the share of its face value a barrier on the heroes' side holds against a blow
const AMBUSHED_WARBAND_TURNS := 8
const FRACTURED_RECOVERY_MULT := 0.0
const POROUS_BARRIER_MULT := 0.4
# The words a share of a bar is said in, so the sentence keeps its register as the figure moves — and a count's, for the same reason.
const SHARE_WORDS := {1.0: "full", 0.75: "three-quarters", 0.6: "three-fifths", 0.5: "half", 0.4: "two-fifths", 0.3: "three-tenths",
	0.25: "a quarter", 0.2: "one-fifth", 0.0: "no"}
const COUNT_WORDS := {4: "four", 5: "five", 6: "six", 7: "seven", 8: "eight", 9: "nine", 10: "ten", 11: "eleven", 12: "twelve",
	13: "thirteen", 14: "fourteen", 15: "fifteen", 16: "sixteen"}
# BATCH IO §5 — EVERY MODIFIER CARRIES ITS OWN LETTERS (`tag`), for the battle's bargain chip, and HU §4's
# rule binds them as it binds a status's: no two chips in the game show the same letters, case set aside,
# and none is a status's tag or counter (`check_hu` §4a walks them with the statuses). The tints are the
# offer card's, moved here so the card and the chip read one table.
const SEVERITY_COLORS := {
	1: Color(0.55, 0.85, 0.6),
	2: Color(0.85, 0.82, 0.45),
	3: Color(0.95, 0.6, 0.35),
	4: Color(0.95, 0.35, 0.4),
	5: Color(0.78, 0.32, 0.82),
}
const MODIFIERS := {
	"overgrown": {"name": "Overgrown", "tag": "Ov", "severity": 4, "graded": "the incumbent — IV, graded at IY §4",
		"desc": "Both parties begin the fight at 70% health at most."},
	# BATCH JA §0.1 — LEADEN, THE CARD FRENZIED WAS (the designer's words). A flat amount off every speed widens the gap between
	# fast and slow — `delay / (speed + c)` moves a slow body's schedule more than a fast one's — so the card says so; its figure is
	# the constant's at the average speed of 100. THE ID STAYS `frenzied`: a save names a modifier by its id and the project has no
	# rename path for one (`RENAMED_CARDS` is cards'), so the display name moved alone and the id is the old name's one survivor.
	# ITS CHIP WEARS ITS OWN LETTERS, `Ld` (IO §5; the designer's, in JA's conversation — Leaden wore Frenzied's `Fr`).
	"frenzied": {"name": "Leaden", "tag": "Ld", "severity": 1, "graded": "the default four — IZ §4",
		"desc": "Everyone acts about %d%% more slowly, and the slower a body already is the more it loses. Cooldowns are unchanged."
			% [int(round(-LEADEN_SPEED_ADD))]},
	"brittle": {"name": "Brittle", "tag": "Bi", "severity": 2, "graded": "the incumbent — IV, graded at IY §4",
		"desc": "All attacks ignore armor, on both sides."},
	"warded": {"name": "Warded", "tag": "Wa", "severity": 2, "graded": "the default four — IZ §1",
		"desc": "All abilities cost 25% more. Basic attacks are free."},
	"bloodless": {"name": "Bloodless", "tag": "Nh", "severity": 5, "graded": "the default four — IW, graded at IX §3",
		"desc": "No healing for anyone. Bleed and damage-over-time still tick."},
	# ---- authored by AQ at severity 1 (every grade in this table is IO §2's measurement) ----
	"parched": {"name": "Parched", "tag": "Pa", "severity": 2, "graded": "the default four — IY §2",
		"desc": "Every hero, and any enemy that carries a bar, begins the fight at %s resource at most." % [SHARE_WORDS[PARCHED_SHARE]]},
	"slick": {"name": "Slick Footing", "tag": "Sk", "severity": 1, "graded": "the default four — IZ §1",
		"desc": "Every ability costs +%s initiative. Everyone is slower to come round again." % [SLICK_DELAY]},
	"muffled": {"name": "Muffled", "tag": "Mu", "severity": 1, "graded": "the incumbent — IZ §5",
		"desc": "All Break damage is reduced %d%%. Meters fill slowly." % [100 - MUFFLED_BD_PCT]},
	"hoarfrost": {"name": "Hoarfrost", "tag": "Ho", "severity": 1, "graded": "the default four — IY §2",
		"desc": "Everyone begins the fight Chilled."},
	# ---- authored by AQ at severity 2 ----
	# BATCH JA §2 — THREE TURNS OFF, A 2, MEASURED IN THE DECK (the designer placed it there off IZ's lever point). The words
	# are the template's at the value: *every effect lasts one turn* was the brief's and is not the rule — a status of five turns
	# or more keeps all but three of them, and a battle-long one is untouched (JA §3's census of the status door).
	"fleeting": {"name": "Fleeting", "tag": "Ft", "severity": 2, "graded": "the default four — JA §2",
		"desc": "Every status applied lasts %s less (never below one)." % [
			"one turn" if FLEETING_TURNS == 1 else "%d turns" % FLEETING_TURNS]},
	"feverish": {"name": "Feverish", "tag": "Fv", "severity": 2, "graded": "the default four — IZ §1",
		"desc": "Everyone deals 25% more damage. Fights end quickly, one way or the other."},
	"deadened": {"name": "Deadened", "tag": "Dd", "severity": 3, "graded": "the incumbent — IV, graded at IY §4",
		"desc": "Nobody can be Broken. The Break meter does nothing this fight."},
	"miasma": {"name": "Miasma", "tag": "Ma", "severity": 3, "graded": "the incumbent — IV, graded at IY §4",
		"desc": "All healing received is halved."},
	# ---- authored by AQ at severity 3 ----
	"thinair": {"name": "Thin Air", "tag": "Ta", "severity": 5, "graded": "the default four — IW, graded at IX §3",
		"desc": "No resource returns at the start of a turn. Anything else that builds it still does."},
	"encumbered": {"name": "Encumbered", "tag": "En", "severity": 1, "graded": "the default four — IZ §1",
		"desc": "Every ability with a cooldown costs two more turns of it. Basic attacks are unaffected."},
	# ---- authored by AQ at severity 4 ----
	"bloodletting": {"name": "Bloodletting", "tag": "Wo", "severity": 1, "graded": "the default four — IY's control C02d",
		"desc": "Every hit opens a wound. All attacks add %d Bleed, on both sides." % [BLOODLETTING_BLEED]},
	"mirrorbound": {"name": "Mirrorbound", "tag": "Mr", "severity": 5, "graded": "the incumbent — IV, graded at IY §4",
		"desc": "An attack that does not miss sends a quarter of the damage it deals back on its attacker — at least 1, even when it deals none. On both sides."},
	# ---- authored at severity 4 (Batch BB §5, AQ's authored fourth) ----
	"rot": {"name": "Rot", "tag": "Ro", "severity": 4, "graded": "the default four — IW, graded at IX §3",
		"desc": "Everyone's maximum health is halved, on both sides. It lasts the fight and no longer."},
	# ---- authored at severity 5 (Batch IN §1, re-cut at IO §1), both sides each ----
	"wasting": {"name": "Wasting", "tag": "Ws", "severity": 5, "graded": "the default four — IW, graded at IX §3",
		"desc": "At the end of every turn, whoever took it loses %d%% of maximum health — heroes and enemies alike."
			% [int(round(WASTING_PCT * 100))]},
	"thin_veil": {"name": "The Thin Veil", "tag": "Tv", "severity": 3, "graded": "the incumbent — IV, graded at IY §4",
		"desc": "Everyone deals %d%% more damage, blows and ticks alike, on both sides."
			% [int(round(THIN_VEIL_PCT * 100))]},
	"long_silence": {"name": "The Long Silence", "tag": "Ls", "severity": 3, "graded": "the default four — IW, graded at IX §3",
		"desc": "Nobody may use the same ability twice this fight. Basic attacks are exempt."},
	# ---- authored at JB §2, each a shape rather than a rate, each graded by its own reading (§3) ----
	# AMBUSHED binds the warband's side alone and says so (JB §0.1: a bargain may not pay the heroes; whether the warband feels it
	# is flavour). THE HUNTER IS NAMED BECAUSE THE PASSIVE STANDS (IO §0.5, confirmed in JB's conversation, the designer's): he
	# takes his opening turn, and only then does the warband take its run.
	# **`opening_burst` NAMES A MODIFIER THAT HANDS THE WARBAND A RUN OF FREE TURNS (JC §0.6), and a fixed encounter draws no modifier carrying it**
	# (`_fixed_modifier_pool`): a fixed encounter is a tax with no reward, so it draws the mildest shapes, and a burst opener is the one
	# shape that does not belong there. Outpaced puts the warband first and adds it no turn, so it carries nothing. The next burst card
	# carries the field and inherits the rule, with no brief.
	"ambushed": {"name": "Ambushed", "tag": "Am", "severity": 4, "graded": "the incumbent — JB §3 and JD §5, pooled at JE §2", "opening_burst": true,
		"desc": "The warband takes %s turns before any hero but the Hunter acts." % [COUNT_WORDS[AMBUSHED_WARBAND_TURNS]]},
	# OUTPACED IS §2b'S RESERVE, AUTHORED IN INVERTED'S PLACE: reading speed backwards hands the heroes' slowest body, their healer,
	# half as many turns again, and it paid them (JB §3; its built shape is in `docs/design-notes.md`). It states a rule, so it holds
	# no card figure. The Hunter's opening turn stands (IO §0.5), and the words say so. The game has no rounds, so the words speak of speed
	# (JC §0.7); `battle.OUTPACED_SPAN` stays unspoken, and a hero a hair ahead across a span's edge still goes first.
	"outpaced": {"name": "Outpaced", "tag": "Op", "severity": 2, "graded": "the incumbent — JB §3",
		"desc": "The warband moves first. A hero only goes ahead of an enemy by being clearly faster. The Hunter's opening turn stands."},
	# FRACTURED — BREAK HAS NO RATE TO MULTIPLY (JB §2c): a Broken body loses one turn and its meter empties, so the share that empties
	# is the handle and the card follows the mechanic (the designer's answer in JB's conversation).
	"fractured": {"name": "Fractured", "tag": "Fc", "severity": 1, "graded": "the default four — JB §3",
		"desc": ("A Broken body's meter does not empty. Any Break damage Breaks it again." if FRACTURED_RECOVERY_MULT == 0.0
			else "A Broken body's meter empties only %s of the way." % [SHARE_WORDS[FRACTURED_RECOVERY_MULT]])},
	# POROUS binds the heroes' side alone as the deck plays — the warband lays no barrier (JA's census read it absorbing none) — and
	# the card names no side, so it says nothing the deck does not do (JB §0.1).
	"porous": {"name": "Porous", "tag": "Po", "severity": 2, "graded": "the default four — JB §3",
		"desc": "Barriers hold %s of what they would." % [SHARE_WORDS[POROUS_BARRIER_MULT]]},
}

# The reward table reads severity and nothing else. Each entry is the list
# of reward KINDS that severity may pay; the offer picks one at random, so
# the mildest option a rung deals is sometimes gold and sometimes the merchant.
#   gold   {amount}      flat gold on victory
#   potion {}            one random consumable
#   rune   {}            one rune from the current pool, for a random hero
#   shop   {}            a merchant follows the fight (the §5 on-demand path)
#
# **BATCH HW §2 — THE MERCHANT IS AN EASY FIGHT'S REWARD (ruled).** It stood in
# severity 4's list, where a party paid the hardest modifier in the game for a
# shop it still had to pay at; it is severity 1's now, beside the 40 gold, and
# severity 4 pays its gold or a rune — what it already paid where the merchant
# was gated (HS §0c). The gate below reads every severity's list, so it still
# holds the merchant out of the run's first three nodes.
#
# **BATCH IN §1 — SEVERITY 5 IS ONE STEP FURTHER ON THE LADDER, NOT A NEW FIGURE.**
# The gold reads 40 → 80 → 140 → 220: steps of 40, 60 and 80, each twenty more than
# the last. IN's row took the largest step the table had, 80 — 300 gold; **IO §0.7
# (the designer's) reads the slope as the growing one it is**, so the next step is 100
# and the row is 320 — taking the largest existing step would flatten a curve the
# table deliberately has. It pays that or a rune, as severity 4 does.
#
# **BATCH IN §2 — THE MERCHANT IS THE REWARD OF A RUNG's MILDEST DEALT SEVERITY, NOT
# OF SEVERITY 1 ABSOLUTELY (the designer's).** HW §2's intent was the merchant on
# the mildest bargain on offer, a weak reward on a weak twist; pinned to severity 1,
# it left Ruin — whose bands never deal a 1 — the one rung with no bought merchant,
# though it pays the most gold of any. So the merchant is no severity's row: it is
# `MERCHANT_REWARD`, which `rewards_for` puts beside the gold of the one severity
# `mildest_dealt_severity` names — 1 on Wanderer and Warden, so nothing there moves
# (it is appended where it stood, behind the 40 gold, and the roll picks from a list
# of the same two in the same order), and 3 on Ruin. Read off the rung's bands,
# never off its name.
const REWARDS := {
	1: [{"kind": "gold", "amount": 40}],
	2: [{"kind": "gold", "amount": 80}, {"kind": "potion"}],
	3: [{"kind": "gold", "amount": 140}, {"kind": "rune"}],
	4: [{"kind": "gold", "amount": 220}, {"kind": "rune"}],
	5: [{"kind": "gold", "amount": 320}, {"kind": "rune"}],
}
const MERCHANT_REWARD := {"kind": "shop"}


# BATCH IY §0.5 — THE COUNT THE GLOSSARY's MODIFIER ENTRY STATES, BEHIND A DOOR: the modifiers a road deals beneath the
# severity Ruin's gambles are dealt at — graded (a modifier with no severity is dealt by none) and below that band.
# Counted off `MODIFIERS` at the door (`Classes.figure_value`), so a re-grade moves the sentence with it.
static func figure_modifiers_dealt_beneath_top() -> int:
	var top := int(DIFFICULTIES["ruin"]["gamble_band"][0])
	var n := 0
	for id in MODIFIERS:
		var sev := int(MODIFIERS[id].get("severity", 0))
		if sev >= 1 and sev < top:
			n += 1
	return n


func modifier_severity(id: String) -> int:
	return int(MODIFIERS.get(id, {}).get("severity", 0))


# The mildest severity the rung in play deals: the lowest severity of any modifier
# inside its safe band or its gamble band.
func mildest_dealt_severity() -> int:
	var def := difficulty_def()
	var lo := 0
	for id in MODIFIERS:
		var sev := modifier_severity(String(id))
		for band in [def["safe_band"], def["gamble_band"]]:
			if sev >= int(band[0]) and sev <= int(band[1]) and (lo == 0 or sev < lo):
				lo = sev
	return lo


# What an option of severity `sev` may pay on the rung in play: its row of the table,
# and the merchant behind it where `sev` is the rung's mildest dealt severity (§2).
func rewards_for(sev: int) -> Array:
	var choices: Array = (REWARDS.get(sev, REWARDS[1]) as Array).duplicate()
	if sev == mildest_dealt_severity():
		choices.append(MERCHANT_REWARD)
	return choices


func reward_text(reward: Dictionary) -> String:
	match String(reward.get("kind", "")):
		"gold":
			return "%d gold" % int(reward.get("amount", 0))
		"potion":
			return "A random consumable"
		"rune":
			return "A rune pick for one hero"
		"shop":
			return "A merchant follows the fight"
	return ""


# Three distinct modifiers, each paired with one reward its severity allows.
#
# THE SAFE SLOT IS THE POINT: every offer holds one option from the rung's safe
# band, so a wounded party always has the mildest choice the road allows. It is
# enforced by CONSTRUCTION (the first draw comes from that band) rather than by
# rejecting rolls, so it cannot fail on an unlucky table.
#
# BATCH AQ §2: the other two slots came from the severity 3-4 pool ALONE.
# They used to draw from low + high together, which was tolerable at six
# modifiers and would not have been at nineteen — twelve of them low, so most
# offers would have come out as three cheap options paying three cheap
# rewards. The pool would have got deeper and the decision blander. Filling
# from the high pool made every offer read the same way: ONE SAFE OPTION,
# TWO GAMBLES.
# BATCH BM §5, TWIST ONE: THE SAFE SLOT GETS LESS MILD WITH THE RUNG.
# BATCH IM §1 — EACH RUNG NAMES BOTH BANDS (`safe_band`, `gamble_band`, the
# ladder's own fields), AND NOTHING FALLS BACK. One field split the table here
# until IM, and at Ruin it stood at the table's top: nothing was left above it,
# both gambles fell back to the whole table, and the hardest rung dealt the
# mildest bargains (2.30 against Warden's 3.29 — EP §1 measured it, IL §2 found
# why). A fallback that turns a rung's hardest setting into its softest is the
# defect, not a safety net, so it is gone: every band is non-empty over
# MODIFIERS by construction and `check_im` §1 holds it. Where the two bands
# overlap (Ruin's safe band holds the severity-4 gambles too) a gamble skips the
# modifier the safe slot already took, so the three stay distinct. The draws
# are made exactly as the floor made them — both bands built in table order,
# shuffled safe then gamble — so a rung whose bands are the floor's own split
# (Wanderer, Warden) is dealt the same offer from the same dice.
func roll_offer() -> Array:
	var safe_band: Array = difficulty_def()["safe_band"]
	var gamble_band: Array = difficulty_def()["gamble_band"]
	var safe: Array = []
	var gambles: Array = []
	for id in MODIFIERS:
		var sev := modifier_severity(String(id))
		if sev >= int(safe_band[0]) and sev <= int(safe_band[1]):
			safe.append(String(id))
		if sev >= int(gamble_band[0]) and sev <= int(gamble_band[1]):
			gambles.append(String(id))
	safe.shuffle()
	gambles.shuffle()
	var picked: Array = []
	if not safe.is_empty():
		picked.append(safe.pop_front())
	for id in gambles:
		if picked.size() >= 3:
			break
		if not picked.has(id):
			picked.append(id)
	if picked.size() < 3:
		push_error("roll_offer: the %s rung's bands deal %d options, not three — a band is short over MODIFIERS" % [
			String(difficulty_def()["name"]), picked.size()])
	var offer: Array = []
	for id in picked:
		var sev := modifier_severity(String(id))
		var choices: Array = rewards_for(sev)
		# BATCH HS §0 — THE BARGAIN'S BOUGHT MERCHANT IS GATED WITH THE MAP'S (ruled):
		# a player who traded a bargain's gold FOR a merchant is the lowest-gold case
		# in the game, and a merchant he cannot shop at is no reward. At an elite in
		# the run's first `SHOP_GATE_NODES` nodes the option still comes, and pays
		# from what is left of its severity's list — at the rung's mildest severity,
		# where the merchant stands since IN §2 (severity 1 from HW §2), its gold.
		if shop_gated(slot_idx + 1):
			choices = choices.filter(func(r): return String(r.get("kind", "")) != "shop")
		offer.append({"modifier": String(id),
			"reward": (choices.pick_random() as Dictionary).duplicate()})
	offer.shuffle()
	return offer


# BATCH BM §5, TWIST TWO: FIXED ENCOUNTERS CARRY A MODIFIER, which before BM
# they never did. The mini-boss, the three zone bosses and the end boss are
# the only nodes a route cannot duck, so a modifier on them is a real
# escalation the player has to build against rather than route around.
# It is NOT a bargain: there is no offer, no choice and NO REWARD — the
# modifier is the rung's, not something the player bought. Rung 3 only.
const FIXED_MODIFIER_NODES := ["miniboss", "boss", "endboss"]
# BATCH IN §1 — THE SEVERITIES A FIXED ENCOUNTER DRAWS FROM, STATED AS A BAND. It read
# `>= 3` while the table topped at 4, so it drew from 3–4; the severity-5 four are a
# BARGAIN's — priced with a reward a fixed encounter never pays — and the band keeps
# Ruin's mini-boss and bosses on severity 3–4. **CONFIRMED AT IO §0.4 (the designer's)**:
# a modifier with no reward is not a bargain. Which modifiers stand there is the grades', so
# IO §2's re-grade moved the band's contents (IO's report says what it draws now).
const FIXED_MODIFIER_BAND := [3, 4]


func arm_fixed_modifier(node_type: String) -> void:
	if not arms_fixed_modifier(node_type):
		return
	# Never stack two. Since IR §1a no node that arms one is offered a bargain, so nothing
	# else can have armed a modifier here; the guard stays, so a second call is a no-op.
	if pending_modifier != "":
		return
	pending_modifier = String(_fixed_modifier_pool().pick_random())


# The modifiers a fixed encounter draws from: the deck's severities inside `FIXED_MODIFIER_BAND`, less any that hands the warband
# free turns (JC §0.6, the field on `MODIFIERS`' Ambushed row).
func _fixed_modifier_pool() -> Array:
	var pool: Array = []
	for id in MODIFIERS:
		if bool(MODIFIERS[id].get("opening_burst", false)):
			continue
		var fx_sev := modifier_severity(String(id))
		if fx_sev >= int(FIXED_MODIFIER_BAND[0]) and fx_sev <= int(FIXED_MODIFIER_BAND[1]):
			pool.append(String(id))
	return pool


# BATCH IR §1a — A NODE THAT ARMS A FIXED MODIFIER OFFERS NO BARGAIN (the designer's). The two never
# met: in play the map armed Ruin's mini-boss its modifier and `accept_offer` overwrote it with the
# bargain taken, and the sim took the bargain first and the arm's never-stack guard skipped it, so a
# Ruin mini-boss fought the bargain alone. **The meeting is removed, not arbitrated**: a fixed modifier
# is difficulty with no reward and a bargain is a twist that pays — opposite things — and a precedence
# would leave a dealt offer doing nothing. These two answers are the one question, asked by the map,
# the sim and `resume_scene`; the mini-boss is the one node in both lists, and only on a rung that arms.
func arms_fixed_modifier(node_type: String) -> bool:
	return bool(difficulty_def()["fixed_modifier"]) and node_type in FIXED_MODIFIER_NODES \
		and not _fixed_modifier_pool().is_empty()


func offers_bargain(node_type: String) -> bool:
	return node_type in BARGAIN_NODES and not arms_fixed_modifier(node_type)


# ══ BATCH LC — THE DECAY: ONE CLOCK FOR THE WHOLE RUN (the designer's, RECORD_LC) ═════════════════════════════════════
#
# **IT RISES WITH THE ROAD AND WITH FIGHTS THAT DRAG ON, AND THE BOSSES PUSH IT BACK.** Every step on the map adds
# `DECAY_PER_STEP` (`advance`, the one mover); a won fight that ran past `DECAY_LONG_FIGHT_TURNS` turns — every unit's
# turn, `battle._turns_taken` — adds 1 for every full `DECAY_LONG_FIGHT_STEP` turns past it; beating the mini-boss
# lowers it by `DECAY_MINIBOSS_PUSH` and a zone boss by `DECAY_ZONE_BOSS_PUSH` (`decay_after_victory`, which the
# battle's victory and the sim's both call). It holds `DECAY_MAX` and never resets inside a run: a later zone starts
# darker if the road before it was slow. Ward the Road at the Peddler and three events' choices lower it too.
# **PAST EACH OF ITS MARKS** (`DECAY_MARKS`) every ordinary fight carries one twist from the deck with no reward
# (`arm_decay_twist`), its severities widening a mark at a time (`DECAY_TWIST_BANDS`), and an event's gold costs and the
# damage it deals grow by `DECAY_EVENT_GROWTH` a mark (`Events.choice_now`). Every figure is the designer's and
# provisional: balance waits until the core systems are in.
const DECAY_MAX := 100
const DECAY_MARKS := [25, 50, 75]
const DECAY_PER_STEP := 2
const DECAY_LONG_FIGHT_TURNS := 60
const DECAY_LONG_FIGHT_STEP := 10
const DECAY_MINIBOSS_PUSH := 5
const DECAY_ZONE_BOSS_PUSH := 10
const DECAY_EVENT_GROWTH := 0.25
const DECAY_WARD := 10
const DECAY_WARD_PRICE := 40
# The nodes a twist can land on: the ordinary fight. **An elite always fights a bargain** (`offer_screen.gd`: there is no
# decline), and the designer's *"a fight you bargained for keeps its own"* is IR §1a's shape — a modifier with no reward and
# a bargain never meet, the meeting removed rather than arbitrated — so an elite is not here, and `arms_decay_twist` asks
# `offers_bargain` as well, so a node that offers one never arms.
const DECAY_TWIST_NODES := ["fight"]
# The severities a twist draws from, a band per mark passed: mild past the first (the Wanderer's safe band), up to medium
# past the second, up to hard past the third. Never 5 — a bargain's alone, priced with a reward (IN §1) — and never a
# modifier that hands the warband free turns (`opening_burst`, JC §0.6), as `_fixed_modifier_pool`.
const DECAY_TWIST_BANDS := [[1, 2], [1, 3], [1, 4]]


# How many marks the clock stands at or past, 0 to `DECAY_MARKS.size()`.
func decay_mark() -> int:
	var n := 0
	for m in DECAY_MARKS:
		if decay >= int(m):
			n += 1
	return n


# The one writer: moves the clock by `points`, held inside 0 and `DECAY_MAX`, and returns how far it really moved.
func add_decay(points: int) -> int:
	var was := decay
	decay = clampi(decay + points, 0, DECAY_MAX)
	return decay - was


# What an event's gold costs and harms are multiplied by at the clock's mark (`Events.choice_now`).
func decay_event_mult() -> float:
	return 1.0 + DECAY_EVENT_GROWTH * decay_mark()


# What a won fight of `turns` turns feeds the clock: 1 for every full `DECAY_LONG_FIGHT_STEP` past the bar.
func decay_long_fight_points(turns: int) -> int:
	if turns <= DECAY_LONG_FIGHT_TURNS:
		return 0
	return floori(float(turns - DECAY_LONG_FIGHT_TURNS) / float(DECAY_LONG_FIGHT_STEP))


# What a won fight does to the clock — its length first, then the mini-boss's or a zone boss's push-back — and the line
# the victory says it in ("" when it moved nothing). The end boss is no zone boss, and nothing follows it.
func decay_after_victory(node_type: String, turns: int) -> String:
	var said := PackedStringArray()
	var fed := add_decay(decay_long_fight_points(turns))
	if fed > 0:
		said.append("the long fight feeds it (+%d)" % fed)
	var push := 0
	var who := ""
	if node_type == "miniboss":
		push = DECAY_MINIBOSS_PUSH
		who = "the mini-boss"
	elif node_type == "boss":
		push = DECAY_ZONE_BOSS_PUSH
		who = "the zone boss"
	if push > 0:
		var fell := -add_decay(-push)
		if fell > 0:
			said.append("%s's fall pushes it back (-%d)" % [who, fell])
	if said.is_empty():
		return ""
	return "THE DECAY: %s — %d of %d." % ["; ".join(said), decay, DECAY_MAX]


# The modifiers a twist draws from past `mark` marks: the deck inside the mark's band, less any `opening_burst`.
func decay_twist_pool(mark: int) -> Array:
	if mark < 1:
		return []
	var band: Array = DECAY_TWIST_BANDS[clampi(mark, 1, DECAY_TWIST_BANDS.size()) - 1]
	var pool: Array = []
	for id in MODIFIERS:
		if bool(MODIFIERS[id].get("opening_burst", false)):
			continue
		var sev := modifier_severity(String(id))
		if sev >= int(band[0]) and sev <= int(band[1]):
			pool.append(String(id))
	return pool


# Whether stepping onto a node of `node_type` arms the Decay's twist now: past a mark, a twist node, no bargain.
func arms_decay_twist(node_type: String) -> bool:
	return decay_mark() > 0 and node_type in DECAY_TWIST_NODES and not offers_bargain(node_type) \
		and not decay_twist_pool(decay_mark()).is_empty()


# Arms the twist, after the encounter is set and beside `arm_fixed_modifier` (the map's step and the sim's walk). Never
# stacks: a modifier already pending stands. The encounter carries a flag that the Decay laid the pending modifier, for
# the strip's word — a flag, never a second id the load door would have to answer for (IQ §4).
# Returns the modifier armed, or "".
func arm_decay_twist(node_type: String) -> String:
	if not arms_decay_twist(node_type) or pending_modifier != "":
		return ""
	pending_modifier = String(decay_twist_pool(decay_mark()).pick_random())
	encounter["decay_twist"] = true
	return pending_modifier


# Whether the fight's modifier is the one the Decay laid (the battle strip's head reads THE DECAY for it): the pending
# modifier, on an encounter the Decay flagged.
func is_decay_twist(mod_id: String) -> bool:
	return mod_id != "" and mod_id == pending_modifier and bool(encounter.get("decay_twist", false))


# Ward the Road's price at the Peddler: its figure, less the discount every listed price honours.
func decay_ward_price() -> int:
	return maxi(int(round(DECAY_WARD_PRICE * (1.0 - relic_add("shop_discount")))), 1)


# Why Ward the Road cannot be bought now, or "" when it can.
func ward_refusal() -> String:
	if decay_ward_slot == run_slot_number():
		return "The road here is warded already: once a visit."
	if decay <= 0:
		return "The Decay stands at 0: there is nothing to ward against."
	if gold < decay_ward_price():
		return "Needs %d gold (the heroes have %d)." % [decay_ward_price(), gold]
	return ""


# The one door: pays the price, lowers the clock by `DECAY_WARD`, marks the visit. The Peddler's button and the sim's
# bot both buy through it.
func ward_the_road() -> bool:
	if ward_refusal() != "":
		return false
	var price := decay_ward_price()
	gold -= price
	tally_add("gold_spent", price)
	add_decay(-DECAY_WARD)
	decay_ward_slot = run_slot_number()
	return true


# The meter's hover on the map: the clock and its rule, every figure read off its constant (II §0.7). Short lines: a
# default tooltip does not wrap.
func decay_words() -> String:
	var marks := PackedStringArray()
	for m in DECAY_MARKS:
		marks.append(str(int(m)))
	var tops := PackedStringArray()
	for b in DECAY_TWIST_BANDS:
		tops.append(str(int((b as Array)[1])))
	var lines := PackedStringArray()
	lines.append("THE DECAY — %d of %d%s" % [decay, DECAY_MAX,
		(", past mark %d of %d" % [decay_mark(), DECAY_MARKS.size()]) if decay_mark() > 0 else ""])
	lines.append("Each step on the map adds %d." % DECAY_PER_STEP)
	lines.append("A won fight adds 1 more for every %d turns" % DECAY_LONG_FIGHT_STEP)
	lines.append("it runs past %d (every turn counts)." % DECAY_LONG_FIGHT_TURNS)
	lines.append("Past each mark (%s):" % ", ".join(marks))
	lines.append("every ordinary fight carries a twist,")
	lines.append("no reward, of severity up to %s;" % ", ".join(tops))
	lines.append("an event's gold costs and damage grow")
	lines.append("by %d%% a mark." % int(round(DECAY_EVENT_GROWTH * 100.0)))
	lines.append("Beating the mini-boss takes off %d," % DECAY_MINIBOSS_PUSH)
	lines.append("a zone boss %d." % DECAY_ZONE_BOSS_PUSH)
	lines.append("Ward the Road at the Peddler takes off %d" % DECAY_WARD)
	lines.append("for %d gold, once a visit." % decay_ward_price())
	lines.append("Some events offer a way to push it back.")
	return "\n".join(lines)


# ══ BATCH LD — LASTING WOUNDS (the designer's, RECORD_LD) ═════════════════════════════════════════════════════════════
#
# **A HERO STILL DOWN WHEN A FIGHT IS WON TAKES A WOUND.** `wound_the_fallen` runs after the victory's sync at both sites
# (`battle._check_end` and `RunSim.on_battle_end`) and reads the key the sync writes (`BattleUnit.FELL_LAST_FIGHT`), so a
# hero raised inside the fight takes none. One of `WOUND_KINDS`, drawn evenly, a repeat counted again, up to
# `WOUND_LIMIT`; a fall past it adds nothing, and the return at the floor is untouched. A wound cuts one figure of the
# hero's spawn config by its share (`WOUND_CUTS`; `apply_wounds`, read in `battle._spawn_units`) until it is treated, and
# one rule says which: the oldest wound of the hero carrying the most, the first in the line-up on a tie
# (`wound_to_treat`, `treat_one`). The Peddler treats one for a price (`treat_wound`), three events offer a treatment (the
# `Events` verb `treat_wound`), and a zone boss's fall treats every hero's oldest (`note_zone_boss_cleared`). The wounds
# ride the member (`WOUNDS`, an array of kinds, oldest first, erased when the last goes), so no save version moved.
# Companions take none: they are no member. Every figure is the batch's and provisional: balance waits until the core
# systems are in.
const WOUNDS := "wounds"
const WOUND_KINDS := ["gash", "hand", "leg", "concussion"]
# The wound's name, its chip tag (the battle writes the same letters on the hero's chip; `check_ld` holds the two
# together), and what it weakens.
const WOUND_INFO := {
	"gash": ["Deep Gash", "Gh", "maximum health"],
	"hand": ["Broken Hand", "Bh", "Attack"],
	"leg": ["Lame Leg", "Lg", "Speed"],
	"concussion": ["Concussion", "Cn", "maximum Mana or Rage"],
}
# The spawn config's key each kind cuts, and the share one wound of it takes off. Concussion cuts the hero's own bar, Mana
# or Rage; the Sharpshooter's Focus is an engine's meter and no wound reaches it.
const WOUND_CUTS := {
	"gash": ["max_hp", 0.10],
	"hand": ["attack", 0.10],
	"leg": ["speed", 0.10],
	"concussion": ["max_resource", 0.20],
}
const WOUND_LIMIT := 3
const WOUND_TREAT_PRICE := 50


# ══ feat/event-ossuary — CAN A WOUND BE TREATED NOW: THE ONE CHECK ════════════════════════════════════════════════════
# Every treatment asks this before it treats: the events' `wounded` condition and `treat_wound` verb (the Old Spring, the
# Deserter's Stash, the Cairn of the Fallen, the Weeping Font, the Caravan's field kit), the Peddler (`treat_refusal`) and a
# zone boss's fall (`note_zone_boss_cleared`). "" when a wound can be treated; otherwise the sentence every treatment shows,
# naming the relic that bars it (a relic carrying the `bars_treatment` hook: the Silt Crown). The one way past it is a
# treatment that says it ignores it (`treat_wound {all, ignores_bar}`: the Sleeper's Hall's third reward, which the
# Crown is the alternative to).
func treat_barred() -> String:
	var by := treat_bar_name()
	return "" if by == "" else "%s is held: no wound can be treated." % by


# The name of the relic that bars treatment ("The Silt Crown"), or "" — for a surface too narrow for the sentence.
func treat_bar_name() -> String:
	for id in active_relics:
		if float((Relics.POOL.get(String(id), {}).get("hooks", {}) as Dictionary).get("bars_treatment", 0)) > 0.0:
			return String(Relics.POOL[String(id)].get("name", id))
	return ""


# Every Lasting Wound the line-up carries (the Silt Crown's count, read at the fight's spawn).
func party_wound_count() -> int:
	var n := 0
	for m in party:
		n += wounds_of(m).size()
	return n


# The kinds a member carries, oldest first; a kind this build lacks (a later build's save) is dropped at this door.
func wounds_of(member: Dictionary) -> Array:
	var out: Array = []
	for k in member.get(WOUNDS, []):
		if WOUND_KINDS.has(String(k)):
			out.append(String(k))
	return out


func wound_count(member: Dictionary, kind: String) -> int:
	return wounds_of(member).count(kind)


# What a member's spawn figure `key` is multiplied by: one, less the cut of every wound on it.
func wound_factor(member: Dictionary, key: String) -> float:
	var f := 1.0
	for kind in WOUND_KINDS:
		if String(WOUND_CUTS[kind][0]) == key:
			f -= float(WOUND_CUTS[kind][1]) * wound_count(member, kind)
	return maxf(f, 0.0)


# The wounds a member carries, taken off the hero's spawn config: in `battle._spawn_units`'s run branch, after the node
# growth and the events' Attack shift, before the unit is made. Speed stays a float; the rest stay whole numbers, never
# below 1. The resource the config opens with is held under the cut bar.
func apply_wounds(cfg: Dictionary, member: Dictionary) -> void:
	if wounds_of(member).is_empty():
		return
	var done: Array = []
	for kind in WOUND_KINDS:
		var key := String(WOUND_CUTS[kind][0])
		if done.has(key) or wound_count(member, kind) == 0 or not cfg.has(key):
			continue
		done.append(key)
		var f := wound_factor(member, key)
		if typeof(cfg[key]) == TYPE_FLOAT:
			cfg[key] = float(cfg[key]) * f
		else:
			cfg[key] = maxi(int(round(float(cfg[key]) * f)), 1)
	if cfg.has("max_resource") and cfg.has("resource"):
		cfg["resource"] = mini(int(cfg["resource"]), int(cfg["max_resource"]))


# Whether a member's bar is Mana (the Warrior's Rage opens every fight at 0 and is never carried between them).
func _wound_mana_bar(member: Dictionary) -> bool:
	return int((HERO_BASE.get(String(member.get("key", "")), {}) as Dictionary).get("mana", 0)) > 0


# A wound gained or treated moves the member's maximum health and Mana bar at once, by the change in its factor, so the
# map's bars tell the truth before the next won fight writes them exactly (`BattleUnit.sync_victory_state`). Health is
# never raised by it, only held under the maximum.
func _rescale_wounded(member: Dictionary, was_hp: float, was_bar: float) -> void:
	var now_hp := wound_factor(member, "max_hp")
	if now_hp != was_hp and was_hp > 0.0:
		member["max_hp"] = maxi(int(round(float(member["max_hp"]) * now_hp / was_hp)), 1)
		member["hp"] = mini(int(member["hp"]), int(member["max_hp"]))
	var now_bar := wound_factor(member, "max_resource")
	if now_bar != was_bar and was_bar > 0.0 and _wound_mana_bar(member):
		member["max_mana"] = maxi(int(round(float(member.get("max_mana", 100)) * now_bar / was_bar)), 1)
		member["mana"] = mini(int(member.get("mana", 0)), int(member["max_mana"]))


# The one writer of a wound: under the limit the kind joins the member and the reflection moves. Whether it landed.
func add_wound(member: Dictionary, kind: String) -> bool:
	if not WOUND_KINDS.has(kind) or wounds_of(member).size() >= WOUND_LIMIT:
		return false
	var was_hp := wound_factor(member, "max_hp")
	var was_bar := wound_factor(member, "max_resource")
	var w: Array = wounds_of(member).duplicate()
	w.append(kind)
	member[WOUNDS] = w
	_rescale_wounded(member, was_hp, was_bar)
	tally_add("wounds_taken")
	return true


# The one remover: the member's oldest wound goes, and the reflection moves back. The kind treated, or "".
func treat_one(member: Dictionary) -> String:
	var w: Array = wounds_of(member).duplicate()
	if w.is_empty():
		return ""
	var was_hp := wound_factor(member, "max_hp")
	var was_bar := wound_factor(member, "max_resource")
	var kind := String(w.pop_front())
	if w.is_empty():
		member.erase(WOUNDS)
	else:
		member[WOUNDS] = w
	_rescale_wounded(member, was_hp, was_bar)
	tally_add("wounds_treated")
	track_add("wounds_treated")
	return kind


# Whom a treatment reaches in `pool` (members, in line-up order): the one carrying the most, the first on a tie; {} when
# none carries one.
func wound_to_treat(pool: Array) -> Dictionary:
	var best: Dictionary = {}
	for m in pool:
		if wounds_of(m).size() > wounds_of(best).size():
			best = m
	return best


# The draw: every member the won fight left down takes one wound, under the limit; none at the end boss, where the run ends. [member index, kind] pairs for the
# victory card, the kind "" for a member at the limit, who takes nothing.
func wound_the_fallen() -> Array:
	var drawn: Array = []
	if is_end_boss_slot(slot_idx):
		return drawn
	for i in party.size():
		var m: Dictionary = party[i]
		if not m.get(BattleUnit.FELL_LAST_FIGHT, false):
			continue
		if wounds_of(m).size() >= WOUND_LIMIT:
			drawn.append([i, ""])
			continue
		var kind := String(WOUND_KINDS.pick_random())
		add_wound(m, kind)
		drawn.append([i, kind])
	return drawn


# What a wound of `kind` weakens, named for this member when one is given (his own bar for a Concussion).
func wound_what(kind: String, member: Dictionary = {}) -> String:
	if kind == "concussion" and not member.is_empty():
		return "maximum Mana" if _wound_mana_bar(member) else "maximum Rage"
	return String(WOUND_INFO[kind][2])


# What one wound of `kind` takes from this member, in words, its figure read off the constant (II §0.7).
func wound_cut_words(kind: String, member: Dictionary = {}) -> String:
	return "%d%% less %s" % [int(round(float(WOUND_CUTS[kind][1]) * 100.0)), wound_what(kind, member)]


# The victory card's line for the draw (`wound_the_fallen`), or "".
func wound_line(drawn: Array) -> String:
	var said := PackedStringArray()
	for d in drawn:
		var m: Dictionary = party[int(d[0])]
		var kind := String(d[1])
		if kind == "":
			said.append("%s carries %d already and takes no more" % [nameplate(m), WOUND_LIMIT])
		else:
			said.append("%s takes a %s (%s)" % [nameplate(m), String(WOUND_INFO[kind][0]), wound_cut_words(kind, m)])
	if said.is_empty():
		return ""
	return "LASTING WOUNDS:\n%s." % ";\n".join(said)


# The boss card's line for what its fall treated (`zone_boss_treated`), or "".
func wound_treated_line(pairs: Array) -> String:
	# feat/event-ossuary — a fall that treated nothing because a relic bars treatment says so, naming it.
	if pairs.is_empty() and treat_barred() != "" and party_wound_count() > 0:
		return "THE WOUNDS STAY OPEN: %s" % treat_barred()
	var said := PackedStringArray()
	for p in pairs:
		said.append("%s's %s" % [nameplate(party[int(p[0])]), String(WOUND_INFO[String(p[1])][0])])
	if said.is_empty():
		return ""
	return "THE WOUNDS CLOSE: the zone boss's fall treats\n%s." % ",\n".join(said)


# The Peddler's price for a treatment: its figure, less the discount every listed price honours.
func wound_treat_price() -> int:
	return maxi(int(round(WOUND_TREAT_PRICE * (1.0 - relic_add("shop_discount")))), 1)


# Why the Peddler cannot treat a wound now, or "" when he can.
func treat_refusal() -> String:
	if treat_barred() != "":
		return treat_barred()
	if wound_to_treat(party).is_empty():
		return "No hero carries a wound."
	if gold < wound_treat_price():
		return "Needs %d gold (the heroes have %d)." % [wound_treat_price(), gold]
	return ""


# The wound the Peddler would treat now, named ("Berserker's Deep Gash"), or "".
func treat_words() -> String:
	var m := wound_to_treat(party)
	if m.is_empty():
		return ""
	return "%s's %s" % [nameplate(m), String(WOUND_INFO[String(wounds_of(m)[0])][0])]


# The one door: pays the price and treats the oldest wound of the hero carrying the most. As often as the gold allows; the
# Peddler's button and the sim's bot both buy through it.
func treat_wound() -> bool:
	if treat_refusal() != "":
		return false
	var price := wound_treat_price()
	gold -= price
	tally_add("gold_spent", price)
	treat_one(wound_to_treat(party))
	return true


# A wound chip's hover in a fight: the wound, how many, what they take, and the way back. Short lines: a chip's hover does
# not wrap.
func wound_chip_desc(member: Dictionary, kind: String) -> String:
	var n := wound_count(member, kind)
	var cut := float(WOUND_CUTS[kind][1]) * n
	return "%s%s: %d%% less %s\nuntil treated." % [String(WOUND_INFO[kind][0]), (" x%d" % n) if n > 1 else "",
		int(round(cut * 100.0)), wound_what(kind, member)]


# The map card's hover on a hero's wounds: each one, oldest first, and the ways back, the price read off its door.
func wound_words(member: Dictionary) -> String:
	var lines := PackedStringArray()
	lines.append("LASTING WOUNDS — %d of %d" % [wounds_of(member).size(), WOUND_LIMIT])
	for kind in wounds_of(member):
		lines.append("%s: %s" % [String(WOUND_INFO[String(kind)][0]), wound_cut_words(String(kind), member)])
	lines.append("The oldest is treated first:")
	lines.append("by the Peddler for %d gold," % wound_treat_price())
	lines.append("at some events, or when a zone boss falls.")
	return "\n".join(lines)


# The accepted option, armed for the battle about to start.
func accept_offer(option: Dictionary) -> void:
	pending_modifier = String(option.get("modifier", ""))
	pending_reward = (option.get("reward", {}) as Dictionary).duplicate()
	# BATCH GF — THE BARGAIN TAKEN IS PART OF THE STEP IN FLIGHT, SO IT IS SAVED
	# THE MOMENT IT IS TAKEN. Without this a quit mid-fight would resume onto the
	# offer screen, and the terms of one fight could be chosen twice.
	if not encounter.is_empty():
		encounter["bargain"] = option.duplicate(true)
		save_run()


# BATCH GF — THE BARGAIN IS ROLLED ONCE FOR AN ENCOUNTER AND KEPT ON IT.
# The offer screen rolled in its `_ready`, which cost nothing while a quit on
# that screen threw the fight away with it. Now a resume puts the party back in
# front of the same screen, and a roll on every open would turn a quit into a
# reroll of the terms — FD §1's rule, that a repair recomputed on every screen
# open is a reroll, which is a different feature. `roll_offer` stays a pure
# roll, because the suites sample it hundreds of times.
func encounter_offer() -> Array:
	if not (encounter.get("offer") is Array):
		encounter["offer"] = roll_offer()
		save_run()
	return encounter["offer"]


# Pay the accepted option's reward. Called on VICTORY — the modifier is the
# price and the reward is what clearing it under that price bought, which is
# also the only reading the "a merchant follows the fight" reward supports.
# Returns the human line the victory screen prints, and whether a merchant
# is owed.
func claim_reward() -> Dictionary:
	var reward := pending_reward
	pending_reward = {}
	pending_modifier = ""
	# BATCH GF — THE FIGHT IS WON, SO THE STEP IS FINISHED, AND THIS IS WHERE IT
	# IS SAID. Every run-mode victory calls this before its first save, which is
	# what makes it the place: every save from here on carries the encounter
	# marked `resolved`, and `resume_scene` never re-enters a resolved one — so a
	# won fight cannot be fought, or paid, twice. The record is marked rather
	# than erased because the completion summary still reads it.
	if not encounter.is_empty():
		encounter["resolved"] = true
	if reward.is_empty():
		return {"text": "", "shop": false}
	match String(reward.get("kind", "")):
		"gold":
			var amount := int(round(int(reward.get("amount", 0))
				* (1.0 + relic_add("gold_find_mult"))))
			gold += amount
			tally_add("gold_earned", amount)
			return {"text": "+%d gold (the bargain)" % amount, "shop": false}
		"potion":
			var id: String = random_loot()
			# BATCH CT §3/§7: the bargain's potion is a grant like any other, so
			# it splits the same three ways. NO SLOT is a swap offer waiting on the
			# map; a FULL STACK is still the flat refusal Batch AN wrote — and the
			# refusal now names the type's OWN cap instead of a hardcoded "six",
			# which stopped being true the moment §4 gave three items smaller ones.
			if offer_item(id):
				return {"text": "The bargain offered a %s — no room in the pouch.\nChoose on the map." \
					% ITEM_INFO[id][0], "shop": false}
			if add_item(id) < 1:
				return {"text": "The bargain offered a %s — the heroes are already carrying %d."
					% [ITEM_INFO[id][0], item_stack_cap(id)], "shop": false}
			return {"text": "+1 %s (the bargain)" % ITEM_INFO[id][0], "shop": false}
		"rune":
			# ══ BATCH FM §2 — THE BARGAIN IS PAID FOR, SO IT MAY NOT PAY
			#    NOTHING IN SILENCE ═══════════════════════════════════════════
			#
			# **THE MODIFIER IS THE PRICE** (see this function's own header:
			# *"the reward is what clearing it under that price bought"*), so a
			# player reaches this line having already fought the harder fight.
			# It used to `return {"text": ""}` on an empty triple with the
			# comment `# runes off`, and that was exhaustive while the generated
			# family floored every draw. FM §1 gives the empty a second cause a
			# real run reaches, and paying a bought reward with a blank line is
			# the worst of the four sites — the player has no way to tell it
			# from a reward that never fired.
			#
			# **THE PICK PREFERS SOMEONE IT CAN ACTUALLY PAY**, which is the
			# idiom `events.gd`'s own rune verb already uses one function over
			# (it prefers a payable hero with a free slot and falls back to any payable one).
			# `party.pick_random()` was exhaustive when every hero could always
			# take one; now a random pick can land on the one exhausted hero in
			# a party of four and throw the reward away. The fallback keeps the
			# random pick so the empty case still names a hero.
			# feat/party-picks — the bargain's rune is a party cache now: four runes from across the classes, one taken.
			if not award_party_runes("bargain"):
				if runes_mode() == "off":
					return {"text": "", "shop": false}
				return {"text": "RUNE (the bargain): nothing left to hand over — no rune is left that any hero can take.",
					"shop": false}
			return {"text": "RUNE (the bargain): the heroes may choose one of %d."
				% (party_picks.back() as Dictionary)["offer"].size(), "shop": false, "pick": true}
		"shop":
			pending_shop = true
			return {"text": "A merchant follows the fight.", "shop": true}
	return {"text": "", "shop": false}


# ---------- Batch BK §3/§5: what follows a cleared slot ----------

# NOTHING ROLLS BEHIND A FIGHT ANY MORE. `roll_merchant` (40% with a
# four-slot drought floor), `roll_event` (25%), `slots_since_merchant`,
# `MERCHANT_CHANCE`/`MERCHANT_FLOOR`/`EVENT_CHANCE` and the `pending_after`
# queue are all DELETED, not left unreachable — the merchant and the event
# are map nodes now, and a node you can see coming is the whole point of
# putting them on the board. A rolled merchant and a routed merchant are two
# economies; keeping the roll would have run both.
#
# THE ONE SURVIVOR is the bargain's "a merchant follows the fight" reward,
# and it survives because it is BOUGHT rather than rolled: the player took a
# bargain's modifier to get it (the rung's mildest since IN §2). One boolean, not a queue.
var pending_shop := false


# Where a screen goes when it is done. The bought merchant is the only thing
# that can sit between a victory and the map.
func next_after_scene() -> String:
	if pending_shop:
		pending_shop = false
		return "res://scenes/shop.tscn"
	return "res://scenes/map.tscn"


# BATCH GF — WHERE A RESUMED RUN IS PLACED, DECIDED HERE AND NOWHERE ELSE.
# `main_menu._on_continue` loads the save and asks this. It used to open the map
# every time, and the map reads the position — which the node's own save had
# already moved onto the node, so whatever stood on it was walked by. In order:
#   * an EVENT drawn and not answered opens again: the same event;
#   * an ENCOUNTER stepped onto and not won is fought again FROM ITS OPENING —
#     the same warband, reset, and the same bargain: the offer screen, showing
#     the same three, if none was taken yet, and the battle if one was. The
#     fight itself is never saved, so a quit inside one restarts it, and nothing
#     it would have paid is paid until it is won (`claim_reward` marks it
#     resolved before the victory's first save). BATCH GH: the party comes back
#     as it stood at the quit, not at the step — the battle writes its health,
#     Mana, pouch, fallen and standing beasts to the save as each loss lands
#     (`battle._bank_party_losses`), so what the abandoned fight spent stays spent;
#   * a MERCHANT the bargain bought and the player never reached is visited —
#     what the victory card's Continue does;
#   * a ZONE BOSS beaten on a board not yet left is left — what the card's
#     one button does, which descends or, on the final board, restores. A v12 save standing there cannot say whether the boss
#     fell, and it descends too: re-fighting a boss that DID fall would bank its
#     talent points and its relic twice, and staying is a board with nothing
#     left on it to press.
# Anything else opens the map, as it always did. Every branch that changes the
# run saves before it returns, so a second quit resumes to the same place.
func resume_scene() -> String:
	if pending_event != "":
		return "res://scenes/event.tscn"
	if encounter_pending():
		# BATCH IR §1a — the map's question, asked again: a node that armed its fixed modifier
		# offers no bargain, so a resumed Ruin mini-boss goes back to its fight, not to an offer.
		if offers_bargain(String(encounter.get("type", ""))) \
				and not encounter.has("bargain") and not encounter.has("from_event"):
			return "res://scenes/offer.tscn"
		return "res://scenes/battle.tscn"
	# BATCH MA — a trade paid for is answered: back to the Peddler, whose screen opens on its three.
	if not pending_trade.is_empty():
		return "res://scenes/shop.tscn"
	if pending_shop:
		var shop := next_after_scene()
		save_run()
		return shop
	if slot_idx == BOSS_SLOT:
		leave_zone_boss()
		save_run()
	return "res://scenes/map.tscn"


# An encounter the party stepped onto and has not won. A wipe or a forfeit
# clears the save outright. BATCH GH: a fight quit after its last hero fell and
# before the defeat screen IS pending, with every hero at 0 — the fall reaches
# the save as it lands — and the battle decides that defeat the moment it opens.
func encounter_pending() -> bool:
	return not encounter.is_empty() and not bool(encounter.get("resolved", false))


# Arm the event an EVENT node draws when the party steps onto it.
# Returns false when nothing is eligible (the pool is spent for this run and
# every requirement filtered) — the caller walks on rather than showing an
# empty screen.
func begin_event_node() -> bool:
	pending_event = Events.pick(self)
	if pending_event == "":
		return false
	seen_events.append(pending_event)
	if not sim_run:
		Profile.note_event(pending_event)
	return true


# ---------- Batch AN §6: attrition ----------

# Winning ANY battle heals the party this much (a hero still down at its end
# takes the relics' adds and not this, `clearing_heal`). It rides the SAME
# `victory_heal_pct` hook the Chalice of Dawn already uses rather than a new
# one, so the relic's 10% stacks on top for 25% and there is still exactly
# one read site for "how much does a victory heal".
const SLOT_HEAL_PCT := 0.15


func victory_heal_pct() -> float:
	return SLOT_HEAL_PCT + relic_add("victory_heal_pct")


# ---------- Batch AN §4: the mini-boss ability upgrade ----------
#
# A generic upgrade attaches to ONE ability the hero already owns and makes
# it better. Upgrades STACK on the same ability (two different upgrades on
# Overpower is legal) but the SAME upgrade cannot be taken twice in a run —
# a run of "+50% damage" three times over is a number, not a decision.
#
# A POOL OF EIGHT since Batch BH (it opened at four). Stored on the
# member as `upgrades` = [{id, ability}], and READ AT BATTLE SPAWN by
# `apply_upgrades` below (Batch AP — before that the pick was recorded and
# nothing acted on it).
#
# THE OFFER NOW DRAWS THREE FROM EIGHT RATHER THAN THREE FROM FOUR, so any
# given upgrade appears about half as often. That is the point — variety
# across runs — but it also means A HERO CAN FINISH A RUN HAVING BEEN OFFERED
# A POOL THAT NEVER INCLUDED THE ONE THEIR BUILD WANTED. That is correct for a
# roguelike, not a bug, and the archived changelog and master.html say so.
#
# TWO DESCRIPTIONS WERE CORRECTED IN BATCH AP, because they were authored
# before anything read them and both named the wrong thing:
#   Effortless zeroes `cost` ONLY and never `faith_cost` — Mercy is the Holy
#   Cleric's identity resource and a free Resurrection is a different game.
#   Swift was written as "+2 initiative speed", but delays across the whole
#   roster are short enough that subtracting 2 would take most abilities to
#   near-zero. It is a 25% cut, floored at 1.0 until CZ §4, instead — the one balance
#   judgement in that batch, flagged rather than buried.
# BATCH BH §1 — THE POOL GOES FROM FOUR TO EIGHT. The recorded ceiling is
# about eight and eight is the TARGET, not a step toward twelve: a hero draws
# three upgrades a run, so a pool much past eight stops being felt as a reward.
#
# The four originals move damage, cooldown, cost and delay. The four new ones
# were chosen for axes those do not touch — Break, breadth, armor and status
# reliability — so a SECOND upgrade on the same ability is far more likely to
# mean something. Every existing rule is unchanged: AP's eligibility filter,
# the never-twice-per-run rule, the stack-on-one-ability rule, application
# AFTER `Talents.apply_from_tree`, and AU §1's use of the pool as the generic
# talent fallback.
#
# THREE CORRECTIONS TOWARD THE CODE, because the brief named fields the game
# does not have or does not use. Each is reported rather than forced:
#
#   1. THE BRIEF'S `bd` IS `pressure`. Break damage on an Ability has always
#      lived in `Ability.pressure`; there is no `bd` field. Weighted doubles
#      `pressure` and its eligibility reads it.
#
#   2. WIDENED DOES NOT ACCEPT `aoe`, AND THAT IS AP §3's OWN RULE. An `aoe`
#      ability already strikes EVERY living enemy, so there is no additional
#      target to add — Widened on Blizzard would read as a reward and do
#      nothing, which is exactly the dud the eligibility filter exists to
#      prevent. It fits `random_hits`/`multi_hits` alone.
#
#   3. NO HERO ABILITY IN THE GAME SETS `status_chance` BELOW 1.0 — the only
#      writers are enemy kits in data/enemies.json, which no upgrade can ever
#      reach. On its authored eligibility Certain would have been a pool entry
#      that could never be offered. THE RELIABILITY AXIS THE HERO ROSTER
#      ACTUALLY HAS IS `bleed_chance` (Hack and Slash and Wildstrikes both roll
#      0.5, and the Relentless talent existed to buy exactly this until FX), so Certain
#      covers both fields: the axis the brief asked for, through the door the
#      game actually has.
#
# AND ONE REPLACEMENT, on the brief's own instruction. `up_sure` (Sure — "the
# Perfect window on its skill check is doubled") WAS NOT WRITTEN. §1 required
# the window to be verified as a readable value at its site first, and at the
# time it was not. **THE MECHANISM IS RECORDED ONCE, IN `battle.gd`'s
# `SC_PROFILE_DEFAULT` HEADER, AND IS NOT RESTATED HERE.** That header also
# records that BATCH CN §1 made the window a per-cast parameter, which removed
# the obstacle; the copy that used to stand here did not, and went on
# describing a constant CN had already deleted.
# Worse, the bot never runs the bar at all (it rolls a grade off
# hardcoded probabilities), so a widened window would be invisible to every
# instrument the project owns and its worth could never be reported. PIERCING
# takes the slot instead: armor is an axis nothing else in the pool touches,
# and "the number lands against less" composes with Honed rather than
# duplicating it.
#
# BATCH CN UPDATE — THE FIRST OBJECTION IS GONE AND THE SECOND IS NOT. The
# window IS a parameter now (`battle.SC_PROFILE_DEFAULT`, handed to the check
# per cast), and the zone rect is resized from the same dictionary that grades,
# so a widened Perfect window would be graded and DRAWN correctly. `up_sure` is
# writable. IT WAS STILL NOT WRITTEN AT CN, because the harder objection stands
# untouched: **the bot never runs the bar.** It rolls a grade off hardcoded
# probabilities, so a widened window remains invisible to every sim the project
# owns, and an upgrade whose worth cannot be measured is one nobody can tune.
const ABILITY_UPGRADES := {
	"up_damage": {"name": "Honed", "desc": "+50% damage."},
	"up_cooldown": {"name": "Quickened", "desc": "-2 turns cooldown (minimum 0)."},
	"up_free": {"name": "Effortless",
		"desc": "Costs no Rage / Mana (Mercy is unaffected)."},
	"up_speed": {"name": "Swift", "desc": "Arrives 25% sooner."},
	"up_break": {"name": "Weighted", "desc": "Break damage doubled."},
	"up_wide": {"name": "Widened",
		"desc": "Strikes one additional target, or lands one additional hit."},
	"up_pierce": {"name": "Piercing",
		"desc": "Ignores half the target's armor (on top of any it already pierced)."},
	"up_certain": {"name": "Certain", "desc": "Its status application always lands."},
}

# THE ORDER THE GENERIC TALENT FALLBACK PICKS IN (Batch AU §1): Honed,
# Quickened, Effortless, Swift — first one that FITS the ability and is not
# already on it. A Dictionary's key order is stable in GDScript, but the
# fallback's priority is a DESIGN decision rather than an authoring accident,
# so it is written down separately and the test asserts both lists agree.
#
# BATCH BH §1 — THE FOUR NEW ONES GO AFTER THE FOUR OLD ONES, AND THAT IS A
# COMPATIBILITY SURFACE RATHER THAN A PREFERENCE. This list is what every
# ability-granting talent node fell back on, until DO, when its grant collided
# with an already-owned copy, so a node that granted Honed yesterday had to grant
# Honed today. Appending keeps every existing fallback byte-identical; inserting
# anywhere else would have silently re-pointed live nodes.
const UPGRADE_PRIORITY := ["up_damage", "up_cooldown", "up_free", "up_speed",
	"up_break", "up_wide", "up_pierce", "up_certain"]


# Does this upgrade have anything to change on this ability? An upgrade
# offered on an ability it cannot touch (Honed on Heal, Effortless on a
# 0-cost basic) reads as a reward and does nothing, which is the whole bug
# the wiring exists to close.
#
# BATCH CZ §4 — "SWIFT FITS EVERYTHING BECAUSE EVERY ABILITY HAS A DELAY" WAS
# TRUE FOR EIGHT BATCHES AND STOPPED BEING TRUE WITHOUT A LINE CHANGING HERE.
# CY capped the pure buffs at 1.0 and Swift's floor was a literal 1.0, so on 52
# cards the reward became a no-op — the exact dud this function exists to refuse,
# arriving through the one branch that never asked. It asks now.
func upgrade_fits(id: String, ab: Ability) -> bool:
	match id:
		"up_damage":
			return ab.damage > 0
		"up_cooldown":
			return ab.cooldown > 0
		"up_free":
			return ab.cost > 0
		"up_break":
			# `pressure` IS Break damage — there is no `bd` field.
			return ab.pressure > 0
		"up_wide":
			# `aoe` is deliberately absent: it already hits every living enemy.
			return ab.random_hits > 0 or ab.multi_hits > 0
		"up_pierce":
			# Armor only matters to a hit that deals damage, and an ability
			# already piercing everything has nothing left to take.
			return ab.damage > 0 and ab.armor_pierce < 1.0
		"up_speed":
			# BATCH CZ §4 — SWIFT NO LONGER "FITS EVERYTHING". It fits every
			# ability that is not already AT the floor, which is the honest
			# version of the same claim and the one that stops the reward being
			# offered where it buys nothing. Nothing in the shipped game sits at
			# the floor today (the cheapest card is a capped buff at twice it),
			# so this changes no offer — it is what keeps the dud closed if a
			# later batch authors something cheaper.
			return ab.delay > Ability.DELAY_FLOOR
		"up_certain":
			# Either reliability roll, and NEITHER when it is already a
			# certainty — a guaranteed status offered "Certain" is the dud.
			return (not ab.applies_status.is_empty() and ab.status_chance > 0.0 \
					and ab.status_chance < 1.0) \
				or (ab.bleed_build > 0 and ab.bleed_chance < 1.0)
	return true


# Stamp every upgrade this hero has taken onto the matching ability in an
# ASSEMBLED kit, and return {ability name: [upgrade names]} of what actually
# landed — the battle tooltip names upgrades off that return, so it can only
# ever advertise an upgrade that really applied.
#
# CALLED FROM EXACTLY TWO SITES, the two that assemble a kit: the hero spawn
# in battle.gd and the hero's live config (`hero_live_config`, the sheet's
# assembly, moved out of party_screen.gd at IH §5). (RunSim reloads the
# battle scene, so it inherits the battle.gd site and needs no third call.)
#
# ORDER IS LOAD-BEARING: this runs AFTER `Talents.apply_from_tree` and after
# the equipped-rune pass, never before. Several talents SET an ability field
# rather than add to it until FX, so an Effortless applied first would have
# been silently overwritten by the talent. Upgrades go last, so they always win.
#
# An entry naming an ability the hero no longer holds is skipped in silence:
# it can happen across a spec reroll and is not an error.
#
# BATCH AU §1: `talent_fallbacks` is the list of ability names whose TREE NODE
# collided with an already-owned copy (recorded by Talents at the grant site,
# passed straight through from the cfg). Each one takes the highest-priority
# eligible upgrade it does not already carry. THEY ARE RESOLVED HERE, LAST,
# because AP's ordering rule is load-bearing — a talent or rune that SETS an
# ability field would otherwise silently overwrite an upgrade applied earlier.
# THEY BYPASS THE ONCE-PER-RUN RULE ON PURPOSE: that rule governs the mini-boss
# PICK POOL, and a talent-granted upgrade is not a mini-boss pick, so it must
# neither consult `has_upgrade` nor be written into `member["upgrades"]`.
func apply_upgrades(member: Dictionary, abilities: Array,
		talent_fallbacks: Array = []) -> Dictionary:
	var landed: Dictionary = {}
	# What each ability already carries, so the fallback can respect "not
	# already on this ability" without a second read of the same data.
	var carried: Dictionary = {}
	for up in member.get("upgrades", []):
		var id := String(up.get("id", ""))
		var target := String(up.get("ability", ""))
		if target == "" or not ABILITY_UPGRADES.has(id):
			continue
		for ab in abilities:
			if ab.display_name != target:
				continue
			_stamp_upgrade(id, ab)
			carried[target] = carried.get(target, []) + [id]
			landed[target] = landed.get(target, []) + [upgrade_name(id)]
	for name in talent_fallbacks:
		var fb_name := String(name)
		var fb_ab: Ability = null
		for ab2 in abilities:
			if ab2.display_name == fb_name:
				fb_ab = ab2
				break
		if fb_ab == null:
			continue  # the ability left the kit — nothing to upgrade, not an error
		var pick := fallback_upgrade_id(fb_ab, carried.get(fb_name, []))
		if pick == "":
			continue  # an honest dead end; the node's tooltip said so until BM
		_stamp_upgrade(pick, fb_ab)
		carried[fb_name] = carried.get(fb_name, []) + [pick]
		landed[fb_name] = landed.get(fb_name, []) + [upgrade_name(pick)]
	return landed


# THE ONE PLACE AN UPGRADE'S EFFECT IS WRITTEN — both the mini-boss pick and
# the talent fallback go through it, so the two can never pay different
# amounts for the same named upgrade.
func _stamp_upgrade(id: String, ab: Ability) -> void:
	match id:
		"up_damage":
			ab.damage = int(round(ab.damage * 1.5))
		"up_cooldown":
			ab.cooldown = maxi(ab.cooldown - 2, 0)
		"up_free":
			# `cost` alone. faith_cost (Mercy) is never touched.
			ab.cost = 0
		"up_speed":
			# BATCH CZ §4 — THE FLOOR IS `Ability.DELAY_FLOOR`, NOT A LITERAL.
			# It WAS a literal 1.0, and CY's cap landed exactly on it: every one
			# of the 52 pure buffs came down to 1.0 and Swift stopped doing
			# anything at all on any of them, overnight and in silence. The
			# floor is written against the cap now (half of it), so the two can
			# never collide again — CR's rule, one rung further down: a value is
			# not finished when every site that COMPUTES it is updated, it is
			# finished when every site that QUOTES it is.
			ab.delay = maxf(ab.delay * 0.75, Ability.DELAY_FLOOR)
		"up_break":
			ab.pressure *= 2
		"up_wide":
			# ONE branch or the other, never both: `random_hits` and
			# `multi_hits` are alternatives at the resolve site (it reads
			# random first, then multi), so adding to both would spend the
			# upgrade on a field the cast never looks at.
			if ab.random_hits > 0:
				ab.random_hits += 1
			else:
				ab.multi_hits += 1
		"up_pierce":
			ab.armor_pierce = minf(ab.armor_pierce + 0.5, 1.0)
		"up_certain":
			# Both rolls, because eligibility admits either one — an ability
			# that only carries the bleed roll is unaffected by the first
			# line and vice versa.
			ab.status_chance = 1.0
			ab.bleed_chance = 1.0


# The generic talent fallback's choice: the first upgrade in UPGRADE_PRIORITY
# that FITS this ability (AP §3's eligibility rules, reused not re-written) and
# is not in `already`. "" when every eligible upgrade is already on it — the
# node grants nothing, and until BM the hero screen said so rather than
# staying silent.
func fallback_upgrade_id(ab: Ability, already: Array = []) -> String:
	if ab == null:
		return ""
	for id in UPGRADE_PRIORITY:
		var uid := String(id)
		if already.has(uid):
			continue
		if upgrade_fits(uid, ab):
			return uid
	return ""


# What a hero's tree node would actually hand them if its grant collided right
# now, as a sentence — the hero screen's collision line until BM. "" when the node has
# nothing to say (it does not grant an ability, or the hero does not own it).
# Reads `member["upgrades"]` for what the ability already carries, which is the
# same data apply_upgrades reads, so the tooltip cannot promise a second Honed.
func fallback_line(member: Dictionary, payload: Dictionary) -> String:
	var name := Talents.granted_name(payload)
	if name == "" or not Talents.owns_ability(member, name):
		return ""
	match Talents.collision_kind(payload):
		"none":
			return ""
		"authored":
			return "You already have %s — this node upgrades it instead." % name
	var ab: Ability = Classes.pool_ability(name)
	if ab == null:
		return ""
	var already: Array = []
	for up in member.get("upgrades", []):
		if String(up.get("ability", "")) == name:
			already.append(String(up.get("id", "")))
	var pick := fallback_upgrade_id(ab, already)
	if pick == "":
		return "You already have %s, and every upgrade it can take is already on it — this node grants NOTHING." % name
	return "You already have %s — this node makes it %s instead (%s)" % [
		name, upgrade_name(pick), upgrade_desc(pick)]


func upgrade_name(id: String) -> String:
	return String(ABILITY_UPGRADES.get(id, {}).get("name", id))


func upgrade_desc(id: String) -> String:
	return String(ABILITY_UPGRADES.get(id, {}).get("desc", ""))


# ══ BATCH ID §1a — WHAT AN OFFERED UPGRADE DOES TO THE CARD IT NAMES ══════════════════
#
# **THE UPGRADES SECTION SHOWS THE CARD BEING UPGRADED AND WHAT THE UPGRADE DOES TO IT.**
# `upgrade_desc` says what an upgrade does to any card (*+50% damage.*); this says what it
# does to THIS one, in the figures the draft card already prints: the card's computed block
# (`Classes.computed_block`, the one builder) with every upgrade the hero already holds on
# it, then again with this one — and each line that moved, as the line's own words with the
# changed figures shown old → new (*Damage: 35% → 52%*, *Cooldown: 4 turns → 2 turns*). A
# line the upgrade takes away reads `→ none`. **"" when nothing the block prints moves**
# (Piercing and Certain change a figure the block does not show), and the section then
# shows the upgrade's own sentence alone. Stamped through `_stamp_upgrade`, the one writer,
# on copies the hero's kit never sees.
func upgrade_preview(member: Dictionary, up: Dictionary) -> String:
	var name := String(up.get("ability", ""))
	var id := String(up.get("id", ""))
	var base: Ability = Classes.pool_ability(name)
	if base == null or not ABILITY_UPGRADES.has(id):
		return ""
	var res := String(Classes.hero_config(String(member.get("key", ""))).get("resource_name", ""))
	# `pool_ability` builds a fresh card at every call (an `Ability` is not a Resource and has no
	# `duplicate`), so the two copies are two calls, each stamped with what he holds on it.
	var now: Ability = base
	var after: Ability = Classes.pool_ability(name)
	for held in member.get("upgrades", []):
		if String((held as Dictionary).get("ability", "")) == name:
			_stamp_upgrade(String((held as Dictionary).get("id", "")), now)
			_stamp_upgrade(String((held as Dictionary).get("id", "")), after)
	_stamp_upgrade(id, after)
	var a: PackedStringArray = Classes.computed_block(now, 0, res).split("\n")
	var b: PackedStringArray = Classes.computed_block(after, 0, res).split("\n")
	var out := PackedStringArray()
	var used := {}
	for line in a:
		var head := String(line).get_slice(":", 0) if String(line).contains(":") \
			else String(line).get_slice(" ", 0)
		var match_line := ""
		for j in b.size():
			var other := String(b[j])
			var oh := other.get_slice(":", 0) if other.contains(":") else other.get_slice(" ", 0)
			if oh == head and not used.has(j):
				match_line = other
				used[j] = true
				break
		if match_line == String(line):
			continue
		if match_line == "":
			out.append("%s → none" % String(line))
		else:
			out.append(_changed_tokens(String(line), match_line))
	for j in b.size():
		if not used.has(j) and not a.has(b[j]):
			out.append("none → %s" % String(b[j]))
	return "\n".join(out)


# One line of the block before and after, shown as the label the change sits under and only
# the figures that differ, old → new: the first and last differing words bound the change, and
# the label is the nearest word ending in a colon before it (with the word before that, when
# it is one — *Initiative cost:*), so *BD: 16 → 32* reads apart from the damage beside it.
static func _changed_tokens(was: String, now: String) -> String:
	var x := was.split(" ", false)
	var y := now.split(" ", false)
	var lo := 0
	while lo < x.size() and lo < y.size() and x[lo] == y[lo]:
		lo += 1
	var hx := x.size() - 1
	var hy := y.size() - 1
	while hx >= lo and hy >= lo and x[hx] == y[hy]:
		hx -= 1
		hy -= 1
	var k := lo - 1
	while k > 0 and not String(x[k]).ends_with(":"):
		k -= 1
	k = maxi(k, 0)
	if k > 0 and String(x[k]).ends_with(":") and String(x[k - 1]).is_valid_identifier():
		k -= 1
	var head := " ".join(x.slice(k, lo))
	var olds := " ".join(x.slice(lo, hx + 1))
	var news := " ".join(y.slice(lo, hy + 1))
	return ("%s %s → %s" % [head, olds, news]).strip_edges()


# Has this hero already taken this upgrade, on any ability? THIS IS AP'S
# ONCE-PER-RUN RULE and it has exactly two consumers, `roll_upgrade_offer` and
# `upgrade_choice` — i.e. the MINI-BOSS PICK POOL.
#
# BATCH BK: A BOUGHT UPGRADE IS SKIPPED HERE. The blacksmith writes into the
# same `member["upgrades"]` list on purpose (one list is what makes a bought
# upgrade land, wear its ↑ and hover exactly like an awarded one), and if this
# function counted those entries then buying Honed in zone 1 would quietly
# delete Honed from that hero's mini-boss offers for the rest of the run —
# a purchase eating out of the award economy, which is the subtler half of
# §9's "a blacksmith purchase must not consume a mini-boss slot". The flag is
# read HERE and nowhere else: `apply_upgrades` stamps bought and awarded
# entries identically, and the never-twice-on-one-ability check in
# `roll_blacksmith_offer` counts both, because that one is about the ABILITY
# rather than about either pool.
func has_upgrade(member: Dictionary, id: String) -> bool:
	for up in member.get("upgrades", []):
		if String(up.get("id", "")) == id and not bool(up.get("bought", false)):
			return true
	return false


# Three {id, ability} candidates: an upgrade the hero has not taken, paired
# with an ability THAT UPGRADE CAN ACTUALLY CHANGE. Fewer than three when the
# hero has taken most of the pool, or when an upgrade has nothing to land on —
# the picker shows what exists rather than padding.
#
# BATCH AP added the pairing filter. Before it, the roll took a random owned
# name, so Honed could be offered on Heal (damage 0), Effortless on Blood
# Price (cost 0) and Quickened on a basic (cooldown 0).
func roll_upgrade_offer(member: Dictionary) -> Array:
	var abilities: Array = owned_ability_names(member).filter(
		func(n): return String(n) != "Strike")
	if abilities.is_empty():
		return []
	# Resolve each owned name ONCE through the existing resolver — there is no
	# second one, deliberately. A name it cannot resolve (a class core attack,
	# a kit override) is dropped: the filter has nothing to read on it, and an
	# unfiltered pairing is exactly what this is here to stop.
	var live: Dictionary = {}
	for n in abilities:
		var ab: Ability = Classes.pool_ability(String(n))
		if ab != null:
			live[String(n)] = ab
	var ids: Array = ABILITY_UPGRADES.keys().filter(
		func(id): return not has_upgrade(member, String(id)))
	ids.shuffle()
	var offer: Array = []
	for id in ids:
		var eligible: Array = live.keys().filter(
			func(n): return upgrade_fits(String(id), live[n]))
		if eligible.is_empty():
			continue  # nothing this upgrade can touch — dropped, not paired with a dud
		offer.append({"id": String(id), "ability": String(eligible.pick_random())})
		if offer.size() == 3:
			break
	return offer


func award_upgrade_pick(member: Dictionary) -> bool:
	var offer := roll_upgrade_offer(member)
	if offer.is_empty():
		return false
	note_pick_earned(member, "upgrade")
	member["up_candidates"] = member.get("up_candidates", []) + [offer]
	member["up_picks_owed"] = int(member.get("up_picks_owed", 0)) + 1
	return true


# ---------- Batch BK §3: the blacksmith ----------

# THE GOLD SINK. Batch BJ measured 63% of every run's gold going UNSPENT, with
# 13.6 shop-rune refusals a run for no free slot against 6.8 for the reserve —
# slots are what binds, not prices, so more shop stock could never have fixed
# it. A BLACKSMITH CONSUMES NO SLOT. It sells the ability upgrade Batch AP
# already wired, filtered by AP §3's eligibility rules, marked with the same ↑
# on the same chip. This is that system with a price tag on it and no new
# machinery underneath.
#
# PRICE IS SET FROM BJ'S NUMBERS, NOT FROM A GUESS, and the arithmetic is
# written down so the next batch can argue with it rather than re-derive it:
# 2386 gold earned and 881 spent a run at 36 encounters is 1505 dead. At 48
# encounters that scales to ~2050 before the merchant's frequency change makes
# it worse. A route walks ~2 blacksmiths a zone, so 6 visits at these prices
# is 150+150+225+225+300+300 = 1350 — about two thirds of the dead gold, which
# leaves the potion economy something to breathe with. Zone-scaled so late
# gold still has somewhere to go.
const BLACKSMITH_PRICES := [150, 225, 300]


func blacksmith_price() -> int:
	var base: int = int(BLACKSMITH_PRICES[clampi(zone_idx, 0,
		BLACKSMITH_PRICES.size() - 1)])
	return maxi(int(round(base * (1.0 - relic_add("shop_discount")))), 1)


# Three {member_idx, id, ability} pairings, drawn across the WHOLE party.
#
# TWO RULES, AND THE DIFFERENCE BETWEEN THEM IS THE WHOLE POINT:
#   AP's once-per-run rule (`has_upgrade`) IS NOT CONSULTED. That rule governs
#   the MINI-BOSS PICK POOL — it exists so three mini-bosses cannot hand out
#   three Honeds — and a blacksmith is not that pool. A player may buy Honed in
#   zone 1 and again in zone 3 on a different ability, which is what makes gold
#   a real second axis into the same system.
#   Never twice on ONE ability still holds, and it is enforced here: a pairing
#   whose (ability, upgrade) the hero already carries is never offered. Buying
#   the same upgrade twice on the same ability is the dud AP §3 exists to stop.
#
# Fewer than three when the party has bought most of what fits — the counter
# shows what exists rather than padding.
func roll_blacksmith_offer() -> Array:
	var pool: Array = []
	for i in party.size():
		var member: Dictionary = party[i]
		var carried := {}
		for up in member.get("upgrades", []):
			carried["%s|%s" % [String(up.get("ability", "")),
				String(up.get("id", ""))]] = true
		for n in owned_ability_names(member):
			var name := String(n)
			if name == "Strike":
				continue
			var ab: Ability = Classes.pool_ability(name)
			if ab == null:
				continue  # unresolvable (a class core attack) — AP drops these too
			for id in ABILITY_UPGRADES:
				var uid := String(id)
				if carried.has("%s|%s" % [name, uid]):
					continue
				if not upgrade_fits(uid, ab):
					continue
				pool.append({"member_idx": i, "id": uid, "ability": name})
	pool.shuffle()
	# One pairing per hero at most, so a counter never reads as three offers
	# for the Berserker and nothing for anyone else.
	var offer: Array = []
	var seen_members := {}
	for entry in pool:
		if seen_members.has(int(entry["member_idx"])):
			continue
		seen_members[int(entry["member_idx"])] = true
		offer.append(entry)
		if offer.size() == 3:
			break
	return offer


# Take the gold and stamp the purchase onto the member's own `upgrades` list —
# the SAME list the mini-boss pick writes and the same one `apply_upgrades`
# reads, so a bought upgrade lands, shows its ↑ and hovers exactly like an
# awarded one. False when the party cannot pay.
func buy_blacksmith(pairing: Dictionary) -> bool:
	var price := blacksmith_price()
	if gold < price:
		return false
	var member: Dictionary = party[int(pairing["member_idx"])]
	gold -= price
	tally_add("gold_spent", price)
	# `bought` is read by has_upgrade ALONE — see the note there. Everything
	# else in the project treats a bought upgrade and an awarded one as the
	# same thing, which is the whole point of reusing the list.
	member["upgrades"] = member.get("upgrades", []) + [
		{"id": String(pairing["id"]), "ability": String(pairing["ability"]),
			"bought": true}]
	return true


# Batch AN §4: zone bosses drew from the hero's SPEC POOL ONLY — the class
# draw Batch AH added is dropped, abilities were spec-locked then. Spec pools
# are 2-5 deep, so this offers what exists and fills short rather than
# padding from somewhere the batch just closed off.
#
# **BATCH HC §5 — AND IT ASKS THE PET GATE (ruled by the designer).** HB found a
# Beastmaster-lineage Hunter holding Lethal Aim offered Bestial Wrath, Spirit
# Bond and Primal Surge here — companion cards that sit out for him. The boss
# pools stay spec-keyed (GP). A card withheld here is withheld from the roll and
# from the top-up `ability_choice` reads through this function; a triple rolled
# before the pet was dismissed is filtered at its answer (`ability_choice`), not
# repaired away.
#
# **BATCH HE §3 — AND THE ENGINE HALF, BY RULING: IT ASKS THE WHOLE OF
# `Classes.offerable` NOW.** HC asked the pet half alone, reasoning that the
# engine half would move every engine's boss offer. **That reasoning is
# overturned, and the reason is recorded: the lineage outlives the engine it was
# chosen with**, so a hero who drops his engine keeps his lineage's boss pool and
# went on being offered cards that need the engine he no longer holds — Lunge
# 280 times in 400 to a Swordmaster whose Stances were unslotted (HD). Every
# other door that offers a card asks both halves; this one does now. What moves
# is every boss card with a row in the card gate: Lunge, Shatter, Overcharge and
# Divine Plea, which always had one; Stabilize and Primal Surge, which GT's seat
# derivation had and this table never swept until the boss asked it; and Mark of
# the Hunt, ruled Pack Bond's at HE §2 (`docs/reports/HE.md` §3).
#
# **LINEAGE RULING (the designer, 20 Dec) — THE POOL IS THE CLASS'S, NOT THE LINEAGE'S**
# (`Classes.boss_pool`): every boss card of his class, whichever core he took or holds, so a
# hero who took a spine at class selection is paid from it too. `offerable` still asks the
# engines he holds.
func roll_spec_ability_offer(member: Dictionary) -> Array:
	if String(member.get("spec", "")) == "" and not bool(member.get("awakened", false)):
		return []
	var owned: Array = owned_ability_names(member)
	var left: Array = Classes.offerable(Classes.boss_pool(String(member.get("key", ""))).filter(
		func(n): return not owned.has(n)), held_engines(member))
	left.shuffle()
	return left.slice(0, 3)


# **BATCH EA §1 — THE FALLBACK, AND IT IS A SPEC-DRAFT CARD THE HERO DOES NOT
# HOLD.** Read ONLY when `roll_spec_ability_offer` comes back empty; the boss
# pool above is untouched and is still the first thing a zone boss reaches for.
#
# WHY THIS POOL AND NOT ANOTHER, RECORDED HERE SO IT IS NOT RE-LITIGATED: it is
# the only candidate that keeps a zone-boss award feeling like a zone-boss
# award. A rune returns `[]` in a runes-off run (`roll_rune_candidates` does),
# which reintroduces the same hole somewhere else, and gold does not move the
# depth table at all — all fourteen awards stay lost as ABILITY awards. And it
# is spec-locked, so AN §4's ruling holds: nothing arrives here that a sibling
# spec alone can reach.
#
# THE POOL CAN EMPTY NOW, AND BATCH EG IS WHAT CHANGED THAT — SAID HERE RATHER
# THAN LEFT FOR THE GATE TO FIND. EA wrote this arithmetic against a flat cap
# of seven: a hero held at most `ABILITY_SLOT_CAP - core_slots(spec)` earned
# abilities, FOUR or three for Holy, against spec draft pools of 10 to 13, so
# the floor was SIX cards — twice the three an offer wants. **EG BREAKS BOTH
# TERMS.** The cap is a ladder to TEN, so the loadout alone reaches seven; and
# the POOL is unbounded, because a benched card is kept, so what a hero owns is
# every card he has ever taken rather than every card he currently carries.
# `owned_ability_names` reads the pool, so the fallback's filter is what widens.
# **`check_ea` §1 derives the live floor every battery run and asserts it is
# never zero** — the arithmetic is measured there and is not restated here,
# because a second copy of a number is what goes stale.
#
# AND IT DELIBERATELY DOES NOT CONSULT `draft_refused`, which is the one
# judgement call in this function. Three reasons, the last decisive:
# `roll_spec_ability_offer` has never consulted it either, so filtering here
# would make the fallback stricter than the channel it belongs to; refusal is
# the DRAFT channel's own memory, built so the next DRAFT offer does not
# re-present what was just turned down, and a zone boss is a different and
# rarer event; and a run that declines enough offers could drain the floor
# back below three, which is the exact defect this function exists to close.
# **BATCH GP — IT WAS `roll_spec_fallback_offer` AND IT READS THE CLASS POOL
# NOW.** The rename is the point: keyed through the SPEC it returned nothing at
# all for a hero who took a spine (`spec == ""` → `[]`), so the merge would
# otherwise have left the second tier silent for exactly the heroes GK created.
# It reads `Classes.draft_pool` — the one pool — and it asks the same engine
# gate the draft offer asks, because a zone-boss award paying a card the hero
# can never cast is the defect GP §2 exists to close arriving through the other
# channel.
func roll_draft_fallback_offer(member: Dictionary) -> Array:
	if String(member.get("spec", "")) == "" and not bool(member.get("awakened", false)):
		return []
	var owned: Array = owned_ability_names(member)
	var left: Array = Classes.draft_pool(String(member.get("key", ""))).filter(
		func(n): return not owned.has(n))
	left = Classes.offerable(left, held_engines(member))
	left.shuffle()
	return left.slice(0, 3)


# **`roll_class_fallback_offer` STOOD HERE AND WENT WITH THE POOL MERGE (GP).**
# EH §1 added it as a THIRD tier — boss pool -> spec draft pool -> class-wide
# pool — because the spec draft pool could be emptied and EA had chosen it on a
# claim that it could not be. **The merge answers that by depth instead of by a
# tier**: the fallback above now reads all 34 to 41 cards of the class, which is
# everything both old tiers held, so a second reader of the same names would
# only be a way for the two to disagree.
#
# **WHAT MUST NOT BE RE-DERIVED, BECAUSE EH's REASONING IS STILL BINDING:**
# **DO NOT WRITE THAT THE FALLBACK CANNOT EMPTY.** EA chose its tier on exactly
# that claim and the claim was true when written and false one batch later — EG
# made the cap a LADDER (so the loadout bound alone floors as low as 3, and 2
# for the Occultist) and made a benched card KEPT, so `owned_ability_names`
# reads a pool the slot cap does not bound at all and the true worst case floors
# at ZERO. What holds the floor up is arithmetic, not structure: emptying the
# chain means OWNING every name in the class pool — 34 to 41 — and one offer
# pays at most one card. `check_ea` §1 derives both bounds every run.
#
# **AND THE MERGE ADDS A SECOND WAY TO EMPTY IT THAT NEITHER EA NOR EH HAD:**
# the ENGINE GATE (GP §2). A hero holding no engine is never offered the 34
# cards that read one, so his reachable pool is smaller than his class pool and
# the floor is lower than the depth suggests. Derived per class in
# `docs/reports/GP.md` §2 and printed by `check_gp` §2.
#
# **A ZONE-BOSS AWARD MUST ALWAYS PAY SOMETHING REAL**, which is EA's ruling and
# is not overturned: the baseline it replaced was SILENCE —
# `_award_ability_picks` skipped the hero with no acknowledgement at all, so a
# boss died and the victory card did not name them.


# ══ feat/fight-modifiers — THE RUN's TRACKING ════════════════════════════════════════════════════════════════════════
# One writer for every count (`FightMods.TRACK_KEYS` names them and says what moves each). A count only ever grows, and a
# sim's or a gate's run counts in memory like any other run.
func track_add(key: String, amount := 1) -> void:
	if amount <= 0:
		return
	run_track[key] = int(run_track.get(key, 0)) + amount
	# feat/event-oath-stone — an oath that watches this count reads it now (out of a fight; a fight's end reads its own).
	Oaths.on_track(self, key)


func track(key: String) -> int:
	return int(run_track.get(key, 0))


# A fight's end, booked once: its length in unit turns, and whether a hero fell in it (raised again or not).
func track_fight(turns: int, heroes_fell: int) -> void:
	track_add("fights")
	run_track["fight_turns_last"] = maxi(turns, 0)
	track_add("fight_turns_total", turns)
	run_track["fight_turns_longest"] = maxi(track("fight_turns_longest"), turns)
	run_track["hero_fell_last_fight"] = 1 if heroes_fell > 0 else 0
	if heroes_fell > 0:
		track_add("fights_a_hero_fell")
		track_add("heroes_fallen", heroes_fell)
