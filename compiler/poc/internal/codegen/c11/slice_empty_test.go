package c11_test

import (
	"strings"
	"testing"
)

// emptySliceCanonicalProgram 验证空子范围切片规范表示的 WON 程序。
//
// 断言项：
//   - 每个空子范围切片的长度为 0；
//   - 每个空子范围切片的数据指针与 D2 规范空切片（零长数组视图）的指针完全一致（即 NULL）；
//   - 空子范围切片的数据指针不同于源切片的存储指针（证明未保留非规范的非空指针）。
//
// 任一断言失败都返回互不相同的非零返回码，便于定位失败项。
const emptySliceCanonicalProgram = `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    let z: [i32; 0] = [0i32; 0]
    let canon = z.as_slice()

    let e0 = s[0..0]
    let e1 = s[1..1]
    let e2 = s[4..4]
    let nested = e0[0..0]
    let from_empty = e1[0..0]

    if e0.len() != 0 or e1.len() != 0 or e2.len() != 0:
        return 1
    if nested.len() != 0 or from_empty.len() != 0:
        return 2
    if not e0.is_empty() or not e1.is_empty() or not e2.is_empty():
        return 3
    if e0.as_ptr() != canon.as_ptr():
        return 4
    if e1.as_ptr() != canon.as_ptr():
        return 5
    if e2.as_ptr() != canon.as_ptr():
        return 6
    if nested.as_ptr() != canon.as_ptr():
        return 7
    if from_empty.as_ptr() != canon.as_ptr():
        return 8
    if e0.as_ptr() == s.as_ptr():
        return 9
    if e1.as_ptr() == s.as_ptr():
        return 10
    if e2.as_ptr() == s.as_ptr():
        return 11

    var count: i32 = 0
    for x in e0:
        count = count + 1
    if count != 0:
        return 12

    println("empty_canonical_ok")
    return 0
`

// TestC11SliceEmptySubsliceCanonicalRepresentation 验证空子范围切片的规范表示为 { NULL, 0 }。
//
// 覆盖 s[0..0]、s[1..1]、s[len..len]、嵌套空子范围，以及由空切片再切出的空切片。
// 断言的不只是 is_empty()，而是长度为零且数据指针与 D2 规范空切片完全一致。
// 全部断言在 GCC 与 Clang 两个实现下都必须成立。
func TestC11SliceEmptySubsliceCanonicalRepresentation(t *testing.T) {
	runSliceTestStrict(t, emptySliceCanonicalProgram, "empty_canonical_ok\n", 0)
}

// TestC11SliceEmptySubsliceGeneratedCUsesResultLength 验证生成的 C 代码按「结果长度」判定空切片。
//
// 子范围视图必须先完成范围校验，再计算结果长度，并仅在结果长度非零时执行指针算术；
// 绝不允许再以基底切片长度作为空切片判据（旧实现会把 s[1..1] 这类空子范围
// 构造成「非空指针 + 零长度」的非法视图）。
func TestC11SliceEmptySubsliceGeneratedCUsesResultLength(t *testing.T) {
	cCode := emitSliceC(t, emptySliceCanonicalProgram)

	subRangeInits := 0
	for _, line := range strings.Split(cCode, "\n") {
		if !strings.Contains(line, ".ptr =") || !strings.Contains(line, "_won_slc_len") {
			continue
		}
		subRangeInits++
		if !strings.Contains(line, ".ptr = (_won_slc_len == 0) ? (const ") {
			t.Fatalf("子范围视图必须以结果长度判定空切片，实际生成:\n%s", line)
		}
		if !strings.Contains(line, ")NULL :") {
			t.Fatalf("空子范围的规范表示必须为 NULL 数据指针，实际生成:\n%s", line)
		}
		if !strings.Contains(line, ".len = _won_slc_len") {
			t.Fatalf("子范围视图长度必须取自校验后的结果长度，实际生成:\n%s", line)
		}
	}
	if subRangeInits == 0 {
		t.Fatalf("生成的 C 代码中未找到任何子范围切片视图初始化式:\n%s", cCode)
	}

	// 范围校验必须先于结果长度计算与任何指针算术。
	chkIdx := strings.Index(cCode, "_won_chk_slice_range(")
	lenCalc := strings.Index(cCode, "_won_slc_len = _won_slc_end - _won_slc_start")
	if chkIdx < 0 || lenCalc < 0 || chkIdx > lenCalc {
		t.Fatalf("范围校验必须先于结果长度计算（校验位置=%d，长度计算位置=%d）:\n%s", chkIdx, lenCalc, cCode)
	}
}

// TestC11SliceEmptySubsliceKeepsNonEmptySubsliceStorage 验证规范化没有破坏非空子范围的语义。
//
// 非空子范围必须仍然指向原底层存储的正确偏移处，元素取值与长度保持精确。
func TestC11SliceEmptySubsliceKeepsNonEmptySubsliceStorage(t *testing.T) {
	src := `
fn main() -> i32:
    let arr: [i32; 5] = [10, 20, 30, 40, 50]
    let s = arr.as_slice()
    let mid = s[1..4]
    if mid.len() != 3:
        return 1
    if mid[0] != 20 or mid[1] != 30 or mid[2] != 40:
        return 2
    let inc = s[1..=3]
    if inc.len() != 3:
        return 3
    if inc[0] != 20 or inc[2] != 40:
        return 4
    let single = s[2..2]
    if single.len() != 0:
        return 5
    println("nonempty_ok")
    return 0
`
	runSliceTestStrict(t, src, "nonempty_ok\n", 0)
}
