# shellcheck shell=bash
# theme/apply.sh: the apps take what theme/render.sh made. Each step does
# nothing where its app is not.

theme_link() { mkdir -p "${2%/*}"; ln -sfn "$THEME_OUT/$1" "$2"; }   # some apps only look in their own folders

theme_apply() {  # theme_apply <name> <the theme before it, or nothing>
    local name=$1 previous=$2 mode icons rounded term kind walls
    mode=$(theme_mode "$name")
    icons=$(icon_theme_for "$name")

    theme_link helix.toml "$HOME/.config/helix/themes/current.toml"
    theme_link zellij.kdl "$HOME/.config/zellij/themes/current.kdl"
    # Zellij reads one config file and has no include: the shell points it at a
    # copy of config.kdl with the corners of the look at the end (tools.sh). It
    # sees the copy change and redraws.
    if [ -r "$HOME/.config/zellij/config.kdl" ]; then
        if [ "$(look_get shape)" = square ]; then rounded=false; else rounded=true; fi
        { cat "$HOME/.config/zellij/config.kdl"
          printf '\n// Added by theme (theme interface shape).\nui {\n    pane_frames {\n        rounded_corners %s\n    }\n}\n' "$rounded"
        } > "$THEME_OUT/zellij-config.kdl"
    fi
    # The desktop ones only where there is a desktop (not on WSL).
    if [ -d "$HOME/.config/waybar" ]; then
        theme_link waybar.css "$HOME/.config/waybar/theme.css"
        # The bar's labels: one of the sets in its icons/ folder, which config.jsonc includes.
        ln -sfn "icons/$(look_get labels).jsonc" "$HOME/.config/waybar/icons.jsonc"
    fi
    if [ -d "$HOME/.config/swayosd" ]; then theme_link swayosd.css "$HOME/.config/swayosd/theme.css"; fi
    if [ -d "$HOME/.config/swaync" ]; then theme_link swaync.css "$HOME/.config/swaync/theme.css"; fi
    if has vicinae; then theme_link vicinae.toml "${XDG_DATA_HOME:-$HOME/.local/share}/vicinae/themes/current.toml"; fi

    # Tell the apps that are running.
    pkill -USR1 -x helix || true   # Helix reloads its config
    pkill -USR1 -x nvim || true    # Neovim reloads the theme (see init.lua)
    # Alacritty reloads when its config changes; the colors are an import of it.
    touch "$HOME/.config/alacritty/alacritty.toml" 2>/dev/null || true
    # COSMIC builds its theme from cosmic.ron and switches to it, dark or light.
    # From Hyprland too: COSMIC has it at the next login there.
    if has cosmic-settings; then
        cosmic-settings appearance import "$THEME_OUT/cosmic.ron" >/dev/null 2>&1 ||
            echo "theme: COSMIC did not take it; why: cosmic-settings appearance import $THEME_OUT/cosmic.ron" >&2
    fi
    # COSMIC Terminal reads its settings again when they change: the scheme goes
    # in as its only one (for dark and for light), chosen by its name.
    if has cosmic-term; then
        term=$HOME/.config/cosmic/com.system76.CosmicTerm/v1
        mkdir -p "$term"
        for kind in dark light; do
            printf '{0: %s}\n' "$(sed '/^\/\//d' "$THEME_OUT/cosmic-term.ron")" > "$term/color_schemes_$kind"
            printf '"%s"\n' "$name" > "$term/syntax_theme_$kind"
        done
    fi
    # GTK apps (Firefox, the file pickers...): dark or light, and the same icons.
    if has gsettings; then
        gsettings set org.gnome.desktop.interface color-scheme "prefer-$mode" 2>/dev/null || true
        gsettings set org.gnome.desktop.interface icon-theme "$icons" 2>/dev/null || true
    fi
    # The desktop. Hyprland reads the theme file through an include; Vicinae
    # sees its theme file change by itself; swayosd reads its style when it starts.
    if pgrep -x Hyprland >/dev/null; then
        app_reload hypr waybar swaync || true
        if pgrep -x swayosd-server >/dev/null; then app_reload swayosd || true; fi
        # A wallpaper of this theme, when there is a folder for it and the theme
        # changed (`dots pull` fills the same one in again: the wallpaper stays).
        walls=${WALLPAPERS:-$HOME/Pictures/Wallpapers}/$name
        if [ "$name" != "$previous" ] && [ -d "$walls" ]; then wallpaper random "$walls" || true; fi
    fi
}
