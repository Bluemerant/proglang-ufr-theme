# tmux themes

Generated from the same ProgLang / Uni Freiburg palette as the Neovim, VS Code,
JetBrains, Visual Studio and terminal themes. The files only set tmux styles;
they do not replace your status-line content or layout.

Schemes:

| File | Name |
|---|---|
| `univerylight.conf` | Uni Very Light |
| `unilight.conf` | Uni Light |
| `unisand.conf` | Uni Sand |
| `unipink.conf` | Uni Pink |
| `unigreenlight.conf` | Uni Green Light |
| `univerydark.conf` | Uni Dark |
| `uniblue.conf` | Uni Blue |
| `unigreendark.conf` | Uni Green Dark |
| `unidark.conf` | Uni Dunkelblau (Neovim/terminal palette) |

## Install

Source the theme that matches your terminal/editor from `~/.tmux.conf`:

```tmux
source-file ~/path/to/proglang-ufr-theme/tmux/unidark.conf
```

Reload tmux:

```sh
tmux source-file ~/.tmux.conf
```

Use the matching terminal scheme from `terminals/` so the pane background and
the status bar agree.

### Images in Neovim

If you use image.nvim inside tmux (the ProgLang dashboard logo, inline images in
Markdown), tmux must pass Kitty graphics through to the outer terminal:

```tmux
set -g allow-passthrough on
```

and image.nvim should use Unicode placeholders:

```lua
require("image").setup({
    backend = "kitty",
    processor = "magick_cli",
    kitty_method = "unicode-placeholders",
})
```

Restart Neovim after enabling passthrough. `:checkhealth proglang_dashboard`
reports a warning if tmux is running without it.

## Automatic switching with `uni-theme`

On Linux, the desktop switcher links the active scheme to a fixed path. Add this
once to `~/.tmux.conf`:

```tmux
source-file ~/.config/proglang-ufr-theme/current/tmux.conf
```

Then `uni-theme <scheme>` updates the link and, if a tmux server is running,
reloads the theme immediately.

## Regenerate

```sh
scripts/generate-tmux.sh
```

The files are generated from `lua/proglang_colors/init.lua`; do not edit them
by hand. The checker validates both the structure and the text contrast:

```sh
python3 scripts/check-tmux.py
```
