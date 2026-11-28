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

# Podman runs containers in a Linux VM, which `brew info podman` leaves to you.
POST_INSTALL_NEEDS_VM=1 post_install "Create and start a Podman VM (downloads a Linux image)?" \
  "podman machine inspect >/dev/null 2>&1 || podman machine init && podman machine start" \
  "podman info"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke podman 'podman --version'
smoke podman-compose 'podman-compose --version'
