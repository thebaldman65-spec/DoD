#!/bin/zsh
# BATCH CP — THE BATTERY, AS A SCRIPT IN THE REPO.
#
# It was reconstructed by hand every batch until now, and CLAUDE.md carries
# three separate scars from that: a flags STRING that zsh would not word-split
# (test_batch_bl silently under-ran), a `grep -E "checks,"` that missed every
# suite printing "N checks / M failures" without a comma, and a `^  FAIL:`
# grep that swallowed the one suite whose failure lines carry no indent.
# All three fixes are baked in here so they cannot be un-learned again.
#
#   ./run_battery.sh                  -> the full tier: every suite + every gate, one line each
#   ./run_battery.sh quick            -> the quick tier (see BATTERY TIERS below)
#   ./run_battery.sh bo check_hx      -> only the named targets (a suite by its code, a gate by its name)
#   ./run_battery.sh --lanes 3 [tier] -> the same, split across three lane copies at once
#
# THE THROW COUNT IS REPORTED BESIDE THE CHECK COUNT AND IS NOT OPTIONAL:
# CD found seven SCRIPT ERRORs hiding 2,714 assertions behind suites that
# printed zero failures. A suite that throws is not a suite that passed.
cd "$(dirname "$0")"
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
OUT=${DOD_BATTERY_OUT:-/tmp/dod_battery}

# TWO BATTERIES WRITING ONE LOG DIRECTORY IS A SILENT DATA FAULT, AND CP HIT IT.
# Killing a HUNG SUITE's Godot does not kill the battery that spawned it — the
# script simply moves to the next suite — so a second invocation ran alongside
# the first, both writing `$OUT`, and every count became whichever process
# finished last. Nothing errored and the report looked ordinary.
# The lock makes the second invocation refuse instead.
LOCK="$OUT/.battery.lock"
mkdir -p "$OUT"
if ! mkdir "$LOCK" 2>/dev/null; then
  echo "REFUSING: a battery is already writing $OUT (lock: $LOCK)."
  echo "If that is stale, remove it and re-run."
  exit 1
fi
trap 'rmdir "$LOCK" 2>/dev/null' EXIT INT TERM

# BATCH DE — WHAT THIS RUN ACTUALLY RAN, WRITTEN DOWN AS IT GOES.
# The count differ is a post-pass over these logs now (`check_de.gd`), and
# THIS SCRIPT DOES NOT CLEAR $OUT BETWEEN RUNS — so a target that failed to
# launch would otherwise be blessed by its PREVIOUS run's log, which is the
# one fault a count-differ must never commit. A name lands here immediately
# before its target is launched, and `run_one` truncates the log at spawn, so
# a log named in the manifest is always this run's. A subset invocation
# (`./run_battery.sh bo bp`) writes a short manifest and the differ says so
# rather than reporting a clean tree.
RAN="$OUT/.ran"
: > "$RAN"

# Suite -> extra flags. zsh does NOT word-split an unquoted string expansion,
# so flags live in an ARRAY and are expanded "${(@)...}" or the flag arrives
# as one token and is rejected.
typeset -A EXTRA
EXTRA[test_batch_bl]="--fixed-fps 12"

