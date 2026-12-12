# ~/.zshrc
# Interactive zsh. The environment comes from ~/.zshenv; aliases, functions and
# tool integrations are shared with bash in ~/.config/shell/.
[[ -o interactive ]] || return

SHELL_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/shell

# --- History ----------------------------------------------------------------
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS
setopt HIST_FIND_NO_DUPS HIST_VERIFY EXTENDED_HISTORY

# --- Behaviour --------------------------------------------------------------
# EXTENDED_GLOB stays off on purpose: it breaks `git show HEAD^`.
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS COMPLETE_IN_WORD NO_BEEP TRANSIENT_RPROMPT
WORDCHARS=${WORDCHARS//\//}   # Ctrl-W stops at "/"

# --- Completion -------------------------------------------------------------
# zsh-completions (pacman) adds its files to the default fpath.
mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
zstyle ':completion:*' menu no                      # fzf-tab shows the menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/compcache"
zstyle ':completion:*' rehash true                  # see new commands at once
zstyle ':completion:*:descriptions' format '[%d]'   # fzf-tab groups by these
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' fzf-pad 4
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'

# --- Plugins: antidote, list in ~/.zsh_plugins.txt --------------------------
# It clones the plugins once, then loads a static file it keeps in sync.
if [[ -r /usr/share/zsh-antidote/antidote.zsh ]]; then
    source /usr/share/zsh-antidote/antidote.zsh
    antidote load
fi

# --- Keys -------------------------------------------------------------------
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search      # Up: history by what is typed
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search    # Down
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[1;5D' backward-word                 # Ctrl-Left
bindkey '^[[1;5C' forward-word                  # Ctrl-Right
bindkey '^[[H' beginning-of-line                # Home
bindkey '^[[F' end-of-line                      # End
bindkey '^[[3~' delete-char                     # Delete
bindkey '^[[3;5~' kill-word                     # Ctrl-Delete
bindkey '^X^E' edit-command-line                # edit the line in $EDITOR

# Ctrl-X Ctrl-R: pick a pet snippet and put it on the line, without running it
pet-select() {
    BUFFER=$(pet search --query "$LBUFFER")
    CURSOR=$#BUFFER
    zle redisplay
}
zle -N pet-select
bindkey '^X^R' pet-select

# Alt-e yazi, Alt-g lazygit: the keys Zellij has, for when it is not around (in
# Zellij they open floating panes and never get here). What you were typing is
# set aside and comes back; the leading space keeps the command out of history.
# Alt-/ searches the docs, Alt-? opens their Shell page (keys, aliases...).
typeset -gA _tool_keys=(tool-yazi ' y' tool-lazygit ' lazygit'
    tool-docs ' docs' tool-help ' keys' tool-tui ' dots tui')
_tool_key() { zle push-input; BUFFER=${_tool_keys[$WIDGET]}; zle accept-line; }
for _key in ${(k)_tool_keys}; do zle -N $_key _tool_key; done
unset _key
bindkey '^[e' tool-yazi
bindkey '^[g' tool-lazygit
bindkey '^[/' tool-docs
bindkey '^[?' tool-help
bindkey '^[u' tool-tui     # Alt-u: open a terminal app

# dots: its commands, then what each takes. theme says its own (theme --words).
_dots() {
    local -a items
    if (( CURRENT == 2 )); then
        items=(${(f)"$(command dots --commands)"}); _describe command items
    else
        case $words[2] in
            theme)   compadd -- ${(f)"$(theme --words ${words[3,CURRENT-1]})"} ;;
            reload)  items=(${(f)"$(command dots reload --list)"}); _describe reload items ;;
            install) compadd -- packages links folders browser theme vicinae shell services ;;
            help)    items=(${(f)"$(command dots --commands)"}); _describe command items ;;
        esac
    fi
}
compdef _dots dots
_theme() { compadd -- ${(f)"$(theme --words ${words[2,CURRENT-1]})"} }
compdef _theme theme

# --- Shared with bash -------------------------------------------------------
for file in "$SHELL_DIR"/{aliases,functions,tools}.sh "$SHELL_DIR"/local.sh(N); do
    source "$file"
done
unset file

# fzf's integration (tools.sh) takes Tab; give it back to fzf-tab.
(( $+functions[enable-fzf-tab] )) && enable-fzf-tab
