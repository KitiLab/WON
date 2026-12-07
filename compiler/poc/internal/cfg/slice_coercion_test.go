package cfg_test

import (
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/cfg"
	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/lexer"
	"github.com/KitiLab/WON/compiler/poc/internal/parser"
	"github.com/KitiLab/WON/compiler/poc/internal/types"
)

func countCompSliceViews(fn *cfg.FuncCFG, tctx *types.Context) int {
	n := 0
	for _, blk := range fn.Blocks {
		for _, st := range blk.Statements {
			if st.Bridge == nil {
				continue
			}
			for _, op := range st.Bridge.PreComputes {
				if op.Kind == cfg.CompSliceView {
					ti := tctx.Info(op.Type)
					if ti.Kind == types.KindRef && !ti.IsMut && tctx.Info(ti.Elem).Kind == types.KindSlice {
						n++
					}
				}
			}
		}
	}
	return n
}

// TestPhase2C4CFGContextualSliceCoercion 验证在调用实参、返回语句与变量绑定位置，
// 无论源表达式是 &arr 还是已绑定的 &[T; N] 变量，CFG 均生成恰好一次 CompSliceView，
// 且普通 &arr 借用语义保持不变。
func TestPhase2C4CFGContextualSliceCoercion(t *testing.T) {
	src := `
fn take(s: &[i32]) -> i32:
    return s[0]

fn coerce_ret(r: &[i32; 3]) -> &[i32]:
    return r

fn plain_borrow(arr: &[i32; 3]) -> &[i32; 3]:
    let r = arr
    return r

fn main() -> i32:
    let arr: [i32; 3] = [10, 20, 30]
    let r: &[i32; 3] = &arr
    let a = take(r)
    let b = take(&arr)
    let s: &[i32] = r
    return a + b + s[0]
`
	rep := diagnostic.NewReport()
	lex := lexer.New("cfg_slice_coercion.won", src, rep)
	p := parser.New(lex, rep, "cfg_slice_coercion.won")
	prog := p.ParseProgram()
	if rep.HasErrors() {
		t.Fatalf("解析失败:\n%s", rep.String())
	}
	chk := checker.New(rep, nil)
	tp := chk.CheckProgram(prog)
	if rep.HasErrors() || tp == nil || tp.CFG == nil {
		t.Fatalf("语义检查失败:\n%s", rep.String())
	}

	gotCounts := make(map[string]int)
	for _, fn := range tp.CFG.Functions {
		gotCounts[fn.Name] = countCompSliceViews(fn, tp.GetTypes())
	}
	wantCounts := map[string]int{
		"take":         0,
		"coerce_ret":   1, // return r (&[i32; 3] -> &[i32])
		"plain_borrow": 0, // 普通 &arr 语义不变
		"main":         3, // take(r), take(&arr), let s: &[i32] = r 各恰好 1 次，无重复
	}
	for name, want := range wantCounts {
		if got := gotCounts[name]; got != want {
			t.Fatalf("函数 %s 的 CompSliceView 次数不符: 期望 %d，实际 %d", name, want, got)
		}
	}
}
