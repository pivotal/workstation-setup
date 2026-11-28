echo
echo 'Customizing OS X configuration'

# set menu clock
# see http://www.unicode.org/reports/tr35/tr35-31/tr35-dates.html#Date_Format_Patterns
defaults write com.apple.menuextra.clock "DateFormat" 'EEE MMM d  h:mm:ss a'
killall SystemUIServer

# hide the dock
defaults write com.apple.dock autohide -bool true
killall Dock

# fast key repeat rate, requires reboot to take effect
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# set finder to display full path in title bar
defaults write com.apple.finder '_FXShowPosixPathInTitle' -bool true

# stop Photos from opening automatically
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true
#to revert use defaults -currentHost delete com.apple.ImageCapture disableHotPlug

# modify appearance of dock: remove standard icons, add the default browser and terminal
command -v dockutil >/dev/null || brew install dockutil
dockutil --list | awk -F\t '{print "dockutil --remove \""$1"\" --no-restart"}' | sh
dockutil --add /Applications/Chromium.app --no-restart
dockutil --add /Applications/Ghostty.app

# Force Preference Refresh
killall -u $USER cfprefsd

echo "Configuring Rectangle"
cp "${MY_DIR}/files/com.knollsoft.Rectangle.plist" ~/Library/Preferences/com.knollsoft.Rectangle.plist
# Opening an app can time out (macOS error -1712) or need a click; that's no reason to stop.
open /Applications/Rectangle.app || echo "Couldn't open Rectangle; open it from Applications to finish its setup."

echo "Configuring FlyCut"
open /Applications/Flycut.app || echo "Couldn't open Flycut; open it from Applications to finish its setup."

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke dockutil 'dockutil --version'