SUITES=(
  test_batch_ah test_batch_ah_battle test_batch_ai test_batch_aj test_batch_ak
  test_batch_al test_batch_an test_batch_ar test_batch_as test_batch_at
  test_batch_au test_batch_av test_batch_aw test_batch_ax test_batch_ay
  test_batch_az test_batch_ba test_batch_bb test_batch_bc test_batch_bd
  test_batch_be test_batch_bf test_batch_bg test_batch_bh test_batch_bi
  test_batch_bj test_batch_bk test_batch_bl test_batch_bm test_batch_bn
  test_batch_bo test_batch_bp test_batch_bq test_batch_br test_batch_bs
  test_batch_bt test_batch_bu test_batch_bv test_batch_bw test_batch_bx
  test_batch_cb test_batch_cd test_batch_ce test_batch_cp
  test_runes test_rune_battle
)
GATES=(check_parse check_flow check_map check_cl_resolver
       check_cm check_cm_live check_cn check_co check_cs check_ct check_cy
       check_cz check_da check_di check_dj check_dk check_dl check_dm check_do
       check_dp check_dr check_ds check_du check_dv check_dw check_ea check_eb
       check_ec check_ed check_eg check_eh check_ek check_el check_em
       check_es check_et check_eu check_ev check_ew check_ez check_fd
       check_fe check_ff check_fg check_fh check_fi check_fk check_fm check_fn
       check_fo check_fq check_fr check_fs check_ft check_fx check_gf check_gj
       check_gm check_gn check_go check_gp check_gq check_gs check_gt check_gu
       check_gv check_gw check_gx check_hc check_hd check_he check_hf
       check_hi check_hk check_hl check_hn check_ho check_hp check_hr check_hs
       check_ht check_hu check_hv check_hw check_hx check_hy check_hz check_ia
       check_ib check_ic check_id check_ie check_if check_ig check_ih check_ii
       check_ij check_ik check_il check_im check_in check_io check_ip check_iq
       check_ir check_is check_it check_iu check_iv check_iw check_ix check_iy check_iz check_ja check_jb check_jc check_jd check_je check_jf check_jg check_jh check_ji check_jj check_jk check_jl check_jm check_jn check_jo check_jp check_jq check_jr check_js check_jt check_jv check_jw check_jx check_jz check_ka check_kb check_kd check_ke check_kf check_kg check_kh check_kj check_kl check_km check_kr check_ks check_kt check_ku check_kv check_kw check_kx check_ky check_kz check_la check_lb check_lc check_ld check_lf check_li check_lj check_lk check_ll check_ln check_lo check_lp check_lq check_lr check_lt check_lu check_lv check_lw check_ly check_lz check_ma check_event_engine check_fight_mods check_minigames check_event_caravan check_ash_market check_ossuary check_debt_taker check_event_stranger check_ridge_watch check_forge_bell check_event_duel check_party_picks check_event_oath_stone)


# A WATCHDOG, BECAUSE A HUNG SUITE IS WORSE THAN A FAILING ONE AND BATCH CP
# FOUND ONE. `test_batch_al` stops producing output and sits at ~0% CPU
# forever; run without a bound it takes the whole battery with it, and the
# report never prints — so every count after it is missing rather than wrong,
# which is the one failure mode a count-diffing rule cannot see.
# macOS ships no `timeout`, so this is the watchdog written out: run detached,
# poll, kill on expiry, and REPORT THE TIMEOUT AS ITS OWN OUTCOME rather than
# letting it read as a suite with no count.
TIMEOUT=${DOD_SUITE_TIMEOUT:-240}

# BATCH CQ §1 — A PER-TARGET BOUND, BECAUSE "TIMED OUT" AND "HUNG" ARE NOT THE
# SAME OUTCOME AND THE WATCHDOG COULD NOT TELL THEM APART. `check_map` was
# reported as `*** TIMED OUT after 240s ***` on EVERY run including unmodified
# HEAD, which reads exactly like the four suites that genuinely deadlocked.
# It is not hung: it runs at **99% CPU for about five minutes** and then
# finishes and prints its distributions — it walks 1,500 generated maps across
# four routing policies, and that is simply what that costs. CLAUDE.md's
# hang taxonomy says CHECK CPU FIRST and it is right: ~1-2% is a deadlock or
# the idle throttle, 30-50% with a growing log is TextServer exhaustion, and
# 99% with no output is a gate doing its job slowly. Raising the GLOBAL bound
# would have blunted the watchdog for everything else, so the bound is
# per-target, the same shape `EXTRA` already uses for flags.
typeset -A TMO
TMO[check_map]=600

