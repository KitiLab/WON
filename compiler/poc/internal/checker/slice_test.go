package checker_test

import (
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
)

// checkSliceSource 对 WON 源码执行词法/语法/语义与所有权检查，返回诊断报告。
func checkSliceSource(src string) *diagnostic.Report {
	rep := diagnostic.NewReport()
	lex := lexer.New("slice_test.won", src, rep)
	p := parser.New(lex, rep, "slice_test.won")
	prog := p.ParseProgram()
	chk := checker.New(rep, nil)
	chk.CheckProgram(prog)
	return rep
}

// reportHasCode 判断诊断报告中是否出现指定诊断码。
func reportHasCode(rep *diagnostic.Report, code string) bool {
	for _, d := range rep.Diagnostics {
		if d.Code == code {
			return true
		}
	}
	return false
}

// TestPhase2C3_SliceFrontendAcceptsSupportedForms 验证只读动态切片的受支持语法形态通过前端检查。
func TestPhase2C3_SliceFrontendAcceptsSupportedForms(t *testing.T) {
	cases := []struct {
		name string
		src  string
	}{
		{
			name: "as_slice_on_fixed_array",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    println("len={s.len()}")
    return 0
`,
		},
		{
			name: "slice_index_and_subslice",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let a = s[0]
    let b = s[0..2]
    let c = s[0..=1]
    println("x")
    return 0
`,
		},
		{
			name: "slice_iteration",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    for x in s:
        println("x")
    return 0
`,
		},
		{
			name: "array_iteration",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    for x in arr:
        println("x")
    return 0
`,
		},
		{
			name: "unsize_coercion",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s: &[i32] = &arr
    println("len={s.len()}")
    return 0
`,
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := checkSliceSource(tc.src)
			if rep.HasErrors() {
				t.Fatalf("受支持的切片用法不应报错:\n%s", rep.String())
			}
		})
	}
}

// TestPhase2C3_SliceFrontendRejectsInvalidSources 验证不受支持的切片来源与形态被前端拒止。
func TestPhase2C3_SliceFrontendRejectsInvalidSources(t *testing.T) {
	cases := []struct {
		name string
		src  string
	}{
		{
			name: "as_slice_on_scalar",
			src: `
fn main() -> i32:
    let x: i32 = 1
    let s = x.as_slice()
    return 0
`,
		},
		{
			name: "as_slice_on_string",
			src: `
fn main() -> i32:
    let s = "abc".as_slice()
    return 0
`,
		},
		{
			name: "mutable_slice_not_supported",
			src: `
fn main() -> i32:
    var arr: [i32; 3] = [1, 2, 3]
    let s: &mut [i32] = &mut arr
    return 0
`,
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := checkSliceSource(tc.src)
			if !rep.HasErrors() {
				t.Fatalf("不受支持的切片用法应当报错")
			}
		})
	}
}

// TestPhase2C3_SliceParamsAndReturnsRemainFailClosed 验证切片视图作为函数形参或返回值
// 在后端能力层保持 Fail-Closed（不得被标记为可代码生成）。
func TestPhase2C3_SliceParamsAndReturnsRemainFailClosed(t *testing.T) {
	cases := []struct {
		name string
		src  string
	}{
		{
			name: "slice_return",
			src: `
fn give() -> &[u8]:
    let arr: [u8; 2] = [1, 2]
    return arr.as_slice()

fn main() -> i32:
    return 0
`,
		},
		{
			name: "mut_slice_param",
			src: `
fn take_mut(s: &mut [u8]):
    return

fn main() -> i32:
    return 0
`,
		},
		{
			name: "unsupported_slice_elem_param",
			src: `
struct Boxed:
    v: i32

fn take_boxed(s: &[Boxed]):
    return

fn main() -> i32:
    return 0
`,
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := diagnostic.NewReport()
			lex := lexer.New("slice_failclosed.won", tc.src, rep)
			p := parser.New(lex, rep, "slice_failclosed.won")
			prog := p.ParseProgram()
			chk := checker.New(rep, nil)
			tp := chk.CheckProgram(prog)
			if tp.CodegenSupported {
				t.Fatalf("切片视图作为形参或返回值必须保持 Fail-Closed")
			}
			if tp.UnsupportedReason == "" {
				t.Fatalf("必须记录明确的 Fail-Closed 拒止原因")
			}
		})
	}
}

// TestPhase2C3_SliceStaticOutOfBoundsRejectedAtCompileTime 验证可静态证明的越界访问在编译期被拒止。
func TestPhase2C3_SliceStaticOutOfBoundsRejectedAtCompileTime(t *testing.T) {
	cases := []struct {
		name string
		src  string
	}{
		{
			name: "literal_index_beyond_length",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let bad = s[5]
    return 0
`,
		},
		{
			name: "literal_range_end_beyond_length",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let bad = s[0..5]
    return 0
`,
		},
		{
			name: "literal_range_start_after_end",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let bad = s[2..1]
    return 0
`,
		},
		{
			name: "inclusive_range_end_equal_to_length",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let bad = s[0..=3]
    return 0
`,
		},
		{
			name: "index_through_local_binding",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let t = s
    let bad = t[9]
    return 0
`,
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := checkSliceSource(tc.src)
			if !rep.HasErrors() {
				t.Fatalf("可静态证明的越界访问必须在编译期被拒止")
			}
			if !reportHasCode(rep, "WON-TYP-008") {
				t.Fatalf("期望得到 WON-TYP-008 越界诊断，实际报告:\n%s", rep.String())
			}
		})
	}
}

