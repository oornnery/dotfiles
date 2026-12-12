# shellcheck shell=bash
# core.sh: what every script of the dots shares. A script loads it first:
#
#   # shellcheck source=/dev/null
#   . "${DOTS_LIB:-$HOME/.local/lib/dots}/core.sh"
#   dots_load ui apps          # then the parts it uses, from this folder
#
# The names shared between files are in capitals: DOTFILES, DOTS_LIB...

DOTFILES=${DOTFILES:-$HOME/dotfiles}
DOTS_LIB=${DOTS_LIB:-$HOME/.local/lib/dots}
# shellcheck disable=SC2034  # for the scripts that load this
DOTS_STATE=${XDG_STATE_HOME:-$HOME/.local/state}

dots_load() {  # dots_load <part>...: ui, apps, theme/render...
    local part
    for part; do
        # shellcheck source=/dev/null
        . "$DOTS_LIB/$part.sh"
    done
}

has() { command -v "$1" >/dev/null; }
# WSL sets WSL_DISTRO_NAME in what it starts; its kernel says microsoft.
is_wsl() { [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; }
desktop() { has hyprctl && ! is_wsl; }
die() { echo "${0##*/}: $*" >&2; exit 1; }

toml_get() {  # toml_get <file> <key> [default]: the value of its `key = "value"` line
    local value
    value=$(sed -nE "/^$2[[:space:]]*=/{s/^[^\"]*\"([^\"]*)\".*/\1/p;q}" "$1" 2>/dev/null) || true
    echo "${value:-${3:-}}"
}
