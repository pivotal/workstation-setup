# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Bash scripts that set up a fresh macOS software-development machine, built around Homebrew. There is no build/lint/test tooling — the "program" is `setup.sh` and the scripts it sources. Maintained by the [pivotalumni](https://github.com/pivotalumni) community; the target audience is former Pivotal / VMware Tanzu Labs developers.

This fork favors FOSS-first defaults: VSCodium (not VS Code), Bruno + DevToys (not Postman), ungoogled-chromium as the default browser and Ghostty as the default terminal. Proprietary or heavier alternatives (Chrome, Firefox, iTerm2, Sourcetree, Docker Desktop) are opt-ins rather than defaults.

## Running

```shell
./setup.sh [opt-in components...]     # e.g. ./setup.sh java docker golang
ENABLE_ANALYTICS=1 ./setup.sh java    # opt in to usage reporting (off by default)
```

`setup.sh` calls `sudo true` up front to cache the password, then runs unattended. Do **not** run it with `sudo`. There is no way to run a "single component" other than passing that component name as an argument (`./setup.sh <name>` runs `scripts/opt-in/<name>.sh`). Re-running is supported but not fully idempotent — scripts append to dotfiles and may duplicate or overwrite config.

To sanity-check a script without installing anything, `bash -n scripts/.../foo.sh` (syntax check) since there is no test suite. For a real install without touching the host, `./test/tart.sh run [opt-ins...]` runs `setup.sh` in a throwaway macOS VM, and `./test/tart.sh run-all [names...]` tests the defaults and every opt-in with smoke, re-run, post-install and shell checks ([TESTING.md](TESTING.md)); `test/` is never sourced by `setup.sh`. A full `run-all` appends to the committed `test/coverage-history.jsonl`; `./test/coverage.sh report` shows the trend, regressions and run times, and `./test/coverage.sh estimate [names...]` says how long a run should take. The repo is public: that file (and anything else committed) must never hold local paths, user/host names, IPs or log text.

## Architecture

