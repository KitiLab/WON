// Package c11 实现 WON 编译器 Phase 2 的纯 TIR 驱动严格 ISO C11 多目标后端。
// 该包严格仅依赖 Go 标准库与 internal/tir，绝不访问 AST、符号表或前端类型上下文 (ADR-009)。
package c11

import (
	"fmt"
	"runtime"
	"strings"
)

// Target 描述 C11 后端面向的目标主机 ABI、工具链与对象格式参数。
type Target struct {
	ID             string // 规范 WON 目标标识: linux-x86_64-gnu | macos-x86_64 | macos-arm64
	OS             string // 操作系统: linux | darwin
	Arch           string // 架构: x86_64 | arm64
	Triple         string // 规范编译器三元组
	ClangTarget    string // 传递给 clang -target 的目标三元组
	ObjFormat      string // 对象/可执行文件格式: ELF64 | Mach-O
	DefaultCC      string // 默认 C 编译器驱动: gcc | clang
	MinOSVersion   string // macOS 最低部署目标版本 (如 "15.0")
	PointerBits    int
	LongBits       int
	SizeTBits      int
	PtrDiffBits    int
	CharBits       int
	LittleEndian   bool
	SupportsStatic bool
}

// TargetLinuxX86_64GNU 返回 Linux x86_64 glibc LP64 目标配置。
func TargetLinuxX86_64GNU() Target {
	return Target{
		ID:             "linux-x86_64-gnu",
		OS:             "linux",
		Arch:           "x86_64",
		Triple:         "x86_64-unknown-linux-gnu",
		ClangTarget:    "x86_64-unknown-linux-gnu",
		ObjFormat:      "ELF64",
		DefaultCC:      "gcc",
		PointerBits:    64,
		LongBits:       64,
		SizeTBits:      64,
		PtrDiffBits:    64,
		CharBits:       8,
		LittleEndian:   true,
		SupportsStatic: true,
	}
}

// TargetMacOSX86_64 返回 macOS Intel x86_64 Darwin LP64 目标配置。
func TargetMacOSX86_64() Target {
	return Target{
		ID:             "macos-x86_64",
		OS:             "darwin",
		Arch:           "x86_64",
		Triple:         "x86_64-apple-darwin",
		ClangTarget:    "x86_64-apple-darwin",
		ObjFormat:      "Mach-O",
		DefaultCC:      "clang",
		MinOSVersion:   "15.0",
		PointerBits:    64,
		LongBits:       64,
		SizeTBits:      64,
		PtrDiffBits:    64,
		CharBits:       8,
		LittleEndian:   true,
		SupportsStatic: false,
	}
}

// TargetMacOSARM64 返回 macOS Apple Silicon ARM64 Darwin LP64 目标配置。
func TargetMacOSARM64() Target {
	return Target{
		ID:             "macos-arm64",
		OS:             "darwin",
		Arch:           "arm64",
		Triple:         "aarch64-apple-darwin",
		ClangTarget:    "arm64-apple-darwin",
		ObjFormat:      "Mach-O",
		DefaultCC:      "clang",
		MinOSVersion:   "15.0",
		PointerBits:    64,
		LongBits:       64,
		SizeTBits:      64,
		PtrDiffBits:    64,
		CharBits:       8,
		LittleEndian:   true,
		SupportsStatic: false,
	}
}

// DefaultLinuxX86_64 保留既有接口别名，返回 Linux x86_64 glibc LP64 目标配置。
func DefaultLinuxX86_64() Target {
	return TargetLinuxX86_64GNU()
}

// HostTarget 根据当前 Go 运行时宿主机选择对应的受支持原生 WON 目标配置。
func HostTarget() (Target, error) {
	switch runtime.GOOS + "/" + runtime.GOARCH {
	case "linux/amd64":
		return TargetLinuxX86_64GNU(), nil
	case "darwin/amd64":
		return TargetMacOSX86_64(), nil
	case "darwin/arm64":
		return TargetMacOSARM64(), nil
	default:
		return Target{}, &CapabilityError{
			Code:        "WON-GEN-002",
			Message:     fmt.Sprintf("当前宿主机平台 %s/%s 暂不在 Phase 2 受支持原生目标矩阵中", runtime.GOOS, runtime.GOARCH),
			Explanation: "Phase 2 支持原生目标为 linux-x86_64-gnu、macos-x86_64 与 macos-arm64。",
		}
	}
}

