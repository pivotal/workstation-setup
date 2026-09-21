# Don't stop if nix fails
set +e

# Nix is not available via Homebrew (it needs a dedicated /nix volume and a daemon),
# so use the Determinate Systems installer, which has robust macOS support and a clean
# uninstall. This is more invasive than a brew cask: it creates an APFS volume and a
# background daemon, and it uses sudo.
# See https://github.com/DeterminateSystems/nix-installer
echo "Installing Nix via the Determinate Systems installer (creates a /nix volume; uses sudo)"
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --no-confirm

set -e
