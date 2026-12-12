-- Theme > Interface: shape, font, labels, background.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-interface"
NamePretty = "Theme: interface"
Icon = "preferences-desktop-theme"
Parent = "theme"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
