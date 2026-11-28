echo
echo "Installing Cloud Foundry Command-line Interface"

# cf and bbl live in the cloudfoundry/tap tap (bosh-cli is in Homebrew itself). Newer
# Homebrew refuses tap formulas until they're trusted; asking for this opt-in is the
# go-ahead to trust these. The tap's plain cf-cli formula is cf v6 (Intel-only, end of
# life), so install cf v8; cf-cli@8 refers to cf-cli, so both must be trusted.
set +e
brew tap cloudfoundry/tap
if brew trust --help >/dev/null 2>&1; then
  brew trust --formula cloudfoundry/tap/cf-cli cloudfoundry/tap/cf-cli@8 cloudfoundry/tap/bbl
fi
brew install cloudfoundry/tap/cf-cli@8
brew install bosh-cli
brew install cloudfoundry/tap/bbl
set -e

# Homebrew's bosh-cli installs the command as `bosh-cli`; the BOSH docs use `bosh`.
append_once 'alias bosh=bosh-cli' ~/.zshrc

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke cf-cli@8 'cf --version'
smoke bosh-cli 'bosh-cli --version'
smoke bbl 'bbl version'
