# Noctalia

[Noctalia](https://github.com/noctalia-dev/noctalia) is a desktop shell: a bar,
notifications with their history, the volume and brightness pop-up, a control
center with real switches, a launcher with clipboard history and emoji, and a
settings window, in one program. Version 5 is native Wayland in C++ (OpenGL ES,
no Qt or GTK; not the Quickshell shell of version 4), driven by `noctalia msg
<command>`. It is the shell of this desktop: `panel` starts it and gives it the
keys and the theme, `launcher` opens the repo's menus, panels of its own plugin.

Written against Noctalia 5.7.0 (`extra/noctalia`, its source at tag `v5.7.0`).

## Install

It is in `packages/desktop.txt` (with `upower`, for its battery widget), so
`./install.sh` installs it with the rest of the desktop and links its
`config.toml`; the first `theme` writes its colors. Hyprland's autostart runs
`panel start`, which starts it as its own service through `uwsm-app`. If it
does not come up, `panel start` says so in a notification (there is no other
bar): `~/.cache/noctalia/noctalia.log` says why, and `panel start` tries again.
A key that opens the launcher starts it too when it is not running.

```bash
panel                # running or not
panel start          # start it (at login, or after a crash)
panel theme          # the colors and look of `theme` again (theme does it)
```

## The keys

`binds.lua` calls `panel key <what>`, which runs `noctalia msg`:

| Keys | Noctalia |
| ---- | -------- |
| Volume, mute, microphone, brightness | `volume-up`, `volume-mute`, `mic-mute`, `brightness-up`...; its pop-up |
| Play/pause, next, previous | `media toggle`, `media next`, `media previous` |
| `Super+,` | dismiss the ones on screen (it has no command for the newest alone); they stay in the history |
| `Super+Shift+,` | dismiss all, and empty the history |
| `Super+Ctrl+,` | the control center at Notifications |
| `Super+Alt+,` | do not disturb |

## The files

| File | What |
| ---- | ---- |
| `hyprland/.config/noctalia/config.toml` | The repo's settings: what is off, the power menu, the bar and its blocks, the pop-up |
| `themes/.config/themes/templates/noctalia.json.tpl` | The colors of `theme`, as a Noctalia palette |
| `themes/.config/themes/templates/noctalia.toml.tpl` | The font, corners and bar background of `theme interface`, and the palette to use |
| `~/.config/noctalia/theme.toml`, `~/.config/noctalia/palettes/dotfiles.json` | Links that `panel` makes to the two files `theme` writes in `~/.local/state/theme/` |
| `hyprland/.local/share/noctalia/plugins/menus/` | The repo's own plugin, `dots/menus`: the menus panel, the theme picker and the bar's state buttons (below) |
| `~/.local/state/noctalia/settings.toml` | What its settings window saves; Noctalia's, not in the repo |

Noctalia reads every `*.toml` of `~/.config/noctalia/`, in alphabetical order
(`config.toml`, then `theme.toml`), and never writes there: its settings window
saves to `~/.local/state/noctalia/settings.toml`, which it reads last, so a
change made in the window wins over the repo. So `config.toml` is a plain stow
link, with no merge before each start. A setting to keep goes in `config.toml`;
one only tried in the window stays until that file loses it (delete the key, or
the file, to go back to the repo's). `noctalia config export` prints the two
merged, `noctalia config validate` checks them.

Both are read again by themselves about 150 ms after they change: an edit to
`config.toml` shows at once.

## What stays with the rest of the desktop

Noctalia can do more than this repo lets it, because something here does it
already:

| Noctalia's | Off in `config.toml` | Who does it |
| ---------- | -------------------- | ----------- |
| Lock screen | `[lockscreen] enabled = false`, which also leaves logind's lock to hypridle | hyprlock, through hypridle |
| Idle: lock, screen off, suspend | none set (Noctalia's are off unless set) | hypridle |
| Wallpaper | `[wallpaper] enabled = false` | `wallpaper` (awww, mpvpaper) |
| Password prompts | `polkit_agent = false` (its default) | hyprpolkitagent |
| Dark or light for GTK apps | `sync_color_scheme = false` | `theme` |

## The launcher

`Super+R` (`launcher`, the bar's logo) opens the menus panel of the repo's
plugin `dots/menus`: a tab for each menu, the list on the left, on the right
what the line under the cursor is, and below it the keys and its action.

| Tab | Key | On the right | What Enter does |
| --- | --- | ------------ | --------------- |
| Apps | `Super+R` | the icon, what it is, its categories and command | opens it (`uwsm-app`, by its desktop entry) |
| Theme | | the choice in use of each group, and its picture | opens the theme picker at that group |
| Keys | `Super+Alt+K`, `Super+/` | the keys as caps, lit on a drawn keyboard, and the keys alike | copies the keys |
| Docs | `Super+Alt+H`, `Super+F1` | that section of the page | reads the page (glow) |
| Snippets | `Super+Shift+/` | the command and the fields to fill in | copies the command of pet's snippet |
| Wallpapers | `Super+Ctrl+W` | the picture (a frame of a video) and its colors | sets the wallpaper |
| Dots | `Super+Alt+Space` | what the command does | runs that command of `dots` |
| Reload | | what it starts again | starts that part again |

`↑` `↓` or a click move, typing narrows the list (apps whose name starts with
it first), `Tab` and `Shift+Tab` go to the next or previous tab, `Esc` closes.
`launcher lines <list>` makes each tab's lines (title, a tab, what it is; the
apps from the desktop entries of `XDG_DATA_DIRS`), and `launcher pick <list>
<line>` runs the one picked. `/keys`, `/docs`, `/snip`, `/walls`, `/dots`,
`/reload` and `/theme` in Noctalia's own launcher lead to the same tabs.

Noctalia's own panels stay for the rest: `Super+V` the clipboard history
(`clipboard_enabled = true`), `Super+.` emoji, `Super+Escape` the power menu,
the Wi-Fi list (its Network tab), and `launcher search` its launcher, with the
calculator and the windows (`/calc`, `/win`). The other pickers of the scripts
(`dots reload`, `theme colors`...) use `noctalia dmenu` with no terminal
(`ui/noctalia.sh`): text only, no pictures; in a terminal they are fzf.

### The theme picker

`Super+Ctrl+T` (`launcher theme`, the right click of the bar's theme button,
`theme` with no terminal, or `Enter` on a group of the Theme tab) opens the
other panel of the plugin: `theme`'s
choices in groups (colors, font, icons, shape, background, labels), the list
on the left, on the right the one under the cursor: a theme's name, its colors
in circles and a terminal painted with them; for the other groups, its picture.

| Keys | Does |
| ---- | ---- |
| `↑` `↓`, a click | moves, and puts that choice on after a short pause |
| typing | narrows the list |
| `Tab`, `Shift+Tab` | the next or previous group |
| `Enter`, the Keep button | keeps what is on and closes |
| `Esc`, a click outside, the arrow back to the menus | puts back what was on when it opened |

A background is put on only by `Enter`: going from transparent to clear or
solid starts the bar again, and the panel with it. The lines are those of
`theme --entries` (`~/.local/state/theme/menu.tsv`), the colors those of each
`colors.toml`. `noctalia msg panel-toggle dots/menus:theme font` opens it at a
group.

The plugin is a stow link in `~/.local/share/noctalia/plugins/menus/` and is
on by `[plugins] enabled` in `config.toml`: `lists.luau` and `theme.luau` are
the two panels, `look.luau` the frame they share, `go*.luau` the prefixes of
Noctalia's launcher, `state.luau` the bar's state buttons. Noctalia reloads a
`.luau` when the link changes, not the file behind it: after an edit,
`./install.sh links` (or `ln -sfn` the link again). Its log is
`~/.cache/noctalia/noctalia.log`.

### The dock

The dock is on, hidden until the pointer reaches the bottom edge, and takes no
room from the windows (`reserve_space = false`, `[dock]` of `config.toml`).

Its power menu (the last block of the bar) locks with `loginctl lock-session`,
which hypridle turns into hyprlock, and suspends with no lock of its own:
hypridle locks before sleep. Log out goes through uwsm.

## The look

`theme` writes two files for Noctalia, as for every app, and `panel` links them
into its folder:

- `noctalia.json`, a palette of 16 colors, one accent and red: `primary` is
  the accent (the workspace in use, what is on), the text the theme's
  foreground, the blocks `lighter_background` on `background`, `error` its red.
  Noctalia makes the rest of its colors from these. The palette has no light
  variant: the theme's own colors are used in both of Noctalia's modes, and
  `theme.toml` sets the mode to the theme's.
- `theme.toml`: the palette above, the font of `theme interface font`, the
  corners of `theme interface shape`, the bar's background of `theme interface
  background`, and the icon of the dark/light block (moon or sun).

The corners: the blocks get 0, 6 or 12 px; the panels, pop-ups and
notifications around them get the blocks' radius plus the 6 px around a block
(0, 1 or 1.5 of Noctalia's own 12 px), so the curves nest.

The background sets the panels and pop-ups with the bar, so the three modes
read as one:

| `theme interface background` | Bar | Panels (control center, power menu) | Pop-up, notifications |
| ---------------------------- | --- | ----------------------------------- | --------------------- |
| `transparent` (the default) | none: only the blocks, no blur | soft (see-through, no blur), floating on their own just under their block | 80% |
| `clear` | 80%, the wallpaper blurred behind | glass (frosted), attached to the bar | 90% |
| `solid` | opaque | solid, attached to the bar | opaque |

`theme` (and `dots reload noctalia`, `dots pull`) runs `panel theme`: it makes
the links again and runs `noctalia msg config-reload`, which reads the palette
again. The colors change live, with no restart, except when the background
moves the panels between attached and floating: Noctalia keeps the place they
had when it started, so `panel theme` restarts it then (about a second without
the bar). `theme interface labels compact` hides the numbers of Noctalia's blocks (CPU,
memory, GPU, temperature, disk, volume, brightness, battery: the icons alone, the numbers on
hover); `full` shows them. Noctalia's icons are its own (Tabler).

Fewer words everywhere: the control center's shortcuts (Wi-Fi, Bluetooth, keep
awake, do not disturb, microphone, power profile; not its night light, as
`nightlight` tints the screen) are icons, their names on hover. The Home tab
shows the Arch logo (`/usr/share/pixmaps/archlinux-logo.png`) in place of a
photo, as fastfetch. Noctalia's own launcher (`launcher search`, the emoji) is
the search field on top, its tabs (the categories) as icons, and the list: no
logo by the field, no buttons (`layout = "simple"`). Emoji, the calculator and
the windows: `/emo`, `/calc`, `/win` in the field.

## The bar

The blocks come in groups, each sharing one rounded block (`capsule_group`): the tools, the system, the
connections, sound, energy. The tools fold into their first icon (the box) and
open on hover (`accordion`). A left click on Noctalia's own blocks opens their
tab of the control center (a click on the next block moves to its tab and never
closes it: Esc or a click outside does), a middle click their settings, a right click on the
bar's empty space the control center. The icons that are buttons run the
repo's commands.

The icons are in the theme's own colors (`theme.toml`, from
`noctalia.toml.tpl`; the labels stay the text color), a hue per block, and a
color for a state where Noctalia or the plugin gives one:

| Icons | Color | A state |
| ----- | ----- | ------- |
| Logo | the accent | |
| Updates | | yellow, with their count, while some are pending |
| Night light | | yellow while it is on |
| Focus timer | | red in focus, green in a break, yellow paused, with the minutes left |
| CPU, memory, GPU, temperature, disk | cyan | toward red as the use or the heat rises (`highlight_color`) |
| Fan | cyan | the icon crossed out when it stops |
| Network, Wi-Fi, Bluetooth | blue | the icon itself: off, no signal |
| Volume | magenta | red when muted (`mute_color`) |
| Brightness, bell | yellow | the bell's icon: do not disturb, unread |
| Power profile, battery | green | red when the charge is low (`warning_color`) |
| Camera, microphone, screen | | red while one is in use (`active_color`) |
| Power | red | |

The updates, the night light, the timer and the fan are the plugin's
`dots/menus:state` widget: its `command` prints a state and a label
(`pomodoro bar`: `focus 12m`), `[widget.<name>.colors]` gives the color of a
state, `hidden` the states that take it off the bar (a second timer, out of the
folded tools, shows only while it runs: `hidden = ["idle"]`; the fan, only
where there is a sensor). It asks again every half minute, and at once when
`nightlight`, `pomodoro` or `update` change it
(`noctalia msg plugin dots/menus:state all refresh`).

| Block | Click | Right click, scroll |
| ----- | ----- | ------------------- |
| Logo | `launcher`: the menus panel, at Apps | right: the system menu (`dots`) |
| Workspaces | that workspace | scroll: the next or previous |
| Window | the title of the window in focus | |
| Player (only while one plays) | the Media tab: cover, position, other players | right: play/pause; scroll: next, previous |
| Clock | the Calendar tab | |
| Camera, microphone, screen (only while in use) | who uses them | |
| Tray | behind an arrow; the apps' own menus | |
| Hourglass (only while the timer runs), as the one in the tools | the focus timer: pause, go on | right: skip this part; middle: stop |
| Box (the tools open on hover), yellow with their count while updates are pending | the updates: `bar update` | |
| Camera | `screenshot`, an area | right: a window; middle: the screen |
| Clipboard | `launcher clipboard` | right: emoji; middle: pick a color |
| Moon or sun | the other mode: `theme toggle` (the icon is the mode in use) | right: the theme menu |
| Sunset, yellow while it is on | night light: `nightlight`, hyprsunset at 4500 K on or off | |
| Hourglass, with the minutes left: red in focus, green in a break, yellow paused | the focus timer: `pomodoro` starts, pauses, goes on (its notifications say where it is) | right: skip this part; middle: stop |
| Cup | keep the screen on (Noctalia's caffeine: hypridle waits) | |
| CPU, memory, GPU, temperature (the CPU's, with the thermometer Noctalia gives the GPU's), disk | the System tab: graphs | |
| Fan, its speed in thousands of RPM (5.0k; only where a sensor has one: `sensors`) | the System tab | |
| Network | the Network tab: Wi-Fi switch, the networks around (the icon is the connection in use: cable or Wi-Fi, not both) | right: network on/off |
| Wi-Fi (only while the connection in use is another, the cable; the network icon is Wi-Fi otherwise) | the Network tab: the Wi-Fi networks | |
| Bluetooth | the Bluetooth tab: switch, devices, pairing | right: Bluetooth on/off |
| Volume | the Audio tab: output and input, devices, each app | right: mute; scroll: volume |
| Brightness | the Monitor tab: its slider | scroll: brightness |
| Layout | the next layout (`keyboard-layout`) | |
| Power profile | the next profile | right: the one before |
| Battery | the Power tab: charge, health, profiles | |
| Bell | the notification history, with do not disturb | right: do not disturb |
| Power | lock, suspend, log out, reboot, shut down | |

## The weather

The calendar tab and the weather block need a place: its settings window,
Location (a city or an address), or `auto_locate` there. It saves in
`~/.local/state/noctalia/settings.toml`, not in the repo, which is public. The
weather block is not on the bar: add `"weather"` to `center` in `config.toml`
once the place is set.
