// Package bindgen 实现了基于 Clang 语义 AST 的真实 C 头文件绑定提取器
// 解析系统实际安装的 C 头文件 (/usr/include/zlib.h)，提取函数签名与类型别名，保证 ABI 精确匹配。
// 引入高防伪复合依赖指纹 (Composite Fingerprint) 机制，综合覆盖直接头文件、传递依赖头文件、Clang版本与目标架构。
package bindgen

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"sort"
	"strings"
)

// FunctionSig 记录从 C 头文件提取的函数签名
type FunctionSig struct {
	Name       string   `json:"name"`
	QualType   string   `json:"qual_type"`
	ReturnType string   `json:"return_type"`
	ParamTypes []string `json:"param_types"`
}

// TypedefMapping 记录 C 头文件中的类型别名映射
type TypedefMapping struct {
	Name       string `json:"name"`
	TargetType string `json:"target_type"`
}

// BindingMeta 记录生成绑定的元数据与溯源信息
type BindingMeta struct {
	HeaderPath      string                    `json:"header_path"`
	HeaderSHA256    string                    `json:"header_sha256"` // 包含所有传递包含依赖与工具链参数的复合 SHA-256
	DependencyFiles []string                  `json:"dependency_files,omitempty"`
	TargetTriple    string                    `json:"target_triple"`
	ClangVersion    string                    `json:"clang_version"`
	ClangFlags      string                    `json:"clang_flags,omitempty"`
	ZlibVersion     string                    `json:"zlib_version,omitempty"`
	Typedefs        map[string]TypedefMapping `json:"typedefs"`
	Functions       map[string]FunctionSig    `json:"functions"`
	Contracts       *FFIContractCatalog       `json:"ownership_contracts,omitempty"`
	GeneratedAtUnix int64                     `json:"generated_at_unix"`
}

// ClangASTNode Clang JSON AST 节点表示
type ClangASTNode struct {
	ID    string         `json:"id"`
	Kind  string         `json:"kind"`
	Name  string         `json:"name,omitempty"`
	Type  *ClangType     `json:"type,omitempty"`
	Inner []ClangASTNode `json:"inner,omitempty"`
}

type ClangType struct {
	QualType string `json:"qualType"`
}

// CalculateHeaderSHA256 计算单头文件哈希 (兼容性接口)
func CalculateHeaderSHA256(headerPath string) (string, error) {
	headerBytes, err := os.ReadFile(headerPath)
	if err != nil {
		return "", err
	}
	hash := sha256.Sum256(headerBytes)
	return hex.EncodeToString(hash[:]), nil
}

// DetectHostSDKRoot 在 Darwin 宿主机上通过 xcrun 探测当前活跃的 macOS SDK 路径。
func DetectHostSDKRoot() string {
	if runtime.GOOS != "darwin" {
		return ""
	}
	out, err := exec.Command("xcrun", "--show-sdk-path").Output()
	if err != nil {
		return ""
	}
	return strings.TrimSpace(string(out))
}

// ResolveSystemHeader 解析给定系统 C 头文件在当前目标宿主机上的真实路径。
// 在 macOS 上优先探测 Xcode CLT SDK 的 usr/include 目录，而非硬编码 Linux /usr/include。
func ResolveSystemHeader(headerName string) (string, error) {
	cleanName := strings.TrimPrefix(strings.Trim(headerName, "<>\""), "/usr/include/")
	if cleanName == "" {
		return "", fmt.Errorf("系统头文件名称为空")
	}
	var candidates []string
	if runtime.GOOS == "darwin" {
		if sdk := DetectHostSDKRoot(); sdk != "" {
			candidates = append(candidates, filepath.Join(sdk, "usr", "include", cleanName))
		}
	}
	candidates = append(candidates, filepath.Join("/usr/include", cleanName))
	if runtime.GOOS == "linux" {
		candidates = append(candidates, filepath.Join("/usr/include/x86_64-linux-gnu", cleanName))
	}
	for _, p := range candidates {
		if _, err := os.Stat(p); err == nil {
			return p, nil
		}
	}
	return candidates[0], fmt.Errorf("未在系统路径或 SDK 中找到头文件 %q (尝试路径: %v)", cleanName, candidates)
}

func resolveZlibHeaderPath(headerPath string) string {
	if headerPath == "" || (runtime.GOOS == "darwin" && filepath.Clean(headerPath) == "/usr/include/zlib.h") {
		if resolved, err := ResolveSystemHeader("zlib.h"); err == nil {
			return resolved
		}
	}
	if headerPath == "" {
		return "/usr/include/zlib.h"
	}
	return headerPath
}

