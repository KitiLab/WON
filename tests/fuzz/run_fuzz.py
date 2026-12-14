#!/usr/bin/env python3
"""
Phase 4 安全与模糊测试全栈验证脚本：
1. 编译自举 wonc 的 ASan+UBSan 版本并对词法/语法/语义/借用/TIR 前端执行确定性变异模糊测试（零崩溃、零 ASan/UBSan 错误）
2. 验证 libFuzzer/AFL++ C 驱动可编译（clang -Wall -Wextra -Werror）
3. 对零 GIL 并发套件与并发 TCP 服务器执行 ThreadSanitizer (-fsanitize=thread) 零数据竞争验证
4. 端到端验证 wonc audit / won audit / WON-SEC-001 能力清单拒绝与 --hardened 加固编译
"""
import argparse
import json
import os
import platform
import random
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]


def find_clang() -> str:
    return shutil.which("clang") or shutil.which("cc") or "clang"


def compile_asan_wonc(wonc: Path, tmp_dir: Path) -> Path:
    c_out = tmp_dir / "wonc_fuzz_target"
    res = subprocess.run(
        [str(wonc), "build", "--emit-c", "-o", str(c_out), str(REPO_ROOT / "compiler/wonc/main.won")],
        cwd=REPO_ROOT,
        capture_output=True,
        text=True,
    )
    if res.returncode != 0:
        raise RuntimeError(f"failed to emit C11 for ASan wonc: {res.stdout}\n{res.stderr}")
    c_file = Path(str(c_out) + ".won.c")
    asan_bin = tmp_dir / "wonc_asan"
    cc = find_clang()
    cmd = [
        cc,
        "-std=c11",
        "-O1",
        "-g",
        "-fno-omit-frame-pointer",
        "-fsanitize=address,undefined",
        "-fno-sanitize-recover=all",
        "-I",
        str(REPO_ROOT / "std/runtime"),
        "-o",
        str(asan_bin),
        str(c_file),
        "-pthread",
    ]
    c_res = subprocess.run(cmd, cwd=REPO_ROOT, capture_output=True, text=True)
    if c_res.returncode != 0:
        raise RuntimeError(f"failed to compile ASan wonc: {c_res.stderr}")
    return asan_bin


def build_seed_corpus() -> list[bytes]:
    seeds = [
        b"",
        b"\n\n\n",
        b"fn main() -> i32:\n    return 0\n",
        b"struct S:\n    var x: i64\nfn main() -> i32:\n    let s = S { x: 1 }\n    let t = s\n    return s.x as i32\n",
        b"#import <won_rt.h>\nfn main() -> i32:\n    unsafe:\n        let _ = won_rt::won_rt_argc()\n    return 0\n",
        b"trait Foo:\n    fn bar(self) -> i64\nstruct A:\n    var v: i64\nimpl Foo for A:\n    fn bar(self) -> i64:\n        return self.v\n",
        b"fn f():\n" + b"    " * 32 + b"if true:\n" + b"    " * 33 + b"return\n",
        b"let s = \"unterminated string \\xFF\x80\xfe\n",
        b"fn main() -> i32:\n    let x = 9999999999999999999999999999999999999\n    return 0\n",
        b"match x:\n    A(B(C)) => (((((1 + 2 * 3)))))\n",
        b"unsafe:\n    let p = 0 as *mut u8\n    *p = 1\n",
        b"import a::b::c::d::e::f::g\n",
    ]
    for p in [
        REPO_ROOT / "tests/golden/phase3_traits_drop/test_phase3_traits_drop.won",
        REPO_ROOT / "tests/golden/phase4_security/test_phase4_security.won",
    ]:
        if p.exists():
            seeds.append(p.read_bytes())
    return seeds


def mutate(rng: random.Random, data: bytes) -> bytes:
    if not data:
        return bytes(rng.getrandbits(8) for _ in range(rng.randint(1, 32)))
    buf = bytearray(data)
    op = rng.randint(0, 5)
    if op == 0 and len(buf) > 1:
        # 截断
        buf = buf[: rng.randint(1, len(buf) - 1)]
    elif op == 1:
        # 随机字节翻转
        for _ in range(rng.randint(1, 4)):
            idx = rng.randrange(len(buf))
            buf[idx] ^= 1 << rng.randint(0, 7)
    elif op == 2:
        # 插入语法关键字/符号碎片
        toks = [b"fn ", b"unsafe:\n", b"    ", b"->", b"::", b"#import <", b"\"\\", b"\x00", b"\xff\xfe", b"let mut ", b"impl "]
        pos = rng.randint(0, len(buf))
        buf[pos:pos] = rng.choice(toks)
    elif op == 3 and len(buf) > 4:
        # 删除片段
        a = rng.randint(0, len(buf) - 2)
        b = rng.randint(a + 1, min(len(buf), a + 24))
        del buf[a:b]
    elif op == 4:
        # 重复片段
        a = rng.randint(0, len(buf) - 1)
        b = rng.randint(a + 1, min(len(buf), a + 16))
        chunk = bytes(buf[a:b]) * rng.randint(2, 6)
        buf[a:a] = chunk
    else:
        # 纯随机短输入
        buf = bytearray(rng.getrandbits(8) for _ in range(rng.randint(1, 64)))
    return bytes(buf[:4096])


