# Batch KM — Focus Fire's Ranged Units, a Tier and a Range on the Hover, and Two Zones' Own Art

**THE RECORD IS KM's, WRITTEN ROUND THE DESIGNER's MESSAGE, SAID HERE FIRST**: after playing KL's build (`001e33e`)
on 28 November, the designer wrote six things in one message — kept verbatim in `RECORD_KM.md` in KM's work folder. None sets a
balance figure, so no question was put (the standing word: decide, and report); KM's six readings are taken and listed (NEEDS A
RULING). KM ran **Lane A** by its own reading — a combo's population moved, a plate draws more, a new gate — and ran every step of
its floor, the positional reads among them, which KJ and KL had not (§5).

**THE VERDICT: DONE — GREEN BUT FOR THE TWO CARRIED REDS: THE RUN OF RECORD ON THE LANDING TREE, `check_de` 817 / 0 OVER ITS 199 RECORDED TARGETS, WITH NO REPAIR AFTER IT; THE RECON's ONE RED AND THE SUBSET's TWO REPAIRED BEFORE IT, EIGHTEEN CONTROLS BITING, AND EVERY STEP OF LANE A's FLOOR RUN, THE POSITIONAL READS AMONG THEM (§5).**
- **Focus Fire is every ranged unit's** (§1): the Poison Volley combo's aim, its 15%, its chip, its log line and its words read the
  body's `is_ranged` where they read the archers' `sniper` role, so the warband's ranged healers and the Stillwrought join it.
- **An enemy attack's hover says *Ranged attack* or *Melee attack*** (§2), off the same flag a parry and Tripwire read.
- **The attack line on an enemy's nameplate is bigger and bold** (§2): font 11 (9 before), thickened, on a 16-px row; with six on
  the field the warband's plates stand a little higher, so their foot clears the DEBUG menu.
- **An enemy's hover card names its tier** (§3): *Orc Raider (Tier 1)*, *(Elite)*, *(Boss)*.
- **Alpha reads *tier 3 enemy*** and counts power 3 (§3) — the same seven kinds as the brutes, so no fight moved.
- **The Frozen Plains and the Drowned Barrow fight on the designer's two pictures**, untinted (§4); their maps and events still
  borrow the Forest's art, tinted.
- **Back to the designer: no balance question opens.** Six readings taken (NEEDS A RULING); two findings offered: Pack Tactics' *archer*,
  and the spend lines that trim at 11 (FOUND AT KM).

## THE RECORD's FACTS, CHECKED AT SOURCE

Read on HEAD before any edit (`report/premises.md` in KM's work folder; a scratch probe on a HEAD lane, `tools/probe_km.gd`):

| # | premise | at source |
|---|---|---|
| P1 | Focus Fire acts on the `sniper` role and says *archer* | `_kj_aim`: `if _kj_combo == "Poison Volley" and _kj_has_role(u, "sniper"):`; the probe's Orc Totemist (ranged, a healer) aimed at nobody and wore no chip |
| P2 | every sniper is ranged, so the change only widens | 7 snipers, all `is_ranged`; 8 ranged kinds that are not — seven healers and the Stillwrought |
| P3 | Focus Fire's figure | 15% (`FOCUS_FIRE_PCT`); the record first said 30, mended before any edit |
| P4 | the plate's attack line | font 9 in a 126-px label; 0 of 104 moves alone trimmed, 6 of 43 lines a spend rides |
| P5 | font 11's row | 16 px (`CLAUDE.md`'s THE PLATE, MEASURED) — the plan's 15 was one short, found by the blocks' reader (its P2) |
| P6 | the hover card's title | the unit's name alone |
| P7 | tier-3 kinds and brutes | the same seven (Behemoth, Bog Troll, Brute, Fen Lurker, Hurler, Mossback, Rimehorn) |
| P8 | the two zones' battle art | the Forest's `battle_background_1.png`, tinted (0.7, 0.84, 1.0) and (0.72, 0.86, 0.74) |
| P9 | the designer's images | both 1672×941, the Forest's battle art's size; the map's and the event screen's art is 1122×1402 |

