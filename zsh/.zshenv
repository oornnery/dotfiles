# ~/.zshenv
# Read by EVERY zsh, scripts included, so keep it tiny. The environment itself
# is shared with bash in ~/.config/shell/env.sh.

typeset -U path PATH   # no duplicates in PATH

if [[ -r ${XDG_CONFIG_HOME:-$HOME/.config}/shell/env.sh ]]; then
    source "${XDG_CONFIG_HOME:-$HOME/.config}/shell/env.sh"
fi
