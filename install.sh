#!/usr/bin/env bash
# Set up this machine from ~/dotfiles. Every step is safe to run again.
#
#   ./install.sh [-y]             all the steps below, in order
#   ./install.sh [-y] <step>...   only these: packages links folders browser theme vicinae shell services
#
# -y answers yes to pacman and paru (an unattended run).
#
# The machine is the desktop or WSL, found on its own: on WSL the desktop
# packages (packages/desktop.txt, hyprland, vicinae, walker, alacritty) are
# skipped and the wsl package is linked instead. A bare Arch on WSL gets here
# through setup/arch-wsl.sh first.
#
# Links: every folder here but packages/, docs/, extensions/, windows/ and
# setup/ is a GNU Stow package. .stowrc makes the target $HOME and links file by
# file (--no-folding), so the folders in $HOME stay real and what apps write
# there never lands in the repo.
set -euo pipefail
cd "$(dirname "$0")"

yes=()
if [ "${1:-}" = -y ]; then yes=(--noconfirm); shift; fi

# WSL sets WSL_DISTRO_NAME in what it starts; its kernel says microsoft.
is_wsl() { [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; }

# The names of a package list, without the comments.
names() { sed 's/#.*//' "packages/$1"; }

paru_bootstrap() {
    # paru itself comes from the AUR: built here as this user (makepkg will not
    # run as root), installed with sudo.
    local tmp
    tmp=$(mktemp -d)
    git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
    (cd "$tmp/paru-bin" && makepkg -si "${yes[@]}")
    rm -rf "$tmp"
}

# The packages of these lists that are not installed: pacman -T names them.
# Only those get installed, so a second run asks nothing; upgrading is the job
# of `update` (one package upgraded alone can break the others on Arch).
missing() {
    local list
    # shellcheck disable=SC2046  # one word per package
    pacman -T $(for list; do names "$list"; done) || true
}

packages() {
    local need
    need=$(missing pacman.txt)
    # shellcheck disable=SC2086
    if [ -n "$need" ]; then sudo pacman -S --needed "${yes[@]}" $need; fi
    command -v paru >/dev/null || paru_bootstrap
    if is_wsl; then need=$(missing aur.txt); else need=$(missing aur.txt desktop.txt); fi
    # shellcheck disable=SC2086
    if [ -n "$need" ]; then paru -S --needed "${yes[@]}" $need; fi
    echo "packages: every package of the lists is installed"
}

links() {
    local dirs=() dir
    for dir in */; do
        dir=${dir%/}
        case $dir in
            packages|docs|extensions|windows|setup) continue ;;   # not stow packages
            hyprland|vicinae|walker|alacritty) is_wsl && continue ;;   # the desktop only
            wsl) is_wsl || continue ;;                            # WSL only
        esac
        dirs+=("$dir")
    done
    # Stow will not replace a file that is already where a link goes: the copies
    # from /etc/skel, an older setup, an app that wrote its defaults. A dry run
    # names them (stow 2.3 and 2.4 word it differently); they move to a backup
    # folder, with their paths, and the links take their place.
    local backup target moved=0
    backup=$HOME/.local/state/dotfiles/backup/$(date +%Y%m%d-%H%M%S)
    while IFS= read -r target; do
        [ -e "$HOME/$target" ] || [ -L "$HOME/$target" ] || continue
        mkdir -p "$backup/$(dirname "$target")"
        mv "$HOME/$target" "$backup/$target"
        echo "links: ~/$target moved to the backup"
        moved=$((moved + 1))
    done < <(stow --no --restow "${dirs[@]}" 2>&1 | sed -n \
        -e 's/.* over existing target \(.*\) since .*/\1/p' \
        -e 's/.*existing target is [^:]*: \(.*\)/\1/p' | sed 's/ => .*//')
    [ "$moved" = 0 ] || echo "links: backup in $backup (compare, keep what you need, delete it)"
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

    # Clipboard history in COSMIC: it lets a clipboard manager read the clipboard
    # only when the session starts with this variable (Hyprland always lets it).
    # /etc/environment is read at login; it counts from the next one.
    grep -qx COSMIC_DATA_CONTROL_ENABLED=1 /etc/environment 2>/dev/null ||
        echo COSMIC_DATA_CONTROL_ENABLED=1 | sudo tee -a /etc/environment >/dev/null
}

