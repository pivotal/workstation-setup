# Don't stop if any of these fail
set +e

echo
echo "Installing iOS developer tools"

# package managers (CocoaPods via Homebrew avoids the fragile system-Ruby `sudo gem`)
brew install cocoapods
brew install carthage

# deployment manager
brew install fastlane

# CocoaPods and fastlane both send usage stats by default; turn them off.
append_once 'export COCOAPODS_DISABLE_STATS=true' ~/.zshenv
append_once 'export FASTLANE_OPT_OUT_USAGE=1' ~/.zshenv

# ide
# JetBrains AppCode was discontinued in Dec 2022 and its cask removed; use Xcode
# (install from the Mac App Store) for the IDE.

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke cocoapods 'pod --version'
smoke carthage 'carthage version'
smoke fastlane 'fastlane --version'
smoke ios-telemetry-off '[ "$COCOAPODS_DISABLE_STATS" = true ] && [ "$FASTLANE_OPT_OUT_USAGE" = 1 ]'
