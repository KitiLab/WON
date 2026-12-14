# WON Bridge v1 Adapter Specification

> **Status**: `IMPLEMENTED` (`v2.0`)

Every WON Bridge adapter directory MUST contain:

1. **`won-bridge.json`** — Machine-readable adapter manifest:
   - `bridge_version`: `"1.0"`
   - `name`: Unique adapter identifier (e.g. `"cpp_math"`, `"rust_hash"`)
   - `language`: `"cpp"` | `"rust"` | `"c"`
   - `abi`: `"c11"`
   - `header`: Relative path to the C11 bridge header (`#import <...>`)
   - `won_wrapper`: Relative path to the safe WON module
   - `capabilities`: Explicit capability array (e.g. `["ffi"]`)
   - `ownership`: Explicit buffer ownership contract (`"borrow-only"` or `"caller-frees"`)
2. **C11 ABI Header (`*_bridge.h`)** — Plain `extern "C"` / C11 function signatures using fixed-width integers (`int64_t`, `uint64_t`, `const uint8_t *`).
3. **Safe WON Wrapper (`*.won`)** — Encapsulates all `unsafe:` FFI invocations so consumer WON code stays 100% safe (`0 unsafe` blocks).
4. **Conformance Test** — Verified by `bridge/verify_bridge.py` compiling the native C++/Rust shared library and executing an end-to-end WON consumer program.
