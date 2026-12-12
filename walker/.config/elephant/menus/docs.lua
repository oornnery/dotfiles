-- Super+F1 in Walker: one item per section of each page of docs/. The search
-- looks at every word of a section, so "zoxide" finds where it is explained;
-- the pane on the right shows that section, its markdown drawn as Pango markup
-- in the theme's colors. Enter reads the page (glow, in a floating terminal),
-- Ctrl+E edits it in Helix, Ctrl+Shift+C copies the section.
-- The same list as the "Dotfiles Docs" command of Vicinae (extensions/dotfiles).
Name = "docs"
NamePretty = "Dotfiles Docs"
Icon = "help-contents"
FixedOrder = true

-- The repo is ~/dotfiles unless $DOTFILES says otherwise (in elephant's environment).
local docs = (os.getenv("DOTFILES") or (os.getenv("HOME") .. "/dotfiles")) .. "/docs"

-- The colors of `theme` (Walker's own file of them), for the headings and code.
local colors = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/theme/walker.css"

-- Read again when a page or the theme changes.
RefreshOnChange = { docs, colors }

local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end -- for sh

-- Each page's icon, by its file name; text-markdown for the others.
local icons = {
  desktop = "preferences-desktop", shell = "utilities-terminal", terminal = "org.gnome.Terminal",
  editors = "nvim", themes = "preferences-desktop-theme", scripts = "text-x-script",
  ai = "applications-science", wsl = "computer", walker = "distributor-logo-archlinux",
}

local function color(name, default)
  local f = io.open(colors)
  if not f then return default end
  local css = f:read("*a")
  f:close()
  return css:match("@define%-color " .. name .. " (#%x+);") or default
end

local function escape(s) return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

-- **bold**, `code` and [links](url) of one line, already escaped.
local function inline(s, code)
  s = s:gsub("`([^`]+)`", '<span font_family="monospace" background="' .. code .. '">%1</span>')
  s = s:gsub("%*%*(.-)%*%*", "<b>%1</b>")
  return (s:gsub("%[([^%]]+)%]%([^%)]+%)", "<u>%1</u>"))
end

local function cells(line)
  local list = {}
  for cell in line:gsub("^%s*|", ""):gsub("|%s*$", ""):gmatch("[^|]+") do
    table.insert(list, (cell:gsub("^%s+", ""):gsub("%s+$", "")))
  end
  return list
end

-- A section's markdown as Pango markup: headings in the accent, code on the
-- surface, a table as one line per row (its first cell in bold, the header
-- dim), lists with dots, and the lines of a paragraph joined (the label wraps).
local function pango(body)
  local accent, surface, muted = color("accent", "#7aa2f7"), color("surface", "#24283b"), color("muted", "#565f89")
  local out, fenced, para, header = {}, false, false, nil
  for line in (body .. "\n"):gmatch("([^\n]*)\n") do
    local was = para
    para = false
    if line:match("^```") then
      fenced = not fenced
    elseif fenced then
      table.insert(out, '<span font_family="monospace" background="' .. surface .. '">' .. escape(line) .. "</span>")
    elseif line:match("^#+ ") then
      local level, text = line:match("^(#+) (.*)")
      local size = #level <= 2 and ' size="large"' or ""
      table.insert(out, '<span weight="bold" foreground="' .. accent .. '"' .. size .. ">" .. inline(escape(text), surface) .. "</span>")
    elseif line:match("^%s*|") then
      local row = cells(line)
      if (row[1] or ""):match("^:?%-+:?$") then -- the |---| line: the row above was the header
        if header then out[#out] = '<span foreground="' .. muted .. '">' .. escape(table.concat(header, "  ·  ")) .. "</span>" end
      else
        header = { unpack(row) }
        for i, cell in ipairs(row) do row[i] = inline(escape(cell), surface) end
        local first = table.remove(row, 1) or ""
        table.insert(out, "<b>" .. first .. "</b>" .. (#row > 0 and "   " .. table.concat(row, "  ·  ") or ""))
      end
    elseif line:match("^%s*$") then
      table.insert(out, "")
    else
      local text = inline(escape(line:gsub("^(%s*)[-*] ", "• "):gsub("^%s+", "")), surface)
      if was and not text:match("^• ") then out[#out] = out[#out] .. " " .. text else table.insert(out, text) end
      para = true
    end
  end
  return table.concat(out, "\n")
end

-- The words of a section, for the search.
local function words(text)
  local seen, list = {}, {}
  for word in text:lower():gmatch("[%w_-]+") do
    if #word >= 3 and not seen[word] then
      seen[word] = true
      table.insert(list, word)
    end
  end
  return list
end

-- The sections of a page: cut before every "## "; the first piece is the top
-- of the page, under the page's own title.
local function sections(text)
  local list, title, lines = {}, nil, {}
  local page = text:match("^# ([^\n]+)") or text:match("\n# ([^\n]+)")
  local function close()
    local body = table.concat(lines, "\n"):gsub("^%s+", ""):gsub("%s+$", "")
    if body ~= "" then table.insert(list, { title = title or page, body = body }) end
  end
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do
    local heading = line:match("^## (.+)")
    if heading then
      close()
      title, lines = heading, {}
    end
    table.insert(lines, line)
  end
  close()
  return page, list
end

function GetEntries()
  local entries = {}
  local handle = io.popen("ls " .. q(docs) .. "/*.md 2>/dev/null")
  if not handle then return entries end
  for file in handle:lines() do
    local f = io.open(file)
    if f then
      local page, list = sections(f:read("*a"))
      f:close()
      for _, s in ipairs(list) do
        table.insert(entries, {
          Text = s.title,
          Subtext = page or file,
          Value = s.body, -- on stdin: what "copy" copies
          Keywords = words(s.body),
          Icon = icons[file:match("%d*%-?([%w-]+)%.md$")] or "text-markdown",
          Preview = pango(s.body),
          PreviewType = "pango",
          Actions = {
            read = "uwsm-app -- alacritty --class TUI.float -e glow -p " .. q(file),
            edit = "uwsm-app -- alacritty -e helix " .. q(file),
            copy = "wl-copy",
          },
        })
      end
    end
  end
  handle:close()
  return entries
end
