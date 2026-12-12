-- Keyboard, mouse and touchpad.
-- https://wiki.hypr.land/Configuring/Basics/Variables/#input

-- Every keyboard types US by default (the USB one), with ABNT2 as the second
-- layout: Super+Space switches (binds.lua)...
hl.config({
  input = {
    kb_layout = "us,br",
    kb_variant = ",abnt2",    -- "intl" or "altgr-intl" in the first for accents on a US keyboard
    kb_options = "",
    repeat_rate = 40,
    repeat_delay = 250,
    numlock_by_default = true,
    follow_mouse = 1,
    sensitivity = 0,
    touchpad = {
      natural_scroll = true,
      clickfinger_behavior = true,   -- two fingers click = right click
      scroll_factor = 0.5,
    },
  },
})

-- ...and the notebook's own keyboard types ABNT2 first, US second. Laptops
-- almost always name it like this; `hyprctl devices` lists the names, if yours differs.
hl.device({ name = "at-translated-set-2-keyboard", kb_layout = "br,us", kb_variant = "abnt2," })

-- Touchpad: three fingers to the side switch workspace.
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
