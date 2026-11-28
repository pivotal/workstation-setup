#!/usr/bin/env bash
#
# test/tart.sh:  run setup.sh inside a throwaway macOS VM (Tart) instead of on your Mac
#
# See TESTING.md for the full walkthrough.
#
# Commands:
#   base             one-time: download the macOS image and make the clean "ws-base" VM
#   run [opt-ins]    clone a fresh VM from ws-base, copy this repo in, run ./setup.sh [opt-ins],
#                    then check that an interactive zsh starts cleanly
#   rerun [opt-ins]  run ./setup.sh again in the existing VM; with the same opt-ins as last
#                    time, also fail if the second run changed any dotfiles
#   run-all [names]  the full test, headless: defaults on a fresh VM (run twice, with the
#                    re-run, post-install and shell checks), then every opt-in (or just NAMES)
#                    in its own clone of that VM, each installed twice with the same checks.
#                    A full run is added to test/coverage-history.jsonl (test/coverage.sh)
#   ssh              open a shell in the test VM
#   stop             stop the test VM (keeps it)
#   clean            stop and delete the test VM
#   clean-all        delete the test VMs and ws-base, and prune Tart's image cache
#
# Environment variables:
#   TART_IMAGE         image to build ws-base from (default: macos-sequoia-vanilla, a fresh Mac)
#   HEADLESS=1         no VM window; run setup.sh over SSH instead of in the VM's Terminal
#   VM_DISPLAY         VM screen size when it has a window (default 1920x1200)
#   SKIP_POST_INSTALL  passed to setup.sh (default 1 here, so runs are unattended; run-all
#                      runs the optional steps itself, answering yes)
#   ENABLE_ANALYTICS   leave unset: test runs force SKIP_ANALYTICS=1 so they don't report
#   VM_DISK_GB / VM_CPU / VM_MEMORY_MB   ws-base sizing (default 100 / 4 / 8192)
#   RECORD=1           also record a run-all of just some opt-ins in the coverage history
#

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="$REPO_DIR/test/logs"

TART_IMAGE="${TART_IMAGE:-ghcr.io/cirruslabs/macos-sequoia-vanilla:latest}"
BASE_VM="ws-base"
TEST_VM="ws-test"
DEFAULTS_VM="ws-defaults"   # run-all: ws-test after the defaults, cloned for each opt-in
OPT_IN_VM="ws-opt-in"
VM_USER="admin"   # the Cirrus Labs images log in as admin / admin
SSH_KEY="$HOME/.ssh/tart_workstation_setup"
SSH_OPTS=(-i "$SSH_KEY" -o IdentitiesOnly=yes -o StrictHostKeyChecking=no
          -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=5)

die() { echo "Error: $*" >&2; exit 1; }
info() { printf '\n==> %s\n' "$*"; }

# `tart list` columns: Source Name Disk Size ... State (local VMs have Source "local")
vm_exists() { tart list 2>/dev/null | awk -v vm="$1" '$1 == "local" && $2 == vm { f=1 } END { exit !f }'; }
vm_running() { tart list 2>/dev/null | awk -v vm="$1" '$1 == "local" && $2 == vm && $NF == "running" { f=1 } END { exit !f }'; }

require_tart() {
  command -v tart >/dev/null || die "tart isn't installed. See TESTING.md (brew install openai/tools/tart)"
}

# Start a VM in the background (with a window unless HEADLESS=1) and wait until SSH answers.
start_vm() {
  local vm="$1"
  if vm_running "$vm"; then
    echo "$vm is already running"
  elif [ "${HEADLESS:-0}" = "1" ]; then
    info "Booting $vm (no window)"
    tart run --no-graphics "$vm" >/dev/null 2>&1 &
  else
    info "Booting $vm (a VM window will open)"
    tart run "$vm" >/dev/null 2>&1 &
  fi
  VM_IP="$(tart ip --wait 180 "$vm")" || die "$vm didn't get an IP address"
  echo "$vm is at $VM_IP; waiting for SSH..."
  for _ in $(seq 1 60); do
    if [ -f "$SSH_KEY" ] && ssh "${SSH_OPTS[@]}" -o BatchMode=yes "$VM_USER@$VM_IP" true 2>/dev/null; then
      return 0
    fi
    # Before the key is installed (first boot of ws-base), just wait for the port.
    if [ ! -f "$SSH_KEY.installed" ] && nc -z -G 2 "$VM_IP" 22 2>/dev/null; then
      return 0
    fi
    sleep 3
  done
  if ping -c1 -t2 "$VM_IP" 2>&1 | grep -q "No route to host"; then
    die "macOS is blocking this app from reaching the VM ($VM_IP). Allow your terminal app in System Settings > Privacy & Security > Local Network, then retry."
  fi
  die "SSH on $vm never came up"
}

