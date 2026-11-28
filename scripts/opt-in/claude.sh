# Don't stop if claude fails
set +e

# claude
brew install --cask claude
brew install --cask claude-code

# Claude Code sends usage metrics and error reports by default; turn both off for the
# terminal (the Claude app's own settings are separate).
append_once 'export DISABLE_TELEMETRY=1' ~/.zshenv
append_once 'export DISABLE_ERROR_REPORTING=1' ~/.zshenv
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app claude Claude
smoke claude-code 'claude --version'
smoke claude-code-telemetry-off '[ "$DISABLE_TELEMETRY" = 1 ] && [ "$DISABLE_ERROR_REPORTING" = 1 ]'
