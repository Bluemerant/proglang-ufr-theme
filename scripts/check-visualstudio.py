#!/usr/bin/env python3
"""Validate the generated Visual Studio themes and, optionally, the VSIX."""

from __future__ import annotations

import argparse
import json
import sys
import xml.etree.ElementTree as ET
import zipfile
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
    VERSION_FILE,
    VSCODE_THEMES,
    color_hex,
    contrast,
    read_pkgdef,
    shell_tokens,
    stable_guid,
)

SHELL_TOKENS = {
    "AccentFillDefault",
    "AccentFillSecondary",
    "AccentFillTertiary",
    "SolidBackgroundFillTertiary",
    "SolidBackgroundFillQuaternary",
    "SurfaceBackgroundFillDefault",
    "TextFillSecondary",
}
SHELL_INTERNAL_TOKENS = {
    "EnvironmentHeader",
    "EnvironmentTab",
    "EnvironmentBody",
    "EnvironmentBodyText",
    "EnvironmentBackground",
    "EnvironmentHeaderInactive",
    "EnvironmentTabInactive",
    "StatusBarBackgroundFillRest",
    "EnvironmentBorder",
    "EnvironmentIndicator",
    "EnvironmentLogo",
    "EnvironmentLayeredBackground",
}
ENVIRONMENT_TOKENS = {
    "CommandBarTextActive",
    "CommandBarTextHover",
    "CommandBarTextInactive",
    "CommandBarMenuGlyph",
}


def fail(message: str) -> None:
    raise SystemExit(f"visualstudio: {message}")


def validate_themes() -> dict[str, bytes]:
    names = set()
    guids = set()
    files = {}

    for slug, label, dark in THEMES:
        path = PKGDEF_DIR / f"proglang-{slug}.pkgdef"
        if not path.exists():
            fail(f"missing {path}")

        theme = read_pkgdef(path)
        if theme.name != label:
            fail(f"{path.name}: display name is {theme.name!r}, expected {label!r}")
        if theme.theme_guid != stable_guid(slug):
            fail(f"{path.name}: unstable theme id {theme.theme_guid}")
        if theme.fallback != (FALLBACK_DARK if dark else FALLBACK_LIGHT):
            fail(f"{path.name}: wrong fallback theme")
        if label in names or theme.theme_guid in guids:
            fail(f"{path.name}: duplicate name or id")
        names.add(label)
        guids.add(theme.theme_guid)

        shell = theme.category("Shell")
        if len(shell) != 1 or shell[0].guid != SHELL_CATEGORY:
            fail(f"{path.name}: missing Visual Studio 2026 Shell category")
        shell_records = {record.name: record for record in shell[0].colors}
        if set(shell_records) != SHELL_TOKENS:
            fail(f"{path.name}: Shell tokens do not match")

        internal = theme.category("ShellInternal")
        if len(internal) != 1 or internal[0].guid != SHELL_INTERNAL_CATEGORY:
            fail(f"{path.name}: missing Visual Studio 2026 ShellInternal category")
        internal_tokens = {record.name: record for record in internal[0].colors}
        if set(internal_tokens) != SHELL_INTERNAL_TOKENS:
            fail(f"{path.name}: ShellInternal tokens do not match")

        environment = theme.category("Environment")
        if len(environment) != 1 or environment[0].guid != ENVIRONMENT_CATEGORY:
            fail(f"{path.name}: missing Visual Studio 2026 Environment category")
        environment_tokens = {record.name: record for record in environment[0].colors}
        if not ENVIRONMENT_TOKENS <= set(environment_tokens):
            fail(f"{path.name}: Environment tokens do not match")

        colors = json.loads((VSCODE_THEMES / f"{slug}.json").read_text())["colors"]
        expected = shell_tokens(slug, dark, colors)
        for section, records in expected.items():
            actual = {record.name: record for record in theme.category(section)[0].colors}
            for record in records:
                if actual.get(record.name) != record:
                    fail(f"{path.name}: {section}/{record.name} is out of date")
        background = colors["editor.background"]
        foreground = colors["editor.foreground"]

        manager = theme.category("Text Editor Text Manager Items")[0].colors
        plain = next((record for record in manager if record.name == "Plain Text"), None)
        if plain is None:
            fail(f"{path.name}: no plain text editor colour")
        if color_hex(plain.background) != background.lower():
            fail(f"{path.name}: editor background does not match the VS Code theme")
        if color_hex(plain.foreground) != foreground.lower():
            fail(f"{path.name}: editor foreground does not match the VS Code theme")

        for record in theme.category("Text Editor Language Service Items")[0].colors:
            if record.foreground is None:
                fail(f"{path.name}: {record.name} has no foreground")
            ratio = contrast(color_hex(record.foreground), background)
            if ratio < 4.5:
                fail(
                    f"{path.name}: {record.name} contrast is only {ratio:.2f}:1"
                )

        secondary = color_hex(shell_records["TextFillSecondary"].background)
        tertiary = color_hex(shell_records["SolidBackgroundFillTertiary"].background)
        ratio = contrast(secondary, tertiary)
        if ratio < 4.5:
            fail(f"{path.name}: secondary shell text contrast is only {ratio:.2f}:1")

        body = color_hex(internal_tokens["EnvironmentBodyText"].background)
        body_background = color_hex(internal_tokens["EnvironmentBody"].background)
        ratio = contrast(body, body_background)
        if ratio < 4.5:
            fail(f"{path.name}: environment body text contrast is only {ratio:.2f}:1")

        border = color_hex(internal_tokens["EnvironmentBorder"].background)
        environment_background = color_hex(
            internal_tokens["EnvironmentBackground"].background
        )
        ratio = contrast(border, environment_background)
        if ratio < 3.0:
            fail(f"{path.name}: environment border contrast is only {ratio:.2f}:1")

        files[path.name] = path.read_bytes()

    return files


