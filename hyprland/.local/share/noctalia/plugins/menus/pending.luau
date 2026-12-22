--!nonstrict
-- What Claude Code waits for you to approve, from every session
-- (`claude-pending list`): allow or deny here, or in the session.

local look = require("./look.luau")

local RUN = 'export PATH="$HOME/.local/bin:$PATH"; '
local open = false

local STATES = {
  waiting = { "hand-stop", "error" },
  working = { "loader", "primary" },
  idle = { "circle-check", "on_surface_variant" },
}

local function go(session)
  noctalia.runAsync({ "sh", "-c", RUN .. 'exec claude-pending focus "$0"', session })
  panel.close()
end

local load
local sent = {} -- id -> answered here, so its card leaves at the click

-- the card leaves once the hook took the answer
local function answer(verb, id)
  sent[id] = true
  load()
  noctalia.runAsync({ "sh", "-c", RUN .. 'claude-pending "$0" "$1"; ', verb, id }, function()
    sent[id] = nil
    load()
  end)
end

function load()
  if not open then
    return
  end
  noctalia.runAsync(RUN .. "claude-pending list; echo ---; claude-pending sessions", function(result)
    local cards, sessions = {}, {}
    for _, line in string.split(result.stdout or "", "\n") do
      local f = string.split(line, "\t")
      if f[8] and sent[f[8]] then
        continue
      elseif f[8] then
        table.insert(cards, f[5] == "true" and 1 or #cards + 1, ui.column({
          gap = 8,
          padding = 12,
          radius = look.R,
          fill = "surface_container",
        }, {
          -- only the header goes to the session: a clickable card would take the buttons' clicks
          ui.row({ gap = 8, align = "center", onClick = function()
            go(f[7])
          end }, {
            ui.glyph({ name = f[4], size = 18, color = "primary" }),
            ui.label({ text = f[1], color = "on_surface", fontWeight = "bold", maxLines = 1, flexGrow = 1 }),
            look.pill(f[2]),
            ui.glyph({ name = "clock", size = look.ICON, color = "on_surface_variant" }),
            ui.label({ text = f[6] .. "m", color = "on_surface_variant", fontSize = 11 }),
          }),
          -- all of what you can approve; the start of what you cannot
          f[5] == "true" and ui.label({ text = f[3], color = "on_surface_variant" }) or look.note(f[3]),
          f[5] == "true" and ui.row({ gap = 8 }, {
            look.button({ text = "Allow", glyph = "check", primary = true, onClick = function()
              answer("allow", f[8])
            end }),
            look.button({ text = "Deny", glyph = "x", onClick = function()
              answer("deny", f[8])
            end }),
          }) or look.note("Answer in the session"),
        }))
      elseif f[3] and STATES[f[3]] then
        table.insert(sessions, ui.row({
          gap = 8,
          align = "center",
          paddingH = look.PAD,
          height = look.H,
          radius = look.r,
          fill = "surface_container/0.5",
          onClick = function()
            go(f[1])
          end,
        }, {
          ui.glyph({ name = STATES[f[3]][1], size = look.ICON, color = STATES[f[3]][2] }),
          ui.label({ text = f[2], color = "on_surface", maxLines = 1, flexGrow = 1 }),
          ui.label({ text = f[3], color = STATES[f[3]][2], fontSize = 11 }),
        }))
      end
    end
    if #cards == 0 then
      cards = { ui.row({ gap = 8, align = "center" }, {
        ui.glyph({ name = "circle-check", size = 18, color = "primary" }),
        look.note("Nothing waiting for you"),
      }) }
    end
    if #sessions > 0 then
      table.insert(cards, look.note("Sessions"))
      for _, row in sessions do
        table.insert(cards, row)
      end
    end
    panel.render(ui.column({ flexGrow = 1, gap = 12 }, {
      look.title("Claude is waiting", "Esc closes"),
      ui.scroll({ flexGrow = 1, gap = 8 }, cards),
    }))
  end)
end

function onOpen()
  open = true
  load()
end

function onClose()
  open = false
end

-- claude-pending says when something changed; the interval is the fallback
onIpc = load
update = load
noctalia.setUpdateInterval(2000)
