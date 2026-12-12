# shellcheck shell=bash
# theme/render.sh: every template of ~/.config/themes/templates/ filled in with
# a theme's colors and the look, into ~/.local/state/theme/, where the apps read
# it. {{ red }} becomes "#f38ba8" and {{ red_strip }} "f38ba8".

mix() {  # mix <#rrggbb> <#rrggbb> <k>: the color k tenths of the way from one to the other
    local a=${1#\#} b=${2#\#} i out='#'
    for i in 0 2 4; do
        out+=$(printf '%02x' $(( (16#${a:i:2} * (10 - $3) + 16#${b:i:2} * $3 + 5) / 10 )))
    done
    echo "$out"
}

theme_render() {  # theme_render <name>
    local name=$1 colors=$THEMES/$1/colors.toml orange brown bg fg neutrals mode palette mode_glyph icons
    local radius radius_small radius_scale corners border bar_alpha bar_blur bar_values panel_mode panel_place popup_alpha background_rgb rules template file
    [ -r "$colors" ] || die "no theme '$name' (theme -l lists them)"

    # A color some themes leave out (Omarchy's older ones have no orange or brown)
    # comes from a close one.
    orange=$(toml_get "$colors" orange "$(toml_get "$colors" yellow)")
    brown=$(toml_get "$colors" brown "$orange")
    # What COSMIC needs on top of the palette: a scale of 11 grays from the
    # background to the text, the kind of palette, and an icon theme. Noctalia's
    # dark/light button shows the mode's icon (mode_glyph, a Tabler name).
    bg=$(toml_get "$colors" background); fg=$(toml_get "$colors" bright_foreground)
    neutrals=$(for k in 0 1 2 3 4 5 6 7 8 9 10; do echo "neutral_$k = \"$(mix "$bg" "$fg" "$k")\""; done)
    mode=$(theme_mode "$name")
    if [ "$mode" = light ]; then palette=Light mode_glyph=sun; else palette=Dark mode_glyph=moon; fi
    icons=$(icon_theme_for "$name")

    # The look: the corners (in pixels: the blocks, and what is inside them),
    # the bar's background. The same for the desktop and the terminal apps,
    # which have round or square boxes: fzf calls them rounded and sharp,
    # Neovim and lazygit rounded and single. Noctalia counts its outer corners
    # (panels, pop-ups, notifications) as a share of its own 12 px: radius_scale,
    # the blocks' radius plus the 6 px around them.
    case $(look_get shape) in
        round) radius=12 radius_small=8 radius_scale=1.5 ;;
        soft) radius=6 radius_small=4 radius_scale=1 ;;
        *) radius=0 radius_small=0 radius_scale=0 ;;
    esac
    if [ "$radius" = 0 ]; then corners=sharp border=single; else corners=rounded border=rounded; fi
    # Noctalia's panels and pop-ups go with it: solid on a solid bar, the panels
    # growing out of it; frosted (blur) on the clear one; on a transparent bar,
    # see-through with no blur, floating on their own (nothing to grow out of).
    case $(look_get background) in
        solid) bar_alpha=1 bar_blur=false panel_mode=solid panel_place=attached popup_alpha=1 ;;
        clear) bar_alpha=0.8 bar_blur=true panel_mode=glass panel_place=attached popup_alpha=0.9 ;;
        *) bar_alpha=0 bar_blur=false panel_mode=soft panel_place=floating popup_alpha=0.8 ;;
    esac
    # Noctalia's blocks show their numbers but with `theme interface labels compact`.
    if [ "$(look_get labels)" = compact ]; then bar_values=false; else bar_values=true; fi
    # swaync wants the background as "r, g, b", to add its own transparency.
    background_rgb=$(printf '%d, %d, %d' "0x${bg:1:2}" "0x${bg:3:2}" "0x${bg:5:2}")

    # One sed rule per `key = "value"` line: {{ key }} -> value, and
    # {{ key_strip }} -> value without the '#'. The look comes first and the
    # defaults after the theme: the first rule for a {{ key }} replaces it.
    rules=$(
        { printf '%s\n' "radius = \"$radius\"" "radius_small = \"$radius_small\"" "radius_scale = \"$radius_scale\"" \
              "font = \"$(look_get font)\"" \
              "corners = \"$corners\"" "border = \"$border\"" "background_rgb = \"$background_rgb\"" \
              "bar_alpha = \"$bar_alpha\"" "bar_blur = \"$bar_blur\"" "bar_values = \"$bar_values\"" "panel_mode = \"$panel_mode\"" "panel_place = \"$panel_place\"" \
              "popup_alpha = \"$popup_alpha\""
          cat "$colors"
          printf '%s\n' "name = \"$name\"" 'helix = "base16_terminal"' 'nvim = ""' \
              "orange = \"$orange\"" "brown = \"$brown\"" "cosmic_palette = \"$palette\"" \
              "icons = \"$icons\"" "mode_glyph = \"$mode_glyph\"" "$neutrals"; } |
        sed -nE 'h
            s/^([a-z0-9_]+)[[:space:]]*=[[:space:]]*"([^"]*)".*/s|{{ \1 }}|\2|g/p
            g
            s/^([a-z0-9_]+)[[:space:]]*=[[:space:]]*"#?([^"]*)".*/s|{{ \1_strip }}|\2|g/p'
    )

    mkdir -p "$THEME_OUT"
    for template in "$THEMES"/templates/*.tpl; do
        file=${template##*/}
        sed "$rules" "$template" > "$THEME_OUT/${file%.tpl}"
    done
    echo "$name" > "$THEME_OUT/name"
    echo "$name" > "$THEME_OUT/$mode"   # the last dark or light one, for `theme toggle`
}
