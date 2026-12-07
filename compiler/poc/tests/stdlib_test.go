package tests

import (
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"testing"
)

func TestStdlibNativeExecution(t *testing.T) {
	tmp := t.TempDir()
	woncBin := filepath.Join(tmp, "wonc")
	if out, err := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc").CombinedOutput(); err != nil {
		t.Fatalf("编译 wonc 失败: %v\n%s", err, string(out))
	}

	app := filepath.Join(tmp, "std_test.won")
	outBin := filepath.Join(tmp, "std_test")
	targetFile := filepath.Join(tmp, "written.txt")

	src := `import std::collections::vec
import std::collections::hashmap
import std::strings::utf8
import std::io::files
import std::process::process
import std::json::json

fn main() -> i32:
    var b = vec::bytebuf_new()
    let s = "hello"
    vec::bytebuf_append(&mut b, s.as_bytes().as_ptr(), 5)
    vec::bytebuf_push(&mut b, 33)
    let valid_u = utf8::is_valid_utf8(b.ptr as *const u8, b.len)
    let h = utf8::fnv1a_64(b.ptr as *const u8, b.len)
    let popped = match vec::bytebuf_pop(&mut b):
        Some(ch) => ch as i32
        None => -1
    let elen = json::escaped_len(b.ptr as *const u8, b.len)
    vec::bytebuf_free(&mut b)

    var hm = hashmap::hashmap_i64_new()
    var i: i64 = 0
    while i < 40:
        hashmap::hashmap_i64_insert(&mut hm, i, i * 10)
        i = i + 1
    hashmap::hashmap_i64_insert(&mut hm, 7, 777)
    let v7 = match hashmap::hashmap_i64_get(&hm, 7):
        Some(v) => v
        None => -1
    let rem = match hashmap::hashmap_i64_remove(&mut hm, 3):
        Some(v) => v
        None => -1
    let miss = match hashmap::hashmap_i64_get(&hm, 3):
        Some(v) => v
        None => -999
    hashmap::hashmap_i64_free(&mut hm)

    let p = "` + targetFile + `"
    let wr = files::write_file_bytes(p.as_bytes(), ` + string(rune('0')) + ` as u64, s.as_bytes(), 5)
    println("STD_OK:", valid_u, popped, elen, v7, rem, miss, h > 0, wr)
    return 0
`
	_ = src
	// Use exact path length in WON
	srcExact := strings.Replace(src, "`+string(rune('0'))+` as u64", "", 1)
	_ = srcExact

	realSrc := `import std::collections::vec
import std::collections::hashmap
import std::strings::utf8
import std::io::files
import std::process::process
import std::json::json

fn main() -> i32:
    var b = vec::bytebuf_new()
    let s = "hello"
    vec::bytebuf_append(&mut b, s.as_bytes().as_ptr(), 5)
    vec::bytebuf_push(&mut b, 33)
    let valid_u = utf8::is_valid_utf8(b.ptr as *const u8, b.len)
    let h = utf8::fnv1a_64(b.ptr as *const u8, b.len)
    let popped = match vec::bytebuf_pop(&mut b):
        Some(ch) => ch as i32
        None => -1
    let elen = json::escaped_len(b.ptr as *const u8, b.len)
    vec::bytebuf_free(&mut b)

    var hm = hashmap::hashmap_i64_new()
    var i: i64 = 0
    while i < 40:
        hashmap::hashmap_i64_insert(&mut hm, i, i * 10)
        i = i + 1
    hashmap::hashmap_i64_insert(&mut hm, 7, 777)
    let v7 = match hashmap::hashmap_i64_get(&hm, 7):
        Some(v) => v
        None => -1
    let rem = match hashmap::hashmap_i64_remove(&mut hm, 3):
        Some(v) => v
        None => -1
    let miss = match hashmap::hashmap_i64_get(&hm, 3):
        Some(v) => v
        None => -999
    hashmap::hashmap_i64_free(&mut hm)

    let p = "` + targetFile + `"
    let wr = files::write_file_bytes(p.as_bytes().as_ptr(), p.len() as u64, s.as_bytes().as_ptr(), 5)
    let fd = files::read_file_bytes(p.as_bytes().as_ptr(), p.len() as u64)
    let eq = utf8::bytes_equal(fd.ptr as *const u8, fd.len, s.as_bytes().as_ptr(), 5)
    files::free_file_data(fd)

    let prog = "echo"
    let arg = "WON_PROC_OK"
    let eo = process::run_exec(prog.as_bytes().as_ptr(), 4, arg.as_bytes().as_ptr(), 11)
    let prc = eo.exit_code
    let plen = eo.out_len
    process::free_exec_output(eo)

    println("STD_OK:", valid_u, popped, elen, v7, rem, miss, h > 0, wr, eq, prc, plen > 0)
    return 0
`
	if err := os.WriteFile(app, []byte(realSrc), 0644); err != nil {
		t.Fatal(err)
	}
	buildOut, err := exec.Command(woncBin, "build", "--no-cache", "-o", outBin, app).CombinedOutput()
	if err != nil {
		t.Fatalf("wonc build std_test 失败: %v\n%s", err, string(buildOut))
	}
	runOut, err := exec.Command(outBin).CombinedOutput()
	if err != nil {
		t.Fatalf("运行 std_test 失败: %v\n%s", err, string(runOut))
	}
	if !strings.Contains(string(runOut), "STD_OK:true33577730-999true0true0true") {
		t.Fatalf("stdlib 原生输出不匹配:\n%s", string(runOut))
	}
}

