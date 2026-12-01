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
    jq -e '.contributes.themes | length == 4' vscode/package.json >/dev/null
fi

echo "proglang-ufr-theme: colourschemes, theme switcher, dashboard and VS Code themes OK"