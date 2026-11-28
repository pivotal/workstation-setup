#!/usr/bin/env bash
#
# install-opt-ins.sh:  install every opt-in on a CI runner and report each failure by name
#
# Each opt-in is sourced in its own shell, the way setup.sh sources it, so one failure
# doesn't hide the others. Two opinionated skips keep the run lean; each one can be
# turned back on from the workflow_dispatch form:
#   - container runtime opt-ins (they overlap; several install their own `docker`)
#   - JetBrains IDE casks (multi-GB each); the rest of their language opt-in still runs
#
# Environment variables:
#   - INPUTS: the workflow_dispatch inputs as JSON, e.g. {"colima":true,"pycharm":true}
#

set -o pipefail

container_opt_ins=(colima docker-cli docker-desktop orbstack podman rancher)
jetbrains_casks=(clion goland intellij-idea pycharm rubymine webstorm)
# Removed after their own test because they conflict with a later opt-in:
# git-duet and git-mob both ship git-solo, so git-mob would skip itself.
uninstall_after=(git-duet)

enabled() {
  [ "$(jq -r --arg k "$1" '.[$k] // false' <<< "${INPUTS:-null}")" = true ]
}

SKIP_CASKS=""
for cask in "${jetbrains_casks[@]}"; do
  enabled "$cask" || SKIP_CASKS+=" $cask"
done
export SKIP_CASKS
# Skipped casks are deliberately not installed, so don't smoke-check them either.
export SMOKE_SKIP="$SKIP_CASKS"

# Shadows brew inside each opt-in's shell: skips the casks above, passes everything else through.
brew() {
  if [ "$1" = install ] && [[ " $* " == *" --cask "* ]]; then
    for cask in $SKIP_CASKS; do
      if [[ " $* " == *" $cask "* ]]; then
        echo "Skipping $cask on CI (enable it from the workflow_dispatch form)"
        return 0
      fi
    done
  fi
  command brew "$@"
}

mkdir -p logs
failed=()
for script in scripts/opt-in/*.sh; do
  name=$(basename "$script" .sh)
  if [[ " ${container_opt_ins[*]} " == *" $name "* ]] && ! enabled "$name"; then
    echo "Skipping $name on CI (enable it from the workflow_dispatch form)"
    continue
  fi

  echo "::group::$name"
  # The helpers setup.sh provides, then the opt-in, its smoke checks, and a syntax
  # check of any post_install steps it queued. check-brew-log.sh fails failed smoke checks.
  if ! bash -c "$(declare -f brew); set -e; MY_DIR=.
      source scripts/helpers/shell-config.sh; source scripts/helpers/post-install.sh; post_install_init
      source scripts/helpers/smoke.sh
      source \"\$1\"; smoke_run; bash -n \"\$POST_INSTALL_FILE\"" _ "$script" 2>&1 | tee "logs/$name.log"; then
    echo "::error title=$name::exited non-zero"
    failed+=("$name")
  elif ! .github/scripts/check-brew-log.sh "logs/$name.log" "$name"; then
    failed+=("$name")
  fi
  if [[ " ${uninstall_after[*]} " == *" $name "* ]]; then
    command brew uninstall --formula "$name" || true
  fi
  echo "::endgroup::"
done

df -h /
if (( ${#failed[@]} )); then
  echo "Failed opt-ins: ${failed[*]}"
  exit 1
fi
