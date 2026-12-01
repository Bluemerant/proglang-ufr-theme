#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."

./scripts/generate-chrome.sh

for dir in chrome/*/; do
    dir=${dir%/}
    jq -e '.manifest_version == 3 and .name and .version and .theme.colors.frame and .theme.colors.toolbar and .theme.colors.tab_text' "$dir/manifest.json" >/dev/null
done

mkdir -p dist/chrome
for dir in chrome/*/; do
    dir=${dir%/}
    name=$(basename "$dir")
    rm -f "dist/chrome/$name.zip"
    (cd "$dir" && zip -qr "../../dist/chrome/$name.zip" .)
    echo "packaged dist/chrome/$name.zip"
done

ls -lh dist/chrome