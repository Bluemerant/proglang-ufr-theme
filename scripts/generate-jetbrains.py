#!/usr/bin/env python3
"""Generate native JetBrains themes and editor schemes from the VS Code themes.

The UI theme structure is based on IntelliJ Platform expUI templates (Apache-2.0);
only the colour aliases are replaced with the ProgLang/Uni Freiburg palette.
"""

import colorsys
import json
import os
import shutil
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VC_DIR = ROOT / "vscode" / "themes"
TEMPLATE_DIR = ROOT / "jetbrains" / "templates"
RES = ROOT / "jetbrains" / "src" / "main" / "resources"
THEME_DIR = RES / "themes"
COLOR_DIR = RES / "colors"
META_DIR = RES / "META-INF"

THEMES = [
    ("unilight", "Uni Light", False),
    ("univerylight", "Uni Very Light", False),
    ("unidark", "Uni Dark", True),
    ("uniblue", "Uni Blue", True),
    ("unisand", "Uni Sand", False),
    ("unipink", "Uni Pink", False),
    ("unigreenlight", "Uni Green Light", False),
    ("unigreendark", "Uni Green Dark", True),
]

# Official Uni Freiburg colours and shades.
GREEN = ["#005f4d", "#00a082", "#27b29b", "#7bc6b4", "#afdace", "#daede7"]
YELLOW = ["#6f5124", "#8f6b30", "#ffe863", "#ffed82", "#fff1a1", "#fff6c1", "#fffae0"]
ROSA = ["#6f3a67", "#a45fa3", "#c276bf", "#d98fcf", "#e8a8de", "#f5c2ed", "#f9daf4", "#fdf3fb"]
RED = ["#6b0f14", "#8f1a20", "#b52731", "#d43f3f", "#e36a62", "#e88f84", "#ecb0a2", "#f0cbba", "#f2dfcc"]
TEAL = ["#005f4d", "#007a63", "#00a082", "#35b89e", "#6bcfb9", "#afdace", "#daede7"]


def hex_to_rgb(value):
    value = value.lstrip("#")
    if len(value) == 3:
        value = "".join(c * 2 for c in value)
    if len(value) < 6:
        raise ValueError(value)
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def rgb_to_hex(rgb):
    return "#%02x%02x%02x" % tuple(max(0, min(255, round(c))) for c in rgb)


def mix(a, b, t):
    ar, ag, ab = hex_to_rgb(a)
    br, bg, bb = hex_to_rgb(b)
    return rgb_to_hex((ar + (br - ar) * t, ag + (bg - ag) * t, ab + (bb - ab) * t))


def lighten(color, amount):
    return mix(color, "#ffffff", amount)


def darken(color, amount):
    return mix(color, "#000000", amount)


def gradient(stops, count):
    """stops: list of (hex, position 0..1)."""
    result = []
    for i in range(count):
        t = i / (count - 1)
        left, right = stops[0], stops[-1]
        for j in range(len(stops) - 1):
            if stops[j][1] <= t <= stops[j + 1][1]:
                left, right = stops[j], stops[j + 1]
                break
        span = right[1] - left[1]
        local = 0 if span == 0 else (t - left[1]) / span
        result.append(mix(left[0], right[0], local))
    return result


def ramp(stops, count):
    return gradient([(c, i / (len(stops) - 1)) for i, c in enumerate(stops)], count)


def load_vscode(key):
    return json.loads((VC_DIR / f"{key}.json").read_text(encoding="utf-8"))


def token_color(theme, name, fallback):
    for rule in theme.get("tokenColors", []):
        if rule.get("name") == name:
            return rule.get("settings", {}).get("foreground", fallback)
    return fallback


