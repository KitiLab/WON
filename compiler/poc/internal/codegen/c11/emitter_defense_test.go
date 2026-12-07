package c11

import (
	"errors"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/tir"
)

// TestEmitterDefenseInDepthRejectsMissingNonUnitReturn 验证即便绕过前置 Verify/Capabilities 直接进入 C11 发射器，
// 缺失非 unit ReturnVal 的 TermReturn 仍严格 Fail-Closed 返回 WON-INT-001，绝不伪造 return 0。
func TestEmitterDefenseInDepthRejectsMissingNonUnitReturn(t *testing.T) {
	tt := tir.NewTypeTable()
	tI32 := tt.Int(true, 32, false, "i32")
	fn := &tir.Function{
		ID:          1,
		Name:        "malformed",
		CallingConv: "WON",
		ReturnType:  tI32,
		EntryBlock:  0,
		ExitBlock:   0,
		Blocks: []*tir.BasicBlock{{
			ID:         0,
			Label:      "entry",
			Terminator: tir.Terminator{Kind: tir.TermReturn, ReturnVal: nil},
		}},
	}
	prog := &tir.Program{
		Types:       tt,
		OwnershipOK: true,
		DropOK:      true,
		Functions:   []*tir.Function{fn},
	}

	ctx := &emitCtx{prog: prog, tt: tt}
	err := ctx.emitProgram()
	if err == nil {
		t.Fatalf("emitProgram 对缺失 ReturnVal 的非 unit 函数必须报错，却返回成功:\n%s", ctx.sb.String())
	}
	var capErr *CapabilityError
	if !errors.As(err, &capErr) || capErr.Code != "WON-INT-001" {
		t.Fatalf("期望 CapabilityError{WON-INT-001}，实际: %T %v", err, err)
	}
	if strings.Contains(ctx.sb.String(), "return 0;") {
		t.Fatalf("发射器失败路径不得产生 return 0;:\n%s", ctx.sb.String())
	}
}

// TestSliceElementIsZSTPropagatesLayoutError 验证 sliceElementIsZST、sliceViewLayout 与 placeCExpr
// 在布局查询失败时显式传播错误，绝不静默回退为非零尺寸类型。
func TestSliceElementIsZSTPropagatesLayoutError(t *testing.T) {
	tt := tir.NewTypeTable()
	tI32 := tt.Int(true, 32, false, "i32")
	tInvalid := tir.TypeID(9999)
	tSliceUnknown := tt.Ref(false, tt.Slice(tInvalid))

	tl, err := BuildTargetLayout(DefaultLinuxX86_64(), tt)
	if err != nil {
		t.Fatalf("BuildTargetLayout 失败: %v", err)
	}
	ctx := &emitCtx{tt: tt, layout: tl}

	if zst, err := ctx.sliceElementIsZST(tInvalid); err == nil {
		t.Fatalf("sliceElementIsZST(9999) 必须返回错误，却返回 (%v, nil)", zst)
	}

	if _, _, err := ctx.sliceViewLayout(tSliceUnknown); err == nil {
		t.Fatalf("sliceViewLayout(&[9999]) 必须传播布局错误，却返回 nil")
	}

	// 验证在 placeCExpr 中，即使切片视图自身被预置到布局缓存，其未知元素类型的下标访问仍会 Fail-Closed 返回错误。
	tl.Layouts[tSliceUnknown] = &TypeLayout{
		Type:        tSliceUnknown,
		Kind:        tir.TypeRef,
		Size:        16,
		Align:       8,
		CName:       "_won_slc_bad_t",
		IsSliceView: true,
		ElemType:    tInvalid,
	}
	fs := &fnEmitState{
		ctx:        ctx,
		localNames: map[tir.LocalID]string{0: "_won_l_0"},
	}
	place := tir.Place{
		Local:       0,
		RootType:    tSliceUnknown,
		Projections: []tir.Projection{{Kind: tir.ProjConstIndex, ConstIndex: 0}},
	}
	if _, _, _, err := fs.placeCExpr(place); err == nil {
		t.Fatalf("placeCExpr 对未知元素类型的切片下标必须返回错误，却返回 nil")
	}

	// 正常已注册类型必须继续正常工作。
	if zst, err := ctx.sliceElementIsZST(tI32); err != nil || zst {
		t.Fatalf("sliceElementIsZST(i32) 期望 (false, nil)，实际 (%v, %v)", zst, err)
	}
}

// TestSliceProductionEmitFailsClosedOnMissingElementLayout 验证通过真实生产路径 NewEmitter().Emit()
// 处理含无效元素类型的切片程序时必须 Fail-Closed 报错，不得静默产出 C 源码。
func TestSliceProductionEmitFailsClosedOnMissingElementLayout(t *testing.T) {
	tt := tir.NewTypeTable()
	tUnit := tt.Unit()
	tInvalid := tir.TypeID(9999)
	tSliceUnknown := tt.Ref(false, tt.Slice(tInvalid))

	fn := &tir.Function{
		ID:          1,
		Name:        "main",
		CallingConv: "WON",
		ReturnType:  tUnit,
		EntryBlock:  0,
		ExitBlock:   0,
		Locals: []tir.LocalDecl{
			{ID: 0, Name: "s", Type: tSliceUnknown},
		},
		Blocks: []*tir.BasicBlock{{
			ID:         0,
			Label:      "entry",
			Terminator: tir.Terminator{Kind: tir.TermReturn},
		}},
	}
	prog := &tir.Program{
		Types:       tt,
		OwnershipOK: true,
		DropOK:      true,
		Functions:   []*tir.Function{fn},
	}

	emitter := NewEmitter(DefaultLinuxX86_64())
	cCode, err := emitter.Emit(prog)
	if err == nil {
		t.Fatalf("Emit 对含无效元素类型的切片程序必须报错，却成功生成:\n%s", cCode)
	}
	if cCode != "" {
		t.Fatalf("Emit 失败路径不得产出 C 源码，实际:\n%s", cCode)
	}
}
