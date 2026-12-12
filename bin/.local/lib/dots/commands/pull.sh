# after a change: pull the repo and apply it (links, packages, reloads)
# group: repo
# terminal: hold
# Everything a change in the repo needs, only where it changed since the last
# `dots pull`: so a `git pull` of your own before it still counts. The first
# time, everything.
dots_load apps
cd "$DOTFILES" || exit
applied=$DOTS_STATE/dotfiles/applied
before=$(cat "$applied" 2>/dev/null) || before=''
git pull --ff-only
if [ -z "$before" ] || ! git cat-file -e "$before^{commit}" 2>/dev/null; then
    before=$(git rev-list --max-parents=0 HEAD | tail -n 1)
fi
changed() { ! git diff --quiet "$before" HEAD -- "$@"; }
steps=(packages links)   # packages asks nothing when every one is there
if ! is_wsl && changed extensions packages/vicinae.txt; then steps+=(vicinae); fi
./install.sh "${steps[@]}"
# New or changed templates: the theme in use, filled in again. Zellij's config
# too: theme copies it, with the corners.
if changed themes zellij bin/.local/bin/theme bin/.local/lib/dots/theme && [ -r "$DOTS_STATE/theme/name" ]; then
    theme "$(cat "$DOTS_STATE/theme/name")"
fi
if desktop && pgrep -x Hyprland >/dev/null; then app_reload "${APP_DESKTOP_PARTS[@]}"; fi
mkdir -p "${applied%/*}"
git rev-parse HEAD > "$applied"
# New aliases or PATH: the shell starts again (see reload).
if changed zsh bash shell starship; then exit 10; fi
