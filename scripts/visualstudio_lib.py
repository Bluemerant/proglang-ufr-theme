"""Shared helpers for the native Visual Studio themes.

The `.pkgdef` files are produced by Microsoft's Theme Converter and then
post-processed here: theme ids are made deterministic, display names are set,
and the Visual Studio 2026 shell tokens are added.

A theme category blob is a small binary record stored as hex in the pkgdef:

    int32 length
    int32 version (11)
    int32 category count
    for each category:
        guid  (16 bytes, C# Guid.ToByteArray / little-endian layout)
        int32 color count
        for each color:
            int32 name length, utf-8 name
            byte background type, optional uint32 RGBA
            byte foreground type, optional uint32 RGBA
"""

from __future__ import annotations

import struct
import uuid
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VSCODE_THEMES = ROOT / "vscode" / "themes"
PKGDEF_DIR = ROOT / "visualstudio" / "pkgdef"
VERSION_FILE = ROOT / "visualstudio" / "version"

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

THEME_BY_SLUG = {slug: (label, dark) for slug, label, dark in THEMES}

# Visual Studio's built-in fallback themes.
FALLBACK_LIGHT = "de3dbbcd-f642-433c-8353-8f1df4370aba"
FALLBACK_DARK = "1ded0138-47ce-435e-84ef-9ec1f439b749"

# Visual Studio 2026 semantic shell categories (from Microsoft's docs and the
# Blue Steel theme pack).
SHELL_CATEGORY = uuid.UUID("73708ded-2d56-4aad-b8eb-73b20d3f4bff")
SHELL_INTERNAL_CATEGORY = uuid.UUID("5af241b7-5627-4d12-bfb1-2b67d11127d7")
ENVIRONMENT_CATEGORY = uuid.UUID("624ed9c3-bdfd-41fa-96c3-7c824ea32e3d")

CTG_INVALID = 0
CT_RAW = 1
CT_COLORINDEX = 2
CT_SYSCOLOR = 3
CT_AUTOMATIC = 5
COLOR_TYPES = {CT_RAW, CT_COLORINDEX, CT_SYSCOLOR, CT_AUTOMATIC}


def stable_guid(slug: str) -> str:
    """Deterministic theme id so regenerating does not invalidate user settings."""
    return str(
        uuid.uuid5(
            uuid.NAMESPACE_URL,
            f"https://github.com/Bluemerant/proglang-ufr-theme/visualstudio/{slug}",
        )
    )


def parse_hex(value: str) -> bytes:
    return bytes(int(part, 16) for part in value.split(","))


def format_hex(data: bytes) -> str:
    return ",".join(f"{byte:02x}" for byte in data)


@dataclass
class ColorRecord:
    name: str
    background: int | None = None
    foreground: int | None = None

    def background_bytes(self):
        if self.background is None:
            return CTG_INVALID, b""
        return CT_RAW, struct.pack("<I", self.background)

    def foreground_bytes(self):
        if self.foreground is None:
            return CTG_INVALID, b""
        return CT_RAW, struct.pack("<I", self.foreground)


@dataclass
class Category:
    guid: uuid.UUID
    colors: list[ColorRecord] = field(default_factory=list)


def decode_category_blob(data: bytes) -> list[Category]:
    if len(data) < 12:
        raise ValueError("category blob too short")
    total, version, count = struct.unpack_from("<iii", data, 0)
    if total != len(data):
        raise ValueError(f"category blob length {total} != {len(data)}")
    if version != 11:
        raise ValueError(f"unexpected category blob version {version}")

    offset = 12
    categories = []
    for _ in range(count):
        guid = uuid.UUID(bytes_le=data[offset : offset + 16])
        offset += 16
        (color_count,) = struct.unpack_from("<i", data, offset)
        offset += 4
        colors = []
        for _ in range(color_count):
            (name_length,) = struct.unpack_from("<i", data, offset)
            offset += 4
            name = data[offset : offset + name_length].decode("utf-8")
            offset += name_length

            background_type = data[offset]
            offset += 1
            background = None
            if background_type in COLOR_TYPES:
                (background,) = struct.unpack_from("<I", data, offset)
                offset += 4

            foreground_type = data[offset]
            offset += 1
            foreground = None
            if foreground_type in COLOR_TYPES:
                (foreground,) = struct.unpack_from("<I", data, offset)
                offset += 4

            colors.append(ColorRecord(name, background, foreground))
        categories.append(Category(guid, colors))

    if offset != len(data):
        raise ValueError(f"trailing data in category blob ({offset} != {len(data)})")
    return categories


