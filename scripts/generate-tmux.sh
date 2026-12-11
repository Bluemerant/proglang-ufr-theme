#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
mkdir -p tmux
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-tmux.lua "$PWD/tmux"
