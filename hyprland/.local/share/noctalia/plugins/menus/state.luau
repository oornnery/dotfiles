--!nonstrict
-- A button of the bar whose icon says a state. Its command prints
-- `<state> [label]`; the state picks the glyph and the color, the label goes
-- beside the icon. A state with no color keeps the bar's own; a state in
-- `hidden` takes the button off the bar.
--
--   [widget.nightlight-button]
--   type = "dots/menus:state"
--   command = "nightlight status"      # on or off
--   glyph = "sunset"
--   [widget.nightlight-button.colors]
--   on = "#e0af68"
--
--   [widget.pomodoro-active]
--   command = "pomodoro bar"           # idle, focus 12m...
--   hidden = ["idle"]                  # only while the timer runs
--
-- It asks again every half minute, and at once when a script says so:
--   noctalia msg plugin dots/menus:state all refresh

local RUN = 'export PATH="$HOME/.local/bin:$PATH"; '

local function refresh()
  local command = noctalia.getConfig("command") or ""
  if command == "" then
    return
  end
  noctalia.runAsync(RUN .. command, function(result)
    local state, label = noctalia.string.trim(result.stdout or ""):match("^(%S*)%s*(.*)$")
    local color = (noctalia.getConfig("colors") or {})[state] or "on_surface"
    barWidget.setGlyph((noctalia.getConfig("glyphs") or {})[state] or noctalia.getConfig("glyph"))
    barWidget.setGlyphColor(color)
    barWidget.setColor(color)
    barWidget.setText(label or "")
    barWidget.setTooltip(noctalia.getConfig("tooltip"))
    barWidget.setVisible(table.find(noctalia.getConfig("hidden") or {}, state) == nil)
  end)
end

update = refresh
onIpc = refresh
onConfigChanged = refresh

noctalia.setUpdateInterval(30000)
refresh()
