-- Theme > Interface > Font: the Nerd Fonts installed.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-font"
NamePretty = "Theme: font"
Icon = "preferences-desktop-font"
Parent = "theme-interface"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
