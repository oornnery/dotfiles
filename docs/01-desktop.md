# Desktop

Hyprland, with Vicinae as the launcher, waybar at the top and mako for
notifications. The config is in `hyprland/.config/hypr/`, one file per topic.
`Super+/` lists every key live, `Super+F1` opens these docs.

## Log in

At the login screen (cosmic-greeter) pick **Hyprland (uwsm-managed)**. COSMIC
stays there as the other session, for when something here breaks. uwsm runs
each app started by Hyprland as a systemd service of the session:
`systemctl --user status` shows them.

If a config file has an error, Hyprland still loads the others and shows the
error at the top of the screen. `Super+Return` (terminal) always works.

## Apps

| Keys | Opens |
| ---- | ----- |
| `Super+Return` | Terminal (Alacritty) |
| `Super+R` | Launcher (Vicinae) |
| `Super+B` | Browser (Helium) |
| `Super+Shift+B` | Browser (Firefox), for when Helium fails |
| `Super+E` | Files in the terminal (yazi) |
| `Super+Shift+E` | Files (COSMIC Files) |
| `Super+Shift+T` | System monitor (btop) |
| `Super+Shift+A` | Audio (wiremix) |
| `Super+Shift+W` | Wi-Fi (nmtui) |
| `Super+Shift+D` | Bluetooth (bluetui) |

btop, wiremix, nmtui and bluetui open in a floating terminal in the middle of
the screen (class `TUI.float`, see `rules.lua`).

## Launcher (Vicinae)

`Super+R` opens it. Type to search apps, commands, settings, or do math
(`2+2*3`). `Enter` runs the first action, `Ctrl+B` shows every action of an
item, `Esc` goes back, `Ctrl+,` opens its settings.

| Keys | Opens in Vicinae | In the terminal (fzf) |
| ---- | ---------------- | --------------------- |
| `Super+V` | Clipboard history | |
| `Super+.` | Emoji | |
| `Super+/` | Hyprland keys, live from `hyprctl binds` | `keys` (`Alt+?`), with every other key too |
| `Super+F1` | These docs, searchable by any word | `docs` |
| `Super+Shift+/` | Snippets (pet): copy or paste a command | `Ctrl+X Ctrl+R` |
| `Super+Ctrl+W` | Wallpapers, with previews | `wallpaper` |
| `Super+Ctrl+T` | Theme | `theme` |
| `Super+Escape` | Lock, suspend, log out, reboot, power off | |

The terminal ones are full screen in fzf, laid out like television: the search
on top, the list, and a preview on the right (the section, the palette, the
image). `docs` works on WSL too.

Also built in: file search, window switcher, media controls, notes, snippets
of its own and the Raycast store. The repo's settings are in
`vicinae/.config/vicinae/dotfiles.jsonc`; the docs, keys and snippets commands
are the extension in `extensions/dotfiles/`.

## Vicinae extensions

