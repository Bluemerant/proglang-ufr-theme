#!/usr/bin/env sh
set -eu

# Colourschemes
for scheme in unilight unidark univerylight univerydark; do
    nvim --headless --clean \
        --cmd "set rtp+=$PWD" \
        -c "lua require('proglang_colors').setup({})" \
        -c "colorscheme $scheme" \
        -c "lua assert(vim.g.colors_name == '$scheme', 'failed to apply $scheme')" \
        -c q
done

# Theme switcher (temporary settings file)
theme_settings="$(mktemp)"
rm -f "$theme_settings"
nvim --headless --clean \
    --cmd "set rtp+=$PWD" \
    -c "lua require('proglang_theme').setup({ mode = 'dark', settings_path = '$theme_settings', notify = false })" \
    -c "lua assert(vim.g.colors_name == 'univerydark', 'dark slot did not apply')" \
    -c "lua require('proglang_theme').toggle()" \
    -c "lua assert(vim.g.colors_name == 'unilight', 'light slot did not apply')" \
    -c q
rm -f "$theme_settings"

# Dashboard (text fallback; image.nvim is not required)
nvim --headless --clean \
    --cmd "set rtp+=$PWD" \
    -c "lua require('proglang').setup({ dashboard = { auto_open = false, logo = false } })" \
    -c "lua assert(vim.fn.exists(':Dashboard') == 2, 'Dashboard command missing')" \
    -c "lua require('proglang_dashboard').open()" \
    -c "lua assert(vim.bo.filetype == 'dashboard', 'dashboard did not open')" \
    -c q

# VS Code themes
if command -v jq >/dev/null 2>&1; then
    for theme in vscode/themes/*.json; do
        jq -e '.type and .colors and .tokenColors' "$theme" >/dev/null
    done
    jq -e '.contributes.themes | length == 12' vscode/package.json >/dev/null
    jq -e '
        ([.contributes.themes[].label] | index("Uni Dark")) and
        ([.contributes.themes[].label] | index("Uni Dark (Outlined)")) and
        ([.contributes.themes[].label] | index("Uni Blue")) and
        ([.contributes.themes[].label] | index("Uni Blue (Outlined)")) and
        ([.contributes.themes[].label] | index("Uni Sand")) and
        ([.contributes.themes[].label] | index("Uni Pink")) and
        ([.contributes.themes[].label] | index("Uni Green Light")) and
        ([.contributes.themes[].label] | index("Uni Green Dark")) and
        (([.contributes.themes[].label] | index("Uni Very Dark")) | not) and
        (([.contributes.themes[].label] | index("Uni Light Blue")) | not) and
        ([.contributes.themes[].label | select(test("Uni (Sand|Pink|Green Light|Green Dark) \\(Outlined\\)"))] | length == 0)
    ' vscode/package.json >/dev/null
    jq -e '.main == "./extension.js" and (.contributes.colors | length == 2)' vscode/package.json >/dev/null
fi
if command -v python3 >/dev/null 2>&1; then
    python3 scripts/contrast-audit.py
fi
if command -v node >/dev/null 2>&1; then
    node --check vscode/extension.js
fi

# JetBrains themes
python3 - <<'PY'
import glob
import json
import xml.etree.ElementTree as ET

themes = sorted(glob.glob("jetbrains/src/main/resources/themes/*.theme.json"))
schemes = sorted(glob.glob("jetbrains/src/main/resources/colors/*.xml"))
assert len(themes) == 8, themes
assert len(schemes) == 8, schemes
for path in themes:
    theme = json.load(open(path))
    assert theme.get("name") and theme.get("editorScheme"), path
    assert theme.get("colors") and theme.get("ui"), path
for path in schemes:
    scheme = ET.parse(path).getroot()
    assert scheme.get("name"), path
    assert scheme.find("colors") is not None, path
    assert scheme.find("attributes") is not None, path
assert "themeProvider" in open("jetbrains/src/main/resources/META-INF/plugin.xml").read()
PY

# Visual Studio themes
python3 scripts/check-visualstudio.py

# tmux themes
if command -v tmux >/dev/null 2>&1; then
    tmux_socket="proglang-tmux-test-$$"
    tmux_cleanup() {
        tmux -L "$tmux_socket" kill-server 2>/dev/null || true
    }
    trap tmux_cleanup EXIT
    TERM="${TERM:-xterm-256color}" tmux -L "$tmux_socket" -f /dev/null new-session -d
    for theme in tmux/*.conf; do
        if ! tmux_output=$(TERM="${TERM:-xterm-256color}" tmux -L "$tmux_socket" source-file "$theme" 2>&1); then
            echo "tmux failed to load $theme: $tmux_output" >&2
            exit 1
        fi
        if [ -n "$tmux_output" ]; then
            echo "tmux reported an error for $theme: $tmux_output" >&2
            exit 1
        fi
    done
    trap - EXIT
    tmux -L "$tmux_socket" kill-server
fi
python3 scripts/check-tmux.py

# Terminal themes
for scheme in unilight unidark univerylight univerydark uniblue unisand unipink unigreenlight unigreendark; do
    for path in \
        "terminals/alacritty/$scheme.toml" \
        "terminals/kitty/$scheme.conf" \
        "terminals/wezterm/$scheme.lua" \
        "terminals/ghostty/$scheme.conf" \
        "terminals/iterm2/$scheme.itermcolors" \
        "terminals/windows-terminal/$scheme.json" \
        "terminals/xresources/$scheme.Xresources" \
        "terminals/konsole/$scheme.colorscheme"; do
        test -f "$path" || { echo "missing $path"; exit 1; }
    done
done
test -f terminals/oh-my-zsh/proglang.zsh-theme
test -f terminals/oh-my-zsh/proglang-ghostty.zsh-theme
bash -n terminals/ghostty/theme-picker
if command -v zsh >/dev/null 2>&1; then
    zsh -n terminals/oh-my-zsh/proglang-ghostty.zsh-theme
    for mode in dark light; do
        user_color=$(PROGLANG_GHOSTTY_MODE=$mode zsh -fc \
            'source terminals/oh-my-zsh/proglang-ghostty.zsh-theme; print -r -- $_pg_user')
        case "$mode:$user_color" in
            dark:#00a082 | light:#005f4d) ;;
            *)
                echo "unexpected $mode Ghostty prompt colour: $user_color" >&2
                exit 1
                ;;
        esac
    done
fi
python3 scripts/check-zsh-theme.py
python3 - <<'PY'
import glob, json, plistlib, tomllib

for f in glob.glob("terminals/alacritty/*.toml"):
    tomllib.load(open(f, "rb"))
for f in glob.glob("terminals/windows-terminal/*.json"):
    json.load(open(f))
for f in glob.glob("terminals/iterm2/*.itermcolors"):
    plistlib.load(open(f, "rb"))
PY

# Chrome themes
for dir in chrome/*/; do
    dir=${dir%/}
    jq -e '.manifest_version == 3 and .name and .version and .theme.colors.frame and .theme.colors.toolbar and .theme.colors.tab_text and .theme.colors.ntp_background' "$dir/manifest.json" >/dev/null
    for size in 16 32 48 128; do
        test -f "$dir/icons/$size.png" || { echo "missing $dir/icons/$size.png"; exit 1; }
    done
