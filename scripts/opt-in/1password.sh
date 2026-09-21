# Don't stop if 1password fails
set +e

# 1password
brew install --cask 1password
brew install --cask 1password-cli

set -e
