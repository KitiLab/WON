package tests

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

// TestSliceEndToEndNativeExecution 验证只读动态切片在 wonc build 生产链路中的端到端原生执行：
// 视图构造、长度、元素抽取、子范围、迭代、空切片与 break/continue 语义，
// 并逐字节比对 stdout 与进程退出状态。
func TestSliceEndToEndNativeExecution(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	src := `
fn main() -> i32:
    let arr: [i32; 5] = [1, 2, 3, 4, 5]
    let s = arr.as_slice()

    println("len={s.len()}")
    println("first={s[0]} last={s[4]}")

    let sub = s[1..4]
    println("sub_len={sub.len()} sub_first={sub[0]}")

    let empty = s[2..2]
    println("empty_len={empty.len()} empty_is_empty={empty.is_empty()}")

    var total: i32 = 0
    for x in sub:
        total = total + x
    println("sub_total={total}")

    var iter_count: i32 = 0
    for x in empty:
        iter_count = iter_count + 1
    println("empty_iterations={iter_count}")

    var skipped: i32 = 0
    var taken: i32 = 0
    for x in s:
        if x % 2 == 0:
            skipped = skipped + x
            continue
        if x == 5:
            break
        taken = taken + x
    println("skipped={skipped} taken={taken}")

    return 0
`
	srcFile := filepath.Join(tmpDir, "slice_e2e.won")
	if err := os.WriteFile(srcFile, []byte(src), 0o600); err != nil {
		t.Fatal(err)
	}

	checkOut, err := exec.Command(woncBin, "check", srcFile).CombinedOutput()
	if err != nil {
		t.Fatalf("wonc check 失败: %v\n%s", err, string(checkOut))
	}
	if !strings.Contains(string(checkOut), "No diagnostics reported.") {
		t.Fatalf("wonc check 应成功，实际输出:\n%s", string(checkOut))
	}

	nativeBin := filepath.Join(tmpDir, "slice_e2e_bin")
	buildNative := exec.Command(woncBin, "build", "-o", nativeBin, srcFile)
	if out, err := buildNative.CombinedOutput(); err != nil {
		t.Fatalf("wonc build 失败: %v\n%s", err, string(out))
	}

	runOut, err := exec.Command(nativeBin).CombinedOutput()
	if err != nil {
		t.Fatalf("运行原生切片二进制失败: %v\n输出:\n%s", err, string(runOut))
	}
	want := "len=5\nfirst=1 last=5\nsub_len=3 sub_first=2\nempty_len=0 empty_is_empty=true\n" +
		"sub_total=9\nempty_iterations=0\nskipped=6 taken=4\n"
	if string(runOut) != want {
		t.Fatalf("切片程序输出不匹配:\n期望: %q\n实际: %q", want, string(runOut))
	}
}

// TestSliceFailClosedGating 验证不受支持的切片能力在 wonc build 阶段 Fail-Closed：
// 可变切片、切片形参/返回值与范围表达式迭代必须被拒止并给出 WON-GEN-002。
func TestSliceFailClosedGating(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	cases := []struct {
		name string
		src  string
		want []string
	}{
		{
			name: "mutable_slice",
			src: `
fn main() -> i32:
    var arr: [i32; 2] = [1, 2]
    let s: &mut [i32] = &mut arr
    return 0
`,
			want: []string{"WON-TYP-001", "WON-GEN-002"},
		},
		{
			name: "mut_slice_param",
			src: `
fn take(s: &mut [u8]):
    return
fn main() -> i32:
    return 0
`,
			want: []string{"WON-GEN-002"},
		},
		{
			name: "mut_slice_return",
			src: `
fn give(s: &mut [u8]) -> &mut [u8]:
    return s

fn main() -> i32:
    return 0
`,
			want: []string{"WON-GEN-002"},
		},
		{
			name: "range_expression_iteration",
			src: `
fn main() -> i32:
    for i in 0..3:
        println("x")
    return 0
`,
			want: []string{"WON-GEN-002"},
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			srcFile := filepath.Join(tmpDir, tc.name+".won")
			if err := os.WriteFile(srcFile, []byte(tc.src), 0o600); err != nil {
				t.Fatal(err)
			}
			out, err := exec.Command(woncBin, "build", "-o", filepath.Join(tmpDir, tc.name+"_bin"), srcFile).CombinedOutput()
			if err == nil {
				t.Fatalf("不受支持的切片能力应当被 Fail-Closed 拒止，但构建成功:\n%s", string(out))
			}
			matched := false
			for _, code := range tc.want {
				if strings.Contains(string(out), code) {
					matched = true
					break
				}
			}
			if !matched {
				t.Fatalf("期望诊断码之一 %v，实际输出:\n%s", tc.want, string(out))
			}
		})
	}
}

// TestSliceStaticBoundsRejectedAtCompileTime 验证可静态证明的切片越界在编译期被拒止，
// 且诊断码与运行期边界失败机制明确区分。
func TestSliceStaticBoundsRejectedAtCompileTime(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	src := `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let bad = s[7]
    println("x")
    return 0
`
	srcFile := filepath.Join(tmpDir, "static_oob.won")
	if err := os.WriteFile(srcFile, []byte(src), 0o600); err != nil {
		t.Fatal(err)
	}
	out, err := exec.Command(woncBin, "build", "-o", filepath.Join(tmpDir, "static_oob_bin"), srcFile).CombinedOutput()
	if err == nil {
		t.Fatalf("可静态证明的越界必须在编译期被拒止，但构建成功:\n%s", string(out))
	}
	if !strings.Contains(string(out), "WON-TYP-008") {
		t.Fatalf("期望 WON-TYP-008 编译期越界诊断，实际输出:\n%s", string(out))
	}
	if strings.Contains(string(out), "WON-GEN-002") {
		t.Fatalf("编译期越界诊断不应与 WON-GEN-002（代码生成能力缺失）混淆，实际输出:\n%s", string(out))
	}
}