vm_ssh() { ssh "${SSH_OPTS[@]}" "$VM_USER@$VM_IP" "$@"; }

cmd_base() {
  require_tart
  if vm_exists "$BASE_VM"; then
    die "$BASE_VM already exists. To rebuild it (keeping the downloaded image): tart delete $BASE_VM"
  fi

  info "Cloning $TART_IMAGE -> $BASE_VM (the first time, this downloads the image)"
  tart clone "$TART_IMAGE" "$BASE_VM"
  tart set "$BASE_VM" --disk-size "${VM_DISK_GB:-100}" --cpu "${VM_CPU:-4}" --memory "${VM_MEMORY_MB:-8192}"

  if [ ! -f "$SSH_KEY" ]; then
    info "Creating an SSH key just for these VMs: $SSH_KEY"
    ssh-keygen -q -t ed25519 -N '' -C tart-workstation-setup -f "$SSH_KEY"
  fi
  rm -f "$SSH_KEY.installed"

  HEADLESS=1 start_vm "$BASE_VM"
  info "Installing the SSH key in $BASE_VM"
  # The image's password is the well-known default "admin"; SSH_ASKPASS types it for us.
  local askpass
  askpass="$(mktemp -t tart-askpass)"
  printf '#!/bin/sh\necho admin\n' > "$askpass"
  chmod 700 "$askpass"
  SSH_ASKPASS="$askpass" SSH_ASKPASS_REQUIRE=force \
    ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
      -o PreferredAuthentications=password,keyboard-interactive "$VM_USER@$VM_IP" \
      'mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys' \
      < "$SSH_KEY.pub"
  rm -f "$askpass"
  touch "$SSH_KEY.installed"
  vm_ssh 'sw_vers; echo; sudo -n true && echo "Passwordless sudo: yes" || echo "Passwordless sudo: no (setup.sh will ask; the password is admin)"'

  info "Shutting $BASE_VM down; it stays untouched from now on"
  tart stop "$BASE_VM"
  echo "Done. Next: $0 run [opt-ins...]"
}

# Copy the working tree (including uncommitted changes) into the VM.
push_repo() {
  info "Copying $REPO_DIR into the VM's ~/workstation-setup"
  rsync -a --delete --exclude .git --exclude test/logs \
        -e "ssh ${SSH_OPTS[*]}" "$REPO_DIR/" "$VM_USER@$VM_IP:workstation-setup/"
}