# BATCH FS §1 — A TRUNCATED TARGET MUST NOT READ LIKE A SILENT ONE.
#
# `--quit-after N` IS FRAMES, NOT SECONDS. FR ran a doc pre-check with
# `--quit-after 900` as a hang guard and three gates — check_cs, check_dk and
# check_dm — printed no summary line at all. The reading was very nearly
# recorded as "these three report no readable count", which is a REAL property
# of seven targets in this battery. They were being cut off mid-run.
#
# THE TWO OUTCOMES ARE INDISTINGUISHABLE FROM THE OUTSIDE, and that was
# measured rather than assumed: a truncated run and a complete one BOTH exit 0
# (FS ran check_cs both ways and diffed the codes), both print a short log, and
# neither says which happened. `checks=?` therefore meant two things, and on the
# class-merge branch — where 52 engine-bound targets go red for eight batches —
# a silent gate would be read as merge breakage rather than as the runner.
#
# THE MECHANISM IS A COMPLETION MARKER, AND IT IS THE ONE THE TABLE ALREADY
# HAD. `baselines.json` has carried an `expect` string per row since DE — a
# line that only a COMPLETE run prints — and it was set on exactly ONE row.
# It is now set on every row that reports no check count, `check_de` §1 asserts
# it, and `check_de` §2 REFUSES a no-count row that carries no marker, so a
# future no-count target cannot join the table silently. The same markers are
# read live here, so this run's own report says which of the two happened
# instead of printing `checks=?` for both.
#
# A COUNT IS ITS OWN MARKER: every counting target in this battery prints its
# tally in its FINAL summary, so a count present means the target reached its
# end. The list below is therefore only the targets that print no count at all,
# and it is DERIVED, not guessed — it is every row in `baselines.json` whose
# `checks` is null, and `check_de` §2 fails if the two populations disagree.
NO_COUNT=(check_cl_resolver check_cm check_cn check_flow
          check_map check_map_screen)

# AND THE FRAME BUDGET IS PER-TARGET RATHER THAN A SHARED LITERAL, WHICH IS THE
# OTHER HALF OF THE SAME FAULT. FR's pre-check cut three gates at a number
# chosen for a fourth. MEASURED AT FS by bisecting each one to +/-14 frames:
# check_cs completes at 1518, check_dk at 3614 and check_dm at 7115, and the
# boundary reproduces (check_cs was run twice on each side of it). So 900 was
# 59%, 25% and 13% of what the three of them actually needed.
#
# `check_ct_map` drives its own stages and quits itself; its budget is a hang
# guard and is the ONLY --quit-after in this battery. It lives here, beside the
# target it belongs to, in the same shape EXTRA and TMO already use.
typeset -A QAF
QAF[check_ct_map]=900

# THE TWO TARGETS THAT ARE SCENES RATHER THAN SCRIPTS. `check_parse` harvests
# every scene path in this file by pattern, so both stay written out in full
# here rather than being assembled from $name — a path this script builds at run
# time is a target that gate cannot see. (And the first draft of this comment
# spelled the pattern out with a placeholder name, which that same gate then
# read as a battery target and reported MISSING. A comment naming the string a
# gate matches is an asserted surface.) Both get the same watchdog and the same
# completion test as everything else now.
typeset -A SCENE
SCENE[check_map_screen]="res://check_map_screen.tscn"
SCENE[check_ct_map]="res://check_ct_map.tscn"
TMO[check_map_screen]=600
TMO[check_ct_map]=600
# BATCH FX — `check_fx` WAITS RATHER THAN WORKS, AND ITS LOW CPU IS NOT A HANG.
# It drives every node of the talent tree through `_resolve` live, and
# `battle._wait()` awaits a real timer — the hit animation's pause — unless the
# battle is in `sim` mode. The gate deliberately does not set `sim`, because
# that would change what "every node pays, live" measures. MEASURED at FX over
# the finished tree: 354 s wall, with §0-§4(a) done in about 3 s and the rest
# spent in §4(b) at a few percent CPU. The 240 s default killed it inside §4(b)
# in the pre-pass, printed as "TIMED OUT", and left `check_de` reading its count
# as `?`. So it gets its own bound at about twice the measurement, the way
# `check_map` got its own, and the global bound stays sharp for everything else.
# BATCH LF — §4(b) RUNS AT GAME SPEED 50 SINCE LF (the battery audit's P1), so its
# measurement is now seconds, not minutes. The bound stays at 720: retuning the
# stale bounds is a plain fix LF did not take (LF's report, §9).
TMO[check_fx]=720
# BATCH GV — `check_gv` DRIVES EVERY ORDINARY RUNE ON FOUR BOARDS AND WALKS FOUR
# WHOLE RUNS, AND ITS LONG WALL CLOCK IS THE WORK, NOT A HANG. Sixty runes, each
# worn and not with its engine equipped and merely owned, is 240 battle boards
# before its §1c, and §4 is four runs through the real screens. MEASURED at GV,
# standalone: 608 s, at about 40% CPU. The 240 s default would kill
# it inside §1, so it gets its own bound at about twice the measurement, the way
# `check_fx` and `check_map` got theirs.
TMO[check_gv]=1200
# BATCH HO — `check_gp` WALKS TWO WHOLE RUNS ON THE REAL SCREENS, AND ITS ROAD GREW
# TO WITHIN SECONDS OF THE DEFAULT BOUND. It read 223.7 s at HL; with two more runes
# in every offer its seeded roads run longer, and at HO it read 233.5 s standing
# alone and 229.5 s beside another lane — six seconds under 240, which a loaded
# machine would turn into a TIMED OUT that reads like a hang. It gets its own bound
# at about twice the measurement, the way `check_fx` and `check_gv` got theirs; the
# road is not shortened.
TMO[check_gp]=480
# BATCH DE — `TMO[test_batch_cd]=2400` IS GONE AND SO IS THE REASON FOR IT.
# DD gave that suite a 2400s bound because its §1 spawned forty-five child
# Godots — it ran the battery inside the battery, about 22 minutes of a run
# that had been 29.6. The differ is a post-pass over this script's own logs
# now (`check_de.gd`, baselines in `baselines.json`), so nothing in SUITES
# spawns a suite and the default 240s bound covers the lot again.

