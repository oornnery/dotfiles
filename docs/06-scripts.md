# Scripts

Every script is short enough to read in a minute. The ones you run are in
`bin/.local/bin/` (in `PATH`); the setup is `install.sh`.

## install.sh

```bash
cd ~/dotfiles && ./install.sh          # everything, in order
./install.sh links theme               # only these steps
```

| Step | Does |
| ---- | ---- |
| `packages` | Installs `packages/pacman.txt` with pacman and `packages/aur.txt` with paru |
| `links` | Links every package into `$HOME` with stow |
| `theme` | Sets the first theme (catppuccin), when there is none yet |
| `vicinae` | Makes Vicinae read the repo's settings, builds the extension, installs the store extensions of `packages/vicinae.txt` |
| `shell` | Makes zsh the login shell |
| `docker` | Starts docker and adds you to its group |

Every step can run again. After a `git pull`: `./install.sh packages links
vicinae`.

## theme

Switches the colors of everything. See the Themes page.

## screenshot

```bash
screenshot           # pick an area (Esc cancels)
screenshot screen    # the whole screen
```

Opens the image in satty to mark it up: `Enter` copies, `Ctrl+S` saves to
`~/Pictures/Screenshots`. `Print` and `Shift+Print` in the desktop.

## claude-mcp

Adds the MCP servers of `~/.claude/mcp/servers.json` to Claude Code (user
scope). Run it after changing that file.

## The Vicinae extension

`extensions/dotfiles/` holds three Vicinae commands, in TypeScript:

| Command | Keys | Shows |
| ------- | ---- | ----- |
| Dotfiles Docs | `Super+F1` | These pages, one item per section |
| Hyprland Keys | `Super+/` | `hyprctl binds`, with the descriptions of `binds.lua` |
| Snippets | `Super+Shift+/` | The pet snippets |

The docs and snippets are read when the command opens, so editing a page
needs no rebuild. After changing the code: `./install.sh vicinae` (or
`npm run build` in that folder).

## Add a page to the docs

A Markdown file in `docs/`, named with a number for its place in the list.
`# Title` names the page; each `## Section` becomes one item in `Super+F1`.
Images go in `docs/img/` and are written as `![](img/name.png)`.
