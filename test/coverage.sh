#!/usr/bin/env bash
#
# test/coverage.sh:  track how much the Tart tests cover, and whether that's getting better
#
# Commands:
#   static            print what the scripts' checks cover (no VM needed)
#   record LOGDIR     add a run-all result (test/logs/run-all-*) to test/coverage-history.jsonl
#   report [N]        show the last N runs (default 10) and what changed since the previous
#                     run; exits 1 if anything regressed
#   estimate [NAME..] how long a run-all (of all opt-ins, or just these) should take, from
#                     the times of earlier runs
#   durations LOGDIR  print how long each part of a run-all took, in seconds
#
# test/coverage-history.jsonl is committed, so it's public. It holds only things that are
# already public in this repo, plus the date and commit: opt-in names, check labels taken
# from the scripts, counts, and the macOS version tested. No paths, user or host names,
# IP addresses, log text or details of the machine that ran the tests. Failure details are
# reduced to KIND:LABEL, and any label that isn't a plain name is dropped. Run times are
# whole seconds per part (the defaults, each opt-in, the total).
#
# Needs jq.

set -euo pipefail
cd "$(dirname "$0")/.."

HISTORY="${COVERAGE_HISTORY:-test/coverage-history.jsonl}"   # override for testing
command -v jq >/dev/null || { echo "Error: coverage.sh needs jq (brew install jq)" >&2; exit 1; }

# Only plain names may go into the public history.
safe_label() { [[ "$1" =~ ^[A-Za-z0-9@._+-]{1,64}$ ]] && printf '%s' "$1"; }

# --- static coverage: read straight from the scripts -------------------------------------

packages() {   # one name per line, for every `brew install` (tap prefixes dropped)
  grep -hE '^[^#]*(^|[;&|[:space:]])brew install ' scripts/common/*.sh scripts/opt-in/*.sh |
    sed -E 's/#.*//; s/.*brew install//; s/(\|\||&&|;|\||>).*//' |
    tr ' ' '\n' | grep -vE '^-|[$]' | grep . | sed 's#.*/##' | sort -u
}

smoke_labels() {   # every label passed to smoke / smoke_app
  grep -hoE '^[[:space:]]*smoke(_app)?[[:space:]]+[^[:space:]]+' scripts/common/*.sh scripts/opt-in/*.sh |
    awk '{print $2}' | sort -u
}

post_install_calls() {   # one line per post_install call, continuation lines joined
  awk '/\\$/ { sub(/\\$/, ""); buf = buf $0; next } { print buf $0; buf = "" }' \
    scripts/common/*.sh scripts/opt-in/*.sh | grep -E '^[[:space:]]*(POST_INSTALL_NEEDS_VM=1 )?post_install "'
}

static_json() {
  local pkgs labels covered opt_ins opt_ins_smoke calls with_check
  pkgs=$(packages); labels=$(smoke_labels)
  covered=$(comm -12 <(echo "$pkgs") <(echo "$labels") | grep -c . || true)
  opt_ins=$(ls scripts/opt-in/*.sh | wc -l | tr -d ' ')
  opt_ins_smoke=$(grep -lE '^[[:space:]]*smoke(_app)? ' scripts/opt-in/*.sh | wc -l | tr -d ' ')
  calls=$(post_install_calls | grep -c . || true)
  # Arguments are double-quoted; a third one is the check.
  with_check=$(post_install_calls | sed 's/\\"//g' |
    awk -F'"' '{ if ((NF - 1) / 2 >= 3) n++ } END { print n + 0 }')
  jq -n --argjson p "$(echo "$pkgs" | grep -c .)" --argjson pc "$covered" \
        --argjson o "$opt_ins" --argjson os "$opt_ins_smoke" \
        --argjson c "$calls" --argjson cc "$with_check" \
    '{packages: $p, packages_with_smoke_check: $pc, opt_ins: $o, opt_ins_with_smoke_check: $os,
      post_install_steps: $c, post_install_steps_with_check: $cc}'
}

cmd_static() {
  static_json | jq -r '
    "Packages with a smoke check:        \(.packages_with_smoke_check)/\(.packages)",
    "Opt-ins with a smoke check:         \(.opt_ins_with_smoke_check)/\(.opt_ins)",
    "Post-install steps with a check:    \(.post_install_steps_with_check)/\(.post_install_steps)"'
  echo
  echo "Packages without a smoke check:"
  comm -23 <(packages) <(smoke_labels) | sed 's/^/  /'
}

# --- results of one run-all ------------------------------------------------------------

# Failures in one log, as KIND:LABEL lines (LABEL only when it's a plain name).
failures_in() {
  local log="$1" line label
  while IFS= read -r line; do
    case "$line" in
      "Smoke check failed: "*)
        label=$(safe_label "$(sed -E 's/^Smoke check failed: ([^ ]+) \(.*/\1/' <<< "$line")" || true)
        echo "smoke${label:+:$label}" ;;
      "Re-run check failed: "*)
        label=$(safe_label "$(sed -E 's#^Re-run check failed: ~/([^ ]+) .*#\1#' <<< "$line")" || true)
        echo "rerun${label:+:$label}" ;;
      "Shell check failed:"*)   echo "shell" ;;
      "Install check failed:"*) echo "install" ;;
      "Error:"*)                echo "brew" ;;
    esac
  done < <(tr -d '\r' < "$log" | grep -E '^(Smoke|Re-run|Shell|Install) check failed:|^Error:' |
           grep -vE 'It seems there is already an? (App|Binary) at')
  if [[ "$(basename "$log")" == defaults*.log ]] && ! grep -q '^setup.sh exit code: 0' "$log"; then
    echo "exit"
  fi
}

