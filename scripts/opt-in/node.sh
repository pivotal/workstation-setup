echo
echo "Installing most recent version of NodeJS"

# Don't stop if a Node tool fails
set +e
brew install node

echo
echo "Enabling Corepack (ships with Node; provides pnpm and yarn)"
corepack enable

# The legacy global toolchain below (Yeoman/Webpack/Grunt/Gulp) is dated; modern
# projects lean on Vite/esbuild and per-project dev dependencies. Uncomment if wanted.
# npm install --global yo
# npm install --global webpack
# npm install --global grunt-cli
# npm install --global gulp-cli

# guard against preinstalled webstorm
brew install --cask webstorm --force
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=webstorm
#popd
