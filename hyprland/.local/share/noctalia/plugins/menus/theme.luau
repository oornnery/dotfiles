--!nonstrict
-- The theme picker: `theme`'s choices (the lines of its menu.tsv) in groups.
-- Moving to a choice tries it after a short pause; Enter keeps what is on,
-- Esc (or a click outside) puts back what was on when the panel opened.

local MENU = "~/.local/state/theme/menu.tsv"
local THEMES = "~/.config/themes/"
local PAUSE_MS = 350 -- the wait after the last key before a choice is tried

-- live = false: tried only on Enter (a new background restarts the bar, and this panel with it)
local GROUPS = {
  { id = "theme-colors", label = "Colors", glyph = "palette", live = true },
  { id = "theme-font", label = "Font", glyph = "typography", live = true },
  { id = "theme-icons", label = "Icons", glyph = "icons", live = true },
  { id = "theme-shape", label = "Shape", glyph = "border-radius", live = true },
  { id = "theme-background", label = "Background", glyph = "layers-subtract", live = false },
  { id = "theme-labels", label = "Labels", glyph = "tag", live = true },
}
local CARD_DOTS = { "background", "accent", "red", "green", "yellow" }
local BIG_DOTS = { "background", "foreground", "accent", "red", "orange", "yellow", "green", "cyan", "blue", "magenta" }

local items = {} -- group id -> { { title, what, preview, command, current } }
local hints = {} -- group id -> what the group changes
local palettes = {} -- theme name -> its colors.toml
local open = false
local tab = 1
local selected = 1
local filter = ""
local original = {} -- group id -> the command in use when the panel opened
local applied = {} -- group id -> the command tried last
local kept = false
local pending = nil -- { group, command } waiting for the pause to end
local waited = 0
local running = false
local queue = {} -- { { group, command } }, at most one per group
local render
local look = require("./look.luau")

local function load()
  items, hints = {}, {}
  local raw = noctalia.readFile(MENU)
  if not raw then
    return
  end
  for _, line in string.split(raw, "\n") do
    local f = string.split(line, "\t")
    local command = f[6] or ""
    if command:sub(1, 5) == "menu:" then
      hints[command:sub(6)] = ((f[3] or ""):gsub("^[^:]*:%s*", ""))
    elseif (f[1] or ""):sub(1, 6) == "theme-" then
      items[f[1]] = items[f[1]] or {}
      table.insert(items[f[1]], {
        title = f[2] or "",
        what = f[3] or "",
        preview = f[5] or "",
        command = command,
        current = f[7] == "1",
      })
    end
  end
end

-- The palettes are read in the background, four at a time (a callback has a
-- small time budget), and kept between openings; until then the dots are grey.
local toRead, reading = {}, 0

local function readNext()
  while reading < 4 and #toRead > 0 do
    local name = table.remove(toRead, 1)
    local started = noctalia.readFileAsync(THEMES .. name .. "/colors.toml", function(raw)
      reading -= 1
      local p = {}
      for _, line in string.split(raw or "", "\n") do
        local key, hex = line:match('^([%w_]+)%s*=%s*"(#%x+)"')
        if key then
          p[key] = hex
        end
        p.mode = p.mode or line:match('^mode%s*=%s*"(%a+)"')
      end
      palettes[name] = p
      if reading == 0 and #toRead == 0 then
        render()
      end
      readNext()
    end)
    if not started then
      table.insert(toRead, 1, name)
      return
    end
    reading += 1
  end
end

local function readPalettes()
  for _, it in items["theme-colors"] or {} do
    if not palettes[it.title] and not table.find(toRead, it.title) then
      table.insert(toRead, it.title)
    end
  end
  readNext()
end

local function palette(name)
  return palettes[name] or {}
end

local function visible()
  local out = {}
  local needle = filter:lower()
  for _, it in items[GROUPS[tab].id] or {} do
    if needle == "" or it.title:lower():find(needle, 1, true) then
      table.insert(out, it)
    end
  end
  return out
end

-- Runs one choice at a time; a newer choice of the same group replaces a waiting one.
local function runNext()
  if running or #queue == 0 then
    return
  end
  local job = table.remove(queue, 1)
  running = true
  noctalia.runAsync('export PATH="$HOME/.local/bin:$PATH"; ' .. job.command, function(result)
    running = false
    if result.exitCode ~= 0 then
      noctalia.log("theme picker: " .. job.command .. ": " .. (result.stderr or ""))
    end
    render()
    runNext()
  end)
end

local function apply(group, command)
  if command == "" or applied[group] == command then
    return
  end
  applied[group] = command
  for i = #queue, 1, -1 do
    if queue[i].group == group then
      table.remove(queue, i)
    end
  end
  table.insert(queue, { group = group, command = command })
  runNext()
end

local function flush()
  if pending then
    apply(pending.group, pending.command)
    pending = nil
  end
end

-- In use: what this panel put on last. menu.tsv says it too, but `theme` writes
-- it again some seconds after a change.
local function inUse(it)
  return applied[GROUPS[tab].id] == it.command
end

local function selectCurrent()
  selected = 1
  for i, it in visible() do
    if inUse(it) then
      selected = i
    end
  end
end

