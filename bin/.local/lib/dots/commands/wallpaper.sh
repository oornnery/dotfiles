# pick the wallpaper
# group: look
# only: desktop
if [ $# = 0 ]; then exec wallpaper pick; else exec wallpaper "$@"; fi