done

# Linux desktop themes (the VS Code set)
desktop_schemes="univerylight unilight unisand unipink unigreenlight univerydark uniblue unigreendark"
test "$(ls desktop/i3 | wc -l)" -eq 8 || { echo "unexpected desktop/i3 files"; exit 1; }
for scheme in $desktop_schemes; do
    for path in \
        "desktop/i3/$scheme.conf" \
        "desktop/rofi/$scheme.rasi" \
        "desktop/dunst/$scheme.conf" \
        "desktop/fish/$scheme.fish" \
        "desktop/gtk/$scheme/gtk-3.0/gtk.css" \
        "desktop/gtk/$scheme/index.theme" \
        "desktop/firefox/$scheme.css" \
        "desktop/thunderbird/$scheme.css"; do
        test -f "$path" || { echo "missing $path"; exit 1; }
    done
    grep -q "^\[$scheme\]" desktop/spicetify/Uni/color.ini || { echo "missing Spicetify scheme $scheme"; exit 1; }
done
test -f desktop/spicetify/Uni/user.css
if grep -rqE '#[0-9a-fA-F]{8}\b' desktop/i3 desktop/rofi desktop/dunst desktop/spicetify; then
    echo "translucent colour in an i3/rofi/dunst/Spicetify file"; exit 1
fi
bash -n desktop/uni-theme
test "$(desktop/uni-theme list | wc -l)" -eq 8
for alias in light very-light sand pink green-light dark blue green-dark; do
    desktop/uni-theme list | grep -q "^$(desktop/uni-theme --resolve "$alias") " || { echo "uni-theme: $alias does not resolve"; exit 1; }
done
desktop/uni-theme list | grep -q "^univerydark *Uni Dark$" || { echo "uni-theme: Uni Dark label"; exit 1; }
if command -v fish >/dev/null 2>&1; then
    for f in desktop/fish/*.fish; do fish -n "$f"; done
fi

# OpenCode themes
python3 - <<'PY'
import glob, json

files = glob.glob("opencode/themes/*.json")
assert len(files) == 4, files
for f in files:
    theme = json.load(open(f))
    assert theme.get("$schema") and theme.get("base") and (theme.get("dark") or theme.get("light")), f
PY

# OMP themes
python3 scripts/check-omp.py

echo "proglang-ufr-theme: colourschemes, theme switcher, dashboard, VS Code, Visual Studio, tmux, terminal, desktop, OpenCode and OMP themes OK"