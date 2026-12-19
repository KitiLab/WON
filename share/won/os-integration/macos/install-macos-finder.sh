#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
MODE="install"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --uninstall) MODE="uninstall" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: $0 [--uninstall] [--dry-run]"
      echo "Registers .won files (dev.kitilab.won-source UTI, Finder icon, QuickLook plain-text preview, Open-With) on macOS via ~/Applications/WONFileHandler.app."
      exit 0
      ;;
  esac
done

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

APP_DIR="$HOME/Applications/WONFileHandler.app"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
PREBUILT_ICNS="$SCRIPT_DIR/won-file.icns"

if [ "$MODE" = "uninstall" ]; then
  if [ -d "$APP_DIR" ]; then
    [ -x "$LSREGISTER" ] && run_cmd "$LSREGISTER" -u "$APP_DIR" || true
    run_cmd rm -rf "$APP_DIR"
    echo "[WON] Removed macOS Finder registration ($APP_DIR)."
  else
    echo "[WON] Nothing to remove ($APP_DIR not found)."
  fi
  exit 0
fi

run_cmd mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

if [ "$DRY_RUN" -eq 0 ]; then
  cat > "$APP_DIR/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>won-open</string>
  <key>CFBundleIdentifier</key>
  <string>dev.kitilab.won-file-handler</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>WONFileHandler</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>4.6.0</string>
  <key>CFBundleVersion</key>
  <string>4.6.0</string>
  <key>LSBackgroundOnly</key>
  <true/>
  <key>CFBundleDocumentTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeName</key>
      <string>WON Source File</string>
      <key>CFBundleTypeRole</key>
      <string>Editor</string>
      <key>CFBundleTypeIconFile</key>
      <string>won-file.icns</string>
      <key>LSHandlerRank</key>
      <string>Owner</string>
      <key>LSItemContentTypes</key>
      <array>
        <string>dev.kitilab.won-source</string>
      </array>
    </dict>
  </array>
  <key>UTExportedTypeDeclarations</key>
  <array>
    <dict>
      <key>UTTypeIdentifier</key>
      <string>dev.kitilab.won-source</string>
      <key>UTTypeDescription</key>
      <string>WON Source File</string>
      <key>UTTypeIconFile</key>
      <string>won-file.icns</string>
      <key>UTTypeConformsTo</key>
      <array>
        <string>public.source-code</string>
        <string>public.plain-text</string>
      </array>
      <key>UTTypeTagSpecification</key>
      <dict>
        <key>public.filename-extension</key>
        <array>
          <string>won</string>
        </array>
        <key>public.mime-type</key>
        <array>
          <string>text/x-won</string>
        </array>
      </dict>
    </dict>
  </array>
</dict>
</plist>
PLIST

  cat > "$APP_DIR/Contents/MacOS/won-open" << 'LAUNCHER'
#!/usr/bin/env bash
for app in "Visual Studio Code" "Cursor" "Zed" "Sublime Text"; do
  if [ -d "/Applications/$app.app" ]; then
    exec open -a "$app" "$@"
  fi
done
exec open -t "$@"
LAUNCHER
  chmod +x "$APP_DIR/Contents/MacOS/won-open"

  if [ -f "$PREBUILT_ICNS" ]; then
    cp "$PREBUILT_ICNS" "$APP_DIR/Contents/Resources/won-file.icns"
  elif command -v python3 >/dev/null 2>&1 && python3 -c "import PIL" >/dev/null 2>&1 && command -v iconutil >/dev/null 2>&1; then
    ICONSET="$(mktemp -d)/won-file.iconset"
    mkdir -p "$ICONSET"
    python3 - "$ICONSET" << 'PYEOF'
import sys
from pathlib import Path
from PIL import Image, ImageDraw

out_dir = Path(sys.argv[1])
sizes = [
    ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
]
for name, sz in sizes:
    img = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pad = max(1, sz // 10)
    r = max(3, sz // 7)
    d.rounded_rectangle([(pad, pad), (sz - pad - 1, sz - pad - 1)], radius=r,
                        fill=(11, 18, 24, 255), outline=(52, 211, 153, 235), width=max(1, sz // 24))
    s = sz / 64.0
    pts = [
        (13*s, 19*s), (20*s, 19*s), (25*s, 39*s), (30*s, 23*s), (34*s, 23*s),
        (39*s, 39*s), (44*s, 19*s), (51*s, 19*s), (43*s, 48*s), (36*s, 48*s),
        (32*s, 33*s), (28*s, 48*s), (21*s, 48*s),
    ]
    d.polygon(pts, fill=(52, 211, 153, 255))
    img.save(out_dir / name, "PNG", optimize=True)
PYEOF
    iconutil -c icns "$ICONSET" -o "$APP_DIR/Contents/Resources/won-file.icns" || true
    rm -rf "$(dirname "$ICONSET")"
  fi

  [ -x "$LSREGISTER" ] && "$LSREGISTER" -f "$APP_DIR" || true
  command -v qlmanage >/dev/null 2>&1 && qlmanage -r >/dev/null 2>&1 || true
  echo "[WON] macOS Finder UTI (dev.kitilab.won-source), icon, and QuickLook preview registered."
else
  echo "[dry-run] Would generate $APP_DIR/Contents/Info.plist, install won-file.icns, and register via lsregister."
fi
