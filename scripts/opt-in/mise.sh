# Don't stop if mise fails
set +e

# mise: polyglot runtime/version manager (asdf successor). Can manage node, python,
# ruby, java, and more, so it's an alternative to rbenv/sdkman/etc.
# For Java: `mise use -g java@temurin-25` (global) or `mise use java@temurin-21` (per
# project, pinned in mise.toml). For a single Temurin LTS, the `java` opt-in is simpler.
brew install mise
echo 'eval "$(mise activate zsh)"' >> ~/.zshenv

set -e
