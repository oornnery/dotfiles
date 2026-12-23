#!/usr/bin/env bash
# Checks for this repo. Your $HOME is never touched: the links go to a
# temporary folder, the installs into throwaway containers.
#
#   setup/test.sh                    the quick checks, in seconds
#   setup/test.sh wsl [step]...      the bare Arch WSL image: setup/arch-wsl.sh,
#                                    then install.sh (packages links theme)
#   setup/test.sh desktop [step]...  plain Arch, install.sh as on the PC
#                                    (packages links theme: a few GB)
#   setup/test.sh all                the three
#
# The containers take the repo as it is now, uncommitted changes too, and need
# podman or docker (CONTAINER=docker to choose). `shell` and `services` are not
# tested there: no login, no systemd. Logs go to ~/.cache/dotfiles-test/.
# Behind a proxy: export https_proxy, and TEST_CA=<its CA file> if it has one.

# SC2016: the commands in '...' run in another shell, which expands them.
# SC2317, SC2329: the stand-ins in themes() run inside `theme`, through export -f.
# shellcheck disable=SC2016,SC2317,SC2329
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
cd "$repo"
cache=${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-test
fails=0

if [ -t 1 ]; then green=$'\e[32m' red=$'\e[31m' yellow=$'\e[33m' off=$'\e[0m'; else green='' red='' yellow='' off=''; fi

# check <name> <command>...: ok, or FAIL with what the command printed. Under
# `if` bash ignores set -e, so a check fails by its exit status alone: the
# functions below chain with && or return.
check() {
    local name=$1 out
    shift
    if out=$("$@" 2>&1); then
        echo "${green}ok${off}    $name"
    else
        echo "${red}FAIL${off}  $name"
        printf '%s\n' "$out" | sed 's/^/    │ /'
        fails=$((fails + 1))
    fi
}
# In CI nothing is skipped: a tool missing there is a hole in the workflow's package list.
skip() { echo "${yellow}skip${off}  $*"; [ -z "${CI:-}" ] || fails=$((fails + 1)); }
has() { command -v "$1" >/dev/null; }
is_wsl() { [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; }

# --- The quick checks -----------------------------------------------------------

scripts() {
    local f files=()
    for f in */.local/bin/* install.sh setup/*.sh vms/*/*; do
        [ -f "$f" ] || continue
        case $(head -1 "$f") in '#!'*sh) files+=("$f") ;; esac
    done
    # SC1091: a sourced file only the machine has.
    shellcheck -e SC1091 "${files[@]}" &&
        shellcheck -e SC1091 -s bash shell/.config/shell/*.sh bash/.bash* bin/.local/lib/dots/*.sh bin/.local/lib/dots/*/*.sh
}

zsh_parses() {
    local f
    for f in zsh/.zsh* shell/.config/shell/*.sh; do zsh -n "$f" || return; done
}

executable() {
    local f bad=0
    for f in */.local/bin/*; do
        [ -x "$f" ] || { echo "not executable: $f"; bad=1; }
    done
    return $bad
}

parses() {  # <file>...: each one is what its name says: TOML, JSON, JSONC, YAML or Lua
    local f lua=()
    for f in "$@"; do case $f in *.lua) lua+=("$f") ;; esac; done
    if has luac && [ ${#lua[@]} != 0 ]; then luac -p "${lua[@]}" || return; fi
    has python3 || return 0
    python3 - "$@" <<'EOF'
import json, re, sys, tomllib
try:
    import yaml
except ImportError:  # python-yaml: without it the YAML files go unread
    yaml = None

def jsonc(text):  # comments and trailing commas out, strings as they are
    text = re.sub(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/',
                  lambda m: m[0] if m[0][0] == '"' else "", text, flags=re.S)
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", text))

readers = {"toml": tomllib.loads, "json": json.loads, "jsonc": jsonc}
if yaml:
    readers["yml"] = readers["yaml"] = lambda text: list(yaml.safe_load_all(text))
bad = 0
for path in sys.argv[1:]:
    read = readers.get(path.rsplit(".", 1)[-1])
    if not read:
        continue
    try:
        read(open(path, encoding="utf-8").read())
    except Exception as e:
        print(f"{path}: {e}"); bad = 1
sys.exit(bad)
EOF
}

configs() {
    # The skills in claude/ come from elsewhere.
    local files=()
    mapfile -t files < <(git ls-files '*.toml' '*.json' '*.jsonc' '*.yml' '*.yaml' '*.lua' | grep -v '^claude/.claude/skills/')
    parses "${files[@]}"
}

claude_pending_shows_all() {  # the panel offers Allow only for what it shows whole
    local run input want got
    run=$(mktemp -d)
    while IFS=$'\t' read -r want input; do
        rm -rf "$run/claude-pending"
        printf '{"hook_event_name":"PermissionRequest","session_id":"t","cwd":"/x","tool_name":"Bash","tool_input":%s}' "$input" |
            XDG_RUNTIME_DIR=$run PATH="$run:$PATH" timeout 2 bin/.local/bin/claude-pending hook >/dev/null 2>&1 || true
        got=$(cut -f5 "$run"/claude-pending/t-*)
        [ "$got" = "$want" ] || { echo "$input: answerable=$got, want $want"; return 1; }
    done <<'CASES'
true	{"command":"echo hi"}
false	{"command":"ls","dangerouslyDisableSandbox":true}
CASES
}

git_gate_blocks() {  # the Claude hook: what it stops and what it lets pass; %n is a line break
    local want cmd got nl=$'\n'
    while IFS=$'\t' read -r want cmd; do
        got=0
        jq -n --arg c "${cmd//%n/$nl}" '{tool_input: {command: $c}}' | claude/.claude/hooks/git-safety-gate.sh 2>/dev/null || got=$?
        [ "$got" = "$want" ] || { echo "$cmd: exit $got, want $want"; return 1; }
    done <<'CASES'
2	git add .
2	cd x && git add -A
2	git commit --amend
2	git commit -m "x" --amend
2	rtk git -C dir commit -q --amend --no-edit
2	.venv/bin/ruff check . --unsafe-fixes
2	git commit -m "title%n%nbody" --amend
2	git commit \%n --amend
2	git commit 2>&1 --amend
2	echo don't%ngit add .%necho don't
2	rm -rf ~
0	git commit -m "title%n%nnever --amend" && git log
0	git add a.py && git commit -m "never --amend"
0	git commit -m x; git log --grep amend
0	ruff check . --fix
0	rm -rf build
CASES
}

power_profile_returns() {  # cable out and back, with stubs: the profile and brightness from before
    local d c
    d=$(mktemp -d)
    cat > "$d/powerprofilesctl" <<'STUB'
#!/bin/sh
if [ "$1" = get ]; then cat "$STUBS/profile"; else echo "$2" > "$STUBS/profile"; fi
STUB
    cat > "$d/brightnessctl" <<'STUB'
#!/bin/sh
case "$*" in
    *get) cat "$STUBS/light" ;;
    *-m) echo "x,backlight,1,$(cat "$STUBS/light")%,100" ;;
    *) for v; do :; done; echo "$v" | tr -d % > "$STUBS/light" ;;
esac
STUB
    for c in pkill notify-send; do printf '#!/bin/sh\n' > "$d/$c"; done
    chmod +x "$d"/*
    pp() { STUBS=$d PATH="$d:$PATH" XDG_STATE_HOME=$d/state DOTS_LIB=$PWD/bin/.local/lib/dots hyprland/.local/bin/power-profile "$1"; }
    now() {  # <profile> <brightness> <when>
        [ "$(cat "$d/profile") $(cat "$d/light")" = "$1 $2" ] || { echo "$3: $(cat "$d/profile" "$d/light"), want $1 $2"; return 1; }
    }
    echo performance > "$d/profile"; echo 90 > "$d/light"
    pp unplugged && now power-saver 40 "cable out" || return
    pp unplugged && pp plugged && now performance 90 "cable back" || return
    echo balanced > "$d/profile"; echo 20 > "$d/light"
    pp plugged && now balanced 20 "full charge" || return
    pp unplugged && now power-saver 20 "cable out, dim already"
}

plugin_requires() {  # every require("./x.luau") in a Noctalia plugin names a file beside it
    local f r bad=0
    for f in hyprland/.local/share/noctalia/plugins/*/*.luau; do
        while read -r r; do
            [ -f "$(dirname "$f")/$r" ] || { echo "$f requires $r, which is not there"; bad=1; }
        done < <(grep -o 'require("\./[^"]*")' "$f" | cut -d'"' -f2)
    done
    return $bad
}

noctalia_reads() {  # <home>: Noctalia takes the repo's config, the theme's file beside it, and the plugins
    local dir
    in_home "$1" noctalia config validate "$1/.config/noctalia" || return
    for dir in hyprland/.local/share/noctalia/plugins/*/; do noctalia plugins lint "$dir" || return; done
}

zellij_reads() {  # zellij takes its config and each layout
    local f
    zellij --config zellij/.config/zellij/config.kdl setup --check >/dev/null || return
    for f in zellij/.config/zellij/layouts/*.kdl; do
        zellij --layout "$f" setup --check >/dev/null || { echo "$f"; return 1; }
    done
}

doc_links() {
    # [text](path) outside `code`, to a file of the repo.
    local md link bad=0
    for md in *.md docs/*.md; do
        while read -r link; do
            link=${link%%#*}
            [ -z "$link" ] || [ -e "$(dirname "$md")/$link" ] || { echo "$md: $link"; bad=1; }
        done < <(sed 's/`[^`]*`//g' "$md" | grep -o '](\([^)]*\))' | sed 's/^](//; s/)$//' | grep -v '^[a-z]*:' || true)
    done
    return $bad
}

# A command with $HOME in a temporary folder, and none of the XDG folders, so
# nothing reaches the real ones.
in_home() {
    local home=$1
    shift
    env -u XDG_CONFIG_HOME -u XDG_DATA_HOME -u XDG_STATE_HOME -u XDG_CACHE_HOME \
        -u WSL_DISTRO_NAME HOME="$home" "$@"
}

links() {  # <wsl|desktop> <home>
    local profile=$1 home=$2 f broken
    mkdir -p "$home"
    if [ "$profile" = wsl ]; then
        in_home "$home" env WSL_DISTRO_NAME=test ./install.sh links || return
    else
        in_home "$home" ./install.sh links || return
    fi
    broken=$(find "$home" -xtype l)
    [ -z "$broken" ] || { echo "broken links:"; echo "$broken"; return 1; }
    local want=(.zshrc .bashrc .gitconfig .config/helix/config.toml .local/bin/update)
    local not=()
    if [ "$profile" = wsl ]; then
        want+=(.local/bin/browser); not=(.config/hypr .config/noctalia)
    else
        want+=(.config/hypr/hyprland.lua .local/bin/wallpaper); not=(.local/bin/browser)
    fi
    for f in "${want[@]}"; do [ -L "$home/$f" ] || { echo "not linked: ~/$f"; return 1; }; done
    for f in "${not[@]}"; do [ ! -e "$home/$f" ] || { echo "linked, but not for $profile: ~/$f"; return 1; }; done
}

noctalia_colors() {  # <dir>: noctalia.json is a palette Noctalia takes (all 16 colors and the
    # terminal ones, or it falls back to its own), noctalia.toml parses and names it
    python3 - "$1" <<'PY'
import json, re, sys, tomllib
d = sys.argv[1]
roles = ("primary on_primary secondary on_secondary tertiary on_tertiary error on_error surface on_surface "
         "surface_container on_surface_variant outline_variant shadow hover on_hover").split()
palette = json.load(open(f"{d}/noctalia.json"))
dark = palette["dark"]
term = dark["terminal"]
colors = [dark[r] for r in roles]
colors += [term[k] for k in "background foreground cursor cursor_text selection_bg selection_fg".split()]
colors += [term[g][c] for g in ("normal", "bright") for c in "black red green yellow blue magenta cyan white".split()]
bad = [c for c in colors if not re.fullmatch(r"#[0-9a-fA-F]{6}", c)]
assert palette["version"] == 2 and not bad, f"noctalia.json: not colors: {bad}"
look = tomllib.load(open(f"{d}/noctalia.toml", "rb"))
assert look["theme"]["custom_palette"] == "dotfiles", "noctalia.toml: not the palette dotfiles"
assert look["widget"]["theme-button"]["glyph"] in ("moon", "sun"), "noctalia.toml: no icon of the mode"
PY
}

noctalia_look() {  # <noctalia.toml> <background> <numbers: true|false>: the panels and
    # pop-ups follow the bar's background, the blocks' numbers `theme interface labels`
    python3 - "$@" <<'PY'
import sys, tomllib
path, background, numbers = sys.argv[1:]
want = {  # bar opacity, blur, panels, where they open, pop-ups
    "transparent": (0, False, "soft", "floating", 0.8),
    "clear": (0.8, True, "glass", "attached", 0.9),
    "solid": (1, False, "solid", "attached", 1),
}[background]
look = tomllib.load(open(path, "rb"))
bar, panel = look["bar"]["main"], look["shell"]["panel"]
got = (bar["background_opacity"], bar["compositor_blur"], panel["transparency_mode"],
       panel["control_center_placement"], look["osd"]["background_opacity"])
assert got == want, f"background {background}: {got}, not {want}"
assert look["widget"]["cpu"]["show_value"] == (numbers == "true"), f"numbers on the bar: not {numbers}"
PY
}

themes() {  # <home>: every theme fills every template, nothing like {{ key }} left
    local home=$1 name left
    # Stand-ins for what would reach the apps running now (helix, Hyprland,
    # COSMIC, the GTK settings...).
    pkill() { :; }
    pgrep() { return 1; }
    touch() { :; }
    cosmic-settings() { :; }
    gsettings() { :; }
    export -f pkill pgrep touch cosmic-settings gsettings
    for name in $(in_home "$home" "$home/.local/bin/theme" -l); do
        in_home "$home" "$home/.local/bin/theme" "$name" >/dev/null || return
        left=$(grep -l '{{' "$home/.local/state/theme/"* | sed 's|.*/||' | tr '\n' ' ')
        [ -z "$left" ] || { echo "$name leaves a {{ key }} in $left"; return 1; }
        parses "$home/.local/state/theme/"* || { echo "$name: a file theme wrote does not parse"; return 1; }
        if has python3; then noctalia_colors "$home/.local/state/theme" || { echo "$name: Noctalia's files"; return 1; }; fi
    done
    if has python3; then
        local bg
        for bg in transparent clear solid; do
            in_home "$home" "$home/.local/bin/theme" interface background "$bg" >/dev/null || return
            noctalia_look "$home/.local/state/theme/noctalia.toml" "$bg" true || return
        done
        in_home "$home" "$home/.local/bin/theme" interface labels compact >/dev/null || return
        noctalia_look "$home/.local/state/theme/noctalia.toml" solid false || return
    fi
    # The theme picker (the Noctalia plugin dots/menus) reads these lines: 7 fields each.
    in_home "$home" "$home/.local/bin/theme" --entries |
        awk -F'\t' 'NF != 7 { print "theme --entries, " NF " fields: " $0; bad = 1 } END { exit bad }' || return
    # The look's names before `theme interface` become the new ones.
    printf '%s\n' 'shape = "soft"' 'icons = "compact"' 'bar = "solid"' 'app-icons = "auto"' > "$home/.local/state/theme/look"
    in_home "$home" "$home/.local/bin/theme" interface labels full >/dev/null || return
    local look
    look=$(sort "$home/.local/state/theme/look" | paste -sd ' ')
    [ "$look" = 'background = "solid" icons = "auto" labels = "full" shape = "soft"' ] ||
        { echo "the look after the rename: $look"; return 1; }
    # No text labels: Noctalia's blocks show numbers or not.
    ! in_home "$home" "$home/.local/bin/theme" interface labels text >/dev/null 2>&1 ||
        { echo "theme took a labels value it does not have"; return 1; }
    # toggle goes to the last theme of the other mode.
    local state=$home/.local/state/theme other
    if [ "$(cat "$state/name")" = "$(cat "$state/light")" ]; then other=$(cat "$state/dark"); else other=$(cat "$state/light"); fi
    in_home "$home" "$home/.local/bin/theme" toggle >/dev/null || return
    [ "$(cat "$state/name")" = "$other" ] || { echo "theme toggle went to $(cat "$state/name"), not $other"; return 1; }
}

dots_commands() {  # each command file starts with what it does and its group, which dots lists
    local f group bad=0
    for f in bin/.local/lib/dots/commands/*.sh; do
        group=$(sed -n '2s/^# group: //p' "$f")
        case $(sed -n 1p "$f") in '# '?*) ;; *) echo "$f: no '# what it does' first"; bad=1 ;; esac
        case $group in look|help|system|repo) ;; *) echo "$f: no '# group: look|help|system|repo' second"; bad=1 ;; esac
        # The optional lines, in the first four: where it runs, and the terminal it needs.
        sed -n '3,4p' "$f" | grep -vE '^# (only: (desktop|wsl)|terminal: (no|hold))$' | grep '^# [a-z]*: ' &&
            { echo "$f: only: desktop|wsl, terminal: no|hold"; bad=1; }
    done
    return $bad
}

hyprland() {  # <home>: the config loads, every key has a description, none twice
    local home=$1 mock=$1/mock.lua
    cat > "$mock" <<'EOF'
-- A stand-in for Hyprland's `hl`: takes any call, records the binds.
local binds, seen, problems = 0, {}, {}
local function stub(path)
  return setmetatable({}, {
    __index = function(_, key) return stub(path .. "." .. key) end,
    __call = function(_, ...)
      local args = { ... }
      if path == "hl.bind" then
        local keys, opts = args[1], args[3]
        binds = binds + 1
        if seen[keys] then problems[#problems + 1] = "bound twice: " .. tostring(keys) end
        seen[keys] = true
        if type(opts) ~= "table" or not opts.description then
          problems[#problems + 1] = "no description: " .. tostring(keys)
        end
      elseif path == "hl.on" and type(args[2]) == "function" then
        args[2]()
      elseif path == "hl.exec_cmd" and tostring(args[1]):find("hyprctl notify") then
        problems[#problems + 1] = args[1]  -- how hyprland.lua shows a file that failed
      end
      return stub(path .. "()")
    end,
  })
end
hl = stub("hl")
dofile(os.getenv("HOME") .. "/.config/hypr/hyprland.lua")
for _, p in ipairs(problems) do print(p) end
print(binds .. " binds")
if #problems > 0 or binds == 0 then os.exit(1) end
EOF
    # Lua, or the LuaJIT inside Neovim.
    if has lua; then in_home "$home" lua "$mock"; else in_home "$home" nvim --clean -l "$mock"; fi
}

quick() {
    if has shellcheck; then check "shell scripts (shellcheck)" scripts; else skip "shellcheck: not installed"; fi
    if has zsh; then check "zsh reads the zsh and shell files" zsh_parses; else skip "zsh: not installed"; fi
    check "scripts in .local/bin are executable" executable
    check "TOML, JSON, YAML and Lua files parse" configs
    if has jq; then check "claude-pending offers Allow only for what it shows" claude_pending_shows_all; fi
    if has jq; then check "the git safety hook stops what it should" git_gate_blocks; fi
    check "power-profile: the cable out and back" power_profile_returns
    check "the Noctalia plugin's requires are files" plugin_requires
    if has luau-compile; then
        check "the Noctalia plugin's Luau compiles" luau-compile --null hyprland/.local/share/noctalia/plugins/*/*.luau
    else
        skip "the plugin's Luau: luau not installed"
    fi
    if has zellij; then check "zellij takes its config and layouts" zellij_reads; else skip "zellij's config: not installed"; fi
    if has actionlint; then check "the workflows (actionlint)" actionlint; else skip "the workflows: actionlint not installed"; fi
    check "links in the docs" doc_links
    check "dots: every command says what it does and its group" dots_commands

    local tmp
    tmp=$(mktemp -d)
    # shellcheck disable=SC2064  # $tmp now
    trap "rm -rf '$tmp'" EXIT
    check "install.sh links, WSL" links wsl "$tmp/wsl"
    if is_wsl; then
        skip "the desktop links: this is WSL"
    else
        check "install.sh links, desktop" links desktop "$tmp/desktop"
        check "every theme fills every template" themes "$tmp/desktop"
        if has lua || has nvim; then
            check "hyprland config loads, keys described, none twice" hyprland "$tmp/desktop"
        else
            skip "hyprland config: no lua or nvim"
        fi
        # After themes: it reads the theme's file that check left in the home.
        if has noctalia; then
            check "noctalia takes its config and the plugin" noctalia_reads "$tmp/desktop"
        else
            skip "noctalia's config and plugin: not installed"
        fi
    fi
    if has node; then
        check "Claude desktop: every theme gets its look" \
            node extensions/claude/dots-theme/check-looks.mjs themes/.config/themes
    else
        skip "Claude desktop looks: no node"
    fi
}

# --- The containers -------------------------------------------------------------

wsl_image() {  # <engine> <image>: what `wsl --install archlinux` installs
    local engine=$1 image=$2 file=$cache/archlinux.wsl before z=()
    before=$(stat -c %Y "$file" 2>/dev/null || echo 0)
    [ -e "$file" ] && z=(-z "$file")   # download only when the mirror has a newer one
    echo "--> the Arch WSL image"
    curl -fsSLR "${z[@]}" -o "$file" https://geo.mirror.pkgbuild.com/wsl/latest/archlinux.wsl
    if [ "$(stat -c %Y "$file")" != "$before" ] || ! "$engine" image inspect "$image" >/dev/null 2>&1; then
        "$engine" import "$file" "$image" >/dev/null
    fi
}

container() {  # <wsl|desktop> [step]...
    local profile=$1 engine image log args
    shift
    engine=${CONTAINER:-$(command -v podman || command -v docker || true)}
    [ -n "$engine" ] || { skip "$profile: no podman or docker"; return; }
    if [ "$profile" = desktop ] && is_wsl; then skip "desktop: inside WSL the container is WSL too"; return; fi
    if [ $# = 0 ]; then
        set -- packages links theme
    fi
    mkdir -p "$cache"
    log=$cache/$profile.log
    if [ "$profile" = wsl ]; then
        image=localhost/dotfiles-test:archwsl
        wsl_image "$engine" "$image"
    else
        image=docker.io/library/archlinux:latest
        "$engine" pull -q "$image" >/dev/null
    fi
    # On screen only this test's lines and install.sh's steps; the rest (pacman,
    # makepkg, curl) in the log.
    local shown='^(--> |ok |FAIL |skip |    │ )|^==> (packages|links|theme|shell|services)$'
    # --privileged: pacman downloads in a sandbox (Landlock, the alpm user) that
    # a container refuses otherwise.
    args=(run --rm -i --privileged -v "$repo:/repo:ro")
    if [ -n "${https_proxy:-}" ]; then
        args+=(--network host -e "https_proxy=$https_proxy" -e "HTTPS_PROXY=$https_proxy")
    fi
    if [ -n "${TEST_CA:-}" ]; then args+=(-v "$TEST_CA:/ca.crt:ro"); fi
    echo "$profile: install.sh $*, the whole output in $log"
    if "$engine" "${args[@]}" "$image" bash /repo/setup/test.sh --inside "$profile" "$@" 2>&1 |
        tee "$log" | { grep --line-buffered -E "$shown" || true; }; then
        echo "${green}ok${off}    $profile"
    else
        echo "${red}FAIL${off}  $profile, the end of $log:"
        tail -15 "$log" | sed 's/^/    │ /'
        fails=$((fails + 1))
    fi
}

inside() {  # in the container, as root: <wsl|desktop> <step>...
    local profile=$1 user=tester
    shift
    if [ -r /ca.crt ]; then
        cp /ca.crt /etc/ca-certificates/trust-source/anchors/test.crt && update-ca-trust
    fi
    if [ "$profile" = wsl ]; then
        export WSL_DISTRO_NAME=archlinux   # what WSL sets, and the scripts look for
        echo "--> setup/arch-wsl.sh $user"
        bash setup/arch-wsl.sh "$user"
        check "arch-wsl.sh runs again" bash setup/arch-wsl.sh "$user"
        check "wsl.conf: systemd and $user" grep -qx "default=$user" /etc/wsl.conf
        check "locale" grep -qx LANG=en_US.UTF-8 /etc/locale.conf
    else
        echo "--> pacman: base-devel sudo git, user $user"
        pacman -Syu --noconfirm --needed base-devel sudo git
        useradd -m -G wheel -s /bin/bash "$user"
    fi
    # For the test only: sudo without the password, and the repo as it is in
    # place of the clone.
    echo "$user ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/99-test
    chmod 440 /etc/sudoers.d/99-test
    rm -rf "/home/$user/dotfiles"
    cp -a /repo "/home/$user/dotfiles"
    chown -R "$user:" "/home/$user/dotfiles"
    as() {
        sudo -u "$user" -i env WSL_DISTRO_NAME="${WSL_DISTRO_NAME:-}" TERM=xterm-256color \
            https_proxy="${https_proxy:-}" HTTPS_PROXY="${https_proxy:-}" bash -c "$1"
    }
    echo "--> install.sh -y $*"
    as "cd ~/dotfiles && ./install.sh -y $*" || { echo "FAIL  install.sh -y $*"; exit 1; }
    chsh -s /usr/bin/zsh "$user" >/dev/null   # the shell step, without its password

    local steps=" $* "
    if [[ $steps = *" packages "* ]]; then
        local lists="pacman.txt aur.txt"
        [ "$profile" = wsl ] || lists="$lists desktop.txt"
        check "every package in $lists is installed" \
            as "cd ~/dotfiles/packages && pacman -T \$(sed 's/#.*//' $lists)"
    fi
    if [[ $steps = *" links "* ]]; then
        check "links in place, none broken" as 'test -L ~/.zshrc && test -L ~/.local/bin/update && ! find ~ -xtype l | grep .'
        # The first start installs the zsh plugins; the second must say nothing.
        check "zsh starts without errors" as 'zsh -i -c exit >/dev/null 2>&1; err=$(zsh -i -c exit 2>&1 >/dev/null); [ -z "$err" ] || { echo "$err"; false; }'
        check "bash starts without errors" as 'err=$(bash -i -c exit 2>&1 >/dev/null | grep -v "job control\|process group"); [ -z "$err" ] || { echo "$err"; false; }'
        check "update finds the updates" as '$HOME/.local/bin/update refresh && $HOME/.local/bin/update list'
    fi
    if [[ $steps = *" theme "* ]]; then
        check "theme" as 'test "$(cat ~/.local/state/theme/name)" = catppuccin && test -L ~/.config/helix/themes/current.toml'
        if [ "$profile" = desktop ]; then
            # cosmic-settings reads the file of a light and of a dark theme, and switches.
            check "COSMIC takes a light and a dark theme" as 'for t in catppuccin-latte tokyo-night; do
                    err=$(~/.local/bin/theme "$t" 2>&1 >/dev/null); [ -z "$err" ] || { echo "$err"; exit 1; }
                    mode=$(cat ~/.config/cosmic/com.system76.CosmicTheme.Mode/v1/is_dark)
                    [ "$mode" = "$([ "$t" = tokyo-night ] && echo true || echo false)" ] || { echo "$t: is_dark is $mode"; exit 1; }
                done; ~/.local/bin/theme catppuccin >/dev/null'
        fi
    fi
}

case ${1:-} in
    '') quick ;;
    wsl|desktop) container "$@" ;;
    all) quick; container wsl; container desktop ;;
    --inside) shift; inside "$@" ;;
    -h|--help) sed -n '2,15p' "$0" | cut -c3-; exit ;;
    *) echo "test.sh: what is '$1'? (see --help)" >&2; exit 2 ;;
esac
if [ "$fails" != 0 ]; then echo "${red}$fails failed${off}"; exit 1; fi
