#!/usr/bin/env bash
# Check and render the project in the current folder, then put the MP4 where it can be opened.
# On WSL the copy goes to the Windows Downloads folder, since Windows apps cannot see /tmp or ~.
set -euo pipefail

npm run check
npm run render
out="$(ls -t renders/*.mp4 | head -1)"

# Full path: Windows folders are often not on PATH inside WSL.
cmd=/mnt/c/Windows/System32/cmd.exe
if [[ -x "$cmd" ]] && command -v wslpath >/dev/null; then
    profile="$("$cmd" /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')"
    dest="$(wslpath "$profile")/Downloads/$(basename "$PWD")-$(basename "$out")"
    # faststart moves the index to the front, so players start without reading the whole file.
    ffmpeg -loglevel error -y -i "$out" -c copy -movflags +faststart "$dest"
    echo "Windows: $(wslpath -w "$dest")"
else
    echo "Video: $PWD/$out"
fi
