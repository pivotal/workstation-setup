echo
echo "Installing Ruby tools and latest Ruby"
# Don't stop if a Ruby tool fails
set +e
brew install rbenv
cp files/.irbrc ~/.irbrc
brew install readline
# Persist rbenv init so future shells get the shims (the eval below only affects this run)
append_once 'eval "$(rbenv init - zsh)"' ~/.zshenv
eval "$(rbenv init -)"
rbenv install $(rbenv install -l | grep -v - | tail -1) --skip-existing
rbenv global $(rbenv install -l | grep -v - | tail -1)
gem install bundler
rbenv rehash

# guard against pre-installed rubymine
brew install --cask rubymine --force
privacy_note "RubyMine: Settings → Appearance & Behavior → System Settings → Data Sharing (a free license may require it)"
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=rubymine
#popd

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke rbenv 'rbenv --version'
smoke readline 'brew list --formula readline'
smoke bundler 'bundle --version'
smoke_app rubymine RubyMine
