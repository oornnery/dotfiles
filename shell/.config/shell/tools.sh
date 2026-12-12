# ~/.config/shell/tools.sh
# Tool integrations shared by zsh and bash. Each one is skipped when the tool is
# not installed. Sourced last by ~/.zshrc and ~/.bashrc.

if [ -n "${ZSH_VERSION:-}" ]; then _sh=zsh; else _sh=bash; fi
_has() { command -v "$1" >/dev/null 2>&1; }

# fzf: Ctrl-R history (atuin takes it below), Ctrl-T files, Alt-C folders, ** completion
if _has fzf; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --info=inline'
    # The colors and the boxes: a file `theme` writes, which fzf reads at every
    # start, so a new theme shows at once (the terminal's 16, the line under the
    # cursor in the theme's own colors, round or square boxes).
    if [ -r "${XDG_STATE_HOME:-$HOME/.local/state}/theme/fzf.opts" ]; then
        export FZF_DEFAULT_OPTS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/theme/fzf.opts"
    fi
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
    export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"
    eval "$(fzf --"$_sh")"
fi

# Tool versions per project (node, python...): mise
_has mise && eval "$(mise activate "$_sh")"

# lazygit: its config, then the corners `theme interface shape` chose (the later file wins)
if [ -r "${XDG_STATE_HOME:-$HOME/.local/state}/theme/lazygit.yml" ]; then
    export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml,${XDG_STATE_HOME:-$HOME/.local/state}/theme/lazygit.yml"
fi

# Zellij: its config.kdl with the corners `theme interface shape` chose (theme writes the copy)
if [ -r "${XDG_STATE_HOME:-$HOME/.local/state}/theme/zellij-config.kdl" ]; then
    export ZELLIJ_CONFIG_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/theme/zellij-config.kdl"
fi

# Per-folder environments (.envrc)
_has direnv && eval "$(direnv hook "$_sh")"

# History search on Ctrl-R. Up/Down stay a plain prefix search.
# In bash, atuin needs bash-preexec, which ~/.bashrc loads first.
_has atuin && eval "$(atuin init "$_sh" --disable-up-arrow)"

# Fix the last failed command: fuck
_has pay-respects && eval "$(pay-respects "$_sh" --alias fuck --nocnf)"

# Prompt: ~/.config/starship.toml. At its right, in zsh, the keys to remember
# (DOTS_PROMPT_KEYS replaces the text, empty hides it); not in Zellij, which
# shows keys of its own.
if [ -n "${ZELLIJ:-}" ]; then export DOTS_PROMPT_KEYS=; fi
_has starship && eval "$(starship init "$_sh")"

# Smarter cd (z, zi). Keep last: in bash it hooks PROMPT_COMMAND.
_has zoxide && eval "$(zoxide init "$_sh")"

# The terminal of the Claude desktop app has colors of its own: it takes the
# theme's here (Alacritty reads them from its config).
if [ "${TERM_PROGRAM:-}" = claude-desktop ] && _has theme; then
    theme --palette "$(cat "${XDG_STATE_HOME:-$HOME/.local/state}/theme/name" 2>/dev/null || echo catppuccin)"
fi

# Once per terminal: fastfetch, one line with the pending updates (the `update`
# script) and one with the keys to remember. Nested shells (zellij panes,
# `exec zsh`) inherit the flag and stay quiet.
if [ -z "${WELCOME_SHOWN:-}" ]; then
    export WELCOME_SHOWN=1
    _has fastfetch && fastfetch
    _has update && update motd
    printf '\033[2m%s\033[0m\n' ' dots menu · Alt+/ docs · Alt+? keys · Alt+U apps · Alt+E yazi · Alt+G lazygit'
fi

unset _sh
