package c11_test

import (
	"strings"
	"testing"
)

func TestC11StructEnumMatchAndImplNativeExecution(t *testing.T) {
	src := `struct Point:
    x: i32
    var y: i32

impl Point:
    fn sum(self) -> i32:
        return self.x + self.y

enum Op:
    Add(i32)
    Neg

fn apply_op(v: i32, op: Op) -> i32:
    return match op:
        Op::Add(k) => v + k
        Op::Neg => 0 - v

fn main() -> i32:
    var p = Point { x: 10, y: 20 }
    p.y = 25
    let s = p.sum()
    let r1 = apply_op(s, Op::Add(5))
    let r2 = apply_op(r1, Op::Neg)
    println("ADT:", s, r1, r2)
    return 0
`
	out := compileAndRunGenericsProgram(t, src)
	if !strings.Contains(out, "ADT:3540-40") {
		t.Fatalf("ADT 原生执行输出不匹配: %q", out)
	}
}

func TestC11OptionResultTryAndGenericStructNativeExecution(t *testing.T) {
	src := `struct Pair[A, B]:
    first: A
    second: B

fn unwrap_or_zero(opt: Option[i32]) -> i32:
    return match opt:
        Some(v) => v
        None => 0

fn div_checked(a: i32, b: i32) -> Result[i32, i32]:
    if b == 0:
        return Err(-1)
    return Ok(a / b)

fn chain_div(a: i32, b: i32) -> Result[i32, i32]:
    let q = div_checked(a, b)?
    return Ok(q + 10)

fn make_pair[A, B](a: A, b: B) -> Pair[A, B]:
    return Pair { first: a, second: b }

fn main() -> i32:
    let o1: Option[i32] = Some(15)
    let o2: Option[i32] = None
    let u1 = unwrap_or_zero(o1)
    let u2 = unwrap_or_zero(o2)
    let r1 = match chain_div(20, 4):
        Ok(v) => v
        Err(e) => e
    let r2 = match chain_div(20, 0):
        Ok(v) => v
        Err(e) => e
    let pr: Pair[i32, bool] = make_pair[i32, bool](7, true)
    println("OPT_RES:", u1, u2, r1, r2, pr.first, pr.second)
    return 0
`
	out := compileAndRunGenericsProgram(t, src)
	if !strings.Contains(out, "OPT_RES:15015-17true") {
		t.Fatalf("Option/Result/?/GenericStruct 输出不匹配: %q", out)
	}
}
