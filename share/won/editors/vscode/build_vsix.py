#!/usr/bin/env python3
"""Self-contained OPC/VSIX packager for editors/vscode (zero external npm dependencies)."""

import json
import zipfile
from pathlib import Path

EXT_DIR = Path(__file__).resolve().parent
DIST_DIR = EXT_DIR / "dist"
ICON_PNG = EXT_DIR / "icons" / "won-extension-icon.png"


def generate_extension_icon(out_path: Path) -> None:
    """Render a crisp 128x128 obsidian+emerald WON icon PNG for VSIX metadata."""
    if out_path.is_file():
        return
    from PIL import Image, ImageDraw
    size = 128
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle(
        [(4, 4), (size - 5, size - 5)],
        radius=26,
        fill=(11, 18, 24, 255),
        outline=(52, 211, 153, 220),
        width=4,
    )
    # Crisp geometric WON 'W' monogram
    w_pts = [
        (24, 34), (38, 34), (49, 77), (59, 44), (69, 44),
        (79, 77), (90, 34), (104, 34), (86, 96), (73, 96),
        (64, 65), (55, 96), (42, 96),
    ]
    draw.polygon(w_pts, fill=(52, 211, 153, 255))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    img.save(out_path, "PNG", optimize=True)


def build_vsix() -> Path:
    generate_extension_icon(ICON_PNG)
    pkg = json.loads((EXT_DIR / "package.json").read_text(encoding="utf-8"))
    publisher = pkg["publisher"]
    name = pkg["name"]
    version = pkg["version"]
    display_name = pkg["displayName"]
    description = pkg["description"]
    repo_url = pkg.get("repository", {}).get("url", "https://github.com/KitiLab/WON")

    content_types = """<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json"/>
  <Default Extension=".js" ContentType="application/javascript"/>
  <Default Extension=".md" ContentType="text/markdown"/>
  <Default Extension=".svg" ContentType="image/svg+xml"/>
  <Default Extension=".png" ContentType="image/png"/>
  <Default Extension=".vsixmanifest" ContentType="text/xml"/>
  <Default Extension=".txt" ContentType="text/plain"/>
</Types>
"""

    vsix_manifest = f"""<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011" xmlns:d="http://schemas.microsoft.com/developer/vsx-schema-design/2011">
  <Metadata>
    <Identity Language="en-US" Id="{name}" Version="{version}" Publisher="{publisher}"/>
    <DisplayName>{display_name}</DisplayName>
    <Description xml:space="preserve">{description}</Description>
    <Tags>won,kats,systems,lsp,icon-theme</Tags>
    <Categories>Programming Languages,Snippets,Themes</Categories>
    <GalleryFlags>Public</GalleryFlags>
    <Properties>
      <Property Id="Microsoft.VisualStudio.Code.Engine" Value="{pkg['engines']['vscode']}"/>
      <Property Id="Microsoft.VisualStudio.Services.Links.Source" Value="{repo_url}"/>
      <Property Id="Microsoft.VisualStudio.Services.Links.GitHub" Value="{repo_url}"/>
    </Properties>
    <License>extension/LICENSE</License>
    <Icon>extension/icons/won-extension-icon.png</Icon>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code"/>
  </Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/>
    <Asset Type="Microsoft.VisualStudio.Services.Content.Details" Path="extension/README.md" Addressable="true"/>
    <Asset Type="Microsoft.VisualStudio.Services.Content.License" Path="extension/LICENSE" Addressable="true"/>
    <Asset Type="Microsoft.VisualStudio.Services.Icons.Default" Path="extension/icons/won-extension-icon.png" Addressable="true"/>
  </Assets>
</PackageManifest>
"""

    DIST_DIR.mkdir(parents=True, exist_ok=True)
    out_vsix = DIST_DIR / f"{publisher}.{name}-{version}.vsix"

    include_files = [
        "package.json",
        "extension.js",
        "language-configuration.json",
        "README.md",
        "LICENSE",
        "syntaxes/won.tmLanguage.json",
        "snippets/won.json",
        "icons/won-icon-theme.json",
        "icons/won-dark.svg",
        "icons/won-light.svg",
        "icons/won-file-dark.svg",
        "icons/won-file-light.svg",
        "icons/won-extension-icon.png",
    ]

    with zipfile.ZipFile(out_vsix, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("[Content_Types].xml", content_types)
        zf.writestr("extension.vsixmanifest", vsix_manifest)
        for rel in include_files:
            src = EXT_DIR / rel
            if not src.exists():
                raise FileNotFoundError(f"Missing VSIX file: {src}")
            zf.write(src, f"extension/{rel}")

    print(f"Built VSIX: {out_vsix} ({out_vsix.stat().st_size} bytes)")
    return out_vsix


if __name__ == "__main__":
    build_vsix()
