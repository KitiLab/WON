# Standard Library Architecture & Deep-Dive Guide (`std/`)

While the [55-Module Reference](stdlib.md) gives you a fast lookup table across every module in `std/`, this guide explains **how WON's core library families are engineered**, why each exists, their exact types and return contracts, error-handling semantics, performance characteristics, and platform boundaries.

> **Verification Guarantee**: Every API documented here exists in `std/` as of `v4.6.0` (`4.6.A`) and is compiled and verified on both **KATS NOVA Native** (`x86_64` & `aarch64`) and **`--backend-c`** under ASan, LSan, and UBSan.

---

## 1. `std::security::seal` — Silicon + Kernel Seal

### What It Does & Why It Exists
`std::security::seal` provides layered memory-disclosure defense (`SecretVault`), immutable memory pages (`mseal_ro`), and irreversible kernel syscall/filesystem/network lockdown (`seccomp-bpf` + Landlock LSM) directly from safe, zero-`unsafe` WON code. It eliminates the need for external wrapper scripts or ad-hoc C syscalls when handling keys, tokens, or untrusted inputs.

### Architecture & Responsibilities
- **`SecretVault`**: Allocates page-aligned memory pinned via `mlock()` and excluded from core dumps via `MADV_DONTDUMP`. On Intel CPUs with MPK/PKU (`WRPKRU`), each read/write toggles a per-thread hardware protection key in **~25.5 ns/op**. On non-PKU CPUs (including ARM64 and macOS), it falls back to spinlock-serialized `mprotect(PROT_NONE)` windows.
- **Immutable Pages (`mseal_ro`)**: Wraps Linux 6.10+ `mseal()` so sealed pages reject `mprotect(RW)`, `munmap()`, and `mremap()` with `EPERM`.
- **Kernel Profiles**: Composes `seccomp-bpf` filters and Landlock LSM rulesets, plus fail-closed capability probing (`status()`, `require()`, `require_or_abort()`).

### Core Types & Functions
| Symbol | Parameters | Return | Purpose |
|---|---|---|---|
| `seal::vault_new` | `size: u64` | `SecretVault` | Allocates page-aligned locked vault |
| `seal::vault_write_str` | `v: &SecretVault, off: u64, s: &str` | `bool` | Copies bytes into vault within hardware/PROT_NONE window |
| `seal::vault_read_string` | `v: &SecretVault, off: u64, len: u64` | `String` | Reads secret bytes into owned `String` |
| `seal::vault_destroy` | `v: &mut SecretVault` | `unit` | Zeroizes memory and unmaps vault |
| `seal::lockdown_compute_only` | *(none)* | `bool` | Irreversibly blocks `execve`, `socket`, `openat`, `ptrace`, `W+X` |
| `seal::lockdown_network_server` | *(none)* | `bool` | Blocks `execve`, `ptrace`, `W+X` while allowing sockets |
| `seal::lockdown_cli_tool` | *(none)* | `bool` | Blocks `socket`, `ptrace`, `W+X` while allowing local file I/O |
| `seal::landlock_allow_dir` | `path: &str, flags: u64` | `bool` | Allow-lists a directory tree in Landlock LSM |
| `seal::status` | *(none)* | `SealStatus` | Returns `has_pku`, `has_mseal`, `has_seccomp`, `has_landlock`, `landlock_abi` |

### Error Handling, Performance & Platform Boundaries
- **Error Handling**: Write/lockdown calls return `bool`. Use `seal::require(mask)` or `seal::require_or_abort(mask)` to fail closed when specific hardware/kernel guarantees are mandatory.
- **Performance**: `WRPKRU` key transitions cost ~25.5 ns/op; `PROT_NONE` fallback costs ~1 µs per copy window and is process-wide during the brief copy.
- **Platform Notes**: `seccomp-bpf`, Landlock LSM, and `mseal()` are Linux kernel features (Linux 6.10+ for `mseal()`). On macOS, `SecretVault` uses `mlock` + `PROT_NONE` fallback and `status()` accurately reports unavailable Linux-specific flags so callers never assume false guarantees.

---

## 2. `std::collections` & `std::algo::sort` — High-Throughput Data Structures

### What They Do & Why They Exist
Provides deterministic, zero-GC containers (`I64Buf`, `ByteBuf`, `Vec[T]`, `HashMapI64`, `HashSetI64`, `DequeI64`, `MinHeapI64`, `BitSet`) and in-place sorting/searching (`std::algo::sort`) engineered specifically for KATS NOVA's SIMD and cache-line optimizations.

