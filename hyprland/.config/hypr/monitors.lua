-- Monitors. `hyprctl monitors all` lists them with their modes.
-- https://wiki.hypr.land/Configuring/Basics/Monitors/

-- Any monitor: its best mode, placed automatically, at scale 1 (the "auto" scale
-- made everything too big). 1.25 or 1.5 make it larger again.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- One monitor in particular, by its name or description:
-- hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
-- hl.monitor({ output = "desc:Dell Inc. DELL U2723QE", mode = "preferred", position = "auto-right", scale = 1.5 })

