#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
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
    size_t cap = 0, len = 0;
    int64_t *a = NULL;
    for (int64_t i = 0; i < 2000000; i++) {
        if (len == cap) {
            cap = cap ? cap * 2 : 16;
            a = (int64_t *)realloc(a, cap * sizeof(int64_t));
        }
        a[len++] = i;
    }
    int64_t sum = 0;
    for (size_t i = 0; i < len; i++) sum += a[i];
    free(a);
    return sum;
}

static uint64_t hash_i64(int64_t k) {
    uint64_t x = (uint64_t)k * 11400714819323198485ULL;
    return x ^ (x >> 33);
}

static int64_t hashmap_100k(void) {
    size_t cap = 16, len = 0;
    int64_t *keys = (int64_t *)calloc(cap, sizeof(int64_t));
    int64_t *vals = (int64_t *)calloc(cap, sizeof(int64_t));
    uint8_t *used = (uint8_t *)calloc(cap, 1);
    for (int64_t i = 0; i < 100000; i++) {
        if ((len + 1) * 10 >= cap * 7) {
            size_t ncap = cap * 2;
            int64_t *nk = (int64_t *)calloc(ncap, sizeof(int64_t));
            int64_t *nv = (int64_t *)calloc(ncap, sizeof(int64_t));
            uint8_t *nu = (uint8_t *)calloc(ncap, 1);
            for (size_t j = 0; j < cap; j++) {
                if (used[j]) {
                    size_t idx = hash_i64(keys[j]) & (ncap - 1);
                    while (nu[idx]) idx = (idx + 1) & (ncap - 1);
                    nk[idx] = keys[j]; nv[idx] = vals[j]; nu[idx] = 1;
                }
            }
            free(keys); free(vals); free(used);
            keys = nk; vals = nv; used = nu; cap = ncap;
        }
        size_t idx = hash_i64(i) & (cap - 1);
        while (used[idx] && keys[idx] != i) idx = (idx + 1) & (cap - 1);
        if (!used[idx]) { used[idx] = 1; keys[idx] = i; len++; }
        vals[idx] = i * 3 + 1;
    }
    int64_t total = 0;
    for (int64_t i = 0; i < 100000; i++) {
        size_t idx = hash_i64(i) & (cap - 1);
        while (used[idx]) {
            if (keys[idx] == i) { total += vals[idx]; break; }
            idx = (idx + 1) & (cap - 1);
        }
    }
    free(keys); free(vals); free(used);
    return total;
}

int main(void) {
    int64_t t0 = now_ns();
    int64_t f = fib(30);
    int64_t t1 = now_ns();
    uint64_t h = fnv1a_5m();
    int64_t t2 = now_ns();
    int64_t s = array_sum_2m();
    int64_t t3 = now_ns();
    int64_t hm = hashmap_100k();
    int64_t t4 = now_ns();
    if (f != 832040 || s != 1999999000000LL || hm != 14999950000LL) return 1;
    printf("fib_us=%lld fnv_us=%lld arr_us=%lld map_us=%lld fib=%lld fnv=%llu arr=%lld map=%lld\n",
           (long long)((t1 - t0) / 1000),
           (long long)((t2 - t1) / 1000),
           (long long)((t3 - t2) / 1000),
           (long long)((t4 - t3) / 1000),
           (long long)f, (unsigned long long)h, (long long)s, (long long)hm);
    return 0;
}
