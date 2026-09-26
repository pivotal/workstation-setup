#!/usr/bin/env bash
#
# Opt-in usage reporting via PostHog, plus a SEPARATE opt-in for Homebrew's own
# analytics — both off by default. Full statement (what's collected, when, where,
# who receives it) is in PRIVACY.md.

# Fixed PostHog endpoint for the pivotalumni project. The key is a write-only client
# key, safe to commit. Not overridable — telemetry is gated on consent, not config.
POSTHOG_API_KEY="phc_uVVZX7QYzyjK8H2vuB9m7CUp2NXNScmR8yoL2aEvs9Gc"
POSTHOG_HOST="https://us.i.posthog.com"

ANALYTICS_ENABLED=0            # our PostHog reporting (-> the pivotalumni maintainers)
HOMEBREW_ANALYTICS_ENABLED=0  # Homebrew's own analytics (-> the Homebrew maintainers)
ANALYTICS_CLIENT_ID=""

# Read a [y/N] answer from stdin; return 0 for yes, 1 for anything else.
_analytics_ask() {
  local reply=""
  read -r reply || true
  case "$reply" in [yY]|[yY][eE][sS]) return 0 ;; *) return 1 ;; esac
}

# Consent for OUR anonymous reporting. Off unless the user opts in; ENABLE_ANALYTICS=1
# opts in without the prompt, SKIP_ANALYTICS=1 forces off and never prompts.
analytics_consent() {
  if (( ${SKIP_ANALYTICS:-0} != 0 )); then return 0; fi

  if [ "${ENABLE_ANALYTICS:-0}" = "1" ]; then
    ANALYTICS_ENABLED=1
  elif [ -t 0 ]; then
    echo
    echo "Optional: usage reporting to the pivotalumni maintainers (off by default)"
    echo "  A one-time, anonymous report at the start and end of setup: the components"
    echo "  you install, your macOS version, and a random per-run id — sent only to the"
    echo "  pivotalumni maintainers (github.com/pivotalumni). It does NOT send your name,"
    echo "  hostname, username, IP, or other personal data. Full statement: PRIVACY.md."
    printf "  Enable this reporting to help improve the tool? [y/N] "
    if _analytics_ask; then ANALYTICS_ENABLED=1; fi
  fi

  if (( ANALYTICS_ENABLED == 1 )); then
    ANALYTICS_CLIENT_ID=$(uuidgen 2>/dev/null || od -vAn -N16 -tx1 /dev/urandom | tr -d ' \n')
  fi
}

# Consent for HOMEBREW's own analytics — a SEPARATE decision with a different recipient
# (the Homebrew maintainers, not us). Off unless the user opts in; ENABLE_HOMEBREW_ANALYTICS=1
# opts in without the prompt, SKIP_ANALYTICS=1 forces off. setup.sh sets
# HOMEBREW_NO_ANALYTICS unless HOMEBREW_ANALYTICS_ENABLED ends up 1.
homebrew_analytics_consent() {
  if (( ${SKIP_ANALYTICS:-0} != 0 )); then return 0; fi

  if [ "${ENABLE_HOMEBREW_ANALYTICS:-0}" = "1" ]; then
    HOMEBREW_ANALYTICS_ENABLED=1
  elif [ -t 0 ]; then
    echo
    echo "Separately: Homebrew collects its own anonymous analytics, sent to the Homebrew"
    echo "  maintainers (not to us). This tool leaves it off unless you opt in here."
    printf "  Allow Homebrew's built-in analytics? [y/N] "
    if _analytics_ask; then HOMEBREW_ANALYTICS_ENABLED=1; fi
  fi
}

analytics_event() {
  (( ANALYTICS_ENABLED == 1 )) || return 0
  local phase="$1"; shift
  local components="$*"
  local os_version
  os_version=$(sw_vers -productVersion 2>/dev/null || echo unknown)

  # $process_person_profile=false keeps events anonymous (no person profile per run id);
  # $geoip_disable=true skips PostHog's IP-based location enrichment.
  # Fire-and-forget; never let reporting slow down or break the run.
  curl -sL --max-time 5 -X POST "${POSTHOG_HOST}/capture/" \
    -H "Content-Type: application/json" \
    -d "{\"api_key\":\"${POSTHOG_API_KEY}\",\"event\":\"setup_${phase}\",\"distinct_id\":\"${ANALYTICS_CLIENT_ID}\",\"properties\":{\"components\":\"${components}\",\"os_version\":\"${os_version}\",\"\$process_person_profile\":false,\"\$geoip_disable\":true}}" \
    >/dev/null 2>&1 || true
}
