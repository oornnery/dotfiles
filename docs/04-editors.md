# Editors

Helix is the main editor (`$EDITOR`). Neovim and Vim are set up to feel the
same: `Space` starts the commands, `Space w` writes, `Space q` quits, `Tab`
switches buffers.

## Helix

`hx` in the shell. `Space` shows a menu with every command; `Space ?` searches
all of them.

| Keys | Does |
| ---- | ---- |
| `Space Space` / `Space f` | Files |
| `Space F` | Files next to the current one |
| `Space /` | Search in every file |
| `Space b` | Buffers |
| `Space s` / `Space S` | Symbols of the file / of the project |
| `Space d` | Diagnostics |
| `Space w` / `Space q` | Write / quit |
| `Space v` | Split to the right |
| `Tab` / `Shift+Tab` | Next / previous buffer |
| `Ctrl+Y` | Pick a file in yazi |
| `Esc` | Drop the selection |

Code: `gd` go to definition, `gr` references, `Space k` docs of what is under
the cursor, `Space r` rename, `Space a` code actions. Files are formatted on
save. Python uses ty and ruff (`languages.toml`).

## Neovim

`v` in the shell. One file, `nvim/.config/nvim/init.lua`: the built-in LSP and
completion, and a few plugins (fzf-lua, which-key, gitsigns, treesitter).
`Space` waits a moment and shows the keys (which-key).

| Keys | Does |
| ---- | ---- |
| `Space Space` / `Space f` | Files |
| `Space /` | Search in every file |
| `Space b` | Buffers |
| `Space s` / `Space S` | Symbols of the file / of the project |
| `Space D` | Diagnostics of the project |
| `Space g` | Changed files (git) |
| `Space '` | Back to the last picker |
| `Space ?` | Search the keys |
| `Space w` / `Space q` | Write / quit |
| `Space v` | Split to the right |
| `Space e` | File explorer (netrw) |
| `Space d` | Diagnostics of the line |
| `Tab` / `Shift+Tab` | Next / previous buffer |
| `Ctrl+h/j/k/l` | Move between splits |

Code: `gd` go to definition, `Space k` docs, `Space r` rename, `Space a` code
actions. Completion opens by itself: `Tab`/`Shift+Tab` move, `Enter` accepts.
Files are formatted on save. A language server is enabled only when it is
installed.

## Vim

For servers and quick edits: no plugins, the same keys as Neovim where they
exist (`Space Space` finds a file, `Space e` explorer, `Space w/q/v`, `Tab`,
`Ctrl+h/j/k/l`). The file is `~/.vimrc`.
