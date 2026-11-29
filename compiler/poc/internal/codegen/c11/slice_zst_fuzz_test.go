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

// zstSliceFuzzSource 生成零尺寸元素切片的模糊测试源码。
//
// 该程序同时覆盖：定长数组到切片的视图构造、运行期动态下标、子范围视图与迭代。
// 元素类型为零尺寸结构体，因此切片没有任何物理元素存储。
func zstSliceFuzzSource(length, index, start, end int) string {
	elems := make([]string, 0, length)
	for i := 0; i < length; i++ {
		elems = append(elems, "Empty { z: [0u8; 0] }")
	}
	arrayLit := "[" + strings.Join(elems, ", ") + "]"
	if length == 0 {
		arrayLit = "[Empty { z: [0u8; 0] }; 0]"
	}
	return "struct Empty:\n    z: [u8; 0]\n\n" +
		"fn main() -> i32:\n" +
		"    let arr: [Empty; " + fmt.Sprintf("%d", length) + "] = " + arrayLit + "\n" +
		"    let s = arr.as_slice()\n" +
		"    let idx: usize = " + fmt.Sprintf("%d", index) + "\n" +
		"    let v = s[idx].z.len()\n" +
		"    let sub = s[" + fmt.Sprintf("%d", start) + ".." + fmt.Sprintf("%d", end) + "]\n" +
		"    var total: i32 = 0\n" +
		"    for x in sub:\n" +
		"        total = total + 1\n" +
		"    println(\"n={s.len()} v={v} total={total}\")\n" +
		"    return 0\n"
}

// emitSliceSourceFuzz 走完词法、语法、语义与 TIR 降级，返回生成的 C 源码。
// 任一阶段以结构化诊断拒止时返回 ("", nil)。
func emitSliceSourceFuzz(t *testing.T, src string) (string, error) {
	t.Helper()
	rep := diagnostic.NewReport()
	lex := lexer.New("fuzz_slice_zst.won", src, rep)
	p := parser.New(lex, rep, "fuzz_slice_zst.won")
	prog := p.ParseProgram()
	if rep.HasErrors() || prog == nil {
		return "", nil
	}
	chk := checker.New(rep, nil)
	tp := chk.CheckProgram(prog)
	if rep.HasErrors() || tp == nil || !tp.OwnershipChecked || !tp.DropElaborated {
		return "", nil
	}
	tirProg, err := lower.LowerProgram(tp, nil)
	if err != nil {
		return "", err
	}
	cCode, emitErr := c11.NewEmitter(c11.DefaultLinuxX86_64()).Emit(tirProg)
	if emitErr != nil {
		var capErr *c11.CapabilityError
		if !errors.As(emitErr, &capErr) || (capErr.Code != "WON-GEN-002" && capErr.Code != "WON-INT-001") {
			t.Fatalf("未结构化拒止错误: %T %v", emitErr, emitErr)
		}
		return "", nil
	}
	return cCode, nil
}

// assertZeroCopySafeSliceCode 断言生成的 C 代码满足零尺寸元素切片的安全约束：
// 1. 不得含 GNU 扩展或未解析占位符；
// 2. 切片数据指针不得被下标访问（那将解引用恒为 NULL 的指针）；
// 3. 切片视图的数据指针必须恒为 NULL。
func assertZeroCopySafeSliceCode(t *testing.T, cCode string) {
	t.Helper()
	if strings.Contains(cCode, "({") || strings.Contains(cCode, "<invalid>") {
		t.Fatalf("生成 C 源码包含非法扩展或无效类型占位:\n%s", cCode)
	}
	for _, line := range strings.Split(cCode, "\n") {
		if strings.Contains(line, ".ptr[") && strings.Contains(line, "_won_zst_t*") {
			t.Fatalf("零尺寸元素切片不得解引用数据指针:\n%s", line)
		}
	}
	inits := sliceViewInitRe.FindAllString(cCode, -1)
	if len(inits) == 0 {
		t.Fatalf("生成源码缺少只读切片视图初始化式:\n%s", cCode)
	}
	for _, init := range inits {
		ptrPart := init[strings.Index(init, ".ptr =")+len(".ptr ="):]
		ptrPart = ptrPart[:strings.Index(ptrPart, ",")]
		if !strings.Contains(ptrPart, "NULL") {
			t.Fatalf("零尺寸元素切片的数据指针必须恒为 NULL:\n%s", init)
		}
	}
}

