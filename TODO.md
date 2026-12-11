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

## Maybe

Left out when the repo started over; bring back only if missed:

- `windows`: install winget packages by group (core, dev, game...).
- Automount: a service that mounts Windows drives plugged in after WSL started.
- Screen recording and OCR in the desktop (wf-recorder, tesseract).
- Do not disturb for mako, power profiles, a game mode for Hyprland.
- The Windows Terminal colors following `theme`.
