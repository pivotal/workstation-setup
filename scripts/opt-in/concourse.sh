echo
echo "Installing Concourse for CI/CD tooling"

# Don't stop if fly fails
set +e
brew install --cask fly
set -e
