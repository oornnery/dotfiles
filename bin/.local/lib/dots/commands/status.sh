# changes in the repo not committed or not pushed
# group: repo
# terminal: hold
git -C "$DOTFILES" status --short --branch
git -C "$DOTFILES" log --oneline '@{upstream}..' 2>/dev/null | sed 's/^/not pushed: /' || true
