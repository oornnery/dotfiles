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

## More of the desktop in Noctalia (maybe)

Noctalia ([docs](docs/10-noctalia.md)) took the bar, the notifications, the
volume pop-up and the launcher. It could take more, each one taking a program
out of `packages/desktop.txt`; each stays with its own program for now because
it works and is tested:

| Today | In Noctalia | Notes |
| ----- | ----------- | ----- |
| hyprlock | its lock screen (`[lockscreen]`) | It would also take logind's lock from hypridle |
| hyprpolkitagent | `polkit_agent = true` | The password prompts |
| hypridle | its idle settings | Lock, screen off, suspend; check the lock before suspend, which hypridle does today |
| `wallpaper` (awww, mpvpaper) | its wallpaper (`[wallpaper]`) | Videos as wallpapers are mpvpaper's |
| `nightlight` (hyprsunset) | its night light | Only one may tint the screen |
| The count of `update` and the minutes of `pomodoro` | a block that shows a script's output, if a later version has one | Buttons without them today |

## Maybe

Left out when the repo started over; bring back only if missed:

- `windows`: install winget packages by group (core, dev, game...).
- Automount: a service that mounts Windows drives plugged in after WSL started.
- Screen recording and OCR in the desktop (wf-recorder, tesseract).
- A game mode for Hyprland.
- The Windows Terminal colors following `theme`.
