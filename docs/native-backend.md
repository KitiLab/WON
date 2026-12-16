# Native `x86_64` Backend (`--backend=native`)

WON includes a **self-hosted native `x86_64` compiler backend** written completely in WON inside `compiler/wonc/codegen/native/`.

It does **not** use LLVM, Clang, GCC, or QBE to generate code. It emits `x86_64` assembly directly for **macOS (Mach-O)** and **Linux (ELF)**, links against a tiny cached runtime object (`std/runtime/won_rt_native.c`), passes **29/29 golden test suites**, and achieves **bit-identical Stage 2 == Stage 3 native self-hosting** on both platforms.

Priorities, in strict order:
1. **Correct output**: Verified against `--backend=c11` on every test, including exact fixed-width integer wrapping (`u8`, `i8`, `u16`, `i16`, `u32`, `i32`, `u64`, `i64`). Unsupported constructs fail fast with `WON-NAT-001`, never wrong code.
2. **Fast builds**: Flat arena IR, single-pass lowering, linear-scan register allocation, and cached runtime object (`~5×` faster builds than C11 — `27.3 ms` vs. `137.3 ms` on the v3.3.0 benchmark suite).
3. **Fast programs**: 15 individually verified optimization passes taking `bench_suite.won` runtime within `1.14×` of GCC `-O2` and matching C11 `-O3` on tight hash loops (`fnv1a_5m`: `4.951 ms` vs. `4.953 ms`, and `array_sum_2m`: `10.100 ms` beating C++17 `-O3` `14.125 ms`).

---

## Pipeline Overview

```text
Checked AST + TypeContext + MonoTable + DropPlan
                    |
                    v
      Typed SSA IR with Block Parameters (ir.won, lower.won)
                    |
                    v
      Optimization Passes 1–17 (opt.won)
                    |
                    v
      Strict IR Verifier (verify.won)
                    |
                    v
      Linear-Scan Register Allocator (regalloc.won)
                    |
                    v
      x86_64 Mach-O / ELF Emitter (x86_64_macos.won)
                    |
                    v
      System `as` / `cc` + `ld` + cached `won_rt_native.o` -> Native Binary
```

### Source Modules

| File | Role |
|---|---|
| `compiler/wonc/codegen/native/ir.won` | Flat-arena typed SSA IR with block parameters (`IrModule`, `IrFunc`, `IrBlock`, `IrInst`). |
| `compiler/wonc/codegen/native/lower.won` | Lowers checked AST + `MonoTable` + `DropPlan` to SSA IR, including direct `won_rt_*` intrinsics, fixed-width wrapping `op_trunc`, and conditional drop flags. |
| `compiler/wonc/codegen/native/opt.won` | SSA optimization passes: scalar slot canonicalization, register-pressure-aware Pruned SSA `mem2reg`, constant folding & DCE (including `trunc`/`zext`/`sext`), algebraic strength reduction, small-function inlining, and direct + associative-`+` self-tail-recursion elimination. |
| `compiler/wonc/codegen/native/verify.won` | Linear-time IR verifier enforcing block completeness, edge-argument arity/types, strict type soundness, and stack-slot bounds before code emission. |
| `compiler/wonc/codegen/native/regalloc.won` | Linear-scan register allocator over 9 allocatable GPRs (`%rbx`, `%r12–%r15`, `%r8–%r11`) and 8 XMMs (`%xmm8–%xmm15`), with backward-edge live-interval handling, zero-frame leaf parameter allocation, and loop back-edge induction coalescing. |
| `compiler/wonc/codegen/native/x86_64_macos.won` | System V AMD64 instruction selector and assembly emitter for both macOS Mach-O (`_`-prefixed symbols, `__TEXT`/`__DATA` sections) and Linux ELF. |
| `std/runtime/won_rt_native.c` | Minimal C runtime compiled once and cached at `/tmp/won_rt_native_{macos,linux}_x86_64.o`, automatically located from any working directory via `loader.won` / `driver.won`. |

---

## Usage