def run_frontend_fuzzing(asan_wonc: Path, tmp_dir: Path, iterations: int, seed: int) -> None:
    rng = random.Random(seed)
    seeds = build_seed_corpus()
    env = os.environ.copy()
    env["ASAN_OPTIONS"] = "detect_leaks=0:abort_on_error=1:halt_on_error=1"
    env["UBSAN_OPTIONS"] = "print_stacktrace=1:halt_on_error=1"

    fuzz_file = tmp_dir / "fuzz_input.won"
    crashes = 0
    for i in range(iterations):
        payload = seeds[i] if i < len(seeds) else mutate(rng, rng.choice(seeds))
        fuzz_file.write_bytes(payload)
        res = subprocess.run(
            [str(asan_wonc), "check", str(fuzz_file)],
            cwd=REPO_ROOT,
            env=env,
            capture_output=True,
            timeout=10,
        )
        # 正常编译通过(0)或返回诊断错误(1)均为安全；任何信号(<0)或 sanitizer 报错均为崩溃
        stderr_txt = res.stderr.decode("utf-8", errors="replace")
        if res.returncode < 0 or "AddressSanitizer" in stderr_txt or "UndefinedBehaviorSanitizer" in stderr_txt or "runtime error:" in stderr_txt:
            crashes += 1
            raise RuntimeError(
                f"FUZZ CRASH at iteration {i} (rc={res.returncode}):\nstderr={stderr_txt[:500]}"
            )
    print(f"[PASS] Phase 4 ASan+UBSan frontend fuzzing ({iterations} iterations, seed={seed}, crashes={crashes})")


def check_fuzz_harness_compiles(tmp_dir: Path) -> None:
    cc = find_clang()
    out_bin = tmp_dir / "fuzz_wonc_standalone"
    res = subprocess.run(
        [
            cc,
            "-std=c11",
            "-Wall",
            "-Wextra",
            "-Werror",
            str(REPO_ROOT / "tests/fuzz/fuzz_wonc_frontend.c"),
            "-o",
            str(out_bin),
        ],
        cwd=REPO_ROOT,
        capture_output=True,
        text=True,
    )
    if res.returncode != 0:
        raise RuntimeError(f"fuzz_wonc_frontend.c failed to compile: {res.stderr}")
    print("[PASS] Phase 4 libFuzzer/AFL++ C harness compiles cleanly (-Wall -Wextra -Werror)")


def run_tsan_checks(wonc: Path, tmp_dir: Path) -> None:
    cc = find_clang()
    # 先探测当前环境是否支持 -fsanitize=thread
    probe_c = tmp_dir / "tsan_probe.c"
    probe_bin = tmp_dir / "tsan_probe"
    probe_c.write_text("int main(void){return 0;}\n", encoding="utf-8")
    p_res = subprocess.run(
        [cc, "-fsanitize=thread", "-O1", "-g", str(probe_c), "-o", str(probe_bin), "-pthread"],
        capture_output=True,
        text=True,
    )
    if p_res.returncode != 0:
        print("[SKIP] ThreadSanitizer unavailable in host clang toolchain")
        return
    run_prefix: list[str] = []
    setarch = shutil.which("setarch") if platform.system() == "Linux" else None
    if setarch:
        p_run2 = subprocess.run([setarch, platform.machine(), "-R", str(probe_bin)], capture_output=True, text=True)
        if p_run2.returncode == 0:
            run_prefix = [setarch, platform.machine(), "-R"]
        else:
            p_run = subprocess.run([str(probe_bin)], capture_output=True, text=True)
            if p_run.returncode != 0:
                print("[SKIP] ThreadSanitizer runtime blocked by kernel ASLR mapping")
                return
    else:
        p_run = subprocess.run([str(probe_bin)], capture_output=True, text=True)
        if p_run.returncode != 0:
            print("[SKIP] ThreadSanitizer runtime unavailable on host")
            return

    targets = [
        ("phase3_concurrency", REPO_ROOT / "tests/golden/phase3_concurrency/test_phase3_concurrency.won"),
        ("phase3_concurrent_server", REPO_ROOT / "examples/phase3_concurrent_server/main.won"),
    ]
    for name, src in targets:
        out_base = tmp_dir / f"tsan_{name}"
        r_emit = subprocess.run(
            [str(wonc), "build", "--emit-c", "-o", str(out_base), str(src)],
            cwd=REPO_ROOT,
            capture_output=True,
            text=True,
        )
        if r_emit.returncode != 0:
            raise RuntimeError(f"TSan emit failed for {name}: {r_emit.stdout}\n{r_emit.stderr}")
        c_file = Path(str(out_base) + ".won.c")
        tsan_bin = tmp_dir / f"tsan_bin_{name}"
        r_cc = subprocess.run(
            [
                cc,
                "-std=c11",
                "-O1",
                "-g",
                "-fsanitize=thread",
                "-I",
                str(REPO_ROOT / "std/runtime"),
                str(c_file),
                "-o",
                str(tsan_bin),
                "-pthread",
            ],
            cwd=REPO_ROOT,
            capture_output=True,
            text=True,
        )
        if r_cc.returncode != 0:
            raise RuntimeError(f"TSan compile failed for {name}: {r_cc.stderr}")
        r_run = subprocess.run(run_prefix + [str(tsan_bin)], cwd=REPO_ROOT, capture_output=True, text=True, timeout=20)
        if r_run.returncode != 0 or "ThreadSanitizer" in r_run.stderr:
            raise RuntimeError(f"TSan race/error in {name} (rc={r_run.returncode}):\n{r_run.stderr}")
        print(f"[PASS] ThreadSanitizer zero data races: {name}")


