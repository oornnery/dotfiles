-- Super+Ctrl+W in Walker: the images, GIFs and videos in ~/Pictures/Wallpapers,
-- subfolders too, each with a small picture and a large one on the right.
-- Enter sets one with the `wallpaper` script, Ctrl+R a random one from its
-- folder, Ctrl+O opens the folder, Ctrl+Shift+C copies the path.
-- The same as the "Wallpapers" grid of Vicinae (extensions/dotfiles), as a list:
-- Walker reads no grid layout from a theme for a menu.
Name = "wallpapers"
NamePretty = "Wallpapers"
Icon = "preferences-desktop-wallpaper"
FixedOrder = true

local home = os.getenv("HOME")
local root = os.getenv("WALLPAPERS") or (home .. "/Pictures/Wallpapers")
local state = (os.getenv("XDG_STATE_HOME") or (home .. "/.local/state")) .. "/wallpaper"

local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end -- for sh

-- Read again when another wallpaper is set (the mark), or a folder changes:
-- each one, since a watch does not look into subfolders.
RefreshOnChange = { state }
local dirs = io.popen("find -L " .. q(root) .. " -type d 2>/dev/null")
if dirs then
  for dir in dirs:lines() do table.insert(RefreshOnChange, dir) end
  dirs:close()
end

local function current()
  local f = io.open(state)
  if not f then return "" end
  local file = f:read("*l") or ""
  f:close()
  return file
end

function GetEntries()
  local entries = {}
  -- Each file and its picture: `wallpaper thumb` makes a 640px frame once (of
  -- videos, and of the images too: Walker loads a row's picture whole, and some
  -- are 5K), then finds it in ~/.cache/wallpaper.
  local handle = io.popen("find -L " .. q(root) .. [[ -type f \( -iname '*.jpg' -o -iname '*.jpeg' ]]
    .. [[ -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.mp4' -o -iname '*.webm' ]]
    .. [[ -o -iname '*.mkv' -o -iname '*.mov' -o -iname '*.avi' \) 2>/dev/null | sort |]]
    .. [[ while IFS= read -r f; do printf '%s\t%s\n' "$f" "$(wallpaper thumb "$f" 2>/dev/null)"; done]])
  if not handle then return entries end
  local now = current()
  for line in handle:lines() do
    local file, thumb = line:match("^([^\t]*)\t(.*)$")
    if file then
      local dir = file:match("^(.*)/[^/]*$")
      local group = dir == root and "Wallpapers" or dir:sub(#root + 2)
      local ext = file:lower():match("%.(%w+)$")
      local kind = ({ gif = "gif", jpg = "image", jpeg = "image", png = "image", webp = "image" })[ext] or "video"
      local subtext = group .. " · " .. kind
      if file == now then subtext = subtext .. " · set now" end
      table.insert(entries, {
        Text = file:match("[^/]*$"),
        Subtext = subtext,
        Value = file, -- on stdin, for "copy"
        Keywords = { group, kind },
        Icon = thumb, -- empty when ffmpeg could not make it: no picture
        Preview = file,
        PreviewType = "file",
        Actions = {
          set = "wallpaper " .. q(file),
          random = "wallpaper random " .. q(dir),
          folder = "xdg-open " .. q(dir),
          copy = "wl-copy",
        },
      })
    end
  end
  handle:close()
  return entries
end
