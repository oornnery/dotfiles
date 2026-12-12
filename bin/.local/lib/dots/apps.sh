# shellcheck shell=bash
# apps.sh: load a part of the desktop again after a change to its config.
# `dots reload`, `dots pull` and `theme` use it.

# What a change in the repo needs: `dots reload all` and `dots pull`.
# shellcheck disable=SC2034  # for dots reload and dots pull
APP_DESKTOP_PARTS=(hypr noctalia hypridle)

app_parts() {  # name<TAB>what it is, of the parts app_reload knows (the desktop's only there)
    if desktop; then
        printf '%s\t%s\n' \
            hypr      'Hyprland: keys, rules, monitors, look' \
            noctalia  'the shell: bar, notifications, launcher, its config and colors' \
            hypridle  'the idle times: lock, screen off, suspend' \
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
    local part
    for part; do
        case $part in
            hypr)      hyprctl reload >/dev/null ;;
            # Its config and the theme's colors again; started when it is not running.
            noctalia)  if pgrep -x noctalia >/dev/null; then panel theme; else panel start; fi ;;
            hypridle)  app_restart hypridle ;;
            wallpaper) wallpaper restore ;;
            portal)    systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal ;;
            audio)     systemctl --user restart pipewire pipewire-pulse wireplumber ;;
            *) echo "no part '$part' to reload (dots reload lists them)" >&2; return 1 ;;
        esac
    done
}
