-- Super+Ctrl+T with Walker: all of `theme` in one list, with an icon and a
-- picture each: dark/light, the night light, the wallpaper, then every choice
-- of colors, icons, shape, font, labels and background (the one in use is
-- marked). Enter runs it. The lines are `theme --entries`, which `theme` keeps
-- in ~/.local/state/theme/menu.tsv after each change: this runs at each
-- keystroke, so it reads the file and runs nothing but pgrep.
Name = "theme"
NamePretty = "Theme"
Icon = "preferences-desktop-theme"
FixedOrder = true

local state = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/theme"

local function lines()
  local file = io.open(state .. "/menu.tsv")
  if file then
    local text = file:read("*a")
    file:close()
    return text
  end
  local out = io.popen("theme --entries 2>/dev/null") -- the first time only
  if not out then return "" end
  local text = out:read("*a")
  out:close()
  return text
end

function GetEntries()
  local entries = {}
  local lit = os.execute("pgrep -x hyprsunset >/dev/null 2>&1") == 0
  for line in lines():gmatch("[^\n]+") do
    local text, what, icon, picture, command, now =
      line:match("^([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)$")
    if text then
      if command == "nightlight" then what = (lit and "on" or "off") .. what:gsub("^%a+", "") end
      local entry = { Text = text, Subtext = what, Icon = icon, Keywords = {} }
      for word in what:gmatch("%a+") do table.insert(entry.Keywords, word:lower()) end
      if picture ~= "" then
        entry.Preview = picture
        entry.PreviewType = "file"
      end
      if command:match("^menu:") then
        entry.SubMenu = command:sub(6)
      else
        entry.Actions = { run = command }
      end
      if now == "1" then entry.State = { "current" } end
      table.insert(entries, entry)
    end
  end
  return entries
end
