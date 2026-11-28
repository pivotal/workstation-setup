echo
echo "Installing Terraform tooling"

# Don't stop if Terraform fails
set +e
brew tap hashicorp/tap
brew install hashicorp/tap/terraform

# shell completion

terraform -install-autocomplete
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke terraform 'terraform version'
