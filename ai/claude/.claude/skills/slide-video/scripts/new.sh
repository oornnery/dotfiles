#!/usr/bin/env bash
# Create a slide-video project: a HyperFrames project plus this skill's template and theme.
# Usage: new.sh <name> [landscape|portrait]
set -euo pipefail

name="${1:?usage: new.sh <name> [landscape|portrait]}"
orient="${2:-landscape}"
case "$orient" in
    landscape) w=1920; h=1080 ;;
    portrait)  w=1080; h=1920 ;;
    *) echo "orientation must be landscape or portrait" >&2; exit 2 ;;
esac

root="${CONTENT_DIR:-$HOME/content}"
skill="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
dir="$root/$name"
[[ ! -e "$dir" ]] || { echo "$dir already exists" >&2; exit 1; }

mkdir -p "$root"
cd "$root"
npx -y hyperframes init "$name" --example blank --non-interactive --skip-skills --resolution "$orient"

# The template replaces the blank composition; the theme is the project's own copy.
cp -r "$skill/template/." "$dir/"
sed -i -e "s/__W__/$w/g" -e "s/__H__/$h/g" -e "s/__ORIENT__/$orient/g" "$dir/index.html"
echo "Project: $dir"
