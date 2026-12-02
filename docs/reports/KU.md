# Batch KU — Seize, the Second Conjunction: Chilled + Cripple

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KT landed (`193ef79`), its closing message recommended the next core
system: Seize, the second conjunction — designed and approved at HS §4 (*Chilled + Cripple: the target loses its turn*), both its
halves statuses that already exist, and the one thing owed first, the Cripple census, taken at HT §2. The next-step box asked
*"Build the Seize conjunction (Chilled + Cripple) next?"*, and the designer answered *"Yes, Seize next"* (`RECORD_KU.md` in KU's
work folder, verbatim). The design is the designer's and was not re-opened; no question was put before the build (one is put after it, NEEDS A RULING 7). Balance stays parked by the
designer's word at KR (*"dont worry about balancing ,we need to get all the core systems in before we do any balancing"*): no
figure is chosen here — the design's *its turn* is one turn, and a Stun costs one turn whatever its count. KU declares **Lane A**:
a new mechanic and a new gate.

**THE VERDICT: DONE — SEIZE IS BUILT, THE DESIGNER's *YES, SEIZE NEXT* ON HS §4's DESIGN: CHILLED AND CRIPPLE MEETING ON ONE BODY JOIN INTO ONE SECOND-DEGREE STATUS, ONE CHIP (`Sz`), AND AS IT FORMS ITS BODY LOSES ITS NEXT TURN — THE GAME's ONE STUN, LAID THROUGH THE STATUS DOOR, SO AN UNBROKEN BOSS RESISTS IT AND A BROKEN ONE LOSES THE TURN; ONCE PER FORMING; DOWNWIND CARRIES IT AS EVERY STUN; A COMPANION TAKES NO TURN AND LOSES NONE; THE CHIP, THE LOG AND THE READOUT SAY WHAT IT DID ON EACH BODY. `check_ku` HOLDS IT (88 CHECKS, 22 CONTROLS, EACH BITING ON ITS OWN WORDS); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 833 / 0 OVER ITS 203 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION HELD, AND EVERY STEP OF LANE A's FLOOR RUN (§5) — THE BLOCKS' READER's REPLY AFTER THE FIRST LANE EDIT, NAMED. BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE WAS CHOSEN. ONE QUESTION IS PUT — THE DRAFT LABEL, OWED WITH THE SECOND CONJUNCTION BY ITS OWN REASON AND NOT BUILT — AND SEVEN READINGS STAND FOR THE DESIGNER TO CONFIRM, THE CHIEF OF THEM THAT KU READS THE DESIGNER's YES AS SUPERSEDING THE ORDER *ONE SHIPS, IS PLAYED, IS TUNED*.**
- **Seize, built** (§1): the second row of `CONJUNCTIONS`, everything the conjunction machinery does applying unchanged; its own
  half a Stun through `_apply_status` as it forms (`FORM_LAYS`, `_conj_form_rider`), so the one check that keeps hard control
  off an unbroken boss decides it, and the turn it costs is the Stun's own branch — the declared move thrown away, a wind-up
  cancelled.
- **The bot is untouched** (§2): it makes a Seize only by accident, through the same door a player's goes through.
- **The sim tests the code, not the figures** (§3): 1,500 fights, no error, every one won; no Cripple in the bot's plain kit, so
  no Seize — with every class card granted, one, announced and never taken (its body held by the same ice, and dead held).
  `check_ku` §3's running fight is what shows the lost turn.