### Architecture & Responsibilities
- **`vec.won`**: Contiguous growth buffers with checked integer overflow guards and 2 MB Transparent Huge Page (THP) backing for large allocations. KATS NOVA recognizes contiguous fill/sum loops and vectorizes them with 64-byte (`4× v128`) SSE2/NEON instructions.
- **`hashmap.won`**: 16-way SwissTable SIMD control-byte probing with golden-ratio Fibonacci hashing (`3.724 ms` on `hashmap_100k`, #1 against C, C++17, and Rust).
- **`deque.won`, `heap.won`, `hashset.won`, `bitset.won`**: O(1) ring-buffer deque, binary min-heap, open-addressed set, and packed 64-bit word bitset.
- **`std::algo::sort`**: In-place hybrid quicksort/insertion sort with binary search, reversal, and sorted deduplication.

### Usage Example & Error Handling
Scalar pop/peek operations return `Option[i64]` (`Option::None` when empty, never panicking or returning unguarded garbage):

```python
import std::algo::sort
import std::collections::deque
import std::collections::heap
import std::collections::vec

fn main() -> i32:
    var xs = vec::i64buf_new()
    let _ = vec::i64buf_push(&mut xs, 30)
    let _ = vec::i64buf_push(&mut xs, 10)
    let _ = vec::i64buf_push(&mut xs, 20)
    sort::sort_i64(&mut xs)
    println(f"idx(20) = {sort::binary_search_i64(&xs, 20)}")
    vec::i64buf_free(&mut xs)

    var hp = heap::heap_new()
    heap::heap_push(&mut hp, 99)
    heap::heap_push(&mut hp, 5)
    println(f"min = {heap::heap_pop(&mut hp).unwrap_or(-1)}")
    heap::heap_free(&mut hp)
    return 0
```

---

## 3. `std::strings::string`, `std::text::csv` & `std::json::json` — Text & Data Processing

### What They Do & Why They Exist
Eliminates manual pointer/length juggling in CLI tools and services by providing an owned, method-rich `String` (`impl String:`), a pure-WON RFC 4180 CSV parser, and a full DOM JSON parser with dot-path querying (`query_path`) and pretty-printing.

### Core Contracts
- **`String` (`std::strings::string`)**: Heap-owned UTF-8 buffer with `.len()`, `.is_empty()`, `.append(&other)`, `.trim()`, `.to_lower()`, `.to_upper()`, `.find(&needle)`, `.slice(a, b)`, `.eq(&other)`, `.println()`, `.eprintln()`, and deterministic `.release()`.
- **`std::json::json`**: `parse_string(&raw)` returns a `JsonDoc`; check `json::doc_is_ok(&doc)` before querying. `query_path(&doc, &path)` traverses nested objects and array indices (e.g., `"ports.1"`) and returns `-1` on miss. Scalar extractors (`as_i64`, `as_bool`) return `Option[T]`.
- **`std::text::csv`**: Handles quoted fields containing commas, escaped `""` quotes, and both CRLF and LF line endings. `csv_parse_i64(&field)` returns `Option[i64]`.

### Performance & Platform Notes
- Pure WON implementation (zero C JSON/CSV library dependencies), identical behavior across Linux and macOS (`x86_64` & `aarch64`), verified leak-free under ASan/LSan.

---

## 4. `std::crypto` & `std::encoding` — Cryptography, Checksums & Formats

### What They Do & Why They Exist
Provides pure-WON FIPS 180-4 SHA-256, RFC 2104/4231 HMAC-SHA256, constant-time string comparison (`ct_eq_string`), IEEE 802.3 CRC-32, FNV-1a, OS-backed CSPRNG + RFC 4122 `uuid_v4`, and standard Base64/Hex/URL/INI/PackBits RLE codecs with zero OpenSSL or third-party C dependencies.

### Security & Error Handling
- Always use `sha256::ct_eq_string(&computed, &expected)` when verifying HMACs to prevent timing side-channels.
- `uuid::csprng_bytes` / `uuid_v4` draws entropy directly from OS CSPRNG (`getrandom` / `arc4random_buf`) rather than a predictable PRNG.
- Validate untrusted hex strings with `hex::hex_is_valid(&s)` before decoding.

---

## 5. `std::sync` & `std::net` — Zero-GIL Concurrency & Networking

### What They Do & Why They Exist
Delivers true multi-core parallelism without a Global Interpreter Lock (`pthread` `Scope`, `AtomicI64`, `Mutex[T]`, bounded `ChanI64`, and lock-free cache-line-aligned `SpscI64`) alongside POSIX TCP/UDP sockets, non-blocking `poll(2)` multiplexing, and an HTTP/1.1 client/server.

### Safety, Performance & Platform Notes
- **ThreadSanitizer Verified**: Concurrency primitives are continuously tested under TSan with **0 data races**.
- **Network Hardening**: TCP sends use `MSG_NOSIGNAL` (Linux) / `SO_NOSIGPIPE` (macOS) to prevent `SIGPIPE` process crashes, and `std::net::http` blocks header injection and request smuggling.

---

## 6. `std::python` & `std::math::tensor` / `std::gpu` — Polyglot AI & Compute

### What They Do & Why They Exist
Bridges WON's native zero-GC performance directly into the Python ML ecosystem without serialization or IPC:
- **`std::python::cpython`**: In-process CPython embedding exporting `I64Buf` directly as `PyMemoryView` (`bind_i64buf_zerocopy`). Always delete Python views (`del v, won_tensor`) and call `cpython::finalize()` before freeing the backing WON buffer.
- **`std::python::arrow` & `dlpack`**: Zero-copy Apache Arrow C Data Interface and DLPack v1.0 `DLManagedTensor` adapters.
- **`std::math::tensor` & `std::gpu::gpu`**: AVX2/NEON SIMD linear algebra (`dot_f64`, `cosine_sim_f64`, tiled `matmul_f64`, `bf16`/`f16`) and CUDA-free portable GPU compute emitting Apple Metal MSL and WebGPU WGSL kernels.

---

## 7. `std::text::regex`, `std::encoding::{toml,yaml}` & `std::net::ws` (`4.6.Z-nova`)

### What They Do & Why They Exist
Added in `4.6.Z-nova` (bringing the standard library to **59 zero-`unsafe`-callable modules** and **508 public functions**), these four pure-WON modules eliminate external C dependencies for pattern matching, configuration manifests, and RFC 6455 WebSocket framing — and directly power the `wonsandbox` and `wonlogd` flagship applications.

### Verified Public APIs

- **`std::text::regex`** — Lightweight pure-WON regular expression engine (literals, `.`, `^`, `$`, `*`, `+`, `?`, character classes):
  - `regex::is_match(pat: &str, text: &str) -> bool`
  - `regex::find_start(pat: &str, text: &str) -> i64` (returns starting byte index or `-1` on miss)
- **`std::encoding::toml`** — Pure-WON TOML section/key reader (used by `won.toml` and `wonsandbox` capability manifests):
  - `toml::toml_get_raw(doc: &str, target_section: &str, target_key: &str) -> string::String`
  - `toml::toml_get_str(doc: &str, section: &str, key: &str) -> string::String`
  - `toml::toml_get_i64(doc: &str, section: &str, key: &str, default_val: i64) -> i64`
  - `toml::toml_get_bool(doc: &str, section: &str, key: &str, default_val: bool) -> bool`
- **`std::encoding::yaml`** — Pure-WON YAML key/list reader for DevOps configs and pipeline manifests:
  - `yaml::yaml_get_str(doc: &str, target_key: &str) -> string::String`
  - `yaml::yaml_list_count(doc: &str) -> i64`
- **`std::net::ws`** — RFC 6455 WebSocket handshake and frame codec:
  - `ws::ws_handshake_response(accept_key: &str) -> string::String`
  - `ws::ws_encode_text_frame(payload: &str) -> string::String`
  - `ws::ws_frame_opcode(frame: &string::String) -> u8`
  - `ws::ws_frame_is_fin(frame: &string::String) -> bool`
  - `ws::ws_unmask(masked: &string::String, k0: u8, k1: u8, k2: u8, k3: u8) -> string::String`

### Safety & Verification Notes
- All four modules contain **zero `unsafe`** blocks in their public API surface and compile natively under KATS NOVA across Linux and macOS (`x86_64` and `aarch64`).
- Continuously verified by `tests/test_4_6_z_swarm_suite.py` and indexed automatically in `docs/llms.txt` and `docs/llms-full.txt` via `python3 tools/gen_ai_specs.py --check`.
