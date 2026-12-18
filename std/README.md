# WON `4.6.A` Standard Library Reference (`std/` — 55 Core Modules)

- **Status**: `IMPLEMENTED` (`v4.6.0` / `4.6.A`, Edition `2026`, 100% Go-Free Self-Hosted)
- **Design Principle**: Every high-level module exposes a **zero-`unsafe`-callable API** verified on both KATS native and `--backend-c` under AddressSanitizer, LeakSanitizer, and UndefinedBehaviorSanitizer.

---

## Core & Memory (5 modules)

- **`std/core/memory.won`**: Low-level checked allocation and copy primitives.
- **`std/core/math.won`**: Integer `min`, `max`, `clamp`, `abs`, `gcd`, `pow`, `popcount`.
- **`std/core/bytes.won`**: Bounds-checked little-endian and big-endian readers (`read_u8`, `read_u16_le`, `read_u32_le`, `read_u64_le`, `read_u16_be`, `read_u32_be`, `read_u64_be`).
- **`std/mem/arena.won`**: O(1) nanosecond bump arena allocator (`Arena`, `arena_alloc`, `arena_reset`).
- **`std/collections/arena.won`**: `BumpArena` and generational `SlotPool` (`pool_new`, `pool_alloc`, `pool_is_alive`, `pool_get`, `pool_set`, `pool_free_slot`).

## Collections & Algorithms (7 modules)

- **`std/collections/vec.won`**: `ByteBuf`, `I64Buf`, `Vec[T]`, `VecHeader[T]` with checked overflow guards and SIMD-accelerated `i64buf_sum`/`i64buf_dot`.
- **`std/collections/hashmap.won`**: 16-way SwissTable SIMD `HashMapI64` and generic `HashMap[K, V]`.
- **`std/collections/deque.won`**: O(1) amortized circular ring-buffer double-ended queue `DequeI64` (`deque_push_front`, `deque_push_back`, `deque_pop_front`, `deque_pop_back`, `deque_peek_front`, `deque_peek_back`).
- **`std/collections/heap.won`**: Binary min-heap priority queue `MinHeapI64` (`heap_push`, `heap_pop`, `heap_peek`, `heap_len`).
- **`std/collections/hashset.won`**: O(1) `HashSetI64` (`hashset_insert`, `hashset_contains`, `hashset_remove`, `hashset_len`).
- **`std/collections/bitset.won`**: Compact dynamic `BitSet` (`bitset_set`, `bitset_clear`, `bitset_toggle`, `bitset_test`, `bitset_popcount`, `bitset_and_with`, `bitset_or_with`).
- **`std/algo/sort.won`**: In-place hybrid quicksort/insertion sort (`sort_i64`, `sort_i64_desc`, `is_sorted_i64`, `binary_search_i64`, `reverse_i64`, `dedup_sorted_i64`).

## Strings, Text & CLI (7 modules)

- **`std/strings/string.won`**: Owned `String` with both free functions and ergonomic `impl String:` methods (`s.len()`, `s.is_empty()`, `s.byte_at(i)`, `s.push_byte(b)`, `s.push_str(lit)`, `s.append(&other)`, `s.trim()`, `s.to_lower()`, `s.to_upper()`, `s.find(&needle)`, `s.slice(a, b)`, `s.eq(&other)`, `s.print()`, `s.println()`, `s.eprintln()`, `s.release()`), plus `string_from_arg`.
- **`std/strings/utf8.won`**: UTF-8 validation, byte equality, and FNV-1a hashing.
- **`std/text/strutil.won`**: `replace_all`, `count_substr`, `pad_left`, `pad_right`, `repeat_str`, `reverse_string`, `split_count`, `split_at`, `line_count`, `line_at`.
- **`std/text/glob.won`**: Wildcard and character-class glob matcher (`glob_match`, `glob_match_str` supporting `*`, `?`, `[a-z]`, `[!a-z]`).
- **`std/text/fmt.won`**: `fmt_hex_u64`, `fmt_bin_u64`, `fmt_bytes_human` (`1.5 MB`), `fmt_thousands_i64` (`-1,234,567`).
- **`std/text/csv.won`**: Pure-WON RFC 4180 CSV parser (`csv_row_count`, `csv_col_count`, `csv_field_at`, `csv_parse_i64`) with quoted commas, escaped `""` quotes, and CRLF/LF support.
- **`std/cli/args.won`**: Zero-`unsafe` CLI argument parser (`cli_wants_help`, `cli_wants_version`, `cli_has_flag`, `cli_flag_value`, `cli_pos_count`, `cli_pos_arg`).

## Encoding, Serialization & Compression (6 modules)

- **`std/json/json.won`**: Full DOM JSON parser, builder, serializer, zero-`unsafe` `parse_string`, dot-path `query_path` (e.g. `user.scores.1`), and `pretty_print`.
- **`std/encoding/hex.won`**: `hex_encode`, `hex_decode`, `hex_is_valid`.
- **`std/encoding/base64.won`**: RFC 4648 standard `base64_encode`/`base64_decode` and URL-safe `base64url_encode`.
- **`std/encoding/url.won`**: RFC 3986 `url_encode`, `url_decode`, and `query_get`.
- **`std/encoding/ini.won`**: `.ini` and `.env` parser (`ini_get`, `dotenv_get`).
- **`std/compress/rle.won`**: Binary-safe PackBits lossless compression (`rle_compress`, `rle_decompress`).

