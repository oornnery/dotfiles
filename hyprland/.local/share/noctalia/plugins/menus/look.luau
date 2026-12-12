--!nonstrict
-- The look the repo's panels share: the groups on top, the list on the left,
-- the one under the cursor on the right, and below it the keys and its action.

local look = {}

-- One scale for all of it, so what sits side by side lines up. The corners
-- follow the shell's (theme interface shape: 0 square, 1 soft, 1.5 round);
-- the panel's script starts again when that changes.
local shape = tonumber(noctalia.getSetting("shell.corner_radius_scale")) or 1
look.H = 32 -- a control: the groups, the search field, a line of the list, a button
look.R = math.floor(10 * shape) -- its corners, and those of a box of the details
look.r = math.floor(8 * shape) -- of what sits inside one: the lit group, a line, a pill
look.ICON = 14 -- a glyph in a control
look.PAD = 10 -- a control's padding at the sides

function look.dot(color, size)
  return ui.box({
    width = size,
    height = size,
    radius = size / 2,
    fill = color or "surface_container",
    border = "outline_variant",
    borderWidth = 1,
  })
end

-- A line of the list; the frame scrolls to the one whose key is item-<selected>.
function look.row(i, selected, onClick, children)
  return ui.row({
    key = "item-" .. i,
    gap = look.PAD,
    align = "center",
    paddingH = look.PAD,
    height = look.H,
    radius = look.r,
    fill = i == selected and "primary/0.16" or nil,
    onClick = onClick,
  }, children)
end

function look.title(text, side)
  return ui.row({ gap = look.PAD, align = "center" }, {
    ui.label({ text = text, fontSize = 22, fontWeight = "bold", color = "on_surface", maxLines = 2, flexGrow = 1 }),
    ui.label({ text = side or "", color = "on_surface_variant" }),
  })
end

function look.note(text)
  return ui.label({ text = text, color = "on_surface_variant", maxLines = 3 })
end

-- A small rounded label: a page, a kind, a field to fill.
function look.pill(text, color)
  return ui.row({ paddingH = 8, paddingV = 3, radius = look.r, fill = (color or "primary") .. "/0.16" }, {
    ui.label({ text = text, color = color or "primary", fontSize = 11, fontWeight = "medium", maxLines = 1 }),
  })
end

-- A command, in a box of its own.
function look.code(text)
  return ui.column({ fill = "surface_container", radius = look.R, padding = 12 }, {
    ui.label({ text = text, color = "primary", fontWeight = "medium", maxLines = 6 }),
  })
end

-- A key of the keyboard as a cap; lit when it is part of the keys shown.
function look.cap(text, size, lit)
  return ui.row({
    minWidth = size,
    height = size,
    paddingH = size / 3,
    radius = size / 4 * shape,
    align = "center",
    justify = "center",
    fill = lit and "primary" or "surface_container",
    border = lit and "primary" or "outline_variant", -- a key has an edge: unlit, it is the color of the board
    borderWidth = 1,
  }, {
    ui.label({
      text = text,
      fontSize = size * 0.42,
      fontWeight = "bold",
      color = lit and "on_primary" or "on_surface_variant",
      maxLines = 1,
    }),
  })
end

-- A button drawn as the groups are (Noctalia's own has other corners and
-- sizes): an icon, a word beside it or none, `primary` for the one that acts.
function look.button(o)
  local color = o.primary and "on_primary" or "on_surface_variant"
  local children = { ui.glyph({ name = o.glyph, size = look.ICON, color = color }) }
  if o.text then
    table.insert(children, ui.label({ text = o.text, color = color, fontWeight = "medium", maxLines = 1 }))
  end
  return ui.row({
    gap = 6,
    align = "center",
    justify = "center",
    paddingH = o.text and look.PAD + 2 or 0,
    minWidth = look.H,
    height = look.H,
    radius = look.R,
    fill = o.primary and "primary" or "surface_container",
    onClick = o.onClick,
  }, children)
end

-- The groups on top, one lit. Rows of its own, not ui.segmented: that one is 38 px
-- high and a lower `height` shrinks its strip but not the lit segment.
function look.tabs(tabs, tab, onTab)
  local inset = 3
  local children = {}
  for i, t in tabs do
    local lit = i == tab
    table.insert(children, ui.row({
      gap = 6,
      align = "center",
      paddingH = look.PAD,
      height = look.H - 2 * inset,
      radius = look.r,
      fill = lit and "primary" or nil,
      onClick = function()
        onTab(i)
      end,
    }, {
      ui.glyph({ name = t.glyph, size = look.ICON, color = lit and "on_primary" or "on_surface_variant" }),
      ui.label({ text = t.label, color = lit and "on_primary" or "on_surface", maxLines = 1 }),
    }))
  end
  return ui.row({ gap = 2, padding = inset, radius = look.R, fill = "surface_container" }, children)
end

-- frame { tabs = { { label, glyph } }, tab, onTab, placeholder, onSearch, rows,
--         selected, empty, detail, hint, action = { text, glyph, onClick },
--         back = function: a button before the groups, to where the panel came from }
function look.frame(o)
  local rows = o.rows
  if #rows == 0 then
    rows = { look.note(o.empty or "Nothing matches") }
  end
  local foot = { ui.label({ text = o.hint, color = "on_surface_variant", fontSize = 11, flexGrow = 1 }) }
  if o.action then
    table.insert(foot, look.button({ text = o.action.text, glyph = o.action.glyph, primary = true, onClick = o.action.onClick }))
  end
  local head = { look.tabs(o.tabs, o.tab, o.onTab) }
  if o.back then
    table.insert(head, 1, look.button({ glyph = "arrow-left", onClick = o.back }))
  end
  return ui.column({ flexGrow = 1, gap = 12 }, {
    ui.row({ gap = 8, align = "center" }, head),
    ui.row({ gap = 16, flexGrow = 1 }, {
      ui.column({ width = 300, gap = 8 }, {
        -- the field in a frame of the panel's own, as high and as round as the groups
        ui.row({ align = "center", paddingH = look.PAD, height = look.H, radius = look.R, fill = "surface_container" }, {
          ui.glyph({ name = "search", size = look.ICON, color = "on_surface_variant" }),
          -- a new key per group empties the field when the group changes
          ui.input({
            key = "search-" .. o.tab,
            placeholder = o.placeholder,
            controlSize = "sm",
            frameVisible = false,
            flexGrow = 1,
            focus = true,
            onChange = o.onSearch,
          }),
        }),
        ui.scroll({ flexGrow = 1, gap = 2, revealKey = "item-" .. o.selected }, rows),
      }),
      ui.column({ flexGrow = 1, gap = 12 }, {
        o.detail or ui.spacer({ flexGrow = 1 }),
        ui.row({ gap = 12, align = "center" }, foot),
      }),
    }),
  })
end

return look