-- Moves to the i-th choice and, in a live group, tries it once the keys pause.
local function try(i, now)
  local list = visible()
  if #list == 0 then
    return
  end
  selected = math.clamp(i, 1, #list)
  render()
  local group = GROUPS[tab]
  if group.live then
    pending = { group = group.id, command = list[selected].command }
    waited = now and PAUSE_MS or 0
    panel.setNeedsFrameTick(true)
  end
end

local function switch(i)
  flush()
  tab = (i - 1) % #GROUPS + 1
  filter = ""
  selectCurrent()
  render()
end

local function keep()
  flush()
  local it = visible()[selected]
  if it then
    apply(GROUPS[tab].id, it.command)
  end
  kept = true
  panel.close()
end

local function onSearch(text)
  filter = text or ""
  selected = 1
  render()
end

-- Drawing ---------------------------------------------------------------------

local function row(it, i)
  local children = {}
  if GROUPS[tab].id == "theme-colors" then
    local p = palette(it.title)
    local dots = {}
    for _, key in CARD_DOTS do
      table.insert(dots, look.dot(p[key], 12))
    end
    table.insert(children, ui.row({ gap = 4, align = "center" }, dots))
  end
  table.insert(children, ui.label({ text = it.title, color = "on_surface", maxLines = 1, flexGrow = 1 }))
  if inUse(it) then
    table.insert(children, ui.glyph({ name = "check", size = look.ICON, color = "primary" }))
  end
  return look.row(i, selected, function()
    try(i, true)
  end, children)
end

-- A theme: its name, its colors in circles and a terminal painted with them.
local function colorsPreview(it)
  local p = palette(it.title)
  local fg = p.foreground or "on_surface"
  local function word(text, key)
    return ui.label({ text = text, color = p[key] or fg, fontWeight = "medium" })
  end
  local dots = {}
  for _, key in BIG_DOTS do
    table.insert(dots, look.dot(p[key], 26))
  end
  return ui.column({ gap = 18, flexGrow = 1 }, {
    look.title(it.title, p.mode),
    ui.row({ gap = 8, align = "center" }, dots),
    ui.column({
      fill = p.background,
      radius = look.R,
      padding = 18,
      gap = 10,
      flexGrow = 1,
      border = "outline_variant",
      borderWidth = 1,
    }, {
      ui.row({ gap = 8 }, { word("~/dotfiles", "blue"), word("on", "dark_foreground"), word("dev", "magenta") }),
      ui.row({ gap = 8 }, { word("❯", "accent"), word("theme " .. it.title, "foreground") }),
      ui.row({ gap = 16 }, { word("error", "red"), word("warning", "yellow"), word("ok", "green"), word("info", "cyan") }),
      ui.label({ text = "# a comment, a muted line", color = p.muted or p.dark_foreground or fg }),
    }),
  })
end

-- The other groups: the choice's name, what it changes and its picture.
local function imagePreview(it)
  local group = GROUPS[tab]
  local children = {
    look.title(it.title, inUse(it) and "in use" or ""),
    look.note(hints[group.id] or ""),
  }
  if it.preview ~= "" and noctalia.fileExists(it.preview) then
    table.insert(children, ui.image({ path = it.preview, width = 480, height = 280, fit = "contain", radius = look.R }))
  end
  return ui.column({ gap = 12, flexGrow = 1 }, children)
end

function render()
  if not open then
    return
  end
  local list = visible()
  local rows = {}
  for i, it in list do
    table.insert(rows, row(it, i))
  end
  local group = GROUPS[tab]
  local it = list[selected]
  local detail = nil
  if it then
    detail = group.id == "theme-colors" and colorsPreview(it) or imagePreview(it)
  end
  panel.render(look.frame({
    tabs = GROUPS,
    tab = tab,
    onTab = switch,
    placeholder = "Search " .. group.label:lower() .. "…",
    onSearch = onSearch,
    rows = rows,
    selected = selected,
    detail = detail,
    -- a new background starts the bar again, and this panel with it: only Enter puts it on
    hint = group.live and "↑↓ try it · Tab group · Esc undo" or "↑↓ move · Tab group · Esc undo · Enter restarts the bar",
    action = { text = "Keep", glyph = "check", onClick = keep },
    -- back to the menus, at Theme: what was tried and not kept goes back, as with Esc
    back = function()
      noctalia.runAsync({ "noctalia", "msg", "panel-open", "dots/menus:lists", "theme" })
    end,
  }))
end

-- Entry callbacks ---------------------------------------------------------------

function onOpen(context)
  local again = open -- asked for while open: the group changes, what Esc goes back to does not
  open, kept, pending, filter = true, false, nil, ""
  load()
  if not again then
    original, applied = {}, {}
    for _, g in GROUPS do
      for _, it in items[g.id] or {} do
        if it.current then
          original[g.id], applied[g.id] = it.command, it.command
        end
      end
    end
  end
  -- the context names a group: colors, font, icons, shape, background, labels
  local want = tostring(context or ""):lower()
  tab = 1
  for i, g in GROUPS do
    if g.label:lower() == want or g.id == "theme-" .. want then
      tab = i
    end
  end
  selectCurrent()
  render()
  readPalettes()
end

function onClose()
  open = false
  if kept then
    flush()
  else
    pending = nil
    for group, command in original do
      apply(group, command)
    end
  end
  kept = false
end

function onFrameTick(deltaMs)
  if pending then
    waited += tonumber(deltaMs) or 0
    if waited < PAUSE_MS then
      return
    end
    flush()
  end
  panel.setNeedsFrameTick(false)
end

function onKey(chord, pressed)
  if pressed == false or pressed == "false" then
    return
  end
  if chord == "up" then
    try(selected - 1)
  elseif chord == "down" then
    try(selected + 1)
  elseif chord == "return" or chord == "kp_enter" then
    keep()
  elseif chord == "tab" then
    switch(tab + 1)
  else
    switch(tab - 1)
  end
end
