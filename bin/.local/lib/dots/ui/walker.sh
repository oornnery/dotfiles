# shellcheck shell=bash
# ui/walker.sh: the lists of ui.sh with no terminal when Walker is the launcher
# (`launcher use walker`), in its dmenu: text only, so no pictures (--images)
# and no preview. The theme's walker.css sets these lines in the Mono font, so
# the columns stay in line.

_ui_pick() {  # stdin "shown<TAB>name"; <title> <images> <preview> <at>
    local title=$1 at=$4 input n current=()
    input=$(cat)
    [ -n "$input" ] || return 1
    if [ -n "$at" ]; then   # --current: the line in use, counted from 1 (style.css: .current)
        n=$(awk -F'\t' -v name="$at" '$2 == name { print NR; exit }' <<<"$input")
        if [ -n "$n" ]; then current=(--current "$n"); fi
    fi
    # --index prints the line picked, counted from 0: the same text twice can't mix them up.
    n=$(cut -f1 <<<"$input" | walker --dmenu --index --placeholder "$title" "${current[@]}") || return 1
    case $n in ''|*[!0-9]*) return 1 ;; esac   # typed text that matches no line
    awk -F'\t' -v n="$n" 'NR == n + 1 { print $2; exit }' <<<"$input"
}

_ui_pick_many() {
    echo "ui_pick_many: needs a terminal (Walker picks one at a time)" >&2
    return 1
}
