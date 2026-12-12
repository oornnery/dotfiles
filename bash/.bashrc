# ~/.bashrc
# Interactive bash. Mirrors ~/.zshrc: aliases, functions and tool integrations
# are shared in ~/.config/shell/. Readline keys: ~/.inputrc.
case $- in *i*) ;; *) return ;; esac

SHELL_DIR=${XDG_CONFIG_HOME:-$HOME/.config}/shell
[ -r "$SHELL_DIR/env.sh" ] && . "$SHELL_DIR/env.sh"

# --- History ----------------------------------------------------------------
HISTFILE=$HOME/.bash_history
HISTSIZE=50000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T '
shopt -s histappend cmdhist

# --- Behaviour --------------------------------------------------------------
shopt -s checkwinsize autocd cdspell dirspell globstar extglob
stty -ixon 2>/dev/null   # free Ctrl-S and Ctrl-Q

# --- Completion -------------------------------------------------------------
[ -r /usr/share/bash-completion/bash_completion ] && . /usr/share/bash-completion/bash_completion

# bash-preexec gives bash the hooks zsh has; atuin and starship use them.
[ -r /usr/share/bash-preexec/bash-preexec.sh ] && . /usr/share/bash-preexec/bash-preexec.sh

# Ctrl-X Ctrl-R: pick a pet snippet and put it on the line, without running it
pet-select() {
    READLINE_LINE=$(pet search --query "$READLINE_LINE")
    READLINE_POINT=${#READLINE_LINE}
}
bind -x '"\C-x\C-r": pet-select'

# Alt-e yazi, Alt-g lazygit, as in Zellij (there it takes them first). The line
# you were typing stays; after yazi the prompt shows the new folder on Enter.
bind -x '"\ee": y'
bind -x '"\eg": lazygit'
# Alt-/ searches the docs, Alt-? opens their Shell page (keys, aliases...).
bind -x '"\e/": docs'
bind -x '"\e?": keys'
bind -x '"\eu": dots tui'   # Alt-u: open a terminal app

# dots: its commands, then the themes, the reloads or the install steps.
_dots() {
    local words
    if [ "$COMP_CWORD" = 1 ]; then
        words=$(command dots --commands | cut -d: -f1)
    else
        case ${COMP_WORDS[1]} in
            theme)     words=$(theme --words "${COMP_WORDS[@]:2:COMP_CWORD-2}") ;;
            reload)    words=$(command dots reload --list | cut -d: -f1) ;;
            install)   words='packages links folders browser theme vicinae shell services' ;;
            help)      words=$(command dots --commands | cut -d: -f1) ;;
            *) return ;;
        esac
    fi
    mapfile -t COMPREPLY < <(compgen -W "$words" -- "${COMP_WORDS[COMP_CWORD]}")
}
complete -F _dots dots
_theme() {
    mapfile -t COMPREPLY < <(compgen -W "$(theme --words "${COMP_WORDS[@]:1:COMP_CWORD-1}")" -- "${COMP_WORDS[COMP_CWORD]}")
}
complete -F _theme theme

# --- Shared with zsh --------------------------------------------------------
for file in "$SHELL_DIR"/{aliases,functions,tools}.sh "$SHELL_DIR"/local.sh; do
    # shellcheck source=/dev/null
    [ -r "$file" ] && . "$file"
done
unset file
