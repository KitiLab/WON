// Package cache 实现目标感知、原子写入、确定性失效的 WON 增量编译缓存。
package cache

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"
)

// KeyInput 描述参与增量构建缓存指纹计算的全部输入维度。
type KeyInput struct {
	TargetID      string
	CompilerID    string
	SDKRoot       string
	FileHashes    map[string]string
	BindingHashes map[string]string
	OptLevel      string
	Static        bool
	ExtraLibs     []string
}

type manifest struct {
	Key      string `json:"key"`
	TargetID string `json:"target_id"`
	CHash    string `json:"c_hash"`
	BinHash  string `json:"bin_hash"`
}

// DefaultDir 返回默认缓存目录（优先 WON_CACHE_DIR，否则宿主机用户缓存目录下 won/v1）。
func DefaultDir() string {
	if env := strings.TrimSpace(os.Getenv("WON_CACHE_DIR")); env != "" {
		return env
	}
	if base, err := os.UserCacheDir(); err == nil && base != "" {
		return filepath.Join(base, "won", "build-cache-v1")
	}
	return filepath.Join(os.TempDir(), "won-build-cache-v1")
}

// ComputeKey 计算规范确定性的 SHA-256 增量构建缓存键。
func ComputeKey(in KeyInput) string {
	h := sha256.New()
	fmt.Fprintf(h, "target=%s\ncompiler=%s\nsdk=%s\nopt=%s\nstatic=%v\n",
		in.TargetID, in.CompilerID, in.SDKRoot, in.OptLevel, in.Static)

	files := make([]string, 0, len(in.FileHashes))
	for f := range in.FileHashes {
		files = append(files, f)
	}
	sort.Strings(files)
	for _, f := range files {
		fmt.Fprintf(h, "file:%s=%s\n", f, in.FileHashes[f])
	}

	binds := make([]string, 0, len(in.BindingHashes))
	for b := range in.BindingHashes {
		binds = append(binds, b)
	}
	sort.Strings(binds)
	for _, b := range binds {
		fmt.Fprintf(h, "bind:%s=%s\n", b, in.BindingHashes[b])
	}

	for _, lib := range in.ExtraLibs {
		fmt.Fprintf(h, "lib:%s\n", lib)
	}
	return hex.EncodeToString(h.Sum(nil))
}

// Lookup 检查缓存是否命中，并在命中时原子物化可执行产物及可选 C 源码。
func Lookup(cacheDir, key, outBin, outC string, emitC bool) (bool, error) {
	if cacheDir == "" || key == "" {
		return false, nil
	}
	mPath := filepath.Join(cacheDir, key+".manifest.json")
	mData, err := os.ReadFile(mPath)
	if err != nil {
		return false, nil
	}
	var m manifest
	if err := json.Unmarshal(mData, &m); err != nil || m.Key != key {
		return false, nil
	}
	cachedBin := filepath.Join(cacheDir, key+".bin")
	binBytes, err := os.ReadFile(cachedBin)
	if err != nil || sha256Hex(binBytes) != m.BinHash {
		return false, nil
	}
	var cBytes []byte
	if emitC {
		cachedC := filepath.Join(cacheDir, key+".won.c")
		cBytes, err = os.ReadFile(cachedC)
		if err != nil || sha256Hex(cBytes) != m.CHash {
			return false, nil
		}
	}

	if err := writeFileAtomic(outBin, binBytes, 0755); err != nil {
		return false, err
	}
	if emitC && outC != "" {
		if err := writeFileAtomic(outC, cBytes, 0644); err != nil {
			return false, err
		}
	}
	return true, nil
}

// Store 将已编译的原生产物与 C11 源码原子写入缓存目录。
func Store(cacheDir, key, targetID, outBin, cSource string) error {
	if cacheDir == "" || key == "" {
		return nil
	}
	if err := os.MkdirAll(cacheDir, 0755); err != nil {
		return err
	}
	binBytes, err := os.ReadFile(outBin)
	if err != nil {
		return err
	}
	cBytes := []byte(cSource)
	if err := writeFileAtomic(filepath.Join(cacheDir, key+".bin"), binBytes, 0755); err != nil {
		return err
	}
	if err := writeFileAtomic(filepath.Join(cacheDir, key+".won.c"), cBytes, 0644); err != nil {
		return err
	}
	m := manifest{
		Key:      key,
		TargetID: targetID,
		CHash:    sha256Hex(cBytes),
		BinHash:  sha256Hex(binBytes),
	}
	mBytes, err := json.MarshalIndent(m, "", "  ")
	if err != nil {
		return err
	}
	return writeFileAtomic(filepath.Join(cacheDir, key+".manifest.json"), mBytes, 0644)
}

func sha256Hex(b []byte) string {
	s := sha256.Sum256(b)
	return hex.EncodeToString(s[:])
}

func writeFileAtomic(dst string, data []byte, mode os.FileMode) error {
	dir := filepath.Dir(dst)
	if err := os.MkdirAll(dir, 0755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, ".won-tmp-*")
	if err != nil {
		return err
	}
	tmpPath := tmp.Name()
	cleanup := true
	defer func() {
		if cleanup {
			_ = os.Remove(tmpPath)
		}
	}()
	if _, err := tmp.Write(data); err != nil {
		_ = tmp.Close()
		return err
	}
	if err := tmp.Chmod(mode); err != nil {
		_ = tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	if err := os.Rename(tmpPath, dst); err != nil {
		return err
	}
	cleanup = false
	return nil
}
