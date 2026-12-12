--!nonstrict
-- /theme in the launcher: the picker's groups; Enter opens the picker at one.

local GROUPS = {
  { id = "colors", title = "Colors", glyph = "palette", subtitle = "every theme, its colors in circles" },
  { id = "font", title = "Font", glyph = "typography", subtitle = "bar, notifications, terminal, lock screen" },
  { id = "icons", title = "Icons", glyph = "icons", subtitle = "the icons of apps and files" },
  { id = "shape", title = "Shape", glyph = "border-radius", subtitle = "the corners: round, soft or square" },
  { id = "background", title = "Background", glyph = "layers-subtract", subtitle = "the bar: transparent, clear or solid" },
  { id = "labels", title = "Labels", glyph = "tag", subtitle = "the bar's numbers, or icons alone" },
}

function onQuery(query)
  local needle = noctalia.string.trim(query):lower()
  local rows = {}
  for _, g in GROUPS do
    if needle == "" or g.title:lower():find(needle, 1, true) then
      table.insert(rows, g)
    end
  end
  launcher.setResults(query, rows)
end

function onActivate(id)
  noctalia.runAsync({ "noctalia", "msg", "panel-open", "dots/menus:theme", id })
end
