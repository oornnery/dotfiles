# shellcheck shell=bash
# apps.sh: load a part of the desktop again after a change to its config.
# `dots reload`, `dots pull` and `theme` use it.

# What a change in the repo needs: `dots reload all` and `dots pull`.
# shellcheck disable=SC2034  # for dots reload and dots pull
APP_DESKTOP_PARTS=(hypr waybar swaync swayosd hypridle)

app_parts() {  # name<TAB>what it is, of the parts app_reload knows (the desktop's only there)
    if desktop; then
        printf '%s\t%s\n' \
            hypr      'Hyprland: keys, rules, monitors, look' \
            waybar    'the bar: its config and style' \
            swaync    'the notifications and their center' \
            hypridle  'the idle times: lock, screen off, suspend' \
            swayosd   'the volume and brightness pop-up' \
            vicinae   'the launcher' \
            wallpaper 'the wallpaper, when it went black' \
            portal    'screen sharing, when it stops working'
    fi
    printf '%s\t%s\n' audio 'PipeWire, when the sound is gone or stuck'
}

app_restart() {  # app_restart <command>...: stop it, then start it as Hyprland does
    pkill -x "$1" || true
    for _ in $(seq 30); do pgrep -x "$1" >/dev/null || break; sleep 0.1; done
    setsid -f uwsm-app -- "$@" >/dev/null 2>&1
}

app_reload() {  # app_reload <part>...
    local part panel_again=''
    for part; do
        # With Noctalia on (`panel`), it stands for these three: it reads its
        # config and the theme's colors again, once, and they stay off.
        case $part in waybar|swaync|swayosd)
            if has panel && [ "$(panel)" = noctalia ]; then
                if [ -z "$panel_again" ]; then panel theme; panel_again=1; fi
                continue
            fi ;;
        esac
        case $part in
            hypr)      hyprctl reload >/dev/null ;;
            waybar)    pkill -USR2 -x waybar || app_restart waybar ;;
            swaync)    # mako, the one before it, holds the notifications until it stops
                       if pkill -x mako; then sleep 0.5; fi
                       if pgrep -x swaync >/dev/null; then
                           swaync-client --reload-config --skip-wait >/dev/null
                           swaync-client --reload-css --skip-wait >/dev/null
                       else
                           app_restart swaync
                       fi ;;
            hypridle)  app_restart hypridle ;;
            swayosd)   app_restart swayosd-server ;;
            vicinae)   setsid -f uwsm-app -- vicinae server --replace >/dev/null 2>&1 ;;  # its process is vicinae-server
            wallpaper) wallpaper restore ;;
            portal)    systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal ;;
            audio)     systemctl --user restart pipewire pipewire-pulse wireplumber ;;
            *) echo "no part '$part' to reload (dots reload lists them)" >&2; return 1 ;;
        esac
    done
}