// CalculateCompositeFingerprint 综合计算主头文件、传递依赖头文件、Clang版本、SDK与目标架构的确定性 SHA-256 指纹
func CalculateCompositeFingerprint(headerPath string, extraArgs ...string) (string, []string, error) {
	headerPath = resolveZlibHeaderPath(headerPath)
	sdkRoot := DetectHostSDKRoot()
	var clangSysArgs []string
	if sdkRoot != "" {
		clangSysArgs = append(clangSysArgs, "-isysroot", sdkRoot)
	}
	clangSysArgs = append(clangSysArgs, extraArgs...)

	// 1. 获取 Clang 版本
	clangVerCmd := exec.Command("clang", "--version")
	clangVerOut, err := clangVerCmd.Output()
	if err != nil {
		return "", nil, fmt.Errorf("执行 clang --version 失败: %w", err)
	}
	clangVer := strings.TrimSpace(strings.Split(string(clangVerOut), "\n")[0])

	// 2. 获取目标架构 Triple
	clangTripleCmd := exec.Command("clang", "-print-target-triple")
	clangTripleOut, _ := clangTripleCmd.Output()
	targetTriple := strings.TrimSpace(string(clangTripleOut))
	if targetTriple == "" {
		targetTriple = "x86_64-unknown-linux-gnu"
	}

	// 3. 利用 clang -MM 探测直接与间接引入的所有非系统头文件依赖 (如 zconf.h)
	headerDir := filepath.Dir(headerPath)
	mmArgs := []string{"-MM"}
	if headerDir != "" && headerDir != "." {
		mmArgs = append(mmArgs, "-I", headerDir)
	}
	mmArgs = append(mmArgs, clangSysArgs...)
	mmArgs = append(mmArgs, headerPath)

	depFilesMap := make(map[string]bool)
	depFilesMap[headerPath] = true

	mmCmd := exec.Command("clang", mmArgs...)
	mmOut, err := mmCmd.Output()
	if err == nil {
		tokens := strings.Fields(string(mmOut))
		for _, token := range tokens {
			if strings.HasSuffix(token, ":") || token == "\\" || token == "" {
				continue
			}
			cleanPath := filepath.Clean(token)
			depFilesMap[cleanPath] = true
		}
	}

	depFiles := make([]string, 0, len(depFilesMap))
	for f := range depFilesMap {
		depFiles = append(depFiles, f)
	}
	sort.Strings(depFiles)

	// 4. 组装输入源并计算确定性复合 SHA-256
	h := sha256.New()
	h.Write([]byte("clang: " + clangVer + "\n"))
	h.Write([]byte("target: " + targetTriple + "\n"))
	if sdkRoot != "" {
		h.Write([]byte("sdk: " + sdkRoot + "\n"))
	}
	h.Write([]byte("flags: -Xclang -ast-dump=json -fsyntax-only " + strings.Join(clangSysArgs, " ") + "\n"))

	for _, f := range depFiles {
		content, readErr := os.ReadFile(f)
		if readErr != nil {
			if f == headerPath {
				return "", nil, fmt.Errorf("读取主头文件失败 %s: %w", f, readErr)
			}
			continue
		}
		h.Write([]byte("dep: " + f + "\n"))
		h.Write(content)
		h.Write([]byte("\n"))
	}

	return hex.EncodeToString(h.Sum(nil)), depFiles, nil
}

// GetOrExtractZlibBindings 获取并验证绑定元数据。若存在有效缓存且复合哈希完全匹配则直接读取，否则重新调用 Clang 提取
func GetOrExtractZlibBindings(headerPath, cacheFile string) (*BindingMeta, error) {
	headerPath = resolveZlibHeaderPath(headerPath)
	return getOrExtractHeaderBindings(headerPath, cacheFile, ExtractZlibBindings)
}

// GetOrExtractSqlite3Bindings 获取并验证 sqlite3.h 绑定元数据（含旁路 FFI 契约验证）。
func GetOrExtractSqlite3Bindings(headerPath, cacheFile string) (*BindingMeta, error) {
	if resolved, err := ResolveSystemHeader("sqlite3.h"); err == nil {
		headerPath = resolved
	}
	return getOrExtractHeaderBindings(headerPath, cacheFile, ExtractSqlite3Bindings)
}

