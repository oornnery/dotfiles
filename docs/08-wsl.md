# WSL

The same dotfiles on Arch inside WSL 2, without the desktop: Windows gives the
terminal, the browser and the window manager. `install.sh` sees WSL on its own,
skips the desktop packages and links the `wsl` package (`browser`, `windows`).

## A new Arch on WSL

The Arch image of WSL is bare: `base`, root and nothing else. `setup/arch-wsl.sh`
does what the ArchWiki page "Install Arch Linux on WSL" leaves to you.

From PowerShell:

```powershell
wsl --install archlinux
```

In the Arch shell that opens (as root):

```bash
curl -fsSLO https://raw.githubusercontent.com/oornnery/dotfiles/dev/setup/arch-wsl.sh
bash arch-wsl.sh <user>
```

Then `wsl --terminate archlinux` from PowerShell, open Arch again (you are the
user now) and:

```bash
cd ~/dotfiles && ./install.sh
```

## What arch-wsl.sh does

| Step | Why |
| ---- | --- |
| pacman keyring, `archlinux-keyring`, `pacman -Syu` | The image may come without keys and old |
| `base-devel sudo git zsh openssh man-db xdg-utils` | What `install.sh` needs to start |
| Locales en_US and pt_BR, `LANG=en_US.UTF-8` | `/etc/default/locale` points to `/etc/locale.conf`, so WSL stops taking it from Windows |
| The user, in `wheel`, with sudo | The image has only root |
| Passwords of the user and of root | sudo asks for the first |
| `/etc/wsl.conf` | systemd, the default user, Windows drives with Linux permissions, no Windows `PATH` |
| `mount-root-rshared.service` | Docker needs `/` mounted rshared |
| `systemd-networkd-wait-online` off | It holds Docker back forever on WSL |
| Lingering for the user | `systemctl --user` and `/run/user/<uid>` work without a real login |
| Clones the dotfiles | Branch `dev`; `BRANCH=` for another |

Settings: `USER_UID=1001` when another distro with systemd already has a user
1000 (WSL cannot run two at once with the same UID), `LOCALES="pt_BR.UTF-8
en_US.UTF-8"` for Portuguese as `LANG`. Running it again is safe.

## The two config files

| File | Side | In the repo | After a change |
| ---- | ---- | ----------- | -------------- |
| `/etc/wsl.conf` | This distro | written by `setup/arch-wsl.sh` | `wsl --terminate archlinux` |
| `%USERPROFILE%\.wslconfig` | The VM: 6 GB, 4 CPUs, mirrored network, sparse disk | `windows/wsl/.wslconfig` | `windows push`, then `wsl --shutdown` |

`appendWindowsPath=false`: Windows programs are not in `PATH` (it makes every
command lookup slow). Call them by path, `/mnt/c/Windows/explorer.exe .`, or
through `browser` for links.

## The Windows side: windows

`windows/` in the repo has the Windows configs: Windows Terminal (Arch as the
default profile), PowerShell, GlazeWM, YASB, `.wslconfig`, and the winget
packages and settings.

| Command | Does |
| ------- | ---- |
| `windows` | Compares them with the ones on Windows |
| `windows push` | Copies the ones you pick; the file replaced stays as `.bak.<date>` |
| `windows pull` | Shows what changed on Windows and brings back the ones you pick |
| `windows export` | Saves the installed winget packages in `windows/winget/packages.json` |
| `windows restore` | Installs every saved winget package (a new Windows) |
| `windows settings` | Dark mode, taskbar, developer mode... (`-n` only tests) |

The Windows user folder is found under `/mnt/c/Users`; `WIN_HOME=` for another.
The repo is public: look at what `windows pull` brings before committing.

## From PowerShell

| Command | Does |
| ------- | ---- |
| `wsl --shutdown` | Stops WSL; the next terminal starts it with the new config |
| `wsl --terminate archlinux` | Stops only Arch |
| `wsl -u root` | Root without a password, when sudo breaks |
| `wsl --manage archlinux --set-default-user <user>` | The user WSL logs in as |
| `wsl --list --verbose` | Distros, their state and WSL version |
| `wsl --update` | WSL and its kernel |
| `wsl --export archlinux D:\arch.tar` | A full copy of the distro |
| `wsl --import arch2 C:\WSL\arch2 D:\arch.tar` | That copy as a new distro |

## Files and drives

- Work on the Linux side (`~/projects`): files under `/mnt/c` are much slower.
- Linux files from Windows: `\\wsl.localhost\archlinux\home\<user>` in Explorer.
- `wslpath -w .` gives the Windows path of a folder; `wslpath -u 'C:\...'` the
  other way.
- A drive plugged in after WSL started is not in `/mnt`: `sudo mkdir -p /mnt/e
  && sudo mount -t drvfs E: /mnt/e`, or `wsl --shutdown` and open again.

## When something is off

| Symptom | Try |
| ------- | --- |
| A change in `wsl.conf` did nothing | `wsl --terminate archlinux` |
| Links do not open | `echo $BROWSER` in a new shell: `~/.local/bin/browser` |
| Docker does not start | `systemctl status mount-root-rshared docker` |
| `systemctl --user` fails | `loginctl enable-linger $USER` |
| `newuidmap: Could not set caps` (rootless podman) | `sudo pacman -S shadow` again |
| The clock is behind after sleep | `sudo hwclock -s` |
| GUI apps (WSLg) are slow or black | `mesa` and `vulkan-dzn`; `GALLIUM_DRIVER=d3d12` |