# BATTERY TIERS (19 Dec, the designer's) — WHAT A RUN RUNS, AND WHERE.
#
# A TIER IS A LIST, CHOSEN BY THE FIRST WORD:
#   full   every suite, every gate, the run harness, the two scenes, then check_de. The default.
#   quick  check_parse, every suite, the gates in QUICK_RED below, every gate from batch LA on, then check_de.
#   NAMES  exactly the targets named (a gate by its name, a suite by its name or its two-letter code), then
#          check_de, which reports a subset and cannot certify the tree.
# `--lanes N` (1 to 3) splits the run across N lane copies at once; see THE LANES at the foot of this file.
#
# QUICK_RED IS THE GATES THAT WENT RED ON THEIR OWN IN A WHOLE RUN SINCE 5 DEC (the battery profile of 19 Dec:
# runs where more than ten targets went red together, one break echoing, are left out of the count). The gates
# from LA on are not listed: they are read off the gate list below by their two-letter code, so a new gate joins
# the quick tier by joining the gate list. Edit QUICK_RED when the profile is re-run; it is a list, not a rule.
QUICK_RED=(check_di check_ed check_ek check_fi check_fr check_ho check_hu check_hx
           check_ic check_id check_ig check_is check_it check_iu check_iv check_jc
           check_jp check_jr check_js check_jw check_kf check_kt check_ku check_kv)

TIER=full
LANES=1
typeset -a NAMED
while (( $# )); do
  case $1 in
    full|quick) TIER=$1 ;;
    --lanes|-j) shift; LANES=$1 ;;
    --lanes=*)  LANES=${1#--lanes=} ;;
    check_*|test_*|harness_*) NAMED+=("$1") ;;
    [a-z][a-z]|ah_battle) NAMED+=("test_batch_$1") ;;
    *) echo "REFUSING: '$1' is not a tier (full, quick), --lanes N, or a target name."; exit 2 ;;
  esac
  shift
done
if [[ $LANES != <1-3> ]]; then
  echo "REFUSING: --lanes takes 1, 2 or 3 (got '$LANES'). More has never been measured."
  exit 2
