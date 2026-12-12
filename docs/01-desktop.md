# Desktop

Hyprland, with Vicinae as the launcher, waybar at the top and swaync for
notifications. The config is in `hyprland/.config/hypr/`, one file per topic.
`Super+/` lists every key live, `Super+F1` opens these docs.

waybar, swaync and swayosd can give way to HyprPanel, which does the three in
one program: `panel hyprpanel`, and `panel waybar` to come back (see
[HyprPanel](10-hyprpanel.md)). This page describes the default, waybar.

## Log in

At the login screen (cosmic-greeter) pick **Hyprland (uwsm-managed)**. COSMIC
stays there as the other session, for when something here breaks. uwsm runs
each app started by Hyprland as a systemd service of the session:
`systemctl --user status` shows them.

If a config file has an error, Hyprland still loads the others and shows the
error at the top of the screen. `Super+Return` (terminal) always works.

Logging in also opens the keyring (gnome-keyring), where apps keep passwords
and sign-ins: Claude Desktop, browsers, git credentials. Its password is the
login password; `install.sh services` sets that up (`/etc/pam.d/login`, which
the login screen and the console use). Started by systemd when an app asks for
it, in Hyprland and COSMIC alike. If an app asks for the keyring's password
anyway, the keyring was made with another one: delete
`~/.local/share/keyrings/login.keyring` and log in again (what was in it is
lost, so apps ask you to sign in once more).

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

Walker can take its place, on the same keys: `launcher use walker`, and
`launcher use vicinae` to come back (see [Walker](09-walker.md)).

| Keys | Opens in Vicinae | In the terminal (fzf) |
| ---- | ---------------- | --------------------- |
| `Super+V` | Clipboard history | |
| `Super+.` | Emoji | |
| `Super+/` | Hyprland keys, live from `hyprctl binds` | `keys` (`Alt+?`), with every other key too |
| `Super+F1` | These docs, searchable by any word | `docs` |
| `Super+Shift+/` | Snippets (pet): copy or paste a command | `Ctrl+X Ctrl+R` |
| `Super+Ctrl+W` | Wallpapers, with previews | `wallpaper` |
| `Super+Ctrl+T` | Theme: colors, dark/light, icons, interface | `theme` |
| `Super+Alt+Space` | System menu: theme, wallpaper, reload, update, docs... in the launcher | `dots` |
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
| `Super+Ctrl+Shift+Q` | Force quit: a frozen window's app ends at once (what was unsaved is lost) |
| `Super+F` | Full screen |
| `Super+Shift+F` | Full width, the bar stays |
| `Super+T` | Float or tile |
| `Super+O` | Split the other way: side by side ↔ one above the other |
| `Super+h/j/k/l` or arrows | Focus left, down, up, right |
| `Super+Shift+h/j/k/l` | Move the window that way (the arrows too); with nothing that way, two side by side stack with it on that side, and back (`window-move`) |
| `Super+Ctrl+h/j/k/l` | Resize (hold to repeat) |
| `Super+left drag` | Move with the mouse |
| `Super+right drag` | Resize with the mouse |
| `Alt+Tab` / `Alt+Shift+Tab` | Next / previous window of the workspace |

The layout is dwindle: each new window splits the focused one. Gaps, borders
and animations are in `look.lua`: workspaces slide side to side, windows glide
when they move, and a window out of focus lets a little of what is behind it
through, blurred (`inactive_opacity`; mpv, imv and picture in picture stay
solid). Which windows float, or stay solid, is in `rules.lua` (`hyprctl
clients` shows the class and title of each window).

## Workspaces

| Keys | Does |
| ---- | ---- |
| `Super+1` … `Super+5` | Go to workspace 1 … 5, on the screen it is on |
| `Super+Shift+1` … `5` | Move the window to that workspace |
| `Super+Tab` / `Super+Shift+Tab` | Next / previous workspace of the screen |
| `Super+S` | Show or hide the scratchpad |
| `Super+Shift+S` | Send the window to the scratchpad |
| 3 fingers sideways | Switch workspace on the touchpad |

One 1 to 5 for all the screens: `Super+2` shows 2 on the screen it is on, and
every bar shows all five. `Super+Alt+←/→` sends the windows of this workspace
to the one showing on the screen at that side.
The number keys are bound by key code, so they are the same on the US and the
ABNT2 keyboard.

## Screen

| Keys | Does |
| ---- | ---- |
| `Print` | Screenshot of an area, opened in satty |
| `Shift+Print` | Screenshot of the whole screen |
| `Ctrl+Print` | Screenshot of a window: click it |
| `Super+Shift+C` | Pick a color from the screen (copied) |
| `Super+N` | Night light on/off (`nightlight`: hyprsunset, 4500 K) |
| `Super+Shift+R` | Reload Hyprland |
| `Super+Ctrl+T` | The theme menu: colors, dark/light, icons, interface |
| `Super+Alt+Space` | The system menu (`dots`): theme, wallpaper, reload, update, docs... |
| `Super+Ctrl+Shift+T` | Dark ↔ light: the last theme of the other kind (`theme toggle`) |
| `Super+Ctrl+W` | Wallpapers, as a grid with previews |
| `Super+Ctrl+Shift+W` | A random wallpaper |

satty opens floating in the middle of the screen. In it, `Enter` copies the
image and `Ctrl+S` saves it to `~/Pictures/Screenshots`.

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
theme (`~/.config/swayosd/`). On the bar, hovering the volume or the
brightness opens a slider, and scrolling over them changes them. The player on
the bar (left, next to the workspaces) shows what is playing, with previous,
play/pause and next buttons.

