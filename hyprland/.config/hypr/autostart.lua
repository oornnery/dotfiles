-- What starts with Hyprland, only in this session (COSMIC keeps its own).
-- uwsm-app runs each one as a systemd service of the session, the way uwsm
-- expects; `systemctl --user status` shows them.

local function start(command) hl.exec_cmd("uwsm-app -- " .. command) end

hl.on("hyprland.start", function()
  start("waybar")                                -- the bar
  start("swaync")                                -- notifications and their center
  start("hypridle")                              -- lock and screen off when idle
  start("swayosd-server")                        -- volume and brightness on screen
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")   -- password prompts
  start("vicinae server")                        -- the launcher, ready before Super+R
  start("launcher start")                        -- Walker's services, when it is the launcher in use
  start("wallpaper restore")                     -- the last wallpaper (image, GIF or video)
end)
