--!nonstrict
-- The repo's menus in one panel, a tab each: the apps first (Super+R), then the
-- theme, keys, docs, snippets, wallpapers, dots, reload. `launcher lines <list>`
-- makes the lines and `launcher pick <list> <line>` runs the one chosen; here
-- each shows what it is on the right: an app's icon and command, a key on a
-- drawn keyboard, a doc's section, a snippet's fields, a wallpaper's colors.

local look = require("./look.luau")

local RUN = 'export PATH="$HOME/.local/bin:$PATH"; '
local DOCS = (noctalia.getenv("DOTFILES") or "~/dotfiles") .. "/docs/"
local WALLPAPERS = (noctalia.getenv("WALLPAPERS") or "~/Pictures/Wallpapers") .. "/"
local SECTION_LINES = 60 -- of a doc's section shown; Enter reads all of it
local MENU = "~/.local/state/theme/menu.tsv" -- `theme`'s choices; a 1 in the last field: in use
local THEME = { "colors", "font", "icons", "shape", "background", "labels" } -- the picker's groups
local MAX_APPS = 60 -- rows drawn, each with its icon; typing narrows to the rest

local LISTS = {
  { id = "apps", label = "Apps", glyph = "apps", action = "Open", icon = "rocket" },
  { id = "theme", label = "Theme", glyph = "palette", action = "Pick", icon = "arrow-right" },
  { id = "keys", label = "Keys", glyph = "keyboard", action = "Copy", icon = "copy" },
  { id = "docs", label = "Docs", glyph = "book", action = "Read", icon = "book-2" },
  { id = "snippets", label = "Snippets", glyph = "code", action = "Copy", icon = "copy" },
  { id = "wallpapers", label = "Wallpapers", glyph = "photo", action = "Set", icon = "photo-check" },
  { id = "dots", label = "Dots", glyph = "terminal-2", action = "Run", icon = "player-play" },
  { id = "reload", label = "Reload", glyph = "refresh", action = "Reload", icon = "refresh" },
}

