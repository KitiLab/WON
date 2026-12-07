package c11_test

import (
	"runtime"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
	"github.com/KitiLab/WON/compiler/poc/internal/tir"
)

func TestSupportedTargetsValidateAndParse(t *testing.T) {
	cases := []struct {
		id        string
		osName    string
		arch      string
		objFormat string
		staticOK  bool
	}{
		{"linux-x86_64-gnu", "linux", "x86_64", "ELF64", true},
		{"macos-x86_64", "darwin", "x86_64", "Mach-O", false},
		{"macos-arm64", "darwin", "arm64", "Mach-O", false},
	}

	for _, tc := range cases {
		tgt, err := c11.ParseTarget(tc.id)
		if err != nil {
			t.Fatalf("ParseTarget(%q) 失败: %v", tc.id, err)
		}
		if err := tgt.Validate(); err != nil {
			t.Fatalf("Validate(%q) 失败: %v", tc.id, err)
		}
		if tgt.OS != tc.osName || tgt.Arch != tc.arch || tgt.ObjFormat != tc.objFormat || tgt.SupportsStatic != tc.staticOK {
			t.Fatalf("目标 %q 元数据不匹配: %+v", tc.id, tgt)
		}
		if tgt.PointerBits != 64 || tgt.LongBits != 64 || tgt.SizeTBits != 64 || tgt.PtrDiffBits != 64 || tgt.CharBits != 8 || !tgt.LittleEndian {
			t.Fatalf("目标 %q LP64 参数异常: %+v", tc.id, tgt)
		}
	}

	if _, err := c11.ParseTarget("windows-x86_64"); err == nil {
		t.Fatalf("未支持目标 windows-x86_64 必须 Fail-Closed")
	}
}

func TestHostTargetMatchesRuntime(t *testing.T) {
	ht, err := c11.HostTarget()
	if err != nil {
		t.Fatalf("HostTarget() 失败: %v", err)
	}
	switch runtime.GOOS + "/" + runtime.GOARCH {
	case "linux/amd64":
		if ht.ID != "linux-x86_64-gnu" {
			t.Fatalf("期望 linux-x86_64-gnu，实际 %s", ht.ID)
		}
	case "darwin/amd64":
		if ht.ID != "macos-x86_64" {
			t.Fatalf("期望 macos-x86_64，实际 %s", ht.ID)
		}
	case "darwin/arm64":
		if ht.ID != "macos-arm64" {
			t.Fatalf("期望 macos-arm64，实际 %s", ht.ID)
		}
	}
}

func TestEmitterHeaderReflectsTarget(t *testing.T) {
	tt := tir.NewTypeTable()
	tI32 := tt.Int(true, 32, false, "i32")
	prog := &tir.Program{
		Types:       tt,
		OwnershipOK: true,
		DropOK:      true,
		Functions: []*tir.Function{{
			ID: 1, Name: "main", CallingConv: "WON", ReturnType: tI32, EntryBlock: 0, ExitBlock: 0,
			Blocks: []*tir.BasicBlock{{
				ID: 0, Label: "entry",
				Terminator: tir.Terminator{
					Kind:      tir.TermReturn,
					ReturnVal: &tir.Operand{Kind: tir.OperandConst, Type: tI32, Const: tir.Constant{Kind: tir.ConstInt, IntText: "0"}},
				},
			}},
		}},
	}

	for _, tgt := range []c11.Target{c11.TargetLinuxX86_64GNU(), c11.TargetMacOSX86_64(), c11.TargetMacOSARM64()} {
		code, err := c11.NewEmitter(tgt).Emit(prog)
		if err != nil {
			t.Fatalf("Emit(%s) 失败: %v", tgt.ID, err)
		}
		if !strings.Contains(code, tgt.Triple) {
			t.Fatalf("生成源码缺少目标三元组 %s", tgt.Triple)
		}
		if !strings.Contains(code, "_Static_assert(sizeof(void*) == 8 && sizeof(long) == 8 && sizeof(size_t) == 8 && sizeof(ptrdiff_t) == 8 && CHAR_BIT == 8") {
			t.Fatalf("生成源码缺少完整 LP64/CHAR_BIT 编译期断言")
		}
	}
}
