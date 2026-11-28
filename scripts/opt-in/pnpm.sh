# Don't stop if pnpm fails
set +e

# pnpm (fast, disk-efficient Node package manager).
# (Node 25 stopped bundling Corepack, so this is the way to get pnpm.)
brew install pnpm

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke pnpm 'pnpm --version'