def encode_category_blob(categories: list[Category]) -> bytes:
    body = bytearray()
    body += struct.pack("<ii", 11, len(categories))
    for category in categories:
        body += category.guid.bytes_le
        body += struct.pack("<i", len(category.colors))
        for color in category.colors:
            name = color.name.encode("utf-8")
            body += struct.pack("<i", len(name)) + name
            background_type, background = color.background_bytes()
            body += struct.pack("<B", background_type) + background
            foreground_type, foreground = color.foreground_bytes()
            body += struct.pack("<B", foreground_type) + foreground

    length = 4 + len(body)
    return struct.pack("<i", length) + bytes(body)


@dataclass
class Pkgdef:
    theme_guid: str
    name: str
    fallback: str
    sections: dict[str, bytes] = field(default_factory=dict)

    def category(self, name: str) -> list[Category]:
        return decode_category_blob(self.sections[name])

    def set_category(self, name: str, categories: list[Category]) -> None:
        self.sections[name] = encode_category_blob(categories)

    def add_category(self, name: str, categories: list[Category]) -> None:
        if name in self.sections:
            raise ValueError(f"category {name!r} already exists")
        self.set_category(name, categories)

    def render(self) -> bytes:
        lines = [
            f"[$RootKey$\\Themes\\{{{self.theme_guid}}}]",
            f'@="{self.name}"',
            f'"Name"="{self.name}"',
            f'"FallbackId"="{{{self.fallback}}}"',
            "",
        ]
        for name, blob in self.sections.items():
            lines.append(f"[$RootKey$\\Themes\\{{{self.theme_guid}}}\\{name}]")
            lines.append(f'"Data"=hex:{format_hex(blob)}')
            lines.append("")
        return ("\ufeff" + "\n".join(lines)).encode("utf-8")


def parse_pkgdef(data: bytes) -> Pkgdef:
    text = data.decode("utf-8-sig")
    lines = text.splitlines()
    if not lines or not lines[0].startswith("[$RootKey$\\Themes\\{"):
        raise ValueError("not a Visual Studio theme pkgdef")

    header = lines[0]
    theme_guid = header[len("[$RootKey$\\Themes\\{") : -2]
    if header[-2:] != "}]":
        raise ValueError(f"unexpected theme header: {header}")

    values = {}
    position = 1
    while position < len(lines) and lines[position].strip():
        key, _, value = lines[position].partition("=")
        values[key.strip('"')] = value.strip('"')
        position += 1

    name = values.get("Name") or values.get("@")
    fallback = values.get("FallbackId", "").strip("{}")
    if not name or not fallback:
        raise ValueError("theme header is missing Name or FallbackId")

    sections: dict[str, bytes] = {}
    while position < len(lines):
        line = lines[position].strip()
        if not line:
            position += 1
            continue
        prefix = f"[$RootKey$\\Themes\\{{{theme_guid}}}\\"
        if not line.startswith(prefix) or not line.endswith("]"):
            raise ValueError(f"unexpected pkgdef line: {line}")
        section_name = line[len(prefix) : -1]
        position += 1
        if position >= len(lines) or not lines[position].startswith('"Data"=hex:'):
            raise ValueError(f"section {section_name!r} is missing Data")
        blob = parse_hex(lines[position][len('"Data"=hex:') :])
        sections[section_name] = blob
        position += 1

    return Pkgdef(theme_guid, name, fallback, sections)


def read_pkgdef(path: Path) -> Pkgdef:
    return parse_pkgdef(path.read_bytes())


def write_pkgdef(path: Path, theme: Pkgdef) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(theme.render())


def rgba(hex_color: str, alpha: int = 255) -> int:
    value = hex_color.lstrip("#")
    if len(value) != 6:
        raise ValueError(f"expected #rrggbb, got {hex_color!r}")
    red, green, blue = (int(value[i : i + 2], 16) for i in (0, 2, 4))
    return (alpha << 24) | (blue << 16) | (green << 8) | red


# The shell accent is also used for borders and the environment logo, where it
# must stay visible against the surrounding surfaces.
ACCENT_LINE = {
    "unidark": "#5D6BAD",
    "unipink": "#344A9A",
    "unigreenlight": "#005F4D",
}


def theme_color(colors: dict[str, str], key: str) -> str:
    value = colors.get(key)
    if not value:
        raise ValueError(f"theme is missing required colour {key!r}")
    return value


