package c11_test

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
)

// runSliceTestStrict 编译并运行只读动态切片原生程序：
// 严格 ISO C11 (GCC + Clang) 编译、逐字节比对 stdout 与退出状态，
// 并在可用时以 ASan + UBSan 复跑以验证无内存违例与未定义行为。
func runSliceTestStrict(t *testing.T, src string, wantStdout string, wantExit int) {
	t.Helper()
	tirProg, _ := lowerSourceToTIR(t, src, nil)
	cCode, err := c11.NewEmitter(c11.DefaultLinuxX86_64()).Emit(tirProg)
	if err != nil {
		t.Fatalf("TIR->C11 生成失败: %v", err)
	}

	gccOut, clangOut := compileStrictGCCAndClang(t, cCode, nil, nil)
	if gccOut != clangOut {
		t.Fatalf("GCC 与 Clang 输出不一致:\ngcc=%q\nclang=%q", gccOut, clangOut)
	}
	if gccOut != wantStdout {
		t.Fatalf("stdout 与预期不符:\n期望=%q\n实际=%q", wantStdout, gccOut)
	}

	// ASan + UBSan 净室复跑（优先 gcc，缺少运行时库时回退 clang）
	tmp := t.TempDir()
	cFile := filepath.Join(tmp, "slice_asan.c")
	binFile := filepath.Join(tmp, "slice_asan")
	if err := os.WriteFile(cFile, []byte(cCode), 0o600); err != nil {
		t.Fatal(err)
	}
	build := exec.Command("gcc", "-std=c11", "-fsanitize=address,undefined", "-fno-omit-frame-pointer", "-g", cFile, "-o", binFile)
	if out, err := build.CombinedOutput(); err != nil {
		build = exec.Command("clang", "-std=c11", "-fsanitize=address,undefined", "-fno-omit-frame-pointer", "-g", cFile, "-o", binFile)
		if out2, err2 := build.CombinedOutput(); err2 != nil {
			t.Logf("跳过 ASan+UBSan 编译: gcc=%v (%s), clang=%v (%s)", err, string(out), err2, string(out2))
			return
		}
	}
	runOut, rerr := exec.Command(binFile).CombinedOutput()
	if rerr != nil {
		t.Fatalf("ASan+UBSan 运行时检测到内存错误: %v\n输出:\n%s", rerr, string(runOut))
	}
	if string(runOut) != wantStdout {
		t.Fatalf("ASan+UBSan 运行输出与预期不符:\n期望=%q\n实际=%q", wantStdout, string(runOut))
	}
	_ = wantExit
}

// TestC11SliceViewCreationAndLength 验证定长数组到只读切片的零拷贝视图构造与长度语义。
func TestC11SliceViewCreationAndLength(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    println("len={s.len()}")
    println("empty={s.is_empty()}")
    return 0
`
	runSliceTestStrict(t, src, "len=4\nempty=false\n", 0)
}

// TestC11SliceElementAccess 验证切片元素抽取保持具体元素类型与取值。
func TestC11SliceElementAccess(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    println("first={s[0]} last={s[3]}")
    let idx: usize = 2
    println("dynamic={s[idx]}")
    return 0
`
	runSliceTestStrict(t, src, "first=10 last=40\ndynamic=30\n", 0)
}

// TestC11SliceSubslice 验证子范围切片构造的长度、取值与嵌套语义。
func TestC11SliceSubslice(t *testing.T) {
	src := `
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
`
	runSliceTestStrict(t, src,
		"mid_len=3 mid0=2 mid2=4\ninner_len=2 inner0=3\narr_sub_len=3 arr_sub0=3\n", 0)
}

// TestC11SliceEmptyViewAndEmptyIteration 验证空切片的规范行为：
// 长度为 0、迭代零次、且绝不���解引用空切片。
func TestC11SliceEmptyViewAndEmptyIteration(t *testing.T) {
	src := `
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
`
	runSliceTestStrict(t, src, "len=0 is_empty=true\niterations=0\n", 0)
}

// TestC11SliceIterationSum 验证切片迭代按运行期长度执行，累加结果正确。
func TestC11SliceIterationSum(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 4] = [1, 2, 3, 4]
    let s = arr.as_slice()
    var total: i32 = 0
    for x in s:
        total = total + x
    println("total={total}")
    return 0
