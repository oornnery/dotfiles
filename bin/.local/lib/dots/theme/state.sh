# shellcheck shell=bash
# theme/state.sh: the themes, the one in use, and the look the user chose.
#
# A theme is ~/.config/themes/<name>/colors.toml. What `theme` makes goes to
# ~/.local/state/theme/: the filled templates, `name` (the theme in use), `dark`
# and `light` (the last of each, for `theme toggle`) and `look`, lines like
# `shape = "soft"` (the options of theme/options.sh).

THEMES=${XDG_CONFIG_HOME:-$HOME/.config}/themes
THEME_OUT=${XDG_STATE_HOME:-$HOME/.local/state}/theme

theme_current() { cat "$THEME_OUT/name" 2>/dev/null || echo catppuccin; }

theme_list() {
    local file
    for file in "$THEMES"/*/colors.toml; do
        file=${file%/colors.toml}
        echo "${file##*/}"
    done
}

theme_mode() { toml_get "$THEMES/$1/colors.toml" mode dark; }   # dark or light

theme_last() {  # theme_last <dark|light>: the one of that mode used last, or the default
    local name
    name=$(cat "$THEME_OUT/$1" 2>/dev/null) || true
    if [ -z "$name" ] || [ ! -r "$THEMES/$name/colors.toml" ]; then
        if [ "$1" = light ]; then name=catppuccin-latte; else name=catppuccin; fi
    fi
    echo "$name"
}

look_get() { toml_get "$THEME_OUT/look" "$1" "$(option_default "$1")"; }

look_set() {  # look_set <key> <value>
    mkdir -p "$THEME_OUT"
    { grep -v "^$1 = " "$THEME_OUT/look" 2>/dev/null || true; echo "$1 = \"$2\""; } > "$THEME_OUT/look.new"
    mv "$THEME_OUT/look.new" "$THEME_OUT/look"
}

# The names before theme/options.sh: icons (full, compact, text) is labels now,
# bar is background, app-icons is icons.
# shortcut: renames the old keys at every load that finds one; drop it once every machine ran theme
if grep -qsE '^(bar|app-icons) =|^icons = "(full|compact|text)"' "$THEME_OUT/look"; then
    sed -i -E 's/^icons( = "(full|compact|text)")/labels\1/; s/^bar =/background =/; s/^app-icons =/icons =/' "$THEME_OUT/look"
fi
