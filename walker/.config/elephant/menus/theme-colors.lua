-- Theme > Colors: every theme, a picture of each.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-colors"
NamePretty = "Theme: colors"
Icon = "preferences-desktop-color"
Parent = "theme"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
