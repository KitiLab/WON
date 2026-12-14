#!/usr/bin/env python3
import time

def fib(n: int) -> int:
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)

def fnv1a_5m() -> int:
    h = 14695981039346656037
    mask = 0xFFFFFFFFFFFFFFFF
    for i in range(5_000_000):
        h ^= (i & 255)
        h = (h * 1099511628211) & mask
    return h

def array_sum_2m() -> int:
    a = list(range(2_000_000))
    return sum(a)

def main() -> int:
    t0 = time.monotonic_ns()
    f = fib(30)
    t1 = time.monotonic_ns()
    h = fnv1a_5m()
    t2 = time.monotonic_ns()
    s = array_sum_2m()
    t3 = time.monotonic_ns()
    assert f == 832040 and s == 1999999000000
    print(f"fib_us={(t1-t0)//1000} fnv_us={(t2-t1)//1000} arr_us={(t3-t2)//1000} fib={f} fnv={h} arr={s}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
