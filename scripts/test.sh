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

# Dashboard (text fallback; image.nvim is not required)
nvim --headless --clean \
    --cmd "set rtp+=$PWD" \
    -c "lua require('proglang').setup({ dashboard = { auto_open = false, logo = false } })" \
    -c "lua assert(vim.fn.exists(':Dashboard') == 2, 'Dashboard command missing')" \
    -c "lua require('proglang_dashboard').open()" \
    -c "lua assert(vim.bo.filetype == 'dashboard', 'dashboard did not open')" \
    -c q

echo "proglang-ufr-theme: colourschemes and dashboard OK"