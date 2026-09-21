# Don't stop if bitwarden fails
set +e

# Bitwarden (open-source password manager) app and CLI
brew install --cask bitwarden
brew install bitwarden-cli

set -e
