# Don't stop if colima fails
set +e

# Colima: lightweight container runtime (Docker/containerd) with no Docker Desktop.
# Install the docker client to talk to it (this is the docker-cli opt-in's payload).
brew install colima
brew install docker

POST_INSTALL_NEEDS_VM=1 post_install "Start Colima now and at every login (runs a Linux VM in the background)?" \
  "brew services start colima" \
  "colima status"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke colima 'colima version'
smoke docker 'docker --version'
