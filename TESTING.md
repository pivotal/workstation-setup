# Testing setup.sh locally

`setup.sh` changes a whole Mac: it installs apps, writes dotfiles and changes system settings. Running it on your own laptop to try a change leaves you a dirty machine, and wiping it every time isn't practical. This guide runs it inside a **throwaway macOS virtual machine** instead, with [Tart](https://tart.run). You can wreck a VM and get a fresh one back in seconds.

> **Why not Docker?** Docker only runs Linux, and this project needs real macOS to work: Homebrew casks, `defaults write`, `.plist` files, the Dock. A macOS VM is the closest thing to a freshly unboxed MacBook.

There are two ways to test, and they complement each other:

| | Where | Good for |
|---|---|---|
| **CI** ([test.yml](.github/workflows/test.yml)) | GitHub's fresh `macos-latest` runners, on every push | The default run and every opt-in, without using your machine |
| **Tart** (this guide) | A VM on your own Mac | Trying a change before you push, watching the GUI, poking around afterwards, testing re-runs |

## Smoke checks: does each tool actually run?

Installing without a Homebrew error doesn't prove a tool works. Each install script ends with a few quick checks:

```bash
smoke jq 'jq --version'          # a command that must succeed
smoke_app slack Slack            # /Applications/Slack.app must exist
```

At the end of every run, `finished.sh` runs them (`scripts/helpers/smoke.sh`). Each check runs in a fresh zsh login shell, so it also catches a tool that installed but isn't on the `PATH` from `~/.zshenv` or `~/.zprofile`. A failure prints `Smoke check failed: <name> (<command>)`:

- **On a user's Mac** it's just reported, and setup carries on.
- **In CI and `test/tart.sh`**, [check-brew-log.sh](.github/scripts/check-brew-log.sh) treats it like a Homebrew error and fails the run. CI runs each opt-in's checks right after that opt-in installs.

When you add an install, add a check for it (see CLAUDE.md).

## Checking for stale or broken packages

[check-staleness.sh](.github/scripts/check-staleness.sh) finds every `brew install` in the scripts and checks each package upstream, without installing anything:

- **Fails** if Homebrew has disabled or removed the package, since it won't install any more. This is what happened to `chromium` and `fly`.
- **Warns** if Homebrew has deprecated it, its GitHub repo is archived, or the repo hasn't had a commit in 180 days (`STALE_DAYS`). A warning means "take a look": some finished tools don't need updates.
- Lists packages that aren't on GitHub as `unknown`.

CI runs it on every push, every pull request and weekly. To run it locally, you need a GitHub token for the full list, because GitHub allows only 60 API calls an hour without one:

```bash
GITHUB_TOKEN=$(gh auth token) .github/scripts/check-staleness.sh
```

Or check just a few packages without a token:

```bash
.github/scripts/check-staleness.sh git-duet/tap/git-duet dockutil
```

## Requirements

