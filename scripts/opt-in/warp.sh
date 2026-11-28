# Don't stop if warp fails
set +e

# Warp
brew install --cask warp
privacy_note "Warp: Settings → Privacy → turn off Help improve Warp and Send crash reports"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app warp Warp
