# ProgLang Uni Freiburg Themes for Visual Studio

Native colour themes for Visual Studio built from the official palette of the
University of Freiburg and the ProgLang group: Blau, Dunkelblau, Sand, Grün,
Rosa, Braun and Gelb.

These are compiled Visual Studio `.pkgdef` themes, not a VS Code colour-theme
extension, so they work in the Visual Studio IDE itself.

## Themes

- **Uni Light** — light sand/blue UI with a white editor
- **Uni Very Light** — white surfaces with blue accents
- **Uni Dark** — the very dark black Uni theme
- **Uni Blue** — deep blue surfaces with green selections
- **Uni Sand** — uniform sand backgrounds, Solarized-style
- **Uni Pink** — white editor and file picker with Rosa accents
- **Uni Green Light** — soft Grün 20 background with green/blue code
- **Uni Green Dark** — deep green surfaces with rosa and mint accents

## Install

1. Download the VSIX from the release page or the Marketplace.
2. Double-click the VSIX, or use **Extensions → Manage Extensions → Install
   from VSIX…** in Visual Studio.
3. Restart Visual Studio.
4. Open **Tools → Theme** and choose a ProgLang theme.

The package supports Visual Studio 2022 (17.0+, x64; 17.4+, Arm64) and Visual
Studio 2026. It includes the semantic `Shell`, `ShellInternal` and
`Environment` tokens used by the Visual Studio 2026 UI.

## Notes

- The colour mapping is generated from the matching VS Code themes, so VS Code
  and Visual Studio stay visually aligned.
- Text tokens are checked against WCAG AA (4.5:1) by the repository test suite.
- The theme is unofficial and is not affiliated with or endorsed by the
  University of Freiburg.

Source, issues and regeneration instructions:
<https://github.com/Bluemerant/proglang-ufr-theme>
