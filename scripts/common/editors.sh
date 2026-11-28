# All these applications are independent, so if one
# fails to install, don't stop.
set +e

echo
echo "Installing editors"
echo "Only installing VSCodium and Vim by default"
echo "Uncomment other editors and rerun if you want them"

brew install --cask vscodium
brew install vim

echo
echo "Other editors are available in this script."
echo "Uncomment what you want."
# brew install --cask visual-studio-code
# brew install --cask zed
# brew install --cask macdown
# brew install --cask sublime-text
# brew install --cask textmate
# brew install --cask macvim
# brew install --cask jetbrains-toolbox --force # guard against pre-installed jetbrains-toolbox

set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke_app vscodium VSCodium
smoke vscodium-cli 'codium --version'
smoke vim 'vim --version'
