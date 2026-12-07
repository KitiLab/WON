package c11_test

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
)

// envRequireSanitizers 环境变量：置为 "1" 时，本地缺少编译器或净化器运行库必须使测试硬失败，
// 而不是被跳过。CI 的必需验证环境使用该开关，确保「净化器验证未能执行」永远不会被
// 误判为「净化器验证通过」。
const envRequireSanitizers = "WON_REQUIRE_SANITIZERS"

// sliceExecCase 记录一个只读动态切片的原生执行用例。
type sliceExecCase struct {
	name       string
	src        string
	wantStdout string
	wantExit   int
}

// sliceExecCases 是只读动态切片的原生执行用例总表，
// 由「严格 ISO C11 原生执行」与「ASan/UBSan 净化器验证」共同复用，避免两处语料漂移。
var sliceExecCases = []sliceExecCase{
	{
		name: "view_creation_and_length",
		src: `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    println("len={s.len()}")
    println("empty={s.is_empty()}")
    return 0
`,
		wantStdout: "len=4\nempty=false\n",
		wantExit:   0,
	},
	{
		name: "element_access",
		src: `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    println("first={s[0]} last={s[3]}")
    let idx: usize = 2
    println("dynamic={s[idx]}")
    return 0
`,
		wantStdout: "first=10 last=40\ndynamic=30\n",
		wantExit:   0,
	},
	{
		name: "subslice",
		src: `
fn main() -> i32:
    let arr: [i32; 5] = [1, 2, 3, 4, 5]
    let s = arr.as_slice()
    let mid = s[1..4]
    println("mid_len={mid.len()} mid0={mid[0]} mid2={mid[2]}")
    let inner = mid[1..3]
    println("inner_len={inner.len()} inner0={inner[0]}")
    let arr_sub = arr[2..5]
    println("arr_sub_len={arr_sub.len()} arr_sub0={arr_sub[0]}")
    return 0
`,
		wantStdout: "mid_len=3 mid0=2 mid2=4\ninner_len=2 inner0=3\narr_sub_len=3 arr_sub0=3\n",
		wantExit:   0,
	},
	{
		name: "empty_view_and_empty_iteration",
		src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let empty = s[1..1]
    println("len={empty.len()} is_empty={empty.is_empty()}")
    var count: i32 = 0
    for x in empty:
        count = count + 1
    println("iterations={count}")
    return 0
`,
		wantStdout: "len=0 is_empty=true\niterations=0\n",
		wantExit:   0,
	},
	{
		name: "iteration_sum",
		src: `
fn main() -> i32:
    let arr: [i32; 4] = [1, 2, 3, 4]
    let s = arr.as_slice()
    var total: i32 = 0
    for x in s:
        total = total + x
    println("total={total}")
    return 0
`,
		wantStdout: "total=10\n",
		wantExit:   0,
	},
	{
		name: "iteration_break_and_continue",
		src: `
fn main() -> i32:
    let arr: [i32; 6] = [1, 2, 3, 4, 5, 6]
    let s = arr.as_slice()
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
`,
		wantStdout: "skipped=6 taken=4\n",
		wantExit:   0,
	},
	{
		name: "unsize_coercion",
		src: `
fn main() -> i32:
    let arr: [i32; 3] = [7, 8, 9]
    let s: &[i32] = &arr
    println("len={s.len()} e0={s[0]} e2={s[2]}")
    return 0
`,
		wantStdout: "len=3 e0=7 e2=9\n",
		wantExit:   0,
	},
	{
		name: "borrowed_view_no_ownership_transfer",
		src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    println("len={s.len()}")
    println("owner_len={arr.len()}")
    return 0
`,
		wantStdout: "len=3\nowner_len=3\n",
		wantExit:   0,
	},
	{
		name: "element_types_preserved",
		src: `
fn main() -> i32:
    let bytes: [u8; 4] = [1, 2, 3, 4]
    let bs = bytes.as_slice()
    println("blen={bs.len()} b0={bs[0]} b3={bs[3]}")
    let ints: [i32; 2] = [100, 200]
    let is = ints.as_slice()
    println("ilen={is.len()} i0={is[0]} i1={is[1]}")
    return 0
`,
		wantStdout: "blen=4 b0=1 b3=4\nilen=2 i0=100 i1=200\n",
		wantExit:   0,
	},
	{
		name: "inclusive_range_head",
		src: `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    let head = s[0..=1]
    println("len={head.len()} e0={head[0]} e1={head[1]}")
    return 0
`,
		wantStdout: "len=2 e0=10 e1=20\n",
		wantExit:   0,
	},
	{
		name: "inclusive_range_to_last_index",
		src: `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    let last = s[0..=3]
    println("len={last.len()} e0={last[0]} e3={last[3]}")
    return 0
`,
		wantStdout: "len=4 e0=10 e3=40\n",
		wantExit:   0,
	},
	{
		name: "inclusive_range_single_element",
		src: `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    let one = s[2..=2]
    println("len={one.len()} e0={one[0]}")
    return 0
`,
		wantStdout: "len=1 e0=30\n",
		wantExit:   0,
	},
	{
		name: "inclusive_range_nested",
		src: `
fn main() -> i32:
    let arr: [i32; 5] = [1, 2, 3, 4, 5]
    let s = arr.as_slice()
    let outer = s[0..=3]
    let inner = outer[1..=2]
    println("outer={outer.len()} inner={inner.len()} i0={inner[0]} i1={inner[1]}")
    return 0
`,
		wantStdout: "outer=4 inner=2 i0=2 i1=3\n",
		wantExit:   0,
	},
	{
		name:       "empty_subslice_canonical",
		src:        emptySliceCanonicalProgram,
		wantStdout: "empty_canonical_ok\n",
		wantExit:   0,
	},
	{
		name:       "zst_element_slice",
		src:        zstSliceProgram,
		wantStdout: "zst_ok len=3 count=3\n",
		wantExit:   0,
	},
}

