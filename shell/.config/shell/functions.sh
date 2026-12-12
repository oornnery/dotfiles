# ~/.config/shell/functions.sh
# Functions shared by zsh and bash: only what needs the shell itself (cd) or
# more than one line. One-liners are pet snippets (Ctrl-X Ctrl-R).

# mkcd <dir>: create a folder and enter it
mkcd() {
    [ -n "${1:-}" ] || { echo "usage: mkcd <dir>" >&2; return 1; }
    mkdir -p -- "$1" && cd -- "$1" || return
}

# extract <archive>...: unpack, whatever the format
extract() {
    [ $# -gt 0 ] || { echo "usage: extract <archive>..." >&2; return 1; }
    local f
    for f in "$@"; do
        case $f in
            *.tar.zst|*.tzst) tar --zstd -xf "$f" ;;
            *.tar.gz|*.tgz)   tar -xzf "$f" ;;
            *.tar.bz2|*.tbz2) tar -xjf "$f" ;;
            *.tar.xz|*.txz)   tar -xJf "$f" ;;
            *.tar)            tar -xf "$f" ;;
            *.zip)            unzip -q "$f" ;;
            *.7z)             7z x "$f" ;;
            *.zst)            unzstd "$f" ;;
            *.gz)             gunzip -k "$f" ;;
            *.xz)             unxz -k "$f" ;;
            *) echo "extract: unknown format: $f" >&2 ;;
        esac
    done
}

# bak <file>: a copy with the date, next to the original
bak() {
    [ -n "${1:-}" ] || { echo "usage: bak <file>" >&2; return 1; }
    cp -a -- "$1" "$1.bak.$(date +%Y%m%d-%H%M%S)"
}

# fe [fd args]: pick a file with fzf and open it in the editor
fe() {
    local f
    f=$(fd --type f --hidden --exclude .git "$@" | fzf --preview 'bat --color=always --style=numbers {}')
    [ -n "$f" ] && "$EDITOR" "$f"
}

# y [dir]: yazi; when it closes, the shell stays in the folder you left it in
y() {
    local tmp cwd
    tmp=$(mktemp)
    yazi --cwd-file="$tmp" "$@"
    cwd=$(cat "$tmp")
    rm -f "$tmp"
    if [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then cd -- "$cwd" || return; fi
}

# dev: this folder as a Zellij session with the dev layout (files, editor, git,
# shell). Run it again and it comes back to the same session.
dev() {
    if [ -n "${ZELLIJ:-}" ]; then
        zellij action new-tab --layout dev --cwd "$PWD"
    else
        zellij attach "${PWD##*/}" 2>/dev/null || zellij --session "${PWD##*/}" --new-session-with-layout dev
    fi
}

# prev: save the last command as a pet snippet
prev() {
    pet new "$(fc -ln -1 | sed 's/^[[:space:]]*//')"
}

# sudo-unlock [user]: unlock sudo after too many wrong passwords (pam_faillock
# locks the account for 10 minutes after 3 failures)
sudo-unlock() {
    sudo faillock --user "${1:-$USER}" --reset
}

# dots (~/.local/bin/dots) ends with code 10 after `dots reload shell`: a script
# cannot restart the shell that runs it, this function does.
dots() {
    command dots "$@"
    local code=$?
    if [ "$code" = 10 ]; then reload; fi
    return "$code"
}
