echo
echo "Installing Ruby tools and latest Ruby"
brew install rbenv
cp files/.irbrc ~/.irbrc
brew install readline
# Persist rbenv init so future shells get the shims (the eval below only affects this run)
echo 'eval "$(rbenv init - zsh)"' >> ~/.zshenv
eval "$(rbenv init -)"
rbenv install $(rbenv install -l | grep -v - | tail -1) --skip-existing
rbenv global $(rbenv install -l | grep -v - | tail -1)
gem install bundler
rbenv rehash

# guard against pre-installed rubymine
brew install --cask rubymine --force

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=rubymine
#popd
