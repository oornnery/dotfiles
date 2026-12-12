# open a terminal app (Alt+U)
# group: system

tuis() {  # the installed ones
    printf '%s\t%s\n' \
        yazi       files \
        lazygit    git \
        lazydocker 'docker: containers, images, logs' \
        btop       'processes, CPU, memory' \
        ncdu       'what takes the disk' \
        pacsea     'packages: pacman and the AUR' \
        wiremix    audio \
        bluetui    bluetooth \
        nmtui      'wi-fi and network' \
        herdr      'coding agents side by side' \
        claude     'Claude Code' \
        opencode   opencode |
    while IFS=$'\t' read -r app what; do
        if has "$app"; then printf '%s\t%s\n' "$app" "$what"; fi
    done
}

if [ $# = 0 ]; then app=$(tuis | ui_pick TUI) || exit 0; else app=$1; fi
exec "$app"
