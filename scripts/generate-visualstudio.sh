#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."

# Microsoft's converter has no released CLI build, so build a pinned commit.
# Regenerating needs the .NET SDK; the generated pkgdefs are committed, so this
# is only necessary when the source themes change.
converter_repo="https://github.com/microsoft/theme-converter-for-vs"
converter_commit="b9954d32cb8d45e47f02c4cf33c9bea827d68d14"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/proglang-ufr-theme/theme-converter-for-vs"

if ! command -v dotnet >/dev/null 2>&1; then
    echo "dotnet SDK is required to regenerate the Visual Studio themes" >&2
    exit 1
fi

if [ ! -d "$cache/.git" ]; then
    mkdir -p "$(dirname "$cache")"
    git clone --quiet "$converter_repo" "$cache"
fi

git -C "$cache" fetch --quiet origin "$converter_commit" || true
git -C "$cache" -c advice.detachedHead=false checkout --quiet "$converter_commit"

dotnet build "$cache/ThemeConverter/ThemeConverter/ThemeConverter.csproj" \
    -c Release -v quiet -p:CheckEolTargetFramework=false

input="$PWD/visualstudio/build/input"
converted="$PWD/visualstudio/build/converted"
rm -rf "$input" "$converted"
mkdir -p "$input" "$converted"

for theme in unilight univerylight unidark uniblue unisand unipink unigreenlight unigreendark; do
    cp "vscode/themes/$theme.json" "$input/"
done

converter_dir="$cache/ThemeConverter/ThemeConverter/bin/Release/net6.0"
(
    cd "$converter_dir"
    DOTNET_ROLL_FORWARD=Major dotnet ThemeConverter.dll \
        -i "$input" -o "$converted" >/dev/null
)

python3 scripts/generate-visualstudio.py --base "$converted"
python3 scripts/check-visualstudio.py
