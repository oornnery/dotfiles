-- The system menu's Reload with Walker: each part `dots reload` loads again
-- (`dots reload --list`). Enter runs `dots reload <part>`.
Name = "reload"
NamePretty = "Reload"
Icon = "view-refresh"
FixedOrder = true

local icons = {
  shell = "utilities-terminal",
  hypr = "preferences-desktop",
  waybar = "preferences-desktop-display",
  swaync = "preferences-desktop-notification",
  wallpaper = "preferences-desktop-wallpaper",
  audio = "audio-card",
}

function GetEntries()
  local entries = {}
  local out = io.popen("dots reload --list 2>/dev/null")
  if not out then return entries end
  for line in out:lines() do
    local name, what = line:match("^([^:]+):(.*)$")
    if name then
      table.insert(entries, {
        Text = name,
        Subtext = what,
        Icon = icons[name] or "view-refresh",
        Actions = { run = "dots reload " .. name },
      })
    end
  end
  out:close()
  return entries
end
