package c11_test

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
	"github.com/KitiLab/WON/compiler/poc/internal/tir/lower"
	"github.com/KitiLab/WON/compiler/poc/internal/toolchain"
)

func compileAndRunGenericsProgram(t *testing.T, src string) string {
	t.Helper()
	rep := diagnostic.NewReport()
	lex := lexer.New("generics_test.won", src, rep)
	prog := parser.New(lex, rep, "generics_test.won").ParseProgram()
	if rep.HasErrors() {
		t.Fatalf("语法解析失败: %+v", rep.Diagnostics)
	}
	tp := checker.New(rep, nil).CheckProgram(prog)
	if rep.HasErrors() {
		t.Fatalf("语义检查失败: %+v", rep.Diagnostics)
	}
	if !tp.CodegenSupported {
		t.Fatalf("后端能力校验拒绝: %s", tp.UnsupportedReason)
	}
	tirProg, err := lower.LowerProgram(tp, nil)
	if err != nil {
		t.Fatalf("TIR 降级失败: %v", err)
	}
	ht, err := c11.HostTarget()
	if err != nil {
		t.Fatalf("HostTarget() 失败: %v", err)
	}
	cCode, err := c11.NewEmitter(ht).Emit(tirProg)
	if err != nil {
		t.Fatalf("C11 发射失败: %v\nTIR:\n%s", err, tirProg.Dump())
	}

	tmpDir := t.TempDir()
	cPath := filepath.Join(tmpDir, "gen.c")
	binPath := filepath.Join(tmpDir, "gen")
	if err := os.WriteFile(cPath, []byte(cCode), 0644); err != nil {
		t.Fatal(err)
	}
	if _, err := toolchain.CompileNative(toolchain.Options{
		Target:     ht,
		SourcePath: cPath,
		OutputPath: binPath,
	}); err != nil {
		t.Fatalf("原生编译失败: %v\nC:\n%s", err, cCode)
	}
	out, err := exec.Command(binPath).CombinedOutput()
	if err != nil {
		t.Fatalf("原生执行失败: %v\n%s", err, string(out))
	}
	return string(out)
}

func TestC11GenericMonomorphizationNativeExecution(t *testing.T) {
	src := `fn identity[T](x: T) -> T:
    return x

fn wrap[T](x: T) -> T:
    return identity[T](x)

fn pick_first[A, B](a: A, b: B) -> A:
    return a

fn slice_len[T](s: &[T]) -> usize:
    return s.len()

fn main() -> i32:
    let a = identity[i32](42)
    let b = identity(99)
    let c = wrap[bool](true)
    let d = pick_first[&str, i32]("won_gen", 7)
    let arr: [i32; 3] = [0; 3]
    let s = arr.as_slice()
    let e = slice_len(s)
    println("RES:", a, b, c, d, e)
    return 0
`
	out := compileAndRunGenericsProgram(t, src)
	if !strings.Contains(out, "RES:4299truewon_gen3") {
		t.Fatalf("泛型单态化原生输出不匹配: %q", out)
	}
}

func TestGenericsFailClosedOnDeferredTraitBoundsAndUnresolvableTypeArgs(t *testing.T) {
	cases := []struct {
		name string
		src  string
		code string
	}{
		{
			name: "trait_bound_deferred",
			src:  "fn bounded[T: Copy](x: T) -> T:\n    return x\nfn main() -> i32:\n    return 0\n",
			code: "WON-SEM-010",
		},
		{
			name: "unresolvable_type_arg",
			src:  "fn mk[T]() -> i32:\n    return 1\nfn main() -> i32:\n    return mk()\n",
			code: "WON-SEM-010",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			rep := diagnostic.NewReport()
			lex := lexer.New(tc.name+".won", tc.src, rep)
			prog := parser.New(lex, rep, tc.name+".won").ParseProgram()
			_ = checker.New(rep, nil).CheckProgram(prog)
			if !rep.HasErrors() {
				t.Fatalf("期望 %s 报错却通过", tc.code)
			}
			found := false
			for _, d := range rep.Diagnostics {
				if d.Code == tc.code {
					found = true
					break
				}
			}
			if !found {
				t.Fatalf("期望错误码 %s，实际: %+v", tc.code, rep.Diagnostics)
			}
		})
	}
}
