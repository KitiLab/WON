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
	"github.com/KitiLab/WON/compiler/poc/internal/tir/lower"
)

type sliceReturnExecCase struct {
	name       string
	src        string
	wantStdout string
	wantExit   int
}

var sliceReturnExecCases = []sliceReturnExecCase{
	{
		name: "identity_and_subslice_return",
		src: `
fn identity(values: &[i32]) -> &[i32]:
    return values

fn middle(values: &[i32]) -> &[i32]:
    return values[1..4]

fn main() -> i32:
    let arr: [i32; 5] = [10, 20, 30, 40, 50]
    let id = identity(arr.as_slice())
    let mid = middle(id)
    var total: i32 = 0
    for x in mid:
        total = total + x
    println("id_len={id.len()} mid_len={mid.len()} mid0={mid[0]} total={total}")
    return 0
`,
		wantStdout: "id_len=5 mid_len=3 mid0=20 total=90\n",
		wantExit:   0,
	},
	{
		name: "multi_hop_forwarding_and_nested_calls",
		src: `
fn f1(values: &[i32]) -> &[i32]:
    return values

fn f2(values: &[i32]) -> &[i32]:
    return f1(values)[1..4]

fn f3(values: &[i32]) -> &[i32]:
    return f2(values)

fn sum(values: &[i32]) -> i32:
    var acc: i32 = 0
    for v in values:
        acc = acc + v
    return acc

fn main() -> i32:
    let arr: [i32; 5] = [1, 2, 3, 4, 5]
    let out = f3(arr.as_slice())
    println("sum={sum(out)} first={out[0]} last={out[2]}")
    return 0
`,
		wantStdout: "sum=9 first=2 last=4\n",
		wantExit:   0,
	},
	{
		name: "branch_choose_multiple_origins",
		src: `
fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]:
    if flag:
        return left
    return right

fn main() -> i32:
    var a: [i32; 3] = [10, 20, 30]
    var b: [i32; 2] = [7, 8]
    let r1 = choose(true, a.as_slice(), b.as_slice())
    let r2 = choose(false, a.as_slice(), b.as_slice())
    println("r1={r1[0]}:{r1.len()} r2={r2[1]}:{r2.len()}")
    a = [99, 98, 97]
    b = [11, 22]
    println("after={a[0]}:{b[1]}")
    return 0
`,
		wantStdout: "r1=10:3 r2=8:2\nafter=99:22\n",
		wantExit:   0,
	},
	{
		name: "prebound_return_coercion_and_empty_return",
		src: `
fn coerce_ret(r: &[i32; 4]) -> &[i32]:
    return r

fn empty_sub(values: &[i32]) -> &[i32]:
    return values[2..2]

fn main() -> i32:
    let arr: [i32; 4] = [3, 6, 9, 12]
    let r: &[i32; 4] = &arr
    let s = coerce_ret(r)
    let e = empty_sub(s)
    var count: i32 = 0
    for x in e:
        count = count + x
    println("s0={s[0]} s3={s[3]} elen={e.len()} eempty={e.is_empty()} count={count}")
    return 0
`,
		wantStdout: "s0=3 s3=12 elen=0 eempty=true count=0\n",
		wantExit:   0,
	},
	{
		name: "zst_slice_return_and_iteration",
		src: `
@derive(Copy)
struct Empty:
    z: [u8; 0]

fn zst_id(u: &[Empty]) -> &[Empty]:
    return u

fn main() -> i32:
    let arr: [Empty; 3] = [Empty { z: [] }, Empty { z: [] }, Empty { z: [] }]
    let out = zst_id(arr.as_slice())
    let sub = zst_id(out[0..2])
    var n: usize = 0
    for x in out:
        n = n + x.z.len() + 1
    println("zst_len={out.len()} sub_len={sub.len()} iter={n}")
    return 0
`,
		wantStdout: "zst_len=3 sub_len=2 iter=3\n",
		wantExit:   0,
	},
}

// TestC11SliceReturnGeneratedCAndTypedefOrder 验证切片返回值的 C11 生成结构：
// 1. 切片描述符 typedef 唯一且先于函数原型与定义发射；
// 2. 切片按描述符结构体值返回，不产生堆分配或 Drop 胶水调用。
func TestC11SliceReturnGeneratedCAndTypedefOrder(t *testing.T) {
	src := `
fn identity(values: &[i32]) -> &[i32]:
    return values

fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]:
    if flag:
        return left
    return right

fn main() -> i32:
    let arr: [i32; 3] = [1, 2, 3]
    let r = choose(true, identity(arr.as_slice()), arr.as_slice())
    return r[0]
`
	cCode := emitSliceC(t, src)

	tdIdx := strings.Index(cCode, "typedef struct { const int32_t* ptr; size_t len; } _won_slc_")
	if tdIdx < 0 {
		t.Fatalf("生成的 C 源码缺少 &[i32] 切片描述符 typedef:\n%s", cCode)
	}
	if strings.Count(cCode, "typedef struct { const int32_t* ptr; size_t len; } _won_slc_") != 1 {
		t.Fatalf("多函数返回同一切片类型时不得重复声明 typedef:\n%s", cCode)
	}
	protoIdx := strings.Index(cCode, " identity(")
	if protoIdx < 0 || tdIdx > protoIdx {
		t.Fatalf("切片描述符 typedef 必须先于函数原型发射 (typedef=%d, proto=%d):\n%s", tdIdx, protoIdx, cCode)
	}
	for _, forbidden := range []string{"malloc(", "calloc(", "realloc(", "free(", "_won_alloc(", "_won_drop_glue_"} {
		if strings.Contains(cCode, forbidden) {
			t.Fatalf("只读切片返回不得产生堆分配或 Drop 调用 %q:\n%s", forbidden, cCode)
		}
	}
}

