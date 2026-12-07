# WON Phase 2 — Reproducible Native Performance Baselines

> **Harness**: [`tools/bench_phase2_native.py`](../../tools/bench_phase2_native.py)  
> **Host Measured**: `Darwin x86_64 25.6.0` (`macos-x86_64`, Apple Clang `21.0.0`, Go `1.27.4`)  
> **Compiler**: `wonc version 0.2.0-phase2 (Phase 2 (Multi-Target Core Compiler))`

## Measured Native Timings (`macos-x86_64`)

| Application | Cold Build (ms, median of 3) | Cached Build (ms, median of 5) | Native Exec (ms, median of 10) | Mach-O Binary Size (bytes) |
| :--- | ---: | ---: | ---: | ---: |
| `multi_mod_app` | 184.51 | 62.45 | 4.67 | 8,776 |
| `zlib_compression` | 296.72 | 171.68 | 5.00 | 8,840 |
| `sqlite_app` | 507.55 | 390.96 | 4.67 | 8,520 |

> **Notes**:
> - `linux-x86_64-gnu` and `macos-arm64` native timings are not measured locally on this `macos-x86_64` host and are verified via GitHub Actions CI runners (WP10).
> - `sqlite_app` cached build includes `bindgen.CalculateCompositeFingerprint` (`clang -MM`) over SDK `<sqlite3.h>` because no pre-generated `sqlite3_binding.json` cache file is checked into the repo.
