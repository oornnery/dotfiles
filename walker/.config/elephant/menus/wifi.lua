-- Wi-Fi with Walker (Super+R "wifi", or the system menu): the networks nearby,
-- the signal as the icon, the one in use marked. Enter on a network joins it
-- (a new one with a password asks for it in a floating terminal), on the one
-- in use leaves it. NetworkManager's nmcli; the list is its last scan.
Name = "wifi"
NamePretty = "Wi-Fi"
Icon = "network-wireless"
FixedOrder = true

local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end

local function read(command)
  local out = io.popen(command .. " 2>/dev/null")
  if not out then return "" end
  local text = out:read("*a")
  out:close()
  return text
end

local function icon(signal)
  if signal >= 75 then return "network-wireless-signal-excellent" end
  if signal >= 50 then return "network-wireless-signal-good" end
  if signal >= 25 then return "network-wireless-signal-ok" end
  return "network-wireless-signal-weak"
end

function GetEntries()
  if not read("nmcli -t -f WIFI general"):match("^enabled") then
    return { { Text = "Turn Wi-Fi on", Icon = "network-wireless-offline", Actions = { run = "nmcli radio wifi on" } } }
  end
  local saved = {}
  for name in read("nmcli -t -f NAME connection show"):gmatch("[^\n]+") do saved[name:gsub("\\:", ":")] = true end
  local entries = {}
  local seen = {}
  -- -t: fields split by ":", and a ":" in a name is "\:"; the name goes last.
  for line in read("nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID device wifi list --rescan no"):gmatch("[^\n]+") do
    local used, signal, security, ssid = line:match("^([^:]*):(%d+):([^:]*):(.+)$")
    if ssid then ssid = ssid:gsub("\\:", ":") end
    if ssid and not seen[ssid] then
      seen[ssid] = true
      local entry = {
        Text = ssid,
        Subtext = signal .. "% · " .. (security ~= "" and security or "open"),
        Icon = icon(tonumber(signal)),
        Keywords = { "wifi" },
      }
      if used == "*" then
        entry.Subtext = "connected · " .. entry.Subtext
        entry.State = { "current" }
        entry.Actions = { run = "nmcli connection down id " .. q(ssid) }
      elseif saved[ssid] or security == "" then
        entry.Actions = { run = "nmcli device wifi connect " .. q(ssid) }
      else
        entry.Actions = { run = "uwsm-app -- alacritty --class TUI.float --hold -e nmcli --ask device wifi connect " .. q(ssid) }
      end
      table.insert(entries, entry)
    end
  end
  table.insert(entries, { Text = "Scan again", Subtext = "then open this again", Icon = "view-refresh", Actions = { run = "nmcli device wifi rescan" } })
  table.insert(entries, { Text = "Turn Wi-Fi off", Icon = "network-wireless-offline", Actions = { run = "nmcli radio wifi off" } })
  table.insert(entries, { Text = "More: nmtui", Subtext = "hidden networks, VPN, the settings of each", Icon = "preferences-system-network", Actions = { run = "bar tui nmtui" } })
  return entries
end
