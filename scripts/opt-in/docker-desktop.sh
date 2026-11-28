# Don't stop if docker-desktop fails
set +e

# Docker Desktop (the app and container engine; bundles the docker CLI and Compose v2)
brew install --cask docker-desktop
privacy_note "Docker Desktop: Settings → General → turn off Send usage statistics"
echo "Launch Docker Desktop once to finish setting up the docker command-line tools"

# Docker Desktop ships its own zsh completion files inside the app bundle.
# Reference https://docs.docker.com/desktop/
etc=/Applications/Docker.app/Contents/Resources/etc
ln -sf "$etc/docker.zsh-completion" "$(brew --prefix)/share/zsh/site-functions/_docker"
ln -sf "$etc/docker-compose.zsh-completion" "$(brew --prefix)/share/zsh/site-functions/_docker-compose"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app docker-desktop Docker
