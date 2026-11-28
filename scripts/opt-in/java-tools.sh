echo
echo "Installing Java Development tools"
# Don't stop if a Java tool fails
set +e
brew install --cask intellij-idea --force # guard against pre-installed intellij
privacy_note "IntelliJ IDEA: Settings → Appearance & Behavior → System Settings → Data Sharing (a free license may require it)"
# maven-deluxe (Maven with colored output) lives in a third-party tap. Newer Homebrew refuses
# tap formulas until they're trusted; asking for this opt-in is the go-ahead to trust this one.
brew tap jcgay/jcgay
if brew trust --help >/dev/null 2>&1; then
  brew trust --formula jcgay/jcgay/maven-deluxe
fi
brew install jcgay/jcgay/maven-deluxe
brew install gradle
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=intellij
#popd

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app intellij-idea 'IntelliJ IDEA'
smoke maven-deluxe 'mvn -v'
smoke gradle 'gradle --version'