# How long each part of a run-all took, as JSON: {total, defaults, opt_ins: {NAME: seconds}}.
# tart.sh writes LOGDIR/durations; for runs from before it did, work it out from when each
# log was created (stat -f %B, macOS) and last written.
durations_json() {
  local dir="$1" name secs log prev="" prev_start=0 start end opt_ins="{}" defaults="" total=""
  if [ -f "$dir/durations" ]; then
    while read -r name secs; do
      [[ "$secs" =~ ^[0-9]+$ ]] || continue
      case "$name" in
        total) total=$secs ;;
        defaults) defaults=$secs ;;
        *) name=$(safe_label "$name") || continue
           opt_ins=$(jq --arg n "$name" --argjson s "$secs" '. + {($n): $s}' <<< "$opt_ins") ;;
      esac
    done < "$dir/durations"
  else
    start=$(stat -f %B "$dir") || return 0
    while read -r log; do
      name=$(safe_label "$(basename "$log" .log)") || continue
      case "$name" in defaults*) continue ;; esac
      local b; b=$(stat -f %B "$log")
      [ -z "$defaults" ] && defaults=$(( b - start ))
      if [ -n "$prev" ]; then
        opt_ins=$(jq --arg n "$prev" --argjson s $(( b - prev_start )) '. + {($n): $s}' <<< "$opt_ins")
      fi
      prev=$name; prev_start=$b
    done < <(for log in "$dir"/*.log; do echo "$(stat -f %B "$log") $log"; done | sort -n | cut -d' ' -f2-)
    if [ -n "$prev" ]; then
      end=$(stat -f %m "$dir/$prev.log.check" 2>/dev/null || stat -f %m "$dir/$prev.log")
      opt_ins=$(jq --arg n "$prev" --argjson s $(( end - prev_start )) '. + {($n): $s}' <<< "$opt_ins")
      total=$(( end - start ))
    fi
  fi
  jq -cn --argjson o "$opt_ins" --arg d "$defaults" --arg t "$total" \
    '{total: ($t | tonumber? // null), defaults: ($d | tonumber? // null), opt_ins: $o}'
}

smoke_ok_in() { tr -d '\r' < "$1" | grep -cE '^  ok  [A-Za-z0-9@._+-]+$' || true; }

cmd_record() {
  local dir="${1:?usage: coverage.sh record test/logs/run-all-<timestamp>}" log name
  local results="{}" ok=0 failed_smoke=0 commit dirty macos
  [ -d "$dir" ] || { echo "Error: no such directory: $dir" >&2; exit 1; }
  for log in "$dir"/*.log; do
    name=$(safe_label "$(basename "$log" .log)") || continue
    ok=$((ok + $(smoke_ok_in "$log")))
    failed_smoke=$((failed_smoke + $(grep -c '^Smoke check failed:' "$log" || true)))
    results=$(jq --arg n "$name" --argjson f "$(failures_in "$log" | sort -u | jq -R . | jq -s .)" \
      '. + {($n): (if ($f | length) == 0 then "pass" else $f end)}' <<< "$results")
  done
  commit=$(git rev-parse --short HEAD)
  dirty=$([ -n "$(git status --porcelain -- scripts setup.sh test .github)" ] && echo true || echo false)
  macos=$(safe_label "$(cat "$dir/macos-version" 2>/dev/null)" || echo unknown)
  jq -cn --arg date "$(date -u +%Y-%m-%d)" --arg commit "$commit" --argjson dirty "$dirty" \
         --arg macos "$macos" --argjson static "$(static_json)" --argjson results "$results" \
         --argjson ok "$ok" --argjson bad "$failed_smoke" --argjson durations "$(durations_json "$dir")" '
    {date: $date, commit: $commit, uncommitted_changes: $dirty, macos: $macos,
     static: $static, durations: $durations,
     run: {tested: ($results | length),
           passed: ([$results[] | select(. == "pass")] | length),
           smoke_checks_passed: $ok, smoke_checks_failed: $bad},
     results: $results}' >> "$HISTORY"
  echo "Recorded in $HISTORY:"
  tail -1 "$HISTORY" | jq -c '{date, commit, run, minutes: ((.durations.total // 0) / 60 | round)}'
}

# --- run times ---------------------------------------------------------------------------

# Average seconds per part over every recorded run that has times:
# {runs, total, defaults, opt_ins: {NAME: seconds}, per_opt_in: mean of the opt-in averages,
#  slowest: {name, seconds}}
average_durations() {
  jq -s '[.[] | .durations | select(. != null and .total != null)] as $d |
    def avg(xs): if (xs | length) == 0 then null else (xs | add / length | round) end;
    ([$d[].opt_ins | keys[]] | unique) as $names |
    ($names | map({key: ., value: avg([$d[].opt_ins[.] | select(. != null)])}) | from_entries) as $o |
    {runs: ($d | length), total: avg([$d[].total]), defaults: avg([$d[].defaults | select(. != null)]),
     opt_ins: $o,
     per_opt_in: avg([$o[]]),
     slowest: ($o | to_entries | max_by(.value) | {name: .key, seconds: .value})}' "$HISTORY"
}

mins() { echo $(( ($1 + 30) / 60 )); }

cmd_estimate() {
  local avg runs name secs sum unknown=()
  [ -s "$HISTORY" ] || { echo "No run times recorded yet."; return 0; }
  avg=$(average_durations)
  runs=$(jq -r .runs <<< "$avg")
  if [ "$runs" = 0 ]; then echo "No run times recorded yet."; return 0; fi
  if [ $# -eq 0 ]; then
    echo "A full run-all has taken $(mins "$(jq -r .total <<< "$avg")") min on average" \
         "($runs run(s)): $(mins "$(jq -r .defaults <<< "$avg")") min for the defaults, then" \
         "about $(mins "$(jq -r .per_opt_in <<< "$avg")") min per opt-in (the slowest," \
         "$(jq -r .slowest.name <<< "$avg"), takes $(mins "$(jq -r .slowest.seconds <<< "$avg")") min)."
    return 0
  fi
  sum=$(jq -r .defaults <<< "$avg")
  for name in "$@"; do
    secs=$(jq -r --arg n "$name" '.opt_ins[$n] // empty' <<< "$avg")
    if [ -z "$secs" ]; then secs=$(jq -r .per_opt_in <<< "$avg"); unknown+=("$name"); fi
    sum=$((sum + secs))
  done
  echo "Expect about $(mins "$sum") min: $(mins "$(jq -r .defaults <<< "$avg")") min for the defaults," \
       "then the opt-ins (averages from $runs earlier run(s)${unknown[*]:+; no times yet for ${unknown[*]}, so using a typical opt-in})."
}

# --- report ----------------------------------------------------------------------------

cmd_report() {
  local n="${1:-10}" count
  [ -s "$HISTORY" ] || { echo "No runs recorded yet. Run ./test/tart.sh run-all first."; exit 0; }
  count=$(grep -c . "$HISTORY")
  echo "Last $(( n < count ? n : count )) of $count run(s):"
  echo
  tail -n "$n" "$HISTORY" | jq -rs '
    (["date", "commit", "macOS", "time", "passing", "smoke checks", "pkgs w/ check", "steps w/ check"] | @tsv),
    (.[] | [.date, (.commit + (if .uncommitted_changes then "+" else "" end)), .macos,
            (if .durations.total then "\(.durations.total / 60 | round) min" else "?" end),
            "\(.run.passed)/\(.run.tested)",
            "\(.run.smoke_checks_passed)/\(.run.smoke_checks_passed + .run.smoke_checks_failed)",
            "\(.static.packages_with_smoke_check)/\(.static.packages)",
            "\(.static.post_install_steps_with_check)/\(.static.post_install_steps)"] | @tsv)' |
    column -t -s $'\t' | sed 's/^/  /'
  echo "  (+ = run with uncommitted changes)"
  echo
  cmd_estimate | sed 's/^/  /'

  if (( count < 2 )); then return 0; fi
  echo
  echo "Since the previous run:"
  local changes
  changes=$(tail -n 2 "$HISTORY" | jq -rs '
    .[0].results as $a | .[1].results as $b |
    def fails(x): if x == "pass" or x == null then [] else x end;
    ([$b | keys[] | . as $k
      | (fails($b[$k]) - fails($a[$k])) as $new
      | select(($new | length) > 0 and $a[$k] != null)
      | "REGRESSION  \($k): \($new | join(", "))"]) +
    ([$a | keys[] | . as $k
      | (fails($a[$k]) - fails($b[$k])) as $fixed
      | select(($fixed | length) > 0 and $b[$k] != null)
      | "fixed       \($k): \($fixed | join(", "))"]) +
    ([$b | keys[] | select($a[.] == null) | "new         \(.): \(if $b[.] == "pass" then "pass" else ($b[.] | join(", ")) end)"]) +
    ([$a | keys[] | select($b[.] == null) | "not tested  \(.)"]) |
    if length == 0 then "  no changes" else .[] | "  " + . end')
  echo "$changes"
  # Exit 1 on a regression, so this can gate a release.
  ! grep -q REGRESSION <<< "$changes"
}

case "${1:-}" in
  static) cmd_static ;;
  record) shift; cmd_record "$@" ;;
  report) shift; cmd_report "$@" ;;
  estimate) shift; cmd_estimate "$@" ;;
  durations) shift; durations_json "${1:?usage: coverage.sh durations LOGDIR}" | jq . ;;
  *) sed -n '3,22p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
