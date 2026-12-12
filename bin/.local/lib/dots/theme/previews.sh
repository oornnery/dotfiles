# shellcheck shell=bash
# theme/previews.sh: a picture of each choice, shown beside the pickers
# (ui_pick --images). SVG drawn in the colors in use, made a PNG by rsvg-convert,
# in ~/.local/state/theme/previews/<key>/<value>.

THEME_PREVIEWS=$THEME_OUT/previews

preview_svg() {  # preview_svg <key> <value>: icons-dark and icons-light for the icons
    local key=$1 v=$2 file bg fg sf ac mg r rs font a sample t n f x files
    file=$THEMES/$(theme_current)/colors.toml
    bg=$(toml_get "$file" background '#888888'); fg=$(toml_get "$file" bright_foreground '#888888')
    sf=$(toml_get "$file" lighter_background '#888888'); ac=$(toml_get "$file" accent '#888888')
    mg=$(toml_get "$file" magenta "$ac")
    font="$(look_get font) Nerd Font Propo"
    # Twice the radius of the bar: the picture is bigger than the bar.
    case $(look_get shape) in round) r=24 rs=16 ;; soft) r=12 rs=8 ;; *) r=0 rs=0 ;; esac
    echo '<svg xmlns="http://www.w3.org/2000/svg" width="640" height="240">'
    case $key in
        labels)
            case $v in
                full) sample='󰻠 16%   󰍛 34%   󰤨   󰕾 45%   󰁹 99%' ;;
                compact) sample='󰻠     󰍛     󰤨     󰕾     󰁹' ;;
                *) sample='cpu 16%  mem 34%  wifi  vol 45%  bat 99%' ;;
            esac
            # shortcut: the samples are written here, not read from waybar's icons/*.jsonc; read them if a set is added
            printf '<rect width="640" height="240" fill="%s"/><rect x="24" y="80" width="592" height="80" rx="%s" fill="%s"/>' "$bg" "$r" "$sf"
            printf '<text x="320" y="131" text-anchor="middle" font-family="%s" font-size="26" fill="%s">%s</text>' "$font" "$fg" "$sample" ;;
        shape)
            case $v in round) r=24 rs=16 ;; soft) r=12 rs=8 ;; *) r=0 rs=0 ;; esac
            printf '<rect width="640" height="240" fill="%s"/><rect x="32" y="32" width="576" height="64" rx="%s" fill="%s"/>' "$bg" "$r" "$sf"
            printf '<rect x="48" y="44" width="56" height="40" rx="%s" fill="%s"/>' "$rs" "$ac"
            printf '<rect x="%s" y="44" width="56" height="40" rx="%s" fill="%s" fill-opacity="0.15"/>' 112 "$rs" "$fg" 176 "$rs" "$fg"
            printf '<rect x="336" y="112" width="272" height="104" rx="%s" fill="%s"/>' "$r" "$sf"
            printf '<rect x="348" y="124" width="248" height="36" rx="%s" fill="%s" fill-opacity="0.4"/>' "$rs" "$ac"
            printf '<rect x="360" y="178" width="180" height="12" rx="%s" fill="%s" fill-opacity="0.3"/>' "$((rs / 2))" "$fg" ;;
        background)
            case $v in solid) a=1 ;; transparent) a=0 ;; *) a=0.8 ;; esac
            printf '<defs><linearGradient id="w" x2="1" y2="1"><stop offset="0" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient></defs>' "$ac" "$mg"
            printf '<rect width="640" height="240" fill="url(#w)"/><rect width="640" height="72" fill="%s" fill-opacity="%s"/>' "$bg" "$a"
            for x in 16:120 236:168 456:168; do
                printf '<rect x="%s" y="14" width="%s" height="44" rx="%s" fill="%s"/>' "${x%:*}" "${x#*:}" "$r" "$sf"
            done
            printf '<text x="76" y="45" text-anchor="middle" font-family="%s" font-size="20" fill="%s">1  2  3</text>' "$font" "$fg"
            printf '<text x="320" y="45" text-anchor="middle" font-family="%s" font-size="20" fill="%s">13:31</text>' "$font" "$fg"
            printf '<text x="540" y="45" text-anchor="middle" font-family="%s" font-size="20" fill="%s">󰤨  󰕾 45%%</text>' "$font" "$fg" ;;
        font)
            printf '<rect width="640" height="240" fill="%s"/>' "$bg"
            printf '<text x="40" y="84" font-family="%s Nerd Font" font-size="44" fill="%s">%s</text>' "$v" "$fg" "$v"
            printf '<text x="40" y="146" font-family="%s Nerd Font" font-size="30" fill="%s">Aa Bb Gg 0O 1lI {}=&gt; </text>' "$v" "$fg"
            printf '<text x="40" y="200" font-family="%s Nerd Font" font-size="24" fill="%s">the quick brown fox  󰣇  󰊢 </text>' "$v" "$ac" ;;
        colors)  # the picture is in the colors of that theme
            t=$THEMES/$v/colors.toml
            printf '<rect width="640" height="240" fill="%s"/>' "$(toml_get "$t" background '#888888')"
            printf '<rect x="24" y="24" width="592" height="64" rx="%s" fill="%s"/>' "$r" "$(toml_get "$t" lighter_background '#888888')"
            printf '<text x="48" y="66" font-family="%s" font-size="26" fill="%s">%s · %s</text>' \
                "$font" "$(toml_get "$t" bright_foreground '#888888')" "$v" "$(theme_mode "$v")"
            x=64
            for n in red yellow green cyan blue magenta accent; do
                printf '<circle cx="%s" cy="160" r="30" fill="%s"/>' "$x" "$(toml_get "$t" "$n" '#888888')"
                x=$((x + 85))
            done ;;
        icons-*)  # icons-dark or -light: the Dark or Light kind of the family
            t=$v
            if [ "$t" = auto ]; then t=$(toml_get "$file" icons Papirus); fi
            t=$(icon_variant "$t" "$([ "${key##*-}" = light ] && echo Light || echo Dark)")
            files=$(icon_files "$t")
            x=24
            for n in folder user-home utilities-terminal 'web-browser|firefox' preferences-system 'accessories-text-editor|image-viewer|multimedia-photo-viewer'; do
                f=$(grep -m 1 -E "/($n)\.(svg|png)$" <<<"$files") || continue
                printf '<image x="%s" y="64" width="88" height="88" href="data:image/%s;base64,%s"/>' \
                    "$x" "$([ "${f##*.}" = svg ] && echo svg+xml || echo png)" "$(base64 -w 0 "$f")"
                x=$((x + 102))
            done ;;
    esac
    echo '</svg>'
}

make_previews() {  # make_previews <key> <value>...: the picture of each, when rsvg-convert is there
    local key=$1 v pic
    has rsvg-convert || return 0
    mkdir -p "$THEME_PREVIEWS/$key"
    shift
    for v in "$@"; do
        pic=$THEME_PREVIEWS/$key/$v
        # A theme's colors and an icon theme change rarely: their pictures are kept.
        case $key in
            colors) [ "$pic" -nt "$THEMES/$v/colors.toml" ] && continue ;;
            icons-*) [ "$v" != auto ] && [ -s "$pic" ] && continue ;;
            # The rest are drawn in the colors and the look in use: made again when either changes.
            *) [ "$pic" -nt "$THEME_OUT/name" ] && [ "$pic" -nt "$THEME_OUT/look" ] && continue ;;
        esac
        preview_svg "$key" "$v" | rsvg-convert -o "$pic" 2>/dev/null || rm -f "$pic"
    done
}
