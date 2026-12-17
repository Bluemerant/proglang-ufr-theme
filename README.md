# proglang-ufr-theme

[![CI](https://github.com/Bluemerant/proglang-ufr-theme/actions/workflows/ci.yml/badge.svg)](https://github.com/Bluemerant/proglang-ufr-theme/actions/workflows/ci.yml)

Uni Freiburg colourschemes for Neovim, VS Code, Visual Studio, Chrome, terminals,
tmux, OpenCode, OMP and the Linux desktop (i3, rofi, dunst, fish, GTK, Spotify,
Firefox, Thunderbird), plus an optional full-screen dashboard with a progλang
logo.

The repo ships three independent modules:

- **`proglang_colors`** — four colourschemes: `unidark`, `unilight`,
  `univerydark`, `univerylight`
- **`proglang_theme`** — light/dark switcher, OS appearance following, and a
  picker
- **`proglang_dashboard`** — a dashboard buffer with an optional image logo

Each works without the others. A colourscheme-only setup never initialises the
theme switcher or the dashboard.

> **Unofficial.** Not affiliated with or endorsed by the University of Freiburg.
> The palette follows the university's corporate design colours and the ProgLang
> site's CSS. The two logo PNGs in `img/` come from proglang.github.io so the
> dashboard works offline; check the site's terms before reusing the artwork.

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
    "Bluemerant/proglang-ufr-theme",
    lazy = false,
    priority = 1000,
    main = "proglang",
    opts = {},
    config = function(_, opts)
        require("proglang").setup(opts)
    end,
}
```

Colourscheme only (no aggregator needed):

```lua
{ "Bluemerant/proglang-ufr-theme", lazy = false, priority = 1000 }
```

then `:colorscheme unidark`.

For local development, clone the repo wherever you keep plugin checkouts and
enable lazy.nvim's dev mode. The example uses `~/dev/nvim`; any
directory works.

```sh
git clone https://github.com/Bluemerant/proglang-ufr-theme.git ~/dev/nvim/proglang-ufr-theme
```

```lua
require("lazy").setup(spec, {
    dev = { path = "~/dev/nvim" }, -- or your own checkout directory
})
```

Then mark the spec as a dev plugin:

```lua
{
    "Bluemerant/proglang-ufr-theme",
    dev = true,
    lazy = false,
    priority = 1000,
    main = "proglang",
}
```

---

## Colourschemes

| Scheme | Background |
|---|---|
| `unilight` | light |
| `unidark` | dark |
| `univerylight` | very light |
| `univerydark` | very dark |

```vim
:colorscheme unidark
:colorscheme univerylight
```

Includes treesitter, LSP, diagnostics, terminal ANSI colours, and matching
lualine themes (`theme = "auto"` picks them up).

### Options

```lua
require("proglang_colors").setup({
    transparent = false,      -- use the terminal background
    italic_comments = true,   -- italic comments
    terminal_colors = true,   -- set g:terminal_color_0..15
})
```

Call `setup()` before `:colorscheme`; it re-applies if one of the four schemes
is already active.

---

## Theme switcher

```lua
require("proglang_theme").setup({
    mode = "auto",          -- auto | dark | light
    dark = "univerydark",
    light = "unilight",
    interval = nil,         -- default: 1s on macOS, 5s elsewhere
    settings_path = nil,    -- default: stdpath("state")/proglang_theme.json
    notify = true,
})
```

Commands:

- `:ThemeToggle` — flip light/dark.
- `:ThemePick` — pick a proglang scheme, a theme for either slot, or the mode.
- `:ThemeMode` — pick `auto`, `dark` or `light`.
- `:ThemeStatus` — report the current theme.

In `auto` mode it follows the OS appearance: macOS via CoreFoundation (with a
`defaults` fallback), GNOME via `gsettings`, KDE via `kreadconfig5/6`, and
Windows via the registry. Settings are persisted as JSON. The picker uses
Telescope with live preview when available, otherwise `vim.ui.select`.

Run `:checkhealth proglang_theme` to see the active settings and detected
appearance.

---

## Dashboard

```lua
opts = {
    subtitle = "Programming Languages Group · University of Freiburg",
    dashboard = {
        extra_menu = {
            { key = "t", desc = "Toggle Light / Dark", run = function() ... end },
        },
    },
}
```

Features:

- Buffer-local single-key menu (files, recent, grep, config, sessions, lazy)
- Auto-opens on an empty buffer; `:Dashboard` opens it any time
- Optional light/dark logo variants, chosen from `vim.o.background`
- Bundled light/dark PNGs by default (no network or SVG rasteriser needed);
  `logo` can still be an `http(s)` URL, which is downloaded once to
  `stdpath("cache")` and rasterised (`rsvg-convert` preferred, ImageMagick
  fallback)
- Sizing adapts to the window; restores window options when you leave
- Picker auto-detects Snacks → Telescope → `vim.ui`

### Requirements

- Neovim 0.10+
- The default logos are bundled in `img/`, so no download or SVG rasteriser is
  needed.
- Optional, for the image logo:
  - [`3rd/image.nvim`](https://github.com/3rd/image.nvim)
  - a Kitty-graphics terminal (Ghostty, Kitty, WezTerm)
  - ImageMagick (image.nvim's `magick_cli` processor)
- Without these the dashboard still works and shows the `progλang` text wordmark.

```lua
{
    "3rd/image.nvim",
    build = false,
    opts = {
        backend = "kitty",
        processor = "magick_cli",
        -- Better compatibility in tmux and Ghostty.
        kitty_method = "unicode-placeholders",
    },
}
```

Inside tmux, images also need passthrough enabled:

```tmux
set -g allow-passthrough on
```

Restart Neovim after changing this. `:checkhealth proglang_dashboard` warns if
tmux is running without passthrough.

Only if you override `logo` with an `http(s)` URL do you also need `curl` and
`rsvg-convert` (or ImageMagick) to fetch and rasterise the SVGs:

| OS | Install (URL logos only) |
|---|---|
| macOS | `brew install librsvg imagemagick` |
| Debian/Ubuntu | `sudo apt install librsvg2-bin imagemagick` |
| Fedora | `sudo dnf install librsvg2-tools ImageMagick` |
| Arch | `sudo pacman -S librsvg imagemagick` |
| Windows | `winget install ImageMagick.ImageMagick` (librsvg via MSYS2 for `rsvg-convert`) |

Run `:checkhealth proglang_dashboard` (or `:checkhealth proglang`) to see what
is missing. `:DashboardClearCache` removes downloaded/rasterised URL logos.

### Dashboard options

```lua
{
    subtitle = "",
    auto_open = true,
    logo = {
        light = "img/proglang-logo-light@2x.png",
        dark = "img/proglang-logo-dark@2x.png",
    },
    logo_aspect = 944 / 483,
    logo_max_width = 52,
    footer = nil,   -- function() -> string, or false
    theme = nil,    -- function() -> { background, name, mode_text, dark, light }
    colors = nil,   -- function() -> { fg, heading, muted, subtle, accent }
    hint = nil,     -- string; defaults to the extra_menu keys
    picker = "auto", -- "auto" | "snacks" | "telescope" | { kind = function }
    menu = nil,      -- full override: { { key, desc, run }, ... }
    extra_menu = nil,
}
```

`logo` accepts a local path, a runtime-path relative path, an `http(s)` URL, or
`false` to disable the image. Local SVG files work too: image.nvim rasterises
them with ImageMagick. Remote SVGs are downloaded, rasterised and cached by the
dashboard itself.

Theme and colour providers:

```lua
dashboard = {
    theme = function()
        local current = require("proglang_theme").current()
        return {
            background = current.background,
            name = current.name,
            mode_text = current.mode_text,
            dark = current.dark,
            light = current.light,
        }
    end,
    colors = function()
        local ok, colors = pcall(require, "proglang_colors")
        return ok and colors.get(vim.g.colors_name or "") or nil
    end,
}
```

Commands: `:Dashboard`, `:DashboardClearCache`. Default keys: `r` recent, `f` files, `g` grep,
`c` config, `n` new buffer, `s` session, `l`/`x` lazy, `q` quit.

---

## Full example

```lua
{
    "Bluemerant/proglang-ufr-theme",
    lazy = false,
    priority = 1000,
    main = "proglang",
    opts = {
        colors = { transparent = false },
        theme = { mode = "dark" },
        dashboard = {
            subtitle = "Programming Languages Group · University of Freiburg",
            theme = function()
                local current = require("proglang_theme").current()
                return {
                    background = current.background,
                    name = current.name,
                    mode_text = current.mode_text,
                    dark = current.dark,
                    light = current.light,
                }
            end,
            colors = function()
                local ok, colors = pcall(require, "proglang_colors")
                return ok and colors.get(vim.g.colors_name or "") or nil
            end,
        },
    },
    config = function(_, opts)
        require("proglang").setup(opts)
    end,
}
```

## VS Code

`vscode/` is a VS Code extension with the Uni palette:

- **Uni Light** / **Uni Light (Outlined)**
- **Uni Very Light** / **Uni Very Light (Outlined)**
- **Uni Dark** / **Uni Dark (Outlined)** — the recovered very-dark theme (Uni black)
- **Uni Blue** / **Uni Blue (Outlined)** — the former blue Uni Dark, now with more Uni green
- **Uni Sand** — uniform sand backgrounds, Solarized-style
- **Uni Pink** — white editor and file picker with Rosa accents
- **Uni Green Light** — soft Grün 20 background with green/blue code and rosa highlights
- **Uni Green Dark** — deep green surfaces with rosa and mint accents

Only the four original themes (Light, Very Light, Dark, Blue) have Outlined
variants. Sand and Green intentionally do not. The theme JSON is generated from
the Neovim palette, so both stay in sync:

The themes also include language-specific TextMate tuning for **Python, Rust,
Haskell, Lean, LaTeX, Markdown and JSON**, plus semantic-token colours for
decorators, macros, regexp, type parameters and related modifiers.

```sh
cd vscode
npx @vscode/vsce package
code --install-extension proglang-ufr-theme-0.8.1.vsix
```

Regenerate the theme JSON with:

```sh
scripts/generate-vscode.sh
```

### Building VSIX artifacts

`.github/workflows/build-vscode.yml` builds the extension on `v*` tags and on
manual runs. It runs the test suite, packages the VSIX, writes a SHA-256
checksum, and uploads both as a downloadable workflow artifact. It does **not**
publish to any Marketplace.

To build a release artifact:

```sh
git tag v0.8.1
git push origin v0.8.1
```

Then download `proglang-ufr-theme-0.8.1` from the workflow run’s **Artifacts**
section. The tag must match `vscode/package.json`.

You can also run it manually from **Actions → build-vscode → Run workflow**.

## Visual Studio

`visualstudio/` contains a native Visual Studio extension (VSIX) with the same
eight themes:

- Uni Light
- Uni Very Light
- Uni Dark
- Uni Blue
- Uni Sand
- Uni Pink
- Uni Green Light
- Uni Green Dark

Visual Studio does not load VS Code themes, so these are compiled `.pkgdef`
themes rather than a repackaged VS Code extension. The themes target Visual
Studio 2022 (17.0+) and Visual Studio 2026; the latter's semantic `Shell`,
`ShellInternal` and `Environment` tokens are generated from the same palette.

Build the installable VSIX with:

```sh
sh scripts/package-visualstudio.sh
```

Then install `dist/proglang-ufr-theme-visualstudio-0.1.1.vsix` by double-clicking
it, or via **Extensions → Manage Extensions → Install from VSIX…**. Restart
Visual Studio and choose the theme under **Tools → Theme**.

Regenerate the `.pkgdef` files after changing the palette or the VS Code themes:

```sh
sh scripts/generate-visualstudio.sh
```

This builds Microsoft's pinned
[Theme Converter](https://github.com/microsoft/theme-converter-for-vs) and uses
it to convert the VS Code JSON themes. Regeneration needs the .NET SDK; the
generated `.pkgdef` files are committed, so building the VSIX itself does not.
See `visualstudio/README.md` for details.

### Building the Visual Studio VSIX

`.github/workflows/build-visualstudio.yml` builds the VSIX on
`visualstudio-v*` tags and on manual runs, writes a SHA-256 checksum, and
uploads both as a workflow artifact. The tag must match
`visualstudio/version`.

The VSIX is marketplace-ready. `visualstudio/vs-publish.json` contains the
listing metadata; see `visualstudio/README.md` for the upload steps. The
publisher id in that file and in the VSIX manifest is currently `Bluemerant`.

## JetBrains IDEs

`jetbrains/` contains a native JetBrains plugin with eight full UI themes and
matching editor colour schemes: Uni Light, Uni Very Light, Uni Dark, Uni Blue,
Uni Sand, Uni Pink, Uni Green Light and Uni Green Dark.

It is **not** a VSIX/VS Code theme; JetBrains uses `.theme.json` UI themes and
editor scheme XML. Build the installable plugin ZIP with:

```sh
sh scripts/package-jetbrains.sh
```

Then install `dist/proglang-ufr-theme-jetbrains-0.1.0.zip` via
**Settings → Plugins → Install Plugin from Disk**. See `jetbrains/README.md`.

## Terminal themes

`terminals/` contains generated schemes for Alacritty, Kitty, WezTerm, Ghostty,
iTerm2, Windows Terminal, Xresources and Konsole, plus two oh-my-zsh prompts:
`proglang` (ANSI, follows any terminal theme) and `proglang-ghostty` (fixed
24-bit Uni colours, auto Dark/Light). See `terminals/README.md` for install
steps. Regenerate with:

```sh
scripts/generate-terminals.sh
```

Ghostty users can also install the interactive picker:

```sh
ln -s "$PWD/terminals/ghostty/theme-picker" ~/.local/bin/ghostty-theme
ghostty-theme
```

## tmux

`tmux/` contains status-bar themes for all Uni schemes, generated from the same
palette. Source the matching file from `~/.tmux.conf`:

```tmux
source-file ~/path/to/proglang-ufr-theme/tmux/unidark.conf
```

On Linux, `uni-theme` links the active scheme to
`~/.config/proglang-ufr-theme/current/tmux.conf` and reloads a running tmux
server. See `tmux/README.md` for the full scheme list. Regenerate with:

```sh
scripts/generate-tmux.sh
```

## OpenCode

`opencode/themes/` contains the four OpenCode TUI themes. Copy them to
`~/.config/opencode/themes/` and select one with `/theme` (or the `theme` entry
in your config). See `opencode/README.md`.

## OMP

`omp/themes/` contains nine [oh-my-pi](https://github.com/can1357/oh-my-pi)
(OMP) TUI themes generated from the same palette: `unilight`, `unidark`,
`univerylight`, `univerydark`, `uniblue`, `unisand`, `unipink`,
`unigreenlight`, and `unigreendark`.

Copy them into OMP's custom themes directory and pick one with `/theme`, or set
the dark and light slots in `~/.omp/agent/config.yml`:

```sh
mkdir -p ~/.omp/agent/themes
cp omp/themes/*.json ~/.omp/agent/themes/
```

```yaml
theme:
  dark: univerydark
  light: unilight
```

OMP follows the terminal appearance and switches between the configured dark
and light slots. See `omp/README.md`. Regenerate with:

```sh
scripts/generate-omp.sh
```

## Chrome

`chrome/` contains eight Chrome themes: Uni Light, Uni Dark, Uni Very Light and
Uni Very Dark, plus an **Outlined** variant of each. Light themes use a Uni-blue
tab strip; dark themes use a strip darker than the page. All variants have the
active tab lifted onto the toolbar colour, green toolbar icons, a distinct
omnibox and a soft New Tab background. The outlined variants add green
tab/toolbar text and New Tab links.

### Use in Chrome

1. Open `chrome://extensions`.
2. Enable **Developer mode**.
3. Click **Load unpacked** and select one theme directory, for example
   `chrome/unidark`, `chrome/unilight`, or one of the `-outlined` variants.
   Select the folder that contains `manifest.json`; do not select a ZIP.
4. To switch between light and dark, load another theme directory. Chrome uses
   one theme at a time, so the new one replaces the previous theme.
5. To return to the default look, remove the theme from `chrome://extensions`.

Chrome reads `manifest.json` and applies the theme immediately. The static
themes are intentionally separate: there is no automatic system light/dark
switching.

### Package for the Chrome Web Store

```sh
scripts/package-chrome.sh
```

This writes one ZIP per theme to `dist/chrome/`. The ZIPs are only for Web Store
uploads; for local use, load the unpacked folders above. The Chrome Web Store
takes one theme per extension item, so upload each ZIP separately.

## Linux desktop

`desktop/` has i3, rofi, dunst, fish, GTK 3 (which Brave and Chrome follow in
their "GTK" theme mode), Spicetify (Spotify), Firefox and Thunderbird themes,
plus `desktop/uni-theme`, which switches all of them and the system light/dark
preference at once. See `desktop/README.md`. Regenerate with:

```sh
scripts/generate-desktop.sh
```

## Nix

Build the Neovim plugin and VS Code extension from the checkout:

```sh
nix build path:.#neovim path:.#vscode
nix flake check --all-systems --no-build path:.
```

Add the theme as an input to your own flake:

```nix
inputs.proglang-theme = {
  url = "github:Bluemerant/proglang-ufr-theme";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Use `proglang-theme.packages.${pkgs.stdenv.hostPlatform.system}.neovim` in
`programs.neovim.plugins` or the corresponding `vscode` package in your VS Code
profile's extension list. With `proglang-theme.overlays.default` in
`nixpkgs.overlays`, the same packages are available as
`pkgs.proglang-ufr-theme.neovim` and `pkgs.proglang-ufr-theme.vscode`.
The `themePaths` output exposes the existing files by app and variant, for
example `proglang-theme.themePaths.kitty.unilight`,
`proglang-theme.themePaths.tmux.unidark`,
`proglang-theme.themePaths.omp.unidark` or
`proglang-theme.themePaths.zsh` (ANSI prompt) or
`proglang-theme.themePaths.zshGhostty` (fixed Uni colours).

If you use Home Manager, pass the input to your home configuration and import
`homeManagerModules.default` or any individual module (`ghostty`, `kitty`,
`tmux`, `zsh`, `opencode`, `neovim`). Each integration is off by default:

```nix
{
  imports = [ proglang-theme.homeManagerModules.default ];

  proglang-ufr-theme = {
    ghostty = { enable = true; variant = "univerydark"; };
    kitty.enable = true;
    tmux.enable = true;
    zsh = { enable = true; ghostty = true; };
    opencode.enable = true;
    neovim = { enable = true; variant = "unilight"; };
  };
}
```

Ghostty, Kitty and tmux link all four themes into your XDG config directory.
Their Home Manager program modules select `unidark` by default. Set
`variant = null` to choose in your own config, for example `theme = unidark`
in Ghostty, `include proglang/unidark.conf` in Kitty, or your own `source-file`
line for tmux. Zsh sources the prompt through `programs.zsh.initContent`; set
`ghostty = true` for the explicit-colour Ghostty variant. OpenCode
exposes all themes in `/theme` by default, with an optional `variants` list to
limit the choices. Neovim adds the plugin to `programs.neovim.plugins` and
activates a colourscheme only if you set `variant`. Manage the applications
themselves as usual.

## Development

```sh
stylua --check lua colors
sh scripts/test.sh
```

CI runs both on Neovim stable and nightly.

## License

MIT for the code. See `LICENSE`.