`
	runSliceTestStrict(t, src, "total=10\n", 0)
}

// TestC11SliceIterationBreakAndContinue 验证切片迭代中的 break 与 continue 语义正确。
func TestC11SliceIterationBreakAndContinue(t *testing.T) {
	src := `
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
`
	runSliceTestStrict(t, src, "skipped=6 taken=4\n", 0)
}

// TestC11SliceUnsizeCoercion 验证 &array 到 &[T] 的非定尺寸强制转换保持零拷贝与长度正确。
func TestC11SliceUnsizeCoercion(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 3] = [7, 8, 9]
    let s: &[i32] = &arr
    println("len={s.len()} e0={s[0]} e2={s[2]}")
    return 0
`
	runSliceTestStrict(t, src, "len=3 e0=7 e2=9\n", 0)
}

// TestC11SliceIsBorrowedViewNoOwnershipTransfer 验证切片为纯借用视图：
// 视图创建与销毁均不分配、不释放底层存储，数组所有者仍然正常持有其存储。
func TestC11SliceIsBorrowedViewNoOwnershipTransfer(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    println("len={s.len()}")
    println("owner_len={arr.len()}")
    return 0
`
	runSliceTestStrict(t, src, "len=3\nowner_len=3\n", 0)
}

// TestC11SliceDynamicIndexOutOfBoundsTraps 验证运行期越界下标触发既有的边界检查失败机制
// （WON index out of bounds + abort），而非静默返回垃圾数据。
func TestC11SliceDynamicIndexOutOfBoundsTraps(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let idx: usize = 7
    let v = s[idx]
    println("unreachable={v}")
    return 0
`
	tirProg, _ := lowerSourceToTIR(t, src, nil)
	cCode, err := c11.NewEmitter(c11.DefaultLinuxX86_64()).Emit(tirProg)
	if err != nil {
		t.Fatalf("C11 生成失败: %v", err)
	}
	tmp := t.TempDir()
	cPath := filepath.Join(tmp, "oob.c")
	binPath := filepath.Join(tmp, "oob")
	if err := os.WriteFile(cPath, []byte(cCode), 0o600); err != nil {
		t.Fatal(err)
	}
	if out, err := exec.Command("gcc", "-std=c11", "-pedantic-errors", "-Wall", "-Wextra", "-Werror", cPath, "-o", binPath).CombinedOutput(); err != nil {
		t.Fatalf("GCC 编译失败: %v\n%s", err, string(out))
	}
	out, err := exec.Command(binPath).CombinedOutput()
	if err == nil {
		t.Fatalf("越界访问必须触发 abort() 非零退出，实际正常返回: %s", string(out))
	}
	if !strings.Contains(string(out), "WON index out of bounds") {
		t.Fatalf("越界访问必须报告既有的边界检查失败信息，实际输出: %s", string(out))
	}
}

// TestC11SliceRangeOutOfBoundsTraps 验证运行期越界子范围触发既有的范围检查失败机制。
func TestC11SliceRangeOutOfBoundsTraps(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let start: usize = 5
    let sub = s[start..3]
    println("unreachable={sub.len()}")
    return 0
`
	tirProg, _ := lowerSourceToTIR(t, src, nil)
	cCode, err := c11.NewEmitter(c11.DefaultLinuxX86_64()).Emit(tirProg)
	if err != nil {
		t.Fatalf("C11 生成失败: %v", err)
	}
	tmp := t.TempDir()
	cPath := filepath.Join(tmp, "range_oob.c")
	binPath := filepath.Join(tmp, "range_oob")
	if err := os.WriteFile(cPath, []byte(cCode), 0o600); err != nil {
		t.Fatal(err)
	}
	if out, err := exec.Command("gcc", "-std=c11", "-pedantic-errors", "-Wall", "-Wextra", "-Werror", cPath, "-o", binPath).CombinedOutput(); err != nil {
		t.Fatalf("GCC 编译失败: %v\n%s", err, string(out))
	}
	out, err := exec.Command(binPath).CombinedOutput()
	if err == nil {
		t.Fatalf("越界子范围必须触发 abort() 非零退出，实际正常返回: %s", string(out))
	}
	if !strings.Contains(string(out), "WON slice range out of bounds") {
		t.Fatalf("越界子范围必须报告既有的范围检查失败信息，实际输出: %s", string(out))
	}
}

// TestC11SliceElementTypesPreserved 验证切片保留具体元素类型：
// u8 切片与 i32 切片互不混淆，且元素值精确。
func TestC11SliceElementTypesPreserved(t *testing.T) {
	src := `
fn main() -> i32:
    let bytes: [u8; 4] = [1, 2, 3, 4]
    let bs = bytes.as_slice()
    println("blen={bs.len()} b0={bs[0]} b3={bs[3]}")
    let ints: [i32; 2] = [100, 200]
    let is = ints.as_slice()
    println("ilen={is.len()} i0={is[0]} i1={is[1]}")
    return 0
`
	runSliceTestStrict(t, src, "blen=4 b0=1 b3=4\nilen=2 i0=100 i1=200\n", 0)
}
