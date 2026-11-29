package checker

import (
	"fmt"

	"github.com/KitiLab/WON/compiler/poc/internal/ast"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/symbols"
	"github.com/KitiLab/WON/compiler/poc/internal/types"
)

// 只读动态切片 &[T] 的静态长度分析。
//
// 本文件为 Phase 2C.3.0 的「可静态证明的越界访问必须在编译期被拒止」规则提供实现：
// 对源长度在编译期可确定的切片视图（定长数组的 as_slice() 视图、以及由字面量边界确定的子范围视图），
// 字面量下标与字面量范围在编译期即被校验；无法静态确定的长度一律交由运行期边界检查处理。

// staticSliceLength 返回只读动态切片表达式的静态长度。
// 第二个返回值为 false 表示该表达式的长度无法在编译期确定。
func (c *Checker) staticSliceLength(expr ast.Expr) (int64, bool) {
	if expr == nil {
		return 0, false
	}
	if n, ok := c.sliceStaticLengths[expr]; ok {
		return n, true
	}
	if id, ok := expr.(*ast.Identifier); ok {
		if sym := c.symbols.NodeSymbols[id]; sym != nil {
			if n, ok := c.sliceLocalLengths[sym.ID]; ok {
				return n, true
			}
		}
	}
	return 0, false
}

// recordSliceStaticLength 登记一个只读动态切片表达式的静态长度。
func (c *Checker) recordSliceStaticLength(expr ast.Expr, length int64) {
	if expr == nil || length < 0 {
		return
	}
	if c.sliceStaticLengths == nil {
		c.sliceStaticLengths = make(map[ast.Expr]int64)
	}
	c.sliceStaticLengths[expr] = length
}

// recordSliceLocalLength 登记一个局部切片绑定（符号）的静态长度。
func (c *Checker) recordSliceLocalLength(sym *symbols.Symbol, length int64) {
	if sym == nil || length < 0 {
		return
	}
	if c.sliceLocalLengths == nil {
		c.sliceLocalLengths = make(map[symbols.SymbolID]int64)
	}
	c.sliceLocalLengths[sym.ID] = length
}

// literalIntValue 提取整数字面量的 int64 值；非整数字面量或超出 int64 范围时返回 false。
func literalIntValue(expr ast.Expr) (int64, bool) {
	lit, ok := expr.(*ast.IntegerLiteral)
	if !ok || !lit.Valid || lit.Value == nil {
		return 0, false
	}
	if !lit.Value.IsInt64() {
		return 0, false
	}
	return lit.Value.Int64(), true
}

// isReadonlySliceType 判定类型是否为只读动态切片引用 &[T]。
func (c *Checker) isReadonlySliceType(t types.TypeID) bool {
	if t == types.Invalid {
		return false
	}
	info := c.types.Info(t)
	if info.Kind != types.KindRef || info.IsMut {
		return false
	}
	return c.types.Info(info.Elem).Kind == types.KindSlice
}

// checkStaticSliceIndex 校验只读动态切片的字面量下标是否越界。
// 长度静态可确定且字面量下标越界时产生 WON-TYP-008 编译期诊断。
func (c *Checker) checkStaticSliceIndex(obj ast.Expr, objType types.TypeID, index ast.Expr) {
	if !c.isReadonlySliceType(objType) {
		return
	}
	length, ok := c.staticSliceLength(obj)
	if !ok {
		return
	}
	idx, ok := literalIntValue(index)
	if !ok {
		return
	}
	if idx < 0 || idx >= length {
		c.reportSliceBoundsError(index.GetSpan(), fmt.Sprintf(
			"只读动态切片下标 %d 越界: 源长度在编译期为 %d，合法下标范围为 [0, %d)",
			idx, length, length))
	}
}

// checkStaticSliceRange 校验只读动态切片的字面量子范围是否越界，
// 并在结果长度静态可确定时登记该范围索引表达式的静态长度。
func (c *Checker) checkStaticSliceRange(indexExpr ast.Expr, obj ast.Expr, objType types.TypeID, rng *ast.RangeExpr) {
	if !c.isReadonlySliceType(objType) {
		return
	}
	length, ok := c.staticSliceLength(obj)
	if !ok {
		return
	}

	var startVal, endVal int64
	hasStart, hasEnd := false, false
	if rng.Start != nil {
		if v, ok := literalIntValue(rng.Start); ok {
			startVal, hasStart = v, true
			if v < 0 || v > length {
				c.reportSliceBoundsError(rng.Start.GetSpan(), fmt.Sprintf(
					"只读动态切片子范围起点 %d 越界: 源长度在编译期为 %d", v, length))
				return
			}
		}
	}
	if rng.End != nil {
		if v, ok := literalIntValue(rng.End); ok {
			endVal, hasEnd = v, true
			if v < 0 {
				c.reportSliceBoundsError(rng.End.GetSpan(), fmt.Sprintf(
					"只读动态切片子范围终点 %d 越界: 源长度在编译期为 %d", v, length))
				return
			}
			if rng.Inclusive {
				if v >= length {
					c.reportSliceBoundsError(rng.End.GetSpan(), fmt.Sprintf(
						"只读动态切片闭合子范围终点 %d 越界: 源长度在编译期为 %d，合法终点范围为 [0, %d)",
						v, length, length-1))
					return
				}
			} else if v > length {
				c.reportSliceBoundsError(rng.End.GetSpan(), fmt.Sprintf(
					"只读动态切片子范围终点 %d 越界: 源长度在编译期为 %d", v, length))
				return
			}
		}
	}

	if hasStart && hasEnd {
		if startVal > endVal {
			c.reportSliceBoundsError(indexExpr.GetSpan(), fmt.Sprintf(
				"只读动态切片子范围起点 %d 大于终点 %d", startVal, endVal))
			return
		}
		resultLen := endVal - startVal
		if rng.Inclusive {
			resultLen++
		}
		c.recordSliceStaticLength(indexExpr, resultLen)
	}
}

// reportSliceBoundsError 报告可静态证明的切片越界诊断 (WON-TYP-008)。
func (c *Checker) reportSliceBoundsError(span diagnostic.Span, message string) {
	c.report.AddDiagnostic(diagnostic.Diagnostic{
		Code:        "WON-TYP-008",
		Severity:    "error",
		Message:     message,
		File:        span.File,
		Span:        span,
		Explanation: "只读动态切片的长度在编译期可静态确定，越界访问必须在编译期被拒止，而不是依赖运行期边界检查。",
	})
}
