# shellcheck shell=bash
# ui/vicinae.sh: the lists of ui.sh with no terminal (from a key or the bar),
# in Vicinae's dmenu. A line that is the path of an image shows the image.

_ui_pick() {  # stdin "shown<TAB>name"; <title> <images> (the preview, --at and fzf's args are fzf's)
    local title=$1 images=$2 input line
    input=$(cat)
    [ -n "$input" ] || return 1
    if [ -n "$images" ]; then
        line=$(cut -f2 <<<"$input" | sed "s|^|$images/|" |
            vicinae dmenu --no-metadata --placeholder "$title") || return 1
        echo "${line#"$images"/}"
    else
        line=$(cut -f1 <<<"$input" | vicinae dmenu --placeholder "$title") || return 1
        awk -F'\t' -v shown="$line" '$1 == shown { print $2; exit }' <<<"$input"
    fi
}

_ui_pick_many() {
    echo "ui_pick_many: needs a terminal (Vicinae picks one at a time)" >&2
    return 1
}
