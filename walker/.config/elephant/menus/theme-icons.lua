-- Theme > Icons: the icons of apps and files, a picture of each.
-- The lines: ../theme-menu.lua. Esc goes back to the menu before.
Name = "theme-icons"
NamePretty = "Theme: icons"
Icon = "preferences-desktop-icons"
Parent = "theme"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
