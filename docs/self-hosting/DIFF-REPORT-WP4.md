# WON Differential Test Report (`wonc0` vs `wonc`)

- Total files tested: **47**
- Exact matches: **14**
- Mismatches (parity gaps): **33**

| File | Category | `wonc0` (`rc code@loc`) | `wonc` (`rc code@loc`) | C11 | Gate |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `tests/language-spec/valid/basics/hello.won` | valid | `rc=0 -@-` | `rc=0 -@-` | BUILD_MISMATCH | KNOWN_GAP |
| `tests/language-spec/valid/concurrency/structured_scope.won` | valid | `rc=1 WON-SEM-010@11:5` | `rc=1 WON-SYN-005@10:30` | N/A | KNOWN_GAP |
| `tests/language-spec/valid/enums/option_result_try.won` | valid | `rc=0 -@-` | `rc=0 -@-` | BUILD_MISMATCH | KNOWN_GAP |
| `tests/language-spec/valid/errors/result_propagation.won` | valid | `rc=1 WON-TYP-006@8:5` | `rc=1 WON-LEX-003@19:14` | N/A | KNOWN_GAP |
| `tests/language-spec/valid/ffi/zlib_interop.won` | valid | `rc=1 WON-INT-001@7:1` | `rc=1 WON-LEX-003@19:24` | N/A | KNOWN_GAP |
| `tests/language-spec/valid/names/forward_calls_and_shadowing.won` | valid | `rc=0 -@-` | `rc=0 -@-` | BUILD_MISMATCH | KNOWN_GAP |
| `tests/language-spec/valid/ownership/borrow_and_move.won` | valid | `rc=1 WON-ADT-004@17:9` | `rc=1 WON-LEX-003@8:14` | N/A | KNOWN_GAP |
| `tests/language-spec/valid/patterns/match_variants_and_bool.won` | valid | `rc=0 -@-` | `rc=1 WON-SYN-005@18:21` | DIFF | KNOWN_GAP |
| `tests/language-spec/valid/types/full_width_integers.won` | valid | `rc=0 -@-` | `rc=0 -@-` | DIFF | KNOWN_GAP |
| `tests/language-spec/valid/types/struct_and_enum.won` | valid | `rc=0 -@-` | `rc=1 WON-SYN-005@15:25` | BUILD_MISMATCH | KNOWN_GAP |
| `tests/language-spec/invalid/concurrency/race_condition_capture.won` | invalid | `rc=1 WON-SEM-010@11:5` | `rc=1 WON-SYN-006@11:12` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/errors/mismatched_try_error.won` | invalid | `rc=1 WON-ERR-001@11:16` | `rc=1 WON-ERR-001@11:16` | N/A | MATCH |
| `tests/language-spec/invalid/ffi/foreign_call_outside_unsafe.won` | invalid | `rc=1 WON-SEC-001@13:17` | `rc=1 WON-SYN-006@12:5` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/ffi/raw_ptr_deref_outside_unsafe.won` | invalid | `rc=1 WON-SEC-002@8:12` | `rc=1 WON-SEC-002@8:12` | N/A | MATCH |
| `tests/language-spec/invalid/names/duplicate_declaration.won` | invalid | `rc=1 WON-NAM-002@9:9` | `rc=1 WON-NAM-002@9:9` | N/A | MATCH |
| `tests/language-spec/invalid/names/undefined_identifier.won` | invalid | `rc=1 WON-NAM-001@8:12` | `rc=1 WON-NAM-001@8:12` | N/A | MATCH |
| `tests/language-spec/invalid/names/unknown_type.won` | invalid | `rc=1 WON-NAM-003@7:12` | `rc=1 WON-NAM-003@7:12` | N/A | MATCH |
| `tests/language-spec/invalid/ownership/use_after_move.won` | invalid | `rc=1 WON-TYP-006@9:5` | `rc=1 WON-SYN-006@16:45` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/patterns/match_incompatible_join.won` | invalid | `rc=1 WON-MAT-003@10:18` | `rc=1 WON-MAT-003@10:18` | N/A | MATCH |
| `tests/language-spec/invalid/patterns/non_exhaustive_match.won` | invalid | `rc=1 WON-MAT-001@13:12` | `rc=1 WON-MAT-001@13:12` | N/A | MATCH |
| `tests/language-spec/invalid/structs/missing_and_immutable_field.won` | invalid | `rc=1 WON-ADT-002@12:22` | `rc=1 WON-ADT-002@12:22` | N/A | MATCH |
| `tests/language-spec/invalid/syntax/brace_block_syntax.won` | invalid | `rc=1 WON-SYN-005@7:18` | `rc=1 WON-LEX-003@8:13` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/inconsistent_dedentation.won` | invalid | `rc=1 WON-SYN-003@10:1` | `rc=1 WON-LEX-002@10:7` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/invalid_assignment_target.won` | invalid | `rc=1 WON-SYN-009@8:11` | `rc=0 -@-` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/invalid_interpolation_delimiter.won` | invalid | `rc=1 WON-SYN-007@9:21` | `rc=0 -@-` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/invalid_type_annotation.won` | invalid | `rc=1 WON-SYN-005@8:12` | `rc=1 WON-SYN-005@8:12` | N/A | MATCH |
| `tests/language-spec/invalid/syntax/malformed_function_declaration.won` | invalid | `rc=1 WON-SYN-008@7:7` | `rc=1 WON-SYN-005@7:4` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/malformed_generic_args.won` | invalid | `rc=1 WON-SYN-005@8:17` | `rc=1 WON-SYN-006@8:16` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/malformed_range_expression.won` | invalid | `rc=1 WON-SYN-009@8:18` | `rc=1 WON-SYN-006@8:14` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/missing_block_body.won` | invalid | `rc=1 WON-SYN-004@8:1` | `rc=1 WON-SYN-006@8:1` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/missing_closing_delimiter.won` | invalid | `rc=1 WON-SYN-007@9:1` | `rc=1 WON-SYN-005@9:1` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/tab_indentation.won` | invalid | `rc=1 WON-SYN-001@9:1` | `rc=0 -@-` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/syntax/unexpected_indentation.won` | invalid | `rc=1 WON-SYN-002@9:1` | `rc=1 WON-SYN-006@9:9` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/types/implicit_coercion.won` | invalid | `rc=1 WON-TYP-001@10:29` | `rc=1 WON-SYN-006@10:45` | N/A | KNOWN_GAP |
| `tests/language-spec/invalid/types/int_overflow_u128.won` | invalid | `rc=1 WON-TYP-003@8:31` | `rc=1 WON-TYP-003@8:31` | N/A | MATCH |
| `tests/language-spec/invalid/types/integer_literal_overflow.won` | invalid | `rc=1 WON-TYP-003@8:24` | `rc=1 WON-TYP-003@8:24` | N/A | MATCH |
| `tests/language-spec/invalid/types/invalid_method_args.won` | invalid | `rc=1 WON-TYP-001@9:18` | `rc=1 WON-TYP-001@9:18` | N/A | MATCH |
| `tests/language-spec/invalid/types/non_bool_condition.won` | invalid | `rc=1 WON-TYP-002@8:8` | `rc=1 WON-TYP-002@8:8` | N/A | MATCH |
| `tests/language-spec/invalid/types/unsized_str_by_value.won` | invalid | `rc=1 WON-TYP-006@8:14` | `rc=1 WON-TYP-006@8:14` | N/A | MATCH |
| `tests/language-spec/invalid/utf8/invalid_utf8.won` | invalid | `rc=1 WON-LEX-004@7:14` | `rc=1 WON-LEX-001@1:1` | N/A | KNOWN_GAP |
| `examples/fast_cli/main.won` | examples | `rc=0 -@-` | `rc=0 -@-` | DIFF | KNOWN_GAP |
| `examples/ffi_buffer/main.won` | examples | `rc=0 -@-` | `rc=0 -@-` | BUILD_MISMATCH | KNOWN_GAP |
| `examples/json_pipeline/main.won` | examples | `rc=1 WON-ADT-001@20:55` | `rc=0 -@-` | N/A | KNOWN_GAP |
| `examples/phase2_apps/multi_mod_app/main.won` | examples | `rc=0 -@-` | `rc=1 -@-` | BUILD_MISMATCH | KNOWN_GAP |
| `examples/phase2_apps/multi_mod_app/math_utils.won` | examples | `rc=0 -@-` | `rc=1 WON-SYN-005@8:22` | DIFF | KNOWN_GAP |
| `examples/phase2_apps/sqlite_app/main.won` | examples | `rc=0 -@-` | `rc=0 -@-` | BUILD_MISMATCH | KNOWN_GAP |
| `examples/zlib_compression.won` | examples | `rc=0 -@-` | `rc=1 WON-LEX-003@16:28` | BUILD_MISMATCH | KNOWN_GAP |
