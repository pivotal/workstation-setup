echo
echo "Installing most recent version of OpenJDK"

# Homebrew's openjdk formula tracks the newest release, which is often non-LTS, and
# `brew upgrade` moves it across major versions. Prefer the `java` opt-in (Temurin LTS)
# unless you specifically want the latest JDK.
# Don't stop if OpenJDK fails
set +e
brew install openjdk

# Configure openjdk as instructed by 'brew info openjdk'
sudo ln -sfn "$(brew --prefix)/opt/openjdk/libexec/openjdk.jdk" /Library/Java/JavaVirtualMachines/openjdk.jdk
append_once "export PATH=\"$(brew --prefix)/opt/openjdk/bin:\$PATH\"" ~/.zshenv
append_once "export CPPFLAGS=\"-I$(brew --prefix)/opt/openjdk/include\"" ~/.zshenv
set -e

# more java tools
source ${MY_DIR}/scripts/opt-in/java-tools.sh

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke openjdk 'java -version'
