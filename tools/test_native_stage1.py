#!/usr/bin/env python3
"""Differential test harness for WON Native Backend Stage 1:
Compares --backend=native vs --backend=c11 on every test, verifies macOS x86_64 Mach-O
assembly emission, and verifies unsupported features fail cleanly with WON-NAT-001.
"""
import os
import subprocess
import sys
import tempfile

WONC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/won_s1/wonc_stage2"

POSITIVE_TESTS = [
    ("ret_const", """fn main() -> i32:
    return 42
"""),
    ("arith_precedence", """fn main() -> i32:
    let a: i64 = 10 + 20 * 3 - 8 / 2 + 17 % 5
    return a as i32
"""),
    ("neg_div_rem", """fn main() -> i32:
    let a: i64 = -43
    let q: i64 = a / 5
    let r: i64 = a % 5
    return (0 - q * 10 - r) as i32
"""),
    ("bitwise_and_shifts", """fn main() -> i32:
    let x: i64 = (1 << 5) | (3 << 2)
    let y: i64 = (x ^ 7) & 63
    let z: i64 = (y >> 1) + 10
    return z as i32
"""),
    ("comparisons_and_bool", """fn check(a: i64, b: i64) -> bool:
    return (a < b) and (a != b) and (b >= a) and not (a > b)

fn main() -> i32:
    if check(3, 7) and not check(7, 3):
        return 19
    return 1
"""),
    ("short_circuit_block_params", """fn div_zero_trap() -> i64:
    let z: i64 = 0
    return 100 / z

fn main() -> i32:
    // If short-circuit fails, div_zero_trap() crashes with SIGFPE!
    var score: i64 = 0
    if false and (div_zero_trap() > 0):
        score = score + 100
    else:
        score = score + 11
    if true or (div_zero_trap() > 0):
        score = score + 22
    if (1 == 1) and (2 == 2):
        score = score + 33
    return score as i32
"""),
    ("if_elif_else", """fn classify(x: i64) -> i64:
    if x < 0:
        return 1
    elif x == 0:
        return 2
    elif x < 10:
        return 3
    else:
        return 4

fn main() -> i32:
    return (classify(-5) + classify(0) * 10 + classify(5) * 20 + classify(50)) as i32
"""),
    ("while_sum", """fn main() -> i32:
    var i: i64 = 1
    var s: i64 = 0
    while i <= 10:
        s = s + i
        i = i + 1
    return s as i32
"""),
    ("while_break_continue", """fn main() -> i32:
    var i: i64 = 0
    var s: i64 = 0
    while i < 20:
        i = i + 1
        if (i % 2) == 0:
            continue
        if i > 11:
            break
        s = s + i
    return s as i32
"""),
    ("nested_while", """fn main() -> i32:
    var i: i64 = 0
    var total: i64 = 0
    while i < 5:
        var j: i64 = 0
        while j < 4:
            total = total + i + j
            j = j + 1
        i = i + 1
    return total as i32
"""),
    ("recursion_fib", """fn fib(n: i64) -> i64:
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)

fn main() -> i32:
    return fib(10) as i32
"""),
    ("gcd_and_multi_fn", """fn gcd(a: i64, b: i64) -> i64:
    var x = a
    var y = b
    while y != 0:
        let t = x % y
        x = y
        y = t
    return x

fn lcm(a: i64, b: i64) -> i64:
    return (a / gcd(a, b)) * b

fn main() -> i32:
    return (gcd(48, 18) + lcm(6, 15)) as i32
"""),
    ("sysv_8_args_stack_overflow", """fn sum8(a: i64, b: i64, c: i64, d: i64, e: i64, f: i64, g: i64, h: i64) -> i64:
    return a + b * 2 + c + d + e + f + g * 3 + h * 4

fn sum9(a: i64, b: i64, c: i64, d: i64, e: i64, f: i64, g: i64, h: i64, k: i64) -> i64:
    return sum8(a, b, c, d, e, f, g, h) + k * 5

fn main() -> i32:
    return sum9(1, 2, 3, 4, 5, 6, 7, 8, 9) as i32
"""),
    ("void_fn_and_hex_bin", """fn noop(x: i64):
    let y = x + 1

fn main() -> i32:
    noop(10)
    let h: i64 = 0x2A
    let b: i64 = 0b10101
    return (h + b) as i32
"""),
]

