# Don't stop if opentofu fails
set +e

# OpenTofu: open-source (MPL) fork of Terraform. See also the terraform opt-in.
brew install opentofu

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke opentofu 'tofu --version'
