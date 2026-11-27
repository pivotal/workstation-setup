echo
echo "Concourse fly CLI"

# Homebrew disabled the `fly` cask on 2026-09-01 (it fails the Gatekeeper check) and there
# is no formula. fly must match your Concourse server's version anyway, so get it from the
# server rather than from brew.
echo "fly isn't installed by this script. To get the version that matches your Concourse:"
echo "  1. Download fly for macOS from your Concourse web UI (bottom-right of the home page)"
echo "     and put it on your PATH, e.g. install -m 0755 ~/Downloads/fly \"\$(brew --prefix)/bin/fly\""
echo "     (run xattr -d com.apple.quarantine on it first if macOS blocks it)"
echo "  2. Log in, then keep it in step with the server: fly -t <target> sync"
