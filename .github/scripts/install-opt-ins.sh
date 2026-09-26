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

enabled() {
  [ "$(jq -r --arg k "$1" '.[$k] // false' <<< "${INPUTS:-null}")" = true ]
}

SKIP_CASKS=""
for cask in "${jetbrains_casks[@]}"; do
  enabled "$cask" || SKIP_CASKS+=" $cask"
done
export SKIP_CASKS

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
  # The helpers setup.sh provides, then the opt-in, then a syntax check of any
  # post_install steps it queued.
  if ! bash -c "$(declare -f brew); set -e; MY_DIR=.
      source scripts/helpers/shell-config.sh; source scripts/helpers/post-install.sh; post_install_init
      source \"\$1\"; bash -n \"\$POST_INSTALL_FILE\"" _ "$script" 2>&1 | tee "logs/$name.log"; then
    echo "::error title=$name::exited non-zero"
    failed+=("$name")
  elif ! .github/scripts/check-brew-log.sh "logs/$name.log" "$name"; then
    failed+=("$name")
  fi
  echo "::endgroup::"
done

df -h /
if (( ${#failed[@]} )); then
  echo "Failed opt-ins: ${failed[*]}"
  exit 1
fi
