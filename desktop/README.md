# Linux desktop themes

Generated from the same palette as the Neovim, VS Code and terminal themes
(`lua/proglang_colors/init.lua`), for the same schemes as the VS Code themes
(`M.desktop_order` there):

| Scheme | Name | | Scheme | Name |
|---|---|---|---|---|
| `univerylight` | Uni Very Light | | `univerydark` | Uni Dark |
| `unilight` | Uni Light | | `uniblue` | Uni Blue |
| `unisand` | Uni Sand | | `unigreendark` | Uni Green Dark |
| `unipink` | Uni Pink | | | |
| `unigreenlight` | Uni Green Light | | | |

Files:

| Path | App |
|---|---|
| `i3/<scheme>.conf` | i3 window colours, desktop background, `$uni_*` variables for your bar |
| `rofi/<scheme>.rasi` | rofi |
| `dunst/<scheme>.conf` | dunst (colours-only drop-in) |
| `fish/<scheme>.fish` | fish syntax highlighting and pager |
| `gtk/<scheme>/` | GTK 3 theme (Adwaita with Uni colours) |
| `spicetify/Uni/` | Spotify via [Spicetify](https://spicetify.app), all schemes |
| `firefox/<scheme>.css` | Firefox `userChrome.css` |
| `thunderbird/<scheme>.css` | Thunderbird `userChrome.css` |
| `uni-theme` | switches all of the above at once |

Regenerate after changing the palette:

```sh
scripts/generate-desktop.sh
```

The desktop background is the theme's `desktop_bg`. Translucent palette
colours (`#rrggbbaa`) are mixed onto the background, since i3, rofi, dunst and
Spicetify only take solid colours.

## Switching everything: `uni-theme`

```sh
ln -s "$PWD/desktop/uni-theme" ~/.local/bin/uni-theme
uni-theme install          # links GTK themes, Spicetify, dunst, fish
uni-theme list             # the schemes and their names
uni-theme sand             # or light, very-light, pink, green-light, dark, blue, green-dark, unisand, ...
```

`uni-theme <scheme>` links the scheme's files into
`~/.config/proglang-ufr-theme/current/`, so your configs point at fixed paths
and never need editing again. It also sets the system light/dark preference
(`gsettings … color-scheme`, so websites on "auto" and browsers on "Device"
follow) and the GTK theme, then reloads i3, dunst, Alacritty, tmux and fish, switches
VS Code to the theme of the same name and re-applies Spicetify. The scheme list
is read from `desktop/i3/`, so new schemes in `M.desktop_order` show up without
editing the script.

Add these once:

```text
# ~/.config/i3/config
include ~/.config/proglang-ufr-theme/current/i3.conf
include ~/.config/proglang-ufr-theme/current/i3-bar.conf

# ~/.config/rofi/config.rasi
@theme "~/.config/proglang-ufr-theme/current/rofi.rasi"

# ~/.config/alacritty/alacritty.toml
[general]
import = ["~/.config/proglang-ufr-theme/current/alacritty.toml"]

# ~/.tmux.conf
source-file ~/.config/proglang-ufr-theme/current/tmux.conf
```

### i3 bar

i3 cannot include part of a `bar {}` block, and it cannot use variables
defined in an included file. So put your bar block in
`~/.config/proglang-ufr-theme/i3-bar.conf`, using the `$uni_*` names, and
include the rendered copy in your i3 config:

```text
include ~/.config/proglang-ufr-theme/current/i3-bar.conf
```

`uni-theme` replaces the names with the active scheme's colours on every switch:

```text
bar {
    status_command i3status
    colors {
        background $uni_bg
        statusline $uni_fg
        separator  $uni_subtle
        focused_workspace  $uni_accent $uni_accent $uni_on_accent
        active_workspace   $uni_bg_sel $uni_bg_sel $uni_fg
        inactive_workspace $uni_bg     $uni_bg     $uni_muted
        urgent_workspace   $uni_urgent $uni_urgent $uni_on_accent
    }
}
```

### GTK and Chromium browsers

`gtk/<scheme>` is Adwaita with the Uni colours on top. Brave and Chrome can use
it for their own window: Settings → Appearance → Theme → **GTK** (and Mode →
**Device** so pages follow light/dark). Chrome theme extensions are static, so
this is the way to have the browser follow `uni-theme`.

Running apps pick up a new GTK theme on restart. With
[xsettingsd](https://github.com/derat/xsettingsd) installed, `uni-theme`
switches them live.

### Spotify

```sh
spicetify config current_theme Uni color_scheme univerydark
spicetify apply
```

Besides the colours, `user.css` replaces Spotify's cover-art-coloured header
fades (album, playlist and home pages) with a fade from the theme's header
colour into the page.

### Firefox and Thunderbird

Set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true`
(`about:config`, or Thunderbird's Config Editor), then create
`chrome/userChrome.css` in the profile folder:

```css
@import url("file:///home/YOU/.config/proglang-ufr-theme/current/firefox.css");
```

(`thunderbird.css` for Thunderbird.) Both read it at start-up.