## §1 — FOCUS FIRE's RANGED UNITS

`battle._km_ranged` — a warband body with `is_ranged` — stands where `_kj_has_role(…, "sniper")` stood at the combo's three sites:
the aim (`_kj_aim`), the 15% (`_kj_out_mult`) and the chip (`_kl_combo_chip`). The words: *"Every ranged unit aims at the hero with
the most Poison, and that hero takes 15% more from ranged units."* A Poison Volley warband draws snipers, hexers, skirmishers, tanks
and a healer; its healers (every one ranged) and the Stillwrought now aim their attacks and add 15%, beside the snipers (the Orc
Hexers and Blightcaps among them) that always did. The aim stands below a taunt and a Singled Out hero, as it did. The figure is not touched.

## §2 — THE ATTACK's RANGE, AND A BIGGER, BOLDER LINE

**The hover** (`_intent_hover_text`): every declared move aimed at the heroes adds *Ranged attack* or *Melee attack*, the body's
own `is_ranged` — the flag a hero's parry reads (a melee blow at one hero can be parried, a ranged one only by a hero with
Deflection, an area blow never) and Tripwire reads; so a melee body's spell reads *Melee attack*. A move aimed at its own side says neither.
**The line** (`BattleUnit.PLATE_INTENT_FONT` 11, `PLATE_INTENT_H` 16, `PLATE_INTENT_EMBOLDEN` 0.6 over the default font, made once,
`_intent_font`): an enemy's plate is 77 px (90 with a Rage bar — the four elites' and the Ash-Wrought Tyrant's), 74 and 87 before.
**Six plates at 77 would end at 682, past the DEBUG menu's top at 678**, so `_stack_enemy_plates` lifts a stack whose foot would
pass `ENEMY_PLATE_FLOOR` (674), never above `ENEMY_PLATE_TOP_MIN` (180, two pixels under the MALICE row's foot), and a stack still
too tall closes its gaps, never under a pixel: six with one Rage bar and six with two both stand from 180 to 674. The record's
fallback — the font down to 10 if the stack did not fit — was not taken: the two-Rage stack met that case and closed its gaps
instead, a font kept and four pixels given (the recon found the first lift's top over the Malice count, §5). **No move declared
alone trims; 27 of the 44 lines a Malice spend rides trim** at 11 (7 at 9; every kit read at Ruin), each hover naming both (JL
§1's rule), recorded in FOUND AT KM.

## §3 — THE TIER ON THE HOVER, AND ALPHA's TIER 3 ENEMY

`BattleUnit.tier_tag` follows the name on the hover card (`resist_summary`, its one writer — the plate's hover and the target
zone's): *(Tier N)* for the ordinary kinds, N their power (KJ's tier rule), *(Elite)* and *(Boss)* for the rest, the documents' own
words. A hero's card is unchanged. **Alpha** counts `ALPHA_TIER` (3), read by its words and its rule alike (II §0.7), through
`battle._km_tier3` at its blow, its chip and its Daze; every tier-3 kind is a brute and every brute tier 3, so no fight moved.

## §4 — THE TWO ZONES' OWN ART

The designer's *"the frozen wastes.png"* and *"the drown barrows.png"* are `assets/backgrounds/battle_background_frozen_plains.png`
and `battle_background_drowned_barrow.png`, imported by Godot's own importer in a lane of its own (its editor writes a `.uid` for
every script, which stayed there). `_build_arena` names them and tints nothing; `Run.PLACEHOLDER_TINT` is read by the map and the
event screen alone, whose 1122×1402 art neither zone has. **`*.import` and `.godot/` are ignored by git**: the landing copies the two
`.import` files and the imported textures into the repository beside the tracked PNGs.

## WHAT ELSE MOVED

- **`check_km`**, new: 45 checks over seven sections; on HEAD's code it reds 24 of them, each at the FAIL text of
  the change it holds (`logs/head_km.log`).
- **`check_kl` §7**, repaired to the property it held — a zone on the Forest's battle art wears its tint, a zone on its own none — read
  over every zone of the order; HEAD's copy reds on KM's code at *a Frozen Plains fight's art is tinted* (control K17).
- **`check_di`**'s comment on Alpha's Daze; **`docs/reports/JW-picks.tsv`**, four rows for the stack's gap code (`check_jw` §4);
  **`baselines.json`** (`check_km` 45, `check_parse` 276);
  **`run_battery.sh`** (`check_km` after `check_kl`).
- **The documents**: master's combo table, §4.9's hover and aims, the plate's hover card, the zones' art and the combo words'
  gloss; the changelog; two design notes; the comments of the map and the event screen (*no node art yet*); the routing record.
  `project.godot` never lands (a lane's carries its own name).
- **The state**: three closed blocks archived (THE THREE SPINES, TWO SYNC DESELECTIONS, THE RUNE CHARTER: 3,655 B, none read by a
  gate), because it stood 0.72 KiB under its 520 KiB ceiling; the blocks' reader's and the readers' mends from their quotes.

## §5 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A, STRUCTURAL — THE WHOLE FLOOR*; KM is Lane A by its own reading: a combo's
population moved, a plate draws more, a new gate), each step and where it stood — every step ran; the recon went before the new
text's readers and the close-read (on the code half, HEAD's documents beside it), and the controls and the fresh reader before
the run of record:
- **The push check**: `origin/class-merge` at `001e33e`, local HEAD, at 21:07:30 (`logs/push_open.txt`), and again before the landing: `origin/class-merge` at `001e33e`, local HEAD, at 00:54:58 (`logs/push_preland.txt`).
- **The routing of record, before any edit** (`docs/reports/KM-routing.md`): the subjects at 21:08 against HEAD's state; 45 blocks,
  175,967 B. **The blocks' reader** (`report/blocks_reader.md`, back 21:23, before the first edit reached a lane at 21:26): 28 findings,
  4 HIGH, 9 MEDIUM, 15 LOW, and six of the plan's premises read at source — two HIGH: Focus Fire's 15% (the record's 30) and font
  11's 16-px line (the plan's 15), which moved the stack to the DEBUG menu's line and Alpha's *3* onto a constant.
- **The premises at source** (THE RECORD's FACTS): a scratch probe on a HEAD lane (`logs/p1_probe.log`, `p1_probe2.log`).
- **The documents replayed from HEAD** by `edits/rebuild.sh` and `edits/build_final.sh`, every anchor asserted once, the tree built
  fresh each time; the art imported once in a lane of its own (`edits/import_art.sh`); the landing behind the hash guard (below).
- **The recon** (`logs/r0.out`, `logs/r0out`: the code half on HEAD's documents, 21:33 to 22:55): **one red beside the two carried** —
  `check_ih` §6, the Malice column's top over its count when a six-body warband with two Rage bars lifted to 176 (and still ended at
  684, past the DEBUG menu's top). Repaired in the code: the stack never stands above `ENEMY_PLATE_TOP_MIN` (180, two pixels under
  the MALICE row's foot at 178), and a stack still too tall closes its gaps, never under a pixel; `check_km` §3 drives both six-body
  stacks; `check_ih` 106 / 0 on the repaired code. `check_de` 817 / 1, that red alone: `check_gp`, `check_go` and every seeded gate
  held its count.
- **The new text's readers** (`report/newtext_read_a.md`, `_b.md`, on the tree of 21:38): A, the documents and the code's words — 2 HIGH,
  8 MEDIUM, 12 LOW (the Rage count, five not two; `check_km` §5's changed-power fight drove the chips alone, now its blow and its Daze
  too; an area blow is never parried; the map's and the event screen's *no art yet*); B, the state — 0 HIGH, 6 MEDIUM, 7 LOW (two
  pointers at archived blocks, the Barrow's look row, item 3's reversal). Each mended — four of A's LOW rows (the strike-back's and
  *casters'* words, the hover's range as the body's) after the fresh reader named them — or recorded in FOUND AT KM.
- **The close-read** (`report/close_read_1.md`, `_2.md`): the 123 blocks the routing did not open, 346,980 B, every one whole; 18
  bore on the work, none false, two incomplete (THE BARGAIN DECK's chain; KM's supersession row) — mended, and the routing record's
  third list (`docs/reports/KM-routing.md`).
- **All the positional reads** (`route/` in KM's work folder; KB's tools): 489 — the passes cleared 167 (SAME BY HUNK 131, SAME BY
  OCCURRENCE 25, by window 11), two readers read 322 on the readers' tree against HEAD: STANDS 231,
  LINE-SHIFT 61, IN-PLACE 30, **OFF-SUBJECT 0, UNPORTED 0**; and from the readers' tree to the final one, the delta passes left 48,
  each read by hand and each STANDS (`route/pos_final_verdict.tsv`).
- **The literal sweep** over the final tree (`tools/litsweep.py`; `logs/litsweep_E.tsv`): on the frozen tree, 17 files: LOST 18 — three in `check_kl.gd` (*cast*, *caster*, *hailcaster*, held by other gates over their own haystacks) and fifteen in `docs/state.md` (the three archived blocks' and the replaced WHERE lines' words, each held by a gate that reads it in another file — runes, `CLAUDE.md`, a report, a script); GAINED 702, MOVED 832 — the run settles them (below).
- **The subset** on the tree of 22:57 (`logs/s1`, three clones; 112 targets — the 113 that read the changed documents or the code KM
  moved, less `check_de`, which reads a battery's logs): **two reds, each repaired**: `check_jw` §4 — the stack's four new lines that count the warband (`enemies.size()`) stood outside its census of record, now four S rows in `docs/reports/JW-picks.tsv`; `check_iu` §8 — two of the routing record's close-read lines carried no ROUTED / NOT ROUTED, now each does. Both re-run green on the rebuilt tree (`check_jw` 62 / 0, `check_iu` 185 / 0, 23:25), with `check_km`, `check_kl` and `check_parse`. Every other target at r0's count; `test_batch_an` 6,017 against r0's 6,016 (its unseeded map).
- **The controls** (`tools/ctl_km.py`, `tools/ctl_km.sh`, a watchdog on each; every arm's anchor dry-checked on the final tree before
  the run; the prediction `logs/ctl.pred`; `logs/ctl`): **eighteen arms, three rounds.** Round 1, on the tree of 22:57: seventeen bit; **K5 — the attack line's row back to 13 px — did not**: `check_km` §3 read the label's own height, and a label grows to its font's line whatever row it is given. §3 now reads the line's foot as drawn against the chip row the plate lays under it (73 against 75). Round 2: the fifteen `check_km` arms on the rebuilt tree, fifteen bit (`logs/ctl_b`). Round 3, on clones of the frozen tree of record: **eighteen of eighteen bit** (`logs/ctl_c`) — `check_km`'s seven sections each red at its arm's FAIL words (Focus Fire's role, its words, its log; the range line; the font, its thickening and its row; the stack's floor and its gaps; the tier; Alpha's role, words and log; the art and its tint); `check_kl` §7's repaired property red on the tint put back and on the Forest's art put back (K14, K16), and HEAD's copy of `check_kl` red on KM's code at *a Frozen Plains fight's art is tinted* (K17). On HEAD's code the new gate reads 45 / 24 (`logs/head_km.log`).
- **The run of record** (`logs/a1.out`, `logs/a1out`; the prediction `logs/a1.pred`, written before the launch): launched 23:31:57 on `lanes/E` as frozen at 23:27:06 (`lanes/E.md5`, 9,626 files); ended 00:53:38: **green but for the two carried reds** — `check_cm_live` 13 / 5 (its band) and `check_gj` 70 / 1 (its sanctioned §4), each at r0's FAIL lines; **`check_de` 817 / 0, no notice, 199 of 199 recorded targets at their rows**, `check_km`'s new row of 45 and `check_parse` 276 among them, `check_ih` 106 / 0 (r0's red, repaired), `check_jw` 62 / 0 and `check_iu` 185 / 0 (the subset's two, repaired). Against r0 three more rows moved, each inside the band its row records: `test_batch_an` 6,020 (6,013–6,035; r0 6,016, the subset 6,017), `check_hk` 170 (166–170; r0 168 — its live walk is not seeded), `test_batch_bk` 130 (129–131; r0 131). The prediction (`logs/a1.pred`, written before the launch) held but in that one line: it named `test_batch_an`'s band alone and put every other target at r0's count, and `check_hk` and `test_batch_bk` read off it, inside their bands.
- **The read-back** (`tools/readback_km.sh`, chained after the run; `logs/readback_a1.txt`, 00:53:44): the frozen tree at its 9,626 md5s, none differing; the player's 89 files at the md5s read at the open (`userdata_open_md5.txt`, 21:07:30), none differing; 623 user-data folders, as at the open; no reboot (the boot time as at the open).
- **The fresh reader of the assembled report** (`report/fresh_read.md`, before the run of record): 26 findings, 2 HIGH, 10 MEDIUM, 14 LOW — the tree moved while it read (the controls' second round and `check_jw`'s repair). Its HIGHs: §2's stack figures from before the repair (179, *the combat log's foot*), and *the controls proved* while K5 had not bitten — both mended above. Its MEDIUMs, each mended: the spend-line trims at Ruin (27 of 44), the subset's count (112 of the list's 113), four of A's LOW rows left unmended (now mended), *every step ran, in the floor's order*, the push check before the landing, the positional arithmetic, a claim about roads no log shows, the landing tool still KL's (now KM's, landing the art's ignored half), the record's font fallback not taken, and the `check_jw` round unreported.
- **The listing** (`tools/listing_km.sh`; the prediction `logs/lst.pred`; `logs/lst`): the fourteen gates that list `docs/reports` or read the newest report, on a clone of the landing tree with this report in as it lands — every one green at its run-of-record count: `check_jt` reads 197 reports, CW to KM, the newest ending on its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings).
- **The two ceiling readings**: `CLAUDE.md` 530,945 B at the open and at the close (KM wrote no rule there), 61.50 KiB under its
  580; `docs/state.md` 531,738 B at the open and 530,174 B at the close (−1,564: 3,655 B archived and 2,091 written),
  **2.25 KiB under its 520**, not raised — the room three closed blocks bought.
- **The landing**: `tools/land_km.py`, behind IW's hash guard: the 19 files of the landing tree's own diff from HEAD (`lanes/E`, frozen 23:27:06, `lanes/E.md5`; `tools/land_list_km.txt`, `project.godot` aside, asserted equal to the diff), each copied only where the repository held HEAD's bytes and the tree's bytes were those the freeze recorded; beside them the art's ignored half — the two `.import` files (in the freeze) and their four imported copies under `.godot/imported` (as `edits/import_art.sh` made them), each asserted absent from the repository before it was copied, so the game loads the art without an editor's import; no gate's code names this report by its path; and this report last, after its landing check — no unsubstituted token, the last heading WHAT THE NEXT DECISION RECORD OWES, the four sections named.

## FOUND AT KM

- **PACK TACTICS SAYS *ARCHER* OVER THE `sniper` ROLE**, as Focus Fire did: its bodies are the skirmishers and the snipers, so an Orc
  Hexer, a Blightcap or an Ash Hurler gets it. The designer named Focus Fire alone.
- **A SPEND LINE TRIMS MORE AT 11**: 27 of 44 lines a spend rides trim (7 at 9; every kit at Ruin); no move alone does.

## NEEDS A RULING — NO BALANCE QUESTION OPENS; SIX OF KM's OWN READINGS, TAKEN, NONE A BALANCE FIGURE

1. **FOCUS FIRE READS THE RANGE**, its words following its code. **The alternative**: the words alone, false over the role.
   **Reversing it**: `battle._km_ranged`.
2. **RANGED OR MELEE IS THE BODY's**, on every move aimed at the heroes. **The alternative**: a key a move. **Reversing it**: a line
   of `_intent_hover_text`.
3. **THE ATTACK LINE AT 11, THICKENED, ITS ROW 16 PX**, the stack ending above the DEBUG menu. **The alternative**: 10.
   **Reversing it**: `PLATE_INTENT_FONT`, `PLATE_INTENT_H`, `PLATE_INTENT_EMBOLDEN`, `ENEMY_PLATE_FLOOR`.
4. **THE TIER: *(Tier 1)*–*(Tier 3)* BY POWER, *(Elite)*, *(Boss)***. **The alternative**: a number for all (an elite would read
   *Tier 4*, a boss *Tier 7* or *9*). **Reversing it**: `BattleUnit.tier_tag`.
5. **ALPHA COUNTS THE TIER** (`ALPHA_TIER`). **The alternative**: the words over the `brute` role. **Reversing it**: `battle._km_tier3`.
6. **THE IMAGES ARE BATTLE ART; THE MAP AND THE EVENT SCREEN KEEP THE FOREST's, TINTED.** **The alternative**: the images there
   too, cropped to the tall frame. **Reversing it**: `_build_arena`'s `bg_by_zone`; `Run.PLACEHOLDER_TINT`.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KM ran Lane A's whole floor. **What found KM's findings, by step**: the premises at source found Focus Fire's 15%
(the record's 30); the blocks' reader found the 16-px line (the plan's 15), the DEBUG menu the taller stack would reach, the figure
a text states read off no constant (Alpha's *3*), four HIGH state claims and the supersession table; the new text's readers found
the Rage count (five, not two), `check_km` §5's changed-power fight driving chips alone, an area blow's parry, and the rest of their 35 rows; the
close-read found two incomplete blocks; the positional reads found nothing off its subject (489: 322 read, 167 cleared by the passes); the recon found the Malice column over its count when the taller stack lifted (`check_ih` §6); the subset found the stack's four new reads of the warband outside `check_jw` §4's census and two routing lines with no ROUTED (`check_iu` §8); the controls found `check_km` §3's row check vacuous (K5) and proved every section of `check_km` and `check_kl` §7's repair red on the defect each names; the fresh reader found the report's stale stack figures and the K5 claim.
**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KM ran Lane A's floor by its own reading.
2. **What was decided, and what is out of scope** — the designer's six items, built. **Still open, the designer's**: KJ's RULINGS
   OWED items 1–8; KK's three readings, KL's six and KM's six; KI's item 1; the two look-list rows left NOT YET (FOUND AT KF);
   Pack Tactics' *archer* (FOUND AT KM); and a look at KL's chips and floats and at KM's bigger line, tier, range and two zones' art in play.
3. **What it was written from** — `RECORD_KM.md`; the probes' logs; `docs/reports/KM-routing.md`; the blocks' reader; every fact
   about the code as a file, a function and a quoted line.
4. **The open questions, both branches decided** — KM's six readings are taken, each with its alternative and its reversal.
5. **Not to get wrong**: **a combo's words follow its code** — *ranged unit* is `is_ranged`, never a role; **a text's number is read
   off the constant its rule reads** (`ALPHA_TIER`); **a taller plate moves the warband's stack**, whose foot must clear the DEBUG
   menu; **new art needs its import beside it** — `*.import` and `.godot/` are ignored, and a missing texture throws in `_build_arena`.
