# Dawn of Decay — how to work in this repo

Turn-based party roguelike (Godot 4, GDScript). The user is the designer and playtester and a beginner
coder: explain plainly, Claude writes all code, iterate on their feedback.

**Keep this file, `docs/state.md` and `docs/design-rules.md` short: say a thing once, in the file it
belongs to, and move what is closed out.**

## Where everything lives

| What | Where |
|---|---|
| Standing game design rules and references (combat, runes, abilities, talents, classes, enemies, run, difficulty, screens, save, code) | `docs/design-rules.md` |
| How a fight resolves (damage and status doors, crits, multi-hits, the enemy turn) | `docs/combat-rules.md` |
| How a batch verifies itself (suites, gates, battery, `baselines.json`, controls, sweeps) | `docs/instrument-rules.md` |
| How a batch comes to exist (design settled before a brief, recon, which calls are the batch's) | `docs/ways-of-working.md` |
| What is true today, and the open decisions | `docs/state.md` |
| What the game currently is (authoritative design reference) | `docs/master.html` |
| What happened | `docs/changelog.html` (older half: `DoD-archive/changelog-archive.html`) |
| Why a decision was made | `docs/design-notes.md` |
| What a batch did | `docs/reports/<CODE>.md` |
| Player-facing text standard | `docs/text-standard.html` |
| Old full CLAUDE.md and state.md, closed state blocks | `DoD-archive/` (frozen; do not edit) |
| Frozen history | `DoD-archive/addendum.html` (retired, do not update) |

A rule lives in exactly one file and is not summarised in another. `README.md` says only what cannot go
stale (no batch, count, size, branch or phase). A claim decided and not yet in the game carries the exact
phrase `RULED, NOT BUILT`; the batch that builds it removes the marker. `docs/master.html` never carries it.

## Git and branches

- `main` stays playable and nothing is pushed to it. `class-merge` is the line every piece of work lands
  on (`docs/ways-of-working.md`, the merge branch section, has why, and the per-file conflict conventions).
- Every batch or piece of work runs on its own branch in its own git worktree, cut from the current
  `class-merge` and named for its kind: `fix/…`, `feat/…`, `docs/…`, `art/…`, `refactor/…`.
- Commit each batch before starting the next; never let batches stack up uncommitted. After each commit,
  push the branch to `origin` and confirm its remote matches local HEAD.
- When the work is done, open a pull request into `class-merge`. Only the designer merges: never merge a
  pull request, and never push to `class-merge` or `main` directly, unless the designer says so.
- Do not touch another branch's files: art work (`art/*`) owns `assets/`; game code is `scripts/`, `scenes/`, `data/`.
- Never `git checkout` a file to undo a probe; restore from a scratch copy. Never commit `.mcp.json`
  (it holds API keys; it is gitignored).
- `DoD-archive/`, `pin-manifest.json` and every test suite stay tracked: suites encode decisions and must
  be in the repo to run. Suites and gates live at the repo root, not in `scripts/` (`scripts/` is game code).

## The battery

- `./run_battery.sh` runs targets one line each, then `check_de`, which compares every count against
  `baselines.json` (the one place expected counts live). Rules: `docs/instrument-rules.md`.
  - **Two tiers.** `full` (the default) is every suite, every gate, the run harness and the two scenes.
    `quick` is `check_parse`, every suite, the gates in the runner's `QUICK_RED` list (the gates that went
    red on their own in recent whole runs), every gate from batch LA on, and `check_de`, which says on a
    `TIER:` line that a quick run does not certify the tree. Names instead of a tier run exactly those
    targets: `./run_battery.sh bo check_hx` (a suite by its code, a gate by its name).
  - **Lanes.** `--lanes 3` splits a run across three lane copies at once (`DoD battery lane 1`–`3`, rebuilt
    each run under `/tmp/dod_battery_lanes`, their user folders cleared first, saves included), longest target first; the logs are merged into
    `DOD_BATTERY_OUT` and `check_de` reads the merge. A full run takes about 84 min in one lane and about
    30 in three. One lane-run battery at a time per machine: the lane names are fixed, and a lock refuses a
    second.
- **When to run which (the designer, 19 Dec):** the quick tier during work and after every rebase; one
  full run, in three lanes, on the final tree before a code branch is merged; no second full run when that
  one is clean. A docs-only or art-only branch runs the quick tier only.
- **The acceptance no longer gets the machine to itself** (overturned by the designer, 19 Dec): a full run
  may share the machine with other work and runs in three lanes.
- A run takes minutes to over an hour: launch it in the background (`nohup … &`,
  `DOD_BATTERY_OUT=<scratch dir>`) and poll `.ran` and the log. A foreground call is cut off at 10 minutes
  and leaves a short `.ran` that looks like a subset run.
