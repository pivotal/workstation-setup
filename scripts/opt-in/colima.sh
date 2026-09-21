# Don't stop if colima fails
set +e

# Colima: lightweight container runtime (Docker/containerd) with no Docker Desktop.
# Install the docker client to talk to it (this is the docker-cli opt-in's payload).
brew install colima
brew install docker

echo "Start the runtime with: colima start"

set -e
