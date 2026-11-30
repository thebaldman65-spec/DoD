# Batch KO — A Fleeting Fight's Turns, Counted in the Enemy's Intent Hover

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: after KN landed (`a3f25bd`), the designer played its build and asked *"what do you
think we should tackle next"*. The answer recommended a fresh balance read and named a smaller option, the *Fleeting words fix* —
FOUND AT KN's two items. The next-step box put the two as buttons. The designer clicked *"Balance read"* and stopped it before
anything ran, then wrote *"fleeting words fix"*. Their words are kept verbatim in `RECORD_KO.md` (KO's work folder). The designer's
words name no lane; KO declares **Lane B** by KN's reading of it (§5), and the record's *Lane B* is that declaration.

**THE VERDICT: DONE — GREEN BUT FOR THE TWO CARRIED REDS: THE RUN OF RECORD ON THE LANDING TREE, `check_de` 817 / 0 OVER ITS 199 RECORDED TARGETS, WITH NO REPAIR AFTER IT BUT ONE WORD OF THE STATE's, EQUAL BYTES, ITS NEEDLES PROVED UNMOVED; THE GROWN GATE TWO-ARMED, FOUR CONTROLS EACH BITING, AND EVERY STEP OF LANE B's FLOOR RUN, WITH STEPS BEYOND IT, A FRESH READER OF THIS REPORT AMONG THEM (§5). THE HOVERS ARE READ BY THE GATE AS THE GAME BUILDS THEM; NO PERSON HAS SEEN THEM IN A FLEETING FIGHT YET.**
- **Every status line in an enemy's intent hover counts a Fleeting fight's cut** (§1): Fleeting takes `Run.FLEETING_TURNS` off
  every status laid, never under one, and KN's hover counted that for a Brand and a Silence alone — Carrion Mark said *Applies
  Doomed for 2 turns* where the fight lays it for one. Every status line now says the turns the fight leaves it.
- **And the hover says why** (§2): where that line moved, or the move's own words — or a Malice spend's riding it — state two or
  more turns (Rot Brand's *for 3 turns*, a guard's, a Rally's), the bargain's own words follow the move's — *Fleeting:
  Every status applied lasts 3 turns less (never below one).* — wrapped at 44 onto two lines after *turns*, since a tooltip
  does not wrap. Beside a Brand or a Silence, whose words count the turns the hero is held — one fewer than the clock the
  bargain cuts — it ends by saying what that status binds here: for today's three, each laid for one turn on a Fleeting fight,
  *so here it binds no turn*. The moves keep their words.
- **`check_km` holds both** (§9 new, 67 → 78): every kind's every move at Ruin, alone and beside each spend its body can buy, on a
  Fleeting fight and off one; and a fight laid Fleeting from its start, where every move's status is laid on a hero and every
  own-side move whose words state turns is cast, each status at the hover's count and each move at its words' count, cut. HEAD's code reds six of the eleven, and four controls
  each red what they break.
- **Back to the designer: no balance question opens at KO.** Two of KO's own readings are taken (NEEDS A RULING).

## THE RECORD's FACTS, CHECKED AT SOURCE

| Claim (the record's, or the plan's) | At source | Holds |
|---|---|---|
| FOUND AT KN: Rot Brand's card says 3 turns on a Fleeting fight, the hover's line saying it fades | HEAD's hover, driven by the grown gate on a HEAD lane (`logs/head_km.log`): *Applies Branded, which fades before that hero's next turn* above *Brands one hero for 3 turns*, nothing after | yes |
| FOUND AT KN: every other status's hover says the data's turns there | the same drive: *Applies Doomed for 2 turns* on a Fleeting fight; 40 of the 43 status lines unmoved (the three a Brand or a Silence lays are KN's; the walk counts a move again beside each spend its body can buy; the fight laid Fleeting lays 26 statuses on a hero, each once) | yes |
| Fleeting cuts every status a body is laid, never under one, a battle-long one untouched | `unit.gd` `add_status`: `if turns > 0:` / `turns = maxi(turns + mod_status_turns, 1)`; `battle.gd` stamps `mod_status_turns = -Run.FLEETING_TURNS` | yes |
| The durations the warband's own words state go through that door | `_apply_status` for the guards (`BODYGUARD_TURNS`), Rally, Entrench, Submerge and Regalia (`battle.gd`) | yes |
| A tooltip does not wrap, so a long line runs wide | FOUND AT JH's chip line; `_wrap_words` wraps the Malice row's lines at 44 | yes — the note is wrapped |

## §1 — EVERY STATUS LINE COUNTS THE CUT

`_intent_hover_text` reads the fight's bargain once (`_active_modifier() == "fleeting"`, KN's read: never the target, which the
hover never names, HZ §1a) and counts the cut for the status the move lays: a status laid for N says `max(N − cut, 1)` turns, a
Brand and a Silence the turns that leaves them bound (KN's wording), a battle-long status untouched. Off a Fleeting fight nothing
moves. KN's `kn_laid` is `ko_laid` now, read by both branches.

## §2 — THE BARGAIN's WORDS FOLLOW THE MOVE's

The move's words are the data's and say what it lays in any fight; rewriting them per fight would be a second copy of every
figure. So the words stay, and where the hover's line moved or the words state two or more turns (`_ko_names_turns`: a count of
two or more before *turn* or *turns*; one is the floor, and *next turn*, *each turn* and the cooldown line name no count), the
modifier's own name and words follow them — `Run.MODIFIERS["fleeting"]`, its figure read off `FLEETING_TURNS` — wrapped at 44 by
`_wrap_words`, before the reach. A spend riding the move counts: a Rally's *for 3 turns* is cut too. **A Brand's and a Silence's
words count the turns they hold a hero**, one fewer than the clock the bargain cuts (a clock ticks before its bearer acts), so the
bargain's sum read against their words would come out a turn long: beside those two the words say what the status binds here — for today's three, each laid for one turn on a Fleeting fight,
*so here it binds no turn*, as the line above them says. 87 of the 149 hovers walked carry the words on a Fleeting fight, 3 of them a Brand's or a Silence's;
none carries them off one.

## WHAT ELSE MOVED

- **The documents**: `master.html` (its stamp; §4.9's hover sentence), `changelog.html` (KO's entry), `design-notes.md` (KO's why),
  `docs/state.md` (KO's rulings and findings, the WHERE, a look-list row, two mended lines — KN's ruling 2's reversal and the
  WHERE's sim line — and the index; after the run, one word of the WHERE, `logs/mend_proof.txt`) and
  `DoD-archive/state-archive.md` (FOUND AT KN, both items closed by KO).
- **`baselines.json`**: `check_km` 67 → 78. **`pin-manifest.json`** regenerated (2,471 pins, the count unmoved).
- **Nothing else**: no figure, aim, roll, kind or rule; no rune, glossary or data file.

*No §3 or §4 at KO: its change is two sections, and §5 keeps the number KN's report gives its verification.*

## §5 — VERIFICATION

**Lane B's floor, by KN's reading of it** (`docs/instrument-rules.md`, *LANE B, CONTENT*): the words a hover shows of rules
already in the tree — no kind added, no rule moved, no figure, aim or roll moved — and `check_km` grown rather than a gate made
new. **What Lane B's sentence does not name, said here**: KO's words ride code — the hover's count and the bargain's block are
new lines in `battle.gd`'s `_intent_hover_text`, on a path every enemy declaration runs — so KO took steps beyond the floor: the
premises at source (by the grown gate's HEAD arm), four controls, the literal sweep (twice), a subset recon, the new text's
reader, the read-back, the listing, and a fresh reader of this report. It parses, it runs, the existing gates pass, the count,
the push check, the landing and the two ceiling readings are the floor's own:
- **The push check**: `origin/class-merge` at `a3f25bd`, local HEAD, at 10:33:56 (`logs/push_open.txt`), and again before the
  landing: `origin/class-merge` at `a3f25bd`, local HEAD, branch `class-merge`, at 13:05:02 (`logs/push_preland.txt`).
- **The premises at source** (THE RECORD's FACTS): the grown gate on a HEAD lane (`logs/head_km.log`, `logs/head_km2.log`) drives
  every kind's every move on a Fleeting fight, which is FOUND AT KN's two items read off the game, not off the state's words.
- **The documents replayed from HEAD** by `edits/rebuild.sh` and `edits/build_final.sh`, every anchor asserted once, the tree built
  fresh each time; the landing behind the hash guard (below).
- **It parses**: `check_parse` 276 / 0 on every build and in the run of record, no `Parse Error` or `SCRIPT ERROR` in its stream.
- **The grown gate, two-armed**: `check_km` 78 / 0 on the built tree; on HEAD's code it reads 78 / 6 (`logs/head_km2.log`), every
  FAIL §9's — the walk's guard (nothing noted), 40 status lines (43 less the three a Brand or a Silence lays, KN's), the bargain's
  words absent, and Rot Brand's, Choking Hex's and Carrion Mark's by name; the first build's §9, before the reader, read 74 / 6
  there (`logs/head_km.log`; predicted five, the sixth its walk guard). **Four controls** on copies of the built tree
  (`logs/arms2.pred`, each predicted before its launch; `logs/ctl_guard.log`, `ctl_bearer.log`, `ctl_door.log` and
  `ctl_words2.log`): the bargain's block without its Fleeting guard reds §9's words check
  alone, *off a Fleeting fight* (78 / 1: the reader's HIGH, repaired, bites); the Brand's and Silence's clause dropped reds three
  (78 / 3); `add_status`'s floor set to 2 reds §9's two door checks and KN's §8 Brand chip, which reads the same door (78 / 3, one
  past the prediction; its FAIL text says *65 own-side moves* where 20 were cast, counting the statuses they lay — a word
  left for the batch that next touches §9, since it prints only on a red); and the words test switched off reds §9's words check alone (78 / 1; the first build's copy of it read
  74 / 1, `logs/ctl_words.log`). `check_ed` 18 / 0 on each build, each reading the manifest
  regenerated beside it (2,471 pins, the count unmoved). It never read HEAD's manifest, which KN's closing block asked, so
  after the run HEAD's manifest and the landing tree's were diffed (`logs/manifest_head_vs_E.txt`): the same 2,471 pins,
  three `check_km` holder references one line down (§9's header comment), nothing else.
- **The literal sweep** (`tools/litsweep.py`): first on the nine files the first full build changed (`logs/litsweep_D.tsv`, HEAD
  against that build): **LOST 3**, each benign — *Applies*, *Applies* with its space, and *on that hero's next
  turn*, all three FOUND AT KN's words in `docs/state.md`, archived, and each held by `check_hz` or `check_km` against the hover,
  never the state; GAINED 56, MOVED 452. Then, after the run, on the nine files the landing carries, HEAD against the frozen tree
  (`logs/litsweep_E.tsv`): 30,852 literals, done 13:09:06: **LOST 3**, the same three as the first sweep, each benign as there; **GAINED 92**, 82 of them `check_km.gd`'s own new literals counted in itself, and the other ten each benign — FOUND AT KN's three moved into the state archive, two *Applies* in the changelog's entry, two moves' names (*Choking Hex*, *Carrion Mark*) in `check_km`'s baseline note, and the bargain's three clauses in `battle.gd`, which `check_km` §9 reads; MOVED 524. The run of record, on the same tree, read every gate that holds any of them green.
- **The new text's reader** (`report/ko_diff.patch` and frozen copies in `report/read1/`, on the first full build; its reply
  `report/newtext_read.md`, saved from the session after the fresh reader found it kept nowhere): **1 HIGH, 4 MEDIUM,
  8 LOW**. Its HIGH: §9's *off a Fleeting fight* check could not fail — the bargain's words wrap at 44 and the check read
  the hover unflattened (repaired: the hover is read flattened, and the control above bites). Its MEDIUMs: beside a Brand or a
  Silence the bargain's sum read against the card's words came out a turn long (mended: the clause *so here it binds no turn*);
  the reason given for a hero's cards was not the rule KO built (the reading struck; FOUND AT KO's second item); FOUND AT KO's
  *laid* meant the opposite of KO's own word and over-reached (reworded, Chilled's and Burn's lines named right); and §9 checked
  the hover against a copy of its own formula (grown: a fight laid Fleeting, where every move's status is laid on a hero and every
  own-side move whose words state turns is cast, the caster at 1 health — Submerge's condition — each read at the door). Its
  LOWs, all mended: a word in a FAIL text, the kinds walked counted, ruling 2's reversal named whole, master's sentence naming a
  spend's words, the design note's *already counts* scoped, the changelog's battle-long exception, the words test's comment, and the width check's own bucket; and, KO's own beside
  them, *intent hover* for *attack hover* in the titles.
- **The subset recon s1** (`logs/s1`, three clones of the rebuilt tree, 11:07 to 11:41; the prediction `logs/s1.pred`): the
  battery's targets less `check_de`, which reads a battery's logs, the scene `check_map_screen` and the run harness's three —
  195. **No red but the two carried** (`check_cm_live` 13 / 5, `check_gj` 70 / 1, KN's lines), **and one throw past the
  prediction**: 190 at KN's run-of-record count, fails and throws; four of the five that moved as predicted
  (`logs/s1_compare.txt`): `check_km` 78, the unseeded `check_hk` 168, `test_batch_an` 6,022 and `test_batch_bk` 131 inside
  their bands; and `check_ct_map`, which threw (*Identifier not found: Run*) — a scene, which the subset runner cannot run and
  the prediction did not set aside. The run of record ran it as a scene: 83 / 0.
- **The run of record** (`logs/a1.out`, `logs/a1out`; the prediction `logs/a1.pred`, written before the launch): **green but for the two carried**, as predicted: `check_cm_live` 13 / 5 and `check_gj` 70 / 1, their FAIL lines KN's run of record's word for word; every target at KN's run-of-record count but two — `check_km` 67 → 78 and `test_batch_an` 6,021 → 6,016 (unseeded, inside its band); `check_iu` 169, `check_hk` 170 and `test_batch_bk` 130 at KN's; the run harness's three gates 22 / 382 / 8; `check_map_screen` complete and `check_ct_map` 83; no `SCRIPT ERROR` or `Parse Error` in any of its 200 logs; **`check_de` 817 / 0, 0 notices, 199 of 199 recorded targets at their rows**. The prediction born 11:42:20, the tree frozen 11:42:27 (`lanes/E.md5`, 9,678 files), launched 11:42:33, done 13:04:20, exit 0.
- **The read-back** (`tools/readback_ko.sh`, chained after the run; `logs/readback_a1.txt`, 13:04:26): the frozen tree at its 9,678 md5s, none differing; the player's 90 files at the md5s read at the open (`userdata_open_md5.txt`, 10:34:13), none differing; 623 user-data folders, as at the open; no reboot — the boot time as at the open (the script's line cuts both readings at 30 characters, so the whole of each was appended below it after the run).
- **The fresh reader of this report** (on the report as first assembled, after the run, read-only, its brief barring the player's folder: `report/fresh_brief.md`; its reply `report/fresh_read.md`): **0 HIGH, 4 MEDIUM, 18 LOW**, all but three of them claims of the report's. Its MEDIUMs: s1's `check_ct_map` throw, one past its prediction, called expected (said so); `check_ed` said to read HEAD's manifest, where every run read the one regenerated beside it (said so, and the two manifests diffed: the same pins); the record's *Lane B* read as the designer's (said as KO's declaration); and the new text's reader's reply kept nowhere (saved, and its eight LOWs told apart from KO's own *intent hover*). The tree's one: the state's WHERE named the hover KO changed *the enemy's attack hover* — mended after the run, equal bytes, with a needle proof (`logs/mend_proof.txt`). Every other LOW mended in this report but two, which stand in the tree as the run read them: `check_km` §9's cast FAIL text, counting statuses where it says moves (named in the controls' line), and `baselines.json`'s `check_km` note, which says the own-side moves are cast *at the hover's count* where they are read at their words' count, cut.
- **The listing** (`tools/listing_ko.sh`; the prediction `logs/lst.pred`, born 13:05:58, the mend added before the launch; `logs/lst`, `logs/lst.out`, done 13:29:32): the fourteen gates that list `docs/reports` or read the newest report, on a clone of the landing tree with this report in as the fresh reader's mends left it (only this line written after) and the state's mend applied — every one green at its run-of-record count: `check_jt` reads 199 reports, CW to KO, the newest ending on its closing block; `check_jr` §2's line-number ceilings held (the report carries none of its spellings, grepped before the launch). A practice run on a stand-in copy before the fresh reader read the same (`logs/lst0.out`).
- **The two ceiling readings**: `CLAUDE.md` 530,945 B at the open and at the close (KO wrote no rule there), 61.50 KiB under its
  580; `docs/state.md` 532,136 B at the open and 532,348 B at the close (+212: 458 B archived and 670
  written), **0.13 KiB under its 520**, not raised — FOUND AT KN archived, closed by KO's work.
- **The landing**: `tools/land_ko.py`, behind IW's hash guard: the 9 files of the landing tree's own diff from HEAD (`lanes/E`, frozen 11:42:27, `lanes/E.md5`; `tools/land_list_ko.txt`, `project.godot` aside, asserted equal to the diff), each copied only where the repository held HEAD's bytes and the tree's bytes were those the freeze recorded — `docs/state.md` with KO's one post-run mend applied to those bytes (equal bytes, `edits/mend_ko.py`; its needle proof `logs/mend_proof.txt`; the listing ran with it in); its rows in `logs/land.out`; no gate's code names this report by its path; and this report last, after its landing check — no unsubstituted token, the last heading WHAT THE NEXT DECISION RECORD OWES, the four sections named.

## FOUND AT KO

- **THE LOG SAYS THE DATA's TURNS, NOT THE FIGHT's, ON A FLEETING FIGHT** (the new text's reader): the line `_apply_status` writes
  for any status, Poison's, and a Rally's, an Entrench's and a Submerge's print the figure before the cut — *(3 turns)* where the
  fight lays one; Chilled's and Burn's read the clock and are right. Not fixed: KO's ask was the hover.
- **A HERO's OWN CARD STATES THE DATA's TURNS ON A FLEETING FIGHT, WITH NOTHING AFTER IT** (the new text's reader): a card whose
  words state turns stands where a guard's did before KO. KO first took it as a reading — no counted line beside the card
  disagrees — and the reader showed that reason is not the rule KO built (a guard has no counted line either, and carries the
  bargain's words). Not fixed: KO's ask was the enemy's hover.

## NEEDS A RULING — NO BALANCE QUESTION OPENS; TWO OF KO's OWN READINGS, TAKEN, NONE A FIGURE

0. **Answered and built: THE FLEETING WORDS FIX** (the designer's pick of the two put, *"fleeting words fix"*).
1. **EVERY STATUS LINE COUNTS THE CUT** on a Fleeting fight, a Brand's and a Silence's the turns bound (KN's item 2 widened).
   **The alternative**: the data's turns for every status but those two. **Reversing it**: `ko_laid` in `_intent_hover_text`.
2. **THE MOVES KEEP THEIR WORDS; THE BARGAIN's FOLLOW THEM**, where the line moved or the words state two or more turns, a
   Brand's and a Silence's ending *so here it binds no turn*. **The alternative**: each move's words rewritten for the fight (a
   second copy of every figure), or the bargain's words on every hover of a Fleeting fight. **Reversing it**: the bargain's
   block in `_intent_hover_text` (`_ko_names_turns` its words test).

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

**None new.** KO ran Lane B's floor. **What found KO's findings, by step**: the grown gate's HEAD arm read FOUND AT KN's two items off the game, the premises at source; the literal sweep found nothing a reader holds in the file it reads; the new text's reader found §9's *off a Fleeting fight* check unable to fail, the Brand's and the Silence's sum a turn long, the hero cards' reason false, FOUND AT KO's own word turned round and §9 checking a copy of its own formula — the last grown into a fight laid Fleeting, whose first run found that Submerge waits for its caster under half health; four controls showed each arm bites, one of them past its prediction; the subset s1 found nothing but its expected and `check_ct_map`'s throw, a scene its prediction did not set aside; the run of record found nothing — its two reds are KN's, their lines word for word; and the fresh reader of this report graded nothing HIGH and four claims MEDIUM — `check_ct_map`'s s1 throw called expected and `check_ed` never read against HEAD's manifest among them — and the state's WHERE naming the hover by another word, mended after the run with a needle proof.

**Named apart, whose silence is their work** (JT §2): the push check, the two readings, the freeze and the hash guard.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); KO ran Lane B's floor by KN's reading of it
   (`docs/instrument-rules.md`, *LANE B, CONTENT*): the hover's words, no figure, aim or roll, `check_km` grown, with steps
   beyond the floor (§5).
2. **What was decided, and what is out of scope** — the Fleeting words fix, the designer's pick. **Out of scope at KO**: every
   figure; the log's turns and a hero's own cards (FOUND AT KO); the fresh balance read, put again as the recommendation at KO's close.
   **Still open, the designer's**: KJ's RULINGS OWED items 1–8; the readings KK to KO; KI's item 1; the two look-list rows left
   NOT YET (FOUND AT KF).
3. **What it was written from** — the designer's words in conversation (`RECORD_KO.md`); the state's FOUND AT KN (both items as
   found); `docs/reports/KN.md`; every fact about the code as a file and a function, with a quoted line where one decides it (THE RECORD's FACTS).
4. **The open questions, both branches decided** — none of KO's own stands open; its two readings are taken by KO and stay the designer's to confirm (NEEDS A RULING).
5. **Not to get wrong**: **a tooltip does not wrap** — a new hover line goes through `_wrap_words`; **the hover reads the fight's
   bargain, never its target** (HZ §1a); and **`docs/state.md` stands within a few hundred bytes of its 520 KiB** — the next batch
   archives before it writes.
