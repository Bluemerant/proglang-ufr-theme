# OpenCode themes

Four OpenCode TUI themes generated from the same Uni Freiburg palette:

- `unidark`
- `unilight`
- `univerydark`
- `univerylight`

Each file contains both the dark and light colour ramps, so OpenCode can follow
the system appearance.

## Install

```sh
mkdir -p ~/.config/opencode/themes
cp opencode/themes/*.json ~/.config/opencode/themes/
```

Then either use `/theme` inside OpenCode and pick a Uni theme, or set it in
your OpenCode config (`cli.json` in this setup):

```json
{
    "theme": {
        "name": "univerydark",
        "mode": "system"
    }
}
```

`mode` can be `system`, `dark` or `light`.
