# Don't stop if podman fails
set +e

# Podman
brew install podman
brew install podman-compose

# Podman's Homebrew formula installs zsh completions on its own, but regenerate
# them explicitly so `podman` tab-completion works right after install.
if command -v podman >/dev/null 2>&1; then
  podman completion -f "$(brew --prefix)/share/zsh/site-functions/_podman" zsh
fi

set -e
