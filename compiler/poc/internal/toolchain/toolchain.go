// Package toolchain 封装多目标原生 C 编译器发现、SDK 探测与链接器调用。
package toolchain

import (
	"bytes"
	"fmt"
	"os"
	"os/exec"
	"strings"

	"github.com/KitiLab/WON/compiler/poc/internal/codegen/c11"
)

// DiscoveredToolchain 记录经过实测校验的目标 C 编译器与系统 SDK 信息。
type DiscoveredToolchain struct {
	Target       c11.Target
	Driver       string // 编译器名称: gcc | clang | cc_override
	Path         string // 可执行文件绝对路径
	Version      string // --version 首行
	Machine      string // -dumpmachine 输出
	SDKRoot      string // macOS xcrun --show-sdk-path 路径（Linux 为空）
	IsAppleClang bool
}

// DiscoverToolchain 根据目标平台配置发现并校验原生 C 编译器与 SDK。
func DiscoverToolchain(target c11.Target, ccOverride string) (*DiscoveredToolchain, error) {
	if err := target.Validate(); err != nil {
		return nil, err
	}

	cc := strings.TrimSpace(ccOverride)
	if cc == "" {
		cc = strings.TrimSpace(os.Getenv("CC"))
	}
	if cc == "" {
		cc = target.DefaultCC
	}

	path, err := exec.LookPath(cc)
	if err != nil {
		return nil, fmt.Errorf("未找到目标 %s 所需的 C 编译器 %q: %w", target.ID, cc, err)
	}

	verOut, _ := exec.Command(path, "--version").CombinedOutput()
	verLine := strings.TrimSpace(strings.SplitN(string(verOut), "\n", 2)[0])
	isAppleClang := strings.Contains(strings.ToLower(verLine), "apple clang")

	if target.OS == "darwin" && strings.EqualFold(cc, "gcc") && isAppleClang {
		return nil, fmt.Errorf("macOS 目标 %s 不能将 Apple Clang (%s) 伪装为 GNU GCC；请使用 clang", target.ID, verLine)
	}

	machOut, _ := exec.Command(path, "-dumpmachine").CombinedOutput()
	machine := strings.TrimSpace(string(machOut))

	dt := &DiscoveredToolchain{
		Target:       target,
		Driver:       cc,
		Path:         path,
		Version:      verLine,
		Machine:      machine,
		IsAppleClang: isAppleClang,
	}

	if target.OS == "darwin" {
		if sdkOut, sdkErr := exec.Command("xcrun", "--show-sdk-path").Output(); sdkErr == nil {
			dt.SDKRoot = strings.TrimSpace(string(sdkOut))
		}
		if dt.SDKRoot == "" {
			return nil, fmt.Errorf("macOS 目标 %s 需要 Xcode Command Line Tools SDK (xcrun --show-sdk-path 返回空)", target.ID)
		}
	}

	return dt, nil
}

// Options 编译参数选项
type Options struct {
	Target       c11.Target // 目标平台配置（空值时默认选择 HostTarget）
	CompilerPath string     // gcc 或 clang 路径（可选，空时自动探测）
	SDKRoot      string     // macOS SDK 根路径（可选，空时自动探测）
	SourcePath   string     // 输入的 C 源码路径
	OutputPath   string     // 输出的原生可执行文件路径
	Static       bool       // 是否启用静态链接 (-static)
	OptLevel     string     // 优化级别，如 "-O3"
	ExtraCFlags  []string   // 附加编译选项
	ExtraLibs    []string   // 附加链接库，如 "-lz"
}

// CompileNative 调用原生编译器将 C 源码编译链接为目标机器码可执行文件。
func CompileNative(opts Options) (string, error) {
	target := opts.Target
	if target.OS == "" && target.Arch == "" {
		ht, err := c11.HostTarget()
		if err != nil {
			return "", err
		}
		target = ht
	}
	if err := target.Validate(); err != nil {
		return "", err
	}

	if opts.Static && !target.SupportsStatic {
		return "", fmt.Errorf("目标平台 %s (%s) 不支持完全静态链接 (-static)；Darwin 系统库依赖 dyld 共享缓存与系统动态库", target.ID, target.ObjFormat)
	}

	compiler := opts.CompilerPath
	sdkRoot := opts.SDKRoot
	if compiler == "" || (target.OS == "darwin" && sdkRoot == "") {
		dt, err := DiscoverToolchain(target, compiler)
		if err != nil {
			return "", err
		}
		compiler = dt.Path
		if sdkRoot == "" {
			sdkRoot = dt.SDKRoot
		}
	}

	optLevel := opts.OptLevel
	if optLevel == "" {
		optLevel = "-O3"
	}

	args := []string{
		"-std=c11",
		optLevel,
	}
	if target.ClangTarget != "" && (target.OS == "darwin" || strings.Contains(strings.ToLower(compiler), "clang")) {
		args = append(args, "-target", target.ClangTarget)
	}
	if target.OS == "darwin" {
		if sdkRoot != "" {
			args = append(args, "-isysroot", sdkRoot)
		}
		if target.MinOSVersion != "" {
			args = append(args, "-mmacosx-version-min="+target.MinOSVersion)
		}
	}

	args = append(args, opts.SourcePath, "-o", opts.OutputPath)
	if opts.Static {
		args = append(args, "-static")
	}
	args = append(args, opts.ExtraCFlags...)
	args = append(args, opts.ExtraLibs...)

	cmd := exec.Command(compiler, args...)
	var stdout, stderr bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = &stderr

	err := cmd.Run()
	outputLog := fmt.Sprintf("Command: %s %v\nStdout: %s\nStderr: %s",
		compiler, args, stdout.String(), stderr.String())

	if err != nil {
		return outputLog, fmt.Errorf("原生编译器退出错误 (%w): %s", err, stderr.String())
	}

	return outputLog, nil
}
