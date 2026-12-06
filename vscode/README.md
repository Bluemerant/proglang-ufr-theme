# ProgLang UFR Theme for VS Code

![progλang](icon.png)

Uni Freiburg colourschemes for VS Code, using the official university palette:

- **Uni Light** (`unilight`) / **Uni Light (Outlined)** (`unilight-outlined`)
- **Uni Very Light** (`univerylight`) / **Uni Very Light (Outlined)** (`univerylight-outlined`)
- **Uni Dark** (`unidark`) / **Uni Dark (Outlined)** (`unidark-outlined`) — the recovered very-dark theme based on Uni black
- **Uni Blue** (`uniblue`) / **Uni Blue (Outlined)** (`uniblue-outlined`) — the former blue Uni Dark, now with more Uni green in selections and actions
- **Uni Sand** (`unisand`) — uniform Uni sand backgrounds, Solarized-style
- **Uni Pink** (`unipink`) — white editor and file picker with Rosa accents
- **Uni Green Light** (`unigreenlight`) — soft Grün 20 background with green/blue code and rosa highlights
- **Uni Green Dark** (`unigreendark`) — deep green surfaces with rosa and mint accents

Only the four original themes (Light, Very Light, Dark, Blue) have Outlined
variants. The Sand and Green themes intentionally do not.

The themes include language-specific TextMate tuning for **Python, Rust,
Haskell, Lean, LaTeX, Markdown and JSON**, plus semantic-token colours for
decorators, macros, regexp, type parameters and related modifiers. Every theme
passes the repository contrast audit for normal text (WCAG AA, 4.5:1).

The theme JSON is generated from `lua/proglang_colors/init.lua`, so the VS Code
and Neovim palettes stay in sync.

> **Unofficial.** Not affiliated with or endorsed by the University of Freiburg.
> The palette follows the university's corporate design colours and the ProgLang
> site's CSS.

## Install locally

```sh
cd vscode
npx @vscode/vsce package
code --install-extension proglang-ufr-theme-0.8.0.vsix
```

Then pick a theme with **Preferences: Color Theme** (`Ctrl/Cmd+K Ctrl/Cmd+T`).

## Regenerate after a palette change

From the repository root:

```sh
scripts/generate-vscode.sh
```

This rewrites `vscode/themes/*.json` from the Neovim palette (uses `jq` for
pretty, sorted JSON when available).

## Building VSIX artifacts

`.github/workflows/build-vscode.yml` builds on `v*` tags and manual runs. It
runs the tests, packages the VSIX, creates a SHA-256 checksum, and uploads both
as a workflow artifact. It does not publish to any Marketplace.

```sh
git tag v0.8.0
git push origin v0.8.0
```

Download the artifact named `proglang-ufr-theme-0.8.0` from the workflow run.
The tag must match `vscode/package.json`.

## License

MIT for the code. The artwork and university branding remain the property of
their respective owners.
