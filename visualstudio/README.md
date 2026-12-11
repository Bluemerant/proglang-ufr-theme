# ProgLang UFR Theme for Visual Studio

Native colour themes for Visual Studio, generated from the same ProgLang / Uni
Freiburg palette as the Neovim, VS Code and JetBrains themes.

Themes:

- Uni Light
- Uni Very Light
- Uni Dark
- Uni Blue
- Uni Sand
- Uni Pink
- Uni Green Light
- Uni Green Dark

Visual Studio does not load VS Code colour-theme extensions. These themes are
compiled `.pkgdef` files and are packaged as a Visual Studio extension (VSIX).

## Install

Build the VSIX:

```sh
sh scripts/package-visualstudio.sh
```

Then either double-click `dist/proglang-ufr-theme-visualstudio-0.1.0.vsix` or use
**Extensions → Manage Extensions → Install from VSIX…** in Visual Studio.
Restart the IDE and choose a theme under **Tools → Theme**.

The package supports Visual Studio 2022 (17.0 and later, x64 and Arm64) and
Visual Studio 2026.

## Regenerate

The base themes are produced with Microsoft's
[Theme Converter](https://github.com/microsoft/theme-converter-for-vs), pinned to
a known commit, and then post-processed by `scripts/generate-visualstudio.py`:

- stable, deterministic theme GUIDs;
- readable display names;
- Visual Studio 2026 semantic shell categories (`Shell`, `ShellInternal` and
  `Environment`) with the ProgLang palette.

```sh
sh scripts/generate-visualstudio.sh
```

This needs the .NET SDK and network access to clone the converter. The generated
`pkgdef/` files are committed, so packaging the VSIX does not need either.

## Files

- `pkgdef/` — generated native themes, one `.pkgdef` per theme.
- `version` — package version, also used by the build workflow and manifest.
- `../scripts/visualstudio_lib.py` — pkgdef reader/writer and colour helpers.
- `../scripts/check-visualstudio.py` — structure and contrast checks.

## Attribution

The conversion is based on Microsoft's Theme Converter (MIT). The ProgLang
palette, shell-token mapping and generated themes are original to this
repository. The theme is unofficial and is not affiliated with or endorsed by
the University of Freiburg.
