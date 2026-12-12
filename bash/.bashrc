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
bind -x '"\e?": docs "^Shell"'

# --- Shared with zsh --------------------------------------------------------
for file in "$SHELL_DIR"/{aliases,functions,tools}.sh "$SHELL_DIR"/local.sh; do
    # shellcheck source=/dev/null
    [ -r "$file" ] && . "$file"
done
unset file
