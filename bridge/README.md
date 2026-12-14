# WON Bridge v1 (`bridge/`)

> **Status**: `IMPLEMENTED` (`v2.0`)
> **Specification**: [ADAPTER-SPEC.md](ADAPTER-SPEC.md)
> **Conformance Suite**: `bridge/verify_bridge.py`

WON Bridge v1 defines a stable, capability-audited C11 ABI boundary for calling native **C++** and **Rust** libraries directly from WON with zero IPC overhead.

## Official v2.0 Reference Adapters

| Adapter | Source Language | Manifest | Safe WON Wrapper | Capabilities |
|---|---|---|---|---|
| **cpp_math** | C++17 | `bridge/adapters/cpp_math/won-bridge.json` | `bridge/adapters/cpp_math/cpp_math.won` | `["ffi"]` |
| **rust_hash** | Rust (`cdylib`) | `bridge/adapters/rust_hash/won-bridge.json` | `bridge/adapters/rust_hash/rust_hash.won` | `["ffi"]` |

## Run Conformance Suite

```bash
python3 bridge/verify_bridge.py --wonc dist/bin/wonc
```
