"""Minimal, stateless, fail-closed proof-certificate checker for won.proof/v1.

Hardened for WON 4.7.B (FV-01 through FV-06):
  - FV-01: Distinct non-empty string variables required for bounds_discharge (no 0 <= i < i).
  - FV-02: kats_refine binds bounds_ref index_var & len_var directly to load operands.
  - FV-03: External trusted expected_obligation_sha256 required (no self-chosen premises).
  - FV-04: Strict opcode arity/schema + explicit i64 no-overflow range validation.
  - FV-05: Strict JSON loader rejecting duplicate keys and NaN/Infinity.
  - FV-06: All malformed inputs raise ProofError (never raw ValueError/TypeError/KeyError).
"""

from typing import Dict, Any, Tuple, Optional
from schema import SCHEMA_VERSION, normalize_ineq, obligation_hash, parse_strict_json


I64_MIN = -(1 << 63)
I64_MAX = (1 << 63) - 1

# Verified TIR -> KATS lowering table: (tir_op, kats_op) -> exact_operand_arity
ALLOWED_KATS_REFINEMENTS = {
    ("tir.add_i64", "kats.add_r64"): 3,
    ("tir.sub_i64", "kats.sub_r64"): 3,
    ("tir.cmp_lt_i64", "kats.cmp_setl"): 3,
    ("tir.load_checked_i64", "kats.mov_r64_mem"): 3,  # [dst_reg, base_ptr, idx_var]
    ("tir.ret_i64", "kats.ret"): 1,
}


class ProofError(Exception):
    """Raised whenever a certificate fails soundness or structural validation."""


def _check_ineq_step(fact: Any) -> Tuple[Tuple[Tuple[str, int], ...], int]:
    if not isinstance(fact, dict) or fact.get("kind") != "ineq":
        raise ProofError("Expected 'ineq' fact")
    if "coeffs" not in fact or "rhs" not in fact:
        raise ProofError("Inequality missing 'coeffs' or 'rhs'")
    try:
        norm = normalize_ineq(fact["coeffs"], fact["rhs"])
    except Exception as e:
        raise ProofError(f"Malformed inequality: {e}") from e
    # FV-04: Reject out-of-range i64 constants in integer arithmetic steps
    if norm[1] < I64_MIN or norm[1] > I64_MAX:
        raise ProofError(f"Inequality rhs {norm[1]} exceeds signed i64 range")
    return norm


def verify_certificate_json(raw_json: str, expected_obligation_sha256: str) -> Tuple[bool, str]:
    """Parse strict JSON (FV-05) and verify against an externally anchored obligation hash (FV-03)."""
    try:
        cert = parse_strict_json(raw_json)
    except Exception as e:
        raise ProofError(f"Invalid strict JSON certificate: {e}") from e
    return verify_certificate(cert, expected_obligation_sha256=expected_obligation_sha256)