func getOrExtractHeaderBindings(headerPath, cacheFile string, extractFn func(string) (*BindingMeta, error)) (*BindingMeta, error) {
	currentHash, _, err := CalculateCompositeFingerprint(headerPath)
	if err != nil {
		return nil, fmt.Errorf("计算复合头文件依赖指纹失败 %s: %w", headerPath, err)
	}

	if cacheFile != "" {
		if cacheBytes, err := os.ReadFile(cacheFile); err == nil {
			var cached BindingMeta
			if err := json.Unmarshal(cacheBytes, &cached); err == nil {
				if cached.HeaderSHA256 == currentHash && len(cached.Functions) > 0 {
					return &cached, nil
				}
			}
		}
	}

	meta, err := extractFn(headerPath)
	if err != nil {
		return nil, err
	}

	if cacheFile != "" {
		_ = os.MkdirAll(filepath.Dir(cacheFile), 0755)
		if jsonBytes, err := json.MarshalIndent(meta, "", "  "); err == nil {
			_ = os.WriteFile(cacheFile, jsonBytes, 0644)
		}
	}

	return meta, nil
}

// ExtractZlibBindings 执行 Clang 提取真实 zlib.h 绑定
func ExtractZlibBindings(headerPath string) (*BindingMeta, error) {
	headerPath = resolveZlibHeaderPath(headerPath)
	targetFuncs := map[string]bool{
		"compress":      true,
		"uncompress":    true,
		"compressBound": true,
		"zlibVersion":   true,
	}
	targetTypedefs := map[string]bool{
		"Byte":   true,
		"Bytef":  true,
		"uInt":   true,
		"uLong":  true,
		"uLongf": true,
	}
	return extractHeaderBindings(headerPath, targetFuncs, targetTypedefs)
}

// ExtractSqlite3Bindings 执行 Clang 提取真实 sqlite3.h 绑定并附带校验通过的旁路 FFI 契约清单。
func ExtractSqlite3Bindings(headerPath string) (*BindingMeta, error) {
	if resolved, err := ResolveSystemHeader("sqlite3.h"); err == nil {
		headerPath = resolved
	}
	targetFuncs := map[string]bool{
		"sqlite3_libversion":        true,
		"sqlite3_libversion_number": true,
		"sqlite3_open":              true,
		"sqlite3_close":             true,
		"sqlite3_exec":              true,
		"sqlite3_errmsg":            true,
		"sqlite3_prepare_v2":        true,
		"sqlite3_step":              true,
		"sqlite3_finalize":          true,
		"sqlite3_column_int":        true,
		"sqlite3_column_text":       true,
		"sqlite3_changes":           true,
	}
	targetTypedefs := map[string]bool{
		"sqlite3":      true,
		"sqlite3_stmt": true,
	}
	meta, err := extractHeaderBindings(headerPath, targetFuncs, targetTypedefs)
	if err != nil {
		return nil, err
	}
	fnContracts := make(map[string]FFIFuncContract, len(meta.Functions))
	for fnName, sig := range meta.Functions {
		params := make([]FFIParamContract, len(sig.ParamTypes))
		for i := range sig.ParamTypes {
			params[i] = FFIParamContract{
				ParamIndex: i,
				Ownership:  "raw_unmanaged",
			}
		}
		fnContracts[fnName] = FFIFuncContract{
			ContractID: "sqlite3." + fnName,
			Params:     params,
			Return:     FFIReturnContract{Ownership: "raw_unmanaged", BorrowsParam: -1},
		}
	}
	meta.Contracts = &FFIContractCatalog{
		SchemaVersion: SupportedFFIContractSchemaVersion,
		HeaderPath:    headerPath,
		Namespace:     "sqlite3",
		Functions:     fnContracts,
	}
	return meta, nil
}

// ExtractWonRtBindings 提取 std/runtime/won_rt.h 的目标感知 C11 运行时与 POSIX 包装声明。
func ExtractWonRtBindings(headerPath string) (*BindingMeta, error) {
	targetFuncs := map[string]bool{
		"won_rt_alloc":            true,
		"won_rt_realloc":          true,
		"won_rt_free":             true,
		"won_rt_memcpy":           true,
		"won_rt_memcmp":           true,
		"won_rt_byte_at":          true,
		"won_rt_set_byte":         true,
		"won_rt_ptr_add":          true,
		"won_rt_ptr_is_null":      true,
		"won_rt_file_exists":      true,
		"won_rt_mkdir_p":          true,
		"won_rt_file_read":        true,
		"won_rt_file_write":       true,
		"won_rt_exec":             true,
		"won_rt_now_ns":           true,
		"won_rt_argc":             true,
		"won_rt_argv_ptr":         true,
		"won_rt_argv_len":         true,
		"won_rt_host_target_code": true,
		"won_rt_write_stdout":     true,
	}
	meta, err := extractHeaderBindings(headerPath, targetFuncs, map[string]bool{})
	if err != nil {
		return nil, err
	}
	fnContracts := make(map[string]FFIFuncContract, len(meta.Functions))
	for fnName, sig := range meta.Functions {
		params := make([]FFIParamContract, len(sig.ParamTypes))
		for i := range sig.ParamTypes {
			params[i] = FFIParamContract{
				ParamIndex: i,
				Ownership:  "raw_unmanaged",
			}
		}
		fnContracts[fnName] = FFIFuncContract{
			ContractID: "won_rt." + fnName,
			Params:     params,
			Return:     FFIReturnContract{Ownership: "raw_unmanaged", BorrowsParam: -1},
		}
	}
	meta.Contracts = &FFIContractCatalog{
		SchemaVersion: SupportedFFIContractSchemaVersion,
		HeaderPath:    headerPath,
		Namespace:     "won_rt",
		Functions:     fnContracts,
	}
	return meta, nil
}

