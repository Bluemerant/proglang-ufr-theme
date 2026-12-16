#!/usr/bin/env python3
"""Validate the explicit-colour Ghostty oh-my-zsh prompt."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
THEME = ROOT / "terminals" / "oh-my-zsh" / "proglang-ghostty.zsh-theme"

COLOR = re.compile(r"typeset -g _pg_(\w+)='(#[0-9a-fA-F]{6})'")
EXPECTED = {"user", "host", "path", "git", "ok", "error", "time", "sep"}


def fail(message: str) -> None:
    raise SystemExit(f"zsh-theme: {message}")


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


def main() -> None:
    text = THEME.read_text()

    values = COLOR.findall(text)
    if len(values) != 16:
        fail(f"expected 16 colours, found {len(values)}")

    light = dict(values[:8])
    dark = dict(values[8:])
    for name, colors in (("light", light), ("dark", dark)):
        if set(colors) != EXPECTED:
            fail(f"{name} colour set is incomplete")

    for name, color in light.items():
        ratio = contrast(color, "#faf8f1")
        if ratio < 4.5:
            fail(f"light {name} contrast is only {ratio:.2f}:1")
    for name, color in dark.items():
        ratio = contrast(color, "#000000")
        if ratio < 4.5:
            fail(f"dark {name} contrast is only {ratio:.2f}:1")

    if re.search(r"%F\{\d+\}", text):
        fail("theme still uses numeric ANSI colours")
    if "PROGLANG_GHOSTTY_MODE" not in text:
        fail("missing PROGLANG_GHOSTTY_MODE override")
    if "AppleInterfaceStyle" not in text:
        fail("missing macOS dark-mode detection")
    if "vcs_info" not in text or "_pg_git" not in text:
        fail("missing git prompt colours")
    if "PROMPT=" not in text or "RPROMPT=" not in text:
        fail("prompt is not defined")

    print("zsh-theme: Ghostty prompt colours and contrast OK")


if __name__ == "__main__":
    main()