// TestC11SliceReturnNativeExecAndSanitizer 验证切片返回值的严格 ISO C11 原生执行与 ASan/UBSan 净化器执行。
// 在 Linux CI（WON_REQUIRE_SANITIZERS=1）中要求 GCC 与 Clang 独立通过；本地 macOS 仅运行 Clang，缺少 GNU GCC 时显式跳过。
func TestC11SliceReturnNativeExecAndSanitizer(t *testing.T) {
	for _, cc := range []string{"gcc", "clang"} {
		t.Run(cc, func(t *testing.T) {
			tool, ok := lookupCToolchain(cc)
			if !ok {
				if os.Getenv(envRequireSanitizers) == "1" {
					t.Fatalf("必需环境缺少 %s 编译器", cc)
				}
				t.Skipf("本地环境缺少 %s 编译器，跳过 %s 切片返回原生/净化器验证", cc, cc)
				return
			}
			sanErr := probeSanitizerToolchain(t, tool)
			if sanErr != nil && os.Getenv(envRequireSanitizers) == "1" {
				t.Fatalf("必需 %s ASan/UBSan 不可用: %v", cc, sanErr)
			}

			for _, tc := range sliceReturnExecCases {
				t.Run(tc.name, func(t *testing.T) {
					cCode := emitSliceC(t, tc.src)
					bin := compileStrictC11(t, tool, cCode, nil, "slice_ret_"+cc)
					out := runNativeBinary(tool.name, bin, nil)
					if out.startErr != nil || out.signaled || out.exitCode != tc.wantExit || out.stdout != tc.wantStdout || out.stderr != "" {
						t.Fatalf("%s 原生执行异常: startErr=%v signaled=%v exit=%d stdout=%q stderr=%q",
							tool.name, out.startErr, out.signaled, out.exitCode, out.stdout, out.stderr)
					}

					if sanErr == nil {
						buildFlags := append(append([]string{}, sanitizerFlags...), sanitizerExtraFlags()...)
						sanBin := compileStrictC11(t, tool, cCode, buildFlags, "slice_ret_san_"+cc)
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

// TestC11SliceReturnFailClosedNegatives 验证含切片聚合返回 (D3) 与未认证结构体切片元素返回保持 Fail-Closed。
func TestC11SliceReturnFailClosedNegatives(t *testing.T) {
	// 1. 含切片引用的结构体返回在 C11 后端保持 Fail-Closed -> WON-GEN-002 (D3)
	aggSrc := `
struct SliceBox:
    s: &[i32]

fn box_slice(s: &[i32]) -> SliceBox:
    return SliceBox { s: s }

fn main() -> i32:
    return 0
`
	rep := diagnostic.NewReport()
	lex := lexer.New("slice_agg_ret.won", aggSrc, rep)
	p := parser.New(lex, rep, "slice_agg_ret.won")
	prog := p.ParseProgram()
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
		t.Fatalf("含切片引用的聚合返回必须触发 WON-GEN-002，实际: %v", err)
	}

	// 2. 非零尺寸用户结构体切片元素返回 -> WON-GEN-002 (D2)
	boxedSrc := `
struct Boxed:
    v: i32

fn ret_boxed(s: &[Boxed]) -> &[Boxed]:
    return s

fn main() -> i32:
    return 0
`
	rep2 := diagnostic.NewReport()
	lex2 := lexer.New("slice_ret_boxed.won", boxedSrc, rep2)
	p2 := parser.New(lex2, rep2, "slice_ret_boxed.won")
	prog2 := p2.ParseProgram()
	chk2 := checker.New(rep2, nil)
	tp2 := chk2.CheckProgram(prog2)
	if rep2.HasErrors() {
		t.Fatalf("语义检查失败: %s", rep2.String())
	}
	tirProg2, lerr2 := lower.LowerProgram(tp2, nil)
	if lerr2 != nil {
		t.Fatalf("TIR Lower 失败: %v", lerr2)
	}
	if err := c11.ValidateProgram(tirProg2, c11.DefaultLinuxX86_64()); err == nil || !strings.Contains(err.Error(), "WON-GEN-002") {
		t.Fatalf("ValidateProgram 对 &[Boxed] 返回值必须返回 WON-GEN-002，实际: %v", err)
	}
}
