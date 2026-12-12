-- Key bindings. Super+/ lists them all in Vicinae, with the descriptions
-- given here (the "Hyprland Keys" command of extensions/dotfiles).
-- https://wiki.hypr.land/Configuring/Basics/Binds/
--
-- Workspace keys use key codes (code:10 is the key of 1), so they work the same
-- on the US and the ABNT2 keyboard.

local terminal = "alacritty"

-- bind(keys, description, action, options): action is a shell command or an
-- hl.dsp dispatcher. Commands run through uwsm-app, as their own service.
local function bind(keys, description, action, options)
  local opts = { description = description }
  for key, value in pairs(options or {}) do opts[key] = value end
  if type(action) == "string" then
    action = hl.dsp.exec_cmd("uwsm-app -- " .. action)
  end
  hl.bind(keys, action, opts)
end

-- A terminal app in a floating window (see rules.lua)
local function tui(command) return terminal .. " --class TUI.float -e " .. command end

-- Apps --------------------------------------------------------------------------
bind("SUPER + Return", "Terminal", terminal)
bind("SUPER + R", "Launcher (Vicinae)", "vicinae toggle")
bind("SUPER + B", "Browser (Helium)", "helium-browser")
bind("SUPER + SHIFT + B", "Browser (Firefox)", "firefox")
bind("SUPER + E", "Files (yazi)", terminal .. " -e yazi")
bind("SUPER + SHIFT + E", "Files (COSMIC Files)", "cosmic-files")
bind("SUPER + SHIFT + T", "System monitor (btop)", tui("btop"))
bind("SUPER + SHIFT + A", "Audio (wiremix)", tui("wiremix"))
bind("SUPER + SHIFT + W", "Wi-Fi (nmtui)", tui("nmtui"))
bind("SUPER + SHIFT + D", "Bluetooth (bluetui)", tui("bluetui"))

-- Menus (Vicinae) ----------------------------------------------------------------
-- A deeplink opens one command; ?toggle=true closes it when it is already open.
local function vicinae(path) return "vicinae 'vicinae://launch/" .. path .. "?toggle=true'" end
bind("SUPER + V", "Clipboard history", vicinae("clipboard/history"))
bind("SUPER + period", "Emoji", vicinae("core/search-emojis"))
bind("SUPER + slash", "Key bindings", vicinae("@oornnery/dotfiles/keys"))
bind("SUPER + F1", "Documentation of the dotfiles", vicinae("@oornnery/dotfiles/docs"))
bind("SUPER + SHIFT + slash", "Snippets (pet)", vicinae("@oornnery/dotfiles/snippets"))
bind("SUPER + Escape", "Lock, suspend, log out, reboot, power off", vicinae("power"))
bind("SUPER + CTRL + Escape", "Lock the screen", "loginctl lock-session")
bind("SUPER + CTRL + T", "Theme: colors, dark/light, icons, interface", "theme")
bind("SUPER + CTRL + SHIFT + T", "Theme: dark <-> light", "theme toggle")
bind("SUPER + CTRL + W", "Wallpaper, with previews", vicinae("@oornnery/dotfiles/wallpapers"))
bind("SUPER + CTRL + SHIFT + W", "Random wallpaper", "wallpaper random")

-- Keyboard: the other layout of input.lua (US <-> ABNT2), as in COSMIC, with a
-- notification that names it.
bind("SUPER + Space", "Switch the keyboard layout", hl.dsp.exec_cmd("keyboard-layout"))

-- Windows -----------------------------------------------------------------------
bind("SUPER + SHIFT + Q", "Close window", hl.dsp.window.close())
-- A window that does not answer (frozen): end its app at once (SIGKILL).
bind("SUPER + CTRL + SHIFT + Q", "Force quit the window's app", hl.dsp.window.kill())
bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + SHIFT + F", "Full width, bar stays", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + T", "Float or tile", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + O", "Split the other way", hl.dsp.layout("togglesplit"))

