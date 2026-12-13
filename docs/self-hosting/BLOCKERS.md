# Self-Hosting Port Blockers & Self-Hosted Subset Limitations

Date: 2026-12-13
Governance: Absolute Rule 2 (Do NOT invent language features, syntax, or keywords; use workarounds and log blockers here with file, line, and what is needed).

---

## 1. Self-Hosted Compiler (`compiler/wonc`) Bootstrap Subset Limitations Hit During WP3

These are NOT missing WON language features in `wonc0` (`compiler/poc`, which already accepts them), but limitations in the current Stage 1/2 `compiler/wonc` parser/codegen that constrained how ported WON modules had to be written so Stage 2 == Stage 3 convergence holds:

| ID | File & Line (Hit) | Limitation in `compiler/wonc` | Workaround Applied | What Is Needed |
| :--- | :--- | :--- | :--- | :--- |
| **BLK-001** | `compiler/wonc/types/types.won:115`, `compiler/wonc/symbols/symbols.won:237` | `compiler/wonc/parser/parser.won` does not parse bitwise binary operators (`^`, `&`, `|`, `<<`, `>>`) in general expressions (`WON-SYN-005`). | Replaced `h ^ v` with modular arithmetic and `(flags & 1)` with `(flags % 2)` in `types.won` and `symbols.won`. | Add bitwise operator precedence levels to `compiler/wonc/parser/parser.won` and C11 emission in `codegen/c11.won`. |
| **BLK-002** | `compiler/wonc/types/types.won:359` | `compiler/wonc/parser/parser.won` rejects `return match ...:` and binary expressions inside `match` arm bodies (`Some(v) => v != 0`). | Bound `let raw = match ...:` with bare primary arm values, then returned `raw != 0`. | Generalize `match` expression parsing in `compiler/wonc/parser/parser.won`. |
| **BLK-003** | `compiler/wonc/codegen/c11.won` (hit via `types/types.won:118`) | `compiler/wonc/codegen/c11.won` emits `((opt).is_some ? (v) : (fallback))` for `match opt: Some(v) => v` without declaring or binding `v` to `(opt).val`, causing C11 `error: 'v' undeclared`. | Used exact structural arena scan (`find_interned_exact`) in `types.won` and wildcard `Some(_) => true` for presence checks. | Fix `nk_match` arm payload binding emission in `compiler/wonc/codegen/c11.won` (or replace with TIR-driven C11 backend). |
| **BLK-004** | `compiler/wonc/types/types.won:416` | `compiler/wonc/lexer/lexer.won` treats `from` as a hard reserved keyword even in parameter position (`from: i64` -> `WON-SYN-005`), whereas `wonc0` accepts it contextually. | Renamed parameter `from`/`to` to `src_ty`/`dst_ty`. | Align contextual keyword handling between `compiler/wonc/lexer/lexer.won` and `compiler/poc/internal/lexer`. |

---

## 2. Language & Library Gaps Relevant to Remaining Packages (WP4+: `checker`, `cfg`, `borrow`, `drop`, `tir`, `c11`, `bindgen`)

| ID | Affected Go Package | Missing Feature / Gap | Planned Workaround (No New Syntax) |
| :--- | :--- | :--- | :--- |
| **BLK-005** (RESOLVED in WP4) | `internal/types` (`relations.go:170`) | Arbitrary-precision `math/big` for `i128`/`u128` literal overflow checking (`WON-TYP-003`). | **Resolved**: Implemented exact arbitrary-length decimal string comparator `dec_le_str` / `fits_decimal_literal` in `compiler/wonc/types/types.won`; verified on `int_overflow_u128.won` (`WON-TYP-003@8:31`), `full_width_integers.won`, and `tests/golden/checker`. |
| **BLK-006** | `internal/checker`, `internal/cfg`, `internal/borrow`, `internal/drop` | No closures/traits/general generics in WON yet; Go uses `map[PlaceKey]...`, `[]*BasicBlock`, interface AST nodes. | Use flat `vec::I64Buf` arena indices, explicit state structs passed via `&mut State`, and integer tag dispatch (same pattern proven in WP3 `types.won` and `symbols.won`). |
| **BLK-007** | `internal/codegen/c11` | `compiler/wonc/codegen/c11.won` currently emits C11 directly from AST rather than verified TIR (ADR-009 violation) and lacks `println`, tagged enum payload lowering, `String` runtime drop glue, and `&[T]` slices. | Port `internal/tir` + `internal/tir/lower` first, then replace AST-driven `codegen/c11.won` with TIR-driven C11 emission. |
| **BLK-008** | `internal/bindgen` | Requires invoking `clang -Xclang -ast-dump=json` and parsing large JSON AST trees in WON. | Use `std::process` + `std::json` (verify streaming/arena memory limits under ASan before porting). |
