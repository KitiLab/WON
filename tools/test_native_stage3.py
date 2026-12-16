#!/usr/bin/env python3
"""Differential test harness for WON Native Backend Stage 3:
Generics (fn + struct monomorphization), strings + println + .len(),
pointers/borrows (&x, &mut x, *p), inherent/trait methods, Drop with
LIFO order + move disarming + reassignment drop, and C FFI (#import + unsafe).
Compares --backend=native vs --backend=c11 on both exit code AND stdout.
"""
import os
import subprocess
import sys
import tempfile

WONC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/won_s3/wonc_stage2"

STAGE3_TESTS = [
    ("strings_println_and_len", """fn greet(msg: &str) -> i64:
    println(msg)
    return msg.len() as i64

fn make_tag() -> &str:
    return "WON_STAGE3"

fn main() -> i32:
    let a = greet("hello native")
    let t = make_tag()
    println(t)
    return (a + (t.len() as i64)) as i32
"""),
    ("pointers_and_borrows", """struct Counter:
    var n: i64

fn inc(c: &mut Counter, by: i64):
    c.n = c.n + by

fn bump_int(p: &mut i64):
    *p = *p + 10

fn main() -> i32:
    var x: i64 = 5
    bump_int(&mut x)
    var c = Counter { n: 20 }
    inc(&mut c, 7)
    return (x + c.n) as i32
"""),
    ("methods_and_traits", """trait Scorable:
    fn score(&self) -> i64

struct Metric:
    var w: i64
    var v: i64

impl Scorable for Metric:
    fn score(&self) -> i64:
        return self.w * self.v

impl Metric:
    fn bonus(&self, k: i64) -> i64:
        return self.w + self.v + k

fn main() -> i32:
    let m1 = Metric { w: 6, v: 7 }
    let m2 = Metric { w: 6, v: 7 }
    return (m1.score() + m2.bonus(3)) as i32
"""),
    ("drop_lifo_order", """struct Guard:
    var id: i64
    var log: *mut i64

impl Drop for Guard:
    fn drop(&mut self):
        unsafe:
            let cur = *(self.log)
            *(self.log) = cur * 10 + self.id

fn run_scope(log_ptr: *mut i64):
    let g1 = Guard { id: 1, log: log_ptr }
    let g2 = Guard { id: 2, log: log_ptr }
    let g3 = Guard { id: 3, log: log_ptr }
    let _s = g1.id + g2.id + g3.id

fn main() -> i32:
    var log: i64 = 0
    run_scope((&mut log) as *mut i64)
    // Expect LIFO drop order: 3 -> 2 -> 1 => log == 321
    if log == 321:
        println("DROP_LIFO_OK")
        return 0
    return 1
"""),
    ("drop_early_return_and_nested_scope", """struct Guard:
    var id: i64
    var log: *mut i64

impl Drop for Guard:
    fn drop(&mut self):
        unsafe:
            let cur = *(self.log)
            *(self.log) = cur * 10 + self.id

fn run_nested(log_ptr: *mut i64, early: bool) -> i64:
    let outer = Guard { id: 1, log: log_ptr }
    if early:
        let inner = Guard { id: 2, log: log_ptr }
        let _k = inner.id + outer.id
        return 9
    let _o = outer.id
    return 0

fn main() -> i32:
    var log: i64 = 0
    let r = run_nested((&mut log) as *mut i64, true)
    // Early return must drop inner (2) then outer (1) => log == 21
    if r == 9 and log == 21:
        println("DROP_EARLY_RET_OK")
        return 0
    return 1
"""),
    ("drop_move_disarm_no_double_drop", """struct Token:
    var id: i64
    var count: *mut i64

impl Drop for Token:
    fn drop(&mut self):
        unsafe:
            *(self.count) = *(self.count) + self.id

fn consume(t: Token):
    let _k = t.id

fn run_move(cnt_ptr: *mut i64):
    let t = Token { id: 7, count: cnt_ptr }
    consume(t)

fn main() -> i32:
    var cnt: i64 = 0
    run_move((&mut cnt) as *mut i64)
    // Must drop exactly ONCE (cnt == 7), never twice (14)!
    return cnt as i32
"""),
    ("generics_fn_mono_scalar_and_struct", """struct Pt:
    var x: i64
    var y: i64

fn id[T](x: T) -> T:
    return x

fn first[A, B](a: A, b: B) -> A:
    return a

fn main() -> i32:
    let n = id[i64](15)
    let p = id[Pt](Pt { x: 20, y: 25 })
    let k = first[i64, bool](10, true)
    return (n + p.x + p.y + k) as i32
"""),
    ("generics_struct_box", """struct Pt:
    var x: i64
    var y: i64

struct Box[T]:
    var val: T

fn main() -> i32:
    let b1: Box[i64] = Box[i64] { val: 30 }
    let b2: Box[Pt] = Box[Pt] { val: Pt { x: 12, y: 8 } }
    return (b1.val + b2.val.x + b2.val.y) as i32
"""),
    ("c_ffi_stdlib_string_stdio", """#import <won_rt.h>

fn main() -> i32:
    var a: i64 = 0
    var n: i64 = 0
    unsafe:
        a = won_rt::abs(-42) as i64
        let s = "WON_C_FFI"
        n = won_rt::strlen(s.as_bytes().as_ptr() as *const i8) as i64
        let msg = "C_FFI_OK"
        let _r = won_rt::puts(msg.as_bytes().as_ptr() as *const i8)
    return (a + n) as i32
"""),
]