// TestSliceRuntimeBoundsFailureIsDistinctFromCodegenGate 验证运行期动态越界触发既有的
// 边界检查失败机制（WON index out of bounds + 非零退出），而非 WON-GEN-002 编译期诊断。
func TestSliceRuntimeBoundsFailureIsDistinctFromCodegenGate(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	src := `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let idx: usize = 9
    let v = s[idx]
    println("unreachable={v}")
    return 0
`
	srcFile := filepath.Join(tmpDir, "runtime_oob.won")
	if err := os.WriteFile(srcFile, []byte(src), 0o600); err != nil {
		t.Fatal(err)
	}
	nativeBin := filepath.Join(tmpDir, "runtime_oob_bin")
	if out, err := exec.Command(woncBin, "build", "-o", nativeBin, srcFile).CombinedOutput(); err != nil {
		t.Fatalf("wonc build 失败: %v\n%s", err, string(out))
	}
	runOut, err := exec.Command(nativeBin).CombinedOutput()
	if err == nil {
		t.Fatalf("运行期越界必须以非零状态退出，实际正常返回:\n%s", string(runOut))
	}
	if !strings.Contains(string(runOut), "WON index out of bounds") {
		t.Fatalf("运行期越界必须报告既有的边界检查失败信息，实际输出:\n%s", string(runOut))
	}
	if strings.Contains(string(runOut), "WON-GEN-002") {
		t.Fatalf("运行期边界失败不应报告 WON-GEN-002（编译期代码生成诊断），实际输出:\n%s", string(runOut))
	}
}

// TestSliceParamCLIEndToEnd 验证 Phase 2C.4.2 内部只读切片形参经由 wonc check / wonc build 的端到端原生执行。
func TestSliceParamCLIEndToEnd(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	src := `
fn first(values: &[i32]) -> i32:
    return values[0]

fn sum_scaled(scale: i32, values: &[i32]) -> i32:
    var total: i32 = 0
    for v in values:
        total = total + v
    return scale * total

fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let r: &[i32; 4] = &arr
    let s = arr.as_slice()
    let empty = s[2..2]
    println("first={first(s)} sum={sum_scaled(2, &arr)} pre={sum_scaled(1, r)} sub={sum_scaled(1, s[1..3])} empty={sum_scaled(3, empty)}")
    return 0
`
	srcFile := filepath.Join(tmpDir, "slice_param_e2e.won")
	if err := os.WriteFile(srcFile, []byte(src), 0o600); err != nil {
		t.Fatal(err)
	}
	if out, err := exec.Command(woncBin, "check", srcFile).CombinedOutput(); err != nil {
		t.Fatalf("wonc check 失败: %v\n%s", err, string(out))
	}
	nativeBin := filepath.Join(tmpDir, "slice_param_bin")
	if out, err := exec.Command(woncBin, "build", "-o", nativeBin, srcFile).CombinedOutput(); err != nil {
		t.Fatalf("wonc build 失败: %v\n%s", err, string(out))
	}
	runOut, err := exec.Command(nativeBin).CombinedOutput()
	if err != nil {
		t.Fatalf("原生执行失败: %v\n%s", err, string(runOut))
	}
	want := "first=10 sum=200 pre=100 sub=50 empty=0\n"
	if string(runOut) != want {
		t.Fatalf("stdout 不符:\n期望=%q\n实际=%q", want, string(runOut))
	}
}

// TestSliceReturnCLIEndToEnd 验证 Phase 2C.4.3 只读切片返回值经由 wonc check / wonc build 的端到端原生执行。
func TestSliceReturnCLIEndToEnd(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	src := `
fn identity(values: &[i32]) -> &[i32]:
    return values

fn middle(values: &[i32]) -> &[i32]:
    return values[1..4]

fn forward(values: &[i32]) -> &[i32]:
    return middle(identity(values))

fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]:
    if flag:
        return left
    return right

fn main() -> i32:
    var a: [i32; 5] = [10, 20, 30, 40, 50]
    var b: [i32; 2] = [7, 8]
    let f = forward(a.as_slice())
    let c = choose(false, f, b.as_slice())
    let e = f[1..1]
    var sum: i32 = 0
    for v in f:
        sum = sum + v
    println("f0={f[0]} sum={sum} c1={c[1]} elen={e.len()}")
    return 0
`
	srcFile := filepath.Join(tmpDir, "slice_return_e2e.won")
	if err := os.WriteFile(srcFile, []byte(src), 0o600); err != nil {
		t.Fatal(err)
	}
	if out, err := exec.Command(woncBin, "check", srcFile).CombinedOutput(); err != nil {
		t.Fatalf("wonc check 失败: %v\n%s", err, string(out))
	}
	nativeBin := filepath.Join(tmpDir, "slice_return_bin")
	if out, err := exec.Command(woncBin, "build", "-o", nativeBin, srcFile).CombinedOutput(); err != nil {
		t.Fatalf("wonc build 失败: %v\n%s", err, string(out))
	}
	runOut, err := exec.Command(nativeBin).CombinedOutput()
	if err != nil {
		t.Fatalf("原生执行失败: %v\n%s", err, string(runOut))
	}
	want := "f0=20 sum=90 c1=8 elen=0\n"
	if string(runOut) != want {
		t.Fatalf("stdout 不符:\n期望=%q\n实际=%q", want, string(runOut))
	}
}
