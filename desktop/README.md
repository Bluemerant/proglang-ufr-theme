# Linux desktop themes

Generated from the same palette as the Neovim, VS Code and terminal themes
(`lua/proglang_colors/init.lua`), for the four schemes `unilight`, `unidark`,
`univerylight` and `univerydark`:

| Path | App |
|---|---|
| `i3/<scheme>.conf` | i3 window colours, desktop background, `$uni_*` variables for your bar |
| `rofi/<scheme>.rasi` | rofi |
| `dunst/<scheme>.conf` | dunst (colours-only drop-in) |
| `fish/<scheme>.fish` | fish syntax highlighting and pager |
| `gtk/<scheme>/` | GTK 3 theme (Adwaita with Uni colours) |
| `spicetify/Uni/` | Spotify via [Spicetify](https://spicetify.app), all four schemes |
| `firefox/<scheme>.css` | Firefox `userChrome.css` |
| `thunderbird/<scheme>.css` | Thunderbird `userChrome.css` |
| `uni-theme` | switches all of the above at once |

Regenerate after changing the palette:

```sh
scripts/generate-desktop.sh
```

The desktop background is the theme's `desktop_bg`: Dunkelblau, black, and
Sand for both light schemes (plain white is too bright as a wallpaper).

## Switching everything: `uni-theme`

```sh
ln -s "$PWD/desktop/uni-theme" ~/.local/bin/uni-theme
uni-theme install          # links GTK themes, Spicetify, dunst, fish
uni-theme dark             # or light, very-light, very-dark, unidark, ...
```

`uni-theme <scheme>` links the scheme's files into
`~/.config/proglang-ufr-theme/current/`, so your configs point at fixed paths
and never need editing again. It also sets the system light/dark preference
(`gsettings … color-scheme`, so websites on "auto" and browsers on "Device"
follow) and the GTK theme, then reloads i3, dunst, Alacritty and fish, switches
VS Code and re-applies Spicetify.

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
spicetify config current_theme Uni color_scheme unidark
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
