#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
mkdir -p chrome
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-chrome.lua "$PWD/chrome"