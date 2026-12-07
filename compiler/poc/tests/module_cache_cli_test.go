package tests

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

func TestMultiFileModuleAndIncrementalCacheCLI(t *testing.T) {
	tmp := t.TempDir()
	cacheDir := filepath.Join(tmp, "won-cache")
	woncBin := filepath.Join(tmp, "wonc")

	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译 wonc 失败: %v\n%s", err, string(out))
	}

	modPath := filepath.Join(tmp, "ops.won")
	entryPath := filepath.Join(tmp, "app.won")
	outBin := filepath.Join(tmp, "app")

	if err := os.WriteFile(modPath, []byte(`pub fn compute(x: i32) -> i32:
    return x * 2 + 1
`), 0644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(entryPath, []byte(`import ops
fn main() -> i32:
    let v = ops::compute(20)
    println("OUT:", v)
    return 0
`), 0644); err != nil {
		t.Fatal(err)
	}

	env := append(os.Environ(), "WON_CACHE_DIR="+cacheDir)

	// 1. 首次冷构建
	cmd1 := exec.Command(woncBin, "build", "-o", outBin, entryPath)
	cmd1.Env = env
	out1, err := cmd1.CombinedOutput()
	if err != nil {
		t.Fatalf("首次构建失败: %v\n%s", err, string(out1))
	}
	if strings.Contains(string(out1), "命中增量构建缓存") {
		t.Fatalf("首次冷构建不应命中缓存: %s", string(out1))
	}
	run1, err := exec.Command(outBin).CombinedOutput()
	if err != nil || !strings.Contains(string(run1), "OUT:41") {
		t.Fatalf("首次运行输出异常: err=%v out=%q", err, string(run1))
	}

	// 2. 二次无变更构建必须命中缓存
	cmd2 := exec.Command(woncBin, "build", "-o", outBin, entryPath)
	cmd2.Env = env
	out2, err := cmd2.CombinedOutput()
	if err != nil {
		t.Fatalf("二次构建失败: %v\n%s", err, string(out2))
	}
	if !strings.Contains(string(out2), "命中增量构建缓存") {
		t.Fatalf("二次无变更构建未命中缓存: %s", string(out2))
	}

	// 3. 修改被导入模块后必须失效重编并输出新值
	if err := os.WriteFile(modPath, []byte(`pub fn compute(x: i32) -> i32:
    return x * 3 + 2
`), 0644); err != nil {
		t.Fatal(err)
	}
	cmd3 := exec.Command(woncBin, "build", "-o", outBin, entryPath)
	cmd3.Env = env
	out3, err := cmd3.CombinedOutput()
	if err != nil {
		t.Fatalf("修改模块后重编失败: %v\n%s", err, string(out3))
	}
	if strings.Contains(string(out3), "命中增量构建缓存") {
		t.Fatalf("修改模块后缓存未失效: %s", string(out3))
	}
	run3, err := exec.Command(outBin).CombinedOutput()
	if err != nil || !strings.Contains(string(run3), "OUT:62") {
		t.Fatalf("重编后运行输出异常: err=%v out=%q", err, string(run3))
	}
}
