package c11_test

import (
	"os"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
	"github.com/KitiLab/WON/compiler/poc/internal/tir"
	"github.com/KitiLab/WON/compiler/poc/internal/tir/lower"
)

type sliceParamExecCase struct {
	name       string
	src        string
	wantStdout string
	wantExit   int
}

var sliceParamExecCases = []sliceParamExecCase{
	{
		name: "sum_and_index_param",
		src: `
fn sum(values: &[i32]) -> i32:
    var total: i32 = 0
    for value in values:
        total = total + value
    return total

fn first(values: &[i32]) -> i32:
    return values[0]

fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    println("sum={sum(s)} first={first(s)} len={s.len()}")
    return 0
`,
		wantStdout: "sum=100 first=10 len=4\n",
		wantExit:   0,
	},
	{
		name: "forwarding_and_subslice_arg",
		src: `
fn first(values: &[i32]) -> i32:
    return values[0]

fn consume(values: &[i32]) -> i32:
    return first(values) + values[1]

fn main() -> i32:
    let arr: [i32; 5] = [1, 2, 3, 4, 5]
    let s = arr.as_slice()
    println("consume={consume(s[1..4])} arr_sub={first(arr[2..5])}")
    return 0
`,
		wantStdout: "consume=5 arr_sub=3\n",
		wantExit:   0,
	},
	{
		name: "coercion_and_prebound_ref",
		src: `
fn sum(values: &[i32]) -> i32:
    var total: i32 = 0
    for v in values:
        total = total + v
    return total

fn main() -> i32:
    let arr: [i32; 4] = [1, 2, 3, 4]
    let r: &[i32; 4] = &arr
    println("direct={sum(&arr)} prebound={sum(r)}")
    return 0
`,
		wantStdout: "direct=10 prebound=10\n",
		wantExit:   0,
	},
	{
		name: "multiple_mixed_and_distinct_element_params",
		src: `
fn weighted_sum(factor: i32, left: &[i32], right: &[u8]) -> i32:
    var acc: i32 = 0
    for x in left:
        acc = acc + x
    var bsum: i32 = 0
    for b in right:
        bsum = bsum + (b as i32)
    return factor * acc + bsum

fn main() -> i32:
    let a: [i32; 3] = [2, 4, 6]
    let b: [u8; 2] = [3u8, 5u8]
    println("res={weighted_sum(10, a.as_slice(), b.as_slice())}")
    return 0
`,
		wantStdout: "res=128\n",
		wantExit:   0,
	},
	{
		name: "empty_and_zst_slice_params",
		src: `
@derive(Copy)
struct Empty:
    z: [u8; 0]

fn count_i32(s: &[i32]) -> usize:
    var n: usize = 0
    for x in s:
        n = n + 1 + ((x - x) as usize)
    return n

fn count_zst(u: &[Empty]) -> usize:
    if u.is_empty():
        return 0
    let _ = u[0]
    var n: usize = 0
    for x in u:
        let _ = x
        n = n + 1
    return n

fn main() -> i32:
    let arr: [i32; 2] = [7, 8]
    let empty = arr.as_slice()[1..1]
    let uarr: [Empty; 3] = [Empty { z: [] }, Empty { z: [] }, Empty { z: [] }]
    println("empty_len={empty.len()} empty_iter={count_i32(empty)} zst_iter={count_zst(uarr.as_slice())}")
    return 0
`,
		wantStdout: "empty_len=0 empty_iter=0 zst_iter=3\n",
		wantExit:   0,
	},
}

