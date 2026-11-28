#!/usr/bin/env bash
#
# Deferred post-install steps: the ones that cost something or are a real choice (start
# a VM, open an app, change the prompt). Shell setup doesn't belong here; scripts do that
# directly with append_once. Each queued step is written to POST_INSTALL_FILE right away,
# so the list survives a run that stops early. At the end, finished.sh runs that file,
# which asks before every step (default No); it stays in ~ to run again later.

POST_INSTALL_FILE="$HOME/workstation-post-install.sh"
POST_INSTALL_COUNT=0
PRIVACY_NOTES=()

# privacy_note TEXT: usage data an app sends until you switch it off in its own settings,
# which this setup can't change for you. Printed now, and listed again at the end
# (privacy_notes_run in finished.sh) so it doesn't scroll away.
privacy_note() {
  PRIVACY_NOTES+=("$1")
  echo "Privacy: $1"
}

privacy_notes_run() {
  (( ${#PRIVACY_NOTES[@]} )) || return 0
  echo
  echo "These apps send usage data until you turn it off in their settings:"
  printf '  - %s\n' "${PRIVACY_NOTES[@]}"
}

# Start this run's file, replacing any list from an earlier run.
post_install_init() {
  {
    echo '#!/usr/bin/env bash'
    echo '#'
    echo "# Optional steps left by workstation-setup on $(date '+%Y-%m-%d')."
    echo '# Run it any time; each step asks first and defaults to No.'
    echo
    echo 'ask() { local reply=""; printf "\n%s [y/N] " "$1"; read -r reply || true; [[ $reply =~ ^[yY]([eE][sS])?$ ]]; }'
    # Steps that start a Linux VM can't work inside a macOS VM, so test runs skip them.
    echo 'ask_vm() { if [ -n "${WS_SKIP_VM_STEPS:-}" ]; then printf "\n%s [skipped: this Mac can'"'"'t run VMs]\n" "$1"; return 1; fi; ask "$1"; }'
    # check WHAT COMMAND: retry COMMAND for up to 3 minutes (services start in the background)
    echo 'check() { local i; printf "Checking it worked...\n"; for i in $(seq 1 36); do eval "$2" >/dev/null 2>&1 && { echo "  ok"; return 0; }; sleep 5; done; echo "Smoke check failed: $1 ($2)"; }'
    declare -f append_once
  } > "$POST_INSTALL_FILE"
  chmod +x "$POST_INSTALL_FILE"
}

# post_install DESCRIPTION COMMAND [CHECK]: queue COMMAND (one line of shell) to offer at
# the end. CHECK, if given, is a command that succeeds once COMMAND has worked; it's retried
# for a few minutes and prints "Smoke check failed:" if it never does (see smoke.sh).
# Prefix with POST_INSTALL_NEEDS_VM=1 for a step that starts a Linux VM (Colima, Podman):
# users are asked as usual, but test runs in a macOS VM (WS_SKIP_VM_STEPS=1) skip it.
post_install() {
  local question=${1//\'/\'\\\'\'} asker=ask
  [ "${POST_INSTALL_NEEDS_VM:-0}" = 1 ] && asker=ask_vm
  # Already queued (e.g. an opt-in passed twice)
  grep -qxF "if $asker '$question'; then" "$POST_INSTALL_FILE" 2>/dev/null && return 0
  local check=${3:-} check_line=""
  check=${check//\'/\'\\\'\'}
  [ -n "$check" ] && check_line="  check '$question' '$check'"$'\n'
  printf "\nif %s '%s'; then\n  %s\n%sfi\n" "$asker" "$question" "$2" "$check_line" >> "$POST_INSTALL_FILE"
  POST_INSTALL_COUNT=$((POST_INSTALL_COUNT + 1))
}

# Offer the queued steps if someone is at the keyboard; otherwise say where the file is.
# SKIP_POST_INSTALL=1 skips the prompts (the file is still written).
post_install_run() {
  if (( POST_INSTALL_COUNT == 0 )); then
    rm -f "$POST_INSTALL_FILE"
    return 0
  fi

  echo
  echo "$POST_INSTALL_COUNT optional step(s) left, saved to $POST_INSTALL_FILE"
  if [ -t 0 ] && (( ${SKIP_POST_INSTALL:-0} == 0 )); then
    bash "$POST_INSTALL_FILE" || true
  else
    echo "Run it when you're ready: $POST_INSTALL_FILE"
  fi
}