In satty (the screenshots): `Enter` copies the picture, `Ctrl+S` saves it to
`~/Pictures/Screenshots`, and its toolbar draws arrows, boxes, text and blur.
COSMIC's screenshot tool needs COSMIC's own portal to show its selection, so in
Hyprland use these.

## Notifications

| Keys | Does |
| ---- | ---- |
| `Super+,` | Dismiss the newest |
| `Super+Shift+,` | Dismiss all |
| `Super+Ctrl+,` | The notification center: open or close |
| `Super+Alt+,` | Do not disturb on/off |

swaync shows them at the top right and keeps them in the notification center
until you dismiss them. The center (`Super+Ctrl+,`, or a click on the bell in
the bar) has, from the top: quick toggles that show what is on (Wi-Fi, airplane
mode, Bluetooth, sound, microphone, night light) and two buttons (a screenshot,
lock), the volume, the player when one plays, then the
notifications with "Clear all" and the do not disturb switch. A click on a
notification runs its action; its × dismisses it. `Esc` closes the center.

The bell shows a dot while there are notifications and is crossed out while do
not disturb is on (they go to the center, unseen). Right click on it: do not
disturb; middle click: dismiss all. `swaync-client` does all of it from a
terminal (`swaync-client --help`). The config is `~/.config/swaync/config.json`
(the widgets and the toggles) and `style.css`; the colors, the font and the
corners come from `theme`.

## The bar

waybar, at the top. On the left the apps, the workspaces and the player; in the
middle the clock; on the right the tray (the apps running in the background,
closed behind the arrow: hovering opens it), the tools (updates, screenshot,
clipboard, dark/light, night light, focus timer, keep the screen on), CPU · memory · GPU · disk, network ·
Bluetooth, volume · brightness, the keyboard layout, power profile · battery,
the notifications (the bell) and the power button, in blocks: each group sits
on a block of its own, and a module turns the accent under the mouse. What has
nothing to show hides (no player, no updates, no backlight on a desktop).
Hovering shows details.

A click opens the module's own menu, with everything it can do; a right click
opens its app outside the bar, or does its quick thing (waybar cannot tell
Alt+click apart):

| Module | Click: the menu | Right click |
| ------ | --------------- | ----------- |
| Arch logo | apps, terminal, files, browser · clipboard, emoji, screenshot, color · Look (theme: colors, icons, interface · dark/light · wallpaper · night light) · keys, docs, snippets, update · settings, reload the desktop | Vicinae (`Super+R`) |
| Window | (the app's icon and the title of the window in focus; a long title slides along to show it all, `window-title`) | |
| Clock | calendar, the next 7 days, to-dos, copy the date, the time, or both, settings | calcurse |
| Updates | (a click updates; hover lists them, with how many from each source: pacman, aur, mise, npm, uv) | |
| Screenshot | an area, a window, the screen; an area in 5 seconds, the screen in 5 or 10; the folder | an area |
| Clipboard | history, emoji, snippets, pick a color, empty it | the history (`Super+V`) |
| Timer | start/pause, focus 25, 50 or 15 minutes, a break of 5 or 15, skip, stop | start, pause, go on |
| Cup | (a click keeps the screen on: no lock, no screen off) | |
| CPU, memory, GPU, disk (hover: each core, the frequency and load; swap; free space; VRAM, temperature, clock, power) | processes, disk usage, force close a window · about this computer, containers, errors since boot | btop |
| Cable, Wi-Fi (the cable only while plugged in) | Wi-Fi on/off, airplane mode, connect, edit the connections, copy the IP, settings | nmtui |
| Bluetooth | on/off, devices, settings | bluetui |
| Volume | mute, mute the microphone · 25, 50, 75, 100% · devices and apps, settings · restart the audio | wiremix |
| Brightness | 25, 50, 75, 100%, night light, settings | display settings |
| Layout (of the keyboard typed on last) | switch, keyboard settings | switch (`Super+Space`) |
| Power profile | (a click: the next one, and a notification names it) | |
| Battery | power saver, balanced, performance, battery details, settings | COSMIC's power page |
| Bell | (a click opens the notification center; middle click dismisses all) | do not disturb on/off |
| Power | lock, suspend, log out, reboot, reboot into the firmware, power off | lock |

The clock shows the seconds. Hovering it shows the month, with week numbers,
and today's appointments in calcurse; scrolling goes to other months and a
middle click comes back. It is `bar clock`, not waybar's clock, whose hover
stops showing now and then.

The timer is a pomodoro (`pomodoro`): 25 minutes of focus, then a 5 minute
break (15 after every fourth), counted down on the bar, with a notification and
a sound at each end.

The menus are waybar's own (no other tool): each is a small file in
`~/.config/waybar/menus/`, one block per item, and `menu-actions` in
`config.jsonc` says what each item runs. To add one, copy an item in the file
and give its id a command there. What takes more than one command is in `bar`
(see Scripts).

The look follows `theme` (see Themes): the colors, the corners (`theme interface shape`:
round, soft or square), the font (`theme interface font`), the labels (`theme interface
labels`: icons with numbers, icons alone, or words) and the background (`theme
interface background`). The icons are all of one family
(Material Design, `nf-md-*` in the Nerd Fonts cheat sheet) and the font is a
"Propo" Nerd Font, whose icons keep their width: mixing icon families or
squeezing them into one cell is what shifts a bar out of line. The style
(`style.css`) reloads on its own; after a change in `config.jsonc`:
`dots reload waybar`.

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
