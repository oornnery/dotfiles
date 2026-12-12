# Noctalia

[Noctalia](https://github.com/noctalia-dev/noctalia) is a desktop shell: a bar,
notifications with their history, the volume and brightness pop-up, a control
center with real switches, and a settings window, in one program. Version 5 is
native Wayland in C++ (OpenGL ES, no Qt or GTK; not the Quickshell shell of
version 4), driven by `noctalia msg <command>`. It is here as the alternative
to waybar + swaync + swayosd, to compare the two on the same desktop: one
command switches, both ways. waybar, swaync and swayosd stay the default, and
nothing of them changes.

Written against Noctalia 5.7.0 (`extra/noctalia`, its source at tag `v5.7.0`).

## Install

Not in `install.sh`: its list is `packages/noctalia.txt`, from the official
repos.

```bash
sudo pacman -S --needed $(sed 's/#.*//' packages/noctalia.txt)
./install.sh links                              # its config.toml
theme "$(cat ~/.local/state/theme/name)"        # the theme in use again: writes Noctalia's colors
```

`upower` comes along for its battery widget. `theme` once is only needed the
first time: from then on every `theme` writes Noctalia's colors with the rest.

## Switch

```bash
panel                # which one is on: waybar or noctalia
panel noctalia       # Noctalia; waybar, swaync and swayosd stop
panel waybar         # back: waybar, swaync and swayosd; Noctalia stops
panel toggle         # the other one
```

The choice lasts: it is saved in `~/.local/state/panel`, and Hyprland's
autostart runs `panel start`, which starts the one chosen. If Noctalia was
chosen but is not installed or does not come up, `panel start` starts waybar
and says so in a notification, so a login never ends without a bar. A choice
of `hyprpanel` saved before Noctalia replaced it reads as waybar.

swaync keeps its notifications in memory, so they are gone when it stops.
`panel noctalia` will not stop it while it holds any: it says how many, and
waits for them to be read (`Super+Ctrl+,`) or dismissed (`Super+Shift+,`).
`panel noctalia -f` stops it anyway. Going back loses nothing: Noctalia keeps
its history on disk, encrypted with a key from the keyring (gnome-keyring), and
shows it again at its next start.

Stopping the trio stops their whole uwsm services (`app-*-waybar-*.scope` and
the others), so the bar's scripts (`bar player`) go with waybar; swaync's D-Bus
service stops too. Noctalia starts as its own service through `uwsm-app`, and
stops with its process only: the commands its bar ran live in the same service.

The keys work with either one: `binds.lua` calls `panel key <what>`, which runs
swaync-client and swayosd-client with waybar, and `noctalia msg` with Noctalia.

| Keys | waybar | Noctalia |
| ---- | ------ | -------- |
| Volume, mute, microphone, brightness | swayosd | `volume-up`, `volume-mute`, `mic-mute`, `brightness-up`...; its pop-up |
| Play/pause, next, previous | swayosd shows the player | `media toggle`, `media next`, `media previous` |
| `Super+,` | dismiss the newest | dismiss the ones on screen (it has no command for the newest alone); they stay in the history |
| `Super+Shift+,` | dismiss all | dismiss all, and empty the history |
| `Super+Ctrl+,` | the notification center | the control center at Notifications |
| `Super+Alt+,` | do not disturb | do not disturb |

## The files

| File | What |
| ---- | ---- |
| `hyprland/.config/noctalia/config.toml` | The repo's settings: what is off, the power menu, the bar and its blocks, the pop-up |
| `themes/.config/themes/templates/noctalia.json.tpl` | The colors of `theme`, as a Noctalia palette |
| `themes/.config/themes/templates/noctalia.toml.tpl` | The font, corners and bar background of `theme interface`, and the palette to use |
| `~/.config/noctalia/theme.toml`, `~/.config/noctalia/palettes/dotfiles.json` | Links that `panel` makes to the two files `theme` writes in `~/.local/state/theme/` |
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
| Launcher | not bound to any key; the logo on the bar opens `launcher` | Vicinae or Walker |
| Lock screen | `[lockscreen] enabled = false`, which also leaves logind's lock to hypridle | hyprlock, through hypridle |
| Idle: lock, screen off, suspend | none set (Noctalia's are off unless set) | hypridle |
| Wallpaper | `[wallpaper] enabled = false` | `wallpaper` (awww, mpvpaper) |
| Clipboard history | `clipboard_enabled = false` | the launcher (`Super+V`) |
| Password prompts | `polkit_agent = false` (its default) | hyprpolkitagent |
| Dark or light for GTK apps | `sync_color_scheme = false` | `theme` |

Its power menu (the last block of the bar) locks with `loginctl lock-session`,
which hypridle turns into hyprlock, and suspends with no lock of its own:
hypridle locks before sleep. Log out goes through uwsm.

## The look

`theme` writes two files for Noctalia, as for every app, and `panel` links them
into its folder:

- `noctalia.json`, a palette of 16 colors, monochrome as the bar: `primary` is
  the accent (the workspace in use, what is on), the text the theme's
  foreground, the blocks `lighter_background` on `background`, `error` its red.
  Noctalia makes the rest of its colors from these. The palette has no light
  variant: the theme's own colors are used in both of Noctalia's modes, and
  `theme.toml` sets the mode to the theme's.
- `theme.toml`: the palette above, the font of `theme interface font`, the
  corners of `theme interface shape` (square, soft or round: 0, half or all of
  Noctalia's own 12 px), the bar's background of `theme interface
  background`, and the icon of the dark/light block (moon or sun).

With Noctalia on, `theme` (and `dots reload`, `dots pull`) runs `panel theme`
in place of reloading waybar, swaync and swayosd, which stay off: it makes the
links again and runs `noctalia msg config-reload`, which reads the palette
again. The colors change live, with no restart. The icon sets of `theme
interface labels` are waybar's only: Noctalia's icons are its own (Tabler).

## The bar

The same blocks as waybar where Noctalia has one, each on its own block as in
waybar (`capsule`). A left click on most opens their tab of the control center,
a middle click their settings, a right click on the bar's empty space the
control center.

| Block | Click | Right click, scroll |
| ----- | ----- | ------------------- |
| Logo | `launcher` (Vicinae or Walker) | |
| Workspaces | that workspace | scroll: the next or previous |
| Window | the title of the window in focus | |
| Player | the Media tab: cover, position, other players | right: play/pause; scroll: next, previous |
| Clock | the Calendar tab | |
| Tray | the apps' own menus | |
| Camera | `screenshot` | |
| Clipboard | `launcher clipboard` | |
| Moon or sun | the other mode: `theme toggle` (the icon is the mode in use) | |
| Sunset | night light: `nightlight`, hyprsunset at 4500 K on or off | |
| CPU, memory, disk | the System tab: graphs | |
| Network | the Network tab: Wi-Fi switch, the networks around | right: network on/off |
| Bluetooth | the Bluetooth tab: switch, devices, pairing | right: Bluetooth on/off |
| Volume | the Audio tab: output and input, devices, each app | right: mute; scroll: volume |
| Brightness | the Monitor tab: its slider | scroll: brightness |
| Layout | the next layout (`keyboard-layout`) | |
| Power profile | the next profile | right: the one before |
| Battery | the Power tab: charge, health, profiles | |
| Bell | the notification history, with do not disturb | right: do not disturb |
| Power | lock, suspend, log out, reboot, shut down | |

## Compared with waybar + swaync + swayosd

What Noctalia does that waybar and swaync could not:

| What | waybar + swaync + swayosd | Noctalia |
| ---- | ------------------------- | -------- |
| Wi-Fi, Bluetooth | a menu that runs `bar wifi`, `bar bluetooth`: no state, no list | switches that show what is on, the networks and devices to pick, Bluetooth pairing |
| Do not disturb, night light, keep awake | a button in swaync's center; night light only as a command | switches in the control center, with their state, and a pop-up when they change (its night light and the menu's hyprsunset: use one) |
| Volume | one slider, on hover, for the default output | output and input, the devices to pick, a slider for each app |
| Brightness | a slider on hover | a slider in its Monitor tab, and its pop-up (external screens need `ddcutil`, not set up here) |
| The player | title and three buttons | a tab with the cover, the position, the other players |
| Notifications | lost when swaync stops | a history kept on disk (encrypted), grouped by app; rules per app |
| The pop-up | volume, brightness, player | also the microphone, Wi-Fi, Bluetooth, power profile, caps lock, layout, and who uses the camera or microphone |
| System | CPU, memory, GPU, disk numbers | the same, and a tab with graphs |
| Settings | edit files, reload | a settings window, live, and its config read again when it changes |
| Processes | three, three configs, three styles | one program, one config, one palette |

What it does worse:

| What | How |
| ---- | --- |
| The repo's scripts on the bar | No block shows a script's output (waybar's `exec`): a custom block is an icon that runs a command on click. |
| Menus of our own | waybar's menus (`menu-file`) are gone: a block has a click, right, middle and scroll, each one command. |
| `Super+,` | It closes every notification on screen, not only the newest. |
| Two config files | A setting changed in its window wins over `config.toml` until it is removed from `settings.toml`. |
| Colors | 16 colors in, the rest computed by Noctalia: close to the theme, not exact; the theme's light variant is not its own palette. |

What is missing, compared with this repo's waybar:

- The focus timer (`pomodoro watch`), the update count (`update bar`), the GPU
  of `bar gpu`, the window title of `window-title` and the clock's own text
  (`bar clock`): all are scripts that print to the bar.
- The menus of the logo (apps, terminal, files, theme, wallpaper, keys,
  docs...), the clock (calendar, agenda, to-do, copy the date), the screenshot
  and the clipboard. The keys and `launcher` still open all of them.
- The icon sets of `theme interface labels`, and the Arch logo as the first
  block (Noctalia's own icon stands there).
