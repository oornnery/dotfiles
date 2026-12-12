# HyprPanel

[HyprPanel](https://github.com/Jas-SinghFSU/HyprPanel) is a bar, a notification
center and a volume pop-up in one program (GJS and GTK 3, on Astal). It is here
as the alternative to waybar + swaync + swayosd, to compare the two on the same
desktop: one command switches, both ways. waybar, swaync and swayosd stay the
default, and nothing of them changes.

HyprPanel is in maintenance mode: bugs get fixed, no new features, and its
author marked it "soon to be archived" in April 2026 ([the
notice](https://github.com/Jas-SinghFSU/HyprPanel/issues/1193)). He went on to
[Wayle](https://github.com/wayle-rs/wayle), the same idea in Rust and GTK 4,
for any compositor (`wayle` in the AUR). The config here was written against
HyprPanel's source as of that notice (commit `1961ba8`).

## Install

Not in `install.sh`: its list is `packages/hyprpanel.txt`.

```bash
paru -S --needed $(sed 's/#.*//' packages/hyprpanel.txt)
```

`ags-hyprpanel-git` builds AGS and Astal from git and brings dart-sass, libgtop,
gtksourceview3 and the rest along, which takes a few minutes.
`./install.sh links` links its files (they are in the `hyprland` package).

## Switch

```bash
panel             # which one is on: waybar or hyprpanel
panel hyprpanel   # HyprPanel; waybar, swaync and swayosd stop
panel waybar      # back: waybar, swaync and swayosd; HyprPanel stops
panel toggle      # the other one
```

The choice lasts: it is saved in `~/.local/state/panel`, and Hyprland's
autostart runs `panel start`, which starts the one chosen. If HyprPanel was
chosen but is not installed, `panel start` starts waybar and says so in a
notification, so a login never ends without a bar.

The keys work with either one: `binds.lua` calls `panel key <what>`, which runs
swaync-client and swayosd-client with waybar, and HyprPanel's own commands
(or `wpctl`, `brightnessctl`, `playerctl`, whose changes HyprPanel shows in its
pop-up) with HyprPanel.

| Keys | waybar | HyprPanel |
| ---- | ------ | --------- |
| Volume, mute, microphone, brightness | swayosd | `wpctl`, `brightnessctl`; HyprPanel's pop-up |
| Play/pause, next, previous | swayosd shows the player | `playerctl`, no pop-up |
| `Super+,` | dismiss the newest | nothing: HyprPanel has no command for it (its pop-ups go by themselves) |
| `Super+Shift+,` | dismiss all | dismiss all (`hyprpanel clearNotifications`) |
| `Super+Ctrl+,` | the notification center | the notification center |
| `Super+Alt+,` | do not disturb | do not disturb (`hyprpanel toggleDnd`) |

## The files

| File | What |
| ---- | ---- |
| `hyprland/.config/hyprpanel/dotfiles.jsonc` | The repo's settings: the modules of the bar and what their clicks run, the dashboard, the notifications, the pop-up |
| `hyprland/.config/hyprpanel/modules.json` | The modules that run the repo's scripts: updates, screenshot, clipboard, focus timer, GPU, brightness, power profile |
| `themes/.config/themes/templates/hyprpanel.json.tpl` | The colors, font and corners from `theme` |
| `~/.config/hyprpanel/config.json` | What HyprPanel reads; `panel` writes it, not in the repo |

HyprPanel reads one file, `config.json`, and its settings window (in the
dashboard) writes the whole file back on every change. A stow link would let it
write into the repo, or replace the link with a file; a copy made once would go
out of date with the repo. So `panel` merges, before each start: what
`config.json` has now (the changes made in the settings window), then
`dotfiles.jsonc`, then the colors of the theme. A key of `dotfiles.jsonc` wins
over the settings window at the next start, so a setting to keep goes in
`dotfiles.jsonc`; one only tried in the window stays until then.
`modules.json` is a plain link: HyprPanel only reads it.

The keys are HyprPanel's own, flat, as its settings window writes them (see
[its docs](https://hyprpanel.com/configuration/settings.html)). `dotfiles.jsonc`
takes comments on lines of their own.

## The look

The template is HyprPanel's own catppuccin theme with each of its colors
replaced by the one that plays its part in the theme's `colors.toml`
(lavender is `{{ accent }}`, surface0 `{{ lighter_background }}`...). On top of
that it matches the waybar look: every module in the text color on @surface
(HyprPanel's monochrome mode), the menus, notifications and pop-up with a line
of 1px of the accent, the font of `theme interface font` at 13px, the corners
of `theme interface shape`, and the bar's background as `theme interface
background` sets it.

HyprPanel takes the colors when it starts: `theme` writes them and restarts it
(`panel theme`, a second or two). With HyprPanel on, `dots reload` and `dots
pull` restart it in place of waybar, swaync and swayosd, which stay off. The bar's icon sets
(`theme interface labels`) are waybar's only.

## The bar

The same blocks as waybar, from left to right. A click opens HyprPanel's own
menu where there is one; the modules of `modules.json` have no menus, so their
clicks run the repo's scripts directly.

| Module | Click | Right click | Middle click, scroll |
| ------ | ----- | ----------- | -------------------- |
| Arch logo | the dashboard: shortcuts (terminal, files, browser, apps, color, screenshot), toggles (Wi-Fi, Bluetooth, do not disturb, sound, microphone), CPU, memory and disk, folders, power | Vicinae | |
| Workspaces | nothing: see "What it does worse" | | |
| Window | the title of the window in focus | | |
| Player | the player: cover, position, previous, play/pause, next, other players | | |
| Clock | the calendar | calcurse | |
| Tray | the apps' own menus | | |
| Updates | `bar update` (the count of `update`; hidden with none) | | |
| Screenshot | an area | the screen | a window |
| Clipboard | the history | emoji | pick a color |
| Timer | start, pause, go on | skip | stop |
| Cup | keep the screen on (HyprPanel's own idle inhibitor) | | |
| Night light | hyprsunset at 4500 K on/off, showing which | | |
| CPU, memory | btop | | |
| GPU | btop (hidden without a GPU it can read) | | |
| Disk | ncdu | | |
| Network | Wi-Fi switch, the networks around, connect | nmtui | |
| Bluetooth | Bluetooth switch, devices, connect | bluetui | |
| Volume | a slider for the output and the input, the devices | wiremix | middle: mute; scroll: volume |
| Brightness | the battery menu, with its slider | display settings | scroll: brightness |
| Layout | switch (`keyboard-layout`) | keyboard settings | |
| Power profile | the next one (`power-profile`) | | |
| Battery | brightness slider, power profiles, the charge | COSMIC's power page | |
| Bell | the notification center, with do not disturb | do not disturb | middle: dismiss all |
| Power | power off, reboot, log out, suspend | lock | |

## Compared with waybar + swaync + swayosd

What HyprPanel does that waybar and swaync could not:

| What | waybar + swaync + swayosd | HyprPanel |
| ---- | ------------------------- | --------- |
| Wi-Fi, Bluetooth | a menu that runs `bar wifi`, `bar bluetooth`: no state, no list | a switch that shows what is on, the networks and devices to pick |
| Do not disturb | a button in the center | a switch in the center and in the dashboard |
| Volume | one slider, on hover, for the default output | sliders for output and input, the devices to pick |
| Brightness | a slider on hover | a slider in the battery menu, and the pop-up |
| The player | title and three buttons | a menu with the cover, the position (seek), other players |
| Night light, keep awake | night light only as a toggle of the center | modules on the bar that show whether each is on |
| Settings | edit files, reload | a settings window: every option and color, live, and themes to export and import |
| Processes | three, three configs, three styles | one program, one config, one theme |

What it does worse:

| What | How |
| ---- | --- |
| Workspaces | A click or scroll on them does nothing: HyprPanel (through Astal) sends Hyprland the old `dispatch workspace N`, which Hyprland 0.57's Lua config no longer understands. `Super+1..5` work. |
| The repo's scripts | Its custom modules poll (no signals, no line per change): the timer runs `pomodoro watch \| head -n 1` every second, the power profile every 10 s. |
| Menus of our own | Only HyprPanel's menus; a custom module has a click, a right click, a middle click and scroll. The menus of the screenshot, clipboard, timer, CPU and clock are now clicks or gone. |
| Colors by state | A custom module has one color: the timer is not red in focus or green in a break, the updates not yellow, CPU and disk not yellow or red when high. |
| The theme | A theme change restarts it (a second or two); waybar and swaync reload their style live. |
| Config | One flat JSON that the app rewrites: hence the merge in `panel`. |
| Weight | GJS, GTK 3 and a long list of libraries built from git; waybar, swaync and swayosd are small packages of the repos. |
| Future | Soon archived; Wayle replaces it. |
| Settings window | It floats through a rule in `rules.lua`: HyprPanel's own rule is a `hyprctl keyword`, which Hyprland 0.57's Lua config does not have. |

What is missing:

- Airplane mode (`bar airplane`): no switch for it.
- Dismiss only the newest notification (`Super+,`).
- From the menus of waybar: copy the IP, edit the connections, restart the
  audio, the agenda and to-dos of calcurse, copy the date or time, force close a
  window, about this computer, containers, errors since boot, battery details,
  reboot into the firmware, the theme and wallpaper entries of the Arch logo's
  menu (the keys still open them: `Super+Ctrl+T`, `Super+Ctrl+W`).
- The month on hover of the clock, and scrolling through months there.
- The tray closed behind an arrow: HyprPanel shows its icons all the time.
- The microphone only while muted: its state is in the volume menu.
