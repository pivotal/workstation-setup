# Don't stop if iterm2 fails
set +e

# iTerm2 (proprietary; Ghostty is the FOSS default terminal in applications-common)
brew install --cask iterm2

# Apply the bundled iTerm2 preferences. Lives here (not in common config) so it only
# lands for people who actually opt into iTerm2.
cp files/com.googlecode.iterm2.plist ~/Library/Preferences

# Add iTerm to the dock (skip if it's already there, e.g. on a re-run)
command -v dockutil >/dev/null || brew install dockutil
dockutil --find "iTerm" >/dev/null || dockutil --add /Applications/iTerm.app

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app iterm2 iTerm
