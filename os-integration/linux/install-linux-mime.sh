#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)"
MODE="install"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --uninstall) MODE="uninstall" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: $0 [--uninstall] [--dry-run]"
      echo "Installs or removes freedesktop.org MIME type (text/x-won), .won icons (hicolor + active desktop theme), and desktop association on Linux (Ubuntu, Debian, Fedora, Arch, KDE, XFCE, etc.)."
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

detect_icon_theme() {
  local theme=""
  if command -v gsettings >/dev/null 2>&1; then
    theme="$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null | tr -d "'" || true)"
    if [ -z "$theme" ]; then
      theme="$(gsettings get org.cinnamon.desktop.interface icon-theme 2>/dev/null | tr -d "'" || true)"
    fi
    if [ -z "$theme" ]; then
      theme="$(gsettings get org.mate.interface icon-theme 2>/dev/null | tr -d "'" || true)"
    fi
  fi
  if [ -z "$theme" ] && command -v xfconf-query >/dev/null 2>&1; then
    theme="$(xfconf-query -c xsettings -p /Net/IconThemeName 2>/dev/null || true)"
  fi
  if [ -z "$theme" ] && command -v kreadconfig6 >/dev/null 2>&1; then
    theme="$(kreadconfig6 --file kdeglobals --group Icons --key Theme 2>/dev/null || true)"
  fi
  if [ -z "$theme" ] && command -v kreadconfig5 >/dev/null 2>&1; then
    theme="$(kreadconfig5 --file kdeglobals --group Icons --key Theme 2>/dev/null || true)"
  fi
  if [ -z "$theme" ] && [ -f "$HOME/.config/kdeglobals" ]; then
    theme="$(awk -F= '/^\[Icons\]/{in_sec=1;next} /^\[/{in_sec=0} in_sec && /^Theme=/{print $2; exit}' "$HOME/.config/kdeglobals" 2>/dev/null || true)"
  fi
  echo "$theme"
}

DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
MIME_DIR="$DATA_HOME/mime/packages"
APPS_DIR="$DATA_HOME/applications"
ICON_SVG="$REPO_ROOT/docs/assets/won-file-icon.svg"
if [ ! -f "$ICON_SVG" ] && [ -f "$REPO_ROOT/won-file-icon.svg" ]; then
  ICON_SVG="$REPO_ROOT/won-file-icon.svg"
elif [ ! -f "$ICON_SVG" ] && [ -f "$REPO_ROOT/share/won/won-file-icon.svg" ]; then
  ICON_SVG="$REPO_ROOT/share/won/won-file-icon.svg"
fi

ACTIVE_THEME="$(detect_icon_theme)"
THEMES=("hicolor")
if [ -n "$ACTIVE_THEME" ] && [ "$ACTIVE_THEME" != "hicolor" ]; then
  THEMES+=("$ACTIVE_THEME")
fi

install_icons_for_theme() {
  local theme="$1"
  local theme_root="$DATA_HOME/icons/$theme"
  local scalable_dir="$theme_root/scalable/mimetypes"

  run_cmd mkdir -p "$scalable_dir"
  if [ -f "$ICON_SVG" ]; then
    run_cmd cp "$ICON_SVG" "$scalable_dir/text-x-won.svg"
  fi

  if [ -f "/usr/share/icons/$theme/index.theme" ] && [ ! -f "$theme_root/index.theme" ]; then
    run_cmd cp "/usr/share/icons/$theme/index.theme" "$theme_root/index.theme"
  fi

  if command -v python3 >/dev/null 2>&1 && python3 -c "import PIL" >/dev/null 2>&1; then
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] Generate PNG icons (16..256px) for theme '$theme'"
    else
      python3 - "$theme_root" << 'PYEOF'
import sys
from pathlib import Path
from PIL import Image, ImageDraw

