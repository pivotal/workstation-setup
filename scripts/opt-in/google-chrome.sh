# Don't stop if google-chrome fails
set +e

# Google Chrome
brew install --cask google-chrome

# Add Chrome to the dock (skip if it's already there, e.g. on a re-run)
command -v dockutil >/dev/null || brew install dockutil
dockutil --find "Google Chrome" >/dev/null || dockutil --add /Applications/Google\ Chrome.app

set -e
