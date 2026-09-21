# Don't stop if mise fails
set +e

# mise: polyglot runtime/version manager (asdf successor). Can manage node, python,
# ruby, java, and more, so it's an alternative to rbenv/sdkman/etc.
brew install mise
echo 'eval "$(mise activate zsh)"' >> ~/.zshenv

set -e
