-- Super+Ctrl+T with Walker: the theme menu, as `theme` in a terminal. Colors,
-- icons and interface open their own list here (theme-*.lua), each choice with
-- its picture and the one in use marked; dark/light and the night light run at
-- once. The lines come from `theme --entries`, through ../theme-menu.lua.
Name = "theme"
NamePretty = "Theme"
Icon = "preferences-desktop-theme"
FixedOrder = true
dofile((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/elephant/theme-menu.lua")