// TestPhase2C3_SliceOwnershipNegativeCases 验证切片不得逃逸其源，所有权与借用冲突被既有分析器拒止。
func TestPhase2C3_SliceOwnershipNegativeCases(t *testing.T) {
	cases := []struct {
		name string
		src  string
		want string
	}{
		{
			name: "slice_escapes_local_owner",
			src: `
fn bad() -> &[i32]:
    let arr: [i32; 3] = [1, 2, 3]
    return arr.as_slice()

fn main() -> i32:
    return 0
`,
			want: "WON-MEM-003",
		},
		{
			name: "mutable_borrow_conflicts_with_live_slice",
			src: `
fn main() -> i32:
    var arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let r = &mut arr
    println("len={s.len()}")
    return 0
`,
			want: "WON-MEM-004",
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := checkSliceSource(tc.src)
			if !rep.HasErrors() {
				t.Fatalf("所有权负例必须被拒止")
			}
			if !reportHasCode(rep, tc.want) {
				t.Fatalf("期望诊断码 %s，实际报告:\n%s", tc.want, rep.String())
			}
		})
	}
}

// TestPhase2C3_SliceOwnershipPositiveCases 验证合法的切片借用不产生误报。
func TestPhase2C3_SliceOwnershipPositiveCases(t *testing.T) {
	cases := []struct {
		name string
		src  string
	}{
		{
			name: "slice_used_then_mutable_borrow_after",
			src: `
fn main() -> i32:
    var arr: [i32; 3] = [1, 2, 3]
    let s = arr.as_slice()
    let n = s.len()
    let r = &mut arr
    println("n={n}")
    return 0
`,
		},
		{
			name: "two_readonly_slices_coexist",
			src: `
fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let a = arr.as_slice()
    let b = arr.as_slice()
    println("len={a.len()}{b.len()}")
    return 0
`,
		},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := checkSliceSource(tc.src)
			if rep.HasErrors() {
				t.Fatalf("合法切片借用不应报错:\n%s", rep.String())
			}
		})
	}
}

// TestPhase2C3_SliceRangeExpressionIterationRemainsGated 验证范围表达式迭代仍保持 Fail-Closed。
func TestPhase2C3_SliceRangeExpressionIterationRemainsGated(t *testing.T) {
	src := `
fn main() -> i32:
    for i in 0..3:
        println("x")
    return 0
`
	rep := diagnostic.NewReport()
	lex := lexer.New("range_iter.won", src, rep)
	p := parser.New(lex, rep, "range_iter.won")
	prog := p.ParseProgram()
	chk := checker.New(rep, nil)
	tp := chk.CheckProgram(prog)
	if rep.HasErrors() {
		t.Fatalf("范围迭代应通过语义检查而在后端被拒止:\n%s", rep.String())
	}
	if tp.CodegenSupported {
		t.Fatalf("范围表达式迭代必须保持 Fail-Closed（不得标记为可代码生成）")
	}
	if !strings.Contains(tp.UnsupportedReason, "for") {
		t.Fatalf("期望明确记录范围迭代的拒止原因，实际: %q", tp.UnsupportedReason)
	}
}

