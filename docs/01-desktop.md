# Desktop

Hyprland, with Noctalia as the shell: the bar at the top, the notifications,
the volume pop-up and the launcher (see [Noctalia](10-noctalia.md)). The config
is in `hyprland/.config/hypr/`, one file per topic. `Super+/` (or
`Super+Alt+K`) lists every key live, `Super+F1` (or `Super+Alt+H`) opens these
docs.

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
| `Super+R` | Launcher: the apps, then theme, keys, docs... in tabs |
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

## Launcher

`Super+R` opens the menus panel at its first tab, the apps: type to search,
`Enter` opens the one under the cursor, `Esc` or the same key closes it. Beside
the list is what that line is: an app's icon and command, a key on a drawn
keyboard, a doc's section. `Tab` goes to the next tab: the theme, the keys,
the docs, the snippets, the wallpapers, `dots` and its reloads; the keys below
open it at theirs (see [Noctalia](10-noctalia.md#the-launcher)).

| Keys | Opens | In the terminal (fzf) |
| ---- | ----- | --------------------- |
| `Super+V` | Clipboard history | |
| `Super+.` | Emoji | |
| `Super+/`, `Super+Alt+K` | Hyprland keys, live from `hyprctl binds` | `keys` (`Alt+?`), with every other key too |
| `Super+F1`, `Super+Alt+H` | These docs, searchable by any word | `docs` |
| `Super+Shift+/` | Snippets (pet): copy a command | `Ctrl+X Ctrl+R` |
| `Super+Ctrl+W` | Wallpapers | `wallpaper` |
| `Super+Ctrl+T` | Theme: colors, dark/light, icons, interface | `theme` |
| `Super+Alt+Space` | System menu: theme, wallpaper, reload, update, docs... | `dots` |
| `Super+Escape` | Lock, suspend, log out, reboot, power off | |

The terminal ones are full screen in fzf, laid out like television: the search
on top, the list, and a preview on the right (the section, the palette, the
image). `docs` works on WSL too.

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
| `Super+Ctrl+h/j/k/l` | Resize (hold to repeat; up and down on the arrows too) |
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
| `Super+Tab` / `Super+Shift+Tab`, `Super+Ctrl+→` / `←` | Next / previous workspace of the screen |
| `Super+S` | Show or hide the scratchpad |
| `Super+Shift+S` | Send the window to the scratchpad |
| 4 fingers sideways | Switch workspace on the touchpad |

One 1 to 5 for all the screens: `Super+2` shows 2 on the screen it is on, and
every bar shows all five. `Super+Alt+←/→` sends the windows of this workspace
to the one showing on the screen at that side, and `Super+Alt+↓` swaps the
screens' windows (with three, each screen's go to the next one at the right).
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
| `Super+Ctrl+T` | The theme picker: colors, font, icons, shape, each tried as you move to it |
| `Super+Alt+Space` | The system menu (`dots`): theme, wallpaper, reload, update, docs... |
| `Super+Ctrl+Shift+T` | Dark ↔ light: the last theme of the other kind (`theme toggle`) |
| `Super+Ctrl+W` | Wallpapers, each with its picture and colors (`wallpaper` in a terminal: with previews) |
| `Super+Ctrl+Shift+W` | A random wallpaper |

satty opens floating in the middle of the screen. In it, `Enter` copies the
image and `Ctrl+S` saves it to `~/Pictures/Screenshots`.

## Wallpaper

Images, animated GIFs and videos from `~/Pictures/Wallpapers` (make the folder
and drop them in). `Super+Ctrl+W` lists them in the launcher, with the
subfolder of each; `wallpaper` in a terminal shows a picture of each (a frame
of the videos). `Enter` sets the one you are on.

- Images and GIFs: awww, with a short transition.
- Videos (mp4, webm, mkv, mov): mpvpaper, without sound and in a loop. It
  pauses while windows cover it, so it costs nothing when you are working.
  It plays a lighter copy (the size that fills the monitors, 30 fps), made the first time,
  so a 1440p 60 fps video does not keep the GPU busy.
- The last one comes back when Hyprland starts.
- A subfolder named after a theme (`~/Pictures/Wallpapers/gruvbox/`) goes with
  it: switching to that theme takes a wallpaper from there.

From the terminal: `wallpaper <file>`, `wallpaper random` (see Scripts).

## Sound, brightness and media

The keys on the keyboard work, also on the lock screen: volume, mute, microphone
mute, brightness, play/pause, next and previous. Noctalia shows each in its
pop-up, in the colors of the theme. On the bar, scrolling over the volume or
the brightness changes them, and a click opens their tab of the control center.
The player on the bar (left, next to the workspaces) shows what is playing; a
click opens its tab, a right click plays or pauses.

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

Noctalia shows them and keeps them in its history, on disk, until you clear
them. The bell on the bar opens the history, with do not disturb (right click:
do not disturb). `Super+,` closes the ones on screen (Noctalia has no command
for the newest alone); they stay in the history.

## The bar

Noctalia's, at the top: the apps, the workspaces, the window and the player on
the left; the clock in the middle; on the right the tray, the tools (updates,
screenshot, clipboard, dark/light, night light, focus timer, keep the screen
on), the system, the connections, sound, the keyboard layout, energy, the bell
and the power menu. Every block, its clicks, and the look that follows `theme`:
[Noctalia](10-noctalia.md#the-bar).

The timer is a pomodoro (`pomodoro`): 25 minutes of focus, then a 5 minute
break (15 after every fourth), with a notification and a sound at each end;
`pomodoro status` says what is left.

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
