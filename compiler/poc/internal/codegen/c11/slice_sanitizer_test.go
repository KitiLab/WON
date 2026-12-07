package c11_test

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"testing"
)

// sanitizerFlags 是 ASan + UBSan 净化器构建标志。
//
// 净化器构建同样保持严格 ISO C11（-std=c11 -pedantic-errors -Wall -Wextra -Werror），
// 以确保净化器验证覆盖的正是生产代码路径。
var sanitizerFlags = []string{
	"-fsanitize=address,undefined",
	"-fno-omit-frame-pointer",
	"-g",
}

// envSanitizerLibDir 环境变量：指向一个包含 libasan.so / libubsan.so 链接脚本的目录。
//
// 某些发行版把编译器运行库安装在非默认链接搜索路径之外（此时 GCC 的 libasan.so
// 链接脚本内嵌的是无法解析的绝对路径）。设置该变量可为净化器构建补充 -L 搜索路径，
// 使该环境同样能够真正执行 ASan/UBSan 验证，而不是被跳过。
const envSanitizerLibDir = "WON_SANITIZER_LIB_DIR"

// sanitizerExtraFlags 返回当前环境下净化器构建所需的附加标志。
func sanitizerExtraFlags() []string {
	if dir := os.Getenv(envSanitizerLibDir); dir != "" {
		return []string{"-L" + dir}
	}
	return nil
}

// sanitizerEnv 构造 ASan/UBSan 的运行期环境。
//
// abort_on_error=1 使净化器检出问题时以 SIGABRT 异常终止（而非静默以退出码 1 结束），
// detect_leaks=1 打开泄漏检测，halt_on_error=1 使 UBSan 在首个未定义行为处立即终止。
func sanitizerEnv() []string {
	env := os.Environ()
	// Darwin/Apple Clang 的 ASan 不支持 detect_leaks=1（LeakSanitizer）；Linux CI 保持强制开启。
	asanOpts := "ASAN_OPTIONS=detect_leaks=1:abort_on_error=1:halt_on_error=1"
	if runtime.GOOS == "darwin" {
		asanOpts = "ASAN_OPTIONS=abort_on_error=1:halt_on_error=1"
	}
	env = append(env,
		asanOpts,
		"UBSAN_OPTIONS=print_stacktrace=1:halt_on_error=1",
	)
	return env
}

// reportSanitizerUnavailable 报告某个编译器的 ASan/UBSan 验证无法执行。
//
// 在 CI 的必需验证环境（WON_REQUIRE_SANITIZERS=1）中这是硬失败；
// 在本地开发环境中这是显式跳过，并明确声明「本次未执行该编译器的净化器验证」，
// 绝不把「工具不可用」当作「净化器验证通过」。
func reportSanitizerUnavailable(t *testing.T, cc string, format string, args ...interface{}) {
	t.Helper()
	msg := fmt.Sprintf(format, args...)
	if os.Getenv(envRequireSanitizers) == "1" {
		t.Fatalf("必需的 ASan/UBSan 净化器验证无法执行: %s", msg)
	}
	t.Skipf("未执行 %s ASan/UBSan 净化器验证（本次不得视为净化器验证通过）: %s", cc, msg)
}

// probeSanitizerToolchain 用一个最小 C 程序确认该编译器的 ASan/UBSan 运行库确实可用。
//
// 返回错误表示该编译器的净化器验证无法执行：既涵盖编译器本身缺失，
// 也涵盖编译器存在但净化器运行库（libasan / libubsan）缺失的情形。
func probeSanitizerToolchain(t *testing.T, tc cToolchain) error {
	t.Helper()
	dir := t.TempDir()
	src := filepath.Join(dir, "probe.c")
	bin := filepath.Join(dir, "probe")
	if err := os.WriteFile(src, []byte("int main(void) { return 0; }\n"), 0o600); err != nil {
		t.Fatalf("写入净化器探针源码失败: %v", err)
	}
	args := append([]string{"-std=c11"}, sanitizerFlags...)
	args = append(args, sanitizerExtraFlags()...)
	args = append(args, src, "-o", bin)
	if out, err := exec.Command(tc.path, args...).CombinedOutput(); err != nil {
		return fmt.Errorf("%s ASan/UBSan 构建失败（编译器缺失或净化器运行库缺失）: %w\n%s",
			tc.name, err, string(out))
	}
	if out, err := exec.Command(bin).CombinedOutput(); err != nil {
		return fmt.Errorf("%s ASan/UBSan 探针运行失败: %w\n%s", tc.name, err, string(out))
	}
	return nil
}

