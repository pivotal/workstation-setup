echo
echo "Installing git-mob for pair and mob programming commit attribution"

# Don't stop if git-mob fails
set +e

# git-mob and git-duet both ship a `git-solo` command, so Homebrew can only link one of them.
if brew list --formula git-duet >/dev/null 2>&1; then
  echo "Skipping git-mob: git-duet is installed, and the two can't be installed together."
  echo "To switch to git-mob: brew uninstall git-duet && ./setup.sh git-mob"
else
  brew install git-mob

  echo "Putting a sample co-authors file in ~/.git-coauthors if it isn't already there"
  cp -n "${MY_DIR}/files/.git-coauthors" ~/.git-coauthors 2>/dev/null

  # Checked at the end of the run (scripts/helpers/smoke.sh)
  smoke git-mob 'git mob --version'
fi

set -e
