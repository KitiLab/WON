package main

import (
	"encoding/json"
	"os"
	"os/exec"
	"path/filepath"
	"testing"
)

func TestWonQueryJSONOutputAndDiagnostics(t *testing.T) {
	tmp := t.TempDir()
	woncBin := filepath.Join(tmp, "wonc")
	if out, err := exec.Command("go", "build", "-o", woncBin, ".").CombinedOutput(); err != nil {
		t.Fatalf("编译 wonc 失败: %v\n%s", err, string(out))
	}

	src := filepath.Join(tmp, "q.won")
	if err := os.WriteFile(src, []byte(`pub fn add(a: i32, b: i32) -> i32:
    return a + b

fn main() -> i32:
    return add(1, 2)
`), 0644); err != nil {
		t.Fatal(err)
	}

	out, err := exec.Command(woncBin, "query", "--format=json", src).Output()
	if err != nil {
		t.Fatalf("wonc query 失败: %v", err)
	}
	var resp queryResponse
	if err := json.Unmarshal(out, &resp); err != nil {
		t.Fatalf("解析 query JSON 失败: %v\n%s", err, string(out))
	}
	if resp.SchemaVersion != "1.0" || !resp.OwnershipChecked || !resp.DropElaborated || !resp.CodegenSupported {
		t.Fatalf("query 元数据异常: %+v", resp)
	}
	foundAdd := false
	for _, s := range resp.Symbols {
		if s.Name == "add" && s.IsPub {
			foundAdd = true
		}
	}
	if !foundAdd {
		t.Fatalf("query 符号表未包含 pub fn add: %+v", resp.Symbols)
	}
}
