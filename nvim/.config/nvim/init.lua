-- ~/.config/nvim/init.lua
-- Neovim kept small, in one file: the built-in LSP, completion and comments
-- (gc), plus a few plugins through lazy.nvim. Keys follow Helix: Space opens
-- the menus, and which-key shows what each one has.
--
-- Sections: options, keys, look (theme and statusline), plugins, LSP.

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Options -------------------------------------------------------------------

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"          -- no jump when a diagnostic shows up
opt.mouse = "a"
opt.clipboard = "unnamedplus"   -- the system clipboard (wl-clipboard)
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.smartindent = true
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 8
opt.wrap = false
opt.undofile = true
opt.swapfile = false
opt.updatetime = 250
opt.timeoutlen = 400
opt.confirm = true              -- ask instead of failing on unsaved changes
opt.inccommand = "split"        -- preview :s replacements
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.fillchars = { eob = " " }   -- no ~ after the end of the file
opt.showmode = false            -- the statusline shows the mode
opt.laststatus = 3              -- one statusline for all windows
opt.winborder = "rounded"       -- borders on hover, signature and other floats (theme interface shape)
opt.pumheight = 10
opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

-- Back to the last position when opening a file
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Flash what was yanked
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank({ timeout = 150 }) end,
})

-- Keys ----------------------------------------------------------------------
-- Built in since 0.11, kept as they are: gc comment, K hover, grn rename,
-- gra code action, grr references, gri implementation, [d ]d diagnostics.

local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Write" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<leader>v", "<cmd>vsplit<cr>", { desc = "Split right" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "Explorer (netrw)" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("v", "<", "<gv")             -- indent and keep the selection
map("v", ">", ">gv")

-- Completion menu: Tab and Shift-Tab move, Enter takes the selected item.
local function pum(key, fallback)
  return function() return vim.fn.pumvisible() == 1 and key or fallback end
end
map("i", "<Tab>", pum("<C-n>", "<Tab>"), { expr = true })
map("i", "<S-Tab>", pum("<C-p>", "<S-Tab>"), { expr = true })
map("i", "<CR>", function()
  local selected = vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1
  return selected and "<C-y>" or "<CR>"
end, { expr = true })

-- netrw: a tree, without the banner
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3

-- Look: theme -----------------------------------------------------------------
-- `theme` writes ~/.local/state/theme/nvim.lua: an installed colorscheme to use,
-- or a palette to build one from. It also sends SIGUSR1, so a running Neovim
-- switches with everything else.

local function load_theme()
  local state = vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")
  local ok, theme = pcall(dofile, state .. "/theme/nvim.lua")
  if not ok then
    vim.cmd.colorscheme("habamax")
    return
  end
  vim.o.background = theme.background == "light" and "light" or "dark"
  vim.o.winborder = theme.border or "rounded"   -- round or square, as `theme interface shape` says
  if theme.colorscheme ~= "" and pcall(vim.cmd.colorscheme, theme.colorscheme) then return end
  require("mini.base16").setup({ palette = theme.palette })
  vim.g.colors_name = "base16-" .. theme.name
  vim.api.nvim_exec_autocmds("ColorScheme", {})   -- mini.base16 does not announce itself
end

vim.api.nvim_create_autocmd("Signal", { pattern = "SIGUSR1", callback = load_theme })

-- Look: statusline ------------------------------------------------------------
-- Like Helix: the mode in color, the file, then diagnostics, git and position.

local modes = {
  n = { "NORMAL", "Function" }, i = { "INSERT", "String" }, v = { "SELECT", "Keyword" },
  V = { "SELECT", "Keyword" }, ["\22"] = { "SELECT", "Keyword" }, c = { "COMMAND", "Constant" },
  R = { "REPLACE", "DiagnosticError" }, t = { "TERMINAL", "String" },
}

-- One highlight per mode, the color of a syntax group behind dark text.
local function statusline_colors()
  local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  for _, mode in pairs(modes) do
    local color = vim.api.nvim_get_hl(0, { name = mode[2], link = false }).fg
    vim.api.nvim_set_hl(0, "StatusMode" .. mode[2], { fg = bg, bg = color, bold = true })
  end
end
vim.api.nvim_create_autocmd("ColorScheme", { callback = statusline_colors })

function _G.statusline()
  local mode = modes[vim.fn.mode():sub(1, 1)] or { vim.fn.mode(), "Function" }
  local counts = vim.diagnostic.count(0)
  local diagnostics = ""
  for severity, group in ipairs({ "Error", "Warn", "Info", "Hint" }) do
    if (counts[severity] or 0) > 0 then
      diagnostics = diagnostics .. ("%%#Diagnostic%s#● %d "):format(group, counts[severity])
    end
  end
  local branch = vim.b.gitsigns_head and ("  " .. vim.b.gitsigns_head) or ""
  return table.concat({
    "%#StatusMode" .. mode[2] .. "# " .. mode[1] .. " %#StatusLine#",
    branch, "  %f %m%r",
    "%=", diagnostics, "%#StatusLine#",
    " %y  %l:%c  %p%% ",
  })
end
opt.statusline = "%!v:lua.statusline()"

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2, prefix = "●" },
  float = { source = true },
})

