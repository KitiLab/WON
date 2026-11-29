package c11_test

import (
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
)

// zstSliceProgram 验证零尺寸元素切片语义的 WON 程序。
//
// 零尺寸元素类型没有物理元素存储：切片视图只能携带逻辑长度，其数据指针恒为 NULL。
// 程序断言逻辑长度、索引取值、迭代次数以及指针的规范形态，任一失败返回互不相同的返回码。
const zstSliceProgram = `
struct Empty:
    z: [u8; 0]

fn main() -> i32:
    let arr: [Empty; 3] = [Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }]
    let s = arr.as_slice()
    let z: [Empty; 0] = []
    let canon = z.as_slice()

    if s.len() != 3:
        return 1
    if s.is_empty():
        return 2
    if s.as_ptr() != canon.as_ptr():
        return 3
    if s[0].z.len() != 0:
        return 4
    if s[2].z.len() != 0:
        return 5

    var count: i32 = 0
    for x in s:
        count = count + 1
    if count != 3:
        return 6

    println("zst_ok len={s.len()} count={count}")
    return 0
`

// TestC11SliceZSTElementArrayConversion 验证零尺寸元素数组转换为只读切片视图的语义。
//
// 断言：逻辑长度正确（3）、is_empty() 为假、索引取值正确（零尺寸元素的零长度字段）、
// 迭代次数等于运行期长度（3），且数据指针与 D2 规范空切片一致（即 NULL，无物理元素存储）。
func TestC11SliceZSTElementArrayConversion(t *testing.T) {
	runSliceTestStrict(t, zstSliceProgram, "zst_ok len=3 count=3\n", 0)
}

// TestC11SliceZSTDynamicIndexing 验证零尺寸元素切片的运行期动态下标不产生指针解引用。
//
// 动态下标必须针对运行期切片长度校验，且不得解引用恒为 NULL 的数据指针。
func TestC11SliceZSTDynamicIndexing(t *testing.T) {
	src := `
struct Empty:
    z: [u8; 0]

fn main() -> i32:
    let arr: [Empty; 3] = [Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }]
    let s = arr.as_slice()
    let idx: usize = 2
    if s[idx].z.len() != 0:
        return 1
    if s.len() != 3:
        return 2
    println("zst_dyn_ok")
    return 0
`
	runSliceTestStrict(t, src, "zst_dyn_ok\n", 0)
}

// TestC11SliceZSTArrayElementSlice 验证元素类型本身为零长数组的切片同样安全。
//
// 该形态的元素 C 类型不是 _won_zst_t，而是独立的零尺寸数组类型，
// 因此哑元必须按元素自身的 C 类型构造。
func TestC11SliceZSTArrayElementSlice(t *testing.T) {
	src := `
fn main() -> i32:
    let za: [[u8; 0]; 2] = [[0u8; 0], [0u8; 0]]
    let zs = za.as_slice()
    if zs.len() != 2:
        return 1
    if zs[0].len() != 0:
        return 2
    var count: i32 = 0
    for x in zs:
        count = count + 1
    if count != 2:
        return 3
    println("zst_arr_ok len={zs.len()} count={count}")
    return 0
`
	runSliceTestStrict(t, src, "zst_arr_ok len=2 count=2\n", 0)
}

// TestC11SliceZSTUnsizeCoercion 验证零尺寸元素数组的非定尺寸强制转换同样安全。
func TestC11SliceZSTUnsizeCoercion(t *testing.T) {
	src := `
struct Empty:
    z: [u8; 0]

fn main() -> i32:
    let arr: [Empty; 3] = [Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }]
    let s: &[Empty] = &arr
    if s.len() != 3:
        return 1
    if s[1].z.len() != 0:
        return 2
    println("zst_unsize_ok len={s.len()}")
    return 0
`
	runSliceTestStrict(t, src, "zst_unsize_ok len=3\n", 0)
}

// TestC11SliceZSTGeneratedCHasNoPointerAccess 验证零尺寸元素切片的生成代码绝不访问数据指针。
//
// 生成的 C 代码中不得出现针对零尺寸元素切片的 ".ptr[" 访问，也不得对恒为 NULL 的
// 数据指针执行指针算术；元素访问必须退化为规范哑元构造。
func TestC11SliceZSTGeneratedCHasNoPointerAccess(t *testing.T) {
	cCode := emitSliceC(t, zstSliceProgram)

	// 全部切片视图初始化式：零尺寸元素切片的数据指针必须恒为 NULL。
	inits := sliceViewInitRe.FindAllString(cCode, -1)
	if len(inits) == 0 {
		t.Fatalf("生成的 C 代码中未找到任何切片视图初始化式:\n%s", cCode)
	}
	for _, init := range inits {
		ptrPart := init[strings.Index(init, ".ptr =")+len(".ptr ="):]
		ptrPart = ptrPart[:strings.Index(ptrPart, ",")]
		if !strings.Contains(ptrPart, "NULL") {
			t.Fatalf("零尺寸元素切片的数据指针必须恒为 NULL，实际生成:\n%s", init)
		}
		if strings.Contains(ptrPart, "elems") || strings.Contains(ptrPart, ".ptr") {
			t.Fatalf("零尺寸元素切片不得引用底层存储地址，实际生成:\n%s", init)
		}
	}

	// 任何切片数据指针的下标访问都会解引用 NULL，零尺寸元素切片中绝不允许出现。
	for _, line := range strings.Split(cCode, "\n") {
		if strings.Contains(line, ".ptr[") && strings.Contains(line, "_won_zst_t*") {
			t.Fatalf("零尺寸元素切片不得解引用数据指针:\n%s", line)
		}
	}

	// 元素访问必须退化为哑元构造，而非指针读取。
	if !strings.Contains(cCode, "(_won_zst_t){0}") {
		t.Fatalf("零尺寸元素切片的元素访问必须退化为规范哑元构造:\n%s", cCode)
	}
}

// checkSliceSourceStrict 对 WON 源码执行词法、语法与语义检查，并返回诊断报告。
func checkSliceSourceStrict(t *testing.T, src string) *diagnostic.Report {
	t.Helper()
	rep := diagnostic.NewReport()
	lex := lexer.New("slice_zst_test.won", src, rep)
	p := parser.New(lex, rep, "slice_zst_test.won")
	prog := p.ParseProgram()
	if rep.HasErrors() {
		t.Fatalf("语法解析失败:\n%s", rep.String())
	}
	chk := checker.New(rep, nil)
	chk.CheckProgram(prog)
	return rep
}

// TestC11SliceZSTStaticBoundsRemainRejected 验证零尺寸元素切片不会削弱静态越界拒止。
//
// 静态可证明的越界下标仍必须在编译期被拒止（WON-TYP-008），而不是依赖运行期边界检查。
func TestC11SliceZSTStaticBoundsRemainRejected(t *testing.T) {
	src := `
struct Empty:
    z: [u8; 0]

fn main() -> i32:
    let arr: [Empty; 3] = [Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }, Empty { z: [0u8; 0] }]
    let s = arr.as_slice()
    let bad = s[5]
    return 0
`
	rep := checkSliceSourceStrict(t, src)
	if !rep.HasErrors() {
		t.Fatalf("零尺寸元素切片的静态越界下标必须在编译期被拒止")
	}
	if !strings.Contains(rep.String(), "WON-TYP-008") {
		t.Fatalf("期望 WON-TYP-008 诊断，实际:\n%s", rep.String())
	}
}
