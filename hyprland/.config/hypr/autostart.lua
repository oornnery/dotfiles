-- What starts with Hyprland, only in this session (COSMIC keeps its own).
-- uwsm-app runs each one as a systemd service of the session, the way uwsm
-- expects; `systemctl --user status` shows them.

local function start(command) hl.exec_cmd("uwsm-app -- " .. command) end

hl.on("hyprland.start", function()
  -- The bar, notifications and the volume pop-up: waybar + swaync + swayosd, or
  -- HyprPanel, as `panel` last chose (it starts each through uwsm-app).
  hl.exec_cmd("panel start")
  start("hypridle")                              -- lock and screen off when idle
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")   -- password prompts
  start("vicinae server")                        -- the launcher, ready before Super+R
  start("launcher start")                        -- Walker's services, when it is the launcher in use
  start("wallpaper restore")                     -- the last wallpaper (image, GIF or video)
end)
