#!/usr/bin/env bash
# Arch Linux on WSL, from the bare image to a machine ready for ./install.sh.
# The image (`wsl --install archlinux`) has only `base` and root: no user, no
# sudo, no git. This does what the ArchWiki page "Install Arch Linux on WSL"
# leaves to you. Run it as root, once; running it again is safe.
#
#   curl -fsSLO https://raw.githubusercontent.com/oornnery/dotfiles/dev/setup/arch-wsl.sh
#   bash arch-wsl.sh [user]
#
# Then, from PowerShell: wsl --terminate archlinux, open it again (as the user
# now) and run ~/dotfiles/install.sh.
#
# Settings, as environment variables:
#   USER_UID=1000    a distinct UID per distro when several run systemd at once
#   LOCALES="en_US.UTF-8 pt_BR.UTF-8"   generated; the first is LANG
#   BRANCH=dev       the branch of the dotfiles to clone
set -euo pipefail

user=${1:-${SUDO_USER:-}}
uid=${USER_UID:-1000}
locales=${LOCALES:-en_US.UTF-8 pt_BR.UTF-8}
branch=${BRANCH:-dev}
repo=https://github.com/oornnery/dotfiles.git

say() { printf '\n\033[1;34m==>\033[0m \033[1m%s\033[0m\n' "$*"; }
die() { echo "arch-wsl: $*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "run it as root (the image starts as root; or: wsl -u root)"
[ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/sys/kernel/osrelease ||
    die "this is not WSL"
if [ -z "$user" ]; then
    [ -t 0 ] || die "give the user name: bash arch-wsl.sh <user>"
    read -rp "User name: " user
fi
[[ $user =~ ^[a-z_][a-z0-9_-]*$ ]] || die "not a valid user name: $user"

# --- pacman --------------------------------------------------------------------
# The first start runs /usr/lib/wsl/first-setup.sh, which sets up the keyring;
# without it (an imported tarball, or it was skipped) pacman trusts nothing.
say "pacman keyring"
[ -s /etc/pacman.d/gnupg/trustdb.gpg ] || pacman-key --init
pacman-key --populate archlinux
# The keyring first: an image older than the newest packager keys fails otherwise.
pacman -Sy --noconfirm --needed archlinux-keyring
say "System upgrade and the base tools"
pacman -Su --noconfirm --needed base-devel sudo git zsh openssh man-db xdg-utils

# --- Locale --------------------------------------------------------------------
# WSL sets the locale from Windows unless /etc/default/locale says otherwise
# (ArchWiki: Adjust locale). The image ships C.UTF-8.
say "Locale: $locales"
for l in $locales; do
    sed -i "s/^#\s*\($l UTF-8\)/\1/" /etc/locale.gen
done
locale-gen
echo "LANG=${locales%% *}" > /etc/locale.conf
ln -sf /etc/locale.conf /etc/default/locale

# --- The user ------------------------------------------------------------------
if ! id "$user" >/dev/null 2>&1; then
    say "User $user (uid $uid)"
    # bash until install.sh links the zsh config and switches to it: a zsh
    # without ~/.zshrc opens its new-user wizard.
    useradd -m -u "$uid" -G wheel -s /bin/bash "$user"
else
    usermod -aG wheel "$user"
fi
echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/10-wheel
chmod 440 /etc/sudoers.d/10-wheel
visudo -cq

if [ -t 0 ]; then
    if [ "$(passwd -S "$user" | awk '{print $2}')" != P ]; then
        say "Password of $user (sudo asks for it)"
        passwd "$user"
    fi
    if [ "$(passwd -S root | awk '{print $2}')" != P ]; then
        # The way back if sudo ever breaks is `wsl -u root`, which needs none,
        # but some tools ask for it.
        say "Password of root"
        passwd root
    fi
else
    echo "No terminal: set the passwords later with 'passwd $user' and 'passwd'." >&2
fi

# --- /etc/wsl.conf -------------------------------------------------------------
# systemd (the image already has it), the user WSL logs in as, Windows drives
# with Linux permissions, and no Windows folders in PATH: they make every
# command lookup slow. Windows programs are called by path, or through
# ~/.local/bin/browser for links.
say "/etc/wsl.conf"
cat > /etc/wsl.conf <<EOF
[boot]
systemd=true

[user]
default=$user

[automount]
enabled=true
options=metadata

[interop]
enabled=true
appendWindowsPath=false
EOF

# --- systemd -------------------------------------------------------------------
say "systemd: Docker fixes and lingering"
# Docker wants / mounted as rshared; WSL mounts it private (ArchWiki: Troubleshooting).
cat > /etc/systemd/system/mount-root-rshared.service <<'EOF'
[Unit]
Description=Mount / as rshared, for Docker

[Service]
Type=oneshot
ExecStart=/bin/mount --make-rshared /

[Install]
WantedBy=local-fs.target
EOF
systemctl enable mount-root-rshared.service
# docker.socket waits for systemd-networkd-wait-online, which never comes on WSL.
systemctl disable systemd-networkd-wait-online.service 2>/dev/null || true
# A full user session (systemctl --user, /run/user/<uid>) without a real login.
mkdir -p /var/lib/systemd/linger
touch "/var/lib/systemd/linger/$user"

# --- The dotfiles --------------------------------------------------------------
home=$(getent passwd "$user" | cut -d: -f6)
if [ ! -d "$home/dotfiles/.git" ]; then
    say "Cloning the dotfiles ($branch) into $home/dotfiles"
    sudo -u "$user" git clone --branch "$branch" "$repo" "$home/dotfiles"
fi

say "Done"
cat <<EOF
Next:
  1. In PowerShell: wsl --terminate ${WSL_DISTRO_NAME:-archlinux}   (WSL reads wsl.conf at start)
  2. Open it again: you are $user now.
  3. cd ~/dotfiles && ./install.sh   (packages, links, theme, zsh, Docker)
EOF
