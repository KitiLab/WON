package tir_test

import (
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/tir"
)

// buildSliceProgram 构造一个包含只读动态切片视图构造、下标抽取与长度提取的合法 TIR 程序。
// 该程序用于验证 Phase 2C.3.0 切片相关 TIR 指令的类型不变量与确定性转储。
func buildSliceProgram(t *testing.T) *tir.Program {
	t.Helper()
	tt := tir.NewTypeTable()
	tI32 := tt.Int(true, 32, false, "i32")
	tU32 := tt.Int(false, 32, false, "u32")
	tArray := tt.Array(tI32, 3)
	tSlice := tt.Slice(tI32)
	tSliceRef := tt.Ref(false, tSlice)
	tArrayRef := tt.Ref(false, tArray)

	p := &tir.Program{
		Types:       tt,
		OwnershipOK: true,
		DropOK:      true,
	}
	fn := &tir.Function{
		ID:         1,
		Name:       "main",
		ReturnType: tt.Unit(),
		EntryBlock: 0,
		Values: []tir.ValueDecl{
			{ID: 1, Type: tArrayRef},
			{ID: 2, Type: tSliceRef},
			{ID: 3, Type: tI32},
			{ID: 4, Type: tU32},
			{ID: 5, Type: tt.Bool()},
		},
		Locals: []tir.LocalDecl{
			{ID: 1, Name: "arr", Type: tArray},
		},
		Blocks: []*tir.BasicBlock{
			{
				ID: 0,
				Instructions: []tir.Instruction{
					{
						Kind: tir.OpExtract,
						Type: tSliceRef,
						Dest: 2,
						Src:  tir.ValueOperand(tArrayRef, 1),
						ExtractProj: tir.Projection{
							Kind:     tir.ProjSubslice,
							ElemType: tI32,
						},
					},
					{
						Kind: tir.OpExtract,
						Type: tI32,
						Dest: 3,
						Src:  tir.ValueOperand(tSliceRef, 2),
						ExtractProj: tir.Projection{
							Kind:       tir.ProjDynIndex,
							ElemType:   tI32,
							IndexValue: 4,
						},
					},
				},
				Terminator: tir.Terminator{Kind: tir.TermReturn},
			},
		},
	}
	p.Functions = []*tir.Function{fn}
	return p
}

// TestPhase2C3_SliceTIRVerifierAcceptsValidSliceIR 验证合法的只读切片 TIR 通过结构验证器。
func TestPhase2C3_SliceTIRVerifierAcceptsValidSliceIR(t *testing.T) {
	p := buildSliceProgram(t)
	if errs := tir.Verify(p); len(errs) != 0 {
		t.Fatalf("合法切片 TIR 应当通过验证，实际错误:\n%v", tir.VerifyErrorSummary(errs))
	}
}

// TestPhase2C3_SliceTIRDumpIsDeterministic 验证切片相关 TIR 转储严格确定性，
// 且明确记录切片视图构造投影（ProjSubslice）。
func TestPhase2C3_SliceTIRDumpIsDeterministic(t *testing.T) {
	p1 := buildSliceProgram(t)
	p2 := buildSliceProgram(t)
	d1 := p1.Dump()
	d2 := p2.Dump()
	if d1 != d2 {
		t.Fatalf("TIR Dump 必须严格确定性!\n--- 1 ---\n%s\n--- 2 ---\n%s", d1, d2)
	}
	if !strings.Contains(d1, "Extract %1:t6(&[i32; 3])[..]") {
		t.Fatalf("TIR Dump 缺少切片视图构造投影标记:\n%s", d1)
	}
}

// TestPhase2C3_SliceTIRVerifierRejectsMalformedIR 验证切片相关 TIR 的非法 IR 被验证器拒止。
func TestPhase2C3_SliceTIRVerifierRejectsMalformedIR(t *testing.T) {
	cases := []struct {
		name   string
		mutate func(p *tir.Program)
		want   string
	}{
		{
			name: "slice_view_result_not_slice",
			mutate: func(p *tir.Program) {
				inst := &p.Functions[0].Blocks[0].Instructions[0]
				inst.Type = p.Types.Int(true, 32, false, "i32")
			},
			want: "只读动态切片",
		},
		{
			name: "slice_view_base_is_mutable_ref",
			mutate: func(p *tir.Program) {
				inst := &p.Functions[0].Blocks[0].Instructions[0]
				mutRef := p.Types.Ref(true, p.Types.Array(p.Types.Int(true, 32, false, "i32"), 3))
				inst.Src = tir.ValueOperand(mutRef, 1)
			},
			want: "共享借用",
		},
		{
			name: "slice_view_base_element_type_mismatch",
			mutate: func(p *tir.Program) {
				inst := &p.Functions[0].Blocks[0].Instructions[0]
				inst.ExtractProj.ElemType = p.Types.Int(false, 32, false, "u32")
			},
			want: "元素类型",
		},
		{
			name: "slice_view_base_unsupported_kind",
			mutate: func(p *tir.Program) {
				inst := &p.Functions[0].Blocks[0].Instructions[0]
				strRef := p.Types.Ref(false, p.Types.Str())
				inst.Src = tir.ValueOperand(strRef, 1)
			},
			want: "基底",
		},
		{
			name: "dynamic_index_missing_operand",
			mutate: func(p *tir.Program) {
				inst := &p.Functions[0].Blocks[0].Instructions[1]
				inst.ExtractProj.IndexValue = tir.InvalidValue
			},
			want: "索引操作数",
		},
		{
			name: "dynamic_index_non_integer_operand",
			mutate: func(p *tir.Program) {
				inst := &p.Functions[0].Blocks[0].Instructions[1]
				inst.ExtractProj.IndexValue = 5
			},
			want: "索引",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			p := buildSliceProgram(t)
			tc.mutate(p)
			errs := tir.Verify(p)
			if len(errs) == 0 {
				t.Fatalf("非法切片 TIR 应当被验证器拒止")
			}
			joined := tir.VerifyErrorSummary(errs).Error()
			if !strings.Contains(joined, tc.want) {
				t.Fatalf("期望诊断包含 %q，实际:\n%v", tc.want, joined)
			}
		})
	}
}

// TestPhase2C3_SliceTIRRangeBoundOperandsAreVerified 验证子范围边界操作数必须为整型寄存器。
func TestPhase2C3_SliceTIRRangeBoundOperandsAreVerified(t *testing.T) {
	p := buildSliceProgram(t)
	inst := &p.Functions[0].Blocks[0].Instructions[0]
	inst.ExtractProj.HasRangeStart = true
	inst.ExtractProj.RangeStartValue = 5
	inst.ExtractProj.HasRangeEnd = true
	inst.ExtractProj.RangeEndValue = 5

	errs := tir.Verify(p)
	if len(errs) == 0 {
		t.Fatalf("非整型子范围边界应当被验证器拒止")
	}
	joined := tir.VerifyErrorSummary(errs).Error()
	if !strings.Contains(joined, "RangeStart") && !strings.Contains(joined, "RangeEnd") {
		t.Fatalf("期望诊断指向子范围边界操作数，实际:\n%v", joined)
	}
}