// TestPhase2C4_SliceParamsAndCallCoercion 验证 Phase 2C.4.2 内部只读切片形参正例、
// 数组到切片调用强转、参数类型不匹配拒止与 FFI 切片参数 Fail-Closed 拒止。
func TestPhase2C4_SliceParamsAndCallCoercion(t *testing.T) {
	posCases := []struct {
		name string
		src  string
	}{
		{
			name: "single_and_forwarding_slice_param",
			src: `
fn first(s: &[i32]) -> i32:
    return s[0]

fn consume(s: &[i32]) -> i32:
    return first(s)

fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    return consume(arr.as_slice())
`,
		},
		{
			name: "multiple_mixed_and_coercion_calls",
			src: `
fn mix(k: i32, a: &[i32], b: &[u8]) -> i32:
    return k + a[0] + (b[0] as i32)

fn count_unit(u: &[unit]) -> usize:
    return u.len()

fn main() -> i32:
    let arr: [i32; 2] = [10, 20]
    let r: &[i32; 2] = &arr
    let bytes: [u8; 2] = [1u8, 2u8]
    let u: [unit; 2] = [(), ()]
    let _ = count_unit(u.as_slice())
    return mix(1, &arr, &bytes) + mix(2, r, bytes.as_slice())
`,
		},
	}

	for _, tc := range posCases {
		t.Run(tc.name, func(t *testing.T) {
			rep := checkSliceSource(tc.src)
			if rep.HasErrors() {
				t.Fatalf("切片形参正例必须通过语义与所有权检查，实际报错:\n%s", rep.String())
			}
		})
	}

	// 验证 CodegenSupported == true
	rep := diagnostic.NewReport()
	srcGate := `
fn first(s: &[i32]) -> i32:
    return s[0]

fn main() -> i32:
    let arr: [i32; 3] = [0i32; 3]
    return first(arr.as_slice())
`
	lex := lexer.New("slice_param_ok.won", srcGate, rep)
	p := parser.New(lex, rep, "slice_param_ok.won")
	prog := p.ParseProgram()
	chk := checker.New(rep, nil)
	tp := chk.CheckProgram(prog)
	if rep.HasErrors() || !tp.CodegenSupported {
		t.Fatalf("内部切片形参正例必须通过 C11 后端能力门禁: errs=%s reason=%s", rep.String(), tp.UnsupportedReason)
	}

	// 验证切片元素类型不匹配触发 WON-TYP-001
	badTypeSrc := `
fn take_i32(s: &[i32]) -> i32:
    return s[0]

fn main() -> i32:
    let bytes: [u8; 2] = [1u8, 2u8]
    return take_i32(bytes.as_slice())
`
	if badRep := checkSliceSource(badTypeSrc); !badRep.HasErrors() || !strings.Contains(badRep.String(), "WON-TYP-001") {
		t.Fatalf("切片元素类型不匹配必须报 WON-TYP-001，实际:\n%s", badRep.String())
	}

	// 验证 FFI 调用传入切片视图保持 Fail-Closed (CodegenSupported=false)
	ffiSrc := `
fn main() -> i32:
    let bytes: [u8; 2] = [1u8, 2u8]
    let s = bytes.as_slice()
    let _ = zlib::compressBound(s)
    return 0
`
	repFFI := diagnostic.NewReport()
	lexFFI := lexer.New("slice_ffi_neg.won", ffiSrc, repFFI)
	pFFI := parser.New(lexFFI, repFFI, "slice_ffi_neg.won")
	progFFI := pFFI.ParseProgram()
	chkFFI := checker.New(repFFI, nil)
	tpFFI := chkFFI.CheckProgram(progFFI)
	if tpFFI.CodegenSupported {
		t.Fatalf("FFI 调用传入切片视图必须保持 Fail-Closed (CodegenSupported=false)")
	}
}