fi
(( ${#NAMED} )) && TIER=subset

# THE PLAN — every target this run will launch, in order, check_de excepted (it always runs last, alone).
typeset -a PLAN
case $TIER in
  full)
    PLAN=($SUITES $GATES harness_1 harness_2 harness_3 check_map_screen check_ct_map) ;;
  quick)
    PLAN=(check_parse $SUITES)
    for g in $QUICK_RED; do (( ${PLAN[(Ie)$g]} )) || PLAN+=("$g"); done
    for g in $GATES; do
      c=${g#check_}
      [[ $c == [a-z][a-z] && ! $c < la ]] || continue
      (( ${PLAN[(Ie)$g]} )) || PLAN+=("$g")
    done ;;
  subset)
    PLAN=($NAMED) ;;
esac
# A NAME NOTHING CAN LAUNCH IS REFUSED BEFORE ANYTHING RUNS, rather than read later as a target with no log.
for t in $PLAN; do
  [[ $t == harness_[123] || -n ${SCENE[$t]} || -f "$t.gd" ]] && continue
  echo "REFUSING: '$t' names no target in this tree (no $t.gd)."
  exit 2
done
# A QUICK-TIER GATE THE GATE LIST DOES NOT HOLD IS A RETIRED NAME LEFT BEHIND, and it is refused the same way.
if [[ $TIER == quick ]]; then
  for g in $QUICK_RED; do
    (( ${GATES[(Ie)$g]} )) || { echo "REFUSING: QUICK_RED names $g, which the gate list does not hold."; exit 2; }
  done
fi
# What this run is, written beside the manifest for check_de: the tier, and every target it planned.
print -r -- "$TIER" > "$OUT/.tier"
print -rl -- $PLAN > "$OUT/.planned"

run_one() {
  local name=$1 log="$OUT/$1.log"
  echo "$name" >> "$RAN"
  local -a flags
  flags=(${=EXTRA[$name]})
  # BATCH FS — THE FRAME BUDGET TRAVELS WITH THE TARGET. It used to be an inline
  # literal on one line of this script; a budget written beside one target and
  # applied to another is how FR cut three gates at a number chosen for a fourth.
  [[ -n ${QAF[$name]} ]] && flags+=(--quit-after ${QAF[$name]})
  local limit=${TMO[$name]:-$TIMEOUT}
  # BATCH FS — AND THE TWO SCENE RUNS COME THROUGH HERE NOW. They used to be
  # written out by hand below with no watchdog and no completion test at all,
  # which is why `check_ct_map` — the ONLY target in this battery under a frame
  # budget — was the one target that could be silently truncated. `--script` is
  # the default; a name in SCENE is launched as a scene instead.
  #
  # WRITTEN OUT LONG-HAND, BECAUSE THE SHORT FORM IS THIS FILE'S OLDEST SCAR.
  # `target=(${SCENE[$name]:---script $name.gd})` looks right and is not:
  # **zsh does not word-split an unquoted parameter expansion**, so the whole
  # default arrives as ONE token, Godot never sees a `--script` flag, and the
  # target sits until the watchdog kills it. That is the same fault the flags
  # STRING at the top of this file cost a battery for. It was reintroduced here
  # at FS and caught by FS's own truncation control, which is the only reason
  # this comment is not a third scar.
  local -a target
  if [[ -n ${SCENE[$name]} ]]; then
    target=("${SCENE[$name]}")
  else
    target=(--script "$name.gd")
  fi
  "$GODOT" --headless --path . "${flags[@]}" "${target[@]}" >"$log" 2>&1 &
  # BATCH LF — THE WATCHDOG READS THE CLOCK, FIVE TIMES A SECOND (the battery audit's finding 6). It slept two seconds a
  # turn and added two to a counter: every target was read up to two seconds late, about three and a half minutes a run,
  # and the bound counted turns of the loop, which run longer than two seconds. `SECONDS` is the shell's own clock in
  # whole seconds, so the test is `>`: a target is never stopped before its bound, and at most a second and a poll after.
  local pid=$! start=$SECONDS timedout=0
  while kill -0 $pid 2>/dev/null; do
    if (( SECONDS - start > limit )); then
      kill -9 $pid 2>/dev/null; timedout=1; break
    fi
    sleep 0.2
  done
  wait $pid 2>/dev/null
  # A count with no comma is still a count (BQ's lost grep), and a FAIL line
  # with no indent is still a failure (BK's swallowed reason).
  #
  # BATCH CS — AND A COUNT WITH A COLON IS STILL A COUNT. THIS IS THE THIRD TIME
  # THIS GREP HAS BEEN TOO NARROW. SEVEN SUITES READ `checks=?` — ai, bm, bn, bo,
  # bp, bq, br — and BATCH DD re-derived which shape each one prints, because the
  # sentence below has been read as "seven print the colon shape" ever since:
  # SIX print `checks: N   failures: N` (bm..br) and TWO print
  # `BATCH XX: N passed, N FAILED` (ai, an); `[0-9]+ checks` matches
  # neither, so the report showed `checks=? fails=?` for ai, bm, bn, bo, bp, bq
  # and br — **every one of which CLAUDE.md pins with a number.** A count-diffing
  # rule cannot see a regression in a suite whose count reads `?`, which is the
  # same blind spot CP's watchdog exists to close, arriving through the parser
  # instead of through a hang. All three shapes are matched now.
  local checks=$(grep -oE '([0-9]+ (checks|passed))|(checks: *[0-9]+)' "$log" \
    | tail -1 | grep -oE '[0-9]+')
  local fails=$(grep -oiE '([0-9]+ (failures|failed))|((failures|failed): *[0-9]+)' "$log" \
    | tail -1 | grep -oE '[0-9]+')
  local throws=$(grep -cE 'SCRIPT ERROR|Parse Error' "$log")
  local faillines=$(grep -cE '^ *FAIL' "$log")
  # BATCH FS — THE THREE OUTCOMES, AND `checks=?` IS NO LONGER ONE OF THEM.
  # A target is COMPLETE if it printed a count (every counting target prints
  # its tally last) or, for a target that prints none by design, if it printed
  # its own `name:` end marker. Anything else was CUT OFF, and says so.
  local marker=0
  grep -qE "^$name: " "$log" && marker=1
  local by_design=0
  (( ${NO_COUNT[(I)$name]} )) && by_design=1
  if (( timedout )); then
    printf '%-22s *** TIMED OUT after %ss *** (no count; %s log lines)\n' \
      "$name" "$limit" "$(wc -l < "$log" | tr -d ' ')"
  elif [[ -z "$checks" && $marker -eq 0 ]]; then
    # NOT SILENT — INCOMPLETE. It printed no tally and never reached the end
    # marker, so it did not finish. If it was running under a frame budget,
    # that budget is the first thing to raise.
    printf '%-22s *** NO VERDICT — INCOMPLETE: no count and no `%s:` end marker (%s log lines%s) ***\n' \
      "$name" "$name" "$(wc -l < "$log" | tr -d ' ')" \
      "${QAF[$name]:+, --quit-after ${QAF[$name]} FRAMES}"
  elif [[ -z "$checks" ]]; then
    printf '%-22s checks=%-6s fails=%-4s throws=%-3s FAILlines=%-4s %s\n' \
      "$name" "none" "${fails:-none}" "$throws" "$faillines" \
      "$( (( by_design )) && echo 'COMPLETE (prints no count by design)' \
          || echo 'COMPLETE but prints NO COUNT and has no baselines.json row saying so' )"
  else
    printf '%-22s checks=%-6s fails=%-4s throws=%-3s FAILlines=%s\n' \
      "$name" "$checks" "${fails:-?}" "$throws" "$faillines"
  fi
}

# THE RUN HARNESS (gates 1/2/3) — one launch per gate number, its verdict read off its own line.
run_harness() {
  local n=${1#harness_}
  echo "harness_$n" >> "$RAN"
  DOD_GATE=$n "$GODOT" --headless --path . --script test_run_harness.gd \
    >"$OUT/harness_$n.log" 2>&1
  # BATCH FS — AND THE HARNESS OWES THE SAME ANSWER. Its verdict grep prints an
  # EMPTY field when the target did not reach its verdict, which read as a gate
  # with nothing to say. An empty verdict is now named as an incomplete run.
  local hv=$(grep -oE 'GATE [0-9] (PASS|FAIL)[^)]*\)?' "$OUT/harness_$n.log" | tail -1)
  printf '%-22s %s  throws=%s\n' "harness_$n" \
    "${hv:-*** NO VERDICT — INCOMPLETE: never printed GATE $n PASS/FAIL ***}" \
    "$(grep -cE 'SCRIPT ERROR|Parse Error' "$OUT/harness_$n.log")"
}

# ONE TARGET, AND HOW LONG IT TOOK. The seconds go to `.times` beside the logs, so the next profile reads them
# instead of guessing from log timestamps.
zmodload zsh/datetime
dispatch() {
  local t=$1 t0=$EPOCHREALTIME
  if [[ $t == harness_[123] ]]; then run_harness $t; else run_one $t; fi
  printf '%s %.1f\n' "$t" $(( EPOCHREALTIME - t0 )) >> "$OUT/.times"
}

_group() {
  case $1 in
    test_*) print SUITES ;;
    harness_*) print "RUN HARNESS (gates 1/2/3)" ;;
    check_map_screen|check_ct_map) print "SCENE RUNS (autoloads do not resolve under --script)" ;;
    *) print GATES ;;
  esac
}

