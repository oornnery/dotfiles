-- Super+/ in Walker: every Hyprland key bound with a description, live from
-- `hyprctl binds -j`, so the list is what Hyprland has now. The descriptions
-- are written in ~/.config/hypr/binds.lua. Enter copies the keys.
-- The same list as the "Hyprland Keys" command of Vicinae (extensions/dotfiles).
-- elephant runs this with gopher-lua: Lua 5.1, so no bit operators.
Name = "keys"
NamePretty = "Hyprland Keys"
Icon = "preferences-desktop-keyboard"
FixedOrder = true
Action = "wl-copy" -- the Value comes in on stdin

-- modmask is a sum of bits, one per modifier.
local modifiers = { { 64, "Super" }, { 8, "Alt" }, { 4, "Ctrl" }, { 1, "Shift" } }

local function keys(bind)
  local held = {}
  for _, m in ipairs(modifiers) do
    if math.floor(bind.modmask / m[1]) % 2 == 1 then table.insert(held, m[2]) end
  end
  -- Workspace keys are bound by code: code:10 is the key 1, code:19 the key 0.
  local key = bind.key
  if key == nil or key == "" then key = tostring((bind.keycode - 9) % 10) end
  table.insert(held, key)
  return table.concat(held, " + ")
end

function GetEntries()
  local entries = {}
  local handle = io.popen("hyprctl binds -j 2>/dev/null")
  if not handle then return entries end
  local binds = jsonDecode(handle:read("*a"))
  handle:close()
  if type(binds) ~= "table" then return entries end -- Hyprland is not running
  for _, bind in ipairs(binds) do
    if bind.description and bind.description ~= "" then
      local k = keys(bind)
      table.insert(entries, { Text = bind.description, Subtext = k, Value = k })
    end
  end
  return entries
end
