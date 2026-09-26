echo
echo "Installing common Kubernetes tooling"

brew install kubectl

# Additional common Kubernetes tooling (independent; don't stop if one fails)
set +e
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

echo 'source <(kubectl completion zsh)' >>~/.zshrc
echo 'alias k=kubectl' >>~/.zshrc
echo 'complete -F __start_kubectl k' >>~/.zshrc
echo 'autoload -Uz compinit' >>~/.zshrc
echo 'compinit' >>~/.zshrc