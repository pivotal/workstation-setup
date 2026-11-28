echo
echo "Installing common Kubernetes tooling"

brew install kubectl
# Shell completion (compinit must run before kubectl's completion is loaded)
append_once 'autoload -Uz compinit && compinit' ~/.zshrc
append_once 'source <(kubectl completion zsh)' ~/.zshrc
append_once 'alias k=kubectl' ~/.zshrc
