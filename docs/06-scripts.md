# Scripts

Every script is short enough to read in a minute. The ones you run are in
`~/.local/bin` (in `PATH`): `bin/` has those of every machine, `hyprland/` those
of the desktop and `wsl/` those of WSL. The setup is `install.sh`.

What they share is in `~/.local/lib/dots/` (`bin/.local/lib/dots/`), loaded with
`dots_load`:

| File | Has |
| ---- | --- |
| `core.sh` | the paths (`DOTFILES`, `DOTS_LIB`, `DOTS_STATE`), `has`, `is_wsl`, `desktop`, `die`, `toml_get`, `dots_load` |
| `ui.sh` | every question and what is shown: `ui_pick` (a list, with a picture or a preview of each), `ui_pick_many`, `ui_spin`, `ui_markdown` (glow), `ui_notify` |
| `ui/fzf.sh`, `ui/noctalia.sh` | the programs that answer: fzf in a terminal; from a key, Noctalia's launcher (`noctalia dmenu`: text only, one at a time). `DOTS_UI=<name>` picks one; another program is another file with the same two functions |
| `apps.sh` | loading a part of the desktop again: `dots reload`, `dots pull` and `theme` |
| `commands/` | one file per `dots` command |
| `theme/` | the parts of `theme`: `state.sh` (the theme in use, the look), `options.sh`, `icons.sh`, `previews.sh`, `colors.sh` (the colors picker), `render.sh` (the templates), `apply.sh` (the apps) |

`docs` and `keys` are fzf screens of their own (binds, a reading pane), not
lists, so they call fzf themselves.

## dots

One door to all of them. Alone it opens a menu (fzf); with a command it runs
that command's file, `~/.local/lib/dots/commands/<name>.sh`. Its first lines
say what it does, its group (look, help, system, repo), where it runs (`#
only: desktop` or `wsl`) and the terminal it needs (`# terminal: no` or
`hold`): the menu, `dots help` and the completion read them, so a new command
is a new file. From a key (`Super+Alt+Space`, the system menu) the menu is the
menus panel at its Dots tab; a command that needs a terminal opens in a floating one, which
`hold` keeps open to read what it printed. The ones that are scripts of their own
(`theme`, `update`...) run them, so each still works alone.

```bash
dots                  # the menu: pick what to do
dots theme nord       # = theme nord
dots pull             # after a change in the repo: pull it and apply it all
dots reload noctalia  # load one part again (hypr, noctalia, shell... or all)
dots help             # the commands, by group
dots help theme       # the docs of one: its section here, in glow
```

| Command | Does |
| ------- | ---- |
| `docs`, `theme`, `update`, `wallpaper`, `keys`, `windows` | The scripts below, with the same arguments |
| `tui` | Pick a terminal app and open it (`Alt+U`): yazi, lazygit, btop... the installed ones |
| `reload [what]` | Load a part again: `hypr`, `noctalia` (its config and colors; started when it is not running), `hypridle`, `shell`, `wallpaper`, `portal` (screen sharing), `audio` (PipeWire), or `all` (the desktop ones and the shell) |
| `edit` | Pick a file of the repo and open it in the editor |
| `status` | What changed in the repo and was not committed or pushed |
| `usage [args]` | Tokens used per day, by model (`ccusage`; `blocks --live` for the 5-hour window) |
| `link` | Link the repo into `$HOME` again (`install.sh links`), after adding or moving files |
| `pull` | The one command after a change: `git pull`, then what changed since the last `dots pull` (so a `git pull` of your own counts too): `install.sh packages links`, the theme again, a reload of the desktop parts, and of the shell when its files changed |
| `install [step]...` | `install.sh` |
| `test [what]` | `setup/test.sh` |

Tab completes the commands, the themes and what `reload` knows. `dots reload
shell` restarts the shell you are in: a script cannot, so the `dots` function
of the shell does it when the script asks.

## install.sh

```bash
cd ~/dotfiles && ./install.sh          # everything, in order
./install.sh links theme               # only these steps
./install.sh -y packages               # no questions from pacman and paru
```

| Step | Does |
| ---- | ---- |
| `packages` | What is missing of `packages/pacman.txt` with pacman; paru (built from the AUR when missing); what is missing of `packages/aur.txt` and, on the desktop, `packages/desktop.txt`. Upgrades are `update`'s |
| `links` | Links the packages into `$HOME` with stow: on WSL without `hyprland` and `alacritty`, and with `wsl`. A file already in the way moves to `~/.local/state/dotfiles/backup/<date>/` first |
| `folders` | The desktop's home folders: Desktop, Documents, Downloads, Music, Pictures, Projects, Public, Templates, Videos (xdg-user-dirs, in English), and `~/Pictures/Screenshots` and `~/Pictures/Wallpapers`. A folder deleted later comes back. The wallpapers stay out of the repo: copy yours into `~/Pictures/Wallpapers` |
| `browser` | Links open in Helium (`xdg-settings`), on the desktop |
| `theme` | Sets the first theme (catppuccin), when there is none yet |
| `shell` | Makes zsh the login shell |
| `services` | Docker, and you in its group; on the desktop also NetworkManager, Bluetooth, COSMIC's login screen (when there is no other) and the keyring opened at login (`/etc/pam.d/login`) |

