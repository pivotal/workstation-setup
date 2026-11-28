echo

# Don't exit if any of these fail
set +e
  brew install --cask dash # api browser
  brew install --cask postman # api interaction tool
  # Quick Look previews for JSON and other code files.
  # quicklook-json is disabled in Homebrew and its old plugin type
  # doesn't work on recent macOS anymore, so we use this instead.
  brew install --cask syntax-highlight
set -e
