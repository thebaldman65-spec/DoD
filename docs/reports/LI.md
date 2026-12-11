# Batch LI — The Special Path Fixed

**THE RECORD IS A CONVERSATION, SAID HERE FIRST**: asked which batch should come next, with the recommendation to fix the
special path (about a dozen cards run their own code and skip the ordinary hit step, so bonuses their texts promise never
reach them), the designer answered **"wording choices are fine as is, i dont like the hero team up idea, fix special path"**
(10 December, 21:29; `RECORD_LI.md` in LI's work folder, verbatim). Three decisions: LH's wording calls are kept; hero
team-ups are off the list; and the special path is fixed in the code's direction, the kit review's D2 option (a)
(save-backups/LG-review/REPORT.md, outside the repository), with LE's rulings 1 (a) and 4 (a) (`docs/reports/LE.md`, NEEDS A
RULING), each the recommended option. **No question was put back**: `CLAUDE.md`'s *DO NOT ASK*, and balance parked by the
designer's word (1 December, after KQ). LI declares **Lane A**: it changes how every damaging card resolves, a rule other
work derives from.

**THE VERDICT: DONE — THE SEVENTEEN HERO CARDS THAT DEAL THEIR OWN DAMAGE OR BREAK NOW TAKE THE GENERAL
BONUSES AND CUTS AN ATTACK TAKES, THROUGH ONE SHARED DOOR OF FUNCTIONS THE STRIKE LOOP CALLS TOO; WHEELING CUT STRIKES EVERY
ENEMY BEFORE IT LAYS ITS GUARD OR EDGE; THE OCCULTIST'S FOUR DEBUFFS MARK RUIN UNDER THE OLD GODS. NO FIGURE WAS MOVED ON
PURPOSE; SIX CALLS WAIT ON THE DESIGNER (NEEDS A RULING). THE RUN OF RECORD ON THE FROZEN TREE HELD EVERY LINE OF ITS
PREDICTION: `check_de` 877 / 0 / 0 OVER 214 TARGETS.**
- **The door** (§1): the general terms the ordinary attack path applies, written inline in `_resolve`'s strike loop until
  now, are functions; the strike loop calls them where the lines stood, and the 17 hero card arms that deal their own blow
  call the same ones. Bonuses and cuts alike, so a card's own blow is paid as a strike is, though it never crits (the
  glossary says so since LI).
- **Wheeling Cut** (§2) strikes every enemy for the damage and Break its card states, then lays its guard or edge.
- **The Occultist's four debuffs** (§3) mark Ruin under the Old Gods, as a debuff an attack lays does.
- **The hover and the documents** (§4): the card hover adds Resonance, Surge and Empower on every card; sixteen sentences in
  the rules, the combat rules, the glossary, `docs/master.html` and one `classes.gd` comment that said where a general term is
  read, or that a card's own blow reads none, now say what is paid.
- **What it does not do**: no card's own figure moved (five arms lost their own copy of a term the door now pays, so it pays
  once); the crit, the miss, Block and parry stay the ordinary attack's; the companion's blow is untouched (§7).

## IN PLAIN WORDS

- **What changed for a player.** Seventeen hero cards deal their damage or their Break by a rule of their own: Cinderfall,
  Winter's Toll, Twin Hunt (the hero's blow), Gut Rip, Precision Strike, Feint, Shield Slam, Killing Frost, Pyre Wake,
  Breaking Darkness, Requiem, Cull, Harvest, Guard Change, Wildfire, Reprisal and Suffering. Until now each skipped nearly
  all the bonuses an ordinary attack gets. Now they get them: under Surge, Cinderfall's three blows went from 18, 15 and 18
  to 22, 18 and 22 in LI's own test, Shield Slam from 23 to 36 (30 without Surge: a Swordmaster's Aggressive stance now reaches it) and Suffering from 18
  to 22. Exhortation, Warcry, Zeal,
  Hunter's Mark, Resonance, the Invoker's bonus, Grudge, Long Watch, Bared Plate, the damage and Break talents, and Exposed
  and Elemental Weakness on the target all count. A Berserk charge makes one damaging blow of such a card land twice as
  hard.
- **The other side counts too.** An enemy's guard or brace, and the Hollow Crown's ward, now lessen these cards' blows as
  they lessen an attack. So does the caster's own stance: a Swordmaster (Seasoned Fighter) lands these cards' blows 30%
  harder in Aggressive and 10% lighter outside it, as an attack.
- **Wheeling Cut** now hits every enemy, as its card always said, before it lays its guard or edge.
- **The Occultist with the Old Gods**: Mass Hysteria, Umbral Sigil, Penance and Breaking Darkness now mark Ruin, as the
  Old Gods' text says every debuff does.
- **The card's hover** shows Resonance, Surge and Empower on these cards too, because they are now paid.
- **What did not change.** No card's own numbers. The crit, the miss, Block and parry still belong to ordinary attacks. A
  companion's blow is as before. Balance stays parked: these cards receive what the other cards receive, and the designer
  sets any figure once the core systems are in.
- **The other two answers.** LH's rune and engine wording stands as written and its calls are closed. Hero team-ups are off
  the list of systems on offer; bounties stay on it.

## THE RECORD's FACTS, CHECKED AT SOURCE

