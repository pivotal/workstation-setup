# Don't stop if sdkman fails
set +e

# SDKMAN (https://sdkman.io) is not available via Homebrew, so use the official
# installer. Like the Oh My Zsh installer, it adds its own init line to your shell
# rc (e.g. ~/.zshrc); pass rcupdate=false to skip that.
curl -s "https://get.sdkman.io" | bash
echo "Open a new terminal, or run: source \"\$HOME/.sdkman/bin/sdkman-init.sh\", to start using 'sdk'"

set -e
