# Don't stop if sourcetree fails
set +e

# Sourcetree (proprietary Atlassian Git GUI, requires an account). GitUp and gitx
# ship by default; lazygit is available via the modern-cli opt-in.
brew install --cask sourcetree

set -e
