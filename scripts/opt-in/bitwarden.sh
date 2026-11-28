# Don't stop if bitwarden fails
set +e

# Bitwarden (open-source password manager) app and CLI
brew install --cask bitwarden
brew install bitwarden-cli

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app bitwarden Bitwarden
smoke bitwarden-cli 'bw --version'
