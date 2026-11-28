# Don't stop if google-chrome fails
set +e

# Google Chrome
brew install --cask google-chrome
privacy_note "Chrome: Settings → Privacy and security → turn off Help improve Chrome's features and performance"

# Add Chrome to the dock (skip if it's already there, e.g. on a re-run)
command -v dockutil >/dev/null || brew install dockutil
dockutil --find "Google Chrome" >/dev/null || dockutil --add /Applications/Google\ Chrome.app

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app google-chrome 'Google Chrome'
