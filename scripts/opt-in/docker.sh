# Don't stop if docker fails
set +e

# Docker
brew install --cask docker-desktop
echo "To get docker command-line tools, run the docker application"

# Docker Zsh Completion
# Reference https://docs.docker.com/docker-for-mac/
etc=/Applications/Docker.app/Contents/Resources/etc
site_functions="$(brew --prefix)/share/zsh/site-functions"
mkdir -p "$site_functions"
[ -f "$etc/docker.zsh-completion" ] && ln -sf "$etc/docker.zsh-completion" "$site_functions/_docker"
[ -f "$etc/docker-compose.zsh-completion" ] && ln -sf "$etc/docker-compose.zsh-completion" "$site_functions/_docker-compose"

set -e
