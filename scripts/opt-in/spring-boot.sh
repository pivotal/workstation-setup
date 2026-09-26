echo

echo "Installing Spring Boot"
# Don't stop if Spring Boot fails
set +e
brew tap spring-io/tap
brew install spring-boot
set -e
