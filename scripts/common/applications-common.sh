# All these applications are independent, so if one
# fails to install, don't stop.
set +e

echo
echo "Installing applications"

# Utilities

brew install --cask flycut
brew install --cask rectangle

# Terminals
# Ghostty is the FOSS default; iTerm2 (proprietary) is available as an opt-in.
brew install --cask ghostty

# Browsers
# ungoogled-chromium is Chromium (the open-source base Chrome is built on) with the
# Google services and telemetry removed. Homebrew disabled the plain `chromium` cask on
# 2026-09-01 (it fails the Gatekeeper check). Chrome and Firefox are opt-ins instead of
# defaults: ./setup.sh google-chrome firefox
brew install --cask ungoogled-chromium

# Communication
brew install --cask slack
brew install --cask zoom

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app flycut Flycut
smoke_app rectangle Rectangle
smoke_app ghostty Ghostty
smoke_app ungoogled-chromium Chromium
smoke_app slack Slack
smoke_app zoom zoom.us
