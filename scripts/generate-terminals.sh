#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
mkdir -p terminals
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-terminals.lua "$PWD/terminals"