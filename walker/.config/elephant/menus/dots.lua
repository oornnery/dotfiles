-- Super+Alt+Space with Walker: the system menu, every `dots` command with an
-- icon (`dots --commands`: the ones this machine has). theme, wallpaper, docs,
-- keys, reload, Wi-Fi and power open their own list here; the rest run
-- `dots <name>`, in a floating terminal when they print or ask (the
-- `# terminal:` line of each command).
Name = "dots"
NamePretty = "System"
Icon = "preferences-system"
FixedOrder = true

local icons = {
  theme = "preferences-desktop-theme",
  wallpaper = "preferences-desktop-wallpaper",
  docs = "help-contents",
  keys = "input-keyboard",
  reload = "view-refresh",
  tui = "utilities-terminal",
  update = "system-software-update",
  edit = "document-edit",
  install = "package-x-generic",
  link = "emblem-synchronizing",
  pull = "folder-sync",
  status = "git",
  test = "dialog-information",
}
local menus = { theme = "theme", wallpaper = "wallpapers", docs = "docs", keys = "keys", reload = "reload" }

function GetEntries()
  local entries = {}
  local out = io.popen("dots --commands 2>/dev/null")
  if not out then return entries end
  for line in out:lines() do
    local name, what = line:match("^([^:]+):(.*)$")
    if name then
      local entry = {
        Text = name:gsub("^%l", string.upper),
        Subtext = what,
        Icon = icons[name] or "preferences-system",
        Keywords = { name },
      }
      if menus[name] then
        entry.SubMenu = menus[name]
      else
        entry.Actions = { run = "dots " .. name }
      end
      table.insert(entries, entry)
    end
  end
  out:close()
  table.insert(entries, {
    Text = "Wi-Fi",
    Subtext = "the networks nearby: join, leave, on/off",
    Icon = "network-wireless",
    SubMenu = "wifi",
  })
  table.insert(entries, {
    Text = "Power",
    Subtext = "lock, suspend, log out, reboot, power off (Super+Escape)",
    Icon = "system-shutdown",
    SubMenu = "power",
  })
  return entries
end
