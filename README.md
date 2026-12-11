# dotfiles

Arch Linux, Hyprland, zsh and bash, Helix and Neovim, Zellij, Alacritty. Each
folder is a GNU Stow package; there is no framework around them.

## New machine

```bash
git clone https://github.com/oornnery/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh
```

`install.sh` runs these steps, each safe to repeat; `./install.sh links` runs one:

| Step | What it does |
| ---- | ------------ |
| `packages` | `pacman` and `paru` install `packages/pacman.txt` and `packages/aur.txt` |
| `links` | `stow` links every package into `$HOME` |
| `theme` | the first theme (catppuccin), when there is none yet |
| `shell` | zsh as the login shell |
| `docker` | the docker service, and your user in the docker group |

When stow stops on a file that already exists (a `~/.bashrc` you wrote by hand),
take the repo's version with `stow --adopt <package>` (it moves your file into the
repo), look at the difference with `git diff`, and `git restore .` to keep the
repo's.

## Packages

| Package | Links | Notes |
| ------- | ----- | ----- |
| `shell` | `~/.config/shell/` | env, aliases, functions and tools, shared by zsh and bash |
| `zsh` | `~/.zshenv`, `~/.zshrc`, `~/.zsh_plugins.txt` | plugins through antidote |
| `bash` | `~/.bashrc`, `~/.bash_profile`, `~/.inputrc` | |
| `starship` | `~/.config/starship.toml` | the prompt of both shells |
| `git` | `~/.gitconfig` | delta as the pager |
| `helix` | `~/.config/helix/` | |
| `nvim` | `~/.config/nvim/init.lua` | one file: built-in LSP and completion, a few plugins |
| `vim` | `~/.vimrc` | no plugins |
| `zellij` | `~/.config/zellij/` | `dev` opens the dev layout |
| `alacritty` | `~/.config/alacritty/` | |
| `themes` | `~/.config/themes/` | palettes and templates of `theme` |
| `hyprland` | `~/.config/{hypr,waybar,mako,walker}/` | the desktop, see below |
| `bin` | `~/.local/bin/` | the scripts, see below |
| `claude` | `~/.claude/` | CLAUDE.md, settings, hooks, agents, skills |
| `opencode` | `~/.config/opencode/` | |
| `agents` | `~/.agents/skills/` | skills shared by Claude and opencode |
| others | `atuin`, `bat`, `fastfetch`, `herdr`, `lazygit`, `mise`, `pet`, `yazi` | |

`.stowrc` links file by file (`--no-folding`): the folders in `$HOME` stay real,
so what the apps write next to their config never lands in the repo.

Machine-only shell config goes in `~/.config/shell/local.sh` (not in the repo);
API keys in `~/.config/ai/env` (`chmod 600`).

## Hyprland

At the login screen (cosmic-greeter, or any other) pick **Hyprland (uwsm-managed)**;
COSMIC stays there as the other session. `Super+/` lists every key, with the
descriptions written in `hypr/binds.lua`.

| File | What is in it |
| ---- | ------------- |
| `hypr/hyprland.lua` | loads the others, then the colors of the theme |
| `hypr/input.lua` | keyboards (US by default, ABNT2 for the laptop's own), touchpad |
| `hypr/monitors.lua` | `preferred, auto` for every screen; examples for fixed ones |
| `hypr/binds.lua` | the keys |
| `hypr/rules.lua` | which windows float |
| `hypr/autostart.lua` | waybar, mako, hypridle, swayosd, polkit, walker |
| `hypr/hypridle.conf`, `hypr/hyprlock.conf` | lock at 5 min, screen off at 5.5, suspend at 30 |

The keyboard is set per device: `hyprctl devices` shows the names, and
`input.lua` gives the laptop keyboard its own layout.

## Scripts

All in `bin/.local/bin/`, short enough to read.

| Script | What it does |
| ------ | ------------ |
| `theme` | switches the colors of everything (below) |
| `power-menu` | lock, suspend, log out, reboot, power off (`Super+Escape`) |
| `screenshot` | an area, or the screen with `screenshot screen`, edited in satty |
| `keybinds` | the Hyprland keys, searchable (`Super+/`) |
| `claude-mcp` | adds the MCP servers of `~/.claude/mcp/servers.json` to Claude Code |

## Themes

```bash
theme               # pick one with fzf
theme tokyo-night   # switch to one
theme -l            # list them
```

A theme is one file: `themes/.config/themes/<name>/colors.toml`, in the format
[Omarchy](https://github.com/basecamp/omarchy/tree/master/themes) uses, so any
of its themes can be copied in. `theme` fills each template of
`themes/.config/themes/templates/` with those colors and writes the result to
`~/.local/state/theme/`, where the apps read it. Helix, Neovim, Alacritty,
Hyprland, waybar, mako and walker switch at once; Zellij on its next session.

Everything else uses the 16 terminal colors (starship, fzf, bat, delta, lazygit,
fastfetch, herdr), so it follows Alacritty.
