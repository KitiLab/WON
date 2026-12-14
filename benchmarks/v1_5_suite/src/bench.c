#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static int64_t now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

static int64_t fib(int64_t n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

static uint64_t fnv1a_5m(void) {
    uint64_t h = 14695981039346656037ULL;
    for (uint64_t i = 0; i < 5000000ULL; i++) {
        h ^= (i & 255ULL);
        h *= 1099511628211ULL;
    }
    return h;
}

static int64_t array_sum_2m(void) {
    int64_t *a = (int64_t *)malloc(2000000ULL * sizeof(int64_t));
    for (int64_t i = 0; i < 2000000; i++) a[i] = i;
    int64_t sum = 0;
    for (int64_t i = 0; i < 2000000; i++) sum += a[i];
    free(a);
    return sum;
}

int main(void) {
    int64_t t0 = now_ns();
    int64_t f = fib(30);
    int64_t t1 = now_ns();
    uint64_t h = fnv1a_5m();
    int64_t t2 = now_ns();
    int64_t s = array_sum_2m();
    int64_t t3 = now_ns();
    if (f != 832040 || s != 1999999000000LL) return 1;
    printf("fib_us=%lld fnv_us=%lld arr_us=%lld fib=%lld fnv=%llu arr=%lld\n",
           (long long)((t1 - t0) / 1000),
           (long long)((t2 - t1) / 1000),
           (long long)((t3 - t2) / 1000),
           (long long)f, (unsigned long long)h, (long long)s);
    return 0;
}