From the [Vicinae store](https://www.vicinae.com/extensions), listed in
`packages/vicinae.txt` and installed by `./install.sh vicinae`. Type their name
in `Super+R`:

| Type | For |
| ---- | --- |
| Search Arch packages | The repos and the AUR |
| Check Pacman for Updates | What `pacman -Syu` would bring |
| Services | systemd services: start, stop, logs |
| Process Manager, Kill Process | Find and kill processes |
| Kill Port | Kill what listens on a port |
| Caffeinate, Decaffeinate | Keep the machine awake (hypridle waits) |
| Scan Wifi Networks | Wi-Fi, through NetworkManager |
| Devices, Scan | Bluetooth |
| Output Devices, Input Devices | Pick the speaker or microphone |
| Monitor Settings | Screens in Hyprland |
| Search Bookmarks, Search History, Search Tabs | Helium |
| recent directories | The folders zoxide knows |
| SSH | The hosts of `~/.ssh/config` |
| Mise | Tools installed with mise |
| IT Tools | Converters, encoders, generators |
| Search NerdFont Icons | Icons to copy |

To add one: its `author/name` (on the store page) in `packages/vicinae.txt`,
then `./install.sh vicinae`. Or install it from "Store" in Vicinae.

## Windows

| Keys | Does |
| ---- | ---- |
| `Super+Shift+Q` | Close the window |
| `Super+F` | Full screen |
| `Super+Shift+F` | Full width, the bar stays |
| `Super+T` | Float or tile |
| `Super+O` | Split the other way |
| `Super+h/j/k/l` or arrows | Focus left, down, up, right |
| `Super+Shift+h/j/k/l` | Move the window that way |
| `Super+Ctrl+h/j/k/l` | Resize (hold to repeat) |
| `Super+left drag` | Move with the mouse |
| `Super+right drag` | Resize with the mouse |

The layout is dwindle: each new window splits the focused one. Gaps, borders
and animations are in `look.lua`; which windows float in `rules.lua`
(`hyprctl clients` shows the class and title of each window).

## Workspaces

| Keys | Does |
| ---- | ---- |
| `Super+1` … `Super+0` | Go to workspace 1 … 10 |
| `Super+Shift+1` … `0` | Move the window to that workspace |
| `Super+Tab` / `Super+Shift+Tab` | Next / previous workspace |
| `Super+S` | Show or hide the scratchpad |
| `Super+Shift+S` | Send the window to the scratchpad |
| 3 fingers sideways | Switch workspace on the touchpad |

The number keys are bound by key code, so they are the same on the US and the
ABNT2 keyboard.

## Screen

| Keys | Does |
| ---- | ---- |
| `Print` | Screenshot of an area, opened in satty |
| `Shift+Print` | Screenshot of the whole screen |
| `Super+Shift+C` | Pick a color from the screen (copied) |
| `Super+N` | Night light on/off (hyprsunset, 4500 K) |
| `Super+Shift+R` | Reload Hyprland |
| `Super+Ctrl+T` | Switch the theme |
| `Super+Ctrl+Shift+T` | Dark ↔ light: the last theme of the other kind (`theme toggle`) |
| `Super+Ctrl+W` | Wallpapers, as a grid with previews |
| `Super+Ctrl+Shift+W` | A random wallpaper |

In satty, `Enter` copies the image and `Ctrl+S` saves it to
`~/Pictures/Screenshots`.

## Wallpaper

Images, animated GIFs and videos from `~/Pictures/Wallpapers` (make the folder
and drop them in). `Super+Ctrl+W` shows them as a grid, one section per
subfolder; videos show a frame. `Enter` sets the one you are on.

- Images and GIFs: awww, with a short transition.
- Videos (mp4, webm, mkv, mov): mpvpaper, without sound and in a loop. It
  pauses while windows cover it, so it costs nothing when you are working.
- The last one comes back when Hyprland starts.
- A subfolder named after a theme (`~/Pictures/Wallpapers/gruvbox/`) goes with
  it: switching to that theme takes a wallpaper from there.

From the terminal: `wallpaper <file>`, `wallpaper random` (see Scripts).

## Sound, brightness and media

The keys on the keyboard work, also on the lock screen: volume, mute, microphone
mute, brightness, play/pause, next and previous. swayosd shows each on the
screen: the level with its number, or the player's state, in the colors of the
theme (`~/.config/swayosd/`). On the bar, scrolling over the volume
or the brightness changes it, and a right click on the volume mutes. The player
on the bar (left, next to the workspaces) shows what is playing: a click pauses
or plays, a right click skips.

## Notifications

| Keys | Does |
| ---- | ---- |
| `Super+,` | Dismiss the newest |
| `Super+Shift+,` | Dismiss all |
| `Super+Ctrl+,` | Bring back the last one |
| `Super+Alt+,` | Do not disturb on/off (`dnd`) |

A left click on a notification runs its action, a right click dismisses it.
While do not disturb is on, the bell on the bar is crossed out and the
notifications wait unseen: `Super+Ctrl+,` brings them back one by one. The
config is `~/.config/mako/config`.

## The bar

waybar, at the top, in rounded blocks. On the left the apps, the workspaces and
the player; in the middle the date; on the right the tray (closed behind an
arrow: hovering opens it), updates · do not disturb · keep the screen on, CPU ·
memory, network · Bluetooth, volume · brightness, the keyboard layout, power
profile · battery, and the power button. What has nothing to show hides (no
player, no updates, no backlight on a desktop). Hovering shows details; a click
opens the matching tool:

| Click on | Does |
| -------- | ---- |
| The Arch logo | a menu: apps, terminal, files, browser, theme, dark/light, wallpaper, night light, keys, docs, update (right click: Vicinae, like `Super+R`) |
| The date | calcurse, the calendar (hover shows the month, right click the year, scroll other months) |
| Updates | `update` (hover lists them) |
| The bell | do not disturb on/off (right click: the last notification again) |
| The cup | keep the screen on: hypridle waits, no lock, no screen off |
| CPU, memory | btop |
| Network | nmtui (Wi-Fi) |
| Bluetooth | bluetui |
| Volume | wiremix (right click mutes) |
| Layout | switches it, like `Super+Space` |
| Power profile | power saver, balanced, performance (power-profiles-daemon) |
| Battery | a menu: power saver, balanced, performance, power settings (COSMIC's) |
| Power | a menu: lock, suspend, log out, reboot, power off |

The menus are waybar's own (no other tool): each is a small file in
`~/.config/waybar/menus/`, one line per item, and `menu-actions` in
`config.jsonc` says what each item runs. To add one, copy an item in the file
and give its id a command there.

The icons are all of one family (Material Design, `nf-md-*` in the Nerd Fonts
cheat sheet) and the font is FiraCode Nerd Font Propo, whose icons keep their
width: mixing icon families or squeezing them into one cell is what shifts a
bar out of line. The style (`style.css`) takes the theme's colors and reloads
on its own; after a change in `config.jsonc`: `pkill -USR2 waybar`.

## Lock and idle

hypridle watches the time without input: at 5 minutes it locks, at 5.5 it turns
the screen off, at 30 it suspends. `Super+Ctrl+Escape` locks now. The lock
screen (hyprlock) shows the keyboard layout under the password field, since the
two keyboards differ. The times are in `hypridle.conf`.

## Keyboards

Every keyboard types US (the USB one); the laptop's own keyboard types ABNT2.
`input.lua` sets that per device, by name. If the laptop keyboard types US,
`hyprctl devices` shows its real name: put it in `input.lua`. `Super+Space`
switches every keyboard to its other layout (US ↔ ABNT2) and a notification
names it (`keyboard-layout`); the bar shows which one is on.

COSMIC cannot do this: there the layout is the same for every keyboard. Add
Portuguese (Brazil, ABNT2) in Settings → Input Devices → Keyboard → Input
Sources, and switch with the "Switch keyboard language input source" shortcut.

## Monitors

`monitors.lua` gives every screen its preferred mode, placed automatically, at
scale 1 (1.25 or 1.5 make everything larger). `hyprctl monitors` lists the names; the file has examples for a fixed position,
scale or refresh rate.

## COSMIC

The other session at the login screen. The terminal, the shell and the colors
come along: `theme` paints COSMIC too, glass and icons included (see
[Themes](05-themes.md)).

Vicinae: its server starts with the session (only in COSMIC:
`vicinae/.config/autostart/vicinae-server.desktop`). The key is set once, in
Settings → Keyboard → Keyboard shortcuts → Custom shortcuts: command
`vicinae toggle`, keys `Super+R` (`Super+Space` switches the keyboard
layout in COSMIC too). Clipboard history needs
`COSMIC_DATA_CONTROL_ENABLED=1`, which `./install.sh vicinae` puts in
`/etc/environment`; it counts from the next login.