- **The designer's words** were said in this conversation on 10 December and are copied verbatim into `RECORD_LI.md`.
- **The review's D2 (a)**, quoted from save-backups/LG-review/REPORT.md §8: *one shared door for the damage bonuses, so every
  damaging card gets the Invoker's bonus, Resonance, Arcane Surge, Berserk, Grudge, Long Watch and Bared Plate, and the
  tooltip matches what is paid*; it names Wheeling Cut (LE's H1) as still needing its own blow, which LE's ruling 1 (a) gives.
- **The divert at HEAD**: `_resolve` (battle.gd 11371) sends every card with a `special` to `_resolve_special` (11667–11668:
  `if ab.special != "":` then `await _resolve_special(attacker, ab, target, grade, dmg_mult)`) and runs the strike loop only
  in its `else:`. `_resolve_special` (22442) holds 178 arms in one `match`, no default.
- **The strike loop's terms were inline**: `CLAUDE.md`'s EZ block (*~84 terms written INLINE inside `_resolve`'s strike loop
  … There is no function to call*). LI moved them into the functions §1 names, each line the same statement at its
  function's indent (two tabs less for most), with four edits that move no strike (§1).
- **Who deals a blow in an arm**: LI's census of the special handlers (`report/census_special.md` in LI's work folder, 61
  rows) found 18 hero arms that land the caster's own damage or Break through `take_hit` inside the arm: the 17 LI routes
  through the door, and Blood Price's Blood Debt bill, which is not a strike and stays out (§5's *one bill*). It found **no
  enemy arm that does** (the two enemy moves that hurt a hero re-enter `_resolve` as copies without their `special`).
- **The hover at HEAD**: `_damage_line` (8489) multiplied Resonance, Surge and Empower only under `if ab.special == "":`
  (8498), LG's guard, whose comment named the day a shared door pays them on the special path.
- **LH's items**: the state's LH RULINGS OWED, at HEAD, holds items 1 to 5; *"wording choices are fine as is"* answers items 1
  to 3 (the texts, the ES grant, the wording calls); item 4's special-path half is what LI builds; its pairs half (the review's
  D3) and item 5 stay open.

## §1 — THE SHARED DOOR

**THE PIECES.** Each is a run of the strike loop's own lines at HEAD, moved whole into a function placed after `_resolve`
and called by the strike loop where its lines stood. Four edits move no strike: the blow's school (`ab.dmg_type`) and a laid
status's id became parameters, *deals a blow* (`ab.damage > 0`) became `_blow_deals`, which a card that strikes from its arm
also passes, and the one armor-bypass `if` split, the general bypasses to `_blow_armor` and the card-keyed ones staying in the
loop. A strike-loop card carries no `special` but Wheeling Cut, whose own `damage` it reads, so each reads as it did
there.

