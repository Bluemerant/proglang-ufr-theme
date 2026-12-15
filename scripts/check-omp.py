#!/usr/bin/env python3
"""Validate generated OMP themes against the OMP custom theme schema."""

import glob
import json
import sys

REQUIRED = {
    "accent",
    "border",
    "borderAccent",
    "borderMuted",
    "success",
    "error",
    "warning",
    "muted",
    "dim",
    "text",
    "thinkingText",
    "selectedBg",
    "userMessageBg",
    "customMessageBg",
    "toolPendingBg",
    "toolSuccessBg",
    "toolErrorBg",
    "statusLineBg",
    "userMessageText",
    "customMessageText",
    "customMessageLabel",
    "toolTitle",
    "toolOutput",
    "mdHeading",
    "mdLink",
    "mdLinkUrl",
    "mdCode",
    "mdCodeBlock",
    "mdCodeBlockBorder",
    "mdQuote",
    "mdQuoteBorder",
    "mdHr",
    "mdListBullet",
    "toolDiffAdded",
    "toolDiffRemoved",
    "toolDiffContext",
    "syntaxComment",
    "syntaxKeyword",
    "syntaxFunction",
    "syntaxVariable",
    "syntaxString",
    "syntaxNumber",
    "syntaxType",
    "syntaxOperator",
    "syntaxPunctuation",
    "thinkingOff",
    "thinkingMinimal",
    "thinkingLow",
    "thinkingMedium",
    "thinkingHigh",
    "thinkingXhigh",
    "bashMode",
    "pythonMode",
    "statusLineSep",
    "statusLineModel",
    "statusLinePath",
    "statusLineGitClean",
    "statusLineGitDirty",
    "statusLineContext",
    "statusLineSpend",
    "statusLineStaged",
    "statusLineDirty",
    "statusLineUntracked",
    "statusLineOutput",
    "statusLineCost",
    "statusLineSubagents",
}

THEMES = [
    "unilight",
    "unidark",
    "univerylight",
    "univerydark",
    "uniblue",
    "unisand",
    "unipink",
    "unigreenlight",
    "unigreendark",
]

# Normal UI/code foreground tokens must stay readable on the theme background.
BACKGROUND_KEYS = [
    "text",
    "assistantMessageText",
    "accent",
    "success",
    "error",
    "warning",
    "muted",
    "dim",
    "thinkingText",
    "mdHeading",
    "mdLink",
    "mdCode",
    "mdCodeBlock",
    "mdQuote",
    "mdListBullet",
    "toolDiffAdded",
    "toolDiffRemoved",
    "toolDiffContext",
    "syntaxComment",
    "syntaxKeyword",
    "syntaxFunction",
    "syntaxVariable",
    "syntaxString",
    "syntaxNumber",
    "syntaxType",
    "syntaxOperator",
    "syntaxPunctuation",
    "bashMode",
    "pythonMode",
    "btwMode",
]

STATUS_KEYS = [
    "statusLineSep",
    "statusLineModel",
    "statusLinePath",
    "statusLineGitClean",
    "statusLineGitDirty",
    "statusLineContext",
    "statusLineSpend",
    "statusLineStaged",
    "statusLineDirty",
    "statusLineUntracked",
    "statusLineOutput",
    "statusLineCost",
    "statusLineSubagents",
]


def valid_colour(value):
    if not isinstance(value, str) or not value.startswith("#") or len(value) != 7:
        return False
    try:
        int(value[1:], 16)
    except ValueError:
        return False
    return True


def rgb(hex_value):
    value = hex_value[1:]
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def luminance(color):
    def channel(c):
        c = c / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = rgb(color)
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)


def contrast(a, b):
    first, second = luminance(a), luminance(b)
    if first < second:
        first, second = second, first
    return (first + 0.05) / (second + 0.05)


def check_file(path, expected_name):
    theme = json.load(open(path))
    assert theme.get("name") == expected_name, f"{path}: name mismatch"
    colors = theme.get("colors")
    assert isinstance(colors, dict), f"{path}: missing colors"
    missing = sorted(REQUIRED - colors.keys())
    assert not missing, f"{path}: missing tokens {missing}"
    for key, value in colors.items():
        assert valid_colour(value), f"{path}: colors.{key} is not #rrggbb: {value!r}"
    terminal = theme.get("terminal")
    assert isinstance(terminal, dict), f"{path}: missing terminal"
    ansi = terminal.get("ansi")
    assert isinstance(ansi, list) and len(ansi) == 16, f"{path}: terminal.ansi must have 16 entries"
    for value in ansi:
        assert valid_colour(value), f"{path}: terminal.ansi entry is not #rrggbb: {value!r}"
    background = terminal["background"]
    for key in BACKGROUND_KEYS:
        ratio = contrast(colors[key], background)
        assert ratio >= 4.5, f"{path}: colors.{key} contrast {ratio:.2f} < 4.5"
    surface = colors["statusLineBg"]
    for key in STATUS_KEYS:
        ratio = contrast(colors[key], surface)
        assert ratio >= 4.5, f"{path}: colors.{key} on statusLineBg contrast {ratio:.2f} < 4.5"


def main():
    files = sorted(glob.glob("omp/themes/*.json"))
    names = sorted(p.rsplit("/", 1)[-1][: -len(".json")] for p in files)
    assert names == sorted(THEMES), f"unexpected OMP themes: {names}"
    for path in files:
        check_file(path, path.rsplit("/", 1)[-1][: -len(".json")])
    print(f"OMP themes OK ({len(files)} themes)")


if __name__ == "__main__":
    try:
        main()
    except AssertionError as exc:
        print(exc, file=sys.stderr)
        raise SystemExit(1)
