#define _POSIX_C_SOURCE 200809L
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static int64_t now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000000000LL + (int64_t)ts.tv_nsec;
}

typedef struct {
    const int64_t *a;
    const int64_t *b;
    uint64_t start;
    uint64_t end;
    uint64_t out;
} TaskArg;

static void *sum_worker(void *vp) {
    TaskArg *t = (TaskArg *)vp;
    const int64_t * restrict a = t->a;
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    uint64_t i = t->start;
    uint64_t lim = t->start + ((t->end - t->start) & ~3ULL);
    for (; i < lim; i += 4) {
        s0 += (uint64_t)a[i];
        s1 += (uint64_t)a[i + 1];
        s2 += (uint64_t)a[i + 2];
        s3 += (uint64_t)a[i + 3];
    }
    uint64_t s = s0 + s1 + s2 + s3;
    for (; i < t->end; i++) s += (uint64_t)a[i];
    t->out = s;
    return NULL;
}

static void *dot_worker(void *vp) {
    TaskArg *t = (TaskArg *)vp;
    const int64_t * restrict a = t->a;
    const int64_t * restrict b = t->b;
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    uint64_t i = t->start;
    uint64_t lim = t->start + ((t->end - t->start) & ~3ULL);
    for (; i < lim; i += 4) {
        s0 += (uint64_t)a[i] * (uint64_t)b[i];
        s1 += (uint64_t)a[i + 1] * (uint64_t)b[i + 1];
        s2 += (uint64_t)a[i + 2] * (uint64_t)b[i + 2];
        s3 += (uint64_t)a[i + 3] * (uint64_t)b[i + 3];
    }
    uint64_t s = s0 + s1 + s2 + s3;
    for (; i < t->end; i++) s += (uint64_t)a[i] * (uint64_t)b[i];
    t->out = s;
    return NULL;
}

static void *hash_worker(void *vp) {
    TaskArg *t = (TaskArg *)vp;
    uint64_t h = 14695981039346656037ULL;
    for (uint64_t i = t->start; i < t->end; i++) {
        h ^= ((i ^ (i >> 8)) & 255ULL);
        h *= 1099511628211ULL;
    }
    t->out = h;
    return NULL;
}

static int64_t run_sum(const int64_t *a, uint64_t n, uint64_t threads) {
    if (threads <= 1) {
        uint64_t s = 0;
        for (uint64_t i = 0; i < n; i++) s += (uint64_t)a[i];
        return (int64_t)s;
    }
    pthread_t *ths = (pthread_t *)malloc(threads * sizeof(pthread_t));
    TaskArg *args = (TaskArg *)malloc(threads * sizeof(TaskArg));
    uint64_t chunk = n / threads;
    for (uint64_t k = 0; k < threads; k++) {
        args[k].a = a; args[k].b = NULL;
        args[k].start = k * chunk;
        args[k].end = (k + 1 == threads) ? n : (args[k].start + chunk);
        args[k].out = 0;
        pthread_create(&ths[k], NULL, sum_worker, &args[k]);
    }
    uint64_t total = 0;
    for (uint64_t k = 0; k < threads; k++) {
        pthread_join(ths[k], NULL);
        total += args[k].out;
    }
    free(ths); free(args);
    return (int64_t)total;
}

static int64_t run_dot(const int64_t *a, const int64_t *b, uint64_t n, uint64_t threads) {
    if (threads <= 1) {
        uint64_t s = 0;
        for (uint64_t i = 0; i < n; i++) s += (uint64_t)a[i] * (uint64_t)b[i];
        return (int64_t)s;
    }
    pthread_t *ths = (pthread_t *)malloc(threads * sizeof(pthread_t));
    TaskArg *args = (TaskArg *)malloc(threads * sizeof(TaskArg));
    uint64_t chunk = n / threads;
    for (uint64_t k = 0; k < threads; k++) {
        args[k].a = a; args[k].b = b;
        args[k].start = k * chunk;
        args[k].end = (k + 1 == threads) ? n : (args[k].start + chunk);
        args[k].out = 0;
        pthread_create(&ths[k], NULL, dot_worker, &args[k]);
    }
    uint64_t total = 0;
    for (uint64_t k = 0; k < threads; k++) {
        pthread_join(ths[k], NULL);
        total += args[k].out;
    }
    free(ths); free(args);
    return (int64_t)total;
}

static uint64_t run_hash(uint64_t total_iters, uint64_t chunks, uint64_t threads) {
    uint64_t chunk = total_iters / chunks;
    if (threads <= 1) {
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
    pthread_t *ths = (pthread_t *)malloc(chunks * sizeof(pthread_t));
    TaskArg *args = (TaskArg *)malloc(chunks * sizeof(TaskArg));
    for (uint64_t k = 0; k < chunks; k++) {
        args[k].a = NULL; args[k].b = NULL;
        args[k].start = k * chunk;
        args[k].end = (k + 1 == chunks) ? total_iters : (args[k].start + chunk);
        args[k].out = 0;
        pthread_create(&ths[k], NULL, hash_worker, &args[k]);
    }
    uint64_t acc = 0;
    for (uint64_t k = 0; k < chunks; k++) {
        pthread_join(ths[k], NULL);
        acc ^= args[k].out;
    }
    free(ths); free(args);
    return acc;
}

int main(int argc, char **argv) {
    uint64_t n = 20000000ULL;
    uint64_t hash_iters = 80000000ULL;
    uint64_t chunks = (argc > 1) ? (uint64_t)strtoull(argv[1], NULL, 10) : 1ULL;
    uint64_t threads = (argc > 2) ? (uint64_t)strtoull(argv[2], NULL, 10) : 1ULL;
    if (chunks < 1) chunks = 1;
    if (threads < 1) threads = 1;

    int64_t *a = (int64_t *)malloc(n * sizeof(int64_t));
    int64_t *b = (int64_t *)malloc(n * sizeof(int64_t));
    for (uint64_t i = 0; i < n; i++) {
        a[i] = (int64_t)i;
        b[i] = (int64_t)i;
    }

    int64_t t0 = now_ns();
    int64_t s = run_sum(a, n, threads);
    int64_t t1 = now_ns();
    int64_t d = run_dot(a, b, n, threads);
    int64_t t2 = now_ns();
    uint64_t h = run_hash(hash_iters, chunks, threads);
    int64_t t3 = now_ns();

    free(a);
    free(b);

    printf("threads=%llu sum_us=%lld dot_us=%lld hash_us=%lld sum=%lld dot=%lld hash=%llu\n",
           (unsigned long long)threads,
           (long long)((t1 - t0) / 1000),
           (long long)((t2 - t1) / 1000),
           (long long)((t3 - t2) / 1000),
           (long long)s, (long long)d, (unsigned long long)h);
    return 0;
}
