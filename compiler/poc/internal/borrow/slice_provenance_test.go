package borrow_test

import (
	"reflect"
	"testing"
)

// TestPhase2C4SliceProvenancePositive 验证 Phase 2C.4.1 只读切片参数与返回值的直接 OriginSet.Params 溯源、
// 子切片转发、Strategy B 多分支联合溯源、空/ZST 切片非静态溯源以及调用方 NLL 释放。
func TestPhase2C4SliceProvenancePositive(t *testing.T) {
	// 1. 直接返回参数切片 (OriginSet.Params = {0})，验证 validateParamDerefChainAuthority 放行共享切片返回
	tp, prov := inferProvenanceFromSource(t, `
fn identity(values: &[i32]) -> &[i32]:
    return values

fn middle(values: &[i32]) -> &[i32]:
    return values[1..3]

fn forward(values: &[i32]) -> &[i32]:
    return identity(values)

fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]:
    if flag:
        return left
    return right

fn empty_from_param(values: &[i32]) -> &[i32]:
    return values[0..0]
`)
	_ = tp

	wantParams := map[string][]int{
		"identity":         {0},
		"middle":           {0},
		"forward":          {0},
		"choose":           {1, 2},
		"empty_from_param": {0},
	}
	for _, sum := range prov.Summaries {
		if want, ok := wantParams[sum.Name]; ok {
			got := sum.SortedParamIndices()
			if !reflect.DeepEqual(got, want) {
				t.Fatalf("函数 %s 返回溯源 ParamIndices 不符: 期望 %v，实际 %v", sum.Name, want, got)
			}
			if sum.HasStatic || sum.Unknown || sum.UnsupportedAggRef {
				t.Fatalf("函数 %s 不应出现 Static/Unknown/UnsupportedAggRef 标记: %+v", sum.Name, sum)
			}
		}
	}

	// 2. 调用方传入数组视图并在返回切片最后一次使用后合法释放借用 (NLL)
	assertPass(t, "SliceReturnUsedAndReleasedNLL", `
fn identity(values: &[i32]) -> &[i32]:
    return values

fn main():
    var arr: [i32; 4] = [10, 20, 30, 40]
    let out = identity(arr.as_slice())
    let x = out[0]
    let _ = x
    let m = &mut arr
    let _ = m
`)

	// 3. 多分支返回切片在调用方联合锁定两路输入，且在最后一次使用后双端同步释放
	assertPass(t, "SliceChooseMultiOriginNLL", `
fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]:
    if flag:
        return left
    return right

fn main(cond: bool):
    var a: [i32; 2] = [1, 2]
    var b: [i32; 2] = [3, 4]
    let out = choose(cond, a.as_slice(), b.as_slice())
    let x = out[0]
    let _ = x
    let ma = &mut a
    let mb = &mut b
    let _ = ma
    let _ = mb
`)

	// 4. 多层嵌套转发、返回子切片再切片以及预绑定定长数组引用返回强转
	assertPass(t, "DeepForwardAndPreboundReturnCoercion", `
fn f1(values: &[i32]) -> &[i32]:
    return values

fn f2(values: &[i32]) -> &[i32]:
    return f1(values)[1..3]

fn f3(values: &[i32]) -> &[i32]:
    return f2(values)

fn coerce_ret(r: &[i32; 4]) -> &[i32]:
    return r

fn main():
    var arr: [i32; 4] = [10, 20, 30, 40]
    let out = f3(arr.as_slice())
    let x = out[0]
    let _ = x
    let r: &[i32; 4] = &arr
    let c = coerce_ret(r)
    let y = c[1]
    let _ = y
    let m = &mut arr
    let _ = m
`)
}

// TestPhase2C4SliceProvenanceNegative 验证局部数组切片逃逸、分支局部逃逸、
// 局部空数组切片逃逸以及返回切片活跃期间的借用/移动冲突均按 Fail-Closed 拒止。
func TestPhase2C4SliceProvenanceNegative(t *testing.T) {
	// 1. 返回局部数组的切片视图 -> WON-MEM-003
	assertFailCode(t, "LocalArraySliceReturnEscape", `
fn invalid() -> &[i32]:
    let local: [i32; 3] = [10, 20, 30]
    return local.as_slice()
`, "WON-MEM-003")

	// 2. 返回局部空数组的切片视图 -> 仍必须按 WON-MEM-003 拒止（{NULL, 0} 不意味着全局生命期）
	assertFailCode(t, "LocalEmptyArraySliceReturnEscape", `
fn invalid_empty() -> &[i32]:
    let local: [i32; 0] = []
    return local.as_slice()
`, "WON-MEM-003")

	// 3. 分支之一返回局部数组切片 -> WON-MEM-003
	assertFailCode(t, "BranchLocalSliceEscape", `
fn bad_choose(flag: bool, p: &[i32]) -> &[i32]:
    let local: [i32; 2] = [1, 2]
    if flag:
        return p
    return local.as_slice()
`, "WON-MEM-003")

	// 4. 返回切片仍活跃时对底层数组执行可变借用 -> WON-MEM-004
	assertFailCode(t, "MutateWhileReturnedSliceLive", `
fn identity(values: &[i32]) -> &[i32]:
    return values

fn main():
    var arr: [i32; 3] = [1, 2, 3]
    let out = identity(arr.as_slice())
    let m = &mut arr
    let x = out[0]
    let _ = m
    let _ = x
`, "WON-MEM-004")

	// 4. 返回切片仍活跃时对底层数组执行可变借用 -> WON-MEM-004

	// 5. 多分支返回切片仍活跃时对任一候选输入执行可变借用 -> WON-MEM-004
	assertFailCode(t, "MutateEitherBranchArgWhileReturnedSliceLive", `
fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]:
    if flag:
        return left
    return right

fn main(cond: bool):
    var a: [i32; 2] = [1, 2]
    var b: [i32; 2] = [3, 4]
    let out = choose(cond, a.as_slice(), b.as_slice())
    let mb = &mut b
    let x = out[0]
    let _ = mb
    let _ = x
`, "WON-MEM-004")

	// 6. 局部预绑定 &[i32; 3] 返回强转为 &[i32] -> WON-MEM-003
	assertFailCode(t, "LocalPreboundArrayRefReturnEscape", `
fn bad_prebound() -> &[i32]:
    let local: [i32; 3] = [1, 2, 3]
    let r: &[i32; 3] = &local
    return r
`, "WON-MEM-003")

	// 7. 返回切片仍活跃时移动底层非 Copy 所有者 -> WON-MEM-006
	assertFailCode(t, "MoveBackingOwnerWhileReturnedSliceLive", `
fn identity_str(values: &[String]) -> &[String]:
    return values

fn main():
    let arr: [String; 2] = [String::from("a"), String::from("b")]
    let out = identity_str(arr.as_slice())
    let moved = arr
    let n = out.len()
    let _ = moved
    let _ = n
`, "WON-MEM-006")
}