-- Plugins -------------------------------------------------------------------
-- lazy.nvim installs itself on the first start; :Lazy shows and updates them.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- Colorschemes the themes name in colors.toml; any other theme uses mini.base16.
  { "catppuccin/nvim", name = "catppuccin", lazy = true },
  { "folke/tokyonight.nvim", lazy = true },
  { "nvim-mini/mini.base16", lazy = true },

  -- Syntax trees: better colors and indent. Parsers build with tree-sitter-cli.
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "bash", "css", "diff", "go", "html", "javascript", "json", "lua", "markdown",
        "markdown_inline", "python", "query", "regex", "rust", "toml", "typescript",
        "vim", "vimdoc", "yaml",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(ev)
          if pcall(vim.treesitter.start, ev.buf) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  -- Pickers, like Helix's Space menu. Uses the fzf from pacman.
  {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
      { "<leader><leader>", "<cmd>FzfLua files<cr>", desc = "Files" },
      { "<leader>f", "<cmd>FzfLua files<cr>", desc = "Files" },
      { "<leader>/", "<cmd>FzfLua live_grep<cr>", desc = "Search in files" },
      { "<leader>b", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
      { "<leader>s", "<cmd>FzfLua lsp_document_symbols<cr>", desc = "Symbols" },
      { "<leader>S", "<cmd>FzfLua lsp_live_workspace_symbols<cr>", desc = "Workspace symbols" },
      { "<leader>D", "<cmd>FzfLua diagnostics_workspace<cr>", desc = "Diagnostics" },
      { "<leader>g", "<cmd>FzfLua git_status<cr>", desc = "Changed files" },
      { "<leader>'", "<cmd>FzfLua resume<cr>", desc = "Last picker" },
      { "<leader>?", "<cmd>FzfLua keymaps<cr>", desc = "Keys" },
    },
    opts = {},
  },

  -- The key popup. Its "helix" preset looks like Helix's menus.
  { "folke/which-key.nvim", event = "VeryLazy", opts = { preset = "helix" } },

  -- Git changes in the sign column, and the branch for the statusline.
  { "lewis6991/gitsigns.nvim", event = { "BufReadPre", "BufNewFile" }, opts = {} },

  -- Configs for the language servers (where each one starts and with what).
  { "neovim/nvim-lspconfig", lazy = false },
}, {
  install = { colorscheme = { "habamax" } },
  change_detection = { notify = false },
  rocks = { enabled = false },
})

load_theme()

-- LSP -------------------------------------------------------------------------
-- The servers come from pacman (see packages/pacman.txt). Only the installed
-- ones start; `:checkhealth vim.lsp` shows what runs.

vim.lsp.config("lua_ls", {
  settings = { Lua = { runtime = { version = "LuaJIT" }, diagnostics = { globals = { "vim", "hl" } } } },
})

for _, server in ipairs({
  "bashls", "lua_ls", "marksman", "taplo", "yamlls", -- from pacman
  "ty", "ruff",                                      -- Python
  "rust_analyzer", "gopls", "ts_ls",                 -- when installed
}) do
  local cmd = (vim.lsp.config[server] or {}).cmd
  if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(server)
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local function bmap(lhs, rhs, desc) map("n", lhs, rhs, { buffer = ev.buf, desc = desc }) end
    bmap("gd", vim.lsp.buf.definition, "Go to definition")
    bmap("<leader>r", vim.lsp.buf.rename, "Rename")
    bmap("<leader>a", vim.lsp.buf.code_action, "Code action")
    bmap("<leader>k", vim.lsp.buf.hover, "Hover")

    -- Completion as you type, from the server
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end

    -- Format on save, once per buffer even with two servers (ty and ruff)
    if client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("format-" .. ev.buf, { clear = true }),
        buffer = ev.buf,
        callback = function() vim.lsp.buf.format({ bufnr = ev.buf, timeout_ms = 1000 }) end,
      })
    end
  end,
})
