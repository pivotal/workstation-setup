# Don't stop if codex fails
set +e

# OpenAI Codex (terminal coding agent)
brew install --cask codex

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke codex 'codex --version'
