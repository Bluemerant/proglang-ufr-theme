#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."

python3 scripts/generate-jetbrains.py

rm -rf jetbrains/build
mkdir -p jetbrains/build dist
cp -R jetbrains/src/main/resources/. jetbrains/build/

out="dist/proglang-ufr-theme-jetbrains-0.1.0.zip"
rm -f "$out"
(
    cd jetbrains/build
    zip -qr "../../$out" .
)

printf 'packaged %s\n' "$out"
