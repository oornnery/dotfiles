-- Theme > Interface > Shape: the corners, round, soft or square.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-shape"
NamePretty = "Theme: shape"
Icon = "preferences-desktop-theme-global"
Parent = "theme-interface"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
