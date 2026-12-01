#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
mkdir -p vscode/themes
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-vscode.lua "$PWD/vscode/themes"