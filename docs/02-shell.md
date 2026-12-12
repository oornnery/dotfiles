# Shell

zsh is the login shell; bash has the same aliases, functions and tools. Both
read `~/.config/shell/` (package `shell`): `env.sh`, `aliases.sh`,
`functions.sh` and `tools.sh`. The prompt is starship.

## Keys

| Keys | Does |
| ---- | ---- |
| `Ctrl+R` | Search the history (atuin) |
| `Up` / `Down` | History that starts with what is typed |
| `Ctrl+T` | Pick files with fzf and put them on the line |
| `Alt+C` | Pick a folder with fzf and go there |
| `Tab` | Completion, in fzf (zsh, fzf-tab) |
| `Ctrl+X Ctrl+R` | Pick a pet snippet and put it on the line |
| `Ctrl+X Ctrl+E` | Edit the line in the editor |
| `Alt+E` | yazi; the shell follows to the folder you leave it in |
| `Alt+G` | lazygit |
| `Alt+/` | Search these docs (`docs`) |
| `Alt+?` | Every key: the desktop, the shell, the terminal apps, the editors (`keys`) |
| `Alt+U` | Open a terminal app (`dots tui`) |
| `Ctrl+Left/Right` | Word back / forward |
| `Ctrl+Delete` | Delete the next word |

`Alt+E` and `Alt+G` are the same keys as in Zellij, where they open floating
panes instead. What you were typing waits and comes back after.

In zsh, the right of the line you type on shows `alt / docs · ? keys · u apps`.
zsh hides it when the command gets long and drops it from the old prompts. It
is not there in Zellij, which shows keys of its own. `export DOTS_PROMPT_KEYS=`
in `~/.config/shell/local.sh` hides it; with a text, that text shows instead.

## Moving around

| Command | Does |
| ------- | ---- |
| `z <part of a name>` | Jump to the folder you use most that matches (zoxide) |
| `zi` | Pick that folder with fzf |
| `y` | yazi; when it closes, the shell is where you left it |
| `..` `...` `....` | Up one, two, three folders |
| `mkcd <dir>` | Create a folder and enter it |
| `fe` | Pick a file with fzf and open it in the editor |

## Aliases

| Alias | Runs |
| ----- | ---- |
| `ls` `ll` `la` `lt` | eza: list, long with git, all, tree |
| `b` | bat |
| `hx` `v` | helix, nvim |
| `g` `gs` `ga` `gaa` | git, status, add, add --all |
| `gc` `gcm` `gca` | commit, commit -m, commit --amend |
| `gsw` `gco` `gb` | switch, checkout, branch |
| `gd` `gds` | diff, diff --staged |
| `gl` `gp` `gpl` | log graph, push, pull --ff-only |
| `lg` | lazygit |
| `d` `dc` `dcu` `dcd` `dcl` `dps` | docker, compose, up -d, down, logs, ps |
| `ld` | lazydocker |
| `py` `uvr` `va` | python3, uv run, activate .venv |
| `ports` `myip` | listening ports, public IP |
| `c` | clear |
| `reload` | restart the shell |

`cp`, `mv` and `rm` ask before overwriting or deleting many files.

## Functions

| Function | Does |
| -------- | ---- |
| `dev` | This folder as a Zellij session with the dev layout; again, it comes back |
| `extract <file>` | Unpack any archive |
| `bak <file>` | Copy with the date, next to the original |
| `prev` | Save the last command as a pet snippet |
| `sudo-unlock [user]` | Unlock sudo after too many wrong passwords |
| `fuck` | Fix the last command (pay-respects) |

## Snippets (pet)

One-line commands worth keeping but not worth an alias: disk, network, git,
docker, pacman, logs, yt-dlp, ffmpeg. They are in
`pet/.config/pet/snippet.toml`.

- `Ctrl+X Ctrl+R` puts one on the line, `snip` runs one.
- `prev` saves the last command as a new one.
- `<name=default>` in a command is a parameter pet asks for.
- In the desktop, `Super+Shift+/` searches them in the menus panel (its Snippets tab).

## Tools that start with the shell

- **mise** activates the tool versions of each project (`mise.toml`).
- **direnv** loads `.envrc` when you enter a folder (`direnv allow` once).
- **atuin** keeps the history in a database, searchable with `Ctrl+R`.
- **zoxide** learns the folders you use (`z`).
- **fastfetch** runs once per terminal window, with one line under it of the
  updates that are pending (`12 updates (pacman 9, aur 2, npm 1) · update`).
  `update` lists them and upgrades what you pick (see Scripts). A dim line
  after it recalls `dots` and the keys: `Alt+/`, `Alt+?`, `Alt+U`, `Alt+E`, `Alt+G`.

## Settings of one machine

What only one machine needs goes in `~/.config/shell/local.sh`, which is not in
the repo and is read last. API keys go in `~/.config/ai/env` (`chmod 600`),
read by `env.sh`.