UNSUPPORTED_TESTS = [
    ("unsupported_struct", """struct Point:
    var x: i64
    var y: i64

fn main() -> i32:
    let p = Point { x: 1, y: 2 }
    return p.x as i32
"""),
    ("unsupported_string", """fn main() -> i32:
    let s = "hello"
    return 0
"""),
    ("unsupported_array", """fn main() -> i32:
    let a: [i64; 3] = [1, 2, 3]
    return a[0] as i32
"""),
    ("unsupported_enum_match", """enum Color:
    Red
    Blue

fn main() -> i32:
    let c = Color::Red
    return match c:
        Color::Red => 1
        Color::Blue => 2
"""),
    ("unsupported_generic", """fn id[T](x: T) -> T:
    return x

fn main() -> i32:
    return id(7) as i32
"""),
]


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True)


def main():
    passed = 0
    failed = 0
    with tempfile.TemporaryDirectory(prefix="won_nat_s1_") as tmp:
        print("=== Stage 1 Differential Tests (--backend=native vs --backend=c11) ===")
        for name, code in POSITIVE_TESTS:
            src = os.path.join(tmp, f"{name}.won")
            c_bin = os.path.join(tmp, f"{name}_c11")
            n_bin = os.path.join(tmp, f"{name}_nat")
            with open(src, "w") as f:
                f.write(code)
            r_c = run([WONC, "build", "--backend=c11", src, "-o", c_bin])
            r_n = run([WONC, "build", "--backend=native", src, "-o", n_bin])
            if r_c.returncode != 0:
                print(f"[FAIL] {name}: c11 build failed: {r_c.stdout}{r_c.stderr}")
                failed += 1
                continue
            if r_n.returncode != 0:
                print(f"[FAIL] {name}: native build failed: {r_n.stdout}{r_n.stderr}")
                failed += 1
                continue
            ec_c = run([c_bin]).returncode
            ec_n = run([n_bin]).returncode
            if ec_c != ec_n:
                print(f"[FAIL] {name}: exit mismatch (c11={ec_c}, native={ec_n})")
                failed += 1
            else:
                print(f"[PASS] {name}: c11={ec_c} == native={ec_n}")
                passed += 1

        print("\n=== Stage 1 macOS x86_64 Mach-O Assembly Check ===")
        fib_src = os.path.join(tmp, "recursion_fib.won")
        mac_out = os.path.join(tmp, "fib_macos")
        r_m = run([WONC, "build", "--backend=native", "--target", "macos-x86_64", "--emit-asm", fib_src, "-o", mac_out])
        asm_file = mac_out + ".s"
        if r_m.returncode != 0 or not os.path.exists(asm_file):
            print(f"[FAIL] macos_x86_64_asm: failed: {r_m.stdout}{r_m.stderr}")
            failed += 1
        else:
            asm_txt = open(asm_file).read()
            needed = [
                ".section __TEXT,__text,regular,pure_instructions",
                ".globl _main",
                "_main:",
                ".globl _won_fib",
                "_won_fib:",
                "call _won_fib",
            ]
            missing = [s for s in needed if s not in asm_txt]
            if missing:
                print(f"[FAIL] macos_x86_64_asm: missing directives {missing}")
                failed += 1
            else:
                print(f"[PASS] macos_x86_64_asm: emitted {len(asm_txt)}B valid Mach-O x86_64 assembly")
                passed += 1

        print("\n=== Stage 1 Unsupported Feature Rejection (WON-NAT-001) ===")
        for name, code in UNSUPPORTED_TESTS:
            src = os.path.join(tmp, f"{name}.won")
            n_bin = os.path.join(tmp, f"{name}_nat")
            with open(src, "w") as f:
                f.write(code)
            r_n = run([WONC, "build", "--backend=native", src, "-o", n_bin])
            combined = r_n.stdout + r_n.stderr
            if r_n.returncode != 0 and "WON-NAT-001" in combined:
                print(f"[PASS] {name}: rejected cleanly with WON-NAT-001")
                passed += 1
            else:
                print(f"[FAIL] {name}: expected WON-NAT-001 rejection, got rc={r_n.returncode} out={combined!r}")
                failed += 1

    print(f"\nSTAGE 1 SUMMARY: passed={passed} failed={failed}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
