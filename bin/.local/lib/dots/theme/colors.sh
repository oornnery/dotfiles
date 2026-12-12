# shellcheck shell=bash
# theme/colors.sh: the colors picker. In a terminal each theme shows its colors
# beside the list (theme --swatches), and in Alacritty the terminal itself takes
# them as you move (theme --palette); from a key, a picture of each.

swatches() {  # each color of a theme as a block of itself
    sed -nE 's/^([a-z0-9_]+)[[:space:]]*=[[:space:]]*"#([0-9a-fA-F]{6})".*/\1 \2/p' "$THEMES/$1/colors.toml" |
    while read -r key hex; do
        printf '\033[48;2;%d;%d;%dm      \033[0m  %-22s #%s\n' "0x${hex:0:2}" "0x${hex:2:2}" "0x${hex:4:2}" "$key" "$hex"
    done
}

palette() {  # the terminal takes the colors of a theme now, as Alacritty's template maps them
    local -A c
    local key hex i=0 codes=''
    while read -r key hex; do c[$key]=$hex; done < <(sed -nE \
        's/^([a-z_]+)[[:space:]]*=[[:space:]]*"(#[0-9a-fA-F]{6})".*/\1 \2/p' "$THEMES/$1/colors.toml")
    for key in lighter_background red green yellow blue magenta cyan foreground muted \
        bright_red bright_green bright_yellow bright_blue bright_magenta bright_cyan bright_foreground; do
        [ -z "${c[$key]:-}" ] || codes+=$'\e]4;'"$i;${c[$key]}"$'\a'
        i=$((i + 1))
    done
    codes+=$'\e]10;'"${c[foreground]:-}"$'\a\e]11;'"${c[background]:-}"$'\a\e]12;'"${c[bright_foreground]:-}"$'\a'
    # The picker's line under the cursor (see below): black becomes the
    # selection color and bright magenta the accent. Nothing else on its
    # screen uses those two.
    codes+=$'\e]4;0;'"${c[selection]:-}"$'\a\e]4;13;'"${c[accent]:-}"$'\a'
    printf '%s' "$codes" > /dev/tty
}

pick_colors() {  # pick_colors <the theme command>: the name chosen; status 1 on Esc
    local live=() names name
    # In Alacritty the terminal takes the colors of the theme under the cursor,
    # and goes back to its config's when the picker closes. Not in Zellij: it
    # keeps those escape codes to itself. The line under the cursor takes black
    # and bright magenta, which --palette sets to the theme's selection and
    # accent. Black is the theme's lighter background, so the line still reads
    # well in a terminal that sets ALACRITTY_WINDOW_ID but ignores the codes.
    if [ "$DOTS_UI" = fzf ] && [ -n "${ALACRITTY_WINDOW_ID:-}" ] && [ -z "${ZELLIJ:-}" ]; then
        live=(--color 'bg+:0,fg+:-1,pointer:13' --bind "focus:execute-silent('$1' --palette {})")
        trap 'printf "\e]104\a\e]110\a\e]111\a\e]112\a" > /dev/tty' EXIT
    fi
    mapfile -t names < <(theme_list)
    make_previews colors "${names[@]}"
    # "name  dark|light": typing light shows the light ones.
    for name in "${names[@]}"; do printf '%s\t%s\n' "$name" "$(theme_mode "$name")"; done |
        ui_pick Theme --images "$THEME_PREVIEWS/colors" --preview "'$1' --swatches {}" \
            --at "$(theme_current)" --fzf --preview-window 'right,65%' \
            --list-label ' Themes ' --preview-label ' Colors ' "${live[@]}"
}
