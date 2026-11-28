echo
echo "Installing Eclipse Temurin 25 (LTS)"

# Temurin is Adoptium's TCK-certified OpenJDK build. The cask installs into
# /Library/Java/JavaVirtualMachines, so /usr/bin/java and java_home find it with no
# PATH changes. Pinned to the current LTS, so `brew upgrade` stays on 25.x patches.
# Need several JDKs side by side? Use the sdkman or mise opt-in. Want the newest
# (possibly non-LTS) OpenJDK instead? Use the java-openjdk opt-in.
set +e
brew install --cask temurin@25
set -e
append_once 'export JAVA_HOME="$(/usr/libexec/java_home -v 25)"' ~/.zshenv

# more java tools
source ${MY_DIR}/scripts/opt-in/java-tools.sh

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke temurin@25 '/usr/libexec/java_home -v 25 && java -version'
