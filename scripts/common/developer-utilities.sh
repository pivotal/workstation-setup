echo

# Don't exit if any of these fail
set +e
  brew install --cask bruno             # API interaction tool
  brew install --cask dash              # APi browser
  brew install --cask dbeaver-community # Database client
  brew install --cask devtoys           # Local utilities designed to make common development tasks easier
set -e