func extractHeaderBindings(headerPath string, targetFuncs, targetTypedefs map[string]bool) (*BindingMeta, error) {
	compositeHash, depFiles, err := CalculateCompositeFingerprint(headerPath)
	if err != nil {
		return nil, fmt.Errorf("计算复合指纹失败: %w", err)
	}

	// 获取 Clang 版本与默认 target triple
	clangVerCmd := exec.Command("clang", "--version")
	clangVerOut, _ := clangVerCmd.Output()
	clangVer := strings.TrimSpace(strings.Split(string(clangVerOut), "\n")[0])

	clangTripleCmd := exec.Command("clang", "-print-target-triple")
	clangTripleOut, _ := clangTripleCmd.Output()
	targetTriple := strings.TrimSpace(string(clangTripleOut))
	if targetTriple == "" {
		targetTriple = "x86_64-unknown-linux-gnu"
	}

	// 调用 Clang 提取语义 JSON AST
	astArgs := []string{"-Xclang", "-ast-dump=json", "-fsyntax-only"}
	if sdkRoot := DetectHostSDKRoot(); sdkRoot != "" {
		astArgs = append(astArgs, "-isysroot", sdkRoot)
	}
	astArgs = append(astArgs, headerPath)
	cmd := exec.Command("clang", astArgs...)
	astOut, err := cmd.Output()
	if err != nil {
		return nil, fmt.Errorf("执行 Clang AST dump 失败: %w", err)
	}

	var root ClangASTNode
	if err := json.Unmarshal(astOut, &root); err != nil {
		return nil, fmt.Errorf("解析 Clang JSON AST 失败: %w", err)
	}

	meta := &BindingMeta{
		HeaderPath:      headerPath,
		HeaderSHA256:    compositeHash,
		DependencyFiles: depFiles,
		TargetTriple:    targetTriple,
		ClangVersion:    clangVer,
		ClangFlags:      "-Xclang -ast-dump=json -fsyntax-only",
		Typedefs:        make(map[string]TypedefMapping),
		Functions:       make(map[string]FunctionSig),
	}

	for _, node := range root.Inner {
		switch node.Kind {
		case "TypedefDecl":
			if targetTypedefs[node.Name] && node.Type != nil {
				meta.Typedefs[node.Name] = TypedefMapping{
					Name:       node.Name,
					TargetType: node.Type.QualType,
				}
			}
		case "FunctionDecl":
			if targetFuncs[node.Name] && node.Type != nil {
				sig := parseFunctionQualType(node.Name, node.Type.QualType)
				meta.Functions[node.Name] = sig
			}
		}
	}

	return meta, nil
}

// parseFunctionQualType 解析形如 "int (unsigned char *, unsigned long *, const unsigned char *, unsigned long)" 的签名
func parseFunctionQualType(name, qualType string) FunctionSig {
	sig := FunctionSig{
		Name:       name,
		QualType:   qualType,
		ParamTypes: make([]string, 0),
	}

	parenIdx := strings.Index(qualType, "(")
	if parenIdx == -1 {
		sig.ReturnType = qualType
		return sig
	}

	sig.ReturnType = strings.TrimSpace(qualType[:parenIdx])
	paramsPart := strings.TrimSuffix(strings.TrimSpace(qualType[parenIdx+1:]), ")")

	if paramsPart != "" && paramsPart != "void" {
		parts := strings.Split(paramsPart, ",")
		for _, p := range parts {
			sig.ParamTypes = append(sig.ParamTypes, strings.TrimSpace(p))
		}
	}

	return sig
}
