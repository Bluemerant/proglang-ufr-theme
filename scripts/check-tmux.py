#!/usr/bin/env python3
"""Validate the generated tmux themes."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TMUX_DIR = ROOT / "tmux"

THEMES = {
    "unilight": "Uni Light",
    "unidark": "Uni Dunkelblau",
    "univerylight": "Uni Very Light",
    "univerydark": "Uni Dark",
    "uniblue": "Uni Blue",
    "unisand": "Uni Sand",
    "unipink": "Uni Pink",
    "unigreenlight": "Uni Green Light",
    "unigreendark": "Uni Green Dark",
}

TEXT_STYLES = (
    "status-style",
    "status-left-style",
    "status-right-style",
    "window-status-style",
    "window-status-current-style",
    "window-status-activity-style",
    "window-status-bell-style",
    "window-status-last-style",
    "message-style",
    "message-command-style",
    "mode-style",
)

COLOR = re.compile(r"^#[0-9a-fA-F]{6}$")
DIRECTIVE = re.compile(r'^(set|setw) -g (\S+) "(.*)"$')


def fail(message: str) -> None:
    raise SystemExit(f"tmux: {message}")


def luminance(value: str) -> float:
    def channel(byte: int) -> float:
        byte /= 255
        return byte / 12.92 if byte <= 0.04045 else ((byte + 0.055) / 1.055) ** 2.4

    red, green, blue = (int(value[i : i + 2], 16) for i in (1, 3, 5))
    return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)


def contrast(foreground: str, background: str) -> float:
    first, second = luminance(foreground), luminance(background)
    if first < second:
        first, second = second, first
    return (first + 0.05) / (second + 0.05)


def parse_styles(path: Path) -> dict[str, dict[str, str]]:
    styles: dict[str, dict[str, str]] = {}
    for line in path.read_text().splitlines():
        match = DIRECTIVE.match(line)
        if not match:
            continue
        _, name, value = match.groups()
        parts = {}
        for part in value.split(","):
            if "=" in part:
                key, _, setting = part.partition("=")
                parts[key] = setting
        styles[name] = parts
    return styles


def main() -> None:
    files = sorted(TMUX_DIR.glob("*.conf"))
    if len(files) != len(THEMES):
        fail(f"expected {len(THEMES)} themes, found {len(files)}")

    for path in files:
        slug = path.stem
        if slug not in THEMES:
            fail(f"unexpected theme {path.name}")

        lines = path.read_text().splitlines()
        expected_header = f"# {THEMES[slug]} — tmux"
        if not lines or not lines[0].startswith(expected_header):
            fail(f"{path.name}: wrong header")

        if re.search(r"#[0-9a-fA-F]{8}", path.read_text()):
            fail(f"{path.name}: translucent colours are not supported by tmux")

        styles = parse_styles(path)
        for name in TEXT_STYLES:
            if name not in styles:
                fail(f"{path.name}: missing {name}")
            style = styles[name]
            if "bg" not in style or "fg" not in style:
                fail(f"{path.name}: {name} needs both bg and fg")
            for value in (style["bg"], style["fg"]):
                if not COLOR.match(value):
                    fail(f"{path.name}: invalid colour {value!r} in {name}")
            ratio = contrast(style["fg"], style["bg"])
            if ratio < 4.5:
                fail(
                    f"{path.name}: {name} contrast is only {ratio:.2f}:1"
                )

        for name in ("pane-border-style", "pane-active-border-style"):
            if name not in styles or "fg" not in styles[name]:
                fail(f"{path.name}: missing {name}")
            if not COLOR.match(styles[name]["fg"]):
                fail(f"{path.name}: invalid colour in {name}")
        if (
            styles["pane-border-style"]["fg"].lower()
            == styles["pane-active-border-style"]["fg"].lower()
        ):
            fail(f"{path.name}: inactive and active pane borders are identical")

    print(f"tmux: {len(files)} themes, colours and contrast OK")


if __name__ == "__main__":
    main()
