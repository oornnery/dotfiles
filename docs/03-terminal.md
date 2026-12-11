# Terminal

Alacritty is the terminal, Zellij the multiplexer, yazi the file manager and
lazygit the git screen. They all take their colors from `theme`.

## Alacritty

FiraCode Nerd Font 11, no window decorations, colors imported from
`~/.local/state/theme/alacritty.toml`. Selecting text copies it.
`Shift+Enter` sends a newline without running the line (for multi-line
prompts in claude and opencode). The config reloads by itself.

## Zellij

Zellij shows its own keys in the bar at the bottom. The modes:

| Keys | Mode |
| ---- | ---- |
| `Ctrl+P` | Panes: `n` new, `x` close, `f` full screen, `w` floating |
| `Ctrl+T` | Tabs: `n` new, `x` close, `r` rename, `1`-`9` go |
| `Ctrl+N` | Resize |
| `Ctrl+H` | Move panes |
| `Ctrl+S` | Scroll and search the output |
| `Ctrl+O` | Sessions: `d` detach, `w` session manager |
| `Ctrl+G` | Lock: every key goes to the app (for helix and nvim) |
| `Ctrl+Q` | Quit |

Without a mode: `Alt+N` new pane, `Alt+h/j/k/l` focus, `Alt+F` floating panes,
`Alt+=`/`Alt+-` resize. Added here: `Alt+E` opens yazi and `Alt+G` lazygit,
both floating.

## The dev layout

`dev` in a project folder opens (or comes back to) a Zellij session named after
the folder, with three tabs: **code** (yazi on the left, helix on the right),
**git** (lazygit) and **shell**. Inside Zellij, `dev` adds those tabs for the
current folder. The layout is `zellij/.config/zellij/layouts/dev.kdl`.

## yazi

`y` in the shell, `Super+E` in the desktop, `Alt+E` in Zellij, `Ctrl+Y` in
Helix (to pick a file). `F1` lists every key.

| Keys | Does |
| ---- | ---- |
| `h/j/k/l` | Up a folder, down, up, enter |
| `Enter` | Open (text files in Helix) |
| `Space` | Select |
| `y` / `x` / `p` | Copy / cut / paste |
| `d` / `D` | To the trash / delete for good |
| `a` / `r` | Create (end with `/` for a folder) / rename |
| `/` | Find in this folder |
| `s` / `S` | Search names (fd) / contents (ripgrep) |
| `z` / `Z` | Jump with zoxide / with fzf |
| `.` | Show hidden files |
| `t`, `1`-`9` | New tab, go to tab |
| `q` | Quit |

Images, PDFs, archives and code show in the preview.

## lazygit

`lg` in the shell, `Alt+G` in Zellij, the git tab of `dev`. `?` lists the keys
of the panel you are in. The most used: `Space` stage, `c` commit, `P` push,
`p` pull, `Enter` open, `Esc` back. Diffs go through delta.

## herdr

A multiplexer for coding agents: tmux, made for claude and opencode. The
plugin keys added here (install the plugins with the "herdr plugins" pet
snippet):

| Keys | Does |
| ---- | ---- |
| `prefix+t` | Navigate workspaces, sessions, projects |
| `prefix+Shift+t` | The same, in a side pane |
| `prefix+l` | Jump back to the previous workspace |
| `prefix+m` | Search the history of agent sessions |