- **What it does not do**: the draft label (a question, recommended next); Marrowfire, Contagion and Reckoning stay designed;
  no tier 3.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`193ef79`) before any edit (`report/premises.md`, P1–P15, in KU's work folder), with the rows the blocks' reader
settled.

| Claim | At source | Holds |
|---|---|---|
| Seize is designed as Chilled + Cripple, *the target loses its turn*, and not built | `docs/state.md` THE FOUR OTHER CONJUNCTIONS; `docs/reports/HS.md` §4's table | yes |
| A conjunction is a row of `battle.CONJUNCTIONS`, made at the status door, and a status joins only a partner standing alone; the table is walked in its order and the first pair found forms | `_conjoin`: *`composition_of(id)` … `for comp_id in CONJUNCTIONS` … `partner_alone`*, a `return` after the first | yes — so a Chill already inside a Rupture never joins a Seize, and a Chill meeting a Burn and a Cripple makes a Rupture (KU's reading 4) |
| `_conjoin` runs after the arriving status has taken hold and every refusal has returned, before Frostbind's copy and Downwind's carry; a re-application inside a composition does not re-conjoin | `_apply_status`: *`if not hs_inside.is_empty(): _log_reapplied_inside(...) else: _conjoin(target, id, src)`* | yes |
| A Stun costs its bearer the next turn, whatever its count, and its branch throws the declared move away and re-declares | the turn loop's `if u.has_status("stunned"):`; *`COUNTER_TIME_TURNS := 2  # … it costs ONE turn, as Pommel Strike's does`* | yes — Seize's lost turn is that Stun |
| Hard control lands on a boss only once it is Broken, at one check, and a second must not be written | `_apply_status`: *`if not force and id in ["stunned", …] and target.is_boss and not target.broken`*; `docs/combat-rules.md` CR §1 | yes — the Stun goes through it |
| Downwind copies what a hero lands on an enemy unless `_carry_withheld` is held | the Downwind block's condition; Vendetta's lock and Snare Trap's snare hold it, a card's bookkeeping (HV §2) | yes — and a Stun is no bookkeeping: Downwind carries the Seize's (KU's reading 3, the blocks' reader's H2) |
| Who lays Cripple | the Hunter's Shrapnel Charge, Bola, Stalking Horse and Hamstring (a sprung trap only under `quick_rigging`, which nothing writes); the Cleric's Shadowrend; the Warrior's Lunge from the Defensive guard; the Grave Totem's Grasping Roots (on a hero) — `docs/reports/HT.md` §2's census row, re-read | yes |
| The chip tag `Sz` is free, case set aside | the 178 `STATUS_INFO` tags lower-cased: `se` is Seeding Embers' | yes |
| Gates hold the table at one row | `check_ht` §3, `check_hs` §2a; `check_jg` §3h's `RESERVED` names *Seize* as designed; `test_batch_ce` pins the glossary at 120 | yes — each repaired to intent (§4) |
| The designer deferred every balance decision until the core systems are in | the designer's words, `RECORD_KR.md` item 1 (KR) | yes |

## §1 — SEIZE: CHILLED AND CRIPPLE, AND THE TARGET LOSES ITS TURN

**The table holds two rows**: `CONJUNCTIONS := {"rupture": ["burn", "chilled"], "seize": ["chilled", "cripple"]}`. Everything the
conjunction machinery does applies to Seize unchanged — one entry and one chip where two stood, second degree, every reader that
asks for Chilled or Cripple finding them inside it, a breadth reader counting two, nothing running twice, the shorter clock, a
cleanse lifting it whole, an ingredient cast again running its own rule. **Its row is its own** (`STATUS_INFO["seize"]`): the
chip `Sz` (`SE` is Seeding Embers'), its words inside the 44-character line, an affliction (`DEBUFF_IDS`), with no tick.

**Its own half: as it forms, its body loses its next turn.** `FORM_LAYS := {"seize": ["stunned", SEIZE_STUN_TURNS]}` beside
`TICK_BREAK` names what a composition lays on its own body the moment it forms, and `_conjoin` calls `_conj_form_rider` after its
forming line. The rider lays the game's one Stun through the status door, its source the body whose write completed the Seize:
- **so an unbroken boss resists it** at the one check CR §1 keeps (the door logs *resists the Stunned (boss — Break them first)*),
  and a Broken boss loses the turn; Ironclad refuses it (Hallowed refuses the ingredient first, so no Seize forms on a Hallowed body);
  **a companion takes no turn of its own**, so on one no Stun is laid at all (KS's Entombed precedent; the fresh reader's M9);
- **so the turn it costs is the Stun's own branch**: the move the body declared is thrown away and a new one declared, a wind-up
  is cancelled, and its statuses and cooldowns tick;
- **once, as it forms** (KU's reading 2): an ingredient cast again inside a standing Seize runs its own rule and costs no second
  turn; a Seize that ends and forms again costs another;
- **it is the landing of the body that completed it** (KU's reading 3): Downwind carries it to a second enemy as it carries every
  Stun a hero lands (HU §3b) — to every other enemy under the Rune of the Carrion — and the Chill or Cripple that completed the Seize by a pick of its own, forming a Seize where it lands
  if that body carries its partner; every hook a hero's status reaches, it reaches — Opportunist's shot, a Medic's Field Kit (the completing ingredient's mend and the Stun's),
  every breadth reader while it stands, Sanctity's ledger;
- **a body a Cryomancer holds** loses the Stun's turn when the hold ends (KU's reading 8, read at source: a held body is off the
  turn order and meets the stunned branch first when it returns — not driven); ordinary ice — a boss's, a hero's (an Entombed
  hero's aside), any with no Cryomancer standing — thaws on the turn the Stun takes.

`SEIZE_STUN_TURNS := 1` names the design's *its turn* and is no tuning handle — the Stun's branch takes a Stun whole at its
bearer's next turn whatever its count — pinned in one place (`check_ku` §1). **The chip says what the Stun did on that body**: the
line `_conjunction_rider` gives before the forming is replaced at once by `_conj_form_rider`'s — *As it formed, it Stunned its
body: a turn lost to the Stun.*, or *the boss resisted its Stun: a boss loses no turn until Broken.*, or *Ironclad refused its
Stun*, or *its Stun was refused* (any other refusal), or *its body was Stunned already*, or *it took no turn: a companion takes
none of its own*; the log says what happened — the Seize's own line, or the door's refusal line; the readout's conjunction row,
in memory and in the fight line it writes, carries it as `lost_turn` (lost, resisted, refused, already, none). **The glossary** has `status_seize` (121 entries), the
`conjunctions` entry names the two in the game, and the Stun's entry names a Seize among its sources.

**On a hero too** (KU's reading 6): a hero carrying an enemy's Cripple and a Chill is Seized and loses its turn — one rule, one
body, HT §1.5's confirmation for Rupture applied.

## §2 — THE BOT

**Nothing changes for the bot.** It casts by its rotation and makes a conjunction by accident (HR §4f); a Seize it makes costs the
enemy a turn as a player's does, through the same door, so no rule differs and the bot census gains no row.

## §3 — THE SIM, A CODE TEST

**What it tests**: that the code does what it says in real fights the bot plays, and breaks nothing — never a figure (balance
waits). Five arms of 300 standalone fights each (`tools/sim_ku.sh` the first three, `tools/sim_all_ku.sh` the two granted; unseeded, the battle log on: `DOD_SIM_DEBUG=1` prints every
log line and moves no die), the Swordmaster, the Cryomancer, the Holy Cleric and the Survivalist, so a Chill and a Cripple are
both in reach of the bot's rotation:

| arm | tree | foes | won | errors | Seizes formed | a lost turn announced / taken | Cripples landed | Stun turns lost (any source) |
|---|---|---|---|---|---|---|---|---|
| head | HEAD (`193ef79`) | two Orc Raiders, an Orc Archer | 300 / 300 | 0 | 0 | 0 / 0 | 0 | 164 |
| ku | KU | the same | 300 / 300 | 0 | 0 | 0 / 0 | 0 | 155 |
| boss | KU | the Bone Shepherd | 300 / 300 | 0 | 0 | 0 / 0 | 0 | 25 (147 resisted, other Stuns) |
| ku_all | KU, every class card granted (`DOD_SIM_GRANT_ALL=1`) | the warband | 300 / 300 | 0 | **1** | **1 / 0** | 6, every one the Swordmaster's Lunge | 180 |
| boss_all | KU, every class card granted | the Bone Shepherd | 300 / 300 | 0 | 0 | 0 / 0 | 0 | 0 |

**What it says**: the code ran 1,500 fights without an error and every fight ended. **The sim cannot reach a Seize as the bot
plays**: in the three plain arms no Cripple landed at all — the only Cripple the bot cast in any arm is the Swordmaster's Lunge
from the Defensive guard, a card the plain arms' kit lacks, and no Hunter or Cleric Cripple card was cast in any arm (the bot
never casts Shadowrend, DV17) — so a Seize never formed. With every class card granted, the Swordmaster's Lunge laid a Cripple six
times in 300 fights and one Seize formed, its log word for word: *Seize forms on Orc Archer: Cryomancer's Chilled lands on its
Cripple — second degree, 1 turn (the Cripple's — the Chilled does not wear off)*, *Orc Archer's Seize: Orc Archer loses its next
turn* — and then the same Glacial Prison held the Archer at once, and it died held: **its Stun's turn never came**, which is KU's
reading 8 met live (a held body loses the Stun's turn only when the hold ends). **Turns actually lost to a Seize in 1,500 fights:
none.** So the lost turn itself is held by `check_ku` §3's running fight, never seen in the sim (HS §4's rule: the designer's play
is the instrument); no figure is read off any arm, and the gap between HEAD's 164 and KU's 155 Stun turns is the unseeded dice (no
Seize formed in either).

## §4 — WHAT ELSE MOVED

**Gates repaired to intent, each with its reason beside it, none loosened:**
- **`check_ht` §3**: *the designed conjunctions stay designed* held the table at one row and no status at Seize's id; it holds the
  built rows now, Rupture then Seize, and the three still designed (Marrowfire, Contagion, Reckoning) hold no row and no status.
- **`check_hs` §2a**: *the table is the one ruled row* — Rupture's row is asked as before, among the table's rows.
- **`check_jg` §3h**: `RESERVED`, *the designed names the record holds*, named Seize; it is a status built, so it left the list
  as Common Foe and Pounce did at KB (the status population reads its name). No arm of the gate turns on it: the sweep asks for
  one other name, so the repair keeps the list true to its comment, and HEAD's copy reads green on KU's tree.
- **`test_batch_ce`**: the glossary pinned at 120 is 121 — one entry stated, `status_seize`, a chip on the board.
- **`check_di` §1**: the `_apply_status` call sites 230 → 231, one arrival — Seize's Stun, passing its source (DI's rule).
- **`check_hv` §2a**: every affliction a hero lays is laid bare and must be carried; Rupture was left out by name as formed at the
  door, never laid — every conjunction is now, read off the table, so a bare `seize` is never laid there.
- **`check_jp` §3 and `check_js` §2**: each holds the statuses its batch left and names every status authored since, read apart —
  Seize joins both lists, and each goes on asking its own question.
- **The data rows**: `docs/reports/KF-cuts.tsv` gains Seize's row (a debuff, as Rupture's; `check_kf` §1 classes every status),
  and `docs/reports/IU-rules-census.tsv` re-reads S2-174 (a Cripple joins the door's rule), S2-177 (its order read as superseded)
  and S2-178 (the pin on the built rows), and adds KU-001 (`check_iu` §2 holds each row's needle in its gate).

**The documents**: `docs/master.html` (Seize's row in the status table; the conjunction block says two are in the game, Seize's
own half, an ingredient joining one conjunction, the log's lost turn; the Stunned row names a Seize; the stamp);
`docs/changelog.html` (KU's entry, newest first); `docs/design-notes.md` (why the lost turn is the one Stun, why once, why Downwind
carries it, at the top); `CLAUDE.md`'s conjunction block (*Rupture (Burn + Chilled) and Seize (Chilled + Cripple) are the
two that ship*; the marker off Seize; the order of *one ships, is played, is tuned* read as superseded, the designer's to confirm;
the draft label put as a question; a bullet: what a conjunction does to its body as it forms goes through the status door, once,
as the landing of the body that completed it, so Downwind carries it, and an ingredient joins one conjunction; *NOTHING RUNS TWICE*'s
own-half sentence scoped; a dated sentence; a Cripple at the door); `docs/combat-rules.md` CR §1's conforming
set (a Seize's Stun passes no `force`); `docs/state.md` (KU's RULINGS OWED and FOUND AT KU with their rows; THE FOUR OTHER
CONJUNCTIONS keeps its name — `check_is` §5 holds IS's measurement by it — and its heading says Seize is built, its Seize bullet
archived; the WHERE; the Next line) and `DoD-archive/state-archive.md` (KU's cut, nine closed items, 3,702 B).

## §5 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time, in the order
the work folder's times bear out (`PROGRESS.md` and the files' own times; where they part, both are given):
- **The readings at the open** (09:03:47, `tools/readings_ku.sh open` — one command for the open and the read-back): the player's
  90 files by md5 (`userdata_open_md5.txt`), 623 user-data folders, the boot time (`boottime_open.txt`). The player's folder is
  read only for those md5s and that count: nothing written or launched there.
- **The push check**: `origin/class-merge` at `193ef79`, local HEAD, no tracked change, at 09:03:49 (`push_open.txt`); and again
  before the landing: `origin/class-merge` at `193ef79`, local HEAD, no tracked change, at 12:29:48, after the run of record and its read-back (`logs/push_preland.txt`).
- **The record** (`RECORD_KU.md`, 09:05:33): the designer's *Yes, Seize next*, verbatim, with the question it answered.
- **The routing of record before any edit** (`docs/reports/KU-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state at 09:06:46 — 37 rows and the population row matched by a trigger, 19 blocks named by the record, the core's 15,
  64 blocks cut (`route/route_cut.md`, 09:07:03).
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, P1–P15, 09:07:34) and the plan (`report/plan.md`,
  R1–R8, written 09:08 by `PROGRESS.md`; the file's time, 09:27:27, is REVISION 1's).
- **The blocks' reader** (`report/blocks_reader.md`): **3 HIGH, 13 MEDIUM, 6 LOW**, every premise holding. **Its reply came after
  the first lane edit (09:13:29)** — Lane A's order puts the reader first; KU built a lane before the reply (FOUND AT KU). Every
  finding was taken in REVISION 1 (`report/plan.md`) before any run of record: H1 the order of *one ships, is played, is tuned*
  recorded as superseded by the designer's word (in `CLAUDE.md`, the state and census row S2-177); H2 Downwind carries the
  Stun (R3 reversed, the card's words and `check_hv` §2a's population); H3 the draft label put to the designer as a question
  (NEEDS A RULING 7); M1–M13 and L1–L6 each taken (§4, FOUND AT KU).
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_ku.py`, `gates_ku.py`, `docs_ku.py`, `state_ku.py`,
  `fill_ku.py`; `check_ku.gd` itself; each revision kept beside it, `.r0` to `.r5`), every anchor asserted once, the tree
  built fresh from a clean clone each time (`tools/build_ku.sh`); the landing behind the hash guard (below).
- **A new gate**: `check_ku`, 88 checks in ten sections; `run_battery.sh`, `baselines.json` (its row; `check_parse`
  279 → 280) carry it.
- **The first pre-run** (`logs/PREDICT_P1.md`, `logs/p1/`, 158 gates on three clones of the build of 09:18:07, to 09:37:13):
  `check_ku` 77 / 0 (its own two faults — §3's, two Orc Raiders sharing a name, and §9's documents not yet written — were the
  standalone g0 run's, 76 / 5, mended before P1); **reds beyond the prediction**: `check_di` §1 (the `_apply_status` call sites 230 → 231, one
  arrival with its source), `check_jp` §3 and `check_js` §2 (a status authored since their batches — Seize joins each list),
  `check_kf` §1 (`KF-cuts.tsv` owes Seize a row), `check_iu` §2 (S2-177's needle, moved by the census re-read); as predicted
  `check_iu` §8 (the routing's close list, owed to the close-read); `check_de` cannot run outside a battery,
  `check_map_screen` is a scene target the subset cannot run, and `test_run_harness` reads its gate from `DOD_GATE`, which the
  subset sets none of (the battery runs it as harness 1 to 3). Every other target green, the suites' own count lines read by
  hand (the summary misses their forms).
- **The second pre-run** (`logs/PREDICT_P2.md`, `logs/p2/`, 32 gates on the build of 09:33:07, REVISION 1): `check_ku` 80 / 0
  and every target green but `check_iu` §8, as predicted. `check_ku` §2's readout arm then read nothing — the fixture battle
  makes no readout, a vacuous arm — and the board now carries one (`check_ku` 84 / 0, `logs/g1/`).
- **The controls** (`logs/PREDICT_CTL.md`, `logs/ctl/`, `logs/ctl2/`, 09:38 to 09:42:00; `tools/ctl_ku.py`, each arm on its own clone of the build of
  09:37:28, its gate alone, its FAIL lines read against the words the arm names): **22 of 22 bit** (U18 on the build of 10:11:54,
  `logs/ctl4/`: the readout's fight line without `lost_turn` reds `check_ku` §2's new arm; U19 on the build of 10:18:38,
  `logs/ctl5/`: a companion Stunned reds §8's companion arm). U1 the design's turn moved, U2
  Seize first in the table, U3 the tag `Se`, U4 the rider never called, U5 a `force` passed, U6 a second Stun on a re-application,
  U7 the carry withheld, U8 Seize out of `DEBUFF_IDS`, U9 a Daze laid, U10–U11 the documents, U12 the glossary, U16 the chip's
  per-body line dropped, U17 the readout untold — each red on `check_ku`'s own lines; U13 `check_ht` §3, U14 `check_hs` §2a, U15
  `test_batch_ce`'s 121 — each repair's forward arm; **H1–H3, HEAD's own copies of `check_ht`, `check_hs` and `test_batch_ce`
  on KU's tree, red with HEAD's own words** — the repair is what keeps each green. **U4's anchor had gone stale with REVISION 1**
  (the call became `var said := …`): its patch failed, every arm's anchor was then dry-checked on the current tree (20 of 20), and
  U4 re-pointed and re-run — it bit. `check_jg`'s repair has no red arm on either tree: its sweep asks one other name, so the
  repair keeps `RESERVED` true to its comment, and HEAD's copy reads green on KU's tree.
- **The sim** (§3; `logs/PREDICT_SIM.md`, `logs/sim/`, 09:37:51 to 09:43:23 on the build of 09:37:28): five arms of 300, no error,
  every fight won; the plain arms met no Cripple at all, the granted arm one Seize — announced as it formed, its turn never taken,
  the body held at once and dead held.
- **The new text's reader** (`report/new_text_reader.md`): **4 HIGH, 9 MEDIUM, 7 LOW**; **the close-read** (`report/close_read.md`,
  the 111 blocks KU did not open and the blocks it edited): **2 HIGH, 5 MEDIUM, 7 LOW**, the archive word for word, every row
  within 400 bytes, read1's room figures true (the closing ones re-checked by the fresh reader). Their HIGHs: a Seized body that freezes was said to lose two turns — true only under a
  Cryomancer's hold, since ordinary ice thaws on the turn the Stun takes (master, item 8, TO WATCH, `check_ku` §5b's comment
  mended); Downwind's carry of the Stun and of the ingredient were said to land together — they are two picks (said); *since KS*
  for the Titan's chill on heroes — since KL; a sprung trap named among the Cripple layers — only under `quick_rigging`, which
  nothing writes (struck); THE DRAFT AUDIT's heading, opening sentence and row still named the item KU archived, and FOUND AT JY's
  twelve settled items named it (mended). Every MEDIUM taken; of the LOWs all but four taken — the chip lines' hard
  names (every `FORM_LAYS` row lays a Stun, held by `check_ku` §1), and three of the close-read's (two row labels, an optional
  clause on Cripple's unpriced word, FOUND AT KU in the bot-divergence population). A ninth item archived (FOUND AT JJ's dice
  record, the close-read's one safe candidate); the state closes **5.73 KiB** under its ceiling, under the 6 KiB margin KU keeps for
  a reader's mends — said, not hidden.
- **The third pre-run** on the mended candidate (`logs/PREDICT_P3.md`, `logs/p3/`, 19 gates on the build of 09:52:58, one at a time
  beside recon 1): every one green — `check_ku` 84 / 0, `check_iu` 185 / 0 (§8's close list marked), `check_is` 96, `check_it` 42,
  `check_iv` 119, `check_hx` 42, `check_ff` 68, `check_ir` 134, `check_jr` 87, `check_jg` 234, `check_di` 44, `check_if` 85,
  `check_ih` 106, `check_jc` 70, `check_jo` 54, `check_jp` 33, `check_fr` 25, `check_ed` 18, `check_ea` 396.
- **The fourth pre-run** on the candidate after the fresh reader's mends (`logs/PREDICT_P4.md`, `logs/p4/`, 39 gates on the build of
  10:19, one at a time beside recon 1, to 10:37:42): every one green — `check_ku` 88 / 0 (the companion's drive in), `check_iu` 185,
  `check_is` 96, `check_it` 42, `check_iv` 119, `check_iq` 88, `check_gv` 1,072, `test_batch_ce` 934, `test_batch_ax` 223, and the
  holders of the literals the final sweep lost (`check_jw`, `check_ke`, `check_kr`, `check_ks`, `check_kt`, `check_ic`) at their
  counts. U5, U7, U17 and U19, the arms in the code the mends moved, re-run on it (`logs/ctl5/`): each bit.
- **The positional reads** (`route/pos/`, `report/pos_brief_a.md`, `_b.md`; the census of record's 489 reads, `docs/reports/IT-positional-census.tsv`):
  the mechanical passes on the read copy of 09:33:07 (`lanes/read1`) cleared 170 by construction — 157 by hunk, 6 by window, 4
  line-shifts by window and 3 by occurrence (`tools/pos_width.py`'s count) — and sent **319** to two readers (READ 188,
  POPULATION 100, FIXED WIDTH 31), each emulating its reads on HEAD and on KU: **A 160 — STANDS 55, LINE-SHIFT 80, IN-PLACE 25; B
  159 — STANDS 74, LINE-SHIFT 57, IN-PLACE 28; OFF-SUBJECT 0, UNPORTED 0** (`route/positional_ku_a.tsv`, `_b.tsv`, their replies
  beside them). The line-shifts are battle.gd's four insertions, unit.gd's two lines, and the documents' added rows; the
  in-place reads are populations KU joined (its call site, its gate, its tag, its literals) and newest-entry reads now on KU's
  (the stamp, the archive's first cut, the changelog). **Reader A found, beside its question, that the readout's file never held
  `lost_turn`** (`_fight_line` writes a fixed key list) — mended, and `check_ku` §2 now reads the fight line (control U18).
  Their soft spots, each holding today, are in their replies: KA's index row at `check_is` §5's floor of three triggers, two
  needles that hold beside Seize's log lines only by their filters, and live fights whose dice may part from HEAD's wherever a
  Seize forms.
- **The literal sweep** (`tools/litsweep.py`; every string literal the instruments hold, counted in each edited file at HEAD and at KU):
  on the first candidate (`logs/litsweep_b1.tsv`) 31,264 literals, LOST 11; on the read copy of 09:52:58 (`logs/litsweep_final.tsv`)
  **31,281 literals over 27 files, LOST 14, GAINED 884, MOVED 1,177**. The fourteen: six are `check_ku`'s own absences (the
  designed-and-unbuilt sentences it holds gone); `rupture` left `check_hv.gd` (its exclusion now reads the table); the rest left
  `docs/state.md` with the nine archived items — and **no holder reads any of them from the file it left** (`check_iq`'s
  *3-turn* and *12 Break,* are figures it reads on `docs/master.html`; `check_gv`'s *swings* is a code key; `check_jw`'s *BUILT TO
  IT* reads `CLAUDE.md`), which the pre-runs and the fourth pre-run bear out.
- **Recon 1** (`logs/PREDICT_R1.md`, `logs/r1.out`, `logs/r1out/`): the whole battery on the build of 09:43:54 (REVISION 1, before the
  readers' replies), 09:44 to 11:06:37, exit 0 — **as predicted, line for line**: the two carried reds word for word KT's run of
  record (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +170 gold and the purse moved 190*); `check_iu` 185 / 1, §8, the
  routing record's close list still a placeholder (marked since, P3 and P4 read it green); with it `check_de` 833 / 1 (its one
  `check_iu`'s), 203 of 203 recorded targets swept. `check_ku` 84 / 0, `check_parse` 280, `check_di` 44, `check_hv` 45, `check_jp`
  33, `check_js` 81, `check_kf` 60, `test_batch_ce` 934; **the seeded roads at KT's counts** — `check_gp` 441, `check_go` 369,
  `check_gf` 104, `check_gv` 1,072, `check_fh` 168, `check_jq` 67, `check_ct_map` 83 — so no seeded fight met a Seize; the unseeded
  inside their bands (`test_batch_an` 6,020, `test_batch_bk` 130, `check_hk` 170); the harness 22 / 382 / 8; no `SCRIPT ERROR` or
  `Parse Error` in its 204 logs.
- **The fresh reader** (`report/fresh_brief.md`, `report/fresh_read.md`; on the report assembled at 09:57 and the read copy
  `lanes/read3`, before the run of record): **3 HIGH, 9 MEDIUM, 12 LOW**. **Its HIGHs**: three of the report's sentences still
  carried the plan's first reading, that Downwind withholds the Stun — and *Not to get wrong* told the next batch to withhold it
  (mended: it carries, as the build, the gate and U7 hold); the readout's written fight line did not carry `lost_turn` (found by
  the positional reader A too; mended, `check_ku` §2 reads the line, U18); and §3 counted the sim's one Seize as a turn lost,
  where its body was held at once and died held — the turn was announced, never taken (mended: *1 announced, 0 taken*, reading 8
  met live). **Its MEDIUMs, each taken**: the sim's Cripples six, every one the Swordmaster's Lunge; §4's repaired gates three short
  (`check_hv`, `check_jp`, `check_js`) and the two data files; P1's end 09:37:13 and `check_ku` 77 / 0 in it; P1's harness red
  named; Hallowed struck from §1; the supersession said as KU's reading, for the designer to confirm, in every place it stood; §5's
  order (the controls and the sim after P2); the draft label one question everywhere; and **a code gap — a Seize on a companion
  promised a turn a companion does not take**: `_conj_form_rider` lays no Stun on one now and says so (KS's Entombed precedent),
  `check_ku` §8 drives it on a Beastmaster's summon (88 checks), U19 bites. **Its LOWs, each taken**: `SE`; five arms; an Entombed
  hero's ice; the Stun's source the body's; the Carrion rune's reach; Field Kit's two mends; `.r0` to `.r5`; the plan's and the
  record's times; read1's room figures; the next conjunction one at a time; reading 8 read at source; the chip's five lines and the
  log's two voices. `PROGRESS.md`'s three wrong lines are corrected below them, not rewritten.
- **The run of record** (`logs/PREDICT_RUN.md` 11:07:02; the freeze 11:07:03, `lanes/b1.md5`, 914 files — the build of 10:19,
  REVISION 3; `logs/run.out`, `logs/rout/`): the whole battery on the frozen tree, nothing loaded beside it, 11:07 to 12:29:25,
  exit 0. **Every line of the prediction held**: `check_ku` 88 / 0; `check_parse` 280; `check_iu` 185 / 0; `check_di` 44, `check_hv`
  45, `check_jp` 33, `check_js` 81, `check_kf` 60, `test_batch_ce` 934, `check_hs` 83, `check_ht` 78, `check_jg` 234, `check_iq` 88;
  **`check_de` 833 checks / 0 failures / 0 notices, 203 of 203 recorded targets swept, 0 off their recorded line**; the two carried
  reds word for word KT's run of record and recon 1 (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +170 gold and the
  purse moved 190*); the seeded roads at KT's counts (`check_gp` 441, `check_go` 369, `check_gf` 104, `check_gv` 1,072, `check_fh`
  168, `check_jq` 67, `check_ct_map` 83); the unseeded in their bands (`test_batch_an` 6,020, `test_batch_bk` 131, `check_hk` 170);
  the harness 22 / 382 / 8; no `SCRIPT ERROR` or `Parse Error` in its 204 logs.
- **The read-back** (`logs/readback.txt`, 12:29:43, `tools/readback_ku.sh` — the open's command, never re-typed): the frozen tree
  914 files, 914 now, 0 differing; the player's 90 files by md5, 0 differing; user-data folders 623 → 623; the boot unchanged.
- **The listing** (`tools/listing_ku.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: KT's fifteen
  and `check_ku`, on a clone of the run of record's tree with this report in, byte for byte as it lands — every one green at its
  run-of-record count: `check_jt` reads 205 reports, CW to KU, the newest ending on its closing block; `check_jr` §2's line-number
  ceilings held (the report carries none of its spellings, grepped before the launch).

## FOUND AT KU

- **NO SIM FIGURE ON RECORD MET A SEIZE**: the bot makes one by accident (it never casts Shadowrend, DV17); the sim tests the code.
- **UNDER HOARFROST EVERY CRIPPLE THAT FORMS A SEIZE IS A STUN**: every body starts Chilled. Its grade (IY §2) and the share
  census were read before Seize. Balance, parked.
- **HARD CONTROL ON A HERO A SECOND TIME**: the crest block's *no hard control able to land on a hero* is false for Entombed
  (FOUND AT KS) and for a Seize an enemy forms on a hero.
- **THE STUN's OWN RULES PAY ON IT**: Opportunist's shot, a Medic's Field Kit twice (the completing ingredient and the Stun), every breadth reader
  while it stands, and Sanctity's ledger.
- **THE BLOCKS' READER REPLIED AFTER THE FIRST LANE EDIT** (Lane A's order); every finding was taken before the run.
- **THE DRAFT LABEL DID NOT SHIP WITH THE SECOND CONJUNCTION**, as ruled (HS §3e): put to the designer (KU's item 7).
- **THE LOG's *seizes the opening* (Opportunist) is a verb, not a name**; reported, kept.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); SEVEN OF KU's OWN READINGS, TAKEN (ITEM 1's AMONG THEM), AND ONE QUESTION

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading below is built, recorded in `docs/state.md`'s KU's RULINGS
OWED with the same numbers, and the designer's to reverse. **No figure was chosen**: the design names one, *its turn*.

1. **Seize, built** (§1) — the designer's *Yes, Seize next*, on HS §4's design. **KU reads the same word as superseding the order
   of** *one ships, is played, is tuned, and the next arrive* (HS §4) — the designer's to confirm: the yes answered *"Build the
   Seize conjunction next?"*, under a message that did not name that order, and it stands beside the deferral of every tuning until
   the core systems are in (KR's item 0); Rupture was never tuned. One still ships at a time. The reading is recorded, dated, in
   `CLAUDE.md`'s conjunction block, the state's block and the rules census (S2-177), never deleted. **The alternative**: the order
   stands, and Seize waits for a tuned Rupture — the build is then early, not wrong.
2. **Once, as it forms.** *Its turn* is one turn: the Stun is laid the moment the Seize forms; an ingredient cast again inside a
   standing Seize costs no second turn, and a turn is lost again only when a new Seize forms. **The alternative**: a turn lost every
   turn it stands — two cards would hold a body for as long as the shorter ingredient's clock. **Reversing it**: a check at the
   turn start beside the Stun's branch, and `check_ku` §5's arm turned over.
3. **The Stun is the landing of the body that completed the Seize.** Downwind carries it as it carries every Stun a hero lands
   (HU §3b, the card's words, `check_hv` §2a's population) — to every other enemy under the Rune of the Carrion, each copy by a pick
   of its own — and every hook the status door fires for a hero's Stun fires for it: Opportunist's shot, a Medic's Field Kit
   (twice for one Seize, the completing ingredient and the Stun), every
   breadth reader while it stands, Sanctity's ledger. **The alternative**: withhold it (the plan's first reading, reversed on the
   blocks' reader's H2) — the card's words would then owe the designer a third exception beside the snare and Vendetta's lock.
4. **The table's order decides a tie.** A Chill landing on a body carrying a Burn and a Cripple, both alone, makes a Rupture, the
   first row; an ingredient already joined never joins a second (as built). **The alternative**: the partner that stood first wins.
   **Reversing it**: `_conjoin`'s loop.
5. **A freed ingredient joins only at the next landing.** A Chill left alone when its Rupture ends does not join a standing
   Cripple until a Chill or a Cripple lands — the forming is at the status door, as built. **The alternative**: a dissolve re-asks
   the table. **Reversing it**: `BattleUnit._dissolve`'s survivor handed back to `_conjoin`.
6. **One rule, one body.** A hero carrying an enemy's Cripple (the Grave Totem's) and a Chill is Seized and loses its turn (HT
   §1.5's confirmation for Rupture, applied); Ironclad refuses the Stun; a companion takes no turn of its own, so on one no Stun is
   laid (KS's Entombed precedent). **The alternative**: Seize forms on enemies only.
7. **THE DRAFT LABEL — A QUESTION, NOT A READING.** It was ruled to ship *with the second and third* (HS §3e), and the reason it
   waited — one recipe, nothing to look up — fails now that there are two (Chilled feeds both). **KU did not build it**: a label
   true for every card needs a driven table of which statuses each card lays and a line on the draft card, a batch of its own.
   **Recommended**: build it next, before the third conjunction. **The alternative**: let it wait for the third, as the plan first
   read it.
8. **A held body loses the Stun's turn when the hold ends** (read at source, not driven: the sim's one Seized body was held at once
   and died held). A Seized body a Cryomancer's fourth Chill holds is off the turn order;
   the Stun waits, and the turn the hold gives back is the one lost. Ordinary ice — a boss's, a hero's (an Entombed hero's aside), any with no Cryomancer
   standing — is one turn and thaws on the turn the Stun takes, so it costs nothing more. **The alternative**: the Stun spent with
   the hold.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KU added `check_ku`; nothing it runs has passed ten batches. **What found KU's findings, by step**: the premises at source found the conjunction machinery ready for a second row as built — a partner standing alone, the table
walked in its order — and the Stun's own branch already costing one turn whatever its count; the blocks' reader found the plan's
withheld carry against the card's words and a gate's population, the ruled order of *one ships, is played, is tuned* broken
unsaid, the draft label owed by its own reason, the block's name held by `check_is` §5, a Hoarfrost on every body, and the chip
promising a turn a boss refuses; the first pre-run found four gates that count or class every status (`check_di`, `check_jp`,
`check_js`, `check_kf`) and the census's needle; `check_ku`'s own standalone runs found a name two bodies share and a readout arm
that read nothing; the controls found one anchor gone stale with a revision; the sim found no Cripple in the bot's plain kit and,
granted, one Seize whose body was held before its turn; the new text's reader found the held-or-freezing claim wider than the code,
Downwind's two picks, the Titan's date and a dormant trap; the close-read found the archive's two stale neighbours, a missing
supersession row and a stale index row; the positional readers found nothing off its subject — and the readout's file without
`lost_turn`; the literal sweep found fourteen literals gone, none from a file its holder reads; the fresh reader found three of
the report's sentences still on the plan's first reading, the sim's announced turn read as taken, and a companion promised a turn
it never takes; the run of record and the listing found nothing — each read what its prediction said it would; the read-back found nothing.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KU ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): a new mechanic, a new gate, every step (§5) — the blocks' reader's reply arriving after the first
   lane edit, named in FOUND AT KU.
2. **What was decided, and what is out of scope** — Seize, the designer's *Yes, Seize next* on HS §4's design. **Out of scope at
   KU**: every figure (the design's *its turn* is one Stun); the draft label (KU's question 7); Marrowfire's design pass and the
   re-cuts of Contagion and Reckoning; a tier 3. **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to KU;
   KI's item 1; the two look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**: KQ's three questions, KP's two, the
   Edict's wait, and the balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KU.md`); HS §4's design table and HT §2's applier
   census; `CLAUDE.md`'s conjunction block; `docs/combat-rules.md` CR §1 (the one check); the Stun's own branch at the turn start;
   every fact about the code as a file and a function, with a quoted line where one decides it (THE RECORD's FACTS).
4. **The open questions, both branches decided** — one of KU's own stands open, the draft label (NEEDS A RULING 7, a question,
   recommended next); its seven readings are taken and stay the designer's to confirm (NEEDS A RULING), each with its alternative and,
   where it lives in the code, the function — the supersession in item 1 among them. **The next conjunction is the designer's;
   one still ships at a time**: Marrowfire (its design pass), Contagion and Reckoning (their re-cuts).
5. **Not to get wrong**: **Seize's lost turn is a Stun laid through `_apply_status`** — a second check on bosses must not be
   written, and a carrier copies it as it copies every Stun (withholding it with `_carry_withheld` is reading 3's alternative, the
   designer's; `check_ku` §6, control U7); **a companion takes none** (`_conj_form_rider`'s first branch); **it is laid once, as
   it forms** (`_conj_form_rider` is called from `_conjoin` alone, never from the re-application branch); **`CONJUNCTIONS`' order decides a tie**, so a row added later is added
   knowing which it yields to; **THE FOUR OTHER CONJUNCTIONS keeps its name**, which `check_is` §5 holds; and **`docs/state.md`
   stands 5.73 KiB under its 520 KiB** — the next batch archives what is closed before it writes.
