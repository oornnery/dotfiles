# ~/.config/shell/aliases.sh
# Aliases shared by zsh and bash.

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias c='clear'

# Ask before overwriting
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -I'
alias mkdir='mkdir -pv'

# Let aliases expand after sudo (sudo ll)
alias sudo='sudo '

# Listing
alias ls='eza --group-directories-first'
alias ll='eza -lah --group-directories-first --git'
alias la='eza -a --group-directories-first'
alias lt='eza --tree --level=2 --group-directories-first'

# Output
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias df='df -h'
alias du='du -h'
alias free='free -h'
alias ip='ip -c'
alias b='bat'

# Editors
alias hx='helix'
alias v='nvim'

# Git
alias g='git'
alias gs='git status --short --branch'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit'
alias gca='git commit --amend'
alias gco='git checkout'
alias gcm='git commit -m'
alias gsw='git switch'
alias gb='git branch'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gp='git push'
alias gpl='git pull --ff-only'
alias lg='lazygit'

# Docker
alias d='docker'
alias dc='docker compose'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcl='docker compose logs -f --tail=100'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias ld='lazydocker'

# Python
alias py='python3'
alias uvr='uv run'
alias va='source .venv/bin/activate'

# Snippets: snip runs one, Ctrl-X Ctrl-R puts one on the line
alias snip='pet exec'

# Tokens used (ccusage): cu, cu blocks --live, cu session
alias cu='ccusage'

# Network
alias ports='ss -tulpn'
alias myip='curl -s https://ifconfig.me; echo'

# Reload the current shell
reload() { exec "${ZSH_VERSION:+zsh}${BASH_VERSION:+bash}"; }