base = Path(sys.argv[1])
for sz in (16, 24, 32, 48, 64, 128, 256):
    out = base / f"{sz}x{sz}" / "mimetypes" / "text-x-won.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    img = Image.new("RGBA", (sz, sz), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pad = max(1, sz // 10)
    r = max(2, sz // 8)
    d.rounded_rectangle([(pad, pad), (sz - pad - 1, sz - pad - 1)], radius=r,
                        fill=(11, 18, 24, 255), outline=(52, 211, 153, 230), width=max(1, sz // 24))
    s = sz / 64.0
    pts = [
        (13*s, 19*s), (20*s, 19*s), (25*s, 39*s), (30*s, 23*s), (34*s, 23*s),
        (39*s, 39*s), (44*s, 19*s), (51*s, 19*s), (43*s, 48*s), (36*s, 48*s),
        (32*s, 33*s), (28*s, 48*s), (21*s, 48*s),
    ]
    d.polygon(pts, fill=(52, 211, 153, 255))
    img.save(out, "PNG", optimize=True)
PYEOF
    fi
  elif command -v rsvg-convert >/dev/null 2>&1 && [ -f "$ICON_SVG" ]; then
    for sz in 16 24 32 48 64 128 256; do
      run_cmd mkdir -p "$theme_root/${sz}x${sz}/mimetypes"
      run_cmd rsvg-convert -w "$sz" -h "$sz" "$ICON_SVG" -o "$theme_root/${sz}x${sz}/mimetypes/text-x-won.png"
    done
  fi

  command -v gtk-update-icon-cache >/dev/null 2>&1 && run_cmd gtk-update-icon-cache -f -t "$theme_root" || true
}

if [ "$MODE" = "install" ]; then
  run_cmd mkdir -p "$MIME_DIR" "$APPS_DIR"
  run_cmd cp "$SCRIPT_DIR/mime/won-language.xml" "$MIME_DIR/won-language.xml"
  run_cmd cp "$SCRIPT_DIR/applications/won-open.desktop" "$APPS_DIR/won-open.desktop"

  for theme in "${THEMES[@]}"; do
    install_icons_for_theme "$theme"
  done

  command -v update-mime-database >/dev/null 2>&1 && run_cmd update-mime-database "$DATA_HOME/mime"
  command -v update-desktop-database >/dev/null 2>&1 && run_cmd update-desktop-database "$APPS_DIR" || true
  command -v xdg-mime >/dev/null 2>&1 && run_cmd xdg-mime default won-open.desktop text/x-won || true
  command -v kbuildsycoca6 >/dev/null 2>&1 && run_cmd kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
  command -v kbuildsycoca5 >/dev/null 2>&1 && run_cmd kbuildsycoca5 --noincremental >/dev/null 2>&1 || true
  if [ "$DRY_RUN" -eq 0 ] && command -v nautilus >/dev/null 2>&1 && pgrep -x nautilus >/dev/null 2>&1; then
    nautilus -q >/dev/null 2>&1 || true
  fi

  echo "[WON] Linux MIME type (text/x-won), .won icons (${THEMES[*]}), and desktop association installed."
else
  run_cmd rm -f "$MIME_DIR/won-language.xml" "$APPS_DIR/won-open.desktop"
  for theme in "${THEMES[@]}"; do
    theme_root="$DATA_HOME/icons/$theme"
    run_cmd rm -f "$theme_root/scalable/mimetypes/text-x-won.svg"
    for sz in 16 24 32 48 64 128 256; do
      run_cmd rm -f "$theme_root/${sz}x${sz}/mimetypes/text-x-won.png"
    done
    command -v gtk-update-icon-cache >/dev/null 2>&1 && run_cmd gtk-update-icon-cache -f -t "$theme_root" || true
  done
  command -v update-mime-database >/dev/null 2>&1 && run_cmd update-mime-database "$DATA_HOME/mime" || true
  echo "[WON] Linux MIME type and .won icons removed."
fi
