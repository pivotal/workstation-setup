# Don't stop if sourcetree fails
set +e

# Sourcetree (proprietary Atlassian Git GUI, requires an account). GitUp and gitx
# ship by default; lazygit is available via the modern-cli opt-in.
brew install --cask sourcetree
privacy_note "Sourcetree: Settings → General → turn off Send usage data"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app sourcetree Sourcetree
