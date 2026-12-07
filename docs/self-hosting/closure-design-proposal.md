# Design Proposal: Lexical Closures for WON (Self-Hosting §5.6)

> **Status**: `PROPOSAL` (Pending Owner Approval — NOT ACCEPTED)  
> **Trigger**: `docs/language-spec/self-hosting-and-bootstrap.md` §3 lists lexical closures under `Recursion & Functions` as a mandatory self-hosting prerequisite; no accepted ADR or spec currently defines closure capture, Drop, or C11 lowering.

## 1. Proposed Semantics
- **Syntax**: `fn(x: i32) -> i32: x + k` or `|x: i32| -> i32: x + k` (deferred to owner preference).
- **Capture Model**:
  - Default capture-by-shared-borrow (`&T`) for `Copy` / immutable locals; explicit `move` for owned captures (`String`, `Vec[T]`) transferring ownership into the closure environment.
  - Mutable captures (`&mut T`) obey ADR-011 exclusive loan rules across the closure's live region.
- **Ownership & Drop**:
  - A closure lowers to an anonymous environment struct containing its captured fields plus a function pointer `(void *env, args...) -> Ret`.
  - Owned captured fields participate in standard Drop elaboration when the closure value goes out of scope.
- **Escape & Lifetime**:
  - Non-`move` closures borrowing stack locals cannot escape their defining function or outlive borrowed loans (enforced by ADR-011 provenance).
- **Diagnostics**:
  - Escaping borrow capture or conflicting `&mut` capture fails closed with `WON-MEM-*` borrow diagnostics.

## 2. Alternatives & Impact on Self-Hosting
- **Alternative A (Full closures before `wonc1`)**: Requires new AST, closure type-inference, environment structs, and Drop glue before `wonc1`.
- **Alternative B (Explicit function pointers + state structs in `wonc1`)**: `compiler/wonc/` avoids closures internally, keeping closures fail-closed (`WON-SEM-010`) until owner approves this proposal.

## 3. Owner Decision Required
1. Approve closure syntax (`|...|` vs `fn(...)`) and capture-by-borrow / `move` semantics.
2. Confirm whether closures are required inside `compiler/wonc/` or may be deferred to post-bootstrap Phase 3.
