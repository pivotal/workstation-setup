#!/usr/bin/env bash
#
# check-staleness.sh:  flag packages we install that look abandoned or broken upstream
#
# Collects every `brew install` in scripts/common and scripts/opt-in, then for each one:
#   - asks Homebrew's JSON API whether it still exists and is deprecated or disabled
#   - finds its GitHub repo (from the download URL or homepage) and checks when the default
#     branch last had a commit, and whether the repo is archived
#
# Disabled or missing packages fail the check (they no longer install). Deprecated, archived
# or stale packages (no commit in STALE_DAYS) are warnings only: some finished tools are fine.
# Packages not hosted on GitHub are listed as "unknown".
#
# Needs curl and jq. GitHub allows 60 unauthenticated API calls an hour and this makes about
# two per package, so set GITHUB_TOKEN (CI does; locally: GITHUB_TOKEN=$(gh auth token)).
#
# Arguments:
#   - optional package names to check only those, e.g. check-staleness.sh git-duet jq
#
# Environment variables:
#   - STALE_DAYS:   days without a commit before a warning (default 180)
#   - GITHUB_TOKEN: GitHub token for the API (optional, but needed for a full run)
#

set -uo pipefail
cd "$(dirname "$0")/../.."

STALE_DAYS="${STALE_DAYS:-180}"
in_ci() { [ "${GITHUB_ACTIONS:-}" = true ]; }
warn() { if in_ci; then echo "::warning title=$1::$2"; fi; printf '  %-8s %-28s %s\n' WARN "$1" "$2"; }
fail() { if in_ci; then echo "::error title=$1::$2"; fi; printf '  %-8s %-28s %s\n' FAIL "$1" "$2"; failures=$((failures + 1)); }
ok() { printf '  %-8s %-28s %s\n' "$2" "$1" "$3"; }

github() {
  local auth=()
  [ -n "${GITHUB_TOKEN:-}" ] && auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
  curl -sL ${auth[@]+"${auth[@]}"} -H "Accept: application/vnd.github+json" "https://api.github.com/$1"
}

# Print "formula NAME" / "cask NAME" for every `brew install` in the install scripts.
packages() {
  grep -hE '^[^#]*(^|[;&|[:space:]])brew install ' scripts/common/*.sh scripts/opt-in/*.sh |
    sed -E 's/#.*//; s/.*brew install//; s/(\|\||&&|;|\||>).*//' |
    while read -r line; do
      kind=formula
      [[ " $line " == *" --cask "* ]] && kind=cask
      for word in $line; do
        case "$word" in -*|*'$'*) continue ;; esac
        echo "$kind $word"
      done
    done | sort -u
}

days_since() { jq -rn --arg d "$1" '((now - ($d | fromdateiso8601)) / 86400) | floor'; }

failures=0
echo "Checking upstream activity (stale = no commit in ${STALE_DAYS} days)"
while read -r kind name; do
  repo=""
  if [[ "$name" == */*/* ]]; then
    # Third-party tap (owner/tap/name): not in Homebrew's API. Guess the repo is owner/name,
    # which holds for the taps we use (git-duet/tap/git-duet, hashicorp/tap/terraform).
    repo="${name%%/*}/${name##*/}"
  else
    json=$(curl -sfL "https://formulae.brew.sh/api/$kind/$name.json") || {
      fail "$name" "no $kind by this name in Homebrew (renamed or removed?)"; continue; }
    if [ "$(jq -r '.disabled' <<< "$json")" = true ]; then
      fail "$name" "disabled in Homebrew: $(jq -r '.disable_reason // "no reason given"' <<< "$json") (since $(jq -r '.disable_date // "?"' <<< "$json"))"
      continue
    fi
    if [ "$(jq -r '.deprecated' <<< "$json")" = true ]; then
      warn "$name" "deprecated in Homebrew: $(jq -r '.deprecation_reason // "no reason given"' <<< "$json")"
    fi
    repo=$(jq -r '[.urls.stable.url?, .url?, .homepage?] | map(select(. != null)) | .[]' <<< "$json" |
      sed -nE 's#^https?://github\.com/([^/]+)/([^/#?]+).*#\1/\2#p' | sed 's/\.git$//' | head -1)
  fi

  if [ -z "$repo" ]; then
    ok "$name" unknown "not on GitHub; check by hand"
    continue
  fi

  info=$(github "repos/$repo")
  if jq -e '.message? // empty | test("rate limit")' <<< "$info" >/dev/null 2>&1; then
    echo "GitHub API rate limit reached. Set GITHUB_TOKEN and run again." >&2
    exit 2
  fi
  if [ "$(jq -r '.full_name // empty' <<< "$info")" = "" ]; then
    ok "$name" unknown "GitHub repo $repo not found"
    continue
  fi
  repo=$(jq -r '.full_name' <<< "$info")   # follows renames
  if [ "$(jq -r '.archived' <<< "$info")" = true ]; then
    warn "$name" "GitHub repo $repo is archived"
    continue
  fi

  last=$(github "repos/$repo/commits?per_page=1" | jq -r '.[0].commit.committer.date // empty' 2>/dev/null)
  if [ -z "$last" ]; then
    ok "$name" unknown "couldn't read commits for $repo"
    continue
  fi
  age=$(days_since "$last")
  if (( age > STALE_DAYS )); then
    warn "$name" "no commit in $age days ($repo, last ${last%%T*})"
  else
    ok "$name" active "$repo, last commit ${last%%T*}"
  fi
done < <(if [ $# -gt 0 ]; then packages | grep -E " ($(IFS='|'; echo "$*"))\$"; else packages; fi)

echo
if (( failures )); then
  echo "$failures package(s) no longer install."
  exit 1
fi
echo "No disabled or missing packages."
