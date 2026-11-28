echo
echo "WARNING: the cred-alert opt-in is deprecated. cred-alert hasn't been updated since 2021,"
echo "its CLI is Intel-only (Apple Silicon needs Rosetta 2), and this opt-in may be removed in a"
echo "future release. For secret scanning, use ./setup.sh gitleaks (and trufflehog, in modern-cli)."

# Don't stop if cred-alert fails
set +e
HOOKS_DIRECTORY=$HOME/workspace/git-hooks-core
if [ ! -d $HOOKS_DIRECTORY ]; then
  echo
  echo "Installing git hooks for cred-alert"
  # for more information see https://github.com/pivotal-cf/git-hooks-core
  git clone https://github.com/pivotal-cf/git-hooks-core $HOOKS_DIRECTORY
  git config --global --add core.hooksPath $HOOKS_DIRECTORY
else
  echo
  echo "Updating git-hooks for cred-alert"
  pushd $HOOKS_DIRECTORY
  git pull -r
  popd
fi

# install cred-alert-cli
os_name=$(uname | awk '{print tolower($1)}')
curl -fsSL -o cred-alert-cli \
  https://github.com/pivotal-cf/cred-alert/releases/latest/download/cred-alert-cli_${os_name}
chmod 755 cred-alert-cli
mv cred-alert-cli "$(brew --prefix)/bin" # <= or other directory in ${PATH}

# cred-alert-cli is only built for Intel (its last release is from 2021), so Apple Silicon
# Macs need Rosetta 2 to run it. Installing Rosetta accepts Apple's license, so ask first.
if [ "$(uname -m)" = arm64 ] && ! arch -x86_64 /usr/bin/true 2>/dev/null; then
  post_install "Install Rosetta 2 so cred-alert-cli (Intel-only) can run?" \
    "softwareupdate --install-rosetta --agree-to-license" "arch -x86_64 /usr/bin/true"
  CRED_ALERT_NEEDS_ROSETTA=1
fi
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke git-hooks-core 'test -d ~/workspace/git-hooks-core'
# Without Rosetta it can't run yet; the post-install step above checks Rosetta instead.
if [ -z "${CRED_ALERT_NEEDS_ROSETTA:-}" ]; then
  smoke cred-alert-cli 'cred-alert-cli --help'
fi
