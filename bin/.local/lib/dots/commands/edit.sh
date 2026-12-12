# open a file of the repo in the editor
# group: repo
cd "$DOTFILES" || exit
file=$(git ls-files | grep -v '^claude/.claude/skills/' |
    ui_pick Edit --preview 'bat --color=always --style=numbers --line-range=:200 {}') || exit 0
exec "${EDITOR:-helix}" "$file"