// FuzzSliceZSTElementSafety 模糊测试零尺寸元素切片的视图构造、下标、子范围与迭代：
// 1. 严禁发生 panic；
// 2. 生成代码严禁解引用恒为 NULL 的切片数据指针；
// 3. 切片视图的数据指针必须恒为 NULL；
// 4. 生成源码严禁含 GNU 扩展或未解析占位符。
func FuzzSliceZSTElementSafety(f *testing.F) {
	for _, s := range []struct{ length, index, start, end int }{
		{0, 0, 0, 0},
		{1, 0, 0, 1},
		{3, 2, 1, 3},
		{5, 4, 0, 5},
		{8, 7, 2, 6},
	} {
		f.Add(s.length, s.index, s.start, s.end)
	}

	f.Fuzz(func(t *testing.T, length, index, start, end int) {
		if length < 0 || length > 32 || index < 0 || index > 128 || start < 0 || end < 0 || start > 128 || end > 128 {
			return
		}
		cCode, err := emitSliceSourceFuzz(t, zstSliceFuzzSource(length, index, start, end))
		if err != nil {
			t.Fatalf("TIR 降级失败: %v", err)
		}
		if cCode == "" {
			return
		}
		assertZeroCopySafeSliceCode(t, cCode)
	})
}

// TestSliceZSTDeterministicSeeds 以确定性种子遍历零尺寸元素切片的全部长度与边界组合，
// 记录可复现的执行结果，并断言生成代码始终满足零尺寸元素切片的安全约束。
func TestSliceZSTDeterministicSeeds(t *testing.T) {
	executed := 0
	rejected := 0
	for length := 0; length <= 6; length++ {
		for start := 0; start <= length; start++ {
			for end := start; end <= length; end++ {
				cCode, err := emitSliceSourceFuzz(t, zstSliceFuzzSource(length, 1, start, end))
				if err != nil {
					t.Fatalf("TIR 降级失败: %v", err)
				}
				if cCode == "" {
					rejected++
					continue
				}
				assertZeroCopySafeSliceCode(t, cCode)
				executed++
			}
		}
	}
	if executed == 0 {
		t.Fatalf("确定性零尺寸切片种子必须至少成功执行一次")
	}
	t.Logf("确定性零尺寸切片种子：成功发射 %d 例，Fail-Closed 拒止 %d 例", executed, rejected)
}

// TestSliceEmptyCanonicalizationDeterministicSeeds 以确定性种子遍历空子范围切片的
// 全部长度与边界组合，断言每个空子范围都按结果长度判定规范表示 {NULL, 0}。
func TestSliceEmptyCanonicalizationDeterministicSeeds(t *testing.T) {
	executed := 0
	for length := 0; length <= 6; length++ {
		for start := 0; start <= length; start++ {
			for end := start; end <= length; end++ {
				elems := make([]string, 0, length)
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
					"    println(\"len={sub.len()}\")\n" +
					"    return 0\n"

				cCode, err := emitSliceSourceFuzz(t, src)
				if err != nil {
					t.Fatalf("TIR 降级失败: %v", err)
				}
				if cCode == "" {
					continue
				}
				// 子范围视图必须按校验后的结果长度判定空切片。
				found := false
				for _, line := range strings.Split(cCode, "\n") {
					if !strings.Contains(line, ".ptr =") || !strings.Contains(line, "_won_slc_len") {
						continue
					}
					found = true
					if !strings.Contains(line, ".ptr = (_won_slc_len == 0) ? (const ") || !strings.Contains(line, ")NULL :") {
						t.Fatalf("空子范围必须按结果长度判定规范表示 {NULL, 0}:\n%s", line)
					}
				}
				if !found && start != end {
					t.Fatalf("非空子范围必须生成结果长度驱动的视图初始化式:\n%s", cCode)
				}
				executed++
			}
		}
	}
	if executed == 0 {
		t.Fatalf("确定性空子范围种子必须至少成功执行一次")
	}
	t.Logf("确定性空子范围种子：成功发射 %d 例", executed)
}
