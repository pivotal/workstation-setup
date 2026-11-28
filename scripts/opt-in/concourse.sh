echo
echo "Concourse CI/CD tooling"

# The Homebrew 'fly' cask has been disabled. fly must match your Concourse
# server's version anyway, so download it from your Concourse instance
# (link in the bottom-right of the web UI), then keep it current with:
#   fly -t <target> sync
echo "Download the fly CLI from your Concourse web UI, then run: fly -t <target> sync"
