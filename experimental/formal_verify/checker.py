"""Minimal, stateless, fail-closed proof-certificate checker for won.proof/v1."""

from typing import Dict, Any, Tuple
from schema import SCHEMA_VERSION, normalize_ineq, obligation_hash


# Verified TIR -> KATS lowering table: (tir_op, kats_op) -> required_operands_match
ALLOWED_KATS_REFINEMENTS = {
    ("tir.add_i64", "kats.add_r64"),
    ("tir.sub_i64", "kats.sub_r64"),
    ("tir.cmp_lt_i64", "kats.cmp_setl"),
    ("tir.load_checked_i64", "kats.mov_r64_mem"),
    ("tir.ret_i64", "kats.ret"),
}


class ProofError(Exception):
    """Raised whenever a certificate fails soundness or structural validation."""


def _check_ineq_step(fact: Dict[str, Any]) -> Tuple[Tuple[Tuple[str, int], ...], int]:
    if not isinstance(fact, dict) or fact.get("kind") != "ineq":
        raise ProofError("Expected 'ineq' fact")
    try:
        return normalize_ineq(fact["coeffs"], fact["rhs"])
    except Exception as e:
        raise ProofError(f"Malformed inequality: {e}") from e


def verify_certificate(cert: Dict[str, Any]) -> Tuple[bool, str]:
    """Verify a won.proof/v1 certificate from scratch (zero cache, fail-closed)."""
    if not isinstance(cert, dict):
        raise ProofError("Certificate must be a JSON object")
    if cert.get("schema_version") != SCHEMA_VERSION:
        raise ProofError(f"Unsupported schema_version: {cert.get('schema_version')!r}")

    obligation = cert.get("obligation")
    if not isinstance(obligation, dict):
        raise ProofError("Missing obligation object")

    expected_hash = obligation_hash(obligation)
    if cert.get("obligation_sha256") != expected_hash:
        raise ProofError("Obligation SHA-256 mismatch (certificate does not bind to obligation)")

    premises_raw = obligation.get("premises", {})
    if not isinstance(premises_raw, dict):
        raise ProofError("obligation.premises must be a dict")

    # Map fact_id -> canonical fact tuple
    known_ineqs: Dict[str, Tuple[Tuple[Tuple[str, int], ...], int]] = {}
    known_bounds: Dict[str, Tuple[str, str]] = {}
    known_refines: Dict[str, Tuple[str, str, Tuple[str, ...]]] = {}

    premise_ineqs: Dict[str, Tuple[Tuple[Tuple[str, int], ...], int]] = {}
    for pname, pfact in premises_raw.items():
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
            if pname not in premise_ineqs:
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
                if ref not in known_ineqs:
                    raise ProofError(f"Step '{sid}': unknown ref '{ref}'")
                if not isinstance(weight, int) or isinstance(weight, bool) or weight <= 0:
                    raise ProofError(f"Step '{sid}': Farkas weight must be positive int, got {weight!r}")
                c_tuple, rhs = known_ineqs[ref]
                for var, coeff in c_tuple:
                    acc_coeffs[var] = acc_coeffs.get(var, 0) + weight * coeff
                acc_rhs += weight * rhs
            comb_norm = normalize_ineq(acc_coeffs, acc_rhs)
            # Sound weakening: LHS coefficients must match identically, and acc_rhs <= target_rhs
            if comb_norm[0] != target[0]:
                raise ProofError(f"Step '{sid}': linear_comb LHS mismatch: derived {comb_norm[0]} != target {target[0]}")
            if comb_norm[1] > target[1]:
                raise ProofError(f"Step '{sid}': unsound weakening: derived rhs {comb_norm[1]} > target rhs {target[1]}")
            known_ineqs[sid] = target

        elif rule == "bounds_discharge":
            idx_var = step.get("index_var")
            len_var = step.get("len_var")
            lo_ref = step.get("lo_ref")
            hi_ref = step.get("hi_ref")
            if lo_ref not in known_ineqs or hi_ref not in known_ineqs:
                raise ProofError(f"Step '{sid}': bounds_discharge references unknown step")
            # Need -idx_var <= 0 (i.e. idx >= 0) and idx_var - len_var <= -1 (i.e. idx < len)
            lo_c, lo_rhs = known_ineqs[lo_ref]
            hi_c, hi_rhs = known_ineqs[hi_ref]
            want_lo = normalize_ineq({idx_var: -1}, 0)
            want_hi = normalize_ineq({idx_var: 1, len_var: -1}, -1)
            if lo_c != want_lo[0] or lo_rhs > want_lo[1]:
                raise ProofError(f"Step '{sid}': lo_ref does not establish 0 <= {idx_var}")
            if hi_c != want_hi[0] or hi_rhs > want_hi[1]:
                raise ProofError(f"Step '{sid}': hi_ref does not establish {idx_var} < {len_var}")
            known_bounds[sid] = (idx_var, len_var)

        elif rule == "kats_refine":
            tir_op = step.get("tir_op")
            kats_op = step.get("kats_op")
            operands = step.get("operands")
            if (tir_op, kats_op) not in ALLOWED_KATS_REFINEMENTS:
                raise ProofError(f"Step '{sid}': unverified TIR->KATS lowering ({tir_op} -> {kats_op})")
            if not isinstance(operands, list) or not all(isinstance(x, str) and x for x in operands):
                raise ProofError(f"Step '{sid}': operands must be list[str]")
            if tir_op == "tir.load_checked_i64":
                bref = step.get("bounds_ref")
                if bref not in known_bounds:
                    raise ProofError(f"Step '{sid}': tir.load_checked_i64 requires valid bounds_ref")
            known_refines[sid] = (tir_op, kats_op, tuple(operands))

        else:
            raise ProofError(f"Step '{sid}': unknown inference rule '{rule}'")

    # Verify conclusion matches obligation.goal structurally
    concl = cert.get("conclusion_step")
    goal = obligation.get("goal")
    if not isinstance(goal, dict):
        raise ProofError("Missing obligation.goal")

    gkind = goal.get("kind")
    if gkind == "ineq":
        if concl not in known_ineqs:
            raise ProofError(f"Conclusion step '{concl}' is not a verified inequality")
        want = _check_ineq_step(goal)
        if known_ineqs[concl] != want:
            raise ProofError(f"Conclusion mismatch: got {known_ineqs[concl]}, expected {want}")
    elif gkind == "bounds_safe":
        if concl not in known_bounds:
            raise ProofError(f"Conclusion step '{concl}' is not a verified bounds_discharge")
        want_b = (goal.get("index_var"), goal.get("len_var"))
        if known_bounds[concl] != want_b:
            raise ProofError(f"Bounds conclusion mismatch: got {known_bounds[concl]}, expected {want_b}")
    elif gkind == "kats_refines":
        if concl not in known_refines:
            raise ProofError(f"Conclusion step '{concl}' is not a verified kats_refine")
        want_r = (goal.get("tir_op"), goal.get("kats_op"), tuple(goal.get("operands", [])))
        if known_refines[concl] != want_r:
            raise ProofError(f"Refinement conclusion mismatch: got {known_refines[concl]}, expected {want_r}")
    else:
        raise ProofError(f"Unsupported goal kind: {gkind!r}")

    return True, f"VERIFIED ({gkind}, {len(steps)} steps, sha256={expected_hash[:12]})"
