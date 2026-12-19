<!-- Auto-synced from std/README.md by tools/sync_docs_site.py -->

# WON Standard Library Reference (`std/` — 55 Core Modules)

> **Release**: `v4.6.0` / `4.6.A` (`Edition 2026`, 100% Go-Free Self-Hosted)  
> **Design Guarantee**: Every high-level module exposes a **zero-`unsafe`-callable API** verified on both **KATS NOVA Native** and **`--backend-c`** under AddressSanitizer, LeakSanitizer, and UndefinedBehaviorSanitizer.

---

## Quick Jump

- [Core & Memory (5)](#core--memory-5-modules)
- [Collections & Algorithms (7)](#collections--algorithms-7-modules)
- [Strings, Text & CLI (7)](#strings-text--cli-7-modules)
- [Encoding, Serialization & Compression (6)](#encoding-serialization--compression-6-modules)
- [Cryptography, Checksums & Randomness (5)](#cryptography-checksums--randomness-5-modules)
- [Filesystem, I/O, Env, Process, Time & Logging (10)](#filesystem-io-environment-process-time--logging-10-modules)
- [Security, Concurrency & Networking (8)](#security-concurrency--networking-8-modules)
- [Math, GPU, Python Interop & Testing (7)](#math-gpu-python-interop--testing-7-modules)

---

## Core & Memory (5 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/core/memory.won` | `import std::core::memory` | Low-level checked allocation and copy primitives |
| `std/core/math.won` | `import std::core::math` | `min`, `max`, `clamp`, `abs`, `gcd_u64`, `pow_u64`, `popcount` |
| `std/core/bytes.won` | `import std::core::bytes` | Bounds-checked LE/BE readers: `read_u8`, `read_u16_le`, `read_u32_le`, `read_u64_le`, `read_u16_be`, `read_u32_be`, `read_u64_be` |
| `std/mem/arena.won` | `import std::mem::arena` | O(1) nanosecond bump allocator: `Arena`, `arena_alloc`, `arena_reset` |
| `std/collections/arena.won` | `import std::collections::arena` | `BumpArena` and generational `SlotPool` (`pool_new`, `pool_alloc`, `pool_is_alive`, `pool_get`, `pool_set`, `pool_free_slot`) |

---

## Collections & Algorithms (7 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/collections/vec.won` | `import std::collections::vec` | `ByteBuf`, `I64Buf`, `Vec[T]`, `VecHeader[T]`, overflow guards, SIMD `i64buf_sum`/`i64buf_dot` |
| `std/collections/hashmap.won` | `import std::collections::hashmap` | 16-way SwissTable SIMD `HashMapI64` and generic `HashMap[K, V]` |
| `std/collections/deque.won` | `import std::collections::deque` | O(1) ring-buffer `DequeI64`: `deque_new`, `deque_push_front/back`, `deque_pop_front/back`, `deque_peek_front/back`, `deque_free` |
| `std/collections/heap.won` | `import std::collections::heap` | Binary min-heap `MinHeapI64`: `heap_new`, `heap_push`, `heap_pop`, `heap_peek`, `heap_len`, `heap_free` |
| `std/collections/hashset.won` | `import std::collections::hashset` | O(1) `HashSetI64`: `hashset_new`, `hashset_insert`, `hashset_contains`, `hashset_remove`, `hashset_len`, `hashset_free` |
| `std/collections/bitset.won` | `import std::collections::bitset` | Dynamic `BitSet`: `bitset_set`, `bitset_clear`, `bitset_toggle`, `bitset_test`, `bitset_popcount`, `bitset_and_with`, `bitset_or_with` |
| `std/algo/sort.won` | `import std::algo::sort` | Hybrid quicksort/insertion sort: `sort_i64`, `sort_i64_desc`, `is_sorted_i64`, `binary_search_i64`, `reverse_i64`, `dedup_sorted_i64` |

```python
import std::algo::sort
import std::collections::vec

fn main() -> i32:
    var xs = vec::i64buf_new()
    let _ = vec::i64buf_push(&mut xs, 42)
    let _ = vec::i64buf_push(&mut xs, 7)
    let _ = vec::i64buf_push(&mut xs, 19)
    sort::sort_i64(&mut xs)
    println(f"index of 19 = {sort::binary_search_i64(&xs, 19)}")
    vec::i64buf_free(&mut xs)
    return 0
```

---

## Strings, Text & CLI (7 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/strings/string.won` | `import std::strings::string` | Owned `String` + `impl String:` methods (`len`, `is_empty`, `byte_at`, `push_byte`, `push_str`, `append`, `trim`, `to_lower`, `to_upper`, `find`, `slice`, `eq`, `print`, `println`, `eprintln`, `release`) + `string_from_arg` |
| `std/strings/utf8.won` | `import std::strings::utf8` | UTF-8 validation, byte equality, and FNV-1a hashing |
| `std/text/strutil.won` | `import std::text::strutil` | `replace_all`, `count_substr`, `pad_left`, `pad_right`, `repeat_str`, `reverse_string`, `split_count`, `split_at`, `line_count`, `line_at` |
| `std/text/glob.won` | `import std::text::glob` | Wildcard & character-class matcher: `glob_match`, `glob_match_str` (`*`, `?`, `[a-z]`, `[!a-z]`) |
| `std/text/fmt.won` | `import std::text::fmt` | `fmt_hex_u64`, `fmt_bin_u64`, `fmt_bytes_human` (`1.5 MB`), `fmt_thousands_i64` (`-1,234,567`) |
| `std/text/csv.won` | `import std::text::csv` | Pure-WON RFC 4180 CSV parser: `csv_row_count`, `csv_col_count`, `csv_field_at`, `csv_parse_i64` |
| `std/cli/args.won` | `import std::cli::args` | Zero-`unsafe` CLI parser: `cli_wants_help`, `cli_wants_version`, `cli_has_flag`, `cli_flag_value`, `cli_pos_count`, `cli_pos_arg` |

---

## Encoding, Serialization & Compression (6 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/json/json.won` | `import std::json::json` | Full DOM parser, builder, serializer, `parse_string`, dot-path `query_path` (e.g. `user.scores.1`), `pretty_print`, `stringify` |
| `std/encoding/hex.won` | `import std::encoding::hex` | `hex_encode`, `hex_decode`, `hex_is_valid` |
| `std/encoding/base64.won` | `import std::encoding::base64` | RFC 4648 `base64_encode`, `base64_decode`, URL-safe `base64url_encode` |
| `std/encoding/url.won` | `import std::encoding::url` | RFC 3986 `url_encode`, `url_decode`, `query_get` |
| `std/encoding/ini.won` | `import std::encoding::ini` | `.ini` and `.env` parser: `ini_get`, `dotenv_get` |
| `std/compress/rle.won` | `import std::compress::rle` | Binary-safe PackBits lossless compression: `rle_compress`, `rle_decompress` |

```python
import std::json::json
import std::strings::string

fn main() -> i32:
    var raw = string::string_from("{\"service\":\"won\",\"ports\":[8080,8443]}")
    var doc = json::parse_string(&raw)
    var q = string::string_from("ports.1")
    let node = json::query_path(&doc, &q)
    println(f"https = {json::as_i64(&doc, node).unwrap_or(0)}")
    q.release()
    raw.release()
    return 0
```

---

## Cryptography, Checksums & Randomness (5 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/crypto/sha256.won` | `import std::crypto::sha256` | FIPS 180-4 `sha256_raw/hex/str/string`, RFC 2104/4231 `hmac_sha256_raw/hex/str/string`, constant-time `ct_eq_string` |
| `std/crypto/crc32.won` | `import std::crypto::crc32` | IEEE 802.3 `crc32_string`/`crc32_str`, RFC 1950 `adler32_string` |
| `std/crypto/fnv.won` | `import std::crypto::fnv` | Fast non-crypto hashes: `fnv1a_64`, `fnv1a_64_str`, `djb2_64`, `splitmix64` |
| `std/crypto/uuid.won` | `import std::crypto::uuid` | OS CSPRNG (`csprng_bytes`, `csprng_hex`), RFC 4122 `uuid_v4`, `uuid_is_valid` |
| `std/rand/rand.won` | `import std::rand::rand` | Deterministic fast PRNG helpers |

---

## Filesystem, I/O, Environment, Process, Time & Logging (10 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/fs/fs.won` | `import std::fs::fs` | `exists`/`exists_s`, `is_file`, `is_dir`, `file_size`, `mkdir_all`, `remove`, `rename_path`, `copy_file`/`copy_file_s`, `read_to_string`/`read_to_string_s`, `write_string`/`write_string_s`, `append_string`, `list_dir_text`, `temp_path` |
| `std/io/files.won` | `import std::io::files` | Low-level `read_file_bytes`, `write_file_bytes`, `byte_at` |
| `std/io/stdio.won` | `import std::io::stdio` | `write_bytes`, `write_str`, `write_line`, `eprint`, `eprintln`, `read_line` |
| `std/io/buf.won` | `import std::io::buf` | `BufWriter` (`bufwriter_new`, `bufwriter_write_str/string/i64`, `bufwriter_flush_stdout/stderr/file`) + zero-`unsafe` `stdin_read_line` |
| `std/path/path.won` | `import std::path::path` | Path join, basename, and extension helpers |
| `std/env/env.won` | `import std::env::env` | `env_get`, `env_cwd`, `env_argc`, `env_arg_ptr`, `env_arg_len`, `env_arg_eq` |
| `std/process/process.won` | `import std::process::process` | `run_exec` via `posix_spawnp` |
| `std/time/time.won` | `import std::time::time` | `monotonic_ns`, `sleep_ms` |
| `std/time/datetime.won` | `import std::time::datetime` | `unix_now`, `unix_now_ms`, `is_leap_year`, `days_in_month`, `day_of_week`, `format_iso8601_utc`, `format_duration_ms` |
| `std/log/log.won` | `import std::log::log` | Levelled (`log_debug`, `log_info`, `log_warn`, `log_error`) and structured `log_json` ISO-8601 stderr logger |

---

## Security, Concurrency & Networking (8 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/security/seal.won` | `import std::security::seal` | **Silicon + Kernel Seal**: `SecretVault` (`vault_new`, `vault_write_str/string`, `vault_read_string`, `vault_destroy`), `mseal_ro`, `lockdown`, `lockdown_compute_only`, `lockdown_network_server`, `lockdown_cli_tool`, `landlock_allow_dir`, `landlock_allow_tcp_port`, `status`, `require`, `require_or_abort` |
| `std/security/sandbox.won` | `import std::security::sandbox` | OS process hardening (`restrict_no_new_privs`, `harden_process`, `is_hardened`) |
| `std/sync/sync.won` | `import std::sync::sync` | Zero-GIL `pthread` `Scope`, `AtomicI64`, `Mutex[T]`, bounded `ChanI64` |
| `std/sync/spsc.won` | `import std::sync::spsc` | Lock-free cache-line-aligned C11 atomic `SpscI64` ring buffer |
| `std/sync/par.won` | `import std::sync::par` | Parallel work distribution helpers |
| `std/net/tcp.won` | `import std::net::tcp` | POSIX `TcpListener`, `UdpSocket`, `dns_resolve` |
| `std/net/poller.won` | `import std::net::poller` | Portable non-blocking POSIX `poll(2)` event-loop multiplexer |
| `std/net/http.won` | `import std::net::http` | Built-in HTTP/1.1 client & server (`http_get`, `http_post_json`, `http_read_request`, `http_write_response`, `http_write_json`) |

---

## Math, GPU, Python Interop & Testing (7 modules)

| Module | Import | Key Types & Functions |
|---|---|---|
| `std/math/stats.won` | `import std::math::stats` | `sum_i64`, `min_i64`, `max_i64`, `mean_f64`, `variance_f64`, `median_i64`, `percentile_i64` |
| `std/math/tensor.won` | `import std::math::tensor` | IEEE-754 `bf16`/`f16`, AVX2/NEON `dot_f64`, `cosine_sim_f64`, `axpy_f64`, `matmul_f64` |
| `std/gpu/gpu.won` | `import std::gpu::gpu` | CUDA-free portable GPU compute (Apple Metal MSL & WebGPU WGSL shaders) |
| `std/python/cpython.won` | `import std::python::cpython` | In-process GIL-safe CPython embedding with zero-copy `PyMemoryView` |
| `std/python/arrow.won` | `import std::python::arrow` | Apache Arrow C Data Interface zero-copy exchange |
| `std/python/dlpack.won` | `import std::python::dlpack` | DLPack v1.0 zero-copy `DLManagedTensor` export |
| `std/test/assert.won` | `import std::test::assert` | Assertion helpers for `won test` |
