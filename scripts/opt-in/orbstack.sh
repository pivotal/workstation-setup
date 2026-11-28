# Don't stop if orbstack fails
set +e

# OrbStack: fast, lightweight Docker Desktop alternative (containers and Linux VMs)
brew install --cask orbstack
privacy_note "OrbStack: collects usage data per its privacy policy (orbstack.dev/privacy), with no documented switch"
post_install "Open OrbStack to finish its setup?" "open -a OrbStack" "pgrep -x OrbStack"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app orbstack OrbStack
