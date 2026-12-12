-- Window rules. `hyprctl clients` shows the class and title of each window.
-- https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-- Apps cannot maximize themselves; the tiling decides.
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Fix dragging in some X11 apps (menus without class or title).
hl.window_rule({
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

-- Small terminal apps (btop, wiremix, nmtui, bluetui) float in the middle.
-- The keys start them as `alacritty --class TUI.float -e <app>`.
hl.window_rule({ match = { class = "^TUI\\.float$" }, float = true, center = true, size = { 1000, 640 } })

-- COSMIC Settings (a click on the battery opens its power page) floats too.
hl.window_rule({ match = { class = "^com\\.system76\\.CosmicSettings$" }, float = true, center = true, size = { 1000, 700 } })

-- HyprPanel's settings window (`panel hyprpanel`) floats: HyprPanel's own rule
-- for it is a `hyprctl keyword`, which Hyprland 0.57's Lua config no longer has.
hl.window_rule({ match = { title = "^(hyprpanel-settings|(Save|Import) Hyprpanel.*)$" }, float = true, center = true })

-- Videos and pictures stay solid out of focus (look.lua makes the others a little
-- see-through): mpv, imv, and a browser's picture in picture.
hl.window_rule({ match = { class = "^(mpv|imv)$" }, opaque = true })
hl.window_rule({ match = { title = "^Picture.in.[Pp]icture$" }, opaque = true })

-- satty, where a screenshot opens to be marked up (the `screenshot` script).
hl.window_rule({ match = { class = "^com\\.gabm\\.satty$" }, float = true, center = true, size = { 1400, 850 } })

-- File pickers and other dialogs float.
hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk|hyprland-share-picker|hyprpolkitagent)$" }, float = true, center = true })
hl.window_rule({ match = { title = "^(Open|Save|Choose).*" }, float = true, center = true })

-- Picture in picture: floating, small, on every workspace.
hl.window_rule({ match = { title = "^(Picture.in.[Pp]icture)$" }, float = true, pin = true, size = { 640, 360 } })

-- The launcher, Vicinae or Walker, shows up at once, without the fade.
hl.layer_rule({ match = { namespace = "vicinae" }, name = "vicinae-no-animation", no_anim = true })
hl.layer_rule({ match = { namespace = "walker" }, name = "walker-no-animation", no_anim = true })
