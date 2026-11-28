# Don't stop if zed fails
set +e

# Zed
brew install --cask zed

# Zed sends crash reports and usage metrics by default. Turn them off in a new settings
# file; an existing one is left alone, since it's yours (and JSON with comments).
if [ ! -e ~/.config/zed/settings.json ]; then
  mkdir -p ~/.config/zed
  printf '{\n  "telemetry": {\n    "diagnostics": false,\n    "metrics": false\n  }\n}\n' > ~/.config/zed/settings.json
  zed_telemetry_off=1
elif ! grep -q '"metrics": *false' ~/.config/zed/settings.json; then
  privacy_note 'Zed: set "diagnostics" and "metrics" to false under "telemetry" in ~/.config/zed/settings.json'
fi

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app zed Zed
if [ -n "${zed_telemetry_off:-}" ]; then
  smoke zed-telemetry-off "grep -q '\"metrics\": false' ~/.config/zed/settings.json"
fi
