#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."

sh scripts/test.sh

version=$(cat visualstudio/version)
out="dist/proglang-ufr-theme-visualstudio-${version}.vsix"

python3 scripts/package-visualstudio.py
python3 scripts/check-visualstudio.py --vsix "$out"

if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$out"
else
    shasum -a 256 "$out"
fi
