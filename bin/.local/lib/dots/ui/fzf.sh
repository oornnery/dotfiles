# shellcheck shell=bash
# ui/fzf.sh: the lists of ui.sh in a terminal, with fzf.

_ui_pick() {  # stdin "shown<TAB>name"; <title> <images> <preview> <at> [fzf args...]
    local title=$1 images=$2 preview=$3 at=$4 input pos out arg args=() extra=()
    shift 4
    input=$(cat)
    [ -n "$input" ] || return 1
    # {} is the name for the caller; here the name is the second column.
    for arg in "$@"; do extra+=("${arg//\{\}/\{2\}}"); done
    preview=${preview//\{\}/\{2\}}
    if [ -n "$at" ]; then
        pos=$(cut -f2 <<<"$input" | grep -nxF -m 1 -- "$at" | cut -d: -f1) || true
        [ -z "$pos" ] || args+=(--bind "load:pos($pos)")
    fi
    if [ -z "$preview" ] && [ -n "$images" ] && has chafa; then
        preview="chafa --size=\${FZF_PREVIEW_COLUMNS}x\${FZF_PREVIEW_LINES} '$images'/{2} 2>/dev/null"
    fi
    [ -z "$preview" ] || args+=(--preview "$preview" --preview-window 'right,60%')
    out=$(fzf --delimiter '\t' --with-nth 1 --border none --height 100% --layout reverse \
        --input-label " $title " "${args[@]}" "${extra[@]}" <<<"$input") || return 1
    cut -f2 <<<"$out"
}

_ui_pick_many() {  # <title> [--all]
    local all=()
    if [ "${2:-}" = --all ]; then all=(--bind 'load:select-all'); fi
    fzf --multi --border none --height 100% --layout reverse --input-label " $1 " \
        --header 'Tab marks, Enter goes' "${all[@]}"
}
