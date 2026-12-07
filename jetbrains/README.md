# ProgLang UFR Theme for JetBrains IDEs

Native JetBrains themes for IntelliJ-based IDEs, generated from the same
ProgLang / Uni Freiburg palette as the VS Code extension.

Themes:

- Uni Light
- Uni Very Light
- Uni Dark
- Uni Blue
- Uni Sand
- Uni Pink
- Uni Green Light
- Uni Green Dark

Each theme includes a full UI theme (`.theme.json`) and a matching editor
colour scheme (`.xml`) with language-aware syntax mapping.

## Install locally

Build the plugin ZIP:

```sh
./scripts/package-jetbrains.sh
```

Then in a JetBrains IDE:

1. **Settings → Plugins**
2. Gear menu → **Install Plugin from Disk…**
3. Select `dist/proglang-ufr-theme-jetbrains-0.1.0.zip`
4. Restart the IDE
5. **Settings → Appearance & Behavior → Appearance → Theme** and choose a
   ProgLang theme

The editor colour scheme is bundled in each UI theme.

## Regenerate

```sh
python3 scripts/generate-jetbrains.py
```

The generated files live in `jetbrains/src/main/resources/`.

## Attribution

The UI theme structure and base editor schemes are derived from the IntelliJ
Platform expUI templates (Apache-2.0). The ProgLang palette and generated colour
mapping are original to this repository. The theme is unofficial and is not
affiliated with or endorsed by the University of Freiburg.
