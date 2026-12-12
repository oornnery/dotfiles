# shellcheck shell=bash
# ui.sh: the one place that knows how to ask and to show. The scripts call the
# functions below; which program answers is chosen here, by DOTS_UI:
#
#   fzf       in a terminal (the default there)
#   walker    from a key, with no terminal, when Walker is the launcher
#             (`launcher use walker`): text only, no pictures
#   vicinae   from a key otherwise
#
# Another program takes over with a file ui/<name>.sh that defines _ui_pick and
# _ui_pick_many as ui/fzf.sh does. docs and keys are fzf screens of their own
# (binds, a reading pane), not lists: they stay fzf.
#
#   ui_pick <title> [--images DIR] [--preview CMD] [--at NAME] [--fzf ARGS...]
#       One line of stdin, its name on stdout; status 1 when none was picked.
#       A line "name<TAB>what it is" shows both, in columns, and gives the name.
#       --images  a picture of each, DIR/<name>: fzf draws it (chafa), Vicinae shows it
#       --preview what fzf shows beside the list; {} is the name
#       --at      start on that name
#       --fzf     the rest goes to fzf alone ({} is the name there too)
#   ui_pick_many <title> [--all]   the lines picked, of stdin; --all: all marked at first
#   ui_spin <title> <command>...   the command, with a spinner beside the title on a terminal
#   ui_markdown [--page] [file]    markdown (stdin without a file) in the theme's colors;
#                                  --page: in a pager, on a terminal
#   ui_notify [--replace KEY] [--time MS] [--icon NAME] <app> <title> [body]
#       KEY: one notification of that kind, each replacing the last

if [ -z "${DOTS_UI:-}" ]; then
    if [ -t 2 ]; then DOTS_UI=fzf   # fzf draws on stderr
    elif [ "$(cat "$DOTS_STATE/dotfiles/launcher" 2>/dev/null)" = walker ] && has walker; then DOTS_UI=walker
    else DOTS_UI=vicinae; fi
fi
# shellcheck source=/dev/null
. "$DOTS_LIB/ui/$DOTS_UI.sh"

ui_pick() {
    local title=$1 images='' preview='' at='' extra=()
    shift
    while [ $# -gt 0 ]; do
        case $1 in
            --images)  images=$2; shift 2 ;;
            --preview) preview=$2; shift 2 ;;
            --at)      at=$2; shift 2 ;;
            --fzf)     shift; extra=("$@"); break ;;
            *) echo "ui_pick: no option $1" >&2; return 2 ;;
        esac
    done
    _ui_table | _ui_pick "$title" "$images" "$preview" "$at" "${extra[@]}"
}

ui_pick_many() { _ui_pick_many "$@"; }

_ui_table() {  # "name<TAB>what" or "name" lines -> "shown<TAB>name", the names in a column
    awk -F'\t' '
        { name[NR] = $1; what[NR] = $2; if (length($1) > w) w = length($1) }
        END {
            fmt = "%-" w "s  %s\t%s\n"
            for (i = 1; i <= NR; i++)
                if (what[i] == "") print name[i] "\t" name[i]
                else printf fmt, name[i], what[i], name[i]
        }'
}

ui_spin() {
    local title=$1 pid i=0 frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
    shift
    if [ ! -t 2 ]; then "$@"; return; fi
    "$@" & pid=$!
    while kill -0 "$pid" 2>/dev/null; do
        printf '\r%s %s' "${frames:i++ % 10:1}" "$title" >&2
        sleep 0.1
    done
    printf '\r\033[K' >&2
    wait "$pid"
}

ui_markdown() {
    local page='' style=$HOME/.config/glow/style.json tmp
    if [ "${1:-}" = --page ]; then page=1; shift; fi
    [ -t 1 ] || page=''   # a pager with no terminal waits for keys nobody types
    [ -r "$style" ] || style=dark   # the theme writes it; glow's own until then
    if ! has glow; then
        if [ -n "$page" ]; then bat -l md --paging=always "${1:--}"
        else bat -l md --color=always --style=plain "${1:--}"; fi
        return
    fi
    if [ -z "$page" ]; then
        # glow writes no colors into a pipe (an fzf preview) unless told to.
        CLICOLOR_FORCE=1 glow -s "$style" -w "${FZF_PREVIEW_COLUMNS:-${COLUMNS:-80}}" "${1:--}"
    elif [ -n "${1:-}" ]; then
        glow -p -s "$style" "$1"
    else
        tmp=$(mktemp --suffix .md)   # glow pages a file, not what it reads from a pipe
        cat > "$tmp"
        glow -p -s "$style" "$tmp"
        rm -f "$tmp"
    fi
}

ui_notify() {
    local key='' args=() id_file id
    while [ $# -gt 0 ]; do
        case $1 in
            --replace) key=$2; shift 2 ;;
            --time)    args+=(--expire-time="$2"); shift 2 ;;
            --icon)    args+=(--icon="$2"); shift 2 ;;
            *) break ;;
        esac
    done
    args+=(--app-name="$1")
    shift
    if [ -z "$key" ]; then notify-send "${args[@]}" "$@"; return; fi
    id_file=${XDG_RUNTIME_DIR:-/tmp}/notify-$key.id
    id=$(cat "$id_file" 2>/dev/null || true)
    notify-send --print-id ${id:+--replace-id="$id"} "${args[@]}" "$@" > "$id_file"
}
