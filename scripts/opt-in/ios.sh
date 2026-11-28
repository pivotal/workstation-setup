echo
echo "Installing iOS developer tools"

# package managers
sudo gem install cocoapods
brew install carthage

# deployment manager
brew install fastlane

# AppCode was discontinued by JetBrains and removed from Homebrew, so use
# Xcode. Homebrew can't install Xcode itself, but xcodes can:
#   xcodes install --latest   (needs an Apple ID)
brew install xcodes
