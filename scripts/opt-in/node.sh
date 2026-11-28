echo
echo "Installing most recent version of NodeJS"

# Don't stop if a Node tool fails
set +e
brew install node

# Node 25 stopped bundling Corepack. For pnpm, use the pnpm opt-in (./setup.sh pnpm).

# The legacy global toolchain below (Yeoman/Webpack/Grunt/Gulp) is dated; modern
# projects lean on Vite/esbuild and per-project dev dependencies. Uncomment if wanted.
# npm install --global yo
# npm install --global webpack
# npm install --global grunt-cli
# npm install --global gulp-cli

# guard against preinstalled webstorm
brew install --cask webstorm --force
privacy_note "WebStorm: Settings → Appearance & Behavior → System Settings → Data Sharing (a free license may require it)"
set -e

#source ${MY_DIR}/scripts/common/download-jetbrains-ide-prefs.sh
#pushd ~/workspace/jetbrains-ide-prefs/cli
#./bin/ide_prefs install --ide=webstorm
#popd

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke node 'node --version'
smoke_app webstorm WebStorm
