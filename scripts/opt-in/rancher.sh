# Don't stop if rancher fails
set +e

# Rancher Desktop (container and Kubernetes management, a Docker Desktop alternative)
brew install --cask rancher
echo "Launch Rancher Desktop once to install its CLI tools (docker, nerdctl, kubectl, helm) into ~/.rd/bin"

# Rancher Desktop ships no completion files, so generate them from its CLI tools if
# they are already present (i.e. the app has been launched at least once). Re-run
# this script after the first launch to pick them up.
rd_bin="$HOME/.rd/bin"
site_functions="$(brew --prefix)/share/zsh/site-functions"
if [ -x "$rd_bin/rdctl" ]; then
  "$rd_bin/rdctl" completion zsh > "$site_functions/_rdctl"
fi
if [ -x "$rd_bin/nerdctl" ]; then
  "$rd_bin/nerdctl" completion zsh > "$site_functions/_nerdctl"
fi

set -e
