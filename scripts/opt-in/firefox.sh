# Don't stop if firefox fails
set +e

# Firefox
brew install --cask firefox

# Firefox sends telemetry by default. Turn it (and Studies) off with Mozilla's enterprise
# policies, which survive Firefox updates. Undo: sudo defaults delete /Library/Preferences/org.mozilla.firefox
sudo defaults write /Library/Preferences/org.mozilla.firefox EnterprisePolicies -bool true
sudo defaults write /Library/Preferences/org.mozilla.firefox DisableTelemetry -bool true
sudo defaults write /Library/Preferences/org.mozilla.firefox DisableFirefoxStudies -bool true

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app firefox Firefox
smoke firefox-telemetry-off '[ "$(defaults read /Library/Preferences/org.mozilla.firefox DisableTelemetry)" = 1 ]'
