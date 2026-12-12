# shellcheck shell=bash
# ui/noctalia.sh: the lists of ui.sh with no terminal (from a key or the bar),
# in Noctalia's launcher (`noctalia dmenu`). Text only: no pictures (--images),
# no preview, and no line marked as the one in use (--at).

_ui_pick() {  # stdin "shown<TAB>name"; <title> (the rest is fzf's)
    local title=$1 input line
    input=$(cat)
    [ -n "$input" ] || return 1
    # Noctalia's own TAB: the name as the title, what it is beneath it.
    line=$(awk -F'\t' '{ what = substr($1, length($2) + 1); sub(/^ +/, "", what)
                         print what == "" ? $2 : $2 "\t" what }' <<<"$input" |
        noctalia dmenu -p "$title") || return 1
    [ -n "$line" ] || return 1
    line=${line%%$'\t'*}
    # The name of a line it shows, not text typed that matches none.
    awk -F'\t' -v name="$line" '$2 == name { print $2; found = 1; exit } END { exit !found }' <<<"$input"
}

_ui_pick_many() {
    echo "ui_pick_many: needs a terminal (Noctalia picks one at a time)" >&2
    return 1
}
