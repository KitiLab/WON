package module_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/checker"
	"github.com/KitiLab/WON/compiler/poc/internal/diagnostic"
	"github.com/KitiLab/WON/compiler/poc/internal/module"
)

func writeModFile(t *testing.T, path, content string) {
	t.Helper()
	if err := os.MkdirAll(filepath.Dir(path), 0755); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, []byte(content), 0644); err != nil {
		t.Fatal(err)
	}
}

func TestLoadProgramMultiFileAndPubVisibility(t *testing.T) {
	dir := t.TempDir()
	writeModFile(t, filepath.Join(dir, "math_ops.won"), `fn secret_bias() -> i32:
    return 10

pub fn add_biased(a: i32, b: i32) -> i32:
    return a + b + secret_bias()
`)
	writeModFile(t, filepath.Join(dir, "sub", "mod.won"), `pub fn triple(x: i32) -> i32:
    return x * 3
`)
	entry := filepath.Join(dir, "main.won")
	writeModFile(t, entry, `import math_ops as mo
from sub import triple

fn main() -> i32:
    let x = mo::add_biased(2, 3)
    return triple(x)
`)

	rep := diagnostic.NewReport()
	loaded, err := module.LoadProgram(entry, rep)
	if err != nil {
		t.Fatalf("LoadProgram 失败: %v", err)
	}
	if rep.HasErrors() {
		t.Fatalf("模块加载存在意外诊断: %+v", rep.Diagnostics)
	}
	if len(loaded.SourceFiles) != 3 {
		t.Fatalf("期望加载 3 个源文件，实际 %d", len(loaded.SourceFiles))
	}

	tp := checker.New(rep, nil).CheckProgram(loaded.Program)
	if rep.HasErrors() || !tp.CodegenSupported || !tp.OwnershipChecked {
		t.Fatalf("合并后程序语义校验失败: errs=%+v codegen=%v own=%v (%s)", rep.Diagnostics, tp.CodegenSupported, tp.OwnershipChecked, tp.UnsupportedReason)
	}
}

func TestLoadProgramFailClosedCases(t *testing.T) {
	t.Run("missing_module", func(t *testing.T) {
		dir := t.TempDir()
		entry := filepath.Join(dir, "main.won")
		writeModFile(t, entry, "import ghost\nfn main() -> i32:\n    return 0\n")
		rep := diagnostic.NewReport()
		_, _ = module.LoadProgram(entry, rep)
		if !hasDiagCode(rep, "WON-NAM-004") {
			t.Fatalf("期望 WON-NAM-004，实际: %+v", rep.Diagnostics)
		}
	})

	t.Run("private_symbol_denied", func(t *testing.T) {
		dir := t.TempDir()
		writeModFile(t, filepath.Join(dir, "priv.won"), "fn hidden() -> i32:\n    return 1\n")
		entry := filepath.Join(dir, "main.won")
		writeModFile(t, entry, "from priv import hidden\nfn main() -> i32:\n    return hidden()\n")
		rep := diagnostic.NewReport()
		_, _ = module.LoadProgram(entry, rep)
		if !hasDiagCode(rep, "WON-VIS-001") {
			t.Fatalf("期望 WON-VIS-001，实际: %+v", rep.Diagnostics)
		}
	})

	t.Run("cycle_detected", func(t *testing.T) {
		dir := t.TempDir()
		writeModFile(t, filepath.Join(dir, "a.won"), "import b\npub fn fa() -> i32:\n    return 1\n")
		writeModFile(t, filepath.Join(dir, "b.won"), "import a\npub fn fb() -> i32:\n    return 2\n")
		entry := filepath.Join(dir, "main.won")
		writeModFile(t, entry, "import a\nfn main() -> i32:\n    return a::fa()\n")
		rep := diagnostic.NewReport()
		_, _ = module.LoadProgram(entry, rep)
		if !hasDiagCode(rep, "WON-MOD-001") {
			t.Fatalf("期望 WON-MOD-001，实际: %+v", rep.Diagnostics)
		}
	})
}

func hasDiagCode(rep *diagnostic.Report, code string) bool {
	for _, d := range rep.Diagnostics {
		if d.Code == code {
			return true
		}
	}
	return false
}
