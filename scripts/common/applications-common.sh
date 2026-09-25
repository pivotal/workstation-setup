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
# Chromium is the open-source, telemetry-free base that Chrome is built on. Chrome and
# Firefox are opt-ins instead of defaults: ./setup.sh google-chrome firefox
# (See also ungoogled-chromium for an even more de-Googled build.)
brew install --cask chromium

# Communication
brew install --cask slack
brew install --cask zoom

set -e
