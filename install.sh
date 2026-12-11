#!/usr/bin/env bash
# Set up this machine from ~/dotfiles. Every step is safe to run again.
#
#   ./install.sh             all the steps below, in order
#   ./install.sh <step>...   only these steps: packages links theme vicinae shell docker
#
# Links: every folder here except packages/, docs/ and extensions/ is a GNU Stow
# package. .stowrc makes the target $HOME and links file by file (--no-folding),
# so the folders in $HOME stay real and what apps write there never lands in the
# repo.
set -euo pipefail
cd "$(dirname "$0")"

# The names of a package list, without the comments.
names() { sed 's/#.*//' "packages/$1"; }

packages() {
    # shellcheck disable=SC2046  # one word per package
    sudo pacman -S --needed $(names pacman.txt)
    if ! command -v paru >/dev/null; then
        echo "paru is not installed: install it, then run ./install.sh packages again" >&2
        return 1
    fi
    # shellcheck disable=SC2046
    paru -S --needed $(names aur.txt)
}

links() {
    local dirs=()
    for dir in */; do
        case $dir in
            packages/|docs/|extensions/) ;;   # not stow packages
            *) dirs+=("${dir%/}") ;;
        esac
    done
    # --restow also removes links to files that left the repo.
    stow --restow "${dirs[@]}"
}

theme() {
    # The first theme, only when there is none yet; then use `theme` to switch.
    [ -r "$HOME/.local/state/theme/name" ] || "$HOME/.local/bin/theme" catppuccin
}

vicinae() {
    # Vicinae writes its own settings.json; it only has to import the repo's.
    local settings=$HOME/.config/vicinae/settings.json
    if [ ! -e "$settings" ]; then
        printf '{\n\t"imports": ["dotfiles.jsonc"]\n}\n' > "$settings"
    elif ! grep -q dotfiles.jsonc "$settings"; then
        echo "vicinae: add \"dotfiles.jsonc\" to \"imports\" in $settings" >&2
    fi
    # The extension with the docs, the keys and the snippets (Super+F1, Super+/).
    (cd extensions/dotfiles && npm install --no-audit --no-fund && npm run build)

    # Store extensions (packages/vicinae.txt), the way Vicinae's store installs
    # them: the zip unpacked into extensions/store.vicinae.<name>. The ones
    # already there are skipped; Vicinae updates them itself.
    local dir=${XDG_DATA_HOME:-$HOME/.local/share}/vicinae/extensions ext target zip
    zip=$(mktemp)
    for ext in $(names vicinae.txt); do
        target=$dir/store.vicinae.${ext#*/}
        [ -d "$target" ] && continue
        echo "vicinae: installing $ext"
        curl -fsSL "https://api.vicinae.com/v1/store/$ext/download" -o "$zip"
        mkdir -p "$target"
        bsdtar -xf "$zip" --strip-components 1 -C "$target" || { rm -rf "$target"; return 1; }
    done
    rm -f "$zip"
}

shell() {
    [ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/zsh ] || chsh -s /usr/bin/zsh
}

docker() {
    sudo systemctl enable --now docker.service
    id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"   # log in again
}

steps=("$@")
[ ${#steps[@]} -gt 0 ] || steps=(packages links theme vicinae shell docker)
for step in "${steps[@]}"; do
    case $step in
        packages|links|theme|vicinae|shell|docker) echo "==> $step"; "$step" ;;
        *) echo "install.sh: unknown step '$step'" >&2; exit 1 ;;
    esac
done