def shell_tokens(slug: str, dark: bool, colors: dict[str, str]) -> dict[str, list[ColorRecord]]:
    """Return the Visual Studio 2026 semantic shell tokens for a theme."""
    fill = theme_color(colors, "button.background")
    line = ACCENT_LINE.get(slug, fill)

    shell = [
        ColorRecord("AccentFillDefault", background=rgba(fill)),
        ColorRecord("AccentFillSecondary", background=rgba(fill, 0xE5)),
        ColorRecord("AccentFillTertiary", background=rgba(fill, 0xCC)),
        ColorRecord("SolidBackgroundFillTertiary", background=rgba(theme_color(colors, "sideBar.background"))),
        ColorRecord("SolidBackgroundFillQuaternary", background=rgba(theme_color(colors, "editorWidget.background"))),
        ColorRecord("SurfaceBackgroundFillDefault", background=rgba(theme_color(colors, "editor.background"))),
        ColorRecord("TextFillSecondary", background=rgba(theme_color(colors, "descriptionForeground"))),
    ]

    shell_internal = [
        ColorRecord("EnvironmentHeader", background=rgba(theme_color(colors, "titleBar.activeBackground"))),
        ColorRecord("EnvironmentTab", background=rgba(theme_color(colors, "titleBar.activeBackground"))),
        ColorRecord("EnvironmentBody", background=rgba(theme_color(colors, "editor.background"))),
        ColorRecord("EnvironmentBodyText", background=rgba(theme_color(colors, "editor.foreground"))),
        ColorRecord("EnvironmentBackground", background=rgba(theme_color(colors, "sideBar.background"))),
        ColorRecord("EnvironmentHeaderInactive", background=rgba(theme_color(colors, "titleBar.inactiveBackground"))),
        ColorRecord("EnvironmentTabInactive", background=rgba(theme_color(colors, "titleBar.inactiveBackground"))),
        ColorRecord("StatusBarBackgroundFillRest", background=rgba(theme_color(colors, "statusBar.background"))),
        ColorRecord("EnvironmentBorder", background=rgba(line)),
        ColorRecord("EnvironmentIndicator", background=rgba(line, 0xCC)),
        ColorRecord("EnvironmentLogo", background=rgba(line)),
        ColorRecord(
            "EnvironmentLayeredBackground",
            background=rgba(theme_color(colors, "editor.background"), 0x4D if dark else 0x80),
        ),
    ]

    environment = [
        ColorRecord("CommandBarTextActive", foreground=rgba(theme_color(colors, "editor.foreground"))),
        ColorRecord("CommandBarTextHover", foreground=rgba(line)),
        ColorRecord("CommandBarTextInactive", foreground=rgba(theme_color(colors, "editor.foreground"), 0xCC)),
        ColorRecord("CommandBarMenuGlyph", foreground=rgba(theme_color(colors, "editor.foreground"))),
    ]

    return {
        "Shell": shell,
        "ShellInternal": shell_internal,
        "Environment": environment,
    }


def color_hex(value: int) -> str:
    """Return #rrggbb for a pkgdef RGBA value."""
    red = value & 0xFF
    green = (value >> 8) & 0xFF
    blue = (value >> 16) & 0xFF
    return f"#{red:02x}{green:02x}{blue:02x}"


def color_alpha(value: int) -> int:
    return (value >> 24) & 0xFF


def blend(value: int, background: int) -> str:
    """Alpha-composite a pkgdef colour over an opaque background."""
    alpha = color_alpha(value) / 255
    red = round((value & 0xFF) * alpha + (background & 0xFF) * (1 - alpha))
    green = round(((value >> 8) & 0xFF) * alpha + ((background >> 8) & 0xFF) * (1 - alpha))
    blue = round(((value >> 16) & 0xFF) * alpha + ((background >> 16) & 0xFF) * (1 - alpha))
    return f"#{red:02x}{green:02x}{blue:02x}"


def relative_luminance(hex_color: str) -> float:
    def channel(value: float) -> float:
        value /= 255
        return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4

    value = hex_color.lstrip("#")
    red, green, blue = (int(value[i : i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * channel(red) + 0.7152 * channel(green) + 0.0722 * channel(blue)


def contrast(foreground: str, background: str) -> float:
    first = relative_luminance(foreground)
    second = relative_luminance(background)
    lighter, darker = sorted((first, second), reverse=True)
    return (lighter + 0.05) / (darker + 0.05)
