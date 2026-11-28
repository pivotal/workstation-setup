# Don't stop if docker fails
set +e

# Docker CLI only. This is the client, not the engine: pair it with a container
# runtime such as docker-desktop, rancher, colima, or podman.
brew install docker

# Compose. The legacy hyphenated `docker-compose` (v1) is end-of-life; this formula
# installs modern Compose v2, which is invoked as `docker compose`. It lands in a
# Homebrew plugin dir the CLI doesn't search by default, so link it where Docker
# looks. (Docker Desktop bundles Compose, so its opt-in doesn't need this.)
brew install docker-compose
mkdir -p ~/.docker/cli-plugins
ln -sf "$(brew --prefix)/lib/docker/cli-plugins/docker-compose" ~/.docker/cli-plugins/docker-compose

# The docker and docker-compose formulae install their own zsh completions.

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke docker 'docker --version'
smoke docker-compose 'docker compose version'
