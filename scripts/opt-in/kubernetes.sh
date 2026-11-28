echo
echo "Installing common Kubernetes tooling"

# Independent installs; don't stop if one fails
set +e
brew install kubectl
brew install helm       # package manager
brew install k9s        # terminal UI
brew install kubectx    # context switcher (also provides kubens)
brew install kustomize  # manifest templating
brew install stern      # multi-pod log tailing
set -e

# Shell completion
FILE=~/.zshrc
if [[ -f "$FILE" ]]; then
    echo "$FILE exists proceeding."
else 
    echo "$FILE does not exist, creating."
    touch $FILE
fi

append_once 'source <(kubectl completion zsh)' ~/.zshrc
append_once 'alias k=kubectl' ~/.zshrc
append_once 'complete -F __start_kubectl k' ~/.zshrc
append_once 'autoload -Uz compinit' ~/.zshrc
append_once 'compinit' ~/.zshrc

# Checked at the end of the run (scripts/helpers/smoke.sh)
smoke kubectl 'kubectl version --client'
smoke helm 'helm version'
smoke k9s 'k9s version'
smoke kubectx 'command -v kubectx kubens'
smoke kustomize 'kustomize version'
smoke stern 'stern --version'