MAIN_OUT=$OUT
: > "$OUT/.times"
echo "=== TIER: $TIER — ${#PLAN} targets, then check_de; $LANES lane(s) ==="

if (( LANES == 1 )); then
  # ONE AT A TIME, IN THIS TREE, AS THE BATTERY ALWAYS RAN.
  last=""
  for t in $PLAN; do
    g=$(_group $t)
    [[ $g != $last ]] && { echo "=== $g ==="; last=$g; }
    dispatch $t
  done
else
  # ── THE LANES (BATTERY TIERS, 19 Dec) ─────────────────────────────────────────
  # N COPIES OF THIS TREE, EACH RUNNING ONE TARGET AT A TIME, PULLING FROM ONE QUEUE.
  #
  # A LANE IS A CLONE MADE BY `lane.sh make`, so it carries its own `config/name` and never writes the player's
  # user folder or another lane's. The names are FIXED — `DoD battery lane 1` to `3` — so every run reuses the same
  # three user folders instead of making new ones, and they sit inside the `DoD *` spent pattern, which is what
  # `check_iu` §7 asks of every user folder. Because the names are fixed, two parallel batteries on one machine
  # would share them: a lock per lane name refuses the second.
  #
  # THE QUEUE IS LONGEST FIRST, by the seconds the last run in this output folder wrote to `.times` (the slowest
  # target alone is about ten minutes, so starting it last would leave two lanes idle). With no history, the
  # targets carrying their own watchdog bound go first, then the plan's order.
  #
  # EACH LANE WRITES ITS OWN LOGS AND MANIFEST under `$OUT/lane<k>`; when all are done they are merged into `$OUT`,
  # the manifest in plan order, and check_de reads the merged folder exactly as it reads a one-lane run.
  LANES_DIR=${DOD_LANES_DIR:-/tmp/dod_battery_lanes}
  mkdir -p "$LANES_DIR"
  typeset -a LANE_LOCKS
  release_lanes() { local l; for l in $LANE_LOCKS; do rmdir "$l" 2>/dev/null; done; rmdir "$LOCK" 2>/dev/null; }
  trap release_lanes EXIT INT TERM
  for k in {1..$LANES}; do
    lk="/tmp/dod_battery_lane_$k.lock"
    if ! mkdir "$lk" 2>/dev/null; then
      echo "REFUSING: lane $k ('DoD battery lane $k') is in use by another battery (lock: $lk). If that is stale, remove it."
      exit 1
    fi
    LANE_LOCKS+=("$lk")
    lane="$LANES_DIR/lane$k"
    [[ -d "$lane" ]] && rm -rf "$lane"
    if ! ./lane.sh make "$lane" "DoD battery lane $k" >/dev/null; then
      echo "REFUSING: lane $k could not be made at $lane."
      exit 1
    fi
    rm -rf "$OUT/lane$k"; mkdir -p "$OUT/lane$k"
    # EACH LANE'S USER FOLDER IS CLEARED, SAVES AND ALL, BEFORE IT RUNS ANYTHING (the designer's, 20 Dec). The lane
    # copy is rebuilt every run, but its `user://` is keyed by the fixed name and outlived it: a harness save left by
    # one branch's build (a newer save version) made every save-loading gate on an older branch refuse it (8 reds
    # on feat/minigames, 19 Dec). The folder is cleared only under the exact lane name, never another; Godot
    # makes it again on the first launch. The one-lane run above is the live project and is never cleared here.
    lane_user="$HOME/Library/Application Support/Godot/app_userdata/DoD battery lane $k"
    [[ $OSTYPE != darwin* ]] && lane_user="${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/DoD battery lane $k"
    if [[ ${lane_user:t} == "DoD battery lane $k" && -d "$lane_user" ]]; then
      rm -rf "$lane_user"
      if [[ -e "$lane_user" ]]; then
        echo "REFUSING: lane $k's user folder could not be cleared ($lane_user)."
        exit 1
      fi
    fi
  done

  # The queue, longest first.
  typeset -A HIST
  if [[ -f "$OUT/.times.last" ]]; then
    while read -r n s; do HIST[$n]=$s; done < "$OUT/.times.last"
  fi
  typeset -a ORDER
  ORDER=(${(f)"$(for t in $PLAN; do
      w=${HIST[$t]:-}
      [[ -z $w ]] && { [[ -n ${TMO[$t]} ]] && w=${TMO[$t]} || w=0; }
      printf '%s %s\n' "$w" "$t"
    done | sort -s -k1,1 -rn | cut -d' ' -f2)"})
  print -rl -- $ORDER > "$OUT/.queue"

  queue_pop() {
    local t
    until mkdir "$MAIN_OUT/.qlock" 2>/dev/null; do sleep 0.05; done
    t=$(head -n 1 "$MAIN_OUT/.queue")
    tail -n +2 "$MAIN_OUT/.queue" > "$MAIN_OUT/.queue.tmp" && mv "$MAIN_OUT/.queue.tmp" "$MAIN_OUT/.queue"
    rmdir "$MAIN_OUT/.qlock"
    print -r -- "$t"
  }
  lane_worker() {
    local k=$1 t
    cd "$LANES_DIR/lane$k" || return 1
    OUT="$MAIN_OUT/lane$k"; RAN="$OUT/.ran"; : > "$RAN"; : > "$OUT/.times"
    while t=$(queue_pop); [[ -n $t ]]; do
      dispatch $t > "$OUT/.line.$t"
      sed "s/^/[lane $k] /" "$OUT/.line.$t"
    done
  }
  typeset -a WPIDS
  for k in {1..$LANES}; do lane_worker $k & WPIDS+=($!); done
  wait $WPIDS

  # THE MERGE — every lane's logs into `$OUT`, the manifest rebuilt in plan order, the report reprinted in order.
  : > "$RAN"
  for t in $PLAN; do
    for k in {1..$LANES}; do
      if grep -qxF "$t" "$OUT/lane$k/.ran" 2>/dev/null; then
        cp "$OUT/lane$k/$t.log" "$OUT/$t.log"
        echo "$t" >> "$RAN"
        cat "$OUT/lane$k/.times" >> "$OUT/.times"
        break
      fi
    done
  done
  sort -u -o "$OUT/.times" "$OUT/.times"
  echo "=== MERGED REPORT, IN PLAN ORDER ==="
  last=""
  for t in $PLAN; do
    g=$(_group $t)
    [[ $g != $last ]] && { echo "=== $g ==="; last=$g; }
    found=0
    for k in {1..$LANES}; do
      [[ -f "$OUT/lane$k/.line.$t" ]] && { cat "$OUT/lane$k/.line.$t"; found=1; break; }
    done
    (( found )) || printf '%-22s *** NEVER RAN — no lane took it from the queue ***\n' "$t"
  done
  cd "$LANES_DIR/lane1"
fi
cp "$OUT/.times" "$OUT/.times.last" 2>/dev/null

# BATCH DE — THE COUNT DIFFER, AND IT IS A PROPERTY OF THE RUN.
# It reads the logs above and `baselines.json`; it spawns nothing, so the
# nesting DD paid 20 minutes for is now structurally impossible rather than
# merely avoided. Its verdict is echoed here because it is this run's verdict
# — a FALL in a check count or a RISE in a failure count is the thing the
# battery exists to notice, and an aggregate hides both.
# BATTERY TIERS — it reads `.tier` and `.planned` too: a quick run must have run every target it planned, and says
# it cannot certify the tree; a full run must have run every recorded target, as before.
echo "=== THE COUNT DIFFER (post-pass over the logs above; spawns nothing) ==="
OUT=$MAIN_OUT; RAN="$OUT/.ran"
run_one check_de
grep -E '^(FAIL|NOTICE|TIER): ' "$OUT/check_de.log" || true
grep -E '^check_de: ' "$OUT/check_de.log"
echo "=== DONE. Logs in $OUT ==="
