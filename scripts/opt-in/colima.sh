# Don't stop if colima fails
set +e

# Colima: lightweight container runtime (Docker/containerd) with no Docker Desktop.
# Install the docker client to talk to it (this is the docker-cli opt-in's payload).
brew install colima
brew install docker

post_install "Start Colima now and at every login (runs a Linux VM in the background)?" \
  "brew services start colima"

set -e
