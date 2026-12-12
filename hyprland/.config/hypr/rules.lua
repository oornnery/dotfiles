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

-- File pickers and other dialogs float.
hl.window_rule({ match = { class = "^(xdg-desktop-portal-gtk|hyprland-share-picker|hyprpolkitagent)$" }, float = true, center = true })
hl.window_rule({ match = { title = "^(Open|Save|Choose).*" }, float = true, center = true })

-- Picture in picture: floating, small, on every workspace.
hl.window_rule({ match = { title = "^(Picture.in.[Pp]icture)$" }, float = true, pin = true, size = { 640, 360 } })

-- Vicinae, the launcher, shows up at once, without the fade.
hl.layer_rule({ match = { namespace = "vicinae" }, name = "vicinae-no-animation", no_anim = true })
