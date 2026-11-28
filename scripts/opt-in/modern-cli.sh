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
brew install shellcheck  # lint shell scripts
brew install lazygit     # git terminal UI
brew install starship    # cross-shell prompt
brew install btop        # resource monitor
brew install tealdeer    # fast tldr client (community man-page examples)
brew install trufflehog  # find leaked credentials and check whether they still work

# gh has sent usage telemetry by default since v2.91. Like Homebrew's analytics, this setup
# keeps it off; to turn it back on, delete the telemetry line from ~/.config/gh/config.yml.
gh config set telemetry disabled

# Shell integration: fzf's Ctrl-R/Ctrl-T/Alt-C key bindings and zoxide's `z`
append_once 'source <(fzf --zsh)' ~/.zshrc
append_once 'eval "$(zoxide init zsh)"' ~/.zshrc

# Starship replaces the Oh My Zsh theme, so ask instead of switching it on here
post_install "Switch your zsh prompt to Starship (replaces the Oh My Zsh theme)?" \
  "append_once 'eval \"\$(starship init zsh)\"' ~/.zshrc" \
  "zsh -ic '[[ \$PROMPT == *starship* ]]'"

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke gh 'gh --version'
smoke gh-telemetry-off '[ "$(gh config get telemetry)" = disabled ]'
smoke ripgrep 'rg --version'
smoke fd 'fd --version'
smoke bat 'bat --version'
smoke eza 'eza --version'
smoke fzf 'fzf --version'
smoke zoxide 'zoxide --version'
smoke git-delta 'delta --version'
smoke yq 'yq --version'
smoke shellcheck 'shellcheck --version'
smoke lazygit 'lazygit --version'
smoke starship 'starship --version'
smoke btop 'btop --version'
smoke tealdeer 'tldr --version'
smoke trufflehog 'trufflehog --version'
