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
	a := make([]int64, 2000000)
	for i := int64(0); i < 2000000; i++ {
		a[i] = i
	}
	var sum int64
	for _, v := range a {
		sum += v
	}
	return sum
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
	if f != 832040 || s != 1999999000000 {
		os.Exit(1)
	}
	fmt.Printf("fib_us=%d fnv_us=%d arr_us=%d fib=%d fnv=%d arr=%d\n", d1, d2, d3, f, h, s)
}
