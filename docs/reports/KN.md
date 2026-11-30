# Batch KN — The Words Match the Game: Pack Tactics, a Brand's Turns, a Taunt, the Attack Line

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KM landed (`72c17d1`), the designer played its build and asked *"what do you
think we should tackle next"*. The answer recommended a playtest, then a cleanup of four places where the game's words did not match
what it does — Pack Tactics' *archer*, a Brand's and a Silence's chip turns, the taunt cards against Blood in the Water, and the
attack line's trimmed spend lines — then a fresh balance read. The designer: *"lets do a cleanup run"*. One question was put with
its options, the recommendation first — who gets Pack Tactics — and the designer picked *"Fix the words only (Recommended)"*.
Their words and the question's, whole, are kept verbatim in `RECORD_KN.md` (KN's work folder). The
record names no lane; KN declares **Lane B** by its own reading (§5).

**THE VERDICT: DONE — GREEN BUT FOR THE TWO CARRIED REDS: THE RUN OF RECORD ON THE LANDING TREE, `check_de` 817 / 0 OVER ITS 199 RECORDED TARGETS, WITH NO REPAIR AFTER IT; THE TWO SUBSETS' FOUR REDS REPAIRED BEFORE IT, THE GROWN GATE TWO-ARMED AND ITS FLOOR's CHECK BITING, AND EVERY STEP OF LANE B's FLOOR RUN, WITH TEN STEPS BEYOND IT, A FRESH READER OF THIS REPORT AMONG THEM (§5). THE CHIPS AND THE LINE ARE READ BY THE GATES AS THE GAME DRAWS THEM; NO PERSON HAS SEEN THEM IN A FIGHT YET.**
- **Pack Tactics says *skirmisher and sniper*** (§1): its words named *archer*, and its code has always read the `sniper` role, so
  an Orc Hexer, a Blightcap or an Ash Hurler got it unsaid. The words now name the role and say a chip marks each; who gets it is
  unchanged — the designer's pick.
- **A Brand's and a Silence's chip says the turns it binds** (§2): *on its next 3 turns* where it read *4 turns left*, *this turn
  and its next 2* inside the hero's own turn, *fades before its next turn* where it binds none, and the Silence's own words name
  no turn; and the hover of the move that lays one counts a Fleeting fight's cut, read off the fight's bargain, never the target, where it
  promised three turns of a Brand that binds none.
- **A taunted body of a Blood in the Water warband says nothing pulls it** (§3), and the glossary's taunt says so; Goading Roar's
  words name when its cut pays (while the taunt lasts and he stands, those bodies too). The taunt cards keep their words.
- **No attack line trims** (§4), every enemy's every move walked at Ruin: a line too long for the plate at 11 takes one size
  down, 10, and no further — the plate's rule (II §0.5, the designer's, written for a bar's value; KN reads it as binding the line)
  — and one still too long shows the spend's mark alone before the move: 22 of the 44 lines a spend rides. The hover names both.
- **`check_km` holds the four**: §3 repaired to the fit, §8 new (45 → 67); HEAD's code reds 14 of them, each at the FAIL
  text of the change it holds, and the floor's own check reds alone on the built tree set back to 8. `check_hf`'s Goading Roar row re-pointed to the new words, and `check_jp` §3's digest told of them.
- **Back to the designer: no balance question opens at KN.** Pack Tactics' was put and answered; five of KN's own readings are
  taken (NEEDS A RULING).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read on HEAD (`72c17d1`) before the first edit script was written, by a scratch probe on a HEAD lane (`tools/probe_kn.gd`;
`logs/p1_probe.log`) and the source:
- **Pack Tactics' bodies**: `_kj_out_mult`'s Swarm branch reads `_kj_has_role(body, "skirmisher") or _kj_has_role(body, "sniper")`;
  its words, *"Each skirmisher and archer of the warband deals %d%% more for every other body of it standing."* The seven `sniper`
  kinds are the Orc Archer, the Orc Hexer, the Spore Lobber, the Blightcap, the Ash Hurler, the Hailcaster and the Blight-Speaker.
  A Swarm warband draws skirmishers, snipers, bulwarks and menders (`Run.THEMES`). **Holds.**