// TestC11SliceParamGeneratedCAndTypedefOrder 验证切片形参的 C11 生成结构：
// 1. 切片描述符 typedef 唯一且先于所有函数原型与定义发射；
// 2. 切片形参按描述符结构体值传递，不产生堆分配或 Drop 胶水调用。
func TestC11SliceParamGeneratedCAndTypedefOrder(t *testing.T) {
	src := `
fn first(s: &[i32]) -> i32:
    return s[0]

fn sum_both(scale: i32, a: &[i32], b: &[u8]) -> i32:
    return scale * first(a) + (b[0] as i32)

fn main() -> i32:
    let arr: [i32; 2] = [3, 4]
    let bytes: [u8; 2] = [5u8, 6u8]
    return sum_both(2, arr.as_slice(), bytes.as_slice())
`
	cCode := emitSliceC(t, src)

	firstTypedef := strings.Index(cCode, "typedef struct { const int32_t* ptr; size_t len; } _won_slc_")
	if firstTypedef < 0 {
		t.Fatalf("生成的 C 源码缺少 &_i32 切片描述符 typedef:\n%s", cCode)
	}
	if strings.Count(cCode, "typedef struct { const int32_t* ptr; size_t len; } _won_slc_") != 1 {
		t.Fatalf("多函数共享同一切片元素类型时不得重复声明 typedef:\n%s", cCode)
	}
	u8Typedef := strings.Index(cCode, "typedef struct { const uint8_t* ptr; size_t len; } _won_slc_")
	if u8Typedef < 0 {
		t.Fatalf("生成的 C 源码缺少 &[u8] 切片描述符 typedef:\n%s", cCode)
	}
	protoIdx := strings.Index(cCode, "int32_t first(")
	if protoIdx < 0 || firstTypedef > protoIdx {
		t.Fatalf("切片描述符 typedef 必须先于函数原型发射 (typedef=%d, proto=%d):\n%s", firstTypedef, protoIdx, cCode)
	}
	for _, forbidden := range []string{"malloc(", "calloc(", "realloc(", "free(", "_won_alloc(", "_won_drop_glue_"} {
		if strings.Contains(cCode, forbidden) {
			t.Fatalf("只读切片形参传递不得产生分配或 Drop 调用 %q:\n%s", forbidden, cCode)
		}
	}
}

// TestC11SliceParamNativeExecAndSanitizer 验证切片形参的严格 ISO C11 原生执行与 ASan/UBSan 净化器执行。
// 在 Linux CI（WON_REQUIRE_SANITIZERS=1）中要求 GCC 与 Clang 独立通过；本地 macOS 仅运行 Clang，缺少 GNU GCC 时显式跳过。
func TestC11SliceParamNativeExecAndSanitizer(t *testing.T) {
	for _, cc := range []string{"gcc", "clang"} {
		t.Run(cc, func(t *testing.T) {
			tool, ok := lookupCToolchain(cc)
			if !ok {
				if os.Getenv(envRequireSanitizers) == "1" {
					t.Fatalf("必需环境缺少 %s 编译器", cc)
				}
				t.Skipf("本地环境缺少 %s 编译器，跳过 %s 切片形参原生/净化器验证", cc, cc)
				return
			}
			sanErr := probeSanitizerToolchain(t, tool)
			if sanErr != nil && os.Getenv(envRequireSanitizers) == "1" {
				t.Fatalf("必需 %s ASan/UBSan 不可用: %v", cc, sanErr)
			}

			for _, tc := range sliceParamExecCases {
				t.Run(tc.name, func(t *testing.T) {
					cCode := emitSliceC(t, tc.src)
					bin := compileStrictC11(t, tool, cCode, nil, "slice_param_"+cc)
					out := runNativeBinary(tool.name, bin, nil)
					if out.startErr != nil || out.signaled || out.exitCode != tc.wantExit || out.stdout != tc.wantStdout || out.stderr != "" {
						t.Fatalf("%s 原生执行异常: startErr=%v signaled=%v exit=%d stdout=%q stderr=%q",
							tool.name, out.startErr, out.signaled, out.exitCode, out.stdout, out.stderr)
					}

					if sanErr == nil {
						buildFlags := append(append([]string{}, sanitizerFlags...), sanitizerExtraFlags()...)
						sanBin := compileStrictC11(t, tool, cCode, buildFlags, "slice_param_san_"+cc)
						sanOut := runNativeBinary(tool.name, sanBin, sanitizerEnv())
						if sanOut.startErr != nil || sanOut.signaled || sanOut.exitCode != tc.wantExit || sanOut.stdout != tc.wantStdout || sanOut.stderr != "" {
							t.Fatalf("%s ASan/UBSan 执行异常: startErr=%v signaled=%v exit=%d stdout=%q stderr=%q",
								tool.name, sanOut.startErr, sanOut.signaled, sanOut.exitCode, sanOut.stdout, sanOut.stderr)
						}
					}
				})
			}
		})
	}
}