def color_map(theme):
    c = theme["colors"]
    dark = theme.get("type") == "dark"
    bg = c.get("editor.background", "#000000")
    bg_alt = c.get("sideBar.background", bg)
    bg_raised = c.get("editorWidget.background", bg_alt)
    fg = c.get("editor.foreground", "#ffffff")
    fg_dim = c.get("descriptionForeground", fg)
    muted = c.get("editorLineNumber.foreground", fg_dim)
    border = c.get("editorGroup.border", c.get("focusBorder", fg_dim))
    accent = (
        c.get("button.background")
        or c.get("textLink.foreground")
        or c.get("focusBorder")
        or fg
    )
    selection = c.get("editor.selectionBackground", accent)
    selection_fg = c.get("editor.selectionForeground", fg)
    cursorline = c.get("editor.lineHighlightBackground", bg_alt)
    status = c.get("statusBar.background", bg_alt)
    tab = c.get("tab.inactiveBackground", bg_alt)
    tab_active = c.get("tab.activeBackground", tab)
    added = c.get("editorGutter.addedBackground", "#00a082")
    error = c.get("editorError.foreground", "#b52731")
    warning = c.get("editorWarning.foreground", "#8f6b30")
    green = added if added.lower() not in ("#344a9a", "#5d6bad", "#005f4d") else "#00a082"

    if dark:
        gray_stops = [
            (darken(bg, 0.40), 0.00),
            (bg, 0.10),
            (bg_alt, 0.22),
            (bg_raised, 0.34),
            (muted, 0.54),
            (fg_dim, 0.70),
            (fg, 0.86),
            ("#ffffff", 1.00),
        ]
    else:
        gray_stops = [
            ("#000000", 0.00),
            (fg, 0.06),
            (fg_dim, 0.17),
            (muted, 0.32),
            (border, 0.46),
            (bg_alt, 0.60),
            (bg, 0.78),
            ("#ffffff", 1.00),
        ]

    gray = ramp([s[0] for s in gray_stops], 14)

    if dark:
        blue_stops = [darken(accent, 0.78), darken(accent, 0.45), accent, lighten(accent, 0.40), lighten(accent, 0.80)]
    else:
        blue_stops = [darken(accent, 0.75), accent, lighten(accent, 0.45), lighten(accent, 0.80), "#ffffff"]
    blue = ramp(blue_stops, 13)

    colors = {}
    for i, value in enumerate(gray, 1):
        colors[f"Gray{i}"] = value
    for i, value in enumerate(blue, 1):
        colors[f"Blue{i}"] = value
    for i, value in enumerate(ramp(GREEN, 12), 1):
        colors[f"Green{i}"] = value
    for i, value in enumerate(ramp(YELLOW, 11), 1):
        colors[f"Yellow{i}"] = value
    for i, value in enumerate(ramp(RED, 12), 1):
        colors[f"Red{i}"] = value
    for i, value in enumerate(ramp(ROSA + ["#fdf3fb"], 12), 1):
        colors[f"Purple{i}"] = value
    for i, value in enumerate(ramp(TEAL, 12), 1):
        colors[f"Teal{i}"] = value
    for i, value in enumerate(ramp([darken("#8f6b30", 0.45), "#8f6b30", "#a58959", "#ffe863", "#fff1a1", "#fffae0"], 11), 1):
        colors[f"Orange{i}"] = value

    off_alpha = "#FFFFFF3B" if dark else "#0000001F"
    colors.update(
        {
            "toggle-on-bg": accent,
            "toggle-on-border": accent,
            "toggle-focus-border": accent,
            "toggle-on-notch": fg if dark else bg,
            "toggle-off-notch": muted,
            "toggle-off-bg": off_alpha,
            "toggle-off-border": border,
            "toggle-on-disabled-bg": bg_alt + "00",
            "toggle-off-disabled-bg": bg_alt + "00",
            "toggle-on-disabled-border": colors["Gray5"],
            "toggle-off-disabled-border": colors["Gray5"],
            "toggle-on-disabled-notch": colors["Gray6"],
            "toggle-off-disabled-notch": colors["Gray6"],
            "windowsPopupBorder": border,
            "_meta": {
                "background": bg,
                "backgroundAlt": bg_alt,
                "foreground": fg,
                "muted": muted,
                "border": border,
                "accent": accent,
                "selection": selection,
                "selectionForeground": selection_fg,
                "cursorline": cursorline,
                "status": status,
                "tab": tab,
                "tabActive": tab_active,
                "green": green,
                "error": error,
                "warning": warning,
            },
        }
    )
    return colors


