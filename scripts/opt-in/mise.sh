# Don't stop if mise fails
set +e

# mise: polyglot runtime/version manager (asdf successor). Can manage node, python,
# ruby, java, and more, so it's an alternative to rbenv/sdkman/etc.
# For Java: `mise use -g java@temurin-25` (global) or `mise use java@temurin-21` (per
# project, pinned in mise.toml). For a single Temurin LTS, the `java` opt-in is simpler.
brew install mise
append_once 'eval "$(mise activate zsh)"' ~/.zshenv
# mise reports each install to its version server by default; turn that off.
append_once 'export MISE_USE_VERSIONS_HOST_TRACK=false' ~/.zshenv

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke mise 'mise --version'
smoke mise-telemetry-off '[ "$(mise settings get use_versions_host_track)" = false ]'