UNSUPPORTED_STAGE4_TESTS = [
    ("unsupported_float", """fn main() -> i32:
    let x: f64 = 3.14
    return 0
"""),
    ("unsupported_fstr", """fn main() -> i32:
    let x: i64 = 7
    let s = f"val={x}"
    return 0
"""),
]


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True)


def main():
    passed = 0
    failed = 0
    with tempfile.TemporaryDirectory(prefix="won_nat_s3_") as tmp:
        print("=== Stage 3 Differential Tests (--backend=native vs --backend=c11) ===")
        for name, code in STAGE3_TESTS:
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
            res_c = run([c_bin])
            res_n = run([n_bin])
            if res_c.returncode != res_n.returncode or res_c.stdout != res_n.stdout:
                print(f"[FAIL] {name}: mismatch c11=(rc={res_c.returncode}, out={res_c.stdout!r}) vs native=(rc={res_n.returncode}, out={res_n.stdout!r})")
                failed += 1
            else:
                print(f"[PASS] {name}: c11 == native (rc={res_n.returncode}, out={res_n.stdout.strip()!r})")
                passed += 1

        print("\n=== Stage 3 macOS x86_64 Mach-O Assembly Check (Strings + C FFI) ===")
        ffi_src = os.path.join(tmp, "c_ffi_stdlib_string_stdio.won")
        mac_out = os.path.join(tmp, "ffi_macos")
        r_m = run([WONC, "build", "--backend=native", "--target", "macos-x86_64", "--emit-asm", ffi_src, "-o", mac_out])
        asm_file = mac_out + ".s"
        if r_m.returncode != 0 or not os.path.exists(asm_file):
            print(f"[FAIL] macos_x86_64_stage3_asm: failed: {r_m.stdout}{r_m.stderr}")
            failed += 1
        else:
            asm_txt = open(asm_file).read()
            needed = [
                ".section __TEXT,__text,regular,pure_instructions",
                ".section __TEXT,__cstring,cstring_literals",
                "leaq L_str_0(%rip), %rax",
                "call _abs",
                "call _strlen",
                "call _puts",
            ]
            missing = [s for s in needed if s not in asm_txt]
            if missing:
                print(f"[FAIL] macos_x86_64_stage3_asm: missing {missing}")
                failed += 1
            else:
                print(f"[PASS] macos_x86_64_stage3_asm: emitted {len(asm_txt)}B valid Mach-O x86_64 assembly")
                passed += 1

        print("\n=== Stage 3 Unsupported Stage-4 Feature Rejection (WON-NAT-001) ===")
        for name, code in UNSUPPORTED_STAGE4_TESTS:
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
                print(f"[FAIL] {name}: expected WON-NAT-001, got rc={r_n.returncode} out={combined!r}")
                failed += 1

    print(f"\nSTAGE 3 SUMMARY: passed={passed} failed={failed}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