def write_ui_theme(key, label, dark, theme, colors):
    template_name = "expUI_dark.theme.json" if dark else "expUI_light.theme.json"
    base = json.loads((TEMPLATE_DIR / template_name).read_text(encoding="utf-8"))
    out = {
        "name": label,
        "dark": dark,
        "author": "ProgLang / University of Freiburg",
        "editorScheme": f"/colors/{key}.xml",
        "parentTheme": base.get("parentTheme", "Darcula" if dark else "IntelliJ"),
        "colors": {k: v for k, v in colors.items() if not k.startswith("_")},
        "ui": base["ui"],
        "icons": base.get("icons", {}),
    }
    path = THEME_DIR / f"{key}.theme.json"
    path.write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")
    return path


def solid(value, background):
    value = value.lstrip("#")
    if len(value) != 8:
        return value
    alpha = int(value[6:8], 16) / 255
    fg = hex_to_rgb(value[:6])
    bg = hex_to_rgb(background)
    return rgb_to_hex(tuple(f * alpha + b * (1 - alpha) for f, b in zip(fg, bg))).lstrip("#")


def attr_color(name, theme, colors):
    meta = colors["_meta"]
    fg = meta["foreground"]
    n = name.upper()
    if "DOC" in n:
        return meta["muted"]
    if "INVALID" in n or "ERROR" in n:
        return meta["error"]
    if "ESCAPE" in n:
        return "#b52731"
    if "KEYWORD" in n:
        return token_color(theme, "Keyword", meta["accent"])
    if "STRING" in n:
        return token_color(theme, "String", meta["green"])
    if "NUMBER" in n:
        return token_color(theme, "Number", "#8f6b30")
    if "COMMENT" in n:
        return token_color(theme, "Comment", meta["muted"])
    if "FUNCTION" in n or "METHOD" in n:
        return token_color(theme, "Function", meta["accent"])
    if "CLASS" in n or "TYPE" in n:
        return token_color(theme, "Type", "#8f6b30")
    if "CONSTANT" in n or "ENUM" in n:
        return token_color(theme, "Constant", meta["error"])
    if "OPERATION" in n or "OPERATOR" in n or any(
        p in n for p in ("BRACES", "BRACKETS", "PARENTHS", "PARENTHESES", "COMMA", "DOT", "SEMICOLON")
    ):
        return token_color(theme, "Operator", meta["muted"])
    if "FIELD" in n or "VARIABLE" in n or "PARAMETER" in n or "IDENTIFIER" in n:
        return fg
    if "TAG" in n:
        return meta["error"]
    if "ATTRIBUTE" in n:
        return token_color(theme, "Attribute", "#8f6b30")
    if "ANNOTATION" in n or "DECORATOR" in n or "METADATA" in n or "MACRO" in n:
        return token_color(theme, "Preprocessor / import", meta["accent"])
    if "LINK" in n or "HYPERLINK" in n:
        return token_color(theme, "Markdown link", meta["accent"])
    return None


