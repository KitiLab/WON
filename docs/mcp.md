# WON Native MCP Server (`4.7.A`)

WON ships a zero-dependency, native Model Context Protocol (MCP) server built directly into `won mcp` (no Python, Node.js, or Go runtime required).

## Quick Setup (OpenCode — Zero `"protocol": "legacy"`)

Starting in **`4.7.A`**, `won mcp` natively implements the MCP **`2026-07-28`** `server/discover` and stateless per-request `_meta` protocol alongside legacy **`2025-03-26`** and **`2024-11-05`** handshakes.

Add WON to `~/.config/opencode/opencode.json` without `stdbuf`, without a fixed `cwd`, and without `"protocol": "legacy"`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "won": {
        "type": "local",
        "command": ["/home/<you>/.won/bin/won", "mcp"]
      }
    }
  }
}
```

## Protocol Support

- **Modern (`2026-07-28`)**:
  - `server/discover` returning `resultType: "complete"`, `supportedVersions: ["2026-07-28", "2025-03-26", "2024-11-05"]`, `capabilities: {"tools": {}}`, `ttlMs: 3600000`, `cacheScope: "public"`, and `_meta["io.modelcontextprotocol/serverInfo"] = {"name": "won", "version": "4.7.A"}`.
  - Stateless `tools/list` and `tools/call` with per-request `_meta["io.modelcontextprotocol/protocolVersion"]` and `structuredContent`.
  - Returns JSON-RPC error **`-32022`** (`Unsupported protocol version`) with `data: {"supported": [...], "requested": "..."}` for unsupported versions.
- **Legacy (`2025-03-26`, `2024-11-05`)**: Full `initialize`, `notifications/initialized`, `ping`, `tools/list`, `tools/call`, and `shutdown` support.
- **Transport Hardening**: Unbuffered stdout + explicit `fflush` after every response, string and integer JSON-RPC `id` preservation, 2 MiB line cap, and structurally aware JSON field parsing immune to spoofed keys inside source strings.

## Tools Reference

### 1. `won_stdlib_lookup`
Native C11 recursive `*.won` declaration searcher (`pub fn`, `pub struct`, `pub enum`, `pub trait`, `pub const`)—zero `grep`, zero shell execution, and zero `README.md` noise.

- **Arguments**: `query` (required, 1–256 bytes), `module` (optional filter, e.g. `collections/hashmap`), `limit` (1–50, default 20), `offset` (default 0).
- **Ranking**: Case-insensitive exact > qualified > prefix > module > substring > multi-token (`hashmap_get` resolves `hashmap_i64_get`; `collections/hashmap` returns `std/collections/hashmap.won` declarations).

### 2. `won_check`
Runs `wonc check --format=json` on either `source` or relative workspace `path` (mutually exclusive). Normal compiler diagnostics return structured JSON with `isError: false`.

### 3. `won_seal_audit`
Runs `wonc audit --format=json` on either `source` or relative workspace `path` (mutually exclusive), reporting capabilities, `unsafe:` blocks, C imports, and `--seal-caps` requirements.

### 4. `won_test_snippet`
Compiles and executes a capability-sealed WON snippet in a private `0700` temp directory with strict `seccomp-BPF` (`--seal-caps`), `RLIMIT_AS=256 MiB`, `RLIMIT_FSIZE=0`, `RLIMIT_NOFILE=64`, `RLIMIT_CPU`, process-group timeout kill, and sanitized `envp`.

- **Arguments**:
  - `source` (required): Inline WON source code.
  - `allow_caps` (optional): `"stdlib"` (default — allows vetted pure compute `std/` modules such as `vec`, `hashmap`, `string`, `json`, `sha256`, `regex`, `toml`, `uuid`, `csv` while blocking `fs`, `net`, `process`, `env`, user `unsafe:`, and user `#import` with `WON-CAP-001`) or `"none"` (zero imports). Any other capability value is rejected with `status: "policy_rejected"`.
  - `timeout_ms` (optional): `100..10000` (default `5000`).
- **Structured Result (`isError: false` for expected compile/runtime/timeout outcomes)**:
  ```json
  {
    "status": "ok | compile_error | runtime_error | timeout | resource_limit",
    "compiler_version": "4.7.A",
    "allow_caps": "stdlib",
    "exit_code": 0,
    "stdout": "...",
    "stderr": "...",
    "duration_ms": 12,
    "output_truncated": false,
    "diagnostics": {}
  }
  ```


## WON 4.7.B Hardening

WON `4.7.B` reports `serverInfo.version: "4.7.B"`, enforces bounded 2 MiB stdin reads, strict JSON key/surrogate/control-char parsing, `lstat()` + depth-16 `won_stdlib_lookup` walks, `FD_CLOEXEC` + `setpgid` process supervision, and UTF-8 sanitized `won_test_snippet` output.
