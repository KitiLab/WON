package c11_test

import (
	"errors"
	"fmt"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
	"github.com/KitiLab/WON/compiler/poc/internal/tir/lower"
)

// FuzzSliceViewAndBounds 确定性模糊测试只读动态切片的视图构造、长度、下标与子范围：
// 1. 严禁发生 panic；
// 2. 不受支持结构必须 Fail-Closed 返回结构化 WON-GEN-002；
// 3. 合法程序生成源码严禁含 GNU 扩展或未解析占位符；
// 4. 生成的切片视图源码必须包含胖指针描述符且不得含任何全局哨兵变量。
func FuzzSliceViewAndBounds(f *testing.F) {
	seeds := []struct {
		length int
		index  int
		start  int
		end    int
	}{
		{0, 0, 0, 0},
		{1, 0, 0, 1},
		{3, 2, 1, 3},
		{5, 4, 0, 5},
		{8, 7, 2, 6},
	}
	for _, s := range seeds {
		f.Add(s.length, s.index, s.start, s.end)
	}

	em := c11.NewEmitter(c11.DefaultLinuxX86_64())
	f.Fuzz(func(t *testing.T, length, index, start, end int) {
		if length < 0 || length > 64 || index < 0 || index > 128 || start < 0 || end < 0 || start > 128 || end > 128 {
			return
		}
		var elems []string
		for i := 0; i < length; i++ {
			elems = append(elems, fmt.Sprintf("%d", i+1))
		}
		arrayLit := "[" + strings.Join(elems, ", ") + "]"
		if length == 0 {
			arrayLit = "[0; 0]"
		}
		src := "fn main() -> i32:\n" +
			"    let arr: [i32; " + fmt.Sprintf("%d", length) + "] = " + arrayLit + "\n" +
			"    let s = arr.as_slice()\n" +
			"    let n = s.len()\n" +
			"    let idx: usize = " + fmt.Sprintf("%d", index) + "\n" +
			"    let v = s[idx]\n" +
			"    let sub = s[" + fmt.Sprintf("%d", start) + ".." + fmt.Sprintf("%d", end) + "]\n" +
			"    var total: i32 = 0\n" +
			"    for x in sub:\n" +
			"        total = total + x\n" +
			"    println(\"n={n} v={v} total={total}\")\n" +
			"    return 0\n"

		rep := diagnostic.NewReport()
		lex := lexer.New("fuzz_slice.won", src, rep)
		p := parser.New(lex, rep, "fuzz_slice.won")
		prog := p.ParseProgram()
		if rep.HasErrors() || prog == nil {
			return
		}
		chk := checker.New(rep, nil)
		tp := chk.CheckProgram(prog)
		if rep.HasErrors() || tp == nil || !tp.OwnershipChecked || !tp.DropElaborated {
			return
		}
		tirProg, err := lower.LowerProgram(tp, nil)
		if err != nil {
			return
		}
		cCode, emitErr := em.Emit(tirProg)
		if emitErr != nil {
			var capErr *c11.CapabilityError
			if !errors.As(emitErr, &capErr) || (capErr.Code != "WON-GEN-002" && capErr.Code != "WON-INT-001") {
				t.Fatalf("未结构化拒止错误: %T %v", emitErr, emitErr)
			}
			return
		}
		if strings.Contains(cCode, "({") || strings.Contains(cCode, "<invalid>") {
			t.Fatalf("生成 C 源码包含非法扩展或无效类型占位:\n%s", cCode)
		}
		// 切片视图必须使用胖指针描述符，且不得引入任何全局空切片哨兵
		if !strings.Contains(cCode, "size_t len;") {
			t.Fatalf("生成源码缺少只读切片胖指针描述符:\n%s", cCode)
		}
		if strings.Contains(cCode, "_won_empty_slc") {
			t.Fatalf("生成源码包含被禁止的全局空切片哨兵:\n%s", cCode)
		}
	})
}

// FuzzSliceDeterministicSeeds 记录确定性种子执行结果：
// 以固定种子遍历切片长度与边界组合，确保模糊测试语料可复现。
func TestSliceFuzzDeterministicSeeds(t *testing.T) {
	em := c11.NewEmitter(c11.DefaultLinuxX86_64())
	executed := 0
	rejected := 0
	for length := 0; length <= 6; length++ {
		for start := 0; start <= length; start++ {
			for end := start; end <= length; end++ {
				var elems []string
				for i := 0; i < length; i++ {
					elems = append(elems, fmt.Sprintf("%d", i+1))
				}
				arrayLit := "[" + strings.Join(elems, ", ") + "]"
				if length == 0 {
					arrayLit = "[0; 0]"
				}
				src := "fn main() -> i32:\n" +
					"    let arr: [i32; " + fmt.Sprintf("%d", length) + "] = " + arrayLit + "\n" +
					"    let s = arr.as_slice()\n" +
					"    let sub = s[" + fmt.Sprintf("%d", start) + ".." + fmt.Sprintf("%d", end) + "]\n" +
					"    var total: i32 = 0\n" +
					"    for x in sub:\n" +
					"        total = total + x\n" +
					"    println(\"len={sub.len()} total={total}\")\n" +
					"    return 0\n"

				rep := diagnostic.NewReport()
				lex := lexer.New("seed_slice.won", src, rep)
				p := parser.New(lex, rep, "seed_slice.won")
				prog := p.ParseProgram()
				if rep.HasErrors() || prog == nil {
					rejected++
					continue
				}
				chk := checker.New(rep, nil)
				tp := chk.CheckProgram(prog)
				if rep.HasErrors() || tp == nil || !tp.OwnershipChecked || !tp.DropElaborated {
					rejected++
					continue
				}
				tirProg, err := lower.LowerProgram(tp, nil)
				if err != nil {
					rejected++
					continue
				}
				cCode, emitErr := em.Emit(tirProg)
				if emitErr != nil {
					var capErr *c11.CapabilityError
					if !errors.As(emitErr, &capErr) || (capErr.Code != "WON-GEN-002" && capErr.Code != "WON-INT-001") {
						t.Fatalf("未结构化拒止错误: %T %v", emitErr, emitErr)
					}
					rejected++
					continue
				}
				if strings.Contains(cCode, "_won_empty_slc") {
					t.Fatalf("生成源码包含被禁止的全局空切片哨兵:\n%s", cCode)
				}
				executed++
			}
		}
	}
	if executed == 0 {
		t.Fatalf("确定性切片种子必须至少成功执行一次")
	}
	t.Logf("确定性切片种子：成功发射 %d 例，Fail-Closed 拒止 %d 例", executed, rejected)
}
