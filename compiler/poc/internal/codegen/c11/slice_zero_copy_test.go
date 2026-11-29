package c11_test

import (
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

// sliceViewInitRe 匹配生成的 C 代码中的只读切片视图聚合初始化式。
//
// 视图初始化式是切片描述符（_won_slc_<id>_t）的唯一构造点，
// 因此该匹配覆盖了全部「视图构造」代码路径。
var sliceViewInitRe = regexp.MustCompile(`\(\_won_slc_\d+_t\)\{[^}]*\}`)

// sliceViewForbiddenSymbols 是切片视图构造中绝不允许出现的符号：
// 任何分配器调用或内存拷贝都意味着视图构造不是零拷贝。
var sliceViewForbiddenSymbols = []string{
	"_won_alloc",
	"_won_realloc",
	"_won_free",
	"malloc",
	"calloc",
	"realloc",
	"memcpy",
	"memmove",
	"_won_string_push_str",
}

// zeroCopyProgram 是零拷贝回归验证使用的 WON 程序。
//
// 该程序刻意不使用 println：println 会构造 WON String 并触发分配器，
// 从而污染「视图构造零分配」的判定。程序改用返回码表达每一项检查的结果，
// 返回 0 表示全部检查通过，非 0 则由 zeroCopyFailureCodes 解释具体失败原因。
const zeroCopyProgram = `
fn main() -> i32:
    let arr: [i32; 4] = [10, 20, 30, 40]
    let s = arr.as_slice()
    if arr.as_ptr() != s.as_ptr():
        return 1
    if s.len() != 4:
        return 2
    if s[0] != 10:
        return 3
    if s[3] != 40:
        return 4
    let sub = s[1..3]
    if sub.len() != 2:
        return 5
    if sub[0] != 20:
        return 6
    if sub[1] != 30:
        return 7
    let inc = s[0..=1]
    if inc.len() != 2:
        return 8
    if inc[0] != 10:
        return 9
    if inc[1] != 20:
        return 10
    return 0
`

// zeroCopyFailureCodes 解释零拷贝回归程序的非零返回码。
var zeroCopyFailureCodes = map[int]string{
	1:  "切片数据指针与原数组首元素地址不同（发生了元素拷贝或视图重建）",
	2:  "切片长度与原数组长度不一致",
	3:  "切片首元素取值错误",
	4:  "切片末元素取值错误",
	5:  "子范围切片长度错误",
	6:  "子范围切片首元素取值错误",
	7:  "子范围切片末元素取值错误",
	8:  "闭合子范围切片长度错误",
	9:  "闭合子范围切片首元素取值错误",
	10: "闭合子范围切片末元素取值错误",
}

// TestC11SliceViewCreationIsZeroCopy 验证只读切片视图构造在生成的 C 代码层面是零拷贝的：
//
//  1. 全部切片视图初始化式中不出现任何分配器调用或内存拷贝调用；
//  2. 视图初始化式不内嵌复合字面量（不存在被复制出来的元素存储）；
//  3. 至少一个视图初始化式直接引用原数组的元素存储地址。
func TestC11SliceViewCreationIsZeroCopy(t *testing.T) {
	cCode := emitSliceC(t, zeroCopyProgram)

	inits := sliceViewInitRe.FindAllString(cCode, -1)
	if len(inits) == 0 {
		t.Fatalf("生成的 C 代码中未找到任何切片视图初始化式:\n%s", cCode)
	}

	referencesBackingStorage := false
	for _, init := range inits {
		for _, sym := range sliceViewForbiddenSymbols {
			if strings.Contains(init, sym) {
				t.Fatalf("切片视图初始化式不得包含分配器或内存拷贝调用 '%s':\n%s", sym, init)
			}
		}
		open := strings.Index(init, "{")
		body := init[open+1 : len(init)-1]
		if strings.Contains(body, "{") {
			t.Fatalf("切片视图初始化式不得内嵌复合字面量（会引入隐藏的元素拷贝）:\n%s", init)
		}
		if !strings.Contains(body, ".ptr =") || !strings.Contains(body, ".len =") {
			t.Fatalf("切片视图初始化式必须同时设置 .ptr 与 .len:\n%s", init)
		}
		if strings.Contains(body, "->elems") {
			referencesBackingStorage = true
		}
	}
	if !referencesBackingStorage {
		t.Fatalf("未发现任何直接引用原数组元素存储的切片视图初始化式，视图构造可能发生了拷贝:\n%s", cCode)
	}
}

// TestC11SliceViewCreationPerformsNoAllocation 验证只读切片视图构造在运行期
// 不触发任何 WON 层分配器调用，并同时验证：
//
//   - 切片的数据指针与原数组的首元素地址完全相同（底层存储指针保持不变）；
//   - 切片长度与原数组长度一致；
//   - 切片元素取值与原数组一致（不存在隐藏的元素拷贝）。
//
// 验证通过 C11 后端既有的分配器注入缝（_WON_ALLOC_IMPL / _WON_REALLOC_IMPL /
// _WON_FREE_IMPL）把分配器替换为计数器实现，任何分配调用都会被计数并使测试失败。
func TestC11SliceViewCreationPerformsNoAllocation(t *testing.T) {
	cCode := emitSliceC(t, zeroCopyProgram)

	for _, cc := range []string{"gcc", "clang"} {
		tool, ok := lookupCToolchain(cc)
		if !ok {
			t.Fatalf("零拷贝验证要求同时提供 gcc 与 clang 编译器，缺少 %s", cc)
		}
		bin := buildZeroCopyProbe(t, tool, cCode)

		out := runNativeBinary(tool.name, bin, nil)
		if out.startErr != nil {
			t.Fatalf("%s 零拷贝探针二进制启动失败: %v", tool.name, out.startErr)
		}
		if out.signaled {
			t.Fatalf("%s 零拷贝探针被信号 %v 终止:\nstdout:\n%s\nstderr:\n%s",
				tool.name, out.signal, out.stdout, out.stderr)
		}
		if out.exitCode != 0 {
			reason, known := zeroCopyFailureCodes[out.exitCode]
			if !known {
				reason = "未知返回码"
			}
			t.Fatalf("%s 零拷贝校验失败（返回码 %d）: %s\nstdout:\n%s\nstderr:\n%s",
				tool.name, out.exitCode, reason, out.stdout, out.stderr)
		}
		if !strings.Contains(out.stdout, "WON_ALLOC_CALLS=0") {
			t.Fatalf("%s 视图构造触发了分配器调用，零拷贝不成立:\nstdout:\n%s\nstderr:\n%s",
				tool.name, out.stdout, out.stderr)
		}
	}
}

// buildZeroCopyProbe 构建带分配计数守卫的零拷贝探针程序。
//
// 探针由三个翻译单元组成：
//   - 被测程序：把生成的 C 代码中的 main 重命名为 won_program_main；
//   - 分配守卫：把 WON 运行时的分配器实现替换为计数实现；
//   - 包装入口：调用被测程序后打印分配调用次数。
func buildZeroCopyProbe(t *testing.T, tool cToolchain, cCode string) string {
	t.Helper()
	dir := t.TempDir()

	guardH := filepath.Join(dir, "won_alloc_guard.h")
	guardC := filepath.Join(dir, "won_alloc_guard.c")
	wrapperC := filepath.Join(dir, "won_alloc_wrapper.c")
	programC := filepath.Join(dir, "won_program.c")

	files := map[string]string{
		guardH: `#ifndef WON_ALLOC_GUARD_H
#define WON_ALLOC_GUARD_H
#include <stddef.h>
extern unsigned long won_alloc_guard_calls;
void* won_alloc_guard_alloc(size_t bytes);
void* won_alloc_guard_realloc(void* ptr, size_t new_cap);
void won_alloc_guard_free(void* ptr);
#endif
`,
		guardC: `#include "won_alloc_guard.h"
#include <stdlib.h>

unsigned long won_alloc_guard_calls = 0;

void* won_alloc_guard_alloc(size_t bytes) {
    won_alloc_guard_calls++;
    return malloc(bytes);
}

void* won_alloc_guard_realloc(void* ptr, size_t new_cap) {
    won_alloc_guard_calls++;
    return realloc(ptr, new_cap);
}

void won_alloc_guard_free(void* ptr) {
    free(ptr);
}
`,
		wrapperC: `#include <stdio.h>
#include "won_alloc_guard.h"

int won_program_main(void);

int main(void) {
    int rc = won_program_main();
    printf("WON_ALLOC_CALLS=%lu\n", won_alloc_guard_calls);
    return rc;
}
`,
	}
	for path, content := range files {
		if err := os.WriteFile(path, []byte(content), 0o600); err != nil {
			t.Fatalf("写入零拷贝探针文件 %s 失败: %v", filepath.Base(path), err)
		}
	}
	if err := os.WriteFile(programC, []byte(cCode), 0o600); err != nil {
		t.Fatalf("写入零拷贝探针的被测 C 文件失败: %v", err)
	}

	strict := []string{"-std=c11", "-pedantic-errors", "-Wall", "-Wextra", "-Werror", "-I", dir}

	// 分配守卫与包装入口使用默认 main 名称编译。
	guardObj := filepath.Join(dir, "guard.o")
	wrapperObj := filepath.Join(dir, "wrapper.o")
	compileObject(t, tool, append(append([]string{}, strict...), guardC, "-c", "-o", guardObj))
	compileObject(t, tool, append(append([]string{}, strict...), wrapperC, "-c", "-o", wrapperObj))

	// 被测程序：重命名 main，并通过既有的分配器注入缝替换分配器实现。
	programObj := filepath.Join(dir, "program.o")
	programFlags := append([]string{}, strict...)
	programFlags = append(programFlags,
		"-include", filepath.Base(guardH),
		"-Dmain=won_program_main",
		"-D_WON_ALLOC_IMPL(bytes)=won_alloc_guard_alloc((bytes))",
		"-D_WON_REALLOC_IMPL(ptr,new_cap)=won_alloc_guard_realloc((ptr),(new_cap))",
		"-D_WON_FREE_IMPL(ptr,cap)=won_alloc_guard_free((ptr))",
	)
	compileObject(t, tool, append(append([]string{}, programFlags...), programC, "-c", "-o", programObj))

	bin := filepath.Join(dir, "zero_copy_probe")
	linkArgs := []string{programObj, guardObj, wrapperObj, "-o", bin}
	if out, err := exec.Command(tool.path, linkArgs...).CombinedOutput(); err != nil {
		t.Fatalf("%s 零拷贝探针链接失败: %v\n%s", tool.name, err, string(out))
	}
	return bin
}

// compileObject 以给定标志编译单个 C 翻译单元为目标文件。
func compileObject(t *testing.T, tool cToolchain, args []string) {
	t.Helper()
	if out, err := exec.Command(tool.path, args...).CombinedOutput(); err != nil {
		t.Fatalf("%s 编译失败: %v\n输出:\n%s", tool.name, err, string(out))
	}
}
