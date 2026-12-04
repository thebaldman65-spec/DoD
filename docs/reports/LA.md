# Batch LA — the Overrun, the Warband's Fourth Spend

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KZ landed (`c3d579d`), its closing question was *"Shall I start the
design pass for the next core system?"*, and the designer answered *"Yes, next system"*. The design pass read the state's queue
(the WHERE's *Next*: THE LADDER's C or C+D, GU's two prices and the Overrun, each ruled elsewhere; GU's are prices, parked by the
deferral) and took the Overrun: the warband's fourth Malice spend, ruled at JK (its RULINGS OWED 1, accepted at JL §0) and held
unbuilt since. It put two questions, three options each. The designer took **Elites and zone bosses (Recommended)**: *"Eight
callers can use it on top of the spend they already have. The four elites are the Antlered Huntmaster, Orc Chief, Rimeclad
Warlord and Drowned Thane; the four zone bosses are the Withered Warden, Ash-Wrought Tyrant, Icewrought Titan and Bone Shepherd.
Once one of the caller's own warband has fallen, it can buy the Overrun once a fight, at no cost to its action. The zone's own
small body joins at the back of the turn order in the fallen one's place, as strong as any body in that fight: a Thornling, Orc
Whelp, Frostbitten Thrall or Grave Husk. The fallen one is gone for good and can't be Raised. The new body's death counts like
any other."* — and **Flat 90 (Recommended)**: *"Always 90 Malice. That is the Orc Whelp's base health and the figure the
original JK brief's arithmetic used. A flat price, like Rally's 40 and Entrench's 30."* (`RECORD_LA.md` in LA's work folder,
verbatim, with each question as put). Balance stays parked by the designer's word at KR (*"dont worry about balancing ,we need
to get all the core systems in before we do any balancing"*): the 90 is the designer's and provisional, and nothing else is
priced. LA declares **Lane A**: game code, a new gate.

**THE VERDICT: DONE — THE OVERRUN, THE WARBAND's FOURTH MALICE SPEND, BUILT AS THE DESIGNER's *ELITES AND ZONE BOSSES* AND *FLAT 90* ON THE
DESIGNER's *YES, NEXT SYSTEM*: ONCE A BODY OF ITS OWN WARBAND HAS FALLEN, EACH OF THE FOUR ELITES AND THE FOUR ZONE BOSSES MAY BUY
IT ONCE A FIGHT FOR 90 MALICE, FREE BESIDE ITS ACTION, AND ITS ZONE's SMALL BODY JOINS IN THE FALLEN ONE's PLACE AT THE BACK OF THE
TURN ORDER, AS STRONG AS THE SAME BODY AT THE OPENING BY ONE FUNCTION BOTH CALL; THE FALLEN BODY IS GONE FOR GOOD, AND THE NEW ONE's
DEATH COUNTS AS ANY.** **THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 857 / 0 OVER ITS 209 RECORDED TARGETS, EVERY
LINE OF ITS PREDICTION AND OF THE READ-BACK's HELD AND EVERY STEP OF LANE A's FLOOR RUN (§4); BALANCE WAITS, THE DESIGNER's WORD:
NO FIGURE WAS CHOSEN BUT THE DESIGNER's 90. NO QUESTION IS PUT; SIX READINGS STAND FOR THE DESIGNER TO CONFIRM.**
- **The Overrun, built** (§1): eight callers, one move on each list, one door (`_overrun_join`) beside the opening's, and the
  opening's per-body work factored into one function both call (`_field_enemy`), so the called body is as strong as the
  opening's by construction. No figure is new but the designer's 90.
