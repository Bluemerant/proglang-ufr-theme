#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
mkdir -p omp/themes
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-omp.lua "$PWD/omp/themes"
