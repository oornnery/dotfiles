# shellcheck shell=bash
# theme/icons.sh: the icon themes installed, for `theme icons`.

icon_bases() { printf '%s\n' "${XDG_DATA_HOME:-$HOME/.local/share}/icons" /usr/share/icons; }

icon_themes() {  # one per family: Papirus stands for Papirus-Dark and -Light
    local base dir name
    while IFS= read -r base; do
        for dir in "$base"/*/; do
            name=$(basename "$dir")
            grep -qs '^Directories=.' "$dir/index.theme" || continue   # a cursor theme has none
            case $name in hicolor|locolor|default|AdwaitaLegacy|*-Dark|*-Light|*-dark|*-light) continue ;; esac
            echo "$name"
        done
    done < <(icon_bases) | sort -u
}

icon_variant() {  # icon_variant <family> <Dark|Light>: Papirus-Dark, breeze-dark, or the family itself
    local v base
    for v in "$1-$2" "$1-${2,,}"; do
        while IFS= read -r base; do
            if [ -d "$base/$v" ]; then echo "$v"; return; fi
        done < <(icon_bases)
    done
    echo "$1"
}

icon_theme_for() {  # icon_theme_for <theme name>: the icon theme the apps get with it
    local palette=Dark icons choice
    [ "$(theme_mode "$1")" != light ] || palette=Light
    choice=$(look_get icons)
    if [ "$choice" != auto ]; then icon_variant "$choice" "$palette"; return; fi   # theme icons wins
    icons=$(toml_get "$THEMES/$1/colors.toml" icons)   # a theme can name its own
    if [ -n "$icons" ]; then echo "$icons"
    elif [ -d /usr/share/icons/Papirus ]; then echo "Papirus-$palette"
    else echo Cosmic
    fi
}

icon_files() {  # icon_files <theme>: the files of the icons a preview shows, in the theme then in
                # what it inherits (one level), the biggest first in each
    local base dir
    while IFS= read -r base; do
        [ -r "$base/$1/index.theme" ] || continue
        for dir in "$base/$1" $(sed -n 's/^Inherits=//p' "$base/$1/index.theme" | head -n 1 | tr ',' ' '); do
            case $dir in /*) ;; *) dir=$base/$dir ;; esac
            [ -d "$dir" ] || continue
            find -L "$dir" -not -path '*symbolic*' -not -path '*@*' \( -name 'folder.svg' -o -name 'folder.png' \
                -o -name 'user-home.*' -o -name 'utilities-terminal.*' -o -name 'web-browser.*' \
                -o -name 'firefox.*' -o -name 'preferences-system.*' -o -name 'accessories-text-editor.*' \
                -o -name 'image-viewer.*' -o -name 'multimedia-photo-viewer.*' \) 2>/dev/null | sort -rV
        done
        return 0
    done < <(icon_bases)
}
