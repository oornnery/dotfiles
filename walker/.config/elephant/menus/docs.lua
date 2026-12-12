-- Super+F1 in Walker: one item per section of each page of docs/. The search
-- looks at every word of a section, so "zoxide" finds where it is explained;
-- the pane on the right shows that section. Enter reads the page (glow, in a
-- floating terminal), Ctrl+E edits it in Helix, Ctrl+Shift+C copies the section.
-- The same list as the "Dotfiles Docs" command of Vicinae (extensions/dotfiles).
Name = "docs"
NamePretty = "Dotfiles Docs"
Icon = "help-contents"
FixedOrder = true

-- The repo is ~/dotfiles unless $DOTFILES says otherwise (in elephant's environment).
local docs = (os.getenv("DOTFILES") or (os.getenv("HOME") .. "/dotfiles")) .. "/docs"

-- Read again only when a page changes.
RefreshOnChange = { docs }

local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end -- for sh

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
          Preview = s.body,
          PreviewType = "text",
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