def validate_vsix(path: Path, pkgdefs: dict[str, bytes]) -> None:
    if not path.exists():
        fail(f"missing {path}")

    version = VERSION_FILE.read_text().strip()
    if not version:
        fail("visualstudio/version is empty")

    with zipfile.ZipFile(path) as archive:
        entries = set(archive.namelist())
        required = {
            "[Content_Types].xml",
            "extension.vsixmanifest",
            "catalog.json",
            "manifest.json",
            "icon.png",
            "LICENSE.txt",
        }
        missing = required - entries
        if missing:
            fail(f"{path.name}: missing {', '.join(sorted(missing))}")

        for name, data in pkgdefs.items():
            if name not in entries:
                fail(f"{path.name}: missing {name}")
            if archive.read(name) != data:
                fail(f"{path.name}: {name} differs from the source pkgdef")

        manifest = ET.fromstring(archive.read("extension.vsixmanifest"))
        namespace = {"vsix": "http://schemas.microsoft.com/developer/vsx-schema/2011"}
        identity = manifest.find("vsix:Metadata/vsix:Identity", namespace)
        if identity is None:
            fail(f"{path.name}: manifest has no identity")
        if identity.get("Version") != version:
            fail(
                f"{path.name}: version {identity.get('Version')} != {version}"
            )

        assets = {
            asset.get("Path")
            for asset in manifest.findall("vsix:Assets/vsix:Asset", namespace)
        }
        if assets != set(pkgdefs):
            fail(f"{path.name}: manifest assets do not match the pkgdefs")

        targets = manifest.findall(
            "vsix:Installation/vsix:InstallationTarget", namespace
        )
        architectures = {
            architecture.text
            for target in targets
            for architecture in target.findall(
                "vsix:ProductArchitecture", namespace
            )
        }
        if not {"amd64", "arm64"} <= architectures:
            fail(f"{path.name}: manifest is missing product architectures")

        catalog = json.loads(archive.read("catalog.json"))
        packages = {package.get("type"): package for package in catalog.get("packages", [])}
        if "Component" not in packages or "Vsix" not in packages:
            fail(f"{path.name}: catalog is missing a component or vsix record")
        if packages["Vsix"].get("version") != version:
            fail(f"{path.name}: catalog version does not match")
        payloads = packages["Vsix"].get("payloads") or []
        if not payloads or payloads[0].get("size") != path.stat().st_size:
            fail(f"{path.name}: catalog payload size does not match the VSIX")

        metadata = json.loads(archive.read("manifest.json"))
        listed = {Path(item["fileName"]).name for item in metadata.get("files", [])}
        if not set(pkgdefs) <= listed:
            fail(f"{path.name}: manifest.json does not list every pkgdef")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--vsix", type=Path)
    args = parser.parse_args()

    pkgdefs = validate_themes()
    if args.vsix:
        validate_vsix(args.vsix, pkgdefs)

    print(f"visualstudio: {len(pkgdefs)} themes, contrast and structure OK")


if __name__ == "__main__":
    main()
