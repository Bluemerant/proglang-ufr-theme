# Chrome themes

Eight Chrome themes generated from the same palette as the Neovim, VS Code and
terminal themes:

- **Uni Light** / **Uni Light (Outlined)**
- **Uni Dark** / **Uni Dark (Outlined)**
- **Uni Very Light** / **Uni Very Light (Outlined)**
- **Uni Very Dark** / **Uni Very Dark (Outlined)**

The **Outlined** variants use Uni green for the tab separator, active tab text,
toolbar icons, toolbar text and New Tab links/headers, plus a green border on
the extension icon. The base variants keep the normal palette.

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

Requires `magick` (ImageMagick) for the icons and `jq` for pretty manifests.