// TestC11SliceSanitizerGCC 以 GCC 的 ASan + UBSan 独立验证只读动态切片的原生执行语料。
//
// 该套件与 Clang 套件完全独立：GCC 的净化器验证结果不得由 Clang 顶替，
// 反之亦然。若 GCC 编译器或其净化器运行库不可用，本地环境显式跳过并声明未执行；
// 在 CI 必需验证环境中（WON_REQUIRE_SANITIZERS=1）则是硬失败。
func TestC11SliceSanitizerGCC(t *testing.T) {
	runSliceSanitizerSuite(t, "gcc")
}

// TestC11SliceSanitizerClang 以 Clang 的 ASan + UBSan 独立验证只读动态切片的原生执行语料。
//
// 该套件与 GCC 套件完全独立。若 Clang 编译器或其净化器运行库不可用，
// 本地环境显式跳过并声明未执行；在 CI 必需验证环境中则是硬失败。
func TestC11SliceSanitizerClang(t *testing.T) {
	runSliceSanitizerSuite(t, "clang")
}

// runSliceSanitizerSuite 在指定编译器的 ASan + UBSan 下执行全部切片原生执行语料，
// 并校验 stdout、退出状态以及「无净化器诊断输出」。
func runSliceSanitizerSuite(t *testing.T, cc string) {
	t.Helper()

	tool, ok := lookupCToolchain(cc)
	if !ok {
		reportSanitizerUnavailable(t, cc, "本地环境缺少 %s 编译器", cc)
		return
	}
	if err := probeSanitizerToolchain(t, tool); err != nil {
		reportSanitizerUnavailable(t, cc, "%v", err)
		return
	}
	t.Logf("净化器验证编译器: %s — %s", tool.name, tool.ver)

	buildFlags := append(append([]string{}, sanitizerFlags...), sanitizerExtraFlags()...)

	for _, tc := range sliceExecCases {
		t.Run(tc.name, func(t *testing.T) {
			cCode := emitSliceC(t, tc.src)
			bin := compileStrictC11(t, tool, cCode, buildFlags, "slice_san_"+cc)
			out := runNativeBinary(tool.name, bin, sanitizerEnv())
			if out.startErr != nil {
				t.Fatalf("%s ASan/UBSan 二进制启动失败: %v", tool.name, out.startErr)
			}
			if out.signaled {
				t.Fatalf("%s ASan/UBSan 运行被信号 %v 终止（净化器检出内存错误或未定义行为）\nstdout:\n%s\nstderr:\n%s",
					tool.name, out.signal, out.stdout, out.stderr)
			}
			if out.exitCode != tc.wantExit {
				t.Fatalf("%s ASan/UBSan 退出码与预期不符: 期望 %d，实际 %d\nstdout:\n%s\nstderr:\n%s",
					tool.name, tc.wantExit, out.exitCode, out.stdout, out.stderr)
			}
			if out.stdout != tc.wantStdout {
				t.Fatalf("%s ASan/UBSan stdout 与预期不符:\n期望=%q\n实际=%q", tool.name, tc.wantStdout, out.stdout)
			}
			if out.stderr != "" {
				t.Fatalf("%s ASan/UBSan 运行不应产生 stderr 输出，实际=%q", tool.name, out.stderr)
			}
		})
	}

	// 运行期越界失败在净化器下必须保持同一诊断文本与同一 SIGABRT 终止方式，
	// 证明净化器运行时不会吞掉既有的边界检查失败机制。
	for _, tc := range sliceBoundsFailureCases {
		t.Run(tc.name, func(t *testing.T) {
			cCode := emitSliceC(t, tc.src)
			bin := compileStrictC11(t, tool, cCode, buildFlags, "slice_san_oob_"+cc)
			out := runNativeBinary(tool.name, bin, sanitizerEnv())
			expectAbortTermination(t, out, tc.wantStderr)
		})
	}
}

// TestC11SliceSanitizerSuiteIndependence 断言 GCC 与 Clang 的净化器套件是彼此独立的测试，
// 且两者都被实际执行——即「某一套件因工具不可用而跳过」不得被记为净化器验证通过。
//
// 该测试在 CI 必需验证环境（WON_REQUIRE_SANITIZERS=1）中要求两套净化器验证全部完成。
func TestC11SliceSanitizerSuiteIndependence(t *testing.T) {
	if os.Getenv(envRequireSanitizers) != "1" {
		t.Skip("仅在 CI 必需验证环境（WON_REQUIRE_SANITIZERS=1）中强制校验两套净化器验证均已执行")
	}
	for _, cc := range []string{"gcc", "clang"} {
		tool, ok := lookupCToolchain(cc)
		if !ok {
			t.Fatalf("必需的净化器验证环境缺少 %s 编译器", cc)
		}
		if err := probeSanitizerToolchain(t, tool); err != nil {
			t.Fatalf("必需的净化器验证无法执行: %v", err)
		}
		t.Logf("已确认可执行 ASan/UBSan 净化器验证: %s — %s", tool.name, tool.ver)
	}
}
