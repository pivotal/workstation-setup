echo

# Don't exit if oh-my-zsh fails
set +e

echo "Installing Oh My Zsh (and don't exit if it's already installed)"
ZSH= sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

echo "Ignoring insecure completion-dependent directories (needed when several admin users share Oh My Zsh)."
append_once '# Ignore insecure completion-dependent directories (needed when several admin users share Oh My Zsh)' ~/.zshenv
append_once 'ZSH_DISABLE_COMPFIX=true' ~/.zshenv

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke oh-my-zsh 'test -d ~/.oh-my-zsh'
