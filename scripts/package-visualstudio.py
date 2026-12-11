#!/usr/bin/env python3
"""Build a VSIX from the generated native Visual Studio themes."""

from __future__ import annotations

import json
import shutil
import sys
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

sys.path.insert(0, str(Path(__file__).resolve().parent))

from visualstudio_lib import PKGDEF_DIR, ROOT, THEMES, VERSION_FILE  # noqa: E402

VSIX_ID = "Bluemerant.ProgLangUFRTheme"
PUBLISHER = "Bluemerant"
DISPLAY_NAME = "ProgLang Uni Freiburg Themes"
DESCRIPTION = (
    "Uni Freiburg colour themes for Visual Studio: Uni Light, Uni Very Light, "
    "Uni Dark, Uni Blue, Uni Sand, Uni Pink, Uni Green Light and Uni Green Dark."
)
MORE_INFO = "https://github.com/Bluemerant/proglang-ufr-theme"
EXTENSION_DIR = r"[installdir]\Common7\IDE\Extensions\proglang.ufr.theme"
VS_RANGE = "[17.0,19.0)"
BUILD_DIR = ROOT / "visualstudio" / "build" / "package"


def write_text(path: Path, text: str, bom: bool = False) -> None:
    path.write_bytes((("\ufeff" if bom else "") + text).encode("utf-8"))


def content_types() -> str:
    return (
        '<?xml version="1.0" encoding="utf-8"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="vsixmanifest" ContentType="text/xml" />'
        '<Default Extension="pkgdef" ContentType="text/plain" />'
        '<Default Extension="png" ContentType="application/octet-stream" />'
        '<Default Extension="txt" ContentType="text/plain" />'
        '<Default Extension="json" ContentType="application/json" />'
        "</Types>"
    )


def vsix_manifest(version: str, pkgdefs: list[str]) -> str:
    assets = "\n".join(
        f'    <Asset Type="Microsoft.VisualStudio.VsPackage" Path="{escape(name)}" />'
        for name in pkgdefs
    )
    return f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Id="{VSIX_ID}" Version="{version}" Language="en-US" Publisher="{PUBLISHER}" />
    <DisplayName>{escape(DISPLAY_NAME)}</DisplayName>
    <Description xml:space="preserve">{escape(DESCRIPTION)}</Description>
    <MoreInfo>{MORE_INFO}</MoreInfo>
    <License>LICENSE.txt</License>
    <Icon>icon.png</Icon>
    <Tags>theme, color theme, colourscheme, university, freiburg, uni</Tags>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Community" Version="{VS_RANGE}">
      <ProductArchitecture>amd64</ProductArchitecture>
    </InstallationTarget>
    <InstallationTarget Id="Microsoft.VisualStudio.Community" Version="[17.4,19.0)">
      <ProductArchitecture>arm64</ProductArchitecture>
    </InstallationTarget>
  </Installation>
  <Prerequisites>
    <Prerequisite Id="Microsoft.VisualStudio.Component.CoreEditor" Version="[17.0,)" DisplayName="Visual Studio core editor" />
  </Prerequisites>
  <Assets>
{assets}
  </Assets>
</PackageManifest>
"""


def catalog(version: str, vsix_name: str, install_size: int, payload_size: int) -> str:
    data = {
        "manifestVersion": "1.1",
        "info": {"id": f"{VSIX_ID},version={version}", "manifestType": "Extension"},
        "packages": [
            {
                "id": f"Component.{VSIX_ID}",
                "version": version,
                "type": "Component",
                "extension": True,
                "dependencies": {
                    VSIX_ID: version,
                    "Microsoft.VisualStudio.Component.CoreEditor": "17.0",
                },
                "localizedResources": [
                    {
                        "language": "en-US",
                        "title": DISPLAY_NAME,
                        "description": DESCRIPTION,
                    }
                ],
            },
            {
                "id": VSIX_ID,
                "version": version,
                "type": "Vsix",
                "payloads": [{"fileName": vsix_name, "size": payload_size}],
                "vsixId": VSIX_ID,
                "extensionDir": EXTENSION_DIR,
                "installSizes": {"targetDrive": install_size},
            },
        ],
    }
    return json.dumps(data, indent=1) + "\n"


def installed_manifest(version: str, files: list[str], install_size: int) -> str:
    data = {
        "id": VSIX_ID,
        "version": version,
        "type": "Vsix",
        "vsixId": VSIX_ID,
        "extensionDir": EXTENSION_DIR,
        "files": [{"fileName": f"/{name}", "sha256": None} for name in files],
        "installSizes": {"targetDrive": install_size},
        "dependencies": {"Microsoft.VisualStudio.Component.CoreEditor": "17.0"},
    }
    return json.dumps(data, indent=1) + "\n"


def zip_package(source: Path, target: Path) -> None:
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists():
        target.unlink()

    files = sorted(path for path in source.iterdir() if path.is_file())
    with zipfile.ZipFile(target, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in files:
            info = zipfile.ZipInfo(path.name, date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            archive.writestr(info, path.read_bytes())


def main() -> None:
    version = VERSION_FILE.read_text().strip()
    if not version:
        raise SystemExit("visualstudio/version is empty")

    pkgdefs = [f"proglang-{slug}.pkgdef" for slug, _, _ in THEMES]
    missing = [name for name in pkgdefs if not (PKGDEF_DIR / name).exists()]
    if missing:
        raise SystemExit(f"missing generated themes: {', '.join(missing)}")

    vsix_name = f"proglang-ufr-theme-visualstudio-{version}.vsix"
    target = ROOT / "dist" / vsix_name

    shutil.rmtree(BUILD_DIR, ignore_errors=True)
    BUILD_DIR.mkdir(parents=True)

    for name in pkgdefs:
        shutil.copy2(PKGDEF_DIR / name, BUILD_DIR / name)
    shutil.copy2(ROOT / "vscode" / "icon.png", BUILD_DIR / "icon.png")
    shutil.copy2(ROOT / "LICENSE", BUILD_DIR / "LICENSE.txt")

    write_text(BUILD_DIR / "[Content_Types].xml", content_types(), bom=True)
    write_text(BUILD_DIR / "extension.vsixmanifest", vsix_manifest(version, pkgdefs))
    files = [
        "extension.vsixmanifest",
        "icon.png",
        "LICENSE.txt",
        *pkgdefs,
    ]
    install_size = sum((BUILD_DIR / name).stat().st_size for name in files)
    write_text(
        BUILD_DIR / "manifest.json",
        installed_manifest(version, files, install_size),
    )

    # catalog.json records the VSIX payload size. Zip once, then patch the
    # recorded size until it settles (the digit count can change the zip size).
    payload_size = 0
    for _ in range(4):
        write_text(BUILD_DIR / "catalog.json", catalog(version, vsix_name, install_size, payload_size))
        zip_package(BUILD_DIR, target)
        new_size = target.stat().st_size
        if new_size == payload_size:
            break
        payload_size = new_size

    print(target)


if __name__ == "__main__":
    main()