- Run Godot outside the repo only through `./lane.sh` (`make`, `godot`, `battery`): a lane is a clone
  with its own `config/name`, so it never writes the player's `user://` folder. One Godot process per lane.
  A lane that runs the whole battery needs `.git` (for `check_fr`) and `.godot` plus the `*.import` files.
- Freeze the tree while a battery reads it. Before believing a run, check `.ran`: no duplicate names, one
  ascending sequence, as many names as logs. To stop one, kill the script and every Godot, then confirm both.
- How baselines move is in `docs/instrument-rules.md`. `baselines.json` is written with indent 1.
- `pin-manifest.json` is generated by `python3 build_pin_manifest.py` and checked by `check_ed` every
  battery: rebuild it whenever a gate's pinned literals change.
- Launch the game for playtesting: `/Applications/Godot.app/Contents/MacOS/Godot --path <this dir>`
  (in the background; watch stderr for errors).

## Working rules

- **Verify the brief against the repo before implementing it.** Every mechanical claim, every cited
  precedent and every claim about a prior batch is checked against the code; report each discrepancy,
  harmless ones too. When a precedent is false, correct the document it came from. A low count means sweep
  the whole population, not the brief's list. [EI §2]
- **Do not ask: decide, and say what you decided.** A false premise: do what you would recommend and record
  what and why (a figure excepted: figures go to the designer). A call that is the designer's and cannot be
  unmade in the batch: take the recommendation and list it under NEEDS A RULING (what was taken, the
  alternative, the cost of reversing). [JC, designer; JD §0.3, designer]
- **Every balance decision is the designer's.** A batch decides no figure, magnitude, price or cooldown: it
  lays each before the designer with options, recommendation first, and builds a ruled figure as ruled. The
  sim tests code and decides no figure. Until the designer says the core systems are in, propose no balance
  read. A rune's rule and text are written with the designer, one rune at a time. [KA, designer; KR; ES, designer]
- **A fold, rename or refactor that moves a magnitude is a design change**: report it to the designer, never
  apply it on the batch's judgment. [CQ §6]
- **Implement the direction, never the implied magnitude** when a brief's premise turns out false.
- **Every design change updates:** `docs/master.html` (and its "Last updated" stamp); a newest-first entry in
  `docs/changelog.html`; a short "why" at the top of `docs/design-notes.md`. The `.docx` exports stay stale:
  do not rebuild them (`docs/build_docs.py` would overwrite the changelog archive). [GY §2; FN §3, designer]
- **`docs/master.html` shows only what is in the game**: no was/now notes, no dates; history goes to the
  changelog, reasons to design-notes. The test is *is this re-read*, never *is this a rationale*. It is
  corrected toward the code, never the reverse. [IR §0.6; IT §0.2; EH §2]
- **Every batch writes its report** to `docs/reports/<CODE>.md`, committed with the batch: what shipped,
  what was measured, what was found and not fixed, what needs a ruling. Grep it for `@@` before landing. Its
  last block is *WHAT THE NEXT DECISION RECORD OWES* (`check_jt` reads the newest report). [CW §3; JT §1]
- **After each batch, list the new content for the designer**: every new or changed ability, rune, status
  and screen, and where to look for it in the game.
- **Rewrite `docs/state.md` each batch** with what is true now and what is open; what it closes moves to
  `DoD-archive/state-archive.md`. A standing rule goes in `docs/design-rules.md` (or the reference it
  belongs to), in a line or a few, with its batch tag in brackets.
- **When a constant is reverted, sweep the prose for the old number** (`passive_desc`, chips, master.html).
  [DA; DC]
- **A justification for not checking is re-read whenever its subject moves**; assert the general property,
  never a list. A discredited measurement owes re-derivation of everything sized against it. [CZ §2, §4]
- **When a rule is enforced at one door, check every offer goes through it**, not only every roll. [FD §1]
- **Rounds-per-fight figures compare only like for like** (same talent state, companions excluded, same n).
  [EN §5; FX]

## Assets and the art agents

- The user drops new assets in `../imported files/`: always check there.
- New character sprites follow the spec in `~/Documents/.claude/agents/sprite-artist.md`
  (96x96 frame strips, ~72 px characters shown at 2x, named `Name_Idle/Walk/Attack01/Hurt/Death.png`);
  the old Soldier-format 100x100 rule is RETIRED. Work-in-progress art lives in
  `assets/sprites/test/` and is not wired into the game until the designer says so.
- Use the **sprite-artist** agent (spec: `~/Documents/.claude/agents/sprite-artist.md`) to make, redo or
  animate a hero or enemy sprite, and the **ui-artist** agent (spec: `~/Documents/.claude/agents/ui-artist.md`)
  for panel frames, buttons, bars, icons and portrait frames. Both use PixelLab.
- New art needs its ignored import files (`*.import`, `.godot/imported`): import it in its own lane.