// TestC11SliceParamFailClosedNegatives 验证 &mut [T] 返回值、切片 FFI 与未认证结构体切片元素在 TIR/C11 层保持 Fail-Closed。
func TestC11SliceParamFailClosedNegatives(t *testing.T) {
	// 1. 可变切片返回值 &mut [T] 在 MapType 与 ValidateProgram 中仍必须被拒止
	{
		tt := tir.NewTypeTable()
		tI32 := tt.Int(true, 32, false, "i32")
		tMutSlice := tt.Ref(true, tt.Slice(tI32))
		if _, err := c11.MapType(tt, tMutSlice, c11.PosReturn); err == nil {
			t.Fatalf("MapType(PosReturn) 对 &mut [i32] 必须保持 Fail-Closed")
		}
		fn := &tir.Function{
			ID: 1, Name: "ret_mut_slice", CallingConv: "WON", ReturnType: tMutSlice,
			ParamTypes: []tir.TypeID{tMutSlice}, EntryBlock: 0, ExitBlock: 0,
			Locals: []tir.LocalDecl{{ID: 0, Name: "s", Type: tMutSlice, IsParam: true, ParamIdx: 0}},
			Blocks: []*tir.BasicBlock{{ID: 0, Label: "entry", Terminator: tir.Terminator{Kind: tir.TermReturn, ReturnVal: &tir.Operand{Kind: tir.OperandPlace, Type: tMutSlice, Place: tir.Place{Local: 0, RootType: tMutSlice}}}}},
		}
		prog := &tir.Program{Types: tt, OwnershipOK: true, DropOK: true, Functions: []*tir.Function{fn}}
		if err := c11.ValidateProgram(prog, c11.DefaultLinuxX86_64()); err == nil {
			t.Fatalf("ValidateProgram 对 &mut [i32] 返回值必须保持 Fail-Closed")
		}
	}

	// 2. 非零尺寸用户结构体切片元素在 C11 后端形参位置必须被拒止（D2）
	{
		src := `
struct Boxed:
    v: i32

fn take_boxed(s: &[Boxed]) -> i32:
    return 0

fn main() -> i32:
    return 0
`
		rep := diagnostic.NewReport()
		lex := lexer.New("slice_param_boxed.won", src, rep)
		p := parser.New(lex, rep, "slice_param_boxed.won")
		prog := p.ParseProgram()
		if rep.HasErrors() {
			t.Fatalf("解析失败: %s", rep.String())
		}
		chk := checker.New(rep, nil)
		tp := chk.CheckProgram(prog)
		if rep.HasErrors() {
			t.Fatalf("语义检查失败: %s", rep.String())
		}
		tirProg, lerr := lower.LowerProgram(tp, nil)
		if lerr != nil {
			t.Fatalf("TIR Lower 失败: %v", lerr)
		}
		if err := c11.ValidateProgram(tirProg, c11.DefaultLinuxX86_64()); err == nil || !strings.Contains(err.Error(), "WON-GEN-002") {
			t.Fatalf("ValidateProgram 对 &[Boxed] 形参必须返回 WON-GEN-002，实际: %v", err)
		}
	}
}
