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

static int64_t seq_sum_i64(const int64_t *a, uint64_t n) {
    uint64_t s = 0;
    for (uint64_t i = 0; i < n; i++) s += (uint64_t)a[i];
    return (int64_t)s;
}

static int64_t seq_dot_i64(const int64_t *a, const int64_t *b, uint64_t n) {
    uint64_t s = 0;
    for (uint64_t i = 0; i < n; i++) s += (uint64_t)a[i] * (uint64_t)b[i];
    return (int64_t)s;
}

static uint64_t seq_fnv1a_chunked(uint64_t total_iters, uint64_t chunks) {
    uint64_t chunk = total_iters / chunks;
    uint64_t acc = 0;
    for (uint64_t k = 0; k < chunks; k++) {
        uint64_t start = k * chunk;
        uint64_t end = (k + 1 == chunks) ? total_iters : (start + chunk);
        uint64_t h = 14695981039346656037ULL;
        for (uint64_t i = start; i < end; i++) {
            h ^= ((i ^ (i >> 8)) & 255ULL);
            h *= 1099511628211ULL;
        }
        acc ^= h;
    }
    return acc;
}

int main(int argc, char **argv) {
    uint64_t n = 20000000ULL;
    uint64_t hash_iters = 80000000ULL;
    uint64_t chunks = (argc > 1) ? (uint64_t)strtoull(argv[1], NULL, 10) : 1ULL;
    if (chunks < 1) chunks = 1;

    int64_t *a = (int64_t *)malloc(n * sizeof(int64_t));
    int64_t *b = (int64_t *)malloc(n * sizeof(int64_t));
    for (uint64_t i = 0; i < n; i++) {
        a[i] = (int64_t)i;
        b[i] = (int64_t)i;
    }

    int64_t t0 = now_ns();
    int64_t s = seq_sum_i64(a, n);
    int64_t t1 = now_ns();
    int64_t d = seq_dot_i64(a, b, n);
    int64_t t2 = now_ns();
    uint64_t h = seq_fnv1a_chunked(hash_iters, chunks);
    int64_t t3 = now_ns();

    free(a);
    free(b);

    printf("threads=1 sum_us=%lld dot_us=%lld hash_us=%lld sum=%lld dot=%lld hash=%llu\n",
           (long long)((t1 - t0) / 1000),
           (long long)((t2 - t1) / 1000),
           (long long)((t3 - t2) / 1000),
           (long long)s, (long long)d, (unsigned long long)h);
    return 0;
}
