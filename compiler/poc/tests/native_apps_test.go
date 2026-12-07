package tests

import (
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

func TestPhase2ThreeNativeApplications(t *testing.T) {
	tmp := t.TempDir()
	woncBin := filepath.Join(tmp, "wonc")
	if out, err := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc").CombinedOutput(); err != nil {
		t.Fatalf("编译 wonc 失败: %v\n%s", err, string(out))
	}

	cases := []struct {
		name      string
		entry     string
		wantMatch string
	}{
		{
			name:      "multi_module_generics_slice_app",
			entry:     "../../../examples/phase2_apps/multi_mod_app/main.won",
			wantMatch: "APP1:APP1_OK10075",
		},
		{
			name:      "zlib_compression_app",
			entry:     "../../../examples/zlib_compression.won",
			wantMatch: "Zlib round-trip verification: PASS",
		},
		{
			name:      "sqlite3_ffi_app",
			entry:     "../../../examples/phase2_apps/sqlite_app/main.won",
			wantMatch: "APP3_SQLITE_OK",
		},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			outBin := filepath.Join(tmp, tc.name)
			buildOut, err := exec.Command(woncBin, "build", "--no-cache", "-o", outBin, tc.entry).CombinedOutput()
			if err != nil {
				t.Fatalf("wonc build %s 失败: %v\n%s", tc.entry, err, string(buildOut))
			}
			runOut, err := exec.Command(outBin).CombinedOutput()
			if err != nil {
				t.Fatalf("运行原生产物 %s 失败: %v\n%s", tc.name, err, string(runOut))
			}
			if !strings.Contains(string(runOut), tc.wantMatch) {
				t.Fatalf("%s 输出未包含 %q:\n%s", tc.name, tc.wantMatch, string(runOut))
			}
		})
	}
}
