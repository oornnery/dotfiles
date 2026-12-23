#!/usr/bin/env bash
# PreToolUse hook for Bash: stops what CLAUDE.md never allows, whatever the
# prompt says: `git add .`, `git add -A`, `git commit --amend`, ruff's
# --unsafe-fixes, and rm -rf of / or the home. The deny rules in settings.json
# see a flag only when it comes first; this sees it anywhere in the command.
# Exit 2 blocks the command and shows the message to Claude.

cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
[ -n "$cmd" ] || exit 0
# Without what is quoted: a commit message may say `git add .`. Read twice, line
# by line and as a whole: a message of several lines, a `\` at the end of a line
# or a `2>&1` must not hide the flag after it, nor a lone apostrophe a command.
cmd=$(
    sed -E "s/\"[^\"]*\"//g; s/'[^']*'//g" <<< "$cmd"
    sed -zE "s/\\\\\n/ /g; s/[0-9]*>&[0-9-]+/ /g; s/\"[^\"]*\"|'[^']*'//g" <<< "$cmd"
)

matches() { grep -Eq -- "$1" <<< "$cmd"; }
block() { echo "Blocked: $1" >&2; exit 2; }

start='(^|[[:space:];|&(])'
end='($|[[:space:];|&)])'
flags='([[:space:]]+-[^[:space:]]+)*'

matches "${start}git[[:space:]]+add${flags}[[:space:]]+\.${end}" &&
    block "stage files by name, not 'git add .'"
matches "${start}git[[:space:]]+add${flags}[[:space:]]+(-A|--all)${end}" &&
    block "stage files by name, not 'git add -A'"
matches "${start}git[[:space:]]([^;|&]*[[:space:]])?commit[[:space:]]([^;|&]*[[:space:]])?--amend${end}" &&
    block "a new commit, not 'git commit --amend'"
matches "${start}([^[:space:];|&]*/)?ruff[[:space:]]([^;|&]*[[:space:]])?--unsafe-fixes${end}" &&
    block "fix the code, not 'ruff --unsafe-fixes'"
matches "${start}rm[[:space:]]+-[a-zA-Z]*r[a-zA-Z]*f?[a-zA-Z]*[[:space:]]+(/|~|\\\$HOME)/?${end}" &&
    block "rm -r of / or the home"
exit 0