shell() {
    [ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/zsh ] || chsh -s /usr/bin/zsh
}

# The home folders: Desktop, Documents, Downloads, Music, Pictures, Projects,
# Public, Templates, Videos, and the two the scripts save to. In a new home
# xdg-user-dirs makes them and ~/.config/user-dirs.dirs, in English, as the
# scripts expect. After that it would point a deleted one at $HOME, so they are
# made again from that file.
folders() {
    local conf=${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs dir
    [ -e "$conf" ] || LC_ALL=C.UTF-8 xdg-user-dirs-update
    while IFS='=' read -r _ dir; do
        dir=${dir//\"/}
        mkdir -p "${dir/\$HOME/$HOME}"
    done < <(grep '^XDG_[A-Z]*_DIR=' "$conf" 2>/dev/null)
    mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers"   # `screenshot`, `wallpaper`
}

# Links open in Helium (Super+B; Firefox, Super+Shift+B, for when it fails).
browser() {
    [ -e /usr/share/applications/helium.desktop ] || return 0
    [ "$(xdg-settings get default-web-browser 2>/dev/null)" = helium.desktop ] ||
        xdg-settings set default-web-browser helium.desktop
}

# On from the next boot, and started now. One that will not start is reported
# and the others still go.
start_service() {
    sudo systemctl enable --now "$1" && return
    echo "services: $1 did not start; why: journalctl -b -u $1" >&2
    # Updating the kernel deletes the modules of the one running, which Docker
    # (nf_tables) and others need until the reboot.
    if ! is_wsl && [ ! -d "/usr/lib/modules/$(uname -r)" ]; then
        echo "services: the kernel was updated; reboot and $1 starts on its own" >&2
    fi
}

services() {
    # Docker, and this user in its group (it counts from the next login).
    start_service docker.service
    grep -qw docker <<<"$(id -nG "$USER")" || sudo usermod -aG docker "$USER"
    is_wsl && return
    # Wi-Fi and Bluetooth (nmtui, bluetui); Arch leaves Bluetooth off.
    start_service NetworkManager.service
    start_service bluetooth.service
    # Power profiles (the bar and COSMIC's settings switch them).
    start_service power-profiles-daemon.service
    # The login screen: COSMIC's, unless the machine has one already.
    [ -e /etc/systemd/system/display-manager.service ] || sudo systemctl enable cosmic-greeter.service
    # The keyring (gnome-keyring: Claude Desktop's sign-in, the passwords apps
    # keep): logging in opens it with the same password, and changing the
    # password changes its too. COSMIC's login screen and the console both go
    # through /etc/pam.d/login. The dash: no error if gnome-keyring is removed.
    grep -q pam_gnome_keyring /etc/pam.d/login ||
        printf '%s\n' '-auth      optional     pam_gnome_keyring.so' \
            '-session   optional     pam_gnome_keyring.so auto_start' | sudo tee -a /etc/pam.d/login >/dev/null
    grep -q pam_gnome_keyring /etc/pam.d/passwd ||
        echo '-password  optional     pam_gnome_keyring.so' | sudo tee -a /etc/pam.d/passwd >/dev/null
}

steps=("$@")
if [ ${#steps[@]} -eq 0 ]; then
    if is_wsl; then
        steps=(packages links theme shell services)
    else
        steps=(packages links folders browser theme vicinae shell services)
    fi
fi
for step in "${steps[@]}"; do
    case $step in
        packages|links|folders|browser|theme|vicinae|shell|services) echo "==> $step"; "$step" ;;
        *) echo "install.sh: unknown step '$step'" >&2; exit 1 ;;
    esac
done
