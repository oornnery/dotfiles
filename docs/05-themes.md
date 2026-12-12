# Themes

One command switches the colors of everything: terminal, editors, Zellij, the
desktop and the lock screen.

## Switch

```bash
theme               # the menu: colors, dark/light, icons, interface
theme colors        # pick the colors (fzf in a terminal)
theme tokyo-night   # switch to one
theme toggle        # dark <-> light
theme night         # the night light on <-> off (nightlight, Super+N)
theme wallpaper     # pick the wallpaper
theme look          # what is in use
theme -l            # list them
```

`theme` alone (also `dots theme`, `Super+Ctrl+T` in Vicinae, and the bar's
menu: a click on the Arch logo → Theme) is one menu for all of it, each
line with the one in use; interface opens a menu of its own:

```text
colors     catppuccin (dark)
toggle     light: catppuccin-latte
icons      auto: the icons of apps and files: Papirus, Cosmic...
interface  shape square  font FiraCode  labels full  background transparent
```

In Alacritty the colors picker shows each theme on the whole terminal as you
move to it; Esc puts the colors back. (Not in Zellij, nor in Windows Terminal,
whose colors `theme` does not change.) The themes are Omarchy's 24:

| Dark | Light |
| ---- | ----- |
| anduril-bluechip, catppuccin, ethereal, everforest, gruvbox, hackerman, jade-horse, kanagawa, last-horizon, lumon, matte-black, miasma, nord, retro-82, ristretto, solitude, starship, tokyo-night, vantablack | catppuccin-latte, flexoki-light, lupine, rose-pine, white |

## Dark and light

Each theme is dark or light (`mode` in its `colors.toml`); the picker shows
which, so typing `light` lists the light ones. `theme` remembers the last dark
and the last light theme used, and `theme toggle` (`Super+Ctrl+Shift+T`)
switches between them: from tokyo-night to rose-pine and back, say.
`theme dark` and `theme light` go to that one directly. Before any switch they
are catppuccin and catppuccin-latte.

COSMIC keeps a dark and a light theme of its own, and `theme` fills the one of
its mode: the dark/light switch in COSMIC's panel and Settings goes between the
same two.

## What changes

At once: Alacritty, Helix, Neovim, Hyprland borders, waybar, swaync, swayosd
(or Noctalia in their place, see [Noctalia](10-noctalia.md)), hyprlock, Vicinae
and COSMIC (see below). Zellij on its next session. The
wallpaper too, when `~/Pictures/Wallpapers/<theme>/` exists: one of its files,
at random.

Everything else uses the 16 colors of the terminal, so it follows Alacritty:
starship, fzf, bat, delta, lazygit, yazi, glow, fastfetch, herdr. fzf also
reads a file `theme` writes (`~/.local/state/theme/fzf.opts`) at every start:
the line under the cursor takes the theme's selection and accent colors, and
its boxes are round or square (`theme interface shape`). lazygit reads the corners from
one too (`~/.local/state/theme/lazygit.yml`).

Helix and Neovim use a theme they ship with when the palette names one
(`helix = "catppuccin_mocha"`); otherwise Helix uses the terminal colors and
Neovim builds a theme from the palette (mini.base16).

## Icons and interface

The look on top of the colors, the same with every theme: the icons of apps
and files, and the interface (the corners, the font, and the bar's labels and
background). The `theme` menu has them; each also takes a value, or picks one
with no value (fzf in a terminal, Vicinae from a key). The pickers, and the one of the colors, show a picture of
each choice beside the list: Vicinae shows the image, fzf draws it with chafa.
`theme` makes them when a picker opens, in `~/.local/state/theme/previews/`
(those of the icons take a few seconds the first time, then are kept).

With Walker as the launcher, `Super+Ctrl+T` is the same menu as Walker's own,
with an icon on each line: colors, dark/light, the night light, the wallpaper,
icons, interface. Colors, icons and each part of interface open their list in
the same window, each choice with its picture beside it and the one in use
marked; Esc goes back. `theme` writes the lines to
`~/.local/state/theme/menu.tsv` after each change (`theme --entries`), and
elephant's `menus/theme*.lua` read them (through `elephant/theme-menu.lua`).

```bash
theme icons Pop                    # the icons of apps and files (GTK, COSMIC): auto (the
                                   # theme's own, or Papirus) or one installed; its Dark or
                                   # Light kind follows the theme
theme interface                    # a menu of the four below
theme interface shape square       # the corners: round, soft or square (the default)
theme interface font Hack          # the font: a Nerd Font installed (FiraCode is the default)
theme interface labels compact     # the bar's modules: full (icon and number), compact
                                   # (icon), text (words)
theme interface background solid   # the bar's background: transparent (the blocks alone
                                   # on the wallpaper, the default), clear (the wallpaper a
                                   # little through it), or solid
```

The options, their choices and defaults are one list,
`~/.local/lib/dots/theme/options.sh`: the menus, the check of a value and the
completion read it.