The machine is the desktop or WSL, found on its own (`$WSL_DISTRO_NAME`). Every
step can run again. After a `git pull`, or instead of it: `dots pull`, which also applies the theme and reloads what changed.

## setup/test.sh

The checks of the repo, to run after changing it. Your `$HOME` is never
touched: the links go to a temporary folder, the installs into containers.

```bash
setup/test.sh                  # the quick checks, in seconds
setup/test.sh wsl              # the bare Arch WSL image: arch-wsl.sh, then install.sh
setup/test.sh desktop          # plain Arch, install.sh as on the PC (a few GB)
setup/test.sh wsl links theme  # only these install.sh steps
```

The quick ones read every file without running it, then try the links and
the themes in a temporary home:

| Check | With |
| --- | --- |
| the shell scripts | `shellcheck`, and `zsh -n` on the zsh and shell files |
| the scripts in `.local/bin` are executable | |
| the TOML, JSON, JSONC, YAML and Lua files parse | `python3` (`python-yaml` for YAML), `luac` |
| the Noctalia plugin: each `require` is a file, the Luau compiles | `luau-compile` |
| zellij takes its config and layouts | `zellij setup --check` |
| the GitHub workflows | `actionlint` |
| the links in the docs lead somewhere | |
| `install.sh links` for the desktop and for WSL, no broken link | `stow` |
| every theme fills every template, and what it writes parses | |
| the Hyprland config loads, every key described, none bound twice | `lua`, or Neovim's |
| Noctalia takes its config, the theme's file and the plugin | `noctalia config validate`, `noctalia plugins lint` |
| every theme gives Claude Desktop its look | `node` |

A check whose tool is not installed is skipped, in yellow. The containers
(podman or docker) run the real install and then check the packages, the
links, that zsh and bash start without errors, `update` and the theme. Their
logs: `~/.cache/dotfiles-test/`.

GitHub runs the quick ones on every push (`.github/workflows/test.yml`), in an
Arch container with all of those tools: there a skipped check fails, so a tool
missing from the workflow's list shows.

## update

```bash
update           # what is pending, then pick what to upgrade
update list      # only the list (-r scans first)
```

Looks at pacman, the AUR (paru), mise, npm and uv tools. A new terminal shows
one line under fastfetch, `12 updates (pacman 9, aur 2, npm 1) · update`, read
from a cache that rescans in the background every 6 hours. The box on the bar
of Hyprland runs `update` in a floating terminal (`bar update`).

## docs and keys

```bash
docs                 # the docs, one line per section; type to search
docs wallpaper       # start with a search
keys                 # every key: Hyprland, the shell, the terminal apps, the editors
```

The terminal side of `Super+F1` and `Super+/`, in fzf. In `docs`, the section
shows on the right, rendered by glow in the terminal's colors (the style is
`glow/.config/glow/style.json`); `Enter` or a double click reads it in glow,
`Ctrl+O` the whole page, `Ctrl+E` edits the page there.

`keys` (`Alt+?`) lists every key in one place: Hyprland's while it runs, live
from `hyprctl binds`, then the rows of every "Keys" table in these docs (shell,
Zellij, yazi, herdr, Helix, Neovim, opencode). A new table in the docs shows up
there by itself. `Enter` copies the keys.

## theme

