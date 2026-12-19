#!/usr/bin/env bash
# PreToolUse hook for Bash: stops what CLAUDE.md never allows, whatever the
# prompt says: `git add .`, `git add -A`, and rm -rf of / or the home.
# Exit 2 blocks the command and shows the message to Claude.

cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0
# Without what is quoted: a commit message may say `git add .`.
cmd=$(sed -E "s/\"[^\"]*\"//g; s/'[^']*'//g" <<< "$cmd")

matches() { grep -Eq -- "$1" <<< "$cmd"; }
block() { echo "Blocked: $1" >&2; exit 2; }

start='(^|[[:space:];|&(])'
end='($|[[:space:];|&)])'
flags='([[:space:]]+-[^[:space:]]+)*'

matches "${start}git[[:space:]]+add${flags}[[:space:]]+\.${end}" &&
    block "stage files by name, not 'git add .'"
matches "${start}git[[:space:]]+add${flags}[[:space:]]+(-A|--all)${end}" &&
    block "stage files by name, not 'git add -A'"
matches "${start}rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[a-zA-Z]*[[:space:]]+(/|~|\\\$HOME)/?${end}" &&
    block "rm -r of / or the home"
exit 0
