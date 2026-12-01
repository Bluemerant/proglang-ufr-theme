#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."

sh scripts/test.sh

version=$(jq -r .version vscode/package.json)
out="dist/proglang-ufr-theme-${version}.vsix"

mkdir -p dist
rm -f "$out"

cd vscode
npx --yes @vscode/vsce@3 package --out "../${out}"
cd ..

if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$out"
else
    shasum -a 256 "$out"
fi