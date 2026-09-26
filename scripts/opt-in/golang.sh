echo
echo "Installing Golang Development tools"

# Don't stop if a Go tool fails
set +e
mkdir -p ~/go/src
brew install go
brew install --cask goland
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=goland
#popd
