# Don't stop if deno fails
set +e

# Deno
brew install deno

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke deno 'deno --version'
