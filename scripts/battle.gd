# Battle manager: builds the arena, runs the initiative loop, and owns all combat UI.
# Phase 1 prototype: 3 heroes vs 3 orcs, Pressure/Break, timing skill checks.
extends Node2D

signal _ability_picked(ability)
signal _target_picked(unit)
signal _skill_done(grade)

# BATCH LQ — THE KEYWORD DOOR (`scripts/keywords.gd`): the ability box's words draw Bleed bold and red.
const Keywords := preload("res://scripts/keywords.gd")
const Oaths := preload("res://scripts/oaths.gd")  # feat/event-oath-stone — the oath's watch opens and closes with the fight
const Look := preload("res://scripts/look.gd")  # ART PREVIEW — the pixel-art skin the fight's theme wears (`_fight_theme`)
const RidgeWatch := preload("res://scripts/ridge_watch.gd")  # feat/event-ridge-watch — the opening a scouted elite fight was seen to have

# BATCH CY §1 — ONE BASELINE, AND IT LIVES ON THE ABILITY. The delay is an
# ability's property, and `Ability` is where the pure-buff cap has to be written
# (it is applied in `Ability.make`, which `ability.gd` cannot reach out of). So
# the authored number moved there and this is the alias: every one of the twelve
# sites below still reads `BASIC_DELAY`, and there is still exactly ONE 2.0.
const BASIC_DELAY := Ability.BASIC_DELAY

# BATCH CN §1 — THE BAR IS PARAMETERIC, AND THIS DICTIONARY IS ITS DEFAULT.
#
# `PERFECT_HALF` and `GOOD_HALF` were bare constants read at exactly two places
# — `_grade_skill_check()`, which takes no arguments, and a ColorRect built once
# during UI setup — and the sweep was a 0.72s literal in `_process`. THAT IS WHY
# `up_sure` WAS NEVER WRITTEN: the window was not a parameter, so an upgrade
# meant to widen it had nothing to widen. A profile is handed to the check per
# cast instead, and every one of the five fields is read from it.
#
# **THE DEFAULT IS TODAY'S NUMBERS AND EVERY CALLER USES IT.** Nothing in this
# batch overrides it; the content that does is CO onward. A later batch that
# edits a value HERE changes every check in the game at once — the default is
# authoritative, not a fallback nobody reaches.
#
#   perfect_half / good_half — window half-widths on the 0..1 track
#   centre                   — where the Perfect window sits (0.5 = the middle).
#                              WIRED AND UNUSED: nothing in this batch moves it,
#                              which is deliberate — CO is where an off-centre
#                              bar becomes a spec's identity.
#   sweep_time               — seconds for one end-to-end pass of the marker.
#                              BATCH EY MOVED IT 0.72 -> 1.00 on the designer's
#                              ruling that the checks feel too hard, and the
#                              half-widths were deliberately LEFT ALONE: the
#                              alternative of widening them was priced and not
#                              taken, because a half-width is a fraction of the
#                              TRACK and widening it redraws what the player is
#                              aiming at. See CLAUDE.md. **AND `check_cn.gd`
#                              PINS THESE VALUES BY NUMBER — moving one here
#                              without moving `WANT_PROFILE` ships a red gate.**
#   presses                  — how many windows the sequence asks for (see
#                              `_run_skill_check`; BATCH CS replaced CN's
#                              worst-grade combine with partial credit)
#   press_taper              — BATCH CS §4: each press's windows are this
#                              fraction of the previous press's. 1.0 is the
#                              default and it is the NO-OP — every press the
#                              same width, which is what a one-press check
#                              means and what every non-Sharpshooter bar runs.
const SC_PROFILE_DEFAULT := {
	"perfect_half": 0.045,
	"good_half": 0.16,
	"centre": 0.5,
	"sweep_time": 1.00,
	"presses": 1,
	"press_taper": 1.0,
}


# ---------- BATCH CS — THE SHARPSHOOTER'S BASIC IS A SEQUENCE ----------
#
# §1 — HOW MANY PRESSES: one, plus one for every 50 Focus HELD AT THE MOMENT
# THE BAR OPENS, capped at four.
#
#   0–49 → 1     50–99 → 2     100–149 → 3     150+ → 4 (THE CAP)
#
# **THE CAP IS THE POINT AND IT IS NOT A ROUNDING CHOICE.** Focus has no
# ceiling (`FOCUS_UNCAPPED`), so an uncapped rule makes 400 Focus a nine-press
# sequence with a tightening window on his most-used action — an ability a
# player without the reflexes simply cannot use. That is the failure that sank
# timed hits in Legend of Dragoon and Mother 3, and it would land on the attack
# he presses most. **Four is the ceiling; Focus keeps climbing and the sequence
# does not.** A later batch reading four as arbitrary and raising it is the
# thing this paragraph exists to stop.
const SS_SEQ_STEP := 50          # Focus per extra press
const SS_SEQ_MAX_PRESSES := 4    # THE CAP (see above — do not raise it)

# §3 — WHAT IT PAYS. Focus, not damage: his basic already carries its damage,
# and the sequence feeds the meter his whole spec runs on, so a deep sequence
# drives Focus deep faster. Focus converts to crit CHANCE and then to crit
# MULTIPLIER (`unit.focus_crit_chance` / `focus_crit_mult`), so the damage
# increase arrives THROUGH the meter rather than beside it.
#
# **FLAGGED, NOT TUNED — `SS_SEQ_FOCUS_PER_PRESS` IS THE DESIGNER'S NUMBER.**
# At 8 a full four-press sequence pays 32 + 20 = 52 Focus against a single
# press's 8 + 20 = 28 — 1.9x — and with the passive's own +20 for a same-target
# shot on top of both, the WHOLE TURN is 72 Focus at 150 against 48 at 0, which
# is 1.5x. The ramp rewarding itself, which is §3's stated intent, and the
# figure to move if it reads hot in play.
const SS_SEQ_FOCUS_PER_PRESS := 8
# The full-sequence bonus: EVERY press landed, at any press count. A partial
# sequence pays its per-press Focus and no bonus.
const SS_SEQ_FULL_BONUS := 20
# BATCH GE §1 — THE LONG DRAW'S MISS, AND IT IS THE RUNE'S COST (ruled by the
# designer). With the rune held, the press that breaks the chain takes back
# TWICE what a press pays: the press attempted and one already banked. Taking
# back one is barely a cost, since a missed press was never earned; taking the
# whole sequence would make the rune unplayable at depth, where the chain is
# longest. **WRITTEN AGAINST `SS_SEQ_FOCUS_PER_PRESS`, NEVER AS THE 16 IT
# EVALUATES TO** — the reason is a relation, so moving the per-press figure
# moves this with it, and `check_cs` pins both the number and the relation.
# It is decided in `_pay_sequence_focus`, where partial credit already is.
const SS_SEQ_MISS_DRAIN := SS_SEQ_FOCUS_PER_PRESS * 2

# §4 — THE WINDOW TIGHTENS, BUT THE SEQUENCE DOES NOT GET HARDER.
#
# THE MODEL, WRITTEN DOWN BECAUSE NOTHING IN THIS PROJECT CAN MEASURE IT.
# CLAUDE.md already records the reason: **the bot never runs the bar** — it
# rolls a grade off fixed probabilities — so a widened window is invisible to
# every instrument the repo owns. These numbers therefore come from a stated
# model rather than from play data, and the model is the thing to argue with:
#
#   · Difficulty is TIME IN THE WINDOW, `half * sweep_time` seconds, which is
#     CN's own standing rule ("the window is authored as a FRACTION OF SWEEP
#     TIME") read as an equation.
#   · The player's timing error is Gaussian with SD ~60 ms. That single
#     assumption is what makes a modest widening buy a large drop in risk:
#     near-misses cluster at the window's edge, so the tail is steep.
#   · A press's miss-risk is that Gaussian's tail outside the Good window, and
#     the SEQUENCE's risk is the sum of its presses'. Holding that sum constant
#     is exactly §4's demand that "a four-press sequence must not be four times
#     as likely to break as a one-press cast".
#
# `SS_SEQ_OPEN[n - 1]` is the widening applied to the FIRST press's Good window
# of an n-press sequence, solved from that model. Under it the whole sequence
# lands 89.7% / 90.0% / 90.0% / 90.0% of the time at one, two, three and four
# presses — constant, which is the section's whole requirement.
const SS_SEQ_OPEN := [1.0, 1.307, 1.574, 1.861]
# Each press's windows are 85% of the previous press's, so the sequence has a
# SHAPE rather than being one press repeated. At four presses the Good half
# runs 0.350 → 0.298 → 0.253 → 0.215.
const SS_SEQ_TAPER := 0.85
# **HIS EXCEPTION IS A FIXED OFFSET, NOT A SLOPE.** The Sharpshooter's bar is
# the one sanctioned spec-level exception to "vary the character, hold the
# difficulty constant": his is meant to be harder and to pay more. It is 15%
# less timing tolerance than everybody else's — the SAME 15% at one press and
# at four, so he is harder than everyone else rather than harder the better he
# plays. Applied against `SC_PROFILE_DEFAULT` rather than baked into a literal,
# so it stays an offset FROM the default if a later batch moves the default.
const SS_SEQ_OFFSET := 0.85
# And a faster sweep, which is the "vary the character" half: his bar reads as
# a snappier instrument. Because difficulty is time-in-window, a quicker sweep
# is paid for with proportionally WIDER zones and the difficulty does not move.
const SS_SEQ_SWEEP := 0.52

# Ability hotkeys, mapped to ability slots in kit order (shown on the
# buttons). Slot 10 onward binds to SHIFT + the same key in the same order.
# BATCH EI: this read "there is no cap on how many abilities a hero holds"
# since AH. BO §2 gave earned abilities a cap and EG made it a LADDER; what
# is uncapped is the POOL, and the menu below is built from the LOADOUT.
const ABILITY_KEYS: Array = [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_A, KEY_S, KEY_D,
	KEY_F, KEY_G]
const ABILITY_KEY_NAMES := ["Q", "W", "E", "R", "A", "S", "D", "F", "G"]

# BATCH HU §1 — THE ABILITIES LIST PAGES (RULED BY THE DESIGNER: A PAGER, NOT A SLIDER).
# The list opens upward from its button, and a list taller than the screen ran off the
# top with nothing to reach the rows it lost: the debug menu's unlock-all put a Mage's
# Fireball, Frostbolt and Blizzard there, past every hotkey. **ON A ROW OF DISCRETE
# BUTTONS A SLIDER MEANS HUNTING FOR A CARD MID-FIGHT AND FINDING IT SOMEWHERE DIFFERENT
# EACH TURN; A PAGER KEEPS A CARD AT A FIXED PLACE ON ITS PAGE**, so the hand that learned
# where a card sits still finds it next turn.
#
# **A PAGE IS THE ROWS THE HOTKEYS REACH** — every key but the basic's own, then the same
# keys shifted — so page one is exactly the keyboard's page, and a page with its pager row
# still clears the top of the screen (`check_hu` §1 measures both). **THE PAGER EXISTS ONLY
# WHEN THE LIST OVERFLOWS A PAGE**: below that the list is built exactly as it always was.
# The keys keep their slots whatever page shows — a hotkey names a slot in kit order, not a
# place on a page — and no key turns a page.
const BAR_PAGE_ROWS := 17

# Batch AH: the mini-boss node is an elite warband wearing a boss's health.
const MINIBOSS_HP_MULT := 1.5

# Visual identity of each status effect: [label, chip tag, color, tooltip]
# A chip tag is its own: no two statuses show the same letters, a counter's included, and
# case does not tell two apart — a chip is read at a glance on a small sprite (HU §4, HV §1;
# `check_hu` §4a walks every tag). The rarer status of a colliding pair is the one re-tagged.
const STATUS_INFO := {
	"slow": ["Slowed", "Sl", Color(0.55, 0.65, 0.9), "-25% speed; turns arrive later."],
	"chilled": ["Chilled", "Ch", Color(0.5, 0.75, 1.0), "Stacking frost: 1 = -25% speed,\n2 = -50%, 3 = also -15% damage;\n4 stacks FREEZE the victim."],  # 4 = a HOLD when he applied them. IT §2: this figure is BattleUnit.CHILLED_FREEZE_STACKS and is PINNED to it (check_it §2), not read — a const here naming BattleUnit's const does not parse under the battle/unit cycle
	"frozen": ["Frozen", "Fz", Color(0.65, 0.88, 1.0), "Frozen solid: skips their turns until\nthe ice thaws. A Cryomancer's freeze is a\nHOLD — it never thaws on its own."],
	"burn": ["Burn", "F", Color(1.0, 0.55, 0.2), "Burning: takes damage at the start of each\nturn (%d%% of the applier's Attack).\nReapplying Burn extends the duration." % [DOT_STATUSES["burn"]]],
	# BATCH HS §3 — THE FIRST CONJUNCTION. A composed status's row is its words, as
	# every status's is; what it is MADE of is `CONJUNCTIONS` (below DOT_STATUSES),
	# and the chip's tooltip is re-built off its ingredients as they stand
	# (`BattleUnit._resync_composition`), so this description is the fallback only.
	# `Ru`, NOT `BD`: Break damage's shorthand in every log line (CG §3's precedent).
	"rupture": ["Rupture", "Ru", Color(0.86, 0.48, 0.80), "Burn and Chilled, joined: Break damage\non each turn of the hero who made it\n(or this body's, if none stands), and\nthe chill still slows. It ends when the\nshorter of the two would."],
	# BATCH KU — THE SECOND CONJUNCTION (Chilled + Cripple). Its row is its words, as Rupture's is,
	# and its chip's tooltip is re-built off its ingredients as they stand. `Sz`, NOT `Se`: Seeding
	# Embers holds that tag, and case does not tell two tags apart (HV §1).
	"seize": ["Seize", "Sz", Color(0.62, 0.70, 0.92), "Chilled and Cripple, joined: the body\nloses its next turn as it forms (a boss\nonly once Broken); the chill still slows\nand the cripple still weakens. It ends\nwhen the shorter of the two would."],
	# BATCH KX — THE THIRD CONJUNCTION (Sunder + Burn). Its row is its words, as Rupture's and Seize's are, and its chip's
	# tooltip is re-built off its ingredients as they stand. `Mf`: no other status wears it, case set aside (HV §1).
	"marrowfire": ["Marrowfire", "Mf", Color(0.96, 0.46, 0.22), "Sunder and Burn, joined: the Sunder\ndeepens a step on each turn of the hero\nwho made it (or this body's, if none\nstands), until no armor is left. It\nends when the shorter of the two would."],
	# BATCH KY — THE FOURTH CONJUNCTION (Poison + Mocked). Its row is its words, as the other three's are, and its chip's
	# tooltip is re-built off its ingredients as they stand. `Fx`: no other status wears it, case set aside (HV §1).
	"foxglove": ["Foxglove", "Fx", Color(0.62, 0.36, 0.78), "Poison and Mocked, joined: the Poison\ngains a stack on each turn of the hero\nwho made it (or this body's, if none\nstands). It ends when the shorter of\nthe two would."],
	# BATCH KZ — THE FIFTH CONJUNCTION (Ruin + Stunned). Its row is its words, as the other four's are, and its chip's tooltip
	# is re-built off its ingredients as they stand. `Rn`, NOT `Rk`: Black Rot wears that one, and case does not tell two tags
	# apart (HV §1).
	"reckoning": ["Reckoning", "Rn", Color(0.80, 0.34, 0.64), "Ruin and Stunned, joined: as it forms,\nits Ruin is primed (whatever its count),\nso the Old Gods' blast goes off as\nthis body's turn begins. It ends when\nthe shorter of the two would."],
	# BATCH LV — THE SIXTH CONJUNCTION (Tarred + Burn). Its row is its words, as the other five's are, and its chip's tooltip is
	# re-built off its ingredients as they stand. `Pf`: no other status wears it, case set aside (HV §1).
	"pitchfire": ["Pitchfire", "Pf", Color(0.90, 0.38, 0.10), "Tarred and Burn, joined: its Burn\nignores this body's fire resistance,\nand a body weak to fire still takes its\nextra. It ends when the shorter of the\ntwo would."],
	# BATCH LV — TARRED (Tar Pit): an affliction, so it is in `DEBUFF_IDS`. Its two halves are read at the status door
	# (`_apply_status`, the doubling) and where a Hunter's blow lands (`_tar_lights`).
	"tarred": ["Tarred", "Td", Color(0.52, 0.42, 0.36), "Tarred: Burn laid on this enemy lasts\ntwice as long, whoever lays it, and the\nHunter's attacks on it lay %d turn of\nBurn." % TARRED_BURN_TURNS],
	# ("bleed" had a registry row here until Batch BJ §1 — never applied by any
	# path and never displayed: the bleed chip is synthesized from bleed_buildup
	# in unit.gd with its own label and colour. Deleted, not left unreachable.)
	"sunder": ["Sunder", "D", Color(0.7, 0.7, 0.7), "-%d%% armor." % [int(round(BattleUnit.SUNDER_STEP * 100))]],
	"ward": ["Ward", "W", Color(1.0, 0.85, 0.4), "Takes 50% less Break damage."],
	"fortify": ["Fortify", "+D", Color(0.55, 0.8, 0.9), "+10% armor."],
	"barrier": ["Barrier", "Ba", Color(0.40, 0.85, 0.95), "Absorbs incoming damage."],
	"focus": ["Focus", "Fo", Color(0.35, 0.60, 1.0), "Restores 10 Mana each turn."],
	"renewal": ["Renewal", "R+", Color(0.45, 0.90, 0.50), "Restores HP at the start of each\nturn (15% of the caster's max\nhealth, set when cast)."],
	"surge": ["Surge", "A+", Color(0.80, 0.50, 1.0), "+20% attack."],
	"mocked": ["Mocked", "M!", Color(0.95, 0.5, 0.3), "Must attack the taunter."],
	"poison": ["Poison", "P", Color(0.45, 0.8, 0.3), "Takes %d%% of the applier's Attack as\nnature damage per stack at the start\nof each turn; new stacks refresh the\ntimer." % [DOT_STATUSES["poison"]]],
	"quickdraw": ["Quick Draw", "QD", Color(0.55, 0.85, 0.40), "All abilities act 50% faster;\nturns arrive sooner."],
	"parry_up": ["Parry Up", "P+", Color(0.4, 0.9, 1.0), "+%d%% parry chance." % [PRECISION_PARRY_PCT]],
	"mana_shield": ["Mana Shield", "MS", Color(0.35, 0.6, 1.0), "Regains Mana equal to 50% of the\nhealth damage of each hit taken."],
	"unity": ["Unity", "Un", Color(0.95, 0.85, 0.4), "Souls bound: the damage of every blow,\nrecoil and bleedout is split evenly\namong the heroes."],
	"bewitch": ["Bewitched", "Bw", Color(0.75, 0.35, 0.85), "Charmed: basic-attacks its own\nallies, Dazing them with every\nstrike."],
	"psychosis": ["Psychosis", "Py", Color(0.82, 0.42, 0.92), "Madness: 50% each turn to turn on\nits own — attacking a fellow, or\ncasting its helpful magic on the\nenemy side."],
	"decay": ["Decay", "Dc", Color(0.62, 0.52, 0.35), "Rotting: takes 10 Break damage at\nthe start of each turn."],
	"ruin": ["Ruin", "R1", Color(0.72, 0.32, 0.82), "Marked by the Old Gods: takes 2%%\nmore damage per stack; heroes\nstriking this unit heal. No ceiling,\ndoes not wear off; detonates every\n%dth stack." % [RUIN_THRESHOLD]],
	"ruin_primed": ["Ruin (primed)", "R!", Color(0.9, 0.3, 0.9), "The Old Gods reach through: Ruin\ndetonates as this unit's turn\nbegins — and the stacks REMAIN."],
	"hysteria": ["Mass Hysteria", "MH", Color(0.9, 0.5, 0.9), "Next turn: strikes a fellow with\nDOUBLE Break damage, Sundering\nthem."],
	"invig": ["Invigoration", "Iv", Color(0.45, 0.6, 0.95), "Restores Mana at the start of\neach turn (Dark Pact talent)."],
	"devotion": ["Devotion Aura", "DA", Color(0.95, 0.8, 0.45), "We Do Not Break: takes less Break\ndamage."],
	"tripwire": ["Tripwire", "TW", Color(0.8, 0.65, 0.35), "Retaliates against every attacking\nmelee enemy for 75% of their damage."],
	"stunned": ["Stunned", "St", Color(0.95, 0.9, 0.4), "Loses their next turn."],
	# Batch AB: the Warden's stance. The old percentage ward of the same id
	# (Shieldwall v1, "-25% damage") was a fossil and is gone — this is the
	# live ability: it raises the Block ROLL rather than bypassing it, so
	# the blocks it buys are Heavy Plating blocks and feed Tenacity/Rally.
	"shieldwall": ["Shieldwall", "SW", Color(0.6, 0.7, 0.9),
		"Braced: bonus Block chance while\nthe stance holds."],
	"empower": ["Empower", "+A", Color(0.95, 0.45, 0.35), "+25% damage dealt."],
	"exposed": ["Exposed", "E", Color(0.95, 0.9, 0.4), "Takes 15% more damage."],
	"cripple": ["Cripple", "Cr", Color(0.5, 0.4, 0.55), "-25% damage dealt."],
	# BATCH LP §5 — BLOOD LOSS, what a bleedout leaves on a body that survives it (the designer's *a blood loss*). `Lo`: Bleed's
	# counter owns `Bl`, and case does not tell two tags apart (HU §4, HV §1).
	"blood_loss": ["Blood Loss", "Lo", Color(0.72, 0.12, 0.18), "Bled white by a bleedout:\n-%d%% damage dealt." % [int(round(BLOOD_LOSS_CUT * 100))]],
	# BATCH CT §5 — the Cursed Visage's curse. WEAKER AND PERMANENT, against
	# Cripple's stronger and brief: -15% for the rest of the battle, on every
	# living enemy at once, from one button that costs no turn. The magnitude is
	# deliberately modest for exactly that reason (§4 flags the item as NOT
	# TUNED) — permanent and universal is worth far more than large and brief.
	# The chip is "Hx" and a distinctly redder purple, so it can never be read
	# as Cripple's "C" at a glance; see unit.gd's DEBUFF_IDS note for why the
	# name is Hexed and not the brief's `crippled`.
	"hexed": ["Hexed", "Hx", Color(0.72, 0.35, 0.62),
		"-15% damage dealt, for the\nrest of the battle."],
	"retaliate": ["Retaliation", "Rt", Color(0.95, 0.6, 0.25), "Counters attackers with a basic strike."],
	"dazed": ["Dazed", "Dz", Color(0.95, 0.7, 0.35), "Attacks are 20% more likely to miss."],
	# BATCH JK §1 — what the warband's Rally and Entrench lay on every standing body, bought with Malice.
	"warband_rally": ["Rally", "Ry", Color(0.92, 0.42, 0.34), "Its blows deal %d%% more damage\n(a Rally its warband bought with\nMalice)." % [int(round(MALICE_RALLY_PCT * 100))]],
	"warband_entrench": ["Entrenched", "Et", Color(0.62, 0.72, 0.86), "Its armor is multiplied by %d\n(an Entrench its warband bought\nwith Malice)." % [BattleUnit.MALICE_ENTRENCH_MULT]],
	# BATCH JL §2 — THE FOUR HEXES the warband lays on a hero (Gall on every hero since JM §0); since JO §2 each rides a damaging blow.
	"gall": ["Gall", "Ga", Color(0.62, 0.78, 0.30), "Healing received cut by %d%%\n(a hex the warband laid)." % [int(round(BattleUnit.GALL_HEAL_CUT * 100))]],
	"sap": ["Sap", "Sa", Color(0.42, 0.56, 0.86), "Resource gained cut by %d%%\n(a hex the warband laid)." % [int(round(BattleUnit.SAP_CUT * 100))]],
	"mire": ["Mire", "Me", Color(0.52, 0.50, 0.34), "-%d%% speed; turns arrive later\n(a hex the warband laid)." % [int(round(BattleUnit.MIRE_SLOW * 100))]],
	"fester": ["Fester", "Fr", Color(0.58, 0.66, 0.26), "Takes %d%% of the applier's Attack per\nstack at the start of each turn, and\ngains a stack each turn until cleansed." % [DOT_STATUSES["fester"]]],
	# BATCH JW §3 — THE DROWNED BARROW's THREE. Black Rot is a stacking disease with its own arm in `unit.add_status` (a stack an
	# application, no clock — Ruin's shape) and its own tick at the foot of `_dot_pass`, never expiring; Noxious Fumes is a term
	# of `_miss_chance`; Submerged is the one status that makes a body unpickable (`_pickable`).
	"black_rot": ["Black Rot", "Rk", Color(0.30, 0.34, 0.22), "Takes %d%% of its own maximum health per\nstack at the start of each turn. It never\nruns out; a cleanse lifts it." % [int(round(BattleUnit.BLACK_ROT_PCT * 100))]],
	"noxious_fumes": ["Noxious Fumes", "Fu", Color(0.56, 0.64, 0.30), "Single-target attacks are %d%%\nmore likely to miss." % [int(round(NOXIOUS_FUMES_MISS_PCT * 100))]],
	"submerged": ["Submerged", "Su", Color(0.30, 0.50, 0.56), "Beneath the water: no blow, card or\nspell can pick it. It still acts."],
	"shielded": ["Shielded", "Sh", Color(0.95, 0.65, 0.25), "Takes 25% less strike damage\n(the Hollow Crown's Regalia)."],
	"stand_together": ["Stand Together", "Tg", Color(0.96, 0.78, 0.30), "Takes %d%% less damage from blows\n(Stand Together, bought with the\nheroes' Resolve)." % [int(round(RESOLVE_STAND_CUT * 100))]],
	# BATCH KJ — THE REWORK's STATUSES: four afflictions the warband lays on a hero, three a body of it wears.
	"silenced": ["Silenced", "Sd", Color(0.70, 0.75, 0.95), "Only its basic attack, on each turn\nit binds (a Silence)."],
	"branded": ["Branded", "Bm", Color(0.85, 0.45, 0.35), "Each ability this hero uses costs it\n%d%% of its maximum health (a Brand)." % [int(round(BRAND_PCT * 100))]],
	"doomed": ["Doomed", "Dm", Color(0.75, 0.35, 0.45), "Every blow of the warband on this\nhero deals %d%% more (Carrion Mark)." % [int(round(MARK_PCT * 100))]],
	"singled_out": ["Singled Out", "S!", Color(0.95, 0.40, 0.30), "The warband aims every blow it\nreadies at this hero (War Cry); a\ntaunt still draws them."],
	"guarding": ["Guarding", "Gd", Color(0.60, 0.70, 0.90), "The first blow each turn aimed at\nanother body of its warband lands on\nthis guard instead. A Break or a\nDispel ends it."],
	"hunkered": ["Hunkered", "Hk", Color(0.55, 0.75, 0.85), "Takes %d%% of each blow until its next\nturn, and strikes back at each hero\nwho hits it in melee with a\nphysical blow." % [int(round(BRACE_TAKEN * 100))]],
	"fury": ["Fury", "Fy", Color(0.95, 0.30, 0.25), "Its blows deal %d%% more for the rest\nof the fight, unless a Dispel lifts it." % [int(round(ENRAGE_PCT * 100))]],
	"wrath": ["Divine Wrath", "DW", Color(1.0, 0.85, 0.35), "+15% damage dealt and +15% speed."],
	"umbral_sigil": ["Umbral Sigil", "US", Color(0.55, 0.30, 0.70), "Branded: half of every strike this\nunit takes echoes to its whole\nwarband."],
	# BATCH CK §3 — THIS FALLBACK CARRIES NO MAGNITUDE ON PURPOSE, AND THAT IS
	# THE WHOLE REASON IT WAS TOUCHED. It read "+8% damage, plus 1% per 20 blood
	# buildup on the enemy party (at cast time)": correct for `battle_shout_node`
	# 0, WRONG for 1 (12%) and 2 (18%), and silent on a duration that moves 2/3/4
	# with the same node. **THE LIVE PATH OVERWRITES IT IN THE SAME LOOP** — the
	# cast calls `update_status` immediately after `_apply_status` with a string
	# carrying the real total, base, turns and buildup — so this string is
	# probably unreachable in play. It was rewritten anyway because it is the
	# only copy of Battle Shout's number that does NOT move with the node, and a
	# later batch retuning the tiers would not think to come here. A fallback
	# with no numbers in it cannot drift. `master.html`'s §4.6 row is correct and
	# lists all three tiers; it was deliberately left alone.
	"battle_shout": ["Battle Shout", "BS", Color(0.95, 0.45, 0.30), "More damage dealt, to every hero and\nno companion. The more Bleed the enemy\nwarband carried when the shout went up,\nthe larger the bonus."],
	"blood_price": ["Blood Price", "Pr", Color(0.85, 0.25, 0.25), "Paid in his own blood:\n+25% damage dealt."],
	"deathwish": ["Deathwish", "Dh", Color(0.9, 0.3, 0.3), "Below 35% health: bonus damage —\nnothing left to lose."],
	"undying_rage": ["Undying Rage", "UR", Color(0.95, 0.25, 0.2), "Below 25% health: cannot die and\n+50% damage. The hit that would have\nkilled him ends it at 1 HP\n(once per battle)."],
	# Interpose is the only source of guaranteed charges since Batch AB, so
	# the label follows the charges rather than the ability that stopped
	# granting them — the block log names this as its source.
	"shield_charges": ["Interpose", "IP", Color(0.65, 0.72, 0.85), "The next attacks against this unit\nare BLOCKED (one charge each)."],
	"high_guard": ["High Guard", "HG", Color(0.55, 0.80, 0.95), "Takes 40% less damage."],
	# BATCH EL §1 — RENAMED Tempo -> PIVOT, to free the word for the archetype
	# tag. The mechanic did not move and neither did the status id: `tempo`
	# is internal and no player reads it, so this is the CHEAP side moving
	# (CK's Ironclad precedent — the collision was the LABEL). PIVOT is the
	# project's own word for it: this legend already said "the pivot's
	# momentum" and two comments in the strike loop call it that.
	"tempo": ["Pivot", "Pv", Color(0.4, 0.9, 1.0), "The pivot's momentum: bonus damage\nfor two turns (granted by switching\nstance)."],
	"killing_edge": ["Killing Edge", "KE", Color(0.95, 0.5, 0.35), "The Aggressive guard hunts the\nopening: bonus critical chance while\nthe stance holds."],
	"bracing": ["Bracing", "Br", Color(0.55, 0.80, 0.95), "The raised guard is harder to Break:\nbonus Constitution while the Defensive\nstance holds."],
	"elem_weak": ["Elemental Weakness", "EW", Color(0.40, 0.80, 0.75), "Elemental resistances reduced."],
	"hold_bd": ["Hold the Line", "HL", Color(0.95, 0.82, 0.45), "Takes 50% less Break damage."],
	"undying": ["Undying", "UD", Color(1.0, 0.95, 0.75), "Cannot drop below 1 HP."],
	"intercession": ["Intercession", "IC", Color(0.98, 0.92, 0.60),
		"The next lethal blow against any hero\nis refused — they survive at 1 HP and\nthe Cleric loses 1 Mercy. She must be\nholding one when it lands."],
	# Bulwark Line (Batch AL): the Warden's Shieldwall covers the line. The
	# grant rides the same Heavy Plating slice of the block roll his own
	# stance does, so what it buys is real Block, not a separate ward.
	"bulwark_line": ["Split Shield", "Bu", Color(0.72, 0.8, 0.95),
		"+%d%% Block chance (the Warden's Shieldwall)." % [SHIELDWALL_BLOCK / 2]],
	"rally_heal": ["Rallied", "Rl", Color(0.95, 0.75, 0.45), "+30% healing received\n(the Warden's Rally)."],
	"immolate": ["Immolate", "IM", Color(1.0, 0.55, 0.25), "Wrapped in his own fire: he takes %d%%\nless damage, and anything that strikes\nhim is set Burning (3 turns)." % [int(round(IMMOLATE_CUT * 100))]],
	"seeding": ["Seeding Embers", "SE", Color(1.0, 0.65, 0.3), "Empowered by a burning death:\nbonus damage on the next turn."],
	"rime": ["Rime", "Ri", Color(0.75, 0.9, 1.0), "Rimed: every stack of Chilled this\nenemy gains also chills one other\nrandom enemy."],
	# ---------- BATCH BT: THE MAGE NINE ----------
	# SLOW BURN's marker rides the ENEMY, not the Pyromancer, because the thing
	# being held is that enemy's own Burn clock — and it holds an enemy not yet
	# alight just as well, so fire laid inside the window is held too.
	"slow_burn": ["Slow Burn", "SB", Color(1.0, 0.72, 0.35),
		"Banked fire: this enemy's Burn stops\ncounting down. It still burns for its\nfull damage every turn — it just never\ngets shorter."],
	# HOARFROST ARMOR's status is `rimeguard` and NOT `hoarfrost`: that id is
	# already a severity-1 battle modifier in Run.MODIFIERS, and two things
	# wearing one word is how a chip starts lying about which one is up.
	"rimeguard": ["Hoarfrost Armor", "HA", Color(0.62, 0.85, 1.0),
		"Sheathed in ice: takes %d%% less\ndamage, and anything that strikes him\ngains %d stacks of Chilled." % [int(round(HOARFROST_CUT * 100)), HOARFROST_STACKS]],
	# ARCANE ECHO is a MARK, so it is deliberately absent from DEBUFF_IDS —
	# the `quarry`/`snare_line`/`feinted` rule. It carries the caster's name in
	# `src_name`, because the echo is HIS and a second Arcanist must not spend
	# the first one's mark.
	"arcane_echo": ["Arcane Echo", "AE", Color(0.72, 0.55, 1.0),
		"Resonating: every damaging HIT its\nmarker lands anywhere repeats at %d%%\nagainst this enemy. A Barrage\nechoes once for every bolt." % [int(round(ARCANE_ECHO_SHARE * 100))]],
	# BATCH BU — SUFFERING's drip. It is a GENUINE DEBUFF and is listed as one in
	# DEBUFF_IDS, which makes it cleansable by a mender's Cleansing Rite —
	# BT's `slow_burn` and BO's `blight` precedent, and the counterplay rather
	# than an oversight. Leaving it OUT would have been the worse error and not
	# the safer one: `_dispellable_buffs` is DERIVED (anything not a debuff is a
	# candidate), so an unlisted affliction on an enemy is something a Mage's
	# Dispel would strip FOR the enemy — `ruin_primed`'s trap through a new door.
	"suffering": ["Suffering", "Sf", Color(0.72, 0.40, 0.80),
		"A wound that thinks: gains Ruin at\nthe start of each of its own turns."],
	# ---------- BATCH CE: THE CLERIC NINE (REVISED AT BATCH CG) ----------
	# FIVE STATUSES FOR NINE ABILITIES, split the way BU's Suffering trap says to
	# split them. THREE SIT ON HOLY and are correctly absent from DEBUFF_IDS;
	# TWO SIT ON AN ENEMY and are listed there. Elevation, Blessing of the
	# Faithful and Requiem resolve inside the cast that fires them and carry
	# nothing at all, and MANTLE deliberately has no id of its own — it rides the
	# existing `barrier`, which is what makes every hop a real Divine Shield for
	# Conviction.
	#
	# BATCH CG MOVED THREE OF THE FIVE AND THE SPLIT IS UNCHANGED: `matins` is
	# `divine_presence`, `observance` is DELETED and `vespers` takes its slot —
	# a BUFF laid on an ally, so it joins the other two Holy statuses OUT of
	# DEBUFF_IDS — and `anathema` is `breaking_darkness`.
	"divine_presence": ["Divine Presence", "DP", Color(0.95, 0.88, 0.62),
		"The watch kept: %d Mercy at the start\nof every SECOND turn of hers on which\nno hero fell below the window. A fall\nbreaks that watch — the passive pays\ninstead." % [DIVINE_PRESENCE_MERCY]],
	"alms": ["Alms", "Al", Color(0.95, 0.85, 0.55),
		"What will not fit is given away:\nMercy earned at the CAP wards the hero\nwho earned it instead of being lost."],
	"vespers": ["Vespers", "Vs", Color(0.98, 0.80, 0.50),
		"The evening office said over them:\nthe next blow that would take them\nbelow the window is absorbed, up to %d%%\nof her maximum health. It fires ONCE —\nand a crossing that never happens earns\nher no Mercy." % [int(round(VESPERS_PCT * 100))]],
	# THE ABBREVIATION IS `Dk!` AND MUST NOT BE `BD`. "BD" is this game's
	# shorthand for BREAK DAMAGE in every log line and tooltip it has, and a
	# chip reading BD beside a meter filling with BD is the one abbreviation
	# that could not be allowed however well it fits the name.
	"breaking_darkness": ["Breaking Darkness", "Dk!", Color(0.80, 0.35, 0.70),
		"The dark broken over it: every source\nof Break damage lands on this unit\nharder."],
	"penance": ["Penance", "Pn", Color(0.70, 0.38, 0.78),
		"Set to penance: takes shadow damage\nequal to half of the damage it deals,\nwhoever it hits."],
	# BATCH CH — SIX STATUSES FOR NINE ABILITIES, AND THE SPLIT BETWEEN THE TWO
	# LISTS IS BU'S SUFFERING TRAP AND BW'S MARK TRAP MET AT ONE CARD. FIVE sit
	# on a HERO (`last_howl`, `succession`, `fault_line`, `stalking_horse`,
	# `downwind`) and are correctly ABSENT from `DEBUFF_IDS`. `reacquire` sits on
	# an ENEMY and is a MARK rather than an affliction, so it is absent from
	# `DEBUFF_IDS` too — a battle-long entry there reads as 999 turns remaining
	# and a mender's longest-first Cleansing Rite would take it every single
	# time — AND it is in `DISPEL_NEVER`, because `_dispellable_buffs` is DERIVED
	# from that absence and would otherwise let a Mage's own Dispel strip the
	# Sharpshooter's mark FOR the enemy wearing it.
	# Unleash, Drumfire and Cull all resolve inside the cast that fires them and
	# carry no status at all.
	"last_howl": ["Last Howl", "LH", Color(0.95, 0.75, 0.30), "The howl is sworn: every companion\nthat falls pays its whole Loyalty to\nthe hunter as strike damage, for the\nrest of the battle."],
	"succession": ["Succession", "Sc", Color(0.85, 0.70, 0.40), "The bond is handed on: a companion\nswapped in starts with HALF the\nLoyalty of the one it replaces."],
	"reacquire": ["Reacquire", "Rq", Color(0.90, 0.65, 0.25), "Named quarry: leaving this enemy\nBANKS his Focus instead of clearing\nit, and coming back gives it over."],
	"fault_line": ["Fault Line", "FL", Color(0.80, 0.55, 0.20), "Reading the fault: while his Focus\nstands ABOVE the conversion point,\nevery attack he lands also deals\nBreak damage."],
	"stalking_horse": ["Stalking Horse", "Hs", Color(0.60, 0.80, 0.45), "Playing the stalking horse: enemies\nare drawn to swing at him, and each\nattacker takes a DIFFERENT affliction."],
	"downwind": ["Downwind", "Wd", Color(0.55, 0.85, 0.55), "Downwind of the pack: every harmful\neffect any hero lands on an enemy is\ncopied onto a second one. A snare,\nVendetta's lock and a Frostbind are\nnever copied."],
	"frostbite": ["Frostbite", "Fb", Color(0.45, 0.70, 0.95), "Frostbitten: healing received\nreduced by 50%."],
	"stabilized": ["Stabilized", "St+", Color(0.55, 0.68, 0.95), "Grounded resonance: takes less\ndamage (10% per stack consumed)."],
	"overcharged": ["Overcharged", "OC", Color(0.8, 0.5, 1.0), "Overcharge is spent for this\nbattle — the storm has no feeding\nleft in it."],
	"sanctified": ["Hallowed", "Hw", Color(0.98, 0.88, 0.55), "Warded by the light: immune to\nnew debuffs."],
	"capacitor": ["Holy Capacitor", "HC", Color(0.95, 0.9, 0.6), "Stored overhealing, released by\nthe next Greater Heal."],
	"faith": ["Faith", "Fa1", Color(0.98, 0.85, 0.45), "Conviction: Divine Shield absorbs\nbuild Faith, 2 a hit — 2% mitigation\nand +1.5% damage per stack, paid on\nthe HIGHEST count held this battle.\nAt 8 the bearer is healed and the\ncount resets; the peak keeps paying."],
	"cons_ground": ["Consecrated Ground", "CG", Color(0.9, 0.82, 0.5), "Standing on holy ground: takes 15%\nless damage and reflects 10% of\ndamage taken."],
	"zeal": ["Blessing of Zeal", "Z+", Color(1.0, 0.78, 0.35), "+15% damage dealt; Faith gain\nis doubled."],
	"bulwark": ["Bulwark of Fortitude", "BF", Color(0.85, 0.9, 1.0), "The unbreakable stand: NO Break\ndamage taken, armor increased by\n50%, and 10% max health regained\neach turn."],
	"roar": ["Guardian's Roar", "GR", Color(0.85, 0.60, 0.30), "The bear stands firm: takes 25%\nless damage."],
	"loyalty": ["Loyalty", "L", Color(0.95, 0.75, 0.30), "Devotion to the Beastmaster: +5%%\nstrike damage per stack, plus this\ncompanion's own gift. The Pack Bond boon\nclimbs %d%% a stack. Past 8 the meter\nCONVERTS: further stacks feed the boon\ninstead of the strike, until the boon\nreaches its limit. Lost when the\ncompanion dies." % [int(round(BOND_STEP * 100))]],
	"blind": ["Blind", "Bd", Color(0.55, 0.55, 0.65), "Attacks are %d%% more likely\nto miss." % [int(round(BLIND_MISS_PCT * 100))]],
	"elusive": ["Elusiveness", "El", Color(0.55, 0.85, 0.75), "Hard to pin down: enemies are 25%\nmore likely to miss this companion."],
	"instinct": ["Hunter's Instinct", "HI", Color(0.85, 0.75, 0.35), "The next Quick Shots deal +10% of\nthe hunter's Attack and mend the\ncompanion for 15% of its max health."],
	"bestial": ["Bestial Wrath", "Wr", Color(0.95, 0.40, 0.25), "The companion is unleashed — Ursus:\ndoubled health and +50% armor;\nCanis: +50% damage, +10 Bleed;\nAguila: +25% damage, strikes Blind."],
	"spirit_heal": ["Spirit Bond", "Si", Color(0.45, 0.90, 0.70), "The bond mends: heals 10% of max\nhealth at the next turn start."],
	"spirit_mana": ["Spirit Flow", "SM", Color(0.40, 0.65, 0.95), "The bond restores 5% max Mana at\neach turn start."],
	"vigor": ["Vigor", "Vg", Color(0.60, 0.90, 0.45), "Spirit Bond perfected: +10% max\nhealth while it lasts."],
	"keen_eyes": ["Eagle Eyes", "EE", Color(0.65, 0.85, 0.95), "Aguila watches over the heroes:\nincreased crit chance."],
	"primal_surge": ["Primal Surge", "PS", Color(0.95, 0.60, 0.25), "The spent Loyalty burns on:\n+10% damage dealt."],
	"hunt_mark": ["Marked", "Mk", Color(0.90, 0.50, 0.20), "Marked by the hunt: the Beastmaster\nand their companion deal +25% damage to\nthis enemy, and their strikes on it\nrestore the hunter's Mana."],
	"vengeance": ["Vengeance", "Vn", Color(0.85, 0.35, 0.30), "The fallen companion's boon lives on in\nthe hunter at FULL strength for the\nrest of the battle, and he strikes\nharder for the loss."],
	"held_breath": ["Held Breath", "HB", Color(0.70, 0.90, 0.60), "The next attack is a GUARANTEED\ncritical and ignores all armor."],
	"snared": ["Snared", "Sn", Color(0.75, 0.65, 0.30), "A trap waits underfoot: the next\ntime this enemy acts it is STUNNED\nfor %d turn%s and Poisoned." % [TRAP_STUN_TURNS, "" if TRAP_STUN_TURNS == 1 else "s"]],
	# BATCH HF — Aper's rhythm, on the boar itself: how many charges since its last
	# stun, so the player sees which charge stuns and can hold Powershot for it.
	# A hero-side chip that is not a buff anyone cast, so nothing else reads it.
	"aper_rhythm": ["Rhythm", "0/3", Color(0.62, 0.45, 0.28), "Every third charge STUNS its target\nfor %d turn%s. A BOSS RESISTS UNTIL\nBROKEN." % [APER_STUN_TURNS, "" if APER_STUN_TURNS == 1 else "s"]],
	"caught": ["Caught Fast", "Ct", Color(0.75, 0.55, 0.25), "The trap's teeth hold the wound\nopen: cannot be healed."],
	"venom_coat": ["Venom Coating", "VC", Color(0.45, 0.80, 0.30), "Coated arrows: every attack applies\nPoison and refreshes its timer."],
	# ---- BATCH BO §5: the drafted abilities' statuses ----
	# Six of the eighteen carry one. The other twelve either damage outright,
	# write a field, or ride a status that already existed (Choking Smoke uses
	# the EXISTING Blind — §5 says to use it, not to author a new one).
	"null_field": ["Null Field", "NF", Color(0.75, 0.55, 0.95), "The storm folds inward: damage taken\nis reduced by %d%% per RESONANCE STACK,\nread live — it deepens as he casts." % [int(round(NULL_FIELD_PCT_PER_STACK * 100))]],
	"vow": ["Vow of Suffering", "Vw", Color(0.98, 0.85, 0.45), "The Devout carries half of it: half\nthe damage this hero takes is\nredirected to him — and every share\nhe eats kindles this hero %d Faith." % [VOW_OF_SUFFERING_FAITH]],
	"rite_return": ["Rite of Return", "RR", Color(0.95, 0.90, 0.55), "Promised the road back: the next blow\nthat would fell this hero restores\nthem to %d%% health instead, and costs\nHoly %d%% of her own." % [int(round(RITE_OF_RETURN_RESTORE_PCT * 100)), int(round(RITE_OF_RETURN_TOLL_PCT * 100))]],
	"blight": ["Blighted", "Bg", Color(0.55, 0.25, 0.45), "The well is poisoned: any healing this\nenemy receives DAMAGES it for the\nsame amount instead."],
	"covenant": ["Covenant of Ash", "CA", Color(0.60, 0.45, 0.50), "Bound to the ash: every stack of Ruin\napplied to ANY enemy also lands here."],
	"quarry": ["Quarry", "Qy", Color(0.60, 0.85, 0.45), "Named the quarry: Focus gained from\nattacking this enemy is DOUBLED.\nSwitching away still clears him."],
	"snare_line": ["Snare Line", "Ln", Color(0.75, 0.65, 0.30), "A line runs across the ground: the\nnext time this enemy acts it springs\na trap where it stands."],
	# ---- BATCH BV: the Hunter draft's statuses ----
	# THREE FOR NINE ABILITIES. Bloodbond and Ghostpack sit on the HUNTER (a
	# placed guard and a summoning window, both his), Crossfire on the
	# Sharpshooter; the other six resolve inside the cast that fires them and
	# carry nothing. `bloodbond` is applied BATTLE-LONG (-1 turns) on purpose:
	# it is a guard that waits until it FIRES, not a window that expires, so a
	# turn count would be a second rule the card never promised.
	"bloodbond": ["Bloodbond", "Bb", Color(0.85, 0.30, 0.35), "Sworn to the bond: the next blow that\nwould fell a companion is refused, and\nthe hunter takes a share of it instead.\nIt waits until it is needed — and the\nshare he takes can kill him."],
	"ghostpack": ["Ghostpack", "Gp", Color(0.60, 0.70, 0.90), "The whole pack runs, living and lost:\nEVERY companion summoned this battle\nstrikes alongside his attacks for %d%%,\nincluding the ones no longer standing." % [int(round(GHOSTPACK_SHARE * 100))]],
	"crossfire": ["Crossfire", "Cf", Color(0.95, 0.55, 0.25), "The lines are laid: every CRITICAL hit\nhe lands also strikes %d other enemies\nfor %d%% of that crit's damage." % [CROSSFIRE_SPLASH_TARGETS, int(round(CROSSFIRE_SHARE * 100))]],
	# ---- BATCH DS: the Hunter draft's defensive statuses ----
	# SIX FOR SIX ABILITIES, and five of the six sit on the HERO — which is why
	# only ONE of them (`heads_down`) is in `DEBUFF_IDS`. §4 of the brief asked
	# for all of them there; that rule governs ENEMY-SIDE AFFLICTIONS, and
	# listing a hero-side buff would put it inside the cleansable set and hand
	# a mender's Cleansing Rite the party's own work. `unit.gd`'s own list says
	# so five times over — `emberkeep`, `resonant_field`, `threshold_lock`,
	# `anointed` and `fortified` are all named there as deliberate absences for
	# exactly this reason.
	#
	# `bear_brunt` IS BATTLE-LONG (-1) FOR BLOODBOND'S REASON, and it is the
	# same reason inverted: a placed guard that waits until it FIRES is not a
	# window that expires, and the two cards are meant to read as a pair.
	# THE SHARE RIDES THE STATUS rather than a second field, so the chip a
	# player reads and the bill the callback sends are one value.
	"bear_brunt": ["Bear the Brunt", "Be", Color(0.80, 0.55, 0.30), "The companion stands in front: the\nnext blow that would fell the hunter is\nrefused, and his deepest bond takes it\ninstead. It waits until it is needed —\nand what it takes can kill it."],
	"bring_it_down": ["Bring It Down", "BiD", Color(0.85, 0.72, 0.35), "The horn has sounded: every hero deals\nmore damage while it holds. The number\nwas read off the deepest bond's\nLoyalty as it was called."],
	# `dug_in` AND `thick_hide` CARRY NO POWER FOR THEIR CUT AND THAT IS THE
	# DESIGN. Both are read LIVE at the blow — one off the Focus standing at
	# that moment, one off the afflictions standing on whoever is swinging — so
	# a number stored at cast would be a second copy that could disagree with
	# the bill. `thick_hide`'s power IS used, for the per-affliction RATE the
	# perfect raises; the cap is a constant.
	"dug_in": ["Dug In", "DI", Color(0.55, 0.70, 0.85), "Feet set: he takes less damage the\ndeeper his Focus stands — a quarter of\nit, up to %d%% less. Breaking the mark\nbreaks the cover with it." % [DUG_IN_CAP]],
	"heads_down": ["Heads Down", "HD", Color(0.70, 0.60, 0.45), "Pinned by fire: it can bring NOTHING\nbut its basic attack to bear. It still\nacts — it simply cannot reach for\nanything better."],
	"thick_hide": ["Thick Hide", "TH", Color(0.60, 0.72, 0.45), "Toughened by his own trade: he takes\nless damage for every DIFFERENT\naffliction standing on whoever is\nstriking him."],
	"salve": ["Salve", "Sv", Color(0.50, 0.85, 0.60), "Distilled from what he laid: he heals\nat the start of his turn for every\nDIFFERENT affliction standing on the\nenemies. Nothing is consumed."],
	# ---- BATCH BW: the Warrior draft's tranche-2 statuses ----
	# SEVEN FOR NINE ABILITIES, and BERSERK CARRIES TWO OF THEM BECAUSE IT HAS
	# TWO CLOCKS: `berserk` is a CHARGE COUNT that waits until spent (the
	# `feint_guard` / `mirror` shape — a turn counter would tick his doubled
	# strikes away unspent) and `berserk_risk` is an ordinary 3-turn window.
	# One card, two chips, and the player can read which is which.
	#
	# `blood_debt` and `vendetta` are both applied BATTLE-LONG (-1 turns) and
	# both are MARKS rather than debuffs: neither is in DEBUFF_IDS, for the
	# reason `feinted` is not (a battle-long entry there is cleansed first every
	# single time a mender stands). Sever and Shield Slam resolve inside the
	# cast that fires them and carry nothing.
	"reckless_abandon": ["Reckless Abandon", "RA", Color(0.95, 0.35, 0.30), "Everything thrown at it: deals more\ndamage for every %d Rage that was\nspent to buy this — and there is none\nleft to cast with." % [RECKLESS_STEP]],
	"berserk": ["Berserk", "Bk", Color(0.90, 0.25, 0.25), "Strikes banked: each of these lands\nTWICE. They count HITS, not casts, so\na multi-hit blow spends one a strike —\nand they wait until they are spent."],
	"berserk_risk": ["Berserk", "Bk!", Color(0.75, 0.20, 0.25), "Nothing held back: takes %d%% MORE\ndamage. Blood Frenzy pays for missing\nhealth, so this is the way into his\nown power band." % [BERSERK_RISK_PCT]],
	"blood_debt": ["Blood Debt", "BD!", Color(0.85, 0.20, 0.30), "The debt is named: every time this\nenemy BLEEDS OUT the Berserker heals.\nThe mark SURVIVES the bleedout, so a\nre-opened wound pays again."],
	"battle_poise": ["Battle Poise", "BP", Color(0.45, 0.88, 1.0), "The blade is answering: every attack\nhe PARRIES takes a turn off all of his\ncooldowns, and ONCE A TURN a parry also\nbuys a free GUARD CHANGE — the pivot\nalone, and it still respects that\nability's own cooldown."],
	"feigned_guard": ["Feigned Guard", "Fe", Color(0.60, 0.80, 1.0), "Showing the wrong guard: his ABILITIES\nresolve as though cast from the OTHER\nstance, and satisfy that stance's\nrequirement. His actual guard — and\neverything his passive reads — has not\nmoved."],
	"vendetta": ["Vendetta", "Vd", Color(0.90, 0.45, 0.35), "Sworn on: this enemy can attack the\nWarden and nobody else for the rest of\nthe battle, and he takes less damage\nfrom it. It ends only when one of them\ndoes."],
	"aegis_wall": ["Aegis Wall", "AW", Color(0.70, 0.85, 0.95), "The wall answers for the heroes: every\nattack he BLOCKS heals every hero for\na share of his maximum health. A blow\nthat gets THROUGH pays nothing."],
	# ---- BATCH CI: the tranche-3 Warrior's statuses ----
	# TEN CHIPS FOR NINE ABILITIES AND EVERY ONE OF THEM SITS ON A HERO, so all
	# ten are correctly ABSENT from `DEBUFF_IDS` — this is the first Warrior
	# tranche with nothing to put on an enemy at all, which is what a third made
	# of self-buffs and passive-readers looks like. Boil Over's strike leaves its
	# target nothing beyond damage and Break, and **since HZ §2 it writes no status
	# at all**: its recovery went with Blood Frenzy's per-point term when it became a
	# Rage dump, and the `boil_over` row below has had no writer since — kept, the
	# shape `spite_ranks` and `whole_forest` have. Formless carries TWO because its window
	# and the debt that window incurs are two different states and a player has
	# to be able to tell them apart on the bar.
	"unslaked": ["Unslaked", "Uk", Color(0.90, 0.30, 0.35), "The thirst does not settle: Blood\nFrenzy's floor captures the FULL bonus\nhe reaches while this holds, instead\nof half of it. Dive now and the floor\nkeeps all of it."],
	"spite": ["Spite", "Sp", Color(0.85, 0.40, 0.40), "Pure spite: less damage taken for\nevery 5% of maximum health MISSING.\nIt keeps him inside the frenzy band\nrather than lifting him out of it —\nthis is mitigation, never healing."],
	"boil_over": ["Boil Over", "Bo", Color(0.80, 0.35, 0.25), "Spent: he receives only Blood Frenzy's\nFLOOR, not the live bonus. The floor\nitself is untouched — a high one makes\nthis cost very little."],
	"anvil": ["Anvil", "Av", Color(0.75, 0.80, 0.90), "The anvil does not move: BLOCKING no\nlonger resets the Heavy Plating bonus,\nso the sawtooth becomes a staircase.\nWhile this holds RECOMPENSE is paid\nnothing — there is no reset to pay it."],
	"recompense": ["Recompense", "Rc", Color(0.85, 0.80, 0.65), "Paid for the loss: every Heavy Plating\nreset returns Rage equal to the\npercentage points it took. ANVIL\nprevents those resets, so the two\nfight each other by design."],
	"turn_the_blade": ["Turn the Blade", "TB", Color(0.80, 0.55, 0.95), "The block answers: every attack he\nBLOCKS deals Break damage back to the\nattacker, scaling on how much damage\nthe block refused."],
	"discipline": ["Discipline", "Ds", Color(0.50, 0.85, 1.0), "Held: each consecutive turn in the\nSAME stance strengthens that stance's\neffect, to a ceiling. A GUARD CHANGE\nresets the accumulation to nothing."],
	"answering_steel": ["Answering Steel", "AS", Color(0.55, 0.90, 1.0), "The blade answers: parry chance is\nraised, and every successful PARRY\ngrants Rage and takes a turn off all\nhis cooldowns. It pays TEMPO, not\ndamage."],
	"formless": ["Formless", "Fm", Color(0.65, 0.95, 1.0), "Neither guard and both: he deals MORE\ndamage AND takes less, counts as BOTH\nstances for anything that requires one,\nand cannot Guard Change — there is no\nstance to change. When it ends no\nrecoil follows."],
	"formless_recoil": ["Formless", "Fm!", Color(0.55, 0.65, 0.80), "The form is paid for: he suffers BOTH\nstances' downsides at once — more\ndamage taken and less dealt — for two\nturns."],
	# ---- BATCH DR §4: WHEELING CUT's two arrivals ----
	# TWO CHIPS FOR ONE CARD, on FORMLESS's precedent directly above: the two
	# are mutually exclusive per cast but a player can hold both across two, and
	# a single chip could not say which guard bought it. Neither is in
	# `DEBUFF_IDS` — both sit on the hero.
	"wheeling_guard": ["Wheeling Cut", "WC-", Color(0.60, 0.82, 0.98), "Came up covered: the wheel finished in\nthe Defensive guard, so he takes less\ndamage while it holds."],
	"wheeling_edge": ["Wheeling Cut", "WC+", Color(0.70, 0.90, 1.0), "Came up on the front foot: the wheel\nfinished in the Aggressive guard, so he\ndeals more damage while it holds."],
	# ---- BATCH BP: the Warrior draft's statuses ----
	# Five of the six carry one; Gut Rip is an instant. Feint carries TWO,
	# because its branches land on opposite sides of the board.
	"open_guard": ["Open Guard", "OG", Color(0.75, 0.85, 0.95), "The seam is found: this unit's attacks\nignore armor ENTIRELY."],
	"feinted": ["Feinted", "Fn", Color(0.55, 0.80, 0.95), "Sold an opening: this unit's NEXT\nattack lands on one of its own allies\ninstead. It waits until spent."],
	"feint_guard": ["Feint", "Fg", Color(0.45, 0.85, 1.0), "Charges banked: each parries one\nattack outright and returns its damage\nto the attacker. They wait until spent."],
	"covering_guard": ["Covering Guard", "Cv", Color(0.70, 0.78, 0.95), "Covered by the Warden: HIS Block\nchance is rolled against attacks aimed\nhere, and a success stops the blow\ndead. Nothing moves to him."],
	"eye_storm": ["Eye of the Storm", "ES", Color(0.85, 0.80, 0.95), "The whole field is his: damage taken\nis reduced by %d%% for every enemy he\ntaunted." % [EYE_STORM_CUT_PCT]],
	# ---- BATCH BQ: the class-wide draft's statuses ----
	# Four of the twelve carry one of their own. Magic Barrier rides the
	# EXISTING `barrier` (the same absorb pipeline Divine Shield and the vaulted
	# Arcane Barrier use — a second barrier implementation is the last thing
	# this file needs), Mirror Image carries a COUNT and a chip of its own
	# (the `mirror` chip, whose POWER carries them) because its charges must not
	# tick away on a turn count, Exhortation is banked in a field for the same
	# reason, and Magic Missiles / Chastise / Dispel / Blink / Heal
	# resolve and are done.
	"mana_well": ["Mana Well", "MW", Color(0.45, 0.65, 0.95), "The well is open: Mana regeneration\nis DOUBLED while it holds."],
	"mirror": ["Mirror Image", "MI", Color(0.70, 0.75, 0.95), "Images stand in his place: the next\nsingle-target attacks against him miss\noutright — ONE PER HIT, so a multi-hit\nblow spends one an arrow. Area attacks\nnever miss and spend none. They wait\nuntil spent."],
	"exhorted": ["Exhortation", "Ex", Color(0.98, 0.88, 0.55), "Called on: their NEXT attack deals\nbonus damage. It is BANKED — it waits\nfor the swing, however long they take."],
	"consecration": ["Consecration", "Cs", Color(0.95, 0.88, 0.60), "Blessed ground: regains %d%% of maximum\nhealth at the start of each turn." % [int(round(CONSECRATION_PCT * 100))]],
	"unburdened": ["Unburdened", "Ub", Color(0.85, 0.92, 0.70), "The weight is lifted: takes %d%% less\ndamage." % [int(round(UNBURDEN_CUT * 100))]],
	"vigil": ["Undying Vigil", "UV", Color(0.95, 0.90, 0.70), "Watched over: every heal this hero\nreceives, from ANY source, also heals\na second hero on lower health for half\nas much."],
	# ---- BATCH BR: the Hunter and Warrior class-wide draft's statuses ----
	# Six of the twelve carry one. Field Dressing, Aimed Volley, Charge and
	# Cleave resolve and are done; Bola rides the EXISTING `slow` and `cripple`
	# (two afflictions the game already has — authoring a third would be the
	# Choking Smoke mistake), and Rally hands over a turn and is gone.
	#
	# `arrows` AND `camouflage` ARE BOTH BANKED-OR-TIMED IN THEIR POWER, on the
	# Mirror Image precedent BQ set: the charge count and the evasion percentage
	# live in the status, so the chip and the arithmetic read ONE number. Arcane
	# Arrows is battle-long (-1 turns) because it waits until SPENT; Camouflage
	# carries a clock because it is time it buys.
	"arrows": ["Arcane Arrows", "AA", Color(0.72, 0.62, 0.95), "Quenched in raw magic: each attack\nalso strikes an additional random\nenemy for half damage. ONE CHARGE PER\nHIT — a three-shot volley spends\nthree. They wait until spent."],
	"camouflage": ["Camouflage", "Cm", Color(0.55, 0.72, 0.50), "Gone to ground: enemies are far less\nlikely to aim here."],
	"party_mark": ["Hunter's Mark", "HM", Color(0.85, 0.60, 0.30), "Called out: EVERY ALLY deals %d%% more\ndamage to this enemy — heroes and\ncompanions alike, not just the one who\nmarked it." % [PARTY_MARK_PCT]],
	"battle_trance": ["Battle Trance", "BT", Color(0.90, 0.55, 0.40), "Somewhere the pain cannot follow: at\nthe start of each turn, heals %d%% of\nmaximum health PLUS HALF the damage\ntaken since the last one. It arrives\nAFTER the beating, never before." % [int(round(BATTLE_TRANCE_FLOOR * 100))]],
	"warcry": ["Warcry", "Wc", Color(0.95, 0.60, 0.35), "The line is on the front foot:\n+%d%% damage dealt." % [WARCRY_PCT]],
	# BATCH CK §2: the label and the tag follow the id now. This chip read "Iron
	# Will" / "IW" while the WARDEN'S TALENT chip read "Iron Will" too, off a
	# different id (`iron_will`, set in the hero-spawn block) and a different
	# mechanic — the one collision in the game that was not deliberate. THE TAG
	# IS "Ir" AND NOT "Ic" BECAUSE `intercession` ALREADY HOLDS "IC", and two
	# chips a case-change apart is the collision again in two characters.
	"ironclad": ["Ironclad", "Ir", Color(0.80, 0.80, 0.88), "Teeth set: cannot be Stunned, Frozen,\nDazed or Broken, and takes %d%% less\ndamage. The Break meter still fills —\nto 99, and no further." % [IRONCLAD_CUT_PCT]],
	# ---- BATCH CB: the Mage draft's tranche-3 statuses ----
	# FIVE FOR NINE ABILITIES. Firedraw, Pyre Wake, Deep Winter and Cold Iron all
	# resolve inside the cast that fires them and carry nothing.
	#
	# THREE OF THE FIVE SIT ON A HERO (`emberkeep`, `resonant_field`,
	# `threshold_lock`) and TWO SIT ON AN ENEMY (`frostbind`, `unmade`) — which is
	# the split that decides the two lists below, and BU's suffering trap is why
	# it is written down rather than inferred. Both enemy-side ones are
	# AFFLICTIONS rather than marks, so both go in `DEBUFF_IDS`: that makes them
	# cleansable by a mender's Cleansing Rite (real counterplay, and neither is
	# battle-long so neither is the longest-remaining debuff every single time),
	# AND — the half that actually matters — it keeps them out of the DERIVED
	# `_dispellable_buffs` set, so a Mage's own Dispel can never strip the party's
	# work off the enemy carrying it.
	#
	# `resonant_field` DELIBERATELY CARRIES NO NUMBER, which is Null Field's rule:
	# the share is computed at the attacker block off the Arcanist's LIVE meter,
	# so stamping a value here would freeze it at cast time and delete the card.
	"emberkeep": ["Emberkeep", "Ek", Color(1.0, 0.68, 0.30), "The embers are kept: every Burn ANY\nHERO applies lands at DOUBLE duration.\nIt changes what ARRIVES — fire already\nstanding on the board is untouched."],
	"frostbind": ["Frostbind", "Bn", Color(0.55, 0.80, 1.0), "Chained to another: Chilled landing on\neither lands on both, and damage dealt\nto one is dealt to the other at %d%%.\nThe mirrored blow does not mirror back.\nIf both reach the threshold, the pair\nfreezes together." % [int(round(FROSTBIND_SHARE * 100))]],
	"unmade": ["Unmaking", "Um", Color(0.75, 0.45, 0.95), "Coming apart: this enemy cannot be\nhealed by anything at all."],
	"resonant_field": ["Resonant Field", "RF", Color(0.80, 0.55, 1.0), "Tuned to the storm: deals bonus damage\nequal to HALF the Arcanist's CURRENT\nResonance bonus. It reads his meter\nlive — as he climbs, so does this."],
	"threshold_lock": ["Threshold", "Lk", Color(0.65, 0.50, 0.90), "Bought and spent: his Resonance was\nset outright, and he can gain no more\nwhile this holds. Nothing raises it —\nnot a cast, not a crit, not a kill."],
	# ---- BATCH GO: the three statuses the nine rule engines lay ----
	# TWO SIT ON AN ENEMY AND ARE THE HEROES' WORK, SO BOTH ARE IN `DISPEL_NEVER`
	# AND NEITHER IS IN `DEBUFF_IDS` — a mark is not an affliction (GM §3's rule).
	# ONE SITS ON A HERO and is the bond's display: the bond itself is the pair of
	# references on the two units, so a chip that was taken off would take nothing.
	# THE TEXTS CARRY NO NUMBER HERE: `_lay_engine_mark` and `_covenant_bind`
	# restamp each chip off `Classes`'s constants as it lands, so the number a
	# player reads is the one the arithmetic uses (CL §1).
	"tracked": ["Tracked", "Tr", Color(0.70, 0.85, 0.40), "Tracked: every ally deals more damage\nto this enemy. When it falls, the\ntracking passes to another."],
	"judged": ["Judged", "Jd", Color(0.95, 0.85, 0.55), "Judged: damage any ally deals to this\nenemy heals every ally. When it falls,\nanother enemy is judged in its place."],
	"oathbound": ["Oathbound", "Ob", Color(0.95, 0.82, 0.55), "Bound to a Cleric: damage and healing\neither one takes are split between the\ntwo."],
	# BATCH JQ §1 — FORSAKEN: a mark the party lays on one body of the warband (Forsake, a Cleric's card). Its death feeds the
	# warband's Malice nothing — read where Malice fills, `_on_unit_died` and `_malice_on_damage`. In `DISPEL_NEVER`, not in
	# `DEBUFF_IDS`: the party's work on the enemy, as the marks above are.
	"forsaken": ["Forsaken", "Fk", Color(0.62, 0.58, 0.72), "Forsaken: its death feeds the warband\nno Malice — not the kill, and not what\nthe killing blow spent past its last."],
	# BATCH LV — BRAND OF JUDGMENT's mark: the marks' convention above (in `DISPEL_NEVER`, not in `DEBUFF_IDS`). Its id is not
	# `branded`, which is Rot Brand's on a hero. Read in `_brand_judges`.
	"judgment_brand": ["Brand of Judgment", "Jb", Color(0.93, 0.78, 0.42), "Branded by judgment: each time this\nenemy attacks one of the heroes, it\ntakes %d stacks of Ruin." % JUDGMENT_BRAND_RUIN],
	# BATCH LV — HOLD THE BREACH (a Warrior rune): on the Warrior, until his next turn. Read in `_breach_holder`.
	"hold_breach": ["Hold the Breach", "Ht", Color(0.85, 0.55, 0.35), "Holding the breach: until this hero's\nnext turn, every single-target enemy\nattack aimed at another hero lands on\nthis one instead."],
	# feat/avenger-core — PAYBACK, the Avenger's mark on an enemy: the marks' convention above (in `DISPEL_NEVER`, not in
	# `DEBUFF_IDS`), as Common Foe's. Laid in `_avenger_mark`, read in `_payback_mult`.
	"payback": ["Payback", "Pb", Color(0.90, 0.52, 0.30), "This enemy struck the Avenger. Every\nhero's attacks deal %d%% more damage to it\nuntil its next turn." % Classes.PAYBACK_PCT],
}

# Buff/Debuff keyword registry (DEBUFF_IDS) lives in unit.gd so chips can
# count debuffs live; battle code reaches it as BattleUnit.DEBUFF_IDS.

# Placeholder SFX (procedurally generated, see repo history; replace with
# licensed audio later).
const SFX := {
	"hit": preload("res://assets/sfx/hit.wav"),
	"crit": preload("res://assets/sfx/crit.wav"),
	"break": preload("res://assets/sfx/break.wav"),
	"heal": preload("res://assets/sfx/heal.wav"),
	"miss": preload("res://assets/sfx/miss.wav"),
	"parry": preload("res://assets/sfx/parry.wav"),
	"click": preload("res://assets/sfx/click.wav"),
	"perfect": preload("res://assets/sfx/perfect.wav"),
	"death": preload("res://assets/sfx/death.wav"),
	"bomb": preload("res://assets/sfx/bomb.wav"),
	"victory": preload("res://assets/sfx/victory.wav"),
	"defeat": preload("res://assets/sfx/defeat.wav"),
	"bow_attack": preload("res://assets/sfx/bow_attack.wav"),
	"bow_blocked": preload("res://assets/sfx/bow_blocked.wav"),
	"bow_impact": preload("res://assets/sfx/bow_impact.wav"),
	"strike": preload("res://assets/sfx/strike.wav"),
	"wildstrikes": preload("res://assets/sfx/wildstrikes.wav"),
	"hack_slash": preload("res://assets/sfx/hack_slash.wav"),
	"potion": preload("res://assets/sfx/potion.wav"),
}

# Damage-over-time statuses ticked at the start of the afflicted unit's turn.
# Values are the PERCENT of the applier's Attack dealt per tick (snapshotted
# when the status lands); Poison is per-stack (stacks handled at the tick
# site). The raw number doubles as the legacy fallback for tickless statuses.
# BATCH JL §2 — FESTER ticks as Poison does, a share of its applier's Attack a stack, and grows a stack a turn (`_dot_pass`).
const DOT_STATUSES := {"burn": 6, "poison": 3, "fester": 3}

# ══ BATCH HS §2 — THE CONJUNCTIONS: TWO AFFLICTIONS MEETING ON ONE BODY MAKE A THIRD ══
#
# **THE TABLE IS THE WHOLE VOCABULARY.** A row is a composed status and the
# UNORDERED pair it is made of; a pair not in it does nothing, as before HS. The
# composition is made at the status door (`_conjoin`, called from `_apply_status`
# the moment the arriving status has taken hold) and its shape is unit.gd's
# (`BattleUnit.compose` — one entry, one chip, each ingredient kept whole inside
# it). ITS TIER IS HOW MANY INGREDIENTS IT HOLDS (`BattleUnit.tier_of`), read off
# the entry and never written here, so a tier cannot disagree with its recipe.
#
# **ONE SHIPS, AND THE REASON IS RULED (HS §4): unpriced content ships in the
# smallest unit that can be FELT.** The sim cannot price a conjunction — the bot
# casts the Mage's fire before his ice (HR §4f) — so the designer's play is the
# instrument, and five at once would be five unmeasured figures with no way to
# tell which one is wrong. **SEIZE IS THE SECOND, BUILT AT KU** (the designer's *Yes, Seize
# next*, on HS §4's design: Chilled + Cripple, the target loses its turn); **MARROWFIRE IS THE THIRD,
# BUILT AT KX** (the designer's *Fire eats armor*: Sunder + Burn, the Sunder deepening on its maker's turn);
# **FOXGLOVE IS THE FOURTH, BUILT AT KY** (the designer's *Venom builds*: Poison + Mocked, HU's re-cut of Contagion, the Poison
# gaining a stack on its maker's turn); **RECKONING IS THE FIFTH, BUILT AT KZ** (the designer's *The bill comes due*: Ruin +
# Stunned, HU's re-cut of HS §4's Ruin + Broken, its Ruin primed as it forms) — the last of HS §4's five. Marrowfire and
# Contagion replaced Breach and Blight at HT §3, and Foxglove the name Contagion at KY.
#
# **THE TABLE IS WALKED IN ITS ORDER, AND THE FIRST PAIR FOUND FORMS (KU's reading 4)**: a
# status joins only a partner standing ALONE, so an ingredient already inside one composition
# never joins a second (a Chill inside a Rupture joins no Seize), and a Chill landing on a body
# that carries a Burn and a Cripple, both alone, makes a Rupture — the first row. **The order is
# load-bearing**: a row added later is added knowing which rows it yields to.
# **BATCH KX — MARROWFIRE, THE THIRD ROW (Sunder + Burn; the designer's *Fire eats armor*)**, added knowing it yields to
# both: a Burn landing where a Chill and a Sunder stand alone makes a Rupture, and the Sunder stays alone (KX's reading 2).
# **BATCH KY — FOXGLOVE, THE FOURTH ROW (Poison + Mocked; the designer's *Venom builds*)**: neither half is in another
# row, so the order decides nothing for it today; a row added later that names a Poison or a Mocked is added knowing it
# yields to this one.
# **BATCH KZ — RECKONING, THE FIFTH ROW (Ruin + Stunned; the designer's *The bill comes due*)**: neither half is in another
# row, so the order decides nothing for it today. The Stun a Seize lays as it forms meets the door like any landing
# (`FORM_LAYS`), so a Seize forming on a body that wears a lone Ruin makes a Reckoning too — one rule, not a case.
# BATCH LP §5 — BLOOD LOSS's TWO FIGURES, PROVISIONAL AND THE DESIGNER's TO TUNE (balance is parked until the core systems are
# in): how long it lasts on the body that bled out, and the share of its damage it costs. Laid at the one bleedout site
# (`_add_bleed_with_burst`), whoever filled the meter; read at Cripple's line in the strike, where this game says an enemy
# "deals less".
const BLOOD_LOSS_TURNS := 2
const BLOOD_LOSS_CUT := 0.15
# **BATCH LV — PITCHFIRE, THE SIXTH ROW (Tarred + Burn; the designer's)**: placed after the five, so a Burn a Rupture or a
# Marrowfire holds is not free to form it, and where both could form, the earlier row wins.
const CONJUNCTIONS := {"rupture": ["burn", "chilled"], "seize": ["chilled", "cripple"], "marrowfire": ["sunder", "burn"], "foxglove": ["poison", "mocked"], "reckoning": ["ruin", "stunned"], "pitchfire": ["tarred", "burn"]}

# **RUPTURE'S ONE FIGURE: THE BREAK EACH OF ITS TICKS ADDS TO THE BURN'S DAMAGE.
# PROPOSED AT HS §3, FLAGGED AND NOT TUNED — THE DESIGNER TUNES IT FROM PLAY.** It
# is pinned in ONE place, `check_hs` §3a (`check_hp` §2a's shape for a figure the
# designer owns), and every other reader reads this constant, so a tuning pass
# moves one line here and one in that gate. The reasoning for Break rather than
# another payout is `docs/design-notes.md`'s, and the size it was set against is
# HR §4f's clash (about two turns of Burn at its tick).
#
# **CONFIRMED AT HT §1.1 — IT STAYS, AND IT IS THE DESIGNER'S TO MOVE FROM PLAY. THE
# WATCH CONDITION, RECORDED BESIDE IT:** a Rupture lives one to three ticks, so it pays
# one to three times this figure against an enemy's Break meter — at HT's confirmation,
# 10–30 Break against a meter of 100: about one strike's worth for two heroes' turns.
# (A dated reading, HO §0's rule: a tuning pass moves the figure, not this sentence's
# shape.) **THE SIM'S
# 872 BREAK OVER 420 FIGHTS (HS §6) IS NOT A GUIDE, AND NOTHING SHOULD BE TUNED ON IT**:
# the bot makes a Rupture by accident (it casts the Mage's fire before his ice, HR §4f),
# most of its Ruptures die with the body — 73 of the Pyromancer party's 117, and 20 of
# them before they ticked at all; 38 of the Cryomancer party's 40, 29 before a tick
# (HS's lanes, re-read at HT) — so the figure counts a rotation nobody plays.
# **SINCE JZ §1 THE BREAK TICKS ON ITS MAKER's TURN (JY's ruling 2, the designer's)**, not the
# bearer's, so a held body no longer starves it: the watch condition above was read on the
# bearer's turns, and on a held body the Rupture now pays until the body Breaks.
const RUPTURE_BREAK_PER_TICK := 10
# The Break a composed status adds, by composed id: the Burn's tick is the bearer's, ONCE, and
# this is the composition's own half, dealt by `_dot_tick_rider` on its maker's turn (JZ §1), or
# on the bearer's own pass when no hero who made it stands.
const TICK_BREAK := {"rupture": RUPTURE_BREAK_PER_TICK}
# **BATCH KX — MARROWFIRE's OWN HALF: THE STEPS OF SUNDER IT ADDS ON ITS MAKER's TURN** (the designer's *Fire eats armor*, the
# design pass of 2–3 December): one, Sunder's own `SUNDER_STEP` of the armor, to the depth that leaves none
# (`BattleUnit.sunder_floor_depth`) — so no figure is new. Dealt on Rupture's timing (JZ §1) inside `_dot_tick_rider`:
# on its maker's turn, or on the bearer's own pass after its Burn ticks when no hero who made it stands.
const TICK_DEEPEN := {"marrowfire": 1}
# **BATCH KY — FOXGLOVE's OWN HALF: THE STACKS OF POISON IT ADDS ON ITS MAKER's TURN** (the designer's *Venom builds*, the design
# pass of 3 December): one, a Poison stack — what an application adds — and only that: its timer stands as it was, as
# Cocktail's stacks leave it (`BattleUnit.poison_grow`; KY's reading, the blocks' reader's H2 — a refresh would never let a
# Foxglove under a battle-long Mocked end). A tuning handle, parked. Dealt on Rupture's timing (JZ §1) inside
# `_dot_tick_rider`: on its maker's turn, or on the bearer's own pass after its Poison ticks when no hero who made it stands.
const TICK_GROW := {"foxglove": 1}

# **BATCH LV — PITCHFIRE's OWN HALF: ITS BURN's TICK IS NOT RESISTED** (`_dot_pass`): the bearer's fire resistance is read as
# none, and a vulnerability is still read. It has no figure.
const TICK_UNRESISTED := ["pitchfire"]

# **BATCH KU — SEIZE's OWN HALF: THE BODY IT FORMS ON LOSES ITS NEXT TURN** (HS §4's design, *the
# target loses its turn*). It is the game's one Stun, laid through the status door as the Seize
# forms (`_conj_form_rider`), so the ONE check that keeps hard control off an unbroken boss decides
# it (CR §1: a second check must not be written), Ironclad refuses it as it refuses every Stun, and
# the turn it costs is the Stun's own branch at the turn start — the declared move thrown away and a
# new one declared, a wind-up cancelled. It is the completing hero's landing, so every rule a hero's
# Stun reaches, it reaches: Downwind carries it (the card's words, HU §3b), and the door's hooks fire.
# **THIS IS NOT A TUNING HANDLE**: the Stun's branch takes the Stun whole at its bearer's next turn,
# whatever its count (`COUNTER_TIME_TURNS`' note), so raising this moves no lost turn; it names the
# design's *its turn* as written, pinned in ONE place (`check_ku` §1). **ONCE, AS IT FORMS (KU's
# reading 2)**: an ingredient re-applied inside a standing Seize runs its own rule and costs no second
# turn; a turn is lost again only when a new Seize forms.
const SEIZE_STUN_TURNS := 1
# What a composed status lays on its own body the moment it forms, by composed id: the status and its
# turns. Every row lays a Stun — the chip's line and the log say a turn lost (`check_ku` §1). A
# status laid here meets the door like any landing, so it could complete another conjunction whose
# half it is (the HU re-cut names Stunned among a Warrior's halves): `_conjoin` runs for it too.
const FORM_LAYS := {"seize": ["stunned", SEIZE_STUN_TURNS]}
# **BATCH KZ — RECKONING's OWN HALF: ITS RUIN IS PRIMED AS IT FORMS** (the designer's *The bill comes due*, the design pass of
# 3 December): the Old Gods' primer (`ruin_primed`) laid where its Ruin stands, whatever its stack count, by the primer's one
# writer (`_prime_ruin`), so the blast goes off as its body's turn begins (`_detonate_ruin`, above the Stun's own branch: a
# Stunned body still takes the blast, then loses the turn; one a spring or Suffering's drip forms, in that same turn start) and
# the stacks stay. **NO FIGURE**: Seize's timing, no new number.
# **ONCE, AS IT FORMS (KU's reading 2)**: a Ruin or a Stun laid again inside a standing Reckoning primes nothing, and a primer is
# laid again only when a new Reckoning forms; a body already primed takes no second (one blast, not two); and where no Occultist
# stands nothing is primed — a primer nobody answers fizzles at `_detonate_ruin`. A table of its own, never a `FORM_LAYS` row:
# every row there lays a Stun (`check_ku` §1).
const FORM_PRIMES := ["reckoning"]

var heroes: Array = []
var enemies: Array = []
var companions: Array = []  # Beastmaster summons: hero-side, but no turns
var battle_over := false
var current_hero: BattleUnit

# Shared party inventory built from Run.ITEM_INFO: id -> [label, count, tooltip]
var items := {}
var item_used := false  # one item per character per turn

var ui: CanvasLayer
var cam: Camera2D
var turn_bar: HBoxContainer
var action_panel: PanelContainer
var action_box: HBoxContainer   # BATCH LM §1 — the bar's row of buttons again (LL's grid of tiles for one batch)
var active_unit: BattleUnit  # acting unit — its nameplate glows gold

# Autoplay: heroes act automatically with a simple policy (no skill check UI).
#   DOD_AUTOPLAY=1 godot --headless          -> one battle with debug prints
#   DOD_SIM=200  godot --headless            -> 200 max-speed battles + stats report
var autoplay := false
var sim := false
var sim_target := 0
# Full-run harness (Batch S): DOD_SIM_RUN=N plays N complete runs with
# progression on both sides — RunSim owns run setup, the map walk between
# battles, and the final report; this scene just fights the battles.
var run_sim := false
var debug_prints := false
var debug_enemies_off := false  # debug toggle: enemies skip their turns
var debug_locked_hero: BattleUnit = null  # debug: every turn goes to this hero
var debug_cooldowns_off := false  # debug toggle: abilities never cool down
var _rime_echoing := false  # guards Rime chill-echoes from chaining
var _bitter_echoing := false  # guards Bitter Cold freezes from cascading forever
# BATCH BT — Arcane Echo's re-entrancy lock, on the two flags above's pattern.
# See `_arcane_echo_repeat` for why an echo that could reach itself is a stack
# overflow rather than a balance question.
var _echoing := false
# GLACIAL HOLD's ledger (Batch AS §1) — the enemies the Cryomancer is holding,
# OLDEST FIRST. See the block above _apply_status for the three clauses.
var _holds: Array[BattleUnit] = []
# BATCH BN §1 — NO FREEZE MAY BEGIN WHILE A RELEASE IS RESOLVING. This one flag
# is the whole fix for a deterministic infinite recursion between _hold_release
# and _hold_freeze, and REMOVING IT RESTORES A CRASH — see the block above
# _hold_release for the two-body cycle it breaks.
var _releasing := false

# BATCH CB — FROSTBIND'S TWO RE-ENTRANCY LOCKS, and they guard the two halves of
# the bond separately because the two halves recurse through DIFFERENT functions.
# `_frostbinding` covers the Chilled copy (which re-enters `_apply_status`);
# `_frostbind_mirroring` covers the 40% damage mirror (which re-enters
# `_on_damage_taken` through unit.gd's `_report_taken`).
#
# THE MIRROR NOT MIRRORING BACK IS A DESIGN RULE, NOT AN OPTIMISATION, and it is
# the first of the card's three: a bond that recursed would trade a blow back and
# forth until the stack limit — the AS crash in a new costume — and each pass is
# 40% of the last, so it would not even terminate on the damage running out
# before the stack did. Both flags are set and cleared in ONE place each.
var _frostbinding := false
var _frostbind_mirroring := false
# BATCH CH — DOWNWIND's guard, on the same pattern and for the same reason.
# The copy re-enters `_apply_status`, which would find the window still open
# and copy again — a chain with no natural bound, because unlike CE's Mantle
# there is no hop count decrementing toward zero.
var _downwind_spreading := false
# BATCH HV §2 — DOWNWIND CARRIES AN AFFLICTION, NEVER A CARD'S OWN BOOKKEEPING (ruled by the
# designer). A status that is a card's bookkeeping — a binding, a slot, a counter the card reads —
# is laid with this held, and the carry leaves it alone: a copy would be a second instance of a
# thing the card counts, which is never what the card meant. Vendetta's lock (one enemy, for the
# fight), Snare Trap's snare (a trap slot `trap_count` counts) and Frostbind's binding (two bodies,
# each the other's partner) are laid so. Set and cleared around the lays each card makes — one, or
# Frostbind's two — so it never outlives them.
var _carry_withheld := false
# BATCH HV §2 — WHAT `_apply_poison` STAMPS ON A POISON AFTER IT LANDS (sticky, its full
# duration), held while it lays the stacks so the carry's copy takes them too: a copy routed
# through the original's own route, as HU §3 routed the hold. Empty outside that call.
var _poison_route: Dictionary = {}
# BATCH CG §3 — PENANCE'S MIRROR NEEDS THE SAME LOCK FOR THE SAME REASON. The
# mirror is dealt to the marked enemy through `take_tick_damage`, which
# re-enters `_on_damage_taken`, and the frame still names that enemy as the
# dealer while it is being paid — so without the flag a mark would bill itself
# for its own bill, forever. Set and cleared in ONE place.
var _penance_mirroring := false
# BATCH BQ — NO FORK MAY BEGIN WHILE A FORK IS RESOLVING. Undying Vigil hangs
# off `heal_amount`, so the heal it sends to the second ally re-enters that
# function — and a second ally who is ALSO warded would fork again. It is not
# the two-body cycle BN's guard breaks (the fork halves each time and would
# terminate), but it is an unbounded chain from one cast, and one flag is
# cheaper than reasoning about how long it runs.
var _vigil_forking := false
# ── BATCH GO — THE RULE ENGINES' BATTLE-SIDE STATE ──────────────────────────
# The Weaver's armed cast: {caster, label, tally} while a third cast resolves,
# {} otherwise. `_resolve` saves and restores it around the cast.
var _echo_state: Dictionary = {}
# BATCH KB — VOLLEY's cast: {caster, fired, landed, last}, each keyed by target, while a holder's damaging cast
# resolves; {} otherwise. `_resolve` empties it for a nested resolve and restores it at its tail, as the Echo's.
var _volley_state: Dictionary = {}
# The body the strike loop names while its mitigation terms run, if it holds
# Redoubt — what the parry cut banks into (HL §3: `_prev` banks nothing since the
# bank was ruled to the block, the parry and a barrier's absorb). Set and cleared
# in the strike loop, nowhere else.
var _redoubt_victim: BattleUnit = null
# LI — the cast a `special` is resolving, read by its blows at the shared door (`_special_raw` and its kin); {}
# between casts and on a warband spend, which lands no blow.
var _special_cast: Dictionary = {}
# Re-entry locks, Downwind's shape: the Medic's mend and the Arbiter's heal each
# run inside a door they could otherwise re-enter.
var _field_kit_mending := false
var _judging := false
# The two rules that lay a mark on an enemy, and the status each lays — keyed by what holds each: an engine id (the
# Arbiter's) or a rune's field (Common Foe's, the Tracker until KB). `_holds_mark_rule` asks which.
const ENGINE_MARKS := {"rune_common_foe": "tracked", "judgment": "judged"}
var _clock := 0.0  # the acting unit's position on the timeline, this turn
# HOW MANY UNIT TURNS THIS BATTLE HAS SPENT. It drives the stalemate guard and
# the forfeit nudge, and since Batch BB it is also the clock a once-per-turn
# governor reads (Creeping Death's stack clause). PROMOTED FROM A LOCAL for
# that: `_run_battle` cannot be driven headlessly (the AR trap), so a governor
# keyed on a local inside it could never be tested — a test advances this field
# by hand and asserts the second application is refused.
var _turns_taken := 0
# BATCH LC — what the won fight did to the Decay (`Run.decay_after_victory`), said on the victory screen and, at a boss,
# on the boss's own.
var _decay_line := ""
# BATCH LD — the wounds the won fight's fallen took (`Run.wound_line`), said on the victory screen and, at a boss, on its own.
var _wound_line := ""
# ══ feat/fight-modifiers — THE MODIFIERS EVENTS LAID, AS THIS FIGHT READS THEM (`FightMods`; the doors in battle_strike.gd) ══
var _fight_mods: Array = []        # the modifiers this fight is fought under (`FightMods.for_fight`, read once at the spawn)
var _fm_loaded := false
var _fm_closed := false            # the fight's end is booked once (`_fm_close`)
var _fm_hidden := {}               # hero -> true while hidden (the first round)
var _fm_round_left := {}           # the first round: unit -> true for each unit present at the opening that has not yet had its turn
var _fm_cancel := {}               # enemy -> true: its first move is cancelled, and its first turn with it
var _fm_spend_lock := {}           # enemy -> its first turns on which it may not spend Malice
var _fm_body_turns := {}           # unit -> the turns it has started this fight
var _fm_wards := 0                 # killing blows the ward still absorbs this fight (less those spent before a quit)
const FM_WARDS_SPENT := "fm_wards_spent"  # the encounter's key: wards this fight spent, saved as each lands, so a resume does not re-arm them
var _fm_strikers: Array = []       # heroes who strike once, free, as the fight opens
var _fm_order: Array = []          # [unit, "front" | "back"] for the opening turn order
var _fm_heroes_fell := 0           # hero falls this fight (raised again or not), for the run's tracking
var _fm_heal_line := ""            # what heal_after_win healed, said on the victory card
var _oath_line := ""               # feat/event-oath-stone — the oath raised a tier, or broken, said on the victory card
var _fm_dmg_pick: Dictionary = {}   # hero_damage aimed at "random" / "lowest_hp": modifier uid -> the party slot picked
var _fm_elite_dmg: Dictionary = {}  # hero_damage `against: "elite"` (the Stranger's Thread): hero -> the share more on elites
const FM_CHIP_HIDDEN := "fm_hidden"
const FM_CHIP_CANCEL := "fm_cancelled"
const FM_COLOR := "#e0c070"
var empower_armed := false  # Mercy: the next heal cast spends +1 stack
var overdraw_armed := 0  # BATCH KB — the Ambusher: copies asked for the next attack, clamped per card at the cast
var _debug_popup: PopupMenu

# Accumulated across scene reloads within one simulation run.
static var sim_stats := {}
static var sim_done := 0
static var sim_started_ms := 0

# Difficulty sweep (DOD_SIM_SWEEP=1, sim.sh --sweep): run sim_target battles
# at EACH budget on the ladder and print a win-rate table — a curve where the
# single-budget report can only show one dot. sweep_stats banks each finished
# stage's sim_stats dict, in SWEEP_BUDGETS order.
const SWEEP_BUDGETS := [3, 6, 9, 12]
static var sweep_stats := []
var sweep := false
# Field-size proxy (Batch S): enemies still standing when round 3 opens
# (timeline t >= 200) — how long a wide field stays wide, which is what
# AoE actually feeds on. Recorded once per battle; battles that end
# before round 3 record their end-state count (a win records 0).
var _r3_recorded := false
# ---------- BATCH CY §0 — HOW LONG IS A FIGHT, AND DOES THE RAMP ARRIVE ----------
#
# TWO MEASUREMENTS AND NO MECHANICS. §1 caps a pure buff's initiative at half a
# swing, and that cap is aimed at a number nobody in this project had ever
# measured: how many turns a hero actually gets before the fight is over. A
# setup turn is only expensive relative to the turns it buys, so the cap cannot
# be judged without it.
#
# ROUNDS ARE COUNTED AS TURNS PER LIVING PARTY MEMBER, not as `hero_actions / 3`
# — the standing report line divides by three and the party has been FOUR since
# the class draft, so it has been reading a third high. Companions are excluded
# from both halves of the fraction: a summoned beast takes turns the hero did
# not spend, and counting it would make a Beastmaster's fights look longer than
# anybody else's when he is the spec least able to afford a setup turn.
#
# THE METERS ARE BANKED AS PEAKS AND REPORTED AGAINST WHAT THE SPEC IS BUILT
# AROUND, because a raw number answers nothing: Focus converts at 100, Faith
# releases at its threshold, Pack Bond reads x2 at 5 Loyalty, and Blood Frenzy's band tops
# out at +40%. Sampled once per unit turn and READ-ONLY — `frenzy_bonus()` is
# deliberately NOT called, because it ratchets the floor as a side effect and an
# instrument that moves what it measures is not an instrument.
var _cy_turns := 0            # non-companion hero turns taken this battle
var _cy_peak := {}            # passive_id -> deepest meter reached this battle
# Stalemate guard (Batch W, sims only): a fight neither side can finish —
# see the guard in _run_battle. ~12 rounds is a long real battle; 10 units
# x 60 rounds is far past anything legitimate.
const STALEMATE_TURNS := 600
var stalemate := false
# ASHES OF AL'AR (Batch BB §6): the share of maximum health the phoenix hands
# back. Named constants rather than literals in the branch because the ability
# TEXT promises both numbers and a test reads them off here.
const ASHES_RETURN := 25
const ASHES_RETURN_PERFECT := 40
# Shieldwall (Batch AB): the Block chance the Warden's stance adds, in
# percent. It rides the Heavy Plating slice of the block roll on purpose —
# see the "shield_block" special and the roll itself.
const SHIELDWALL_BLOCK := 25
# BATCH EZ §2 — THE LEVEL BRACING LINE READS, IN PERCENTAGE POINTS OF THE
# PLATING CLIMB. **RULED BY THE DESIGNER AT 32 AND IT IS NOT A ROUNDING
# CHOICE**: the climb is +8% a miss to a +40% cap, so the meter can only ever
# read 0, 8, 16, 24, 32 or 40 — 32 is FOUR consecutive unblocked attacks, and
# 24 (three) would be on in most fights and would read as a flat party buff
# rather than as a reward for a Warden genuinely failing to block. Named here
# rather than at the read site for the BW rule one block down: it is read at a
# mitigation site the rune's own card never touches.
const BRACING_LINE_LEVEL := 32
# ---- BATCH BP: the Warrior draft's magnitudes, in ONE place ----
# Two of the six branch on stance, so their numbers cannot live on the Ability
# the way Winter's Toll's per-turn step does — an Ability field holds one value
# and each of these holds two. Named here instead, beside SHIELDWALL_BLOCK, so
# the branch reads as a choice between two constants rather than as literals.
#
# BREAK DAMAGE WAS ASSIGNED DELIBERATELY RATHER THAN BY OMISSION (BO's own
# correction, applied up front). §3 of the brief names ONE figure — Precision
# Strike's Defensive 15 — and the other three are decided here against their
# siblings and reported: the DEFENSIVE branch is the one whose card names Break
# as its own clause, so the Aggressive branch is deliberately WORSE at it
# (6 x 2 = 12 against 15) and pays in damage and parry instead. Feint's strike
# is a trick rather than a hammer and sits below both at 12, against Overpower's
# 20 and Pommel Strike's 30 on the same hero.
const PRECISION_AGGRO_PCT := 20   # x2 strikes, from Aggressive
const PRECISION_AGGRO_BD := 6     # ...per strike
const PRECISION_DEF_PCT := 15     # x1 strike, from Defensive
const PRECISION_DEF_BD := 15      # ...the one figure the brief names
const PRECISION_PARRY_PCT := 25   # what the Aggressive branch grants
const FEINT_STRIKE_PCT := 35
const FEINT_BD := 12
const FEINT_GUARDS := 2           # charges the Defensive branch banks
const EYE_STORM_CUT_PCT := 8      # damage cut per enemy ACTUALLY taunted
# ---- BATCH BW: the tranche-2 Warrior magnitudes read AWAY FROM THE CAST ----
# Every one of these is read at a site the ability itself never touches — a
# bleedout, a parry, a block, a mitigation slice — so a literal at that site
# would be a number nobody looking at the card could find. Same reason
# CONSECRATION_PCT and VIGIL_SHARE are named below.
const RECKLESS_PCT_PER_10 := 2    # damage % per 10 Rage actually SPENT
const RECKLESS_PERFECT_PER_10 := 3
const RECKLESS_STEP := 10         # ...and the size of one step, which is also
                                  # the gate: below one step the cast buys zero
const BERSERK_STRIKES := 4        # Berserk: the doubled strikes it banks
const BERSERK_RISK_PCT := 30      # extra damage TAKEN, its own 3-turn clock
const BLOOD_DEBT_HEAL := 0.25     # of his max health, per bleedout of the mark
const BLOOD_DEBT_PERFECT_HEAL := 0.35
const BATTLE_POISE_TICK := 1      # turns off every cooldown, per PARRY
const SHIELD_SLAM_PCT := 0.15     # of his LIVE maximum health (0.20 perfect)
const SHIELD_SLAM_PERFECT_PCT := 0.20
const VENDETTA_CUT := 0.20        # damage he takes from the sworn enemy
const VENDETTA_PERFECT_CUT := 0.30
const AEGIS_WALL_PCT := 0.08      # of his LIVE maximum health, to every hero
# ---- BATCH CI: the tranche-3 Warrior magnitudes, all read AWAY FROM THE CAST ----
# Every one of these is read at a site the ability never touches — the passive's
# own floor, a mitigation slice, a block, a parry, a stance multiplier — so a
# literal at that site would be a number nobody reading the card could find.
# Same reason BW's block above exists.
const SPITE_PER_5_MISSING := 1    # % less damage taken per FULL 5% of maximum
                                  # health missing...
const SPITE_CAP := 30             # ...and the ceiling it climbs to (40 perfect)
const SPITE_PERFECT_CAP := 40
# TURN THE BLADE'S RATE IS THIS BATCH'S OWN NUMBER — §2 says "scaling on the
# damage negated" and names no figure. 50% of the nominal blow the block
# refused, floored at 1. FLAGGED AND SHIPPED UNTUNED: it rides an UNCAPPED
# count (BJ measured 6.3 blocks a trash battle and 9.2 on a boss), so a rate
# chosen high would out-Break a Warden's whole Threat lane off a 4-turn card,
# and one chosen low would leave the third Break source §2 sells it as inert.
const TURN_THE_BLADE_SHARE := 0.50
const DISCIPLINE_STEP := 3        # % added to the held stance's own effect per
const DISCIPLINE_PERFECT_STEP := 4  # consecutive turn held in it...
const DISCIPLINE_CAP := 15        # ...and the ceiling, which the perfect does
                                  # NOT raise — it only arrives sooner
const ANSWERING_PARRY_PCT := 15   # parry chance the window grants (20 perfect)
const ANSWERING_PERFECT_PARRY := 20
const ANSWERING_RAGE := 15        # ...and what a successful parry pays back
const ANSWERING_TICK := 1         # turns off every cooldown, per PARRY
# FORMLESS holds BOTH stances' upsides and NEITHER downside, and the four
# numbers below are Seasoned Fighter's own — read at the passive's two read
# sites rather than at a third, so the card cannot drift from the thing it is
# quoting. The recoil is the exact pair of downsides it refused.
# ---- BATCH DR §4: the Swordmaster's four new axes, three cards ----
# READ AWAY FROM THE CAST, all four, on CI's rule: the two Wheeling Cut grants
# are read in the strike loop's mitigation and damage blocks, and Lunge's two
# riders in the strike pipeline beside the wound it already left.
const WHEELING_GUARD_PCT := 20    # damage TAKEN, from the Aggressive branch
const WHEELING_EDGE_PCT := 20     # damage DEALT, from the Defensive branch
const WHEELING_GRANT_TURNS := 3   # both of them, and the card says so
const LUNGE_DEPTH_BD := 15        # AGGRESSIVE: extra Break into the one target
const LUNGE_BREADTH_BD := 12      # DEFENSIVE: Break to every OTHER enemy
const COUNTER_TIME_TURNS := 2     # the stun's applied length; it costs ONE turn, as Pommel Strike's does (HW §3)
# BATCH HL §3 — Formless holds BOTH stances' upsides by its own definition, so its
# dealt term follows the Aggressive upside the designer ruled to +30%:
# `1.0 + BattleUnit.SEASONED_AGG_DEALT`, written out because a constant here does
# not read another script's; `check_hl` §3 asserts the relation.
const FORMLESS_DEALT := 1.30      # the Aggressive upside...
const FORMLESS_TAKEN := 0.85      # ...and the Defensive one, held together
const FORMLESS_RECOIL_DEALT := 0.90   # the Defensive downside...
const FORMLESS_RECOIL_TAKEN := 1.10   # ...and the Aggressive one, likewise
const FORMLESS_RECOIL_TURNS := 2
# ---- BATCH BQ: the two class-wide magnitudes that are not on an Ability ----
# Everything else in the twelve is a percentage inside its own `special` and
# reads once; these two are read at a site the ability itself never touches — a
# turn-start tick and a callback — so they are named here rather than left as
# literals two functions apart.
const CONSECRATION_PCT := 0.05    # of the holder's OWN max health, each turn
const VIGIL_SHARE := 0.5          # of the heal that forked, to a second hero
# ---- BATCH IR §1b: the ally-target cards whose words say HERO ----
# The player's ally picker draws from `_hero_side()`, companions included; a card whose words say
# *hero* offers only the heroes (`_ally_pick_pool`). The census found ten: the two the brief named,
# Rally, which already narrowed, six more whose words said hero, and Recant, whose word said ally for a
# bar a companion does not carry (IR's report, §1b). `check_ir` §1b re-derives the population from every
# ally-target card's words every battery, so the next one is sorted by the gate.
const HERO_PICKS := ["aegis_reversal", "covering_guard", "fortified_spirit", "rally_ally", "recant",
	"renewal", "rite_of_return", "undying_vigil", "vow_suffering", "zeal"]
# ---- BATCH HF: the fifteen runes' numbers that are not on the rune ----
# Each rune carries its MAGNITUDE in its payload (`data/runes.json`), so a ruling
# moves data. What is here is the brief's own fixed figures — the thresholds and
# rhythms the designer named, which no payload scales.
const ELEVENTH_HOUR_AT := 0.25    # Eleventh Hour: "below 25% health", of the ally's own maximum
const ABUNDANCE_TURNS := 2        # Abundance: the shield holds Blessed Vestments' two turns (PROPOSED)
const PROFLIGATE_COST_MULT := 2   # Profligate: "cost twice the Mana"
const APER_STUN_EVERY := 3        # Aper: EVERY THIRD STRIKE stuns — fixed, and never shortens (ruled)
const APER_STUN_TURNS := 1        # Aper: "for one turn"
const APER_CHARGE_PCT := 0.20     # Aper: its charge, of the hunter's Attack — Canis's and Aguila's blow (PROPOSED)
const APER_BOON_PCT := 0.15       # Aper: Pack Bond's boon, charge damage a curve step — the wolf's 15% (PROPOSED)
# ---- BATCH BR: the Hunter and Warrior class-wide magnitudes, in ONE place ----
# Each of these is read at a site the ability's own `special` never touches — an
# enemy's target pick, the raw-damage block, a turn-start tick, the strike loop —
# so a literal at the read site and a literal in the log would be two numbers
# that eventually disagree. BP's Eye of the Storm lesson, applied up front: that
# ability's mitigation was written three times in six lines and the chip's copy
# silently won.
const CAMOUFLAGE_PCT := 70        # less likely to be TARGETED, while it holds
const PARTY_MARK_PCT := 15        # more damage from the WHOLE party, per hit
const ARCANE_ARROW_CHARGES := 6   # banked, spent ONE PER HIT (§1)
const ARCANE_ARROW_SPLASH := 0.5  # of the hit's damage, to a random other enemy
const BATTLE_TRANCE_FLOOR := 0.03 # of maximum health, the tick's floor
const BATTLE_TRANCE_SHARE := 0.5  # of the damage taken since his last turn
const WARCRY_PCT := 20            # more damage dealt, party-wide
const IRONCLAD_CUT_PCT := 15     # less damage taken while it holds
# BATCH DS — THE HUNTER SIX. Same rule as the block above: every one of these
# is read at a site the ability's own `special` never touches, so the literal
# lives here once and the log, the chip and the bill all read the same value.
#
# **THE TWO LIVE-READ CARDS CARRY A DIVISOR AND A CAP RATHER THAN A PERCENTAGE,
# AND THAT IS WHAT MAKES THEM ENGINE CARDS.** Dug In's cut is a quarter of
# whatever Focus stands AT THE BLOW, so it rises as he commits and falls to
# nothing the moment a switch breaks the meter — the spec's existing cost made
# real rather than a new one bolted on. Thick Hide's is a rate per DIFFERENT
# affliction on the ATTACKER, which is the same measurement `_status_count`
# already runs for the Trapper, read on the way IN for the first time.
const DUG_IN_DIVISOR := 4        # Focus / this = the cut, in percentage points
const DUG_IN_CAP := 25           # the most Dug In can ever cut, in points
const THICK_HIDE_PER := 6        # points of cut per DIFFERENT affliction
const THICK_HIDE_CAP := 30       # the most Thick Hide can ever cut, in points
const BRUNT_SHARE := 100         # of the refused blow, onto the deepest bond
const BRING_IT_DOWN_PER := 2     # party damage, in points per Loyalty stack
const BRING_IT_DOWN_CAP := 20
const SALVE_PER := 2             # of MAXIMUM health, per DIFFERENT affliction
const SALVE_CAP := 10            # the most one turn-start can heal, in points
# **FOUR OF THE SIX CARRY NO `_PERFECT` CONSTANT, AND THAT IS THE CRITERION.**
# Bear the Brunt, Bring It Down, Dug In and Thick Hide are PURE BUFFS, so
# `Ability.runs_skill_check()` gives them no bar and `test_batch_bo` §5
# requires them to advertise no Perfect — the rule every pure buff in the three
# Hunter pools already follows. A perfect-only magnitude here would have been a
# number no cast could ever reach. SALVE and HEADS DOWN do run a bar, and both
# spend their Perfect on a FOURTH TURN rather than on a bigger number, which is
# Crossfire's shape.
# BATCH CM §2 — THE DEFENSIVE CHECK. PURE MITIGATION: these are the only two
# numbers it can ever apply, both of them below 1.0, so the bar can reduce an
# incoming blow and can never raise one. Good and Sloppy are IDENTICAL — there
# is no third constant because there is no third outcome, and that absence is
# the guarantee rather than a convention.
#
# FLAGGED, NOT TUNED: 0.85 / 0.75 mirrors the offensive bar's ×1.15 / ×1.25.
const DEF_PERFECT_DMG := 0.85     # of incoming damage, on a Perfect brace
const DEF_PERFECT_BD := 0.75      # of incoming Break damage, on a Perfect brace
const DEF_BOT_PERFECT := 0.20     # the bot's Perfect rate (§3), matching its own
# ---- BATCH IT §2: THE CATALOGUE's FIGURES, NAMED ----
# Every figure the master document's card catalogue states that a handler decided with a literal (IT's report, §2b,
# holds the derivation and its kept table): named here, read where the handler read the literal, and read by every text
# that states it (a figure token naming it, or a format inside the table that holds the text). **TWO LITERALS WITH THE
# SAME VALUE ARE ONE CONSTANT ONLY IF A RE-TUNE WOULD MOVE BOTH** — a Good and a Perfect figure are two; a recast
# table's copy of the same write is the same one. The name says what the figure IS, the card first.
const CRUSHING_BLOW_PERFECT_BD := 5           # Crushing Blow
const POMMEL_STRIKE_CRIT := 0.25              # Pommel Strike
const MOCKING_BLOW_EXTRA_TAUNTS := 1          # Mocking Blow
const MOCKING_BLOW_TURNS := 4                 # Mocking Blow
const MOCKING_BLOW_PERFECT_TURNS := 5         # Mocking Blow
const NEXUS_WARD_PCT := 0.25                  # Nexus Ward
const NEXUS_WARD_TURNS := 3                   # Nexus Ward
const PERFECT_EXTRA_HITS := 1                 # Magic Missiles: the Perfect's extra missile
const HEAL_PCT := 0.20                        # Heal (the Cleric's kit card): a share of the CLERIC's maximum
const HEAL_PERFECT_PCT := 0.26                # Heal
const UNBURDEN_CUT := 0.30                    # Unburden: the cut in damage taken (the strike reads 1.0 less it)
const UNBURDEN_TURNS := 3                     # Unburden
const CONSECRATION_TURNS := 4                 # Consecration
const POWERSHOT_PCT_PER_POINT := 2.0          # Powershot
const TRAP_STUN_TURNS := 1                    # Snare Trap
const SNARE_TRAP_POISON_TURNS := 4            # Snare Trap
const BLOOD_OFFERING_PCT := 0.20              # Blood Offering
const BLOOD_OFFERING_RAGE := 60               # Blood Offering
const BLOOD_OFFERING_HP_FLOOR := 1            # Blood Offering
const GUT_RIP_STEP := 10.0                    # Gut Rip
const GUT_RIP_PERFECT_PCT := 9                # Gut Rip
const RECKLESS_TURNS := 3                     # Reckless Abandon
const BERSERK_RISK_TURNS := 3                 # Berserk
const UNSLAKED_TURNS := 4                     # Unslaked
const SPITE_TURNS := 6                        # Spite
const SPITE_STEP_PCT := 5.0                   # Spite
const PRECISION_AGGRO_HITS := 2               # Precision Strike
const PRECISION_GRANT_TURNS := 4              # Precision Strike
const PRECISION_DEF_HITS := 1                 # Precision Strike
const PRECISION_PERFECT_GRANT_TURNS := 5      # Precision Strike (Perfect)
const FEINT_PERFECT_PCT := 45                 # Feint
const BATTLE_POISE_TURNS := 4                 # Battle Poise
const FEIGNED_GUARD_TURNS := 3                # Feigned Guard
const DISCIPLINE_TURNS := 7                   # Discipline
const ANSWERING_TURNS := 6                    # Answering Steel
const FORMLESS_TURNS := 4                     # Formless
const COVERING_GUARD_TURNS := 4               # Covering Guard
const EYE_STORM_TURNS := 3                    # Eye of the Storm
const AEGIS_WALL_TURNS := 4                   # Aegis Wall
const ANVIL_TURNS := 4                        # Anvil
const RECOMPENSE_TURNS := 6                   # Recompense
const TURN_THE_BLADE_TURNS := 4               # Turn the Blade
const CINDERFALL_TAKE := 2                    # Cinderfall
const CINDERFALL_SKIM_MULT := 2               # Cinderfall
const CINDERFALL_PERFECT_TAKE := 3            # Cinderfall
const EMBER_DEBT_TURNS := 12                  # Ember Debt
const PYRE_WAKE_PERFECT_PCT := 12             # Pyre Wake
const WINTERS_TOLL_PERFECT_PCT := 12          # Winter's Toll
const RIMEBINDING_BONUS_STACKS := 1           # Rimebinding
const NULL_FIELD_TURNS := 4                   # Null Field
const NULL_FIELD_PCT_PER_STACK := 0.05        # Null Field
const KINDLED_MIND_RESONANCE := 2             # Kindled Mind
const RESONANCE_PER_CAST := 1                 # Kindled Mind
const KINDLED_MIND_PERFECT_RESONANCE := 3     # Kindled Mind
const ARCANE_BOLT_PERFECT_PCT := 0.20         # Arcane Bolt
const ARCANE_BOLT_MIN_STACKS := 1             # Arcane Bolt
const INNER_ARCANE_LOW_MULT := 2              # Inner Arcane
const INNER_ARCANE_LOW_AT := 2                # Inner Arcane
const UNMAKING_MIN_STACKS := 1                # Unmaking
const SECOND_WIND_CAP_PCT := 0.40             # Second Wind
const SECOND_WIND_PERFECT_CAP_PCT := 0.55     # Second Wind
const RITE_OF_RETURN_TURNS := 4               # Rite of Return
const RITE_OF_RETURN_RESTORE_PCT := 0.5       # Rite of Return
const RITE_OF_RETURN_TOLL_PCT := 0.30         # Rite of Return
const RECANT_PCT := 0.40                      # Recant
const SHARED_GRIEF_COST_PCT := 0.25           # Shared Grief
const SHARED_GRIEF_MERCY := 4                 # Shared Grief
const SHARED_GRIEF_HP_FLOOR := 1              # Shared Grief
const REPRISAL_SHARE := 0.50                  # Reprisal
const REPRISAL_PERFECT_SHARE := 0.75          # Reprisal
const DIVINE_PRESENCE_TURNS := 4              # Divine Presence
const ALMS_TURNS := 4                         # Alms
const VESPERS_TURNS := 4                      # Vespers
const VOW_OF_SUFFERING_TURNS := 4             # Vow of Suffering
const VOW_OF_SUFFERING_FAITH := 1             # Vow of Suffering
const AEGIS_REVERSAL_MULT := 1.5              # Aegis Reversal
const ORDINATION_FAITH := 4                   # Ordination
const FORTIFIED_SPIRIT_STEPS := 3             # Fortified Spirit
const FORTIFIED_SPIRIT_PERFECT_STEPS := 4     # Fortified Spirit
const FORTIFIED_SPIRIT_STEP_PCT := 0.10       # Fortified Spirit
const RELIQUARY_PCT := 0.025                  # Reliquary
const RELIQUARY_PERFECT_PCT := 0.035          # Reliquary
const FAITH_RELEASE_HEAL := 0.15              # Elevation
const FAITH_RELEASE_MANA := 0.03              # Elevation
const BLESSING_OF_THE_FAITHFUL_PCT := 0.06    # Blessing of the Faithful
const BLESSING_OF_THE_FAITHFUL_MANA_PCT := 0.03  # Blessing of the Faithful
const BLESSING_OF_THE_FAITHFUL_PERFECT_PCT := 0.08  # Blessing of the Faithful
const BLIGHT_THE_WELL_TURNS := 6              # Blight the Well
const SUFFERING_TURNS := 4                    # Suffering
const SUFFERING_RUIN := 2                     # Suffering
const SUFFERING_PERFECT_RUIN := 3             # Suffering
const TRANSFERENCE_BONUS := 2                 # Transference
const ANOINTING_TURNS := 4                    # Anointing
const ANOINTING_RUIN := 1                     # Anointing
const BREAKING_DARKNESS_TURNS := 3            # Breaking Darkness
const BREAKING_DARKNESS_PERFECT_TURNS := 4    # Breaking Darkness
const REQUIEM_PERFECT_PER_STACK := 0.10       # Requiem
const REQUIEM_HEAL_PCT := 0.02                # Requiem
const PENANCE_TURNS := 4                      # Penance
const TWIN_HUNT_COMPANION_PCT := 0.40         # Twin Hunt (the companion's blow)
const TWIN_HUNT_COMPANION_PERFECT_PCT := 0.55  # Twin Hunt
const BLOODBOND_PCT := 25                     # Bloodbond
const SAVAGE_SWEEP_TARGETS := 3               # Savage Sweep
const SAVAGE_SWEEP_LOYALTY := 3               # Savage Sweep
const SAVAGE_SWEEP_PERFECT_LOYALTY := 5       # Savage Sweep
const GHOSTPACK_TURNS := 4                    # Ghostpack
const LAST_HOWL_PCT_PER_STACK := 3            # Last Howl
const SUCCESSION_TURNS := 6                   # Succession
const UNLEASH_PCT_PER_STACK := 0.20           # Unleash
const UNLEASH_PERFECT_PCT_PER_STACK := 0.25   # Unleash (Perfect)
const BRING_IT_DOWN_TURNS := 4                # Bring It Down
const QUARRYS_MARK_FOCUS_MULT := 2            # Quarry's Mark
const CROSSFIRE_TURNS := 3                    # Crossfire
const CROSSFIRE_PERFECT_TURNS := 4            # Crossfire (Perfect)
const CROSSFIRE_SPLASH_TARGETS := 2           # Crossfire: the other enemies it reaches
const CALIBRATING_SHOT_PCT := 0.10            # Calibrating Shot
const CALIBRATING_SHOT_PERFECT_PCT := 0.15    # Calibrating Shot (Perfect)
const FAULT_LINE_TURNS := 6                   # Fault Line
const DUG_IN_TURNS := 4                       # Dug In
const HEADS_DOWN_TURNS := 3                   # Heads Down
const HEADS_DOWN_PERFECT_TURNS := 4           # Heads Down (Perfect)
const CHOKING_SMOKE_TURNS := 3                # Choking Smoke
const BLIND_MISS_PCT := 0.50                  # Choking Smoke: the miss chance it adds
# BATCH JW §2–§3 — THE DROWNED BARROW's FIGURES, each its own constant: a re-tune of one moves none of the others.
const NOXIOUS_FUMES_MISS_PCT := 0.25          # Noxious Fumes: the miss chance it adds (additive points, as Blind's)
const CORPSE_EXPLOSION_HEAL_PCT := 0.15       # Corpse Explosion: the share of its own maximum health a neighbour is healed
const CORPSE_EXPLOSION_AT := 0.5              # Corpse Explosion: declared only at or under this share of the Rotfiend's health
const SUBMERGE_TURNS := 3                     # Submerge: the turns it lays
const SUBMERGE_AT := 0.5                      # Submerge: cast once a fight, under this share of the Fen Lurker's health
# BATCH KJ — THE ENEMY REWORK's FIGURES, every one the designer's (KJ's record: the options page and the seven answers), each
# its own constant: a re-tune of one moves none of the others.
const FLANK_PCT := 0.5                        # a Flank move: more to a hero another body struck since that hero's last turn
const FLANK_MOVES := ["Harrying Bite", "Cinder Flank", "Gang Gore", "Pack Rend"]  # the Flank moves, by name (the support half's way)
const MARK_PCT := 0.25                        # Doomed (Carrion Mark): more from every blow of the warband on the hero
const BRAND_PCT := 0.06                       # Branded (Rot Brand): of the hero's maximum health, for each ability it uses
# BATCH KT — THE HOLLOW CROWN's FIGURE, the designer's first guess (*Heed the Edict*), its own constant.
const EDICT_PCT := 0.15                       # Royal Edict: of the hero's maximum health, for each ability it uses under an Edict
# The afflictions that bind their bearer's own turns: a status's clock ticks at its bearer's turn start, before it acts, so each
# binds one turn fewer than it is laid for, and the intent hover says the turns it binds, as the card does (KJ, KK) — and since
# KN the chip too (`BattleUnit.bearer_turn_words`), off the one list, the unit's.
const BEARER_TURN_STATUSES := BattleUnit.BEARER_TURN_STATUSES
const BODYGUARD_TURNS := 2                    # Shield Guard, Rootguard, Bog Guard: the turns it guards
const BRACE_TAKEN := 0.5                      # Frozen Stance, Moss Shell: the share of a blow a Hunkered body takes
const BRACE_STRIKE_FRAC := 0.5                # ... and the share of its basic attack it strikes back with
const ENRAGE_AT := 0.5                        # Frost Fury: roars the first time it falls to this share of its health
const ENRAGE_PCT := 0.3                       # ... and its blows land this much harder for the rest of the fight
const KJ_HEAL_SPECIALS := ["healing_wave", "wild_growth", "totem_pulse"]  # the heals the warband casts (Static Charge counts them)
# THE TWELVE RECIPE COMBOS (`Run.THEMES`' names), each the designer's pick and figure.
const COMBINED_ARMS_KINDS := 3                # Warband: the kinds that must stand
const COMBINED_ARMS_PCT := 0.15               # ... and how much harder the warband's blows land
const PACK_TACTICS_PCT := 0.08                # Swarm: a skirmisher's or a sniper's, for each other body standing
const ALPHA_TIER := 3                         # Monster Den: the tier whose bodies Alpha counts (the brutes' until KM)
const ALPHA_PCT := 0.2                        # ... the rest of the warband's, while one of that tier stands
const ALPHA_DAZE_TURNS := 2                   # ... Dazed when the last of that tier falls: its holder's next turn (it ticks at its start)
const CURSE_DEBUFFS := 2                      # Cursed Company: the debuffs a hero must carry
const CURSE_PCT := 0.25                       # ... and how much more it takes from the warband
const HONOR_GUARD_CUT := 0.4                  # Honor Guard: less the elite takes while a tank stands
const RITE_TURNS := 4                         # Ritual: the count, in healers' turns
const FOCUS_FIRE_PCT := 0.15                  # Poison Volley: more the most-poisoned hero takes from ranged units
const STATIC_CHARGES := 3                     # Lightning Storm: the heals that charge the next blow to strike every hero
const BLOOD_TRIBUTE_PCT := 0.25               # the Orc Bloodcaller's passive: damage and Break on its attacks, each fallen ally (KL)
const INTERLOCK_CUT := 0.08                   # Guardian Circle: less the warband takes for each tank standing
const FIELD_MEDIC_PCT := 0.5                  # Elite Patrol: larger the heals on the elite
const RETINUE_ESCORTS := 2                    # Boss Escort: the escort that must stand
const RETINUE_CUT := 0.25                     # ... and less the boss takes while it does
const SNARE_LINE_TURNS := 2                   # Snare Line
const LOADED_SHOT_PERFECT_POISON_TURNS := 2   # Loaded Shot: the Poison's turns (Perfect)
const HUNT_PERFECT_PCT := 0.20                # Hunt (Perfect)
const PREPARATION_DELAY := 2                  # Preparation: the turn it pays on
const PREPARATION_MANA := 15                  # Preparation: the Mana it pays
const STALKING_HORSE_TURNS := 4               # Stalking Horse
const DOWNWIND_TURNS := 4                     # Downwind
const CULL_PCT := 0.10                        # Cull
const CULL_PERFECT_PCT := 0.12                # Cull (Perfect)
const THICK_HIDE_TURNS := 4                   # Thick Hide
const SALVE_TURNS := 3                        # Salve
const SALVE_PERFECT_TURNS := 4                # Salve (Perfect)
const MIRROR_IMAGE_IMAGES := 4                # Mirror Image
const MANA_WELL_TURNS := 4                    # Mana Well
const MANA_WELL_REGEN_MULT := 2               # Mana Well
const DISPEL_COUNT := 3                       # Dispel (harmful effects, from an ally)
const BLINK_TURNS := 2                        # Blink
const EXHORTATION_PCT := 35                   # Exhortation
const UNDYING_VIGIL_TURNS := 4                # Undying Vigil
const FIELD_DRESSING_PCT := 0.18              # Field Dressing
const FIELD_DRESSING_PERFECT_PCT := 0.24      # Field Dressing (Perfect)
const CAMOUFLAGE_TURNS := 3                   # Camouflage
const BOLA_TURNS := 4                         # Bola
const HUNTERS_MARK_TURNS := 6                 # Hunter's Mark
const BATTLE_TRANCE_TURNS := 4                # Battle Trance
const RALLY_RESOURCE_PCT := 0.15              # Rally
const WARCRY_TURNS := 4                       # Warcry
const IRONCLAD_TURNS := 4                     # Ironclad
const FORSAKE_TURNS := 3                      # Forsake: the turns Forsaken lasts (JQ §1)
# BATCH LV — the designer's starting values (design/content-designs.md, 24 Dec), each in one place.
const JUDGMENT_BRAND_TURNS := 3               # Brand of Judgment
const JUDGMENT_BRAND_RUIN := 2                # Brand of Judgment: the stacks an attack lays on its own dealer
const BLOOM_BONUS := 0.50                     # Bloom: over what the Renewal had left
const BLOOM_FLAT_PCT := 0.10                  # Bloom: of the Cleric's maximum, to a hero with no Renewal
const TARRED_TURNS := 5                       # Tar Pit
const TARRED_BURN_MULT := 2                   # Tarred: a Burn laid on it lasts this many times as long
const TARRED_BURN_TURNS := 1                  # Tarred: the Burn a Hunter's attack lays
const OVERFLOWING_GRACE_TURNS := 3            # Overflowing Grace: the ward's turns (its cap is the rune's payload)
const READ_THE_TELL_PCT := 20              # Read the Tell: % more a turn of the declared move's cooldown (JQ §3)
const SUMMON_SWAP_COST := 10                  # Summon Companion: the swap's price, to the player
const SUMMON_SWAP_DELAY := 1.0                # Summon Companion: the swap's initiative
const DEEP_WINTER_DIVISOR := 2                # Deep Winter: the deepest pile divided by it, rounded up
const INNER_ARCANE_BONUS := 1                 # Inner Arcane: the bonus
const ARCANE_ECHO_PERFECT_TURNS := ARCANE_ECHO_TURNS + 1  # Arcane Echo: a Perfect holds the mark longer
const UNMAKING_LOCK_PERFECT_TURNS := UNMAKING_LOCK_TURNS + 1  # Unmaking: a Perfect locks longer
# Batch W: this battle's dmg/heal/prevented per hero — banked into the
# per-spec share pools at battle end (rotation needs "share of the battles
# this spec was IN", which the stage totals can't give).
var _b_slice := {}
# BATCH BF §1: the same idea for Break DEALT, and a SEPARATE dict on purpose.
# `_b_slice` is summed wholesale into the damage-healing-prevented pool, so a
# Break key living in it would fold Break into the existing contribution share
# by nothing more than a `for` loop — the exact change this batch refuses to
# make. Two dicts, and the fold cannot happen by accident.
var _b_bd_slice := {}
# BATCH BJ §3a — the signature-payoff slice: spec passive id -> how many of
# that spec's SIGNATURE MOMENTS happened THIS battle (a "_b"-suffixed key is
# the spec's second moment where it has one — Cryomancer holds, Holy
# Intercessions, Beastmaster beast deaths). Banked trash-vs-boss in _check_end
# beside the Ruin denominators (the AX pattern, widened to all twelve specs)
# and reset with the scene like every other battle-local slice. Instrumentation
# only: nothing reads it back into gameplay.
var _b_sig := {}
# Batch Z: this battle's per-hero damage in REAL play, banked into the run
# ledger (Run.tally) at battle end so the run summary can show a whole-run
# damage share. Written only when `sim` is false — RunSim keeps its own
# stats path and must never double-count.
var _run_slice := {}
# BATCH IF §1 — THE READOUT (`scripts/readout.gd`): null in every process but the
# player's own game. Every call below is a read — `check_if` §1 runs a seeded fight
# with it on and off and reads the two byte for byte.
var _readout = null
# BATCH BL §2 — the recap's three battle-local slices, banked into Run.tally at
# _check_end beside `_run_slice` and under the SAME rule: real play only. Their
# shapes are the tally's own (hero -> key -> amount, and a list of records), so
# banking is a copy rather than a translation.
var _run_dealt := {}        # hero -> ability -> damage dealt
var _run_taken := {}        # hero -> "<source> / <ability>" -> damage taken
var _run_taken_total := {}  # hero -> damage taken (exact; never folded)
var _run_kills: Array = []  # the killing blows this battle
# BATCH BL §2 — THE ATTRIBUTION FRAME: who is dealing damage right now, and with
# what. Set at `_resolve`'s entry (which covers every strike, its splash, its
# echoes, its recoil and its self-costs in one place) and re-established after
# each NESTED resolve, plus explicitly at the handful of damage sites that live
# outside `_resolve` — the status ticks and the Overburn drain.
#
# `_dmg_src` is the unit so self-inflicted damage can be recognised by identity
# (victim == source) rather than by a list of ability names that would go stale;
# `_dmg_src_name` carries a source that is no longer a live unit, which is what
# a status tick from a dead applier is.
var _dmg_src: BattleUnit = null
var _dmg_src_name := ""
var _dmg_label := ""

var history: RichTextLabel
var history_panel: PanelContainer
var _log_toggle: Button

var sc_root: Control
var sc_cursor: ColorRect
var sc_result: Label
var sc_cancel: Button
# BATCH CM — the bar's top line is a MEMBER now because it has three things to
# say instead of one: the ordinary press, the gated ability whose Sloppy loses
# the cast (§1's tell, on screen at the moment of the press), and the defensive
# check on an incoming blow (§2). Written by `_run_skill_check` and restored by
# it, so nothing else has to know the label exists.
var sc_hint: Label
const SC_HINT_NORMAL := "SPACE or CLICK!"
var sc_active := false
var sc_pos := 0.0
var sc_dir := 1.0
# BATCH CN §1 — THE PROFILE THE BAR ON SCREEN IS CURRENTLY RUNNING.
#
# A MEMBER RATHER THAN AN ARGUMENT, and the reason is `_grade_skill_check()`:
# it is called from `_input` and `_unhandled_input`, which know about a mouse
# button and a key and can never know which ability is being cast. Batch CM's
# rule that the grader takes no arguments and must not learn which ability it
# is grading is therefore KEPT EXACTLY — it reads the profile the same way it
# read the constants, from outside itself. `_run_skill_check` writes this the
# moment it shows the bar, so what is graded and what is DRAWN are the same
# five numbers.
var sc_profile: Dictionary = SC_PROFILE_DEFAULT
# The two zone rects. Members as of Batch CN because they are RESIZED PER CAST
# from `sc_profile` — built once, a profile that changed the window would grade
# one thing and draw another, which is the worst failure this feature has: the
# player would be aiming at a lie.
var sc_good_zone: ColorRect
var sc_perfect_zone: ColorRect
# BATCH CS §2 — WHAT THE SEQUENCE EARNED, WRITTEN BY THE BAR THAT JUST RAN.
#
# `_run_skill_check` returns a GRADE and the sequence needs a second answer —
# how many presses landed — so one of the two has to travel another way. It is
# a member rather than a changed return type because the function has three
# call sites and only one of them is a sequence: widening the return to a
# Dictionary would make the defensive brace and every ordinary cast pay for a
# feature neither has.
#
# **IT CANNOT GO STALE, AND THAT IS BUILT RATHER THAN REMEMBERED.** It is
# cleared at the top of every `_player_turn` grade attempt and written by
# whichever branch produced the grade — the bar, the bot's roll, or neither.
# An empty dictionary means NO SEQUENCE RAN, which is what the no-bar branch
# leaves behind and the one honest answer there.
#   presses — how many the bar asked for      landed — how many were landed
#   full    — every press landed
var sc_sequence: Dictionary = {}


# Parties are grouped tight; names/bars/chips live on nameplate stacks at the
# screen edges (heroes left, enemies right), leaving the field to the sprites.
# feat/1080p — TWO ROWS A SIDE, ON THE 1536 x 864 UI FRAME. Each side stands in a back row and a front row, the front row
# lower on the screen and drawn over the back (`FIELD_Z_BACK`, `FIELD_Z_FRONT`, set in `_make_unit`). The columns alternate
# back, front, back — `FIELD_COL_STEP` apart, a row's own neighbours twice that — so a body in front stands between two
# behind it, never on one. The heroes keep to their half (columns 265 to 565, right of their plates, which end at 206),
# the warband to its own (971 to 1271, the heroes' columns mirrored about the middle, left of its plates at 1330), and
# the two innermost columns stand 406 units apart: with a body ~85 units wide, about 320 units (400 px on the 1920 x 1080
# window) of open ground stay in the middle. A unit's origin stands ~26 units above its feet.
const FIELD_ROW_BACK_Y := 560.0
const FIELD_ROW_FRONT_Y := 680.0
const FIELD_COL_STEP := 60.0
const FIELD_Z_BACK := 1
const FIELD_Z_FRONT := 2
# Party slot i: front, back, front, back from the middle outward.
const HERO_SLOTS := [Vector2(505, FIELD_ROW_FRONT_Y), Vector2(445, FIELD_ROW_BACK_Y),
	Vector2(385, FIELD_ROW_FRONT_Y), Vector2(325, FIELD_ROW_BACK_Y)]
# A companion's place, by the plate it takes after the party's: the first beast the back row's innermost column, the
# second (The Pack's) the front row's outermost. One beast is in the field at a time but for The Pack.
const COMPANION_SLOTS := [Vector2(565, FIELD_ROW_BACK_Y), Vector2(265, FIELD_ROW_FRONT_Y)]
# The warband, its back row listed first. Columns: back 971, 1091, 1211; front 1031, 1151, 1271.
const ENEMY_LAYOUTS := {
	1: [Vector2(1091, FIELD_ROW_FRONT_Y)],
	2: [Vector2(1151, FIELD_ROW_BACK_Y), Vector2(1031, FIELD_ROW_FRONT_Y)],
	3: [Vector2(1091, FIELD_ROW_BACK_Y), Vector2(1031, FIELD_ROW_FRONT_Y), Vector2(1151, FIELD_ROW_FRONT_Y)],
	4: [Vector2(1031, FIELD_ROW_BACK_Y), Vector2(1151, FIELD_ROW_BACK_Y),
		Vector2(1091, FIELD_ROW_FRONT_Y), Vector2(1211, FIELD_ROW_FRONT_Y)],
	5: [Vector2(971, FIELD_ROW_BACK_Y), Vector2(1091, FIELD_ROW_BACK_Y), Vector2(1211, FIELD_ROW_BACK_Y),
		Vector2(1031, FIELD_ROW_FRONT_Y), Vector2(1151, FIELD_ROW_FRONT_Y)],
	6: [Vector2(971, FIELD_ROW_BACK_Y), Vector2(1091, FIELD_ROW_BACK_Y), Vector2(1211, FIELD_ROW_BACK_Y),
		Vector2(1031, FIELD_ROW_FRONT_Y), Vector2(1151, FIELD_ROW_FRONT_Y), Vector2(1271, FIELD_ROW_FRONT_Y)],
}
# Nameplate stacks: plate i belongs to party slot i (companion = 5th hero slot).
# BATCH IH §6 — PITCHED TO THE PLATES THEY HOLD, so no plate runs into the next (the designer's rule):
# a hero's plate is 86 px with two resource bars (73 with one), so the heroes' stack steps 90 from
# 170 — six plates (four heroes and The Pack's two beasts) end at 706, under the turn strip (it ends
# at 88) and the crest strip above plate 0. An enemy's is 77 since KM's attack line (74 until KM) — 90 for the five that carry Rage (the
# four elites and the Ash-Wrought Tyrant; two until KH's) — and a warband never grows mid-fight (an Overrun's body takes a
# fallen one's place, and the stack is laid again then: LA), so its stack is laid by
# each plate's own height (`_stack_enemy_plates`) from 200, clear of the combat log above (to ~168),
# with `ENEMY_PLATE_GAP` between: six at 74 ended at 664, above the DEBUG button (678) they ran into at
# 82 from 210; since KM six at 77 would end at 682, so a stack whose foot would pass the button lifts until it clears it
# (`ENEMY_PLATE_FLOOR`), never above the MALICE row, closing its gaps if it must. The width is the plate's own (`BattleUnit.PLATE_W`). BATCH KI §1 — the warband's stack stands a column's
# width in from the edge: the Malice column (`MALICE_BAR_W`, `MALICE_BAR_GAP`) runs down its right side.
# BATCH LM §2 — the heroes' stack stands a column's width in from the edge too: the Resolve column (`RESOLVE_BAR_W`,
# `RESOLVE_BAR_GAP`) runs down its left side, Malice's mirror. (8 from the edge until LM.)
const RESOLVE_BAR_W := MALICE_BAR_W
const RESOLVE_BAR_GAP := MALICE_BAR_GAP
const HERO_PLATE_X := RESOLVE_BAR_X + RESOLVE_BAR_W + RESOLVE_BAR_GAP
const MALICE_BAR_W := 22.0       # the Malice column, its frame included
const MALICE_BAR_GAP := 4.0      # between the warband's plates and the column
const ENEMY_PLATE_X := 1536.0 - 8.0 - MALICE_BAR_W - MALICE_BAR_GAP - BattleUnit.PLATE_W
const PLATE_TOP := 204.0
const PLATE_STEP := 100.0
const ENEMY_PLATE_TOP := 240.0
const ENEMY_PLATE_GAP := 4.0
const ENEMY_PLATE_STEP := 80.0  # the provisional pitch a plate is built at, before the stack is laid
const PLATE_FLOOR := 854.0      # no plate's foot passes this
const ENEMY_PLATE_FLOOR := 810.0  # BATCH KM — no warband plate's foot passes this: the DEBUG menu's top (814 since feat/1080p) less the gap
const ENEMY_PLATE_TOP_MIN := MALICE_HEAD_Y + MALICE_HEAD_H + 2.0  # BATCH KM — nor its top above the MALICE row's foot (176 until KM)

# THE NEW 96x96 STRIPS, SHOWN AT 2x. A CLASS's art dresses every hero of that class, whatever core rune he holds, and is drawn
# untinted (the Director, 25 Dec: the class sprite wins over a core's older art, so the Berserker's and the Pyromancer's own
# sheets are kept in `assets/sprites/` and drawn nowhere). An ENEMY's art dresses every body of that kind. Display only:
# each key here is read by `BattleUnit._build_sprite` and nothing else. `sheet_prefix` names the strips' file prefix where
# the folder's own name would not (`orc_archer` holds `OrcArcher_*.png`); `sprite_offset_y` lifts the frame, in its own
# pixels, so a body's feet stand where the stock sheets' do.
const CLASS_ART := {
	"warrior": {"sheet_dir": "res://assets/sprites/test/warrior", "sheet_prefix": "Warrior",
		"frame_size": 96, "sprite_scale": 2.0, "sprite_offset_y": -28.0},
	"mage": {"sheet_dir": "res://assets/sprites/mage", "sheet_prefix": "Mage",
		"frame_size": 96, "sprite_scale": 2.0, "sprite_offset_y": -28.0},
	"cleric": {"sheet_dir": "res://assets/sprites/cleric", "sheet_prefix": "Cleric",
		"frame_size": 96, "sprite_scale": 2.0, "sprite_offset_y": -28.0},
	"hunter": {"sheet_dir": "res://assets/sprites/hunter", "sheet_prefix": "Hunter",
		"frame_size": 96, "sprite_scale": 2.0, "sprite_offset_y": -28.0},
}
# ART PREVIEW — A CARD's EFFECT (its data's `"vfx"`, the Ability's `vfx` metadata), drawn on the field as it is cast by `battle_display.gd`'s `_vfx_play`: a
# cast flash at the caster, a projectile flying to the target, an impact on it. Each beat is [strip, frames a second, scale];
# a strip is one row of square frames, its frame size its height and its frame count its width over its height. `flight` is
# the projectile's travel time in seconds. Display only: it reads two positions and nothing of the fight.
const VFX_EFFECTS := {
	"fireball": {
		"cast": ["res://assets/sprites/test/mage_fireball/Fireball_Cast_v3.png", 20.0, 2.0],
		"projectile": ["res://assets/sprites/test/mage_fireball/Fireball_Projectile_v3.png", 20.0, 2.0],
		"impact": ["res://assets/sprites/test/mage_fireball/Fireball_Impact_v3.png", 20.0, 2.0],
		"flight": 0.35,
	},
}
const VFX_Z := 50              # an effect draws above every body on the field
const VFX_CAST_REACH := 40.0   # the flash stands this far from the caster, toward the target
const VFX_CAST_LEAD := 0.15    # the projectile leaves this long after the flash begins
# WHERE A CLASS's CAST BEGINS, off its body's own place, on its drawn side: the Mage's staff head as he raises it. The flash
# rides the body there through the lunge and the projectile leaves from it. A class not here casts from `VFX_CAST_REACH`.
const VFX_CAST_POINT := {"mage": Vector2(48.0, -90.0)}
const ENEMY_ART := {
	"archer": {"sheet_dir": "res://assets/sprites/test/orc_archer", "sheet_prefix": "OrcArcher",
		"frame_size": 96, "sprite_scale": 2.0, "sprite_offset_y": -28.0},
}


# ══ BATCH HW §1d — AN ENEMY'S CLICK ZONE IS ITS OWN BODY, AND NO TWO OVERLAP ═══
#
# **WHAT OVERLAPPED.** Every unit's zone was a fixed 140x220 box centred on it
# (`unit._build_target_zone`), while `ENEMY_LAYOUTS` sets neighbours 80 apart across
# and 45-70 apart down — so in every warband of two or more the boxes overlapped (60x150
# between diagonal neighbours of four), and a hover lit whichever box sat on top, not
# the body under the cursor. The bodies themselves, 66-105 px wide at idle, mostly do
# not touch. **SO THE ZONE IS THE BODY**: the idle frame's opaque pixels
# (`unit.idle_body_rect`) grown by `TARGET_ZONE_MARGIN`, and where two still meet the
# overlap is split between them at its middle, across its thinner side. A zone only
# ever shrinks, so no pair split here can be made to overlap again by a later one.
# Enemies only: they are placed once, here, and never move home — an Overrun's body takes the
# spot of the one it replaces, and the standing bodies' fit is taken again then (LA). A hero's zone and a
# companion's are unchanged (`docs/state.md` carries that they overlap the same way).
const TARGET_ZONE_MARGIN := 8.0


# The modifier this battle is being fought under, or "" for none. One place
# answers it, so the spawn pass and the summon site (§4) cannot disagree.
func _active_modifier() -> String:
	if not Run.active or Run.pending_modifier == "":
		return ""
	var mod_id := String(Run.pending_modifier)
	return mod_id if Run.MODIFIERS.has(mod_id) else ""


# BATCH IN §1 — IS THIS MODIFIER THE ONE THE FIGHT IS FOUGHT UNDER? Asked live at each
# door, off `_active_modifier`, so a gate that arms a bargain and drives one door reads
# the same answer the fight does.
func _modifier_is(mod_id: String) -> bool:
	return _active_modifier() == mod_id


const SC_TRACK_W := 336.0  # skill check track width (bar UI at -20%)


# ══ BATCH LK §4 — RESTART RUN ASKS FIRST, ON BOTH MENUS ═════════════════════════════════════════════════════════════════
#
# **One press used to end the run**: the ☰'s *Restart Run* cleared the save and opened the hero draft at once, while
# *Forfeit* (battle) and *Discard* (the pouch) each asked first. The same small window asks now, on the map's menu and the
# battle's, with the run's end said plainly; *Keep playing* closes it and changes nothing.
const RESTART_TITLE := "RESTART THIS RUN?"
const RESTART_BODY := "This run ends here, and a new one begins at the draft.\nIt cannot be undone."
var _restart_panel: Control = null


# ---------- Batch AA: Forfeit Run (the alpha escape hatch) ----------
#
# THIS IS NOT A FIX FOR THE STALEMATE. The last-hero-standing-vs-healing-
# warband state (08-02) is a balance question the designer has deliberately
# left open, and the STALEMATE_TURNS guard that handles it is SIMS ONLY.
# Real play had no resolution mechanism at all: at the measured ~0.9% of
# battles a tester doing five runs lands in an unendable fight about a
# third of the time, and their only exit was force-quitting — which loses
# the run and gets reported as a freeze rather than as an opinion.
# Forfeiting ends the run EXACTLY as a wipe does, so it can never be
# exploited and needs no balance thought: it is strictly worse than winning.
const FORFEIT_REASONS := [
	["stuck", "This fight will not end"],
	["hard", "Too hard"],
	["bored", "Not enjoying it"],
	["bug", "Something broke"],
	["stop", "Just stopping"],
]

var _rune_roll_call: Array = []  # "hero: rune name" per equipped rune, logged at battle open
# BATCH LP §4 — the shared mechanics this fight's heroes have a card to build (`_fight_builds`, at the spawn): a rune that feeds
# on one nobody builds sits out (`Runes.MECHANIC_READ`), and its read sites ask this.
var _mech_builds: Array = []
# BATCH HL §6 — what the roll call adds after a worn rune whose payload's condition
# does not hold for this fight (HL §6's words, ruled at HN §2). Evaluated at the spawn, once.
const CONDITION_UNMET_TAIL := "its condition does not hold for these heroes, so it pays nothing this fight"
# BATCH HP §1c — A RUNE WHOSE CONDITION IS READ AS THE FIGHT RUNS SAYS SO, AND SAYS IT
# BOTH WAYS. At the opening it may hold or not, so the roll call's tail is not
# "this fight"; and a switch mid-fight is a new case GX's rule never met — a rune
# that starts or stops paying with nothing in the log reads as a stat nobody knows
# they have — so each switch owes its own line, in the roll call's shape.
const CONDITION_UNMET_LIVE_TAIL := "its condition does not hold as the fight opens, so it pays nothing until it does"
const LIVE_ON_TAIL := "its condition holds now, so it pays from here"
const LIVE_OFF_TAIL := "its condition no longer holds, so it pays nothing from here"
# BATCH HQ §1 — A REFUSED PAYLOAD CAN REACH A PLAYER, SO ITS TAIL IS IN A PLAYER'S
# WORDS. `Runes._load` reports a refused entry and KEEPS it — a hand-edited or modded
# data file loads one, and the roll offers it — and a worn rune's payload rides the
# save as it was built, so a payload a later build's door refuses arrives with the
# save. The reason is for the developer and goes to `push_error`; the player reads
# that the rune does nothing, in the roll call's own shape.
const LIVE_REFUSED_TAIL := "it cannot work as written, so it pays nothing this fight"
# THE LIVE DOOR'S STATE (BATCH HP §1c). `_live_pending` is filled at the spawn, one
# entry a worn payload the battle is to pay; `_open_live_payloads` turns each into a
# stamp on the built heroes once the field is laid. `_live_base` holds each touched
# field's value before any live payload wrote it and `_live_last` what this door
# last wrote, per unit, so a field is always RECOMPUTED from its base and never
# subtracted from — a cycle returns the number bit for bit.
var _live_pending: Array = []
var _live_stamps: Array = []
var _live_base := {}
var _live_last := {}
var _live_opened := false
var _forfeit_panel: Control = null
var _forfeit_nudge: Label = null
var _forfeit_nudged := false

# The nudge fires at the same order of magnitude as the sim's force-end, but
# it is a DIFFERENT thing: the guard ends a sim battle, this ends nothing.
const FORFEIT_NUDGE_TURNS := STALEMATE_TURNS


# Batch Z: the glossary in battle. The panel itself is inert Control UI —
# the only battle-specific work is gating this scene's raw _input while it
# is open (clicks are handled in _input here, so without the gate a click
# on the panel could grade a live skill check underneath it).
var _glossary: GlossaryPanel = null


var _settings_panel: PanelContainer = null
var _settings_dim: ColorRect = null


# Announcer banner removed by design: battle info lives in the combat log
# and floating text. Kept as a stub so resolve code stays readable.
func _message(_text: String) -> void:
	pass


# Appends one line to the battle history panel (echoed to stdout in
# autoplay debug runs so headless tests can grep the combat log).
# SIMS SKIP THE PANEL (Batch W): nothing can read it headlessly, and every
# appended line allocates TextServer RIDs that a long verbose battle
# exhausts — past the limit each _log call spews an 8-line engine
# backtrace, which turned a 13-minute sweep into hours and a 500 MB log.
# DOD_SIM_DEBUG=1 still prints, so the deadlock-vs-throttle discriminator
# is unaffected.
func _log(text: String, color := "#d8d2c4") -> void:
	if not sim:
		history.append_text("[color=%s]%s[/color]\n" % [color, text])
	if debug_prints:
		print("[LOG] %s" % text)


# BATCH KP — THE TURNS A CAST's LOG LINE SAYS A STATUS IS LAID FOR: Fleeting's cut of the figure the cast asked, by the count
# `add_status` lays by (`BattleUnit.laid_turns`), in words. A lengthening the door adds from the source reaches only the lines
# the door writes (a Sanctity's turns its own, Emberkeep's double Burn's). Fleeting stamps every body alike, so a line naming
# several bodies reads the caster's.
func _laid_words(u: BattleUnit, turns: int) -> String:
	return BattleUnit.turns_words(u.laid_turns(turns) if u != null else turns)


# ══ BATCH JB §2a — AMBUSHED: THE WARBAND'S OPENING RUN ═══════════════════════════
#
# **The order is a timeline with one door, this function, and the turn bar walks the same schedule**, so the run is one count both
# read (`_ambush_left`, set by `_apply_battle_modifier`) — the seat Cruel Order's `_turn_before` took at IN, which left with it at
# IO. While any of the run is left, no hero is handed a turn. **A turn placed before the fight's first tick stays before it, and only
# the Tracker's, the Hunter's class passive, at -0.01 (IO §0.5: a class passive outranks a modifier)**, which is why the card names
# him: an ally his opening turn seats there, as a Resonating Hourglass does at `_clock`, waits with the rest. A turn the warband is
# handed counts, a lost one included: the card counts turns, not blows.
# **WHEN THE RUN ENDS THE HEROES' CLOCKS MOVE ON BY THE TIME IT TOOK**, or every seed left behind on the timeline would hand them
# their turns back in a burst, and the card would be a delay that costs nobody anything. **A hero seated during the run already
# stands on the clock** (Watchtower's answer, a free action), so what moves on is capped at the slowest opening that hero could roll.
var _ambush_left := 0


func _ambush_waits(u: BattleUnit, t: float, left: int) -> bool:
	return left > 0 and u.is_hero and not (t < 0.0 and u.hero_key == "hunter")


func _ambush_moved_on(u: BattleUnit, t: float, clock: float) -> float:
	return minf(t, 100.0 / maxf(u.effective_speed(), 0.1)) + clock


# ══ BATCH JB §2b — OUTPACED: THE WARBAND FIRST, SPAN BY SPAN ════════════════════
#
# **The game has no rounds, so the timeline is read in spans of one basic swing at the average speed** (`OUTPACED_SPAN`), and in
# each span every enemy due acts before any hero due, each side in its own order; speed still counts across spans. **Two places
# order turns and both ask this**, so the loop and the turn bar cannot disagree; under any other card it is the timeline alone.
# A turn placed before the first span — the Tracker's, at -0.01 — stays before it (IO §0.5). The shape is IN's Cruel Order, read
# in `docs/design-notes.md` before this was built.
const OUTPACED_SPAN := BASIC_DELAY


func _turn_precedes(a: BattleUnit, ta: float, b: BattleUnit, tb: float, outpaced: bool) -> bool:
	if outpaced:
		var sa := floorf(ta / OUTPACED_SPAN)
		var sb := floorf(tb / OUTPACED_SPAN)
		if sa != sb:
			return sa < sb
		if a.is_hero != b.is_hero:
			return not a.is_hero
	return ta < tb


# Everything enemies can target / allies can help: heroes plus living companions.
func _hero_side() -> Array:
	var side: Array = heroes.filter(func(h): return not h.dead)
	for c in companions:
		if not c.dead:
			side.append(c)
	return side


func _find_ability(u: BattleUnit, ability_name: String) -> Ability:
	for ab in u.abilities:
		if ab.display_name == ability_name:
			return ab
	return null


# One place decides "can this ability be picked right now" so the buttons
# and the hotkeys can never disagree.
# ================= BATCH CO — A RECAST THAT WOULD DO NOTHING =================
#
# `add_status`'s default branch resolves a re-application as max() on duration and
# power (Burn, Chilled, Poison and Ruin have branches of their own — HS §1). For any
# status whose power is a SNAPSHOT OF LIVE STATE, a recast can therefore cost
# full resource, a full cooldown and the whole turn and return nothing: the
# weaker new value is discarded by the max and the player is never told. Vespers
# scales off the Cleric's maximum health, Magic Barrier off the Mage's, Divine
# Shield off the Devout's — every one of them moves during a fight.
#
# THE REFUSAL LIVES AT `_ability_usable`, THE SAME DOOR THE STANCE GATES USE, so
# the greyed button, the bot's available pool and the cast itself read from ONE
# decision. That is the rule CI set for Formless and the reason stance gates
# have never disagreed with themselves.
#
# **THE SCOPE LIMIT MATTERS MORE THAN THE RULE, AND IT IS NOT THE `damage`
# FIELD.** Refusal is only ever correct when the status application is the
# ability's ENTIRE payload — an ability that also deals damage, heals, or
# converts a resource must still cast, because that half is worth the turn on
# its own and refusing it would be a worse bug than the one being fixed. The set
# below was derived by walking `_resolve_special`'s call graph the way CN did
# for the skill-check tables, NOT by reading `damage` and `pressure`: those two
# fields are zero on Feint, Guard Change and Kill Command, which hit hard from
# inside their handlers. `check_co.gd` re-walks it so the table cannot rot.
#
# **FOUR OF THE FIVE CARDS THAT MOTIVATED THIS BATCH ARE DELIBERATELY NOT IN
# IT**, and each exclusion is the scope limit doing its job:
#   · FUNERAL PYRE pays `_overburn_refund` — the Burn it eats comes back as
#     Mana, so the conversion is a real payload even when the barrier does not
#     grow.
#   · STABILIZE vents Resonance into Mana AND heals 5% of maximum health.
#   · BATTLE SHOUT hands the caster +5 Rage.
#   · RECKLESS ABANDON spends the whole Rage bar (and CM already gates it below
#     one full step).
#   · BLESSING OF ZEAL ticks cooldowns down through Crusade.
# Only MAGIC BARRIER and VESPERS of the named cards qualify.
#
# **A KNOWN SHARP EDGE, RECORDED RATHER THAN WIDENED INTO:** Battle Shout,
# Stabilize and Eye of the Storm call `update_status` with a COMPUTED power
# after `_apply_status`, and `update_status` ASSIGNS power where `add_status`
# maxes it. On those three a weaker recast does not merely fail to improve, it
# overwrites the standing buff downward. All three are outside this batch's
# scope because their payload is more than the status, so the refusal cannot
# reach them and this batch does not pretend to fix them.
#
# **BATCH CP §0 CLOSED IT** — not by widening the refusal (the scope limit
# above was right: those three deliver a second payload and must still cast)
# but by CLAMPING the three call sites. Each reads `status_power` before
# `_apply_status` and writes the chip only when the new value is at least the
# standing one. `update_status` ITSELF IS DELIBERATELY NOT CLAMPED — see the
# call-site census in CP's changelog entry for why a global max would be wrong
# at the counter sites.

# THE QUALIFYING SET: 59 abilities whose whole payload is a status application.
# Membership is asserted against the live corpus by `check_co.gd`.
#
# **BATCH DA §2 ADDED THE 59th, GLACIAL PRISON, AND IT IS THE FIRST TALENT-GRANT
# IN THE SET.** It was reachable all along and nothing could see it: the Batch CL
# walk four gates carried never enumerated the five abilities a talent node
# grants into no pool, so CO's criterion was never run over them. `check_cz`
# re-ran the criterion once `Classes.ability_corpus()` reached 216 and named this
# one; DA takes it.
# BATCH DR §4 — `counter_time` JOINS, AND `wheeling_cut` DELIBERATELY DOES NOT.
# The rule is BO §5's: refuse a cast that could only ever do nothing. Counter
# Time's ENTIRE payload is a status, so a recast onto a field that already holds
# it at full depth buys literally nothing. Wheeling Cut deals real AoE damage
# and Break, so a recast is never wasted however long its grant has left — the
# same reason no damaging card in this list is one.
# BATCH DS §1 — FOUR OF THE HUNTER SIX JOIN AND TWO DELIBERATELY DO NOT, on
# BO §5's rule: refuse a cast that could only ever do nothing. `bear_brunt`,
# `dug_in`, `thick_hide` and `salve` are entirely a status on the caster, so a
# recast onto one already standing buys nothing but a duration the card never
# promised. **`bring_it_down` DOES NOT JOIN and it is the interesting one**:
# its number is SNAPSHOT off the deepest bond's Loyalty at the cast, and Loyalty
# is uncapped, so a recast on a deeper bond genuinely buys a bigger party-wide
# amp — it can never do nothing. **`Heads Down` is not in this system at all**,
# because it deals damage and Break like Wheeling Cut, which is the reason no
# damaging card is in this list.
const RECAST_GATED := ["aegis_wall", "alms", "anointing", "answering_steel",
	"anvil", "arcane_arrows", "battle_poise", "bear_brunt", "bloodbond", "bola",
	"camouflage", "counter_time", "dug_in", "salve", "thick_hide",
	"choking_smoke", "cons_ground", "consecration", "covering_guard",
	"divine_presence", "divine_shield", "divine_wrath", "downwind", "emberkeep",
	"exhortation", "feigned_guard", "formless", "ghostpack", "glacial_prison",
	"hoarfrost_armor",
	"hysteria", "immolate", "instinct", "interpose", "ironclad", "last_howl",
	"magic_barrier", "mana_shield", "mana_well", "mantle", "mirror_image",
	"null_field", "penance", "quickdraw", "recompense", "resonant_field",
	"retaliate", "rime", "rite_of_return", "shield_block", "slow_burn", "spite",
	"stalking_horse", "succession", "tripwire", "turn_the_blade",
	"umbral_sigil", "undying_vigil", "unity", "unslaked", "venom_coat",
	"vespers", "vow_suffering", "warcry",
	# BATCH JQ §1 — Forsake: its whole payload is Forsaken on one enemy, so a recast onto a field where every body already wears
	# it at full turns would buy nothing; its write below reads `FORSAKE_TURNS`, as its handler does.
	"forsake",
	# BATCH LV — Brand of Judgment, for the same reason (`JUDGMENT_BRAND_TURNS`).
	"judgment_brand"]

# The self-buffs whose duration and power are both authored literals. Held as
# data because forty match arms that each return one dictionary is the same
# table written forty times, and a table is the thing `check_co.gd` can walk.
const RECAST_SELF_PLAIN := {
	"aegis_wall": ["aegis_wall", AEGIS_WALL_TURNS], "anvil": ["anvil", ANVIL_TURNS],
	"battle_poise": ["battle_poise", BATTLE_POISE_TURNS], "downwind": ["downwind", DOWNWIND_TURNS],
	"feigned_guard": ["feigned_guard", FEIGNED_GUARD_TURNS], "formless": ["formless", FORMLESS_TURNS],
	"ghostpack": ["ghostpack", GHOSTPACK_TURNS], "immolate": ["immolate", 4],
	"ironclad": ["ironclad", IRONCLAD_TURNS], "mana_shield": ["mana_shield", 3],
	"mana_well": ["mana_well", MANA_WELL_TURNS], "null_field": ["null_field", NULL_FIELD_TURNS],
	"quickdraw": ["quickdraw", 6], "recompense": ["recompense", RECOMPENSE_TURNS],
	"retaliate": ["retaliate", 4], "turn_the_blade": ["turn_the_blade", TURN_THE_BLADE_TURNS],
	"unslaked": ["unslaked", UNSLAKED_TURNS], "venom_coat": ["venom_coat", 4],
}

# The specials in the set that write to the caster and to nobody else.
const RECAST_SELF_ONLY := ["alms", "answering_steel", "arcane_arrows",
	# BATCH DS — four of the six write to the caster and nobody else.
	# `bring_it_down` is absent because it stamps every living hero (Warcry's
	# shape), and `heads_down` because it writes to an ENEMY.
	"bear_brunt", "dug_in", "salve", "thick_hide",
	"bloodbond", "camouflage", "divine_presence", "emberkeep", "hoarfrost_armor",
	"instinct", "last_howl", "magic_barrier", "mirror_image", "spite",
	"stalking_horse", "succession", "tripwire"]


# §3 — ONE LOOK FOR THE FIGHT (the designer: *"make the UI on the battle screen ... look sleek and clean like you did for the
# nameplate menus"*): LJ's hero window — a dark fill, a one-pixel edge, corners rounded `LOOK_CORNER`, gold for what is chosen —
# built once as a theme and given to every Control laid on the fight's screen (`_take_fight_theme`), to every Control laid on
# the fight's own strips (`_take_fight_theme_on`: the Resolve and Malice columns, the combo row, the crest and bargain strips,
# the plates) and to every plate's panel, so a button or a panel nobody styled by hand, and every tooltip they show, takes it.
# A hand-set style still wins. Its margins on buttons and panels are Godot's own, so nothing laid out moves; a tooltip's box
# has its own (8 at the sides, 6 above and below).
var _the_fight_theme: Theme = null


const BAR_BTN_H := 34.0     # BATCH LM §1 — a bar button's height
const BAR_PAD := 6.0        # the bar's panel inset
const BAR_GAP := 4.0        # between the bar's buttons
const BAR_FOOT := 854.0     # the bar's foot (LL's tray's)
const LIST_GAP := 6.0       # between a list and the bar under it, and between a list and the detail box beside it
const LIST_EDGE := 8.0      # no list or detail box comes nearer the screen's edge
const LIST_KEYS := "Press a card's key, or click it · Esc closes"
const DETAIL_TOP_MIN := 115.0  # the detail box never rises over the turn strip (its foot ~106)
const DETAIL_PAD := 10.0
const DETAIL_TEXT_W := 300.0
const PICKER_W := 280.0
const PICKER_ROW_W := 256.0
const PICKER_ROW_H := 30.0
const PICKER_TITLE_COLOR := Color(0.85, 0.80, 0.68)
const PICKER_KEYS := "Tab cycles · Space picks · Esc closes"
# BATCH LM §3 — THE LOOK, LJ's hero window's: the dark fill, the quiet edge, the corner, gold for what is chosen (`UPGRADE_GOLD`).
const LOOK_CORNER := 6
const LOOK_PANEL := Color(0.06, 0.055, 0.075, 0.94)
const LOOK_PANEL_EDGE := Color(0.24, 0.22, 0.28)
const LOOK_FILL := Color(0.11, 0.10, 0.13, 0.96)
const LOOK_EDGE := Color(0.30, 0.28, 0.35)
const LOOK_FILL_HOVER := Color(0.14, 0.13, 0.17, 0.97)
const LOOK_EDGE_HOVER := Color(0.52, 0.49, 0.58)
const LOOK_FILL_LIT := Color(0.17, 0.15, 0.09, 0.97)
const LOOK_FILL_DARK := Color(0.08, 0.075, 0.09, 0.90)
const LOOK_EDGE_DARK := Color(0.20, 0.19, 0.23)
const LOOK_TIP := Color(0.08, 0.075, 0.10, 0.97)
const LOOK_TEXT := Color(0.93, 0.90, 0.82)
const LOOK_TEXT_HOVER := Color(1.0, 0.96, 0.86)
const LOOK_TEXT_DARK := Color(0.50, 0.48, 0.46)
const LOOK_QUIET := Color(0.64, 0.62, 0.58)
var _bar_holder: CenterContainer = null
var _abilities_btn: Button = null    # BATCH LM §1 — the bar's *Abilities ▾*; the cards' list, a companion's call and Called Shot's spot stand on it
var _items_btn: Button = null        # the bar's Items; the pouch stands on it
var _resolve_btn: Button = null      # the bar's Resolve; the calls stand on it
var _ability_list: PanelContainer = null
var _card_detail: Panel = null
var _card_detail_head: Label = null
var _card_detail_body: RichTextLabel = null


# ---------- summon picker (Tab cycles, Space summons, Esc closes) ----------

var _summon_picker: PanelContainer = null
var _summon_opts: Array = []
var _summon_btns: Array = []
var _summon_idx := -1


# BATCH JZ §3 — THE COMPANIONS A HUNTER's PACK HOLDS: the three every pet card offers, and Aper while
# Tusk and Bristle is worn (JY's ruling 5, the designer's). THE ONE ANSWER to "does the rune hand him the
# boar": the call (`_summon_choice`), Ghostpack's ghosts and Call of the Wild ask it; Kill Command orders
# whatever stands, and Aper stands only through the call.
func _pack_kinds(u: BattleUnit) -> Array:
	var out: Array = Classes.COMPANION_KINDS.duplicate()
	if u != null and u.rune_tusk_and_bristle > 0.0:
		out.append("aper")
	return out


# BATCH HB §1 — WHAT A SUMMON COMPANION CAST CALLS FOR `kind`, AND THE ONE PLACE
# IT IS BUILT: that companion's own call (`Classes.companion_call` — its arrival,
# its stats, its words) at THE CARD's price as the spawn baked it, so an upgrade
# or a rune that moves the card moves all three calls. **It keeps the CALL's name**
# ("Summon Ursus"), and the name is what keys a cooldown (`start_cooldown`), so a
# cooldown is kept per companion exactly as three cards kept it: a bear called
# this turn leaves the wolf and the eagle ready. The player's picker and the bot
# both come here, so the two cannot price a call differently. A hero who holds
# the call itself — a seat built by hand, or `DOD_SIM_ABILITIES` — is answered
# with that; one who holds neither gets null, and so does a hero who has
# dismissed the pet (the Sharpshooter holds no card to call with).
func _summon_choice(u: BattleUnit, kind: String) -> Ability:
	if u == null or not Classes.is_companion_kind(kind):
		return null
	# BATCH HF — APER IS TUSK AND BRISTLE'S: every Hunter's card offers the three,
	# and only one wearing the rune is handed the fourth. The ONE place a call is
	# built, so the picker, the swap and the bot are all gated by this line (the rune
	# read in `_pack_kinds` since JZ §3).
	if not _pack_kinds(u).has(kind):
		return null
	var own := _find_ability(u, "Summon " + kind.capitalize())
	if own != null and own.special == "summon":
		return own
	var card := _find_ability(u, Classes.PET_CARD)
	var call: Ability = Classes.companion_call(kind)
	if card == null or call == null:
		return null
	call.cost = card.cost
	call.delay = card.delay
	call.cooldown = card.cooldown
	return call


# BATCH IU §4 — A SWAP, AND THE ONE PLACE IT IS BUILT. At capacity a call is a SWAP, priced as
# one: `SUMMON_SWAP_COST` at `SUMMON_SWAP_DELAY`, no cooldown of its own, and the shared
# "Swap Companion" one `_do_summon` sets. Built off the call `_summon_choice` makes for the same
# companion, so a companion that cannot be called cannot be swapped in either. **The player's
# picker and the bot both come here** — the bot swapped by casting the call at the card's own
# price until IU, and the bot may play worse than a player but never by different rules (IL §3).
func _swap_choice(u: BattleUnit, call: Ability) -> Ability:
	if call == null:
		return null
	var beast: String = call.display_name.get_slice(" ", 1)
	var swap_desc := "Swap the pack: %s arrives with its\nswap effect%s.\nShared cooldown: %d turns." % [
		beast, " and +1 Loyalty" if u.has_engine("pack") else "", SWAP_COOLDOWN]
	if u.the_pack > 0:
		swap_desc += "\nReplaces whichever companion holds LESS\nLoyalty (ties: the older)."
	return Ability.make({"display_name": "Swap " + beast,
		"cooldown": 0, "cost": SUMMON_SWAP_COST, "special": "summon", "delay": SUMMON_SWAP_DELAY,
		"anim": "attack01",
		"perfect_id": "", "perfect_text": "",
		"description": swap_desc})


var _preview_locked := false
var second_target: BattleUnit = null  # choose_two abilities (Shrapnel)
var called_mode := ""  # Called Shot's chosen spot ("sunder"/"break"/"exposed")
var third_target: BattleUnit = null   # choose_three abilities (Hex of Ruin)
# BATCH HU §1 — the page each hero's cards last showed (the Abilities list; LL's tray for one batch), kept for the fight, so a
# hero who turned to page two finds it there on his next turn. Keyed by the unit.
var _bar_page := {}
# Hotkey slots for the current hero: {"ability": Ability} or {"summons": [...]}.
var _menu_entries: Array = []
# Keyboard targeting: Tab cycles the candidates, Space/Enter confirms.
var _kb_pool: Array = []
var _kb_idx := -1


# ---------- Called Shot spot picker (Tab cycles, Space picks, Esc closes) ----------

var _called_picker: PanelContainer = null
var _called_btns: Array = []     # BATCH LL §2 — its rows, for Tab and Space as every picker's
var _called_modes: Array = []
var _called_idx := -1
var _called_ab: Ability = null


# Batch AQ §5A. AP put the upgrade names on the tooltip and NOWHERE ELSE — a
# full run awards three upgrades to every hero, twelve across the party, all
# of them discoverable only by hovering forty buttons mid-fight. An upgraded
# ability wears a mark now, in the gold the map card's unspent-pick badges use.
# It reads `ability_upgrades`, which is fed from apply_upgrades' RETURN, so it
# can only ever mark an upgrade that really applied.
#
# **BATCH ID §3 — THE MARK IS ↑, WHICH NAMES AN UPGRADE WHEREVER ONE APPEARS (ID §0.1, the
# designer's).** It was ◆ from AQ to IC, and ◆ means a decision waits and nothing else (IC §0.4):
# a held upgrade reads ↑ on this button, on the hero sheet's chip, on the Blacksmith's offer and
# on the map card's corner, so the player learns the one glyph once.
const UPGRADE_GOLD := Color(1.0, 0.9, 0.5)


# ---------- item picker (Alt opens, Tab cycles, Space picks, Esc closes) ----------

var _item_picker: PanelContainer = null
var _item_btns: Array = []
var _item_ids: Array = []
var _item_idx := -1


const TARGET_KEYS := "Click one, or Tab and Space · Esc cancels"
var _target_what := ""    # BATCH LL §3 — the card, item or call whose target is being chosen


# BATCH IM §3b — THE SEVEN CARDS WHOSE PICK CAN PRODUCE NOTHING, each read off its own handler in
# `_resolve_special` (the arm named for it): three MOVE a thing onto the body picked from elsewhere, so a
# body that is the only one holding it moves nothing — Firedraw (Burn from every OTHER enemy), Transference
# (the deepest OTHER mark) and Cryoclasm (the oldest living prison, which cannot be driven onto itself);
# four CONSUME what the body picked carries, so a body carrying none of it is consumed for nothing —
# Cull (`_harvest_yield`), Requiem (Ruin), Funeral Pyre and Pyre Wake (Burn's turns).
const PICK_DUD_SPECIALS := ["firedraw", "transference", "cryoclasm", "cull", "requiem", "funeral_pyre",
	"pyre_wake"]


# ---------- BATCH BL §1: enemy intent ----------
#
# DECLARE ON SCHEDULE, RESOLVE ON TURN. Every enemy selects its next action the
# moment its turn ends (and every enemy selects once at battle start), stores
# that choice on `BattleUnit.intent`, and shows it. What the player sees is what
# resolves — modulo the three re-validation branches below, which exist because
# the board moves between the declaration and the resolution.
#
# THE CHARGING STATUS IS THE SAME MECHANISM, NOT A SECOND ONE. Batch V's wind-up
# was already a declared action that lands on a later turn; it now stores that
# action in `intent` like everything else, and the status survives only as the
# chip and as the cancel hook the turn loop checks. Anything that wants a
# two-turn declaration should set `intent.turns = 2` and add the chip — never
# build a parallel store.
#
# The seven categories, deliberately few. The ORDER is the classification: an
# AoE that also poisons reads as a Sweep because the sweep is the headline, and
# a status-applier reads as an Afflict only when it is NOT this unit's hardest
# hit (otherwise the damage is the headline and the status is a rider).
const INTENT_ICONS := {
	"strike": ["→", Color(0.90, 0.42, 0.38)],
	"sweep": ["⇉", Color(0.95, 0.52, 0.30)],
	"crush": ["▼", Color(0.80, 0.44, 1.00)],
	"afflict": ["●", Color(0.62, 0.82, 0.42)],
	"bolster": ["▲", Color(0.48, 0.72, 0.95)],
	"mend": ["+", Color(0.40, 0.88, 0.48)],
	"windup": ["!!", Color(1.00, 0.62, 0.30)],
}


# ══ BATCH JJ §2 — MALICE: ONE POOL FOR THE WHOLE WARBAND, FILLED BY WHAT THE HEROES DO TO IT ═════════════════════════
#
# It fills by a point for every `MALICE_DAMAGE_STEP` points of damage the hero side deals the warband, by
# `MALICE_PER_KILL` when a body of the warband falls, and by a point for every point of damage a blow spends past a body's
# last; it holds `MALICE_CAP`. A heal the warband casts on itself costs a point of it for every point of health the heal
# restores (§3, `_warband_heal`), so the warband heals a share of what is dealt it, a share a kill and the waste: never
# more than it was given. **You cannot be out-healed; you can only be taxed.**
#
# **IT IS THE WARBAND's, SO IT IS THE FIGHT's**: a battle var, empty at every fight's opening — and a quit fight restarts
# with it empty, as it restarts the warband at full strength (GH): nothing a fight holds rides the save, so no key and no
# version. **ITS DOORS ARE BL's**: the damage door, read by the frame's side (`_on_damage_taken`, which `unit._report_taken`
# hands what a blow spent past a body's last since JJ), and the one death door (`_on_unit_died`). A new source of damage to
# the warband that passes neither door fills nothing; a new heal on the warband pays through `_warband_heal` or it is free.
const MALICE_DAMAGE_STEP := 10
const MALICE_PER_KILL := 25
const MALICE_CAP := 150
# A body is HURT, to a heal, while it is missing at least this share of what the heal would restore it — the healers'
# spend policy (JJ §3): heal whenever the pool allows and a body is hurt.
const MALICE_HEAL_WORTH := 0.5
var malice := 0
var _malice_dealt := 0  # the hero side's damage this fight not yet a whole point
# What the pool did this fight: points it was given (`generated`), took (`banked`), let fall at the cap (`wasted`) and paid
# for healing (`spent`). Read by the instruments, and by three warband heals' log lines, each around its own call.
var malice_ledger := {"generated": 0, "banked": 0, "wasted": 0, "spent": 0}


# ══ BATCH JK §1 — WHAT ELSE THE POOL BUYS: THREE SPENDS (FOUR SINCE LA's OVERRUN), EACH A MOVE ON A KIND's LIST ═══════
#
# **THE POOL BUYS HEALTH AT ONE MALICE A POINT; EVERYTHING ELSE HAS A FLAT PRICE (JK §2).** A RAISE stands a fallen body of
# the warband back up at `MALICE_RAISE_PCT` of its health, once a body a fight, and costs the health it stands the body up with. A
# RALLY lays `warband_rally` on every standing body for `MALICE_RALLY_TURNS` turns — its blows land `MALICE_RALLY_PCT` harder, read in the
# strike loop, which no heal passes — for `MALICE_RALLY_PRICE`. An ENTRENCH lays `warband_entrench` for `MALICE_ENTRENCH_TURNS` turns — its
# armor multiplied by `BattleUnit.MALICE_ENTRENCH_MULT` at `effective_armor()`, the one door every blow's armor passes — for
# `MALICE_ENTRENCH_PRICE`. **A SPEND IS A MOVE, NOT A SIDE's ACTION**: it stands on a kind's list in `data/enemies.json`, the
# support half chooses it last (`_warband_spend`, after every heal and ward, so their policy stands), and it asks
# `_enemy_ready` for its cooldown and for its price on the body it names, as a heal does; a declared spend sets its price
# aside. **AN OVERRUN PUTS A NEW BODY INTO THE FIGHT, SINCE LA** (the designer's *Elites and zone bosses* and *Flat 90*; JK §1
# premise 1 found no such path, and `_overrun_join` is its one door): an elite or a zone boss, once a body of its warband has
# fallen, calls its zone's small body into the fallen one's place at the back of the order — once a fight, for
# `MALICE_OVERRUN_PRICE` — and the fallen body leaves the field for good. A Raise and a Resurrection put a fallen one back.
const MALICE_SPENDS := ["malice_raise", "malice_rally", "malice_entrench", "malice_overrun"]
const MALICE_RAISE_PCT := 0.40
const MALICE_RALLY_PCT := 0.30
# A Rally's clock counts down at each of a body's turn starts, before it acts, so a body strikes rallied on one turn fewer than
# the clock: 3, and every rallied body strikes rallied twice — the brief's two of its turns (JK's ruling 5, accepted at JL §0);
# a body that buys its Rally strikes rallied three times, since it buys first on its own turn (JL §1).
const MALICE_RALLY_TURNS := 3
const MALICE_RALLY_PRICE := 40
const MALICE_ENTRENCH_TURNS := 3
const MALICE_ENTRENCH_PRICE := 30
# The spends' policy (JK §1): a Rally waits for this many standing bodies. A spend costs its body no turn (JL §1), so the
# Rally no longer has a blow of its own to beat: two bodies, the brief's.
const MALICE_RALLY_BODIES := 2
var _malice_raised: Array = []   # the bodies a Raise stood up this fight: once a body, a fight
var _submerged_once: Array = []  # BATCH JW §3 — the bodies that have submerged this fight: once a body, a fight
# BATCH LA — THE OVERRUN (the designer's *Elites and zone bosses* and *Flat 90*): a flat price, as the Rally's and the Entrench's
# are; the small body each roster calls, its power-1 skirmisher of least health — the Scarlands' Orc Whelp, the JK brief's
# whelp, over the Orc Raider — read off the caller's own roster, so a fight outside a run calls what a run would.
const MALICE_OVERRUN_PRICE := 90
const OVERRUN_KINDS := {1: "thornling", 2: "whelp", 4: "frostbitten_thrall", 6: "grave_husk"}
var _overrun_called: Array = []  # the callers that have called this fight: once a caller, a fight
var _overrun_gone: Array = []    # the fallen bodies a called body replaced: out of `enemies`, hidden, kept


# ══ BATCH JW — THE DROWNED BARROW: THE PICK DOOR, THE STALL RULE, AND THE THREE MOVES THAT NEED A HANDLER ════════════════
#
# **ONE DOOR ANSWERS *MAY THIS BODY BE PICKED*: `_pickable`.** A submerged body is in no pool any blow, card, spell, scatter,
# splash, redirect, counter or support cast picks from — the census of every site is `docs/reports/JW-picks.tsv`, and `check_jw`
# §4 derives the sites from the source and reds on one the census does not hold. What reaches a body with no pick still
# reaches it: a tick it carries, damage returned to the body that struck.
func _pickable(u: BattleUnit) -> bool:
	return u != null and not u.dead and not u.has_status("submerged")


# ══ BATCH JJ §2 — THE WARBAND's POOL ON SCREEN ════════════════════════════════════════════════════════════════════════
#
# **A pool the player cannot see is invisible difficulty.** Malice is the side's, not a body's, so it stands on no plate.
# BATCH KI §1 (the designer's word: *"make the malice bar much thicker and noticeable and make it run vertically along the
# right side of the enemy namesplates"*) — it is a column of its own at the screen's right edge, beside the warband's stack
# and as tall as it (never shorter than `MALICE_BAR_MIN_H`), its fill rising from the foot; MALICE and its count stand on one
# row above the column, between the combat log's foot and the stack's top, where nothing else is drawn. The plates stand a
# column's width in from the edge to make the room (`ENEMY_PLATE_X`). A change in the pool flashes the fill. Its hover is the
# rule, every figure read off its constant, and who in this warband spends it. A sim draws nothing.
const MALICE_BAR_X := 1536.0 - 8.0 - MALICE_BAR_W
const MALICE_HEAD_Y := 193.0     # the row MALICE and its count stand on, under the combat log's foot
const MALICE_HEAD_H := 17.0      # a font-12 line
const MALICE_BAR_MIN_H := 160.0
const MALICE_BAR_INSET := 3.0    # the frame's width either side of the track
const MALICE_COLOR := Color(0.93, 0.22, 0.30)
const MALICE_FRAME_COLOR := Color(0.62, 0.20, 0.26)
var _malice_strip: Node2D = null
var _malice_fill_rect: ColorRect = null
var _malice_track: ColorRect = null
var _malice_count: Label = null
var _malice_hover: Control = null
var _malice_head_hover: Control = null
var _malice_drawn := -1
var _enemy_stack_span := Vector2(ENEMY_PLATE_TOP, ENEMY_PLATE_TOP)  # the warband's stack, top and foot (`_stack_enemy_plates`)


# BATCH KJ — THE RECIPE's COMBO, by the theme's name: its label on the row beside MALICE and the words on its hover.
const KJ_COMBOS := {
	"Warband": ["COMBINED ARMS", "While %d or more kinds of the warband\nstand, its blows deal %d%% more." % [COMBINED_ARMS_KINDS, int(round(COMBINED_ARMS_PCT * 100))]],
	"Swarm": ["PACK TACTICS", "Each skirmisher and sniper of the\nwarband deals %d%% more for every\nother body of it standing (a chip\nmarks each)." % [int(round(PACK_TACTICS_PCT * 100))]],
	"Monster Den": ["ALPHA", "While a tier %d enemy stands, the rest of\nthe warband deal %d%% more. When the last\ntier %d enemy falls, the rest are Dazed." % [ALPHA_TIER, int(round(ALPHA_PCT * 100)), ALPHA_TIER]],
	"Cursed Company": ["COMPOUNDING CURSE", "A hero carrying %d or more of the\nwarband's debuffs takes %d%% more\nfrom it." % [CURSE_DEBUFFS, int(round(CURSE_PCT * 100))]],
	"Honor Guard": ["BODYGUARDS", "While a tank of the warband stands\nunbroken, its elite takes %d%% less\nfrom blows." % [int(round(HONOR_GUARD_CUT * 100))]],
	"Ritual": ["THE RITE", "Counts down on each healer's turn. At\nzero every body of the warband heals to\nfull and the count restarts. A healer\nStunned, Frozen or Broken on its turn\nadds one."],
	"Poison Volley": ["FOCUS FIRE", "Every ranged unit aims at the hero with\nthe most Poison, and that hero takes %d%%\nmore from ranged units." % [int(round(FOCUS_FIRE_PCT * 100))]],
	"Lightning Storm": ["STATIC CHARGE", "Each heal the warband casts adds a\ncharge. At %d its next single blow\nstrikes every hero, and the charges\nclear." % [STATIC_CHARGES]],
	"Rage Company": ["BLOOD IN THE WATER", "All enemies attack the target with the\nweakest health, regardless of taunts.\nA Singled Out hero still draws them."],
	"Guardian Circle": ["INTERLOCKED SHIELDS", "The warband takes %d%% less from blows\nfor each tank of it standing." % [int(round(INTERLOCK_CUT * 100))]],
	"Elite Patrol": ["FIELD MEDIC", "Its healers heal the elite first, and\ntheir heals on it are %d%% larger." % [int(round(FIELD_MEDIC_PCT * 100))]],
	"Boss Escort": ["LOYAL RETINUE", "While %d or more of its escort stand,\nthe boss takes %d%% less from blows." % [RETINUE_ESCORTS, int(round(RETINUE_CUT * 100))]],
}
const KJ_COMBO_W := 196.0                     # the combo row's width, ending left of the MALICE row
var _kj_combo := ""                           # this fight's recipe, when it carries a combo; "" for none
var _kj_struck := {}                          # a hero -> the bodies that struck it since its last turn (Flank)
var _kj_guard_used := {}                      # a guard -> true once it took a blow in the acting unit's turn
var _kj_roared := {}                          # a body -> true once Frost Fury fired (the page's "The first time")
var _kj_rite_left := 0                        # The Rite's count
var _kj_charges := 0                          # Static Charge's charges
var _kj_combo_label: Label = null
var _kj_combo_hover: Control = null


# ══ BATCH KL — A PASSIVE SHOWS ITSELF ═══════════════════════════════════════════════════════════════════════════════════
#
# The designer's, 28 November: *"there was no indication that blood tribute ever activated. when something similar to this
# happens, i want it to be indicated in the battle log, a chip on the respective enemy, as well as float text that briefly
# appears above the affected enemy to state it. passive traits can take the place of an ability for an enemy."* Two kinds of
# passive work through a warband body without a turn: a KIND's own (`passives` in enemies.json — Blood Tribute, the first) and
# the RECIPE's combo (`KJ_COMBOS`). Each carries a CHIP on every body it works through, its reading live, read again at the
# fight's start, at every death and Raise and at every turn's start (`_kl_refresh_passives`); and each time one changes a blow,
# a pick or a heal, `_kl_fired` writes the log's line and floats the passive's name over the body it works on (a steady float:
# it draws no die). An event a combo already logs — Static Charge's charge, The Rite, Alpha's Daze — floats beside its line
# (`_kl_float`).
const KL_PASSIVE_COLOR := Color(0.92, 0.55, 0.62)
const KL_COMBO_NAMES := {"Warband": "Combined Arms", "Swarm": "Pack Tactics", "Monster Den": "Alpha", "Cursed Company": "Compounding Curse",
	"Honor Guard": "Bodyguards", "Ritual": "The Rite", "Poison Volley": "Focus Fire", "Lightning Storm": "Static Charge",
	"Rage Company": "Blood in the Water", "Guardian Circle": "Interlocked Shields", "Elite Patrol": "Field Medic", "Boss Escort": "Loyal Retinue"}
var _kl_floated := {}                         # "body id|passive" -> the frame it last floated (one float a body a frame)


# The falls of a body's warband since the fight began, the body aside, each counted as it fell (`_on_unit_died`): what Blood
# Tribute pays on. A Raise takes none back — the designer's *"for the rest of the fight"* (answer 1).
var _kl_tribute := {}                         # a Bloodcaller -> the falls of its warband it has taken
# BATCH BQ — WHAT DISPEL MAY STRIP FROM AN ENEMY. It is DERIVED rather than a
# list of names, on `_intent_category`'s rule: anything that is not a DEBUFF is
# a candidate, so a beneficial status a later batch authors onto an enemy is
# dispellable the day it lands without anybody remembering to come back here.
#
# THE EXCLUSION LIST IS THE PART WORTH READING, AND EVERY ENTRY IS A TRAP THE
# DERIVED RULE WOULD OTHERWISE WALK INTO. `DEBUFF_IDS` deliberately does NOT
# hold the five MARKS the party applies — covenant, quarry, snare_line,
# feinted, hunt_mark — each absent for its own good reason (a mark is not an
# affliction; see the comment on DEBUFF_IDS itself). Left to the derived rule
# they read as "beneficial effects on an enemy", and DISPEL WOULD STRIP THE
# PARTY'S OWN WORK — the exact opposite of the ability. `ruin_primed` is the
# same trap through another door: it is the primer rather than the mark, so it
# is not in DEBUFF_IDS either, and dispelling it would defuse the Occultist's
# bomb for him. `charging` is a declared blow, not a boon — CANCELLING A
# WIND-UP IS WHAT A BREAK IS FOR (Batch V), and handing that to a 15-Mana
# utility card would quietly delete the Ash Hurler's whole lesson.
const DISPEL_NEVER := ["covenant", "quarry", "snare_line", "feinted",
	"hunt_mark", "ruin_primed", "charging", "spec_passive", "spec_passive_2",
	# BATCH BW — `blood_debt` and `vendetta` are the party's OWN MARKS, laid on
	# an enemy, and this list is what stops a Mage's Dispel stripping them FOR
	# that enemy. They are deliberately NOT in `DEBUFF_IDS` (they are marks, and
	# a battle-long entry there reads as 999 turns remaining, so a mender's
	# longest-first Cleansing Rite would take them every single time — `feinted`'s
	# reason) — and `_dispellable_buffs` is DERIVED from exactly that absence, so
	# leaving them out of both lists would have made them beneficial statuses in
	# the eyes of the one ability that strips those. BU named this trap through
	# the Suffering door; this is it arriving through the mark door.
	#
	# VENDETTA'S TAUNT HALF IS A SEPARATE `mocked` STATUS AND IS DELIBERATELY
	# STILL CLEANSABLE, because `mocked` has always been — that is the same
	# exposure The Whole Room's permanent taunt already carries, and inventing a
	# carve-out for one card would make two permanent taunts behave differently.
	# BATCH CH — `reacquire` is the Sharpshooter's own named quarry, battle-long,
	# laid on an enemy. Same two halves as the two marks above, for the same two
	# reasons; the other five statuses the Hunter nine register sit on a HERO and
	# belong in neither list.
	"blood_debt", "vendetta", "reacquire",
	# BATCH GM §3 — THE THREE THE DERIVED RULE STILL HANDED TO DISPEL, AND THE
	# CARD'S OWN TEXT DECIDES IT: Dispel strips "beneficial" effects from an
	# enemy, and each of these is the party's work on the enemy wearing it.
	# `party_mark` (Hunter's Mark) and `arcane_echo` are MARKS — each card
	# clears its own last one, which governs the caster's recast and was
	# never a reason to leave a Mage's Dispel able to take it. GL drove the
	# first: a Hunter's Mark laid, a Mage's Dispel cast on that enemy, the mark
	# gone. `rime` is NOT a mark, and it is here rather than in `DEBUFF_IDS` on
	# purpose: that list also feeds a Survivalist's breadth count and a
	# mender's Cleansing Rite, so moving it there would move two magnitudes,
	# and this list moves only what Dispel may take.
	"party_mark", "arcane_echo", "rime",
	# BATCH GO — the two marks a rule lays on an enemy (Common Foe's and the
	# Arbiter's) are the heroes' work, so Dispel may not take them. The bond's
	# `oathbound` chip is NOT here: it sits on a HERO, and Dispel reads this list
	# on an enemy only — CH's convention, a hero-side status in neither list.
	"tracked", "judged",
	# BATCH JQ §1 — `forsaken` is the party's MARK on a body of the warband (Forsake), the marks' convention above: no
	# affliction, so it is not in `DEBUFF_IDS` (a mender's Rite cannot take it), and here, so a Mage's Dispel cannot either.
	"forsaken",
	# BATCH LV — Brand of Judgment's mark, the same convention.
	"judgment_brand",
	# feat/avenger-core — the Avenger's mark, the same convention.
	"payback"]


# Dominant Presence bookkeeping: the Swordmaster's armor feeds on the
# debuffs he lands.
func _note_debuff_applied(source: BattleUnit, status_id: String) -> void:
	if source != null and source.dominant_ranks > 0 \
			and BattleUnit.DEBUFF_IDS.has(status_id):
		source.debuffs_applied += 1
		_log("   → Talent: Dominant Presence — %s's armor +%d%% (%d debuff%s landed)" % [
			source.unit_name, 15 * source.dominant_ranks * source.debuffs_applied,
			source.debuffs_applied, "" if source.debuffs_applied == 1 else "s"],
			"#b0a8e0")


func _lowest_hp(pool: Array) -> BattleUnit:
	var best: BattleUnit = pool[0]
	for h in pool:
		if h.hp / float(h.max_hp) < best.hp / float(best.max_hp):
			best = h
	return best


# The living hero carrying a passive, or null (Batch W: attribution for
# passive-driven mitigation like the Chilled swing malus).
func _living_hero_passive(pid: String) -> BattleUnit:
	for h in heroes:
		if not h.dead and h.has_engine(pid):
			return h
	return null


# Highest rank of a talent stat among LIVING heroes (party-wide talents
# like Hypothermia, Brittle Ice, Hungering Cold, Frigid Grip).
# BATCH EM — THE SECOND FIELD IS THE RUNE'S HALF OF A RE-KEYED COUNTER, and it
# is summed PER HERO before the party max is taken. The party aggregation is
# unchanged: the best single hero still governs. What changes is what "best"
# means for a hero holding the rune and not the node — under the old signature
# he read 0 and the rune paid nothing, in silence, which is DP's Whispering
# Dark case arriving through a string key.
func _max_hero_rank(field: String, rune_field: String = "") -> int:
	var best := 0
	for h in heroes:
		if not h.dead:
			var v := int(h.get(field))
			if rune_field != "":
				v += int(h.get(rune_field))
			best = maxi(best, v)
	return best


# ADJACENT (keyword): the enemies DIRECTLY beside the target in formation
# order. A dead neighbor NEGATES the adjacent bonus on that side — the
# effect never jumps past a corpse to the next living enemy. Used by
# splash effects (Sundering).
func _adjacent_enemies(target: BattleUnit) -> Array:
	var idx := enemies.find(target)
	if idx < 0:
		return []
	var adjacent: Array = []
	if idx > 0 and _pickable(enemies[idx - 1]):
		adjacent.append(enemies[idx - 1])
	if idx + 1 < enemies.size() and _pickable(enemies[idx + 1]):
		adjacent.append(enemies[idx + 1])
	return adjacent


# Base chances for the attack rolls. Many things will modify these later.
# (The grant-all review aid lives on Run.debug_grant_all — toggled from
# the MAP burger, where it can still shape the next spawn.)

const MISS_CHANCE := 0.05
const PARRY_CHANCE := BattleUnit.HERO_PARRY_CHANCE  # hero baseline — a hero's config carries it (HO §0)
const ENEMY_PARRY_CHANCE := 0.025 # enemy baseline (half the hero rate)
const CRIT_CHANCE := 0.10
# BATCH EW — CRIT CHANCE ABOVE CERTAINTY BECOMES CRIT MULTIPLIER. What one
# point of surplus crit CHANCE buys in crit MULTIPLIER once the assembled total
# has passed 1.0. A certainty cannot be improved, so before this constant
# existed every point past it evaporated — measured at EV §3 on Aguila's party
# crit, and shared with every other source rather than owned by the eagle.
#
# **BATCH EX RULED THE RATE AND MOVED IT 1.0 -> 0.50.** EW shipped it at
# Focus's own rate and flagged it as the designer's; this is that ruling, and
# the reasoning is recorded with it so the priced alternative is not
# re-proposed later as a discovery.
#
# **1.0 IS FOCUS'S EXCHANGE RATE, AND FOCUS IS ONE METER, ONE SPEC, ONE
# TARGET.** `FOCUS_STEP` buys 0.005 of chance below the conversion point and
# 0.005 of multiplier above it, so Focus trades one for one — but this
# constant prices a total assembled over TWELVE statements (thirteen terms;
# the first carries the base and a Broken target's 25%) and fed by the whole
# party, and nothing has ever tested that those two answers should be the
# same number. It is still deliberately NOT written as
# `FOCUS_STEP / FOCUS_STEP`: a derivation would assert they must stay equal,
# and one line is what makes this constant movable.
#
# **THE TAIL IS THE REASON, NOT THE MEAN.** The term feeding the deep end has
# no ceiling anywhere — Aguila's boon rides an uncapped Loyalty meter — so the
# certainty ceiling was acting as a de facto clamp on an unbounded term, and
# this rate decides how much of that clamp is given back. EW measured the
# worst single blow going x1.5 -> x12.74 at 1.0 and -> x7.12 at 0.50.
# **0.25 was rejected as too timid**: its aggregate swing at rows 1-9 barely
# clears the live comparison's own noise floor. `docs/reports/EX.md` §1.
const CRIT_EXCESS_STEP := 0.50
# Death Ray's gate — THE one place the line is decided, read by
# `_ability_usable`, its tooltip affordance and the bot's rotation.
# BATCH AU RAISED IT 5 -> 8. At twelve stacks the ability lands 325% of Attack
# in one hit, and a genuinely LATE button is more on-theme than a turn-five one.
# Terminal Velocity's 15-stack threshold still sits clear above it.
const DEATH_RAY_STACKS := 8
# Where the bot decides Overcharge is finally worth a turn. A BOT POLICY NUMBER,
# not a design one — Overcharge itself has no threshold.
const OVERCHARGE_BOT_STACKS := 8
# Where the bot stops preferring Ice Lance and starts preferring Shatter. ALSO A
# BOT POLICY NUMBER: it sits just past the crossover (three turns held is worth
# less than the Lance's 35% plus its stack bonus; five is worth more).
const SHATTER_BOT_TURNS := 5
# Hour of Need (Holy, Batch AV; renamed by AW §9): how low ANY hero has to be
# for the party to close ranks. THE one place the line is decided — the damage
# block and the node text read the same number.
const HOLY_VIGIL_AT := 0.30


# Is any living hero (companions excluded) under this fraction of their
# maximum health? A named method rather than an inline lambda: a multiline
# lambda in a call argument is the GDScript trap CLAUDE.md records.
func _any_hero_below(frac: float) -> bool:
	return _heroes_below(frac) > 0


# …and how many. Shared Vigil asks the first question, the bot's Hymn gate
# asks the second, and both must count the same bodies.
func _heroes_below(frac: float) -> int:
	var n := 0
	for h in heroes:
		if not h.dead and not h.is_companion and h.hp < h.max_hp * frac:
			n += 1
	return n


# ---------- GLACIAL HOLD (Batch AS §1) — the Cryomancer's spine ----------
#
# ONE mechanic in three clauses, each with exactly one place that decides it.
#
#   PERMAFROST — Chilled stacks HE applies never expire. That clause lives in
#     _apply_status below (eff_turns = -1) and is unchanged since Batch O.
#   THE HOLD   — a Frozen enemy stays Frozen INDEFINITELY. It is released only
#     when he chooses to release it: Ice Lance, Shatter, or a freeze past his
#     hold limit (which evicts the OLDEST). NOTHING ELSE THAWS IT — not ally
#     damage, not his own Blizzard, not time. A released enemy comes back on 1
#     stack of Chilled, so the engine stays warm.
#   THE WINDOW — a held enemy takes +15% damage from a hero's strike (+30% with
#     Killing Frost). Clauses 2 and 3 together are the design: the hold is
#     simultaneously denial and a party-wide damage window he opens and
#     closes, so his control is a team resource rather than a solo trick.
#
# A NAMED RELEASE WITH NO ACCIDENTAL THAWS IS A DELIBERATE CHOICE over the
# alternative (any single-target hit from him breaks it). The alternative is
# more physical and much less legible, and it makes his own Blizzard a
# liability. "The only way that enemy acts again is if the Cryomancer lets
# it" is the sentence this section exists to make true.
#
# THE SPINE CARRIES NO COST CLAUSE, unlike Overburn, and that is deliberate.
# His cost is tempo: every turn spent building stacks is a turn not spent
# killing, and he can hold ONE enemy. Control should not be self-harm. If the
# hold proves too cheap the lever is stack-build rate, not a tax bolted on.
#
# BOSSES KEEP THEIR CARVE-OUT AND GET ONE MORE: they resist Frozen until
# Broken (the guard at the top of _apply_status), and a held boss releases on
# its own after one turn — it keeps its place on the timeline and spends that
# turn in the ice. A boss removed from the fight indefinitely is not a control
# fantasy, it is a softlock.
#
# `_holds` is the ONE answer to "is this enemy held", so the initiative bar,
# the damage window, Brittle Ice, Cold Snap, Cryoclasm and the bot all read
# the same list and cannot disagree.
const HOLD_WINDOW := 15         # +% damage a held enemy takes from a hero's strike
const HOLD_RELEASE_STACKS := 1  # what a released enemy comes back on
# SHATTER SCALES ON TIME HELD, NOT STACKS HELD (Batch AT §8). AS reported it
# never firing and correctly called that a design tension rather than a bot bug:
# Shatter (Thaw) and Absolute Zero (Deep Freeze) are both capstones and only one
# is takeable, so at a hold limit of one Shatter and Ice Lance did the same job
# and the Lance was cheaper. Charging on TURNS resolves it without touching
# either capstone — at three turns held it is worth less than Ice Lance's 35%
# plus its stack bonus, the crossover sits around turn four or five, and past
# that the Lance can never match it. THE HOLD STOPS BEING A BINARY STATE AND
# BECOMES A CHARGE, which is right for a spec whose currency is time.
const SHATTER_PER_TURN := 10    # % of Attack per turn a released enemy spent held
const SHATTER_TURN_CAP := 12    # and the ceiling on that count
# THE COUNTER BELONGS TO THE HELD ENEMY (BattleUnit.hold_turns) AND IS ADVANCED
# IN EXACTLY ONE PLACE — `_hold_sync`, walking `_holds`. It is deliberately NOT a
# dictionary parked beside `_holds`: that would be a second answer to "is this
# held" and the two could disagree. Because only `_hold_sync` writes it, and it
# only ever walks the ledger, a counter can never advance on an enemy that is not
# in a prison — and it advances ONCE PER TURN, not once per unit per turn.


func _is_held(u: BattleUnit) -> bool:
	return _holds.has(u)


# WOULD A FREEZE ON `target` BE A HOLD, OR ORDINARY ICE? The ONE authored copy
# of the question. A hold needs a living Cryomancer, and it is never laid on a
# HERO — Hoarfrost plus an enemy chill can reach one, and a held hero would be a
# softlock wearing the spec's clothes.
func _freeze_holds(target: BattleUnit) -> bool:
	return _living_hero_passive("permafrost") != null and not target.is_hero


# BATCH HU §3a — THE ORDINARY FREEZE'S LENGTH, AND ITS ONE AUTHORED COPY. Two readers: the
# freeze above, when it is not a hold, and Downwind's copy of a freeze, which is always one
# of these and never a hold (the Downwind block in `_apply_status` says why). BATCH KS — and a third: Returned Burden's
# carry of a lifted freeze (`_return_burden`), one of these at most.
const ORDINARY_FREEZE_TURNS := 1


# BATCH KN — A TAUNT's WORDS WHERE BLOOD IN THE WATER REFUSES THE PULL (KL's finding: Mocked's hover promised a pull the combo
# refuses, `_choose_enemy_action`): a body of a Blood in the Water warband still takes the taunt — Goading Roar's cut still pays
# on it — but nothing pulls it, so its chip says so. Every other body's Mocked says what it always said.
const KN_MOCKED_UNPULLED := BattleUnit.MOCKED_UNPULLED_DESC


# DoT strength snapshots the APPLIER's Attack: Burn 6%, Poison 3% per stack.
# Accelerant (Pyromancer talent) hardens Burn ticks by +1%/rank.
# ══ BATCH GN §2 — ELEMENTAL WEAKNESS IS FILLED, NOT CREATED ══════════════════
#
# GG retired the glossary entry because nothing could apply the status: its one
# applier was Crushing Blow's rider, which reads a talent field no node has
# written since FX. **Magic Burst, the Mage's class-kit card, applies it now**,
# and the retired machinery is what it fills — the `elem_weak` id, its chip, and
# its ONE read site in the strike loop, which lowers the target's resistance to
# every school but physical by the status's power in points.
#
# **THE RULING AND THE RETIRED DEFINITION, SIDE BY SIDE.** The ruling is +15%
# damage taken from every non-physical attack for 3 turns. The retired
# definition names the same set and a resistance, not a multiplier. TAKEN: the
# retired mechanism at the ruled 15 and the 3 turns both name. The two agree
# exactly on a school the target neither resists nor is weak to; either way a
# weakened blow gains 15% of its size before resistance. `docs/reports/GN.md`
# §2 carries the difference.
#
# **ONE DOOR, TWO APPLIERS.** The dormant rider and Magic Burst both write the
# status here, so the chip is written once and a weaker write cannot overwrite a
# stronger one downward (CP §0's clamp: `update_status` ASSIGNS the power).
const ELEM_WEAK_PCT := 15
const ELEM_WEAK_TURNS := 3


# Overburn's fuel (Batch AG, kept by AR): the TOTAL turns of Burn standing on
# the enemy team, not the number of enemies alight. One enemy burning for six
# turns feeds the passive exactly as hard as six burning for one.
func _total_burn_turns() -> int:
	var total := 0
	for foe in enemies:
		if foe.dead:
			continue
		var b: Dictionary = foe.get_status("burn")
		if not b.is_empty():
			total += maxi(int(b.get("turns", 0)), 0)
	return total


# BATCH BS §2 — `_drain_burn_turns` IS DELETED, AND `_total_burn_turns` ABOVE
# IS THE SINGLE DENOMINATOR AGAIN. The second one existed for exactly one
# reason: Ember Debt exempted an enemy from Overburn's Mana DRAIN, and a bill
# with an exemption needs its own total. THE BILL IS GONE (see below), so the
# exemption had nothing to exempt anyone from and the two collapse into one.
# `BattleUnit.ember_debt` went with it; the ability was re-authored.


# OVERBURN, CLAUSE 1 — the reward, and THE ONE PLACE ITS CAP IS DECIDED.
# +2% damage per remaining Burn turn on the enemy team, capped at +40%.
#
# BATCH BS §2 — THE CAP IS FLAT AND NOTHING LIFTS IT ANY MORE, which is a
# change and is said plainly rather than left to be discovered. `_overburn_capped`
# is DELETED with the drain: Heat Shimmer (+20 cap points), Immolate and
# Cauterise-under-20-Mana were the only three lifters, and all three were
# clauses of the Inferno lane the batch re-authored. Raising the payoff's
# ceiling is Detonation's subject, not Inferno's — and every Detonation node
# is already authored, so THE CAP-RAISE WAS DROPPED RATHER THAN REHOMED. A
# later batch wanting one has to author it deliberately, which is the whole
# point of deleting a function instead of leaving it always-true.
#
# THE OLD ASYMMETRY ("the reward caps and the cost does not") DIED WITH THE
# COST. Do not restate it and do not rebuild a cost to justify it.
# Abilities that CONSUME Burn (Detonation, Wildfire, Cataclysm) pass the total
# they measured BEFORE their own consumption — the consuming cast is still
# paid for the field it emptied, and only later turns see the ash.
const OVERBURN_STEP := 2.0
const OVERBURN_CAP := 40.0

# ---------- BATCH BS §3 — THE INFERNO LANE'S CONSTANTS, IN ONE PLACE ----------
# Every magnitude the lane does NOT hold in a node counter lives here, so a
# reprice is one file and one block. The counters hold the tunable headline of
# each node; these are the terms a node text states but does not scale.
# Immolate's mitigation, read at the strike-target block. The ABILITY's own
# numbers (cost, initiative, cooldown, duration) live in its payload.
const IMMOLATE_CUT := 0.20
# Backblast: the health fraction that arms it, and the Burn it lays on the
# field. Its HEAL is the node's counter (`backblast`), because that is the
# number a reprice would move.
const BACKBLAST_AT := 0.40
const BACKBLAST_BURN := 4
# Forge Body's ceiling, and it is a real ceiling rather than a formality: at
# `forge_body_pct` = 1 it needs about FIFTY burn-turns standing at once.
const FORGE_BODY_CAP := 0.50
# BATCH BS §4 — the bot's cash-out threshold, replacing AR's "the drain exceeds
# the regen". Burn turns on the ripest stack before Detonation is worth more
# than another turn of waiting. It is a BOT constant, not a game magnitude.
const DETONATE_AT := 4

# ---------- BATCH BT §2/§3/§4 — THE MAGE NINE'S CONSTANTS, IN ONE PLACE ------
# The same rule as the block above: every magnitude a card's text STATES but
# does not scale off a node counter lives here, so a reprice is one block.
# Numbers a card holds in its own payload (cost, initiative, cooldown, damage,
# Break) stay in `Classes.draft_ability` and are not repeated here.
#
# SLOW BURN's window, and STOKE's multiplier. STOKE IS AUTHORED AS A MULTIPLIER
# RATHER THAN AN ADDITION on purpose — Backdraft already ADDS a flat +2 turns to
# every burning enemy, so an additive Stoke would have been Backdraft aimed at
# one body, and BD §4's Deadfall/Snare Trap finding is what that rule exists to
# prevent. Doubling is worth exactly as much as the stack he built, which is the
# deferred-damage spine stated as a card; an empty target is lit since IE §3b.
const SLOW_BURN_TURNS := 4
const STOKE_MULT := 2
const STOKE_MULT_PERFECT := 3
# BATCH IE §3b — THE MAGE'S FIRE WAS READ BY MORE CARDS THAN LAID IT (the designer's finding), and
# two cards that deal fire and laid nothing are given their Burn: a repair, not a new card. STOKE
# sets an enemy that is not alight Burning (a Fireball's turns, the single-target figure the kit
# already uses) and still multiplies a fire that stands; CINDERFALL sets every enemy it rakes that
# was not alight Burning (Flamewave's and Choking Smoke's area figure) and still skims what burns.
# Both lay it through the status door, so Emberkeep, Downwind and a Rupture see it as any Burn.
const STOKE_LIGHT_TURNS := 3
const CINDERFALL_LIGHT_TURNS := 2
# FUNERAL PYRE: the share of the Burn's REMAINING damage that becomes a shield,
# and how long that shield stands. 3 turns matches Magic Barrier, the other
# Mage-side ward, so the two wards read the same way on the bar.
const PYRE_SHARE := 1.50
const PYRE_SHARE_PERFECT := 2.00
const PYRE_SHIELD_TURNS := 3
# KILLING FROST's stacks; its damage is the ability's own `damage` field.
const KILLING_FROST_STACKS := 2
const KILLING_FROST_STACKS_PERFECT := 3
# HOARFROST ARMOR: the mitigation (read at the strike-target block), the stacks
# the striker takes (the post-strike block, beside Immolate's ignite), and the
# window. THE TWO HALVES POINT THE SAME WAY — the blow is softened AND the
# attacker walks away colder — which is Immolate's own shape through a frost
# door, and the reason the two cards are siblings rather than duplicates:
# Immolate's retaliation feeds the Pyromancer's engine, this one feeds the
# Cryomancer's, and no Mage can hold both spec pools.
const HOARFROST_CUT := 0.25
const HOARFROST_STACKS := 2
const HOARFROST_TURNS := 4
# ARCANE BOLT: the share of his Resonance he KEEPS. It is a HALVING rather than
# a vent to a floor, which is the whole distinction from Stabilize (the boss
# pool's spender, which drops him to 2): the curve keeps compounding from where
# it lands, so spending is a change of slope rather than a reset.
const ARCANE_BOLT_KEEP := 0.5
# ARCANE ECHO: the share of each hit that repeats, and the window.
const ARCANE_ECHO_SHARE := 0.30
const ARCANE_ECHO_TURNS := 3

# ---------- BATCH CB: TRANCHE 3, THE MAGE NINE ----------
# FIREDRAW: how many turns of Burn it pulls from EACH other enemy. It takes
# what is there or this, WHICHEVER IS LESS — an enemy holding 2 gives 2, never
# a debt — and the target's own Burn is never touched.
# BATCH DH §1 — the stun a Snare Line spring re-lays on a CHILLED enemy, against
# the spring's own 1. **It costs the same one turn (HW §3)**: the turn loop strips
# a stun whole at the first turn it costs, so its length is not what is lost, and
# the card no longer states it. Unmoved — a stun's length is a system question.
const SNARE_LINE_COLD_STUN := 2
# BATCH DH §1 — HARVEST'S ALLY TERM. The base is 12% of Attack per status
# reaped; this is what is ADDED when every status reaped was opened by someone
# else, scaled by the ally SHARE, so a full board of the party's work pays 18%
# a status and a board he opened alone still pays exactly the 12% it always
# did. The base does not move — §5's rule.
const HARVEST_ALLY_BONUS := 0.06
# BATCH DH §2 — the EXTRA turns of Burn Firedraw pulls out of an enemy another
# spec has already afflicted, on top of the 6 it takes from a clean one. The
# base does not move: a lone Pyromancer draws exactly what he always drew.
const FIREDRAW_DEEP_BONUS := 3
# BATCH DH §3 — the EXTRA Ruin a turn Suffering's drip pays while the body it
# rides is BROKEN. The base rate (2, or 3 on a perfect) does not move.
const SUFFERING_BROKEN_BONUS := 1
# BATCH DH §4 — the Bleed Savage Sweep's run opens on each enemy it reaches,
# whichever companion runs the line. It is deliberately UNDER the wolf's own 20
# a strike: this is the card bleeding, not the animal, and Canis still bleeds
# harder than the other two because its own line stacks on top of this one.
const SAVAGE_SWEEP_BLEED := 12
# BATCH DH §4 — the EXTRA Mercy Shared Grief pays per OTHER living ally
# standing below the Mercy window. The base 4 does not move: a Holy alone with
# a healthy party gains exactly what she always did.
const SHARED_GRIEF_PER_WOUNDED := 1
const FIREDRAW_TAKE := 4
const FIREDRAW_TAKE_PERFECT := 6
# PYRE WAKE: how long each scattered fire burns. ONE turn, deliberately — the
# card's whole shape is DEPTH becoming WIDTH, and a scatter that also went deep
# would be Firedraw pointed the other way rather than its opposite.
const PYRE_WAKE_TURNS := 1
# EMBERKEEP: the window, and the multiplier applied at APPLICATION. The
# multiplier is a const rather than a literal 2 because the doubling is read at
# `_apply_status` — a long way from this card — and a bare literal there would be
# unattributable.
const EMBERKEEP_TURNS := 4
const EMBERKEEP_MULT := 2
# COLD IRON: what a FROZEN target multiplies the blow by. It does NOT release
# the hold, which is the whole card and is a property of this ability never
# calling `_hold_release` rather than of any flag.
const COLD_IRON_FROZEN_MULT := 2.0
# FROSTBIND: the window and the share of a blow the partner also takes.
const FROSTBIND_TURNS := 4
const FROSTBIND_SHARE := 0.40
# RESONANT FIELD: the share of his LIVE Resonance bonus each ally deals. Half,
# and it is read at the attacker block off his current meter — the status
# carries no number at all (Null Field's rule).
const RESONANT_FIELD_TURNS := 4
const RESONANT_FIELD_SHARE := 0.50
# THRESHOLD: the depth it buys and how long he is locked out afterwards.
#
# FIFTEEN IS THE NUMBER THE DESIGNER TRUSTS LEAST IN THIS BATCH and it SHIPS
# UNTUNED, to be watched in play. It is not arbitrary — Death Ray gates at 8 and
# Terminal Velocity clears its cooldown at 15, so this reaches both at once —
# but too low and the card is never worth casting, too high and it skips the
# spine the whole spec is built on.
const THRESHOLD_STACKS := 15
const THRESHOLD_LOCK_TURNS := 3
const THRESHOLD_LOCK_TURNS_PERFECT := 2
# UNMAKING: the heal lock's window. The per-stack damage is `ab.damage` (10) and
# the two bypasses are at their own sites, because RESISTANCE AND ARMOR ARE TWO
# SEPARATE DOORS in this file rather than one — see the CB block in CLAUDE.md.
const UNMAKING_LOCK_TURNS := 3

# ---------- BATCH CE: THE CLERIC NINE (REVISED AT BATCH CG) ----------
# DIVINE PRESENCE (was MATINS): the Mercy each payout is worth, and how many of
# HER turns pass between payouts. TWO NUMBERS RATHER THAN ONE because they are
# two decisions: the size is what can overflow the cap into Alms, and the
# cadence is what keeps a 4-turn office worth 4 Mercy rather than 8.
const DIVINE_PRESENCE_MERCY := 2
const DIVINE_PRESENCE_EVERY := 2
# ALMS: the ward's size, as a PERCENTAGE OF HOLY'S MAXIMUM, and it rides the
# status power so the chip and the ward are one number.
const ALMS_WARD_PCT := 12
# VESPERS (Batch CG, replacing OBSERVANCE): the absorb, as a share of HOLY'S
# maximum health rather than the warded ally's. It is resolved at cast and
# carried on the status power, the Alms pattern — so a Holy who dies after
# laying it does not take the ward with her, and one number is read by the chip
# and by the absorb alike.
const VESPERS_PCT := 0.20
# ELEVATION: the stacks of REAL Faith it hands every ally. There is no perfect
# bonus on top any more (CN §2 took the bar off the card); the grant IS this.
#
# BATCH CG §2 — IT WAS A PEAK FLOOR AND IS A PLAIN GRANT. The old constant was
# the high-water mark it raised every ally TO; this is a count it ADDS, through
# `_gain_faith`, which is what makes an ally it carries to the cap release.
const ELEVATION_STACKS := 2
# JUBILEE: the Faith he must be HOLDING before the year can be called. The gate
# is what stops it being a heal he presses every time one stack arrives — his
# peak does not fall when the count empties, so the count is the only thing this
# card ever costs.
const JUBILEE_MIN_FAITH := 3
# MANTLE: the shield's share of HIS maximum, and how many times it passes on.
const MANTLE_PCT := 0.25
const MANTLE_HOPS := 3
# BREAKING DARKNESS (was ANATHEMA): the percentage POINTS of extra Break damage
# the mark buys, read at `unit.take_hit`'s pressure block — ONE OF THE TWO PLACES
# THE BREAK A BODY TAKES IS AMPLIFIED (Overheated, a body's own, is the other: KR).
#
# BATCH CG §3 — TWENTY-FIVE, HALF OF WHAT CE SHIPPED. CE recorded 50 as the
# number the designer trusted least in that batch and shipped it to be watched;
# this is the answer to watching it. Nothing structural moved with it.
const BREAKING_DARKNESS_BD_PCT := 25
# REQUIEM: the share of Attack each consumed stack of Ruin is worth. The BREAK
# it carries is FLAT (`ab.pressure`, 8) rather than per-stack, which is ARCANE
# BOLT's rule: Ruin has no ceiling and a per-stack Break term on an uncapped
# count is the squaring trap.
const REQUIEM_PER_STACK := 0.08
# PENANCE: the share of the damage the marked enemy DEALS that comes back to it
# as shadow.
#
# BATCH CG §3 — IT IS A MIRROR, NOT A TICK. The old constant was a share of the
# target's own Attack, snapshotted at application and paid at each of its turn
# starts; NOTHING READS AN ENEMY'S `attack` STAT ANY MORE, and the guaranteed
# floor that snapshot bought is deliberately gone with it — an enemy that does
# not attack pays nothing at all.
const PENANCE_MIRROR := 0.50


# The turn-start Mana drip, in ONE place — the drip itself reads it, and so
# does Ash Lung, whose whole condition is "the drain outruns the regen".
# Two sites asking the same question must not each carry their own 12.
#
# BATCH BQ — MANA WELL DOUBLES THE FIGURE THIS FUNCTION RETURNS, WHICH IS WHY
# IT IS DOUBLED HERE AND NOWHERE ELSE. §6 names "doubling a base it no longer
# uses" as one of the five clauses that could silently do nothing, and this is
# the shape of the answer: what gets doubled is the number the drip ACTUALLY
# spends — 12 plus Evocation's 10 plus whatever a rune adds — rather than a
# constant copied out of this function years ago. The log line and the sim
# instrument both read the same call.
# BATCH CB — THE ONE ANSWER TO "WHO IS THIS ENEMY CHAINED TO". Both readers go
# through it (the Chilled copy in `_apply_status` and the damage mirror in
# `_on_damage_taken`), so the two halves of the bond can never disagree about
# who the partner is.
#
# IT REQUIRES BOTH ENDS TO STILL HOLD THE STATUS, and that is the clause that
# makes a cleanse honest: `frostbind` is in DEBUFF_IDS, so a mender's Cleansing
# Rite can take it off ONE partner — and when it does, this returns null from
# both directions rather than leaving a half-bond pointing at a body that is no
# longer bound. Resolving by NAME through the status rather than holding a unit
# reference is the `src_name` idiom `_apply_status` already stamps: a bound enemy
# can die and be freed while the other still carries its side.
func _frostbind_partner(u: BattleUnit) -> BattleUnit:
	if u == null or u.dead:
		return null
	var st: Dictionary = u.get_status("frostbind")
	if st.is_empty():
		return null
	var mate_name: String = String(st.get("partner", ""))
	if mate_name == "":
		return null
	for foe in enemies:
		if foe.dead or foe == u or foe.unit_name != mate_name:
			continue
		# BOTH ENDS, OR NO BOND.
		if not foe.has_status("frostbind"):
			return null
		return foe
	return null


# BATCH BR §1 — ARCANE ARROWS' SPLASH, AND THE CHARGE IS SPENT HERE. ONE PLACE
# decrements the bank and one place deals the extra blow, so "one charge per
# hit" cannot become "one per cast" by an edit at either end.
#
# HALF OF WHAT THIS HIT ACTUALLY DEALT, passed in as `final` rather than
# recomputed: the splash is a share of a blow that already resolved through
# variance, the crit, the resists and the armor, so re-deriving it here would be
# a second damage formula that drifts from the first.
#
# IT PICKS AN ADDITIONAL enemy — never the one just struck — and does nothing at
# all when that enemy is the last one standing. The charge is NOT spent in that
# case: a bank that drains itself against a single target would make the ability
# worst exactly where a Hunter fights most.
#
# The victim takes it through `take_hit` with NO Break damage, so the arrow
# cannot open a meter the shot itself never touched, and a kill routes through
# `_on_enemy_death` like every other one.
# Ghostpack's share of the hunter's Attack per remembered companion, and
# Crossfire's splash share of the crit that fired it (Batch BV).
const GHOSTPACK_SHARE := 0.40
const CROSSFIRE_SHARE := 0.40


# ══ BATCH GO — THE NINE RULE ENGINES, BATTLE-SIDE ═══════════════════════════
#
# **EVERY ONE OF THE NINE HANGS OFF A DOOR THE GAME ALREADY HAS**, which is what
# lets each work for any hero of its class beside any other engine or none:
#   · Savage Assault — the death door (`unit._die` → `_on_unit_died`), read off
#     the attribution frame; paid in the one general damage multiplier.
#   · Redoubt        — `_prev` and the block, barrier, armor and resistance
#     lines of the strike loop; spent on Aegis Reversal's line.
#   · Echo           — `_resolve`'s spend line and its end; tallied at BL's damage door.
#   · Siphon         — `take_hit` / `take_tick_damage` (unit.gd) and the damage door.
#   · Covenant       — the same two unit doors and `heal_amount`, billed here.
#   · Judgment       — the damage door; the mark is laid there too.
#   · Volley         — `_resolve`'s strike loop and `_companion_hit` (each landed
#     arrow counted at `connected`); the clean volley paid at `_resolve`'s tail.
#   · Ambusher       — the action bar's `overdraw_armed`, read once at `_resolve`'s
#     door; the copies priced at the delay line.
#   · Field Kit      — `_apply_status`, beside Downwind.
# **A HOLDER WHO HAS FALLEN RUNS NO RULE**: a dead Arbiter judges nothing and a
# dead holder of Common Foe pays nothing through its mark, though the mark stays on its enemy — a rule is
# the hero's, where a card's mark (the Hunter's) is ownerless.

# Who dealt the damage the frame is describing: the unit, or — for a tick, whose
# frame carries a NAME because its applier may be gone — the hero of that name.
# Null for an enemy's tick and for anything unattributed.
func _frame_dealer() -> BattleUnit:
	if _dmg_src != null and is_instance_valid(_dmg_src):
		return _dmg_src
	if _dmg_src_name != "":
		return _hero_named(_dmg_src_name)
	return null


func _overburn_mult(u: BattleUnit, burn_turns: int) -> float:
	if u == null or not u.has_engine("overburn"):
		return 1.0
	var pct := minf(burn_turns * OVERBURN_STEP, OVERBURN_CAP)
	return 1.0 + 0.01 * pct


# BATCH AY §2 — LOYALTY HAS NO CEILING AND THE BOON IS A CURVE, NOT A STEP.
#
# `LOYALTY_UNCAPPED` is the sentinel `_loyalty_cap` returns by DEFAULT. It is
# not a large number: a large number is a cap a later batch can reach by
# accident, and the whole point of §2 is that partnership never plateaus.
const LOYALTY_UNCAPPED := -1
# The Pack Bond boon's own step, before any node touches it. At 5 Loyalty the
# curve reads x2 — EXACTLY today's doubling, so nothing a player learned
# became wrong — and it keeps climbing past it.
const BOND_STEP := 0.20
# BATCH EU §1 — WHERE THE METER CHANGES KIND. `FOCUS_CONVERT`'s exact
# counterpart, and the constant `docs/reports/ER.md` §1a said a conversion
# would need. THE FIRST `BOND_CONVERT` STACKS BUY THE COMPANION'S STRIKE STEP
# (the hunter's damage); EVERY STACK PAST IT FEEDS THE PACK BOND BOON INSTEAD
# (the beast's presence — Ursus's mitigation, Canis's wounded bonus, Aguila's
# party crit). The meter is not capped, not flattened and not slowed: a
# converted stack is still paid in full, into the other half.
#
# WHY 8 AND NOT THE NOMINAL 5. The 5 in `CY_METERS` is where the boon reads x2
# and is an INSTRUMENT'S reference point, not a live constant — ER §1a. Against
# it Loyalty arrives at 10.08 +/-0.12 with the rows a single rung-1 clear opens
# and 6.64 +/-0.09 untalented (ER §6), so a split at 5 converts most of a
# typical meter and a split at 8 bites the tail that over-arrives and leaves
# the ordinary case alone. IT IS ALSO THE ONE NUMBER THAT CANNOT MAKE A NODE
# UNREACHABLE: Kindred seats at 8, so any point BELOW it would put a row-8
# node on the far side of a phase change the player never chose.
#
# THE ACCRUAL IS NOT TOUCHED AND THAT IS THE WHOLE SAFETY OF THE SHAPE.
# Nothing here reaches `_gain_loyalty` or `_loyalty_cap`, so Kindred still
# fires at 8, Lone Bond still seats at 6, None Left Behind still seats at 5,
# Wild Rotation's cap of 3 is still the only ceiling in the system, and the
# four RAW-STACK readers — Unleash, Primal Surge, Last Howl, Bring It Down —
# pay exactly what they paid before this batch. By construction, not by care.
#
# AND THE RULE THIS OBEYS IS `CLAUDE.md`'s: MOVE THE SPLIT POINT, NEVER THE
# RATE. `BOND_STEP`, the strike step's 0.05 and every node and rune that raises
# either are untouched. A later rune moves THIS number through `_bond_convert`,
# which is the one place the split is decided — Deep Focus's shape exactly.
const BOND_CONVERT := 8
# ---------- BATCH CH: the Hunter nine's five numbers, together ----------
#
# THREE OF THESE ARE FLAGGED AS UNTRUSTED AND SHIPPED TO BE WATCHED IN PLAY
# rather than pre-tuned (Threshold's 15 and Breaking Darkness's 50 are the
# precedent). They are gathered here so a reprice is one block, not a hunt.
#
# SUCCESSION_SHARE — half, and the card's name says so. A share rather than a
# flat number because the meter it reads has no ceiling.
const SUCCESSION_SHARE := 50
# UNLEASH_BREAK — FLAT, and it must stay flat. The stack count it spends is
# uncapped, so a per-stack Break term is the squaring trap Arcane Bolt, Requiem
# and Pyre Wake each refused from their own side. 12 sits level with Trophy
# Shot's and below Twin Hunt's, which is where a spender belongs.
const UNLEASH_BREAK := 12
# FAULT_LINE_BD — **FLAGGED, THE NUMBER THIS BATCH TRUSTS LEAST.** It is the
# only Break the Hunter class has anywhere, so too low and the lever does not
# exist; too high and one draft card outdoes a Warden's whole Threat lane (AL
# measured that at 320 BD a battle). 20 a landed attack is roughly Powershot's
# and rides only while he is above the conversion point.
const FAULT_LINE_BD := 20
# STALKING_PULL — the chance an enemy's chosen mark is re-pointed at him. It
# sits BELOW Ghillie Suit's 65 deliberately: the Survivalist is a 100-stability
# Pressure spec, not a Warden, and a certainty would make him a tank.
const STALKING_PULL := 40
# THE CYCLE, AND EVERY ONE OF THESE IS IN `DEBUFF_IDS` — checked, not assumed.
# Trapper's breadth term counts that curated list ONLY, so an affliction outside
# it would apply, log and read as working while paying his multiplier nothing.
# Poison is FIRST because it is the one the Survivalist's own lane deepens, and
# it is applied through `_apply_poison` so it is HIS poison (his Attack, his
# Potent Toxins, his carriers) rather than a bare status wearing the name.
const STALKING_HORSE_STATUSES := ["poison", "cripple", "slow", "exposed",
	"dazed", "blind"]
# The one clamp §2 forces, and it is a GUARD not a magnitude. Ursus's Savage
# Presence is `1.0 - 0.10 * boon` on the damage TAKEN, so an uncapped boon
# would cross zero and start HEALING the hunter off enemy attacks (at the
# Absolute Devotion + Ancient Pact step that is Loyalty 13). The mitigation is
# bounded here rather than the curve being bounded, because the curve is the
# identity and a negative damage multiplier is an absurdity.
const BOND_MITIGATION_MAX := 0.75
# BATCH EV §1 — SAVAGE PRESENCE'S TWO COEFFICIENTS, NAMED, AND THE NAMES ARE
# LOAD-BEARING RATHER THAN TIDINESS. `_bond_saturation` DERIVES the point at
# which the bear's boon stops buying anything from exactly these three numbers
# (`BOND_MITIGATION_MAX / SAVAGE_MITIGATION_STEP` against
# `1.0 / SAVAGE_TAUNT_STEP`), so a designer who moves a clamp moves the
# fallback with it. Left inline at the two read sites, the saturation point
# would have been a fourth copy of a magnitude nobody compares — which is the
# drift `_bot_boon_worth` already cost this project once (EU §2).
#
# THE TAUNT'S OWN CEILING IS NOT A CONSTANT AND DELIBERATELY IS NOT ONE: it is
# `minf(..., 1.0)` on a PROBABILITY, so the 1.0 is arithmetic rather than a
# choice a designer could revisit. `BOND_MITIGATION_MAX`'s 0.75 is the
# opposite — the guard forces SOME value below 1.0 and nothing forces 0.75.
# `docs/reports/EV.md` §2 prices that distinction; this batch moves neither.
const SAVAGE_MITIGATION_STEP := 0.10
const SAVAGE_TAUNT_STEP := 0.15


# BATCH EU §1 — THE ONE PLACE THE SPLIT IS DECIDED, and it is `focus_convert()`
# word for word. Every payout site below reads the point through this function
# and never through the constant, so a later rune that moves the point cannot
# leave one of them behind — the AT Resonance discipline, which `unit.gd`'s
# Focus block states as its own reason for existing.
#
# `hunter` IS DELIBERATELY UNREAD AND THE SIGNATURE IS THE POINT OF THE
# FUNCTION. `focus_convert()` is `maxi(FOCUS_CONVERT - deep_focus -
# rune_deep_focus, 1)` — the point is PER HUNTER because a node and a rune move
# it. Nothing moves Loyalty's yet (EU authors no rune and no node, ER §2), so
# this returns the constant today; the parameter is here so that authoring one
# is a change to THIS LINE and not to five call sites and their suites.
func _bond_convert(hunter: BattleUnit) -> int:
	# BATCH EZ §4 — THE LONG LEASH MOVES THE POINT 8 -> 11, AND THIS SIGNATURE
	# IS THE SLOT EU BUILT FOR IT. `_bond_convert` takes the hunter for exactly
	# this reason — "built that way so a rune moves one line" — and this is the
	# line. `BOND_STEP`, the strike step, Wild Communion, Absolute Devotion and
	# Ancient Pact are all untouched: **move the point, never the rate.**
	#
	# **UP, NOT DOWN, AND THAT IS THE DESIGNER'S DIRECTION.** ER §2c resolved
	# that the converted half is worth MORE than the strike step at depth, so a
	# point moved DOWN is the buff and this one is moved UP — the Long Leash
	# buys a Beastmaster three more stacks of the companion's own strike step
	# before his patience starts feeding the boon instead.
	# **ONE LINE READS THE CONSTANT, AND `check_eu` §0 ASSERTS IT.** A two-armed
	# body naming `BOND_CONVERT` twice takes that gate red — and the gate is
	# right: the point is decided in one place, and one place means one line.
	return BOND_CONVERT + (0 if hunter == null else hunter.rune_long_leash)


# BATCH EV §1 — THE BOON'S OWN CURVE, AT A COUNT GIVEN RATHER THAN DERIVED.
# `_bond_mult`, `_bot_boon_worth` and `_bond_fallback` all need `1 + step x n`
# and the third of them CANNOT get it by asking `_bond_mult`, because
# `_bond_mult` asks `_bond_converted` which asks the fallback. Taking `n` as an
# argument is what breaks that cycle, and it collapses what would otherwise
# have been a THIRD copy of this arithmetic into the one EU already warned
# about: "nothing compares the two functions".
func _bond_curve(hunter: BattleUnit, n: int) -> float:
	return 1.0 + _bond_step(hunter) * n


# BATCH EV §1 — HOW MUCH OF THE BOON THIS HUNTER ACTUALLY RECEIVES FOR A KIND,
# lifted out of `_bond_mult` unchanged: 1.0 for a beast that stands (or whose
# Vengeance carries it), Menagerie's share for one it only remembers, and 0.0
# for a kind it has no claim on at all. **THE FALLBACK NEEDS THIS AND NOT JUST
# THE CURVE**: a Menagerie half-boon is half as close to its clamp as a live
# one, so a saturation test on the curve alone would hand back stacks a
# remembered bond was still spending.
func _bond_reach(hunter: BattleUnit, kind: String) -> float:
	if hunter == null or hunter.dead or not hunter.has_engine("pack"):
		return 0.0
	# The Pack: each active beast grants its own boon — this check simply
	# matches any of them.
	if _beasts(hunter).any(func(b): return b.companion_kind == kind):
		return 1.0
	if hunter.vengeance_kind == kind and hunter.has_status("vengeance"):
		return 1.0
	if hunter.menagerie > 0 and hunter.kinds_summoned.has(kind):
		return 0.01 * hunter.menagerie
	return 0.0


# BATCH EV §1 — WHERE A KIND'S BOON STOPS BUYING ANYTHING, DERIVED FROM THE
# CLAMPS THEMSELVES. A boon at or above this value pays every consumer of that
# kind exactly what the next stack down would have paid, because every one of
# them is already at its ceiling.
#
# ONLY URSUS HAS ONE AND THAT IS A MEASUREMENT, NOT AN OVERSIGHT. The bear's
# boon is spent in exactly two places and BOTH are clamped — Savage Presence's
# taunt pull (`minf(step x boon, 1.0)`) and its mitigation
# (`minf(step x boon, BOND_MITIGATION_MAX)`). Canis's wounded-prey bonus and
# Aguila's party crit are spent UNCLAMPED, so no stack of theirs can ever pay
# nothing and `INF` is the honest answer rather than a placeholder. EU §3
# measured the consequence: at rows=9 the bear's two terms gained +0.00% from
# the conversion while the wolf's gained +62.6% and the eagle's +49.0%.
#
# THE LATER-BINDING CLAMP GOVERNS, and it is the mitigation. The taunt
# saturates at a boon of 1/0.15 = 6.67 and the mitigation at 0.75/0.10 = 7.50,
# so between the two there is a band where a converted stack is worthless to
# the pull and still worth something to the cover. **A stack is only handed
# back when it is worthless to BOTH**, which is why this is a `maxf` and not a
# `minf` — the cheaper reading would have paid the strike step with a stack the
# mitigation was still spending.
func _bond_saturation(kind: String) -> float:
	if kind == "ursus":
		return maxf(1.0 / SAVAGE_TAUNT_STEP,
			BOND_MITIGATION_MAX / SAVAGE_MITIGATION_STEP)
	return INF


# ── BATCH EV §1 — THE FALLBACK: A CONVERTED STACK NEVER PAYS NOTHING ────────
#
# **A stack above the split point pays the boon. If the boon it would feed is
# already at its clamp, that stack pays the STRIKE STEP instead** — exactly
# what it would have paid below the split. This returns HOW MANY of the
# converted stacks fall back, and it is the only place that decision is made.
#
# WHY IT LIVES HERE AND NOT AT THE FIVE READ SITES. `_bond_convert` is the one
# place the split is decided so that a later rune moving the point moves ONE
# line (EU §1, `focus_convert()`'s discipline). A fallback scattered through
# the payout sites would undo exactly that, and worse: `_bond_paid` and
# `_bond_converted` would each be deciding separately, and the failure that
# invites is a stack paying the boon AND the strike step. **BOTH HALVES CALL
# THIS ONE FUNCTION**, so they stay disjoint and still sum to the whole meter
# by construction rather than by care — which is the property that makes this a
# conversion rather than a windfall.
#
# IT IS PER STACK AND NOT PER HERO, AND EU PROVED WHY. The clamp saturates
# partway up a meter, so within a single battle the early stacks past the point
# convert and the later ones fall back. EU §4's histogram of live mitigation
# samples at rows=9 is `{6: 13, 10: 3, 14: 1}` and the window in which a
# converted stack is worth anything at all is ONE STACK WIDE (Loyalty 9, where
# 0.73 clamps to 0.75). A hero-level test would be right occasionally and wrong
# most of the time, which is the worst kind of wrong.
#
# AND IT IS SCOPED TO A SATURATED CLAMP, NOT TO "PAYS NOTHING". A kind the
# hunter cannot reach at all (`_bond_reach` 0.0 — no beast, no Vengeance, no
# Menagerie) also pays nothing, and Call of the Wild's bodiless blow can read
# the meter in exactly that state. **THOSE STACKS DO NOT FALL BACK.** That is
# a different question from a clamp — it is a boon that is absent rather than
# full — and `docs/reports/EV.md` §2 reports it for the designer rather than
# ruling on it here.
func _bond_fallback(hunter: BattleUnit, kind: String, l: int) -> int:
	var converted: int = maxi(l - _bond_convert(hunter), 0)
	if converted <= 0:
		return 0
	var sat := _bond_saturation(kind)
	if is_inf(sat):
		return 0
	var reach := _bond_reach(hunter, kind)
	if reach <= 0.0:
		return 0
	var step := _bond_step(hunter)
	if step <= 0.0:
		return 0
	var total: int = l + converted
	# The smallest total count at which the DELIVERED boon is still saturated.
	# The closed form can land a stack either side of the boundary in floating
	# point, so it is a starting guess that is then CONFIRMED against the curve
	# — both walks are bounded by `total`, and a one-stack error here is the
	# whole defect this function exists to avoid.
	# THE NAME IS NOT A STYLE CHOICE. `test_batch_bg` §2 pins the local that
	# Batch BH deleted out of the Conviction release branch ABSENT from this
	# file, and the obvious name for the count below is that same word. Its own
	# pin is slice-scoped to `_gain_faith` so it would not have gone red, but
	# `check_ed`'s file-level scan of the same needle does, and it is right to.
	# A local variable is free to move; a suite's record of a deletion is not.
	#
	# AND THE FIRST DRAFT OF THIS COMMENT TRIPPED IT AGAIN by NAMING the word
	# while explaining the rename — prose recording a removal reads exactly
	# like the removal not happening, which is why the word is not written
	# anywhere above.
	var sat_floor := clampi(int(ceil((sat / reach - 1.0) / step)), 0, total)
	while sat_floor > 0 and reach * _bond_curve(hunter, sat_floor - 1) >= sat:
		sat_floor -= 1
	while sat_floor < total and reach * _bond_curve(hunter, sat_floor) < sat:
		sat_floor += 1
	if reach * _bond_curve(hunter, sat_floor) < sat:
		return 0
	return clampi(total - sat_floor, 0, converted)


# The two halves of the meter, named, and every payout site reads one of them.
# `_bond_paid` is `focus_crit_chance`'s `mini`; `_bond_converted` is
# `focus_crit_mult`'s `maxi(..., 0)`. THEY ARE DISJOINT AND THEY SUM TO THE
# WHOLE METER: a stack is paid once, into one half or the other, which is what
# makes this a conversion rather than a flattening.
#
# BATCH EV §1 — AND THE FALLBACK MOVES A STACK BETWEEN THEM WITHOUT BREAKING
# THAT. The SAME count is added to one half and subtracted from the other, from
# the SAME call, so `_bond_paid + _bond_converted == l` still holds identically
# — a stack that falls back stops feeding the boon in the same breath as it
# starts feeding the strike. `check_ev` §0 asserts the sum over the whole
# reachable meter rather than trusting the arithmetic here.
#
# THE KIND IS A PARAMETER NOW AND IT HAS TO BE: saturation is a property of
# WHICH BOON the stack would feed, and the bear's is clamped where the wolf's
# and the eagle's are not. All six call sites already had a kind in hand.
#
# A RAW-STACK READER CALLS NEITHER, AND THAT IS HOW THE TWO CLASSES ARE TOLD
# APART. Unleash, Primal Surge, Last Howl, Bring It Down, Kindred's gate,
# Aguila's armor pierce, Canis's Bleed, Ursus's health gift, Succession,
# Devoted Fury and every threshold read the meter itself and are untouched by
# this batch and by EV (ER §1d's table, side by side).
func _bond_paid(hunter: BattleUnit, kind: String, l: int) -> int:
	return mini(l, _bond_convert(hunter)) + _bond_fallback(hunter, kind, l)


func _bond_converted(hunter: BattleUnit, kind: String, l: int) -> int:
	return maxi(l - _bond_convert(hunter), 0) - _bond_fallback(hunter, kind, l)


# The boon's step per Loyalty stack for this hunter, all talents applied.
# Absolute Devotion holds the INCREASE on the base 20%; Ancient Pact doubles
# whatever that came to. Both taken, the step is +70% a stack.
func _bond_step(hunter: BattleUnit) -> float:
	var step := BOND_STEP + 0.01 * (hunter.absolute_step + hunter.rune_absolute_step)
	if hunter.ancient_pact > 0:
		step *= 2.0
	return step


# Pack Bond strength for a hunter and a beast kind, all talents applied.
# 0 = no boon. An ACTIVE beast pays the full curve `1 + step x Loyalty`; an
# absent one Menagerie remembers pays that share of it; Vengeance carries a
# dead beast's bond at FULL strength for the rest of the battle (on whatever
# Loyalty survived the death, which is why Steadfast Bond makes it larger).
#
# BATCH EU §1 — THIS IS THE HALF THAT RECEIVES. Below `_bond_convert` the curve
# is byte-for-byte what it always was; above it each converted stack pays the
# boon a SECOND time, which is what the stack stopped paying the strike step.
# The boon's RATE is untouched — `_bond_step` is not read differently — and it
# is the COUNT that moves, which is `CLAUDE.md`'s "move the point, never the
# rate" from the receiving side.
#
# AND THE SENTENCE `CLAUDE.md` SAYS THE BUILDER OWES: THE TWO CLAMPS BIND
# HARDER, THEY DO NOT DIE. `BOND_MITIGATION_MAX` 0.75 and Savage Presence's
# taunt clamp of 1.0 both read this function, so feeding it moves both TOWARD
# their limits rather than out of reach — which is the opposite of what capping
# this half at nominal would have done, and it is the branch ER §1f named as
# "the clamps do more work rather than less".
func _bond_mult(hunter: BattleUnit, kind: String) -> float:
	var reach := _bond_reach(hunter, kind)
	if reach <= 0.0:
		return 0.0
	var l: int = int(hunter.loyalty.get(kind, 0))
	return _bond_curve(hunter, l + _bond_converted(hunter, kind, l)) * reach


# The hunter's Loyalty ceiling. IT RETURNS "NO CAP" BY DEFAULT and a number
# only where a node deliberately imposes one — today that is Wild Rotation
# alone, whose cap IS its cost (`wild_rotation` holds the number).
func _loyalty_cap(hunter: BattleUnit) -> int:
	if hunter.wild_rotation > 0:
		return hunter.wild_rotation
	return LOYALTY_UNCAPPED


# The party's crit bonus from Aguila's bond (best tier among pack heroes:
# live eagle, Vengeance's ghost of it, or Menagerie's half-memory).
func _party_crit_bonus() -> float:
	var best := 0.0
	for h in heroes:
		if not h.dead and not h.is_companion and h.has_engine("pack"):
			best = maxf(best, 0.10 * _bond_mult(h, "aguila"))
	return best


# THE TWO READ SITES OF THE COMPOUNDING CURVE. Both delegate to BattleUnit so
# the nameplate, the ability tooltip and the damage path can never disagree —
# there is exactly one implementation of N(N+1)/2 in the codebase.
func _resonance_dmg_mult(u: BattleUnit) -> float:
	return 1.0 + u.resonance_dmg_bonus()


# Mercy (Holy passive): +5% healing done per stack currently held. UNTOUCHED
# BY BATCH AV BY DESIGNER DECISION — Heavenly Aura writes the INCREASE on that
# 5 (7 makes it 12), Triage adds a flat percentage, and Sanctum a flat 60%.
# Costs are paid before the cast resolves, so a spender heals with what
# remains. ADDITIVE THROUGHOUT: every term below is percentage POINTS.
func _healing_done_mult(caster: BattleUnit) -> float:
	var m := 1.0
	if caster.second_resource_name == "Mercy":
		m += 0.01 * (5 + caster.heavenly_step) * caster.second_resource
	m += 0.01 * (caster.triage_heal + caster.rune_triage_heal)
	if caster.sanctum > 0:
		m += 0.60
	# BATCH HF — VOW OF SILENCE'S HALF THAT PAYS: his heals, 50% stronger. It is
	# summed with the other healer terms rather than multiplied over them, which
	# is how this function has always composed. Consecration's drip reads the
	# recipient's own maximum and never came through here, so it asks the vow
	# itself (`_consecration_tick`).
	m += caster.rune_vow_of_silence
	return m


# BATCH EW §0 — THE ONE PLACE THE SURPLUS IS PRICED, AND IT IS A HELPER BECAUSE
# THE ROLL IS NOT IN ONE PLACE. The brief asked for the conversion to sit
# between assembly and the roll, at exactly one site. **THE ROLL HAPPENS AT
# FOUR** — the strike loop, this heal crit, `_ghost_hit` and `_companion_hit` —
# and only the strike loop assembles a total from more than three terms. So the
# RULE lives here, once, and the four sites spend it; a fifth roll added later
# that forgets this call is a bug this comment exists to name in advance.
#
# It is deliberately total-agnostic: it takes the assembled chance and knows
# nothing about which source pushed it over, because the ceiling belongs to no
# single source. Below a certainty it returns exactly 0.0, so the three sites
# that cannot reach 1.0 today pay nothing and change nothing — measured, EW §0.
#
# THIS IS NOT FOCUS'S CONVERSION AND MUST NOT BE FOLDED INTO IT. Focus converts
# at a DEPTH IN ONE METER (`unit.focus_convert`); this converts a TOTAL. A
# Sharpshooter below his Focus split point is still feeding this one, and both
# fire on the same roll — his sub-split Focus is inside `crit_chance` and was
# never paid as multiplier, so nothing is counted twice.
func _crit_excess_mult(chance: float) -> float:
	return maxf(chance - 1.0, 0.0) * CRIT_EXCESS_STEP


# Triage: instant heals can CRIT (x1.5) off the Cleric's crit chance. A
# non-zero Triage term is what unlocks the crit — one counter, one gate, so a
# rune paying the healing half can never hand out crits the node did not.
# BATCH EW: the chance is named so the roll and the surplus read ONE value.
# The `and` short-circuited before and the `if` nests now, so `randf()` is still
# reached only when the Triage term is non-zero — the stream is unchanged.
func _heal_crit_mult(caster: BattleUnit) -> float:
	if caster.triage_heal + caster.rune_triage_heal > 0:
		var hc_chance := CRIT_CHANCE + caster.crit_bonus
		if randf() < hc_chance:
			return 1.5 + _crit_excess_mult(hc_chance)
	return 1.0


# Holy Capacitor: bank a share of the overheal the last heal spilled; the
# next Greater Heal releases the whole battery. RUNE-ONLY SINCE BATCH AV — the node
# became Martyrdom, and the Rune of the Triage Ward is the last writer. The
# read site is KEPT and gated (the AR vault pattern), never silently deleted,
# and it is FLAGGED FOR RE-AUTHORING.
func _bank_overheal(caster: BattleUnit, target: BattleUnit) -> void:
	# BATCH BM §2 — FONT OF LIGHT (Holy, Radiance row 8) rides the same three
	# call sites, because they are exactly the sites that know BOTH who healed
	# and how much spilled. It CONVERTS: the lane's waste becomes the resource
	# that pays for the next cast, which the meter could never buy.
	if caster.font_of_light > 0 and target.last_overheal > 0 \
			and caster.resource_name == "Mana":
		var drawn := mini(int(target.last_overheal * caster.font_of_light / 2),
			caster.max_resource - caster.resource)
		if drawn > 0:
			caster.resource += drawn
			caster.refresh_bars()
			caster.float_text("+%d Mana" % drawn, Color(0.5, 0.7, 1.0))
			_log("   → Talent: Font of Light draws %d Mana back out of the spill" % \
				drawn, "#b0a8e0")
	if caster.capacitor_ranks <= 0 or target.last_overheal <= 0:
		return
	var banked := int(round(target.last_overheal * 0.05 * caster.capacitor_ranks))
	if banked <= 0:
		return
	caster.stored_overheal += banked
	var cap_desc := "Holy Capacitor: %d overhealing stored,\nreleased by the next Greater Heal." % caster.stored_overheal
	caster.set_display_chip("capacitor", "Holy Capacitor", "%d" % caster.stored_overheal,
		Color(0.95, 0.9, 0.6), cap_desc)
	_log("   → Talent: Holy Capacitor banks %d overhealing (%d stored)" % [
		banked, caster.stored_overheal], "#b0a8e0")


# THE ONE PLACE THE SANCTIFIED ROLL HAPPENS. Three things spend Mercy — an
# ability's faith_cost, the Empower surcharge and an Intercession trigger —
# and before Batch AV the roll was written out twice with the third missing.
# Returns true when the stack is preserved.
func _sanctified_refund(cleric: BattleUnit) -> bool:
	if cleric.sanctified_pct <= 0 or randf() >= 0.01 * cleric.sanctified_pct:
		return false
	cleric.float_text("Mercy preserved", Color(0.95, 0.8, 0.3))
	return true


# Conviction (Devout passive): the living Devout, or null. Faith stacks
# only work while their shrine stands.
func _living_devout() -> BattleUnit:
	for h in heroes:
		if not h.dead and h.has_engine("conviction"):
			return h
	return null


# BATCH CI — DISCIPLINE'S LIVE BONUS, IN PERCENTAGE POINTS, AND THE ONE
# PLACE THE CAP IS DECIDED. Read at the passive's two stance sites and by
# the chip, so the number a player is shown is the number the arithmetic
# uses — the fault BP's Eye of the Storm shipped with (three copies of one
# figure, and the chip silently winning) and repaired with a local.
#
# THE STEP LIVES ON THE STATUS POWER because the perfect moves it (3 -> 4)
# and a constant here could not see that. The CAP does not move: a perfect
# Discipline reaches the ceiling sooner, it does not raise it.
func _discipline_bonus(u: BattleUnit) -> int:
	if not u.has_status("discipline"):
		return 0
	var step: int = u.status_power("discipline")
	if step <= 0:
		step = DISCIPLINE_STEP
	return mini(u.discipline_turns * step, DISCIPLINE_CAP)


# BATCH GM §3 — WHO A SPLIT SHIELD CAN BE SET IN FRONT OF: another living hero.
# The player's picker and the bot both read this, so the two cannot offer
# different bodies. A companion is not in `heroes`, and the Block roll skips a
# companion outright, so a slice laid on one would pay nothing.
func _split_shield_allies(u: BattleUnit) -> Array:
	return heroes.filter(func(h): return not h.dead and h != u)


# ══ BATCH IS §3a — A SPLIT DISTRIBUTES WHAT IT IS GIVEN AND NEVER MULTIPLIES IT (the designer's) ══
#
# **THE SHARES SUM TO WHAT IS SPLIT, FOR EVERY AMOUNT AND EVERY COUNT OF BOUND BODIES.** Integer-divide, then
# hand the remainder out one at a time: to `first` (the body the thing fell on — the hero struck, the one who
# recoils, the one who bleeds out) and then down `bodies` in their order. Deterministic, so a gate can read it
# again, and no die is spent. **The three readings, and why this is the one that survives**: a share rounded
# and floored at 1 billed four bound heroes 4 for a 1-damage blow — wrong by *split evenly*, and against the
# party; no floor and no distribution makes a blow under the bind count cost nobody anything — a gift, and for
# small blows the gift is the warband's; distributing is exact and cannot be gamed either way. One Soul's split and Chain
# Ignition's already had this shape. **Every split in the game is this function** (`check_is` §3a): the Unity
# strike, its recoil and its bleedout, and Blowback's, which nothing writes today. Returns `[body, share]`
# pairs in hand-out order; a share may be 0, and a caller bills nobody a 0.
func _split_shares(total: int, bodies: Array, first: BattleUnit) -> Array:
	var order: Array = []
	if first != null and bodies.has(first):
		order.append(first)
	for b in bodies:
		if b != first:
			order.append(b)
	var out: Array = []
	if order.is_empty():
		return out
	var whole := maxi(total, 0)
	var each: int = whole / order.size()
	var rem: int = whole % order.size()
	for i in order.size():
		out.append([order[i], each + (1 if i < rem else 0)])
	return out


func _shares_text(shares: Array) -> String:
	var parts := PackedStringArray()
	for sh in shares:
		parts.append("%s %d" % [String((sh[0] as BattleUnit).unit_name), int(sh[1])])
	return ", ".join(parts)


# The unit's guaranteed 0-cost attack (every enemy kit carries one).
func _cheapest_attack(u: BattleUnit) -> Ability:
	for a in u.abilities:
		if a.damage > 0 and a.cost == 0:
			return a
	return null


# Wrath of the Old Gods (Occultist passive): the living Occultist, or null.
func _living_occultist() -> BattleUnit:
	for h in heroes:
		if not h.dead and h.has_engine("old_gods"):
			return h
	# BATCH LV — AND WITH NO OLD GODS HOLDER STANDING, THE CLERIC WHOSE BRAND LAID IT ANSWERS FOR RUIN. Every rule of Ruin's —
	# the stack landing, the damage it adds, the draught, the blast at ten — asks this function, so a Brand of Judgment from
	# any other Cleric would have laid nothing. Set by the card alone (`_special_judgment_brand`), so a fight that casts none
	# reads as it always did.
	for h in heroes:
		if not h.dead and h.ruin_keeper:
			return h
	return null


# BATCH AX §1 — RUIN HAS NO MAXIMUM AND NEVER CLEARS, and it detonates on
# EVERY TENTH STACK rather than at the fifth. The threshold is what Avatar of
# Ruin moves (to 5), so it lives in one function both the arming site and the
# chip text read.
const RUIN_THRESHOLD := 10


# BATCH FO §1 — THE FLOOR UNDER THE RUIN THRESHOLD, AND THE NUMBER IS A RULING
# RATHER THAN AN ARITHMETIC CONSEQUENCE. RE-DERIVED AT BATCH FY §2 (ruled by the
# designer: "re-derive against the live tree").
#
# **EIGHT IS THE DEEPEST THE LIVE GAME CAN REACH**: nothing installs a shallower
# step than `RUIN_THRESHOLD` any more, and Deepening Hex subtracts 2, so
# `maxi(10 - 2, 8)` is 8 and this floor changes nothing today. The relation is
# `RUIN_FLOOR == RUIN_THRESHOLD - (the rune's subtraction)`, and `check_fo` §1c
# pins the three numbers together. FO priced the floor the same way against the
# capstone that installed 5 (`5 - 2 = 3`); FX deleted that capstone with the
# twelve trees, and `avatar_ruin`'s read site below stands with no writer.
# **IT IS NOT CHOSEN TO CHANGE NOTHING** — it is chosen because a subtraction is
# open at the bottom where the `mini` it replaced was not, and the next thing
# that lowers this number composes with the rune rather than competing with it.
#
# **AND AT EIGHT THE FLOOR SITS ON THE RUNE'S OWN RESULT**, so the next thing
# that lowers the base threshold meets it at once: a base of 9 leaves the rune
# one stack, a base of 8 leaves it none, and below 8 `maxi` RAISES the step —
# the rune would make that holder's detonation SHALLOWER, the fault EZ's `mini`
# existed to stop. Nothing lowers the base today, and `check_fo` §1c goes red the
# day anything writes `avatar_ruin` again, which is when this number is owed a
# ruling rather than an arithmetic slide.
#
# **WHY NOT 1, WHICH IS ALL THE ARITHMETIC NEEDS.** `_gain_ruin` arms on
# `st % step == 0` and `_stamp_ruin_chip` prints `int(stacks / step)`, so ZERO is
# a division-by-zero and any floor at all answers that. **1 answers it and rules
# on something nobody asked to rule on**: at a threshold of 1 every single stack
# detonates, which is not a deeper hex — it is a different mechanic wearing the
# same name, and the detonation stops being a payoff the mark is *earned* toward.
# 2 is the same objection one step along.
#
# **A FLOOR KEEPS THE SHAPE AX BUILT AND BF PRICED.** The detonation is periodic
# and the period is what the Occultist's whole Ruin lane accumulates against;
# the chip says *"Ruin detonates at N stacks"* and N has to be a cadence for
# that sentence to mean anything. **A floor is not a balance number here — it is
# the boundary at which the mechanic stops being itself**, and moving it is a
# design decision that has to be taken on purpose.
#
# **AND THE HAZARD THE FLOOR CREATES IS NAMED RATHER THAN LEFT TO BE FOUND:**
# the day anything else lowers the threshold to the floor, Deepening Hex is
# worth EXACTLY ZERO again — the same shape FN flagged on the `mini`, arriving
# through the floor instead. `check_fo` §1 asserts the floor bites AND asserts
# that at today's numbers the rune is still worth its full 2, so a future
# threshold change cannot quietly re-open the hole FO closed.
const RUIN_FLOOR := 8

# §1's runaway guard. The per-stack lifesteal reads uncapped stacks, so without
# this the party would out-heal its own damage on a long boss. Soul Leech,
# Gluttony and Soul Glut all sit UNDER it.
const RUIN_LEECH_CAP := 0.40


# BATCH DP — WHISPERS'S NEW HOME, AND IT IS `_ruin_threshold()`'s SHAPE ON
# PURPOSE. `OLD_GODS_MARK` is quoted at five sites and every one of them is
# "the passive marking a debuff the Occultist applied" — the constant's own
# comment says so. A talent moving that number therefore has to move it at all
# five or at none, so it moves in ONE function the five call instead, exactly
# as Avatar of Ruin moves the threshold.
#
# NODE MAGNITUDES ARE UNAFFECTED AND THAT IS THE WHOLE REASON THIS IS NOT A
# CHANGE INSIDE `_gain_ruin`: Delirium, Unraveling and Spread of Madness pass
# their OWN counts to that function, and deepening it there would have
# silently inflated all three off one node.
func _old_gods_mark() -> int:
	var occ := _living_occultist()
	if occ == null:
		return OLD_GODS_MARK
	# BATCH EZ §1 — THE WIDE RITE ADDS ONE, AND IT IS `whispers_step`'s EXACT
	# SHAPE beside it: the rune moves the number in the ONE function all five
	# quoting sites call, so it cannot land at four of them and not the fifth.
	# **THE PASSIVE ALREADY MARKS TWO**, so the rune reads +1 rather than
	# turning something on — see `docs/reports/EZ.md` §1c, where the premise it
	# was written against is checked.
	return OLD_GODS_MARK + occ.whispers_step + occ.rune_wide_rite


func _ruin_threshold() -> int:
	var occ := _living_occultist()
	# `avatar_ruin` is the GATE AND THE MAGNITUDE in one field (AW's `judgement`
	# precedent): it holds the threshold the capstone installed. **NOTHING WRITES
	# IT SINCE BATCH FX** — the capstone went with the twelve trees — so this read
	# stands dormant and every live Occultist reads `RUIN_THRESHOLD`.
	var step := RUIN_THRESHOLD
	if occ != null and occ.avatar_ruin > 0:
		step = occ.avatar_ruin
	# BATCH FO §1 — DEEPENING HEX SUBTRACTS 2; IT NO LONGER INSTALLS 8.
	#
	# **THE `mini` IT REPLACES WAS CORRECT AND WAS WRITTEN FOR A REAL REASON.**
	# EZ chose it so a rune sold as *deepening* the hex could never make a
	# capstone holder's detonation SHALLOWER: Avatar of Ruin installed 5, and an
	# ASSIGNMENT of 8 would have pushed him back from every 5th stack to every
	# 8th, which is the class of fault that reads exactly like the rune working.
	# **THAT PROPERTY HOLDS ON EVERY STEP AT OR ABOVE THE FLOOR** — there a
	# subtraction can only lower the number — and `check_ez` §5 and `check_fo`
	# §1e still assert it rather than being deleted for having had their subject
	# changed. Below the floor `maxi` raises the step to it, which is the floor
	# biting (see the constant).
	#
	# **WHAT THE `mini` COST WAS THE CAPSTONE HOLDER, AND FN MEASURED IT AT
	# ZERO.** `mini(5, 8)` is 5, so an Occultist holding Avatar of Ruin bought
	# the rune and got nothing at all. The subtraction pays every live build the
	# same TWO stacks — and since FX there is one live build: **10 → 8.**
	#
	# **THE FLOOR IS `RUIN_FLOOR` AND IT IS DELIBERATE, NOT A GUARD AGAINST
	# ZERO.** A subtraction is open at the bottom in a way an assignment never
	# was: anything else that lowers the threshold composes with this rune and
	# walks the number down. `st % step` and `int(stacks / step)` both divide, so
	# 0 is a runtime error rather than a balance question — but a floor placed at
	# 1 to answer only that would let a future effect turn Ruin into a
	# **per-stack** detonation, which is a different mechanic and a ruling
	# nobody would have made. See the constant for the number and the reasoning.
	if occ != null and occ.rune_hex_deepen > 0:
		step = maxi(step - occ.rune_hex_deepen, RUIN_FLOOR)
	return step


# BATCH AY §8 — WRATH OF THE OLD GODS MARKS WITH TWO, NOT ONE. AX measured
# 0.00 detonations per battle in trash across 519 battles (deepest mark 10)
# and 0.00 with the ENTIRE Ruin lane force-learned (deepest 7); the boss half
# was 0.13 over 23 fights. THE THRESHOLD WAS NOT THE PROBLEM — GENERATION
# WAS: his corruption accumulated to seven and the payoff sat at ten. One
# number doubles the whole curve, and it lives HERE so that every site which
# is "the passive marking a debuff the Occultist applied" reads one constant
# and node magnitudes (Delirium, Unraveling, Spread of Madness) keep their
# own. THE VARIANT AX NAMED — first detonation at 5, every 10 after — IS
# STILL NOT SHIPPED: this attacks generation, which is the thing the data
# indicted. RUIN_THRESHOLD stays 10 and Avatar of Ruin stays 5.
# BATCH DP: THE FIVE SITES CALL `_old_gods_mark()` NOW rather than quoting
# this constant directly, because Whispers moves the number. THE BASE IS
# STILL HERE and is still the only authored copy of it.
const OLD_GODS_MARK := 2


# BATCH DP — SPREAD OF MADNESS'S RE-ENTRY GUARD. The re-pointed node makes a
# LANDING MARK contagious, and a contagion that marks through this same
# function is a recursion Covenant of Ash's identity trick cannot break: the
# ash always lands on ONE known bearer, a contagion lands on a RANDOM enemy,
# so `mirror == target` has no equivalent here. The flag is the equivalent.
var _ruin_spreading := false


# Is this a boss fight? Read off the field rather than the encounter, so a
# mini-boss lineup and a zone boss both count and a driven test can set it.
# BATCH CY §0 — the peak sampler. READ-ONLY BY CONSTRUCTION: every term below
# is a field read or a pure computation, and Blood Frenzy's live bonus is
# recomputed here rather than taken from `frenzy_bonus()` precisely because
# that function ratchets `frenzy_floor` as a side effect. Sampling it would
# bank a floor at a moment the game would not have banked one, which is a
# measurement changing the thing it measures.
func _cy_sample() -> void:
	for h in heroes:
		if h.dead or h.is_companion or h.engines.is_empty():
			continue
		# BATCH GK — a hero can hold more than one engine, so each is sampled.
		for cy_pid in h.engines:
			_cy_sample_one(h, String(cy_pid))


func _cy_sample_one(h: BattleUnit, pid: String) -> void:
	var v := 0.0
	match pid:
		"bloodrage":
			# The live band, exactly as `frenzy_bonus()` computes it, minus
			# the ratchet. Reported as percentage points.
			# BATCH CZ §1 — AND IT CARRIES BOTH TERMS NOW, summed and
			# clamped the same way, or the instrument would report the
			# half of the passive the batch did not change. `rage_spent`
			# is a plain field read and `frenzy_rage_steps()` is pure, so
			# the sampler stays read-only by construction.
			var step: float = (2.0 + h.bloodrage_step_bonus
				+ h.rune_bloodrage_step_bonus) / 100.0
			var steps: int = int((1.0 - h.hp / float(h.max_hp)) * 100.0 / 5.0) \
				+ h.frenzy_rage_steps()
			var cur: float = mini(steps, BattleUnit.FRENZY_MAX_STEPS) * step
			v = maxf(cur, h.frenzy_floor) * 100.0
		"pack":
			# The DEEPEST bond standing on any one beast — the meter Pack
			# Bond's curve actually reads, one beast at a time.
			for kind in h.loyalty:
				v = maxf(v, float(int(h.loyalty[kind])))
		"lethal_aim":
			if h.second_resource_name == "Focus":
				v = float(h.second_resource)
		"conviction":
			# `faith_peak` is already a per-battle high-water mark that
			# never falls (Batch BI §1), so the max here is belt and braces.
			v = float(maxi(h.faith_stacks, h.faith_peak))
		_:
			return
	if v > float(_cy_peak.get(pid, 0.0)):
		_cy_peak[pid] = v


func _boss_fight() -> bool:
	for e in enemies:
		if e.is_boss:
			return true
	return false


# Guards Communion against release chains: a communion-granted stack may
# trigger a release (and its heal), but never rolls Communion again.
# Without this, Apostle pins allies at 5 and two of them re-trigger each
# other — at BE's 15 that is a decaying random walk rather than AW's
# certainty, but "unbounded with probability approaching 1" is not a
# recursion depth to leave to the numbers. THE GUARD IS NOT A MAGNITUDE
# AND MUST SURVIVE ANY REPRICE OF `communion_ranks`.
var _communion_chain := false


# BATCH BG §2 — CONVICTION'S HELD HALF, AND THE ONE NODE THAT TOUCHES IT.
# Faith has two halves: what a stack does WHILE HELD, and what happens when
# the stacks reach the threshold and RELEASE. Every one of the eight Faith nodes acts on the release
# half — Communion spreads it, Fervor and Sacred Covenant feed it, Blessed are
# the Faithful deepens its heal, Binding Oath (and, until this batch, Apostle)
# changes what it consumes. NOTHING IN THE LANE HAD EVER TOUCHED THE HELD HALF.
# That is the whole reason it was the axis available for the re-spec: a lane
# where seven nodes and a capstone all act on one term is one node with eight
# prices, and Apostle multiplying RELEASE FREQUENCY is exactly what made it
# cancel against Communion (BF measured the capstone at −8 one-hero / −2 all
# four AFTER the Communion repair — taking it LOWERED the engine it sits on).
#
# Apostle now doubles both per-stack terms instead. ONE MULTIPLIER, ONE GATE,
# THREE CALLERS — the two damage sites and the status chip — so the tooltip can
# never describe a number the arithmetic does not use.
#
# BATCH BI §1 — THE MAGNITUDES COME DOWN BECAUSE PEAK-READING MULTIPLIES THEIR
# EFFECTIVE VALUE. 3% and +2% were priced against a CURRENT count that averages
# low; read against a peak that ratchets up to the cap and stays there (`faith_peak`),
# the same numbers pay roughly double in practice for the rest of every fight.
# 2% and +1.5% at a peak of five is 10% mitigation and +7.5% damage on each ally
# PERMANENTLY — comparable to what the current-reading version paid at its best
# moments, now paid reliably.
# Both are floats because 1.5 is not an integer and rounding it at the constant
# would silently ship 1% or 2%; the two read sites multiply into a float anyway.
# ============= BATCH CZ §2 — THE RELEASE THRESHOLD, AS A NUMBER =============
#
# **FIVE BECOMES THREE, AND IT WAS A LITERAL IN THREE PLACES.** The cap on the
# count, the release branch and Communion's "still building" guard each carried
# their own `5`, so the threshold was three numbers that happened to agree.
#
# WHY IT MOVED. CY measured the Devout's meter at **1.6 of the 5 a release
# needs**, rising to 2.1 after the buff-delay cap — roughly a third of the way,
# in a fight that lasts three to five turns per hero. **The threshold alone was
# not the constraint and it does not move alone**: the builders are raised in
# the same batch (`FAITH_PER_ABSORB`, `FAITH_PER_GROUND_TURN` below), because a
# meter that fills at a third of the rate it needs is not fixed by shortening
# the bar — that only makes each release cheaper, not more frequent.
#
# **WHAT IT DOES TO THE HELD HALF IS NOT A SIDE EFFECT, IT IS HALF THE CHANGE.**
# Faith pays mitigation and damage on `faith_peak`, the HIGHEST count held this
# battle (Batch BI §1), and the count is capped at the threshold — so lowering
# it lowers the ceiling on the held benefit from 5 stacks to 3 for every ally
# at once. The lane trades depth of hold for frequency of release, deliberately,
# and `docs/reports/CZ.md` reports both halves measured rather than one.
#
# ===== BATCH DA §1 — THE THRESHOLD STAYS AND THE BUILDERS WENT BACK =====
# The paragraph above says the threshold "does not move alone" and DA makes it
# move alone anyway, so the reversal is written here rather than left to be
# inferred. CZ's own §2 found that CY's arrival figure — the 1.6-of-5 quoted two
# paragraphs up — samples the DEVOUT'S OWN meter, which holds and never releases
# by rule. It was never a measure of release frequency; `releases/battle` was,
# and it read 0.81 at rung 2 rather than a third of what was needed. **THE
# THRESHOLD WAS SIZED AGAINST STRUCTURE AND SURVIVES; THE BUILDERS WERE SIZED
# AGAINST THE BAD FIGURE AND DO NOT.** Both are back at their pre-CZ rates
# (`FAITH_PER_ABSORB` 2, `FAITH_PER_GROUND_TURN` 1, below).
# ===== BATCH HL §3 — THE RELEASE MOVES TO EIGHT (ruled) =====
# **THE DESIGNER RULED THE THRESHOLD, ON THE FREQUENCY ARGUMENT**: two Faith an
# absorb releasing at three is a heal every other absorbed hit; at eight it is
# roughly every fourth. **THE HELD HALF MOVES WITH IT, AND THAT IS REPORTED, NOT
# SILENT** (CZ §2's rule): the count caps at the threshold, so the peak an ally
# can reach — and the Devout's own count, which never releases — rises from 3 to
# 8, and the mitigation and damage paid on the peak with it (`docs/reports/HL.md`
# §3). Elevation's 2 and Blessing of the Faithful's 3 are card figures and did
# not move.
# The paragraphs above this block describe the threshold at 3, CZ's and DA's, and
# are kept as the record of why it stood there.
const FAITH_RELEASE := 8
const FAITH_MITIGATION_PCT := 2.0
const FAITH_DAMAGE_PCT := 1.5
# BATCH HL §3 — what each Mercy stack the Holy holds takes off a blow that reaches
# her (ruled). Read among the strike loop's defender terms; the bar caps at five.
const MERCY_TAKEN_PER_STACK := 0.05


# What a single Faith stack is worth right now, as a multiplier on the two
# constants above. `devout` may be null; every caller has already established
# that he stands, because the stacks do nothing at all when he does not.
#
# BATCH BH §2 — FERVOR IS THE SECOND MULTIPLIER, AND IT READS THE HOLDER.
# Apostle doubles every stack everywhere; Fervor doubles the stacks of anyone
# standing on Consecrated Ground. `holder` is the unit whose stacks are being
# valued — the carrier, never the Devout — which is the same distinction BG's
# own negative control exists for: reading `devout.faith_stacks` here would
# leave allies at their undoubled rates while every source-level check still
# passed.
#
# BATCH BI §1 — THE TWO ARE ADDITIVE WITH EACH OTHER AND MUST NOT BE MULTIPLIED.
# BH composed them as a product, which reaches ×4 — and ×4 on one term IS the
# compounding fault this whole arc exists to remove, rebuilt on a new axis. It
# is written below as a SUM OF BONUSES on a base of 1 rather than a product of
# multipliers, deliberately and in this shape, BECAUSE A PRODUCT IS WHAT A LATER
# BATCH WILL WRITE BY ACCIDENT: `m *= 2` reads like the obvious edit and passes
# every source-level check in the file. Base 1×, Fervor +1×, Apostle +1× — so
# both together are ×3, never ×4. test_batch_bi's negative control exists for
# exactly this line.
func _faith_stack_mult(devout: BattleUnit, holder: BattleUnit = null) -> int:
	if devout == null:
		return 1
	var m := 1
	if devout.apostle > 0:
		m += 1
	if devout.fervor > 0 and holder != null and holder.has_status("cons_ground"):
		m += 1
	return m


# The two constants above, rendered for a tooltip. +1.5% a stack is a real
# magnitude and "%d" would print it as 1 — the same trap AA's float-into-int
# note records from the other direction — so a fractional value keeps its
# decimal and a whole one drops it, rather than every chip reading "10.0%".
static func _faith_pct_text(v: float) -> String:
	return ("%.1f" % v) if absf(v - roundf(v)) > 0.01 else ("%d" % int(round(v)))


# BATCH AW §1 — CONVICTION'S THIRD CLAUSE, AND THE ONE PLACE THE DEVOUT'S
# MAXIMUM GROWS. Every Faith release raises it by 3% of his BASE maximum and
# heals him for the same amount, so the dividend arrives as usable health
# rather than an empty bar.
#
# "3% OF BASE" IS LOAD-BEARING AND IS NOT 3% OF CURRENT. The base is captured
# once, on the first release, and never re-read — so the growth is LINEAR
# (3% x N releases), never `1.03^N`. The loop still compounds THROUGH THE KIT
# (bigger maximum -> bigger shield -> more absorbs -> more Faith -> more
# releases), which is the design; what must not compound is the clause against
# itself, because Apostle turns releases into a stream.
#
# THE LANDMINE, AND IT IS EXACTLY WHY `rot` WAS DROPPED FROM BATCH AQ: the
# battle-end save sync writes each unit's max_hp straight back onto the party
# member, so a one-fight change would follow the party out of it and the Devout
# would grow permanently enormous one battle at a time with nothing crashing to
# announce it. `conviction_hp_gained` accumulates every point granted and the
# victory sync — BattleUnit.sync_victory_state, ONE implementation since Batch
# BJ §1, called by battle.gd's victory branch and RunSim's — subtracts it before
# writing max_hp back, beside `tenacity_hp_gained`, with hp clamped under the
# restored maximum in the same step. DO NOT MERGE THE TWO FIELDS — but not for the
# reason the batch brief gives (it calls Tenacity's growth permanent; it has
# been excluded from the save sync since Batch W, exactly like this one). The
# real reason is that tenacity_hp_gained has a SECOND consumer: Unkillable's
# mend reads `max_hp - tenacity_hp_gained` as "the pool he brought into the
# battle", and that must mean TENACITY'S growth alone.
const CONVICTION_GROWTH_PCT := 0.03
# BATCH AY §9: what a release that consumed NO stacks pays instead. Half the
# step, and it is a SHARE of the base rather than a second magnitude, so the
# two can never drift apart if the base one is ever re-tuned.
const CONVICTION_NO_CONSUME_SHARE := 0.5


# Conviction: a Divine Shield soaking a hit steels its holder.
#
# BATCH BI §2 — TWO FAITH PER ABSORBED HIT, UP FROM ONE, AND THE BRIEF SAYS
# OUTRIGHT IT EXPECTS THIS TO BE INSUFFICIENT. Five stacks at 2 a hit is three
# absorbs rather than five, a rate increase of about 1.7x, which takes BH's 0.4
# releases a battle to roughly 0.7 against a target of two to four. The rest has
# to come from somewhere else and the DECOMPOSITION — not another guess — is
# what says where; this row has had six batches and four briefs with something
# wrong in them, and it does not get a fifth guess.
#
# **BATCH CZ §2 RAISED THIS TO THREE AND BATCH DA §1 PUT IT BACK.** CZ's own
# reasoning is why: it sized the raise against CY's arrival measurement, and CZ
# itself then found that measurement was answering a different question — the
# `conviction` row samples the DEVOUT'S OWN meter, which holds at the threshold
# and never releases by rule. The figure that answers "does a release fire" is
# `releases/battle`, and it read **0.81 a battle at rung 2**, not 1.6 of 5.
# Tripling the builders on top of a halved threshold took it to **4.24**, a
# fivefold move sized against a number that was wrong.
#
# **AND IT REMOVED A MECHANIC, WHICH IS THE HALF THAT DECIDED IT.** At 3 per
# absorb against a threshold of 3, ONE ABSORBED HIT IS A WHOLE RELEASE — a
# shielded ALLY never HOLDS Faith at all, so the high-water mark Conviction is
# built on (`faith_peak`, BI §1) stops existing for allies and the card stops
# being a ramp. That is a larger change than the one that was asked for and
# nobody chose it. CZ recorded the concern here rather than burying it; DA acted
# on it.
#
# **THE THRESHOLD IS THE HALF THAT STAYED AT DA.** `FAITH_RELEASE` kept CZ's move
# (see above; HL §3 has moved it since) — it was sized against structure rather than against the bad figure,
# and CZ measured the threshold move ALONE at **2.71 releases a battle** at
# rung 2 against the 0.81 it started from. That combination is this one:
# `docs/reports/CZ.md` prints all four that were measured, and `docs/reports/DA.md`
# re-measures this one at every rung.
const FAITH_PER_ABSORB := 2

# BATCH CZ §2 — THE GROUND'S DRIP, AND IT WAS A LITERAL `1` AT ITS ONE SITE.
# **THE CONSTANT IS CZ'S AND IT STAYS; THE VALUE IS BACK TO ONE (BATCH DA §1).**
# Naming it was the durable half of that change — a rate with a name can be
# measured and moved, and a bare literal at a call site cannot — so the revert
# moves the number and keeps the name. It is still the LARGER of the two
# builders by volume (the rung-2 decomposition reads ground 6.9 against absorbs
# 3.7 at CZ's rates) and still the one the Devout controls, on **43% of hero
# turns** (6.8 of 15.8 a battle).
#
# It goes back for the same reason the absorb rate does: both were sized against
# CY's arrival row, which was measuring the Devout's held meter rather than
# release frequency. **The threshold is the honest half and it stayed alone at DA.**
const FAITH_PER_GROUND_TURN := 1


# ---------- Beastmaster companions ----------

# kind -> [max HP, sphere tint] (placeholder spheres until beast art exists).
const COMPANION_STATS := {
	"ursus": [110, Color(0.9, 0.3, 0.25)],
	"canis": [80, Color(0.35, 0.55, 0.95)],
	"aguila": [80, Color(0.35, 0.85, 0.4)],
	# BATCH HF — Aper, Tusk and Bristle's boar. Its body is the wolf's and the
	# eagle's 80 (PROPOSED — none was authored); the sphere is a tusk-brown.
	"aper": [80, Color(0.62, 0.45, 0.28)],
}


# The hunter's LIVING beasts. Every companion site loops over this — the
# single-beast case is simply a one-element array, so the paths never fork.
func _beasts(hunter: BattleUnit) -> Array:
	if hunter == null:
		return []
	return hunter.beasts.filter(func(b): return is_instance_valid(b) and not b.dead)


# BATCH BX §3 — WHICH COMPANION AN ORDERED ACTION GOES TO, AND THERE IS NOW
# EXACTLY ONE ANSWER TO IT.
#
# BV set the rule — an ORDERED action goes to ONE companion, a passive
# strike-alongside goes to all of them — and resolved Savage Sweep by picking
# the DEEPEST BOND. Twin Hunt, a tranche-1 card, went on reading
# `_beasts(attacker)[0]`, i.e. LIST ORDER, which under The Pack means the
# earlier summon rather than the better bond. BW reported the inconsistency and
# deliberately changed nothing (its tranche touched no existing ability); this
# closes it.
#
# IT IS ONE FUNCTION AND NOT TWO COPIES OF A LOOP, on BQ's `_tick_cooldowns`
# precedent: the rule is "the deeper bond always keeps its place", read off The
# Pack's own text, and a rule written twice is a rule that will eventually
# disagree with itself. Ties break on LIST ORDER (the `>` is strict), so the
# answer is deterministic rather than merely usually-right — which is what lets
# a test assert an identity instead of a probability.
func _deepest_bond(hunter: BattleUnit) -> BattleUnit:
	var pack := _beasts(hunter)
	if pack.is_empty():
		return null
	var best: BattleUnit = pack[0]
	for cand in pack:
		if int(hunter.loyalty.get(cand.companion_kind, 0)) \
				> int(hunter.loyalty.get(best.companion_kind, 0)):
			best = cand
	return best


# The shared Swap Companion cooldown before Quick Whistle shaves it.
const SWAP_COOLDOWN := 3

# BATCH HF — THE BOT'S ORDER OF PREFERENCE WHEN IT CALLS A COMPANION, WRITTEN ONCE.
# It was the literal `["canis", "aguila", "ursus"]` at three sites (the class
# kit's case, the rotation's fill and its swap), and a list copied three times
# is three lists. **APER LEADS, AND IT IS HANDED ONLY TO A HUNTER WEARING TUSK
# AND BRISTLE** (`_summon_choice` refuses it to everyone else), so every other
# Hunter's order is the three it always was, draw for draw: the rune is bought to
# field the boar, and a bot that owned it and never called it would measure a
# build nobody plays — the shape GN and GS both found for cards outside the
# bot's branches.
const BOT_PET_ORDER := ["aper", "canis", "aguila", "ursus"]


# How many beasts the hunter may field at once (The Pack capstone: two).
#
# BATCH AY §1 — LONE BOND WINS OVER THE PACK, AND THIS IS THE ONE PLACE THAT
# IS DECIDED. "One beast per fight" plus "two beasts at once" is the single
# combination that must be impossible, and ROW EXCLUSIVITY DOES NOT PREVENT
# IT: Lone Bond is Devotion row 7 and The Pack is a row-8 capstone with no
# lane-purity requirement, so a player can hold both. Rather than build a
# picker-level exclusion subsystem (§11 forbids that), the contradiction is
# resolved where the number is actually read, and BOTH node descriptions say
# so — the door is visible before the point is spent.
func _beast_cap(hunter: BattleUnit) -> int:
	if hunter.lone_bond > 0:
		return 1
	return 2 if hunter.the_pack > 0 else 1


# ONE SOUL, THE ONE WRITER. The bond is the hunter plus every beast he
# currently fields — three bodies under The Pack — and every member holds the
# same list, so `take_hit` can divide a wound across all of them without
# asking who is whose partner. Called wherever the field changes.
func _sync_soul_bond(hunter: BattleUnit) -> void:
	if hunter == null:
		return
	if hunter.one_soul <= 0:
		hunter.soul_bond = []
		return
	var bond: Array = [hunter]
	bond.append_array(_beasts(hunter))
	hunter.soul_bond = bond
	for b in _beasts(hunter):
		b.soul_bond = bond


# WHICH BEAST A SUMMON AT CAPACITY REPLACES — BATCH Q'S RULE, RESTORED.
#
# THE ONE HOLDING LESS LOYALTY GOES. Batch AY changed this to "the older of the
# two" and that was a regression, not a design: AY is the batch that removed
# Loyalty's ceiling, and its own smoke measured a bond fifty stacks deep, so an
# age-based rule can destroy a 50-stack partnership in favour of a fresh one —
# inside the spec whose whole spine is partnership DEPTH. DO NOT "FIX" IT BACK.
#
# AY's stated reason for the change does not survive contact with this site: the
# newcomer is not on the field yet when the victim is chosen, so it can never be
# the one evicted. What the age rule actually bought was the ability to rotate a
# deep bond OUT, and that is precisely what the spec should refuse.
#
# TIES FALL TO THE OLDER, which is what makes the rule TOTAL rather than
# order-dependent: `hunter.beasts` is append-ordered, so a STRICT `<` leaves the
# earlier of two equal beasts holding the slot no matter how the list was built.
func _swap_victim(hunter: BattleUnit) -> BattleUnit:
	var live: Array = _beasts(hunter)
	if live.is_empty():
		return null
	var worst: BattleUnit = live[0]
	var worst_l: int = int(hunter.loyalty.get(worst.companion_kind, 0))
	for cand in live:
		var cand_l: int = int(hunter.loyalty.get(cand.companion_kind, 0))
		if cand_l < worst_l:
			worst = cand
			worst_l = cand_l
	return worst


# Summons the hunter's next beast (The Pack fields two). At capacity the
# call REPLACES the beast holding LESS Loyalty. The newcomer inherits
# the hunter's armor, stability, and crit chance; it has no resource and
# takes no turns. A swap (replacing a LIVING beast) starts the shared Swap
# cooldown; the arriving beast keeps its Loyalty, gains +1, and fires its
# arrival effect.
# BATCH BM §2 — Instinctive Rotation's one flag. Set by `_do_summon` (the
# ONE place a swap is decided) and read once by the post-cast reschedule, so
# a swap and the cast that carried it cannot disagree about what it cost.
var _swapped_free := false


# Bestial Wrath sharpens the predators' blows (the bear turns tank instead).
func _bestial_dmg_mult(comp: BattleUnit) -> float:
	if comp == null or not comp.has_status("bestial"):
		return 1.0
	match comp.companion_kind:
		"canis":
			return 1.5
		"aguila":
			return 1.25
	return 1.0


# ---------- Survivalist: statuses as a resource ----------

# Distinct debuffs on a unit — the Trapper's meter lives on the enemy.
# Counts the curated DEBUFF_IDS allowlist only, so bookkeeping statuses
# never inflate it.
#
# BATCH HS §2c — IT COUNTS INGREDIENTS (`base_statuses`), so a tier-2 composition is
# two afflictions and the composition itself none: the same body with the two chips
# unmerged reads the same. Asked as `DEBUFF_IDS` × `has_status` it would have counted
# the composition AND both of its ingredients, because components are presence.
func _status_count(u: BattleUnit) -> int:
	var seen := {}
	for s in u.base_statuses():
		if String(s.id) != "broken" and BattleUnit.DEBUFF_IDS.has(String(s.id)):
			seen[String(s.id)] = true
	return seen.size()


# WHAT HARVEST WOULD ACTUALLY REAP off this body (Batch BA §7) — the distinct
# statuses a purge really takes, which is NOT `_status_count`: a STICKY poison
# (Slow Acting, Perfected Toxin) refuses every cleanse and stays behind.
# It mirrors `unit.purge_debuffs`'s own filter, and it is THE ONE ANSWER shared
# by the ability and the bot's threshold, so the two can never disagree about
# what the button is worth (the AZ Coup precedent).
#
# The bot's bar is THREE, down from the old raw count of four: it now measures
# what the button is PAID for rather than what is standing on the body, and a
# sticky poison — which every Slow Acting or Perfected Toxin build carries — no
# longer counts toward it.
const HARVEST_BOT_YIELD := 3


#
# BATCH HS §2c — A COMPOSITION IS REAPED WHOLE AND PAID BY ITS TIER: the purge takes
# it as one status, and what Harvest and Cull are paid is the afflictions in it, so
# this counts its ingredients — unless it holds a sticky one, when it refuses the
# purge whole (`BattleUnit._is_sticky`) and is not counted at all.
func _harvest_yield(u: BattleUnit) -> int:
	if u == null or u.dead:
		return 0
	var n := 0
	for s in u.statuses:
		if s.id == "broken" or BattleUnit._is_sticky(s):
			continue
		if BattleUnit.DEBUFF_IDS.has(s.id):
			n += BattleUnit.tier_of(s)
	return n


func _living_hero_with(field: String) -> BattleUnit:
	for h in heroes:
		if not h.dead and not h.is_companion and int(h.get(field)) > 0:
			return h
	return null


# A sprung trap's payload: stun, poison, and every Snares-lane cruelty.
# ---------- Batch BD: the deadfall as a placed hazard ----------

# THREE NUMBERS, ONE PLACE. The charge count, the rest between springs and the
# per-spring damage all move together in a re-tune, and the ability text, the
# chip and the test all read them from here rather than each carrying a copy.
const DEADFALL_CHARGES := 3        # +1 folded in at CN §3 (see the handler)
const DEADFALL_DORMANCY := 2       # enemy turns it rests between springs
const DEADFALL_SPRING_PCT := 0.20  # of Attack, per spring (was 0.35, once)


# ---------- Sharpshooter Focus ----------

# FOCUS HAS NO CEILING (Batch AZ §1). `_focus_cap` returns a SENTINEL rather
# than a large number, for the same reason `_loyalty_cap` does (Batch AY): a
# large number is a ceiling a later batch reaches by accident. EXACTLY ONE NODE
# STILL HANDS IT A NUMBER — Spray of Arrows, and that cap IS its cost.
const FOCUS_UNCAPPED := -1
# What Coup de Grâce can READ, however deep the meter runs. It spends every
# point (its own text says CONSUMES ALL FOCUS) but pays for at most this many:
# at 1% of missing health a point, 400 Focus would be 400% of what is missing.
# The bot holds the ability until the meter reaches it, off THIS constant, so
# the two can never disagree about what the ability is priced for.
const COUP_FOCUS_CAP := 200


# BATCH FO §2 — WHAT AN ALLY'S BLOW ON THE MARK IS WORTH, AND IT IS A QUARTER
# OF HIS OWN.
#
# **THE NUMBER IT IS PRICED AGAINST IS 20** — `_sharpshooter_focus`'s base for a
# consecutive attack on the same mark (`20 + muscle_memory_ranks +
# rune_muscle_memory_ranks`, and both those terms are zero on an untalented
# hero). An ally's blow should plainly be worth less than his own, and the
# question a ratio has to answer is *how much less*.
#
# **A QUARTER IS THE LARGEST SHARE THAT KEEPS HIS OWN SHOT THE BIGGEST SINGLE
# SOURCE UNDER EVERY PARTY.** The ally population in a legal run is the THREE
# other heroes (a companion cannot stand beside him — see `_shared_mark_focus`),
# so a full round of party fire on his mark pays 3 x 5 = **15 against his own
# 20**. At a half it would pay 30, and the rune would stop supplementing his
# patience and start replacing it — which is the thing HELD VALUE AND SPEND
# FREQUENCY (BI §1) says a meter cannot afford.
#
# **IT IS A CONSTANT AND NOT A LITERAL BECAUSE THE MAGNITUDE IS THE DESIGNER'S**
# and this batch proposes it rather than ruling it: one number, one place, and
# `docs/reports/FO.md` §2 carries the derivation so a re-tune is a decision
# rather than a rediscovery.
const SHARED_MARK_FOCUS := 5


# ---------- BATCH CS — THE SHARPSHOOTER'S BASIC-ATTACK SEQUENCE ----------

# THE ONE ANSWER TO "IS THIS THE SEQUENCE", asked by all three grade branches
# and by the payout, so none of them can decide it differently.
#
# IT IS READ OFF THE HERO AND OFF SLOT 0, NOT OFF A NAME — CN's rule, and the
# reason is unchanged: his basic IS Quick Shot, the same object the Beastmaster
# and the Survivalist carry (`Classes.PROTECTED_CORES`), so there is no card to
# flag and the question has to be asked of the caster. **THIS APPLIES TO HIS
# BASIC ATTACK ONLY. No other ability of his changes.**
func _is_sharpshooter_basic(u: BattleUnit, ab: Ability) -> bool:
	return u != null and ab != null and u.has_engine("lethal_aim") \
		and not u.abilities.is_empty() and ab == u.abilities[0]


# The Focus engine, run after each single-target attack: +20 on working the same
# enemy as last turn (+ Muscle Memory, + Unwavering's ramp); switching CLEARS it;
# a kill retains up to 50 — all of it under Overkill, whose carry is the one time
# switching targets is not disloyalty.
#
# UNWAVERING CHANGED SIDES IN BATCH AZ. It used to HALVE the loss on a switch,
# i.e. sell a discount on looking away from inside the spine's own lane — the
# same shape as Flame Shield and Stabilize. It rewards staying instead: each
# consecutive turn on one enemy grants an extra `unwavering` Focus, rising by
# that much again each turn to a cap of UNWAVERING_STEPS times it, and resetting
# the moment he switches. The cap moves with the magnitude rather than being a
# second number that could drift from it.
const UNWAVERING_STEPS := 5


# Every talent that feeds a companion's blows, in one place: Loyalty
# (Wild Communion deepens the per-stack step), Bestial Wrath, and Feral
# Momentum's count of distinct beasts fielded.
#
# BATCH EU §1 — THIS IS THE HALF THAT PAYS, AND IT IS THE ONE THE CONVERSION
# COSTS. It reads `_bond_paid` rather than the meter: past `_bond_convert` a
# stack stops adding here and adds to `_bond_mult` instead. THE STEP ITSELF IS
# UNTOUCHED — 0.05 and both of the nodes on it are exactly as they were, and it
# is the count that stops climbing, never the rate. ER §1b measured what this
# costs at a split of 5 (20.35% of the step, pooled over 6,283 companion
# blows); EU re-measured it at 8 and the figure is in `docs/reports/EU.md` §2.
func _comp_dmg_mult(comp: BattleUnit) -> float:
	var mult := _bestial_dmg_mult(comp)
	var pm: BattleUnit = comp.pack_master
	if pm != null:
		var l: int = _bond_paid(pm, comp.companion_kind,
			int(pm.loyalty.get(comp.companion_kind, 0)))
		var step := 0.05 + 0.01 * (pm.wild_communion_step + pm.rune_wild_communion_step)
		mult *= 1.0 + step * l
		if pm.momentum_ranks + pm.rune_momentum_ranks > 0 and pm.kinds_summoned.size() > 0:
			mult *= 1.0 + 0.01 * (pm.momentum_ranks + pm.rune_momentum_ranks) \
				* pm.kinds_summoned.size()
	return mult


# ══ BATCH KB — VOLLEY AND THE AMBUSHER (the designer's rules, written with Claude in conversation) ════════════════════
#
# **VOLLEY: each arrow of a holder's attack that lands on a target adds Bleed buildup, more for each that landed there
# before it.** `_volley_arrow` books one arrow — fired, and landed or not — against the cast `_resolve` armed, and
# returns the buildup a landed one adds: its place among the arrows that landed on that body this cast, times
# `Classes.VOLLEY_STEP`. A miss and a Block are fired and not landed; a companion's blow always lands. Anyone else's
# arrow, and an arrow at a hero, books nothing and returns 0.
func _volley_arrow(caster: BattleUnit, t: BattleUnit, landed: bool) -> int:
	if _volley_state.is_empty() or caster == null or t == null or t.is_hero \
			or _volley_state.get("caster") != caster:
		return 0
	var v_fired: Dictionary = _volley_state["fired"]
	v_fired[t] = int(v_fired.get(t, 0)) + 1
	if not landed:
		return 0
	var v_landed: Dictionary = _volley_state["landed"]
	v_landed[t] = int(v_landed.get(t, 0)) + 1
	var share: int = int(v_landed[t]) * Classes.VOLLEY_STEP
	_volley_state["last"][t] = share
	return share


# THE RIDER: once an arrow has landed on a body this cast, the next one's damage roll starts at
# `Classes.VOLLEY_RIDER_FLOOR` instead of the bottom of its spread. A read, never a draw: the roll stays one call.
func _volley_floor(caster: BattleUnit, t: BattleUnit) -> float:
	if _volley_state.is_empty() or caster == null or _volley_state.get("caster") != caster:
		return 0.9
	return Classes.VOLLEY_RIDER_FLOOR if int(_volley_state["landed"].get(t, 0)) >= 1 else 0.9


# **THE AMBUSHER: copies of a card's own arrow, each at its own pace, capped.** A card's arrows are what it strikes
# when cast as authored: its multi-hit count, the bodies a chosen pair or trio strikes, else one.
func _overdraw_arrows(ab: Ability) -> int:
	if ab.multi_hits > 0:
		return ab.multi_hits
	if ab.choose_three:
		return 3
	if ab.choose_two:
		return 2
	return 1


func _overdraw_price(ab: Ability) -> float:
	return ab.delay / float(_overdraw_arrows(ab))


# The most copies this card takes for this hero: none unless the hero holds the Ambusher and the card is an attack of
# the strike loop with a target he picks (a special — a companion's attack among them — and an attack on every enemy take
# none); then as many as `Classes.OVERDRAW_MAX_ARROWS` allows while the added initiative stays within
# `Classes.OVERDRAW_MAX_DELAY`.
func _overdraw_max(u: BattleUnit, ab: Ability) -> int:
	if u == null or not u.is_hero or u.is_companion or not u.has_engine("ambusher") or ab == null:
		return 0
	if ab.special != "" or ab.damage <= 0 or ab.aoe or ab.random_hits > 0:
		return 0
	var price := _overdraw_price(ab)
	var n := 0
	while n < Classes.OVERDRAW_MAX_ARROWS and price * float(n + 1) <= Classes.OVERDRAW_MAX_DELAY + 0.0001:
		n += 1
	return n


func _overdraw_face() -> String:
	return "Overdraw +%d (V)" % overdraw_armed


# ---------- skill check ----------

# BATCH CM — `mode` NAMES WHAT IS BEING GRADED, not how to grade it. "" is the
# ordinary cast, "gated" is one of CM §1's five (whose Sloppy loses the cast),
# "defensive" is CM §2's bar on an incoming blow. The mode picks the top line,
# the tint, and which orientation card is owed. Nothing about a normal cast
# moves.
#
# BATCH CN §1 — `profile` IS THE SECOND ARGUMENT AND IT IS THE WHOLE FEATURE.
# An empty dictionary means the default, which is today's numbers, which is why
# every existing call site could be left exactly as it was and still reproduce
# the bar it has always drawn. `_apply_sc_profile` writes both the grading
# numbers and the zone rects from it before the marker moves.
#
# PRESSES: a profile asking for more than one window runs the sweep that many
# times, STOPS AT THE FIRST MISS, and RETURNS THE FIRST PRESS'S GRADE — how
# many landed, and whether a miss ended it (GE), travels back in `sc_sequence`. A cancel on ANY press cancels the
# whole check rather than the press, because a player who has decided not to
# cast is not asking to skip a repetition.
#
# BATCH CS §2 — AND THIS REPLACES CN's WORST-GRADE COMBINE, WHICH CN's OWN
# COMMENT HERE CALLED A PLACEHOLDER. That note also said "CO's Sharpshooter
# basic is the first" caller to ask for more than one press. **CO did not do
# it** — CO was the recast refusal — and the Sharpshooter's basic arrives here
# at CS instead. The bar was left on his basic at CN precisely so this batch
# would not have to remove and restore it.
# BATCH CQ §1 — "IS THERE ANYBODY THERE TO PRESS?", ASKED IN ONE PLACE.
#
# Every await in this file that waits on a HUMAN — the two orientation cards
# and the defensive brace — was guarded by `sim or autoplay`, and that pair
# describes the two BOTS rather than the absence of a player. A hand-driven
# test suite is neither: it sets `Run.active`, clears `sim`, `autoplay` and
# `sim_run` precisely because it wants the real battle path, and then nothing
# on the far side of the await can ever fire. `test_batch_al` stopped here
# for 240 seconds at zero CPU, mid-turn, which is CLAUDE.md's hang mode (1).
#
# THE DISPLAY SERVER IS THE THIRD TERM AND IT IS THE HONEST ONE: under
# `--headless` there is no surface to draw the bar on and no device to press
# it with, so an await on a press is an await on nothing. It is asked here so
# that the three call sites cannot drift apart again — the fault was that they
# each answered this question separately and two of them answered it wrong.
func _nobody_can_press() -> bool:
	return sim or autoplay or DisplayServer.get_name() == "headless"


# The one-time pointer at the timing bar. Modal on purpose: the check has
# not started sweeping yet (sc_active is still false, so clicks and Space
# grade nothing), and the card holds the turn until the player dismisses
# it — nothing about the timeline moves while it waits.
signal _hint_done

var _hint_active := false


# The label a menu slot wears, "" when the slot is past every hotkey.
# Slots 10-18 bind to SHIFT + the same nine keys in the same order — ability
# 10 is Shift+Q. **BATCH EI: THE SLOTS PAST ELEVEN ARE HEADROOM, NOT USE.**
# This read "heroes hold as many abilities as they earn" since AH, which is
# true of the POOL and false of what this menu shows: `_menu_entries` is
# built from `equipped_ability_names`, and `ability_slot_cap()` tops out at
# ten, so the widest menu any of the twelve can raise is ELEVEN entries —
# derived, not guessed. ⇧Q and ⇧W are reachable; ⇧E through ⇧G are not yet.
# The ⇧ rides the button label because a hotkey nobody can see is not one.
func _hotkey_name(key_idx: int) -> String:
	if key_idx < 0:
		return ""
	var n := ABILITY_KEY_NAMES.size()
	if key_idx < n:
		return String(ABILITY_KEY_NAMES[key_idx])
	if key_idx < n * 2:
		return "⇧%s" % ABILITY_KEY_NAMES[key_idx - n]
	return ""


# BATCH CN §1 — STILL ARGUMENT-FREE, AND THAT IS THE WHOLE REASON THE PROFILE
# IS A MEMBER. Batch CM's rule holds unchanged: this function is reached from a
# mouse button and a key press, it does not know which ability is being cast,
# and it must not learn. What moved is where the three numbers come from — the
# active profile instead of two script constants — so the grades, the sweep and
# the windows are all one authored object rather than a literal here and a
# literal in the UI builder.
func _grade_skill_check() -> void:
	sc_active = false
	var dist: float = absf(sc_pos - float(sc_profile["centre"]))
	var grade := "fail"
	if dist <= float(sc_profile["perfect_half"]):
		grade = "perfect"
	elif dist <= float(sc_profile["good_half"]):
		grade = "good"
	# feat/fight-modifiers — the worst grade (Sloppy, "fail") is counted for the run's tracking.
	if grade == "fail" and Run.active:
		Run.track_add("sloppy_presses")
	_skill_done.emit(grade)


# ---------- end of battle ----------

# ══ BATCH GH — A QUIT FIGHT RESTARTS, BUT THE PARTY'S LOSSES DO NOT ═════════
#
# **THE WARBAND RESETS AND THE PARTY DOES NOT (ruled by the designer).** The
# battle itself is still never saved — GG costed that and it is a project — so a
# fight quit before it is won still restarts from its opening, and the warband,
# every meter, every status and every cooldown open as they do at the start of
# any fight. What the party brings back is what it had lost: its health, its
# Mana, the pouch, a hero who fell and the beasts still standing, each as it
# stood at the quit. A quit on a losing fight spends all of it for nothing.
#
# **WRITTEN AS THE LOSS LANDS, NOT AT THE TURN'S END.** Nothing hooks a closed
# window, so whatever the save holds when the process goes is what comes back.
# Saved only between turns, a quit inside an enemy's swing would take back the
# swing and the death it dealt, which is the scum the ruling closes. So every
# door that books a loss calls this: BL's one damage door (every hit and tick,
# below every death refusal, so a hero at zero there is a hero who fell), the
# direct costs' door, the spend line every cast pays at, the pouch, and a beast
# called in. The top of the turn loop and the battle's own Exit to Main Menu
# write whatever else moved. A new source of a party loss owes one of them.
#
# **ONLY WHAT OUTLIVES A FIGHT TODAY IS WRITTEN**, and that is the rule for
# every field the ruling does not name: health and Mana are the member fields a
# won fight already writes, the pouch is `Run.items`, and nothing else a fight
# changes outlives it. **RAGE IS NOT WRITTEN**: every fight opens it at nothing,
# so carrying it would hand a quitter the Rage the abandoned fight built — the
# reward the ruling resets the meters to prevent. The two ruled exceptions are
# a fallen hero (health 0) and the beasts standing (`COMPANIONS_STANDING`).
#
# **ABSOLUTE VALUES, NEVER DELTAS**, so a second quit deducts nothing twice. And
# nothing is written once the fight is decided: a victory writes its own save
# after its heal, and a wipe or a forfeit clears the file.
const COMPANIONS_STANDING := "companions_standing"
var _fallen_at_spawn: Array = []
# member index -> {FK bank key: value}, the banks this spawn consumed.
var _spawn_banks := {}


func _bank_party_losses() -> void:
	if not Run.active or sim or battle_over or not is_inside_tree():
		return
	for i in mini(heroes.size(), Run.party.size()):
		var h: BattleUnit = heroes[i]
		var m: Dictionary = Run.party[i]
		# feat/fight-modifiers — a fight-only maximum-health gain is not banked above the maximum the member keeps.
		m["hp"] = 0 if h.dead else mini(h.hp, maxi(h.max_hp - h.mod_hp_gained, 1))
		if h.resource_name == "Mana":
			m["mana"] = h.resource
			# BATCH IG §4 — the bar's own maximum rides with it, as the victory's sync writes it.
			m["max_mana"] = h.max_resource
		# A beast at zero is FALLING, not standing: the damage door reports below
		# every refusal but above `_die()`, so the blow that kills it is written
		# here while `dead` is still false. Read as standing, a quit on that blow
		# brought the bear back at 1 HP — the scum the ruling names.
		var standing: Array = []
		for b in _beasts(h):
			if b.hp > 0:
				standing.append({"kind": b.companion_kind, "hp": b.hp})
		if standing.is_empty():
			m.erase(COMPANIONS_STANDING)
		else:
			m[COMPANIONS_STANDING] = standing
	for id in items:
		Run.items[id] = int(items[id][1])
	# The FK banks this spawn consumed go back onto the copy that is written and
	# only there, so a restart opens with them as this fight's opening did.
	for bi in _spawn_banks:
		for bk in _spawn_banks[bi]:
			Run.party[bi][bk] = _spawn_banks[bi][bk]
	Run.save_run()
	for bi in _spawn_banks:
		for bk in _spawn_banks[bi]:
			Run.party[bi].erase(bk)


# The four as they stand now, in the shape `Talents.party_condition_met` reads.
# BATCH HQ §1 — AND EACH WITH HIS SLOTTED ENGINES, since `heroes_hold_core` is read
# here too (and `heroes_all_hold_cores`, Communion's since JH §1): the unit's `engines` are `Runes.held_engines` of his member, taken at the
# spawn (nothing in the battle writes an engine's slot, GM §2), so handed back in the
# member's shape the re-read asks exactly what the spawn's read asked. Without them
# the key read no engine on anybody, and a payload carrying it never paid.
func _live_party() -> Array:
	var out: Array = []
	for h in heroes:
		if h.is_companion:
			continue
		var held: Array = []
		for pid in h.engines:
			held.append({"engine": String(pid), "equipped": true})
		out.append({"key": h.hero_key, "hp": 0 if h.dead else maxi(h.hp, 1), "engines": held})
	return out


# ══ BATCH HZ §1d — THE CHIPS: WHAT IS PAYING RIGHT NOW ══════════════════════
#
# **A CHIP IS FOR A PAYOUT THAT TURNS ON AND OFF (the designer's ruling).** A rune that
# always pays — a flat stat — is on the hero sheet and in the kit preview (§1b), not here:
# the preview answers *what am I wearing*, the chip row *what is paying right now*, and
# neither has to answer both. Two states, and the second is the point: ARMED (held, its
# condition not met) and PAYING — a player who can see a condition before it fires is the
# whole value of the surface.
#
# **A RUNE CHIP IS NOT A STATUS** — nothing ticks it, dispels it or counts it — and it is
# drawn unlike one (`BattleUnit.set_rune_chips`: outlined, the rune glyph, the row's right
# end). WHAT GETS ONE:
#   · the crest's rune — ONE chip, on the crest strip above the party's plates, never four
#     copies of a party effect on four hero slots (HL §4's failure);
#   · a hero's own rune carrying a `condition`, on his plate;
#   · the tier-3 node that pays a lethal hit out of Rage (`last_rites_window`), which Boil
#     Over's dump turns off — allowed, and visible here;
#   · Vow of Silence, on its wearer, for what it silences that he holds (ID §4): his ground's
#     reflect, for anybody (HY's ruling 3, the trap), the Ruin draught his blows would drink, and
#     Suffering's heal (the Occultist's trap, IC §1d's measurement).
# **Every magnitude is read off the payload it describes**, never off a rune's authored line,
# which carries its own copy of the figure. The state is the live door's own (`_live_stamps`).
const RUNE_CHIP_TAG := "✦"
var _crest_strip: Node2D = null


# ══ BATCH IO §5 — THE BARGAIN's CHIP: WHAT THIS FIGHT IS FOUGHT UNDER ═════════════════════
#
# **A thing acting on the fight is visible during the fight** (the sheet-and-panel discipline):
# the opening log line scrolls away inside two turns, so the modifier in force stands in a strip of
# its own at the top of the screen, right of the turn strip and clear of the combat log — a label
# saying whether the fight's terms were bought (BARGAIN) or laid by Ruin's road on a node a route
# cannot duck (IMPOSED, `Run.arm_fixed_modifier`: no offer, no choice, no reward), ONE chip wearing
# the modifier's own letters (`Run.MODIFIERS`' `tag` — HU §4's rule: no other chip in the game shows
# them), its severity pips as the offer card draws them, and its name. The hover is the one every chip
# has carried since HZ: its name, its severity and its rule. **It is not a decision, an upgrade, a
# rune or a thing paying nothing, so it wears none of the four glyphs (◆ ↑ ✦ ○)**: what marks it is the
# offer card's own mark — its severity's tint and its pips. A fight with no modifier draws no strip.
const BARGAIN_STRIP_POS := Vector2(792.0, 17.0)
const BARGAIN_CHIP_H := 14.0
var _bargain_strip: Node2D = null


# A tooltip does not wrap, so a long effect is broken by hand at the card ceiling's width.
func _wrap_words(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for w in text.split(" ", false):
		if line != "" and line.length() + 1 + w.length() > 44:
			out.append(line)
			line = w
		else:
			line = w if line == "" else line + " " + w
	if line != "":
		out.append(line)
	return out


# One consumable into the pouch. THREE OUTCOMES SINCE BATCH CT, and §3 was
# emphatic that the last two must not be conflated:
#   * it LANDS;
#   * there is NO SLOT for the type — that is a CHOICE, queued as a swap offer
#     the map screen puts to the player (take it and give up a stack, or
#     decline). Not a refusal;
#   * the STACK is full — that IS a refusal, with a message, and it is Batch
#     AN's rule standing unchanged. NO ROOM IS A CHOICE, A FULL STACK IS A WALL.
# A reward that silently evaporates reads as a bug, which is the whole reason
# add_item reports what landed and why this returns a line for every branch.
func _drop_item_line(id: String) -> String:
	if Run.offer_item(id):
		return "%s — no room in the pouch. Choose on the map." % Run.ITEM_INFO[id][0]
	if Run.add_item(id) > 0:
		return "+1 %s" % Run.ITEM_INFO[id][0]
	# The type's OWN stack cap, not a hardcoded six — three of the eight items
	# carry smaller ones since §4.
	return "%s — the heroes already carry %d, and cannot hold more." % [
		Run.ITEM_INFO[id][0], Run.item_stack_cap(id)]


# BATCH HK §1 — the drop's line on the victory card. It names the rune, whose it
# is and where it went; a full holding says the map holds it (its panel), and a
# drop that found nothing says so — CO §3's rule that an absent reward reads as a
# bug. Runes off keeps the silence the other rune doors keep.
#
# **BATCH HR §2 — IT NAMES THE HERO**: a class or core rune is held by the hero of
# its class, and the line says which, by the name on his card (`Run.nameplate`), so
# the card it points at is the one whose marker moved. A crest rune goes into the
# bag, and the line says so as it did.
func _fight_drop_line() -> String:
	var drop: Dictionary = Run.drop_after_fight()
	if drop.is_empty():
		if Run.runes_mode() == "off":
			return ""
		return "RUNE DROP: nothing — no rune is left that these heroes can be offered."
	var rune: Dictionary = drop["rune"]
	var hi := int(drop.get("hero", -1))
	var where := String(drop["where"])
	if hi >= 0 and not Runes.is_party_rune(rune):
		var who := "the %s" % Run.nameplate(Run.party[hi])
		var held := "held, not worn: wear it from the %s's Loadout." % Run.nameplate(Run.party[hi]) \
			if where == "held" else "every place he holds is taken: choose on the map."
		return "RUNE DROP: %s, for %s — %s" % [String(rune["name"]), who, held]
	var bagged := "into the bag." if where == "bag" else "the bag is full: choose on the map."
	return "RUNE DROP: %s, for %s — %s" % [String(rune["name"]),
		Run.rune_for_label(rune), bagged]


func _hero_label(member: Dictionary) -> String:
	return Classes.member_title(member)


# BATCH BL §1 — THE THREE RE-VALIDATION RATES, as a share of declarations made.
# A static so RunSim can print the same line from the run report without
# re-deriving it, and so a test can call it on a hand-built stats dict.
#
# HOW TO READ IT (§1's own instruction): re-targeting being common is fine — the
# intent the player planned against held and only the victim moved. FALLBACK
# being common is the signal that matters: it means the declaration is happening
# too early, and the answer is to declare later, NOT to widen the fallback.
# `hijacked` is not one of the three — it is the madness statuses taking a turn
# the enemy would otherwise have spent on its declared action, counted
# separately so it cannot inflate the discard rate.
# BATCH BL §1 — the intent counters go into `sim_stats` UNCONDITIONALLY, unlike
# every other counter in this file. `_stat` is sim-gated because the ledgers it
# feeds are a sim instrument; the re-validation rates are a property of the
# MECHANISM and have to be observable in real play too, or the only way to check
# that a stun really discards is to trust the code that does it. In sim they
# land in the same dict the report reads, so there is still exactly one counter.
func _istat(key: String) -> void:
	sim_stats[key] = sim_stats.get(key, 0.0) + 1.0


static func intent_report_line(s: Dictionary) -> String:
	var declared: float = maxf(s.get("intent_declared", 0.0), 1.0)
	return ("Intent (Batch BL §1): declared %d | re-targeted %.1f%% | "
		+ "fell back to basic %.1f%% | discarded %.1f%% (stun %d / freeze %d / "
		+ "broken %d / held %d) | hijacked by madness %.1f%%") % [
		int(s.get("intent_declared", 0.0)),
		100.0 * s.get("intent_retarget", 0.0) / declared,
		100.0 * s.get("intent_fallback", 0.0) / declared,
		100.0 * s.get("intent_discarded", 0.0) / declared,
		int(s.get("intent_discard_stunned", 0.0)),
		int(s.get("intent_discard_frozen", 0.0)),
		int(s.get("intent_discard_broken", 0.0)),
		int(s.get("intent_discard_held", 0.0)),
		100.0 * s.get("intent_hijacked", 0.0) / declared]


func _print_sim_report() -> void:
	var battles := maxf(sim_stats.get("battles", 0.0), 1.0)
	var attacks := maxf(sim_stats.get("attacks", 0.0), 1.0)
	var landed := maxf(sim_stats.get("attack_landed", 0.0), 1.0)
	var elapsed := (Time.get_ticks_msec() - sim_started_ms) / 1000.0
	print("\n===== DAWN OF DECAY — SIMULATION REPORT =====")
	if OS.get_environment("DOD_SIM_THEME") != "":
		print("Theme: %s (budget %s, zone %s)" % [OS.get_environment("DOD_SIM_THEME"),
			OS.get_environment("DOD_SIM_BUDGET"), OS.get_environment("DOD_SIM_ZONE")])
	print("Battles: %d   Wins: %d (%.0f%%)   Sim time: %.1fs" % [int(battles),
		int(sim_stats.get("wins", 0.0)), 100.0 * sim_stats.get("wins", 0.0) / battles, elapsed])
	print("Avg rounds/battle (hero turns / 3): %.1f" % [
		sim_stats.get("hero_actions", 0.0) / battles / 3.0])
	print("Hero deaths/battle: %.2f   Survivors' avg HP: %.0f%%" % [
		sim_stats.get("hero_deaths", 0.0) / battles,
		100.0 * sim_stats.get("surviving_hero_hp_pct", 0.0) / maxf(sim_stats.get("surviving_heroes", 0.0), 1.0)])
	var hero_dmg := {}
	var hero_total := 0.0
	for key in sim_stats:
		if key.begins_with("dmg_hero_"):
			hero_dmg[key.trim_prefix("dmg_hero_")] = sim_stats[key]
			hero_total += sim_stats[key]
	var share_parts := PackedStringArray()
	for hero_name in hero_dmg:
		share_parts.append("%s %.0f%% (%.0f/battle)" % [hero_name,
			100.0 * hero_dmg[hero_name] / maxf(hero_total, 1.0), hero_dmg[hero_name] / battles])
	print("Hero damage share: %s" % " | ".join(share_parts))
	print("Enemy damage dealt/battle: %.0f   Healing/battle: %.0f" % [
		sim_stats.get("dmg_enemy", 0.0) / battles, sim_stats.get("healing", 0.0) / battles])
	print("Breaks/battle: on enemies %.2f, on heroes %.2f" % [
		sim_stats.get("breaks_on_enemies", 0.0) / battles,
		sim_stats.get("breaks_on_heroes", 0.0) / battles])
	print("Rolls: miss %.1f%%, parry %.1f%%, crit %.1f%% of landed" % [
		100.0 * sim_stats.get("attack_miss", 0.0) / attacks,
		100.0 * sim_stats.get("attack_parry", 0.0) / attacks,
		100.0 * sim_stats.get("attack_crit", 0.0) / landed])
	print(intent_report_line(sim_stats))
	var usage_parts := PackedStringArray()
	for key in sim_stats:
		if key.begins_with("use_"):
			usage_parts.append("%s %.1f" % [key.trim_prefix("use_"), sim_stats[key] / battles])
	print("Hero ability uses/battle: %s" % " | ".join(usage_parts))
	if sim_stats.get("stalemates", 0.0) > 0:
		print("STALEMATES force-ended: %d of %d battles (scored as losses)" % [
			int(sim_stats.get("stalemates", 0.0)), int(battles)])
	print("Per-hero contribution (avg per battle present):")
	print(_contrib_table(sim_stats))
	# BATCH CM §2 — THE PACING NUMBER, AND IT IS THE VERDICT ON THE FEATURE. The
	# Warden is the most attacked unit in the game, so a bar on every incoming
	# blow roughly doubles the presses in a fight he is holding — and because
	# Sloppy equals Good the player will always attempt it, so the count is the
	# whole cost. Printed only when there was one (a zero on a party with no
	# Warden and no Defensive Swordmaster reads as a broken instrument rather
	# than as a line — Batch AW §0's rule).
	var dc: float = sim_stats.get("def_checks", 0.0)
	if dc > 0.0:
		print("Defensive checks/battle: %.1f   (Perfect braces %.1f, %.0f%%)" % [
			dc / battles, sim_stats.get("def_perfect", 0.0) / battles,
			100.0 * sim_stats.get("def_perfect", 0.0) / dc])
	# BATCH CM §1 — casts lost to a Sloppy on a gated ability. Same rule: printed
	# only when one of the five was in the party's hands.
	var gl: float = sim_stats.get("gated_lost", 0.0)
	if gl > 0.0:
		var gl_parts := PackedStringArray()
		for key in sim_stats:
			if key.begins_with("gated_lost_"):
				gl_parts.append("%s %.2f" % [key.trim_prefix("gated_lost_"),
					sim_stats[key] / battles])
		print("Gated casts lost/battle: %.2f   (%s)" % [gl / battles,
			" | ".join(gl_parts)])
	# BATCH BF §1: which effects refused the Break in the BDprev/b column.
	var bp_line := break_prevented_line(sim_stats)
	if bp_line != "":
		print(bp_line)
	# Batch AW §0: printed only when a Devout was in the party, because a zero
	# on a party without one reads as a broken instrument rather than a line.
	var cg_n: float = sim_stats.get("conviction_battles", 0.0)
	if cg_n > 0.0:
		print("Devout max-health growth/battle: %.1f HP (+%.1f%% of base), max observed %d HP" % [
			sim_stats.get("conviction_growth", 0.0) / cg_n,
			sim_stats.get("conviction_growth_pct", 0.0) / cg_n,
			int(sim_stats.get("conviction_growth_max", 0.0))])
	var cyx := cy_report_line(sim_stats)
	if cyx != "":
		print(cyx)
	var rx := ruin_report_line(sim_stats)
	if rx != "":
		print(rx)
	var px := pack_report_line(sim_stats)
	if px != "":
		print(px)
	var fx := focus_report_line(sim_stats)
	if fx != "":
		print(fx)
	var bx := breadth_report_line(sim_stats)
	if bx != "":
		print(bx)
	var dx := faith_report_line(sim_stats)
	if dx != "":
		print(dx)
	var tx := trap_report_line(sim_stats)
	if tx != "":
		print(tx)
	var sx := signature_report_block(sim_stats)
	if sx != "":
		print(sx)
	print("=============================================\n")


# BATCH BJ §3a — THE SIGNATURE-PAYOFF TABLE: how often each spec's signature
# moment actually happens, per trash battle and per boss battle. One row per
# spec that ever STOOD in a battle; the second moment (after the ·) is only
# printed for the three specs that have one. Shared by the standalone report
# and RunSim's (the ruin_report_line pattern); "" when nothing was banked.
# A standalone smoke never meets a boss, so its boss halves read n=0 rather
# than pretending a 0.00 rate was measured.
const SIG_LABELS := {
	"bloodrage": ["Berserker", "bleedouts", ""],
	"heavy_plating": ["Warden", "blocks", ""],
	"seasoned": ["Swordmaster", "Guard Changes", ""],
	"overburn": ["Pyromancer", "Detonations", ""],
	"permafrost": ["Cryomancer", "freezes", "holds >=3 turns"],
	"resonance": ["Arcanist", "Death Rays", ""],
	"mercy": ["Holy", "Resurrections", "Intercessions"],
	"conviction": ["Devout", "releases", ""],
	"old_gods": ["Occultist", "Ruin detonations", ""],
	"pack": ["Beastmaster", "swaps", "companion deaths"],
	"lethal_aim": ["Sharpshooter", "Focus conversions", ""],
	"trapper": ["Survivalist", "3+-status strikes", ""],
}


static func signature_report_block(stats: Dictionary) -> String:
	var rows: Array = []
	for pid in SIG_LABELS:
		var lbl: Array = SIG_LABELS[pid]
		var tn: float = stats.get("sigb_%s_trash" % pid, 0.0)
		var bn: float = stats.get("sigb_%s_boss" % pid, 0.0)
		if tn <= 0.0 and bn <= 0.0:
			continue
		var row := "  %s %s/battle: trash %.2f (n=%d) | boss %.2f (n=%d)" % [
			lbl[0], lbl[1],
			stats.get("sig_%s_trash" % pid, 0.0) / maxf(tn, 1.0), int(tn),
			stats.get("sig_%s_boss" % pid, 0.0) / maxf(bn, 1.0), int(bn)]
		if String(lbl[2]) != "":
			row += " · %s: trash %.2f | boss %.2f" % [String(lbl[2]),
				stats.get("sig2_%s_trash" % pid, 0.0) / maxf(tn, 1.0),
				stats.get("sig2_%s_boss" % pid, 0.0) / maxf(bn, 1.0)]
		rows.append(row)
	if rows.is_empty():
		return ""
	return "Signature payoffs (Batch BJ §3a):\n" + "\n".join(rows)


# BATCH AX §0 — THE TWO NUMBERS THE BATCH IS ABOUT, split trash vs boss because
# that split IS the design: moving the threshold to every tenth stack takes his
# signature payoff largely out of ordinary fights and makes him the boss
# specialist by construction. Shared by the standalone report and RunSim's,
# since only a RUN ever meets a boss. Returns "" when no Occultist stood — a
# zero on a party without one reads as a broken instrument rather than a line.
# BATCH CY §0 — THE TWO MEASUREMENTS, AS ONE BLOCK. Shared by the standalone
# report and RunSim's, the `ruin_report_line` pattern, and it returns "" when
# nothing was measured rather than printing a row of zeroes.
#
# THE DENOMINATORS ARE THE POINT. A meter's raw depth says nothing on its own —
# what matters is the depth beside the number the spec is BUILT AROUND, so each
# row is printed as a fraction of it. Those four numbers are read from the
# places that own them and are quoted here rather than re-derived:
#   Blood Frenzy  40 points — 2% a step (`bloodrage_step_bonus` aside) x 20
#                 steps, the band at zero health.
#   Loyalty        5 stacks — where the Pack Bond curve reads x2 (`BOND_STEP`).
#                 **THIS IS NOT `BOND_CONVERT`, AND EU DELIBERATELY LEFT IT
#                 ALONE.** The split point is 8; this 5 means "where the boon
#                 doubles", which is still true and is the denominator every
#                 arrival figure from EQ, ER and EU is quoted against.
#                 Repointing it at the split would have silently broken
#                 comparability with every prior reading of this meter, and
#                 the two numbers answer different questions.
#   Focus        100 points — `BattleUnit.FOCUS_CONVERT`, where chance stops
#                 and the critical multiplier starts.
#   Faith          `FAITH_RELEASE` stacks — the release threshold.
const CY_METERS := [
	["bloodrage", "Blood Frenzy", 40.0, "points"],
	["pack", "Loyalty", 5.0, "stacks (deepest single bond)"],
	["lethal_aim", "Focus", 100.0, "points"],
	# BATCH CZ §2 — THE DENOMINATOR MOVED WITH THE THRESHOLD (5 -> 3), because
	# the row's whole meaning is "against the number the spec is built around"
	# and that number is `FAITH_RELEASE`. A fixed 5.0 here would have kept
	# reporting arrival against a threshold the game no longer has.
	#
	# **AND READ THE ROW FOR WHAT IT IS.** It samples the DEVOUT'S OWN meter,
	# and his Faith HOLDS and never releases by rule (Batch BH §2) — so it has
	# never been a measure of whether a release fires. The number that answers
	# that is `releases/battle` in the Faith decomposition below, and CZ §2
	# reports both rather than letting one stand in for the other.
	["conviction", "Faith", float(FAITH_RELEASE), "stacks"],
]


static func cy_report_line(stats: Dictionary) -> String:
	var lines := PackedStringArray()
	var kinds := PackedStringArray()
	var any_kind := false
	for kind in ["trash", "elite", "boss"]:
		var n: float = stats.get("cy_battles_" + kind, 0.0)
		if n <= 0.0:
			kinds.append("%s n=0" % kind)
			continue
		any_kind = true
		kinds.append("%s %.1f (n=%d)" % [kind,
			stats.get("cy_rounds_" + kind, 0.0) / n, int(n)])
	if any_kind:
		lines.append("BATCH CY §0 — rounds to resolution (turns per living hero): "
			+ " | ".join(kinds))
	for m in CY_METERS:
		var mn: float = stats.get("cy_meter_n_" + String(m[0]), 0.0)
		if mn <= 0.0:
			continue
		var peak: float = stats.get("cy_meter_" + String(m[0]), 0.0) / mn
		lines.append("  %-13s peak %6.1f of %.0f %s  =  %3.0f%% of what the spec is built around (n=%d)" % [
			String(m[1]), peak, float(m[2]), String(m[3]),
			100.0 * peak / float(m[2]), int(mn)])
	# BATCH CZ §1 — THE RATE, REPORTED RATHER THAN TUNED QUIETLY. Rage spent per
	# battle is the figure `BattleUnit.FRENZY_RAGE_PER_STEP` is set against, and
	# the steps it buys are printed beside it so the brief's question — does the
	# second term reach a meaningful share of the band — is answered by the
	# instrument instead of by arithmetic in a report nobody can re-run.
	var cz_n: float = stats.get("cy_meter_n_bloodrage", 0.0)
	if cz_n > 0.0:
		var cz_rage: float = stats.get("cz_rage_spent", 0.0) / cz_n
		var cz_steps: float = cz_rage / float(BattleUnit.FRENZY_RAGE_PER_STEP)
		lines.append("  BATCH CZ §1 — Rage spent/battle %5.1f  =  %.1f of %d steps  =  +%.1f points of the band (n=%d, %d Rage a step)" % [
			cz_rage, cz_steps, BattleUnit.FRENZY_MAX_STEPS, cz_steps * 2.0,
			int(cz_n), BattleUnit.FRENZY_RAGE_PER_STEP])
	if lines.is_empty():
		return ""
	return "\n".join(lines)


static func ruin_report_line(stats: Dictionary) -> String:
	var rt_n: float = stats.get("ruin_trash_battles", 0.0)
	var rb_n: float = stats.get("ruin_boss_battles", 0.0)
	if rt_n <= 0.0 and rb_n <= 0.0:
		return ""
	return "Ruin detonations/battle: trash %.2f (n=%d, deepest mark %d) | boss %.2f (n=%d, deepest mark %d)" % [
		stats.get("ruin_detonations_trash", 0.0) / maxf(rt_n, 1.0), int(rt_n),
		int(stats.get("ruin_max_trash", 0.0)),
		stats.get("ruin_detonations_boss", 0.0) / maxf(rb_n, 1.0), int(rb_n),
		int(stats.get("ruin_max_boss", 0.0))]


# BATCH AY §0 — THE BEASTMASTER'S TWO NEW NUMBERS. The deepest Loyalty reached
# on a single beast (§2 took its ceiling away, so "how deep does it actually
# get" stopped being answerable from the design), and — under The Pack only —
# the share of the hunter's turns on which TWO beasts were genuinely standing.
# Shared by the standalone report and RunSim's, the ruin_report_line pattern.
# Returns "" when no Beastmaster stood: a zero on a party without one reads as
# a broken instrument rather than a finding.
static func pack_report_line(stats: Dictionary) -> String:
	var deepest: int = int(stats.get("loyalty_deepest", 0))
	var pt: float = stats.get("pack_turns", 0.0)
	if deepest <= 0 and pt <= 0.0:
		return ""
	var line := "Loyalty: deepest reached %d" % deepest
	if pt > 0.0:
		line += " | The Pack: two companions standing on %.0f%% of hunter turns (n=%d)" % [
			100.0 * stats.get("pack_turns_two", 0.0) / pt, int(pt)]
	return line


# BATCH AZ §0 — THE SHARPSHOOTER'S ONE NEW NUMBER. §1 took the ceiling off
# Focus, so "how deep does his patience actually get" stopped being answerable
# from the design and has to be measured — and the answer is only interesting
# beside what the converted half was PAYING at that depth, which is why the
# multiplier is banked with it. Both are stamped at the GAIN site (a switch, a
# kill and One Shot all wipe the meter — the AY Loyalty precedent). Shared by
# the standalone report and RunSim's, the ruin_report_line pattern. Returns ""
# when no Sharpshooter stood: a zero on a party without one reads as a broken
# instrument rather than a finding.
static func focus_report_line(stats: Dictionary) -> String:
	var deepest: int = int(stats.get("focus_deepest", 0))
	if deepest <= 0:
		return ""
	return "Focus: deepest reached %d (critical multiplier x%s at that depth)" % [
		deepest, String.num(stats.get("focus_deepest_mult", 2.0), 2)]


# BATCH BA §0 — THE SURVIVALIST'S ONE NEW NUMBER, and for this spec it is the
# whole batch: the AVERAGE COUNT OF DISTINCT STATUSES ON A TARGET WHEN HE
# STRIKES IT. That count IS his damage multiplier (Trapper pays +8% a status),
# so it is the only figure that says whether §2's Venom carriers actually landed
# — a damage share can move for a dozen reasons, breadth can only move for one.
# Banked at the site that READS it, so what is recorded is the number the
# multiplier was actually computed from. Shared by the standalone report and
# RunSim's, the ruin_report_line pattern. Returns "" when no Survivalist stood:
# a zero on a party without one reads as a broken instrument rather than a
# finding.
static func breadth_report_line(stats: Dictionary) -> String:
	var strikes: float = stats.get("breadth_strikes", 0.0)
	if strikes <= 0.0:
		return ""
	return "Trapper breadth: %.2f distinct statuses per strike (n=%d strikes, most seen %d)" % [
		stats.get("breadth_sum", 0.0) / strikes, int(strikes),
		int(stats.get("breadth_max", 0.0))]


# BATCH BD §1 — THE SLOT RULE'S NUMBER. Making a placed deadfall hold a trap
# slot for as long as it has charges is the clause most likely to make the
# ability frustrating, and the alternative (it costs no slot at all) is ONE
# CONDITION in `_ability_usable` — so the decision gets a measurement instead of
# a guess: how often did the cap actually block a Snare Trap cast, and how often
# was a charged deadfall the thing blocking it.
#
# Banked AT THE REFUSAL, so what is recorded is the gate actually saying no
# rather than a count of casts inferred afterwards. Shared by the standalone
# report and RunSim's, the `ruin_report_line` pattern. Returns "" when no
# deadfall was ever armed — a zero on a party that never had the ability reads
# as a broken instrument rather than a finding.
static func trap_report_line(stats: Dictionary) -> String:
	var casts: float = stats.get("deadfall_casts", 0.0)
	if casts <= 0.0:
		return ""
	var n: float = maxf(stats.get("battles", 0.0), 1.0)
	var springs: float = stats.get("deadfall_springs", 0.0)
	var lines := PackedStringArray()
	lines.append("Deadfall: %.2f casts/battle, %.2f springs/battle, %.2f springs per cast (n=%d battles)" % [
		casts / n, springs / n, springs / casts, int(n)])
	lines.append("  trap cap refused: Snare Trap %.2f/battle (%.2f of them with a charged deadfall holding the slot) | Deadfall %.2f/battle" % [
		stats.get("trap_cap_refused_snare", 0.0) / n,
		stats.get("trap_cap_refused_snare_by_deadfall", 0.0) / n,
		stats.get("trap_cap_refused_deadfall", 0.0) / n])
	return "\n".join(lines)


# BATCH BC §1 — THE DEVOUT'S AGGREGATE, DECOMPOSED. Batch AW measured his
# FAITH row at 78% contribution, AX at 80%, and AY halved Apostle's growth
# contribution and watched the growth halve exactly while the row barely moved.
# Two fixes have now been aimed at a term inside an aggregate that nobody could
# see the parts of. This prints the parts.
#
# THE SHAPE OF THE ANSWER MATTERS MORE THAN ANY SINGLE FIGURE: is the row large
# because it pays a lot PER RELEASE, or because it releases A GREAT MANY TIMES?
# Those want opposite repairs.
#
# The denominator is `conviction_battles` — the count already banked at
# `_check_end` for every battle a Devout stood in. One denominator, one answer:
# a second count of the same thing is a second thing to drift.
#
# Shared by the standalone report and RunSim's, the `ruin_report_line` pattern.
# Returns "" when no Devout stood — a zero on a party without one reads as a
# broken instrument rather than a finding (and AZ's `focus_deepest` is the
# precedent for the opposite failure: a line banked in the wrong place printed
# NOTHING on a legal build, and a broken instrument reads as a finding).
#
# BATCH BI §2 — IT GAINED A SOURCE TABLE, AND THAT TABLE IS THE BATCH'S
# DELIVERABLE. BH left releases at 0.4 a battle and nothing in the project could
# say WHICH of Faith's sources was dry, so §2 decomposed BEFORE changing a
# number rather than after. Six gain terms, two denominators (absorbed hits, and
# the share of hero turns the ground was actually up), and the total is written
# by the same call as every part.
static func faith_report_line(stats: Dictionary) -> String:
	var n: float = stats.get("conviction_battles", 0.0)
	if n <= 0.0:
		return ""
	var rel: float = stats.get("faith_releases", 0.0)
	var rel_heal: float = stats.get("faith_heal_release", 0.0)
	var heal_terms := [
		["release", "release"], ["growth", "growth"],
		["blessed", "Blessed Barrier"], ["afterglow", "Afterglow"],
		["pulse", "Healing Pulse"], ["covenant", "Sacred Covenant"],
		["lifewell", "Lifewell"], ["bulwark", "Bulwark of Fortitude"]]
	var heal_parts := PackedStringArray()
	var heal_sum := 0.0
	for t in heal_terms:
		var v: float = stats.get("faith_heal_" + String(t[0]), 0.0)
		heal_sum += v
		heal_parts.append("%s %.0f" % [t[1], v / n])
	var prev_terms := [
		["shield", "Divine Shield absorbs"], ["ground", "Consecrated Ground"],
		["stacks", "Faith stacks"]]
	var prev_parts := PackedStringArray()
	for t in prev_terms:
		prev_parts.append("%s %.0f" % [
			t[1], stats.get("faith_prev_" + String(t[0]), 0.0) / n])
	# BATCH BI §2 — WHERE THE FAITH ITSELF COMES FROM, WHICH IS THIS BATCH'S
	# DELIVERABLE the way BC's grid was. Releases sat at 0.4 a battle and no
	# instrument in the project could say which of the four sources was dry, so
	# the rate change shipped beside the decomposition rather than after it.
	# SIX TERMS, NOT THE BRIEF'S FOUR: Binding Oath and the rune's opening grant
	# are Faith too, and printing four while counting six would break the one
	# property that makes the table worth reading — the parts summing to the
	# total, which test_batch_bi asserts.
	#
	# SEVEN SINCE BATCH CG §2, for that exact reason: ELEVATION hands out real
	# Faith now and books through `_faith_gained` like every other source, so a
	# six-term table would silently stop adding up the moment the card was
	# drafted.
	var gain_terms := [
		["absorb", "absorbs"], ["ground", "ground drip"],
		["communion", "Communion"], ["covenant", "Covenant"],
		["oath", "Binding Oath"], ["opening", "opening rune"],
		["elevation", "Elevation"]]
	var gain_parts := PackedStringArray()
	for t in gain_terms:
		gain_parts.append("%s %.2f" % [
			t[1], stats.get("faith_gained_" + String(t[0]), 0.0) / n])
	var g_total: float = stats.get("faith_gained_total", 0.0)
	var g_devout: float = stats.get("faith_gained_devout", 0.0)
	# The two denominators that make the six terms above readable: a small
	# number from absorbs can mean a weak rate or a rare absorb, and the ground's
	# drip is only paid while the ground is up.
	var abs_hits: float = stats.get("faith_absorb_hits", 0.0)
	var g_turns: float = stats.get("faith_ground_turns", 0.0)
	var h_turns: float = stats.get("faith_hero_turns", 0.0)
	var lines := PackedStringArray()
	lines.append("Devout FAITH decomposition (n=%d battles with a Devout):" % int(n))
	lines.append("  Faith gained/battle by source: %s   (total %.2f, of which %.2f onto the Devout's own held meter)" % [
		" | ".join(gain_parts), g_total / n, g_devout / n])
	lines.append("  denominators: absorbed hits/battle %.2f (Faith/absorb %.2f) | ground up on %.0f%% of hero turns (%.1f of %.1f a battle)" % [
		abs_hits / n, stats.get("faith_gained_absorb", 0.0) / maxf(abs_hits, 1.0),
		100.0 * g_turns / maxf(h_turns, 1.0), g_turns / n, h_turns / n])
	lines.append("  releases/battle %.2f | healing per release %.0f | total healing/battle %.0f" % [
		rel / n, rel_heal / maxf(rel, 1.0), heal_sum / n])
	lines.append("  healing/battle by source: %s" % " | ".join(heal_parts))
	lines.append("  prevented/battle: %s" % " | ".join(prev_parts))
	lines.append("  growth/battle %.1f HP (+%.1f%% of base, max observed %d) | Break points removed by Devoutness %.0f/battle" % [
		stats.get("conviction_growth", 0.0) / n,
		stats.get("conviction_growth_pct", 0.0) / n,
		int(stats.get("conviction_growth_max", 0.0)),
		stats.get("faith_break_cut", 0.0) / n])
	return "\n".join(lines)


# Sweep report (DOD_SIM_SWEEP=1): one row per budget stage. Rounds reuses
# the single-report metric (hero turns / 3) so the two stay comparable.
func _print_sweep_report() -> void:
	var elapsed := (Time.get_ticks_msec() - sim_started_ms) / 1000.0
	var zone := OS.get_environment("DOD_SIM_ZONE")
	var theme := OS.get_environment("DOD_SIM_THEME")
	print("\n===== DAWN OF DECAY — DIFFICULTY SWEEP =====")
	var sw_specs := OS.get_environment("DOD_SIM_SPECS")
	if OS.get_environment("DOD_SIM_ROTATE") == "1":
		sw_specs = "rotating all twelve (DOD_SIM_ROTATE=1)"
	print("Zone roster: %s   Themes: %s   Specs: %s" % [
		zone if zone != "" else "1",
		theme if theme != "" else "all fight themes",
		sw_specs])
	print("budget   battles   wins    win%   rounds   deaths/battle   foes   alive@r3")
	for i in sweep_stats.size():
		var s: Dictionary = sweep_stats[i]
		var b := maxf(s.get("battles", 0.0), 1.0)
		print("%4d %9d %8d %6.0f%% %8.1f %11.2f %8.1f %8.1f" % [SWEEP_BUDGETS[i], int(b),
			int(s.get("wins", 0.0)), 100.0 * s.get("wins", 0.0) / b,
			s.get("hero_actions", 0.0) / b / 3.0,
			s.get("hero_deaths", 0.0) / b,
			s.get("enemy_count", 0.0) / b,
			s.get("enemies_alive_r3", 0.0) / b])
	# The field-size confound, made visible: a hero whose share climbs with
	# enemy count is an AoE outlier (the fix is the AoE); a share that stays
	# flat across budgets is plain overtuning (the fix is the numbers).
	print("Damage share per budget:")
	for i in sweep_stats.size():
		print("%4d   %s" % [SWEEP_BUDGETS[i], _share_line(sweep_stats[i])])
	# Batch W: the contribution block per budget — support specs measured
	# in something other than damage, sample counts beside every row.
	var sw_stale := 0
	for st_s in sweep_stats:
		sw_stale += int(st_s.get("stalemates", 0.0))
	if sw_stale > 0:
		print("STALEMATES force-ended: %d battles total (scored as losses)" % sw_stale)
	print("Contribution per budget (avg per battle present):")
	for i in sweep_stats.size():
		print("  budget %d:" % SWEEP_BUDGETS[i])
		print(_contrib_table(sweep_stats[i]))
		# BATCH BF §1: §3's difficulty read has both shares AND the Break
		# prevented audit from the start, rather than acquiring them later.
		var sw_bp := break_prevented_line(sweep_stats[i])
		if sw_bp != "":
			print("  " + sw_bp)
	print("Sim time: %.1fs" % elapsed)
	print("=============================================\n")


# "Berserker 30% | Cryomancer 45% | ..." from one banked stats dict.
# Keys are sorted so every budget row lists heroes in the same order.
# Batch W: the denominator is the spec's own pool — the party damage of
# the battles that spec was IN. For a fixed party the pool equals the
# old stage total, so pre-W shares reproduce; under rotation it is the
# only denominator that means anything, and the sample count is printed
# beside it so a thin cell is visible as thin.
func _share_line(s: Dictionary) -> String:
	var total := 0.0
	var names: Array = []
	for key in s:
		if key.begins_with("dmg_hero_"):
			total += s[key]
			names.append(key)
	names.sort()
	var rotating := OS.get_environment("DOD_SIM_ROTATE") == "1"
	var parts := PackedStringArray()
	for key in names:
		var hero: String = key.trim_prefix("dmg_hero_")
		var pool: float = s.get("pool_dmg_hero_" + hero, 0.0)
		if pool <= 0.0:
			pool = total
		var part := "%s %.0f%%" % [hero, 100.0 * s[key] / maxf(pool, 1.0)]
		if rotating:
			part += " (n=%d)" % int(s.get("n_hero_" + hero, 0.0))
		parts.append(part)
	return " | ".join(parts)


# Batch W: the per-hero contribution block. dmg%/contrib% run against
# per-spec pools (the party's output over the battles that spec was in),
# so fixed and rotated parties read on the same 4-hero basis. "prev" is
# instrumented mitigation (blocks, barriers, stances, Faith...) — base
# armor and resists are deliberately not a contribution. "st" counts
# statuses landed on others where the applier is known.
#
# BATCH BF §1 — TWO NEW COLUMNS AND, DELIBERATELY, NOT ONE NEW SHARE. `BD%` is
# each hero's Break DEALT over the party's, and `BDprev/b` is Break REFUSED.
# Both are Break points and both stay OUT of `d+h+p%`: folding them in needs an
# exchange rate between a Break point and a hit point — one? a tenth? — that
# nobody can defend, and inventing it would bury a guess inside every
# measurement taken afterwards.
#
# AND THE OLD COLUMN IS NOW LABELLED FOR WHAT IT IS. It was called `contrib%`
# and at least one number in this project's history was read as "share of the
# party's work". It is a damage-healing-prevented share. The header says so.
func _contrib_table(s: Dictionary) -> String:
	var names: Array = []
	for key in s:
		if key.begins_with("n_hero_"):
			names.append(key.trim_prefix("n_hero_"))
	names.sort()
	var lines := PackedStringArray()
	lines.append("  hero               n   dmg/b  dmg%  heal/b  prev/b   BD/b  BD%  BDprev/b  st/b  d+h+p%")
	for hero in names:
		var n: float = maxf(s.get("n_hero_" + hero, 0.0), 1.0)
		var dmg: float = s.get("dmg_hero_" + hero, 0.0)
		var heal: float = s.get("heal_hero_" + hero, 0.0)
		var prev: float = s.get("prev_hero_" + hero, 0.0)
		var bd: float = s.get("bd_hero_" + hero, 0.0)
		var bdp: float = s.get("bdprev_hero_" + hero, 0.0)
		var st: float = s.get("st_hero_" + hero, 0.0)
		var dpool: float = maxf(s.get("pool_dmg_hero_" + hero, 0.0), 1.0)
		var apool: float = maxf(s.get("pool_all_hero_" + hero, 0.0), 1.0)
		var bpool: float = maxf(s.get("pool_bd_hero_" + hero, 0.0), 1.0)
		lines.append("  %-16s %4d %7.0f %4.0f%% %7.0f %7.0f %6.0f %3.0f%% %9.0f %5.1f %7.0f%%" % [
			hero, int(n), dmg / n, 100.0 * dmg / dpool, heal / n, prev / n,
			bd / n, 100.0 * bd / bpool, bdp / n, st / n,
			100.0 * (dmg + heal + prev) / apool])
	var un: float = s.get("prev_hero_(unattributed)", 0.0)
	if un > 0.0:
		lines.append("  prevented, unattributed: %.0f/battle" % \
			(un / maxf(s.get("battles", 0.0), 1.0)))
	var bun: float = s.get("bdprev_hero_(unattributed)", 0.0)
	if bun > 0.0:
		lines.append("  Break prevented, unattributed: %.0f/battle" % \
			(bun / maxf(s.get("battles", 0.0), 1.0)))
	lines.append("  d+h+p% = (damage + healing + damage prevented) / the heroes' total of the SAME THREE.")
	lines.append("           It is NOT a share of the heroes' work: Break points, dealt or refused,")
	lines.append("           are outside it by design and are the BD% and BDprev/b columns instead.")
	return "\n".join(lines)


# BATCH BF §1 — THE AUDIT, PRINTED. Six effects in the game reduce or refuse
# incoming Break and until this batch exactly one of them was booked anywhere.
# This line is where "banked wherever it happens" becomes checkable: the terms
# are written by the same call as the per-hero totals in `BDprev/b`, so the
# parts and the total cannot drift apart.
#
# TWO EFFECTS ARE DELIBERATELY ABSENT AND THE OMISSION IS THE POINT OF NAMING
# THEM: Rallying Shout removes BANKED Break from the party's meters, and
# Battered Not Broken shrugs 30/rank off a blocker's. Those are Break HEALING,
# not Break refused — a different question from "how much never landed" — and
# folding them in would make this column two things at once. If a later batch
# wants them measured, it wants a new column.
#
# Returns "" when the party refused no Break at all — a row of zeroes on a
# party with no Break defense reads as a broken instrument rather than a
# finding, which is the `faith_report_line` rule and the whole lesson of this
# batch besides.
static func break_prevented_line(stats: Dictionary) -> String:
	var n: float = maxf(stats.get("battles", 0.0), 1.0)
	var terms := [
		["devoutness", "Devoutness"], ["bulwark", "Bulwark of Fortitude"],
		["hold_line", "Hold the Line"], ["ward", "Ward"],
		["immovable", "Immovable"], ["bracing", "Bracing"],
		# BATCH CM §2 — the defensive check joins the ledger BF §1 built, because
		# it lowers Break and BF's rule is that every line which does says so.
		["def_check", "Defensive check"]]
	var parts := PackedStringArray()
	var total := 0.0
	for t in terms:
		var v: float = stats.get("bdprev_" + String(t[0]), 0.0)
		total += v
		parts.append("%s %.0f" % [t[1], v / n])
	if total <= 0.0:
		return ""
	return "Break prevented/battle by source: %s | total %.0f" % [
		" | ".join(parts), total / n]


var _end_action := Callable()  # victory screens: Space presses this


# ---------- the run summary (Batch Z) ----------

# Everything the summary screen reports, captured while it still exists:
# clear_save() destroys the run save and the draft resets the party, so
# the snapshot is taken BEFORE either. Pure data — safe to hold across
# the clear and to serialize into the copy-out text.


# ══ BATCH LK §1 — THE VICTORY CARD IS ROWS ═════════════════════════════════════════════════════════════════════════════
#
# **THE SPOILS USED TO BE ONE PARAGRAPH**, every award a sentence with its own heading run into the next, centred, over a
# see-through dim — and it named the rune cache's hero by class (*the Hunter*) beside the draft's by spec, and sent the
# cache, the upgrade and the zone boss's pick to *their card*, a door LJ §1 made the map open by itself. **Now each award is a ROW**: a short label in the left column (the
# heading its line already carried — *THE DECAY*, *LASTING WOUNDS*, *RUNE DROP* — or the card's own), its line beside it,
# wrapped to the column; the gold and the recovery lead under the title; a hero is named by `_hero_label` everywhere on it;
# and a card that awards a pick says once, at its foot, that **every pick opens on the map**. The panel is opaque
# (`SPOILS_BACK`). Nothing awarded moved: the same calls, in the same order, pay the same things.
const SPOILS_BACK := Color(0.07, 0.065, 0.09, 1.0)
const SPOILS_LABEL_W := 150.0
const SPOILS_TEXT_W := 440.0
const SPOILS_PICK_LABELS := ["THE DRAFT", "RUNE CACHE", "ABILITY UPGRADE", "NEW ABILITY"]
const SPOILS_PICKS_FOOT := "Every pick opens on the map."
var _spoil_head: RegEx = null


# A line that opens with its own heading in capitals (*THE DECAY: …*) splits there: the heading is the row's label.
func _spoil_row(rows: Array, text: String) -> void:
	var t := text.strip_edges()
	if t == "":
		return
	if _spoil_head == null:
		_spoil_head = RegEx.create_from_string("^([A-Z][A-Z' ]+):\\s*")
	var m := _spoil_head.search(t)
	if m != null:
		rows.append([m.get_string(1), t.substr(m.get_end()).strip_edges().replace("\n", " ")])
	else:
		rows.append(["", t.replace("\n", " ")])


# *A, B and C may each choose one* — or, for one hero, *A may choose one*.
func _may_choose(names: PackedStringArray, what: String) -> String:
	return ("%s may each choose %s." if names.size() > 1 else "%s may choose %s.") % [_names_joined(names), what]


# *A, B, C and D* — the list a row names its heroes in.
func _names_joined(names: PackedStringArray) -> String:
	if names.size() < 2:
		return "".join(names)
	return "%s and %s" % [", ".join(names.slice(0, names.size() - 1)), names[names.size() - 1]]


# BATCH GF — THE BOSS THE HEROES ACTUALLY FACED. A boss node used to compose its
# warband from every enemy the zone's roster tags with the `boss` role — the
# Hollow Crown among them in every zone — so `Run.boss_kind()`, the zone's named
# boss, was not always the one on the field, and a summary that said "facing the
# Withered Warden" above a final-battle line listing the Hollow Crown
# contradicted itself. BATCH GI: `Run.compose` fields the zone's named boss now,
# so the two agree; this still reads the warband, because the warband is what
# was fought.
func _boss_in_warband() -> String:
	for kind in Run.encounter.get("enemies", []):
		if "boss" in Enemies.roles(String(kind)):
			return Enemies.unit_name(String(kind))
	return Enemies.unit_name(Run.boss_kind())


func _run_snapshot(outcome: String, closing_text: String) -> Dictionary:
	var fallen: Array = []
	for h in heroes:
		if h.dead and not h.is_companion:
			fallen.append(h.unit_name)
	var enemy_names: Array = []
	for kind in Run.encounter.get("enemies", []):
		enemy_names.append(Enemies.unit_name(String(kind)))
	return {
		"outcome": outcome,
		"closing_text": closing_text,
		"zone_num": Run.zone_idx + 1,
		"zone_name": Run.zone_name,
		"tier": clampi(Run.slot_idx + 1, 1, Run.SLOTS_PER_ZONE),
		# BATCH GF: the zone's own slot count, which the map header prints beside
		# the same position — sixteen, or seventeen on the final board.
		"zone_slots": Run.map.size() if not Run.map.is_empty() else Run.SLOTS_PER_ZONE,
		"boss_name": Enemies.unit_name(Run.boss_kind()),
		"boss_fought": _boss_in_warband(),
		"encounter_type": String(Run.encounter.get("type", "fight")),
		"encounter_theme": String(Run.encounter.get("theme", "Warband")),
		"enemy_names": enemy_names,
		"fallen": fallen,
		"party": Run.party.duplicate(true),
		# BATCH HP §6 — AND THE TWO PLACES A RUNE SITS THAT NO HERO'S LIST HOLDS: the
		# crest (HK §4) and the bag (HK §1). The summary left both out from the day
		# each was built.
		"crest": Run.party_runes.duplicate(true),
		"bag": Run.rune_bag.duplicate(true),
		"gold": Run.gold,
		"difficulty": Run.difficulty,
		"relics": Run.active_relics.duplicate(),
		"relic_holders": Run.relic_holders.duplicate(),
		"events_seen": Run.seen_events.size(),
		"combat_wins": Run.combat_wins,
		"tally": Run.tally.duplicate(true),
		"debug_used": Run.debug_used,
		# Chronicle: noted AFTER Profile booked this run, so the tally the
		# tester reads includes the run they just finished.
		"cycles_survived": Profile.completions_total(),
		"cycles_lost": Profile.wipes_total(),
		"cycles_abandoned": Profile.forfeits_total(),
	}


# One text for both surfaces: the on-screen panel renders it (with bbcode
# headers added) and the Copy button puts the plain version on the
# clipboard — every wipe becomes a report a tester can paste back.
func _summary_lines(snap: Dictionary) -> Array:
	var lines: Array = []
	var tally: Dictionary = snap.get("tally", {})
	# --- outcome and depth ---
	if snap["outcome"] == "complete":
		lines.append(["h", "THE DECAY RECEDES"])
		lines.append(["p", "Run complete — all %d zones cleansed (%s difficulty)." % [
			Run.SLOT_COUNT, snap["difficulty"]]])
	else:
		var depth := ""
		if snap["encounter_type"] == "boss":
			# BATCH GF: the boss in the final battle's own warband, not the zone's
			# named one — the two can differ (see `_boss_in_warband`).
			depth = "facing the %s" % String(snap.get("boss_fought", snap["boss_name"]))
		elif snap["encounter_type"] == "endboss":
			# BATCH GI: `name_after_the`, or the Crown's own "The" prints twice.
			depth = "facing the %s" % Enemies.name_after_the(Run.END_BOSS_KIND)
		else:
			# BATCH GF — "Tier N of 10" UNTIL GF, capped at ten on a zone of
			# sixteen, so a wipe at encounter 13 read "Tier 10 of 10". It says
			# what the map's own header says, off the same count; the end boss,
			# which had fallen through to here, is named above like the others.
			depth = "encounter %d of %d" % [int(snap["tier"]),
				int(snap.get("zone_slots", Run.SLOTS_PER_ZONE))]
		# Batch AA: a forfeit is reported as a forfeit. Folding it into the
		# wipe wording would poison every alpha wipe-rate a tester pastes back.
		if snap["outcome"] == "forfeit":
			lines.append(["h", "THE RUN IS ABANDONED"])
			lines.append(["p", "Forfeited — Zone %d (%s), %s (%s difficulty)." % [
				snap["zone_num"], snap["zone_name"], depth, snap["difficulty"]]])
			lines.append(["p", "Reason given: %s." % \
				String(snap.get("forfeit_reason", "not stated"))])
		else:
			lines.append(["h", "THE HEROES HAVE FALLEN"])
			lines.append(["p", "Wiped — Zone %d (%s), %s (%s difficulty)." % [
				snap["zone_num"], snap["zone_name"], depth, snap["difficulty"]]])
	# The honesty flag (Batch AC), directly under the title so it cannot be
	# missed and cannot be scrolled past — and inserted into the SAME line
	# list the Copy button serialises, which is the half that actually
	# reaches feedback.
	if bool(snap.get("debug_used", false)):
		lines.insert(1, ["w",
			"DEBUG TOOLS WERE USED IN THIS RUN — not a clean data point."])
	# --- what ended it ---
	# A forfeit reports the same block: the fight the tester walked away
	# from is the most useful thing in the whole summary.
	if snap["outcome"] != "complete":
		# BATCH GF: the END BOSS had no row and fell through to "A fight".
		var kind_label: String = {"fight": "A fight", "elite": "An ELITE fight",
			"miniboss": "The zone's MINI-BOSS",
			"boss": "The zone boss",
			"endboss": "The END BOSS"}.get(snap["encounter_type"], "A fight")
		lines.append(["s", "The final battle"])
		# BATCH GJ §4 — ONE NAME FOR ONE CREATURE. The line is `kind — theme:
		# enemies`, and the end boss's theme IS its one enemy's name, so a run
		# ended at it read "The END BOSS — The Hollow Crown: The Hollow Crown."
		# A warband that is only the creature its theme names prints the name
		# once; every other warband keeps the ordinary shape.
		var fb_names: Array = snap["enemy_names"]
		if fb_names.size() == 1 and String(fb_names[0]) == String(snap["encounter_theme"]):
			lines.append(["p", "%s — %s." % [kind_label, String(fb_names[0])]])
		else:
			lines.append(["p", "%s — %s: %s." % [kind_label, snap["encounter_theme"],
				", ".join(snap["enemy_names"])]])
		if not (snap["fallen"] as Array).is_empty():
			lines.append(["p", "Fallen: %s." % ", ".join(snap["fallen"])])
	elif String(snap.get("closing_text", "")) != "":
		lines.append(["s", "The final victory"])
		lines.append(["p", String(snap["closing_text"]).replace("\n\n", "\n")])
	# --- the party as it stood ---
	lines.append(["s", "The heroes as they stood"])
	for member in snap["party"]:
		lines.append(["p", _member_summary(member)])
	# BATCH HP §6 — THE CREST AND THE BAG, which no hero's line can name: a crest rune
	# is worn by all four and a bagged one by nobody.
	var crest_names := PackedStringArray()
	for cr in snap.get("crest", []):
		if bool((cr as Dictionary).get("equipped", false)):
			crest_names.append(String((cr as Dictionary).get("name", "")))
	lines.append(["p", "The crest: %s" % (", ".join(crest_names) if not crest_names.is_empty() else "empty")])
	var bag_names := PackedStringArray()
	for br in snap.get("bag", []):
		bag_names.append(String((br as Dictionary).get("name", "")))
	lines.append(["p", "The bag: %s" % (", ".join(bag_names) if not bag_names.is_empty() else "empty")])
	# --- damage share ---
	var dmg: Dictionary = tally.get("damage", {})
	var total := 0.0
	for hero_name in dmg:
		total += float(dmg[hero_name])
	if total > 0.0:
		lines.append(["s", "Damage share (whole run)"])
		var names: Array = dmg.keys()
		names.sort_custom(func(a, b): return float(dmg[a]) > float(dmg[b]))
		var parts := PackedStringArray()
		for hero_name in names:
			parts.append("%s %d%%" % [hero_name,
				int(round(100.0 * float(dmg[hero_name]) / total))])
		lines.append(["p", "  |  ".join(parts)])
	# --- BATCH BL §2: what your build was DOING, what was doing it to you, and
	# what ended it. Appended to the SAME line list, so the Copy button's text
	# stays complete — a recap that is on screen but not in the paste is half a
	# feature.
	_append_breakdown(lines, tally.get("dealt", {}), tally.get("taken", {}),
		tally.get("taken_total", {}), tally.get("kills", []), "whole run")
	# The final battle on its own. The whole-run totals answer "what was my
	# build doing"; they do not answer "what happened in that last fight".
	var final: Dictionary = tally.get("final", {})
	if final is Dictionary and not final.is_empty():
		_append_breakdown(lines, final.get("dealt", {}), final.get("taken", {}),
			final.get("taken_total", {}), final.get("kills", []), "final battle")
	# --- the run economy ---
	lines.append(["s", "The run in numbers"])
	# BATCH GF — TWO LABELS CORRECTED TOWARD THE COUNTERS THEY PRINT. `elites` is
	# booked by the elite's victory AND the mini-boss's, so it said "Elites"
	# over both; `gold_earned` is booked by the victory purse (with the Bell's coin since LF), the bargain's gold
	# AND a sale at the Peddler, so "earned in combat" was false of every sale.
	# Event gold books to neither counter, which the line does not claim.
	lines.append(["p", "Battles won: %d of %d   Elites and mini-bosses taken: %d" % [
		snap["combat_wins"], int(tally.get("battles", 0)), int(tally.get("elites", 0))]])
	lines.append(["p", "Gold: %d earned in fights, bargains and sales, %d spent at shops and the forge, %d unspent" % [
		int(tally.get("gold_earned", 0)), int(tally.get("gold_spent", 0)), snap["gold"]]])
	# (The "Rests taken" half of this line died with the rest nodes in AN; the
	# tally key had no writer and the line could only ever print 0 — BJ §1.)
	lines.append(["p", "Events seen: %d" % snap["events_seen"]])
	if not (snap["relics"] as Array).is_empty():
		var relic_names := PackedStringArray()
		for id in snap["relics"]:
			var rel_name := String(Relics.POOL.get(String(id), {}).get("name", id))
			# BATCH KD — a held relic names the hero who held it (`relic_holders`, snapped beside the ids).
			var holder_i := int((snap.get("relic_holders", {}) as Dictionary).get(String(id), -1))
			if holder_i >= 0 and holder_i < Run.party.size():
				rel_name += " (%s)" % Run.nameplate(Run.party[holder_i])
			relic_names.append(rel_name)
		lines.append(["p", "Relics carried: %s" % ", ".join(relic_names)])
	# --- the chronicle ---
	lines.append(["s", "The chronicle"])
	var chronicle := "Cycles survived: %d   Cycles lost to the Decay: %d" % [
		int(snap["cycles_survived"]), int(snap["cycles_lost"])]
	# Forfeits are shown only once there are any — the counter never
	# advertises the escape hatch to a tester who has not used it.
	if int(snap.get("cycles_abandoned", 0)) > 0:
		chronicle += "   Cycles abandoned: %d" % int(snap["cycles_abandoned"])
	lines.append(["p", chronicle])
	return lines


# BATCH BL §2 — the three new breakdowns, written ONCE and called twice: for
# the whole run, and for the final battle alone. Sharing the renderer is what
# guarantees the two read the same way, which is the whole point of reporting
# them side by side. `scope` is the only thing that differs.
#
# NOT A DEFEAT-ONLY SCREEN: the caller runs this for wipes, forfeits and
# completions alike. A completed run wants to know which ability carried it as
# much as a wipe wants to know what ended it.
const RECAP_TOP_N := 5


func _append_breakdown(lines: Array, dealt: Dictionary, taken: Dictionary,
		taken_total: Dictionary, kills: Array, scope: String) -> void:
	# --- damage dealt, split by ability ---
	if not dealt.is_empty():
		lines.append(["s", "Damage dealt — by ability (%s)" % scope])
		var d_names: Array = dealt.keys()
		d_names.sort_custom(func(a, b): return _rows_total(dealt[a]) > _rows_total(dealt[b]))
		for hero_name in d_names:
			lines.append(["p", "%s — %d total\n    %s" % [hero_name,
				int(round(_rows_total(dealt[hero_name]))),
				_top_rows(dealt[hero_name])]])
	# --- damage taken, split by source ---
	if not taken.is_empty():
		lines.append(["s", "Damage taken — by source (%s)" % scope])
		var t_names: Array = taken.keys()
		t_names.sort_custom(func(a, b): return float(taken_total.get(a, 0.0)) \
			> float(taken_total.get(b, 0.0)))
		for hero_name in t_names:
			lines.append(["p", "%s — %d total\n    %s" % [hero_name,
				int(round(float(taken_total.get(hero_name,
					_rows_total(taken[hero_name]))))),
				_top_rows(taken[hero_name])]])
	# --- the killing blows ---
	# THE SINGLE MOST VALUABLE LINE IN THE BATCH, and it is the "was at" that
	# makes it so: "I died" becomes "I was at 40 and it hit for 52", which is
	# the difference between a run that felt unfair and a run that taught the
	# player something.
	if not kills.is_empty():
		lines.append(["s", "The killing blow (%s)" % scope])
		for kill in kills:
			var who := String(kill.get("source", "?"))
			var by := "their own %s" % String(kill.get("ability", "?")) \
				if bool(kill.get("self", false)) \
				else "%s's %s" % [who, String(kill.get("ability", "?"))]
			lines.append(["p", "%s fell to %s — %d damage, at %d health." % [
				String(kill.get("hero", "?")), by, int(kill.get("amount", 0)),
				int(kill.get("hp_before", 0))]])


func _rows_total(rows: Dictionary) -> float:
	var total := 0.0
	for k in rows:
		total += float(rows[k])
	return total


# The top RECAP_TOP_N rows of one hero's map, biggest first, as one line. A
# tail that did not make the cut is SAID rather than dropped — a breakdown that
# silently stops at five reads as a complete list.
func _top_rows(rows: Dictionary) -> String:
	var keys: Array = rows.keys()
	keys.sort_custom(func(a, b): return float(rows[a]) > float(rows[b]))
	var parts := PackedStringArray()
	for i in mini(keys.size(), RECAP_TOP_N):
		parts.append("%s %d" % [keys[i], int(round(float(rows[keys[i]])))])
	var text := "  |  ".join(parts)
	if keys.size() > RECAP_TOP_N:
		var rest := 0.0
		for i in range(RECAP_TOP_N, keys.size()):
			rest += float(rows[keys[i]])
		text += "  |  %d more: %d" % [keys.size() - RECAP_TOP_N, int(round(rest))]
	return text


# One party member, one line: class/spec, talent tier spread, runes, trophies.
func _member_summary(member: Dictionary) -> String:
	var text := Classes.member_title(member)
	# BATCH FX — the spread is by TIER now: the one class tree has no lanes, so
	# what a summary can say about a build is how deep into the tree it reaches.
	var learned: Dictionary = member.get("talents", {})
	var tier_counts := {}
	var node_count := 0
	for node in member.get("tree", []):
		if learned.has(node["id"]):
			node_count += 1
			var tr := Talents.tier_of(node)
			tier_counts[tr] = int(tier_counts.get(tr, 0)) + 1
	if node_count > 0:
		var tier_parts := PackedStringArray()
		for tr2 in range(1, Talents.TIERS + 1):
			if int(tier_counts.get(tr2, 0)) > 0:
				tier_parts.append("tier %d: %d" % [tr2, tier_counts[tr2]])
		text += " — %d talent%s (%s)" % [node_count, "" if node_count == 1 else "s",
			", ".join(tier_parts)]
	else:
		text += " — no talents learned"
	# BATCH HP §6 — HIS CORE RUNES FIRST, then the ordinary ones he wears. The core
	# runes sit in `engines` since GK and this line read `runes` alone, so a summary
	# named no hero's engine; each core rune's name carries its own "(core)".
	# BATCH HR §1 — AND WHAT HE HOLDS UNWORN, on its own line: a hero's lists hold his
	# unworn runes again, so `Runes:` reads the worn ones and `Held:` the rest.
	var rune_names := PackedStringArray()
	var held_names := PackedStringArray()
	for eng in member.get("engines", []):
		if bool((eng as Dictionary).get("equipped", false)):
			rune_names.append(String((eng as Dictionary).get("name", "")))
		else:
			held_names.append(String((eng as Dictionary).get("name", "")))
	for rune in member.get("runes", []):
		if bool((rune as Dictionary).get("equipped", false)):
			rune_names.append(String(rune["name"]))
		else:
			held_names.append(String(rune["name"]))
	if not rune_names.is_empty():
		text += "\n    Runes: %s" % ", ".join(rune_names)
	if not held_names.is_empty():
		text += "\n    Held, not worn: %s" % ", ".join(held_names)
	# BATCH EG §2: the pool, with the benched half named. A summary that
	# printed the pool alone would credit the run with a kit the hero never
	# fought in, and one that printed the loadout alone would lose the cards
	# he earned and set aside.
	var run_node: Node = get_node_or_null("/root/Run")
	var earned: Array = member.get("bm_abilities", [])
	var benched: Array = run_node.benched_ability_names(member) \
		if run_node != null else []
	if not earned.is_empty():
		text += "\n    Earned abilities: %s" % ", ".join(earned)
		if not benched.is_empty():
			text += "  (benched: %s)" % ", ".join(benched)
	return text


func _summary_plain_text(snap: Dictionary) -> String:
	var out := PackedStringArray()
	out.append("=== DAWN OF DECAY — RUN SUMMARY ===")
	for line in _summary_lines(snap):
		match String(line[0]):
			"h":
				out.append(String(line[1]))
			"s":
				out.append("")
				out.append("-- %s --" % line[1])
			_:
				out.append(String(line[1]))
	return "\n".join(out)


# ---------- helpers ----------

const PACE := 0.85  # global combat pacing multiplier (lower = faster fights)


func _wait(seconds: float) -> void:
	if sim:
		await get_tree().process_frame
	else:
		await get_tree().create_timer(seconds * PACE).timeout


# BATCH BJ §3a — one signature moment for the spec whose passive id this is.
# The slice is banked (and split trash/boss) at _check_end; a moment booked
# for a spec that is not in the party lands in the slice and is never banked,
# which is what lets call sites stay unconditional where the guard would just
# restate the passive gate around them.
func _sig(passive: String, n := 1) -> void:
	if sim:
		_b_sig[passive] = _b_sig.get(passive, 0.0) + n


# One stat counter, accumulated across all simulated battles.
func _stat(key: String, amount := 1.0) -> void:
	if _readout != null:
		_readout.credit(key, amount, _dmg_label)
	# BATCH FT — MOMENTUM'S DEALT LEDGER RIDES THIS ONE DOOR, and it is ABOVE
	# the `sim` branch on purpose. Everything below books into one of two
	# places depending on which bot is driving; a per-turn ledger a passive
	# reads has to be written on BOTH paths or the meter is blind in exactly
	# the mode the balance simulator measures it in. Every hero damage credit
	# in the game arrives here as a `dmg_hero_` key — 34 call sites and
	# counting — and `_book_dealt` resolves the name, which is how a beast's
	# work reaches its hunter without this line knowing what a beast is.
	if key.begins_with("dmg_hero_"):
		_book_dealt(key.trim_prefix("dmg_hero_"), amount)
	if sim:
		sim_stats[key] = sim_stats.get(key, 0.0) + amount
		# Batch W: battle-local slice of the contribution metrics — summed
		# into the per-spec share pools when this battle ends.
		if key.begins_with("dmg_hero_") or key.begins_with("heal_hero_") \
				or key.begins_with("prev_hero_"):
			_b_slice[key] = _b_slice.get(key, 0.0) + amount
		# BATCH BF §1: Break dealt gets its own slice and its own pool, so it
		# can have a SHARE without joining the one above.
		elif key.begins_with("bd_hero_"):
			_b_bd_slice[key] = _b_bd_slice.get(key, 0.0) + amount
	elif key.begins_with("dmg_hero_"):
		# Batch Z: real play banks hero damage for the run summary.
		_run_slice[key] = _run_slice.get(key, 0.0) + amount
		# BATCH BL §2 — THE "HOW", booked at the same single site as the "how
		# much" so the two can never disagree about a hit. The ability name is
		# the live attribution frame's, which is why the frame is set at
		# `_resolve`'s entry rather than at each of the nine `dmg_hero_` call
		# sites: a new damage site added later inherits the split for free.
		var d_hero := key.trim_prefix("dmg_hero_")
		var d_ab := _dmg_label if _dmg_label != "" else "(unattributed)"
		var d_rows: Dictionary = _run_dealt.get(d_hero, {})
		d_rows[d_ab] = float(d_rows.get(d_ab, 0.0)) + amount
		_run_dealt[d_hero] = d_rows


# ---------- Batch W: the contribution ledger ----------

# One name for "whose contribution was that": a BattleUnit (companions
# route to their hunter — the beast's work is the Beastmaster's), a bare
# name string, or null. "" = an enemy — the caller banks nothing;
# "(unattributed)" = a real event whose owner the site couldn't name,
# reported as its own bucket rather than dropped (a known gap is useful,
# a silent one isn't).
func _contrib_name(owner) -> String:
	if owner is BattleUnit:
		var u: BattleUnit = owner
		if u.is_companion:
			if u.pack_master == null or not is_instance_valid(u.pack_master):
				return "(unattributed)"
			u = u.pack_master
		return u.unit_name if u.is_hero else ""
	if owner is String and String(owner) != "":
		return String(owner)
	return "(unattributed)"


# Damage prevented, credited to the hero whose ability, status, or roll
# turned it away. Instrumented at the mitigation sites that already
# compute a delta — base armor and resists are deliberately NOT counted
# (a stat block isn't a contribution; blocks, barriers, stances, Faith
# and friends are).
func _prev(owner, cut: float) -> void:
	# BATCH GO — REDOUBT RODE THIS DOOR, banking every delta booked here while the
	# strike loop named its victim. **BATCH HL §3 TOOK IT OFF (ruled)**: the bank
	# is what a guard keeps off him — blocked, parried or absorbed — and most of
	# what books here is mitigation of another kind (a stance, Faith, a status). The
	# three are banked at their own sites; this door is measurement again.
	if not sim or cut <= 0.0:
		return
	var name := _contrib_name(owner)
	if name != "":
		_stat("prev_hero_" + name, cut)


# BATCH BU — WHAT REPRISAL READS, WRITTEN AT THE ONE PLACE HEALING IS CREDITED.
# `_stat_heal` is BC's "one booking door" and every heal in the game that names
# an owner arrives here, so a heal added by a later batch books into this ledger
# without anybody remembering to — which is the property the ability needs and
# the reason it is not a private counter inside the Holy branch.
#
# `healed` IS THE RECIPIENT AND IT IS WHAT MAKES "LANDED" TRUE. `heal_amount`
# returns the heal's WORTH after multipliers, not the health it actually
# restored, and stamps the difference on the recipient as `last_overheal`.
# Subtracting it here is the whole of the overheal rule: a heal into a full bar
# books nothing, so Sanctum's spill is paid for once — as the heal it becomes —
# rather than twice.
func _book_healing(owner, amount: float, healed: BattleUnit) -> void:
	if amount <= 0.0:
		return
	var landed := int(round(amount))
	if healed != null and is_instance_valid(healed):
		landed -= healed.last_overheal
	if landed <= 0:
		return
	var name := _contrib_name(owner)
	if name == "" or name == "(unattributed)":
		return
	var u := _hero_named(name)
	if u == null:
		return
	u.heal_by_turn[u.battle_turn] = int(u.heal_by_turn.get(u.battle_turn, 0)) \
		+ landed
	for stale in u.heal_by_turn.keys():
		if int(stale) < u.battle_turn - (BattleUnit.REPRISAL_WINDOW_TURNS - 1):
			u.heal_by_turn.erase(stale)


# BATCH FT — MOMENTUM'S DEALT HALF, on `_book_healing`'s shape and for its
# reasons: one credit door, and a NAME resolved to a body, because several
# credit sites hand over a name rather than a unit. It accumulates over the span
# between this hero's turns (`unit.gd` argues that window out where the field is
# declared) and `note_momentum_turn` clears it, so it is bounded by the timeline
# rather than by a key limit.
#
# **THE POOL KEYS DO NOT REACH HERE.** `_stat` also carries `pool_dmg_hero_`,
# which does not begin with `dmg_hero_`, so the guard above is exact rather than
# nearly right.
#
# **AND THE BEAST'S WORK IS THE BEASTMASTER'S WITHOUT THIS LINE KNOWING IT.**
# `_contrib_name` has already folded a companion into its `pack_master` by the
# time the key is built, so a beast cannot open a second ledger of its own.
func _book_dealt(name: String, amount: float) -> void:
	if amount <= 0.0 or name == "" or name == "(unattributed)":
		return
	var u := _hero_named(name)
	if u == null:
		return
	u.momentum_dealt += int(round(amount))


# A living hero by display name, or null. The mirror of `_contrib_name`: several
# credit sites hand over a NAME rather than a unit (the applier of a Renewal or
# a Consecration may be dead by the time its tick pays out), and the ledger
# above has to land on a body.
func _hero_named(name: String) -> BattleUnit:
	for h in heroes:
		if h.unit_name == name and not h.is_companion:
			return h
	return null


# BATCH II §3 — WHOSE CREDIT A LAID STATUS's DAMAGE IS, by the `src_name` it carries: the hero
# who laid it, fallen or standing (a Burn outlives its layer, so the name is read, never a live
# unit); a companion's to its hunter (`_contrib_name`, Batch W); and NOBODY's when the name is no
# one of the party's — an enemy's, or none at all (an item's, a bargain's: HZ's *a bomb names
# nobody*). "" books nothing.
func _layer_credit_name(src_name: String) -> String:
	if src_name == "":
		return ""
	for h in heroes:
		if h.unit_name == src_name and not h.is_companion:
			return h.unit_name
	for c in companions:
		if c.unit_name == src_name:
			return _contrib_name(c)
	return ""


# ---------- BATCH BL §2: the damage-taken ledger ----------
#
# Nothing tracked this before BL, which is why it is the real work in §2. It
# hangs off `BattleUnit.damage_taken_cb` — the two subtraction sites in unit.gd
# — so every door into a hero's health uses it: strikes, splash, echoes, status
# ticks, recoil, self-inflicted costs and bane events alike. A future damage
# source cannot forget to report, because it cannot remove health without going
# through one of those two functions.

# Set the frame. Called at `_resolve`'s entry and at the out-of-resolve damage
# sites; `src_name` is for sources that are not a live unit any more.
func _dmg_frame(src: BattleUnit, label: String, src_name := "") -> void:
	_dmg_src = src
	_dmg_label = label
	_dmg_src_name = src_name


# BATCH HF — VOW OF SILENCE: "HE DEALS NO DAMAGE", READ OFF THIS FRAME. The frame
# is what the recap already reads to say who dealt a blow, and what the Weaver,
# the Leech and the Arbiter are paid off, so "no damage" here is "nothing the
# game credits to him lands" — his basic, a drafted card, a tick of a status he
# laid, Burning Ground — with no list of his sources to fall behind the next card
# he drafts. Called from `unit.take_hit` and `unit.take_tick_damage`, above
# everything either does, and it answers for ENEMIES only: damage to his own side
# (a health cost he pays, a blow that reflects onto him) is not damage he deals
# to anyone the vow is about, and the side test is also what keeps a frame left
# standing from an earlier action from ever silencing an enemy's blow on a hero.
# **BREAK DAMAGE IS NOT HERE**: it rides `take_hit`'s `pressure_add` and is its
# own word in this game ("Break damage (BD)"), so a Vow Cleric still Breaks.
func _deal_gate(victim: BattleUnit, amount: int) -> int:
	if amount <= 0 or not _vow_silences(victim):
		return amount
	if _readout != null:
		_readout.vow_refused_at_door(amount)
	_float_silent(victim)
	return 0


# BATCH IC §1c — THE VOW'S ONE WORD ON A BODY, floated by the gate at the two doors and by
# the strike loop for a blow it refused above the door (`refused`): one word, one colour.
func _float_silent(victim: BattleUnit) -> void:
	victim.float_text("SILENT", Color(0.85, 0.85, 0.75))


# BATCH IC §2 — WHAT A DOOR CALL WILL LAND, ASKED BEFORE IT IS MADE: the figure, or 0 when the
# vow refuses it under the frame standing now — the frame the door's gate will read. A site that
# prints or pays its own figure prints and pays this, so it cannot disagree with the door.
#
# BATCH KE §1 — AND ROOTBOUND's CUT, the door's second act on a figure: what lands on a Rootbound body whose warband stands is
# the figure less the cut (`BattleUnit.rootbound_landed`, the door's own arithmetic), so this answer stays the door's.
func _landed(victim: BattleUnit, amount: int) -> int:
	if amount > 0 and _vow_silences(victim):
		return 0
	return victim.rootbound_landed(amount) if victim != null else amount


# The vow's name, for a line that says it refused a blow.
func _vow_name() -> String:
	return String(Runes.config("vow_of_silence").get("name", ""))


# BATCH IA §1 — THE GATE'S ANSWER, WITH NOTHING DRAWN: does the frame credit a blow on
# `victim` to a hero who wears the vow? `_deal_gate` asks it at the two doors; a site
# that prints or pays a figure off its own blow asks it under the same frame, so what
# it prints and pays is the blow that LANDED — never the one it computed (the
# reflect's log line and Lifewell, HZ's ruling 6).
func _vow_silences(victim: BattleUnit) -> bool:
	if victim == null or victim.is_hero:
		return false
	var vs: BattleUnit = _dmg_src
	if vs == null or not is_instance_valid(vs):
		vs = _hero_named(_dmg_src_name) if _dmg_src_name != "" else null
	return vs != null and vs.is_hero and not vs.is_companion and vs != victim \
		and vs.rune_vow_of_silence > 0.0


# WHO A SOURCE IS, FOR THE RECAP — AND FOR AN ENEMY THAT IS ITS KIND, NEVER ITS
# INSTANCE. Three Shieldmasters must aggregate into one readable row rather than
# three, which is the difference between a recap and a transcript. `enemy_kind`
# is read rather than `unit_name` deliberately: the two happen to agree today
# because instances of a kind share a name, and keying on that agreement would
# make the aggregation an accident that the first uniquely-named enemy breaks.
func _taken_source(u: BattleUnit) -> String:
	if u == null or not is_instance_valid(u):
		return _dmg_src_name if _dmg_src_name != "" else "(unattributed)"
	if u.is_hero:
		if u.is_companion and u.pack_master != null and is_instance_valid(u.pack_master):
			return u.pack_master.unit_name
		return u.unit_name
	if u.enemy_kind != "":
		return Enemies.unit_name(u.enemy_kind)
	return u.unit_name


# BATCH BL §2 — the recap's three ledgers into the run tally, under the same
# rule as Batch Z's slice: the scene reloads between fights, so anything not
# banked here dies with it. Called from `_check_end`'s run branch and from the
# forfeit, and IDEMPOTENT — the slices are cleared as they are banked, so the
# two callers can never double-count the same battle.
#
# `tally_bank_final` runs LAST and takes this battle whole. It is overwritten
# every fight, so when the run ends it holds the final battle and nothing has to
# know which fight that was.
func _bank_run_ledgers() -> void:
	if sim:
		return
	for hero_name in _run_dealt:
		for ability in _run_dealt[hero_name]:
			Run.tally_dealt(hero_name, ability, _run_dealt[hero_name][ability])
	for hero_name in _run_taken:
		for source in _run_taken[hero_name]:
			Run.tally_taken(hero_name, source, _run_taken[hero_name][source])
	for kill in _run_kills:
		Run.tally_kill(kill)
	Run.tally_bank_final(_run_dealt, _run_taken, _run_taken_total, _run_kills)
	_run_dealt = {}
	_run_taken = {}
	_run_taken_total = {}
	_run_kills = []


# Break damage a hero sent at the meter — the pre-Constitution BD value,
# the same units ability text speaks in.
func _stat_bd(owner, amount: float) -> void:
	if not sim or amount <= 0.0:
		return
	var name := _contrib_name(owner)
	if name != "":
		_stat("bd_hero_" + name, amount)


# The prevented half of the same rule. Damage only — Devoutness cuts BREAK
# points, which are different units and are banked as `faith_break_cut` in
# `_on_unit_credit` rather than folded in here (a Break point added to a
# damage total would
# quietly inflate the contribution share, which sums damage + heal + prevented).
func _devout_prev(owner, cut: float, term: String) -> void:
	_prev(owner, cut)
	if sim and cut > 0.0:
		_stat("faith_prev_" + term, cut)


# BATCH BF §1 — THE ONE PLACE BREAK PREVENTED IS BOOKED, on `_devout_prev`'s
# pattern: the per-hero total and the per-term breakdown are written by the SAME
# call, so the parts can never disagree with the total. Before this batch only
# Devoutness had a home and the other five reducers had none — the Warden's
# whole THREAT lane and the Devout's own Bulwark capstone measured exactly
# nothing, which is how a build can look dead when only the instrument is.
#
# ITS UNITS ARE BREAK POINTS AND THEY STAY THERE. `bdprev_hero_` deliberately
# does NOT begin with `prev_hero_`, so `_stat` cannot rake it into `_b_slice`
# and thence into the damage-healing-prevented pool: adding a Break point to a
# hit point needs an exchange rate nobody can defend, and inventing one would
# bury a guess inside every measurement taken afterwards.
func _prev_bd(owner, cut: float, term: String) -> void:
	if not sim or cut <= 0.0:
		return
	var nm := _contrib_name(owner)
	if nm != "":
		_stat("bdprev_hero_" + nm, cut)
	_stat("bdprev_" + term, cut)


var _sfx_players: Array = []
var _sfx_idx := 0


func _build_sfx_pool() -> void:
	for i in 8:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_sfx_players.append(player)


# Slight random pitch variance keeps repeated sounds from feeling robotic.
func _sfx(sound: String, volume_db := -6.0, pitch := 1.0) -> void:
	if sim:
		return
	var player: AudioStreamPlayer = _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	player.stream = SFX[sound]
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch + randf_range(-0.05, 0.05), 0.1, 3.0)
	player.play()


func _shake() -> void:
	var tween := create_tween()
	for i in 4:
		tween.tween_property(self, "position", Vector2(randf_range(-8, 8), randf_range(-6, 6)), 0.05)
	tween.tween_property(self, "position", Vector2.ZERO, 0.05)


# ══ BATCH LB — RESOLVE: ONE POOL FOR THE HEROES, FILLED BY WHAT THEY PULL OFF, SPENT ON THREE MOVES ══════════════════════════
#
# The designer's word (4 December): the heroes' answer to the warband's Malice. It fills by `RESOLVE_PER_KILL` when a body of the
# warband falls, whoever dealt it (`_on_unit_died`, beside Malice's kill term); by `RESOLVE_PER_BREAK` when one is Broken
# (`_on_unit_broke`, which `unit.take_hit` calls on its one Break line); and by `RESOLVE_PER_PERFECT` for a Perfect press — a
# hero's cast graded Perfect (`_player_turn`, the bar's or the bot's roll) and a Perfect defensive brace (`_defensive_brace`). It
# holds `RESOLVE_CAP`; what the cap refuses is counted as wasted.
#
# **IT IS THE FIGHT's**, as Malice is: a battle var, empty at every opening, and a quit fight restarts it empty — nothing rides
# the save, so no key and no version.
#
# **A CALL IS FREE BESIDE THE HERO's ACTION, ONE A TURN** (`resolve_used`, reset where `item_used` is) — the items' shape: the
# hero calls from the action bar's Resolve button before acting, and the bar comes back. Three moves, each through
# `_resolve_call`, the one door the button and the bot both use, and `_resolve_refusal` the one answer to *can it be called*:
#   STAND TOGETHER — every standing hero takes `RESOLVE_STAND_CUT` less from blows for `RESOLVE_STAND_TURNS` turns
#     (`stand_together`, read in the strike loop beside Shielded, the Regalia's figure), for `RESOLVE_STAND_PRICE`.
#   PRESS ON — every standing hero's next turn comes `RESOLVE_PRESS_SWING` of a basic swing sooner, in its own speed, never before
#     now; the caller's next turn is set by its action, so its pull is owed and paid after it (`_resolve_press_settle`), for
#     `RESOLVE_PRESS_PRICE`.
#   RISE AGAIN — a fallen hero stands up at `RESOLVE_RISE_PCT` of its maximum health, its turn a basic swing after the caller's (the
#     Revive Potion's line), once a fight, for `RESOLVE_RISE_PRICE`. The designer named it *Second Wind*; the Holy's card holds
#     that name.
# The moves reach the four (`heroes`), never a companion: a companion has no turn of its own, and the words say hero.
const RESOLVE_CAP := 150
const RESOLVE_PER_KILL := 25
const RESOLVE_PER_BREAK := 25
const RESOLVE_PER_PERFECT := 10
const RESOLVE_STAND_CUT := 0.25
const RESOLVE_STAND_TURNS := 3
const RESOLVE_STAND_PRICE := 40
const RESOLVE_PRESS_SWING := 0.5
const RESOLVE_PRESS_PRICE := 30
const RESOLVE_RISE_PCT := 0.40
const RESOLVE_RISE_PRICE := 90
const RESOLVE_MOVES := ["stand", "press", "rise"]
const RESOLVE_NAMES := {"stand": "Stand Together", "press": "Press On", "rise": "Rise Again"}
# The bot's POLICY, not a rule: it calls Stand Together while no hero holds it and one standing is below this share of its health.
const RESOLVE_BOT_HURT := 0.5
var resolve := 0
# What the pool did this fight: points it was given, took, let fall at the cap and spent; and each move's calls.
var resolve_ledger := {"generated": 0, "banked": 0, "wasted": 0, "spent": 0}
var resolve_calls := {"stand": 0, "press": 0, "rise": 0}
var resolve_used := false       # the acting hero has called one this turn
var _resolve_rose := false      # Rise Again, once a fight
var _resolve_press_owed := 0.0  # the caller's own Press On pull, paid once its action has set its next turn
# BATCH LV — BREAKING TIDE's cut on the hero whose turn it is: his next turn is not set yet, so it is owed and paid as the next
# unit is chosen (`_tide_settle`). 1.0 owes nothing.
var _tide_unit: BattleUnit = null
var _tide_mult := 1.0
# BATCH LV — whose blow is resolving (`_resolve`, put back as each ends, so a counter inside a blow is its own): what tells an
# attack from a tick for Sanctified Ward. And the Tarred bodies this cast has lit already, one Burn each a cast.
var _blow_by: BattleUnit = null
# feat/butcher-core — the blow resolving answers an enemy's (a counter), told from a free recast of a hero's own card, which
# `is_counter` marks too: a counter resolves inside a blow of the other side (`_blow_by`'s outer value). Put back with it.
var _blow_answers := false
var _tar_lit: Array = []


func _resolve_price(move: String) -> int:
	match move:
		"stand":
			return RESOLVE_STAND_PRICE
		"press":
			return RESOLVE_PRESS_PRICE
		"rise":
			return RESOLVE_RISE_PRICE
	return 0


# Why `u` cannot call `move` now, or "" when it can — the one answer the button, the picker and the bot ask.
func _resolve_refusal(u: BattleUnit, move: String) -> String:
	if u == null or u.dead or not u.is_hero or u.is_companion:
		return "Only a hero calls Resolve, on its own turn."
	if battle_over:
		return "The fight is over."
	if resolve_used:
		return "Already called this turn."
	if resolve < _resolve_price(move):
		return "Needs %d Resolve." % _resolve_price(move)
	match move:
		"stand":
			# A call that improves nothing is refused: every standing hero already holds it for as long as a call would lay it.
			var stand_gains := false
			for h in heroes:
				if h.dead:
					continue
				var st: Dictionary = h.get_status("stand_together")
				if st.is_empty() or BattleUnit.status_turns_left(st) < h.laid_turns(RESOLVE_STAND_TURNS):
					stand_gains = true
			if not stand_gains:
				return "Every hero already stands together."
		"rise":
			if _resolve_rose:
				return "Already called this fight."
			if not heroes.any(func(h): return h.dead):
				return "No hero has fallen."
	return ""


var _resolve_picker: PanelContainer = null


var _resolve_btns: Array = []
var _resolve_idx := -1


# ---------- the column behind the heroes' plates ----------
#
# **A pool the player cannot see is a pool the player cannot plan with.** Resolve is the heroes', not a hero's, so it stands on no
# plate. BATCH LM §2 (the designer: *"move the reslove bar to be behind the heros nameplates in batter to mirror the malice bar"*)
# — it is Malice's mirror: a column at the screen's left edge, behind the heroes' plates (they face right) and as tall as the four
# heroes' stack (never shorter than `MALICE_BAR_MIN_H`), its fill rising from the foot; RESOLVE and its count on one row above
# it, over the crest strip. The heroes' plates stand a column's width in from the edge to make the room (`HERO_PLATE_X`), as the
# warband's do (KI §1). A row and a bar above the plates from LB until LM. Its hover is the rule, every figure off its constant.
# A sim draws nothing.
const RESOLVE_BAR_X := 8.0
const RESOLVE_HEAD_H := 17.0      # a font-12 line
const RESOLVE_HEAD_Y := PLATE_TOP - 16.0 - 2.0 - RESOLVE_HEAD_H   # its foot 2 above the crest strip (`PLATE_TOP` less its 16)
const RESOLVE_BAR_INSET := MALICE_BAR_INSET
const RESOLVE_COLOR := Color(0.96, 0.78, 0.30)
const RESOLVE_FRAME_COLOR := Color(0.58, 0.45, 0.16)
var _resolve_strip: Node2D = null
var _resolve_fill_rect: ColorRect = null
var _resolve_track: ColorRect = null
var _resolve_count: Label = null
var _resolve_hover: Control = null
var _resolve_head_hover: Control = null
var _resolve_drawn := -1


# REFACTOR battle-resolve — THE SPECIALS' DISPATCH: each special `_resolve_special` resolves, to the function that holds
# its arm (`battle_specials_<pool>.gd`), in the order the arms stood in its old `match`. A special not listed has no arm.
const SPECIAL_ARMS := {
	"rally": &"_special_rally",
	"barrier": &"_special_barrier",
	"focus": &"_special_focus",
	"ashes": &"_special_ashes",
	"surge": &"_special_surge",
	"divine_shield": &"_special_divine_shield",
	"quickdraw": &"_special_quickdraw",
	"retaliate": &"_special_retaliate",
	"phoenix": &"_special_phoenix",
	"dawnbreak": &"_special_dawnbreak",
	"hymn": &"_special_hymn",
	"sanctuary": &"_special_sanctuary",
	"unity": &"_special_unity",
	"cons_ground": &"_special_cons_ground",
	"zeal": &"_special_zeal",
	"bulwark": &"_special_bulwark",
	"bewitch": &"_special_bewitch",
	"dark_pact": &"_special_dark_pact",
	"hysteria": &"_special_hysteria",
	"mana_shield": &"_special_mana_shield",
	"tripwire": &"_special_tripwire",
	"summon": &"_special_summon",
	"kill_command": &"_special_kill_command",
	"snare_trap": &"_special_snare_trap",
	"deadfall": &"_special_deadfall",
	"tar_pit": &"_special_tar_pit",
	"cinderfall": &"_special_cinderfall",
	"ember_debt": &"_special_ember_debt",
	"winters_toll": &"_special_winters_toll",
	"rimebinding": &"_special_rimebinding",
	"null_field": &"_special_null_field",
	"second_wind_holy": &"_special_second_wind_holy",
	"rite_of_return": &"_special_rite_of_return",
	"vow_suffering": &"_special_vow_suffering",
	"aegis_reversal": &"_special_aegis_reversal",
	"blight_well": &"_special_blight_well",
	"covenant_ash": &"_special_covenant_ash",
	"twin_hunt": &"_special_twin_hunt",
	"call_wilds": &"_special_call_wilds",
	"quarrys_mark": &"_special_quarrys_mark",
	"choking_smoke": &"_special_choking_smoke",
	"snare_line": &"_special_snare_line",
	"blood_offering": &"_special_blood_offering",
	"gut_rip": &"_special_gut_rip",
	"reckless_abandon": &"_special_reckless_abandon",
	"berserk": &"_special_berserk",
	"precision_strike": &"_special_precision_strike",
	"feint": &"_special_feint",
	"battle_poise": &"_special_battle_poise",
	"feigned_guard": &"_special_feigned_guard",
	"covering_guard": &"_special_covering_guard",
	"eye_of_storm": &"_special_eye_of_storm",
	"shield_slam": &"_special_shield_slam",
	"vendetta": &"_special_vendetta",
	"aegis_wall": &"_special_aegis_wall",
	"unslaked": &"_special_unslaked",
	"spite": &"_special_spite",
	"anvil": &"_special_anvil",
	"recompense": &"_special_recompense",
	"turn_the_blade": &"_special_turn_the_blade",
	"discipline": &"_special_discipline",
	"answering_steel": &"_special_answering_steel",
	"formless": &"_special_formless",
	"wheeling_cut": &"_special_wheeling_cut",
	"counter_time": &"_special_counter_time",
	"magic_barrier": &"_special_magic_barrier",
	"mirror_image": &"_special_mirror_image",
	"mana_well": &"_special_mana_well",
	"dispel": &"_special_dispel",
	"blink": &"_special_blink",
	"kit_heal": &"_special_kit_heal",
	"consecration": &"_special_consecration",
	"unburden": &"_special_unburden",
	"exhortation": &"_special_exhortation",
	"undying_vigil": &"_special_undying_vigil",
	"forsake": &"_special_forsake",
	"field_dressing": &"_special_field_dressing",
	"camouflage": &"_special_camouflage",
	"bola": &"_special_bola",
	"hunters_mark": &"_special_hunters_mark",
	"arcane_arrows": &"_special_arcane_arrows",
	"battle_trance": &"_special_battle_trance",
	"rally_ally": &"_special_rally_ally",
	"warcry": &"_special_warcry",
	"ironclad": &"_special_ironclad",
	"slow_burn": &"_special_slow_burn",
	"funeral_pyre": &"_special_funeral_pyre",
	"killing_frost": &"_special_killing_frost",
	"hoarfrost_armor": &"_special_hoarfrost_armor",
	"inner_arcane": &"_special_inner_arcane",
	"firedraw": &"_special_firedraw",
	"pyre_wake": &"_special_pyre_wake",
	"emberkeep": &"_special_emberkeep",
	"deep_winter": &"_special_deep_winter",
	"frostbind": &"_special_frostbind",
	"resonant_field": &"_special_resonant_field",
	"threshold": &"_special_threshold",
	"divine_presence": &"_special_divine_presence",
	"alms": &"_special_alms",
	"vespers": &"_special_vespers",
	"elevation": &"_special_elevation",
	"jubilee": &"_special_jubilee",
	"mantle": &"_special_mantle",
	"breaking_darkness": &"_special_breaking_darkness",
	"requiem": &"_special_requiem",
	"penance": &"_special_penance",
	"last_howl": &"_special_last_howl",
	"succession": &"_special_succession",
	"unleash": &"_special_unleash",
	"reacquire": &"_special_reacquire",
	"fault_line": &"_special_fault_line",
	"stalking_horse": &"_special_stalking_horse",
	"downwind": &"_special_downwind",
	"cull": &"_special_cull",
	"bear_brunt": &"_special_bear_brunt",
	"bring_it_down": &"_special_bring_it_down",
	"dug_in": &"_special_dug_in",
	"thick_hide": &"_special_thick_hide",
	"salve": &"_special_salve",
	"venom_coat": &"_special_venom_coat",
	"harvest": &"_special_harvest",
	"hold_breath": &"_special_hold_breath",
	"instinct": &"_special_instinct",
	"bestial": &"_special_bestial",
	"spirit_bond": &"_special_spirit_bond",
	"primal_surge": &"_special_primal_surge",
	"call_wild": &"_special_call_wild",
	"mark_hunt": &"_special_mark_hunt",
	"blood_price": &"_special_blood_price",
	"battle_shout": &"_special_battle_shout",
	"guard_change": &"_special_guard_change",
	"shield_block": &"_special_shield_block",
	"interpose": &"_special_interpose",
	"hold_the_line": &"_special_hold_the_line",
	"resurrection": &"_special_resurrection",
	"divine_wrath": &"_special_divine_wrath",
	"umbral_sigil": &"_special_umbral_sigil",
	"bodyguard": &"_special_bodyguard",
	"brace": &"_special_brace",
	"enrage": &"_special_enrage",
	"enemy_shield": &"_special_enemy_shield",
	"royal_edict": &"_special_royal_edict",
	"wild_growth": &"_special_wild_growth",
	"cleanse_allies": &"_special_cleanse_allies",
	"windup": &"_special_windup",
	"corpse_explosion": &"_special_corpse_explosion",
	"submerge": &"_special_submerge",
	"totem_pulse": &"_special_totem_pulse",
	"malice_raise": &"_special_malice_raise",
	"malice_rally": &"_special_malice_rally",
	"malice_entrench": &"_special_malice_entrench",
	"malice_overrun": &"_special_malice_overrun",
	"wildfire": &"_special_wildfire",
	"immolate": &"_special_immolate",
	"backdraft": &"_special_backdraft",
	"rime": &"_special_rime",
	"glacial_prison": &"_special_glacial_prison",
	"cryoclasm": &"_special_cryoclasm",
	"stabilize": &"_special_stabilize",
	"overcharge": &"_special_overcharge",
	"holy_heal": &"_special_holy_heal",
	"intercession": &"_special_intercession",
	"divine_plea": &"_special_divine_plea",
	"healing_wave": &"_special_healing_wave",
	"renewal": &"_special_renewal",
	"judgment_brand": &"_special_judgment_brand",
	"bloom": &"_special_bloom",
	"recant": &"_special_recant",
	"shared_grief": &"_special_shared_grief",
	"reprisal": &"_special_reprisal",
	"ordination": &"_special_ordination",
	"fortified_spirit": &"_special_fortified_spirit",
	"reliquary": &"_special_reliquary",
	"suffering": &"_special_suffering",
	"transference": &"_special_transference",
	"anointing": &"_special_anointing",
	"bloodbond": &"_special_bloodbond",
	"savage_sweep": &"_special_savage_sweep",
	"ghostpack": &"_special_ghostpack",
	"preparation": &"_special_preparation",
}


# REFACTOR battle-resolve — ONE CAST's SHARED LOCALS: `_resolve` makes one per call and hands it to each of its stages
# (`battle_cast.gd`), so the locals two stages share are one object, never dozens of parameters; a recursive call (a
# counter, an echo) makes its own. Each field is the local of the same name, with its type.
class ResolveCtx extends RefCounted:
	var attacker: BattleUnit
	var ab: Ability
	var target: BattleUnit
	var grade: String
	var is_counter: bool
	var def_perfect: bool
	var hf_clarity_mult: float
	var hf_profligate_mult: float
	var io_paid: int
	var bo_dump: bool
	var bo_spent: int
	var echo_now: bool
	var echo_saved: Dictionary
	var volley_saved: Dictionary
	var od_n: int
	var dmg_mult: float
	var pr_mult: float
	var is_perfect: bool
	var lunge_origin: Vector2
	var walked: bool
	var grade_tag: String
	var strike_targets: Array
	var total_hits: int
	var seek_bodies: Array
	var seek_from: int
	var calib_missing: int
	var total_dealt: int
	var kj_braced: Array
	var enemies_struck: int
	var struck_before: BattleUnit
	var _spread_struck: Dictionary
	var any_crit: bool
	var pity_landed: bool
	var pity_crit: bool
	var crit_mass_trips: int
	var exhort_mult: float
	var opening_mult: float
	var butchers_paid: bool
	var hit_i: int
	var bled_heroes: Array = []  # feat/mender-core — each hero this enemy's attack took health from, once


# ══ feat/fight-modifiers — THE DOORS EVERY PART OF THE BATTLE SCRIPT ASKS ════════════════════════════════════════════
# `FightMods` (scripts/fight_mods.gd) holds the kinds and the scopes. These are asked from files below `battle_scene.gd` in
# the chain; the rest of the battle's doors stand at the foot of `battle_scene.gd`.
func _fm_load() -> void:
	if _fm_loaded:
		return
	_fm_loaded = true
	_fight_mods = FightMods.for_fight(Run) if Run.active else []
	# feat/event-oath-stone — the oath's watch takes the counts as the fight begins (a resumed fight keeps its own).
	if Run.active:
		Oaths.fight_open(Run)


# hero_damage `against: "elite"` (the Stranger's Thread): a blow from `attacker` at an enemy of the elite role pays the
# share `_apply_fight_mods` laid on that hero; every other blow, 1.0.
func _fm_against_mult(attacker: BattleUnit, target: BattleUnit) -> float:
	if _fm_elite_dmg.is_empty() or attacker == null or target == null or target.is_hero \
			or not _fm_elite_dmg.has(attacker) or not Enemies.roles(target.enemy_kind).has("elite"):
		return 1.0
	return 1.0 + float(_fm_elite_dmg[attacker])


func _fm_hidden_now(h: BattleUnit) -> bool:
	return h != null and _fm_hidden.has(h)


# The heroes' side an enemy may aim at: a hidden hero is left out — unless that would leave nothing, since a hero
# standing alone cannot hide.
func _fm_aimable(side: Array) -> Array:
	if _fm_hidden.is_empty():
		return side
	var out: Array = side.filter(func(h): return not _fm_hidden_now(h))
	return side if out.is_empty() else out


# spend_lock: a spend declared for a turn `ticks_ahead` of the body's own turns away is refused while that turn is one of
# its first N.
func _fm_spend_locked(u: BattleUnit, ticks_ahead := 1) -> bool:
	return _fm_spend_lock.has(u) and int(_fm_body_turns.get(u, 0)) + maxi(ticks_ahead, 1) <= int(_fm_spend_lock[u])


# The fight's end, booked once (`_check_end`): the run's tracking, and the modifiers that were for this fight alone spent.
func _fm_close() -> void:
	if _fm_closed or not Run.active:
		return
	_fm_closed = true
	Run.track_fight(_turns_taken, _fm_heroes_fell)
	FightMods.spend(Run, _fight_mods)
