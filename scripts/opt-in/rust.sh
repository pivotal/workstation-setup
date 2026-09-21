# Don't stop if rust fails
set +e

# Rust via rustup (the recommended toolchain manager). The Homebrew rustup formula
# is keg-only and no longer ships `rustup-init`, so put it on PATH and install a
# toolchain directly.
brew install rustup
echo "export PATH=\"$(brew --prefix rustup)/bin:\$PATH\"" >> ~/.zshenv
echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.zshenv

export PATH="$(brew --prefix rustup)/bin:$PATH"
rustup default stable

set -e
