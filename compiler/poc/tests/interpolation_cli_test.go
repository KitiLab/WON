package tests

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

// TestInterpolationEndToEndAndGating 验证字符串插值在 wonc build 生产链路中的端到端原生执行、
// 全标量/字符串类型覆盖、以及不支持类型的 Fail-Closed 拒止 (WON-GEN-002)。
func TestInterpolationEndToEndAndGating(t *testing.T) {
	tmpDir := t.TempDir()
	woncBin := filepath.Join(tmpDir, "wonc")
	buildCmd := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc")
	if out, err := buildCmd.CombinedOutput(); err != nil {
		t.Fatalf("编译临时 wonc 失败: %v\n%s", err, string(out))
	}

	// 1. 正向端到端测试：覆盖 &str、owned String、char、bool、全宽度整数与浮点数
	validSrc := `
struct Dummy:
    val: i32

fn main() -> i32:
    let s_view = "world"
    let s_owned = String::from("WON")
    let ch = 'Z'
    let b_true = true
    let b_false = false
    let i_neg: i32 = -42
    let u_val: u64 = 18446744073709551615u64
    let u_sz: usize = 1024
    let f_val: f64 = 3.14159

    let formatted = "Hello {s_view}! Lang={s_owned} ch={ch} b1={b_true} b2={b_false} i={i_neg} u={u_val} sz={u_sz} f={f_val}"
    println(formatted)
    return 0
`
	validFile := filepath.Join(tmpDir, "valid_interp.won")
	if err := os.WriteFile(validFile, []byte(validSrc), 0644); err != nil {
		t.Fatal(err)
	}

	// wonc check 必须无诊断报错
	checkOut, err := exec.Command(woncBin, "check", validFile).CombinedOutput()
	if err != nil {
		t.Fatalf("wonc check valid_interp 失败: %v\n%s", err, string(checkOut))
	}
	if !strings.Contains(string(checkOut), "No diagnostics reported.") {
		t.Fatalf("wonc check 应成功，实际输出:\n%s", string(checkOut))
	}

	// wonc build 生成原生二进制并执行
	nativeBin := filepath.Join(tmpDir, "valid_interp_bin")
	buildNativeCmd := exec.Command(woncBin, "build", "-o", nativeBin, validFile)
	if out, err := buildNativeCmd.CombinedOutput(); err != nil {
		t.Fatalf("wonc build valid_interp 失败: %v\n%s", err, string(out))
	}

	runOut, err := exec.Command(nativeBin).CombinedOutput()
	if err != nil {
		t.Fatalf("运行原生插值测试二进制失败: %v\n输出:\n%s", err, string(runOut))
	}

	wantOut := "Hello world! Lang=WON ch=Z b1=true b2=false i=-42 u=18446744073709551615 sz=1024 f=3.14159\n"
	if string(runOut) != wantOut {
		t.Fatalf("插值输出不匹配:\n期望: %q\n实际: %q", wantOut, string(runOut))
	}

	// 2. 负向测试：插值不支持的结构体类型，必须在 C11 后端能力验证中被 Fail-Closed 拒止 (WON-GEN-002)
	invalidSrc := `
struct Point:
    x: i32
    y: i32

fn main() -> i32:
    let pt = Point { x: 1, y: 2 }
    let bad = "Point is {pt}"
    println(bad)
    return 0
`
	invalidFile := filepath.Join(tmpDir, "invalid_interp.won")
	if err := os.WriteFile(invalidFile, []byte(invalidSrc), 0644); err != nil {
		t.Fatal(err)
	}

	badBuildCmd := exec.Command(woncBin, "build", "-o", filepath.Join(tmpDir, "bad_bin"), invalidFile)
	badOut, err := badBuildCmd.CombinedOutput()
	if err == nil {
		t.Fatalf("编译包含不支持插值类型的源码应当失败，但成功退出了: %s", string(badOut))
	}
	if !strings.Contains(string(badOut), "WON-GEN-002") {
		t.Fatalf("期望得到 WON-GEN-002 阻断诊断，实际输出:\n%s", string(badOut))
	}
}
