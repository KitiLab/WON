# Native OS File-System Integration

WON integrates `.won` source files natively with **Linux** (Ubuntu, Debian, Fedora, Arch, Pop!_OS, openSUSE via freedesktop.org XDG) and **macOS** (Finder, Launch Services, QuickLook preview) so `.won` files display the WON icon, proper file-type labels, and direct Open-With editor associations rather than appearing as generic unknown files.

> **Supported Platforms**: Linux (`x86_64`, `aarch64`) and macOS (`x86_64`, `aarch64`). Windows is not a supported WON target.
> **Automatic on Install**: `install.sh` runs OS file-system integration automatically by default (pass `--no-os-integration` to skip).

---

## One-Command Setup (Linux & macOS)

From your WON checkout:

```bash
bash os-integration/install-os.sh
```

Preview without making changes (`--dry-run`) or remove cleanly (`--uninstall`):

```bash
bash os-integration/install-os.sh --dry-run
bash os-integration/install-os.sh --uninstall
```

---

## Linux (Ubuntu, Debian, Fedora, Arch, GNOME / KDE / XFCE / Cinnamon)

`os-integration/linux/install-linux-mime.sh` registers standard freedesktop.org assets in `${XDG_DATA_HOME:-$HOME/.local/share}` (zero `sudo` required) and automatically detects your active desktop icon theme (e.g., `Yaru-olive-dark`, `Papirus-Dark`, `Adwaita`, `Breeze`) via `gsettings`, `kreadconfig5`/`kreadconfig6`, `xfconf-query`, and `gtk-3.0/settings.ini` so file managers like Nautilus, Dolphin, and Thunar display the `.won` icon immediately:

| Component | Installed Path | Purpose |
|---|---|---|
| **MIME Type XML** | `~/.local/share/mime/packages/won-language.xml` | Registers `text/x-won` (`*.won`, `sub-class-of text/plain`) |
| **Scalable Icon** | `~/.local/share/icons/{hicolor,<active-theme>}/scalable/mimetypes/text-x-won.svg` | Crisp vector `.won` file icon for Nautilus, Dolphin, Thunar |
| **Multi-Res PNGs** | `~/.local/share/icons/{hicolor,<active-theme>}/{16..256}x{16..256}/mimetypes/text-x-won.png` | Raster fallback icons across all icon sizes |
| **Desktop Handler** | `~/.local/share/applications/won-open.desktop` | Opens `.won` files in VS Code, Cursor, Zed, Sublime, or Neovim |

After installation, the script refreshes `update-mime-database`, `gtk-update-icon-cache` (when present), `update-desktop-database`, and `xdg-mime default`.

Verify on Linux:

```bash
xdg-mime query filetype examples/tools/wonjq.won
```

Expected output: `text/x-won`.

---

## macOS (Finder, Launch Services & QuickLook)

`os-integration/macos/install-macos-finder.sh` creates and registers a lightweight background bundle `~/Applications/WONFileHandler.app`:

- **Exported UTI**: `dev.kitilab.won-source` (`UTTypeConformsTo`: `public.source-code`, `public.plain-text`), mapped to `.won` and `text/x-won`.
- **Zero-Dependency `won-file.icns`**: Uses `iconutil` when available and falls back to a pure-Python Apple `icns` container packer (`ic07`–`ic14` PNG chunks) so `.won` Finder icons work reliably even on headless or minimal macOS installs.
- **QuickLook Preview**: Conforming to `public.plain-text` enables native Spacebar QuickLook source previews in Finder automatically.
- **Launch Services**: Registers via `lsregister -f` and removes cleanly on `--uninstall` via `lsregister -u`.

---

## Continuous CI Verification

Both Linux (`ubuntu-latest`) and macOS (`macos-15`) OS integrations are tested automatically on every push in `.github/workflows/ci.yml` (`Native OS File Integration`), verifying MIME registration (`xdg-mime query filetype` → `text/x-won`), `plutil -lint` on `Info.plist`, valid Apple `icns` magic bytes on `won-file.icns`, Launch Services UTI registration (`dev.kitilab.won-source`), and clean `--uninstall`.
