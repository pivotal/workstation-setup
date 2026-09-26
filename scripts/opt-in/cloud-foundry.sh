echo
echo "Installing Cloud Foundry Command-line Interface"

# cf-cli, bosh-cli, and bbl all resolve via the cloudfoundry/tap tapped below.
set +e
brew tap cloudfoundry/tap
brew install cf-cli
brew install bosh-cli
brew install bbl
set -e
