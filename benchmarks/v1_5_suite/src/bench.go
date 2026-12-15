package main

import (
	"fmt"
	"os"
	"time"
)

func fib(n int64) int64 {
	if n <= 1 {
		return n
	}
	return fib(n-1) + fib(n-2)
}

func fnv1a5m() uint64 {
	var h uint64 = 14695981039346656037
	for i := uint64(0); i < 5000000; i++ {
		h ^= (i & 255)
		h *= 1099511628211
	}
	return h
}

func arraySum2m() int64 {
	var a []int64
	for i := int64(0); i < 2000000; i++ {
		a = append(a, i)
	}
	var sum int64
	for _, v := range a {
		sum += v
	}
	return sum
}

func hashmap100k() int64 {
	m := make(map[int64]int64)
	for i := int64(0); i < 100000; i++ {
		m[i] = i*3 + 1
	}
	var total int64
	for i := int64(0); i < 100000; i++ {
		total += m[i]
	}
	return total
}

func main() {
	t0 := time.Now()
	f := fib(30)
	d1 := time.Since(t0).Microseconds()
	t1 := time.Now()
	h := fnv1a5m()
	d2 := time.Since(t1).Microseconds()
	t2 := time.Now()
	s := arraySum2m()
	d3 := time.Since(t2).Microseconds()
	t3 := time.Now()
	hm := hashmap100k()
	d4 := time.Since(t3).Microseconds()
	if f != 832040 || s != 1999999000000 || hm != 14999950000 {
		os.Exit(1)
	}
	fmt.Printf("fib_us=%d fnv_us=%d arr_us=%d map_us=%d fib=%d fnv=%d arr=%d map=%d\n", d1, d2, d3, d4, f, h, s, hm)
}
