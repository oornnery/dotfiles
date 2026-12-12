-- What Walker's theme menus share (menus/theme.lua, theme-*.lua): each sets its
-- Name and runs this, which lists the lines of that menu. The lines are
-- `theme --entries`, which `theme` keeps in ~/.local/state/theme/menu.tsv after
-- each change: GetEntries runs at each keystroke, so it reads the file and runs
-- nothing but pgrep (the night light changes outside `theme`).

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
    local menu, text, what, icon, picture, command, now =
      line:match("^([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)\t([^\t]*)$")
    if menu == Name then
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
