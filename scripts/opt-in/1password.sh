# Don't stop if 1password fails
set +e

# 1password
brew install --cask 1password
brew install --cask 1password-cli

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app 1password 1Password
smoke 1password-cli 'op --version'
