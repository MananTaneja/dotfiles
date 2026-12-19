export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

# Homebrew Path
export PATH=/usr/local/bin:/usr/local/bin:/System/Cryptexes/App/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/opt/homebrew/bin

# Go
export GOPATH="$HOME/go"
export PATH=$PATH:$GOPATH/bin

# Spaceship prompt
source "/opt/homebrew/opt/spaceship/spaceship.zsh"

# fnm
eval "$(fnm env --use-on-cd)"

# Yarn
export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# alias 
# naviagation
alias dev="cd ~/Developer"
alias lg="lazygit"

# github
alias gmerge="gh pr merge --delete-branch --merge"

# brew
alias brewUp="brew update; brew upgrade -y; brew cleanup"

alias oc="opencode"

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

# Set editor 
export EDITOR="nvim"


# Command autocomplete
autoload -Uz compinit && compinit

# Enable case-insensitive completion and menu selection (cycles through options on Tab)
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# AWS CLI v2 user-local install
export PATH="$HOME/.local/bin:$PATH"

# Hermes project-scoped home (migrated 2026-12-19)
export HERMES_HOME="$HOME/Developer/hermes/.hermes"
