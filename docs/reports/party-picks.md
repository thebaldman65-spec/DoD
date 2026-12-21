# feat/party-picks — one pick for the heroes, engine labels, core runes in a pick

Branch `feat/party-picks`, cut from `origin/class-merge` at `0ca8a65` (the Ash Market merge). Built from the designer's
*Drafting and builds* (`DoD/design/draft-and-builds.md`), sections 1–3, and the brief of 20 December.

## IN PLAIN WORDS

Every ability reward is now **one pick for the heroes**: four cards from across the four classes, each naming the hero it is
for. You take one; the other three go back to the pool. An elite gives one pick, a zone boss two, an event's draft grant one,
and each is one row of the picks screen with a **Pass** button. Rune caches work the same way with runes (the elite's cache,
the bargain's rune, the Ash Market's rune pick). The per-hero offers and the no-return ledger are gone.

A card or rune that needs a core rune its hero does not wear can now be offered, labelled **Needs: <core> core** — at most one
of the four. Taken, it sits out of every fight until that core is worn. A draft pick sometimes (one in four, a figure owed a
ruling) holds a core rune for a hero with a core slot free; taken, it goes straight into the slot. The Peddler never sells one.

The screens never say *party* (the text standard retired the word, DL §2): they say **the heroes** — *The heroes' pick — n
waiting* on the map, *The heroes* on the row, *the heroes may choose one new ability of 4* on the victory card.

## WHAT SHIPPED

- `scripts/run_state.gd` — the PARTY PICKS block: `roll_party_draft` (four from every hero's offerable cards, uniform, no card
  twice, at most one needing a missing core; a zone boss's also reads each hero's class boss pool, `Classes.boss_pool`; a core rune rides inside an
  offer that holds a card, one time in four), `roll_party_runes`, `queue_party_pick`, `award_party_draft`, `award_party_runes`,
  `party_pick_choice` (re-asked live: owned cards, held runes and a core with no free slot drop out), `take_party_pick`,
  `pass_party_pick`, `party_pick_needs_label`. The ledger (`draft_refused`, `_refuse_draft`) is deleted; `decline_draft` refuses
  nothing. Save v21, key `shared_picks`, read through a new load door (`_shared_picks_door`: a removed card or an unknown seat
  leaves the offer; a rune is rebuilt or dropped as the bag's are). The bargain's rune is a cache for the heroes.
- `scripts/battle_end.gd` — the elite queues one pick and one cache; the zone boss two picks; the per-hero boss loop is gone.
- `scripts/events.gd` — `ability_draft` queues one pick; `rune_pick` one cache.
- `scripts/runes.gd` — `eligible_ids(..., waiting)` lists the runes held back only for a missing core; `core_name`.
- `scripts/classes.gd` — every card that reads a core sits out without it (`sits_out_engine` falls back to `engine_read`).
- `scripts/map_screen.gd` — the heroes' row on the one picks screen (four tiles, a Needs label in orange, Pass, a bench step
  at the cap), the map button, the arrival opening the screen; one card-text builder (`_pk_card_text`) for every card tile.
- `scripts/run_sim.gd` — the sim queues and answers the same picks (`_answer_party_picks`).
- `check_party_picks.gd` — the new gate (§0–§9, 54 checks), registered in `run_battery.sh` and `baselines.json`.
- `data/glossary.json` — The Ability Draft, Boss Trophies, Elites, Runes, Ability Slots rewritten.
- Documents: `docs/design-rules.md` (Party picks section; the rules it overturns retired in place), `docs/master.html`,
  `docs/changelog.html`, `docs/design-notes.md`, `docs/state.md`.

## THE SUITES AND GATES REPAIRED