func TestStdlibEdgeCasesNative(t *testing.T) {
	tmp := t.TempDir()
	woncBin := filepath.Join(tmp, "wonc")
	if out, err := exec.Command("go", "build", "-o", woncBin, "../cmd/wonc").CombinedOutput(); err != nil {
		t.Fatalf("编译 wonc 失败: %v\n%s", err, string(out))
	}
	app := filepath.Join(tmp, "std_edge.won")
	outBin := filepath.Join(tmp, "std_edge")
	src := `import std::collections::vec
import std::collections::hashmap
import std::strings::utf8
import std::io::files

fn main() -> i32:
    var b = vec::bytebuf_new()
    let empty_pop = match vec::bytebuf_pop(&mut b):
        Some(v) => v as i32
        None => -1
    let empty_get = match vec::bytebuf_get(&b, 0):
        Some(v) => v as i32
        None => -2
    // 非法 UTF-8 序列: 0xFF 0xFE
    vec::bytebuf_push(&mut b, 255 as u8)
    vec::bytebuf_push(&mut b, 254 as u8)
    let bad_utf8 = utf8::is_valid_utf8(b.ptr as *const u8, b.len)
    vec::bytebuf_free(&mut b)

    var hm = hashmap::hashmap_i64_new()
    let empty_hm = match hashmap::hashmap_i64_get(&hm, 42):
        Some(v) => v
        None => -3
    hashmap::hashmap_i64_free(&mut hm)

    let missing_path = "` + filepath.Join(tmp, "does_not_exist.won") + `"
    let exists_missing = files::file_exists(missing_path.as_bytes().as_ptr(), missing_path.len() as u64)

    println("EDGE:", empty_pop, empty_get, bad_utf8, empty_hm, exists_missing)
    return 0
`
	if err := os.WriteFile(app, []byte(src), 0644); err != nil {
		t.Fatal(err)
	}
	if out, err := exec.Command(woncBin, "build", "--no-cache", "-o", outBin, app).CombinedOutput(); err != nil {
		t.Fatalf("wonc build std_edge 失败: %v\n%s", err, string(out))
	}
	runOut, err := exec.Command(outBin).CombinedOutput()
	if err != nil {
		t.Fatalf("运行 std_edge 失败: %v\n%s", err, string(runOut))
	}
	if !strings.Contains(string(runOut), "EDGE:-1-2false-3false") {
		t.Fatalf("stdlib 边界测试输出不匹配:\n%s", string(runOut))
	}
}
