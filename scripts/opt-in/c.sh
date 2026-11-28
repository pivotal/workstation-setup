echo
echo "Installing common C development tools and libraries"
# Don't stop if a C tool fails
set +e
brew install ccache
brew install ctags
brew install cmake
brew install cscope
brew install --cask clion
privacy_note "CLion: Settings → Appearance & Behavior → System Settings → Data Sharing (a free license may require it)"
brew install ninja
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=clion
#popd

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke ccache 'ccache --version'
smoke ctags 'ctags --version'
smoke cmake 'cmake --version'
smoke cscope 'cscope -V'
smoke ninja 'ninja --version'
smoke_app clion CLion