## Cryptography, Checksums & Randomness (5 modules)

- **`std/crypto/sha256.won`**: Pure-WON FIPS 180-4 SHA-256 (`sha256_raw`, `sha256_hex`, `sha256_str`, `sha256_string`), RFC 2104/4231 HMAC-SHA256 (`hmac_sha256_raw`, `hmac_sha256_hex`, `hmac_sha256_str`, `hmac_sha256_string`), and constant-time `ct_eq_string`.
- **`std/crypto/crc32.won`**: IEEE 802.3 `crc32_string`/`crc32_str` and RFC 1950 `adler32_string`.
- **`std/crypto/fnv.won`**: Fast non-crypto hashes (`fnv1a_64`, `fnv1a_64_str`, `djb2_64`, `splitmix64`).
- **`std/crypto/uuid.won`**: OS CSPRNG (`csprng_bytes`, `csprng_hex`) and RFC 4122 `uuid_v4` generator + `uuid_is_valid` validator.
- **`std/rand/rand.won`**: Deterministic fast PRNG helpers.

## Filesystem, I/O, Environment, Process, Time & Logging (10 modules)

- **`std/fs/fs.won`**: `exists`/`exists_s`, `is_file`, `is_dir`, `file_size`, `mkdir_all`, `remove`, `rename_path`, `copy_file`/`copy_file_s`, `read_to_string`/`read_to_string_s`, `write_string`/`write_string_s`, `append_string`, `list_dir_text`, `temp_path`.
- **`std/io/files.won`**: Low-level `read_file_bytes`, `write_file_bytes`, `byte_at`.
- **`std/io/stdio.won`**: `write_bytes`, `write_str`, `write_line`, `eprint`, `eprintln`, `read_line`.
- **`std/io/buf.won`**: `BufWriter` (`bufwriter_new`, `bufwriter_write_str`, `bufwriter_write_string`, `bufwriter_write_i64`, `bufwriter_flush_stdout`, `bufwriter_flush_stderr`, `bufwriter_flush_file`) and zero-`unsafe` `stdin_read_line`.
- **`std/path/path.won`**: Path join, basename, and extension helpers.
- **`std/env/env.won`**: `env_get`, `env_cwd`, `env_argc`, `env_arg_ptr`, `env_arg_len`, `env_arg_eq`.
- **`std/process/process.won`**: `run_exec` via `posix_spawnp`.
- **`std/time/time.won`**: `monotonic_ns`, `sleep_ms`.
- **`std/time/datetime.won`**: `unix_now`, `unix_now_ms`, `is_leap_year`, `days_in_month`, `day_of_week`, `format_iso8601_utc`, `format_duration_ms`.
- **`std/log/log.won`**: Levelled (`log_debug`, `log_info`, `log_warn`, `log_error`) and structured `log_json` logger writing ISO-8601 timestamped lines to `stderr`.

## Security, Concurrency & Networking (8 modules)

- **`std/security/seal.won`**: WON Silicon + Kernel Seal — `SecretVault` (`vault_new`, `vault_write_str`, `vault_write_string`, `vault_read_string`, `vault_destroy`), `mseal_ro`, `lockdown`, `lockdown_compute_only`, `lockdown_network_server`, `lockdown_cli_tool`, `landlock_allow_dir`, `landlock_allow_tcp_port`, `status`, `require`, `require_or_abort`.
- **`std/security/sandbox.won`**: OS process hardening (`restrict_no_new_privs`, `harden_process`, `is_hardened`).
- **`std/sync/sync.won`**: Zero-GIL `pthread` `Scope`, `AtomicI64`, `Mutex[T]`, bounded `ChanI64`.
- **`std/sync/spsc.won`**: Lock-free cache-line-aligned C11 atomic `SpscI64` ring buffer.
- **`std/sync/par.won`**: Parallel work distribution helpers.
- **`std/net/tcp.won`**: POSIX `TcpListener`, `UdpSocket`, `dns_resolve`.
- **`std/net/poller.won`**: Portable non-blocking POSIX `poll(2)` event-loop multiplexer.
- **`std/net/http.won`**: Built-in HTTP/1.1 client and server (`http_get`, `http_post_json`, `http_read_request`, `http_write_response`, `http_write_json`).

## Math, GPU, Python Interop & Testing (7 modules)

- **`std/math/stats.won`**: `sum_i64`, `min_i64`, `max_i64`, `mean_f64`, `variance_f64`, `median_i64`, `percentile_i64`.
- **`std/math/tensor.won`**: IEEE-754 `bf16`/`f16` conversions, AVX2/NEON `dot_f64`, `cosine_sim_f64`, `axpy_f64`, `matmul_f64`.
- **`std/gpu/gpu.won`**: CUDA-free portable GPU compute (Apple Metal MSL & WebGPU WGSL shaders).
- **`std/python/cpython.won`**: In-process GIL-safe CPython embedding with zero-copy `PyMemoryView`.
- **`std/python/arrow.won`**: Apache Arrow C Data Interface zero-copy exchange.
- **`std/python/dlpack.won`**: DLPack v1.0 zero-copy `DLManagedTensor` export.
- **`std/test/assert.won`**: Assertion helpers for `won test`.
