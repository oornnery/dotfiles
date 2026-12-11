# ~/.config/shell/env.sh
# Environment shared by zsh and bash. Sourced by ~/.zshenv and ~/.bashrc, so it
# runs in every shell, scripts included: no output and no slow commands here.

export LANG="${LANG:-en_US.UTF-8}"

# XDG base directories
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# PATH: a folder is added once, and only if it exists. The last one added comes
# first, so nested shells never pile up duplicates.
_path_add() {
    [ -d "$1" ] || return 0
    case ":$PATH:" in *":$1:"*) ;; *) PATH="$1:$PATH" ;; esac
}
_path_add "$HOME/.cargo/bin"
_path_add "$XDG_DATA_HOME/mise/shims"   # mise tools for editors and scripts too
_path_add "$HOME/.local/bin"
unset -f _path_add
export PATH

# Editor (Arch names the Helix binary `helix`)
export EDITOR=helix VISUAL=helix

# Pagers: man pages through bat, less keeps colors and quits on short output
export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT=-c
export LESS=-FRXi

# eza: icons on a terminal, none when piped
export EZA_ICONS_AUTO=1

# WSL: links open in the Windows browser (~/.local/bin/browser, the wsl package)
if [ -n "${WSL_DISTRO_NAME:-}" ] && [ -x "$HOME/.local/bin/browser" ]; then
    export BROWSER="$HOME/.local/bin/browser"
fi

# Private API keys, never in the repo: ~/.config/ai/env (chmod 600), one
# `export NAME=value` per line.
if [ -r "$XDG_CONFIG_HOME/ai/env" ]; then . "$XDG_CONFIG_HOME/ai/env"; fi