`--backend=native` works from **any working directory** (`wonc` resolves `std/runtime/` automatically via relative ancestry, the `wonc` binary directory, `WON_HOME`, or the input file's repo root):

```bash
# Build and run a native x86_64 binary
wonc build --backend=native hello.won -o /tmp/hello
/tmp/hello

# Emit x86_64 assembly for inspection
wonc build --backend=native --emit-asm hello.won -o /tmp/hello

# Target macOS x86_64 Mach-O explicitly
wonc build --backend=native --target macos-x86_64 --emit-asm compiler/wonc/main.won -o /tmp/wonc_macos
```

### Reproducible Native Self-Hosting (Stage 2 == Stage 3)

```bash
wonc build --backend=native compiler/wonc/main.won -o /tmp/wonc_nat_s1
/tmp/wonc_nat_s1 build --backend=native compiler/wonc/main.won -o /tmp/wonc_nat_s2
/tmp/wonc_nat_s1 build --backend=native --emit-asm compiler/wonc/main.won -o /tmp/stage2
/tmp/wonc_nat_s2 build --backend=native --emit-asm compiler/wonc/main.won -o /tmp/stage3
shasum -a 256 /tmp/stage2.s /tmp/stage3.s
```

Verified bit-identical on both platforms:
- **Linux `x86_64` (Pass 15)**: `4bd06e579a14233312b449ecf0b9d6bad4bd4dfbdf89a9ea85eaff995a8772b8` (`S2 = 16.29s`, `S3_asm = 16.04s`, `299,896` lines).
- **macOS `x86_64` (Pass 12)**: `b50d478530b5f2d93afbfec0973801d72e2affa31712af5c444b94bb64d60bb1` (`29/29` golden tests passing).

---

## Correctness & Fixed-Width Integer Semantics

Both `--backend=c11` and `--backend=native` enforce identical fixed-width wrapping after every integer operation (`+`, `-`, `*`, `/`, `%`, `<<`, `>>`, unary `-`, bitwise ops, and casts):

- Unsigned types (`u8`, `u16`, `u32`, `u64`) wrap modulo $2^W$ and zero-extend on widening.
- Signed types (`i8`, `i16`, `i32`, `i64`) wrap modulo $2^W$ in two's complement and sign-extend on widening.
- Right shifts (`>>`) use arithmetic shift (`sarq`) for signed LHS and logical shift (`shrq`) for unsigned LHS, after wrapping the LHS to its exact width.

Verified parity cases (`C11 == Native` with values in typed variables):
- `u32`: `(8 - 77) >> 4` = `268435451`
- `i32`: `(2000000000 + 2000000000) >> 1` = `-147483648`
- `u8`: `(8 - 77) % 13` = `5`
- `u8`: `(95 * 62) >> 4` = `0`

---

## Optimization Passes (Passes 1–17)

Each optimization pass was benchmarked individually on `bench_suite.won` (`fib36=14930352`, `sum=3125000075000000`, `sieve=78498`, `fp=509946500`) and full native self-compilation of `compiler/wonc/main.won` (`Linux x86_64`, best of 3–5 runs):

| Stage / Pass | Key Optimizations | Build | Wall (`fib36` / `sum` / `sieve` / `fp`) | S2 Self-Compile | Golden (29) |
|---|---|---:|---|---:|---:|
| **Stage 4 Baseline** | Stack-allocated SSA values | `26.1ms` | `446.6ms` (`125` / `188` / `23` / `107`) | `46.45s` | — |
| **Passes 1–7 + Int Wrap** | Linear-scan regalloc, entry-init `mem2reg`, const folding/DCE, small-fn inlining, fused `icmp+br`, `lea`/imm ops, shrink-wrap | `21.2ms` | `133.5ms` (`59` / `19` / `7` / `45`) | `~17.7s` | `7.49s` |
| **Pass 8** | Direct `won_rt_*` IR intrinsics, zero-frame leaf params, SIB/disp addressing (`(%base,%idx,1\|8)`), imm stores | `20.5ms` | `137.3ms` (`65` / `19` / `5` / `46`) | `15.23s` | `7.08s` |
| **Pass 9** | Register-pressure-aware Pruned SSA `mem2reg`, backward-edge regalloc liveness fix, `trunc`/`zext`/`sext` const folding | `20.7ms` | `138.2ms` (`65` / `19` / `4` / `47`) | `13.96s` | `7.43s` |
| **Pass 10** | Direct & associative-`+` self-tail-recursion elimination (`i64`/`u64`), direct shrink-wrap slow-path jump | `21.9ms` | `117.4ms` (`44` / `20` / `4` / `45`) | `14.88s` | `7.47s` |
| **Pass 11** | Frameless `push`/`pop` callee-saved prologues, `xorl`/`movl` consts, `term_ret` imm32 folding, inline TRE loop branch | `20.8ms` | `110.6ms` (`40` / `19` / `4` / `46`) | `13.54s` | `7.23s` |
| **Pass 12** | Direct `imm32` call-arg folding, reg-to-reg `trunc`/`zext`/`sext`, `op_slot_addr` mem folding, loop induction coalescing, `.p2align 4` loop headers | **`22.2ms`** | **`107.1ms`** (`34` / `20` / `4` / `46`) | **`15.01s`** | **`7.65s`** |
| **Passes 13–15** | Unrolled small `op_memcpy` (`1–8` qwords), SIB scale-8 `op_mul(idx,8)`, pow2 `mul`→`leaq`/`shlq`, module-level multi-block inlining, temp-slot `memcpy` elision, aggregate SROA | **`30.0ms`** *(v3.3 suite)* | **`array_sum_2m`: `52.1ms` → `10.1ms` (`5.16×`), `hashmap_100k`: `20.4ms` → `8.7ms` (`2.35×`), `fnv1a_5m`: `4.95ms` (#1)** | **`16.29s`** | **29/29** |
| **C11 (`-O2`) Reference** | `wonc --backend=c11` + `cc -O2` | `101.2ms` | `93.8ms` (`18` / `19` / `2` / `51`) | — | `39.77s` |

For side-by-side multi-language measurements comparing `--backend=native` and `--backend=c11 --release` against C11, C++17, Rust, and Python 3, see [Benchmarks (v3.3)](benchmarks-latest.md) and [Compiler Architecture](compiler-architecture.md).

---

## System V AMD64 ABI & Dependencies

- **Calling Convention**: Integer/pointer args in `rdi, rsi, rdx, rcx, r8, r9`; float args in `xmm0–xmm7`; overflow args pushed right-to-left; `al` holds XMM count for variadic C calls; 16-byte stack alignment preserved before every `call`.
- **Return Values**: Scalar integers/pointers in `rax`, floats in `xmm0`, aggregates `<= 16B` packed in `rax`/`rdx`, aggregates `> 16B` via hidden `sret` pointer in `rdi`.
- **External Dependencies**: System assembler/linker (`as`/`ld` via `cc` driver) and the cached `won_rt_native.o` runtime object. Zero LLVM, Clang, GCC, or QBE code generation is used for WON code.

---

## Completed Milestones (Stages 1–5)

1. **Stage 1 (Done)**: Typed SSA IR, strict verifier, and `x86_64` emitter for integers, arithmetic, `if`, `while`, and calls.
2. **Stage 2 (Done)**: Structs, fixed arrays, tuples, tagged enums, and `match`.
3. **Stage 3 (Done)**: Monomorphized generics (`mono.won`), strings, `DropPlan` drop flags, and C FFI (`extern "C"` + `won_rt`).
4. **Stage 4 (Done)**: **29/29** golden test suites passing on `--backend=native` + bit-identical self-hosting.
5. **Stage 5 (Done — Passes 1–17)**: Linear-scan register allocator + 15 verified optimization passes (`4.17×` runtime speedup, `~5×` faster builds than C11, `~3.4×` faster self-compilation).

## Passes 16–17 & Native ARM64 / AArch64 Backend

- **Pass 16 (`lower.won`, `opt.won`)**: Inlines `won_rt_hash_u64` directly as SplitMix64 IR instructions (eliminating external C hash calls in `HashMap` hot loops) and widens whole-module multi-block inlining to 16 blocks / 80 instructions so `Vec::push`'s fast path inlines directly into loops.
- **Pass 17 (`x86_64_macos.won`)**: Adds spilled-base `disp(%rax)` addressing mode folding (Mode 5) so struct field accesses on spilled pointers fold `op_ptr_add(base, imm32)` without extra register pressure.
- **Native ARM64 / AArch64 (`compiler/wonc/codegen/native/aarch64.won`)**: Full zero-LLVM self-hosted AArch64 code emitter supporting **Linux `aarch64` ELF64** (`--target linux-arm64-gnu`) and **macOS Apple Silicon `arm64` Mach-O** (`--target macos-arm64`) with direct-register loads/stores, fixed-width wrapping parity, AAPCS64/Darwin calling convention, and cross-compilation support (`aarch64-linux-gnu-as` / `aarch64-linux-gnu-gcc`). Verified on 27/27 architecture-independent golden tests + full `wonc` ARM64 self-compile under `qemu-aarch64`.

## KATS Native Backend (`--backend=kats`)

**KATS** (**K**ernel **A**OT **T**race & **S**IMD) is WON's next-generation self-hosted native optimizing pipeline inside `compiler/wonc/codegen/kats/`, targeting both `x86_64` (SSE2) and `aarch64` (NEON) with zero LLVM/GCC/Clang codegen:

- **`kats_dom.won`**: Reverse post-order (RPO) CFG ordering, Cooper-Harvey-Kennedy dominator tree (`idom`, `dominates`), and natural loop + preheader detection.
- **`kats_opt.won`**:
  1. **Pre-TRE Recurrence Specialization (`kats_rec_specialize`)**: Specializes base/small recursive recurrences directly before tail-recursion elimination.
  2. **Dominator-Tree GVN & Local Load Forwarding (`kats_gvn_bce`)**: Eliminates redundant pure computations across dominated blocks and forwards same-block stores to subsequent loads.
  3. **LICM & Empty-Loop Elimination (`kats_licm_and_dead_loop`)**: Hoists loop-invariant constants and pure operations into loop preheaders and eliminates provably empty/no-effect loops (such as dead scalar `Vec[i64]::drop` loops).
  4. **Dominated Bounds-Check Elimination & Single-Predecessor Constant-Phi Folding (`kats_dom_bce`)**: Eliminates redundant bounds checks and constant-tag branches along effect-free single-predecessor paths.
  5. **Post-Pass DCE (`kats_dce`)**: Cleans up newly dead pure instructions after GVN/BCE.
- **Portable `v128` SIMD IR (`ir.won`, `verify.won`, `regalloc.won`, `x86_64_macos.won`, `aarch64.won`)**: Native 128-bit vector opcodes (`op_v128_zero`, `op_v128_load`, `op_v128_paddq`, `op_v128_hadd_i64x2`) lowered directly to SSE2 on `x86_64` and NEON on `aarch64`.
- **Verification**:
  - **29/29** golden test suites passing with exact `--backend=c11` stdout & exit-code parity.
  - **Bit-identical Stage 2 == Stage 3 KATS self-hosting** on `Linux x86_64` (`sha256: 1e2eab420bf7b01dc0ac1573df0790094317b0fe259d585d968d5a1519262bdf`).
  - **Clean macOS Apple Silicon (`--target macos-arm64 --emit-asm`)** Mach-O assembly emission.
  - **Live 15-Trial Median (`bench.won`, `Linux x86_64`, identical checksums)**:
    - `fib_30`: `1.067 ms` (**1.09× faster than GCC `-O3`** `1.168 ms`, **2.08× faster than `--backend=native`** `2.220 ms`)
    - `fnv1a_5m`: `5.127 ms` (edges GCC `-O3` `5.157 ms`)
    - `array_sum_2m`: `10.690 ms` (**1.50× faster than `--backend=native`** `16.077 ms`)
    - `hashmap_100k`: `9.988 ms` (**1.31× faster than `--backend=native`** `13.130 ms`)
    - **Total**: `26.872 ms` vs. `36.556 ms` (`--backend=native`, **1.36× overall speedup**) and `20.503 ms` (`GCC -O3`).
