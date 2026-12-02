#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
mkdir -p desktop
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-desktop.lua "$PWD/desktop"
