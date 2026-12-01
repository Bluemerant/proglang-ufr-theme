# ProgLang UFR Theme for VS Code

The same Uni Freiburg colourschemes as the Neovim plugin, packaged as a VS Code
extension. Every base theme has an **Outlined** variant whose navigation and UI
borders (title bar, activity bar, command center, sidebar, editor group, tabs,
panel, status bar, menus, notifications, inputs, popups, terminal, focus rings)
use Uni green:

- **Uni Dark** (`unidark`) / **Uni Dark (Outlined)** (`unidark-outlined`)
- **Uni Light** (`unilight`) / **Uni Light (Outlined)** (`unilight-outlined`)
- **Uni Very Dark** (`univerydark`) / **Uni Very Dark (Outlined)** (`univerydark-outlined`)
- **Uni Very Light** (`univerylight`) / **Uni Very Light (Outlined)** (`univerylight-outlined`)

The theme JSON is generated from `lua/proglang_colors/init.lua`, so the VS Code
and Neovim palettes stay in sync.

> **Unofficial.** Not affiliated with or endorsed by the University of Freiburg.
> The palette follows the university's corporate design colours and the ProgLang
> site's CSS.

## Install locally

```sh
cd vscode
npx @vscode/vsce package
code --install-extension proglang-ufr-theme-0.1.0.vsix
```

Then pick a theme with **Preferences: Color Theme** (`Ctrl/Cmd+K Ctrl/Cmd+T`).

## Regenerate after a palette change

From the repository root:

```sh
scripts/generate-vscode.sh
```

This rewrites `vscode/themes/*.json` from the Neovim palette (uses `jq` for
pretty, sorted JSON when available).

## License

MIT for the code. The artwork and university branding remain the property of
their respective owners.