def verify_certificate(
    cert: Dict[str, Any],
    expected_obligation_sha256: Optional[str] = None,
) -> Tuple[bool, str]:
    """Verify a won.proof/v1 certificate from scratch (zero cache, fail-closed)."""
    if not isinstance(cert, dict):
        raise ProofError("Certificate must be a JSON object")
    if cert.get("schema_version") != SCHEMA_VERSION:
        raise ProofError(f"Unsupported schema_version: {cert.get('schema_version')!r}")

    # FV-03: Require caller-supplied trusted obligation hash
    if not isinstance(expected_obligation_sha256, str) or len(expected_obligation_sha256) != 64:
        raise ProofError(
            "Missing trusted expected_obligation_sha256 from verification context (self-anchored certificates are rejected)"
        )

    obligation = cert.get("obligation")
    if not isinstance(obligation, dict):
        raise ProofError("Missing obligation object")

    try:
        actual_hash = obligation_hash(obligation)
    except Exception as e:
        raise ProofError(f"Non-canonical obligation: {e}") from e

    if cert.get("obligation_sha256") != actual_hash or actual_hash != expected_obligation_sha256:
        raise ProofError("Obligation SHA-256 mismatch against trusted expected obligation")

    premises_raw = obligation.get("premises", {})
    if not isinstance(premises_raw, dict):
        raise ProofError("obligation.premises must be a dict")

    known_ineqs: Dict[str, Tuple[Tuple[Tuple[str, int], ...], int]] = {}
    known_bounds: Dict[str, Tuple[str, str, Optional[str]]] = {}
    known_refines: Dict[str, Tuple[str, str, Tuple[str, ...]]] = {}

    premise_ineqs: Dict[str, Tuple[Tuple[Tuple[str, int], ...], int]] = {}
    for pname, pfact in premises_raw.items():
        if not isinstance(pname, str) or not pname:
            raise ProofError("Premise name must be non-empty string")
        premise_ineqs[pname] = _check_ineq_step(pfact)

    steps = cert.get("steps")
    if not isinstance(steps, list) or len(steps) == 0:
        raise ProofError("Certificate must contain at least one proof step")

    for idx, step in enumerate(steps):
        if not isinstance(step, dict):
            raise ProofError(f"Step {idx} must be an object")
        sid = step.get("id")
        rule = step.get("rule")
        if not isinstance(sid, str) or not sid:
            raise ProofError(f"Step {idx} missing valid string 'id'")
        if sid in known_ineqs or sid in known_bounds or sid in known_refines:
            raise ProofError(f"Duplicate step id '{sid}'")

        if rule == "assume":
            pname = step.get("premise")
            if not isinstance(pname, str) or pname not in premise_ineqs:
                raise ProofError(f"Step '{sid}': unknown premise '{pname}'")
            known_ineqs[sid] = premise_ineqs[pname]

        elif rule == "linear_comb":
            terms = step.get("terms")
            target = _check_ineq_step(step.get("fact"))
            if not isinstance(terms, list) or len(terms) == 0:
                raise ProofError(f"Step '{sid}': linear_comb requires non-empty terms")
            acc_coeffs: Dict[str, int] = {}
            acc_rhs = 0
            for t in terms:
                if not isinstance(t, dict):
                    raise ProofError(f"Step '{sid}': term must be object")
                ref = t.get("ref")
                weight = t.get("weight")
                if not isinstance(ref, str) or ref not in known_ineqs:
                    raise ProofError(f"Step '{sid}': unknown ref '{ref}'")
                if not isinstance(weight, int) or isinstance(weight, bool) or weight <= 0:
                    raise ProofError(f"Step '{sid}': Farkas weight must be positive int, got {weight!r}")
                c_tuple, rhs = known_ineqs[ref]
                for var, coeff in c_tuple:
                    acc_coeffs[var] = acc_coeffs.get(var, 0) + weight * coeff
                acc_rhs += weight * rhs
            if acc_rhs < I64_MIN or acc_rhs > I64_MAX:
                raise ProofError(f"Step '{sid}': linear_comb rhs overflows signed i64")
            try:
                comb_norm = normalize_ineq(acc_coeffs, acc_rhs)
            except Exception as e:
                raise ProofError(f"Step '{sid}': {e}") from e
            if comb_norm[0] != target[0]:
                raise ProofError(f"Step '{sid}': linear_comb LHS mismatch")
            if comb_norm[1] > target[1]:
                raise ProofError(f"Step '{sid}': unsound weakening: derived rhs {comb_norm[1]} > target rhs {target[1]}")
            known_ineqs[sid] = target

        elif rule == "bounds_discharge":
            idx_var = step.get("index_var")
            len_var = step.get("len_var")
            base_ptr = step.get("base_ptr")
            lo_ref = step.get("lo_ref")
            hi_ref = step.get("hi_ref")
            # FV-01 & FV-06: Validate distinct non-empty strings
            if not isinstance(idx_var, str) or not idx_var or not isinstance(len_var, str) or not len_var:
                raise ProofError(f"Step '{sid}': index_var and len_var must be non-empty strings")
            if idx_var == len_var:
                raise ProofError(f"Step '{sid}': index_var and len_var must be distinct (cannot prove 0 <= {idx_var} < {len_var})")
            if base_ptr is not None and (not isinstance(base_ptr, str) or not base_ptr):
                raise ProofError(f"Step '{sid}': base_ptr must be non-empty string if provided")
            if not isinstance(lo_ref, str) or lo_ref not in known_ineqs or not isinstance(hi_ref, str) or hi_ref not in known_ineqs:
                raise ProofError(f"Step '{sid}': bounds_discharge references unknown step")
            lo_c, lo_rhs = known_ineqs[lo_ref]
            hi_c, hi_rhs = known_ineqs[hi_ref]
            want_lo = normalize_ineq({idx_var: -1}, 0)
            want_hi = normalize_ineq({idx_var: 1, len_var: -1}, -1)
            if lo_c != want_lo[0] or lo_rhs > want_lo[1]:
                raise ProofError(f"Step '{sid}': lo_ref does not establish 0 <= {idx_var}")
            if hi_c != want_hi[0] or hi_rhs > want_hi[1]:
                raise ProofError(f"Step '{sid}': hi_ref does not establish {idx_var} < {len_var}")
            known_bounds[sid] = (idx_var, len_var, base_ptr)

        elif rule == "kats_refine":
            tir_op = step.get("tir_op")
            kats_op = step.get("kats_op")
            operands = step.get("operands")
            key = (tir_op, kats_op)
            if key not in ALLOWED_KATS_REFINEMENTS:
                raise ProofError(f"Step '{sid}': unverified TIR->KATS lowering ({tir_op} -> {kats_op})")
            req_arity = ALLOWED_KATS_REFINEMENTS[key]
            if not isinstance(operands, list) or len(operands) != req_arity or not all(isinstance(x, str) and x for x in operands):
                raise ProofError(f"Step '{sid}': opcode {tir_op} requires exactly {req_arity} non-empty string operands")
            if tir_op == "tir.load_checked_i64":
                bref = step.get("bounds_ref")
                if not isinstance(bref, str) or bref not in known_bounds:
                    raise ProofError(f"Step '{sid}': tir.load_checked_i64 requires valid bounds_ref")
                b_idx, _b_len, b_base = known_bounds[bref]
                # FV-02: Bind bounds_ref directly to load operands [dst, base_ptr, idx_var]
                if operands[2] != b_idx:
                    raise ProofError(f"Step '{sid}': bounds_ref index '{b_idx}' does not match load index operand '{operands[2]}'")
                if b_base is None or operands[1] != b_base:
                    raise ProofError(f"Step '{sid}': bounds_ref base_ptr '{b_base}' does not match load base operand '{operands[1]}'")
            known_refines[sid] = (tir_op, kats_op, tuple(operands))

        else:
            raise ProofError(f"Step '{sid}': unknown inference rule '{rule}'")

    concl = cert.get("conclusion_step")
    goal = obligation.get("goal")
    if not isinstance(goal, dict):
        raise ProofError("Missing obligation.goal")

    gkind = goal.get("kind")
    if gkind == "ineq":
        if not isinstance(concl, str) or concl not in known_ineqs:
            raise ProofError(f"Conclusion step '{concl}' is not a verified inequality")
        want = _check_ineq_step(goal)
        if known_ineqs[concl] != want:
            raise ProofError("Conclusion mismatch")
    elif gkind == "bounds_safe":
        if not isinstance(concl, str) or concl not in known_bounds:
            raise ProofError(f"Conclusion step '{concl}' is not a verified bounds_discharge")
        want_b = (goal.get("index_var"), goal.get("len_var"))
        got_b = (known_bounds[concl][0], known_bounds[concl][1])
        if got_b != want_b:
            raise ProofError(f"Bounds conclusion mismatch: got {got_b}, expected {want_b}")
    elif gkind == "kats_refines":
        if not isinstance(concl, str) or concl not in known_refines:
            raise ProofError(f"Conclusion step '{concl}' is not a verified kats_refine")
        want_r = (goal.get("tir_op"), goal.get("kats_op"), tuple(goal.get("operands", [])))
        if known_refines[concl] != want_r:
            raise ProofError("Refinement conclusion mismatch")
    else:
        raise ProofError(f"Unsupported goal kind: {gkind!r}")

    return True, f"VERIFIED ({gkind}, {len(steps)} steps, sha256={actual_hash[:12]})"
