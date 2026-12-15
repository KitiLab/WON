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
    a = []
    for i in range(2_000_000):
        a.append(i)
    return sum(a)

def hashmap_100k() -> int:
    m = {}
    for i in range(100_000):
        m[i] = i * 3 + 1
    total = 0
    for i in range(100_000):
        total += m.get(i, 0)
    return total

def main() -> int:
    t0 = time.monotonic_ns()
    f = fib(30)
    t1 = time.monotonic_ns()
    h = fnv1a_5m()
    t2 = time.monotonic_ns()
    s = array_sum_2m()
    t3 = time.monotonic_ns()
    hm = hashmap_100k()
    t4 = time.monotonic_ns()
    assert f == 832040 and s == 1999999000000 and hm == 14999950000
    print(f"fib_us={(t1-t0)//1000} fnv_us={(t2-t1)//1000} arr_us={(t3-t2)//1000} map_us={(t4-t3)//1000} fib={f} fnv={h} arr={s} map={hm}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
