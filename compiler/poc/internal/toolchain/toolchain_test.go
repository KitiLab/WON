package toolchain_test

import (
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"

	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
	"github.com/KitiLab/WON/compiler/poc/internal/toolchain"
)

func TestDiscoverToolchainHostAndRejectStaticOnDarwin(t *testing.T) {
	ht, err := c11.HostTarget()
	if err != nil {
		t.Fatalf("HostTarget() 失败: %v", err)
	}

	dt, err := toolchain.DiscoverToolchain(ht, "")
	if err != nil {
		t.Fatalf("DiscoverToolchain(%s) 失败: %v", ht.ID, err)
	}
	if dt.Path == "" {
		t.Fatalf("期望返回非空编译器路径")
	}

	if runtime.GOOS == "darwin" {
		if dt.SDKRoot == "" {
			t.Fatalf("macOS 目标必须探测到有效 SDKRoot")
		}
		if !dt.IsAppleClang {
			t.Fatalf("macOS 默认 clang 应识别为 Apple Clang，实际版本: %s", dt.Version)
		}
		if _, err := toolchain.DiscoverToolchain(ht, "gcc"); err == nil {
			t.Fatalf("macOS 上指定 gcc 若指向 Apple Clang 必须 Fail-Closed 拒绝")
		}
	}

	// 验证 macOS 目标拒绝 -static
	tmpDir := t.TempDir()
	cSrc := filepath.Join(tmpDir, "min.c")
	if err := os.WriteFile(cSrc, []byte("int main(void) { return 0; }\n"), 0644); err != nil {
		t.Fatal(err)
	}
	if _, err := toolchain.CompileNative(toolchain.Options{
		Target:     c11.TargetMacOSX86_64(),
		SourcePath: cSrc,
		OutputPath: filepath.Join(tmpDir, "min"),
		Static:     true,
	}); err == nil {
		t.Fatalf("Darwin 目标启用 Static=true 必须 Fail-Closed 拒绝")
	}
}

func TestCompileNativeHostExecutableAndVerifyBinaryFormat(t *testing.T) {
	ht, err := c11.HostTarget()
	if err != nil {
		t.Fatalf("HostTarget() 失败: %v", err)
	}

	tmpDir := t.TempDir()
	cSrc := filepath.Join(tmpDir, "hello.c")
	outBin := filepath.Join(tmpDir, "hello")
	src := `#include <stdio.h>
int main(void) {
    printf("WON_NATIVE_OK:%s\n", "` + ht.ID + `");
    return 0;
}
`
	if err := os.WriteFile(cSrc, []byte(src), 0644); err != nil {
		t.Fatal(err)
	}

	if _, err := toolchain.CompileNative(toolchain.Options{
		Target:     ht,
		SourcePath: cSrc,
		OutputPath: outBin,
	}); err != nil {
		t.Fatalf("CompileNative(%s) 失败: %v", ht.ID, err)
	}

	runOut, err := exec.Command(outBin).CombinedOutput()
	if err != nil {
		t.Fatalf("运行原生产物失败: %v\n%s", err, string(runOut))
	}
	if !strings.Contains(string(runOut), "WON_NATIVE_OK:"+ht.ID) {
		t.Fatalf("原生产物输出不符合预期: %q", string(runOut))
	}

	if fileCmd, err := exec.LookPath("file"); err == nil {
		fileOut, err := exec.Command(fileCmd, outBin).CombinedOutput()
		if err != nil {
			t.Fatalf("file 检查失败: %v", err)
		}
		desc := string(fileOut)
		switch ht.ID {
		case "macos-x86_64":
			if !strings.Contains(desc, "Mach-O 64-bit executable x86_64") {
				t.Fatalf("期望 Mach-O x86_64，实际: %s", desc)
			}
		case "macos-arm64":
			if !strings.Contains(desc, "Mach-O 64-bit executable arm64") {
				t.Fatalf("期望 Mach-O arm64，实际: %s", desc)
			}
		case "linux-x86_64-gnu":
			if !strings.Contains(desc, "ELF 64-bit") || !strings.Contains(desc, "x86-64") {
				t.Fatalf("期望 ELF64 x86-64，实际: %s", desc)
			}
		}
	}

	if runtime.GOOS == "darwin" {
		otoolOut, err := exec.Command("otool", "-L", outBin).CombinedOutput()
		if err != nil {
			t.Fatalf("otool -L 失败: %v", err)
		}
		if !strings.Contains(string(otoolOut), "libSystem") {
			t.Fatalf("macOS 原生二进制未链接 libSystem: %s", string(otoolOut))
		}
	}
}