-- Focus with h j k l (as in the editors) or the arrows; Shift moves the window,
-- Ctrl resizes it.
local directions = {
  h = "left", j = "down", k = "up", l = "right",
  Left = "left", Down = "down", Up = "up", Right = "right",
}
local resize = { left = { -60, 0 }, right = { 60, 0 }, up = { 0, -60 }, down = { 0, 60 } }
for key, name in pairs(directions) do
  local dir = name:sub(1, 1)   -- Hyprland wants l, r, u or d
  bind("SUPER + " .. key, "Focus " .. name, hl.dsp.focus({ direction = dir }))
  -- Move, not swap: at the edge of a screen it goes to the next one, even empty.
  -- With nothing that way, two side by side stack (or the other way round).
  bind("SUPER + SHIFT + " .. key, "Move window " .. name, hl.dsp.exec_cmd("window-move " .. name))
  bind("SUPER + CTRL + " .. key, "Resize window " .. name,
    hl.dsp.window.resize({ x = resize[name][1], y = resize[name][2], relative = true }), { repeating = true })
end

bind("SUPER + mouse:272", "Move window with the mouse", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", "Resize window with the mouse", hl.dsp.window.resize(), { mouse = true })

-- Workspaces --------------------------------------------------------------------
-- One 1 to 5 for all the screens: Super+n shows n where it lives, on its screen.
for n = 1, 5 do
  local key = "code:" .. (n + 9)   -- the keys 1..5
  bind("SUPER + " .. key, "Workspace " .. n, hl.dsp.focus({ workspace = n }))
  bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. n, hl.dsp.window.move({ workspace = n }))
end
bind("SUPER + ALT + Left", "Send this workspace's windows to the left screen", hl.dsp.exec_cmd("workspace send left"))
bind("SUPER + ALT + Right", "Send this workspace's windows to the right screen", hl.dsp.exec_cmd("workspace send right"))
bind("SUPER + Tab", "Next workspace (of this screen)", hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + SHIFT + Tab", "Previous workspace (of this screen)", hl.dsp.focus({ workspace = "m-1" }))
-- Alt+Tab goes through the windows of this workspace, as on other desktops.
bind("ALT + Tab", "Next window", hl.dsp.window.cycle_next())
bind("ALT + SHIFT + Tab", "Previous window", hl.dsp.window.cycle_next({ next = false }))
bind("SUPER + S", "Scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
bind("SUPER + SHIFT + S", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

-- Screen ------------------------------------------------------------------------
bind("Print", "Screenshot of an area", "screenshot")
bind("SHIFT + Print", "Screenshot of the screen", "screenshot screen")
bind("CTRL + Print", "Screenshot of a window (click it)", "screenshot window")
bind("SUPER + SHIFT + C", "Pick a color", "hyprpicker --autocopy")
bind("SUPER + N", "Night light on/off", "sh -c 'pkill -x hyprsunset || hyprsunset --temperature 4500'")
bind("SUPER + SHIFT + R", "Reload Hyprland", "hyprctl reload")

-- Notifications -----------------------------------------------------------------
bind("SUPER + comma", "Dismiss notification", "swaync-client --close-latest --skip-wait")
bind("SUPER + SHIFT + comma", "Dismiss all notifications", "swaync-client --close-all --skip-wait")
bind("SUPER + CTRL + comma", "Notification center", "swaync-client --toggle-panel --skip-wait")
bind("SUPER + ALT + comma", "Do not disturb on/off", "swaync-client --toggle-dnd --skip-wait")

-- Volume, brightness and media, shown by swayosd (also on the lock screen) ------
local locked = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume", "Volume up", "swayosd-client --output-volume raise", locked)
bind("XF86AudioLowerVolume", "Volume down", "swayosd-client --output-volume lower", locked)
bind("XF86AudioMute", "Mute", "swayosd-client --output-volume mute-toggle", { locked = true })
bind("XF86AudioMicMute", "Mute the microphone", "swayosd-client --input-volume mute-toggle", { locked = true })
bind("XF86MonBrightnessUp", "Brightness up", "swayosd-client --brightness raise", locked)
bind("XF86MonBrightnessDown", "Brightness down", "swayosd-client --brightness lower", locked)
bind("XF86AudioPlay", "Play or pause", "swayosd-client --playerctl play-pause", { locked = true })
bind("XF86AudioNext", "Next track", "swayosd-client --playerctl next", { locked = true })
bind("XF86AudioPrev", "Previous track", "swayosd-client --playerctl prev", { locked = true })
