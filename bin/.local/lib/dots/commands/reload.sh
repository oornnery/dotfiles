# load a part again: hypr, waybar, swaync, shell... (all: every one)
# group: system
dots_load apps

parts() {
    printf '%s\t%s\n' \
        all   'every one below but the last four: what a change in the repo needs' \
        shell 'start this shell again: new aliases, functions, PATH'
    app_parts
}

case ${1:-} in
    --list) parts | tr '\t' ':'; exit ;;   # for the completion
    '')     [ -t 0 ] || { parts | column -t -s $'\t'; exit; }
            what=$(parts | ui_pick reload) || exit 0
            set -- "$what" ;;
esac
if [ "$*" = all ]; then
    if desktop; then set -- "${APP_DESKTOP_PARTS[@]}" shell; else set -- shell; fi
fi
again=0
for what; do
    if [ "$what" = shell ]; then again=1; else app_reload "$what"; echo "reloaded: $what"; fi
done
# A script cannot restart the shell that runs it: exit code 10 asks the `dots`
# function of the shell (functions.sh) to do it.
if [ "$again" = 1 ]; then exit 10; fi
