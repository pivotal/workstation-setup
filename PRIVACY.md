# Privacy & telemetry

This fork prefers open-source, telemetry-free tools by default, and moves the
proprietary/tracking-heavy ones to opt-ins you request explicitly. This document
records what is installed by default, its privacy posture, and the alternative.

## Usage-reporting statement

`setup.sh` can send **anonymous, opt-in** usage data. This is the full statement; the
same summary is shown at the consent prompt when you run the tool.

- **Off by default.** Nothing is sent unless you opt in — either at the interactive
  prompt (which defaults to *no*), or by setting `ENABLE_ANALYTICS=1` for an unattended
  run. (Homebrew's own analytics is a *separate* opt-in — see below.)
- **What is sent:** a random per-run id, the list of components you install, and your
  macOS version.
- **What is *not* sent:** your name, hostname, username, IP address, or any other
  personal data.
- **When:** once at the start and once at the finish of a run.
- **Where:** a [PostHog](https://posthog.com) project (US cloud) owned by the
  [pivotalumni](https://github.com/pivotalumni) maintainers of this fork.
- **Who can see it:** only the pivotalumni maintainers of this project. The reports are
  not shared with, or sold to, anyone else.
- **Opt out (the default):** just decline the prompt. For an unattended run, set
  `SKIP_ANALYTICS=1`. Either way nothing is sent and Homebrew analytics is disabled too.

The implementation is [`scripts/helpers/telemetry.sh`](scripts/helpers/telemetry.sh).
Each event is sent with `$process_person_profile: false` (no person profile is built from
the run id) and `$geoip_disable: true` (no IP-based location lookup).

> **Maintainers:** PostHog sees the IP address of every request, and stores it unless
> the project has **Project settings → IP data capture → Discard client IP data**
> turned on. That setting must stay on for the "no IP address" promise above to hold.
> It can't be enforced from the script, so re-check it if the PostHog project is ever
> recreated or moved.
(The previous Google Analytics reporting was removed — it used Universal Analytics,
which Google shut down on 2023-07-01.)

## Homebrew's own analytics (a separate opt-in)

Homebrew, the package manager, collects its own anonymous analytics that go to the
**Homebrew maintainers — not to us**. Because this data has a different recipient, it
gets its own separate consent, asked right after the one above:

- **Off by default.** This tool exports `HOMEBREW_NO_ANALYTICS=1` unless you opt in at
  Homebrew's own prompt (or set `ENABLE_HOMEBREW_ANALYTICS=1` for an unattended run).
- `SKIP_ANALYTICS=1` forces *both* opt-outs and skips *both* prompts.

## Default apps and their privacy posture

| Default install | Concern | Telemetry-free choice made |
| --- | --- | --- |
| **Browser** | Chrome sends Google usage stats and Safe Browsing pings | **ungoogled-chromium** (Chromium with Google services removed) is the default. Chrome/Firefox are opt-ins (`google-chrome`, `firefox`). |
| **Terminal** | iTerm2 is proprietary with an optional update/usage check | **Ghostty** (FOSS) is the default. iTerm2 is an opt-in (`iterm2`). |
| **Editor** | VS Code ships Microsoft telemetry | **VSCodium** (telemetry-stripped) is the default. *Caveat:* it defaults to the Open VSX marketplace, and individual extensions can still phone home. VS Code remains a commented option in `editors.sh`. |
| **API client** | Postman requires an account and syncs to the cloud | **Bruno** (local-first, open source, no account) is the default. *Caveat:* it sends a small anonymous "started" ping once a day (see below). |
| **Dev utilities** | Online converters/formatters leak pasted data | **DevToys** (offline, MIT) is the default. |
| **Git GUI** | Sourcetree is proprietary and requires an Atlassian account | **GitUp** and **gitx** (both FOSS) ship by default; **lazygit** is available via `modern-cli`. Sourcetree is an opt-in (`sourcetree`). |

Already telemetry-free by nature (no action needed): `flycut`, `rectangle`, `vim`,
`git`, `jq`, `wget`, `coreutils`, `direnv`, `autojump`, and the rest of the default CLI
tooling.

### What each default app sends

Checked in November 2026 against each app's docs or source, and by scanning the installed
apps in a test VM for analytics libraries (PostHog, Segment, Sentry, App Center, Google
Analytics and others):

| Default | What it sends | What this setup does |
| --- | --- | --- |
| **Homebrew** | Install analytics, unless you opt in to them (see above) | Off unless you say yes |
| **Oh My Zsh** | Checks GitHub for updates every couple of weeks | Nothing |
| **ungoogled-chromium** | Nothing to Google; that's the point of it | Nothing |
| **Ghostty**, **Rectangle**, **GitUp**, **gitx** | Update checks only (Sparkle); no analytics found | Nothing |
| **VSCodium** | Update checks; Microsoft's telemetry is stripped out and off by default. Extensions can still send their own. | Nothing |
| **Bruno** | An anonymous "started" event to PostHog at launch and once a day: a random id, your OS family and the Bruno version. Never your collections. It has no setting to turn this off ([source](https://github.com/usebruno/bruno/blob/main/packages/bruno-app/src/providers/App/useTelemetry.js)). | Nothing it can do |
| **DBeaver** | Anonymous usage statistics (OS, locale, features used; never connections or queries), with a setting to turn them off | Reminds you where the setting is at the end of the run |
| **Dash** | Bundles Microsoft App Center analytics and crash reporting (Microsoft retired App Center in 2025) and Google Analytics, with no documented setting | Nothing it can do |
| **DevToys**, **Flycut** | No analytics found | Nothing |
| **Slack**, **Zoom** | Usage analytics and crash reports (Slack bundles Statsig and Sentry), with no setting to turn them off | Nothing it can do; see Known gaps |
| CLI tools (`git`, `vim`, `jq`, `wget`, `coreutils`, `direnv`, `autojump`, `grc`, `watch`, `pstree`, `the_silver_searcher`, `dockutil`) | Nothing | Nothing |

## Opt-ins that contact the network on their own

The README's opt-in table has a **Sends data?** column for every opt-in, next to the
Privacy (license) column, because open-source tools can still send data. This section
covers the open-source opt-ins where that needs explaining, and what this setup does about
each:

| Opt-in | Tool | What it sends | What this setup does |
| --- | --- | --- | --- |
| `modern-cli` | **gh** (GitHub CLI) | Pseudonymous usage telemetry, on by default since v2.91 ([GitHub's docs](https://docs.github.com/en/github-cli/github-cli/github-cli-telemetry)) | Turns it off (`gh config set telemetry disabled`). Extensions and Copilot CLI have their own settings. |
| `modern-cli` | **trufflehog** | By default, checks each credential it finds by trying it against that provider's API (for example AWS), and checks for updates | Nothing; verifying credentials is its main feature. For a scan that stays on your Mac, use `trufflehog --no-verification --no-update …`. |
| `bun` | **Bun** | Anonymous analytics, on by default | Turns it off (`telemetry = false` at the top of `~/.bunfig.toml`). |
| `ios` | **CocoaPods**, **fastlane** | Install stats (CocoaPods) and usage metrics (fastlane), on by default | Turns both off (`COCOAPODS_DISABLE_STATS=true` and `FASTLANE_OPT_OUT_USAGE=1` in `~/.zshenv`). |
| `mise` | **mise** | Download statistics to its version server after each install, on by default | Turns it off (`MISE_USE_VERSIONS_HOST_TRACK=false` in `~/.zshenv`). |
| `nix` | **Determinate Nix** | Telemetry and crash reports, on by default | Turns both off for the installer and for nix run from the shell (`DETSYS_IDS_TELEMETRY=disabled`, `NIX_SENTRY_ENDPOINT=` in `~/.zshenv`). The background daemon doesn't read your shell's settings, so it may still report. Determinate says some features then roll out later. |
| `rancher` | **Rancher Desktop** | Anonymous usage statistics, on by default | Turns it off with a defaults profile before the first launch. If Rancher Desktop was already set up, prints the `rdctl set --application.telemetry.enabled=false` command instead. |
| `zed` | **Zed** | Crash reports and usage metrics, on by default | Turns both off in a new `~/.config/zed/settings.json`. If you already have one, it's left alone and setup tells you what to add. |
| `cred-alert` | **cred-alert-cli** | Nothing, but it's downloaded straight from GitHub rather than through Homebrew, and unmaintained since 2021 | Deprecated; use `gitleaks`, which scans locally. |

Proprietary opt-ins with telemetry on by default: this setup turns off **Claude Code**'s
usage metrics and error reports (`DISABLE_TELEMETRY=1`, `DISABLE_ERROR_REPORTING=1`) and
**Firefox**'s telemetry and Studies (Mozilla enterprise policy in
`/Library/Preferences/org.mozilla.firefox`; undo with `sudo defaults delete
/Library/Preferences/org.mozilla.firefox`). Docker Desktop, Warp, Chrome, Sourcetree and
the JetBrains IDEs only have an in-app switch, so setup tells you where it is and lists
them again at the end of the run. OrbStack has no documented switch.

The other opt-ins added with these (gitleaks, git-mob, git-duet, shellcheck, the Cloud
Foundry CLIs, the Spring Boot CLI, Temurin) have no telemetry that we know of. Installing
Rosetta 2 for `cred-alert` (asked at the end of the run) accepts Apple's license.

## Known gaps

These defaults are proprietary and telemetry-bearing, but have no clean drop-in
replacement, so they are left in place rather than swapped:

- **Slack** — no true FOSS drop-in for team chat (Element/Matrix is the closest, but
  not a Slack replacement).
- **Zoom** — Jitsi Meet (`jitsi-meet` / meet.jit.si) covers calls but is not a full
  drop-in.

If you would rather not install these at all, move them out of
`scripts/common/applications-common.sh` into their own opt-ins.