# run_setup LOG [opt-ins...]: run ./setup.sh in the VM and save its output to LOG.
# Returns setup.sh's exit code.
run_setup() {
  local log="$1" args="" status
  shift
  [ $# -gt 0 ] && args="$(printf ' %q' "$@")"

  if [ "${HEADLESS:-0}" = "1" ]; then
    info "Running ./setup.sh$args in the VM over SSH"
    set +e
    # -tt forces a terminal even when this script's own stdin isn't one, so setup.sh's
    # `clear` and sudo prompt behave as they would for a person at the keyboard.
    # ssh passes TERM through. Background jobs and IDE shells often have none, or "dumb",
    # which gives the VM a terminal that can't clear or show colour, so use a real one.
    local term="${TERM:-}"
    case "$term" in ""|dumb) term=xterm-256color ;; esac
    TERM="$term" ssh -tt "${SSH_OPTS[@]}" "$VM_USER@$VM_IP" \
      "cd ~/workstation-setup && set -o pipefail && \
       SKIP_ANALYTICS=1 SKIP_POST_INSTALL=${SKIP_POST_INSTALL:-1} ./setup.sh$args 2>&1 | tee ~/setup.log"
    status=$?
    set -e
  else
    # Run it in Terminal.app on the VM's own screen, so you can watch it in the VM window
    # (and answer any prompts there), while this terminal streams the same log.
    info "Running ./setup.sh$args in Terminal on the VM's screen (watch the VM window)"
    vm_ssh "cat > ~/run-setup.command && chmod +x ~/run-setup.command && \
            rm -f ~/setup.exit ~/setup.log && open ~/run-setup.command" <<EOF
#!/bin/bash
# Move the window to the top-left and make it as big as the screen allows.
printf '\e[3;0;0t\e[8;200;400t'
cd ~/workstation-setup || exit 1
set -o pipefail
SKIP_ANALYTICS=1 SKIP_POST_INSTALL=${SKIP_POST_INSTALL:-1} ./setup.sh$args 2>&1 | tee ~/setup.log
status=\$?
echo "\$status" > ~/setup.exit
printf '\nsetup.sh finished with exit code %s. You can close this window.\n' "\$status"
EOF
    set +e
    vm_ssh 'while [ ! -f ~/setup.log ]; do sleep 1; done
            tail -n +1 -f ~/setup.log & t=$!
            while [ ! -f ~/setup.exit ]; do sleep 2; done
            sleep 1; kill $t'
    status="$(vm_ssh 'cat ~/setup.exit 2>/dev/null' | tr -dc 0-9)"
    status="${status:-1}"
    set -e
  fi
  scp -q "${SSH_OPTS[@]}" "$VM_USER@$VM_IP:setup.log" "$log" || true
  echo "setup.sh exit code: $status" >> "$log"
  return "$status"
}

# vm_check LOG CHECK...: run test/vm-checks.sh in the VM, showing and appending its output.
vm_check() {
  local log="$1"
  shift
  vm_ssh "bash ~/workstation-setup/test/vm-checks.sh $*" </dev/null 2>&1 | tee -a "$log"
}

# report STATUS LOG: print the result, and fail on Homebrew errors or failed checks.
report() {
  local status="$1" log="$2"
  info "Result"
  echo "setup.sh exit code: $status"
  echo "Log: $log"
  "$REPO_DIR/.github/scripts/check-brew-log.sh" "$log" || status=1
  cat <<EOF

The VM is still running, so you can look around:
  $0 ssh       # shell in the VM
  $0 rerun     # run setup.sh again in the same VM
  $0 clean     # throw the VM away
EOF
  return "$status"
}

new_log() { mkdir -p "$LOG_DIR"; echo "$LOG_DIR/setup-$(date +%Y%m%d-%H%M%S).log"; }

cmd_run() {
  local log status=0
  require_tart
  vm_exists "$BASE_VM" || die "No $BASE_VM VM yet. Run '$0 base' first."
  [ -f "$SSH_KEY" ] || die "Missing $SSH_KEY. Rebuild with '$0 clean-all' then '$0 base'."
  cmd_clean
  info "Cloning $BASE_VM -> $TEST_VM (copy-on-write, takes seconds)"
  tart clone "$BASE_VM" "$TEST_VM"
  # A bigger screen than the default 1024x768, so the Terminal window is readable.
  [ "${HEADLESS:-0}" = "1" ] || tart set "$TEST_VM" --display "${VM_DISPLAY:-1920x1200}"
  start_vm "$TEST_VM"
  push_repo
  log="$(new_log)"
  run_setup "$log" "$@" || status=$?
  vm_check "$log" shell
  # Remember the opt-ins, for rerun's check.
  vm_ssh "mkdir -p ~/.ws-test-snapshots && printf '%s\n' '$*' > ~/.ws-test-snapshots/args"
  report "$status" "$log"
}