-- The keyboard drawn for a key, and the names Hyprland gives the keys on it.
local KEYBOARD = {
  { "Esc", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" },
  { "Tab", "Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "[", "]" },
  { "Caps", "A", "S", "D", "F", "G", "H", "J", "K", "L", ";", "'", "⏎" },
  { "Shift", "Z", "X", "C", "V", "B", "N", "M", ",", ".", "/" },
  { "Ctrl", "Super", "Alt", "Space", "←", "↓", "↑", "→" },
}
local CAPS = {
  Return = "⏎", Escape = "Esc", space = "Space", slash = "/", comma = ",", period = ".",
  minus = "-", equal = "=", semicolon = ";", apostrophe = "'", bracketleft = "[", bracketright = "]",
  Left = "←", Right = "→", Up = "↑", Down = "↓", ["mouse:272"] = "left drag", ["mouse:273"] = "right drag",
  XF86AudioRaiseVolume = "Vol +", XF86AudioLowerVolume = "Vol −", XF86AudioMute = "Mute",
  XF86AudioMicMute = "Mic", XF86AudioPlay = "Play", XF86AudioNext = "Next", XF86AudioPrev = "Prev",
  XF86MonBrightnessUp = "Light +", XF86MonBrightnessDown = "Light −",
}
local WALLPAPER_COLORS = { "source_color", "primary", "secondary", "tertiary", "surface", "on_surface" }

local items = {} -- list id -> { { title, what } }; nil until its lines came
local open = false
local tab = 1
local selected = 1
local filter = ""
local asked = {} -- what was asked for in the background, so it is asked once
local pages = {} -- docs: file -> its text
local pictures = {} -- wallpapers: file -> the picture to show (a frame of a video)
local colors = {} -- wallpapers: picture -> its colors
local icons = {} -- apps: icon name -> its file, false when there is none
local render

-- The theme's groups, each with the choice in use (from `theme`'s menu.tsv).
local function loadTheme()
  noctalia.readFileAsync(MENU, function(raw)
    local now = {}
    for _, line in string.split(raw or "", "\n") do
      local f = string.split(line, "\t")
      if f[7] == "1" then
        now[f[1]] = f
      end
    end
    local out = {}
    for _, group in THEME do
      local f = now["theme-" .. group] or {}
      table.insert(out, { title = group:sub(1, 1):upper() .. group:sub(2), what = f[2] or "", group = group, preview = f[5] or "" })
    end
    items.theme = out
    render()
  end)
end

local function load(id)
  if id == "theme" then
    return loadTheme()
  end
  noctalia.runAsync(RUN .. "launcher lines " .. id, function(result)
    local out = {}
    for _, line in string.split(result.stdout or "", "\n") do
      local title, what = line:match("^([^\t]*)\t(.*)$")
      if title then
        table.insert(out, { title = title, what = what })
      end
    end
    items[id] = out
    render()
  end)
end

-- Where the search matches an app: its name's start, a word's start, the name, the rest.
local function rank(it, needle)
  local name = it.title:lower()
  if name:sub(1, #needle) == needle then
    return 1
  end
  return name:find(" " .. needle, 1, true) and 2 or name:find(needle, 1, true) and 3 or 4
end

local function visible()
  local out = {}
  local needle = filter:lower()
  local apps = LISTS[tab].id == "apps"
  for i, it in items[LISTS[tab].id] or {} do
    if needle == "" or (it.title .. " " .. it.what):lower():find(needle, 1, true) then
      it.order = apps and needle ~= "" and rank(it, needle) * 1000 + i or i
      table.insert(out, it)
    end
  end
  if apps then
    table.sort(out, function(a, b)
      return a.order < b.order
    end)
    for i = #out, MAX_APPS + 1, -1 do
      out[i] = nil
    end
  end
  return out
end

local function move(i)
  local n = #visible()
  if n > 0 then
    selected = math.clamp(i, 1, n)
    render()
  end
end

local function switch(i)
  tab = (i - 1) % #LISTS + 1
  filter, selected = "", 1
  if not items[LISTS[tab].id] then
    load(LISTS[tab].id)
  end
  render()
end

local function act()
  local it = visible()[selected]
  if not it then
    return
  end
  if it.group then -- a group of the theme: its picker, which takes this panel's place
    noctalia.runAsync({ "noctalia", "msg", "panel-open", "dots/menus:theme", it.group })
    return
  end
  noctalia.runAsync({ "sh", "-c", RUN .. 'exec launcher pick "$0" "$1"', LISTS[tab].id, it.title .. "\t" .. it.what })
  panel.close()
end

local function onSearch(text)
  filter, selected = text or "", 1
  render()
end

-- Apps --------------------------------------------------------------------------

-- An app's line: its name, then what it is, its id, icon, categories and command.
local function app(it)
  if not it.id then
    local f = string.split(it.what, "\t")
    it.comment, it.id, it.icon, it.cats, it.exec = f[1] or "", f[2] or "", f[3] or "", f[4] or "", f[5] or ""
  end
  return it
end

local function iconOf(name)
  if icons[name] == nil then
    icons[name] = name ~= "" and noctalia.appIconPath(name, 96) or false
  end
  return icons[name]
end

local function appIcon(it, size)
  local path = iconOf(app(it).icon)
  if path then
    return ui.image({ path = path, width = size, height = size, fit = "contain" })
  end
  return ui.glyph({ name = "app-window", size = size * 0.8, color = "on_surface_variant" })
end

-- The app: its icon, what it is, where it sits in the menus, the command it runs.
local function appDetail(it)
  local pills = {}
  for _, cat in string.split(app(it).cats, ";") do
    if cat ~= "" and cat:sub(1, 2) ~= "X-" and #pills < 4 then
      table.insert(pills, look.pill(cat))
    end
  end
  return ui.column({ gap = 14, flexGrow = 1 }, {
    ui.row({ gap = 16, align = "center" }, {
      appIcon(it, 64),
      ui.column({ gap = 4, flexGrow = 1 }, { look.title(it.title), look.note(it.comment) }),
    }),
    ui.row({ gap = 8 }, pills),
    look.code(it.exec),
    look.note(it.id),
    ui.spacer({ flexGrow = 1 }),
  })
end

-- Theme -------------------------------------------------------------------------

-- A group of the theme: the choice in use and its picture; Enter opens its picker.
local function themeDetail(it)
  local children = { look.title(it.title, "in use"), ui.row({}, { look.pill(it.what) }) }
  if it.preview ~= "" and noctalia.fileExists(it.preview) then
    table.insert(children, ui.image({ path = it.preview, width = 480, height = 270, fit = "contain", radius = look.R }))
  end
  table.insert(children, ui.spacer({ flexGrow = 1 }))
  return ui.column({ gap = 12, flexGrow = 1 }, children)
end

-- Keys --------------------------------------------------------------------------

local function capOf(key)
  return CAPS[key] or (#key == 1 and key:upper()) or key
end

-- The keys as caps, a keyboard with them lit, and the keys that do something alike.
local function keysDetail(it)
  local lit, caps = {}, {}
  for i, key in string.split(it.title, " + ") do
    local cap = capOf(key)
    lit[cap] = true
    if i > 1 then
      table.insert(caps, ui.label({ text = "+", color = "on_surface_variant" }))
    end
    table.insert(caps, look.cap(cap, 38, true))
  end
  local board = {}
  for _, line in KEYBOARD do
    local keys = {}
    for _, cap in line do
      table.insert(keys, look.cap(cap, 22, lit[cap]))
    end
    table.insert(board, ui.row({ gap = 3 }, keys))
  end
  -- alike: the same first word (Workspace 1..5, Move window left...)
  local word = it.what:match("^%S+")
  local alike = {}
  for _, other in items.keys or {} do
    if other ~= it and #alike < 4 and other.what:match("^%S+") == word then
      table.insert(alike, ui.row({ gap = 10 }, {
        ui.label({ text = other.what, color = "on_surface_variant", maxLines = 1, flexGrow = 1 }),
        ui.label({ text = other.title, color = "primary", fontSize = 11 }),
      }))
    end
  end
  return ui.column({ gap = 14, flexGrow = 1 }, {
    look.title(it.what),
    ui.row({ gap = 8, align = "center" }, caps),
    ui.column({ gap = 3, padding = 12, radius = look.R, fill = "surface_container/0.5" }, board),
    ui.column({ gap = 4 }, alike),
  })
end

-- Docs --------------------------------------------------------------------------

-- The lines of a page from that heading to the next one of its level.
local function section(page, heading)
  local out, depth, fenced = {}, nil, false
  for _, line in string.split(page, "\n") do
    if line:sub(1, 3) == "```" then
      fenced = not fenced
    end
    local hashes, name = line:match("^(#+)%s+(.-)%s*$")
    if hashes and not fenced then
      if depth and #hashes <= depth then
        break
      end
      if not depth and name == heading then
        depth = #hashes
      end
    end
    if depth then
      table.insert(out, line)
      if #out == SECTION_LINES then
        table.insert(out, "\n…")
        break
      end
    end
  end
  return table.concat(out, "\n")
end

local function docsDetail(it)
  local file = it.what:match("(%S+)$")
  local page = it.what:match("^(.-) · ")
  if not pages[file] and not asked[file] then
    asked[file] = true
    noctalia.readFileAsync(DOCS .. file, function(text)
      pages[file] = text or ""
      render()
    end)
  end
  local pills = { look.pill(file, "tertiary") }
  if page then
    table.insert(pills, 1, look.pill(page))
  end
  return ui.column({ gap = 12, flexGrow = 1 }, {
    look.title(it.title),
    ui.row({ gap = 8 }, pills),
    ui.scroll({ flexGrow = 1, padding = 14, radius = look.R, fill = "surface_container/0.5" }, {
      ui.markdown({ text = pages[file] and section(pages[file], it.title) or "…" }),
    }),
  })
end

-- Snippets ------------------------------------------------------------------------

-- The command, and the fields pet asks for (<name> or <name=default>).
local function snippetDetail(it)
  local children = { look.title(it.title), look.code(it.what) }
  local fields = {}
  for name, default in it.what:gmatch("<([%w_-]+)=?([^>]*)>") do
    table.insert(fields, look.pill(default ~= "" and name .. " = " .. default or name, "tertiary"))
  end
  if #fields > 0 then
    table.insert(children, look.note("To fill in:"))
    table.insert(children, ui.row({ gap = 8 }, fields))
  end
  table.insert(children, ui.spacer({ flexGrow = 1 }))
  return ui.column({ gap = 12, flexGrow = 1 }, children)
end

-- Wallpapers ----------------------------------------------------------------------

-- The picture (a frame of a video, `wallpaper thumb`) and the colors Noctalia finds in it.
local function wallpaperDetail(it)
  local file = noctalia.expandPath(WALLPAPERS .. (it.what == "." and "" or it.what .. "/") .. it.title)
  local video = it.title:lower():match("%.(%w+)$")
  video = video == "mp4" or video == "webm" or video == "mkv" or video == "mov"
  local picture = pictures[file]
  if not picture and not asked[file] then
    asked[file] = true
    if video then
      noctalia.runAsync({ "sh", "-c", RUN .. 'exec wallpaper thumb "$0"', file }, function(result)
        pictures[file] = noctalia.string.trim(result.stdout or "")
        render()
      end)
    else
      pictures[file] = file
      picture = file
    end
  end
  if picture and picture ~= "" and not colors[picture] and not asked[picture .. " colors"] then
    asked[picture .. " colors"] = true
    noctalia.runAsync({ "noctalia", "theme", picture, "--dark" }, function(result)
      local found = {}
      for _, key in WALLPAPER_COLORS do
        table.insert(found, (result.stdout or ""):match('"' .. key .. '":%s*"(#%x+)"'))
      end
      colors[picture] = found
      render()
    end)
  end
  local dots = {}
  for _, color in colors[picture or ""] or {} do
    table.insert(dots, look.dot(color, 26))
  end
  local children = { look.title(it.title:gsub("%.%w+$", ""), video and "video" or "image") }
  if picture and picture ~= "" then
    table.insert(children, ui.image({ path = picture, width = 480, height = 270, fit = "cover", radius = look.R }))
  end
  table.insert(children, ui.row({ gap = 8, align = "center" }, dots))
  table.insert(children, ui.spacer({ flexGrow = 1 }))
  return ui.column({ gap = 14, flexGrow = 1 }, children)
end

-- Dots and reload ---------------------------------------------------------------------

local function commandDetail(it)
  return ui.column({ gap = 12, flexGrow = 1 }, {
    look.title(it.title),
    look.note(it.what),
    look.code((LISTS[tab].id == "reload" and "dots reload " or "dots ") .. it.title),
    ui.spacer({ flexGrow = 1 }),
  })
end

-- Drawing -----------------------------------------------------------------------------

local DETAILS = {
  apps = appDetail,
  theme = themeDetail,
  keys = keysDetail,
  docs = docsDetail,
  snippets = snippetDetail,
  wallpapers = wallpaperDetail,
  dots = commandDetail,
  reload = commandDetail,
}

-- A line: what it is, and beside it the keys, the page or what the command does.
local function row(id, it, i)
  local main, side = it.title, it.what
  if id == "apps" then
    return look.row(i, selected, function()
      move(i)
    end, { appIcon(it, 18), ui.label({ text = it.title, color = "on_surface", maxLines = 1, flexGrow = 1 }) })
  elseif id == "keys" then
    main, side = it.what, it.title
  elseif id == "docs" then
    side = it.what:match("^(.-) · ") or ""
  elseif id == "snippets" or id == "wallpapers" then
    side = ""
  end
  return look.row(i, selected, function()
    move(i)
  end, {
    ui.label({ text = main, color = "on_surface", maxLines = 1, flexGrow = 1 }),
    ui.label({ text = side, color = "on_surface_variant", fontSize = 11, maxLines = 1, maxWidth = 130 }),
  })
end

function render()
  if not open then
    return
  end
  local list = LISTS[tab]
  local shown = visible()
  local rows = {}
  for i, it in shown do
    table.insert(rows, row(list.id, it, i))
  end
  local it = shown[selected]
  panel.render(look.frame({
    tabs = LISTS,
    tab = tab,
    onTab = switch,
    placeholder = "Search " .. list.label:lower() .. "…",
    onSearch = onSearch,
    rows = rows,
    selected = selected,
    empty = items[list.id] and "Nothing matches" or "…",
    detail = it and DETAILS[list.id](it),
    hint = "↑↓ move · Tab next · Esc close",
    action = { text = list.action, glyph = list.icon, onClick = act },
  }))
end

-- Entry callbacks -----------------------------------------------------------------------

-- The context names the tab: apps, theme, keys, docs, snippets, wallpapers, dots, reload.
function onOpen(context)
  open, filter, selected = true, "", 1
  for i, list in LISTS do
    if list.id == tostring(context or "") then
      tab = i
    end
  end
  load(LISTS[tab].id) -- again at each opening: the keys and the files change
  render()
end

function onClose()
  open = false
end

function onKey(chord, pressed)
  if pressed == false or pressed == "false" then
    return
  end
  if chord == "up" then
    move(selected - 1)
  elseif chord == "down" then
    move(selected + 1)
  elseif chord == "return" or chord == "kp_enter" then
    act()
  elseif chord == "tab" then
    switch(tab + 1)
  else
    switch(tab - 1)
  end
end
