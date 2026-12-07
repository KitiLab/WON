package cache_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/cache"
)

func TestCacheKeyInvalidationAndAtomicRoundTrip(t *testing.T) {
	in1 := cache.KeyInput{
		TargetID:   "macos-x86_64",
		CompilerID: "clang-21",
		SDKRoot:    "/SDK",
		FileHashes: map[string]string{"main.won": "abc"},
		OptLevel:   "-O3",
	}
	inTargetChanged := in1
	inTargetChanged.TargetID = "linux-x86_64-gnu"

	inFileChanged := in1
	inFileChanged.FileHashes = map[string]string{"main.won": "def"}

	k1 := cache.ComputeKey(in1)
	if k1 == cache.ComputeKey(inTargetChanged) {
		t.Fatalf("切换 Target 必须使缓存键失效")
	}
	if k1 == cache.ComputeKey(inFileChanged) {
		t.Fatalf("修改源文件哈希必须使缓存键失效")
	}

	tmp := t.TempDir()
	cacheDir := filepath.Join(tmp, "cache")
	srcBin := filepath.Join(tmp, "orig.bin")
	if err := os.WriteFile(srcBin, []byte("FAKE_MACHO_BIN"), 0755); err != nil {
		t.Fatal(err)
	}

	if err := cache.Store(cacheDir, k1, in1.TargetID, srcBin, "int main(void){return 0;}\n"); err != nil {
		t.Fatalf("cache.Store 失败: %v", err)
	}

	restoredBin := filepath.Join(tmp, "restored.bin")
	restoredC := filepath.Join(tmp, "restored.won.c")
	hit, err := cache.Lookup(cacheDir, k1, restoredBin, restoredC, true)
	if err != nil || !hit {
		t.Fatalf("cache.Lookup 期望命中，实际 hit=%v err=%v", hit, err)
	}
	gotBin, err := os.ReadFile(restoredBin)
	if err != nil || string(gotBin) != "FAKE_MACHO_BIN" {
		t.Fatalf("恢复产物内容不匹配: %q err=%v", string(gotBin), err)
	}

	// 破坏缓存二进制完整性后必须 Fail-Closed 未命中
	if err := os.WriteFile(filepath.Join(cacheDir, k1+".bin"), []byte("TAMPERED"), 0755); err != nil {
		t.Fatal(err)
	}
	hitAfterTamper, err := cache.Lookup(cacheDir, k1, restoredBin, restoredC, true)
	if err != nil || hitAfterTamper {
		t.Fatalf("篡改缓存产物后必须未命中，实际 hit=%v err=%v", hitAfterTamper, err)
	}
}
