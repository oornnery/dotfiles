-- Environment of the apps started from Hyprland.

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Wayland for every toolkit that can use it.
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- The login screen starts Hyprland without ~/.local/bin in PATH; the keys run
-- scripts from there (theme, screenshot, wallpaper). This is for what Hyprland
-- runs itself; ~/.config/uwsm/env does the same for what uwsm-app runs.
local bin = os.getenv("HOME") .. "/.local/bin"
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then
  hl.env("PATH", bin .. ":" .. path)
end

hl.config({
  xwayland = { force_zero_scaling = true },   -- X11 apps sharp on scaled screens
  ecosystem = { no_update_news = true, no_donation_nag = true },
})
