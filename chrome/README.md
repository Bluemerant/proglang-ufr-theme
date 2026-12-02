# Chrome themes

Eight Chrome themes generated from the same palette as the Neovim, VS Code and
terminal themes:

- **Uni Light** / **Uni Light (Outlined)**
- **Uni Dark** / **Uni Dark (Outlined)**
- **Uni Very Light** / **Uni Very Light (Outlined)**
- **Uni Very Dark** / **Uni Very Dark (Outlined)**

All eight themes have the active tab lifted onto the toolbar colour, a distinct
omnibox surface and a soft, dotted New Tab background. Light themes use a
Uni-blue tab strip; dark themes use a strip darker than the page. Green is the
accent throughout: even the base variants use Uni green for toolbar icons and
the New Tab heading.

The **Outlined** variants push the green further — active tab text, toolbar text
and New Tab links/headers are green too, and the extension icon gets a green
border.

Chrome has a small, fixed theme API: it cannot draw tab borders or custom
toolbar widgets, and it ignores the old tab-separator and New Tab section
colours. The themes therefore build depth the way the VS Code theme does — a
blue strip on light themes and a darker strip on dark themes, the active tab on
the toolbar colour, and a separate elevated omnibox surface — rather than with
outlines.

Chrome custom themes are static — there is no automatic system light/dark
switch. Install the light or dark theme you want, and switch by loading the
other one.

## Load unpacked (local)

1. Open `chrome://extensions`.
2. Enable **Developer mode**.
3. **Load unpacked** and select one of:
   - `chrome/unidark` / `chrome/unidark-outlined`
   - `chrome/unilight` / `chrome/unilight-outlined`
   - `chrome/univerydark` / `chrome/univerydark-outlined`
   - `chrome/univerylight` / `chrome/univerylight-outlined`

Chrome reads `manifest.json` and applies the theme immediately.

## Package for the Chrome Web Store

```sh
scripts/package-chrome.sh
```

This writes one ZIP per theme to `dist/chrome/`. The Chrome Web Store takes one
theme per extension item, so upload each ZIP separately.

## Regenerate

```sh
scripts/generate-chrome.sh
```

Requires `magick` (ImageMagick) for the icons and New Tab backgrounds and `jq`
for pretty manifests.
