-- What starts with Hyprland, only in this session (COSMIC keeps its own).
-- uwsm-app runs each one as a systemd service of the session, the way uwsm
-- expects; `systemctl --user status` shows them.

local function start(command) hl.exec_cmd("uwsm-app -- " .. command) end

hl.on("hyprland.start", function()
  -- Noctalia: the bar, notifications, pop-ups and launcher (it starts through uwsm-app).
  hl.exec_cmd("panel start")
  start("hypridle")                              -- lock and screen off when idle
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")   -- password prompts
  start("wallpaper restore")                     -- the last wallpaper (image, GIF or video)
end)
