# Workstation Setup

[![test](https://github.com/pivotalumni/workstation-setup/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/pivotalumni/workstation-setup/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Platform: macOS](https://img.shields.io/badge/platform-macOS-lightgrey?logo=apple)](#preparation)
[![Built with Homebrew](https://img.shields.io/badge/built%20with-Homebrew-FBB040?logo=homebrew&logoColor=white)](https://brew.sh/)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-FE5196?logo=conventionalcommits&logoColor=white)](https://www.conventionalcommits.org/en/v1.0.0/)

This project sets up a new macOS software-development machine with one command, using simple [Bash](https://www.gnu.org/software/bash/) scripts on top of [Homebrew](https://brew.sh/). It installs a sensible set of defaults, and lets you add extra tools — languages, editors, container runtimes, password managers, and more — as **opt-ins** (see the [table below](#opt-in-configurations)).

## Goals

The primary goal of this project is to give people a simple script they can run to make their macOS machine prepared and standardized for working on software development projects, especially those common in the [pivotalumni](https://github.com/pivotalumni) community (former Pivotal / VMware Tanzu Labs developers).

## Why did we do it this way?

 * A bash script is easy for users to edit locally on-the-fly for small temporary tweaks
 * Everything is in one repository
 * The project name is informative
 * It is easy to fork and customize
 * It has limited requirements: `git` and `bash` available on macOS by default

## Anti-goals

This project does not aim to do everything. Some examples:

 * We don't install everything that your project needs. These scripts should only install generally useful things, and prefer running quickly over being complete.
 * We avoid setting up and maintaining overly-custom configurations. When there is already a tool that will get us something in a conventional manner, such as [Oh My Zsh](https://ohmyz.sh/), we prefer to use it instead of doing things ourselves.

## Preparation

- Run the latest version of macOS unless you have a specific reason not to
- These scripts might work on previous versions, but are maintained with only the latest macOS in mind
- Install the latest stable version of [Command Line Tools for Xcode](https://developer.apple.com/download/all/?q=Command%20Line%20Tools%20for%20Xcode)

## Getting this tool
Open up `Terminal.app` and run the following command:

```sh
mkdir -p ~/workspace &&
  cd ~/workspace &&
  git clone https://github.com/pivotalumni/workstation-setup.git &&
  cd workstation-setup
```

**Note:** This might prompt you to install the latest Xcode command line development tools. Please do so if prompted. 

## Using this tool
Within `~/workspace/workstation-setup`, run the following:

```shell
./setup.sh [list of optional configurations]
```

Examples:
```shell
# This will only install the default items
./setup.sh 

# This will install Java (Temurin LTS) and Docker
./setup.sh java docker-cli
```

**Warning: this tool might overwrite existing configurations.**

### Items installed by default
We recommend that you look at `setup.sh` to see what is automatically installed. You'll see it calls other scripts within `scripts/common`, so feel free to take a look at those, too. Note that you can edit any of those files to add or remove items specific for your needs, but the goal of this project is to have sane defaults for our target audience.

### Opt-In configurations

Everything below is **opt-in** — pass the names you want as arguments (each maps to a script in `scripts/opt-in/`):

```sh
# Common for Spring Boot development
./setup.sh java spring-boot docker-cli

# Lots of languages
./setup.sh java ruby node golang python c rust

# Platforms and infrastructure
./setup.sh docker-cli kubernetes cloud-foundry opentofu concourse
```

**Privacy key:** 🟢 FOSS — open source, little/no telemetry · 🟡 Mixed — open source with telemetry, source-available, or freemium · 🔴 Proprietary — closed source, usually account/telemetry.

| Opt-in | Description | Type | Privacy | Sends data? |
| --- | --- | --- | --- | --- |
| `1password` | 1Password app + CLI | Password manager | 🔴 Proprietary | Account sync (end-to-end encrypted); usage data only if you opt in |
| `bitwarden` | Bitwarden app + CLI (self-hostable) | Password manager | 🟢 FOSS | Account sync (end-to-end encrypted; can be self-hosted) |
| `bun` | JS runtime, bundler & package manager | Runtime | 🟢 FOSS | Analytics turned off by this setup (`telemetry = false` in `~/.bunfig.toml`) |
| `c` | C/C++ build tools (cmake, ninja…) + CLion IDE | Language / IDE | 🟡 Mixed | CLion: JetBrains usage stats (on by default with a free license; setup reminds you where to turn them off) and update checks |
| `claude` | Claude desktop app + Claude Code | AI agent | 🔴 Proprietary | ⚠️ Prompts and code go to Anthropic (cloud AI); Claude Code's usage metrics and error reports turned off by this setup |
| `cloud-foundry` | cf, bosh & bbl CLIs | Platform CLI | 🟢 FOSS | No |
| `codex` | OpenAI Codex terminal agent | AI agent | 🟡 Mixed | ⚠️ Prompts and code go to OpenAI (cloud AI) |
| `colima` | Lightweight container runtime | Container runtime | 🟢 FOSS | No |
| `concourse` | How to get the Concourse `fly` CLI from your server | CI/CD CLI | 🟢 FOSS | No |
| `cred-alert` | ⚠️ **Deprecated:** git secret-scanning hooks. Unmaintained since 2021 and Intel-only (needs Rosetta 2 on Apple Silicon); may be removed in a future release; use `gitleaks` instead | Security | 🟢 FOSS | No |
| `deno` | Secure JavaScript/TypeScript runtime | Runtime | 🟢 FOSS | Update checks (`DENO_NO_UPDATE_CHECK=1`) |
| `docker-cli` | Docker CLI + Compose (no engine) | Container CLI | 🟢 FOSS | No |
| `docker-desktop` | Docker Desktop app + engine | Container app | 🔴 Proprietary | ⚠️ Usage statistics and crash reports, on by default; setup reminds you where to turn them off; Docker account |
| `firefox` | Mozilla Firefox | Browser | 🟡 Mixed | Telemetry and Studies turned off by this setup (Mozilla enterprise policy) |
| `git-duet` | Pair-programming commit attribution (older; can't be installed alongside `git-mob`) | Git tool | 🟢 FOSS | No |
| `git-mob` | Pair/mob-programming co-author trailers (recommended) | Git tool | 🟢 FOSS | No |
| `gitleaks` | Blocks commits that contain secrets (optional global pre-commit hook) | Security | 🟢 FOSS | No |
| `golang` | Go toolchain + GoLand IDE | Language / IDE | 🟡 Mixed | Go telemetry stays on your Mac unless you opt in; GoLand: JetBrains usage stats (on by default with a free license; setup reminds you where to turn them off) and update checks |
| `google-chrome` | Google Chrome | Browser | 🔴 Proprietary | ⚠️ Usage stats, Safe Browsing and sync with Google; setup reminds you where to turn usage stats off |
| `ios` | CocoaPods, Carthage & fastlane | iOS dev | 🟢 FOSS | CocoaPods stats and fastlane usage metrics turned off by this setup |
| `iterm2` | macOS terminal emulator | Terminal | 🟡 Mixed | Update checks |
| `java` | Eclipse Temurin 25 (LTS) + java-tools | Language | 🟢 FOSS | No (IntelliJ: see `java-tools`) |
| `java-openjdk` | Latest Homebrew OpenJDK (may be non-LTS) + java-tools | Language | 🟢 FOSS | No (IntelliJ: see `java-tools`) |
| `java-tools` | Maven, Gradle + IntelliJ IDEA | Build / IDE | 🟡 Mixed | IntelliJ IDEA: JetBrains usage stats (on by default with a free license; setup reminds you where to turn them off) and update checks |
| `kubernetes` | kubectl, helm, k9s, kubectx, kustomize, stern | Kubernetes tools | 🟢 FOSS | No |
| `mise` | Polyglot runtime / version manager | Version manager | 🟢 FOSS | Download statistics turned off by this setup |
| `modern-cli` | gh (telemetry turned off), ripgrep, fd, bat, eza, fzf, zoxide, delta, shellcheck, trufflehog, lazygit, starship… | CLI tools | 🟢 FOSS | gh telemetry (turned off by this setup); trufflehog tries found credentials against their providers; tealdeer downloads its pages from GitHub |
| `nix` | Nix package manager (Determinate installer) | Package manager | 🟢 FOSS | Determinate telemetry and crash reports turned off by this setup (for the installer and the shell) |
| `node` | Node.js + WebStorm IDE | Runtime / IDE | 🟡 Mixed | npm update checks; WebStorm: JetBrains usage stats (on by default with a free license; setup reminds you where to turn them off) and update checks |
| `opentofu` | OpenTofu (open-source Terraform fork) | IaC | 🟢 FOSS | No |
| `orbstack` | Fast Docker & Linux VM app | Container app | 🔴 Proprietary | ⚠️ Usage data (per its privacy policy, with no switch) and license checks |
| `pnpm` | Fast Node package manager | Package manager | 🟢 FOSS | Update checks |
| `podman` | Daemonless container engine | Container engine | 🟢 FOSS | No |
| `python` | PyCharm IDE | IDE | 🔴 Proprietary | PyCharm: JetBrains usage stats (on by default with a free license; setup reminds you where to turn them off) and update checks |
| `rancher` | Rancher Desktop (containers + Kubernetes) | Container app | 🟢 FOSS | Usage statistics turned off by this setup (before first launch; otherwise it tells you how) |
| `raycast` | Launcher & productivity app | Launcher | 🔴 Proprietary | Optional account, cloud sync and AI (see its privacy policy) |
| `ruby` | rbenv + latest Ruby + RubyMine IDE | Language / IDE | 🟡 Mixed | RubyMine: JetBrains usage stats (on by default with a free license; setup reminds you where to turn them off) and update checks |
| `rust` | Rust toolchain via rustup | Language | 🟢 FOSS | No |
| `sdkman` | JVM SDK manager | Version manager | 🟢 FOSS | Version lists and update checks from sdkman.io |
| `sourcetree` | Sourcetree Git GUI (Atlassian) | Git GUI | 🔴 Proprietary | ⚠️ Atlassian account and usage analytics; setup reminds you where to turn analytics off |
| `spring-boot` | Spring Boot CLI (installs Temurin 25 first if there's no JDK) | Framework CLI | 🟢 FOSS | No |
| `terraform` | Terraform (HashiCorp tap) | IaC | 🟡 Mixed | Version and security checks to HashiCorp (`CHECKPOINT_DISABLE=1`) |
| `warp` | AI / collaborative terminal | Terminal | 🔴 Proprietary | ⚠️ Analytics and crash reports, on by default; setup reminds you where to turn them off; AI features send commands to the cloud |
| `zed` | High-performance code editor | Editor | 🟡 Mixed | Crash reports and usage metrics turned off by this setup (in a new settings file; otherwise it tells you how) |

**Privacy** is the license. **Sends data?** is what the tool sends on its own: ⚠️ marks usage data or telemetry that stays on unless you turn it off yourself; where an app has no setting this setup can change, setup prints where to find it and lists those again at the end. "Turned off by this setup" means it ships off, and a smoke check makes sure it stays that way. **No** means it only downloads what it needs and talks to the servers you point it at. This comes from each tool's own docs as of November 2026; tools change, so check before you rely on it.

See [PRIVACY.md](PRIVACY.md) for the privacy posture of the tools installed **by default**, and more on the open-source opt-ins that send data.

### Optional steps after setup

A few opt-ins have follow-up steps that cost something or are your call: starting a Podman VM or a Colima background service, opening OrbStack to finish its setup, or switching your prompt to Starship. Setup doesn't do these on its own. At the end of the run it asks about each one (default *no*) and saves the list to `~/workstation-post-install.sh`, so you can run it again later. Set `SKIP_POST_INSTALL=1` to skip the questions; the file is still saved.

## Analytics

This tool is privacy-first: all usage reporting is **off by default**, and you're asked with two *separate* opt-ins — one for our own anonymous report (the components you install + your macOS version, sent only to the pivotalumni maintainers), and one for Homebrew's built-in [analytics](https://docs.brew.sh/Analytics) (sent to the Homebrew maintainers, not us). Nothing is sent unless you say yes; no hostname, username, or other personal data is ever collected. For an unattended run, opt in with `ENABLE_ANALYTICS=1` and/or `ENABLE_HOMEBREW_ANALYTICS=1`. (The prior Google Analytics reporting was removed — it used Universal Analytics, which Google shut down on 2023-07-01.)

To skip the prompt and stay opted out on an unattended run:
```
SKIP_ANALYTICS=1 ./setup.sh java ruby node golang c docker-cli
```

See [PRIVACY.md](PRIVACY.md) for the full statement — what is (and isn't) collected, and the privacy posture of the apps installed by default.

## Having problems?

If you're having problems using the setup script, please let us know by [opening an issue](https://github.com/pivotalumni/workstation-setup/issues/new).

If you see errors from `brew`, try running `brew doctor` and include the diagnostic output in your issue submission.

## Customizing

If you'd like to customize this project for a project's use:

- Fork the project
- Edit the shells scripts to your liking
- Profit

To try your changes without touching your own Mac, run `setup.sh` in a throwaway macOS VM. [TESTING.md](TESTING.md) walks through it.

## Frequently Asked Questions and Troubleshooting
_Q: Can I rerun `setup.sh`?_

A: Yes, but with a _but_. While this script is not entirely [idempotent](https://en.wikipedia.org/wiki/Idempotence), it does use homebrew's cache to skip reinstalling items, and is pretty lenient about ignoring errors when non-homebrew items get mad that they are already installed. There is no guarantee that some configurations won't be overwritten or duplicated. 

_Q: Should I run this with `sudo`?_

A: No. `setup.sh` will ask you for your password take care of that for you.

_Q: I'm getting permission errors such as the one below:_
```sh 
Error: Can't create update lock in /usr/local/var/homebrew/locks!
Fix permissions by running:
  sudo chown -R $(whoami) /usr/local/var/homebrew
```
A: **Short answer:** run the suggested command or consider the **Possible Solution** described below.

**Longer answer:** You might have multiple user profiles on your machine that are using homebrew (such as this tool) resulting in a mix of file and directory ownership under `/usr/local/var/homebrew`. This should mostly be an issue with installing things, but not using the tools installed by `brew`. If you switch between profiles _and_ install tools using `brew` often you might run into this a lot.

**Possible Solution:** Try this solution from [itectec](https://itectec.com/superuser/enable-multiple-users-to-install-software-using-homebrew/) which makes homebrew's directories writable by the `staff` group, which should be all admin users on your machine.

1. Note your default `umask` for later.

   ```shell
    $> umask
    022
    ```

2. Set homebrew's directories to be writable by everyone in the `staff` group.

    ```shell
    umask 002 # group write permission
    sudo chmod -R g+w /usr/local/* # group writable
    sudo chgrp -R staff /usr/local/* # staff owned
    ```

3. Set your `umask` back to the default.

   ```shell
    umask 022 # or whatever you noted earlier
   ```

_Q: How to I get my change into this tool?_

A: Submit a PR, especially for things that are outdated or broken. But, we are being vigilant about keeping this tool lean after a history of letting many idiosyncratic changes creep in over the past few years. As stated above, you can edit the files yourself after downloading them and/or fork.
