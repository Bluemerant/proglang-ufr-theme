# proglang-ufr-theme

[![CI](https://github.com/Bluemerant/proglang-ufr-theme/actions/workflows/ci.yml/badge.svg)](https://github.com/Bluemerant/proglang-ufr-theme/actions/workflows/ci.yml)

Uni Freiburg colourschemes for Neovim, plus an optional full-screen dashboard
with a progλang logo.

The repo ships two independent modules:

- **`proglang_colors`** — four colourschemes: `unidark`, `unilight`,
  `univerydark`, `univerylight`
- **`proglang_dashboard`** — a dashboard buffer with an optional image logo

Either works without the other. A colourscheme-only setup never initialises the
dashboard.

> **Unofficial.** Not affiliated with or endorsed by the University of Freiburg.
> The palette follows the university's corporate design colours and the ProgLang
> site's CSS. The logo URLs point at `proglang.github.io`; no artwork is bundled
> in this repository. Check the site's terms before reusing the logo.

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
enable lazy.nvim's dev mode. The example uses lazy's default `~/projects`; any
directory works.

```sh
git clone https://github.com/Bluemerant/proglang-ufr-theme.git ~/projects/proglang-ufr-theme
```

```lua
require("lazy").setup(spec, {
    dev = { path = "~/projects" }, -- or your own checkout directory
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
- Remote SVGs are downloaded once to `stdpath("cache")` and rasterised to PNG
  at the display resolution (`rsvg-convert` preferred, ImageMagick fallback;
  then the SVG, then a text wordmark)
- Sizing adapts to the window; restores window options when you leave
- Picker auto-detects Snacks → Telescope → `vim.ui`

Requirements: Neovim 0.10+. Optional: `3rd/image.nvim` plus a Kitty-graphics
terminal for the image; `curl` and `rsvg-convert` (or ImageMagick) for URL
logos.

### Dashboard options

```lua
{
    subtitle = "",
    auto_open = true,
    logo = {
        light = "https://proglang.github.io/img/proglang-logo-light.svg",
        dark = "https://proglang.github.io/img/proglang-logo-dark.svg",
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
`false` to disable the image.

Theme and colour providers:

```lua
dashboard = {
    theme = function()
        local light = vim.o.background == "light"
        return {
            background = vim.o.background,
            name = vim.g.colors_name or "default",
            mode_text = light and "macOS light" or "macOS dark",
            dark = "unidark",
            light = "solarized",
        }
    end,
    colors = function()
        return require("proglang_colors").get(vim.g.colors_name or "")
    end,
}
```

Commands: `:Dashboard`. Default keys: `r` recent, `f` files, `g` grep,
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
        dashboard = {
            subtitle = "Programming Languages Group · University of Freiburg",
            theme = function()
                return {
                    background = vim.o.background,
                    name = vim.g.colors_name or "default",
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

## Development

```sh
stylua --check lua colors
sh scripts/test.sh
```

CI runs both on Neovim stable and nightly.

## License

MIT for the code. See `LICENSE`.