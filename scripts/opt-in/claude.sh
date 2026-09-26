# Don't stop if claude fails
set +e

# claude
brew install --cask claude
brew install --cask claude-code
set -e
