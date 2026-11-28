# smoke.sh:  quick "does it actually run?" checks for what the scripts install
#
# Install scripts register checks next to their installs:
#   smoke jq 'jq --version'                  # LABEL COMMAND
#   smoke_app slack 'Slack'                  # CASK APP-NAME (checks /Applications/APP-NAME.app)
#
# finished.sh calls smoke_run, which runs each COMMAND in a new zsh login shell (so it also
# proves ~/.zshenv and ~/.zprofile put the tool on the PATH) and prints one line per check.
# Failures are reported, never fatal: a user's setup carries on. CI and test/tart.sh look for
# the "Smoke check failed:" lines (check-brew-log.sh) and fail the run.
#
# Labels use the formula or cask name. SMOKE_SKIP (space-separated labels) skips checks for
# things deliberately not installed, such as the casks CI skips.

SMOKE_LABELS=()
SMOKE_COMMANDS=()

smoke() {
  [[ " ${SMOKE_SKIP:-} " == *" $1 "* ]] && return 0
  SMOKE_LABELS+=("$1")
  SMOKE_COMMANDS+=("$2")
}

smoke_app() {
  smoke "$1" "test -d '/Applications/$2.app'"
}

smoke_run() {
  (( ${#SMOKE_LABELS[@]} )) || return 0
  local i failed=0
  echo
  echo "Checking that the installed tools run..."
  for i in "${!SMOKE_LABELS[@]}"; do
    # perl's alarm stands in for `timeout`, which macOS doesn't ship.
    if perl -e 'alarm 120; exec @ARGV' zsh -lc "${SMOKE_COMMANDS[$i]}" </dev/null >/dev/null 2>&1; then
      echo "  ok  ${SMOKE_LABELS[$i]}"
    else
      echo "Smoke check failed: ${SMOKE_LABELS[$i]} (${SMOKE_COMMANDS[$i]})"
      failed=$((failed + 1))
    fi
  done
  if (( failed )); then
    echo "$failed check(s) failed. Scroll up for that tool's install output."
  fi
  return 0
}
