# shellcheck shell=bash
# theme/options.sh: what `theme` changes besides the colors. The menus, the
# check of a value, the help and the completion all read this list.
#
#   key|where in the menu|default|what it changes

THEME_OPTIONS="icons|top|auto|the icons of apps and files: Papirus, Cosmic... (auto: the theme's own, or Papirus)
shape|interface|square|the corners: bar, windows, menus, notifications, terminal boxes
font|interface|FiraCode|the font: bar, notifications, terminal, lock screen
labels|interface|full|the bar's modules: icon and number, icon alone, or words
background|interface|transparent|the bar's background: transparent, clear or solid"

option_field() { awk -F'|' -v k="$1" -v n="$2" '$1 == k { print $n }' <<<"$THEME_OPTIONS"; }
option_default() { option_field "$1" 3; }
option_what() { option_field "$1" 4; }
option_keys() { awk -F'|' -v m="$1" '$2 == m { print $1 }' <<<"$THEME_OPTIONS"; }   # option_keys <top|interface>

option_choices() {  # option_choices <key>: one per line
    case $1 in
        shape)      printf '%s\n' round soft square ;;
        labels)     printf '%s\n' full compact text ;;
        background) printf '%s\n' transparent clear solid ;;
        font)       fonts ;;
        icons)      echo auto; icon_themes ;;
    esac
}

fonts() {  # the Nerd Fonts installed with the Propo kind the bar needs: FiraCode, Hack...
    fc-list : family 2>/dev/null | tr ',' '\n' | sed -n 's/ Nerd Font Propo$//p' | sort -u
}
