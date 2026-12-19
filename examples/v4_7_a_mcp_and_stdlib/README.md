# WON 4.7.A Examples: Pure-Stdlib Sealed Execution & MCP `2026-07-28`

## 1. Compile & Run Pure-Stdlib Sealed Binary

```bash
wonc build --release --allow-caps=stdlib --seal-caps \
  -o /tmp/sealed_stdlib_demo \
  examples/v4_7_a_mcp_and_stdlib/sealed_stdlib_demo.won
/tmp/sealed_stdlib_demo
```

Expected output:

```text
42
1
64
```

This binary uses `std::collections::vec`, `std::collections::hashmap`, `std::strings::string`, and `std::crypto::sha256` while running under strict default-deny `seccomp-BPF` (`--seal-caps`) with zero filesystem, network, process, or environment access.

## 2. OpenCode MCP `2026-07-28` Configuration

Copy `examples/v4_7_a_mcp_and_stdlib/opencode.json` to `~/.config/opencode/opencode.json` (replacing `<you>` with your username). No `"protocol": "legacy"`, no `stdbuf` wrapper, and no fixed `cwd` are required.

## 3. Experimental Formal Verification Checker

```bash
python3 experimental/formal_verify/test_checker.py
```

See [docs/mcp.md](../../docs/mcp.md) and [docs/architecture/formal-verification/OVERVIEW.md](../../docs/architecture/formal-verification/OVERVIEW.md).
