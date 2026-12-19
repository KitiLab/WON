# WON 4.7.B Performance & Optimization Report

All measurements below were captured live on Linux `x86_64` using the converged `4.7.B` toolchain (`wonc_47b`, `won_47b`) compared against the `4.7.A` seed baseline (`wonc`).

## Optimizations Implemented in `4.7.B`

1. **O(1) Primitive Drop Fast-Path (`compiler/wonc/codegen/c11.won`)**: Short-circuits `canon_has_drop` for all primitive and pointer types (`i8..i128`, `u8..u128`, `f32`/`f64`, `bool`, `char`, `str`, `unit`, `*T`) before scanning top-level declarations.
2. **Pre-Sized Base64 Buffers (`std/encoding/base64.won`)**: Pre-reserves `(n / 4) * 3` output bytes in `base64_decode` to eliminate incremental reallocations.
3. **Bounded Regex Backtracking (`std/text/regex.won`)**: Enforces a single global step budget across `find_start` plus early abort inside quantifier loops, eliminating quadratic ReDoS amplification on non-matching inputs.
4. **Zero-Copy MCP Out-Params (`compiler/won/main.won`)**: Eliminated unnecessary `String` struct-return copies in `mcp_exec_timeout_ex`.

## Live Benchmark Results (Linux `x86_64`)

| Benchmark | Baseline (`4.7.A`) | `4.7.B` | Delta / Notes |
|---|---|---|---|
| `wonc check compiler/won/main.won` (median of 3) | 28.9 ms | **21.9 ms** | **-24.2% faster** |
| `wonc build --backend-c compiler/won/main.won` (median of 2) | 2,365.4 ms | 2,402.4 ms | Within noise (+1.5%, includes PIE + Full RELRO) |
| `wonc` self-host Stage 2 emit+cc (`compiler/wonc/main.won`) | — | 25.54 s | Bit-identical to Stage 3 (25.80 s) |
| `won` CLI `--release --backend-c` build | — | 2.89 s | 198,704 B PIE+RELRO binary |
| MCP `won_stdlib_lookup("hashmap_get")` (median of 5) | — | **1.8 ms** | Native C11 directory walk |
| MCP `won_test_snippet` full compile + sealed run (median of 3) | — | **159.7 ms** | End-to-end JSON-RPC roundtrip |
| Stdlib bundle (2,000x Base64 + 500x HMAC-SHA256 + 200x ReDoS regex) | — | **125.0 ms** | `--release --backend-c` |
