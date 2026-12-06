#!/usr/bin/env python3
"""Contrast audit for the generated VS Code themes.

Checks UI foreground/background pairs and every token/semantic colour against
the editor background. Alpha colours are composited over their background.
Normal text targets WCAG AA contrast (4.5:1).
"""

import glob
import json
import sys

THRESHOLD = 4.5

UI_PAIRS = [
    ("editor", "editor.foreground", "editor.background"),
    ("line numbers", "editorLineNumber.foreground", "editor.background"),
    ("active line number", "editorLineNumber.activeForeground", "editor.background"),
    ("sidebar", "sideBar.foreground", "sideBar.background"),
    ("activity bar", "activityBar.foreground", "activityBar.background"),
    ("status bar", "statusBar.foreground", "statusBar.background"),
    ("title bar", "titleBar.activeForeground", "titleBar.activeBackground"),
    ("active tab", "tab.activeForeground", "tab.activeBackground"),
    ("inactive tab", "tab.inactiveForeground", "tab.inactiveBackground"),
    ("input", "input.foreground", "input.background"),
    ("dropdown", "dropdown.foreground", "dropdown.background"),
    ("quick input", "quickInput.foreground", "quickInput.background"),
    ("quick input focus", "quickInputList.focusForeground", "quickInputList.focusBackground"),
    ("list active selection", "list.activeSelectionForeground", "list.activeSelectionBackground"),
    ("list inactive selection", "list.inactiveSelectionForeground", "list.inactiveSelectionBackground"),
    ("button", "button.foreground", "button.background"),
    ("secondary button", "button.secondaryForeground", "button.secondaryBackground"),
    ("badge", "badge.foreground", "badge.background"),
    ("activity badge", "activityBarBadge.foreground", "activityBarBadge.background"),
    ("suggest selected", "editorSuggestWidget.selectedForeground", "editorSuggestWidget.selectedBackground"),
    ("terminal", "terminal.foreground", "terminal.background"),
]


def parse_color(value):
    if not isinstance(value, str) or not value.startswith("#"):
        return None
    value = value[1:]
    if len(value) == 3:
        value = "".join(c * 2 for c in value)
    if len(value) not in (6, 8):
        return None
    try:
        rgb = tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))
    except ValueError:
        return None
    alpha = int(value[6:8], 16) / 255 if len(value) == 8 else 1.0
    return rgb, alpha


def composite(fg, bg):
    (fr, fg_, fb), fa = fg
    (br, bg_, bb), _ = bg
    return (
        (
            round(fr * fa + br * (1 - fa)),
            round(fg_ * fa + bg_ * (1 - fa)),
            round(fb * fa + bb * (1 - fa)),
        ),
        1.0,
    )


def luminance(color):
    rgb, _ = color
    channels = []
    for c in rgb:
        v = c / 255
        channels.append(v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4)
    return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]


def contrast(fg, bg):
    if not fg or not bg:
        return None
    fg = composite(fg, bg) if fg[1] < 1 else fg
    l1, l2 = sorted((luminance(fg), luminance(bg)), reverse=True)
    return (l1 + 0.05) / (l2 + 0.05)


def foreground_of(settings):
    if not isinstance(settings, dict):
        return None
    value = settings.get("foreground")
    return parse_color(value) if value else None


def audit(path):
    theme = json.load(open(path, encoding="utf-8"))
    colors = theme.get("colors", {})
    background = parse_color(colors.get("editor.background"))
    if not background:
        return theme.get("name", path), [("missing editor.background", "", "", None)]

    failures = []

    for label, fg_key, bg_key in UI_PAIRS:
        fg = parse_color(colors.get(fg_key))
        bg = parse_color(colors.get(bg_key)) or background
        if bg[1] < 1:
            bg = composite(bg, background)
        ratio = contrast(fg, bg)
        if ratio is not None and ratio < THRESHOLD:
            failures.append((label, fg_key, colors.get(fg_key), ratio))

    for rule in theme.get("tokenColors", []):
        fg = foreground_of(rule.get("settings"))
        ratio = contrast(fg, background)
        if ratio is not None and ratio < THRESHOLD:
            name = rule.get("name") or str(rule.get("scope"))
            failures.append((f"token: {name}", "tokenColors", rule.get("settings", {}).get("foreground"), ratio))

    for selector, settings in theme.get("semanticTokenColors", {}).items():
        fg = foreground_of(settings if isinstance(settings, dict) else {"foreground": settings})
        ratio = contrast(fg, background)
        if ratio is not None and ratio < THRESHOLD:
            failures.append((f"semantic: {selector}", "semanticTokenColors", settings, ratio))

    return theme.get("name", path), failures


def main():
    paths = sorted(glob.glob("vscode/themes/*.json"))
    total = 0
    failed_themes = 0
    for path in paths:
        name, failures = audit(path)
        total += len(failures)
        if failures:
            failed_themes += 1
            print(f"\n{name}: {len(failures)} issue(s)")
            for label, key, value, ratio in failures:
                print(f"  {ratio:4.2f}  {label}  [{key}: {value}]")
        else:
            print(f"\n{name}: OK")
    print(f"\n{len(paths)} themes, {failed_themes} with issues, {total} issue(s)")
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
