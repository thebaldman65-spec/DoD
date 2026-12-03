# Batch KW — Downwind Leaves a Frostbind Alone

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KV landed (`9c322ae`), its closing message recommended next *the one item
already ruled but not built: a Frostbind copied by Downwind gets refused rather than carried along on its own*. The next-step box
asked *"Build the copied-Frostbind refusal next?"*, and the designer answered *"Yes, Frostbind next"* (`RECORD_KW.md` in KW's work
folder, verbatim). The ruling itself is older: HV §2c put the copy to the designer — route it, or refuse it — and HX's brief
answered *"RULED: REFUSE THE FROSTBIND COPY … Not routed."* (HX's premise table, row 5; its §0 item 2 records it RULED, NOT BUILT),
naming the build *one condition in Downwind's carry*; HX changed no game code, so it stood RULED, NOT BUILT until now. Balance stays
parked by the designer's word at KR (*"dont worry about balancing ,we need to get all the core systems in before we do any
balancing"*): nothing is priced. KW declares **Lane A**: game code, a new gate.

**THE VERDICT: DONE — A COPIED FROSTBIND IS REFUSED, NOT ROUTED, THE DESIGNER's RULING ON HV §2c BUILT ON THE DESIGNER's *YES, FROSTBIND NEXT*: WITH A SURVIVALIST's DOWNWIND STANDING, A CRYOMANCER's FROSTBIND CHAINS ITS TWO ENEMIES AND LAYS NOTHING ON A THIRD — THE CARRION RUNE OR NONE — WHERE BEFORE IT LAID A FROSTBIND BOUND TO NOBODY. THE BINDING IS LAID WITH THE CARRY HELD OFF, AS SNARE TRAP's SNARE AND VENDETTA's LOCK ARE, AND DOWNWIND's CARD, ITS CHIP AND ITS LINE IN THE COMBAT LOG NAME IT BESIDE THEM. `check_kw` HOLDS IT (21 CHECKS, ELEVEN CONTROLS, EACH BITING ON ITS OWN WORDS); THE BATTERY ON THE TREE THAT LANDS GREEN BUT FOR THE TWO CARRIED REDS, `check_de` 841 / 0 OVER ITS 205 RECORDED TARGETS, EVERY LINE OF ITS PREDICTION HELD, AND EVERY STEP OF LANE A's FLOOR RUN (§4) — THE BLOCKS' READER's REPLY BEFORE THE FIRST LANE EDIT; BALANCE WAITS, THE DESIGNER's WORD: NO FIGURE WAS CHOSEN. NO QUESTION IS PUT; THREE READINGS STAND FOR THE DESIGNER TO CONFIRM, THE CHIEF OF THEM THAT THE REFUSAL IS THE CARD's FLAG RATHER THAN A SECOND CONDITION IN THE CARRY — THE SHAPE THE RULING's RECORD NAMED.**
- **The refusal, built** (§1): two lines around Frostbind's two lays; the carry's own condition unchanged.
- **The bot is untouched and no sim ran** (§2): one copy fewer, no rule or figure moved; no figure on record met the refusal.
- **The room**: twelve closed matters archived; `docs/state.md` closes 7.27 KiB under its ceiling, above the 6 KiB margin.
- **What it does not do**: a Frostbind laid through the door by anything but its card would still be carried — nothing lays one so;
  Frostbind's partner is still found by name (FOUND AT HT); no other carry moved.

## THE RECORD's FACTS, CHECKED AT SOURCE

Read at HEAD (`9c322ae`) before any edit (`report/premises.md`, P1–P9, in KW's work folder), with the rows the blocks' reader
settled.

| Claim | At source | Holds |
|---|---|---|
| The designer ruled a copied Frostbind refused, not routed, and it is unbuilt | `docs/reports/HV.md` §2c (*route it … or refuse it, one condition*); `docs/reports/HX.md` premise row 5, quoting the brief (*RULED: REFUSE THE FROSTBIND COPY … Not routed.*), and §0 item 2 (*one condition in Downwind's carry*); `CLAUDE.md`'s carrier bullet and the state's RULED AND NOT BUILT, each marked RULED, NOT BUILT | yes — the designer's *Yes, Frostbind next* builds it |
| One handler lays a `frostbind` | `battle._resolve_special`'s `"frostbind"` arm: two `_apply_status` calls, the partner stamped on each after both land; no rune, talent, engine or enemy lays one | yes |
| The snare and the lock are refused at their cards, by a flag the carry reads | `battle._carry_withheld`, held around Snare Trap's and Vendetta's one lay each; the carry's condition reads it (HV §2) | yes — the build uses it |
| Today a Frostbind cast beside a Downwind lays a third, partner-less Frostbind | a probe on an unedited HEAD lane (`logs/probe1.log`): every trial, the Carrion rune or none, the third foe carried one bound to nobody | yes — the defect the ruling closes |
| `check_hv` §2a asserts every affliction laid through the door is carried | it lays every affliction with a status row at the door, Broken and the conjunctions aside — `frostbind`, `mocked` and `snared` among them | yes — so the refusal at the card keeps it true (KW's reading 2); the door-laid copy is bound to nobody (FOUND AT KW) |
| Downwind's words name what the wind leaves alone | the card, the chip, the cast's line (`check_hv` §2f holds three), master's row | yes — each gains the third noun |
| Nothing is priced | the refusal removes a copy; no constant moves | yes — balance stays parked |

## §1 — THE REFUSAL

**What a player sees**: with a Survivalist's Downwind standing, a Cryomancer's Frostbind chains its two enemies and nothing else —
before KW the cast also laid a Frostbind on another enemy — with the Carrion rune, on every other one — a chain to nobody that
the chip described as a binding. Every other effect Downwind copies is copied as before. The card and the chip say so — *A snare,
Vendetta's lock and a Frostbind are never copied* — and the cast's line in the combat log: *never a snare, nor Vendetta's lock, nor
a Frostbind*.

**How**: the binding is the card's own bookkeeping, so Frostbind's handler lays its two statuses with the carry held off
(`battle._carry_withheld`) — the mechanism Snare Trap's snare and Vendetta's lock already use (HV §2). The door's carry is
untouched: a Frostbind laid through it by anything but its card is an affliction and is carried, as a door-laid snare or lock is,
and nothing in the game lays one so (KW's reading 2).

**Held by `check_kw`** (21 checks): Downwind standing, a Frostbind on two of three enemies — at a Good, since Frostbind runs no
bar, with the Carrion rune and without — binds its two, each the other's partner both ways, and no third; the log carries no copy;
the hold is released after the cast (§1, §2: a Chill laid next is carried to the third); the carry's condition names no Frostbind
(§3, which prints a door-laid Frostbind's partner-less copy and asserts nothing of it); the words (§4); the record (§5); the two
lays inside the hold (§6).

## §2 — THE BOT, AND NO SIM

**One copy fewer, no rule or figure moved.** The refusal removes the third Frostbind a cast laid beside a Downwind; the bot plays
both cards by the rules it already shares with the player, so the bot census gains no row and **no sim was run** — a sim tests
what a change does in a fight, and `check_kw` §1 drives the one cast this change touches. What the sim's recorded figures cannot
have seen is in FOUND AT KW.

## §3 — WHAT ELSE MOVED

**One gate's record repaired, no assertion moved**: `check_hv`'s header said it could not assert a Frostbind's copy, *owed a
ruling*, and its §2a printed the copy as *owed a ruling, not asserted*. Both say what is built now — a Frostbind cast beside a
Downwind is refused at its card (`check_kw`), and laid through the door it is an affliction, which §2a asserts carried, its
missing partner printed — comment and print only; `baselines.json`'s note for it the same.

**The new gate and its records**: `check_kw.gd` (21 checks; its §9 one check a player's file whether the file is there or not, so the
count is 21 whichever lane runs it); its row in `run_battery.sh`'s list and in `baselines.json` (`check_kw` 21, written after `check_kv`'s);
`check_parse` 281 → 282, one file more; `pin-manifest.json` rebuilt with it; and `docs/reports/IU-rules-census.tsv` — S4-152 (*the
batch that builds the refusal owes the card its words*, NONE, RULED NOT BUILT) re-read HELD by `check_kw` §4, its anchor the new
sentence's; KW-001 written, the refusal, HELD by `check_kw` §1 (KS-001 to KV-001 set the form; the close-read's L4 at KV).

**The documents**: `docs/master.html` (Downwind's row: *a card's own bookkeeping is never copied* — the snare, the lock, and a
Frostbind that chains only the two enemies it was laid on; the stamp); `docs/changelog.html` (KW's entry, newest first);
`docs/design-notes.md` (why refused, not routed; why at the card and not the door — at the top); `CLAUDE.md` (the carrier bullet's
marker off: *built (KW): its binding is laid with the carry held off*, the ruling's own words kept, which `check_hx` §5 holds);
`docs/state.md` (KW's RULINGS OWED and FOUND AT KW with their rows; KV's RULINGS OWED given its own row; RULED AND NOT BUILT
emptied, its heading and line saying why; THE RULES A GATE COULD CHEAPLY HOLD's tally; KQ's note of what its re-take met; the
look-list's KW row; the population row *the sim's recorded figures*; the WHERE; the Next line) and `DoD-archive/state-archive.md`
(KW's cut: twelve closed matters, 6,831 B word for word — the Frostbind's ruled item, built; FOUND AT HT's three closed clauses;
FOUND AT KU's, KH's, KR's, KS's, KT's, KF's, KB's, JW's and JH's closed items, JW's with FOUND AT JV's 47-B pointer to it; KI's item
0, built at KJ —
the room, from 3.54 KiB at the open to 7.27 KiB at the close).

**The game files**: `scripts/battle.gd` (Frostbind's two lays inside `_carry_withheld`; Downwind's chip and its cast's line name a
Frostbind; the carry's comment C and the flag's own comment) and `scripts/classes.gd` (Downwind's card: *A snare, Vendetta's lock
and a Frostbind are never copied*).

## §4 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*), every step with its time, in the order
the work folder's times bear out (`PROGRESS.md` and the files' own times; where they part, both are given):
- **The readings at the open** (17:55:27, `tools/readings_kw.sh open` — one command for the open and the read-back): the player's
  90 files by md5 (`userdata_open_md5.txt`), equal to KV's read-back's; 623 user-data folders; the boot time. The player's folder
  is read only for those md5s and that count: nothing written or launched there.
- **The push check**: `origin/class-merge` at `9c322ae`, local HEAD, no tracked change, at 17:55:28 (`push_open.txt`); and again
  before the landing: `origin/class-merge` at `9c322ae`, local HEAD, no tracked change, at 21:40:21, after the run of record and its read-back (`logs/push_preland.txt`).
- **The record** (`RECORD_KW.md`, the file 17:55:35, its header *written 17:56*): the designer's *Yes, Frostbind next*, verbatim,
  with the question it answered.
- **The routing of record before any edit** (`docs/reports/KW-routing.md`): the subjects (`report/subjects.md`), `route.py` on
  HEAD's state at 17:57:47 — 14 rows matched by a trigger, 10 blocks named by the record, the core read whole — 35 blocks cut
  (`route/route_cut.md`, 17:58:15).
- **A probe on an unedited HEAD lane** (`logs/probe1.log`, 17:59:00, `lanes/probe/kw_probe.gd`; measurements only): Downwind
  standing, a Frostbind on two of three foes laid a third, partner-less Frostbind on the third foe, every trial, with the Carrion
  rune and without — the defect, measured before any edit.
- **The premises at source** (THE RECORD's FACTS above; `report/premises.md`, P1–P9) and the plan (`report/plan.md`, R1–R4), both
  18:00:12.
- **The blocks' reader** (`report/blocks_reader.md`, 18:20:40; 18:21:32 by `PROGRESS.md`): **0 HIGH, 3 MEDIUM, 11 LOW**; every copy the game can make refused
  by the plan's mechanism, the Carrion rune's included. **Its reply came before any lane edit** (the first, 18:22:58,
  `logs/.first_lane_edit`): Lane A's order kept. Every finding taken in REVISION 1 but L11 (the census tables quote old words;
  records, left) and L10 (the index's re-stamps are the build's own `index_stamp.py --write`): M1 `check_kw` §3 no longer asserts the door-laid copy it would entrench — it prints it, and keeps the scan of the
  carry's condition; M2 FOUND AT KW records that no sim figure met the refusal, and the WHERE and the population row carry it; M3
  FOUND AT HT's Downwind clause archived whole rather than re-worded; the LOWs — one grade, since Frostbind runs no bar; the
  bound pair named apart, the reason said; a W3b control for the hold around the second lay; §5's positive needle; master's three
  clauses; the block's last line; the prediction's draws; `check_hv`'s note in `baselines.json`.
- **The documents replayed from HEAD**: every edit a script in `edits/` (`game_kw.py`, `docs_kw.py`, `gates_kw.py`, `state_kw.py`,
  `fill_kw.py`; `check_kw.gd` itself; each kept as it stood before a revision — `.r0`, `.r1` (`check_kw`), `.r2mid` (`state_kw`),
  `*.r2pre`, `*.r3pre`; the routing's `tools/routing_kw.py` beside them), every anchor asserted once, the tree built fresh from a
  clean clone each time (`tools/build_kw.sh`, the documents before the instruments, which read `CLAUDE.md`'s new lines: builds at
  18:22:58, 18:24:12, 18:46:37 and 19:17:47); the landing behind the hash guard.
- **A new gate**: `check_kw`, 21 checks in seven sections; `run_battery.sh` and `baselines.json` (its row; `check_parse` 281 → 282)
  carry it. Its standalone run on the first build (`logs/g0/`, 18:23:43) read 21 / 1 — its own §4 needle read master's sentence
  on one line where that build broke it in two; it reads the row flattened now (`logs/g1/`, 18:23:58: 21 / 0).
- **The first pre-run** (`logs/PREDICT_P1.md`, 18:24:21; `logs/p1/`, 175 targets — 131 gates and 44 suites — on three clones of the build of 18:24:12, to
  18:51:12): `check_kw` 21 / 0, `check_parse` 282, `check_hv` 45, `check_hx` 42, `check_hu` 107, `check_kv` 30, `check_ku` 86 (its
  §10 reads the clone's own user folder); every target green but two — `check_iu` §8, the routing's close list then a placeholder,
  as predicted, and **`check_ec` §2**, which binds a gate's `_flat` copy of master as the raw file and so read `check_kw`'s needle
  across the line break that build put in master's sentence (positional reader A's one OFF-SUBJECT; the sentence stands on one
  line since REVISION 2). The suites' own count lines read by hand; no `SCRIPT ERROR` or `Parse Error`. It left out `check_de`, the
  two scene targets and the harness, which a subset cannot run — recon 1 and the run of record read them.
- **The new text's reader** (`report/new_text_reader.md`, 18:40:09; 18:40:45 by `PROGRESS.md`; on `lanes/read1`, a frozen copy of the build of 18:24:12):
  **0 HIGH, 3 MEDIUM, 11 LOW** — the build matches its words, and every check of `check_kw` can red. Its MEDIUMs, each taken in
  REVISION 2: *two grades* where the gate drives one (the baselines note, KW-001's *why*, this report's §1); `check_hv`'s note said
  *never asserted* where §2a asserts a door-laid Frostbind carried (the note and the gate's header say what §2a asserts and what it
  prints); and FOUND AT HT kept *a Downwind copy of Ruin can skip a detonation* standing alone once its settlement was archived
  (the close-read's M1 too: archived with it). Its LOWs taken — the cast's line quoted as its own, the changelog's Carrion case,
  §3's note, S4-152's line, FOUND AT KW's row, the Next line, comment C's HX §0, §2's FAIL text naming both halves, master's row on
  one source line, the routing's cut bytes, the landing list (written at the close).
- **The close-read** (`report/close_read.md`, 18:44:15; 18:44:43 by `PROGRESS.md`; the 142 blocks KW did not open, and the blocks it edited): **0 HIGH,
  1 MEDIUM, 6 LOW**, the archive word for word, every row within 400 bytes, the room and the tallies true, `index_stamp.py` 0 of
  187 stale. Its M1 the Ruin clause (above); its L1 KQ's note of what its re-take met (the refusal added); L2 FOUND AT KW's row;
  L3 the Next line names the rulings standing elsewhere (THE LADDER's C+D, GU's two prices, the Overrun); L4 S4-152's line; L5 the
  routing's close list (written, each miss ROUTED or NOT ROUTED); L6 the cut's bytes. **Its archive census** — each candidate's
  literals of ten characters or more grepped over the 52 gates that open the state or the archive, its distinctive phrases over
  all 210 at the root and the pin manifest, none held from the state (the literal sweep's shorter words below) — **taken whole at
  High and Medium**: FOUND AT KR's,
  KS's and KT's dice records, FOUND AT HT's three closed clauses, KI's item 0 (built at KJ; the heading `check_kj` §4 reads
  kept), FOUND AT KF's, KB's, JW's (with JV's pointer to it) and JH's process records — with FOUND AT KU's and KH's, KV's
  close-read's two left from KV, and the Frostbind's own item, twelve matters, 6,831 B word for word. **The state closes 7.27 KiB under its ceiling**, above the 6 KiB margin.
- **The positional readers** (B's `route/positional_kw_b.tsv` 18:40:28, its reply 18:41:29; A's `_a.tsv` 18:44:57, its reply
  18:46:11 — both saved on arrival, listed here together; 139 and 161 reads of `lanes/read1`, the build of 18:24:12, every source
  and document read emulated on both trees, the runtime reads settled from the source — REVISION 2's moves left to recon 1):
  **B — 42 STANDS, 67 LINE-SHIFT, 30 IN-PLACE, 0 OFF-SUBJECT, 0 UNPORTED; A — 115, 33, 12, 1, 0.** A's one OFF-SUBJECT is `check_ec` §2's (the first pre-run's red, above): it binds `check_kw`'s
  `_flat` copy of master as the raw file, so a needle across a raw line break reds — the sentence stands on one line since
  REVISION 2. Their soft spots are HEAD's (`check_gw` §2 at 96 of 96; fixed windows in `test_batch_bn`, `test_batch_ce`,
  `test_batch_bt`, `check_eh`, `check_ho`; two index rows at exactly 400 bytes; `check_ec` binding about twenty gates' `_flat` copies as raw) but one: `check_hv` §2f's needle *never a snare, nor
  Vendetta's lock* holds because KW's list keeps that order.
- **REVISION 2** (every reader's findings; the edit scripts kept as `*.r2pre`): the build of 18:46:37 — the tree that lands but
  the fresh reader's mends.
- **The controls** on it (`tools/ctl_kw.py`, its arms and the FAIL words each wants written before the run, W4's anchor pinned to
  the carry's own condition at 18:47:22; `logs/ctl/`, 18:51:39 to 18:52:44, each arm on its own clone, `check_kw` alone, its FAIL
  lines read against the words the arm names): **11 of 11 bit**. W1 the hold removed, W3 around the first lay only, W3b around the
  second only — each §1's *copied a Frostbind onto a third body* and §6's; W2 the hold never released — §1's *still held* and §2's;
  W4 the refusal moved to the door — §3's scan; W5–W8 the card's, the chip's, the cast line's and master's words — §4; W9 CLAUDE.md's
  marker back and W10 the state's item back — §5. **No gate's assertion was repaired** (`check_hv`'s are comment and print), so no
  HEAD-copy arm is owed.
- **Recon 1** (`logs/PREDICT_R1.md` 18:51:49; launched 18:53:06 on lanes/r1, a clone of the build of 18:46:37 — REVISION 2, before
  the fresh reader's mends; `logs/r1.out`, `logs/r1out/`, to 20:16:32): the whole battery, as reconnaissance. **Every line of its
  prediction held**: `check_kw` 21 / 0, `check_parse` 282, `check_hv` 45, `check_ec` 24, `check_iu` 185 / 0 (§8 the close list,
  KW-001's and S4-152's needles), `check_kj` 65, `check_kv` 30, `check_ku` 88; **`check_de` 841 / 0** — KV's 837 and `check_kw`'s
  row's four — 205 of 205 recorded targets swept, 0 off; the two carried reds word for word KV's run of record (`check_cm_live`
  13 / 5; `check_gj` 70 / 1, *the card says +170 gold and the purse moved 190*); the seeded roads at KV's counts (`check_gp` 441,
  `check_go` 369, `check_gf` 104, `check_gv` 1,072, `check_fh` 168, `check_jq` 67, `check_ct_map` 83) — no road cast a Frostbind
  beside a Downwind; the unseeded in their bands (`test_batch_an` 6,021, `test_batch_bk` 130, `check_hk` 170); the harness 22 / 382
  / 8; no `SCRIPT ERROR` or `Parse Error` in its 206 logs.
- **The literal sweep** on that build (`logs/litsweep_r2.tsv`, `.out`, 18:59:05): 31,399 literals, **LOST 11**, none a needle a
  gate reads from the file that lost it — `check_kw`'s own two absences; three words of `check_hv`'s old header (format words and
  keys in `check_he`, `check_jf`, `check_gq`, none of which reads `check_hv.gd`); and six from the state — two from KV's WHERE line
  this batch rewrote (a path, a glossary id), four from its archived matters (a status id, a `CLAUDE.md` block key `check_hx` reads
  in `CLAUDE.md`, a chip word, a data key). **It ran after recon 1's prediction (18:51:49) and launch (18:53:06), against IE §0.5's
  order — the sweep runs before the prediction, which names what it lost**: PREDICT_R1 names none of the eleven; none is read from
  the file that lost it, so none moved a prediction's line (the fresh reader's M2).
- **The fresh reader** (`report/fresh_brief.md`, `report/fresh_read.md`, 19:16:29; on the report assembled before its run of
  record and the read copy `lanes/read2`, the build of 18:46:37): **0 HIGH, 3 MEDIUM, 13 LOW** — the build is what the report says,
  both lays inside the hold, the carry's condition naming no Frostbind, those two lines the only place the game lays one, every
  figure it re-derived reproducing. **Its MEDIUMs, each taken**: the build departs from the shape the ruling's record named — *one
  condition in Downwind's carry* — and the report never said so (reading 2 says it now, in the state and here: the condition is the
  flag, held at the card); the literal sweep ran after recon 1's prediction and launch, against IE §0.5's order (said, above: none
  of its eleven moved a line of that prediction); and `docs/reports/KW-routing.md` contradicted its own cut — THE RULES A GATE COULD
  CHEAPLY HOLD was matched, so ROUTED; KT's and KQ's RULINGS OWED were never opened; one finding of the blocks' reader was left; the
  35 blocks were 39 names, four twice (each mended). **Its LOWs taken**: §1's card and log words told apart and its Carrion case;
  both times given where the file and `PROGRESS.md` part, and every step timed; the sweep's six state words placed; JV's 47-B
  pointer archived word for word with JW's item, so the 6,831 B are the archive's; HX's premise row cited for the ruling's words,
  and the WHERE's citation; `check_hv` §2a's population as it is; the kept copies named; *21 on every lane*; the positional reads'
  tree (read1) and reach; FOUND AT KU's and KH's named; *dice records*; the census's sweep as it was; *175 targets*; THE LADDER's
  *C (or C+D)*.
- **REVISION 3** (the fresh reader's findings; the edit scripts kept as `*.r3pre`): reading 2 names the shape the record named;
  the WHERE cites the ruling at HX §0; THE LADDER's *C (or C+D)*; FOUND AT JV's pointer archived word for word with JW's item; the
  routing record's NEEDED and close list (THE RULES A GATE COULD CHEAPLY HOLD ROUTED, KT's and KQ's RULINGS OWED not opened) and its
  count of the cut; the report's own words — the build of 19:17:47, the tree that lands (the state 525,034 B, 7.27 KiB under).
- **The third pre-run** on it (`logs/PREDICT_P3.md`, `logs/p3/`, the 24 gates that read the state, the archive or the routing
  record, one at a time on a clone beside recon 1, 19:18:04 to 19:23:07): **24 of 24 green at their recorded counts** — `check_kw`
  21, `check_iu` 185, `check_iv` 119, `check_is` 96, `check_it` 42, `check_hx` 42, `check_jr` 87, `check_jh` 264, `check_js` 81,
  `check_jl` 62, `check_jg` 234, `check_jk` 65, `check_jo` 54, `check_kj` 65, `check_ij` 53, `check_iq` 88, `check_jx` 37, `check_ec`
  24, `check_ea` 396, `check_ed` 18, `check_fr` 25, `check_jc` 70, `check_ff` 68, `check_io` 120. The prediction's one miss:
  `check_ec` at 25 — its baseline is 24, and P1's 25 counted the red it then held.
- **The literal sweep on the tree that lands** (`logs/litsweep_r3.tsv`, `logs/litsweep_r3.out`, 19:28:44, before the run of
  record's prediction): 31,399 literals, **LOST 11**, the same eleven, none a needle a gate reads from the file that lost it.
- **The run of record** (`logs/PREDICT_RUN.md` 20:16:52, written after the final tree's literal sweep; the freeze 20:16:53,
  `lanes/b1.md5`, 978 files — the build of 19:17:47, REVISION 3; `logs/run.out`, `logs/rout/`): the whole battery on the frozen
  tree, nothing loaded beside it, 20:16:56 to 21:40:08, exit 0. **Every line of the prediction held**: `check_kw` 21 / 0;
  `check_parse` 282; `check_hv` 45; `check_ec` 24; `check_iu` 185 / 0; `check_kj` 65; `check_kv` 30; `check_ku` 88; **`check_de` 841
  checks / 0 failures / 0 notices, 205 of 205 recorded targets swept, 0 off their recorded line**; the two carried reds word for
  word recon 1's and KV's run of record (`check_cm_live` 13 / 5; `check_gj` 70 / 1, *the card says +170 gold and the purse moved
  190*); the seeded roads at recon 1's counts (`check_gp` 441, `check_go` 369, `check_gf` 104, `check_gv` 1,072, `check_fh` 168,
  `check_jq` 67, `check_ct_map` 83); the unseeded in their bands (`test_batch_an` 6,016, `test_batch_bk` 131, `check_hk` 170); the
  harness 22 / 382 / 8; no `SCRIPT ERROR` or `Parse Error` in its 206 logs.
- **The read-back** (`logs/readback.txt`, 21:40:20, `tools/readback_kw.sh` — the open's command, never re-typed): the frozen tree
  978 files, 978 now, 0 differing; the player's 90 files by md5, 0 differing; user-data folders 623 → 623; the boot unchanged.
- **The listing** (`tools/listing_kw.sh`, the gates that list `docs/reports` or read the newest report, on a clone of the frozen
  tree with this report in): the prediction `logs/lst.pred`, written before the launch; `logs/lst`, `logs/lst.out`: KV's seventeen
  and `check_kw`, on a clone of the run of record's tree with this report in, byte for byte as it lands — every one green at its
  run-of-record count: `check_jt` reads 207 reports, CW to KW, the newest ending on its closing block; `check_jr` §2's line-number
  ceilings held (the report carries none of its spellings, grepped before the launch).

## FOUND AT KW

- **`check_hv` §2a CANNOT SEE A REFUSAL AT A CARD**: it lays every affliction through the door and asserts each carried — a
  Frostbind so laid is copied bound to nobody, the defect the ruling refused, which no card makes; each refusal is held by its
  own drive (`check_hv` §2b, §2c; `check_kw` §1), so a fourth card that lays its own bookkeeping owes a drive of its own.
- **NO SIM FIGURE ON RECORD MET THE REFUSAL**: a figure taken where a Frostbind was cast beside a Downwind counted its copy
  (Trapper's breadth, Cull, Creeping Death's refresh), and none was re-taken; the sim tests the code.

## NEEDS A RULING — NO BALANCE QUESTION OPENS (THE DESIGNER's DEFERRAL); THREE OF KW's OWN READINGS, TAKEN

**None blocks anything** (`CLAUDE.md`'s *DO NOT ASK*): each reading below is built, recorded in `docs/state.md`'s KW's RULINGS
OWED with the same numbers, and the designer's to reverse. **No figure was chosen.**

1. **The refusal, built** (§1) — HV §2c's ruling, answered in HX's brief; the designer's *Yes, Frostbind next*.
2. **At the card, not the door — a departure from the shape the record named.** HV §2c, HX's brief and the state's item named the
   build *one condition in Downwind's carry*; the carry's condition already reads `_carry_withheld`, and KW has the card hold it,
   as the snare and the lock do — one mechanism for the three, so the condition is that flag, held at the card. A Frostbind laid through the door by anything but its card would still be carried, bound to nobody; nothing in the game
   lays one so. **The alternative**: refuse the id at the door as well — one more condition in the carry, and `check_hv` §2a
   leaves it out by name as it leaves out a Break.
3. **The third noun**: *A snare, Vendetta's lock and a Frostbind are never copied* on the card and the chip, and *never a snare,
   nor Vendetta's lock, nor a Frostbind* on the cast's line — the ruling owed the card its words, and these put the Frostbind where
   the other two stand, and in master's row. **The alternative**: the words the designer writes.
4. **Only the binding.** A Chill laid on a bound body is an affliction, and Downwind still carries it (`check_kw` §2). **The
   alternative**: none proposed — the ruling names the binding.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KW added `check_kw`; nothing it runs has passed ten batches. **What found KW's findings, by step**: the probe on an unedited HEAD lane found the partner-less third Frostbind every trial, the Carrion rune or none; the premises
at source found one writer of the binding and the flag the snare and the lock already hold; the blocks' reader found a door-laid
copy the gate would have entrenched, the sim's figures unrecorded, and the room unbudgeted; `check_kw`'s own standalone run found
its master needle reading one line of a sentence the build broke in two; the first pre-run found `check_ec` binding that same
copy as the raw file, which positional reader A found by reading; the controls found every arm biting; the literal sweep found eleven
literals gone, none from a file its holder reads; the new text's reader found *two grades*, a note saying *never asserted*, and a
Ruin clause stranded; the close-read found that clause too, KQ's note, the routing's close list, and twelve closed matters to
archive; positional reader B found nothing off its subject; the fresh reader found the record's shape unnamed, the sweep run after
a prediction, and the routing record contradicting its own cut; the run of record and the listing found nothing — each read what its prediction said it would; the read-back found nothing.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KW ran Lane A's floor (`docs/instrument-rules.md`, *LANE A,
   STRUCTURAL — THE WHOLE FLOOR*): game code, a new gate, every step (§4), the blocks' reader before the first lane edit.
2. **What was decided, and what is out of scope** — the copied Frostbind's refusal, the designer's ruling built on the designer's
   *Yes, Frostbind next*. **Out of scope at KW**: every figure; Frostbind's partner found by name (FOUND AT HT); the conjunctions
   still designed. **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to KW; KI's item 1; the two
   look-list rows left NOT YET (FOUND AT KF). **Parked by the deferral**: KQ's three questions, KP's two, the Edict's wait, and the
   balance items KR's RULINGS OWED item 0 names.
3. **What it was written from** — the designer's words in conversation (`RECORD_KW.md`); HV §2c and HX's brief; `CLAUDE.md`'s
   carrier bullet; every fact about the code as a file and a function (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KW's own stands open; its three readings are taken and stay the
   designer's to confirm (NEEDS A RULING). **RULED AND NOT BUILT's last item is built**; THE LADDER's C (or C+D), GU's two prices and the Overrun stand ruled elsewhere, each the
   designer's content first: the next core system is the designer's.
5. **Not to get wrong**: **a card that lays its own bookkeeping holds `_carry_withheld` around the lay** — the snare, the lock and
   now the Frostbind's two — and owes a drive of its own, because `check_hv` §2a lays every affliction at the door; **the door
   still carries a door-laid Frostbind**, bound to nobody; and **`docs/state.md` stands 7.27 KiB under its 520 KiB** — the
   next batch archives what is closed before it writes.
