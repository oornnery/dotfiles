-- Theme > Interface > Labels: the bar's modules, full, compact or text.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-labels"
NamePretty = "Theme: labels"
Icon = "preferences-desktop-display"
Parent = "theme-interface"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
