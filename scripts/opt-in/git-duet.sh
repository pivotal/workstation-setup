echo
echo "Installing git-duet for pair-programming commit attribution"

# Don't stop if git-duet fails
set +e

# git-duet and git-mob both ship a `git-solo` command, so Homebrew can only link one of them.
if brew list --formula git-mob >/dev/null 2>&1; then
  echo "Skipping git-duet: git-mob is installed, and the two can't be installed together."
  echo "To switch to git-duet: brew uninstall git-mob && ./setup.sh git-duet"
else
  # git-duet lives in its own tap. Newer Homebrew refuses third-party tap formulas until
  # they're trusted; asking for this opt-in is the user's go-ahead to trust this one formula.
  brew tap git-duet/tap
  if brew trust --help >/dev/null 2>&1; then
    brew trust --formula git-duet/tap/git-duet
  fi
  brew install git-duet/tap/git-duet

  append_once 'export GIT_DUET_GLOBAL=true' ~/.zshenv              # use git-duet in every repo
  append_once 'export GIT_DUET_CO_AUTHORED_BY=1' ~/.zshenv         # record pairs as Co-Authored-By trailers
  append_once 'export GIT_DUET_ROTATE_AUTHOR=true' ~/.zshenv       # rotate the author between commits
  append_once 'export GIT_DUET_SET_GIT_USER_CONFIG=1' ~/.zshenv    # so plain git commit works too

  echo "Putting a sample authors file in ~/.git-authors if it isn't already there"
  cp -n "${MY_DIR}/files/.git-authors" ~/.git-authors 2>/dev/null

  # Checked at the end of the run (scripts/helpers/smoke.sh)
  smoke git-duet 'git duet -h'
fi

set -e
