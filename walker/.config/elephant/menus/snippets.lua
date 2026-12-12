-- Super+Shift+/ in Walker: the pet snippets (~/.config/pet/snippet.toml), the
-- command beside each. Enter copies the command, Ctrl+Enter types it in the
-- window you came from (wtype), Ctrl+E edits the snippets in Helix.
-- <name=default> in a command is a parameter: pet asks for it, here you edit it.
-- The same list as the "Snippets" command of Vicinae (extensions/dotfiles).
Name = "snippets"
NamePretty = "Snippets (pet)"
Icon = "utilities-terminal"

local file = os.getenv("HOME") .. "/.config/pet/snippet.toml"

-- Read again only when the file changes.
RefreshOnChange = { file }

local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end -- for sh

function GetEntries()
  local entries = {}
  -- yq (go-yq, packages/pacman.txt) reads the TOML and hands it over as JSON.
  local handle = io.popen("yq -p toml -o json -I0 '.snippets' " .. q(file) .. " 2>/dev/null")
  if not handle then return entries end
  local snippets = jsonDecode(handle:read("*a"))
  handle:close()
  if type(snippets) ~= "table" then return entries end
  for _, s in ipairs(snippets) do
    local command = (s.command or ""):gsub("^%s+", ""):gsub("%s+$", "")
    table.insert(entries, {
      Text = s.description or command,
      Subtext = command,
      Value = command, -- on stdin, for the actions below
      Keywords = s.tag,
      Actions = {
        copy = "wl-copy",
        -- After a moment, so the window you came from has the focus again.
        paste = "sleep 0.2 && wtype -",
        edit = "uwsm-app -- alacritty -e helix " .. q(file),
      },
    })
  end
  return entries
end
