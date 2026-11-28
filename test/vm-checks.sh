#!/usr/bin/env bash
#
# test/vm-checks.sh:  checks that test/tart.sh runs inside the test VM after setup.sh
#
# Every failure prints a line starting "<Kind> check failed:", which check-brew-log.sh
# turns into a failed run, the same way as Homebrew errors and smoke checks.
#
# Commands:
#   snapshot NAME   save copies of the shell and git dotfiles as NAME
#   compare A B     fail if anything changed between snapshots A and B (run twice = no change)
#   shell           fail if a new terminal's zsh (login + interactive) prints anything
#   post-install    answer yes to every step in ~/workstation-post-install.sh and run it
#   opt-in NAME     install one opt-in twice (the way setup.sh sources it), with its smoke
#                   checks, then the re-run, post-install and shell checks
#

set -uo pipefail

SNAP_DIR="$HOME/.ws-test-snapshots"
DOTFILES=(.zshenv .zprofile .zshrc .zlogin .bash_profile .bashrc .gitconfig)

cmd_snapshot() {
  local dir="$SNAP_DIR/$1" f
  rm -rf "$dir" && mkdir -p "$dir"
  for f in "${DOTFILES[@]}"; do
    [ -f "$HOME/$f" ] && cp "$HOME/$f" "$dir/$f"
  done
  return 0
}

cmd_compare() {
  local a="$SNAP_DIR/$1" b="$SNAP_DIR/$2" f changed=0
  echo
  echo "Checking that running again didn't change the dotfiles..."
  for f in "${DOTFILES[@]}"; do
    [ -f "$a/$f" ] || [ -f "$b/$f" ] || continue
    if ! diff -q "$a/$f" "$b/$f" >/dev/null 2>&1; then
      echo "Re-run check failed: ~/$f changed on the second run:"
      diff "$a/$f" "$b/$f" 2>&1 | sed 's/^/    /'
      changed=1
    fi
  done
  (( changed )) || echo "  ok  no changes to ${DOTFILES[*]}"
}

cmd_shell() {
  local errors
  echo
  echo "Checking that a new terminal's zsh starts without errors..."
  # Start zsh the way Terminal.app, iTerm2 and Ghostty do (login + interactive) inside a real
  # terminal (script), and fail on anything it prints. `script` echoes the end of its empty
  # input as ^D and backspaces, and prompts can emit escape codes; strip those. Oh My Zsh's
  # update prompt isn't an error, so turn it off.
  errors=$(TERM=xterm-256color DISABLE_AUTO_UPDATE=true script -q /dev/null zsh -lic exit </dev/null 2>&1 |
    LC_ALL=C tr -d '\004\010\r' | sed 's/\^D//g' | sed $'s/\x1b\\[[0-9;?]*[a-zA-Z]//g' | grep -v '^[[:space:]]*$')
  if [ -n "$errors" ]; then
    echo "Shell check failed: zsh printed this while starting (look in ~/.zshrc and ~/.zshenv):"
    printf '%s\n' "$errors" | sed 's/^/    /'
  else
    echo "  ok  zsh starts cleanly"
  fi
}

cmd_post_install() {
  local file="$HOME/workstation-post-install.sh"
  echo
  if [ ! -f "$file" ]; then
    echo "No optional steps were queued."
    return 0
  fi
  echo "Answering yes to every optional step in $file..."
  # Brew must be on the PATH, as it is at the end of setup.sh.
  eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null)"
  # Steps that start a Linux VM can't work here (macOS VMs can't run VMs), so skip them.
  yes | WS_SKIP_VM_STEPS=1 bash "$file"
  echo
}

# Source one opt-in the way setup.sh does: one shell, set -e, with the helpers loaded.
run_opt_in() {
  bash -c 'set -e; MY_DIR=.
    source scripts/helpers/shell-config.sh; source scripts/helpers/post-install.sh; post_install_init
    source scripts/helpers/smoke.sh
    source "scripts/opt-in/$1.sh"; '"$2"'; bash -n "$POST_INSTALL_FILE"' _ "$1"
}

cmd_opt_in() {
  local name="$1"
  cd ~/workstation-setup || exit 1
  eval "$(/opt/homebrew/bin/brew shellenv)"
  export HOMEBREW_NO_AUTO_UPDATE=1 SKIP_ANALYTICS=1 TERM="${TERM:-xterm-256color}"

  echo "=== $name: first run"
  run_opt_in "$name" smoke_run || echo "Install check failed: $name (the opt-in exited with an error)"
  cmd_snapshot first
  echo
  echo "=== $name: second run"
  run_opt_in "$name" true || echo "Install check failed: $name (the second run exited with an error)"
  cmd_snapshot second
  cmd_compare first second
  cmd_post_install
  cmd_shell
}

case "${1:-}" in
  snapshot)     cmd_snapshot "$2" ;;
  compare)      cmd_compare "$2" "$3" ;;
  shell)        cmd_shell ;;
  post-install) cmd_post_install ;;
  opt-in)       cmd_opt_in "$2" ;;
  *) sed -n '3,15p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
