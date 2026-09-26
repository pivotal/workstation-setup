# Don't stop if any of these fail
set +e

echo
echo "Installing iOS developer tools"

# package managers (CocoaPods via Homebrew avoids the fragile system-Ruby `sudo gem`)
brew install cocoapods
brew install carthage

# deployment manager
brew install fastlane

# ide
# JetBrains AppCode was discontinued in Dec 2022 and its cask removed; use Xcode
# (install from the Mac App Store) for the IDE.

set -e
