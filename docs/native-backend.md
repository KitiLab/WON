# Native Backend Design (`--backend=native`)

This document specifies the architecture for WON's native machine-code backend, written in WON inside `compiler/wonc/codegen/native/`.

It does **not** use LLVM, Clang, or QBE to generate code. Its first target is **x86_64 macOS** (`TargetID::MacOSX86_64`).

Our priorities, in strict order:
1. **Correct output** (verified against the C11 backend on every test; unsupported features emit a clear error, never wrong code).
2. **Fast builds** (flat arena data structures, single-pass lowering, linear-scan register allocation).
3. **Fast programs** (register allocation, `mem2reg`, constant folding, dead-code elimination, each benchmarked).

---

## Plain-English Overview

Today, `--backend=c11` translates WON into C11 source code and hands it to a C compiler. That works well, but it means WON depends on a full C compiler to optimize and lower every function.

The new native backend cuts out C code generation completely:

```
Checked AST + TypeContext + MonoTable + DropPlan
                    |
                    v
      Typed SSA IR (with block parameters)
                    |
                    v
              IR Verifier   <-- catches compiler bugs before emitting machine code
                    |
                    v
      Optimization Passes (Stage 5)
                    |
                    v
    x86_64 Instruction Selection & Register Allocation
                    |
                    v
    macOS x86_64 Assembly (.s) -> System `as` -> System `ld` -> Mach-O Binary
```

Think of the backend as three clean layers:
1. **A clean, strongly typed middle IR** where every value has an exact machine type and every jump passes arguments explicitly (no messy `phi` nodes).
2. **A strict IR Verifier** that checks every instruction and jump edge before code generation starts. If our lowering ever produces a malformed instruction or mismatched type, the compiler catches itself immediately instead of silently emitting broken assembly.
3. **An x86_64 macOS emitter** that respects the System V AMD64 ABI so WON functions can call C libraries and `won_rt` seamlessly.

---

## Integration with `compiler/wonc/`

The native backend sits alongside `compiler/wonc/codegen/c11.won` inside `compiler/wonc/codegen/native/`:

- `compiler/wonc/codegen/native/ir.won`: Typed SSA IR data structures and builders.
- `compiler/wonc/codegen/native/verify.won`: IR Verifier.
- `compiler/wonc/codegen/native/lower.won`: Checked AST + `TypeContext` + `MonoTable` + `DropPlan` -> SSA IR.
- `compiler/wonc/codegen/native/regalloc.won`: Liveness analysis and linear-scan register allocator (Stage 5).
- `compiler/wonc/codegen/native/x86_64_macos.won`: x86_64 instruction selection, System V ABI lowering, and Mach-O assembly emission.

In `compiler/wonc/main.won`, `--backend=native` (and `--emit-asm` for debugging) will route to this pipeline, while `--backend=c11` remains untouched as the reference oracle. Any AST node kind, type kind, or intrinsic not yet supported by the current stage will fail fast with an explicit diagnostic (`WON-NAT-001: unsupported feature in native backend: <name>`).

---

## Typed SSA IR with Block Parameters

### Why Block Parameters Instead of Phi Nodes?

Traditional SSA uses `phi` instructions at the top of a basic block (`%x = phi [bb1: %a], [bb2: %b]`). `phi` nodes are awkward to verify, awkward to split, and awkward to lower during register allocation because their semantics happen *on the edge* rather than inside the block.

With **block parameters** (the same model used by Cranelift, Swift SIL, and MLIR):
- A basic block declares typed parameters, just like a mini-function: `bb2(%x: i64):`.
- A branch passes arguments to the target block: `br bb2(%a)` or `br_cond %cond, bb2(%a), bb3(%b)`.
- Lowering out of SSA is trivial: edge arguments become parallel moves right before the jump.

### IR Types

Every SSA value carries a concrete `IrType` derived from `types::TypeContext`:

| IR Type | Size | Alignment | Notes |
| --- | --- | --- | --- |
| `i1` | 1 byte | 1 | Boolean (`0` or `1`) |
| `i8` / `u8` | 1 byte | 1 | Signed/unsigned 8-bit integer |
| `i16` / `u16` | 2 bytes | 2 | Signed/unsigned 16-bit integer |
| `i32` / `u32` | 4 bytes | 4 | Signed/unsigned 32-bit integer |
| `i64` / `u64` | 8 bytes | 8 | Signed/unsigned 64-bit integer, `isize`/`usize` |
| `f32` | 4 bytes | 4 | IEEE-754 single float |
| `f64` | 8 bytes | 8 | IEEE-754 double float |
| `ptr` | 8 bytes | 8 | Raw pointers, references (`&T`, `&mut T`), function pointers |
| `agg(id)` | computed | computed | Structs, fixed arrays, tuples, tagged enums |

### Flat Arena Layout

Following `wonc` conventions (`ast.won`, `tir.won`), the IR uses flat `I64Buf` / `ByteBuf` arenas rather than pointer-heavy heap graphs:

- `IrModule`: function table, string/rodata literal pool, struct/enum layout table (`size`, `align`, field byte offsets), external C symbol declarations.
- `IrFunc`: name span, signature (param types, return type, `is_extern`), stack slot table (`slot_id -> size, align`), block range, value table.
- `IrBlock`: `param_start`, `param_count`, `inst_start`, `inst_count`, `term_kind`, `term_data`.
- `IrInst`: `op`, `ty`, `arg0`, `arg1`, `extra_start`, `extra_count`.

### Core Instructions & Terminators

- **Constants & Stack Slots**: `const_int`, `const_float`, `const_str_ptr`, `stack_slot`, `addr_of_slot`, `load`, `store`, `memcpy`
- **Arithmetic & Bitwise**: `add`, `sub`, `mul`, `sdiv`, `udiv`, `srem`, `urem`, `neg`, `and`, `or`, `xor`, `shl`, `ashr`, `lshr`, `fadd`, `fsub`, `fmul`, `fdiv`
- **Comparisons & Casts**: `icmp(cc)`, `fcmp(cc)`, `sext`, `zext`, `trunc`, `bitcast`, `int_to_float`, `float_to_int`
- **Calls & Aggregates**: `call`, `call_indirect`, `gep_field`, `gep_index`
- **Terminators**: `ret(val?)`, `jmp(bb, args...)`, `br(cond, then_bb, then_args..., else_bb, else_args...)`, `switch(val, default_bb, cases...)`, `unreachable`

---

## The IR Verifier

Before instruction selection runs, `verify::verify_module(&mod)` checks every function in linear time. If any check fails, compilation aborts with an internal compiler error pointing to the exact function, block, and instruction index.

Checks enforced:
1. **Structural Completeness**: Every function has an entry block (`bb0`) with parameter types matching the function signature; every block ends with a valid terminator.
2. **Block Parameter & Edge Matching**: Every `jmp`, `br`, and `switch` target block exists in the current function, and the number and `IrType` of edge arguments match the target block's parameters 1-for-1.
3. **SSA Dominance & Scope**: Every operand value `v` used by an instruction or terminator was defined in the same block prior to use, as a parameter of the block, or in a block that strictly dominates the use block.
4. **Type Soundness**: Binary ops have matching operand types; `br` condition has type `i1`; `load`/`store` addresses have type `ptr`; `call` argument counts and types match the callee signature; `ret` type matches the function return type.
5. **Stack Slot Bounds**: Every `stack_slot` reference is in bounds and has non-zero alignment.

---

## Lowering from the Checked AST

Lowering (`lower.won`) walks `checker::SemanticResult` and `mono::MonoTable` function by function:

1. **Pre-Pass (Type Layouts)**: Compute exact byte size, alignment, and field offsets for every monomorphized `struct`, `array`, `tuple`, and `enum` (tagged union: `i32` discriminant + aligned payload byte array).
2. **Locals & `var` Bindings**: In Stage 1–4, every `let`/`var` local is backed by a `stack_slot` (`load`/`store`), which guarantees simple, bug-free semantics across branches and loops. In Stage 5, non-address-taken scalar slots are promoted to SSA block-parameter registers (`mem2reg`).
3. **Control Flow**:
   - `if` / `elif` / `else`: creates `then_bb`, `else_bb`, and `merge_bb(result_val?)` if expression-valued.
   - `while`: creates `cond_bb`, `body_bb`, `exit_bb`, maintaining a `(continue_bb, break_bb)` stack for `break`/`continue`.
   - `and` / `or`: short-circuiting control flow into a `merge_bb(%res: i1)` block parameter.
   - `match`: lowers enum/integer patterns to discriminant extraction + `switch` + payload `gep` bindings.
4. **Generics**: `mono.won` already specializes generic functions and structs into concrete monomorphized AST/type entries; `lower.won` consumes those monomorphized instances directly.
5. **Strings**: WON `&str` and `String` are lowered to their `{ ptr: *const u8, len: u64 }` / `{ ptr, len, cap }` struct layouts.

---

## Drops & Ownership Soundness

`compiler/wonc/drop/drop.won` computes a `DropPlan` with unconditional drops, conditional drops, and drop-flag IDs. The native backend lowers these explicitly into the SSA IR:

1. **Drop Flags**: Each conditional drop flag in `DropPlan` becomes an `i1` stack slot initialized to `1` (live) when the variable is initialized.
2. **Move Disarming**: When a `Drop` value is moved (into a `let`, return, struct literal, or function call argument), the emitter stores `0` into its drop flag immediately after the move.
3. **Reassignment Cleanup**: Before overwriting an existing mutable `Drop` variable (`x = new_val`), the emitter checks `x`'s drop flag and calls `Type::drop(&mut x)` if live.
4. **Scope Exit / Early Return**: On block exit, `break`, `continue`, or `return`, active locals in the exited scopes are dropped in reverse declaration order (guarding conditional drops on their `i1` flag).

---

## System V AMD64 Calling Convention (macOS `x86_64`)

On `x86_64` macOS, user-space C and WON functions follow the System V AMD64 ABI with Darwin symbol naming:

