# Don't stop if rust fails
set +e

# Rust via rustup (the recommended toolchain manager). The Homebrew rustup formula
# is keg-only and no longer ships `rustup-init`, so put it on PATH and install a
# toolchain directly.
brew install rustup
append_once "export PATH=\"$(brew --prefix rustup)/bin:\$PATH\"" ~/.zshenv
append_once 'export PATH="$HOME/.cargo/bin:$PATH"' ~/.zshenv

export PATH="$(brew --prefix rustup)/bin:$PATH"
rustup default stable

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke rustup 'rustup --version'
smoke cargo 'cargo --version'