cmd_rerun() {
  local log status=0 last_args
  require_tart
  vm_exists "$TEST_VM" || die "No $TEST_VM VM. Use '$0 run' first."
  start_vm "$TEST_VM"
  push_repo
  log="$(new_log)"
  last_args="$(vm_ssh 'cat ~/.ws-test-snapshots/args 2>/dev/null' || true)"
  vm_check "$log" snapshot before-run >/dev/null
  run_setup "$log" "$@" || status=$?
  vm_check "$log" snapshot this-run >/dev/null
  if [ "$last_args" = "$*" ]; then
    vm_check "$log" compare before-run this-run
  else
    echo "Different opt-ins from last time ('$last_args' before, '$*' now), so dotfile changes are expected; skipping the re-run check." | tee -a "$log"
  fi
  vm_check "$log" shell
  vm_ssh "printf '%s\n' '$*' > ~/.ws-test-snapshots/args"
  report "$status" "$log"
}

# One opt-in in a fresh clone of the defaults VM. Runs in a subshell so a VM that won't
# boot fails just this opt-in. (set -e doesn't apply inside `if ( ... )`, hence the returns.)
minutes_since() {   # "N min" since a `date +%s` time
  local m=$(( ($(date +%s) - $1 + 30) / 60 ))
  if (( m < 1 )); then echo "under 1 min"; else echo "$m min"; fi
}

run_all_one() {
  local name="$1" log="$2"
  : > "$log"
  if vm_exists "$OPT_IN_VM"; then vm_running "$OPT_IN_VM" && tart stop "$OPT_IN_VM"; tart delete "$OPT_IN_VM"; fi
  tart clone "$DEFAULTS_VM" "$OPT_IN_VM" >> "$log" 2>&1 || { echo "couldn't clone $DEFAULTS_VM" >> "$log"; return 1; }
  start_vm "$OPT_IN_VM" >> "$log" 2>&1
  push_repo >> "$log" 2>&1 || { echo "couldn't copy the repo into the VM" >> "$log"; return 1; }
  vm_ssh "bash ~/workstation-setup/test/vm-checks.sh opt-in $name" </dev/null >> "$log" 2>&1
  grep -q "^=== $name: second run" "$log" || { echo "the opt-in test didn't finish" >> "$log"; return 1; }
  "$REPO_DIR/.github/scripts/check-brew-log.sh" "$log" > "$log.check" 2>&1
}

