#!/usr/bin/env python3
"""Post-process the converted pkgdefs into the shipped Visual Studio themes.

The base files come from Microsoft's Theme Converter (see
`generate-visualstudio.sh`). This script rewrites them so that:

* theme ids are deterministic;
* themes have readable display names;
* Visual Studio 2026's semantic shell tokens are present.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from visualstudio_lib import (  # noqa: E402
    ENVIRONMENT_CATEGORY,
    FALLBACK_DARK,
    FALLBACK_LIGHT,
    PKGDEF_DIR,
    SHELL_CATEGORY,
    SHELL_INTERNAL_CATEGORY,
    THEMES,
    VSCODE_THEMES,
    Category,
    ColorRecord,
    color_hex,
    contrast,
    read_pkgdef,
    rgba,
    shell_tokens,
    stable_guid,
    theme_color,
    write_pkgdef,
)


def upsert(category: list[ColorRecord], record: ColorRecord) -> None:
    for index, existing in enumerate(category):
        if existing.name == record.name:
            category[index] = record
            return
    category.append(record)


def apply_section(theme, name: str, guid, records: list[ColorRecord]) -> None:
    if name in theme.sections:
        categories = theme.category(name)
        category = next((item for item in categories if item.guid == guid), None)
        if category is None:
            category = Category(guid)
            categories.append(category)
        for record in records:
            upsert(category.colors, record)
        theme.set_category(name, categories)
    else:
        theme.add_category(name, [Category(guid, records)])


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--base",
        type=Path,
        default=Path(__file__).resolve().parent.parent / "visualstudio" / "build" / "converted",
        help="folder containing the raw <theme>.pkgdef files from the converter",
    )
    parser.add_argument("--output", type=Path, default=PKGDEF_DIR)
    args = parser.parse_args()

    if not args.base.is_dir():
        raise SystemExit(
            f"converted themes not found in {args.base}; run scripts/generate-visualstudio.sh"
        )

    for slug, label, dark in THEMES:
        source = args.base / f"{slug}.pkgdef"
        if not source.exists():
            raise SystemExit(f"missing converted theme {source}")

        theme_json = json.loads((VSCODE_THEMES / f"{slug}.json").read_text())
        colors = theme_json["colors"]
        tokens = shell_tokens(slug, dark, colors)

        theme = read_pkgdef(source)
        theme.theme_guid = stable_guid(slug)
        theme.name = label
        theme.fallback = FALLBACK_DARK if dark else FALLBACK_LIGHT

        apply_section(theme, "Shell", SHELL_CATEGORY, tokens["Shell"])
        apply_section(theme, "ShellInternal", SHELL_INTERNAL_CATEGORY, tokens["ShellInternal"])
        apply_section(theme, "Environment", ENVIRONMENT_CATEGORY, tokens["Environment"])

        target = args.output / f"proglang-{slug}.pkgdef"
        write_pkgdef(target, theme)

        surface = color_hex(rgba(theme_color(colors, "sideBar.background")))
        secondary = color_hex(rgba(theme_color(colors, "descriptionForeground")))
        ratio = contrast(secondary, surface)
        if ratio < 4.5:
            raise SystemExit(f"{slug}: secondary text contrast is only {ratio:.2f}:1")
        print(f"{target.name}: {ratio:.2f}:1 secondary text")


if __name__ == "__main__":
    main()
