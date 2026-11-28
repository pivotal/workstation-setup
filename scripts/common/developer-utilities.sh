echo

# Don't exit if any of these fail
set +e
  brew install --cask bruno             # API interaction tool
  brew install --cask dash              # APi browser
  brew install --cask dbeaver-community # Database client
  brew install --cask devtoys           # Local utilities designed to make common development tasks easier
  privacy_note "DBeaver: Settings → General → Usage Statistics → turn off sending usage statistics"
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app bruno Bruno
smoke_app dash Dash
smoke_app dbeaver-community DBeaver
smoke_app devtoys DevToys