The shape goes everywhere that has corners: the bar and its menus, the window
borders (Hyprland), the notifications and their center (swaync), the volume
pop-up (swayosd), the lock screen; and in the terminal the boxes of fzf, the
floats of Neovim, lazygit's panels and Zellij's panes (those are round or
square: soft is round there). Zellij has no include, so `theme` writes a copy
of its `config.kdl` with the corners at the end
(`~/.local/state/theme/zellij-config.kdl`) and the shell points Zellij at it
(`ZELLIJ_CONFIG_FILE`); a Zellij already open redraws with them. After
editing `config.kdl`, run `theme` (or `dots pull`) for Zellij to see the
change. The font
goes to the bar, the notifications, the pop-up, the lock screen, Alacritty and
COSMIC's monospace font: the bar takes its "Propo" kind, the terminal the plain
one, so `theme interface font` lists only the Nerd Fonts installed with both.
`packages/desktop.txt` installs FiraCode, JetBrainsMono, CaskaydiaCove
(Cascadia Code) and Hack. The labels are sets in `~/.config/waybar/icons/`.

The choices are saved in `~/.local/state/theme/look`, and fill `{{ radius }}`,
`{{ radius_small }}`, `{{ font }}`, `{{ corners }}`, `{{ border }}`,
`{{ bar_alpha }}` and `{{ icons }}` in the templates.

## The sizes

The bar, its menus, the notifications and their center, the volume pop-up and
the lock screen share one set of sizes, so they look like one thing. Each
style file says so at the top; keep to them when you change one:

| What | Size |
| ---- | ---- |
| Between things (gaps, margins) | 4px; 8px between groups |
| Inside things (padding) | 8px; 4px in menus and lists; 12px at the ends of a block of the bar, 6px around each module in it |
| The line around menus, tooltips, pop-ups | 1px of the accent; 2px for windows and the lock field |
| Text | 13px; 12px for the small kind (time, artist, "Clear all") |
| Sliders, progress bars | 4px tall |
| The bar | 30px tall, blocks of 22px |
| Corners | `{{ radius }}` outside (menus, pop-ups, windows), `{{ radius_small }}` inside (buttons, items, cards, sliders) |

The groups of the bar are blocks on @surface, and a module in them turns the
accent under the mouse; in the notification center the toggles, the buttons
and the notifications sit on @surface the same way; in a menu the accent marks
the item under the mouse.

## COSMIC

`theme` also writes `~/.local/state/theme/cosmic.ron`, a COSMIC theme like the
ones its Settings exports, and applies it with
`cosmic-settings appearance import`. COSMIC works out its colors from the base
ones (background, text, accent, green, yellow, red) and switches to dark or
light with the theme. It works from Hyprland too: COSMIC has it at the next
login there.

COSMIC Terminal gets the colors of Alacritty: `theme` writes them as its
color scheme (`~/.config/cosmic/com.system76.CosmicTerm/v1/`), and the open
terminals change at once. That scheme is the only one there, so one imported
by hand goes away at the next `theme`. The live colors of the picker need
Alacritty: COSMIC Terminal ignores them.

The same file turns on frosted glass (blur behind the panel, the menus and the
windows; maximized apps stay solid) and sets the icons and fonts (the monospace
one is `theme interface font`'s). The import
takes the whole file, so these win over what was set in COSMIC's Settings:
change them in `templates/cosmic.ron.tpl`.

Icons: Papirus (`papirus-icon-theme`), dark or light with the theme, in COSMIC
and in the GTK apps (Firefox, the file pickers), which also go dark or light.
A theme can name other icons with `icons = "<name>"` in its `colors.toml`.

## Claude desktop

The Claude desktop app takes the theme too, through a mod of this repo:
`extensions/claude/dots-theme`, a plugin from the local marketplace `dots`
that `claude/.claude/settings.json` declares and turns on. `theme` writes
`~/.local/state/theme/claude-desktop.json` (`templates/claude-desktop.json.tpl`);
the mod reads it when a session starts, and again every 3 seconds, so an open
session changes with `theme`. The app checks the contrast of a theme against its
own parts and paints none that falls short: everforest, gruvbox, miasma and
rose-pine get the app's own colors, dark or light as the theme. Claude runs a
copy of the mod: after changing it, raise `version` in its `plugin.json` and
run `claude plugin update dots-theme@dots`.

The app's terminal has colors of its own: the shell gives it the theme's when it
starts there (`TERM_PROGRAM=claude-desktop`, in `shell/tools.sh`). An open one
keeps its colors until a new one opens.

## Add a theme

A theme is one file: `themes/.config/themes/<name>/colors.toml`, in the format
of [Omarchy](https://github.com/basecamp/omarchy/tree/master/themes), so any of
its themes can be copied in (the ones of its community too: each is a repo with
a `colors.toml`). Then `theme <name>`. A theme without `orange` or `brown` gets
them from `yellow`.

## How it works

`theme` reads `colors.toml` and the look, and fills each template of
`themes/.config/themes/templates/`: `{{ red }}` becomes `#f38ba8` and
`{{ red_strip }}` becomes `f38ba8`. The results go to `~/.local/state/theme/`,
which the apps read (by an import, an include or a link). Then it tells the
running apps to reload.

To theme one more app: write a template for it, point the app at the result in
`~/.local/state/theme/`, and add the reload to `bin/.local/bin/theme` if the app
does not watch its files.
