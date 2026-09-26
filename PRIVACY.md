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
| **Browser** | Chrome sends Google usage stats and Safe Browsing pings | **Chromium** is the default. Chrome/Firefox are opt-ins (`google-chrome`, `firefox`). For a fully de-Googled build see `ungoogled-chromium`. |
| **Terminal** | iTerm2 is proprietary with an optional update/usage check | **Ghostty** (FOSS) is the default. iTerm2 is an opt-in (`iterm2`). |
| **Editor** | VS Code ships Microsoft telemetry | **VSCodium** (telemetry-stripped) is the default. *Caveat:* it defaults to the Open VSX marketplace, and individual extensions can still phone home. VS Code remains a commented option in `editors.sh`. |
| **API client** | Postman requires an account and syncs to the cloud | **Bruno** (local-first, open source, no account) is the default. |
| **Dev utilities** | Online converters/formatters leak pasted data | **DevToys** (offline, MIT) is the default. |
| **Git GUI** | Sourcetree is proprietary and requires an Atlassian account | **GitUp** and **gitx** (both FOSS) ship by default; **lazygit** is available via `modern-cli`. Sourcetree is an opt-in (`sourcetree`). |

Already telemetry-free by nature (no action needed): `flycut`, `rectangle`, `vim`,
`git`, `jq`, `wget`, `coreutils`, `ripgrep`, and the rest of the CLI tooling.

## Known gaps

These defaults are proprietary and telemetry-bearing, but have no clean drop-in
replacement, so they are left in place rather than swapped:

- **Slack** — no true FOSS drop-in for team chat (Element/Matrix is the closest, but
  not a Slack replacement).
- **Zoom** — Jitsi Meet (`jitsi-meet` / meet.jit.si) covers calls but is not a full
  drop-in.

If you would rather not install these at all, move them out of
`scripts/common/applications-common.sh` into their own opt-ins.