def write_scheme(key, label, dark, theme, colors):
    template_name = "expUI_darkScheme.xml" if dark else "expUI_lightScheme.xml"
    tree = ET.parse(TEMPLATE_DIR / template_name)
    root = tree.getroot()
    root.set("name", label)
    meta = colors["_meta"]
    bg = meta["background"]
    fg = meta["foreground"]
    muted = meta["muted"]
    border = meta["border"]
    accent = meta["accent"]
    error = meta["error"]
    warning = meta["warning"]
    green = meta["green"]

    color_el = root.find("colors")
    if color_el is None:
        color_el = ET.SubElement(root, "colors")

    def set_color(name, value):
        el = color_el.find(f"option[@name='{name}']")
        if el is None:
            el = ET.SubElement(color_el, "option", {"name": name})
        el.set("value", solid(value, bg))

    set_color("BACKGROUND", bg)
    set_color("CONSOLE_BACKGROUND_KEY", bg)
    set_color("CARET_COLOR", fg)
    set_color("CARET_ROW_COLOR", meta["cursorline"])
    set_color("SELECTION_BACKGROUND", meta["selection"])
    set_color("SELECTION_FOREGROUND", meta["selectionForeground"])
    set_color("LINE_NUMBERS_COLOR", muted)
    set_color("LINE_NUMBER_ON_CARET_ROW_COLOR", fg)
    set_color("INDENT_GUIDE", colors["Gray7"])
    set_color("RIGHT_MARGIN_COLOR", border)
    set_color("TEARLINE_COLOR", border)
    set_color("FOLDED_TEXT_BORDER_COLOR", border)
    set_color("DOCUMENTATION_COLOR", meta["backgroundAlt"])
    set_color("LOOKUP_COLOR", meta["backgroundAlt"])
    set_color("NOTIFICATION_BACKGROUND", meta["backgroundAlt"])
    set_color("HYPERLINK_COLOR", accent)
    set_color("ADDED_LINES_COLOR", green)
    set_color("DELETED_LINES_COLOR", error)
    set_color("MODIFIED_LINES_COLOR", warning)
    set_color("DIFF_SEPARATORS_BACKGROUND", meta["backgroundAlt"])
    set_color("CONSOLE_NORMAL_OUTPUT", fg)
    set_color("CONSOLE_ERROR_OUTPUT", error)
    set_color("CONSOLE_USER_INPUT", fg)
    set_color("CONSOLE_SYSTEM_OUTPUT", muted)
    set_color("CONSOLE_GRAY_OUTPUT", muted)
    set_color("CONSOLE_RED_OUTPUT", error)
    set_color("CONSOLE_GREEN_OUTPUT", green)
    set_color("CONSOLE_YELLOW_OUTPUT", warning)
    set_color("CONSOLE_BLUE_OUTPUT", accent)
    set_color("CONSOLE_MAGENTA_OUTPUT", "#f5c2ed")
    set_color("CONSOLE_CYAN_OUTPUT", "#7bc6b4")

    attrs = root.find("attributes")
    if attrs is not None:
        for option in attrs.findall("option"):
            name = option.get("name", "")
            value = option.find("value")
            if value is None:
                continue
            fg_opt = value.find("option[@name='FOREGROUND']")
            if fg_opt is None:
                continue
            color = attr_color(name, theme, colors)
            if color:
                fg_opt.set("value", color.lstrip("#"))
                for attr in ("deuteranopia", "protanopia"):
                    if attr in fg_opt.attrib:
                        del fg_opt.attrib[attr]

    path = COLOR_DIR / f"{key}.xml"
    tree.write(path, encoding="UTF-8", xml_declaration=True)
    return path


def write_plugin_xml():
    entries = "\n".join(
        f'    <themeProvider id="proglang-{key}" path="/themes/{key}.theme.json"/>'
        for key, _, _ in THEMES
    )
    text = f"""<idea-plugin>
  <id>de.uni-freiburg.proglang.theme</id>
  <name>ProgLang UFR Theme</name>
  <version>0.1.0</version>
  <vendor url="https://github.com/Bluemerant/proglang-ufr-theme">Bluemerant</vendor>
  <description><![CDATA[
    Uni Freiburg colourschemes for JetBrains IDEs: Uni Light, Uni Very Light,
    Uni Dark, Uni Blue, Uni Sand, Uni Pink, Uni Green Light and Uni Green Dark.
  ]]></description>
  <depends>com.intellij.modules.platform</depends>
  <idea-version since-build="233"/>
  <extensions defaultExtensionNs="com.intellij">
{entries}
  </extensions>
</idea-plugin>
"""
    path = META_DIR / "plugin.xml"
    path.write_text(text, encoding="utf-8")
    return path


def main():
    for directory in (THEME_DIR, COLOR_DIR, META_DIR):
        directory.mkdir(parents=True, exist_ok=True)
    for old in list(THEME_DIR.glob("*.json")) + list(COLOR_DIR.glob("*.xml")):
        old.unlink()

    for key, label, dark in THEMES:
        theme = load_vscode(key)
        colors = color_map(theme)
        write_ui_theme(key, label, dark, theme, colors)
        write_scheme(key, label, dark, theme, colors)
        print(f"generated {label}")

    write_plugin_xml()
    print(f"plugin.xml written to {META_DIR / 'plugin.xml'}")


if __name__ == "__main__":
    main()
