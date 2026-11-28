# Don't stop if nix fails
set +e

# Nix is not available via Homebrew (it needs a dedicated /nix volume and a daemon),
# so use the Determinate Systems installer, which has robust macOS support and a clean
# uninstall. This is more invasive than a brew cask: it creates an APFS volume and a
# background daemon, and it uses sudo.
# See https://github.com/DeterminateSystems/nix-installer
echo "Installing Nix via the Determinate Systems installer (creates a /nix volume; uses sudo)"
# Determinate Nix sends telemetry and crash reports by default; turn both off for the
# installer and for nix commands run from the shell.
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix |
  DETSYS_IDS_TELEMETRY=disabled NIX_SENTRY_ENDPOINT= sh -s -- install --no-confirm
append_once 'export DETSYS_IDS_TELEMETRY=disabled' ~/.zshenv
append_once 'export NIX_SENTRY_ENDPOINT=' ~/.zshenv

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke nix '/nix/var/nix/profiles/default/bin/nix --version'
smoke nix-telemetry-off '[ "$DETSYS_IDS_TELEMETRY" = disabled ] && [ -z "${NIX_SENTRY_ENDPOINT-x}" ]'