- A Mac with **Apple Silicon** (M1 or later). Tart uses Apple's Virtualization framework, which only runs macOS guests on Apple Silicon.
- **About 60 GB of free disk space**: about 25–30 GB for the cached macOS image, plus the VM's disk as `setup.sh` fills it up. VM disks are sparse, so they only use what's actually written.
- **8 GB of RAM to spare** while a VM runs (you can change this; see [Sizing the VM](#sizing-the-vm)).
- The VM's macOS can't be **newer** than your Mac's. The default image is Sequoia (macOS 15); see [Choosing an image](#choosing-an-image).
- Tart's license is free for personal workstations. Check [its terms](https://tart.run/licensing/) before using it on shared company servers.

## Quick start

Tart's Homebrew formula moved from `cirruslabs/cli` to `openai/tools` (Cirrus Labs, its maker, joined OpenAI). Newer Homebrew versions also ask you to trust a third-party tap before installing from it. Trusting just these two formulas is enough:

```bash
brew tap openai/tools
```

```bash
brew trust --formula openai/tools/tart && brew trust --formula openai/tools/softnet
```

```bash
brew install openai/tools/tart
```

If that fails with *"softnet: This formula does not run on macOS versions older than Tahoe"*, install Tart without softnet. Tart only needs softnet for its optional `--net-softnet` networking, which this guide doesn't use:

```bash
brew install --ignore-dependencies openai/tools/tart
```

One-time setup: download the image and make a clean base VM.

```bash
./test/tart.sh base
```

Run the default install in a fresh VM:

```bash
./test/tart.sh run
```

Or include opt-ins, just like `setup.sh`:

```bash
./test/tart.sh run java docker-cli concourse
```

A VM window opens with `setup.sh` running in Terminal on the VM's screen, so you can watch apps appear. The same output streams into your own terminal over SSH. With `HEADLESS=1` there's no window, and `setup.sh` runs over SSH only. At the end you get:

- `setup.sh`'s exit code
- a copy of the log in `test/logs/setup-<timestamp>.log` (ignored by git)
- the same Homebrew-error check CI uses ([check-brew-log.sh](.github/scripts/check-brew-log.sh)). It catches failed installs that `set +e` would otherwise hide, such as a disabled cask.

`./test/tart.sh run` exits non-zero when either `setup.sh` failed or the log contains Homebrew errors, so you can also use it in your own scripts.

## What `test/tart.sh` does

[test/tart.sh](test/tart.sh) wraps the Tart commands, so you don't have to remember them.

| Command | What it does |
|---|---|
| `base` | **Once.** Clones the macOS image into a VM called `ws-base`, sizes it, puts an SSH key in it (logging in once with the image's default password, `admin`, for you) and shuts it down. Never runs `setup.sh` in it, so it stays a clean Mac. |
| `run [opt-ins…]` | Deletes any old `ws-test`, clones a new one from `ws-base` (copy-on-write, takes seconds), boots it, copies your working tree in and runs `./setup.sh [opt-ins…]`. Then runs the [shell check](#what-the-checks-catch). Leaves the VM running for you to look at. |
| `rerun [opt-ins…]` | Copies your working tree into the **existing** `ws-test` again and re-runs `setup.sh`. With the same opt-ins as the last run, it also fails if the second run changed any dotfiles (the [re-run check](#what-the-checks-catch)). Use it to try a fix without starting over. |
| `run-all [opt-ins…]` | **The full test**, with no window. See [Testing everything](#testing-everything-run-all). |
| `ssh` | Opens a shell in `ws-test` (boots it if needed). |
| `stop` | Shuts down `ws-test` but keeps it. |
| `clean` | Deletes `ws-test`. |
| `clean-all` | Deletes all the test VMs (`ws-test`, `ws-defaults`, `ws-opt-in`) and `ws-base`, and clears Tart's image cache, to free the disk space. |

A few things it handles for you:

- **It copies your working tree, uncommitted changes included**, to `~/workstation-setup` in the VM using `rsync` (skipping `.git`). You don't need to commit or push to test.
- **It doesn't send analytics.** Test runs always set `SKIP_ANALYTICS=1`, so no test events reach PostHog and Homebrew's analytics stay off.
- **It skips the optional-step prompts** at the end (`SKIP_POST_INSTALL=1`), so a run doesn't stop to wait for you. To try the prompts, run `SKIP_POST_INSTALL=0 ./test/tart.sh run`. The steps are still saved to `~/workstation-post-install.sh` in the VM either way.
- **It uses its own SSH key** (`~/.ssh/tart_workstation_setup`) rather than yours. `base` installs it in `ws-base`, so every clone accepts it.
- **sudo:** `setup.sh` starts with `sudo true`. The Cirrus Labs images usually give `admin` passwordless sudo, and `base` tells you whether yours does. If `setup.sh` ever asks for a password, it's `admin`.

## Testing everything (`run-all`)

```bash
./test/tart.sh run-all
```

Or just some opt-ins:

```bash
./test/tart.sh run-all java node modern-cli
```

1. **The defaults, twice, on a fresh Mac.** `setup.sh` runs on a new clone of `ws-base`. Then every optional step is answered "yes" and run, and the shell check runs. Then `setup.sh` runs a second time, followed by the re-run check and the shell check again.
2. **Each opt-in on its own.** The set-up VM is saved as `ws-defaults`. Every opt-in then gets its own fresh clone of it, so opt-ins can't interfere with each other (git-duet and git-mob, or the container runtimes, which each install their own `docker`). In each clone, the opt-in is installed twice, the way `setup.sh` sources it. Then come its smoke checks, the re-run check, its optional steps answered "yes" (with their checks), and the shell check. The clone is deleted afterwards.

**Container engines can't start in the test VM.** Colima, Podman, Docker Desktop, OrbStack and Rancher Desktop run containers inside a Linux VM, and macOS VMs can't run VMs of their own (Apple only allows nested virtualization for Linux guests). `run-all` still tests that they install, their CLIs run and their config survives a re-run, but their "start the VM" steps can't work there. Those steps are queued with `POST_INSTALL_NEEDS_VM=1`, so test runs skip them (`WS_SKIP_VM_STEPS=1`) and print `[skipped: this Mac can't run VMs]`. Users are asked as usual.

You get one line per opt-in as it goes, a summary at the end, and a log per opt-in in `test/logs/run-all-<timestamp>/`. Next to each log, `<name>.log.check` lists exactly what failed.

**A full run takes about an hour and a half,** mostly downloads. The first recorded run took 93 minutes on an Apple Silicon MacBook: 7 for the defaults, then about 2 per opt-in. The slowest was `java`, at 9 minutes (Temurin plus IntelliJ IDEA), and the JetBrains IDEs are several GB each. Times depend on your Mac and your connection. `run-all` prints an estimate when it starts, worked out from earlier runs, and shows each opt-in's time as it goes. It's meant to run in the background, for example before a release. Use `run` or `run-all <name>` while you're working on something. To see an estimate without running anything:

```bash
./test/coverage.sh estimate java spring-boot
```

## Tracking coverage over time

[test/coverage.sh](test/coverage.sh) keeps score, so you can see whether the tests are getting better or worse:

```bash
./test/coverage.sh static
```

```bash
./test/coverage.sh report
```

- **`static`** reads the scripts, without a VM. It shows how many packages, opt-ins and post-install steps have a check, and lists the packages that don't.
- **`record`** runs automatically at the end of every full `run-all`. It adds one line to [test/coverage-history.jsonl](test/coverage-history.jsonl): the date, the commit, the macOS version tested, the static numbers, pass or fail for the defaults and each opt-in, with which checks failed, and how many seconds each part took (`run-all` writes these to `durations` in the log folder). A `run-all` of just some opt-ins isn't recorded, so runs stay comparable; set `RECORD=1` to record one anyway.
- **`estimate [opt-ins…]`** says how long a `run-all` should take, from the average times of earlier full runs: all opt-ins, or just the ones you name. An opt-in with no times yet counts as a typical one.
- **`report`** shows the last runs as a table, with how long each took and the average, then what changed since the previous run: **regressions** (something that passed now fails), fixes, and opt-ins that are new or weren't tested. It exits 1 on a regression, so it can gate a release.

**The history file is committed, and this repo is public**, so it holds only information that's already public: opt-in names, check labels from the scripts, counts, run times in seconds, the commit hash, the date and the VM's macOS version. It never contains paths, user or host names, IP addresses, log text, or anything about the machine that ran the tests. Failures are stored as a kind plus a label (`smoke:gradle`, `rerun:.zshenv`, `shell`), and any label that isn't a plain name is dropped. The full logs stay in `test/logs/`, which git ignores.

## What the checks catch

Every check prints a line starting `<Kind> check failed:`, and [check-brew-log.sh](.github/scripts/check-brew-log.sh) fails the run on any of them, as well as on Homebrew `Error:` lines.

| Check | What it does | Catches |
|---|---|---|
| **Smoke** | Each install's `smoke` and `smoke_app` checks (see above), plus the `CHECK` of each optional step that was answered "yes" | Tools that installed but don't run or aren't on the PATH; optional steps that didn't work |
| **Install** | The opt-in script exited with an error (`run-all`) | An unguarded failing command under `set -e` |
| **Re-run** | Saves `~/.zshenv`, `~/.zprofile`, `~/.zshrc`, `~/.zlogin`, `~/.bash_profile`, `~/.bashrc` and `~/.gitconfig`, runs again, and fails on any difference | Lines duplicated by `echo >>` instead of `append_once`, and config that's overwritten every run |
| **Shell** | Starts zsh the way Terminal, iTerm2 and Ghostty do (login and interactive, in a real terminal) and fails if it prints anything | A broken `~/.zshrc` or `~/.zshenv`: a hook for a tool that isn't on the PATH, a typo, an Oh My Zsh warning |

The checks run inside the VM from [test/vm-checks.sh](test/vm-checks.sh). You can also run them by hand there, for example `bash ~/workstation-setup/test/vm-checks.sh shell` from `./test/tart.sh ssh`.

### What's still not covered

- **Container engines running containers.** Colima, Podman, Docker Desktop, OrbStack and Rancher Desktop are installed and their CLIs checked, but they can't start their Linux VMs in a macOS VM. Test that part on a real Mac.
- **Whether tools behave correctly** beyond starting up. The checks prove `java -version` runs, not that your project builds.
- **A Mac that already has your dotfiles.** The VM always starts clean, so overwriting existing config isn't tested.
- **Other macOS versions and Intel Macs.** The VM can't run a newer macOS than its host, and it's Apple Silicon only.
- **macOS settings taking effect,** such as key repeat, which needs a reboot.
- **Analytics.** Test runs never send reporting, so the opted-in reporting path isn't exercised.

## Typical workflows

**Check a change before pushing**

```bash
./test/tart.sh run modern-cli
```

**Debug a failure.** Stay in the same VM, fix the script on your Mac, then copy it in and run again:

```bash
./test/tart.sh rerun modern-cli
```

```bash
./test/tart.sh ssh
```

In the VM you might run `brew info <cask>`, `cat ~/.zshrc`, `cat ~/workstation-post-install.sh` or `less ~/setup.log`.

**Check that re-running works.** Run once, then run again in the same VM and compare the dotfiles:

```bash
./test/tart.sh run && ./test/tart.sh rerun
```

**Run without a window**, for example in another terminal while you work:

```bash
HEADLESS=1 ./test/tart.sh run
```

**Finish up**

```bash
./test/tart.sh clean
```

## Doing it by hand

This is what the script does, in case you want to drive Tart yourself:

```bash
tart clone ghcr.io/cirruslabs/macos-sequoia-vanilla:latest ws-base
tart set ws-base --disk-size 100 --cpu 4 --memory 8192
tart clone ws-base ws-test
tart run ws-test &            # add --no-graphics to skip the window
ssh admin@"$(tart ip --wait 180 ws-test)"   # password: admin
tart stop ws-test && tart delete ws-test
```

To get the repo into a VM without SSH, share a folder when you boot it. It shows up in the VM under `/Volumes/My Shared Files/`:

```bash
tart run ws-test --dir=workstation-setup:"$PWD"
```

Copying is safer than sharing, though: a shared folder lets the VM write to your real checkout.

## Tips

### Images download once

The first `tart clone` of an image downloads it into Tart's cache (`~/.tart/cache/OCIs/`, or under `$TART_HOME` if you set it). After that, cloning `ws-base` or the cached image doesn't download anything, and each clone starts out using almost no disk. Tart only downloads again when you rebuild from the registry image after Cirrus Labs has published a newer one. To control that, pin a version tag instead of `:latest` (see the [image tags](https://github.com/orgs/cirruslabs/packages?q=macos)).

### Choosing an image

Pick one with `TART_IMAGE` when you build the base:

```bash
TART_IMAGE=ghcr.io/cirruslabs/macos-sequoia-base:latest ./test/tart.sh base
```

- **`macos-<name>-vanilla`** (the default) is a clean macOS with no Homebrew. It's the closest to a new MacBook, so it tests the Homebrew install too.
- **`macos-<name>-base`** already has Homebrew and some common tools. Runs are a little faster, but `homebrew.sh` takes its "already installed" path.
- Use a newer macOS (for example `macos-tahoe-vanilla`) only if your Mac already runs that version or newer.

To switch images, run `./test/tart.sh clean-all` and then `base` again.

### Sizing the VM

`base` gives `ws-base` a 100 GB disk, 4 CPUs and 8 GB of memory. To change that, rebuild it with `clean-all`, then:

```bash
VM_DISK_GB=120 VM_CPU=6 VM_MEMORY_MB=12288 ./test/tart.sh base
```

The disk can only grow, never shrink. You can also resize an existing VM with `tart set <vm> --disk-size <GB>`.

### Speed

- A default run took about 7 minutes in the recorded runs, almost all of it downloads (`./test/coverage.sh estimate` has the current average). Testing a single opt-in is still a full run, because `setup.sh` always installs the defaults first.
- To skip that repeated wait, keep a "defaults already installed" VM: after a successful `run`, stop `ws-test` and run `tart clone ws-test ws-defaults`. Next time, run `tart clone ws-defaults ws-test` and use `rerun <opt-in>`. This tests on a machine that has been set up before, though, not a fresh one, so do a full `run` before you push.

### Disk space

```bash
tart list
```

```bash
./test/tart.sh clean-all
```

`tart list` shows your VMs and cached images with their sizes. `clean-all` deletes both VMs and clears the image cache.

## Troubleshooting

| Problem | Fix |
|---|---|
| `tart isn't installed` | See [Quick start](#quick-start) for the install commands. |
| `No ws-base VM yet` | Run `./test/tart.sh base` first. |
| `ws-base already exists` when running `base` | It's already built. To rebuild it, run `tart delete ws-base` (this keeps the downloaded image). `clean-all` also deletes the image, so the next `base` downloads it again. |
| `macOS is blocking this app from reaching the VM`, or `ping` to the VM says *No route to host* | That's macOS's Local Network privacy setting. In **System Settings → Privacy & Security → Local Network**, turn on the app you're running the script from (Terminal, iTerm2, Ghostty, Claude…). Restart that app if it doesn't take effect, then `tart delete ws-base` (if `base` stopped halfway) and run the command again. |
| `didn't get an IP address` / `SSH never came up` | Look at the VM window (or run without `HEADLESS=1`) to see whether macOS finished booting. Then try again. |
| Asked for a password during `base` | Type `admin`. That's the password the image ships with, and it's only needed once to install the SSH key. |
| `setup.sh` asks for a password | The image doesn't have passwordless sudo. Type `admin`. |
| The VM won't start: "the requested macOS version is not supported" | The image is newer than your Mac's macOS. Use an older image (see [Choosing an image](#choosing-an-image)). |
| `Error:` lines in the check at the end | A Homebrew install failed. `set +e` kept the run going, but CI would fail too. Look up the package with `brew info <name>`. Disabled casks show a "Disabled because…" line. |
| Running out of disk | `./test/tart.sh clean-all`, and look at `tart list` for other VMs. |
