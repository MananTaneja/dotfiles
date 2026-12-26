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
# Disable async prompt rendering: starting several restored tmux panes at once
# spawns enough async zsh/cat workers to hit macOS's per-user process limit,
# which aborts tmux-resurrect restore and leaves its "Restoring..." spinner orphaned.
export SPACESHIP_PROMPT_ASYNC=false
source "/opt/homebrew/opt/spaceship/spaceship.zsh"

# fnm
eval "$(fnm env --use-on-cd)"

# Yarn
export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# alias 
# naviagation
alias dev="cd ~/Developer"
alias lg="lazygit"

# Bare `tmux` attaches to an existing session if one exists, otherwise starts
# a new session (tmux-continuum restores the last snapshot on server start).
# Arguments pass through unchanged, e.g. `tmux ls`, `tmux kill-server`.
tmux() {
    if [ $# -eq 0 ] && [ -z "$TMUX" ]; then
        if command tmux list-sessions >/dev/null 2>&1; then
            command tmux attach-session
        else
            command tmux new-session
        fi
    else
        command tmux "$@"
    fi
}

# github
alias gmerge="gh pr merge --delete-branch --merge"

# brew
alias brewUp="brew update; brew upgrade -y; brew cleanup"

alias oc="opencode"

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)

# Set editor 
export EDITOR="nvim"

# Blocking and unblocking functions
block_zen() {
    local policy_dir="/Applications/Zen.app/Contents/Resources/distribution"
    local policy_file="$policy_dir/policies.json"
    
    sudo mkdir -p "$policy_dir"
    
    # Build JSON array of *://*.domain/* patterns from ~/.blocked_sites.txt
    local patterns=""
    while read -r domain; do
        [ -z "$domain" ] && continue
        patterns+="\"*://*.$domain/*\","
    done < /Users/manan/Developer/site-blocking/blocked-sites.txt
    patterns="${patterns%,}" # strip trailing comma

    sudo tee "$policy_file" > /dev/null << JSON
{
  "policies": {
    "WebsiteFilter": {
      "Block": [$patterns]
    }
  }
}
JSON
    echo "Zen blocklist updated. Restart Zen (Cmd+Q) to apply."
}

# Remove the Zen Browser blocklist
unblock_zen() {
    sudo rm -f "/Applications/Zen.app/Contents/Resources/distribution/policies.json"
    echo "Zen blocklist removed. Restart Zen (Cmd+Q) to apply."
}

# Command autocomplete
autoload -Uz compinit && compinit

# Enable case-insensitive completion and menu selection (cycles through options on Tab)
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# AWS CLI v2 user-local install
export PATH="$HOME/.local/bin:$PATH"
