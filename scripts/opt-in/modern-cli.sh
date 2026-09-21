# All these tools are independent, so if one fails to install, don't stop.
set +e

echo
echo "Installing modern command-line utilities"

brew install gh          # GitHub CLI
brew install ripgrep     # fast recursive search (rg)
brew install fd          # fast, friendly find
brew install bat         # cat with syntax highlighting
brew install eza         # modern ls
brew install fzf         # fuzzy finder
brew install zoxide      # smarter cd (a modern autojump)
brew install git-delta   # better git diffs
brew install yq          # YAML/JSON/XML processor (a jq companion)
brew install lazygit     # git terminal UI
brew install starship    # cross-shell prompt
brew install btop        # resource monitor
brew install tealdeer    # fast tldr client (community man-page examples)

set -e
