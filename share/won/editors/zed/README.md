# WON Programming Language for Zed (`v4.6.0` / `4.6.A`)

Official Zed extension wiring `.won` files to the native **`won lsp`** language server with automatic toolchain discovery (`PATH`, `$WON_HOME/bin/won`, `~/.won/bin/won`).

## Install as a Dev Extension in Zed

1. Open Zed → Command Palette (`Cmd+Shift+P` / `Ctrl+Shift+P`) → **zed: install dev extension**.
2. Select the `editors/zed` directory in your WON checkout.

## Build & Run Tasks (`~/.config/zed/tasks.json`)

Add WON build, run, and Silicon + Kernel Seal tasks to Zed:

```json
[
  {
    "label": "WON: Build & Run Current File",
    "command": "wonc",
    "args": ["build", "-o", "/tmp/won_zed_out", "$ZED_FILE", "&&", "/tmp/won_zed_out"],
    "use_new_terminal": false
  },
  {
    "label": "WON: Sealed Build (--seal-caps)",
    "command": "wonc",
    "args": ["build", "--seal-caps", "-o", "/tmp/won_zed_sealed", "$ZED_FILE"]
  },
  {
    "label": "WON: Audit Capabilities",
    "command": "wonc",
    "args": ["audit", "$ZED_FILE"]
  }
]
```
