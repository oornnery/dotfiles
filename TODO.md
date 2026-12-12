# TODO

## Debian

The same dotfiles on Debian (WSL first, maybe a server later):

- `setup/debian-wsl.sh`, like `setup/arch-wsl.sh`: user, sudo, locale,
  `/etc/wsl.conf`, the Docker fixes.
- Package lists for apt (`packages/apt.txt`). Many tools are old or missing in
  Debian: helix, zellij, yazi, starship, atuin, eza... come from their releases,
  from mise, or from cargo. Decide which one per tool.
- `install.sh packages` picks pacman or apt by the machine.
- `update`: apt as a source (`apt list --upgradable`).

## Quickshell (maybe)

Omarchy 4 (August 2026) moved its desktop to Quickshell: one QML process for
the bar, menus, notifications, pop-ups, lock screen, launcher and password
prompts. The same could happen here, one piece at a time. Not now: what we
have works and is tested, it is all to rewrite in QML, and one process for
everything goes down all at once (Omarchy 4.0 had a memory leak that did
that).

What could move, and the Quickshell module (v0.3.2) that does it:

| Today | Quickshell | Notes |
| ----- | ---------- | ----- |
| waybar, its menus and `bar` | `PanelWindow`, `PopupWindow`; `Quickshell.Hyprland` (workspaces, monitors), `Services.SystemTray` + `DBusMenu`, `Services.Mpris`, `Services.Pipewire`, `Services.UPower`, `Networking`, `Bluetooth` | The core, and the biggest win: menus of our own (submenus, sliders, and switches that show what is on, such as Wi-Fi and Bluetooth: waybar's crash on submenus and read the menu file once, so they show no state), the calendar on hover without waybar's bug |
| swaync | `Services.Notifications` (`NotificationServer`) | The pop-ups, the center, do not disturb, the quick toggles |
| swayosd | a `PanelWindow` + `Services.Pipewire`; brightness through `brightnessctl` (`Process`) | The volume and brightness pop-up |
| hyprlock | `Wayland.WlSessionLock` + `Services.Pam` | The lock screen |
| hyprpolkitagent | `Services.Polkit` | The password prompts |
| hypridle, the cup in the bar | `Wayland.IdleMonitor`, `Wayland.IdleInhibitor` | Lock, screen off, suspend; check the lock before suspend (logind), which hypridle does today |
| the power menu (bar, Vicinae) | a QML menu | Lock, suspend, log out, reboot, power off |
| the wallpaper grid (Vicinae) | a QML grid (`FileView`, `Process`) | Setting it stays with `wallpaper` (awww, mpvpaper) |
| `pomodoro`, `power-profile`, `keyboard-layout` | widgets: a `Timer`, `Services.UPower` (`PowerProfiles`), `Quickshell.Hyprland` | The scripts become part of the bar |
| `screenshot`: picking the area | `Wayland.ScreencopyView` (the screen frozen while you pick) | grim, slurp and satty (marking it up) stay |
| `theme` for the desktop | one colors file that the shell watches (`FileView`) | waybar.css, swaync.css, swayosd.css and hyprlock.conf become one template, and nothing to reload |

What stays: Hyprland, hyprsunset (night light), awww and mpvpaper, grim,
slurp, satty, hyprpicker, the terminal apps, the COSMIC session. Vicinae stays
too: an app launcher is easy in QML, but its extensions (clipboard history,
emoji, docs, keys, snippets, the store) are not.

How, if it happens: in a branch, the bar first (with notifications and the
pop-up, which share its look), then the lock, polkit and idle; each step takes
a package out of `packages/desktop.txt`. Or a ready-made shell
(DankMaterialShell, Omarchy's own), with its own look: then `theme` needs a
template for it.

## Maybe

Left out when the repo started over; bring back only if missed:

- `windows`: install winget packages by group (core, dev, game...).
- Automount: a service that mounts Windows drives plugged in after WSL started.
- Screen recording and OCR in the desktop (wf-recorder, tesseract).
- A game mode for Hyprland.
- The Windows Terminal colors following `theme`.
