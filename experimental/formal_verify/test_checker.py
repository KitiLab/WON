#!/usr/bin/env python3
"""Positive and adversarial negative tests (including FV-01..FV-06) for WON proof checker."""

import copy
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from schema import SCHEMA_VERSION, obligation_hash
from checker import verify_certificate, verify_certificate_json, ProofError


def make_cert(obligation, steps, conclusion_step):
    h = obligation_hash(obligation)
    return {
        "schema_version": SCHEMA_VERSION,
        "obligation_sha256": h,
        "obligation": obligation,
        "steps": steps,
        "conclusion_step": conclusion_step,
    }, h


def expect_reject(name, cert, expected_hash=None):
    try:
        verify_certificate(cert, expected_obligation_sha256=expected_hash)
    except ProofError as e:
        print(f"  [PASS-REJECT] {name}: {e}")
        return
    raise AssertionError(f"SOUNDNESS BUG: invalid certificate '{name}' was ACCEPTED!")


def main():
    # 1. POSITIVE: Linear arithmetic contract
    ob1 = {
        "name": "add_lower_bound",
        "premises": {
            "p1": {"kind": "ineq", "coeffs": {"x": -1}, "rhs": -1},
            "p2": {"kind": "ineq", "coeffs": {"y": -1}, "rhs": -2},
        },
        "goal": {"kind": "ineq", "coeffs": {"x": -1, "y": -1}, "rhs": -3},
    }
    cert1, h1 = make_cert(
        ob1,
        [
            {"id": "s1", "rule": "assume", "premise": "p1"},
            {"id": "s2", "rule": "assume", "premise": "p2"},
            {
                "id": "s3",
                "rule": "linear_comb",
                "terms": [{"ref": "s1", "weight": 1}, {"ref": "s2", "weight": 1}],
                "fact": {"kind": "ineq", "coeffs": {"x": -1, "y": -1}, "rhs": -3},
            },
        ],
        "s3",
    )
    ok, msg = verify_certificate(cert1, expected_obligation_sha256=h1)
    assert ok
    print(f"  [PASS] Positive 1 (linear arithmetic): {msg}")

    # 2. POSITIVE: Bounds discharge + TIR->KATS load refinement (base_ptr & index bound)
    ob2 = {
        "name": "checked_load_kats_refinement",
        "premises": {
            "nonneg": {"kind": "ineq", "coeffs": {"i": -1}, "rhs": 0},
            "inbounds": {"kind": "ineq", "coeffs": {"i": 1, "n": -1}, "rhs": -1},
        },
        "goal": {
            "kind": "kats_refines",
            "tir_op": "tir.load_checked_i64",
            "kats_op": "kats.mov_r64_mem",
            "operands": ["r0", "r1", "i"],
        },
    }
    cert2, h2 = make_cert(
        ob2,
        [
            {"id": "a1", "rule": "assume", "premise": "nonneg"},
            {"id": "a2", "rule": "assume", "premise": "inbounds"},
            {"id": "b1", "rule": "bounds_discharge", "index_var": "i", "len_var": "n", "base_ptr": "r1", "lo_ref": "a1", "hi_ref": "a2"},
            {
                "id": "r1",
                "rule": "kats_refine",
                "tir_op": "tir.load_checked_i64",
                "kats_op": "kats.mov_r64_mem",
                "operands": ["r0", "r1", "i"],
                "bounds_ref": "b1",
            },
        ],
        "r1",
    )
    ok, msg = verify_certificate(cert2, expected_obligation_sha256=h2)
    assert ok
    print(f"  [PASS] Positive 2 (bounds + TIR->KATS refinement): {msg}")

    # Original 6 negative tests
    bad1 = copy.deepcopy(cert1)
    bad1["steps"][2]["terms"][0]["weight"] = -1
    expect_reject("negative_farkas_weight", bad1, h1)

    bad2 = copy.deepcopy(cert1)
    bad2["obligation"]["goal"]["rhs"] = -4
    h_bad2 = obligation_hash(bad2["obligation"])
    bad2["obligation_sha256"] = h_bad2
    bad2["steps"][2]["fact"]["rhs"] = -4
    expect_reject("unsound_strengthening", bad2, h_bad2)

    bad3 = copy.deepcopy(cert1)
    bad3["obligation_sha256"] = "0" * 64
    expect_reject("tampered_obligation_hash", bad3, h1)

    bad4 = copy.deepcopy(cert2)
    bad4["obligation"]["premises"]["inbounds"]["rhs"] = 0
    h_bad4 = obligation_hash(bad4["obligation"])
    bad4["obligation_sha256"] = h_bad4
    expect_reject("off_by_one_bounds_forgery", bad4, h_bad4)

    bad5 = copy.deepcopy(cert2)
    del bad5["steps"][3]["bounds_ref"]
    expect_reject("unchecked_kats_load_refinement", bad5, h2)

    bad6 = copy.deepcopy(cert2)
    bad6["obligation"]["goal"]["kats_op"] = "kats.syscall_raw"
    h_bad6 = obligation_hash(bad6["obligation"])
    bad6["obligation_sha256"] = h_bad6
    bad6["steps"][3]["kats_op"] = "kats.syscall_raw"
    expect_reject("unverified_kats_opcode", bad6, h_bad6)

    # NEW FV-01: 0 <= i < i aliasing forgery
    ob_fv1 = {
        "name": "fv01_alias",
        "premises": {
            "p1": {"kind": "ineq", "coeffs": {"i": -1}, "rhs": 0},
            "p2": {"kind": "ineq", "coeffs": {"i": -1}, "rhs": -1},
        },
        "goal": {"kind": "bounds_safe", "index_var": "i", "len_var": "i"},
    }
    c_fv1, h_fv1 = make_cert(
        ob_fv1,
        [
            {"id": "s1", "rule": "assume", "premise": "p1"},
            {"id": "s2", "rule": "assume", "premise": "p2"},
            {"id": "b1", "rule": "bounds_discharge", "index_var": "i", "len_var": "i", "lo_ref": "s1", "hi_ref": "s2"},
        ],
        "b1",
    )
    expect_reject("FV-01_index_equals_len", c_fv1, h_fv1)

    # NEW FV-02: Unbound bounds_ref applied to attacker load
    c_fv2 = copy.deepcopy(cert2)
    c_fv2["obligation"]["goal"]["operands"] = ["r0", "attacker_ptr", "unbounded_idx"]
    h_fv2 = obligation_hash(c_fv2["obligation"])
    c_fv2["obligation_sha256"] = h_fv2
    c_fv2["steps"][3]["operands"] = ["r0", "attacker_ptr", "unbounded_idx"]
    expect_reject("FV-02_unbound_bounds_ref", c_fv2, h_fv2)

    # NEW FV-03: Missing external trusted obligation anchor
    expect_reject("FV-03_self_anchored_rejected", cert1, expected_hash=None)

    # NEW FV-04: Wrong opcode arity (1-operand tir.add_i64) & i64 overflow rhs
    ob_fv4 = {
        "name": "fv04_arity",
        "premises": {},
        "goal": {"kind": "kats_refines", "tir_op": "tir.add_i64", "kats_op": "kats.add_r64", "operands": ["r0"]},
    }
    c_fv4, h_fv4 = make_cert(
        ob_fv4,
        [{"id": "r1", "rule": "kats_refine", "tir_op": "tir.add_i64", "kats_op": "kats.add_r64", "operands": ["r0"]}],
        "r1",
    )
    expect_reject("FV-04_wrong_opcode_arity", c_fv4, h_fv4)

    # NEW FV-05: Duplicate JSON keys and NaN rejected by strict JSON loader
    dup_json = '{"schema_version":"won.proof/v1","schema_version":"won.proof/v1"}'
    try:
        verify_certificate_json(dup_json, h1)
        raise AssertionError("FV-05 duplicate key accepted!")
    except ProofError as e:
        print(f"  [PASS-REJECT] FV-05_duplicate_json_key: {e}")

    nan_json = '{"schema_version":"won.proof/v1","rhs":NaN}'
    try:
        verify_certificate_json(nan_json, h1)
        raise AssertionError("FV-05 NaN accepted!")
    except ProofError as e:
        print(f"  [PASS-REJECT] FV-05_nan_constant: {e}")

    # NEW FV-06: Non-string bounds_discharge var raises ProofError (not ValueError)
    c_fv6 = copy.deepcopy(cert2)
    c_fv6["steps"][2]["index_var"] = 123
    expect_reject("FV-06_non_string_bounds_var", c_fv6, h2)

    print("\n[ALL PASS] Experimental formal_verify checker: 2 positive + 13 adversarial negative tests (incl. FV-01..FV-06) passed!")


if __name__ == "__main__":
    main()
