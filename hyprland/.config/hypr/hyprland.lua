-- ~/.config/hypr/hyprland.lua
-- Hyprland reads this file; the rest is split by topic in this folder.
-- Reference: https://wiki.hypr.land/Configuring/Start/
--
-- After a change: Super+Shift+R reloads (or `hyprctl reload`).

local home = os.getenv("HOME")

-- Load each file even when one fails, so a typo never leaves you without the
-- keys; the error shows on screen.
local function load(path)
  local ok, err = pcall(dofile, path)
  if not ok then
    hl.exec_cmd("hyprctl notify 3 15000 0 " .. string.format("%q", "hyprland: " .. tostring(err)))
  end
end

for _, name in ipairs({ "env", "monitors", "input", "look", "rules", "binds", "autostart" }) do
  load(home .. "/.config/hypr/" .. name .. ".lua")
end

-- Border and background colors, written by `theme`.
load(home .. "/.local/state/theme/hyprland.lua")
