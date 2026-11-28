#!/usr/bin/env bash
#
# check-brew-log.sh:  fail if a captured setup log contains Homebrew errors or failed checks
#   (smoke checks from scripts/helpers/smoke.sh, and the Shell/Re-run checks from test/vm-checks.sh)
#
# Most installs run inside `set +e` blocks so one failure doesn't abort a real setup,
# which also means a renamed or removed formula/cask doesn't fail the run. This
# surfaces those errors. Deprecation warnings are annotated but don't fail the build.
#
# Arguments:
#   - path to the captured log
#   - optional label (e.g. the opt-in name) to title the annotations
#

log="$1"
title="${2:+ title=$2}"

# Conflicts with apps the GitHub runner image ships preinstalled (e.g. Chrome, Firefox)
# are noise from the environment, not a broken script.
ignore='It seems there is already an? (App|Binary) at'

grep -E 'has been deprecated' "$log" | sort -u | while read -r line; do
  echo "::warning${title}::$line"
done

errors=$( { grep -E '^Error:' "$log" | grep -vE "$ignore"; grep -E '^(Smoke|Shell|Re-run|Install) check failed:' "$log"; } | sort -u)
if [ -n "$errors" ]; then
  while read -r line; do
    echo "::error${title}::$line"
  done <<< "$errors"
  exit 1
fi

echo "No Homebrew errors or failed checks found."
