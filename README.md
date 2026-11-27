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

| Opt-in | Description | Type | Privacy |
| --- | --- | --- | --- |
| `1password` | 1Password app + CLI | Password manager | 🔴 Proprietary |
| `bitwarden` | Bitwarden app + CLI (self-hostable) | Password manager | 🟢 FOSS |
| `bun` | JS runtime, bundler & package manager | Runtime | 🟢 FOSS |
| `c` | C/C++ build tools (cmake, ninja…) + CLion IDE | Language / IDE | 🟡 Mixed |
| `claude` | Claude desktop app + Claude Code | AI agent | 🔴 Proprietary |
| `cloud-foundry` | cf, bosh & bbl CLIs | Platform CLI | 🟢 FOSS |
| `codex` | OpenAI Codex terminal agent | AI agent | 🟡 Mixed |
| `colima` | Lightweight container runtime | Container runtime | 🟢 FOSS |
| `concourse` | How to get the Concourse `fly` CLI from your server | CI/CD CLI | 🟢 FOSS |
| `cred-alert` | Git secret-scanning hooks (legacy) | Security | 🟢 FOSS |
| `deno` | Secure JavaScript/TypeScript runtime | Runtime | 🟢 FOSS |
| `docker-cli` | Docker CLI + Compose (no engine) | Container CLI | 🟢 FOSS |
| `docker-desktop` | Docker Desktop app + engine | Container app | 🔴 Proprietary |
| `firefox` | Mozilla Firefox | Browser | 🟡 Mixed |
| `golang` | Go toolchain + GoLand IDE | Language / IDE | 🟡 Mixed |
| `google-chrome` | Google Chrome | Browser | 🔴 Proprietary |
| `ios` | CocoaPods, Carthage & fastlane | iOS dev | 🟢 FOSS |
| `iterm2` | macOS terminal emulator | Terminal | 🟡 Mixed |
| `java` | Eclipse Temurin 25 (LTS) + java-tools | Language | 🟢 FOSS |
| `java-openjdk` | Latest Homebrew OpenJDK (may be non-LTS) + java-tools | Language | 🟢 FOSS |
| `java-tools` | Maven, Gradle + IntelliJ IDEA | Build / IDE | 🟡 Mixed |
| `kubernetes` | kubectl, helm, k9s, kubectx, kustomize, stern | Kubernetes tools | 🟢 FOSS |
| `mise` | Polyglot runtime / version manager | Version manager | 🟢 FOSS |
| `modern-cli` | gh, ripgrep, fd, bat, eza, fzf, zoxide, delta, lazygit, starship… | CLI tools | 🟢 FOSS |
| `nix` | Nix package manager (Determinate installer) | Package manager | 🟢 FOSS |
| `node` | Node.js + Corepack + WebStorm IDE | Runtime / IDE | 🟡 Mixed |
| `opentofu` | OpenTofu (open-source Terraform fork) | IaC | 🟢 FOSS |
| `orbstack` | Fast Docker & Linux VM app | Container app | 🔴 Proprietary |
| `pnpm` | Fast Node package manager | Package manager | 🟢 FOSS |
| `podman` | Daemonless container engine | Container engine | 🟢 FOSS |
| `python` | PyCharm IDE | IDE | 🔴 Proprietary |
| `rancher` | Rancher Desktop (containers + Kubernetes) | Container app | 🟢 FOSS |
| `raycast` | Launcher & productivity app | Launcher | 🔴 Proprietary |
| `ruby` | rbenv + latest Ruby + RubyMine IDE | Language / IDE | 🟡 Mixed |
| `rust` | Rust toolchain via rustup | Language | 🟢 FOSS |
| `sdkman` | JVM SDK manager | Version manager | 🟢 FOSS |
| `sourcetree` | Sourcetree Git GUI (Atlassian) | Git GUI | 🔴 Proprietary |
| `spring-boot` | Spring Boot CLI | Framework CLI | 🟢 FOSS |
| `terraform` | Terraform (HashiCorp tap) | IaC | 🟡 Mixed |
| `warp` | AI / collaborative terminal | Terminal | 🔴 Proprietary |
| `zed` | High-performance code editor | Editor | 🟡 Mixed |

See [PRIVACY.md](PRIVACY.md) for the privacy posture of the tools installed **by default**.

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
