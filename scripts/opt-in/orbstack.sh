# Don't stop if orbstack fails
set +e

# OrbStack: fast, lightweight Docker Desktop alternative (containers and Linux VMs)
brew install --cask orbstack
post_install "Open OrbStack to finish its setup?" "open -a OrbStack"

set -e
