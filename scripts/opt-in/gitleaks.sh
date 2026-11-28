echo
echo "Installing gitleaks to catch secrets before they're committed"

# Don't stop if gitleaks fails
set +e
brew install gitleaks

# Optional global pre-commit hook: put the hooks in place now, but only switch them on
# (git's global core.hooksPath) if the user says yes at the end of the run, since it
# applies to every repository on the machine.
HOOKS_DIR=~/.config/git/gitleaks-hooks
mkdir -p "$HOOKS_DIR"
install -m 755 "${MY_DIR}/files/gitleaks-hooks/hook" "$HOOKS_DIR/hook"
for name in applypatch-msg pre-applypatch post-applypatch pre-commit pre-merge-commit \
            prepare-commit-msg commit-msg post-commit pre-rebase post-checkout post-merge \
            pre-push post-rewrite pre-auto-gc; do
  ln -sf hook "$HOOKS_DIR/$name"
done

current_hooks_path=$(git config --global core.hooksPath)
if [ -z "$current_hooks_path" ] || [ "$current_hooks_path" = "$HOOKS_DIR" ]; then
  post_install "Scan every commit for secrets with gitleaks (a global pre-commit hook; repos' own hooks still run)?" \
    "git config --global core.hooksPath ~/.config/git/gitleaks-hooks" \
    "git config --global core.hooksPath | grep -q gitleaks-hooks"
else
  echo "git's global core.hooksPath is already set to $current_hooks_path, so leaving it alone."
  echo "To scan commits, add this line to the pre-commit hook there:"
  echo "  gitleaks git --pre-commit --staged --redact --verbose"
fi
set -e

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke gitleaks 'gitleaks version'
