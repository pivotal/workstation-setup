echo
echo "Installing Golang Development tools"

mkdir -p ~/go/src
brew install go
# dep is gone from Homebrew. Go modules replaced it and come with Go,
# so there's nothing extra to install.
brew install --cask goland

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=goland
#popd
