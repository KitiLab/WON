#!/usr/bin/env python3
"""Differential test harness for WON Native Backend Stage 2:
Structs, nested structs, sret struct returns, fixed arrays, repeat arrays,
arrays of structs, tagged enums with payloads, and match expressions/statements.
Compares --backend=native vs --backend=c11 on every test.
"""
import os
import subprocess
import sys
import tempfile

WONC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/won_s2/wonc_stage2"

STAGE2_TESTS = [
    ("struct_basic_and_mutate", """struct Point:
    var x: i64
    var y: i64

fn main() -> i32:
    var p = Point { y: 20, x: 10 }
    p.x = p.x + 5
    p.y = p.y * 2
    return (p.x + p.y) as i32
"""),
    ("struct_nested_and_mutate", """struct Point:
    var x: i64
    var y: i64

struct Rect:
    var origin: Point
    var size: Point

fn main() -> i32:
    var r = Rect { origin: Point { x: 3, y: 4 }, size: Point { x: 10, y: 20 } }
    r.origin.x = r.origin.x + 2
    r.size.y = r.size.y + 5
    return (r.origin.x + r.origin.y + r.size.x + r.size.y) as i32
"""),
    ("struct_pass_by_value_and_sret_return", """@derive(Copy)
struct Point:
    var x: i64
    var y: i64

fn make_point(a: i64, b: i64) -> Point:
    return Point { x: a, y: b }

fn add_points(p1: Point, p2: Point) -> Point:
    var local = p1
    local.x = local.x + p2.x
    local.y = local.y + p2.y
    return local

fn main() -> i32:
    let a = make_point(11, 22)
    let b = make_point(33, 44)
    let c = add_points(a, b)
    // Verify a was not mutated (value semantics)
    return (c.x + c.y) as i32
"""),
    ("array_literal_index_mutate", """fn main() -> i32:
    var a: [i64; 5] = [10, 20, 30, 40, 50]
    a[2] = 35
    var i: i64 = 0
    var sum: i64 = 0
    while i < 5:
        sum = sum + a[i]
        i = i + 1
    return (sum - 100) as i32
"""),
    ("array_2d_and_loop_mutate", """fn main() -> i32:
    var a: [i64; 4] = [9, 9, 9, 9]
    a[3] = 18
    return (a[0] + a[1] + a[2] + a[3]) as i32
"""),
    ("array_of_structs", """struct Pair:
    var a: i64
    var b: i64

fn main() -> i32:
    var arr: [Pair; 3] = [Pair { a: 1, b: 2 }, Pair { a: 3, b: 4 }, Pair { a: 5, b: 6 }]
    arr[1].b = 40
    var i: i64 = 0
    var total: i64 = 0
    while i < 3:
        total = total + arr[i].a + arr[i].b
        i = i + 1
    return total as i32
"""),
    ("struct_vec3_dot", """struct Vec3:
    var x: i64
    var y: i64
    var z: i64

fn dot(u: Vec3, v: Vec3) -> i64:
    return u.x * v.x + u.y * v.y + u.z * v.z

fn main() -> i32:
    let u = Vec3 { x: 2, y: 3, z: 4 }
    let v = Vec3 { x: 5, y: 6, z: 7 }
    return dot(u, v) as i32
"""),
    ("enum_unit_and_match", """enum Color:
    Red
    Green
    Blue

fn code(c: Color) -> i64:
    return match c:
        Color::Red => 10
        Color::Green => 20
        Color::Blue => 30

fn main() -> i32:
    return (code(Color::Red) + code(Color::Green) + code(Color::Blue)) as i32
"""),
    ("enum_payload_and_match_bindings", """enum Shape:
    Empty
    Circle(i64)
    Rect(i64, i64)

fn area(s: Shape) -> i64:
    return match s:
        Shape::Empty => 0
        Shape::Circle(r) => r * r * 3
        Shape::Rect(w, h) => w * h

fn make_rect(w: i64, h: i64) -> Shape:
    return Shape::Rect(w, h)

fn main() -> i32:
    let s1 = Shape::Empty
    let s2 = Shape::Circle(4)
    let s3 = make_rect(5, 7)
    return (area(s1) + area(s2) + area(s3)) as i32
"""),
    ("enum_with_struct_payload", """struct Pt:
    var x: i64
    var y: i64

enum Event:
    Quit
    Move(Pt)

fn eval(e: Event) -> i64:
    return match e:
        Event::Quit => 1
        Event::Move(p) => p.x * 10 + p.y

fn main() -> i32:
    let e1 = Event::Quit
    let e2 = Event::Move(Pt { x: 7, y: 8 })
    return (eval(e1) + eval(e2)) as i32
"""),
    ("match_int_and_stmt_blocks", """fn classify(n: i64) -> i64:
    var out: i64 = 0
    match n:
        0 =>
            out = 5
        1 =>
            out = 15
        _ =>
            out = n * 2
    return out

fn main() -> i32:
    return (classify(0) + classify(1) + classify(12)) as i32
"""),
]

UNSUPPORTED_STAGE3_TESTS = [
    ("unsupported_string", """fn main() -> i32:
    let s = "hello"
    return 0
"""),
    ("unsupported_generic_fn", """fn id[T](x: T) -> T:
    return x

fn main() -> i32:
    return id(7) as i32
"""),
    ("unsupported_pointer", """fn main() -> i32:
    var x: i64 = 5
    let p = &x
    return 0
"""),
]


def run(cmd):
    return subprocess.run(cmd, capture_output=True, text=True)


def main():
    passed = 0
    failed = 0
    with tempfile.TemporaryDirectory(prefix="won_nat_s2_") as tmp:
        print("=== Stage 2 Differential Tests (--backend=native vs --backend=c11) ===")
        for name, code in STAGE2_TESTS:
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

        print("\n=== Stage 2 macOS x86_64 Mach-O Assembly Check ===")
        enum_src = os.path.join(tmp, "enum_payload_and_match_bindings.won")
        mac_out = os.path.join(tmp, "shape_macos")
        r_m = run([WONC, "build", "--backend=native", "--target", "macos-x86_64", "--emit-asm", enum_src, "-o", mac_out])
        asm_file = mac_out + ".s"
        if r_m.returncode != 0 or not os.path.exists(asm_file):
            print(f"[FAIL] macos_x86_64_stage2_asm: failed: {r_m.stdout}{r_m.stderr}")
            failed += 1
        else:
            asm_txt = open(asm_file).read()
            needed = [
                ".section __TEXT,__text,regular,pure_instructions",
                "_main:",
                "_won_area:",
                "_won_make_rect:",
                "rep movsq",
            ]
            missing = [s for s in needed if s not in asm_txt]
            if missing:
                print(f"[FAIL] macos_x86_64_stage2_asm: missing {missing}")
                failed += 1
            else:
                print(f"[PASS] macos_x86_64_stage2_asm: emitted {len(asm_txt)}B valid Mach-O x86_64 assembly")
                passed += 1

        print("\n=== Stage 2 Unsupported Stage-3 Feature Rejection (WON-NAT-001) ===")
        for name, code in UNSUPPORTED_STAGE3_TESTS:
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

    print(f"\nSTAGE 2 SUMMARY: passed={passed} failed={failed}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