// sliceBoundsFailureCase 记录一个运行期越界失败用例及其期望的运行期诊断文本。
type sliceBoundsFailureCase struct {
	name       string
	src        string
	wantStderr string
}

// sliceBoundsFailureCases 是运行期越界失败用例的总表，
// 由「严格 ISO C11 原生执行」与「ASan/UBSan 净化器验证」共同复用。
//
// 诊断文本取自既有的运行期边界检查机制（WON index out of bounds /
// WON slice range out of bounds），与编译期诊断 WON-GEN-002 / WON-TYP-008 严格区分。
var sliceBoundsFailureCases = []sliceBoundsFailureCase{
	{
		name: "dynamic_index_out_of_bounds",
		src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let idx: usize = 7
    let v = s[idx]
    println("unreachable={v}")
    return 0
`,
		wantStderr: "WON index out of bounds\n",
	},
	{
		name: "dynamic_range_out_of_bounds",
		src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let start: usize = 5
    let sub = s[start..3]
    println("unreachable={sub.len()}")
    return 0
`,
		wantStderr: "WON slice range out of bounds\n",
	},
	{
		name: "dynamic_inclusive_range_out_of_bounds",
		src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let end: usize = 3
    let sub = s[0..=end]
    println("unreachable={sub.len()}")
    return 0
`,
		wantStderr: "WON slice range out of bounds\n",
	},
}

// sliceCase 按名称取原生执行用例；用例未登记时立即使测试失败。
func sliceCase(t *testing.T, name string) sliceExecCase {
	t.Helper()
	for _, c := range sliceExecCases {
		if c.name == name {
			return c
		}
	}
	t.Fatalf("未登记的切片原生执行用例: %s", name)
	return sliceExecCase{}
}

// cToolchain 表示一个本地 C 编译器工具链。
type cToolchain struct {
	name string
	path string
	ver  string
}

// lookupCToolchain 查找本地 C 编译器并记录其版本号；不可用时返回 ok=false。
func lookupCToolchain(name string) (cToolchain, bool) {
	path, err := exec.LookPath(name)
	if err != nil {
		return cToolchain{name: name}, false
	}
	tc := cToolchain{name: name, path: path}
	if out, err := exec.Command(path, "--version").CombinedOutput(); err == nil {
		tc.ver = strings.TrimSpace(strings.SplitN(string(out), "\n", 2)[0])
	}
	// macOS 上的 /usr/bin/gcc 实为 Apple Clang 别名，绝不能当作 GNU GCC 参与双编译器验证。
	if name == "gcc" && strings.Contains(strings.ToLower(tc.ver), "clang") {
		return cToolchain{name: name}, false
	}
	return tc, true
}

// nativeOutcome 记录一次原生执行的完整可观测结果。
//
// 退出状态严格取自进程等待状态（syscall.WaitStatus），以正确区分
// 「正常退出码」与「被信号终止」两种不同的终止表示：二者在 shell 中的
// 数字退出码（128+N）与 Go 的 ExitError.ExitCode() 中并不等价，
// 因此不得依赖 shell 退出码或 ExitError.ExitCode() 推断信号终止。
type nativeOutcome struct {
	compiler string
	stdout   string
	stderr   string
	exitCode int            // 正常退出码；被信号终止时为 -1
	signal   syscall.Signal // 被信号终止时的信号；正常退出时为 0
	signaled bool
	startErr error // 二进制无法启动时的错误
}

// describeTermination 描述进程终止状态。
func (o nativeOutcome) describeTermination() string {
	if o.signaled {
		return fmt.Sprintf("被信号 %v 终止", o.signal)
	}
	return fmt.Sprintf("正常退出，退出码 %d", o.exitCode)
}

// runNativeBinary 执行已编译的原生二进制，并解析真实的进程等待状态。
//
// 非零退出或信号终止都不是本函数的错误：调用方依据返回的 nativeOutcome 自行判定。
func runNativeBinary(compiler, binPath string, env []string) nativeOutcome {
	cmd := exec.Command(binPath)
	if env != nil {
		cmd.Env = env
	}
	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr
	runErr := cmd.Run()

	out := nativeOutcome{compiler: compiler, stdout: stdout.String(), stderr: stderr.String()}
	if cmd.ProcessState == nil {
		out.startErr = runErr
		return out
	}
	ws, ok := cmd.ProcessState.Sys().(syscall.WaitStatus)
	if !ok {
		out.startErr = fmt.Errorf("无法解析进程等待状态: %T", cmd.ProcessState.Sys())
		return out
	}
	out.signaled = ws.Signaled()
	if out.signaled {
		out.signal = ws.Signal()
		out.exitCode = -1
	} else {
		out.exitCode = ws.ExitStatus()
	}
	return out
}

// emitSliceC 将 WON 源码降级到 TIR 并发射为 C11 代码。
func emitSliceC(t *testing.T, src string) string {
	t.Helper()
	tirProg, _ := lowerSourceToTIR(t, src, nil)
	cCode, err := c11.NewEmitter(c11.DefaultLinuxX86_64()).Emit(tirProg)
	if err != nil {
		t.Fatalf("TIR->C11 生成失败: %v", err)
	}
	return cCode
}

// compileStrictC11 以严格 ISO C11 编译生成的 C 源码，返回可执行文件路径。
func compileStrictC11(t *testing.T, tc cToolchain, cCode string, extraFlags []string, outName string) string {
	t.Helper()
	dir := t.TempDir()
	cFile := filepath.Join(dir, outName+".c")
	binFile := filepath.Join(dir, outName)
	if err := os.WriteFile(cFile, []byte(cCode), 0o600); err != nil {
		t.Fatalf("写入生成的 C 文件失败: %v", err)
	}
	args := append([]string{"-std=c11", "-pedantic-errors", "-Wall", "-Wextra", "-Werror"}, extraFlags...)
	args = append(args, cFile, "-o", binFile)
	if out, err := exec.Command(tc.path, args...).CombinedOutput(); err != nil {
		t.Fatalf("%s 严格 ISO C11 编译失败: %v\n输出:\n%s\nC 源码:\n%s", tc.name, err, string(out), cCode)
	}
	return binFile
}

// runSliceTestStrict 编译并运行只读动态切片原生程序：
// 严格 ISO C11 分别由 GCC 与 Clang 编译执行，逐字节比对 stdout，
// 并逐一校验进程退出状态。预期之外的非零退出或信号终止一律使测试失败，
// 绝不被静默接受。
func runSliceTestStrict(t *testing.T, src string, wantStdout string, wantExit int) {
	t.Helper()
	cCode := emitSliceC(t, src)
	for _, cc := range []string{"gcc", "clang"} {
		tool, ok := lookupCToolchain(cc)
		if !ok {
			t.Fatalf("严格原生执行要求同时提供 gcc 与 clang 编译器，缺少 %s", cc)
		}
		bin := compileStrictC11(t, tool, cCode, nil, "slice_"+cc)
		out := runNativeBinary(tool.name, bin, nil)
		if out.startErr != nil {
			t.Fatalf("%s 原生二进制启动失败: %v", tool.name, out.startErr)
		}
		if out.signaled {
			t.Fatalf("%s 运行被信号 %v 终止，期望正常退出码 %d\nstdout:\n%s\nstderr:\n%s",
				tool.name, out.signal, wantExit, out.stdout, out.stderr)
		}
		if out.exitCode != wantExit {
			t.Fatalf("%s 退出码与预期不符: 期望 %d，实际 %d\nstdout:\n%s\nstderr:\n%s",
				tool.name, wantExit, out.exitCode, out.stdout, out.stderr)
		}
		if out.stdout != wantStdout {
			t.Fatalf("%s stdout 与预期不符:\n期望=%q\n实际=%q", tool.name, wantStdout, out.stdout)
		}
	}
}

// expectAbortTermination 校验进程由 abort() 以 SIGABRT 异常终止，
// 且 stderr 精确等于期望的运行期诊断文本。
func expectAbortTermination(t *testing.T, out nativeOutcome, wantStderr string) {
	t.Helper()
	if out.startErr != nil {
		t.Fatalf("%s 原生二进制启动失败: %v", out.compiler, out.startErr)
	}
	if !out.signaled {
		t.Fatalf("%s 期望因 abort() 被信号终止，实际%s\nstdout:\n%s\nstderr:\n%s",
			out.compiler, out.describeTermination(), out.stdout, out.stderr)
	}
	if out.signal != syscall.SIGABRT {
		t.Fatalf("%s 期望由 SIGABRT 终止，实际信号为 %v\nstderr:\n%s", out.compiler, out.signal, out.stderr)
	}
	if out.stderr != wantStderr {
		t.Fatalf("%s stderr 与预期的运行期诊断不符:\n期望=%q\n实际=%q", out.compiler, wantStderr, out.stderr)
	}
	if out.stdout != "" {
		t.Fatalf("%s 越界路径不应产生 stdout，实际=%q", out.compiler, out.stdout)
	}
}

// TestC11SliceViewCreationAndLength 验证定长数组到只读切片的零拷贝视图构造与长度语义。
func TestC11SliceViewCreationAndLength(t *testing.T) {
	c := sliceCase(t, "view_creation_and_length")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceElementAccess 验证切片元素抽取保持具体元素类型与取值。
func TestC11SliceElementAccess(t *testing.T) {
	c := sliceCase(t, "element_access")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceSubslice 验证子范围切片构造的长度、取值与嵌套语义。
func TestC11SliceSubslice(t *testing.T) {
	c := sliceCase(t, "subslice")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceEmptyViewAndEmptyIteration 验证空切片的规范行为：
// 长度为 0、迭代零次、且绝不解引用空切片。
func TestC11SliceEmptyViewAndEmptyIteration(t *testing.T) {
	c := sliceCase(t, "empty_view_and_empty_iteration")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceIterationSum 验证切片迭代按运行期长度执行，累加结果正确。
func TestC11SliceIterationSum(t *testing.T) {
	c := sliceCase(t, "iteration_sum")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceIterationBreakAndContinue 验证切片迭代中的 break 与 continue 语义正确。
func TestC11SliceIterationBreakAndContinue(t *testing.T) {
	c := sliceCase(t, "iteration_break_and_continue")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceUnsizeCoercion 验证 &array 到 &[T] 的非定尺寸强制转换保持零拷贝与长度正确。
func TestC11SliceUnsizeCoercion(t *testing.T) {
	c := sliceCase(t, "unsize_coercion")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceIsBorrowedViewNoOwnershipTransfer 验证切片为纯借用视图：
// 视图创建与销毁均不分配、不释放底层存储，数组所有者仍然正常持有其存储。
func TestC11SliceIsBorrowedViewNoOwnershipTransfer(t *testing.T) {
	c := sliceCase(t, "borrowed_view_no_ownership_transfer")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceElementTypesPreserved 验证切片保留具体元素类型：
// u8 切片与 i32 切片互不混淆，且元素值精确。
func TestC11SliceElementTypesPreserved(t *testing.T) {
	c := sliceCase(t, "element_types_preserved")
	runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
}

// TestC11SliceInclusiveRangeNativeExecution 验证闭合子范围（含终点索引）的原生执行语义：
// 结果长度与元素取值精确，覆盖首元素区间、终点为末位下标、单元素区间与嵌套闭合区间。
func TestC11SliceInclusiveRangeNativeExecution(t *testing.T) {
	for _, name := range []string{
		"inclusive_range_head",
		"inclusive_range_to_last_index",
		"inclusive_range_single_element",
		"inclusive_range_nested",
	} {
		c := sliceCase(t, name)
		t.Run(name, func(t *testing.T) {
			runSliceTestStrict(t, c.src, c.wantStdout, c.wantExit)
		})
	}
}

// TestC11SliceDynamicIndexOutOfBoundsTraps 验证运行期越界下标触发既有的边界检查失败机制
// （WON index out of bounds + abort），而非静默返回垃圾数据。
//
// GCC 与 Clang 两个实现都必须以 SIGABRT 异常终止，并在 stderr 给出精确的诊断文本。
func TestC11SliceDynamicIndexOutOfBoundsTraps(t *testing.T) {
	runSliceBoundsFailure(t, "dynamic_index_out_of_bounds")
}

// TestC11SliceRangeOutOfBoundsTraps 验证运行期越界子范围触发既有的范围检查失败机制。
//
// GCC 与 Clang 两个实现都必须以 SIGABRT 异常终止，并在 stderr 给出精确的诊断文本。
func TestC11SliceRangeOutOfBoundsTraps(t *testing.T) {
	runSliceBoundsFailure(t, "dynamic_range_out_of_bounds")
}

// TestC11SliceDynamicInclusiveRangeOutOfBoundsTraps 验证运行期越界的闭合子范围
// （含终点索引）同样触发既有的范围检查失败机制。
//
// 闭合范围的合法终点是末位下标，因此终点等于源长度即构成越界。
func TestC11SliceDynamicInclusiveRangeOutOfBoundsTraps(t *testing.T) {
	runSliceBoundsFailure(t, "dynamic_inclusive_range_out_of_bounds")
}

// runSliceBoundsFailure 在 GCC 与 Clang 下执行指定越界程序，
// 并断言其以 SIGABRT 异常终止且 stderr 精确等于期望诊断文本。
func runSliceBoundsFailure(t *testing.T, name string) {
	t.Helper()
	var tc sliceBoundsFailureCase
	found := false
	for _, c := range sliceBoundsFailureCases {
		if c.name == name {
			tc = c
			found = true
			break
		}
	}
	if !found {
		t.Fatalf("未登记的切片越界用例: %s", name)
	}

	cCode := emitSliceC(t, tc.src)
	for _, cc := range []string{"gcc", "clang"} {
		tool, ok := lookupCToolchain(cc)
		if !ok {
			t.Fatalf("越界行为验证要求同时提供 gcc 与 clang 编译器，缺少 %s", cc)
		}
		bin := compileStrictC11(t, tool, cCode, nil, "oob_"+cc)
		out := runNativeBinary(tool.name, bin, nil)
		expectAbortTermination(t, out, tc.wantStderr)
	}
}
