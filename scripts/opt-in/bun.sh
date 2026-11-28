# Don't stop if bun fails
set +e

# Bun (JavaScript runtime, bundler, and package manager)
brew install bun

# Bun sends anonymous analytics by default; turn that off in the global bunfig. Top-level
# keys must come before any [table] in TOML, so put it first.
if ! grep -qs '^telemetry *=' ~/.bunfig.toml; then
  { echo 'telemetry = false'; cat ~/.bunfig.toml 2>/dev/null || true; } > ~/.bunfig.toml.new &&
    mv ~/.bunfig.toml.new ~/.bunfig.toml
fi

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke bun 'bun --version'
smoke bun-telemetry-off "grep -qx 'telemetry = false' ~/.bunfig.toml"
