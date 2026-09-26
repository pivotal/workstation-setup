#!/usr/bin/env bash
#
# Deferred post-install steps: the ones that cost something or are a real choice (start
# a VM, open an app, change the prompt). Shell setup doesn't belong here; scripts do that
# directly with append_once. Each queued step is written to POST_INSTALL_FILE right away,
# so the list survives a run that stops early. At the end, finished.sh runs that file,
# which asks before every step (default No); it stays in ~ to run again later.

POST_INSTALL_FILE="$HOME/workstation-post-install.sh"
POST_INSTALL_COUNT=0

# Start this run's file, replacing any list from an earlier run.
post_install_init() {
  {
    echo '#!/usr/bin/env bash'
    echo '#'
    echo "# Optional steps left by workstation-setup on $(date '+%Y-%m-%d')."
    echo '# Run it any time; each step asks first and defaults to No.'
    echo
    echo 'ask() { local reply=""; printf "\n%s [y/N] " "$1"; read -r reply || true; [[ $reply =~ ^[yY]([eE][sS])?$ ]]; }'
    declare -f append_once
  } > "$POST_INSTALL_FILE"
  chmod +x "$POST_INSTALL_FILE"
}

# post_install DESCRIPTION COMMAND: queue COMMAND (one line of shell) to offer at the end.
post_install() {
  local question=${1//\'/\'\\\'\'}
  # Already queued (e.g. an opt-in passed twice)
  grep -qxF "if ask '$question'; then" "$POST_INSTALL_FILE" 2>/dev/null && return 0
  printf "\nif ask '%s'; then\n  %s\nfi\n" "$question" "$2" >> "$POST_INSTALL_FILE"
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
