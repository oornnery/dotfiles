# Walker

[Walker](https://github.com/abenz1267/walker) is a second launcher, set up next
to Vicinae to compare the two. Vicinae stays the default; one command switches,
and the same keys then open the other one. Walker is the window (GTK4);
[elephant](https://github.com/abenz1267/elephant) is the service behind it that
holds the data: apps, clipboard, emoji, files, and the menus of this repo.

Written against Walker 2.17.2 and elephant 2.22.1. elephant's README says its
development is on hold (September 2026); Walker still gets releases.

## Switch

```bash
launcher use walker    # the keys open Walker; starts elephant and Walker's service
launcher use vicinae   # back; stops them
launcher use          # which one is in use
```

The choice is the file `~/.local/state/dotfiles/launcher`, so it stays after a
new login: Hyprland runs `launcher start` when it starts (`autostart.lua`),
which starts Walker's services when Walker is the one. The keys in `binds.lua`
and the bar's menus run `launcher <list>`, which opens the one in use:

| Keys | `launcher` | Vicinae | Walker |
| ---- | ---------- | ------- | ------ |
| `Super+R` | (none) | the root search | apps, math, the lists by name |
| `Super+V` | `clipboard` | clipboard history | `-m clipboard` |
| `Super+.` | `emoji` | emoji | `-m symbols` |
| `Super+/` | `keys` | Hyprland keys | `-m menus:keys` |
| `Super+F1` | `docs` | these docs | `-m menus:docs` |
| `Super+Shift+/` | `snippets` | snippets (pet) | `-m menus:snippets` |
| `Super+Ctrl+W` | `wallpapers` | wallpapers, a grid | `-m menus:wallpapers` |
| `Super+Escape` | `power` | power | `-m menus:power` |
| `Super+Ctrl+T` | `theme` | the theme picker | `-m menus:theme` |
| `Super+Alt+Space` | `dots` | a dmenu of the commands | `-m menus:dots` |

The same key closes it. Vicinae's server runs either way: with Vicinae in use,
the pickers of `theme`, `wallpaper pick` and `dots` with no terminal are its
dmenu.

`Super+Alt+Space` is the system menu: `dots` from a key, in the launcher in
use. In Walker it is a menu with an icon per line (`menus/dots.lua`): theme,
wallpaper, docs, keys, reload, Wi-Fi and power open their own list in the same
window; update, edit, status... open in a floating terminal. `Super+Ctrl+T` is
the theme menu (`menus/theme*.lua`): a list per part, a picture of each choice, see
[Themes](05-themes.md). The pickers left with no terminal (`dots tui`,
`update`'s list...) are Walker's dmenu (`ui/walker.sh`): text only, as dmenu
has no icons or preview.

Walker has no tabs: one list at a time. `;` lists the others, and each has its
key above. A key that switches lists inside the window (an action
`provider:<name>`) fires only for the actions elephant reports for the item,
so it would work in the repo's menus and not in the apps or the clipboard:
not set up.

## Install

Walker is not in `packages/desktop.txt`: its packages are a list of their own,
`packages/walker.txt`, since it is here to be compared. `install.sh` does not
install them:

```bash
paru -S --needed $(sed 's/#.*//' ~/dotfiles/packages/walker.txt)
```

`./install.sh links` links its settings (the `walker` package, the desktop
only). Then `launcher use walker`. To take it away: `launcher use vicinae`, then
`paru -Rns` the same list.

## In Walker

`Super+R` searches the apps, does math (`2+2*3`, units too: qalc), and finds
the lists by name ("docs", "clipboard", "power", "wifi", "bluetooth"). A
prefix searches one thing:

| Type first | Searches |
| ---------- | -------- |
| `;` | the lists: every provider and menu |
| `@` | the web: DuckDuckGo first, then Google, Arch Wiki, AUR, GitHub, YouTube (`elephant/websearch.toml`) |
| `/` | files (fd) |
| `$` | the open windows |
| `>` | a command, or one of `$PATH` |
| `:` | the clipboard history |
| `.` | emoji |
| `=` | math |

`Enter` runs the first action, `Alt+J` lists every action of an item, `Esc`
closes, `Ctrl+E` turns fuzzy search off (on an item that has no Ctrl+E of its
own). The hints at the bottom show the keys of the item under the cursor.

The repo's menus, with their keys:

| Menu | Lists | Enter | And |
| ---- | ----- | ----- | --- |
| keys | every key with a description, live from `hyprctl binds -j` | copy the keys | |
| docs | every section of `docs/`, searchable by any word; the section on the right | read the page (glow, floating) | `Ctrl+E` edit, `Ctrl+Shift+C` copy the section |
| snippets | the pet snippets, the command under each | copy | `Ctrl+Enter` type it in the window (wtype), `Ctrl+E` edit |
| wallpapers | `~/Pictures/Wallpapers` and its folders, a picture beside each and a large one on the right | set it (`wallpaper`) | `Ctrl+R` random from its folder, `Ctrl+O` open the folder, `Ctrl+Shift+C` copy the path |
| power | lock, suspend, log out, reboot, reboot to the firmware, power off | that | |
| theme | colors, dark/light, night light, wallpaper, icons, interface; each list opens its own (`theme-colors`, `theme-shape`...), a picture beside each choice | open it, or switch to it | `Esc` back |
| dots | the system: the `dots` commands, Wi-Fi, power | open its list, or run it | |
| reload | the parts `dots reload` loads again | reload it | |
| wifi | the networks nearby, the signal as the icon; on/off, scan again, nmtui | join it, or leave the one in use | |

From Vicinae's store extensions (`packages/vicinae.txt`), Walker has: Arch
packages (`;` then "Arch"; installs with paru in a terminal), Bluetooth, the
audio devices (wireplumber) and the player (playerctl).

## How it is made

| File | What |
| ---- | ---- |
| `hyprland/.local/bin/launcher` | the switch, and what each list opens in each launcher |
| `walker/.config/walker/config.toml` | what differs from Walker's defaults: the theme, the search, the menus' actions and keys |
| `walker/.config/walker/themes/dotfiles/` | the look: `style.css`, and the wallpaper row (`item_menus-wallpapers.xml`) |
| `themes/.config/themes/templates/walker.css.tpl` | the colors, corners and font of `theme`, which `style.css` imports |
| `walker/.config/elephant/elephant.toml` | elephant: the terminal it opens things in |
| `walker/.config/elephant/archlinuxpkgs.toml` | packages install with paru |
| `walker/.config/elephant/menus/` | the repo's menus: `power.toml`, and `docs`, `keys`, `snippets`, `wallpapers` in Lua |

A menu is a file in `menus/`: a TOML list, or a Lua script whose
`GetEntries()` returns the items (gopher-lua: Lua 5.1, with `io.popen` for
commands and `jsonDecode`). An item has `Text`, `Subtext`, `Value`, `Icon`,
`Preview` and `Actions`, each a shell command; one without `%VALUE%` gets the
`Value` on its stdin. `RefreshOnChange` names files or folders: the items are
made when elephant starts, and again only when those change. The Lua menus are
the same lists as the commands of the Vicinae extension
(`extensions/dotfiles/src/`), read the same way. After changing or adding a
menu: `pkill -x walker; pkill -x elephant`, and the next key starts both again.

Walker reads `style.css`, and so the colors of `theme`, each time it opens: a
new theme shows at the next `Super+R`. Its own default theme, with every class:
`/etc/xdg/walker/themes/default/`.

## Walker and Vicinae

| What | Vicinae | Walker | |
| ---- | ------- | ------ | - |
| Apps, math, files, windows, clipboard (text and images), emoji, media | yes | yes | the same |
| Look from `theme` | the colors | the colors, the corners and the font | better |
| The repo's lists (keys, docs, snippets, power) | an extension in TypeScript, built by `install.sh vicinae` | menus in Lua and TOML, no build | simpler to change |
| Docs | the section as rendered markdown, the whole page inside it | the section as Pango markup made from its markdown (headings in the accent, code, a table as one line per row), the page in glow in a terminal | about the same |
| Snippets | grouped by tag; Enter copies, an action pastes | no groups (the tags are searchable); Enter copies, `Ctrl+Enter` types it | about the same |
| Wallpapers | a grid with pictures; video frames made one at a time while it is open | a list, a small picture per row and a large one beside; the frames are made when elephant starts or the folder changes, so the first time with many videos takes a while | worse |
| Pickers with no terminal | dmenu with a picture per line | `theme` and `dots` are menus with icons and pictures; the rest dmenu, text only | about the same |
| Wi-Fi | the networks, join and leave | a menu (`menus/wifi.lua`, nmcli): the networks with their signal, join (a password in a terminal), leave, on/off | the same |
| Store extensions | the Raycast-style store; 16 in `packages/vicinae.txt` | Arch packages, Bluetooth, audio devices, the player | worse |
| Settings | a window (`Ctrl+,`) and a file | files only | |
| Project | active | elephant on hold | a risk |

What Walker cannot do here, of what Vicinae does: Pacman updates, systemd
services, the process manager and kill port, caffeinate, the screens,
Helium's bookmarks, history and tabs, zoxide's folders, SSH hosts, mise, IT
tools, Nerd Font icons. elephant has no provider for them; each could be a menu
in Lua, as the repo's are. Also: a grid for a menu (Walker 2.17 reads no
`item_*_grid.xml` from a theme for one), tabs, and a picture per line in dmenu.
