# Don't stop if raycast fails
set +e

# Raycast
brew install --cask raycast

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app raycast Raycast