`setup.sh` is the orchestrator:
1. Caches sudo (`sudo true`); sources `scripts/helpers/telemetry.sh` and runs two separate opt-in prompts (our reporting via `analytics_consent`, then Homebrew's own analytics via `homebrew_analytics_consent`); exports `HOMEBREW_NO_ANALYTICS=1` unless the Homebrew opt-in was taken; fires the `setup_start` event.
2. Sources `scripts/common/homebrew.sh` **first** (everything else depends on `brew`).
3. Sources the rest of `scripts/common/*.sh` in a fixed order (always-installed defaults).
4. Loops over CLI args, sourcing `scripts/opt-in/<arg>.sh` for each; a missing file just prints a warning and continues.
5. Sources `finished.sh`, which offers any queued post-install steps (see below), then fires the `setup_finish` event.

Every script is **sourced, not executed**, so they all share one shell and these ambient values: `set -e` (from `setup.sh`), `MY_DIR` (repo root, used to source sibling scripts and `cp` files), and the cached sudo. Opt-in scripts can source other scripts by path — e.g. `java.sh` sources `java-tools.sh`.

- `scripts/common/` — always installed. Order in `setup.sh` matters (homebrew → oh-my-zsh → editors → git → git-aliases → applications → developer-utilities → unix → configuration-osx).
- `scripts/opt-in/` — one file per component; the filename **is** the CLI argument. Adding a component = adding a `<name>.sh` here (no registration needed).
- `scripts/helpers/` — sourced function libraries, not install scripts: `telemetry.sh` (opt-in PostHog reporting), `shell-config.sh` (`append_once`), `post-install.sh` (`post_install`) and `smoke.sh` (`smoke`, `smoke_app`). `setup.sh` sources them before anything else, and so does the CI opt-in runner (`.github/scripts/install-opt-ins.sh`), which sources each opt-in on its own.
- `files/` — dotfiles and macOS `.plist` preferences that scripts copy into `~` or `~/Library/Preferences` (e.g. `configuration-osx.sh` copies the iTerm2/Rectangle plists; the `git-duet` opt-in seeds `~/.git-authors` from `files/.git-authors`).

## Conventions to follow when editing

- **`set +e` / `set -e` blocks.** Because `setup.sh` runs under `set -e`, wrap any install that may fail on an already-configured machine (casks, `oh-my-zsh`, GUI apps) in `set +e ... set -e` so one failure doesn't abort the whole run. See `applications-common.sh`, `docker-cli.sh`, `oh-my-zsh.sh`. **Every opt-in script wraps its commands in `set +e` … `set -e`** (with a `# Don't stop if … fails` comment); new opt-ins must do the same — an unguarded failed `brew install` aborts the entire run. An opt-in that sources another (e.g. `java.sh` → `java-tools.sh`) closes its own guard before the `source`, since the sourced script guards itself.
- **Use `brew` for everything installable**, per the project's stated preference for conventional tools over custom config. Prefer `$(brew --prefix)` over hardcoded `/usr/local` or `/opt/homebrew` paths (Apple Silicon vs Intel).
- **Homebrew commands must be current.** Deprecated/removed `brew` subcommands and cask names have bitten this repo before (see commit d0e1110); check against current Homebrew before adding (`.github/scripts/check-staleness.sh <name>` checks a package's Homebrew status and upstream activity; CI runs it on everything).
- **Shell config goes in `~/.zshenv`** (environment: `PATH`, `JAVA_HOME`, …) **or `~/.zshrc`** (interactive setup: key bindings, `cd`/prompt hooks such as `fzf`, `zoxide`, `direnv`); the repo standardizes on zsh + Oh My Zsh. Add lines with `append_once LINE FILE` (`scripts/helpers/shell-config.sh`) so re-runs don't duplicate them; older scripts still use plain `echo >>`. When seeding a user's file, guard against clobbering theirs — use `cp -n` or an existence check (the `files/.git-authors` seed in `git-duet.sh` uses `cp -n`).
- **Act on `brew info` caveats.** When adding a formula or cask, check its caveats. Shell setup is done directly with `append_once`. Steps that cost something or are the user's call (start a VM or service, open an app, change the prompt) are queued with `post_install "Question?" "one line of shell" ["check command"]` instead; give a check (retried for up to 3 minutes) whenever there's a way to tell the step worked, and prefix the call with `POST_INSTALL_NEEDS_VM=1` if the step starts a Linux VM (test runs in a macOS VM skip those). They're written to `~/workstation-post-install.sh`, and `finished.sh` asks about each one (default No; `SKIP_POST_INSTALL=1` or no TTY skips the questions). Queued commands must be safe to run twice, and they run in a fresh bash with only `append_once` (and `ask`/`check`) defined. CI runs `bash -n` on the generated file.
- **Telemetry ships off.** When an opt-in's tool sends usage data by default, turn it off in the script (an env var with `append_once`, a config file seeded only if missing, or a documented policy) and add a `smoke <name>-telemetry-off` check. If only an in-app setting can do it, call `privacy_note "App: where to switch it off"`, which `finished.sh` lists at the end. Keep the README's **Sends data?** column and PRIVACY.md in step.
- **Add a smoke check for every install.** At the end of the script, register a quick command that proves the tool runs: `smoke <formula> '<cmd> --version'` for CLIs, `smoke_app <cask> '<App Name>'` for apps (the name from the cask's `.app`). `finished.sh` runs them in a fresh zsh login shell (so they also catch PATH/`~/.zshenv` mistakes) and prints `Smoke check failed:` lines, which never stop a user's run but fail CI and `test/tart.sh` via `check-brew-log.sh`. Label with the formula/cask name so `SMOKE_SKIP` (CI's skipped casks) matches.
- **Keep it lean.** Per the README, only add generally-useful tools; this repo actively resists idiosyncratic, project-specific additions. Favor fast, common-case installs over completeness.

## Commit conventions

- Follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/#specification): `<type>(<optional scope>): <description>`. Common types here: `feat`, `fix`, `refactor`, `docs`, `chore`.
- Write the description in **past tense** ("added", "removed", "fixed") — this repo deviates from the spec's imperative default on purpose.
- **Do not add a `Co-Authored-By` (or any co-author) trailer for AI agents.**
- Commit each brand-new opt-in (`scripts/opt-in/<name>.sh`) as its own commit, e.g. `feat(opt-in): added Zed opt-in`.

## Analytics

Opt-in, anonymous PostHog reporting lives in `scripts/helpers/telemetry.sh` (`analytics_consent`). Privacy-first: off by default, a no-op unless the user consents (prompt, or `ENABLE_ANALYTICS=1`); the PostHog endpoint and key are fixed in the script (not overridable). It sends only the component list, macOS version, and a random per-run id — no hostname or PII. **Homebrew's** own analytics is a *separate* opt-in (`homebrew_analytics_consent`, or `ENABLE_HOMEBREW_ANALYTICS=1`), because it goes to the Homebrew maintainers rather than us; declining (the default) makes `setup.sh` export `HOMEBREW_NO_ANALYTICS=1`. `SKIP_ANALYTICS=1` forces both opt-outs and skips both prompts. (The prior Google Analytics/Universal Analytics reporting was removed — that endpoint shut down 2023-07-01.)
