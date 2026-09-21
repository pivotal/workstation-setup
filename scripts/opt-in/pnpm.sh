# Don't stop if pnpm fails
set +e

# pnpm (fast, disk-efficient Node package manager).
# Alternatively, `corepack enable` (run by the node opt-in) also provides pnpm.
brew install pnpm

set -e