def run_security_cli_checks(wonc: Path, tmp_dir: Path) -> None:
    srv = REPO_ROOT / "examples/phase3_concurrent_server/main.won"
    # 1. wonc audit --format=json
    r1 = subprocess.run([str(wonc), "audit", "--format=json", str(srv)], cwd=REPO_ROOT, capture_output=True, text=True)
    if r1.returncode != 0:
        raise RuntimeError(f"wonc audit failed: {r1.stdout}\n{r1.stderr}")
    data = json.loads(r1.stdout.strip())
    assert data["status"] == "ok", data
    assert "cap::net_listen" in data["capabilities"], data
    assert "cap::net_connect" in data["capabilities"], data
    assert "cap::unsafe_ffi" in data["capabilities"], data
    assert data["unsafe_blocks"] > 0, data

    # 2. wonc audit --allow-caps violation (WON-SEC-001)
    r2 = subprocess.run(
        [str(wonc), "audit", "--format=json", "--allow-caps=cap::fs_read", str(srv)],
        cwd=REPO_ROOT,
        capture_output=True,
        text=True,
    )
    if r2.returncode == 0:
        raise RuntimeError("expected WON-SEC-001 violation failure, got rc=0")
    data2 = json.loads(r2.stdout.strip())
    assert data2["status"] == "error", data2
    assert "cap::net_listen" in data2["violations"], data2

    # 3. wonc build --hardened + execution
    h_bin = tmp_dir / "sandbox_hardened"
    r3 = subprocess.run(
        [str(wonc), "build", "--hardened", "-o", str(h_bin), str(REPO_ROOT / "tests/golden/phase4_sandbox/test_phase4_sandbox.won")],
        cwd=REPO_ROOT,
        capture_output=True,
        text=True,
    )
    if r3.returncode != 0:
        raise RuntimeError(f"hardened build failed: {r3.stdout}\n{r3.stderr}")
    r4 = subprocess.run([str(h_bin)], cwd=REPO_ROOT, capture_output=True, text=True)
    if r4.returncode != 0 or "PASS: harden_process" not in r4.stdout:
        raise RuntimeError(f"hardened binary execution failed: {r4.stdout}\n{r4.stderr}")

    # 4. tools/won audit CLI wrapper
    env = os.environ.copy()
    env["WONC_BIN"] = str(wonc)
    r5 = subprocess.run(
        [sys.executable, str(REPO_ROOT / "tools/won"), "audit", "--format=json", str(srv)],
        cwd=REPO_ROOT,
        env=env,
        capture_output=True,
        text=True,
    )
    if r5.returncode != 0:
        raise RuntimeError(f"won audit CLI failed: {r5.stdout}\n{r5.stderr}")
    d5 = json.loads(r5.stdout.strip())
    assert d5["command"] == "audit" and d5["status"] == "ok", d5
    print(f"[PASS] Phase 4 security audit, WON-SEC-001 enforcement & --hardened build ({platform.system()})")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--wonc", required=True, help="Path to self-hosted wonc Stage 2 binary")
    ap.add_argument("--iterations", type=int, default=100, help="Number of ASan+UBSan fuzz iterations")
    ap.add_argument("--seed", type=int, default=20261214, help="Deterministic PRNG seed")
    args = ap.parse_args()

    wonc = Path(args.wonc).resolve()
    with tempfile.TemporaryDirectory(prefix="won_phase4_sec_") as td:
        tmp_dir = Path(td)
        check_fuzz_harness_compiles(tmp_dir)
        run_security_cli_checks(wonc, tmp_dir)
        run_tsan_checks(wonc, tmp_dir)
        asan_wonc = compile_asan_wonc(wonc, tmp_dir)
        run_frontend_fuzzing(asan_wonc, tmp_dir, args.iterations, args.seed)
    print("ALL PHASE 4 SECURITY, FUZZING & SANITIZER CHECKS PASSED")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
