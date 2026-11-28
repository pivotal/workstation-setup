#!/usr/bin/env bash
#
# setup.sh:  run the workstation setup
#
# Arguments:
#   - a list of components to install, see scripts/opt-in/ for valid options
#
# Environment variables:
#   - SKIP_ANALYTICS:   Set to 1 to disable all reporting (also disables Homebrew's own analytics)
#   - ENABLE_ANALYTICS: Set to 1 to opt in to anonymous usage reporting without the prompt
#   - SKIP_POST_INSTALL: Set to 1 to skip the optional-steps prompts at the end
#                        (they're still saved to ~/workstation-post-install.sh)
#

# Fail immediately if any errors occur
set -e

echo "Caching password..."
sudo -K
sudo true;
# clear fails on a dumb or missing TERM (IDE shells, ssh without a tty); that's no reason to stop
clear 2>/dev/null || true

MY_DIR="$(dirname "$0")"
source ${MY_DIR}/scripts/helpers/shell-config.sh
source ${MY_DIR}/scripts/helpers/post-install.sh
source ${MY_DIR}/scripts/helpers/smoke.sh
post_install_init

# Privacy-first: our reporting and Homebrew's analytics are both OFF by default, each
# with its own separate opt-in. The prompts happen here, before the long install.
SKIP_ANALYTICS=${SKIP_ANALYTICS:-0}
source ${MY_DIR}/scripts/helpers/telemetry.sh
analytics_consent            # our reporting (PostHog -> pivotalumni)
homebrew_analytics_consent   # Homebrew's own analytics (separate opt-in)
if (( HOMEBREW_ANALYTICS_ENABLED != 1 )); then
    export HOMEBREW_NO_ANALYTICS=1
fi
analytics_event start "$@"

# Note: Homebrew needs to be set up first
source ${MY_DIR}/scripts/common/homebrew.sh

# Install everything else
source ${MY_DIR}/scripts/common/oh-my-zsh.sh
source ${MY_DIR}/scripts/common/editors.sh
source ${MY_DIR}/scripts/common/git.sh
source ${MY_DIR}/scripts/common/git-aliases.sh
source ${MY_DIR}/scripts/common/applications-common.sh
source ${MY_DIR}/scripts/common/developer-utilities.sh
source ${MY_DIR}/scripts/common/unix.sh
source ${MY_DIR}/scripts/common/configuration-osx.sh

# For each command line argument, try executing the corresponding script in opt-in/
for var in "$@"
do
    echo "$var"
    FILE=${MY_DIR}/scripts/opt-in/${var}.sh
    echo "$FILE"
    if [ -f $FILE ]; then
        source ${FILE}
    else
       echo "Warning: $var does not appear to be a valid argument. File $FILE does not exist."
    fi
done

source ${MY_DIR}/scripts/common/finished.sh
analytics_event finish "$@"