| function | what it holds (HEAD's lines) |
|---|---|
| `_blow_deals` | whether a card deals a blow: its own `damage`, or a `DAMAGE_SPECIALS` arm (Exhortation's, the Opening's and Fault Line's guards read it) |
| `_blow_lead` | the attacker's leading terms: Rally, Divine Wrath, Zeal, Surge, Blood Tribute, the warband's boosts (12794–12867) |
| `_blow_marks` | the marks on the target: Exposed Nerve's read, the Trapper's breadth, Vulture, Bonecracker (13115–13169) |
| `_blow_spends` | what a cast spends or reads once: Exhortation's and the Opening's share, Clarity, Profligate, Empower, Overburn, Grudge (13173–13278) |
| `_blow_guard` | the rest of the hero's terms and the target's cuts: Warcry, Hunter's Mark, Resonance, the school and stance bonuses, Shielded, the guards' recipes (13291–13891); the blow's school is a parameter, so an arm that deals a school its card does not name (Harvest, nature) is read as it lands |
| `_blow_ward` | the ward and the defensive terms: Exposed, High Guard, a Perfect brace's mitigation, the hold window (13901–14055) |
| `_blow_resist`, `_blow_armor` | the resistance terms (Elemental Weakness, the White Flame rune) and the armor terms (pierce, Crushing Blows, Through and Through, the Open Guard) (14059–14132) |
| `_blow_bd` | the Break terms: Fault Line, Broken Will, the Breaker runes, Bared Plate, the brace (14259–14303) |
| `_blow_spill`, `_blow_communion`, `_blow_broke`, `_blow_old_gods`, `_blow_exhort`, `_blow_opening`, `_blow_resonance` | the hooks a landed strike runs (a card's own blow runs the spill and the Break moment, through `_special_landed`): Long Watch's spill, Blood Communion (the strike loop's alone), the Break moment (the stat, the impact, No Quarter's refuel), the Old Gods' Ruin, the two once-a-cast spends, Resonance built once a damaging cast |

**THE SPECIAL PATH's THREE CALLS.** `_resolve` sets `_special_cast` at the divert (the cast's counter flag, the brace, Clarity
and Profligate, the spends unread, the blows counted) and puts the previous one back after the arm, so a nested cast keeps
its own. An arm calls `_special_raw` on its blow's figure before resistance and armor (the lead, marks, spends, guard and
ward, in the strike loop's order; Exhortation and the Opening read once at the first blow and paid on every blow of the
cast; Berserk doubling one blow, a charge a blow), `_blow_resist` and `_blow_armor` where it already read a resistance or
armor, `_special_bd` on its Break, and `_special_landed` after `take_hit` (Long Watch's spill and the Break moment: the
tally, the impact, No Quarter's refuel). **Blood Communion and Tithe stay the strike loop's**: their read site waits on the
talent's own batch (`CLAUDE.md`, JG §1.3, the designer's); the candidate's landing paid them until the close-read found it
(§9), and the call came out. A
direct call of `_resolve_special` outside a cast pays no bonus: `_special_raw` and `_special_bd` return the figure unchanged
when no cast is set, though `_special_landed` still runs the Long Watch's spill and the Break moment. In a game the two
calls outside a cast are the warband's free spend, on an enemy's card, which reaches no hero arm, and Wheeling Cut's arm
after its strike, which calls none of the three; only a gate's direct call reaches them. After the arm, `_blow_resonance`
runs once if a blow landed.

**THE 17 ARMS**, each read at source and edited by `edits/game_li.py` (LI's work folder), every anchor asserted once:

| arm | door calls | what else moved |
|---|---|---|
| Cinderfall, Wildfire | raw, Break, landed | their own Overburn factor and Avatar of Flame zero out (the door pays both) |
| Pyre Wake | raw, Break, landed | its own Overburn factor and Avatar of Flame zero out |
| Winter's Toll, Twin Hunt (the hero's blow), Killing Frost, Requiem, Reprisal, Suffering | raw, Break, landed | — |
| Gut Rip, Precision Strike, Feint, Shield Slam | raw, Break, landed | each arm's own Break block replaced by the landing (one Break moment, not two); Precision Strike's own Open Guard bypass replaced by `_blow_armor`'s |
| Breaking Darkness, Guard Change | Break, landed | the same; Guard Change's own No Quarter replaced by the landing's |
| Cull | raw, landed | — |
| Harvest | raw (read as nature), landed | — |

**WHAT THE DOOR DOES NOT CARRY** is §7's, each a call the designer can reverse.

## §2 — WHEELING CUT

`Ability.STRIKES_FIRST` (ability.gd) holds one card, `wheeling_cut`. `_resolve` diverts a `special` to its arm unless the
card is in the list; one that is runs the strike loop on its own `damage`, `pressure` and `aoe` (every enemy, with every
term an attack reads), and the strike branch then calls its arm, which lays the guard or the edge as before. Its arm's
comment always assumed this (*the strike pipeline has already hit every enemy*); it is true now. As a strike it can crit
and recoils under Mirrorbound, as any attack does (the state's FOUND AT ID says so since LI); as an area attack it never
misses and is never parried (`_resolve`'s parry roll asks `not ab.aoe`). In `check_li`
§6 three enemies took 20, 21 and 24 health and 12, 12 and 14 Break, and the arm ran once after.

## §3 — THE OCCULTIST's FOUR DEBUFFS

The Old Gods' hook a strike's rider calls when it lays a debuff (`_blow_old_gods`, gated on the engine and `DEBUFF_IDS`)
is called by Mass Hysteria, Umbral Sigil, Penance and Breaking Darkness where each lays its status (the landing marks no
Ruin). In `check_li` §7 each laid its debuff and marked Ruin 2 for the Occultist, and 0 for a Pyromancer without the
engine.

## §4 — THE HOVER AND THE DOCUMENTS

- **The hover**: `_damage_line`'s guard went, so Resonance, Surge and Empower multiply every card's range (`check_li` §8:
  Cinderfall's 18–22 became 21–26 under Surge). `check_hz` §4, which held the guard, re-pinned (§5).
- **Sixteen sentences mended** (`edits/doc_mends_li.json`): `CLAUDE.md` six (the defensive brace's narrowing, Elemental
  Weakness's read site, EZ's *no function to call* (its paragraph now adding the door), Shared Hide's re-point owed, the 84
  terms, the tag deriver's read site); `docs/combat-rules.md` two (the Rally's read site; a `special` never recoils,
  Wheeling Cut aside); `data/glossary.json` four entries (Exposed, Elemental Weakness, Glacial Hold, Strike Damage: a strike
  bonus and a ward reach a card's own blow, and what does not ride it is a leech, an echo, an Arcane Arrows charge);
  `docs/master.html` three (the strike rule, Elemental Weakness, the talents' read site) and its stamp; `scripts/classes.gd`
  one comment. Comments in `battle.gd` that stated the old rule say the new one: the Rally's and the hold window's read
  site, Clarity's, the Opening's, the hover's, and Shield Slam's, Precision Strike's and Wheeling Cut's arms.
- **The changelog** (newest first), **the design note** (at the top) and **`docs/master.html`'s stamp**.

## §5 — THE GATES

**THE NEW GATE, `check_li`** (42 checks; its baseline row written from its standalone count on the candidate,
`baselines.json`, and the battery's list and `check_parse`'s row, 290 → 291, moved with it):
- §1 the divert, and the list of cards that strike first; §2 every arm of `_resolve_special` by source (no raw armor or
  resistance read; every blow through `_special_raw` but the one bill; every damaging arm landed; the five damage doors in
  one order); §3 three cards of three classes driven bare and under Surge, the arm alone paid no bonus (its landing still runs),
  no cast leaving its state behind; §4 Exhortation once a cast and Berserk one damaging blow a charge; §5 a Break-only card paid a worn talent;
  §6 Wheeling Cut strikes every enemy, then lays its gift once; §7 the Occultist's four mark Ruin under the Old Gods and not
  without them; §8 the hover pays Surge; §9 the player's files.
- **Left in the frozen tree, owed to the gate's next touch**: its header (§3) and its baseline note say the arm alone *is paid
  nothing*; it is paid no bonus, and its landing still runs (the closing check found the words after the freeze).
- **What it cannot assert**: whether any figure is right (the designer's, and balance is parked). §3 drives three of the
  fifteen damaging arms; §2 holds the other twelve by their source.

**THE GATES THE MOVE RE-PINS**, each to its intent, each listed in `edits/gates_li.py` (LI's work folder) with its reason. No
ok() message changed but check_hz §4's two, whose rule the designer's pick reversed (below):
- **Moved lines, at their function's indent** (two tabs less for most): `test_batch_au` §4 (crit building summed at one site, now `_blow_resonance`),
  `test_batch_br` §3 (Warcry, now `_blow_guard`), `check_dm` §1 (Divine Wrath's damage term, now `_blow_lead`), `check_jk`
  §1 (the Rally, now `_blow_lead`), `check_ik` §3b (Reality Fracture's second Resonance and the engine's grant, now
  `_blow_resonance`).
- **A named function re-pointed**: `check_ij` §3 (29 rows) and `check_it` §2 (7 rows) hold each figure ONCE, WHOLE, in the
  code that decides it; each row now names the door piece that holds its line, each line counted once there on LI's tree.
  `check_ik` §5c (the school bonus read once, in `_blow_guard`) and `check_im` §2 (`dmg_bonus` and `dmg_taken_bonus` read
  once each, in `_blow_guard` and `_blow_ward`, nowhere else).
- **A count split by kind**: `test_batch_cb` (ONE armor-bypass arm): the general bypasses are `_blow_armor`'s, the card- and
  state-keyed ones stay in `_resolve`, so `_resolve` holds at most two zeros and `_blow_armor` exactly one.
- **A guard widened**: `check_ik` §5b (Clarity's line, guarded to a spell that strikes, now including a card that strikes
  first).
- **A clause the documents moved**: `check_ij` §2e (Exposed's repaired clause names the side blows now; its false clause stays
  absent).
- **Censuses of record whose rows moved with their lines**: `check_ke` §6's door calls (`docs/reports/KE-doors.tsv`:
  thirteen of `_resolve_special`'s calls hand `take_hit` the Break the door decides, each row's code moved, its class held at
  source by a replica of the gate's walk), `check_jw` §4's warband reads (`docs/reports/JW-picks.tsv`: four rows' function,
  `_blow_guard`, `_blow_armor` and `_blow_spill`), and `check_hy` §6's damage functions (`_blow_spill`, the Long Watch's carry,
  a row of its own, class BREAK).
- **Quotes that left with their item**: `check_jr` §2's four `STATE_QUOTES` rows that FOUND AT GL's buff item held, closed and
  archived at LI with the item, the lines themselves now in the door.
- **A fixture the ruling moved**: `check_dr` §9 (Lunge's breadth branch). Wheeling Cut now strikes every enemy, so the three
  casts before the Lunges wore its target down until the second Lunge killed it, and Lunge's rider reads `not
  strike_target.dead`; the target is set whole before the two Lunges (probe_dr, HEAD's §9 with prints, on the candidate: the Lunge's target stood at 25 of 120 before the defensive Lunge and died to it, while the bystander, struck by the three Wheeling Cuts (56 health, 54 Break), was left untouched — the prediction written before it ran; the re-pinned gate reads 87/0).
- **A rule reversed by the designer's pick**: `check_hz` §4 held LG's guard (a card with a `special` kept its hover band).
  Since LI its blow is paid the door, so the band moves with the strike-loop card's: the two checks keep their count (112)
  and now say so, header, print and messages with them. No census holds either message (`docs/reports/IU-rules-census.tsv`
  and every gate, grepped).

**A RED THAT CHANGED THE CODE, NOT THE GATE**: `check_ik` §5c drives Profligate on a Killing Frost, and recon 1 read the
door paying it (x1.44, 57 against 82). The rune's text says a Killing Frost *is paid nothing*, and a rune's text is the
designer's, so the code moved, not the gate: a card's own blow is not paid Profligate (§7's sixth call).

**WHO FOUND WHICH RED**: the literal sweep over the pin manifest's 1,662 pins on the edited files found two
pins lost, `test_batch_au`'s and `test_batch_br`'s. The blocks' reader foresaw `check_dm`, `check_ik` §3b, `check_jk` and
`check_hz` §4's two. **Recon 1** (the whole battery on the candidate before these re-pins; `report/predict/recon1.md`
written before its launch) found the rest: `check_ij`, `check_it`, `check_im`, `check_jr`, `test_batch_cb` (named there only
as at risk), the three censuses, `check_dr` §9's Lunge (a live fight), `check_ik` §5b and §5c's school-bonus count, and
Profligate. The function-scope sweep (every manifest pin whose needle left `_resolve`'s body, 29 pins in 17 gates) named
none of these, and the nine slicer gates it called red (`check_ht`, `test_batch_at`, `ay`, `ba`, `bf`, `bg`, `bh`, `bi`,
`bn`) held green. **Subset 1** (35 targets: the fifteen recon 1 reds, check_li, eight gate-source readers and eleven document readers,
on the rebuilt candidate) held every line of its prediction: each at its predicted count, no failure, no error.

## §6 — THE STATE AND ITS ROOM

The state stood 3.21 KiB under its 520 KiB at LH's close, and LH projected LI at -11.06 KiB at JG's writing. LI archived
LH's items 1 to 4 (item 4's pairs half restated), LG's item 2 (its Mana Shield half restated), FOUND AT GL's buff item and,
for room, three closed items the close-read named (FOUND AT JH's, JZ's and KE's) (5,930 B, `DoD-archive/state-archive.md`, *ARCHIVED AT LI*), and wrote its RULINGS OWED, FOUND AT LI, the WHERE and the
mends: the state closes at 530,838 B (1.60 KiB under its 520 KiB, net +1640 B on HEAD's 529,198); `CLAUDE.md` at 543,854 B (48.89 KiB under its 580 KiB, net +1127 B).

## §7 — THE SIX CALLS: WHAT THE DOOR CARRIES, AND WHAT IT DOES NOT

Each was built as recommended and each is the designer's (NEEDS A RULING, item 4 of LI's RULINGS OWED):
1. **Berserk** doubles one damaging blow of a card's own, health and Break, one charge a blow (Breaking Darkness and
   Guard Change, which lay Break alone, are never doubled). An ordinary attack's charge is a
   second landing with its own roll and riders; on a card that computes its own figure the doubled figure is the nearest
   reading. *The alternative*: a second `take_hit` in `_special_landed`, one branch.
2. **The target's cuts** (Hunkered and the guards' recipes, KJ's item 3; the Hollow Crown's ward) lessen a card's own blow
   as they lessen an attack: a door that paid the bonuses and skipped the cuts would be a second rule. *The alternative*:
   the cuts skip `_special_raw`, a flag on `_blow_guard`.
3. **No Quarter** refuels on a card's own Break, as on an attack's (Guard Change's own copy came out for it). *The
   alternative*: the refuel kept to the strike loop and Guard Change's copy put back.
4. **Never rolled or ridden**: the crit, the miss, Block and parry, the leech and the on-crit riders, the Umbral Sigil's
   echo, Aegis Reversal's banked blow (read after armor on an attack; a card's own blow leaves it banked for the next
   attack). Each is a roll or a landing an ordinary attack owns; moving one is a figure. *The alternative*: each moved to
   the door, one at a time.
5. **Shared Hide is not re-pointed** at the door: `CLAUDE.md`'s EZ block names the batch that extracts the block as the
   one to re-point the rune, but the door would hand the companion every term it holds, a figure. *The alternative*:
   re-pointed, the list in `_shared_hide_mult` retired.
6. **Profligate pays no card's own blow.** Its rune says a Killing Frost *costs double and is paid nothing*, and a rune's
   text is the designer's (`CLAUDE.md`'s ES block), so the door carries Clarity and not Profligate (`check_ik` §5c holds the
   Killing Frost; recon 1 caught the door paying it, x1.44). *The alternative*: paid, one line in the cast's state, the rune
   re-scoped and its text the designer's to write.

## §8 — VERIFICATION

**Lane A's floor** (`docs/instrument-rules.md`, *LANE A*), every step with its time (`PROGRESS.md` in LI's work folder and
the files' own times, Pacific; LI crossed midnight, so its state and archive cut are dated 11 December, its changelog entry,
design note and stamp 10 December, the designer's day). **What ran out of its order or missed its prediction, said first**:
- **Recon 1's prediction missed most of its reds** (`report/predict/recon1.md`, 22:22:04). It named `test_batch_au` and
  `test_batch_br` by the literal sweep and `check_dm`, `check_ik`, `check_jk` and `check_hz` by the blocks' reader, and they
  came; it called nine slicer gates red by the function-scope sweep, and they held green; and it did not name `check_ij` (29),
  `check_it` (8), `check_im`, `check_jr`, `check_hy`, `check_jw`, `check_ke`, `check_dr` §9 or Profligate, which came.
  `test_batch_cb` it named only as at risk.
- **`check_li`'s first run missed its prediction** (`report/predict/check_li_b1.md`, about 45 / 0): it read 42 / 3 on b1
  (22:20:19), §3's arm-alone check and §7's lookup of two cards that are not draft cards, the gate's own errors; both were mended in
  the gate, and it read 42 / 0 at 22:21:11, still three short of the 45 predicted.
- **`check_dr` §9's re-pin came before the probe meant to decide it**: written with its reason by 23:19:48 (`edits/gates_li.py`),
  built at 23:41 and green in Subset 1 (23:49:38); the probe ran at 23:52:40 and confirmed it (hypothesis B).
- **The first draft credited the sweeps with recon 1's reds.** The fresh reader read the prediction (its M8); §5's *WHO FOUND
  WHICH RED* now follows it.
- **Two of the blocks' reader's plan errors survived their fold**: the moved lines' *one indent less* (in the report and the
  door's comment in `battle.gd`) and *a special never crits* (the door's comment). The fresh reader found both (its H4 and L4).
- **The fresh reader's mends changed the tree after the positional readers' copy** (`scratch/read_b1`, built 23:41): the door's
  comment in `battle.gd`, one phrase in the glossary and the design note, and the state; with them the archive cut's date and
  the routing's PROVISIONAL line. The positional delta and a literal
  sweep read the two trees against each other (below).

- **The push check**: `origin/class-merge` at `39b68ff`, local HEAD, no tracked change, at 21:30:46 (`push_open.txt`); and
  again before the landing: `origin/class-merge` at `39b68ff`, local HEAD and the remote's own, no tracked change, at 01:41:47 (`push_close.txt`).
- **The readings at the open** (21:30:46): the player's 90 files by md5; 625 user-data folders; the boot time. The player's
  folder is read only for those md5s and that count: nothing written or launched there.
- **The designer's words** (`RECORD_LI.md`, 21:29): *"wording choices are fine as is, i dont like the hero team up idea, fix
  special path"*.
- **The routing of record** (21:33, before any edit): 17 matched rows, 14 blocks named by hand, 43 blocks cut
  (`docs/reports/LI-routing.md`).
- **Two censuses** before any edit: the strike path (21:46:54, 340 rows) and the special handlers (21:52:03, 61 rows).
- **The blocks' reader** (its reply saved 22:14:58), before the first lane build (22:19:49).
- **The premises at source**: the changelog's claims tested at their code lines (two reworded) and the Wheeling Cut parry
  claim corrected (22:2x–22:40), and the readers read every claim again (§9).
- **The new gate**: `check_li` 42 / 0 on b1 (22:21:11, its second run), its row then written from that count.
- **Recon 1** (the whole battery on the first build, 22:22:05 to 23:36:30): `check_de` 873 / 16, 15 red targets, `check_li`
  unwatched (no row yet); every red read in its log and handled (§5).
- **The controls** (`tools/ctl_li.sh`, predicted 23:45:41, done 23:48:14): nine, each an injection on its own clone of HEAD
  with LI's code and gate edits laid on, that `check_li` must read red. K0 (HEAD's `battle.gd`, no door) 15 / 6, K1 42 / 4, K2 41 / 2, K3 42 / 1, K4 42 / 2, K5 42 / 1,
  K6 42 / 2, K7 42 / 1, K8 42 / 7: every one bit.
- **Subset 1** (predicted 23:48:33, after the literal sweep and the manifest; 35 targets, done 23:52:14): every target at its
  predicted count, 0 failures, on the build of 23:41.
- **`check_dr` §9's probe** (predicted 23:19:48; run on a clone, 23:52:40): Lunge's target stood at 62 of 120 after the
  three wider Wheeling Cuts, at 25 after the first Lunge, and died to the second; the other enemy stood untouched, as
  predicted.
- **The positional reads** (`docs/reports/IT-positional-census.tsv`'s 489 reads, on `scratch/read_b1`, 23:54:56): 155 cleared
  by the mechanical passes (153 by window and hunk, 2 by occurrence), 334 to three readers (`route/positional_li_a.tsv`, `_b`, `_c`): 334 reads, every one emulated on both trees: 156 STANDS, 125 LINE-SHIFT (battle.gd's new
  member var, the door's new functions, `_resolve`'s shorter strike loop; LI's entries at the top of the documents), 53
  IN-PLACE (the newest entry and the stamp now LI's; populations that now hold `check_li` or the door's functions; windows
  over the arms LI edited), none OFF-SUBJECT and none UNPORTED. Their soft spots, none of them red: `check_gw` §2 holds 96
  hand-set sites at its ceiling of 96, as at HEAD; four constants after `_special_landed` now sit in its window where they
  sat in `_resolve`'s, and no gate reads that window; `test_batch_bw`'s Berserk find lands first in `_resolve`, its twin in
  `_special_raw` after it. Then the delta to
  the tree that lands (`route/pos2`, 00:12:22): 476 cleared by the passes, 13 read by hand, each STANDS
  (`route/pos2/hand.tsv`).
- **The sweeps on the fresh reader's mends** (00:11): the pin manifest's needles, 2,296 of 2,604 pins with a file on both
  sides, 0 broken; the literal sweep over the six changed files: 2 LOST, 2 GAINED and 40 MOVED, none read by a holder: `_gain_ruin` left the state (HEAD's state held none, and
  every gate passed on it) and *has no* left the routing (`check_he`'s is a message it prints); *suffering* and
  `_suffering_tick` came into the state, which no holder reads for their absence.
- **Subset 2** (predicted 00:16:20, after the sweeps; 83 targets, every one that opens the state, the glossary, the design
  notes, the archive or a report table, and the holders of each distinctive literal whose count moved, on the build of 00:10;
  `battle.gd`'s comment was left to the positional delta and the run of record): every target green, no parse or script error, and 82 at their predicted counts, 00:16:23 to 00:25:21; `check_ku`
  read 88 where its prediction said 86, 0 failures: the runner gave it the clone whose user folder holds all three save files
  (*IA probe6*), and its count is 4 and the files present, so the miss was the prediction's.
- **The fresh reader** (launched 23:45:25 on draft 1, arrived 00:05:54): before the run of record (§9).
- **The freeze**: 00:25:56 (the hash file's time): the tree named *IA final* (`project.godot`, grep-confirmed) and hashed with absolute
  paths, 1,371 files; its diff against HEAD, 31 files and `project.godot`, is the landing list (`tools/land_list_li.txt`, read
  from the hash file; no git command in the lane).
- **The run of record** (`run_battery.sh`, its prediction first): `report/predict/PREDICT_RUN.md` written 00:26:20, the run 00:26:25 to 01:40:42 (`logs/run.out`):
  `check_de` 877 checks, 0 failures, 0 notices, 214 of 214 recorded targets swept and 0 off their line; every count the
  prediction named as predicted (`check_li` 42, `check_parse` 291, the re-pinned at Subset 1's counts, `check_gv` 1072,
  `check_gp` 439, `check_gt` 6822, `check_ku` 88 and `check_kv` 40 in *IA final*, `check_cl_width` complete); no failure,
  no throw, no Parse Error or SCRIPT ERROR in any log; 74 minutes. It held every line of its prediction, so it is the run
  of record.
- **The read-back**: 01:41:02 (`tools/readback_li.sh`, the open's one command): the tree 1,371 files frozen and 1,371 after, 0
  differing; the player's 90 files by md5, 0 differing; 625 user-data folders before and after; the same boot.
- **The listing**: `tools/listing_li.sh` (its prediction first, `logs/lst.pred`), on a clone of the frozen tree with this report in,
  named *IA docsub*: the 46 gates that list `docs/reports` or read the newest report (LH's 24, the gates of LI's tree that name
  `docs/reports` beside a directory listing, `check_lf` and `check_li`), each at its run-of-record count, 0 failures, no Parse
  Error or SCRIPT ERROR; `check_jt` lists 219 reports, the newest this one, and `check_jr` holds 292 documents at zero.

## §9 — THE READERS

Every brief is in `report/briefs/` (LI's work folder) and every reply was saved as it arrived.
- **Two censuses**, the strike path and the special handlers (`report/census_strike.md`, `report/census_special.md`): the
  terms the strike loop applies, and which of the 178 arms land a damage or Break figure. They gave §1's tables.
- **The blocks' reader** read the routing's 43 blocks against the plan before any edit: 28 rows in 9 of the 43 blocks, 8
  sentences outside them, and 14 plan errors (`report/blocks_reader.md`), the plan errors folded before the build. Two of
  their wordings survived into the first draft (the moved lines' *one indent less*, the door header's *never crits*); the
  fresh reader found both, and both were mended.
- **The new text's reader** read every sentence LI wrote at its code line: 1 HIGH, 9 MEDIUM and 9 LOW
  (`report/newtext_reader.md.arrived`), each tested at source. The HIGH: three mends had dropped the exclusion of the side
  blows a hit sets off (Arcane Arrows' fork, Crossfire's share, an echo), which still read neither Exposed nor Elemental
  Weakness; the clause came back, named. The MEDIUMs: *is a strike too* said such a blow crits and rides a strike's
  hooks (reworded: a strike bonus and a ward reach it, though it never crits; `check_ik` §5a's pinned clause kept); a
  companion's blow aside from *every blow an ability deals*; the side blows out of `CLAUDE.md`'s Elemental Weakness
  sentence; FOUND AT LI's squares (only Cull under the Full Board, on its target; Harvest purges first, Killing Frost's and
  Winter's Toll's bases are flat); Freezing Advance stays in the loop (the door's header and FOUND AT LI say so); Winter's
  Toll and Pyre Wake carry no Break, so the item that said they book none was dropped; the copies that came out were five
  arms, not three (Pyre Wake's Avatar of Flame, Precision Strike's Open Guard, Guard Change's No Quarter added); the 84
  terms' general half; a citation of a `CLAUDE.md` phrase that does not exist, dropped. The LOWs: *special* out of the
  changelog's heading, the stamp and `docs/master.html`; *nearly all* for *all*; Berserk's damaging blow; the damage relics;
  the Rally's *first multiplying piece*; *the paragraph above*; *a hero card's own blow*; Guard Change's No Quarter in item
  4 (c)'s Else; the landing's hooks named in the design note. Outside its brief it named Suffering, a fifth Occultist
  debuff whose laying sets off no Old Gods' mark (FOUND AT LI) and `check_ij` §2e's pinned clause (re-pinned, §5).
- **The close-read** read the candidate state against HEAD's and LI's finished work (`report/close_read.md`): 2 HIGH, 4
  MEDIUM and 6 LOW, an archive census and 4 index rows. Its HIGHs found the candidate's landing paying Blood Communion
  and Tithe on a card's own Break, which `CLAUDE.md`'s JG §1.3 (the designer's) keeps for the talent's own batch: the call
  came out, so FOUND AT HP, HS and HO stand true. KQ's preamble and FOUND AT JA's armor sentence were mended, the look-list
  took a row (THE SHARED DOOR), three closed items were archived for room, and four index rows took triggers.
- **A fresh reader of the assembled report** (`report/fresh_reader.md`): 4 HIGH, 8 MEDIUM and 5 LOW, each tested at source
  and mended. The HIGHs: Breaking Darkness marks Ruin where it lays its status, not through its landing; *Suffering marks no
  Ruin* was false as a heading (its status gains Ruin each turn; laying it sets off no Old Gods' mark), in the report and
  the state; a direct call outside a cast still runs the landing's spill and Break moment (mended in the report; the same
  words in `check_li`'s header and baseline note stay in the frozen tree, §5); and the moved lines lost two tabs for most,
  with four edits that move no strike, which the report and the door's own comment had said otherwise. The MEDIUMs:
  Exposed's read is `_blow_ward`'s; the census found 18 arms, Blood Price's bill the one left out; who found which red (the
  function-scope sweep named none of the gates recon 1 alone found; `check_dr` §9 was a fifth red no sweep could see); the
  glossary's *a charge spent* named Arcane Arrows' (a Berserk charge does ride a card's own blow); the state's account of
  what LI archived gained FOUND AT JH's, JZ's and KE's; FOUND AT LI is not the state's word for word; the blocks' reader's
  counts. The LOWs: the verdict's sixteen sentences, *damage or Break* and *nearly all*, the comments LI rewrote, the door
  header's *never crits* (a card that strikes first does), and `_blow_deals` in §1's table.
- **The closing check** (`report/close_check.md`), a fresh reader of everything written after the first one, on draft 4
  beside the run of record: 0 HIGH, 7 MEDIUM and 12 LOW, each tested at source and mended in the report. The MEDIUMs: Subset
  1's fifteen recon 1 reds; 155 positional reads cleared, not 153; Subset 2's scope (it did not run every reader of
  `battle.gd`); `check_li`'s first run (42 / 3) and `check_dr` §9's re-pin before its probe, both now said first in §8; the
  arm alone *paid nothing* in §5; and Shield Slam's before (23, not 30: a Swordmaster's stance now reaches these cards, 30%
  harder in Aggressive and 10% lighter outside it, which the plain words now say). The LOWs: times, the controls' clones,
  the probe's order, the six files, the sweeps' populations, `check_ik` §5b and §5c's credit, Wheeling Cut in the strike
  loop, §4's count, the premises line, FOUND AT LI's lead-in, and `edits/gates_li.py`'s reasons, which said *one indent
  less* and now say the function's indent.

## FOUND AT LI

The state's FOUND AT LI holds each, in its own words (items 1 and 2 here add a sentence the state does not carry; item 4 is
shortened here):
- **A door term can square on a card's base**: Cull under the Full Board, whose affliction count stays on its target for
  the Trapper's breadth and Overwhelm, as Hunt's base already squares in the strike loop. Harvest purges before it is paid,
  and Killing Frost's and Winter's Toll's bases are flat (the new text's reader's row 5, tested at source). A magnitude,
  parked.
- **Two terms nothing writes**: Avatar of Flame (`avatar_flame`) and Freezing Advance (`freezing_ranks`): `unit.gd`'s *no node:
  Avatar of Flame*; the door reads Avatar of Flame, the strike loop alone Freezing Advance (among its card lines, beside Icy
  Veins), and no game reaches either. Removing the three arms' own Avatar zero moved no reachable figure.
- **Twin Hunt runs `_on_enemy_death` twice** on a kill its companion's blow makes (the blow's own landing, then the arm).
- **No sim figure on record met the shared door.**
- **Laying Suffering sets off no Old Gods' mark**: the Occultist lays it and it is a debuff, but its arm calls no
  `_blow_old_gods`, as the four now do; the Ruin it brings is its own tick's, each of its bearer's turns. LE named four
  cards, and LI built those four; the glossary's Ruin entry says the Occultist's debuffs mark it.

## NEEDS A RULING — THE SPECIAL PATH BUILT; SIX CALLS THE DESIGNER's

None is a figure. Each was built as recommended; the cost of reversing each is named in §7:
1. Berserk's doubled blow, or a second landing.
2. The target's cuts on a card's own blow, or attacks only.
3. No Quarter on a card's own Break, or attacks only.
4. The crit, miss, Block, parry and the riders, attacks only, or moved to the door one at a time.
5. Shared Hide, unchanged, or re-pointed at the door.
6. Profligate, kept off a card's own blow as its rune says, or paid there and the rune re-scoped.

## THE CHECKS THIS REPORT NAMES FOR RETIREMENT

None. `check_li` replaces no gate; `check_hz` §4's special guard is re-pinned to the door, not retired.

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — A, B or C (`docs/ways-of-working.md`); LI ran Lane A's floor (`docs/instrument-rules.md`): the push check and the routing of record before the first edit, the blocks' reader, the premises read at source, the literal sweep, the documents replayed from HEAD behind a hash guard, the new text's reader and the close-read, a recon of the whole battery, a new gate (`check_li`), the positional reads, nine controls, a fresh reader on the assembled report, and the run of record on the frozen tree.
2. **What was decided, and what is out of scope** — the special path fixed in the code's direction (the review's D2 (a),
   LE's rulings 1 (a) and 4 (a)), LH's wording calls kept and closed, hero team-ups off the list. **Out of scope at LI**:
   every figure (the squares FOUND AT LI names among them), the companion's blow, the review's D1 and D3–D6, LE's rulings 2
   and 3. **Still open, the designer's**: LI's six calls (NEEDS A RULING); LH's items 4 (the pairs) and 5; LG's items 2
   (Mana Shield) and 5; LF's items 1–6 (item 6: LE's rulings 2 and 3); LD's items 1–5 (bounties); KJ's RULINGS OWED items
   1–8; the readings KK to LI; the look-list rows left NOT YET. **Parked by the deferral**: KQ's three questions, KP's two,
   GU's two prices and KR's RULINGS OWED item 0.
3. **What it was written from** — the designer's words in conversation (`RECORD_LI.md`); the kit review's report
   (outside the repository); LE's report (`docs/reports/LE.md`) and LH's (`docs/reports/LH.md`); LI's two censuses of the
   strike path and the special handlers and its blocks' reader (LI's work folder); every fact about the code as a file and
   a function (THE RECORD's FACTS, §1's tables).
4. **The open questions, both branches decided** — LI's six calls, each built as recommended with its way back named (§7,
   NEEDS A RULING). **The next batch is the designer's**: LE's rulings 2 and 3, the review's D1 and D3–D6, or the next core
   system (bounties stand unpicked).
5. **The room** — the state closes 1.60 KiB under its 520 KiB (PROJECTED FOR LJ, in the state's WHERE).
