echo
echo "Installing Git and associated tools"
brew install git

echo
echo "Setting global Git configurations"
git config --global core.editor "$(brew --prefix)/bin/vim"
git config --global transfer.fsckobjects true

mkdir -p ~/.git_templates
git config --global init.templateDir ~/.git_templates
echo "ref: refs/heads/main" > ~/.git_templates/HEAD

# Pair-programming commit attribution is an opt-in: ./setup.sh git-mob (or the older git-duet)

echo "Installing git UI tools"
set +e # Optional; don't exit if they fail
brew install --cask gitx
brew install --cask gitup-app
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke git 'git --version'
smoke_app gitx GitX
smoke_app gitup-app GitUp
