# Terminal colour schemes

Generated from the same palette as the Neovim and VS Code themes, in four
variants: **Uni Light**, **Uni Dark**, **Uni Very Light**, **Uni Very Dark**.

Do not edit these files by hand — regenerate them from the repository root:

```sh
scripts/generate-terminals.sh
```

## Alacritty

Copy `alacritty/<scheme>.toml`, or import it from your `alacritty.toml`:

```toml
[general]
import = ["~/.config/alacritty/unidark.toml"]
```

## Kitty

Copy `kitty/<scheme>.conf` into `~/.config/kitty/` and add this to `kitty.conf`:

```conf
include unidark.conf
```

## WezTerm

Copy `wezterm/<scheme>.lua` and merge the returned table into your config:

```lua
local colors = dofile(wezterm.config_dir .. "/unidark.lua")
config.colors = colors
```

## Ghostty

Copy `ghostty/<scheme>.conf` to `~/.config/ghostty/themes/` and add:

```conf
config-file = ~/.config/ghostty/themes/unidark.conf
```

### Theme picker

`ghostty/theme-picker` is an interactive picker for Ghostty's dark/light theme
slots. It previews the background, foreground and 16 ANSI colours, updates
`~/.config/ghostty/config`, and keeps a `.bak` of the previous config.

Install it as `ghostty-theme`:

```sh
ln -s "$PWD/terminals/ghostty/theme-picker" ~/.local/bin/ghostty-theme
```

Use it:

```sh
ghostty-theme                       # picker (uses fzf when available)
ghostty-theme dark proglang-dark    # set just the dark slot
ghostty-theme light proglang-light  # set just the light slot
ghostty-theme single "12-bit Rainbow"
ghostty-theme --list dark
ghostty-theme --current
```

Reload Ghostty with **Cmd+Shift+,** after changing a theme.

## iTerm2

**Preferences → Profiles → Colors → Color Presets → Import**, then choose
`iterm2/<scheme>.itermcolors`.

## Windows Terminal

Add the object from `windows-terminal/<scheme>.json` to the `schemes` array in
`settings.json`, then select it in your profile.

## Xresources

```sh
xrdb -merge xresources/unidark.Xresources
```

## Konsole

Copy `konsole/<scheme>.colorscheme` to `~/.local/share/konsole/` and select it
in the profile's colour scheme.

## oh-my-zsh

Copy `oh-my-zsh/proglang.zsh-theme` to
`${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/themes/` and set:

```zsh
ZSH_THEME="proglang"
```

The prompt uses ANSI colours, so it matches whichever Uni terminal scheme is
active.

For Ghostty, or any terminal where you want fixed 24-bit Uni colours instead of
ANSI, copy `oh-my-zsh/proglang-ghostty.zsh-theme` as well and use:

```zsh
ZSH_THEME="proglang-ghostty"
```

This variant chooses Uni Dark or Uni Light from the macOS appearance (or
`COLORFGBG` on other platforms). Force one with:

```zsh
export PROGLANG_GHOSTTY_MODE=dark   # or light
```

It keeps the same prompt layout as `proglang`, but uses explicit palette colours
instead of terminal ANSI colours.