// ParseTarget 将规范 WON 目标标识或常见三元组解析为受支持的 Target。
func ParseTarget(spec string) (Target, error) {
	norm := strings.ToLower(strings.TrimSpace(spec))
	switch norm {
	case "", "native", "host":
		return HostTarget()
	case "linux-x86_64-gnu", "x86_64-unknown-linux-gnu", "x86_64-redhat-linux-gnu", "x86_64-linux-gnu":
		return TargetLinuxX86_64GNU(), nil
	case "macos-x86_64", "x86_64-apple-darwin", "darwin-amd64", "darwin/amd64":
		return TargetMacOSX86_64(), nil
	case "macos-arm64", "aarch64-apple-darwin", "arm64-apple-darwin", "darwin-arm64", "darwin/arm64":
		return TargetMacOSARM64(), nil
	default:
		return Target{}, &CapabilityError{
			Code:        "WON-GEN-002",
			Message:     fmt.Sprintf("不支持的目标平台配置 %q", spec),
			Explanation: "受支持目标为 linux-x86_64-gnu、macos-x86_64 与 macos-arm64。",
		}
	}
}

// withDefaults 对未显式填充的兼容结构体字段补齐对应目标默认值。
func (t Target) withDefaults() Target {
	if t.ID == "" && t.OS == "" && t.Arch == "" {
		return TargetLinuxX86_64GNU()
	}
	if t.OS == "linux" && (t.Arch == "" || t.Arch == "x86_64") {
		base := TargetLinuxX86_64GNU()
		if t.PointerBits != 0 {
			base.PointerBits = t.PointerBits
		}
		if t.LongBits != 0 {
			base.LongBits = t.LongBits
		}
		return base
	}
	if t.OS == "darwin" && t.Arch == "x86_64" {
		base := TargetMacOSX86_64()
		if t.MinOSVersion != "" {
			base.MinOSVersion = t.MinOSVersion
		}
		if t.PointerBits != 0 {
			base.PointerBits = t.PointerBits
		}
		if t.LongBits != 0 {
			base.LongBits = t.LongBits
		}
		return base
	}
	if t.OS == "darwin" && (t.Arch == "arm64" || t.Arch == "aarch64") {
		base := TargetMacOSARM64()
		if t.MinOSVersion != "" {
			base.MinOSVersion = t.MinOSVersion
		}
		if t.PointerBits != 0 {
			base.PointerBits = t.PointerBits
		}
		if t.LongBits != 0 {
			base.LongBits = t.LongBits
		}
		return base
	}
	return t
}

// Validate 对目标 ABI 参数执行 Fail-Closed 校验，仅放行已认证的 64 位 LP64 三目标矩阵。
func (t Target) Validate() error {
	t = t.withDefaults()
	supportedPair := (t.OS == "linux" && t.Arch == "x86_64") ||
		(t.OS == "darwin" && (t.Arch == "x86_64" || t.Arch == "arm64"))
	if !supportedPair || t.PointerBits != 64 || t.LongBits != 64 || t.SizeTBits != 64 || t.PtrDiffBits != 64 || t.CharBits != 8 {
		return &CapabilityError{
			Code:        "WON-GEN-002",
			Message:     fmt.Sprintf("当前 C11 后端仅支持 linux-x86_64-gnu / macos-x86_64 / macos-arm64 (64 位 LP64)，暂不支持 %s/%s (%d/%d)", t.OS, t.Arch, t.PointerBits, t.LongBits),
			Explanation: "跨平台或非 64 位 LP64 ABI 目标需要独立验证数据模型后方可开放。",
		}
	}
	return nil
}

// PtrSizeBytes 返回目标平台指针字节宽度（LP64 下恒为 8）。
func (t Target) PtrSizeBytes() uint64 {
	if t.PointerBits <= 0 {
		return 8
	}
	return uint64(t.PointerBits / 8)
}

// MaxObjectSizeBytes 返回目标 ISO C11 ABI 允许的最大单个对象尺寸 (PTRDIFF_MAX)。
func (t Target) MaxObjectSizeBytes() uint64 {
	return ^uint64(0) >> 1
}

// CapabilityError 表示纯 TIR C11 后端能力网关或验证阶段检出的结构化 Fail-Closed 错误。
type CapabilityError struct {
	Code    string
	Message string
	Span    [2]int // 预留兼容位（通常消费 TIRSourceSpan）
	TIRSpan struct {
		File      string
		StartLine int
		StartCol  int
		StartByte int
		EndLine   int
		EndCol    int
		EndByte   int
	}
	Explanation string
}

// Error 实现 Go error 接口。
func (e *CapabilityError) Error() string {
	if e == nil {
		return ""
	}
	if e.TIRSpan.File != "" && e.TIRSpan.StartLine > 0 {
		return fmt.Sprintf("%s (%s:%d:%d): %s", e.Code, e.TIRSpan.File, e.TIRSpan.StartLine, e.TIRSpan.StartCol, e.Message)
	}
	return fmt.Sprintf("%s: %s", e.Code, e.Message)
}
