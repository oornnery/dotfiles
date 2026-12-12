-- Theme > Interface > Background: the bar's, clear, solid or transparent.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-background"
NamePretty = "Theme: background"
Icon = "preferences-desktop"
Parent = "theme-interface"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
