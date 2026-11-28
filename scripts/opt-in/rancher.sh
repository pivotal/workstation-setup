# Don't stop if rancher fails
set +e

# Rancher Desktop (container and Kubernetes management, a Docker Desktop alternative)
brew install --cask rancher

# Rancher Desktop collects anonymous usage statistics by default. Before its first launch,
# a defaults profile can turn that off; after that, rdctl changes the live setting.
rd_profile=~/Library/Preferences/io.rancherdesktop.profile.defaults.plist
if [ ! -e "$rd_profile" ] && [ ! -e ~/Library/Application\ Support/rancher-desktop/settings.json ]; then
  plutil -create xml1 "$rd_profile" &&
    plutil -insert version -integer 18 "$rd_profile" &&
    plutil -insert application -dictionary "$rd_profile" &&
    plutil -insert application.telemetry -dictionary "$rd_profile" &&
    plutil -insert application.telemetry.enabled -bool false "$rd_profile" &&
    rd_telemetry_off=1
elif [ "$(plutil -extract application.telemetry.enabled raw "$rd_profile" 2>/dev/null)" = false ]; then
  rd_telemetry_off=1   # already off (a re-run)
else
  privacy_note "Rancher Desktop: run ~/.rd/bin/rdctl set --application.telemetry.enabled=false (or Preferences → Application → General)"
fi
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

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app rancher 'Rancher Desktop'
if [ -n "${rd_telemetry_off:-}" ]; then
  smoke rancher-telemetry-off "[ \"\$(plutil -extract application.telemetry.enabled raw $rd_profile)\" = false ]"
fi