- **The sim tests the code** (§2): four callers, 20 fights each on a clone of the candidate: no script error; 11 Overruns bought (the Orc Chief 3, the Bone
Shepherd 4, the Withered Warden 4, the Rimeclad Warlord none), no refusal, the Shepherd's Raises 13 beside its 4 Overruns.
- **The room**: LA wrote 6,790 B to `docs/state.md` (its RULINGS OWED, FOUND AT LA, the Overrun's bullet, the WHERE and the rows) and archived
four closed matters and three whole blocks, 7,258 B (§3); the state closes at 524,347 B, 468 B under KZ's close and 7.94 KiB
under its ceiling, above the 6 KiB margin.
- **What it does not do**: no figure moved and no sim figure on record was re-taken; the Hollow Crown, the end boss, holds no
  Overrun (the answer named the four zone bosses); a Rally or an Entrench already running is not laid on a called body.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`c3d579d`) before any edit (`report/premises.md`, P1–P11, in LA's work folder), with the rows the blocks' reader
settled.

| | The record said | At source | Taken |
|---|---|---|---|
| P1 | The Overrun is the warband's fourth spend, ruled at JK and not built; the JK brief: *a whelp joins the warband at the back of the order*, priced at the whelp's health | **Holds**: the state's spends block (*There is no Overrun*), `docs/combat-rules.md`'s intent block, `design-notes.md` (*Why no Overrun*), the changelog's JK entry and `battle.gd`'s JK §1 header all say none | Built; the state, the combat rules and the JK §1 header now say what is built, and LA's changelog entry and design note stand above JK's dated ones |
| P2 | No summon path for the warband | **Holds**: the only writer of `enemies` is `_spawn_units` (`check_jk` §1's census of adders); a companion joins off the order; a Raise and a Resurrection stand a fallen body back up | One new door, `_overrun_join`; `check_jk` §1 repaired to intent (two doors, the eight holders, the record built) |
| P3 | Three spends, each a move on its kind's list, bought free beside the body's action | **Holds**: `MALICE_SPENDS`; `_warband_spend` (Raise, Rally, Entrench) asked by `_declare_intent`, riding `intent.spend`; `_warband_free_spend` buys it first on the body's turn; `_resolve_special` pays | `malice_overrun` the fourth, after the Raise and before the Rally |
| P4 | The four elites hold a Rally; the four zone bosses a spend | **Holds**: Rally on the four elites and the Ash-Wrought Tyrant; Entrench on the Withered Warden and the Icewrought Titan (and the Hollow Crown); Raise on the Bone Shepherd | The Overrun beside each on the eight lists |
| P5 | The zone's own small body: Thornling, Orc Whelp, Frostbitten Thrall, Grave Husk | **Holds**: each is a power-1 skirmisher of its roster (roster 1, 2, 4, 6), the one of least health — roster 2's Orc Whelp over the Orc Raider — and each caller carries its zone's roster tag | `OVERRUN_KINDS`, read off the caller's roster (`Enemies.rosters_of`) |
| P6 | *as strong as any body in that fight* | **Holds as a mechanism**: `_spawn_units` scales each body by the zone, the slot and the stage, then the bargain's stamp, the runes' two flags and the passives | The per-body work factored into `_field_enemy`, which the opening and the door both call; the stamps laid on the called body (reading 5) |
| P7 | *at the back of the turn order* | **Holds as a reading**: the order is each unit's `next_time` | After the latest unit waiting (reading 6) |
| P8 | *in the fallen one's place … gone for good and can't be Raised* | **A choice the answer makes**: a fallen body stays in `enemies`, and the plates, adjacency and `_raise_holds` all walk it | The index, spot and plate taken; the fallen node hidden, kept and out of `enemies` (reading 2) |
| P9 | *The new body's death counts like any other* | **Holds**: `_on_unit_died` is the one death door and fills the pool by `MALICE_PER_KILL` | Nothing special-cased |
| P10 | *once a fight, at no cost to its action* | **Holds as a shape**: a spend is free beside its action since JL §1; *once a fight* is the Raise's shape | `_overrun_called`, per caller (reading 4); the move carries no cooldown |
| P11 | Price 90 flat, against a cap of 150 | **Holds**: `MALICE_CAP` 150; Rally 40, Entrench 30 flat | `MALICE_OVERRUN_PRICE := 90`, read by `_spend_price` and every text |

## §1 — THE OVERRUN

**What a player sees**: in an elite fight or a zone boss's, once a body of the warband has fallen and the pool holds 90 Malice
beside the caller's own action, the caller declares an Overrun beside that action. On its turn it buys it first, free: the
fallen body is gone, and its zone's small body — a Thornling, an Orc Whelp, a Frostbitten Thrall or a Grave Husk — stands in its
spot with its own plate, floats OVERRUN, and shows its own declaration at once. The pool drops by 90. The log says *"Orc Chief:
Overrun — Orc Whelp joins the warband in Orc Whelp's place, at the back of the order — 90 Malice"*. Its first turn comes after
every unit already waiting. It is as strong as the same kind fielded at the opening, the fight's bargain included. When it dies,
the pool fills as for any body. A caller calls once a fight.

**How**:
- **The opening's per-body work, one function** (`_field_enemy`): the zone's and the slot's scaling, the stage's, the tint and the
  setup — lifted out of `_spawn_units` unchanged, so the opening calls it once a body and the door calls it once. A copy of the
  arithmetic would drift the day either moved.
- **The move**: `malice_overrun` on the eight lists (`data/enemies.json`), cast on its own side (`"target": "ally"`), dealing
  nothing, cooling not at all; its price `MALICE_OVERRUN_PRICE` (90) through `_spend_price`; `OVERRUN_KINDS` maps the four rosters to
  their bodies, read off the caller's roster tag (`Enemies.rosters_of`).
- **The policy** (`_warband_spend`): after the Raise and before the Rally — a caller that has not called this fight, while no
  Overrun is declared, names the fallen body of least maximum health that no declared Raise or Overrun reaches for
  (`_fallen_spoken_for`, which the Raise asks too), and only where the pool pays it beside the action's own reserve.
- **The door** (`_overrun_join`): the called body takes the fallen body's index in `enemies`, its spot and its plate; the fallen
  node leaves the field (`leave_field`: hidden, kept) and leaves `enemies`, so no Raise, pick, neighbour or loop finds it; the
  stack is laid again, the pool's strip redrawn, the standing bodies' click zones fitted again; the bargain stamped, the runes'
  two flags copied off the replaced body, Rootbound asked again, the passives refreshed; its `next_time` past the latest unit
  waiting, under Outpaced the next span, and under Ambushed not held back as the heroes are; it declares at once.
- **The arm** (`_resolve_special`): refuses with a log where the caller has called, no body holds, or it has no zone body;
  else joins and, if a body joined, pays.

**Held by `check_la`** (new, 41 checks in six sections): §1 the eight holders and the rule `check_jk` states, each calling its
roster's power-1 kind, the move's shape, the price; §2 the price flat on every body, the policy on boards with no body down, a
point short, two bodies down, beside a declared Overrun, after a call, the Shepherd's Raise first, and the two never on one body;
§3 the door driven — the index, spot and plate, as strong as the opening's whelp (bargain and glass too), after every unit
waiting, declared at once, paid once, the fallen body out of every reach; §4 its death fills the pool, no second call, a forged
one refused unpaid, and under Outpaced still after every unit waiting with the runes' two flags; §5 one card on all eight, the
hover and the state and master document off the constant; §6 the player's files. **What it does not drive**: Rootbound's
question (the one `_sync_rootbound` every door asks) and the strip redraw (a screen element no headless drive reads) — the door
calls both.

## §2 — THE SIM, A CODE TEST

**The sim tests the code and reads no figure** (KA's word; balance parked at KR). `tools/sim_la.sh` in LA's work folder runs four
arms on `lanes/sk`, a clone of the candidate, the battle log on (`DOD_SIM_DEBUG=1`, which moves no die): each caller fought with
its own zone's fodder, so a body of its warband falls and the pool can reach 90.

| Arm | Board | Fights | Overruns | Refused | Raises | Errors |
|---|---|---|---|---|---|---|
| chief | Orc Chief, two Orc Raiders, an Orc Whelp | 20 | 3 | 0 | — | 0 |
| warlord | Rimeclad Warlord, two Frostbitten Thralls | 20 | 0 | 0 | — | 0 |
| shepherd | Bone Shepherd, two Grave Husks | 20 | 4 | 0 | 13 | 0 |
| warden | Withered Warden, two Thornlings | 20 | 4 | 0 | — | 0 |

The Overruns, refusals and errors are the tool's own counts (`logs/sim2.out`); the Raises are counted off
`logs/sim2/shepherd.log` (*stands back up*), because the tool's first pattern missed the Raise's words and `sim2.out` prints
*raised=0* — the pattern was mended after (`tools/sim_la.sh`, 10:14:56).

**What it shows**: each Overrun bought on the caller's turn before its action, the log naming the body that joins and the 90 paid;
the called body acting on in its fight as any body of the warband; the Bone Shepherd's Raise asked first (13 Raises beside its 4
Overruns). That a called body's death fills the pool, and that no Raise and no Overrun reach for one body, `check_la` §2 and §4
drive. The first run, one fight an arm (`logs/sim1/`), met no Overrun: one fight is too short
for the pool to reach 90 beside a fallen body — the Warden's last 100 went to Wild Growth, the action's own reserve, which the
policy asks first.

**What it does not show**: the Rimeclad Warlord met none in 20 — Mocked twenty times (a taunt keeps a body from buying, JL §1),
and, a reading the log cannot confirm (it prints no pool), its pool likely under 90 beside its action when a Thrall fell (it
rallied, at 40, four times); `check_la` §1 and §2 hold its move and its policy. Outpaced and the runes' flags — `check_la` §4
drives them; of two callers in one warband, §2 drives a second held off while another's is declared, and that a second calls
once the first's is bought is the policy's code, not driven. **No figure is read**: how often a caller pays 90 is
the designer's, once balancing opens.

## §3 — WHAT ELSE MOVED

**The gates that held three spends, or no Overrun, or the opening as the one door a body joins by — each repaired to intent,
its reason beside it** (each gate has an arm that puts HEAD's own copy back and reds against LA's code on the words its repair
answers, and the picks census an arm that puts HEAD's rows back, §4):
- **`check_jk` §1** (C06): JK asked that no body join once a fight had opened, as the record of a spend not yet built. Built, the
  question is the rule's: a body joins at two doors only, the opening's and the Overrun's. **Its census of adders read appends
  only and was blind to a write into a place (`enemies[idx] = u`), the Overrun's own** — the blocks' reader's first pass found
  it (M4), and the census was widened in the edit script before the first build; HEAD's copy passes LA's door (the control H1),
  and a third door reds the widened one (K2). The kinds holding an Overrun are
  the rule's (`la_ruled_overrun`, which `check_la` reads), `ruled_spends` gives each kind KJ's spends and the Overrun where the
  answer puts one, and the record says it is built (`OVERRUN_RECORD`).
- **`check_jl` §1, §4**: the same rule read off `check_jk`; the kept JK table sets the Overrun aside as a kind added since; its
  free-turn drive marks the Chief as having called, so the board that lays a body down still drives the Rally it asks about.
- **`check_jq` §5**: Malice goes out at one call more, the Overrun's arm — a spend the warband buys.
- **`check_js` §3**: the Titan holds one spend of its own, and the Overrun beside it.
- **`check_jx` §1, §3** and **`check_jw` §2**: the stage's multipliers are read where every body is fielded now (`_field_enemy`);
  the Bone Shepherd's kit is JX's and JW's four and the Overrun last.
- **`check_ij` §3**: the node scaling's two zone-tier pins read in `_field_enemy`.
- **`docs/reports/JW-picks.tsv`** (`check_jw` §4): the battle's lines that name the warband, re-derived against HEAD — 2 rows gone,
  10 added, each classed; none chooses a standing body for a blow (the control H8: HEAD's rows put back, §4 reds on both).
- **`check_kg` and `check_kh`'s rows** (95 → 101, 159 → 163, both green): the Warlord's, the Thane's and the Huntmaster's lists
  are one move longer, and each move is read against the Chief's, three ways and four (the first pre-run found the rise).

**The documents**: `docs/master.html` (the pool buys four things; the Overrun's paragraph, the policy's sentence, the stamp);
`docs/changelog.html` (LA's entry, newest first); `docs/design-notes.md` (why one function, why the Raise first and the lesser
body, why flat); `docs/combat-rules.md` (the intent block: the Overrun on the eight lists, its price, what the buy asks again, and
the door in place of *there is no Overrun*); `CLAUDE.md` (the warband's own-side casts name the Overrun); `docs/state.md` (LA's
RULINGS OWED and FOUND AT LA with their rows, KZ's row, the spends block — four, the sentence, the policy, the holders and the
Overrun's bullet in place of *There is no Overrun* — the supersession, TO WATCH, the look-list, the stages' pointer, FOUND AT
JL's dead-key count, and the WHERE); `docs/reports/LA-routing.md`.

**The comments a body joining made false** (none read by a gate): `check_jk`'s *every spend cools* (now *every spend with a
worth*: the Overrun carries none — the close-read's L1, mended in the state at the close-read and in the gate at the fresh
reader's M3), `check_kj`'s *an elite exactly one* (of the three; the blocks' reader's L5, mended at the fresh reader's M4),
Heads Down's count of the moves that cost nothing (eight Overruns, each free), and five the blocks' reader found — the plates' stack, the target zones' fit, the runes' stamp (*a body
joins the enemy side after this pass only by an Overrun*), Rootbound's doors (the join is one), and the spends' header (four
since LA).

**The instruments' records**: `run_battery.sh` runs `check_la`; `baselines.json` carries its row (41) and `check_parse` 285 → 286;
`pin-manifest.json` regenerated. **The archive** (`DoD-archive/state-archive.md`, under *ARCHIVED AT LA*, the newest cut first): four closed matters — KJ's struck
9.–11., GW's fourth item, GP's second and FIVE MORE THINGS FH FOUND's pin-manifest item, each word for word with what closed it
and its row's words taken out with it — and three whole blocks, KM's, KL's and KK's RULINGS OWED, every reading in them taken and
the designer's to reverse from the archive: 7,258 B, the close-read's census (its four High candidates, and the three blocks it
recommended for the aim). The index rows of the seven blocks a matter left are re-worded, re-stamped or struck (`docs/reports/LA-routing.md`).

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time (`PROGRESS.md`
and the files' own times; where they part, both are given) — the steps that ran beside one another or more than once (the readers, the
chain, the controls, the sim, the literal sweeps, the pre-runs) are dated, not ordered:
- **The design pass**, in conversation after KZ landed: the state's queue read, the Overrun taken, two questions and three options
  each; the designer took *Elites and zone bosses* and *Flat 90*. `RECORD_LA.md` (09:07:25; `PROGRESS.md`'s *LA opened* 09:07:12) holds both answers verbatim, with the
  question each answered.
- **The push check**: `origin/class-merge` at `c3d579d`, local HEAD, no tracked change, at 09:07:52 (`push_open.txt`); and again before the landing, after the run of record and its read-back: the same, at 13:56:02 (`push_close.txt`).
- **The readings at the open** (09:07:55, `tools/readings_la.sh open`): the player's 90 files by md5; 624 user-data folders; the
  boot time. The player's folder is read only for those md5s and that count: nothing written or launched there.
- **The routing of record before any edit** (`docs/reports/LA-routing.md`): the subjects (`report/subjects.md`, 09:08:24),
  `route.py` on HEAD's state, the cut (`route/route_cut.md`, 09:08:36).
- **The premises at source** (`report/premises.md`, P1–P11, 09:10:58) and the plan (`report/plan.md`, 09:10:58).
- **The blocks' reader** (briefed 09:11:25; `report/blocks_reader.md.arrived` 09:40:08 and `blocks_reader.final.md.arrived`
  09:58:24): its first pass **15 HIGH, 7 MEDIUM, 7 LOW** on the plan, each mended in the edit scripts, carried to FOUND AT LA
  (M7) or taken into the pre-run as a caution (M6, L4) — but for L5's `check_kj` header, *an elite exactly one*, left until the
  fresh reader's M4 mended it; its final pass on the mended scripts **1 HIGH, 3 MEDIUM, 8 LOW** — H1 the caller's own coming turn
  (reading 6), M1 one a caller, M2 the room (the close-read's archive census), M3 the live-fight gates in the pre-run; L1, L3–L5
  and L8 mended, L6 the sim's own count, L7 the plan's text — and L2, the Ambushed exception master and the combat rules lacked,
  left until the fresh reader's M5 mended it. **Its reply came before any lane edit** (the first, b1's first build, 10:00:34 to 10:00:45): Lane
  A's order kept.
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_la.py`, `docs_la.py`, `gates_la.py`, `state_la.py`
  with `archive_la.json`, `fill_la.py`, `where_la.md`, `rulings_la.md`, `next_la.md`, `found_la.md`; `check_la.src` converted to
  `check_la.gd`; the routing's `tools/routing_la.py`; each kept as it stood before a fold — `.pre-br`, `.pre-close`), every anchor
  asserted once, the tree built fresh from a clean clone each time (`tools/build_la.sh`, the documents before the instruments:
  builds at 10:00:45; 10:05:30, the two parse errors; 10:12:18, `check_la` §2's board; 10:16:28, the new text's reader's fold and
  the `check_la` row; 10:26:41, the close-read's fold and the archive; 10:59:21, the first pre-run's mends and the fresh reader's
  (`logs/build6.predict` 10:59:11)); the landing behind the hash guard.
- **A new gate**: `check_la`, 41 checks in six sections; `run_battery.sh` and `baselines.json` (its row; `check_parse` 285 → 286)
  carry it. Its standalone runs (`tools/gates1_la.sh`, with the gate-file gates beside it): on the first build `check_parse` found
  two parse errors (10:05:12), so `check_la` did not run; 41 / 1 at 10:09:10 — §2's board could not hold a declared Raise's reserve
  and the price side by side (the board's fault: the Shepherd's Raise set aside 40% of a Raider's health); 41 / 0 at 10:12:32 and
  10:17:08, the board's bodies at 60 and 40 health, the free Malice printed (126).
- **The literal sweep** on the dry tree (`logs/litsweep_dry2.out`, 09:54:45, before the first prediction): 31,897 literals over
  21 files, **LOST 10**, each read against another file — the WHERE's KZ words, `check_jx`'s `_spawn_units` read, `check_jk`'s old
  record, now an absence its repair asserts. Again on build 5 (`logs/litsweep_b5.tsv`, 10:32:08): 31,900 literals over 23 files,
  **LOST 18** — seven from the archived KK, KL and KM blocks, one from FH's archived item, five from the WHERE's KZ line LA
  rewrote, four from the repaired gates' own text, and *There is no Overrun*; none read from the file that lost it — `check_kz`'s, `check_ku`'s, `check_jp`'s and `check_js`'s from the glossary, the status list and
  `battle.gd`; `check_ij`'s and `check_iq`'s *for 4 turns* from card text; `check_it`'s *var x* from a comment.
- **The controls** (`tools/ctl_la.py`, each arm on its own clone, its FAIL lines read against the words it names;
  `logs/ctl1.predict` 10:12:50, `logs/ctl1.out` 10:15:58): **19 of 20 bit** — L1–L12 on `check_la`, K1 on `check_jk`'s record, H2–H7
  HEAD's own copies of `check_jl`, `check_jq`, `check_js`, `check_jx`, `check_jw` and `check_ij` against LA's code. **H1 did not
  bite on its want**: the want was HEAD's door message, which HEAD's census — reading appends only, blind to LA's write into a
  place (the blocks' reader's M4, the census already widened in the edit script) — never prints; H1's wants were corrected to
  four of the five words HEAD's copy reds on (its kept table's FAIL stands beside them), and K2 (a third door, against the widened
  census) was added. `logs/ctl2.out`
  (10:16:55): H1 and K2 bit — **21 of 21**. The third (`logs/ctl3.out`, 11:06:09) ran all twenty-two on clones of build 6, the tree the run read — **22 of 22**, every anchor found once (below).
- **The sim** (`logs/sim2.predict` 10:13:20; `logs/sim1.out` 10:13:02, `logs/sim2.out` 10:13:48, `lanes/sk` a clone of the
  candidate): §2's reading.
- **The new text's reader** (`report/new_text_reader.md.arrived`, 10:15:17, on `lanes/read1`, a clone of the first build):
  **0 HIGH, 2 MEDIUM, 7 LOW**, each tested at source and true — M1 no death fits the click zones again, mended in the door's
  comment; M2 the archive owed, taken at the close-read; L1–L6 mended in the edit scripts; L7 done.
- **The close-read** (`report/close_read.md.arrived`, 10:23:17, with the archive census): **0 HIGH, 0 MEDIUM, 1 LOW** — *every spend
  cools*, false for the Overrun, mended in `state_la.py`, and in `check_jk`'s own words at the fresh reader's M3; every figure checked; 14 archive candidates (High 4, Medium 4, Low 6),
  of which the four High and three whole blocks were taken (§3).
- **The positional chain** on build 5 (`tools/pos_select.py` → window → hunks → strict → seq → width, 10:27:20 to 10:27:56): 489
  reads selected, 343 for the readers — 235 to read, 98 population reads, 10 fixed widths.
- **The positional readers** (`report/briefs/pos_a.md` and `pos_b.md` 10:28:36, the player's folder off limits in each; 172 and
  171 reads of `lanes/read2`, a frozen copy of build 5, each read emulated against both trees; B's reply
  `route/positional_la_b.tsv` 10:43:48, A's `route/positional_la_a.tsv` 10:46:54, `.arrived` kept): **nothing off its subject and
  nothing unported** — A 84 standing, 72 shifted by LA's lines, 16 landing in place on LA's own text (the stamp, the newest cut and
  entry, the windows the Overrun's arm and `_field_enemy` join); B 80, 65 and 26. Each named the reads that hold today and would
  break on a small further change: `check_is` §5's spends index row at 396 B of its 400 (measured: `docs/state.md`'s row, and
  `check_is`'s `> 400`), `check_gw` §2 at its ceiling of 96, three fixed-width windows with 9, 26 and 250 characters to spare, and
  the runtime log reads, which hold because `Gate.spawn`'s board fields no caller — none red, none LA's to repair.
- **The first pre-run** (`logs/PREDICT_P1.md` 10:34:35; `logs/p1/`, 180 targets — KZ's 179 and `check_la` — on three clones of
  build 5, 10:34:38 to 10:57:02): no SCRIPT ERROR or Parse Error in 180 logs; 154 counts read against their rows
  (`tools/rows_la.py`) and the 26 tallies the summary cannot read read by hand, each at its row — **but three**: the carried red
  word for word (`check_gj` 70 / 1, *the card says +166 gold and the purse moved 186*), as predicted; **`test_batch_as` 273 / 1**,
  §0 *every next_time divisor is effective_speed() (1 are not)* — the door's Outpaced line held `next_time` and a `/` on one line,
  which the sweep reads as a speed division: the span moved into a local, `next_span`, as the game's own Outpaced reader computes
  its spans (L5's anchor moved with it); and **`check_kg` 101 and `check_kh` 163, risen from 95 and 159 and green** — each elite
  patterned on the Orc Chief holds one move more, read three ways and four against the Chief's: both rows moved, with their reason.
  The prediction named neither: it quoted HEAD's rows for gates LA did not edit without asking which loop over the data LA grew.
- **The fresh reader** (`report/briefs/fresh.md` 10:37:40, the player's folder off limits; on `lanes/read2` and the report as
  assembled at 10:37, `report/LA_for_fresh.md`, its steps not yet run marked PENDING; its reply `report/fresh_read.md`, 10:55:47,
  `.arrived` kept): **1 HIGH, 7 MEDIUM, 9 LOW**, each tested at source and found true. The HIGH: the census widening was credited
  to the control H1, where the blocks' reader's M4 found it and the edit script carried it before the first build. Five were the
  tree's: `check_jk`'s *every spend cools* (M3) and `check_kj`'s *an elite exactly one* (M4) re-worded; master and the combat
  rules given the Ambushed clause the state's reading 6 and the door's header hold (M5); an arm for the picks census, H8 (M6); and
  FOUND AT LA's mechanism — `_kj_debuff_count` keys on the names in `enemies`, so a called body of its own kind keeps a replaced
  one's debuffs counting (M7) — in the door's header, the state's FOUND AT LA and its row. The rest were the report's own claims
  — the sim's Raise count read off a file that prints 0 (M1), the lost literals' sources (M2), and nine wordings — each mended
  (the sections' `.pre-fresh` copies in `scratch/pre-fresh/`).
- **The fold's build** (build 6, 10:59:21; `logs/build6.predict` first): from build 5, `battle.gd` (the Outpaced span's local, the
  door header's Compounding Curse sentence), `check_jk`, `check_kj`, `baselines.json` (`check_kg`, `check_kh`), master, the combat
  rules, the state (524,347 B) and `JW-picks.tsv` — five of LA's rows one line down, the census carrying line numbers, which the
  prediction missed; 2,570 pins. Its gates (`logs/gates5.out`, 11:02:23): `test_batch_as` 273 / 0, `check_la` 41 / 0,
  `check_parse` 286, `check_jk` 65, `check_kj` 65, `check_kg` 101, `check_kh` 163, `check_jw` 62, `check_is` 96, `check_hx` 42,
  `check_ff` 68, `check_iq` 88, `test_batch_bx` 164, `check_jr` 87, all 0 failures, as predicted. **The controls on it**
  (`logs/ctl3.predict` 11:02:31, `logs/ctl3.out` 11:06:09): **22 of 22 bit** on their words — L5 on its moved anchor, and H8,
  HEAD's picks census in an LA clone, red on *10 sites … the census does not classify* and *2 census rows name a site the source
  no longer holds*. The third literal sweep (`logs/litsweep_b6.tsv`, build 5 → build 6, the eight files): **LOST 0, GAINED 6**,
  none an absence a gate reads in that file (`check_ht`'s *not held* a runtime label, `check_jd`'s *Ambushed* a table row's name;
  the rest held by gates that do not open the file). The positional delta (`route/pos/delta_settled.tsv`, build 5 → build 6): 489
  reads — 204 nothing read moved, 22 by window, 224 by hunk, 17 by occurrence, 14 newest-place lists equal, 4 by line needle, and 4
  settled by reading (`check_ew` §0, `check_hn` §4, `check_ho` §5c, `check_hp` §1b), each standing.
- **Recon 1** (`logs/PREDICT_R1.md` 11:06:53 first; `lanes/r1`, a clone of build 6 named *Dawn of Decay IA probe6*, its folder
  holding the three files; `logs/r1.out`, 11:06:56 → 12:30:57, 84 minutes): every count at its row — 207 read against
  `baselines.json` by `tools/rows_la.py`, none off — and no SCRIPT ERROR or Parse Error in any log. The carried reds word for word:
  `check_gj` 70 / 1 (*the card says +166 gold and the purse moved 186*) and `check_cm_live` 13 / 5, in its band. LA's own at the
  prediction: `check_la` 41, `test_batch_as` 273, `check_kg` 101, `check_kh` 163, `check_jk` 65, `check_kj` 65, `check_jx` 37, all
  / 0; the seeded roads at their counts (`check_gp` 465, `check_go` 369, `check_fh` 168, `check_gf` 104, `check_gv` 1,072,
  `check_ct_map` 83); the harness 22 / 382 / 8; `check_jt` 4 / 0; **`check_de` 857 / 0 / 0** over its 209 targets. Every line of the
  prediction held.
- **The run of record** (`logs/PREDICT_RUN.md` 12:31:49, written after recon 1 was read and before the freeze; the freeze 12:31:50,
  `lanes/b1.md5`, 1,124 files — build 6, equal line for line to `scratch/b1_pre.md5`, the tree the third controls and recon 1
  cloned; `logs/run.out`, `logs/runout/`): the whole battery on the frozen tree, nothing loaded beside it, 12:31:50 to 13:55:45,
  exit 0. **Every line of its prediction held**: every count at its row (`tools/rows_la.py`, 207 counts), each equal to recon 1's
  but `test_batch_an` 6,016 and `test_batch_bk` 131, each in its band; `check_la` 41 / 0, `test_batch_as` 273, `check_kg` 101,
  `check_kh` 163, `check_jk` 65, `check_kj` 65, `check_jx` 37; `check_iu` 185; `check_parse` 286; the seeded roads at recon 1's
  counts (`check_gp` 465, `check_go` 369, `check_fh` 168, `check_jq` 67, `check_gf` 104, `check_gv` 1,072, `check_ct_map` 83);
  `check_hk` 170 in its band; the harness 22 / 382 / 8; `check_jt` 4 / 0; no SCRIPT ERROR or Parse Error in any of its 210 logs;
  the two carried reds word for word (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +166 gold and the purse moved
  186*); **`check_de` 857 checks / 0 failures / 0 notices**.
- **The read-back** (`tools/readback_la.sh` 13:55:57, the open's one command through `tools/readings_la.sh`): the tree at its
  1,124 frozen md5s, 0 differing; the player's 90 files by md5, 0 differing; user-data folders 624 → 624; the boot time the same.
- **The listing** (`tools/listing_la.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: KZ's twenty
  with `check_la` added, each green at its run-of-record count; `check_jt` lists 211 reports, CW to LA, the newest ending on its
  closing block.

## FOUND AT LA

- **NO SIM FIGURE ON RECORD MET AN OVERRUN**: every recorded figure was taken with no caller able to call one, and none was
  re-taken; the sim tests the code (`docs/reports/LA.md` §2).
- **A REPLACED BODY's DEBUFFS CAN LEAVE COMPOUNDING CURSE's COUNT, DORMANT**: Cursed Company's count reads the debuffs laid
  under the name of a body in `enemies` (`_kj_debuff_count`), and the Overrun takes the replaced body out of `enemies`, so its
  debuffs stop counting once no body of its name stands there — a called body of its own kind keeps them counting; the recipe
  is a fight node's, and no caller stands in one today (`_overrun_join`'s header says so). A caller in such a fight owes the count a
  read of `_overrun_gone`.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); SIX OF LA's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading below is built, recorded in `docs/state.md`'s LA's RULINGS
OWED with the same numbers, and the designer's to reverse. **No figure was chosen**: the 90 is the designer's.

1. **The Overrun, built** (§1) — the designer's *Elites and zone bosses* and *Flat 90*, on the design pass the designer's *Yes,
   next system* opened. JK's ruling 1 is built.
2. **In the fallen body's place**: the index, spot and plate, so no seventh slot and no neighbour moves; the fallen node hidden
   and kept, out of the warband. **The alternative**: a seventh slot past the six.
3. **The Raise first, the lesser body**: the Bone Shepherd asks its Raise first; the Overrun fills the body of least maximum
   health, and never one a declared Raise names, nor the reverse. **The alternative**: the Overrun first, or into the greatest.
4. **Once a caller, one at a time**: two callers in one warband may each call one; none while another's is declared. **The
   alternative**: once a warband a fight.
5. **As strong as the opening's, by one function**: the bargain stamped, the runes' two flags copied, Rootbound asked again; a
   Rally or an Entrench already running stays where it was laid. **The alternative**: the kind's bare figures, or a running Rally
   laid on the new body.
6. **After every unit waiting, declared at once**: the caller's own next turn is not yet set while it acts, so the called body
   may come either side of it; the next span under Outpaced; not held under Ambushed. **The alternative**: a basic swing after
   the call, as a raised body's.
7. **One card on all eight, naming no body**: `check_kh` and `check_kg` hold the elites' moves equal key by key, so the card says
   *a fresh body of its zone* and the log names the body. **The alternative**: a card for each, read apart by those two gates.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** LA added `check_la`; nothing it runs has passed ten batches. **What found LA's findings, by step**: the premises at
source found the glossary holding no Malice entry (the plan's item 6) and a zone boss fighting with its escort, so every caller can
call in play; the gate census found `check_jw` §2, `check_kh` §1 and `check_kg` §1 holding the Shepherd's kit and the elites'
moves key by key; the blocks' reader's first pass found fifteen gates or seams the plan's edits would red or miss — a Raise standing
the replaced body back up, the glass unwired, Rootbound unasked, `check_jk`'s spends and its census blind to the door, where the
pool pays, `check_jl`'s three drives, `check_js` §3, `check_jx` §1 and §3, `check_jw` §2 and §4, `check_kh`, `check_kg` and
`check_ij`'s pins — and the back of the order under Outpaced, the runes' flags, the steps a join must not repeat, the pinned
sentences, the gates a new function can trip, Compounding Curse's count (FOUND AT LA) and seven LOWs; its final pass found the caller's own coming turn not counted
(reading 6), *one new body* against reading 4, the room owed, the combat rules naming the wrong function, no Ambushed exception, a
state pointer at `_spawn_units`, a running Rally not laid on the called body, and click zones not fitted again; the literal sweep on
the dry tree found ten literals gone, none a needle read from the file that lost it; `check_parse` on the first build found two
parse errors, `check_la`'s untyped local and the `check_js` repair's lambda broken over two lines; `check_la`'s first run found its
§2 board unable to hold a Raise's reserve and the price side by side; the first sim found no Overrun in one fight an arm, and the
second (n = 20) its tool counting Raises by the wrong words; the controls found H1's want written for a message HEAD's blind
census never prints, and K2 proved the widened census bites; the new text's reader found the click zones no death fits again, the archive owed and
six wordings; the close-read found *every spend cools* false for the Overrun, and the matters to archive; the second literal sweep
found eighteen literals gone with the archived blocks, the WHERE's KZ line and the repaired gates, none read from the file that
lost it; the positional readers found nothing off its subject, and named the reads that hold today and would break on a small
further change; the first pre-run found `test_batch_as` §0 reading the door's Outpaced line as a speed division, and `check_kg`
and `check_kh` risen with the elites' lists; the fresh reader found the census widening credited to the controls rather than the
blocks' reader, the sim's Raise count read off a file that prints 0, the lost literals' sources, `check_jk`'s *every spend cools*
and `check_kj`'s *an elite exactly one* left standing, master and the combat rules without the Ambushed clause, no arm for the
picks census, FOUND AT LA's mechanism (the count keys on names, not bodies), and nine wordings (L1–L9);
the gates on the final build, its controls (all twenty-two biting, every anchor found once), the third literal sweep and the
positional delta found nothing a gate reads moved; recon 1 found nothing new; the run of record, the read-back and the listing
found nothing — each read what its prediction said it would.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LA ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4), the blocks' reader before the first lane edit.
2. **What was decided, and what is out of scope** — the Overrun, the warband's fourth spend, built as the designer's *Elites and
   zone bosses* and *Flat 90* on the designer's *Yes, next system*. **Out of scope at LA**: every figure but the designer's 90,
   which stays provisional; the Hollow Crown. **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to LA;
   KI's item 1; the look-list rows left NOT YET. **Parked by the deferral**: KQ's three questions, KP's two, the Edict's wait,
   GU's two prices, and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_LA.md`); the design pass's two questions and
   their options; JK's brief and ruling 1, JL §0's acceptance; every fact about the code as a file and a function (THE RECORD's
   FACTS).
4. **The open questions, both branches decided** — none of LA's own stands open; its six readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **The next core system is the designer's**: THE LADDER's C (or C+D) stands ruled
   elsewhere; GU's two prices wait on balancing.