Every one re-pointed in place with its reason written beside it, never deleted: the ledger's checks now assert a passed card
goes back to the pool (`test_batch_bo`, `bp`, `bq`, `br`, `bx`; `check_eg`, `check_eh`, `check_ib`); the victory-branch and sim
pins name the new doors (`bo`, `bx`, `check_ea`, `check_eg`, `check_fd`, `check_iv`); the live zone-boss and elite drives read
the queued picks (`check_ea` §2, `check_eh` §1, `check_eg` §1, `bx` §2, `check_gf` §4, `check_lk` §1); the rune doors count
the heroes' caches, a labelled offer kept apart from a live one (`check_ash_market` §4, `check_fm` §2, `check_hw` §1c, `check_gv` §2c/§4,
`check_fd` §1a, `check_he` §1, `check_hf` §3, `check_hk` §1b/§1d); `check_gp` §4
records the heroes' picks and asserts a card reading a missing core is offered only with its label; `check_is` sorts the new
save key; `check_fight_mods` reads the live save version; `check_gs` §4 counts the new rune tile (17 calls); `check_lq` §7 adds
the row to the census; `check_ek` holds one tag-line builder; `check_lp` §4 reads `party_builds()` at the call; `check_id` §3a
kept ◆ for the card's Choose (the map button carries none); `check_ij` §3's three pins of the old *three* moved to
`check_party_picks` §3 (held to `Run.PARTY_PICK_SIZE`); `check_jh` reads the GV heading's new word (*unlabelled*);
`test_batch_bj` reads the trophy-pool sentence, restored to the glossary; `check_iu`'s census rows S2-125, S4-067 (retired,
NO-RULE) and S4-123 follow the gates; `check_hx` found a backticked design path in design-rules.md (unbackticked);
`check_lr` sent `check_party_picks` through the battle door. `gate_fixture.answer_hero_draft` answers the heroes' rows too.

## FOUND

- **The brief's word collides with the text standard.** *Party picks* is the design's name; DL §2 retired *party* from every
  player-facing string (and `test_batch_bx` §4b holds it, data and `master.html` included). The code keeps `party_picks`; the
  screens, glossary and master say *the heroes' pick*; the save key is `shared_picks`.
- **Local `class-merge` was 27 commits behind `origin`**; the branch was cut from `origin/class-merge`.
- **Lunge and Venom Coating** were ruled usable without their engine; the label rule makes every engine-reading card sit out
  without its core, so they now do (NEEDS A RULING, item 3).
- **`check_ea` §1 and `check_eh` §2 measure the per-hero zone-boss chain** (`award_ability_pick`, `roll_draft_fallback_offer`),
  which no game door calls now; they still pass, and stand until the designer says whether the per-hero channel is kept for old
  saves or deleted.
- **PR #14 (`feat/lineage-ruling`, LS) merged into `class-merge` while this branch's full run was going.** The branch merged
  `class-merge` in (`20d079d`) and its zone-boss pick now reads LS's class boss pool (`Classes.boss_pool`) where it read the
  hero's lineage shelf (`Classes.spec_pool`); `check_party_picks` §1b holds it. Conflicts in the documents kept both sides
  (changelog and design notes both entries; state both lines), `pin-manifest.json` was rebuilt, and `baselines.json` took
  `class-merge`'s rows with this branch's moves on top, `check_gp` re-measured on the merged tree.
- **Branch-era work writes no coded report** (since LR every branch has gone without one); this report is named for the
  branch so `check_jt` keeps reading the newest coded report.
- `check_iv` timed out once under a loaded machine (240 s watchdog) and passed alone (105 checks).

## NEEDS A RULING — each taken as recommended, each the designer's to reverse

1. **The draw is even over every card any hero could be offered** (a class with a deeper pool shows up more). Alternative: one
   card per class. Reversing: one function (`roll_party_draft`).
2. **A core rune in one draft pick in four** (`PARTY_PICK_CORE_CHANCE` 0.25) — a figure, the designer's; only for a hero with a
   free core slot, inside an offer that holds a card. Alternative figures: 0.1 / 0.5.
3. **Every card that reads a core sits out without it**, Lunge and Venom Coating included. Alternative: only the seventeen
   `SITS_OUT` cards sit out; the other twenty-four are labelled but seated.