cmd_run_all() {
  local dir names=() name status=0 failed=() passed=() started t
  require_tart
  vm_exists "$BASE_VM" || die "No $BASE_VM VM yet. Run '$0 base' first."
  export HEADLESS=1
  started=$(date +%s)
  dir="$LOG_DIR/run-all-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$dir"
  if [ $# -gt 0 ]; then
    names=("$@")
  else
    for name in "$REPO_DIR"/scripts/opt-in/*.sh; do names+=("$(basename "$name" .sh)"); done
  fi
  # How long earlier runs took, so you know what to expect (test/coverage.sh estimate).
  "$REPO_DIR/test/coverage.sh" estimate "$@" 2>/dev/null || true

  info "Phase 1: the defaults on a fresh Mac, run twice (logs in $dir)"
  cmd_clean
  tart clone "$BASE_VM" "$TEST_VM"
  start_vm "$TEST_VM"
  vm_ssh 'sw_vers -productVersion' > "$dir/macos-version" 2>/dev/null || true
  push_repo
  run_setup "$dir/defaults.log" || true
  vm_check "$dir/defaults.log" snapshot first >/dev/null
  vm_check "$dir/defaults.log" post-install
  vm_check "$dir/defaults.log" shell
  info "Running setup.sh a second time, to check re-running"
  run_setup "$dir/defaults-rerun.log" || true
  vm_check "$dir/defaults-rerun.log" snapshot second >/dev/null
  vm_check "$dir/defaults-rerun.log" compare first second
  vm_check "$dir/defaults-rerun.log" shell
  for name in defaults defaults-rerun; do
    if grep -q "^setup.sh exit code: 0$" "$dir/$name.log" &&
       "$REPO_DIR/.github/scripts/check-brew-log.sh" "$dir/$name.log" > "$dir/$name.log.check" 2>&1; then
      passed+=("$name")
    else
      "$REPO_DIR/.github/scripts/check-brew-log.sh" "$dir/$name.log" > "$dir/$name.log.check" 2>&1 || true
      failed+=("$name")
    fi
  done

  info "Saving the set-up VM as $DEFAULTS_VM"
  tart stop "$TEST_VM"
  if vm_exists "$DEFAULTS_VM"; then tart delete "$DEFAULTS_VM"; fi
  tart clone "$TEST_VM" "$DEFAULTS_VM"
  # Seconds each part took, for test/coverage.sh (timings only; nothing about this Mac).
  echo "defaults $(( $(date +%s) - started ))" > "$dir/durations"

  info "Phase 2: each opt-in in its own clone of $DEFAULTS_VM (${#names[@]} to go)"
  for name in "${names[@]}"; do
    [ -f "$REPO_DIR/scripts/opt-in/$name.sh" ] || { echo "  skip  $name (no such opt-in)"; continue; }
    printf '  ....  %s' "$name"
    t=$(date +%s)
    if ( run_all_one "$name" "$dir/$name.log" ); then
      printf '\r  ok    %s  (%s)\n' "$name" "$(minutes_since "$t")"; passed+=("$name")
    else
      printf '\r  FAIL  %s  (%s)  %s\n' "$name" "$(minutes_since "$t")" "$dir/$name.log"; failed+=("$name")
      grep -E '^::error' "$dir/$name.log.check" 2>/dev/null | sed 's/^::error[^:]*::/          /' | head -5
    fi
    echo "$name $(( $(date +%s) - t ))" >> "$dir/durations"
  done
  if vm_exists "$OPT_IN_VM"; then vm_running "$OPT_IN_VM" && tart stop "$OPT_IN_VM"; tart delete "$OPT_IN_VM"; fi

  echo "total $(( $(date +%s) - started ))" >> "$dir/durations"
  info "Summary ($(minutes_since "$started"))"
  echo "Passed (${#passed[@]}): ${passed[*]:-none}"
  echo "Failed (${#failed[@]}): ${failed[*]:-none}"
  echo "Logs: $dir"
  # Only full runs go into the public coverage history (test/coverage.sh), so runs compare.
  if [ $# -eq 0 ] || [ "${RECORD:-0}" = "1" ]; then
    echo
    "$REPO_DIR/test/coverage.sh" record "$dir" || true
    "$REPO_DIR/test/coverage.sh" report 5 || true
  fi
  (( ${#failed[@]} == 0 )) || status=1
  return "$status"
}

cmd_ssh() {
  require_tart
  vm_exists "$TEST_VM" || die "No $TEST_VM VM. Use '$0 run' first."
  start_vm "$TEST_VM"
  ssh -t "${SSH_OPTS[@]}" "$VM_USER@$VM_IP"
}

cmd_stop() {
  require_tart
  if vm_running "$TEST_VM"; then tart stop "$TEST_VM"; fi
}

cmd_clean() {
  require_tart
  if vm_exists "$TEST_VM"; then
    info "Deleting $TEST_VM"
    vm_running "$TEST_VM" && tart stop "$TEST_VM"
    tart delete "$TEST_VM"
  fi
  return 0
}

cmd_clean_all() {
  local vm
  cmd_clean
  for vm in "$DEFAULTS_VM" "$OPT_IN_VM"; do
    if vm_exists "$vm"; then vm_running "$vm" && tart stop "$vm"; tart delete "$vm"; fi
  done
  if vm_exists "$BASE_VM"; then
    vm_running "$BASE_VM" && tart stop "$BASE_VM"
    tart delete "$BASE_VM"
  fi
  info "Pruning Tart's image cache"
  tart prune --entries=caches --older-than=0 || true
  rm -f "$SSH_KEY.installed"
}

case "${1:-}" in
  base)      shift; cmd_base "$@" ;;
  run)       shift; cmd_run "$@" ;;
  rerun)     shift; cmd_rerun "$@" ;;
  run-all)   shift; cmd_run_all "$@" ;;
  ssh)       shift; cmd_ssh ;;
  stop)      shift; cmd_stop ;;
  clean)     shift; cmd_clean ;;
  clean-all) shift; cmd_clean_all ;;
  *) sed -n '3,32p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
