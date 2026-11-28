echo

echo "Installing Spring Boot"
# Don't stop if Spring Boot fails
set +e

# The Spring Boot CLI runs on Java but doesn't install it, so make sure there's a JDK
# first. If there isn't one, install Temurin 25 (the JDK from the java opt-in, without its
# IDE and build tools).
if ! /usr/libexec/java_home >/dev/null 2>&1; then
  echo "The Spring Boot CLI needs Java; installing Eclipse Temurin 25 first"
  brew install --cask temurin@25
  append_once 'export JAVA_HOME="$(/usr/libexec/java_home -v 25)"' ~/.zshenv
fi

# The Spring Boot CLI lives in the spring-io/tap tap. Newer Homebrew refuses tap formulas
# until they're trusted; asking for this opt-in is the go-ahead to trust this one.
brew tap spring-io/tap
if brew trust --help >/dev/null 2>&1; then
  brew trust --formula spring-io/tap/spring-boot
fi
brew install spring-io/tap/spring-boot
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke spring-boot 'spring --version'