4. **A core rune taken from a pick is slotted at once.** Alternative: held unworn, as a cache's core was before.
5. **A zone boss's pick reads every hero's class boss pool (LS's `Classes.boss_pool`) beside the draft pools**, as LS's
   per-hero award does. Alternative: draft pools only (the boss cards then reach no one).
6. **A pick is a row of the one picks screen**, not a screen of its own per reward (the brief's *one screen per reward*): the
   picks screen already holds one row per decision and one Done; a reward is a row. Alternative: a screen per reward.
7. **Pass is always offered**, and refuses nothing.
8. **The crest's runes stay out of the heroes' caches** (HW §1c kept).
9. **The mini-boss's upgrade stays per hero** (the brief named the draft and the caches only).
10. **The player text says *the heroes' pick*** (DL §2). Alternative: rule *party* back in for this one name.

## NEW CONTENT FOR THE DESIGNER

- **The heroes' pick** — after an elite (one), a zone boss (two) or an event's draft grant: the picks screen opens on the map
  with a row titled *The heroes*, four card tiles each saying *for the <hero>*, a Pass button. On the map, *The heroes' pick —
  n waiting* under the hero cards reopens it.
- **The rune cache** — after an elite, a rune bargain, or the Ash Market's rune: the same row with four rune tiles.
- **Needs: <core> core** — an orange line at the foot of a tile; the detail box says the card sits out until that core is worn.
- **A core rune in a draft pick** — a rune tile marked *Core rune* among the cards, now and then.
- **Victory card** — *THE DRAFT: the heroes may choose one new ability of 4, on the map.*; *RUNE CACHE: the heroes may choose
  one of 4, on the map.*; zone boss: *NEW ABILITY: the heroes may choose two new abilities, one from each offer, on the map.*
- **Glossary** — The Ability Draft, Boss Trophies, Elites, Runes, Ability Slots.

## VERIFICATION

- **The full battery, three lanes, on `79fbcd4`** (the branch merged with `class-merge` after LS; this block is the only
  later change): 228 targets, `check_de` **930 checks, 0 failures, 0 notices** (21 Dec, 04:31–05:01). `.ran` holds 228
  names, none twice, one log each. Before it, on the merged tree: the quick tier (green but for `check_iu` §8, which wants
  the state's *Last batch* line to name a lettered batch; repaired) and the 21 gates both branches touched, all green.
- **The full battery, three lanes, on `177efde`** (this branch before this report's verification block): 228 targets,
  `check_de` **930 checks, 0 failures, 0 notices** (21 Dec, 02:57–03:28). `.ran` holds 228 names, none twice, one log each.
- **The quick tier on `177efde`**, one private lane: `check_de` 363 checks, 0 failures.
- During the work: two quick tiers and seven subset runs in private lanes (`./lane.sh`), each red repaired and re-run green.
  One whole non-quick pass ran on an earlier tree to collect every red at once (§ THE SUITES AND GATES REPAIRED).
- The heroes' row was looked at in a 1920×1080 probe: three rows of four tiles, Pass and the detail box fit the screen;
  `check_party_picks` §9 holds the layout (every tile left of Pass, Pass inside 1536 units).
- Baselines moved, each with its note: `check_ea` 396 → 397, `check_eh` 312 → 279, `check_gp` 454 → 401,
  `check_party_picks` 40 → 52 → 54 (§1b after the merge); after the merge `check_gp` 477 → 402. `pin-manifest.json` was
  rebuilt (2422 pins, no fall).

## WHAT THE NEXT DECISION RECORD OWES

1. **The lane, declared** — a feature branch from the designer's design document; quick tier during the work, one full run on
   the final tree.
2. **What was decided, and what is out of scope** — sections 1–3 of *Drafting and builds*: picks for the heroes, engine labels,
   core runes in a pick. **Out of scope**: every figure (the core chance is a placeholder), the mini-boss upgrade, the lineage
   ruling's boss pool (PR #14). **Still open, the designer's**: the ten calls above; every older RULINGS OWED the state carries.
3. **What this was written from** — `DoD/design/draft-and-builds.md` §1–§3 and the brief of 20 December; base `0ca8a65`.
4. **The open questions** — whether the per-hero draft, boss and cache doors (kept for older saves) are deleted, and with them
   `check_ea` §1 and `check_eh` §2's chain; how this meets PR #14's boss pool.
