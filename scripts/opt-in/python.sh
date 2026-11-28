echo
echo "Installing Python tools"

# Don't stop if PyCharm fails
set +e
# guard against pre-installed pycharm
brew install --cask pycharm --force
privacy_note "PyCharm: Settings → Appearance & Behavior → System Settings → Data Sharing (a free license may require it)"
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=pycharm
#popd

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app pycharm PyCharm
