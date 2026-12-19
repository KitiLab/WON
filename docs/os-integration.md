# Native OS File-System Integration

WON integrates `.won` source files natively with **Linux** (Ubuntu, Debian, Fedora, Arch, Pop!_OS, openSUSE via freedesktop.org XDG) and **macOS** (Finder, Launch Services, QuickLook preview) so `.won` files display the WON icon, proper file-type labels, and direct Open-With editor associations rather than appearing as generic unknown files.

> **Supported Platforms**: Linux (`x86_64`, `aarch64`) and macOS (`x86_64`, `aarch64`). Windows is not a supported WON target.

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

## Linux (Ubuntu, Debian, Fedora, Arch, GNOME/KDE)

`os-integration/linux/install-linux-mime.sh` registers standard freedesktop.org assets in `${XDG_DATA_HOME:-$HOME/.local/share}` (zero `sudo` required):

| Component | Installed Path | Purpose |
|---|---|---|
| **MIME Type XML** | `~/.local/share/mime/packages/won-language.xml` | Registers `text/x-won` (`*.won`, `sub-class-of text/plain`) |
| **Scalable Icon** | `~/.local/share/icons/hicolor/scalable/mimetypes/text-x-won.svg` | Crisp vector `.won` file icon for Nautilus, Dolphin, Thunar |
| **Multi-Res PNGs** | `~/.local/share/icons/hicolor/{16..256}x{16..256}/mimetypes/text-x-won.png` | Raster fallback icons across all icon sizes |
| **Desktop Handler** | `~/.local/share/applications/won-open.desktop` | Opens `.won` files in VS Code, Cursor, Zed, Sublime, or Neovim |

After installation, the script updates `update-mime-database`, `gtk-update-icon-cache`, `update-desktop-database`, and `xdg-mime default`.

Verify on Linux:

```bash
xdg-mime query filetype examples/tools/wonjq.won
# Expected: text/x-won
```

---

## macOS (Finder, Launch Services & QuickLook)

`os-integration/macos/install-macos-finder.sh` creates and registers a lightweight background bundle `~/Applications/WONFileHandler.app`:

- **Exported UTI**: `dev.kitilab.won-source` (`UTTypeConformsTo`: `public.source-code`, `public.plain-text`), mapped to `.won` and `text/x-won`.
- **Finder Identity**: Shows **"WON Source File"** in Get Info / Kind column and generates `won-file.icns` from multi-resolution `@1x`/`@2x` icons via `iconutil`.
- **QuickLook Preview**: Conforming to `public.plain-text` enables native Spacebar QuickLook source previews in Finder automatically.
- **Launch Services**: Registers via `lsregister -f` and cleans up cleanly on `--uninstall` via `lsregister -u`.
