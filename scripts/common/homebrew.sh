echo

# Look in Homebrew's install locations too, not just the PATH: a shell that didn't load
# ~/.zprofile (ssh, some IDE terminals) has no brew on its PATH even when it's installed.
find_brew() { command -v brew || ls /opt/homebrew/bin/brew /usr/local/bin/brew 2>/dev/null | head -1; }

BREW_BIN="$(find_brew)"
if [ -n "$BREW_BIN" ]; then
  echo "Homebrew is already installed!"
else
  echo "Installing Homebrew..."
  yes '' | /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  BREW_BIN="$(find_brew)"
fi

# Put brew on this run's PATH, and on new terminals' (Apple Silicon's /opt/homebrew isn't
# on the default PATH; Intel's /usr/local/bin is).
eval "$("$BREW_BIN" shellenv)"
if [ "$BREW_BIN" = /opt/homebrew/bin/brew ]; then
  append_once 'eval "$(/opt/homebrew/bin/brew shellenv)"' ~/.zprofile
fi

echo
echo "Ensuring you have the latest Homebrew..."
brew update

echo
echo "Ensuring your Homebrew directory is writable..."
sudo chown -Rf $(whoami) $(brew --prefix)/*

echo "Cleaning up your Homebrew installation..."
brew cleanup

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke brew 'brew --version'
