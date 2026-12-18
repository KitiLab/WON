<!-- Auto-synced from std/README.md by tools/sync_docs_site.py -->

# WON v4.6.0 Standard Library (`std/`)

- **Status**: `IMPLEMENTED` (`v4.6.0-selfhosted`, Edition `2026`, Go-Free Self-Hosted)

## Modules

- `std/core/`: `memory.won` (low-level allocation/memory helpers), `math.won` (integer min/max/clamp/abs/gcd/pow/popcount)
- `std/gpu/`: `gpu.won` (CUDA-free portable GPU compute: Apple Metal MSL & Vulkan/WebGPU WGSL shader emission + `vec_add_f32`, `saxpy_f32`, `relu_f32`, tiled `matmul_f32`)
- `std/math/`: `tensor.won` (IEEE-754 `bf16`/`f16` conversions `f32_to_bf16`/`bf16_to_f32`/`f32_to_f16`/`f16_to_f32`, `dot_f64`, `cosine_sim_f64`, `dot_f32`, `axpy_f64`, `matmul_f64` (AVX2/NEON SIMD)`)
- `std/mem/`: `arena.won` (O(1) nanosecond bump arena allocator `Arena`, `arena_alloc`, `arena_reset`)
- `std/crypto/`: `sha256.won` (pure-WON FIPS 180-4 SHA-256 `sha256_raw`/`sha256_hex`/`sha256_str`/`sha256_string`, RFC 2104/4231 `hmac_sha256_*`, and constant-time `ct_eq_string`)
- `std/io/`: `files.won` (file read/write/exists/mkdir_p), `stdio.won` (stdout/stdin helpers)
- `std/fs/`: `fs.won` (file, directory, and secure temp-path helpers)
- `std/collections/`: `vec.won` (`ByteBuf`, `I64Buf` with checked overflow guards), `hashmap.won` (`HashMapI64`)
- `std/sync/`: `sync.won` (Zero-GIL `pthread` `Scope`, `AtomicI64`, `Mutex[T]`, bounded `ChanI64`), `spsc.won` (lock-free cache-line-aligned C11 atomic `SpscI64` ring buffer)
- `std/net/`: `tcp.won` (loopback POSIX TCP listener & client), `poller.won` (portable non-blocking POSIX `poll(2)` event-loop multiplexer & pipe helpers)
- `std/python/`: `cpython.won` (GIL-safe zero-IPC embedded CPython C-API & `PyMemoryView`), `arrow.won` (Apache Arrow C Data Interface zero-copy exchange), `dlpack.won` (DLPack v1.0 zero-copy `DLManagedTensor` export for `i64`/`bf16`)
- `std/path/`: `path.won` (path join/basename/extension helpers)
- `std/env/`: `env.won` (`get`, `cwd`, `env_argc`, `env_arg_ptr`)
- `std/time/`: `time.won` (`monotonic_ns`, `sleep_ms`)
- `std/process/`: `process.won` (`run_exec` via `posix_spawnp`)
- `std/strings/`: `string.won` (owned `String` builder/trim/parse), `utf8.won` (UTF-8 validation, byte comparison, FNV-1a 64-bit hash)
- `std/text/`: `csv.won` (pure-WON zero-`unsafe` RFC 4180 CSV parser `csv_row_count`, `csv_col_count`, `csv_field_at`, `csv_parse_i64`)
- `std/json/`: `json.won` (JSON token & escape helpers)
- `std/security/`: `sandbox.won` (OS process hardening), `seal.won` (WON Silicon + Kernel Seal: `SecretVault`, `mseal_ro`, `lockdown_*`, `landlock_allow_*`, `status`/`require`)
- `std/test/`: `assert.won` (test assertion helpers)
- `std/runtime/`: `won_rt.h` (portable C11/POSIX runtime header with Arena, SPSC atomics, `bf16`/`f16`, dot/cosine, and `poll(2)`), `won_py_rt.h` (`pthread_once` + GIL-guarded CPython embedding header), `won_dlpack_rt.h` (DLPack v1.0 C ABI), `won_arrow_rt.h`, `won_sqlite_rt.h`, `won_curl_rt.h`

### Binary Endianness Readers (`std::core::bytes`)

Bounds-checked little-endian and big-endian readers (`read_u8`, `read_u16_le`, `read_u32_le`, `read_u64_le`, `read_u16_be`, `read_u32_be`, `read_u64_be`) in `std/core/bytes.won` for zero-copy binary header parsing, network protocols, and systems runtimes.

## 4.6.A Core Libraries Expansion (55 Total Modules in `std/`)

- `std/collections/`: `deque.won` (O(1) circular `DequeI64`), `heap.won` (binary `MinHeapI64`), `hashset.won` (`HashSetI64`), `bitset.won` (compact dynamic `BitSet`)
- `std/algo/`: `sort.won` (in-place quicksort/insertion sort `sort_i64`, `sort_i64_desc`, `is_sorted_i64`, `binary_search_i64`, `reverse_i64`, `dedup_sorted_i64`)
- `std/io/`: `buf.won` (`BufWriter` + zero-`unsafe` `stdin_read_line`), `stdio.won` (`eprint`/`eprintln` stderr)
- `std/cli/`: `args.won` (zero-`unsafe` CLI flag & positional parser `cli_wants_help`, `cli_has_flag`, `cli_flag_value`, `cli_pos_arg`)
- `std/text/`: `strutil.won` (`replace_all`, `count_substr`, `pad_left`/`pad_right`, `repeat_str`, `reverse_string`, `split_count`/`split_at`, `line_count`/`line_at`), `glob.won` (`*`, `?`, `[a-z]`, `[!a-z]` wildcard matcher), `fmt.won` (`fmt_hex_u64`, `fmt_bin_u64`, `fmt_bytes_human`, `fmt_thousands_i64`), `csv.won` (RFC 4180 CSV parser)
- `std/encoding/`: `hex.won` (`hex_encode`/`hex_decode`/`hex_is_valid`), `base64.won` (RFC 4648 standard + URL-safe Base64), `url.won` (RFC 3986 percent-encoding + `query_get`), `ini.won` (`.ini`/`.env` config parser)
- `std/crypto/`: `crc32.won` (IEEE 802.3 CRC-32 & Adler-32), `fnv.won` (FNV-1a 64-bit, DJB2, SplitMix64), `uuid.won` (OS CSPRNG `getrandom`/`arc4random` + RFC 4122 UUID v4), `sha256.won` (SHA-256 + HMAC-SHA256 + `ct_eq_string`)
- `std/compress/`: `rle.won` (binary-safe PackBits RLE lossless compression)
- `std/math/`: `stats.won` (`sum_i64`, `min_i64`, `max_i64`, `mean_f64`, `variance_f64`, `median_i64`, `percentile_i64`)
- `std/log/`: `log.won` (levelled & structured JSON logger to `stderr`)
- `std/time/`: `datetime.won` (UTC Unix epoch, civil calendar ISO-8601 `format_iso8601_utc`, leap years, weekday, `format_duration_ms`)
- Ergonomics upgrades: `impl String:` methods (`s.len()`, `s.append()`, `s.to_lower()`, `s.to_upper()`, `s.find()`, `s.slice()`, `s.eq()`, `s.println()`, `s.release()`), `std::json::json::parse_string`/`query_path`/`pretty_print`, and `std::fs::fs::copy_file`.