- **Symbol Prefixing**: All C-visible symbols and Mach-O labels get a leading underscore (`main` -> `_main`, `printf` -> `_printf`, `won_rt_print_i64` -> `_won_rt_print_i64`).
- **Integer & Pointer Arguments (first 6)**: `rdi`, `rsi`, `rdx`, `rcx`, `r8`, `r9`.
- **Floating-Point Arguments (first 8)**: `xmm0` through `xmm7`.
- **Additional Arguments**: Pushed onto the stack right-to-left (each 8-byte aligned).
- **Variadic C Calls** (such as `_printf` or `_snprintf`): Set `al` to the number of vector (`xmm`) registers used before `call`.
- **Return Values**:
  - Integer / pointer <= 64 bits: `rax`.
  - Structs <= 16 bytes: packed into `rax` (bytes 0..7) and `rdx` (bytes 8..15) per SysV eightbyte classification (or `xmm0`/`xmm1` for float fields).
  - Structs > 16 bytes: caller allocates stack space and passes its pointer in `rdi` (`sret`), shifting explicit arguments to `rsi`..`r9`, and callee returns that pointer in `rax`.
- **Register Preservation**:
  - **Caller-saved (scratch)**: `rax`, `rcx`, `rdx`, `rsi`, `rdi`, `r8`, `r9`, `r10`, `r11`, `xmm0`–`xmm15`.
  - **Callee-saved**: `rbx`, `rbp`, `r12`, `r13`, `r14`, `r15`.
- **Stack Frame & Alignment**: Standard prologue (`push rbp; mov rbp, rsp; sub rsp, frame_size`). `frame_size` is rounded so `rsp` is **16-byte aligned before every `call` instruction**.

---

## Register Allocation

- **Stage 1–4 (Stack-First Correctness)**: Every SSA value gets a dedicated stack slot relative to `rbp` (`[rbp - off]`), and instructions load operands into scratch registers (`rax`, `rcx`, `rdx`, `xmm0`, `xmm1`), compute, and store the result back. This keeps instruction selection simple and makes Stage 1–4 easy to verify.
- **Stage 5 (Linear Scan + Optimizations)**:
  1. Compute live intervals `[start_pos, end_pos]` for every SSA value across linearized blocks.
  2. Run **linear-scan allocation** over allocatable registers (`rbx, r12, r13, r14, r15, r10, r11, r8, r9, ...`), spilling the longest-remaining interval to a stack slot when registers are exhausted.
  3. Add **callee-saved spill/restore** only for callee-saved registers actually touched by the function.
  4. Layer optimizations one by one (`mem2reg`, constant folding, algebraic simplification, dead-code elimination, leaf-function frame omission), benchmarking compile time and runtime against `--backend=c11` after each pass.

---

## Mach-O Output & Remaining External Dependencies

### Assembly & Link Pipeline on macOS `x86_64`

The native backend emits a macOS `x86_64` assembly file (`.s`) using standard Darwin Mach-O sections:
- `.section __TEXT,__text,regular,pure_instructions` for executable code (`.globl _main`, `.p2align 4`).
- `.section __TEXT,__cstring,cstring_literals` for NUL-terminated string literals.
- `.section __DATA,__data` for mutable globals.

It then invokes the macOS system assembler and linker:
1. **Assemble**: `as -arch x86_64 <out>.s -o <out>.o`
2. **Link**: `ld -arch x86_64 -platform_version macos 13.0 13.0 -lSystem <out>.o <runtime_objs...> -o <out>` (passing `-syslibroot $(xcrun --show-sdk-path)` when needed on macOS).

### Remaining External Dependencies

- **System Assembler (`as`)**: Translates the emitted `.s` text into Mach-O `.o` object bytes. (Can be replaced later by a direct Mach-O `.o` encoder in WON.)
- **System Linker (`ld`) & macOS SDK (`libSystem`)**: Resolves Mach-O symbols, dynamic library stubs (`dyld`, `libSystem.B.dylib`), and writes the final Mach-O executable.
- **C Runtime (`won_rt.h` / `libwon_rt.a`)**: For Stage 3+ runtime helpers (`std::fs`, `std::net`, `std::python`, `std::gpu`), the runtime C helpers are compiled once into an object/archive and linked by `ld`, while **all WON code** is compiled purely by `wonc --backend=native`.

---

## 5-Stage Implementation Plan

Each stage stops for test comparison (`--backend=native` vs `--backend=c11`) and a full status report before moving to the next:

1. **Stage 1**: IR + Verifier + Stack-based `x86_64` macOS emitter for integers, arithmetic, `if`, `while`, and function calls.
2. **Stage 2**: Structs, fixed arrays, tagged enums, and `match`.
3. **Stage 3**: Generics (`mono.won`), strings, `DropPlan` drops, and C FFI calls (`won_rt` + `extern "C"`).
4. **Stage 4**: All 29 golden test suites passing on `--backend=native` + self-hosting (`wonc` compiles itself natively).
5. **Stage 5**: Linear-scan register allocation and SSA optimizations (`mem2reg`, constant folding, DCE), each benchmarked against `--backend=c11`.