Switches the colors of everything, and the look on top of them. Alone it is
one menu: the colors (fzf, the palette of each theme on the right), dark or
light, the icons of apps and files, and the interface (the corners, the font,
the bar's labels and background), each with the one in use. `theme <name>`,
`theme toggle`, `theme icons [name]`, `theme interface shape|font|labels|background
[value]` go straight there. See the Themes page.

## screenshot

```bash
screenshot             # pick an area (Esc cancels)
screenshot window      # click a window
screenshot screen      # the whole screen
screenshot screen 5    # the whole screen in 5 seconds
```

Opens the image in satty to mark it up: `Enter` copies, `Ctrl+S` saves to
`~/Pictures/Screenshots`. `Print`, `Ctrl+Print` and `Shift+Print` in the
desktop, and the screenshot button of the bar.

## workspace

```bash
workspace send right   # this workspace's windows to the screen at the right
workspace swap         # the screens trade windows (round, with more than two)
```

`Super+Alt+←` and `Super+Alt+→` send, `Super+Alt+↓` swaps.

## pomodoro

```bash
pomodoro              # start, pause, go on
pomodoro start 50     # focus for 50 minutes (25 with no number)
pomodoro break        # a break now
pomodoro skip         # end this part (focus -> break -> stop)
pomodoro stop         # stop, and count from zero again
pomodoro status       # what it is doing
```

25 minutes of focus, then a 5 minute break (15 after every fourth focus), each
end in a notification with a sound; a ticker in the background ends each part
on time (`pomodoro status` says what is left).
The lengths: `POMODORO_FOCUS`, `POMODORO_BREAK`, `POMODORO_LONG`, in minutes.

## bar, power-profile, nightlight

What the bar's buttons and the keys run when it is more than one command:

| Command | Does |
| ------- | ---- |
| `bar tui <app>` | A terminal app in a floating window (btop, nmtui, bluetui...) |
| `bar update` | `update` in a floating window |
| `bar wifi`, `bar bluetooth` | Turn them on or off, with a notification |
| `bar airplane` | Airplane mode: every radio and Bluetooth off, or the radios on again |
| `bar ip` | Copy the IP address |
| `bar battery` | The charge, the health and the power drawn now, in a notification |
| `bar info` | fastfetch in a floating window |
| `bar agenda`, `bar todo` | The next 7 days, or the to-dos, of calcurse in a notification |
| `bar clear` | Empty the clipboard |
| `power-profile` | The next power profile, named in a notification (`power-profile balanced`: that one). Noctalia's `[hooks]` run `power-profile unplugged` when the cable comes out (power saver, the screen at 40% at most, a video wallpaper frozen) and `plugged` when it returns (all as before); `sync` picks one of the two when Noctalia starts |
| `nightlight` | The night light on or off: hyprsunset at 4500 K (`on`, `off`, `status`). `Super+N`, the bar's sunset button, and the theme menu run it |
| `claude-pending` | What Claude Code waits for you to approve, and its sessions: hooks in `claude/.claude/settings.json` record them, the bar's hand button (only while something waits) opens the panel; a click goes to the window. Allow and Deny answer from the panel (the session's dialog still works); any process of yours can answer the same way, an agent with a shell included |

## wallpaper

```bash
wallpaper ~/Pictures/Wallpapers/city.mp4   # a video
wallpaper ~/Pictures/Wallpapers/rain.gif   # an animated GIF
wallpaper random                           # any one from the folder
wallpaper                                  # pick one, previews on the right
```

Images and GIFs go through awww (with a transition), videos through mpvpaper:
no sound, in a loop, paused while windows cover it. A video plays from a lighter
copy (big enough to fill the monitors, the ultrawide included; at most 30 fps), made once in the background
into `~/.cache/wallpaper`; until it is ready the video itself plays. The files live in
`~/Pictures/Wallpapers`; `Super+Ctrl+W` lists them in the menus panel, with their picture,
`Super+Ctrl+Shift+W` takes a random one. Hyprland sets the last one again when it
starts. A subfolder with the name of a theme (`~/Pictures/Wallpapers/nord/`)
goes with it: `theme nord` takes a wallpaper from there.

## keyboard-layout

Switches every keyboard to its next layout (US ↔ ABNT2) and names it in a
notification. `Super+Space` and a click on the layout in the bar run it.

## window-move

`Super+Shift` and an arrow (or h j k l) move the window that way; at the edge
of a screen it goes to the next one. With nothing that way it turns the split
and moves again: `Super+Shift+↓` on the left of two windows puts it below the
other, `Super+Shift+→` puts them side by side again.

## panel and launcher

`panel` starts Noctalia (`panel start`, at login), gives it the colors of
`theme` (`panel theme`) and the keys of `binds.lua` (`panel key <what>`).
`launcher [list]` opens the repo's menus panel at a tab: the apps, `keys`,
`docs`, `snippets`, `wallpapers`, `dots`, `reload`, which `launcher lines
<list>` makes and `launcher pick <list> <line>` runs; `theme` is the theme
picker, and `clipboard`, `emoji`, `power`, `wifi` and `search` are Noctalia's
own panels. See [Noctalia](10-noctalia.md).

## claude-mcp

Adds the MCP servers of `~/.claude/mcp/servers.json` to Claude Code (user
scope). Run it after changing that file.

## browser and windows (WSL)

`browser` opens links in the Windows browser; on WSL `$BROWSER` points to it,
so `xdg-open`, `gh` and logins in the terminal open there. `windows` keeps the
Windows side: see the WSL page.

## Add a page to the docs

A Markdown file in `docs/`, named with a number for its place in the list.
`# Title` names the page; each `## Section` becomes one item in `Super+F1`.
Images go in `docs/img/` and are written as `![](img/name.png)`.