- **The chip's count**: `_refresh_chips` writes *"%s (%s turn%s left)"* off the status's clock for every timed status. A Brand laid
  for 4 read *4 turns left*, 3 after its bearer's tick; a Silence laid for 2 read *2*, then *1*. The clock ticks in
  `tick_statuses`, which the turn calls before the unit acts. **Holds** — the off-by-one stands outside the bearer's own turn,
  after it as before it, not only *until the hero's turn begins* as FOUND AT KK put it.
- **The hover's count**: `_intent_hover_text` reads the data's laid count less one; on a hero with Fleeting's
  `mod_status_turns` it still read *on that hero's next 3 turns*, where `add_status` lays the Brand for one (`FLEETING_TURNS` 3,
  never under one). **Holds.**
- **The taunt**: `STATUS_INFO`'s Mocked reads *"Must attack the taunter."*, the glossary's short the same; Blood in the Water's
  own words already say *regardless of taunts*; Goading Roar's cut is read off the attacker's `mocked`, so it pays on a body the
  taunt does not pull. **Holds.**
- **The trims**: 27 of 44 lines a spend rides trim at 11 (17 fit; at 8, 39 fit; at 7, 43); no move alone trims (105 of 105 fit).
  **Holds** (KM's figure).

## §1 — PACK TACTICS' WORDS

*"Each skirmisher and sniper of the warband deals 8% more for every other body of it standing (a chip marks each)."* The code is
untouched: its bodies are the two roles, as they were. **Why *sniper***: it is the game's own name for the role the code reads, and
the chip KL gave every body a combo works through shows the player which bodies carry it. The designer was asked who should get it
and picked the words only; the two others put — the skirmishers and every ranged unit, as Focus Fire reads since KM (the ranged
menders a Swarm warband draws joining), and every body of the warband — would each have given the bonus to more bodies; the
options said *harder*, and no sim measured it. `PACK_TACTICS_PCT`'s comment says *sniper's* too.

## §2 — A BRAND's AND A SILENCE's TURNS

A clock ticks at its bearer's turn start, before it acts (`tick_statuses`), so outside that turn an affliction that binds its
bearer's own turns binds one fewer than its clock reads, and inside it, its clock ticked, the turn it is in and the rest.
`BattleUnit.bearer_turn_words` says that for the two such statuses (`BattleUnit.BEARER_TURN_STATUSES`, the one list since KN:
`battle.gd`'s name reads the unit's): *on its next N turns*, *on its next turn*, *fades before its next turn*; and inside the turn
*this turn* or *this turn and its next N*. A unit knows it is inside its own turn by `_turn_ticked`, set when its clock ticks
while its plate is the active one and cleared when the plate is set again; the chips are redrawn when a turn that ticked them
closes. The Silence's own words, below the head, name no turn — *"Only its basic attack, on each turn it binds (a Silence)."*,
its glossary's short line the same (its long entry, read apart from any turn, keeps *on that hero's next turn*) — where *"On this hero's next turn"* would have denied the head inside the turn and after it. Every other
status says its clock as before (*Exposed (4 turns left)*). **The hover**: `_intent_hover_text` lays the count as a hero's clock
takes it — Fleeting's cut, never under one — less one, and where that is none it says *which fades before that hero's next turn*.
The cut is read off the fight's bargain (`_active_modifier`), which stamps every body alike, never off the target: the hover never
says who a blow is aimed at (HZ §1a, the designer's). The first build read the target and threw on a freed one in the subset; the
second read the hero side, and `check_is` §4, which sorts every function that builds a hero-side pool, redded on it (§5).

## §3 — A TAUNT BLOOD IN THE WATER DOES NOT PULL

A body of a Blood in the Water warband still takes a taunt — its clock runs and Goading Roar's cut pays on it — but nothing pulls
it (`_choose_enemy_action`, KL). Its chip now reads *"Taunted, but its warband ignores taunts (Blood in the Water)."*
(`BattleUnit.MOCKED_UNPULLED_DESC`, laid by `battle._kn_status_desc` at the status door), and no glossary line beside it says it must
attack; every other body's Mocked reads as it did. The status door's own add line is kept whole — `check_hu` §2a holds it by its
text — and the description rides in a copy of the status's row. The glossary's Mocked entry adds *"A warband with Blood in the
Water ignores taunts."*; Goading Roar reads *"Enemies he taunts deal 25% less damage while his taunt lasts on them and he stands."*,
where *while they must attack him* named a condition its cut never read; *and he stands*, because a taunt on a fallen Warrior
cuts nothing (its HF block). `check_jp` §3, whose digest of the runes asks that no rune's words move unrecorded, carries the old words
among a later batch's moves (`RUNES_MOVED_SINCE`), as KB's renames are. **The cards keep their words**: Blood in the Water's own words
name the exception, and the player meets it on the taunted body; a clause on Mocking Blow alone would leave the Eye of the Storm,
Vendetta and the bear's roar promising the same pull (NEEDS A RULING, 3).

## §4 — THE ATTACK LINE FITS

`set_intent_plate` takes the line and, where a spend rides, its short form; `_intent_fit` finds the larger of `PLATE_INTENT_FONT`
(11) and `PLATE_INTENT_FONT_MIN` (10) at which the line holds its row as the label's own font draws it, and where neither does,
the short form — the spend's mark alone before the move, *▲ · → Bone Smash* — is set at the larger it fits. **Why one size and no
further**: the plate's own rule, the designer's (II §0.5, `CLAUDE.md`'s THE PLATE, MEASURED), written for a bar's value — a value
too wide takes the next size down, *"AND THAT SIZE IS THE FLOOR"*, dropping its parenthetical rather than shrinking past
readable — which KN reads as binding the line too (NEEDS A RULING, 4); and KM's ask was a bigger line. The first build stepped down to 8 (five short forms, 17 lines at 9 or 8), and the new text's reader named the rule it
crossed; the spend's name is the part dropped. At Ruin, every kit: 44 lines a spend rides, set at 11 (38) and 10 (6), **22 in the
short form**, none trimmed at the size it is set; every move alone at 11, as before. **Why not a second row**: a taller plate
moves the warband's stack, which KM fitted between the Malice row and the DEBUG menu.

## WHAT ELSE MOVED

- **`check_km`**: §3 repaired — it counted the trimmed spend lines and asked only those for a hover naming both; it now asks that
  none trims at the size it is set, that each is set at 11 or 10, and that every one's hover names both — and §8, new: Pack
  Tactics' words and chip (exactly its skirmishers and snipers, of a raider, an Orc Hexer and an Orc Shaman), a Brand's and a
  Silence's chip laid, inside the bearer's turn and after it, the Silence's own words naming no turn, a Fleeting hero's Brand, an
  Exposed's clock beside them, the Blightcap's hover plain and on a Fleeting fight, a Swarm body's taunt and a Blood in the Water
  body's, the glossary's taunt and Goading Roar's words. 45 → 67. On HEAD's code (`logs/head_km2.log`, after the run of record) it reads 67 / 14, each FAIL the change
  it holds: §3's 27 trims, Pack Tactics' words (two), the Brand's and the Silence's chip (six, the Silence's own words among them),
  the Fleeting hover, the Blood in the Water chip (two), the glossary, Goading Roar. §3's floor — each line at 11 or 10 — cannot red
  on HEAD, which sets every line at 11; on the built tree with `PLATE_INTENT_FONT_MIN` set back to the first build's 8
  (`logs/ctl_floor.log`, lane D, restored after) it reds alone: *a line a spend rides is set at [9, 8], outside 10 to 11*.
- **`check_hf`**: its table's Goading Roar row carries the rune's new words (338, unmoved). **`check_jp`**: §3's rune digest puts
  Goading Roar's old words back before it is taken (33, unmoved).
- **`baselines.json`**: `check_km` 67; `check_hf`'s note. **`pin-manifest.json`**: regenerated after `check_ed` read the
  edited tree against HEAD's manifest — 2,468 → 2,471, `check_km` §8's three new needles.
- **The documents**: master's Pack Tactics row, the Mocked and Silenced rows, Goading Roar's line, the Branded sentence, §4.9's
  spend-line sentence and the plate's *larger than the plate's figures*; the changelog; four design notes; the state (below).
- **The state**: KN's RULINGS OWED and FOUND AT KN; the WHERE's batch lines; the look-list's KN row; five lines KN made false mended
  (FOUND AT KL's taunt item, FOUND AT KJ's *archer*, KM's item 3, the WHERE's sim line, KL's FOUND row's triggers); **FOUND AT KM and
  FOUND AT KK archived**, every item in each closed by KN's work (`DoD-archive/state-archive.md`, *ARCHIVED AT KN*).

## §5 — VERIFICATION

**Lane B's floor, by KN's own reading** (`docs/instrument-rules.md`, *LANE B, CONTENT*): the words of a combo, a rune and the
glossary, and how the plate shows rules already in the tree — no kind added, no rule moved, no figure, aim or roll moved, and
`check_km` grown rather than a gate made new. **What Lane B's sentence does not name, said here**: KN's words ride code — the chip's
turn words and the line's fit are new functions in `unit.gd`, the hover's count new code in `battle.gd`'s `_intent_hover_text`, on
paths every fight runs — so KN took steps beyond the floor: the premises at source, a HEAD arm of the grown gate and a control of
its floor, the literal sweep (twice), two subset recons, the new text's reader, the read-back, the listing, and a fresh reader of
this report. It parses, it runs, the existing gates pass, the count, the push check, the landing
and the two ceiling readings are the floor's own:
- **The push check**: `origin/class-merge` at `72c17d1`, local HEAD, at 12:43:54 (`logs/push_open.txt`), and again before the landing: `origin/class-merge` at `72c17d1`, local HEAD, at 20:41:08 (`logs/push_preland.txt`).
- **The premises at source** (THE RECORD's FACTS): a scratch probe on a HEAD lane (`logs/p1_probe.log`), and the same probe on the
  first build (`logs/d_probe.log`).
- **The documents replayed from HEAD** by `edits/rebuild.sh` and `edits/build_final.sh`, every anchor asserted once, the tree built
  fresh each time; the landing behind the hash guard (below).
- **It parses**: `check_parse` 276 / 0 on every build and in the run of record, no `Parse Error` or `SCRIPT ERROR` in its stream.
- **The grown gate, two-armed**: `check_km` 67 / 0 on the built tree; on HEAD's code the final copy reads 67 / 14
  (`logs/head_km2.log`) and the first build's read 66 / 13 (`logs/head_km.log`), every FAIL the change it holds, and the floor's
  own check reds alone on the built tree set back to 8 (`logs/ctl_floor.log`; WHAT ELSE MOVED). `check_ed` read the edited tree against HEAD's manifest before
  the manifest was regenerated (`PROGRESS.md`; its log rewritten by the re-run after the repair): one BROKEN pin — `check_hu` §2a holds the status door's add line by its text, which KN's first edit
  had changed; the line is kept whole since and the description rides a copy of the row — and three UNRECORDED, `check_km` §8's.
- **The literal sweep** (`tools/litsweep.py`): first on the thirteen files the first full build changed (`logs/litsweep_D.tsv`,
  HEAD against that build; its total, 30,811 literals, printed and not kept): **LOST 9**, each benign — *while they must attack him* in two files (`check_km`'s own absence needle), and seven held
  by gates that read them in other files (*CLOCK*, `check_el`, master's §6c; *add_status*, `check_it`'s function window in
  `unit.gd` and `check_ig`'s call census; *status_turns*, *overrun*, *backgrounds/*, *they*); GAINED 152, MOVED 761. Then, after the run, on the fourteen files the landing carries, HEAD against the frozen tree (`logs/litsweep_E.tsv`,
  `logs/litsweep_E.txt`): 30,815 literals; **LOST 12** — the first sweep's nine and three more, each benign: *Taunted enemies deal 25% less damage while they must attack him.* from `check_hf.gd`'s table, which `check_jp` holds as the old words it puts back for its rune digest (it reads the runes, never that file); *On its next turn* from the glossary and *next turn,* from `battle.gd`, `check_km` §8's own absence needles for the Silence's words; every holder green in the run of record, which read this tree; GAINED 172, MOVED 840.
- **The subset recon s1** (`logs/s1`, three clones of the first full build, 17:58 to 18:28; the prediction `logs/s1.pred`): the 160
  targets that read a file KN changes, less `check_de`, which reads a battery's logs, and the scene `check_map_screen`: **two reds**
  — `check_jp` §3, *player content was authored or changed … ["runes"]*, its digest of the runes asking that no rune's words move
  unrecorded (repaired: Goading Roar's old words among `RUNES_MOVED_SINCE`), and **`check_gv` 1072 / 0 with four SCRIPT ERRORs**,
  *Left operand of 'is' is a previously freed instance* in `_intent_hover_text` — the first build's hover read the declared target,
  and a fight `check_gv` drives freed it (gone: the hover reads the fight's bargain). Every other target at KM's count or inside its band
  (`check_hk` 168, `test_batch_an` 6,018, `test_batch_bk` 131); `check_iu` 169, its Lane B count.
- **The new text's reader** (`report/newtext_read.md`, on the first full build): **2 HIGH, 3 MEDIUM, 6 LOW**. Its HIGHs: the
  Silence's own words still said *next turn* below a head that said otherwise (mended: its row's words and its glossary's short line name
  no turn, `check_km` §8 reads the body), and master's *larger than the plate's figures* false of lines set at 8 — which led to the
  plate's own floor, II §0.5's *one size down*: the line now steps to 10 and no further (§4). Its MEDIUMs: the WHERE's lane line
  paraphrased the floor (rewritten in its words), four comments KN's work made false (Goading Roar's, JL's trim; the hover's two
  *never its target* stand, the hover reading the fight's bargain), and the design note's *the few long lines*. Its LOWs: Goading Roar's
  *and he stands*, §8's header, FOUND AT KJ's line, the other statuses' Fleeting hover (FOUND AT KN), the stale *one read site*
  comments on `mod_status_turns` (stale before KN: `_apply_status`'s Fleeting read beside it; left), and *no line is cut off* said of
  the walk (the changelog names it).
- **The subset recon s2** (`logs/s2`, three clones of the rebuilt tree; the prediction `logs/s2.pred`; 161 targets, `check_km`
  among them): **two reds, each repaired**: `check_jp` §3 again — its rune digest reads each rune's words with their figures filled (`Runes._load` resolves the tokens), so the old words go back as *25%*, not as the token; and `check_is` §4, *a function builds a pool on the hero side that nobody sorted — ["_intent_hover_text"]* — the second build's hover read the hero side, and §4 sorts every function that calls `_hero_side()` (gone: the hover reads the fight's bargain, `_active_modifier`). `check_gv` 1072 / 0 and no SCRIPT ERROR; every other target at s1's count or inside its band (`test_batch_an` 6,020), `check_km` 67 / 0. Then, on the tree rebuilt with both repairs (`logs/d3_*`): `check_parse` 276, `check_ed` 18, `check_km` 67, `check_jp` 33, `check_is` 96 and `check_hf` 338, each / 0, and the five that read the hover — `check_gv` 1072 / 0 with no throw, `check_kj` 65, `check_hz` 106, `check_jl` 62, `check_ih` 106.
- **The run of record** (`logs/a1.out`, `logs/a1out`; the prediction `logs/a1.pred`, written before the launch): **green but for the two carried**, as predicted: `check_cm_live` 13 / 5 and `check_gj` 70 / 1, their FAIL lines KM's run of record's word for word; every target at KM's run-of-record count but three — `check_km` 45 → 67, `check_iu` 185 → 169 (its Lane B count, read off the *Last batch* line) and `test_batch_an` 6,020 → 6,021 (unseeded, inside its band); `check_hk` 170 and `test_batch_bk` 130 at KM's; the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any of its 200 logs; **`check_de` 817 / 0, 0 notices, 199 of 199 recorded targets at their rows**. Launched 19:17:08, done 20:38:44, exit 0.
- **The read-back** (`tools/readback_kn.sh`, chained after the run; `logs/readback_a1.txt`, 20:38:50, saved whole after the fresh reader found its first copy cut): the frozen tree at its 9,655 md5s, none differing; the player's 90 files at the md5s read at the open (`userdata_open_md5.txt`, 12:43:54), none differing; 623 user-data folders, as at the open; no reboot (the boot time as at the open).
- **The fresh reader of this report** (on the report as first assembled, after the run, read-only, its brief barring the player's folder): **3 HIGH, 7 MEDIUM, 8 LOW**, every one a claim of the report's and none of the tree's documents (each grepped in the frozen tree's state, master, changelog and design notes). Its HIGHs: `test_batch_bk`'s count (130, KM's, not the subsets' 131); the closing block's lane line, the paraphrase the new text's reader had named, mended in the WHERE and not there; and §1's *would each have made a Swarm fight harder*, the options' words and no sim's (said so, the second option named whole — the reader took it as every ranged unit alone; it was the skirmishers and every ranged unit). Its MEDIUMs: Goading Roar's quote cut before *and he stands*; the glossary's long Silence entry, unchanged, keeps *next turn*; the verdict's *no attack line trims* without its walk; the read-back's saved copy cut short of the tree's line; the designer's question and the options not kept verbatim in the record (added), and a claim that the options were checked before they were put (struck); the floor called the designer's for the line, where II §0.5 was written for a bar's value (said as KN's reading); and the literal sweep said to cover KN's files, where it read the first build's thirteen (run again on the fourteen). Every LOW mended but the chip quote's line break, which the quote shows as a space. The listing ran again on the mended report.
- **The listing** (`tools/listing_kn.sh`; the prediction `logs/lst.pred`; `logs/lst`): the fourteen gates that list `docs/reports` or read the newest report, on a clone of the landing tree with this report in as it lands — every one green at its run-of-record count: `check_jt` reads 198 reports, CW to KN, the newest ending on its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings).
- **The two ceiling readings**: `CLAUDE.md` 530,945 B at the open and at the close (KN wrote no rule there), 61.50 KiB under its
  580; `docs/state.md` 530,174 B at the open and 532,136 B at the close (+1,962: 1,310 B archived and 3,272
  written), **0.34 KiB under its 520**, not raised — FOUND AT KM and FOUND AT KK archived, both closed by KN's work.
- **The landing**: `tools/land_kn.py`, behind IW's hash guard: the 14 files of the landing tree's own diff from HEAD (`lanes/E`, frozen 19:17:03, `lanes/E.md5`; `tools/land_list_kn.txt`, `project.godot` aside, asserted equal to the diff), each copied only where the repository held HEAD's bytes and the tree's bytes were those the freeze recorded; no gate's code names this report by its path; and this report last, after its landing check — no unsubstituted token, the last heading WHAT THE NEXT DECISION RECORD OWES, the four sections named.

## FOUND AT KN

- **ROT BRAND's CARD SAYS 3 TURNS ON A FLEETING FIGHT, WHERE IT BINDS NONE**: the hover's computed line says it fades since KN, and
  the data's description beneath it still reads *for 3 turns*; Choking Hex's and Stillness's *on that hero's next turn* likewise.
  Not fixed: a card's words are the data's, and the bargain's own words say every status lasts 3 less.
- **EVERY OTHER STATUS's HOVER SAYS THE DATA's TURNS ON A FLEETING FIGHT** (the new text's reader): *Applies Doomed for 2 turns*,
  laid for one; KN counts the cut for a Brand and a Silence alone, the two whose turns bind their bearer.
- **FOUND AT KK's CHIP ITEM UNDERSTATED ITS REACH** (the premises): the chip's count was off outside the bearer's own turn, after
  that turn as before it — not only from the landing until the hero's turn began. KN's chip reads the turn either way.

## NEEDS A RULING — NO BALANCE QUESTION OPENS; FIVE OF KN's OWN READINGS, TAKEN, NONE A FIGURE

0. **Answered and built: PACK TACTICS' WORDS, NOT ITS BODIES** (*"Fix the words only (Recommended)"*).
1. **THE CHIP SAYS THE TURNS BOUND, NOT THE CLOCK**, for a Brand and a Silence alone. **The alternative**: the clock less one with no
   turn read (wrong inside the bearer's turn). **Reversing it**: `BattleUnit.bearer_turn_words`.
2. **THE HOVER COUNTS THE FIGHT's FLEETING CUT**, off its bargain, never the target (HZ §1a), and a Brand that binds none says it fades; the
   Silence's own words name no turn. **The alternative**: the card's count. **Reversing it**: `kn_laid` in `_intent_hover_text`.
3. **THE TAUNT CARDS KEEP THEIR WORDS**; the exception is told on the taunted body's chip, in the glossary and by the combo.
   **The alternative**: a clause on every card that taunts (Mocking Blow, the Eye of the Storm, Vendetta, the bear's roar).
   **Reversing it**: `_kn_status_desc`.
4. **ONE SIZE DOWN, 10, THEN THE SHORT FORM** — the plate's floor (II §0.5), read for the line — so 22 of the 44 lines a spend rides show the spend's
   mark alone, its name in the hover. **The alternatives**: down to 8, five short forms and 17 lines at 9 or 8, under the size KM
   was asked to raise; two rows and a taller plate. **Reversing it**: `PLATE_INTENT_FONT_MIN`.
5. **THE BOTS STILL TAUNT IN BLOOD IN THE WATER**: the sim's policy is left, so no sim figure moves. **The alternative**: a bot that
   knows. **Reversing it**: none written.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KN ran Lane B's floor. **What found KN's findings, by step**: the premises at source found FOUND AT KK's chip item
understated; `check_ed`, read against HEAD's manifest before it was regenerated, found the status door's add line held by `check_hu`
§2a, and KN's first edit changing it (kept whole since); the literal sweep found nothing a reader holds; the subset s1 found `check_jp` §3's rune digest and the hover's read of a freed target (`check_gv`'s four throws); the new text's reader found the Silence's words below its head, the plate's floor KN's first line crossed (II §0.5), the lane line's paraphrase, four stale comments, the design note's *the few long lines* and six LOWs (one now FOUND AT KN's
second item); the subset s2 found `check_jp` §3's digest reading the runes' words with their figures filled, and `check_is` §4's census of every function that builds a hero-side pool; the floor's control showed §3's size check bites; and the run of record found nothing — its two reds are KM's, their lines word for word; and the fresh reader of this report found three wrong claims and seven loose
ones, every one in the report and none in the tree (§5).

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KN ran Lane B's floor by its own reading (`docs/instrument-rules.md`,
   *LANE B, CONTENT*): words, and how the plate shows rules already in the tree — no kind added, no rule moved, no figure, aim
   or roll moved — with new code on paths every fight runs, for which it ran steps beyond the floor (§5).
2. **What was decided, and what is out of scope** — the cleanup of four, the designer's; Pack Tactics' words only, the designer's
   pick. **Out of scope at KN**: every figure; who gets Pack Tactics; the taunt cards' words; the bots' taunt; Rot Brand's card on a
   Fleeting fight (FOUND AT KN). **Still open, the designer's**: KJ's RULINGS OWED items 1–8; KK's three readings, KL's six, KM's six
   and KN's five; KI's item 1; the two look-list rows left NOT YET (FOUND AT KF); the fresh balance read, offered as a later step.
3. **What it was written from** — the designer's words and answer in conversation (`RECORD_KN.md`); the state's FOUND AT KM, FOUND
   AT KK and FOUND AT KL (the four items as found); `docs/reports/KM.md`, `KK.md` and `KL.md`; every fact about the code as a file, a
   function and a quoted line (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KN's own stands open; its five readings are taken (NEEDS A RULING).
5. **Not to get wrong**: **a status's clock and the turns it binds are two counts** — outside its bearer's own turn they differ by one
   — so a word that names turns says which; **the status door's add line is held by its text** (`check_hu` §2a), so a change at the
   door rides beside it; and **a regenerated pin manifest blesses what it reads** — run `check_ed` on HEAD's manifest first.
