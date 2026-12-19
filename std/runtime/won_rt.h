#ifndef WON_RUNTIME_RT_H
#define WON_RUNTIME_RT_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

#ifdef __APPLE__
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE
#endif
#endif

#ifdef __linux__
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#endif

#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L
#endif

#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <spawn.h>
#include <stdbool.h>
#include <stdatomic.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include <pthread.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <dirent.h>
#include <netdb.h>
#include <sys/time.h>
#include <sys/resource.h>
#ifdef __linux__
#ifndef _GNU_SOURCE
#define _GNU_SOURCE
#endif
#include <sys/prctl.h>
#include <sys/mman.h>
#endif
#ifdef __APPLE__
#include <crt_externs.h>
#include <mach-o/dyld.h>
#endif

extern char **environ;

#if defined(__linux__) && defined(MADV_HUGEPAGE)
typedef struct {
    void *ptr;
    size_t cap;
} WonRtHpSlot;

static WonRtHpSlot won_rt_hp_tbl[16];
static atomic_flag won_rt_hp_lock = ATOMIC_FLAG_INIT;

static inline void won_rt_hp_acquire(void) {
    while (atomic_flag_test_and_set_explicit(&won_rt_hp_lock, memory_order_acquire)) {}
}
static inline void won_rt_hp_release(void) {
    atomic_flag_clear_explicit(&won_rt_hp_lock, memory_order_release);
}
static inline size_t won_rt_hp_round2m(size_t n) {
    const size_t hp = (size_t)(2u << 20);
    if (n > SIZE_MAX - (hp - 1u)) return 0;
    return (n + hp - 1u) & ~(hp - 1u);
}
static inline void *won_rt_hp_mmap(size_t bytes) {
    size_t abytes = won_rt_hp_round2m(bytes);
    if (abytes == 0) return NULL;
    void *p = mmap(NULL, abytes, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (p == MAP_FAILED) return NULL;
    (void)madvise(p, abytes, MADV_HUGEPAGE);
    won_rt_hp_acquire();
    for (int i = 0; i < 16; i++) {
        if (won_rt_hp_tbl[i].ptr == NULL) {
            won_rt_hp_tbl[i].ptr = p;
            won_rt_hp_tbl[i].cap = abytes;
            won_rt_hp_release();
            return p;
        }
    }
    won_rt_hp_release();
    munmap(p, abytes);
    return NULL;
}
#endif

WON_RT_API void *won_rt_alloc(uint64_t bytes) {
    if (bytes == 0 || bytes > (uint64_t)PTRDIFF_MAX) {
        return NULL;
    }
#if defined(__linux__) && defined(MADV_HUGEPAGE)
    if (bytes >= (2u << 20)) {
        void *hp = won_rt_hp_mmap((size_t)bytes);
        if (hp != NULL) return hp;
    }
#endif
    return calloc(1, (size_t)bytes);
}

WON_RT_API void *won_rt_realloc(void *ptr, uint64_t new_bytes) {
    if (new_bytes > (uint64_t)PTRDIFF_MAX) {
        return NULL;
    }
    if (new_bytes == 0) {
        if (ptr != NULL) {
#if defined(__linux__) && defined(MADV_HUGEPAGE)
            if ((((uintptr_t)ptr) & 4095u) == 0u) {
                won_rt_hp_acquire();
                for (int i = 0; i < 16; i++) {
                    if (won_rt_hp_tbl[i].ptr == ptr) {
                        size_t cap = won_rt_hp_tbl[i].cap;
                        won_rt_hp_tbl[i].ptr = NULL;
                        won_rt_hp_tbl[i].cap = 0;
                        won_rt_hp_release();
                        munmap(ptr, cap);
                        return NULL;
                    }
                }
                won_rt_hp_release();
            }
#endif
            free(ptr);
        }
        return NULL;
    }
#if defined(__linux__) && defined(MADV_HUGEPAGE)
    if (ptr == NULL && new_bytes >= (2u << 20)) {
        void *hp = won_rt_hp_mmap((size_t)new_bytes);
        if (hp != NULL) return hp;
    }
    if (ptr != NULL && ((((uintptr_t)ptr) & 4095u) == 0u)) {
        won_rt_hp_acquire();
        for (int i = 0; i < 16; i++) {
            if (won_rt_hp_tbl[i].ptr == ptr) {
                size_t old_cap = won_rt_hp_tbl[i].cap;
                size_t new_cap = won_rt_hp_round2m((size_t)new_bytes);
                if (new_cap == 0) {
                    won_rt_hp_release();
                    return NULL;
                }
                if (new_cap <= old_cap) {
                    won_rt_hp_release();
                    return ptr;
                }
                void *np = mremap(ptr, old_cap, new_cap, MREMAP_MAYMOVE);
                if (np != MAP_FAILED) {
                    (void)madvise(np, new_cap, MADV_HUGEPAGE);
                    won_rt_hp_tbl[i].ptr = np;
                    won_rt_hp_tbl[i].cap = new_cap;
                    won_rt_hp_release();
                    return np;
                }
                won_rt_hp_release();
                return NULL;
            }
        }
        won_rt_hp_release();
    }
#endif
    return realloc(ptr, (size_t)new_bytes);
}

WON_RT_API void won_rt_free(void *ptr) {
    if (ptr == NULL) return;
#if defined(__linux__) && defined(MADV_HUGEPAGE)
    if ((((uintptr_t)ptr) & 4095u) == 0u) {
        won_rt_hp_acquire();
        for (int i = 0; i < 16; i++) {
            if (won_rt_hp_tbl[i].ptr == ptr) {
                size_t cap = won_rt_hp_tbl[i].cap;
                won_rt_hp_tbl[i].ptr = NULL;
                won_rt_hp_tbl[i].cap = 0;
                won_rt_hp_release();
                munmap(ptr, cap);
                return;
            }
        }
        won_rt_hp_release();
    }
#endif
    free(ptr);
}

WON_RT_API void won_rt_memcpy(void *dst, const void *src, uint64_t n) {
    if (n > 0 && dst != NULL && src != NULL) {
        memcpy(dst, src, (size_t)n);
    }
}

WON_RT_API int32_t won_rt_memcmp(const void *a, const void *b, uint64_t n) {
    if (n == 0) {
        return 0;
    }
    if (!a || !b) {
        return a == b ? 0 : (a ? 1 : -1);
    }
    int r = memcmp(a, b, (size_t)n);
    return r < 0 ? -1 : (r > 0 ? 1 : 0);
}

WON_RT_API uint8_t won_rt_byte_at(const uint8_t *p, uint64_t idx) {
    return p[idx];
}

WON_RT_API void won_rt_set_byte(uint8_t *p, uint64_t idx, uint8_t v) {
    p[idx] = v;
}

WON_RT_API uint64_t won_rt_simd_match_byte16(const uint8_t *p, uint64_t off, uint8_t tag) {
    uint64_t mask = 0;
    const uint8_t *g = p + off;
    for (int i = 0; i < 16; i++) {
        if (g[i] == tag) {
            mask |= (1ULL << i);
        }
    }
    return mask;
}

WON_RT_API uint64_t won_rt_ctz64(uint64_t x) {
    return x ? (uint64_t)__builtin_ctzll(x) : 64ULL;
}

WON_RT_API int64_t won_rt_load_i64(const uint8_t *p, uint64_t idx) {
    int64_t v = 0;
    memcpy(&v, p + (idx * 8u), sizeof(int64_t));
    return v;
}

WON_RT_API void won_rt_store_i64(uint8_t *p, uint64_t idx, int64_t v) {
    memcpy(p + (idx * 8u), &v, sizeof(int64_t));
}

WON_RT_API void *won_rt_ptr_add(void *p, uint64_t offset_bytes) {
    return (void *)(((uint8_t *)p) + offset_bytes);
}

WON_RT_API bool won_rt_ptr_is_null(const void *p) {
    return p == NULL;
}

WON_RT_API char *won_rt_cstr_dup(const uint8_t *s, uint64_t len) {
    if (len > (uint64_t)(SIZE_MAX - 1u)) {
        return NULL;
    }
    if (len > 0 && s == NULL) {
        return NULL;
    }
    if (len > 0 && memchr(s, '\0', (size_t)len) != NULL) {
        return NULL;
    }
    char *buf = (char *)malloc((size_t)len + 1u);
    if (!buf) {
        return NULL;
    }
    if (len > 0) {
        memcpy(buf, s, (size_t)len);
    }
    buf[len] = '\0';
    return buf;
}

WON_RT_API bool won_rt_file_exists(const uint8_t *path, uint64_t path_len) {
    char *cpath = won_rt_cstr_dup(path, path_len);
    if (!cpath) {
        return false;
    }
    struct stat st;
    int rc = stat(cpath, &st);
    free(cpath);
    return rc == 0;
}

WON_RT_API int32_t won_rt_mkdir_p(const uint8_t *path, uint64_t path_len) {
    char *cpath = won_rt_cstr_dup(path, path_len);
    if (!cpath) {
        return ENOMEM;
    }
    size_t n = strlen(cpath);
    if (n == 0) {
        free(cpath);
        return EINVAL;
    }
    if (n > 0 && cpath[n - 1] == '/') {
        cpath[n - 1] = '\0';
    }
    for (char *p = cpath + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            if (mkdir(cpath, 0755) != 0 && errno != EEXIST) {
                int err = errno;
                free(cpath);
                return err;
            }
            *p = '/';
        }
    }
    if (mkdir(cpath, 0755) != 0 && errno != EEXIST) {
        int err = errno;
        free(cpath);
        return err;
    }
    free(cpath);
    return 0;
}

WON_RT_API uint8_t *won_rt_file_read(const uint8_t *path, uint64_t path_len, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char *cpath = won_rt_cstr_dup(path, path_len);
    if (!cpath) {
        return NULL;
    }
    FILE *f = fopen(cpath, "rb");
    free(cpath);
    if (!f) {
        return NULL;
    }
    if (fseek(f, 0, SEEK_END) != 0) {
        fclose(f);
        return NULL;
    }
    long sz = ftell(f);
    if (sz < 0 || (uint64_t)sz >= (uint64_t)SIZE_MAX) {
        fclose(f);
        return NULL;
    }
    rewind(f);
    uint8_t *buf = (uint8_t *)malloc((size_t)sz + 1u);
    if (!buf) {
        fclose(f);
        return NULL;
    }
    size_t got = sz > 0 ? fread(buf, 1, (size_t)sz, f) : 0;
    fclose(f);
    buf[got] = '\0';
    *out_len = (uint64_t)got;
    return buf;
}

WON_RT_API int32_t won_rt_file_write(const uint8_t *path, uint64_t path_len, const uint8_t *data, uint64_t data_len) {
    char *cpath = won_rt_cstr_dup(path, path_len);
    if (!cpath) {
        return ENOMEM;
    }
    FILE *f = fopen(cpath, "wb");
    if (!f) {
        int err = errno;
        free(cpath);
        return err;
    }
    free(cpath);
    if (data_len > 0 && data != NULL) {
        size_t wrote = fwrite(data, 1, (size_t)data_len, f);
        if (wrote != (size_t)data_len) {
            int err = errno ? errno : EIO;
            fclose(f);
            return err;
        }
    }
    if (fclose(f) != 0) {
        return errno ? errno : EIO;
    }
    return 0;
}

/* args_nul: NUL-separated argument list (excluding argv[0]), prog is argv[0]. */
WON_RT_API uint8_t *won_rt_exec(
    const uint8_t *prog, uint64_t prog_len,
    const uint8_t *args_nul, uint64_t args_len,
    uint64_t *out_len, uint64_t *out_exit
) {
    *out_len = 0;
    *out_exit = UINT64_C(1);
    char *cprog = won_rt_cstr_dup(prog, prog_len);
    if (!cprog) {
        return NULL;
    }
    char *arg_copy = NULL;
    size_t argc = 1;
    if (args_len > 0 && args_nul != NULL) {
        if (args_len >= (uint64_t)SIZE_MAX) {
            free(cprog);
            return NULL;
        }
        arg_copy = (char *)malloc((size_t)args_len + 1u);
        if (!arg_copy) {
            free(cprog);
            return NULL;
        }
        memcpy(arg_copy, args_nul, (size_t)args_len);
        arg_copy[args_len] = '\0';
        for (uint64_t i = 0; i < args_len; i++) {
            if (arg_copy[i] == '\0') {
                argc++;
            }
        }
        if (arg_copy[args_len - 1] != '\0') {
            argc++;
        }
    }
    char **argv = (char **)calloc(argc + 1, sizeof(char *));
    if (!argv) {
        free(arg_copy);
        free(cprog);
        return NULL;
    }
    argv[0] = cprog;
    size_t idx = 1;
    if (arg_copy != NULL) {
        uint64_t pos = 0;
        while (pos < args_len && idx < argc) {
            argv[idx++] = arg_copy + pos;
            while (pos < args_len && arg_copy[pos] != '\0') {
                pos++;
            }
            pos++;
        }
    }
    argv[idx] = NULL;

    int pipefd[2];
    if (pipe(pipefd) != 0) {
        free(argv);
        free(arg_copy);
        free(cprog);
        return NULL;
    }

    posix_spawn_file_actions_t actions;
    posix_spawn_file_actions_init(&actions);
    posix_spawn_file_actions_addclose(&actions, pipefd[0]);
    posix_spawn_file_actions_adddup2(&actions, pipefd[1], STDOUT_FILENO);
    posix_spawn_file_actions_adddup2(&actions, pipefd[1], STDERR_FILENO);
    posix_spawn_file_actions_addclose(&actions, pipefd[1]);

    pid_t pid = 0;
    int rc = posix_spawnp(&pid, cprog, &actions, NULL, argv, environ);
    posix_spawn_file_actions_destroy(&actions);
    close(pipefd[1]);
    free(argv);
    free(arg_copy);
    free(cprog);

    if (rc != 0) {
        close(pipefd[0]);
        return NULL;
    }

    size_t cap = 4096;
    size_t total = 0;
    uint8_t *buf = (uint8_t *)malloc(cap);
    if (!buf) {
        close(pipefd[0]);
        waitpid(pid, NULL, 0);
        return NULL;
    }
    for (;;) {
        if (total + 1024 > cap) {
            if (cap > (SIZE_MAX / 2u)) {
                free(buf);
                close(pipefd[0]);
                waitpid(pid, NULL, 0);
                return NULL;
            }
            cap *= 2;
            uint8_t *nb = (uint8_t *)realloc(buf, cap);
            if (!nb) {
                free(buf);
                close(pipefd[0]);
                waitpid(pid, NULL, 0);
                return NULL;
            }
            buf = nb;
        }
        ssize_t n = read(pipefd[0], buf + total, cap - total - 1);
        if (n < 0) {
            if (errno == EINTR) continue;
            break;
        }
        if (n == 0) {
            break;
        }
        total += (size_t)n;
    }
    close(pipefd[0]);
    if (buf) {
        buf[total] = '\0';
    }
    if (out_len) *out_len = (uint64_t)total;

    int status = 0;
    pid_t wr;
    do {
        wr = waitpid(pid, &status, 0);
    } while (wr < 0 && errno == EINTR);
    if (wr < 0) {
        *out_exit = UINT64_C(1);
    } else if (WIFEXITED(status)) {
        *out_exit = (uint64_t)WEXITSTATUS(status);
    } else {
        *out_exit = UINT64_C(1);
    }
    return buf;
}

WON_RT_API uint64_t won_rt_now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * UINT64_C(1000000000) + (uint64_t)ts.tv_nsec;
}

WON_RT_API int32_t won_rt_argc(void) {
#ifdef __APPLE__
    return (int32_t)(*_NSGetArgc());
#else
    FILE *f = fopen("/proc/self/cmdline", "rb");
    if (!f) {
        return 0;
    }
    int32_t count = 0;
    int ch = 0;
    while ((ch = fgetc(f)) != EOF) {
        if (ch == '\0') {
            count++;
        }
    }
    fclose(f);
    return count;
#endif
}

WON_RT_API const uint8_t *won_rt_argv_ptr(int32_t idx) {
    if (idx < 0) {
        return (const uint8_t *)"";
    }
#ifdef __APPLE__
    int c = *_NSGetArgc();
    char **v = *_NSGetArgv();
    if (idx >= c || !v[idx]) {
        return (const uint8_t *)"";
    }
    return (const uint8_t *)v[idx];
#else
    static char buf[65536];
    static size_t total = 0;
    static int init_state = 0; /* 0=uninit, 1=loading, 2=ready */
    if (__atomic_load_n(&init_state, __ATOMIC_ACQUIRE) != 2) {
        int expected = 0;
        if (__atomic_compare_exchange_n(&init_state, &expected, 1, 0, __ATOMIC_ACQ_REL, __ATOMIC_ACQUIRE)) {
            FILE *f = fopen("/proc/self/cmdline", "rb");
            if (f) {
                total = fread(buf, 1, sizeof(buf) - 1, f);
                fclose(f);
                buf[total] = '\0';
            }
            __atomic_store_n(&init_state, 2, __ATOMIC_RELEASE);
        } else {
            while (__atomic_load_n(&init_state, __ATOMIC_ACQUIRE) != 2) {
                /* spin briefly while another thread finishes reading /proc/self/cmdline */
            }
        }
    }
    int32_t cur = 0;
    size_t pos = 0;
    while (pos < total) {
        if (cur == idx) {
            return (const uint8_t *)(buf + pos);
        }
        while (pos < total && buf[pos] != '\0') {
            pos++;
        }
        pos++;
        cur++;
    }
    return (const uint8_t *)"";
#endif
}

WON_RT_API uint64_t won_rt_argv_len(int32_t idx) {
    const char *s = (const char *)won_rt_argv_ptr(idx);
    return (uint64_t)strlen(s);
}

WON_RT_API int32_t won_rt_host_target_code(void) {
#if defined(__APPLE__) && defined(__aarch64__)
    return 3; /* macos-arm64 */
#elif defined(__APPLE__) && defined(__x86_64__)
    return 2; /* macos-x86_64 */
#elif defined(__linux__) && defined(__aarch64__)
    return 4; /* linux-arm64-gnu */
#else
    return 1; /* linux-x86_64-gnu */
#endif
}

WON_RT_API void won_rt_write_stdout(const uint8_t *buf, uint64_t len) {
    if (buf != NULL && len > 0) {
        fwrite(buf, 1, (size_t)len, stdout);
    }
}


/* ============================================================================
 * Phase 3 Runtime: Zero-GIL Structured Concurrency (ADR-008), Env & TCP Net
 * ============================================================================ */

typedef struct {
    int64_t val;
} won_rt_atomic_i64_t;

WON_RT_API void *won_rt_atomic_new(int64_t init) {
    won_rt_atomic_i64_t *a = (won_rt_atomic_i64_t *)calloc(1, sizeof(won_rt_atomic_i64_t));
    if (a) {
        __atomic_store_n(&a->val, init, __ATOMIC_SEQ_CST);
    }
    return (void *)a;
}

WON_RT_API int64_t won_rt_atomic_load(void *p) {
    if (!p) return 0;
    return __atomic_load_n(&((won_rt_atomic_i64_t *)p)->val, __ATOMIC_SEQ_CST);
}

WON_RT_API void won_rt_atomic_store(void *p, int64_t v) {
    if (!p) return;
    __atomic_store_n(&((won_rt_atomic_i64_t *)p)->val, v, __ATOMIC_SEQ_CST);
}

WON_RT_API int64_t won_rt_atomic_fetch_add(void *p, int64_t delta) {
    if (!p) return 0;
    return __atomic_fetch_add(&((won_rt_atomic_i64_t *)p)->val, delta, __ATOMIC_SEQ_CST);
}

WON_RT_API void won_rt_atomic_free(void *p) {
    free(p);
}

typedef struct {
    pthread_mutex_t mu;
    int64_t val;
} won_rt_mutex_i64_t;

WON_RT_API void *won_rt_mutex_new(int64_t init) {
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)calloc(1, sizeof(won_rt_mutex_i64_t));
    if (m) {
        pthread_mutex_init(&m->mu, NULL);
        m->val = init;
    }
    return (void *)m;
}

WON_RT_API int64_t won_rt_mutex_get(void *p) {
    if (!p) return 0;
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)p;
    pthread_mutex_lock(&m->mu);
    int64_t v = m->val;
    pthread_mutex_unlock(&m->mu);
    return v;
}

WON_RT_API int64_t won_rt_mutex_add(void *p, int64_t delta) {
    if (!p) return 0;
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)p;
    pthread_mutex_lock(&m->mu);
    m->val += delta;
    int64_t v = m->val;
    pthread_mutex_unlock(&m->mu);
    return v;
}

WON_RT_API void won_rt_mutex_free(void *p) {
    if (!p) return;
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)p;
    pthread_mutex_destroy(&m->mu);
    free(m);
}

typedef struct {
    pthread_mutex_t mu;
    pthread_cond_t not_empty;
    pthread_cond_t not_full;
    int64_t *buf;
    uint64_t cap;
    uint64_t head;
    uint64_t tail;
    uint64_t count;
    bool closed;
} won_rt_chan_i64_t;

WON_RT_API void *won_rt_chan_new(uint64_t cap) {
    if (cap == 0) cap = 1;
    won_rt_chan_i64_t *c = (won_rt_chan_i64_t *)calloc(1, sizeof(won_rt_chan_i64_t));
    if (!c) return NULL;
    c->buf = (int64_t *)calloc((size_t)cap, sizeof(int64_t));
    if (!c->buf) {
        free(c);
        return NULL;
    }
    c->cap = cap;
    pthread_mutex_init(&c->mu, NULL);
    pthread_cond_init(&c->not_empty, NULL);
    pthread_cond_init(&c->not_full, NULL);
    return (void *)c;
}

WON_RT_API bool won_rt_chan_send(void *p, int64_t v) {
    if (!p) return false;
    won_rt_chan_i64_t *c = (won_rt_chan_i64_t *)p;
    pthread_mutex_lock(&c->mu);
    while (c->count == c->cap && !c->closed) {
        pthread_cond_wait(&c->not_full, &c->mu);
    }
    if (c->closed) {
        pthread_mutex_unlock(&c->mu);
        return false;
    }
    c->buf[c->tail] = v;
    c->tail = (c->tail + 1) % c->cap;
    c->count++;
    pthread_cond_signal(&c->not_empty);
    pthread_mutex_unlock(&c->mu);
    return true;
}

WON_RT_API bool won_rt_chan_recv(void *p, int64_t *out) {
    if (!p) return false;
    won_rt_chan_i64_t *c = (won_rt_chan_i64_t *)p;
    pthread_mutex_lock(&c->mu);
    while (c->count == 0 && !c->closed) {
        pthread_cond_wait(&c->not_empty, &c->mu);
    }
    if (c->count == 0 && c->closed) {
        pthread_mutex_unlock(&c->mu);
        return false;
    }
    int64_t v = c->buf[c->head];
    c->head = (c->head + 1) % c->cap;
    c->count--;
    if (out) *out = v;
    pthread_cond_signal(&c->not_full);
    pthread_mutex_unlock(&c->mu);
    return true;
}

WON_RT_API void won_rt_chan_close(void *p) {
    if (!p) return;
    won_rt_chan_i64_t *c = (won_rt_chan_i64_t *)p;
    pthread_mutex_lock(&c->mu);
    c->closed = true;
    pthread_cond_broadcast(&c->not_empty);
    pthread_cond_broadcast(&c->not_full);
    pthread_mutex_unlock(&c->mu);
}

WON_RT_API void won_rt_chan_free(void *p) {
    if (!p) return;
    won_rt_chan_i64_t *c = (won_rt_chan_i64_t *)p;
    pthread_mutex_destroy(&c->mu);
    pthread_cond_destroy(&c->not_empty);
    pthread_cond_destroy(&c->not_full);
    free(c->buf);
    free(c);
}

typedef int64_t (*won_rt_worker_fn)(int64_t);
typedef void (*won_rt_ptr_worker_fn)(void *);

typedef struct {
    pthread_t tid;
    won_rt_worker_fn fn;
    won_rt_ptr_worker_fn ptr_fn;
    void *ptr_arg;
    int64_t arg;
    int64_t result;
} won_rt_task_t;

WON_RT_API void *won_rt_task_trampoline(void *raw) {
    won_rt_task_t *t = (won_rt_task_t *)raw;
    if (t->ptr_fn) {
        t->ptr_fn(t->ptr_arg);
        t->result = 0;
    } else {
        t->result = t->fn(t->arg);
    }
    return NULL;
}

WON_RT_API void *won_rt_spawn_ptr(won_rt_ptr_worker_fn fn, void *arg) {
    won_rt_task_t *t = (won_rt_task_t *)calloc(1, sizeof(won_rt_task_t));
    if (!t) return NULL;
    t->ptr_fn = fn;
    t->ptr_arg = arg;
    if (pthread_create(&t->tid, NULL, won_rt_task_trampoline, t) != 0) {
        free(t);
        return NULL;
    }
    return (void *)t;
}

WON_RT_API void *won_rt_spawn(won_rt_worker_fn fn, int64_t arg) {
    won_rt_task_t *t = (won_rt_task_t *)calloc(1, sizeof(won_rt_task_t));
    if (!t) return NULL;
    t->fn = fn;
    t->arg = arg;
    if (pthread_create(&t->tid, NULL, won_rt_task_trampoline, t) != 0) {
        free(t);
        return NULL;
    }
    return (void *)t;
}

WON_RT_API int64_t won_rt_join(void *raw) {
    if (!raw) return 0;
    won_rt_task_t *t = (won_rt_task_t *)raw;
    pthread_join(t->tid, NULL);
    int64_t res = t->result;
    free(t);
    return res;
}

typedef struct {
    won_rt_task_t **tasks;
    uint64_t len;
    uint64_t cap;
} won_rt_scope_t;

WON_RT_API void *won_rt_scope_new(void) {
    return calloc(1, sizeof(won_rt_scope_t));
}

WON_RT_API bool won_rt_scope_spawn(void *raw, won_rt_worker_fn fn, int64_t arg) {
    if (!raw) return false;
    won_rt_scope_t *s = (won_rt_scope_t *)raw;
    won_rt_task_t *t = (won_rt_task_t *)won_rt_spawn(fn, arg);
    if (!t) return false;
    if (s->len == s->cap) {
        if (s->cap > (uint64_t)(SIZE_MAX / sizeof(won_rt_task_t *) / 2u)) {
            won_rt_join(t);
            return false;
        }
        uint64_t ncap = s->cap == 0 ? 8 : s->cap * 2;
        won_rt_task_t **nt = (won_rt_task_t **)realloc(s->tasks, (size_t)ncap * sizeof(won_rt_task_t *));
        if (!nt) {
            won_rt_join(t);
            return false;
        }
        s->tasks = nt;
        s->cap = ncap;
    }
    s->tasks[s->len++] = t;
    return true;
}

WON_RT_API bool won_rt_scope_spawn_ptr(void *raw, won_rt_ptr_worker_fn fn, void *arg) {
    if (!raw) return false;
    won_rt_scope_t *s = (won_rt_scope_t *)raw;
    won_rt_task_t *t = (won_rt_task_t *)won_rt_spawn_ptr(fn, arg);
    if (!t) return false;
    if (s->len == s->cap) {
        if (s->cap > (uint64_t)(SIZE_MAX / sizeof(won_rt_task_t *) / 2u)) {
            won_rt_join(t);
            return false;
        }
        uint64_t ncap = s->cap == 0 ? 8 : s->cap * 2;
        won_rt_task_t **nt = (won_rt_task_t **)realloc(s->tasks, (size_t)ncap * sizeof(won_rt_task_t *));
        if (!nt) {
            won_rt_join(t);
            return false;
        }
        s->tasks = nt;
        s->cap = ncap;
    }
    s->tasks[s->len++] = t;
    return true;
}

WON_RT_API int64_t won_rt_scope_join_all(void *raw) {
    if (!raw) return 0;
    won_rt_scope_t *s = (won_rt_scope_t *)raw;
    int64_t sum = 0;
    for (uint64_t i = 0; i < s->len; i++) {
        sum += won_rt_join(s->tasks[i]);
    }
    free(s->tasks);
    free(s);
    return sum;
}

WON_RT_API uint8_t *won_rt_getenv(const uint8_t *name, uint64_t name_len, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char *cname = won_rt_cstr_dup(name, name_len);
    if (!cname) return NULL;
    const char *v = getenv(cname);
    free(cname);
    if (!v) return NULL;
    size_t n = strlen(v);
    uint8_t *buf = (uint8_t *)malloc(n + 1);
    if (!buf) return NULL;
    memcpy(buf, v, n + 1);
    if (out_len) *out_len = (uint64_t)n;
    return buf;
}

WON_RT_API uint8_t *won_rt_getcwd(uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char tmp[4096];
    if (!getcwd(tmp, sizeof(tmp))) return NULL;
    size_t n = strlen(tmp);
    uint8_t *buf = (uint8_t *)malloc(n + 1);
    if (!buf) return NULL;
    memcpy(buf, tmp, n + 1);
    if (out_len) *out_len = (uint64_t)n;
    return buf;
}

WON_RT_API int32_t won_rt_tcp_listen(int32_t port, int32_t *out_port) {
    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) return -1;
    int opt = 1;
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));
    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(UINT32_C(0x7f000001));
    addr.sin_port = htons((uint16_t)port);
    if (bind(fd, (struct sockaddr *)&addr, sizeof(addr)) != 0) {
        close(fd);
        return -1;
    }
    if (listen(fd, 16) != 0) {
        close(fd);
        return -1;
    }
    if (out_port) {
        socklen_t alen = sizeof(addr);
        if (getsockname(fd, (struct sockaddr *)&addr, &alen) == 0) {
            *out_port = (int32_t)ntohs(addr.sin_port);
        }
    }
    return fd;
}

WON_RT_API void won_rt_disable_sigpipe(int fd) {
#ifdef SO_NOSIGPIPE
    int one = 1;
    (void)setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &one, sizeof(one));
#else
    (void)fd;
#endif
}

WON_RT_API int32_t won_rt_tcp_accept(int32_t listen_fd) {
    if (listen_fd < 0) return -1;
    int fd = accept(listen_fd, NULL, NULL);
    if (fd >= 0) won_rt_disable_sigpipe(fd);
    return fd;
}

WON_RT_API int32_t won_rt_tcp_connect(int32_t port) {
    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) return -1;
    won_rt_disable_sigpipe(fd);
    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(UINT32_C(0x7f000001));
    addr.sin_port = htons((uint16_t)port);
    if (connect(fd, (struct sockaddr *)&addr, sizeof(addr)) != 0) {
        close(fd);
        return -1;
    }
    return fd;
}

WON_RT_API int64_t won_rt_tcp_send(int32_t fd, const uint8_t *buf, uint64_t len) {
    if (fd < 0 || (!buf && len > 0)) return -1;
#ifdef MSG_NOSIGNAL
    int flags = MSG_NOSIGNAL;
#else
    int flags = 0;
#endif
    return (int64_t)send(fd, buf, (size_t)len, flags);
}

WON_RT_API int64_t won_rt_tcp_recv(int32_t fd, uint8_t *buf, uint64_t cap) {
    if (fd < 0 || !buf || cap == 0) return -1;
    return (int64_t)recv(fd, buf, (size_t)cap, 0);
}

WON_RT_API void won_rt_tcp_close(int32_t fd) {
    if (fd >= 0) close(fd);
}


/* ============================================================================
 * Phase 4 Runtime: OS Process Hardening & Sandboxing (Linux prctl/rlimit, macOS rlimit)
 * ============================================================================ */

WON_RT_API int *won_rt_sandbox_state_ptr(void) {
    static int hardened = 0;
    return &hardened;
}

WON_RT_API bool won_rt_sandbox_no_new_privs(void) {
#if defined(__linux__) && defined(PR_SET_NO_NEW_PRIVS)
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) == 0) {
        __atomic_store_n(won_rt_sandbox_state_ptr(), 1, __ATOMIC_RELEASE);
        return true;
    }
    return false;
#else
    struct rlimit rl;
    rl.rlim_cur = 0;
    rl.rlim_max = 0;
    if (setrlimit(RLIMIT_CORE, &rl) == 0) {
        __atomic_store_n(won_rt_sandbox_state_ptr(), 1, __ATOMIC_RELEASE);
        return true;
    }
    return false;
#endif
}

WON_RT_API bool won_rt_sandbox_harden_process(void) {
    bool ok = won_rt_sandbox_no_new_privs();
    struct rlimit rl;
    rl.rlim_cur = 0;
    rl.rlim_max = 0;
    if (setrlimit(RLIMIT_CORE, &rl) == 0) {
        __atomic_store_n(won_rt_sandbox_state_ptr(), 1, __ATOMIC_RELEASE);
    } else {
        ok = false;
    }
    return ok;
}

WON_RT_API bool won_rt_sandbox_is_hardened(void) {
    return __atomic_load_n(won_rt_sandbox_state_ptr(), __ATOMIC_ACQUIRE) != 0;
}

WON_RT_API int32_t won_rt_sandbox_backend_code(void) {
#if defined(__linux__) && defined(PR_SET_NO_NEW_PRIVS)
    return 1; /* linux-prctl-rlimit */
#elif defined(__APPLE__)
    return 2; /* macos-rlimit */
#else
    return 0; /* posix-rlimit */
#endif
}

/* v1.1 Ergonomics: stdin line reader & numeric string formatting/parsing */
WON_RT_API uint8_t *won_rt_read_stdin_line(uint64_t *out_len) {
    if (out_len) *out_len = 0;
    size_t cap = 128;
    size_t len = 0;
    uint8_t *buf = (uint8_t *)malloc(cap);
    if (!buf) return NULL;
    int ch = 0;
    while ((ch = fgetc(stdin)) != EOF) {
        if (ch == '\n') break;
        if (len + 1 >= cap) {
            if (cap > (64u * 1024u * 1024u) / 2u) { free(buf); return NULL; }
            cap *= 2;
            uint8_t *nb = (uint8_t *)realloc(buf, cap);
            if (!nb) { free(buf); return NULL; }
            buf = nb;
        }
        buf[len++] = (uint8_t)ch;
    }
    if (ch == EOF && len == 0) {
        free(buf);
        return NULL;
    }
    if (len > 0 && buf[len - 1] == '\r') {
        len--;
    }
    buf[len] = 0;
    if (out_len) *out_len = (uint64_t)len;
    return buf;
}

WON_RT_API uint8_t *won_rt_read_stdin_exact(uint64_t n, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    if (n > (uint64_t)(SIZE_MAX - 1u)) return NULL;
    uint8_t *buf = (uint8_t *)malloc((size_t)n + 1u);
    if (!buf) return NULL;
    size_t got = 0;
    if (n > 0) {
        got = fread(buf, 1, (size_t)n, stdin);
    }
    buf[got] = 0;
    if (out_len) *out_len = (uint64_t)got;
    return buf;
}

WON_RT_API uint64_t won_rt_i64_to_str(int64_t v, uint8_t *buf, uint64_t cap) {
    if (!buf || cap == 0) return 0;
    int n = snprintf((char *)buf, (size_t)cap, "%lld", (long long)v);
    if (n < 0) return 0;
    if ((uint64_t)n >= cap) return cap - 1;
    return (uint64_t)n;
}

WON_RT_API uint64_t won_rt_f64_to_str(double v, uint8_t *buf, uint64_t cap) {
    if (!buf || cap == 0) return 0;
    int n = snprintf((char *)buf, (size_t)cap, "%g", v);
    if (n < 0) return 0;
    if ((uint64_t)n >= cap) return cap - 1;
    return (uint64_t)n;
}

WON_RT_API bool won_rt_parse_i64(const uint8_t *p, uint64_t len, int64_t *out) {
    if (!p || len == 0 || len > 63 || !out) return false;
    char tmp[64];
    memcpy(tmp, p, (size_t)len);
    tmp[len] = '\0';
    char *end = NULL;
    errno = 0;
    long long v = strtoll(tmp, &end, 10);
    if (errno != 0 || end == tmp || *end != '\0') return false;
    *out = (int64_t)v;
    return true;
}

WON_RT_API bool won_rt_parse_f64(const uint8_t *p, uint64_t len, double *out) {
    if (!p || len == 0 || len > 127 || !out) return false;
    char tmp[128];
    memcpy(tmp, p, (size_t)len);
    tmp[len] = '\0';
    char *end = NULL;
    errno = 0;
    double v = strtod(tmp, &end);
    if (errno != 0 || end == tmp || *end != '\0') return false;
    *out = v;
    return true;
}


/* v1.2 Generics Runtime: Raw Mutex/Condvar, Atomic Arc Refcount, Generic Hashing */
WON_RT_API uint64_t won_rt_hash_u64(uint64_t x) {
    x = x * UINT64_C(0x9e3779b97f4a7c15);
    return x ^ (x >> 33);
}

WON_RT_API uint64_t won_rt_hash_bytes(const uint8_t *p, uint64_t len) {
    uint64_t h = UINT64_C(14695981039346656037);
    for (uint64_t i = 0; i < len; i++) {
        h ^= (uint64_t)p[i];
        h *= UINT64_C(1099511628211);
    }
    return h;
}

WON_RT_API void *won_rt_raw_mutex_new(void) {
    pthread_mutex_t *m = (pthread_mutex_t *)calloc(1, sizeof(pthread_mutex_t));
    if (!m) return NULL;
    if (pthread_mutex_init(m, NULL) != 0) {
        free(m);
        return NULL;
    }
    return (void *)m;
}

WON_RT_API void won_rt_raw_mutex_lock(void *raw) {
    if (raw) pthread_mutex_lock((pthread_mutex_t *)raw);
}

WON_RT_API void won_rt_raw_mutex_unlock(void *raw) {
    if (raw) pthread_mutex_unlock((pthread_mutex_t *)raw);
}

WON_RT_API void won_rt_raw_mutex_free(void *raw) {
    if (!raw) return;
    pthread_mutex_destroy((pthread_mutex_t *)raw);
    free(raw);
}

WON_RT_API void *won_rt_raw_cond_new(void) {
    pthread_cond_t *c = (pthread_cond_t *)calloc(1, sizeof(pthread_cond_t));
    if (!c) return NULL;
    if (pthread_cond_init(c, NULL) != 0) {
        free(c);
        return NULL;
    }
    return (void *)c;
}

WON_RT_API void won_rt_raw_cond_wait(void *c, void *m) {
    if (c && m) pthread_cond_wait((pthread_cond_t *)c, (pthread_mutex_t *)m);
}

WON_RT_API void won_rt_raw_cond_signal(void *c) {
    if (c) pthread_cond_signal((pthread_cond_t *)c);
}

WON_RT_API void won_rt_raw_cond_broadcast(void *c) {
    if (c) pthread_cond_broadcast((pthread_cond_t *)c);
}

WON_RT_API void won_rt_raw_cond_free(void *c) {
    if (!c) return;
    pthread_cond_destroy((pthread_cond_t *)c);
    free(c);
}

WON_RT_API uint64_t won_rt_arc_inc(uint64_t *rc) {
    return __atomic_fetch_add(rc, UINT64_C(1), __ATOMIC_RELAXED);
}

WON_RT_API uint64_t won_rt_arc_dec(uint64_t *rc) {
    return __atomic_fetch_sub(rc, UINT64_C(1), __ATOMIC_ACQ_REL);
}

WON_RT_API uint64_t won_rt_arc_load(const uint64_t *rc) {
    return __atomic_load_n(rc, __ATOMIC_ACQUIRE);
}


/* ============================================================================
 * v1.3 Runtime: Time, Rand (CSPRNG), Extended Filesystem, DNS/TCP/UDP Sockets
 * ============================================================================ */

WON_RT_API int64_t won_rt_time_unix_ms(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_REALTIME, &ts) != 0) return 0;
    return (int64_t)ts.tv_sec * INT64_C(1000) + (int64_t)(ts.tv_nsec / 1000000L);
}

WON_RT_API int64_t won_rt_time_unix_ns(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_REALTIME, &ts) != 0) return 0;
    return (int64_t)ts.tv_sec * INT64_C(1000000000) + (int64_t)ts.tv_nsec;
}

WON_RT_API int64_t won_rt_time_monotonic_ns(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) return 0;
    return (int64_t)ts.tv_sec * INT64_C(1000000000) + (int64_t)ts.tv_nsec;
}

WON_RT_API void won_rt_time_sleep_ms(uint64_t ms) {
    struct timespec req;
    req.tv_sec = (time_t)(ms / 1000ULL);
    req.tv_nsec = (long)((ms % 1000ULL) * 1000000ULL);
    while (nanosleep(&req, &req) == -1 && errno == EINTR) {}
}

WON_RT_API bool won_rt_rand_os_bytes(uint8_t *buf, uint64_t len) {
    if (!buf && len > 0) return false;
    if (len == 0) return true;
    int fd = open("/dev/urandom", O_RDONLY);
    if (fd < 0) return false;
    uint64_t got = 0;
    while (got < len) {
        ssize_t n = read(fd, buf + got, (size_t)(len - got));
        if (n <= 0) {
            if (n < 0 && errno == EINTR) continue;
            close(fd);
            return false;
        }
        got += (uint64_t)n;
    }
    close(fd);
    return true;
}

WON_RT_API bool won_rt_rand_os_u64(uint64_t *out) {
    if (!out) return false;
    uint64_t v = 0;
    if (!won_rt_rand_os_bytes((uint8_t *)&v, sizeof(v))) return false;
    *out = v;
    return true;
}

WON_RT_API bool won_rt_fs_is_file(const uint8_t *path, uint64_t plen) {
    char *cp = won_rt_cstr_dup(path, plen);
    if (!cp) return false;
    struct stat st;
    bool ok = (stat(cp, &st) == 0) && S_ISREG(st.st_mode);
    free(cp);
    return ok;
}

WON_RT_API bool won_rt_fs_is_dir(const uint8_t *path, uint64_t plen) {
    char *cp = won_rt_cstr_dup(path, plen);
    if (!cp) return false;
    struct stat st;
    bool ok = (stat(cp, &st) == 0) && S_ISDIR(st.st_mode);
    free(cp);
    return ok;
}

WON_RT_API int64_t won_rt_fs_file_size(const uint8_t *path, uint64_t plen) {
    char *cp = won_rt_cstr_dup(path, plen);
    if (!cp) return -1;
    struct stat st;
    int64_t sz = (stat(cp, &st) == 0) ? (int64_t)st.st_size : -1;
    free(cp);
    return sz;
}

WON_RT_API int32_t won_rt_fs_remove(const uint8_t *path, uint64_t plen) {
    char *cp = won_rt_cstr_dup(path, plen);
    if (!cp) return -1;
    int rc = unlink(cp);
    if (rc != 0) rc = rmdir(cp);
    free(cp);
    return rc == 0 ? 0 : -1;
}

WON_RT_API int32_t won_rt_fs_rename(const uint8_t *oldp, uint64_t olen, const uint8_t *newp, uint64_t nlen) {
    char *co = won_rt_cstr_dup(oldp, olen);
    char *cn = won_rt_cstr_dup(newp, nlen);
    if (!co || !cn) {
        free(co);
        free(cn);
        return -1;
    }
    int rc = rename(co, cn);
    free(co);
    free(cn);
    return rc == 0 ? 0 : -1;
}

WON_RT_API int32_t won_rt_fs_append(const uint8_t *path, uint64_t plen, const uint8_t *data, uint64_t dlen) {
    char *cp = won_rt_cstr_dup(path, plen);
    if (!cp) return -1;
    FILE *fp = fopen(cp, "ab");
    free(cp);
    if (!fp) return -1;
    size_t w = (dlen > 0 && data) ? fwrite(data, 1, (size_t)dlen, fp) : 0;
    int rc = fclose(fp);
    return (w == (size_t)dlen && rc == 0) ? 0 : -1;
}

WON_RT_API int won_rt_cstr_cmp(const void *a, const void *b) {
    const char *sa = *(const char *const *)a;
    const char *sb = *(const char *const *)b;
    return strcmp(sa, sb);
}

WON_RT_API uint8_t *won_rt_fs_list_dir(const uint8_t *path, uint64_t plen, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char *cp = won_rt_cstr_dup(path, plen);
    if (!cp) return NULL;
    DIR *dir = opendir(cp);
    free(cp);
    if (!dir) return NULL;
    char **names = NULL;
    size_t count = 0, cap = 0;
    struct dirent *ent = NULL;
    while ((ent = readdir(dir)) != NULL) {
        if (strcmp(ent->d_name, ".") == 0 || strcmp(ent->d_name, "..") == 0) continue;
        if (count == cap) {
            size_t ncap = cap == 0 ? 16 : cap * 2;
            if (ncap > SIZE_MAX / sizeof(char *)) {
                for (size_t i = 0; i < count; i++) free(names[i]);
                free(names);
                closedir(dir);
                return NULL;
            }
            char **nn = (char **)realloc(names, ncap * sizeof(char *));
            if (!nn) {
                for (size_t i = 0; i < count; i++) free(names[i]);
                free(names);
                closedir(dir);
                return NULL;
            }
            names = nn;
            cap = ncap;
        }
        size_t nl = strlen(ent->d_name);
        char *dup = (char *)malloc(nl + 1);
        if (!dup) {
            for (size_t i = 0; i < count; i++) free(names[i]);
            free(names);
            closedir(dir);
            return NULL;
        }
        memcpy(dup, ent->d_name, nl + 1);
        names[count++] = dup;
    }
    closedir(dir);
    if (count > 1) qsort(names, count, sizeof(char *), won_rt_cstr_cmp);
    size_t total = 0;
    for (size_t i = 0; i < count; i++) total += strlen(names[i]) + (i + 1 < count ? 1 : 0);
    uint8_t *buf = (uint8_t *)malloc(total + 1);
    if (!buf) {
        for (size_t i = 0; i < count; i++) free(names[i]);
        free(names);
        return NULL;
    }
    size_t pos = 0;
    for (size_t i = 0; i < count; i++) {
        size_t nl = strlen(names[i]);
        memcpy(buf + pos, names[i], nl);
        pos += nl;
        if (i + 1 < count) buf[pos++] = '\n';
        free(names[i]);
    }
    free(names);
    buf[pos] = '\0';
    if (out_len) *out_len = (uint64_t)pos;
    return buf;
}

WON_RT_API uint8_t *won_rt_fs_temp_path(const uint8_t *prefix, uint64_t plen, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    const char *base_tmp = getenv("TMPDIR");
    if (!base_tmp || base_tmp[0] == '\0') base_tmp = "/tmp";
    size_t btlen = strlen(base_tmp);
    while (btlen > 1 && base_tmp[btlen - 1] == '/') btlen--;
    char pdir[256];
    bool dir_ok = false;
    for (int attempt = 0; attempt < 32; attempt++) {
        uint64_t dr = 0;
        if (!won_rt_rand_os_u64(&dr)) dr = (uint64_t)won_rt_time_monotonic_ns() ^ ((uint64_t)attempt << 32);
        int pn = snprintf(pdir, sizeof(pdir), "%.*s/won_priv_%ld_%016llx", (int)btlen, base_tmp, (long)getpid(), (unsigned long long)dr);
        if (pn <= 0 || (size_t)pn >= sizeof(pdir)) break;
        if (mkdir(pdir, 0700) == 0) { dir_ok = true; break; }
        if (errno != EEXIST) break;
    }
    if (!dir_ok) return NULL;
    char clean_pfx[64];
    size_t clen = 0;
    if (prefix && plen > 0) {
        for (uint64_t i = 0; i < plen && clen < sizeof(clean_pfx) - 1u; i++) {
            unsigned char ch = prefix[i];
            if ((ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') ||
                (ch >= '0' && ch <= '9') || ch == '_' || ch == '-') {
                clean_pfx[clen++] = (char)ch;
            }
        }
    }
    if (clen == 0) {
        memcpy(clean_pfx, "won_tmp", 7);
        clen = 7;
    }
    clean_pfx[clen] = '\0';
    uint64_t r = 0;
    if (!won_rt_rand_os_u64(&r)) r = (uint64_t)won_rt_time_monotonic_ns();
    char tmp[512];
    int n = snprintf(tmp, sizeof(tmp), "%s/%s_%016llx", pdir, clean_pfx, (unsigned long long)r);
    if (n <= 0) return NULL;
    size_t slen = (size_t)n >= sizeof(tmp) ? sizeof(tmp) - 1 : (size_t)n;
    uint8_t *buf = (uint8_t *)malloc(slen + 1);
    if (!buf) return NULL;
    memcpy(buf, tmp, slen);
    buf[slen] = '\0';
    if (out_len) *out_len = (uint64_t)slen;
    return buf;
}

WON_RT_API int32_t won_rt_tcp_set_timeout(int32_t fd, int32_t read_ms, int32_t write_ms) {
    if (fd < 0) return -1;
    if (read_ms >= 0) {
        struct timeval tv;
        tv.tv_sec = read_ms / 1000;
        tv.tv_usec = (read_ms % 1000) * 1000;
        if (setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv)) != 0) return -1;
    }
    if (write_ms >= 0) {
        struct timeval tv;
        tv.tv_sec = write_ms / 1000;
        tv.tv_usec = (write_ms % 1000) * 1000;
        if (setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &tv, sizeof(tv)) != 0) return -1;
    }
    return 0;
}

WON_RT_API uint8_t *won_rt_dns_resolve(const uint8_t *host, uint64_t hlen, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char *ch = won_rt_cstr_dup(host, hlen);
    if (!ch) return NULL;
    struct addrinfo hints;
    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;
    struct addrinfo *res = NULL;
    int rc = getaddrinfo(ch, NULL, &hints, &res);
    free(ch);
    if (rc != 0 || !res) return NULL;
    char ip[INET6_ADDRSTRLEN];
    ip[0] = '\0';
    for (struct addrinfo *p = res; p != NULL; p = p->ai_next) {
        if (p->ai_family == AF_INET) {
            struct sockaddr_in *s4 = (struct sockaddr_in *)p->ai_addr;
            if (inet_ntop(AF_INET, &s4->sin_addr, ip, sizeof(ip))) break;
        }
    }
    if (ip[0] == '\0') {
        for (struct addrinfo *p = res; p != NULL; p = p->ai_next) {
            if (p->ai_family == AF_INET6) {
                struct sockaddr_in6 *s6 = (struct sockaddr_in6 *)p->ai_addr;
                if (inet_ntop(AF_INET6, &s6->sin6_addr, ip, sizeof(ip))) break;
            }
        }
    }
    freeaddrinfo(res);
    if (ip[0] == '\0') return NULL;
    size_t n = strlen(ip);
    uint8_t *buf = (uint8_t *)malloc(n + 1);
    if (!buf) return NULL;
    memcpy(buf, ip, n + 1);
    if (out_len) *out_len = (uint64_t)n;
    return buf;
}

WON_RT_API int32_t won_rt_tcp_listen_host(const uint8_t *host, uint64_t hlen, int32_t port, int32_t *out_port) {
    char *ch = won_rt_cstr_dup(host, hlen);
    if (!ch) return -1;
    char pstr[16];
    snprintf(pstr, sizeof(pstr), "%d", port);
    struct addrinfo hints;
    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_INET;
    hints.ai_socktype = SOCK_STREAM;
    hints.ai_flags = AI_PASSIVE;
    struct addrinfo *res = NULL;
    int rc = getaddrinfo(ch[0] ? ch : NULL, pstr, &hints, &res);
    free(ch);
    if (rc != 0 || !res) return -1;
    int fd = -1;
    for (struct addrinfo *p = res; p != NULL; p = p->ai_next) {
        fd = socket(p->ai_family, p->ai_socktype, p->ai_protocol);
        if (fd < 0) continue;
        int opt = 1;
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));
        if (bind(fd, p->ai_addr, p->ai_addrlen) == 0 && listen(fd, 64) == 0) {
            if (out_port) {
                struct sockaddr_in addr;
                socklen_t alen = sizeof(addr);
                if (getsockname(fd, (struct sockaddr *)&addr, &alen) == 0) {
                    *out_port = (int32_t)ntohs(addr.sin_port);
                }
            }
            break;
        }
        close(fd);
        fd = -1;
    }
    freeaddrinfo(res);
    return fd;
}

WON_RT_API int32_t won_rt_tcp_connect_host(const uint8_t *host, uint64_t hlen, int32_t port, int32_t timeout_ms) {
    char *ch = won_rt_cstr_dup(host, hlen);
    if (!ch) return -1;
    char pstr[16];
    snprintf(pstr, sizeof(pstr), "%d", port);
    struct addrinfo hints;
    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;
    struct addrinfo *res = NULL;
    int rc = getaddrinfo(ch, pstr, &hints, &res);
    free(ch);
    if (rc != 0 || !res) return -1;
    int fd = -1;
    for (struct addrinfo *p = res; p != NULL; p = p->ai_next) {
        fd = socket(p->ai_family, p->ai_socktype, p->ai_protocol);
        if (fd < 0) continue;
        won_rt_disable_sigpipe(fd);
        if (timeout_ms > 0) won_rt_tcp_set_timeout(fd, timeout_ms, timeout_ms);
        if (connect(fd, p->ai_addr, p->ai_addrlen) == 0) break;
        close(fd);
        fd = -1;
    }
    freeaddrinfo(res);
    return fd;
}

WON_RT_API int32_t won_rt_udp_bind(const uint8_t *host, uint64_t hlen, int32_t port, int32_t *out_port) {
    char *ch = won_rt_cstr_dup(host, hlen);
    if (!ch) return -1;
    char pstr[16];
    snprintf(pstr, sizeof(pstr), "%d", port);
    struct addrinfo hints;
    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_INET;
    hints.ai_socktype = SOCK_DGRAM;
    hints.ai_flags = AI_PASSIVE;
    struct addrinfo *res = NULL;
    int rc = getaddrinfo(ch[0] ? ch : NULL, pstr, &hints, &res);
    free(ch);
    if (rc != 0 || !res) return -1;
    int fd = -1;
    for (struct addrinfo *p = res; p != NULL; p = p->ai_next) {
        fd = socket(p->ai_family, p->ai_socktype, p->ai_protocol);
        if (fd < 0) continue;
        if (bind(fd, p->ai_addr, p->ai_addrlen) == 0) {
            if (out_port) {
                struct sockaddr_in addr;
                socklen_t alen = sizeof(addr);
                if (getsockname(fd, (struct sockaddr *)&addr, &alen) == 0) {
                    *out_port = (int32_t)ntohs(addr.sin_port);
                }
            }
            break;
        }
        close(fd);
        fd = -1;
    }
    freeaddrinfo(res);
    return fd;
}

WON_RT_API int64_t won_rt_udp_send_to(int32_t fd, const uint8_t *host, uint64_t hlen, int32_t port, const uint8_t *buf, uint64_t len) {
    if (fd < 0 || !buf) return -1;
    char *ch = won_rt_cstr_dup(host, hlen);
    if (!ch) return -1;
    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_port = htons((uint16_t)port);
    if (inet_pton(AF_INET, ch, &addr.sin_addr) != 1) {
        struct addrinfo hints;
        memset(&hints, 0, sizeof(hints));
        hints.ai_family = AF_INET;
        hints.ai_socktype = SOCK_DGRAM;
        struct addrinfo *res = NULL;
        if (getaddrinfo(ch, NULL, &hints, &res) != 0 || !res) {
            free(ch);
            return -1;
        }
        memcpy(&addr.sin_addr, &((struct sockaddr_in *)res->ai_addr)->sin_addr, sizeof(addr.sin_addr));
        freeaddrinfo(res);
    }
    free(ch);
    return (int64_t)sendto(fd, buf, (size_t)len, 0, (struct sockaddr *)&addr, sizeof(addr));
}

WON_RT_API int64_t won_rt_udp_recv_from(int32_t fd, uint8_t *buf, uint64_t cap, int32_t *out_port) {
    if (fd < 0 || !buf || cap == 0) return -1;
    struct sockaddr_in addr;
    socklen_t alen = sizeof(addr);
    ssize_t n = recvfrom(fd, buf, (size_t)cap, 0, (struct sockaddr *)&addr, &alen);
    if (n >= 0 && out_port) *out_port = (int32_t)ntohs(addr.sin_port);
    return (int64_t)n;
}

/* ==================== v2.1 SIMD & Multi-Core Parallel Runtime Helpers ==================== */

WON_RT_API void *won_rt_malloc_uninit(uint64_t bytes) {
    if (bytes == 0) {
        return NULL;
    }
    return malloc((size_t)bytes);
}

WON_RT_API uint64_t won_rt_cpu_count(void) {
#if defined(_SC_NPROCESSORS_ONLN)
    long n = sysconf(_SC_NPROCESSORS_ONLN);
#elif defined(__APPLE__)
    long n = sysconf(58);
#else
    long n = 4;
#endif
    if (n < 1) return 1u;
    if (n > 64) return 64u;
    return (uint64_t)n;
}

WON_RT_API void won_rt_fill_iota_i64(uint8_t *p, uint64_t n) {
    if (!p || n == 0) return;
    int64_t * restrict a = (int64_t *)p;
    for (uint64_t i = 0; i < n; i++) {
        a[i] = (int64_t)i;
    }
}

WON_RT_API int64_t won_rt_sum_i64(const uint8_t *p, uint64_t n) {
    if (!p || n == 0) return 0;
    const int64_t * restrict a = (const int64_t *)p;
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    uint64_t i = 0;
    uint64_t lim = n & ~3ULL;
    for (; i < lim; i += 4) {
        s0 += (uint64_t)a[i];
        s1 += (uint64_t)a[i + 1];
        s2 += (uint64_t)a[i + 2];
        s3 += (uint64_t)a[i + 3];
    }
    uint64_t sum = s0 + s1 + s2 + s3;
    for (; i < n; i++) {
        sum += (uint64_t)a[i];
    }
    return (int64_t)sum;
}

WON_RT_API int64_t won_rt_dot_i64(const uint8_t *a_p, const uint8_t *b_p, uint64_t n) {
    if (!a_p || !b_p || n == 0) return 0;
    const int64_t * restrict a = (const int64_t *)a_p;
    const int64_t * restrict b = (const int64_t *)b_p;
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    uint64_t i = 0;
    uint64_t lim = n & ~3ULL;
    for (; i < lim; i += 4) {
        s0 += (uint64_t)a[i] * (uint64_t)b[i];
        s1 += (uint64_t)a[i + 1] * (uint64_t)b[i + 1];
        s2 += (uint64_t)a[i + 2] * (uint64_t)b[i + 2];
        s3 += (uint64_t)a[i + 3] * (uint64_t)b[i + 3];
    }
    uint64_t sum = s0 + s1 + s2 + s3;
    for (; i < n; i++) {
        sum += (uint64_t)a[i] * (uint64_t)b[i];
    }
    return (int64_t)sum;
}

typedef struct {
    const uint8_t *a;
    const uint8_t *b;
    uint64_t start;
    uint64_t count;
    uint64_t result;
    int mode; /* 0 = sum_i64, 1 = dot_i64, 2 = fnv1a */
} won_rt_par_task_t;

static void *won_rt_par_worker(void *arg) {
    won_rt_par_task_t *t = (won_rt_par_task_t *)arg;
    if (t->mode == 0) {
        t->result = (uint64_t)won_rt_sum_i64(t->a + t->start * 8ULL, t->count);
    } else if (t->mode == 1) {
        t->result = (uint64_t)won_rt_dot_i64(t->a + t->start * 8ULL, t->b + t->start * 8ULL, t->count);
    } else {
        uint64_t h = 14695981039346656037ULL;
        uint64_t end = t->start + t->count;
        for (uint64_t i = t->start; i < end; i++) {
            h ^= ((i ^ (i >> 8)) & 255ULL);
            h *= 1099511628211ULL;
        }
        t->result = h;
    }
    return NULL;
}

WON_RT_API uint64_t won_rt_clamp_threads(uint64_t threads) {
    if (threads == 0) threads = won_rt_cpu_count();
    if (threads < 1) return 1u;
    if (threads > 64) return 64u;
    return threads;
}

WON_RT_API int64_t won_rt_par_sum_i64(const uint8_t *p, uint64_t n, uint64_t threads) {
    if (!p || n == 0) return 0;
    uint64_t nt = won_rt_clamp_threads(threads);
    if (nt <= 1 || n < 65536ULL) return won_rt_sum_i64(p, n);
    if (nt > n) nt = n;
    pthread_t th[64];
    bool started[64];
    won_rt_par_task_t tasks[64];
    uint64_t chunk = n / nt;
    for (uint64_t k = 0; k < nt; k++) {
        started[k] = false;
        tasks[k].a = p;
        tasks[k].b = NULL;
        tasks[k].start = k * chunk;
        tasks[k].count = (k + 1 == nt) ? (n - k * chunk) : chunk;
        tasks[k].result = 0;
        tasks[k].mode = 0;
        if (k > 0) {
            if (pthread_create(&th[k], NULL, won_rt_par_worker, &tasks[k]) == 0) {
                started[k] = true;
            } else {
                won_rt_par_worker(&tasks[k]);
            }
        }
    }
    won_rt_par_worker(&tasks[0]);
    uint64_t total = tasks[0].result;
    for (uint64_t k = 1; k < nt; k++) {
        if (started[k]) pthread_join(th[k], NULL);
        total += tasks[k].result;
    }
    return (int64_t)total;
}

WON_RT_API int64_t won_rt_par_dot_i64(const uint8_t *a_p, const uint8_t *b_p, uint64_t n, uint64_t threads) {
    if (!a_p || !b_p || n == 0) return 0;
    uint64_t nt = won_rt_clamp_threads(threads);
    if (nt <= 1 || n < 65536ULL) return won_rt_dot_i64(a_p, b_p, n);
    if (nt > n) nt = n;
    pthread_t th[64];
    bool started[64];
    won_rt_par_task_t tasks[64];
    uint64_t chunk = n / nt;
    for (uint64_t k = 0; k < nt; k++) {
        started[k] = false;
        tasks[k].a = a_p;
        tasks[k].b = b_p;
        tasks[k].start = k * chunk;
        tasks[k].count = (k + 1 == nt) ? (n - k * chunk) : chunk;
        tasks[k].result = 0;
        tasks[k].mode = 1;
        if (k > 0) {
            if (pthread_create(&th[k], NULL, won_rt_par_worker, &tasks[k]) == 0) {
                started[k] = true;
            } else {
                won_rt_par_worker(&tasks[k]);
            }
        }
    }
    won_rt_par_worker(&tasks[0]);
    uint64_t total = tasks[0].result;
    for (uint64_t k = 1; k < nt; k++) {
        if (started[k]) pthread_join(th[k], NULL);
        total += tasks[k].result;
    }
    return (int64_t)total;
}

WON_RT_API uint64_t won_rt_par_fnv1a_u64(uint64_t total_iters, uint64_t threads) {
    uint64_t nt = won_rt_clamp_threads(threads);
    if (nt > total_iters && total_iters > 0) nt = total_iters;
    pthread_t th[64];
    bool started[64];
    won_rt_par_task_t tasks[64];
    uint64_t chunk = total_iters / nt;
    for (uint64_t k = 0; k < nt; k++) {
        started[k] = false;
        tasks[k].a = NULL;
        tasks[k].b = NULL;
        tasks[k].start = k * chunk;
        tasks[k].count = (k + 1 == nt) ? (total_iters - k * chunk) : chunk;
        tasks[k].result = 0;
        tasks[k].mode = 2;
        if (k > 0) {
            if (pthread_create(&th[k], NULL, won_rt_par_worker, &tasks[k]) == 0) {
                started[k] = true;
            } else {
                won_rt_par_worker(&tasks[k]);
            }
        }
    }
    won_rt_par_worker(&tasks[0]);
    uint64_t acc = tasks[0].result;
    for (uint64_t k = 1; k < nt; k++) {
        if (started[k]) pthread_join(th[k], NULL);
        acc ^= tasks[k].result;
    }
    return acc;
}

WON_RT_API void won_rt_write_stderr(const uint8_t *buf, uint64_t len) {
    if (!buf || len == 0) return;
    (void)fwrite(buf, 1, (size_t)len, stderr);
}


/* ==================== v2.3: Nanosecond Bump Arena Allocator ==================== */

typedef struct won_rt_arena_s {
    uint8_t *base;
    uint64_t cap;
    uint64_t used;
} won_rt_arena_t;

WON_RT_API void *won_rt_arena_new(uint64_t cap) {
    if (cap == 0) cap = 65536ULL;
    if (cap > (1ULL << 31)) return NULL;
    won_rt_arena_t *a = (won_rt_arena_t *)calloc(1, sizeof(won_rt_arena_t));
    if (!a) return NULL;
    a->base = (uint8_t *)malloc((size_t)cap);
    if (!a->base) {
        free(a);
        return NULL;
    }
    a->cap = cap;
    a->used = 0;
    return (void *)a;
}

WON_RT_API void *won_rt_arena_alloc(void *arena_ptr, uint64_t size, uint64_t align) {
    if (!arena_ptr) return NULL;
    won_rt_arena_t *a = (won_rt_arena_t *)arena_ptr;
    if (align == 0 || (align & (align - 1)) != 0) align = 8;
    uintptr_t cur_addr = (uintptr_t)(a->base + a->used);
    uintptr_t mask = (uintptr_t)(align - 1);
    if (cur_addr > UINTPTR_MAX - mask) return NULL;
    uintptr_t aligned_addr = (cur_addr + mask) & ~mask;
    uint64_t pad = (uint64_t)(aligned_addr - cur_addr);
    if (pad > a->cap - a->used) return NULL;
    uint64_t aligned = a->used + pad;
    if (size > a->cap || aligned > a->cap - size) return NULL;
    void *res = (void *)(a->base + aligned);
    a->used = aligned + size;
    return res;
}

WON_RT_API void *won_rt_arena_alloc_i64(void *arena_ptr, uint64_t count) {
    if (count > UINT64_MAX / 8ULL) return NULL;
    return won_rt_arena_alloc(arena_ptr, count * 8ULL, 8ULL);
}

WON_RT_API uint64_t won_rt_arena_used(void *arena_ptr) {
    if (!arena_ptr) return 0;
    return ((won_rt_arena_t *)arena_ptr)->used;
}

WON_RT_API uint64_t won_rt_arena_cap(void *arena_ptr) {
    if (!arena_ptr) return 0;
    return ((won_rt_arena_t *)arena_ptr)->cap;
}

WON_RT_API void won_rt_arena_reset(void *arena_ptr) {
    if (!arena_ptr) return;
    ((won_rt_arena_t *)arena_ptr)->used = 0;
}

WON_RT_API void won_rt_arena_free(void *arena_ptr) {
    if (!arena_ptr) return;
    won_rt_arena_t *a = (won_rt_arena_t *)arena_ptr;
    free(a->base);
    free(a);
}

/* ==================== v2.3: Lock-Free Cache-Line-Aligned SPSC Ring Buffer ==================== */

typedef struct won_rt_spsc_s {
    uint64_t mask;
    int64_t *buf;
    uint8_t _pad0[48];
    atomic_uint_fast64_t head;
    uint8_t _pad1[56];
    atomic_uint_fast64_t tail;
    uint8_t _pad2[56];
} won_rt_spsc_t;

WON_RT_API void *won_rt_spsc_new(uint64_t min_cap) {
    uint64_t cap = 2;
    if (min_cap > (1ULL << 24)) min_cap = (1ULL << 24);
    while (cap < min_cap) cap <<= 1;
    won_rt_spsc_t *q = (won_rt_spsc_t *)calloc(1, sizeof(won_rt_spsc_t));
    if (!q) return NULL;
    q->buf = (int64_t *)calloc((size_t)cap, sizeof(int64_t));
    if (!q->buf) {
        free(q);
        return NULL;
    }
    q->mask = cap - 1;
    atomic_init(&q->head, 0);
    atomic_init(&q->tail, 0);
    return (void *)q;
}

WON_RT_API bool won_rt_spsc_try_push(void *q_ptr, int64_t val) {
    if (!q_ptr) return false;
    won_rt_spsc_t *q = (won_rt_spsc_t *)q_ptr;
    uint64_t t = atomic_load_explicit(&q->tail, memory_order_relaxed);
    uint64_t h = atomic_load_explicit(&q->head, memory_order_acquire);
    if ((t - h) > q->mask) return false;
    q->buf[t & q->mask] = val;
    atomic_store_explicit(&q->tail, t + 1, memory_order_release);
    return true;
}

WON_RT_API bool won_rt_spsc_try_pop(void *q_ptr, int64_t *out_val) {
    if (!q_ptr || !out_val) return false;
    won_rt_spsc_t *q = (won_rt_spsc_t *)q_ptr;
    uint64_t h = atomic_load_explicit(&q->head, memory_order_relaxed);
    uint64_t t = atomic_load_explicit(&q->tail, memory_order_acquire);
    if (h == t) return false;
    *out_val = q->buf[h & q->mask];
    atomic_store_explicit(&q->head, h + 1, memory_order_release);
    return true;
}

WON_RT_API uint64_t won_rt_spsc_len(void *q_ptr) {
    if (!q_ptr) return 0;
    won_rt_spsc_t *q = (won_rt_spsc_t *)q_ptr;
    uint64_t t = atomic_load_explicit(&q->tail, memory_order_acquire);
    uint64_t h = atomic_load_explicit(&q->head, memory_order_acquire);
    return t - h;
}

WON_RT_API void won_rt_spsc_free(void *q_ptr) {
    if (!q_ptr) return;
    won_rt_spsc_t *q = (won_rt_spsc_t *)q_ptr;
    free(q->buf);
    free(q);
}


/* ==================== v2.4: AI Numeric Primitives (bf16 / f16 / Vector Math) ==================== */

WON_RT_API uint16_t won_rt_f32_to_bf16(float f) {
    uint32_t u = 0;
    memcpy(&u, &f, sizeof(u));
    /* Round-to-nearest-even for bfloat16 */
    if ((u & 0x7FFFFFFFu) > 0x7F800000u) return (uint16_t)((u >> 16) | 0x0040u);
    uint32_t lsb = (u >> 16) & 1u;
    uint32_t rounding_bias = 0x7FFFu + lsb;
    return (uint16_t)((u + rounding_bias) >> 16);
}

WON_RT_API float won_rt_bf16_to_f32(uint16_t h) {
    uint32_t u = ((uint32_t)h) << 16;
    float f = 0.0f;
    memcpy(&f, &u, sizeof(f));
    return f;
}

WON_RT_API uint16_t won_rt_f32_to_f16(float f) {
    uint32_t u = 0;
    memcpy(&u, &f, sizeof(u));
    uint32_t sign = (u >> 16) & 0x8000u;
    uint32_t raw_exp = (u >> 23) & 0xFFu;
    uint32_t mant = u & 0x007FFFFFu;
    if (raw_exp == 0xFFu) {
        if (mant != 0u) return (uint16_t)(sign | 0x7E00u | ((mant >> 13) & 0x01FFu));
        return (uint16_t)(sign | 0x7C00u);
    }
    int32_t exp = (int32_t)raw_exp - 127 + 15;
    if (exp <= 0) {
        if (exp < -10) return (uint16_t)sign;
        mant |= 0x00800000u;
        uint32_t shift = (uint32_t)(14 - exp);
        uint32_t half = 1u << (shift - 1u);
        uint32_t rounded = mant + half - 1u + ((mant >> shift) & 1u);
        return (uint16_t)(sign | (rounded >> shift));
    }
    if (exp >= 31) return (uint16_t)(sign | 0x7C00u);
    uint32_t lsb = (mant >> 13) & 1u;
    uint32_t rounded = mant + 0x00000FFFu + lsb;
    if (rounded >= 0x00800000u) {
        rounded = 0u;
        exp += 1;
        if (exp >= 31) return (uint16_t)(sign | 0x7C00u);
    }
    return (uint16_t)(sign | ((uint32_t)exp << 10) | (rounded >> 13));
}

WON_RT_API float won_rt_f16_to_f32(uint16_t h) {
    uint32_t sign = ((uint32_t)(h & 0x8000u)) << 16;
    uint32_t exp = (h >> 10) & 0x1Fu;
    uint32_t mant = h & 0x03FFu;
    uint32_t u = 0;
    if (exp == 0) {
        if (mant == 0) {
            u = sign;
        } else {
            exp = 127 - 14;
            while ((mant & 0x0400u) == 0) { mant <<= 1; exp--; }
            mant &= 0x03FFu;
            u = sign | (exp << 23) | (mant << 13);
        }
    } else if (exp == 31) {
        u = sign | 0x7F800000u | (mant << 13);
    } else {
        u = sign | ((exp + (127 - 15)) << 23) | (mant << 13);
    }
    float f = 0.0f;
    memcpy(&f, &u, sizeof(f));
    return f;
}

/* v3.0.0: Hardware-accelerated SIMD Tensor Kernels (AVX2/FMA, ARM64 NEON, 4x-unrolled) */
#if defined(__AVX2__)
#include <immintrin.h>
#elif defined(__ARM_NEON)
#include <arm_neon.h>
#endif

WON_RT_API double won_rt_f64_dot(const double *a, const double *b, uint64_t n) {
    if (!a || !b || n == 0) return 0.0;
    uint64_t i = 0;
    double acc = 0.0;
#if defined(__AVX2__)
    __m256d vacc = _mm256_setzero_pd();
    for (; i + 4 <= n; i += 4) {
        __m256d va = _mm256_loadu_pd(a + i);
        __m256d vb = _mm256_loadu_pd(b + i);
#if defined(__FMA__)
        vacc = _mm256_fmadd_pd(va, vb, vacc);
#else
        vacc = _mm256_add_pd(vacc, _mm256_mul_pd(va, vb));
#endif
    }
    double tmp[4];
    _mm256_storeu_pd(tmp, vacc);
    acc = (tmp[0] + tmp[1]) + (tmp[2] + tmp[3]);
#elif defined(__ARM_NEON) && defined(__aarch64__)
    float64x2_t vacc = vdupq_n_f64(0.0);
    for (; i + 2 <= n; i += 2) {
        float64x2_t va = vld1q_f64(a + i);
        float64x2_t vb = vld1q_f64(b + i);
        vacc = vfmaq_f64(vacc, va, vb);
    }
    acc = vgetq_lane_f64(vacc, 0) + vgetq_lane_f64(vacc, 1);
#else
    double s0 = 0.0, s1 = 0.0, s2 = 0.0, s3 = 0.0;
    for (; i + 4 <= n; i += 4) {
        s0 += a[i] * b[i];
        s1 += a[i + 1] * b[i + 1];
        s2 += a[i + 2] * b[i + 2];
        s3 += a[i + 3] * b[i + 3];
    }
    acc = (s0 + s1) + (s2 + s3);
#endif
    for (; i < n; i++) acc += a[i] * b[i];
    return acc;
}

WON_RT_API float won_rt_f32_dot(const float *a, const float *b, uint64_t n) {
    if (!a || !b || n == 0) return 0.0f;
    uint64_t i = 0;
    float acc = 0.0f;
#if defined(__AVX2__)
    __m256 vacc = _mm256_setzero_ps();
    for (; i + 8 <= n; i += 8) {
        __m256 va = _mm256_loadu_ps(a + i);
        __m256 vb = _mm256_loadu_ps(b + i);
#if defined(__FMA__)
        vacc = _mm256_fmadd_ps(va, vb, vacc);
#else
        vacc = _mm256_add_ps(vacc, _mm256_mul_ps(va, vb));
#endif
    }
    float tmp[8];
    _mm256_storeu_ps(tmp, vacc);
    acc = ((tmp[0] + tmp[1]) + (tmp[2] + tmp[3])) + ((tmp[4] + tmp[5]) + (tmp[6] + tmp[7]));
#elif defined(__ARM_NEON)
    float32x4_t vacc = vdupq_n_f32(0.0f);
    for (; i + 4 <= n; i += 4) {
        float32x4_t va = vld1q_f32(a + i);
        float32x4_t vb = vld1q_f32(b + i);
        vacc = vmlaq_f32(vacc, va, vb);
    }
    float tmp[4];
    vst1q_f32(tmp, vacc);
    acc = (tmp[0] + tmp[1]) + (tmp[2] + tmp[3]);
#else
    float s0 = 0.0f, s1 = 0.0f, s2 = 0.0f, s3 = 0.0f;
    for (; i + 4 <= n; i += 4) {
        s0 += a[i] * b[i];
        s1 += a[i + 1] * b[i + 1];
        s2 += a[i + 2] * b[i + 2];
        s3 += a[i + 3] * b[i + 3];
    }
    acc = (s0 + s1) + (s2 + s3);
#endif
    for (; i < n; i++) acc += a[i] * b[i];
    return acc;
}

WON_RT_API void won_rt_f64_axpy(double alpha, const double *x, double *y, uint64_t n) {
    if (!x || !y || n == 0) return;
    uint64_t i = 0;
#if defined(__AVX2__)
    __m256d valpha = _mm256_set1_pd(alpha);
    for (; i + 4 <= n; i += 4) {
        __m256d vx = _mm256_loadu_pd(x + i);
        __m256d vy = _mm256_loadu_pd(y + i);
#if defined(__FMA__)
        vy = _mm256_fmadd_pd(valpha, vx, vy);
#else
        vy = _mm256_add_pd(vy, _mm256_mul_pd(valpha, vx));
#endif
        _mm256_storeu_pd(y + i, vy);
    }
#elif defined(__ARM_NEON) && defined(__aarch64__)
    float64x2_t valpha = vdupq_n_f64(alpha);
    for (; i + 2 <= n; i += 2) {
        float64x2_t vx = vld1q_f64(x + i);
        float64x2_t vy = vld1q_f64(y + i);
        vy = vfmaq_f64(vy, valpha, vx);
        vst1q_f64(y + i, vy);
    }
#else
    for (; i + 4 <= n; i += 4) {
        y[i] += alpha * x[i];
        y[i + 1] += alpha * x[i + 1];
        y[i + 2] += alpha * x[i + 2];
        y[i + 3] += alpha * x[i + 3];
    }
#endif
    for (; i < n; i++) y[i] += alpha * x[i];
}

WON_RT_API void won_rt_f64_matmul(const double *a, const double *b, double *c, uint64_t m, uint64_t k, uint64_t n) {
    if (!a || !b || !c || m == 0 || k == 0 || n == 0) return;
    if (m > (uint64_t)SIZE_MAX / sizeof(double) / n) return;
    if (m > (uint64_t)SIZE_MAX / sizeof(double) / k) return;
    if (k > (uint64_t)SIZE_MAX / sizeof(double) / n) return;
    memset(c, 0, (size_t)m * (size_t)n * sizeof(double));
    const uint64_t TILE = 32;
    for (uint64_t ii = 0; ii < m; ii += TILE) {
        uint64_t i_end = (ii + TILE < m) ? (ii + TILE) : m;
        for (uint64_t pp = 0; pp < k; pp += TILE) {
            uint64_t p_end = (pp + TILE < k) ? (pp + TILE) : k;
            for (uint64_t jj = 0; jj < n; jj += TILE) {
                uint64_t j_len = (jj + TILE < n) ? TILE : (n - jj);
                for (uint64_t i = ii; i < i_end; i++) {
                    double *ci = c + i * n + jj;
                    const double *ai = a + i * k;
                    for (uint64_t p = pp; p < p_end; p++) {
                        won_rt_f64_axpy(ai[p], b + p * n + jj, ci, j_len);
                    }
                }
            }
        }
    }
}

WON_RT_API double won_rt_sqrt_f64(double x) {
    if (!(x > 0.0)) return 0.0;
    uint64_t bits = 0;
    memcpy(&bits, &x, sizeof(bits));
    bits = (bits >> 1) + 0x1ff8000000000000ULL;
    double g = 0.0;
    memcpy(&g, &bits, sizeof(g));
    for (int i = 0; i < 6; i++) {
        g = 0.5 * (g + x / g);
    }
    return g;
}

WON_RT_API double won_rt_f64_cosine_sim(const double *a, const double *b, uint64_t n) {
    if (!a || !b || n == 0) return 0.0;
    double dot = won_rt_f64_dot(a, b, n);
    double na = won_rt_f64_dot(a, a, n);
    double nb = won_rt_f64_dot(b, b, n);
    double denom = won_rt_sqrt_f64(na) * won_rt_sqrt_f64(nb);
    if (denom <= 0.0) return 0.0;
    return dot / denom;
}

/* ==================== v2.4: Portable Non-Blocking POSIX Poll Event Loop ==================== */

typedef struct won_rt_poller_s {
    struct pollfd *fds;
    uint64_t len;
    uint64_t cap;
    int32_t *ready_fds;
    int32_t *ready_ev;
    uint64_t ready_len;
} won_rt_poller_t;

WON_RT_API void *won_rt_poller_new(uint64_t init_cap) {
    if (init_cap < 16) init_cap = 16;
    if (init_cap > 65536) init_cap = 65536;
    won_rt_poller_t *pl = (won_rt_poller_t *)calloc(1, sizeof(won_rt_poller_t));
    if (!pl) return NULL;
    pl->fds = (struct pollfd *)calloc((size_t)init_cap, sizeof(struct pollfd));
    pl->ready_fds = (int32_t *)calloc((size_t)init_cap, sizeof(int32_t));
    pl->ready_ev = (int32_t *)calloc((size_t)init_cap, sizeof(int32_t));
    if (!pl->fds || !pl->ready_fds || !pl->ready_ev) {
        free(pl->fds); free(pl->ready_fds); free(pl->ready_ev); free(pl);
        return NULL;
    }
    pl->cap = init_cap;
    return (void *)pl;
}

WON_RT_API bool won_rt_poller_add(void *ptr, int32_t fd, int32_t events) {
    if (!ptr || fd < 0) return false;
    won_rt_poller_t *pl = (won_rt_poller_t *)ptr;
    short pev = 0;
    if (events & 1) pev |= POLLIN;
    if (events & 2) pev |= POLLOUT;
    for (uint64_t i = 0; i < pl->len; i++) {
        if (pl->fds[i].fd == fd) {
            pl->fds[i].events = pev;
            return true;
        }
    }
    if (pl->len >= pl->cap) return false;
    pl->fds[pl->len].fd = fd;
    pl->fds[pl->len].events = pev;
    pl->fds[pl->len].revents = 0;
    pl->len++;
    return true;
}

WON_RT_API bool won_rt_poller_remove(void *ptr, int32_t fd) {
    if (!ptr) return false;
    won_rt_poller_t *pl = (won_rt_poller_t *)ptr;
    for (uint64_t i = 0; i < pl->len; i++) {
        if (pl->fds[i].fd == fd) {
            pl->fds[i] = pl->fds[pl->len - 1];
            pl->len--;
            return true;
        }
    }
    return false;
}

WON_RT_API int64_t won_rt_poller_wait(void *ptr, int32_t timeout_ms) {
    if (!ptr) return -1;
    won_rt_poller_t *pl = (won_rt_poller_t *)ptr;
    pl->ready_len = 0;
    if (pl->len == 0) return 0;
    int rc = poll(pl->fds, (nfds_t)pl->len, timeout_ms);
    if (rc <= 0) return (int64_t)rc;
    for (uint64_t i = 0; i < pl->len; i++) {
        if (pl->fds[i].revents != 0) {
            int32_t ev = 0;
            if (pl->fds[i].revents & POLLIN) ev |= 1;
            if (pl->fds[i].revents & POLLOUT) ev |= 2;
            if (pl->fds[i].revents & (POLLERR | POLLHUP)) ev |= 4;
            pl->ready_fds[pl->ready_len] = pl->fds[i].fd;
            pl->ready_ev[pl->ready_len] = ev;
            pl->ready_len++;
        }
    }
    return (int64_t)pl->ready_len;
}

WON_RT_API int32_t won_rt_poller_ready_fd(void *ptr, uint64_t idx) {
    if (!ptr) return -1;
    won_rt_poller_t *pl = (won_rt_poller_t *)ptr;
    if (idx >= pl->ready_len) return -1;
    return pl->ready_fds[idx];
}

WON_RT_API int32_t won_rt_poller_ready_events(void *ptr, uint64_t idx) {
    if (!ptr) return 0;
    won_rt_poller_t *pl = (won_rt_poller_t *)ptr;
    if (idx >= pl->ready_len) return 0;
    return pl->ready_ev[idx];
}

WON_RT_API void won_rt_poller_free(void *ptr) {
    if (!ptr) return;
    won_rt_poller_t *pl = (won_rt_poller_t *)ptr;
    free(pl->fds);
    free(pl->ready_fds);
    free(pl->ready_ev);
    free(pl);
}

WON_RT_API bool won_rt_pipe_pair(int32_t *rfd, int32_t *wfd) {
    if (!rfd || !wfd) return false;
    int pfd[2];
    if (pipe(pfd) != 0) return false;
    (void)fcntl(pfd[0], F_SETFL, O_NONBLOCK);
    (void)fcntl(pfd[1], F_SETFL, O_NONBLOCK);
    *rfd = pfd[0];
    *wfd = pfd[1];
    return true;
}

WON_RT_API int64_t won_rt_fd_write_u8(int32_t fd, uint8_t b) {
    return (int64_t)write(fd, &b, 1);
}

WON_RT_API int32_t won_rt_fd_read_u8(int32_t fd) {
    uint8_t b = 0;
    ssize_t n = read(fd, &b, 1);
    return (n == 1) ? (int32_t)b : -1;
}

WON_RT_API void won_rt_fd_close(int32_t fd) {
    if (fd >= 0) (void)close(fd);
}


WON_RT_API int64_t won_rt_parse_f64_bits(const uint8_t *p, uint64_t n) {
    if (!p || n == 0) return 0;
    char tmp[128];
    uint64_t m = n < 127 ? n : 127;
    memcpy(tmp, p, (size_t)m);
    tmp[m] = '\0';
    double d = strtod(tmp, NULL);
    int64_t bits = 0;
    memcpy(&bits, &d, sizeof(bits));
    return bits;
}

typedef struct {
    uint8_t *ptr;
    uint64_t len;
    uint64_t cap;
} _won_native_fstr_t;

WON_RT_API void *won_rt_fstr_new(void) {
    _won_native_fstr_t *b = (_won_native_fstr_t *)calloc(1, sizeof(_won_native_fstr_t));
    if (!b) return NULL;
    b->cap = 64;
    b->ptr = (uint8_t *)calloc(1, (size_t)b->cap);
    if (!b->ptr) {
        free(b);
        return NULL;
    }
    b->len = 0;
    return b;
}

WON_RT_API void won_rt_fstr_push_str(void *vp, const uint8_t *p, uint64_t n) {
    _won_native_fstr_t *b = (_won_native_fstr_t *)vp;
    if (!b || !b->ptr || !p || n == 0) return;
    if (n > (uint64_t)(SIZE_MAX - 1u) || b->len > (uint64_t)(SIZE_MAX - 1u) - n) return;
    uint64_t need = b->len + n + 1u;
    if (need > b->cap) {
        uint64_t nc = b->cap > 0 ? b->cap : 64u;
        while (nc < need) {
            if (nc > (uint64_t)SIZE_MAX / 2u) {
                nc = need;
                break;
            }
            nc *= 2u;
        }
        uint8_t *nb = (uint8_t *)realloc(b->ptr, (size_t)nc);
        if (!nb) return;
        b->ptr = nb;
        b->cap = nc;
    }
    memcpy(b->ptr + b->len, p, (size_t)n);
    b->len += n;
    b->ptr[b->len] = '\0';
}

WON_RT_API void won_rt_fstr_push_i64(void *vp, int64_t v) {
    char tmp[64];
    int n = snprintf(tmp, sizeof(tmp), "%lld", (long long)v);
    if (n > 0) won_rt_fstr_push_str(vp, (const uint8_t *)tmp, (uint64_t)n);
}

WON_RT_API void won_rt_fstr_push_u64(void *vp, uint64_t v) {
    char tmp[64];
    int n = snprintf(tmp, sizeof(tmp), "%llu", (unsigned long long)v);
    if (n > 0) won_rt_fstr_push_str(vp, (const uint8_t *)tmp, (uint64_t)n);
}

WON_RT_API void won_rt_fstr_push_f64(void *vp, double v) {
    char tmp[64];
    int n = snprintf(tmp, sizeof(tmp), "%g", v);
    if (n > 0) won_rt_fstr_push_str(vp, (const uint8_t *)tmp, (uint64_t)n);
}

WON_RT_API void won_rt_fstr_push_bool(void *vp, int64_t v) {
    if (v) won_rt_fstr_push_str(vp, (const uint8_t *)"true", 4);
    else won_rt_fstr_push_str(vp, (const uint8_t *)"false", 5);
}

WON_RT_API const uint8_t *won_rt_fstr_ptr(void *vp) {
    _won_native_fstr_t *b = (_won_native_fstr_t *)vp;
    return (b && b->ptr) ? b->ptr : (const uint8_t *)"";
}

WON_RT_API uint64_t won_rt_fstr_len(void *vp) {
    _won_native_fstr_t *b = (_won_native_fstr_t *)vp;
    return b ? b->len : 0;
}


/* === Wave 1 Security Helpers (AUD-19, AUD-20, AUD-43, AUD-59) === */
WON_RT_API uint8_t *won_rt_exe_path(uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char raw[4096];
    raw[0] = '\0';
#if defined(__APPLE__)
    uint32_t sz = (uint32_t)sizeof(raw);
    if (_NSGetExecutablePath(raw, &sz) != 0) return NULL;
#elif defined(__linux__)
    ssize_t n = readlink("/proc/self/exe", raw, sizeof(raw) - 1);
    if (n <= 0 || (size_t)n >= sizeof(raw)) return NULL;
    raw[n] = '\0';
#else
    return NULL;
#endif
#if defined(__APPLE__)
    char resolved[PATH_MAX];
    const char *best = realpath(raw, resolved);
    if (!best) best = raw;
#else
    const char *best = raw;
#endif
    size_t len = strlen(best);
    if (len == 0) return NULL;
    uint8_t *buf = (uint8_t *)malloc(len + 1);
    if (!buf) return NULL;
    memcpy(buf, best, len + 1);
    if (out_len) *out_len = (uint64_t)len;
    return buf;
}

WON_RT_API int32_t won_rt_fs_chmod_0600(const uint8_t *path, uint64_t plen) {
    if (!path || plen == 0 || plen >= PATH_MAX) return -1;
    if (memchr(path, '\0', (size_t)plen) != NULL) return -1;
    char pbuf[PATH_MAX];
    memcpy(pbuf, path, (size_t)plen);
    pbuf[plen] = '\0';
#if defined(_WIN32)
    return 0;
#else
    int flags = O_RDONLY;
#ifdef O_NOFOLLOW
    flags |= O_NOFOLLOW;
#endif
#ifdef O_CLOEXEC
    flags |= O_CLOEXEC;
#endif
    int fd = open(pbuf, flags);
    if (fd < 0) return -1;
    int rc = fchmod(fd, 0600);
    close(fd);
    return rc == 0 ? 0 : -1;
#endif
}

WON_RT_API bool won_rt_is_safe_owned_file(const uint8_t *path, uint64_t plen) {
    if (!path || plen == 0 || plen >= PATH_MAX) return false;
    if (memchr(path, '\0', (size_t)plen) != NULL) return false;
    char pbuf[PATH_MAX];
    memcpy(pbuf, path, (size_t)plen);
    pbuf[plen] = '\0';
    struct stat st;
    if (lstat(pbuf, &st) != 0) return false;
    if (!S_ISREG(st.st_mode)) return false;
    if (st.st_uid != geteuid()) return false;
    if ((st.st_mode & 0022) != 0) return false;
    return true;
}

WON_RT_API uint8_t *won_rt_cache_dir(uint64_t *out_len) {
    if (out_len) *out_len = 0;
    char dir[PATH_MAX];
    const char *xdg = getenv("XDG_CACHE_HOME");
    const char *home = getenv("HOME");
    int wn = 0;
    if (xdg && xdg[0] == '/') {
        wn = snprintf(dir, sizeof(dir), "%s/won", xdg);
        (void)mkdir(xdg, 0700);
    } else if (home && home[0] == '/') {
        char parent[PATH_MAX];
        int pn = snprintf(parent, sizeof(parent), "%s/.cache", home);
        if (pn > 0 && (size_t)pn < sizeof(parent)) {
            (void)mkdir(parent, 0700);
        }
        wn = snprintf(dir, sizeof(dir), "%s/.cache/won", home);
    } else {
        wn = snprintf(dir, sizeof(dir), "/tmp/won-cache-%lu", (unsigned long)geteuid());
    }
    if (wn <= 0 || (size_t)wn >= sizeof(dir)) return NULL;
    if (mkdir(dir, 0700) != 0 && errno != EEXIST) return NULL;
    struct stat st;
    if (lstat(dir, &st) != 0) return NULL;
    if (!S_ISDIR(st.st_mode) || st.st_uid != geteuid()) return NULL;
    if ((st.st_mode & 0022) != 0) {
        if (chmod(dir, 0700) != 0) return NULL;
        if (lstat(dir, &st) != 0 || !S_ISDIR(st.st_mode) || st.st_uid != geteuid() || (st.st_mode & 0022) != 0) {
            return NULL;
        }
    }
    size_t len = strlen(dir);
    uint8_t *buf = (uint8_t *)malloc(len + 1);
    if (!buf) return NULL;
    memcpy(buf, dir, len + 1);
    if (out_len) *out_len = (uint64_t)len;
    return buf;
}

WON_RT_API uint8_t *won_rt_secure_file_read(const uint8_t *path, uint64_t plen, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    if (!path || plen == 0 || plen >= PATH_MAX) return NULL;
    if (memchr(path, '\0', (size_t)plen) != NULL) return NULL;
    char pbuf[PATH_MAX];
    memcpy(pbuf, path, (size_t)plen);
    pbuf[plen] = '\0';
    int flags = O_RDONLY;
#ifdef O_NOFOLLOW
    flags |= O_NOFOLLOW;
#endif
    int fd = open(pbuf, flags);
    if (fd < 0) return NULL;
    struct stat st;
    if (fstat(fd, &st) != 0 || !S_ISREG(st.st_mode) || st.st_uid != geteuid() || (st.st_mode & 0022) != 0) {
        close(fd);
        return NULL;
    }
    if (st.st_size < 0 || st.st_size > 64 * 1024 * 1024) {
        close(fd);
        return NULL;
    }
    size_t sz = (size_t)st.st_size;
    uint8_t *buf = (uint8_t *)malloc(sz + 1);
    if (!buf) {
        close(fd);
        return NULL;
    }
    size_t got = 0;
    while (got < sz) {
        ssize_t r = read(fd, buf + got, sz - got);
        if (r < 0) {
            if (errno == EINTR) continue;
            free(buf);
            close(fd);
            return NULL;
        }
        if (r == 0) break;
        got += (size_t)r;
    }
    close(fd);
    buf[got] = '\0';
    if (out_len) *out_len = (uint64_t)got;
    return buf;
}

WON_RT_API int32_t won_rt_secure_file_write(const uint8_t *path, uint64_t plen, const uint8_t *data, uint64_t dlen) {
    if (!path || plen == 0 || plen + 64 >= PATH_MAX) return -1;
    if (memchr(path, '\0', (size_t)plen) != NULL) return -1;
    if (!data && dlen > 0) return -1;
    char pbuf[PATH_MAX];
    memcpy(pbuf, path, (size_t)plen);
    pbuf[plen] = '\0';
    char tmp[PATH_MAX];
    int fd = -1;
    for (int attempt = 0; attempt < 16; attempt++) {
        uint64_t rnd = 0;
        if (!won_rt_rand_os_u64(&rnd)) {
            rnd = (uint64_t)won_rt_time_monotonic_ns() ^ ((uint64_t)attempt << 32) ^ ((uint64_t)getpid() << 16);
        }
        int wn = snprintf(tmp, sizeof(tmp), "%s.tmp.%lu.%016llx", pbuf, (unsigned long)getpid(), (unsigned long long)rnd);
        if (wn <= 0 || (size_t)wn >= sizeof(tmp)) return -1;
        int flags = O_WRONLY | O_CREAT | O_EXCL;
#ifdef O_NOFOLLOW
        flags |= O_NOFOLLOW;
#endif
        fd = open(tmp, flags, 0600);
        if (fd >= 0) break;
        if (errno != EEXIST) return -1;
    }
    if (fd < 0) return -1;
    size_t written = 0;
    while (written < (size_t)dlen) {
        ssize_t w = write(fd, data + written, (size_t)dlen - written);
        if (w < 0) {
            if (errno == EINTR) continue;
            close(fd);
            unlink(tmp);
            return -1;
        }
        if (w == 0) {
            close(fd);
            unlink(tmp);
            return -1;
        }
        written += (size_t)w;
    }
    if (close(fd) != 0) {
        unlink(tmp);
        return -1;
    }
    if (rename(tmp, pbuf) != 0) {
        unlink(tmp);
        return -1;
    }
    return 0;
}


/* ============================================================================
 * WON Silicon + Kernel Seal (v4.6.0)
 * Hardware MPK/PKU (WRPKRU) secret vaults, Linux mseal() page-table sealing,
 * Landlock LSM path jailing, and irreversible seccomp-bpf syscall lockdown.
 * ============================================================================ */

#include <stddef.h>
#if !defined(_WIN32)
#include <sys/mman.h>
#endif
#ifndef MAP_ANONYMOUS
#ifdef MAP_ANON
#define MAP_ANONYMOUS MAP_ANON
#else
#define MAP_ANONYMOUS 0x20
#endif
#endif
#if defined(__linux__)
#include <sys/syscall.h>
#include <sys/prctl.h>
#include <linux/audit.h>
#include <linux/filter.h>
#include <linux/seccomp.h>
extern long syscall(long number, ...);
#ifndef O_PATH
#define O_PATH 010000000
#endif
#ifndef MADV_DONTDUMP
#define MADV_DONTDUMP 16
#endif
#ifndef PR_SET_DUMPABLE
#define PR_SET_DUMPABLE 4
#endif
#ifndef PR_GET_SECCOMP
#define PR_GET_SECCOMP 21
#endif
#ifndef PR_SET_SECCOMP
#define PR_SET_SECCOMP 22
#endif
#ifndef PR_SET_NO_NEW_PRIVS
#define PR_SET_NO_NEW_PRIVS 38
#endif
#ifndef SECCOMP_RET_KILL_PROCESS
#define SECCOMP_RET_KILL_PROCESS 0x80000000U
#endif
#if defined(__has_include)
#if __has_include(<linux/landlock.h>)
#include <linux/landlock.h>
#define WON_HAS_LANDLOCK_H 1
#endif
#endif
#ifndef SYS_mseal
#define SYS_mseal 462
#endif
#ifndef SYS_pkey_alloc
#if defined(__x86_64__)
#define SYS_pkey_alloc 330
#define SYS_pkey_free 331
#define SYS_pkey_mprotect 329
#endif
#endif
#endif

static volatile int _won_seal_pkey_blocked = 0;

typedef struct WonVaultHandle {
    uint8_t *ptr;
    size_t alloc_len;
    size_t user_len;
    int pkey;
    int locked;
    int mlocked;
    volatile int spin;
} WonVaultHandle;

static inline void _won_vault_spin_lock(WonVaultHandle *h) {
    while (__atomic_test_and_set(&h->spin, __ATOMIC_ACQUIRE)) {
        /* busy wait for brief vault copy */
    }
}
static inline void _won_vault_spin_unlock(WonVaultHandle *h) {
    __atomic_clear(&h->spin, __ATOMIC_RELEASE);
}

#if defined(__linux__) && defined(__x86_64__)
static inline uint32_t _won_rdpkru(void) {
    uint32_t eax, edx;
    __asm__ volatile("xor %%ecx, %%ecx\n\trdpkru" : "=a"(eax), "=d"(edx) :: "ecx");
    return eax;
}
static inline void _won_wrpkru(uint32_t val) {
    __asm__ volatile("xor %%ecx, %%ecx\n\txor %%edx, %%edx\n\twrpkru" :: "a"(val) : "ecx", "edx", "memory");
}
static inline void _won_pku_lock(int pkey) {
    uint32_t v = _won_rdpkru();
    v |= (3u << (2 * pkey));
    _won_wrpkru(v);
}
static inline void _won_pku_unlock(int pkey) {
    uint32_t v = _won_rdpkru();
    v &= ~(3u << (2 * pkey));
    _won_wrpkru(v);
}
#endif

WON_RT_API uint64_t won_rt_seal_probe(void) {
    uint64_t mask = 0;
#if defined(__linux__)
    /* Bit 4: PR_SET_DUMPABLE / MADV_DONTDUMP */
    mask |= 16ULL;
    /* Bit 2: seccomp-bpf */
    if (prctl(PR_GET_SECCOMP, 0, 0, 0, 0) >= 0) {
        mask |= 4ULL;
    }
#if defined(__x86_64__) && defined(SYS_pkey_alloc)
    /* Bit 0: Silicon MPK/PKU (WRPKRU) */
    long pk = syscall(SYS_pkey_alloc, 0, 0);
    if (pk >= 0) {
        syscall(SYS_pkey_free, pk);
        mask |= 1ULL;
    }
#endif
    /* Bit 1: Linux mseal() */
    void *tp = mmap(NULL, 4096, PROT_READ, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (tp != MAP_FAILED) {
        long mr = syscall(SYS_mseal, tp, 4096, 0);
        if (mr == 0) {
            mask |= 2ULL;
        } else {
            munmap(tp, 4096);
        }
    }
#if defined(WON_HAS_LANDLOCK_H) && defined(SYS_landlock_create_ruleset)
    /* Bit 3: Landlock LSM */
    long ll = syscall(SYS_landlock_create_ruleset, NULL, 0, LANDLOCK_CREATE_RULESET_VERSION);
    if (ll > 0) {
        mask |= 8ULL;
    }
#endif
#endif
    return mask;
}

WON_RT_API int32_t won_rt_seal_landlock_abi(void) {
#if defined(__linux__) && defined(WON_HAS_LANDLOCK_H) && defined(SYS_landlock_create_ruleset)
    long ll = syscall(SYS_landlock_create_ruleset, NULL, 0, LANDLOCK_CREATE_RULESET_VERSION);
    return (ll > 0) ? (int32_t)ll : 0;
#else
    return 0;
#endif
}

static volatile int _won_rt_seccomp_locked_flag = 0;

WON_RT_API bool won_rt_seal_is_locked_down(void) {
#if defined(__linux__)
    if (_won_rt_seccomp_locked_flag) return true;
    return prctl(PR_GET_SECCOMP, 0, 0, 0, 0) == 2;
#else
    return false;
#endif
}

WON_RT_API int32_t won_rt_seal_require(uint64_t required_caps, bool abort_on_fail) {
    uint64_t have = won_rt_seal_probe();
    if ((have & required_caps) != required_caps) {
        if (abort_on_fail) abort();
        return -1;
    }
    return 0;
}

WON_RT_API void *won_rt_vault_alloc(uint64_t size) {
    if (size == 0) size = 64;
    long pg = sysconf(_SC_PAGESIZE);
    size_t page = (pg > 0 && (pg & (pg - 1)) == 0) ? (size_t)pg : (size_t)4096;
    if ((size_t)size > SIZE_MAX - page) return NULL;
    size_t alen = ((size_t)size + page - 1) & ~(page - 1);
    WonVaultHandle *h = (WonVaultHandle *)calloc(1, sizeof(WonVaultHandle));
    if (!h) return NULL;
    void *mem = mmap(NULL, alen, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (mem == MAP_FAILED) {
        free(h);
        return NULL;
    }
#if defined(__linux__) && defined(SYS_madvise) && defined(MADV_DONTDUMP)
    (void)syscall(SYS_madvise, mem, alen, MADV_DONTDUMP);
#endif
#if defined(__linux__) && defined(SYS_madvise) && defined(MADV_WIPEONFORK)
    (void)syscall(SYS_madvise, mem, alen, MADV_WIPEONFORK);
#endif
    h->mlocked = (mlock(mem, alen) == 0) ? 1 : 0;
    h->ptr = (uint8_t *)mem;
    h->alloc_len = alen;
    h->user_len = (size_t)size;
    h->pkey = -1;
    h->locked = 0;
    h->spin = 0;
#if defined(__linux__) && defined(__x86_64__) && defined(SYS_pkey_alloc)
    if (!_won_seal_pkey_blocked) {
    long pk = syscall(SYS_pkey_alloc, 0, 0);
    if (pk >= 0) {
        if (syscall(SYS_pkey_mprotect, mem, alen, PROT_READ | PROT_WRITE, pk) == 0) {
            h->pkey = (int)pk;
            _won_pku_lock(h->pkey);
            h->locked = 1;
            return (void *)h;
        }
        syscall(SYS_pkey_free, pk);
    }
    }
#endif
    if (mprotect(mem, alen, PROT_NONE) != 0) {
        if (h->mlocked) (void)munlock(mem, alen);
        (void)munmap(mem, alen);
        free(h);
        return NULL;
    }
    h->locked = 1;
    return (void *)h;
}

WON_RT_API bool won_rt_vault_is_pku(void *vh) {
    if (!vh) return false;
    WonVaultHandle *h = (WonVaultHandle *)vh;
    return h->pkey >= 0;
}

WON_RT_API bool won_rt_vault_is_mlocked(void *vh) {
    if (!vh) return false;
    WonVaultHandle *h = (WonVaultHandle *)vh;
    return h->mlocked != 0;
}

WON_RT_API uint8_t *won_rt_vault_raw_ptr(void *vh) {
    if (!vh) return NULL;
    return ((WonVaultHandle *)vh)->ptr;
}

WON_RT_API uint8_t *won_rt_vault_unlock(void *vh) {
    if (!vh) return NULL;
    WonVaultHandle *h = (WonVaultHandle *)vh;
#if defined(__linux__) && defined(__x86_64__)
    if (h->pkey >= 0) {
        _won_pku_unlock(h->pkey);
        h->locked = 0;
        return h->ptr;
    }
#endif
    if (h->locked) {
        if (mprotect(h->ptr, h->alloc_len, PROT_READ | PROT_WRITE) != 0) {
            return NULL;
        }
        h->locked = 0;
    }
    return h->ptr;
}

WON_RT_API void won_rt_vault_lock(void *vh) {
    if (!vh) return;
    WonVaultHandle *h = (WonVaultHandle *)vh;
#if defined(__linux__) && defined(__x86_64__)
    if (h->pkey >= 0) {
        _won_pku_lock(h->pkey);
        h->locked = 1;
        return;
    }
#endif
    if (!h->locked) {
        if (mprotect(h->ptr, h->alloc_len, PROT_NONE) != 0) {
            abort();
        }
        h->locked = 1;
    }
}

WON_RT_API int32_t won_rt_vault_write(void *vh, uint64_t off, const uint8_t *src, uint64_t len) {
    if (!vh || (!src && len > 0)) return -1;
    WonVaultHandle *h = (WonVaultHandle *)vh;
    if (off > h->user_len || len > h->user_len - off) return -1;
    _won_vault_spin_lock(h);
    uint8_t *p = won_rt_vault_unlock(vh);
    if (!p) { _won_vault_spin_unlock(h); return -1; }
    if (len > 0) memcpy(p + off, src, (size_t)len);
    won_rt_vault_lock(vh);
    _won_vault_spin_unlock(h);
    return 0;
}

WON_RT_API int32_t won_rt_vault_read(void *vh, uint64_t off, uint8_t *dst, uint64_t len) {
    if (!vh || (!dst && len > 0)) return -1;
    WonVaultHandle *h = (WonVaultHandle *)vh;
    if (off > h->user_len || len > h->user_len - off) return -1;
    _won_vault_spin_lock(h);
    if (h->locked) {
#if defined(__linux__) && defined(__x86_64__)
        if (h->pkey >= 0) {
            _won_pku_unlock(h->pkey);
        } else {
            (void)mprotect(h->ptr, h->alloc_len, PROT_READ);
        }
#else
        (void)mprotect(h->ptr, h->alloc_len, PROT_READ);
#endif
        h->locked = 0;
    }
    if (len > 0) memcpy(dst, h->ptr + off, (size_t)len);
    won_rt_vault_lock(vh);
    _won_vault_spin_unlock(h);
    return 0;
}

WON_RT_API void won_rt_vault_free(void *vh) {
    if (!vh) return;
    WonVaultHandle *h = (WonVaultHandle *)vh;
    _won_vault_spin_lock(h);
    uint8_t *p = won_rt_vault_unlock(vh);
    if (p) {
        volatile uint8_t *vp = (volatile uint8_t *)p;
        for (size_t i = 0; i < h->alloc_len; i++) vp[i] = 0;
        if (h->mlocked) {
            (void)munlock(p, h->alloc_len);
        }
        (void)munmap(p, h->alloc_len);
    }
#if defined(__linux__) && defined(__x86_64__) && defined(SYS_pkey_free)
    if (h->pkey >= 0) {
        (void)syscall(SYS_pkey_free, h->pkey);
    }
#endif
    _won_vault_spin_unlock(h);
    free(h);
}

WON_RT_API int32_t won_rt_mseal_ro(void *ptr, uint64_t len) {
    if (!ptr || len == 0) return -1;
    if (mprotect(ptr, (size_t)len, PROT_READ) != 0) return -errno;
#if defined(__linux__)
    if (syscall(SYS_mseal, ptr, (size_t)len, 0) != 0) return -errno;
    return 0;
#else
    return -ENOSYS;
#endif
}

WON_RT_API int32_t won_rt_landlock_allow_dir(const uint8_t *path, uint64_t plen, bool allow_write) {
#if defined(__linux__) && defined(WON_HAS_LANDLOCK_H) && defined(SYS_landlock_create_ruleset)
    if (!path || plen == 0 || plen >= 4095) return -EINVAL;
    char pbuf[4096];
    memcpy(pbuf, path, (size_t)plen);
    pbuf[plen] = '\0';
    long abi = syscall(SYS_landlock_create_ruleset, NULL, 0, LANDLOCK_CREATE_RULESET_VERSION);
    if (abi <= 0) return -ENOSYS;
    struct landlock_ruleset_attr attr;
    memset(&attr, 0, sizeof(attr));
    attr.handled_access_fs =
        LANDLOCK_ACCESS_FS_EXECUTE |
        LANDLOCK_ACCESS_FS_WRITE_FILE |
        LANDLOCK_ACCESS_FS_READ_FILE |
        LANDLOCK_ACCESS_FS_READ_DIR |
        LANDLOCK_ACCESS_FS_REMOVE_DIR |
        LANDLOCK_ACCESS_FS_REMOVE_FILE |
        LANDLOCK_ACCESS_FS_MAKE_CHAR |
        LANDLOCK_ACCESS_FS_MAKE_DIR |
        LANDLOCK_ACCESS_FS_MAKE_REG |
        LANDLOCK_ACCESS_FS_MAKE_SOCK |
        LANDLOCK_ACCESS_FS_MAKE_FIFO |
        LANDLOCK_ACCESS_FS_MAKE_BLOCK |
        LANDLOCK_ACCESS_FS_MAKE_SYM;
#ifdef LANDLOCK_ACCESS_FS_REFER
    if (abi >= 2) attr.handled_access_fs |= LANDLOCK_ACCESS_FS_REFER;
#endif
#ifdef LANDLOCK_ACCESS_FS_TRUNCATE
    if (abi >= 3) attr.handled_access_fs |= LANDLOCK_ACCESS_FS_TRUNCATE;
#endif
#ifdef LANDLOCK_ACCESS_FS_IOCTL_DEV
    if (abi >= 5) attr.handled_access_fs |= LANDLOCK_ACCESS_FS_IOCTL_DEV;
#endif
    int rfd = (int)syscall(SYS_landlock_create_ruleset, &attr, sizeof(attr), 0);
    if (rfd < 0) return -errno;
    int dfd = open(pbuf, O_PATH | O_CLOEXEC);
    if (dfd < 0) { int e = errno; close(rfd); return -e; }
    struct landlock_path_beneath_attr pa;
    memset(&pa, 0, sizeof(pa));
    pa.parent_fd = dfd;
    pa.allowed_access = LANDLOCK_ACCESS_FS_READ_FILE | LANDLOCK_ACCESS_FS_READ_DIR;
    if (allow_write) {
        pa.allowed_access |= LANDLOCK_ACCESS_FS_WRITE_FILE | LANDLOCK_ACCESS_FS_MAKE_REG | LANDLOCK_ACCESS_FS_REMOVE_FILE;
    }
    if (syscall(SYS_landlock_add_rule, rfd, LANDLOCK_RULE_PATH_BENEATH, &pa, 0) < 0) {
        int e = errno; close(dfd); close(rfd); return -e;
    }
    close(dfd);
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) < 0) {
        int e = errno; close(rfd); return -e;
    }
    if (syscall(SYS_landlock_restrict_self, rfd, 0) < 0) {
        int e = errno; close(rfd); return -e;
    }
    close(rfd);
    return (int32_t)abi;
#else
    (void)path; (void)plen; (void)allow_write;
    return -ENOSYS;
#endif
}

WON_RT_API int32_t won_rt_landlock_allow_tcp_port(uint16_t port, bool allow_bind, bool allow_connect) {
#if defined(__linux__) && defined(WON_HAS_LANDLOCK_H) && defined(SYS_landlock_create_ruleset) && defined(LANDLOCK_RULE_NET_PORT) && defined(LANDLOCK_ACCESS_NET_BIND_TCP) && defined(LANDLOCK_ACCESS_NET_CONNECT_TCP)
    long abi = syscall(SYS_landlock_create_ruleset, NULL, 0, LANDLOCK_CREATE_RULESET_VERSION);
    if (abi < 4) return -ENOSYS;
    struct landlock_ruleset_attr attr;
    memset(&attr, 0, sizeof(attr));
    attr.handled_access_net = LANDLOCK_ACCESS_NET_BIND_TCP | LANDLOCK_ACCESS_NET_CONNECT_TCP;
    int rfd = (int)syscall(SYS_landlock_create_ruleset, &attr, sizeof(attr), 0);
    if (rfd < 0) return -errno;
    uint64_t allowed = 0;
    if (allow_bind) allowed |= LANDLOCK_ACCESS_NET_BIND_TCP;
    if (allow_connect) allowed |= LANDLOCK_ACCESS_NET_CONNECT_TCP;
    if (allowed != 0) {
        struct landlock_net_port_attr np;
        memset(&np, 0, sizeof(np));
        np.allowed_access = allowed;
        np.port = (uint64_t)port;
        if (syscall(SYS_landlock_add_rule, rfd, LANDLOCK_RULE_NET_PORT, &np, 0) < 0) {
            int e = errno; close(rfd); return -e;
        }
    }
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) < 0) {
        int e = errno; close(rfd); return -e;
    }
    if (syscall(SYS_landlock_restrict_self, rfd, 0) < 0) {
        int e = errno; close(rfd); return -e;
    }
    close(rfd);
    return (int32_t)abi;
#else
    (void)port; (void)allow_bind; (void)allow_connect;
    return -ENOSYS;
#endif
}

#define _WON_BPF_DENY(sysno) do { \
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, (uint32_t)(sysno), 0, 1); \
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS); \
} while (0)
#define _WON_BPF_ALLOW(sysno) do { \
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, (uint32_t)(sysno), 0, 1); \
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW); \
} while (0)

WON_RT_API int32_t won_rt_lockdown(uint64_t flags) {
#if defined(__linux__)
    if (flags & 16ULL) {
        if (prctl(PR_SET_DUMPABLE, 0, 0, 0, 0) != 0) {
            if (flags & 32ULL) abort();
            return -errno;
        }
    }
    struct sock_filter f[256];
    int n = 0;
    /* Reject non-native ABI (blocks 32-bit int 0x80 and x32 seccomp bypasses) */
#if defined(__x86_64__)
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, arch));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, AUDIT_ARCH_X86_64, 1, 0);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#elif defined(__aarch64__)
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, arch));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, AUDIT_ARCH_AARCH64, 1, 0);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    /* Load syscall number */
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, nr));
#if defined(__x86_64__)
    /* Explicitly reject x32 ABI syscalls (bit 30 / 0x40000000 set) */
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JGE | BPF_K, 0x40000000U, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    if ((flags & 31ULL) == 31ULL) {
        /* Z-HIGH-04: Strict default-deny allowlist for lock_strict / --allow-caps=none --seal-caps */
        /* First enforce W^X on mmap and mprotect (allow only if PROT_EXEC is NOT set) */
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_mmap, 0, 4);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_mprotect, 0, 4);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);
        _WON_BPF_ALLOW(SYS_read);
        _WON_BPF_ALLOW(SYS_write);
#ifdef SYS_writev
        _WON_BPF_ALLOW(SYS_writev);
#endif
        _WON_BPF_ALLOW(SYS_close);
        _WON_BPF_ALLOW(SYS_fstat);
#ifdef SYS_newfstatat
        _WON_BPF_ALLOW(SYS_newfstatat);
#endif
        _WON_BPF_ALLOW(SYS_lseek);
        _WON_BPF_ALLOW(SYS_brk);
        _WON_BPF_ALLOW(SYS_munmap);
#ifdef SYS_mremap
        _WON_BPF_ALLOW(SYS_mremap);
#endif
#ifdef SYS_madvise
        _WON_BPF_ALLOW(SYS_madvise);
#endif
        _WON_BPF_ALLOW(SYS_rt_sigaction);
        _WON_BPF_ALLOW(SYS_rt_sigprocmask);
        _WON_BPF_ALLOW(SYS_rt_sigreturn);
#ifdef SYS_sigaltstack
        _WON_BPF_ALLOW(SYS_sigaltstack);
#endif
        _WON_BPF_ALLOW(SYS_exit);
        _WON_BPF_ALLOW(SYS_exit_group);
#ifdef SYS_futex
        _WON_BPF_ALLOW(SYS_futex);
#endif
#ifdef SYS_set_tid_address
        _WON_BPF_ALLOW(SYS_set_tid_address);
#endif
#ifdef SYS_set_robust_list
        _WON_BPF_ALLOW(SYS_set_robust_list);
#endif
#ifdef SYS_rseq
        _WON_BPF_ALLOW(SYS_rseq);
#endif
        _WON_BPF_ALLOW(SYS_getpid);
#ifdef SYS_gettid
        _WON_BPF_ALLOW(SYS_gettid);
#endif
        _WON_BPF_ALLOW(SYS_getuid);
        _WON_BPF_ALLOW(SYS_geteuid);
        _WON_BPF_ALLOW(SYS_getgid);
        _WON_BPF_ALLOW(SYS_getegid);
#ifdef SYS_clock_gettime
        _WON_BPF_ALLOW(SYS_clock_gettime);
#endif
#ifdef SYS_clock_getres
        _WON_BPF_ALLOW(SYS_clock_getres);
#endif
#ifdef SYS_gettimeofday
        _WON_BPF_ALLOW(SYS_gettimeofday);
#endif
#ifdef SYS_nanosleep
        _WON_BPF_ALLOW(SYS_nanosleep);
#endif
#ifdef SYS_clock_nanosleep
        _WON_BPF_ALLOW(SYS_clock_nanosleep);
#endif
#ifdef SYS_sched_yield
        _WON_BPF_ALLOW(SYS_sched_yield);
#endif
#ifdef SYS_getrandom
        _WON_BPF_ALLOW(SYS_getrandom);
#endif
#ifdef SYS_arch_prctl
        _WON_BPF_ALLOW(SYS_arch_prctl);
#endif
#ifdef SYS_getrlimit
        _WON_BPF_ALLOW(SYS_getrlimit);
#endif
#ifdef SYS_prctl
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_prctl, 0, 3);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[0]));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, PR_GET_SECCOMP, 0, 1);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);
#endif
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
    } else {
    if (flags & 1ULL) {
        _WON_BPF_DENY(SYS_execve);
#ifdef SYS_execveat
        _WON_BPF_DENY(SYS_execveat);
#endif
#ifdef SYS_fork
        _WON_BPF_DENY(SYS_fork);
#endif
#ifdef SYS_vfork
        _WON_BPF_DENY(SYS_vfork);
#endif
#ifdef SYS_clone
        _WON_BPF_DENY(SYS_clone);
#endif
#ifdef SYS_clone3
        _WON_BPF_DENY(SYS_clone3);
#endif
#ifdef SYS_memfd_create
        _WON_BPF_DENY(SYS_memfd_create);
#endif
    }
    if (flags & 4ULL) {
        _WON_BPF_DENY(SYS_socket);
#ifdef SYS_socketpair
        _WON_BPF_DENY(SYS_socketpair);
#endif
        _WON_BPF_DENY(SYS_connect);
        _WON_BPF_DENY(SYS_bind);
#ifdef SYS_listen
        _WON_BPF_DENY(SYS_listen);
#endif
#ifdef SYS_accept
        _WON_BPF_DENY(SYS_accept);
#endif
#ifdef SYS_accept4
        _WON_BPF_DENY(SYS_accept4);
#endif
#ifdef SYS_sendto
        _WON_BPF_DENY(SYS_sendto);
#endif
#ifdef SYS_sendmsg
        _WON_BPF_DENY(SYS_sendmsg);
#endif
    }
    if (flags & 8ULL) {
#ifdef SYS_open
        _WON_BPF_DENY(SYS_open);
#endif
        _WON_BPF_DENY(SYS_openat);
#ifdef SYS_openat2
        _WON_BPF_DENY(SYS_openat2);
#endif
#ifdef SYS_creat
        _WON_BPF_DENY(SYS_creat);
#endif
#ifdef SYS_unlink
        _WON_BPF_DENY(SYS_unlink);
#endif
#ifdef SYS_unlinkat
        _WON_BPF_DENY(SYS_unlinkat);
#endif
#ifdef SYS_rename
        _WON_BPF_DENY(SYS_rename);
#endif
#ifdef SYS_renameat
        _WON_BPF_DENY(SYS_renameat);
#endif
#ifdef SYS_renameat2
        _WON_BPF_DENY(SYS_renameat2);
#endif
#ifdef SYS_mkdir
        _WON_BPF_DENY(SYS_mkdir);
#endif
#ifdef SYS_mkdirat
        _WON_BPF_DENY(SYS_mkdirat);
#endif
#ifdef SYS_rmdir
        _WON_BPF_DENY(SYS_rmdir);
#endif
#ifdef SYS_chmod
        _WON_BPF_DENY(SYS_chmod);
#endif
#ifdef SYS_fchmod
        _WON_BPF_DENY(SYS_fchmod);
#endif
#ifdef SYS_fchmodat
        _WON_BPF_DENY(SYS_fchmodat);
#endif
#ifdef SYS_symlink
        _WON_BPF_DENY(SYS_symlink);
#endif
#ifdef SYS_symlinkat
        _WON_BPF_DENY(SYS_symlinkat);
#endif
#ifdef SYS_link
        _WON_BPF_DENY(SYS_link);
#endif
#ifdef SYS_linkat
        _WON_BPF_DENY(SYS_linkat);
#endif
#ifdef SYS_truncate
        _WON_BPF_DENY(SYS_truncate);
#endif
    }
    if (flags & 16ULL) {
        _WON_BPF_DENY(SYS_ptrace);
#ifdef SYS_process_vm_readv
        _WON_BPF_DENY(SYS_process_vm_readv);
#endif
#ifdef SYS_process_vm_writev
        _WON_BPF_DENY(SYS_process_vm_writev);
#endif
#ifdef SYS_userfaultfd
        _WON_BPF_DENY(SYS_userfaultfd);
#endif
#ifdef SYS_bpf
        _WON_BPF_DENY(SYS_bpf);
#endif
#ifdef SYS_pkey_mprotect
        _WON_BPF_DENY(SYS_pkey_mprotect);
#endif
#ifdef SYS_io_uring_setup
        _WON_BPF_DENY(SYS_io_uring_setup);
#endif
#ifdef SYS_io_uring_enter
        _WON_BPF_DENY(SYS_io_uring_enter);
#endif
#ifdef SYS_io_uring_register
        _WON_BPF_DENY(SYS_io_uring_register);
#endif
#ifdef SYS_open_by_handle_at
        _WON_BPF_DENY(SYS_open_by_handle_at);
#endif
#ifdef SYS_ftruncate
        _WON_BPF_DENY(SYS_ftruncate);
#endif
#ifdef SYS_splice
        _WON_BPF_DENY(SYS_splice);
#endif
#ifdef SYS_sendfile
        _WON_BPF_DENY(SYS_sendfile);
#endif
#ifdef SYS_recvmsg
        _WON_BPF_DENY(SYS_recvmsg);
#endif
#ifdef SYS_sendmmsg
        _WON_BPF_DENY(SYS_sendmmsg);
#endif
#ifdef SYS_setsockopt
        _WON_BPF_DENY(SYS_setsockopt);
#endif
    }
    if (flags & 2ULL) {
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_mmap, 0, 3);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, nr));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_mprotect, 0, 3);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#ifdef SYS_pkey_mprotect
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, nr));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_pkey_mprotect, 0, 3);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
        f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
        f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    }
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);
    }

    struct sock_fprog prog;
    prog.len = (unsigned short)n;
    prog.filter = f;
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) != 0) {
        if (flags & 32ULL) abort();
        return -errno;
    }
    if (prctl(PR_SET_SECCOMP, SECCOMP_MODE_FILTER, &prog) != 0) {
        if (flags & 32ULL) abort();
        return -errno;
    }
    _won_rt_seccomp_locked_flag = 1;
    if (flags & 16ULL) {
        _won_seal_pkey_blocked = 1;
    }
    return 0;
#else
    if (flags & 32ULL) abort();
    return -ENOSYS;
#endif
}


/* === WON 4.6.A Runtime Helpers: stderr, wall-clock UTC, CSPRNG, copy_file === */
WON_RT_API int64_t won_rt_unix_epoch_secs(void) {
#if defined(_WIN32)
    return (int64_t)time(NULL);
#else
    struct timespec ts;
    if (clock_gettime(CLOCK_REALTIME, &ts) == 0) {
        return (int64_t)ts.tv_sec;
    }
    return (int64_t)time(NULL);
#endif
}

WON_RT_API int64_t won_rt_unix_epoch_ms(void) {
#if defined(_WIN32)
    return (int64_t)time(NULL) * 1000LL;
#else
    struct timespec ts;
    if (clock_gettime(CLOCK_REALTIME, &ts) == 0) {
        return (int64_t)ts.tv_sec * 1000LL + (int64_t)(ts.tv_nsec / 1000000L);
    }
    return (int64_t)time(NULL) * 1000LL;
#endif
}

static inline void won_rt_secure_zero(void *ptr, size_t len) {
    if (!ptr || len == 0) return;
    volatile unsigned char *p = (volatile unsigned char *)ptr;
    while (len--) { *p++ = 0; }
}

WON_RT_API int32_t won_rt_csprng_fill(uint8_t *dst, uint64_t n) {
    if (n == 0) return 0;
    if (!dst) return -1;
#if defined(__linux__) && defined(SYS_getrandom)
    uint64_t off = 0;
    while (off < n) {
        long r = syscall(SYS_getrandom, dst + off, (size_t)(n - off), 0);
        if (r > 0) {
            off += (uint64_t)r;
            continue;
        }
        if (r < 0 && errno == EINTR) continue;
        break;
    }
    if (off == n) return 0;
#endif
    FILE *f = fopen("/dev/urandom", "rb");
    if (!f) return -1;
    size_t got = fread(dst, 1, (size_t)n, f);
    fclose(f);
    return (got == (size_t)n) ? 0 : -1;
}

WON_RT_API int32_t won_rt_copy_file(const uint8_t *src, uint64_t slen, const uint8_t *dst, uint64_t dlen) {
    if (!src || !dst || slen == 0 || dlen == 0) return -1;
    char *sp = (char *)malloc((size_t)slen + 1);
    char *dp = (char *)malloc((size_t)dlen + 1);
    if (!sp || !dp) { free(sp); free(dp); return -1; }
    memcpy(sp, src, (size_t)slen); sp[slen] = '\0';
    memcpy(dp, dst, (size_t)dlen); dp[dlen] = '\0';
    FILE *fin = fopen(sp, "rb");
    if (!fin) { free(sp); free(dp); return -1; }
    FILE *fout = fopen(dp, "wb");
    if (!fout) { fclose(fin); free(sp); free(dp); return -1; }
    uint8_t buf[16384];
    int32_t rc = 0;
    for (;;) {
        size_t r = fread(buf, 1, sizeof(buf), fin);
        if (r > 0) {
            if (fwrite(buf, 1, r, fout) != r) { rc = -1; break; }
        }
        if (r < sizeof(buf)) {
            if (ferror(fin)) rc = -1;
            break;
        }
    }
    fclose(fin);
    if (fclose(fout) != 0) rc = -1;
    free(sp);
    free(dp);
    return rc;
}


/* === MED-03: Deterministic C11 integer division, remainder & masked shift helpers (KATS NOVA parity) === */
#ifndef WON_C11_SAFE_ARITH
#define WON_C11_SAFE_ARITH
#include <signal.h>
static inline int64_t won_rt_div_i64(int64_t a, int64_t b) {
    if (b == 0 || (a == INT64_MIN && b == -1)) { raise(SIGFPE); _exit(136); }
    return a / b;
}
static inline int64_t won_rt_rem_i64(int64_t a, int64_t b) {
    if (b == 0 || (a == INT64_MIN && b == -1)) { raise(SIGFPE); _exit(136); }
    return a % b;
}
static inline uint64_t won_rt_div_u64(uint64_t a, uint64_t b) {
    if (b == 0) { raise(SIGFPE); _exit(136); }
    return a / b;
}
static inline uint64_t won_rt_rem_u64(uint64_t a, uint64_t b) {
    if (b == 0) { raise(SIGFPE); _exit(136); }
    return a % b;
}
static inline int32_t won_rt_div_i32(int32_t a, int32_t b) {
    if (b == 0 || (a == INT32_MIN && b == -1)) { raise(SIGFPE); _exit(136); }
    return a / b;
}
static inline int32_t won_rt_rem_i32(int32_t a, int32_t b) {
    if (b == 0 || (a == INT32_MIN && b == -1)) { raise(SIGFPE); _exit(136); }
    return a % b;
}
static inline uint32_t won_rt_div_u32(uint32_t a, uint32_t b) {
    if (b == 0) { raise(SIGFPE); _exit(136); }
    return a / b;
}
static inline uint32_t won_rt_rem_u32(uint32_t a, uint32_t b) {
    if (b == 0) { raise(SIGFPE); _exit(136); }
    return a % b;
}
static inline int64_t won_rt_shl_i64(int64_t a, int64_t b) {
    return (int64_t)(((uint64_t)a) << (((uint64_t)b) & 63u));
}
static inline uint64_t won_rt_shl_u64(uint64_t a, uint64_t b) {
    return a << (b & 63u);
}
static inline int64_t won_rt_shr_i64(int64_t a, int64_t b) {
    return a >> (((uint64_t)b) & 63u);
}
static inline uint64_t won_rt_shr_u64(uint64_t a, uint64_t b) {
    return a >> (b & 63u);
}
static inline int32_t won_rt_shl_i32(int32_t a, int32_t b) {
    return (int32_t)(((uint32_t)a) << (((uint32_t)b) & 31u));
}
static inline uint32_t won_rt_shl_u32(uint32_t a, uint32_t b) {
    return a << (b & 31u);
}
static inline int32_t won_rt_shr_i32(int32_t a, int32_t b) {
    return a >> (((uint32_t)b) & 31u);
}
static inline uint32_t won_rt_shr_u32(uint32_t a, uint32_t b) {
    return a >> (b & 31u);
}
#endif /* WON_C11_SAFE_ARITH */


/* === HIGH-03, Z-HIGH-02, Z-HIGH-03, Z-LOW-01 & MCP stdio helpers === */
#if !defined(_WIN32)
#include <sys/wait.h>
#include <sys/resource.h>
#include <fcntl.h>
#include <limits.h>
extern char *realpath(const char *path, char *resolved_path);
#endif

WON_RT_API int64_t won_rt_monotonic_ms(void) {
#if defined(_WIN32)
    return 0;
#else
    struct timespec ts;
    ts.tv_sec = 0; ts.tv_nsec = 0;
    (void)clock_gettime(CLOCK_MONOTONIC, &ts);
    return (int64_t)ts.tv_sec * 1000 + (int64_t)(ts.tv_nsec / 1000000);
#endif
}

WON_RT_API uint64_t won_rt_csprng_u64(void) {
    uint64_t v = 0;
    if (won_rt_csprng_fill((uint8_t *)&v, (uint64_t)sizeof(v)) == 0) {
        return v;
    }
    return ((uint64_t)won_rt_monotonic_ms() * 0x9E3779B97F4A7C15ULL) ^ ((uint64_t)(uintptr_t)&v);
}

WON_RT_API void won_rt_stdout_unbuf(void) {
    (void)setvbuf(stdout, NULL, _IONBF, 0);
}

WON_RT_API void won_rt_stdout_flush(void) {
    (void)fflush(stdout);
}

#if !defined(_WIN32)
extern char *realpath(const char *, char *);
#endif
WON_RT_API int32_t won_rt_realpath_in_workspace(const uint8_t *path, uint64_t len) {
#if defined(_WIN32)
    (void)path; (void)len;
    return 0;
#else
    if (!path || len == 0 || len >= 4096) return 0;
    char cpath[4096];
    for (uint64_t i = 0; i < len; i++) {
        if (path[i] == 0) return 0;
        cpath[i] = (char)path[i];
    }
    cpath[len] = '\0';
    char cwd_raw[4096];
    if (!getcwd(cwd_raw, sizeof(cwd_raw))) return 0;
    char canon_cwd[PATH_MAX];
    if (!realpath(cwd_raw, canon_cwd)) return 0;
    char canon_target[PATH_MAX];
    if (!realpath(cpath, canon_target)) return 0;
    size_t cwd_len = strlen(canon_cwd);
    while (cwd_len > 1 && canon_cwd[cwd_len - 1] == '/') {
        canon_cwd[--cwd_len] = '\0';
    }
    if (cwd_len == 1 && canon_cwd[0] == '/') {
        return canon_target[0] == '/' ? 1 : 0;
    }
    if (strcmp(canon_target, canon_cwd) == 0) return 1;
    if (strncmp(canon_target, canon_cwd, cwd_len) == 0 && canon_target[cwd_len] == '/') return 1;
    return 0;
#endif
}

static _Atomic uint64_t _won_rt_tmp_seq = 0;
WON_RT_API int64_t won_rt_mkdtemp_0700(uint8_t *buf, uint64_t cap) {
#if defined(_WIN32)
    (void)buf; (void)cap;
    return -1;
#else
    if (!buf || cap < 40) return -1;
    const char *base = getenv("TMPDIR");
    if (!base || base[0] == '\0') base = "/tmp";
    size_t blen = strlen(base);
    while (blen > 1 && base[blen - 1] == '/') blen--;
    uint64_t pid = (uint64_t)getpid();
    char cand[512];
    for (int attempt = 0; attempt < 128; attempt++) {
        uint64_t rnd = 0;
        if (won_rt_csprng_fill((uint8_t *)&rnd, (uint64_t)sizeof(rnd)) != 0) {
            struct timespec ts;
            ts.tv_sec = 0; ts.tv_nsec = 0;
            (void)clock_gettime(CLOCK_MONOTONIC, &ts);
            uint64_t seq = atomic_fetch_add_explicit(&_won_rt_tmp_seq, 1ULL, memory_order_relaxed) + 1ULL;
            rnd = ((uint64_t)ts.tv_nsec ^ ((uint64_t)ts.tv_sec << 21) ^ (seq * 0x9E3779B97F4A7C15ULL));
        }
        int n = snprintf(cand, sizeof(cand), "%.*s/won_mcp_%llu_%016llx",
                         (int)blen, base,
                         (unsigned long long)pid,
                         (unsigned long long)rnd);
        if (n <= 0 || (size_t)n >= sizeof(cand)) return -1;
        if (mkdir(cand, 0700) == 0) {
            (void)chmod(cand, 0700);
            size_t len = (size_t)n;
            if (len + 1 > (size_t)cap) { (void)rmdir(cand); return -1; }
            memcpy(buf, cand, len + 1);
            return (int64_t)len;
        }
        if (errno != EEXIST) return -1;
    }
    return -1;
#endif
}

WON_RT_API int32_t won_rt_rmdir_path(const uint8_t *path, uint64_t len) {
#if defined(_WIN32)
    (void)path; (void)len; return -1;
#else
    if (!path || len == 0 || len >= 512) return -1;
    char tmp[512];
    memcpy(tmp, path, (size_t)len);
    tmp[len] = '\0';
    return rmdir(tmp) == 0 ? 0 : -1;
#endif
}

WON_RT_API int32_t won_rt_exec_bin_timeout(const uint8_t *bin_path, uint64_t bin_len, int64_t timeout_secs, uint8_t *out_buf, uint64_t out_cap, uint64_t *out_len) {
#if defined(_WIN32)
    (void)bin_path; (void)bin_len; (void)timeout_secs; (void)out_buf; (void)out_cap;
    if (out_len) *out_len = 0;
    return -1;
#else
    if (out_len) *out_len = 0;
    if (!bin_path || bin_len == 0 || bin_len >= 512) return -1;
    char bpath[512];
    memcpy(bpath, bin_path, (size_t)bin_len);
    bpath[bin_len] = '\0';
    int pfd[2];
    if (pipe(pfd) != 0) return -1;
    pid_t pid = fork();
    if (pid < 0) {
        close(pfd[0]); close(pfd[1]);
        return -1;
    }
    if (pid == 0) {
        close(pfd[0]);
        dup2(pfd[1], STDOUT_FILENO);
        dup2(pfd[1], STDERR_FILENO);
        close(pfd[1]);
        int devnull = open("/dev/null", O_RDONLY);
        if (devnull >= 0) { dup2(devnull, STDIN_FILENO); close(devnull); }
        struct rlimit rl_as;
        rl_as.rlim_cur = (rlim_t)(256ULL * 1024ULL * 1024ULL);
        rl_as.rlim_max = (rlim_t)(256ULL * 1024ULL * 1024ULL);
        (void)setrlimit(RLIMIT_AS, &rl_as);
        struct rlimit rl_fsize;
        rl_fsize.rlim_cur = 0;
        rl_fsize.rlim_max = 0;
        (void)setrlimit(RLIMIT_FSIZE, &rl_fsize);
        char *argv_exec[2];
        argv_exec[0] = bpath;
        argv_exec[1] = NULL;
        execv(bpath, argv_exec);
        _exit(127);
    }
    close(pfd[1]);
    int fl = fcntl(pfd[0], F_GETFL, 0);
    if (fl >= 0) fcntl(pfd[0], F_SETFL, fl | O_NONBLOCK);
    struct timespec t0, tnow;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    uint64_t total = 0;
    int truncated = 0;
    uint8_t sink[4096];
    int status = 0;
    int exited = 0;
    int timed_out = 0;
    while (!exited) {
        for (;;) {
            if (out_buf && total + 1 < out_cap) {
                ssize_t r = read(pfd[0], out_buf + total, (size_t)(out_cap - 1 - total));
                if (r > 0) {
                    total += (uint64_t)r;
                    continue;
                }
                break;
            } else {
                ssize_t r = read(pfd[0], sink, sizeof(sink));
                if (r > 0) {
                    truncated = 1;
                    continue;
                }
                break;
            }
        }
        pid_t w = waitpid(pid, &status, WNOHANG);
        if (w == pid) {
            exited = 1;
            break;
        }
        clock_gettime(CLOCK_MONOTONIC, &tnow);
        int64_t elapsed_ms = (int64_t)(tnow.tv_sec - t0.tv_sec) * 1000 + (int64_t)(tnow.tv_nsec - t0.tv_nsec) / 1000000;
        if (timeout_secs > 0 && elapsed_ms >= timeout_secs * 1000) {
            timed_out = 1;
            kill(pid, SIGKILL);
            waitpid(pid, &status, 0);
            break;
        }
        struct timespec slp;
        slp.tv_sec = 0;
        slp.tv_nsec = 5000000; /* 5ms */
        nanosleep(&slp, NULL);
    }
    if (!timed_out) {
        for (;;) {
            if (out_buf && total + 1 < out_cap) {
                ssize_t r = read(pfd[0], out_buf + total, (size_t)(out_cap - 1 - total));
                if (r > 0) {
                    total += (uint64_t)r;
                    continue;
                }
                break;
            } else {
                ssize_t r = read(pfd[0], sink, sizeof(sink));
                if (r > 0) {
                    truncated = 1;
                    continue;
                }
                break;
            }
        }
    }
    close(pfd[0]);
    if (truncated && out_buf && out_cap > 32) {
        const char *tag = "\n[output truncated]";
        size_t tlen = strlen(tag);
        if (total + tlen + 1 > out_cap) {
            total = out_cap - 1 - tlen;
        }
        memcpy(out_buf + total, tag, tlen);
        total += tlen;
    }
    if (out_buf && out_cap > 0) out_buf[total] = '\0';
    if (out_len) *out_len = total;
    if (timed_out) return 124;
    if (WIFEXITED(status)) return WEXITSTATUS(status);
    if (WIFSIGNALED(status)) return 128 + WTERMSIG(status);
    return 1;
#endif
}

/* ============================================================================
 * WON 4.7.A MCP Runtime Primitives:
 *   1. won_rt_exec_bin_timeout_ex: isolated execution with separate stdout/stderr,
 *      RLIMIT_AS/FSIZE/NOFILE/CPU, sanitized envp, process-group kill, ms timing.
 *   2. won_rt_stdlib_search: pure C11 recursive *.won declaration searcher
 *      (zero grep, zero shell, deterministic ranking, structured JSON output).
 * ============================================================================ */

WON_RT_API int32_t won_rt_exec_bin_timeout_ex(
    const uint8_t *bin_path, uint64_t bin_len,
    int64_t timeout_ms,
    uint8_t *stdout_buf, uint64_t stdout_cap, uint64_t *stdout_len,
    uint8_t *stderr_buf, uint64_t stderr_cap, uint64_t *stderr_len,
    int32_t *status_kind, int64_t *duration_ms, int32_t *truncated_flag)
{
    if (stdout_len) *stdout_len = 0;
    if (stderr_len) *stderr_len = 0;
    if (stdout_buf && stdout_cap > 0) stdout_buf[0] = '\0';
    if (stderr_buf && stderr_cap > 0) stderr_buf[0] = '\0';
    if (status_kind) *status_kind = 3;
    if (duration_ms) *duration_ms = 0;
    if (truncated_flag) *truncated_flag = 0;

    if (!bin_path || bin_len == 0 || bin_len >= 4096) return -1;
    if (timeout_ms <= 0) timeout_ms = 5000;
    if (timeout_ms > 30000) timeout_ms = 30000;

#if defined(_WIN32)
    return -1;
#else
    char path[4096];
    memcpy(path, bin_path, (size_t)bin_len);
    path[bin_len] = '\0';

    int out_pfd[2];
    int err_pfd[2];
    if (pipe(out_pfd) != 0) return -1;
    if (pipe(err_pfd) != 0) {
        close(out_pfd[0]);
        close(out_pfd[1]);
        return -1;
    }
    fcntl(out_pfd[0], F_SETFD, FD_CLOEXEC);
    fcntl(out_pfd[1], F_SETFD, FD_CLOEXEC);
    fcntl(err_pfd[0], F_SETFD, FD_CLOEXEC);
    fcntl(err_pfd[1], F_SETFD, FD_CLOEXEC);

    int64_t t_start = won_rt_monotonic_ms();
    pid_t pid = fork();
    if (pid < 0) {
        close(out_pfd[0]); close(out_pfd[1]);
        close(err_pfd[0]); close(err_pfd[1]);
        return -1;
    }

    if (pid == 0) {
        setpgid(0, 0);
        int devnull = open("/dev/null", O_RDONLY);
        if (devnull >= 0) {
            dup2(devnull, STDIN_FILENO);
            close(devnull);
        }
        dup2(out_pfd[1], STDOUT_FILENO);
        dup2(err_pfd[1], STDERR_FILENO);
        close(out_pfd[0]); close(out_pfd[1]);
        close(err_pfd[0]); close(err_pfd[1]);

        struct rlimit rl;
        rl.rlim_cur = 256ULL * 1024ULL * 1024ULL;
        rl.rlim_max = 256ULL * 1024ULL * 1024ULL;
        setrlimit(RLIMIT_AS, &rl);

        rl.rlim_cur = 0;
        rl.rlim_max = 0;
        setrlimit(RLIMIT_FSIZE, &rl);

        rl.rlim_cur = 64;
        rl.rlim_max = 64;
        setrlimit(RLIMIT_NOFILE, &rl);

        rlim_t cpu_s = (rlim_t)((timeout_ms + 999) / 1000 + 1);
        rl.rlim_cur = cpu_s;
        rl.rlim_max = cpu_s;
        setrlimit(RLIMIT_CPU, &rl);

        char *argv[2];
        argv[0] = path;
        argv[1] = NULL;
        char *envp[3];
        envp[0] = (char *)"PATH=/usr/bin:/bin";
        envp[1] = (char *)"LC_ALL=C";
        envp[2] = NULL;
        execve(path, argv, envp);
        _exit(127);
    }

    (void)setpgid(pid, pid);
    close(out_pfd[1]);
    close(err_pfd[1]);
    fcntl(out_pfd[0], F_SETFL, fcntl(out_pfd[0], F_GETFL, 0) | O_NONBLOCK);
    fcntl(err_pfd[0], F_SETFL, fcntl(err_pfd[0], F_GETFL, 0) | O_NONBLOCK);

    uint64_t out_total = 0;
    uint64_t err_total = 0;
    int out_open = 1;
    int err_open = 1;
    int trunc = 0;
    int timed_out = 0;
    int reaped = 0;
    int wstatus = 0;

    while (out_open || err_open || !reaped) {
        int64_t elapsed = won_rt_monotonic_ms() - t_start;
        if (!timed_out && elapsed >= timeout_ms) {
            timed_out = 1;
            kill(-pid, SIGKILL);
            kill(pid, SIGKILL);
        }

        if (!reaped) {
            pid_t w = waitpid(pid, &wstatus, WNOHANG);
            if (w == pid) {
                reaped = 1;
            }
        }

        struct pollfd fds[2];
        nfds_t nfds = 0;
        int out_idx = -1, err_idx = -1;
        if (out_open) {
            out_idx = (int)nfds;
            fds[nfds].fd = out_pfd[0];
            fds[nfds].events = POLLIN | POLLHUP;
            fds[nfds].revents = 0;
            nfds++;
        }
        if (err_open) {
            err_idx = (int)nfds;
            fds[nfds].fd = err_pfd[0];
            fds[nfds].events = POLLIN | POLLHUP;
            fds[nfds].revents = 0;
            nfds++;
        }

        int wait_ms = 25;
        if (!timed_out) {
            int64_t rem = timeout_ms - elapsed;
            if (rem < 1) rem = 1;
            if (rem < wait_ms) wait_ms = (int)rem;
        }
        if (nfds > 0) {
            (void)poll(fds, nfds, wait_ms);
        } else if (!reaped) {
            struct timespec ts_sleep;
            ts_sleep.tv_sec = 0;
            ts_sleep.tv_nsec = 10000000L;
            nanosleep(&ts_sleep, NULL);
        }

        if (out_open && out_idx >= 0 && (fds[out_idx].revents & (POLLIN | POLLHUP | POLLERR))) {
            uint8_t tmp[4096];
            for (;;) {
                ssize_t n = read(out_pfd[0], tmp, sizeof(tmp));
                if (n > 0) {
                    uint64_t nu = (uint64_t)n;
                    if (stdout_buf && stdout_cap > 1) {
                        uint64_t avail = (stdout_cap - 1 > out_total) ? (stdout_cap - 1 - out_total) : 0;
                        uint64_t copy_n = nu < avail ? nu : avail;
                        if (copy_n > 0) {
                            memcpy(stdout_buf + out_total, tmp, (size_t)copy_n);
                            out_total += copy_n;
                        }
                        if (copy_n < nu) trunc = 1;
                    }
                } else if (n == 0) {
                    out_open = 0;
                    break;
                } else {
                    if (errno == EAGAIN || errno == EWOULDBLOCK) break;
                    out_open = 0;
                    break;
                }
            }
        }

        if (err_open && err_idx >= 0 && (fds[err_idx].revents & (POLLIN | POLLHUP | POLLERR))) {
            uint8_t tmp[4096];
            for (;;) {
                ssize_t n = read(err_pfd[0], tmp, sizeof(tmp));
                if (n > 0) {
                    uint64_t nu = (uint64_t)n;
                    if (stderr_buf && stderr_cap > 1) {
                        uint64_t avail = (stderr_cap - 1 > err_total) ? (stderr_cap - 1 - err_total) : 0;
                        uint64_t copy_n = nu < avail ? nu : avail;
                        if (copy_n > 0) {
                            memcpy(stderr_buf + err_total, tmp, (size_t)copy_n);
                            err_total += copy_n;
                        }
                        if (copy_n < nu) trunc = 1;
                    }
                } else if (n == 0) {
                    err_open = 0;
                    break;
                } else {
                    if (errno == EAGAIN || errno == EWOULDBLOCK) break;
                    err_open = 0;
                    break;
                }
            }
        }

        if (timed_out && reaped && !out_open && !err_open) break;
        if (timed_out && !reaped) {
            pid_t w = waitpid(pid, &wstatus, WNOHANG);
            if (w == pid) reaped = 1;
        }
        if (timed_out && reaped) {
            /* Drain briefly then close */
            out_open = 0;
            err_open = 0;
            break;
        }
    }

    close(out_pfd[0]);
    close(err_pfd[0]);
    if (!reaped) {
        (void)waitpid(pid, &wstatus, 0);
    }

    int64_t dur = won_rt_monotonic_ms() - t_start;
    if (dur < 0) dur = 0;

    if (stdout_buf && stdout_cap > 0) stdout_buf[out_total] = '\0';
    if (stderr_buf && stderr_cap > 0) stderr_buf[err_total] = '\0';
    if (stdout_len) *stdout_len = out_total;
    if (stderr_len) *stderr_len = err_total;
    if (duration_ms) *duration_ms = dur;
    if (truncated_flag) *truncated_flag = trunc;

    if (timed_out) {
        if (status_kind) *status_kind = 1;
        return 124;
    }
    if (WIFEXITED(wstatus)) {
        if (status_kind) *status_kind = 0;
        return WEXITSTATUS(wstatus);
    }
    if (WIFSIGNALED(wstatus)) {
        int sig = WTERMSIG(wstatus);
        if (status_kind) *status_kind = 2;
        return 128 + sig;
    }
    if (status_kind) *status_kind = 3;
    return -1;
#endif
}

/* --- Native stdlib declaration searcher (pure C11, zero shell/grep) --- */

typedef struct {
    char module[128];
    char kind[16];
    char name[128];
    char qualified[256];
    char signature[384];
    char doc[256];
    char file[256];
    int32_t line;
    int32_t score;
} WonStdlibEntry;

typedef struct {
    WonStdlibEntry *items;
    size_t len;
    size_t cap;
    char q_lower[256];
    char q_tokens[16][64];
    int q_ntokens;
    char mod_filter_lower[128];
} WonStdlibCollector;

static char won_ascii_lower(char c) {
    if (c >= 'A' && c <= 'Z') return (char)(c + 32);
    return c;
}

static void won_str_to_lower(const char *src, char *dst, size_t dst_cap) {
    size_t i = 0;
    while (src[i] && i + 1 < dst_cap) {
        dst[i] = won_ascii_lower(src[i]);
        i++;
    }
    dst[i] = '\0';
}

static int won_is_tok_sep(char c) {
    return c == '_' || c == '/' || c == ':' || c == '.' || c == '-' || c == ' ' || c == '\t';
}

static int won_tokenize_query(const char *q_lower, char tokens[16][64]) {
    int n = 0;
    size_t i = 0;
    while (q_lower[i] && n < 16) {
        while (q_lower[i] && won_is_tok_sep(q_lower[i])) i++;
        if (!q_lower[i]) break;
        size_t j = 0;
        while (q_lower[i] && !won_is_tok_sep(q_lower[i]) && j < 63) {
            tokens[n][j++] = q_lower[i++];
        }
        tokens[n][j] = '\0';
        if (j > 0) n++;
    }
    return n;
}

static int won_ci_contains(const char *haystack_lower, const char *needle_lower) {
    if (!needle_lower[0]) return 1;
    return strstr(haystack_lower, needle_lower) != NULL;
}

static int won_score_entry(const WonStdlibEntry *e, const WonStdlibCollector *col) {
    char name_l[128], qual_l[256], mod_l[128], sig_l[384], doc_l[256];
    won_str_to_lower(e->name, name_l, sizeof(name_l));
    won_str_to_lower(e->qualified, qual_l, sizeof(qual_l));
    won_str_to_lower(e->module, mod_l, sizeof(mod_l));
    won_str_to_lower(e->signature, sig_l, sizeof(sig_l));
    won_str_to_lower(e->doc, doc_l, sizeof(doc_l));

    if (col->mod_filter_lower[0]) {
        if (!won_ci_contains(mod_l, col->mod_filter_lower)) return 0;
    }

    const char *q = col->q_lower;
    if (!q[0]) return 100;

    /* Normalize slash query to :: for module comparison */
    char q_mod[256];
    size_t qi = 0, qo = 0;
    while (q[qi] && qo + 2 < sizeof(q_mod)) {
        if (q[qi] == '/') {
            q_mod[qo++] = ':';
            q_mod[qo++] = ':';
        } else {
            q_mod[qo++] = q[qi];
        }
        qi++;
    }
    q_mod[qo] = '\0';

    if (strcmp(name_l, q) == 0) return 1000;
    if (strcmp(qual_l, q) == 0 || strcmp(qual_l, q_mod) == 0) return 950;
    if (strcmp(mod_l, q_mod) == 0) return 900;
    if (strncmp(name_l, q, strlen(q)) == 0) return 750;
    if (won_ci_contains(mod_l, q_mod)) return 600;
    if (won_ci_contains(name_l, q)) return 550;
    if (won_ci_contains(qual_l, q) || won_ci_contains(qual_l, q_mod)) return 500;
    if (won_ci_contains(sig_l, q)) return 400;

    /* Multi-token match (e.g. "hashmap_get" -> "hashmap_i64_get", "collections/hashmap") */
    if (col->q_ntokens >= 2) {
        char combined[1024];
        snprintf(combined, sizeof(combined), "%s::%s %s %s", mod_l, name_l, sig_l, doc_l);
        int all_hit = 1;
        for (int t = 0; t < col->q_ntokens; t++) {
            if (!won_ci_contains(combined, col->q_tokens[t])) {
                all_hit = 0;
                break;
            }
        }
        if (all_hit) return 350;
    }

    if (won_ci_contains(doc_l, q)) return 200;
    return 0;
}

static void won_stdlib_push(WonStdlibCollector *col, const WonStdlibEntry *e) {
    if (col->len >= col->cap) {
        size_t ncap = col->cap ? col->cap * 2 : 128;
        WonStdlibEntry *nitems = (WonStdlibEntry *)realloc(col->items, ncap * sizeof(WonStdlibEntry));
        if (!nitems) return;
        col->items = nitems;
        col->cap = ncap;
    }
    col->items[col->len++] = *e;
}

static void won_stdlib_scan_file(WonStdlibCollector *col, const char *full_path, const char *rel_path) {
    FILE *fp = fopen(full_path, "rb");
    if (!fp) return;

    /* Derive module path: e.g. "collections/hashmap.won" -> "std::collections::hashmap" */
    char mod_path[128];
    char short_mod[64];
    snprintf(mod_path, sizeof(mod_path), "std::");
    size_t mp = strlen(mod_path);
    size_t rlen = strlen(rel_path);
    if (rlen > 4 && strcmp(rel_path + rlen - 4, ".won") == 0) {
        rlen -= 4;
    }
    size_t last_slash = 0;
    for (size_t i = 0; i < rlen && mp + 2 < sizeof(mod_path); i++) {
        if (rel_path[i] == '/') {
            mod_path[mp++] = ':';
            mod_path[mp++] = ':';
            last_slash = i + 1;
        } else {
            mod_path[mp++] = rel_path[i];
        }
    }
    mod_path[mp] = '\0';
    size_t sm_len = rlen > last_slash ? rlen - last_slash : 0;
    if (sm_len >= sizeof(short_mod)) sm_len = sizeof(short_mod) - 1;
    memcpy(short_mod, rel_path + last_slash, sm_len);
    short_mod[sm_len] = '\0';

    char line_buf[1024];
    char last_doc[256];
    last_doc[0] = '\0';
    int32_t lineno = 0;

    while (fgets(line_buf, sizeof(line_buf), fp)) {
        lineno++;
        size_t l = strlen(line_buf);
        while (l > 0 && (line_buf[l - 1] == '\n' || line_buf[l - 1] == '\r')) {
            line_buf[--l] = '\0';
        }
        if (l == 0) {
            last_doc[0] = '\0';
            continue;
        }
        /* Capture single-line doc comment immediately above a pub decl */
        if (line_buf[0] == '/' && line_buf[1] == '/') {
            const char *d = line_buf + 2;
            while (*d == '/' || *d == ' ' || *d == '\t') d++;
            snprintf(last_doc, sizeof(last_doc), "%s", d);
            continue;
        }
        /* Only top-level pub declarations (no leading indent) */
        if (strncmp(line_buf, "pub ", 4) != 0) {
            last_doc[0] = '\0';
            continue;
        }
        const char *p = line_buf + 4;
        const char *kind = NULL;
        if (strncmp(p, "fn ", 3) == 0) { kind = "fn"; p += 3; }
        else if (strncmp(p, "struct ", 7) == 0) { kind = "struct"; p += 7; }
        else if (strncmp(p, "enum ", 5) == 0) { kind = "enum"; p += 5; }
        else if (strncmp(p, "trait ", 6) == 0) { kind = "trait"; p += 6; }
        else if (strncmp(p, "const ", 6) == 0) { kind = "const"; p += 6; }
        else {
            last_doc[0] = '\0';
            continue;
        }
        while (*p == ' ') p++;
        char sym[128];
        size_t si = 0;
        while (*p && si + 1 < sizeof(sym) &&
               ((*p >= 'a' && *p <= 'z') || (*p >= 'A' && *p <= 'Z') ||
                (*p >= '0' && *p <= '9') || *p == '_')) {
            sym[si++] = *p++;
        }
        sym[si] = '\0';
        if (si == 0) {
            last_doc[0] = '\0';
            continue;
        }

        WonStdlibEntry entry;
        memset(&entry, 0, sizeof(entry));
        snprintf(entry.module, sizeof(entry.module), "%s", mod_path);
        snprintf(entry.kind, sizeof(entry.kind), "%s", kind);
        snprintf(entry.name, sizeof(entry.name), "%s", sym);
        snprintf(entry.qualified, sizeof(entry.qualified), "%s::%s", short_mod, sym);
        /* Trim trailing ':' from signature */
        size_t slen = l;
        while (slen > 0 && (line_buf[slen - 1] == ' ' || line_buf[slen - 1] == '\t')) slen--;
        if (slen > 0 && line_buf[slen - 1] == ':') slen--;
        if (slen >= sizeof(entry.signature)) slen = sizeof(entry.signature) - 1;
        memcpy(entry.signature, line_buf, slen);
        entry.signature[slen] = '\0';
        snprintf(entry.doc, sizeof(entry.doc), "%s", last_doc);
        snprintf(entry.file, sizeof(entry.file), "std/%s", rel_path);
        entry.line = lineno;
        entry.score = won_score_entry(&entry, col);
        if (entry.score > 0) {
            won_stdlib_push(col, &entry);
        }
        last_doc[0] = '\0';
    }
    fclose(fp);
}

static void won_stdlib_walk_dir_ex(WonStdlibCollector *col, const char *base_dir, const char *rel_prefix, int depth) {
    if (depth > 16) return;
#if !defined(_WIN32)
    char dir_path[1024];
    if (rel_prefix[0]) {
        snprintf(dir_path, sizeof(dir_path), "%s/%s", base_dir, rel_prefix);
    } else {
        snprintf(dir_path, sizeof(dir_path), "%s", base_dir);
    }
    DIR *dp = opendir(dir_path);
    if (!dp) return;
    struct dirent *de;
    while ((de = readdir(dp)) != NULL) {
        const char *name = de->d_name;
        if (name[0] == '.') continue;
        char child_rel[512];
        int r_n = rel_prefix[0]
            ? snprintf(child_rel, sizeof(child_rel), "%s/%s", rel_prefix, name)
            : snprintf(child_rel, sizeof(child_rel), "%s", name);
        if (r_n < 0 || (size_t)r_n >= sizeof(child_rel)) continue;
        char child_full[1024];
        int f_n = snprintf(child_full, sizeof(child_full), "%s/%s", base_dir, child_rel);
        if (f_n < 0 || (size_t)f_n >= sizeof(child_full)) continue;
        struct stat st;
        if (lstat(child_full, &st) != 0) continue;
        if (S_ISLNK(st.st_mode)) continue;
        if (S_ISDIR(st.st_mode)) {
            won_stdlib_walk_dir_ex(col, base_dir, child_rel, depth + 1);
        } else if (S_ISREG(st.st_mode)) {
            size_t nlen = strlen(name);
            if (nlen > 4 && strcmp(name + nlen - 4, ".won") == 0) {
                won_stdlib_scan_file(col, child_full, child_rel);
            }
        }
    }
    closedir(dp);
#endif
}

static int won_stdlib_cmp(const void *a, const void *b) {
    const WonStdlibEntry *ea = (const WonStdlibEntry *)a;
    const WonStdlibEntry *eb = (const WonStdlibEntry *)b;
    if (ea->score != eb->score) return (eb->score > ea->score) ? 1 : -1;
    int mc = strcmp(ea->module, eb->module);
    if (mc != 0) return mc;
    if (ea->line != eb->line) return (ea->line < eb->line) ? -1 : 1;
    return strcmp(ea->name, eb->name);
}

static size_t won_json_append_raw(char *buf, size_t cap, size_t pos, const char *s) {
    while (*s && pos + 1 < cap) {
        buf[pos++] = *s++;
    }
    if (pos < cap) buf[pos] = '\0';
    return pos;
}

static size_t won_json_append_escaped(char *buf, size_t cap, size_t pos, const char *s) {
    while (*s && pos + 6 < cap) {
        unsigned char c = (unsigned char)*s++;
        if (c == '"') { buf[pos++] = '\\'; buf[pos++] = '"'; }
        else if (c == '\\') { buf[pos++] = '\\'; buf[pos++] = '\\'; }
        else if (c == '\n') { buf[pos++] = '\\'; buf[pos++] = 'n'; }
        else if (c == '\r') { buf[pos++] = '\\'; buf[pos++] = 'r'; }
        else if (c == '\t') { buf[pos++] = '\\'; buf[pos++] = 't'; }
        else if (c < 0x20) {
            pos += (size_t)snprintf(buf + pos, cap - pos, "\\u%04x", (unsigned)c);
        } else {
            buf[pos++] = (char)c;
        }
    }
    if (pos < cap) buf[pos] = '\0';
    return pos;
}

WON_RT_API int64_t won_rt_stdlib_search(
    const uint8_t *std_dir, uint64_t std_dir_len,
    const uint8_t *query, uint64_t query_len,
    const uint8_t *mod_filter, uint64_t mod_filter_len,
    int32_t limit, int32_t offset,
    uint8_t *out_buf, uint64_t out_cap, uint64_t *out_len)
{
    if (out_len) *out_len = 0;
    if (!std_dir || std_dir_len == 0 || std_dir_len >= 1024 || !out_buf || out_cap < 256) {
        return -1;
    }
    if (query_len >= 256 || mod_filter_len >= 128) return -1;
    if (limit <= 0) limit = 20;
    if (limit > 50) limit = 50;
    if (offset < 0) offset = 0;

    char base_dir[1024];
    memcpy(base_dir, std_dir, (size_t)std_dir_len);
    base_dir[std_dir_len] = '\0';

    char q_raw[256];
    if (query && query_len > 0) {
        memcpy(q_raw, query, (size_t)query_len);
        q_raw[query_len] = '\0';
    } else {
        q_raw[0] = '\0';
    }

    char mf_raw[128];
    if (mod_filter && mod_filter_len > 0) {
        memcpy(mf_raw, mod_filter, (size_t)mod_filter_len);
        mf_raw[mod_filter_len] = '\0';
    } else {
        mf_raw[0] = '\0';
    }

    WonStdlibCollector col;
    memset(&col, 0, sizeof(col));
    won_str_to_lower(q_raw, col.q_lower, sizeof(col.q_lower));
    col.q_ntokens = won_tokenize_query(col.q_lower, col.q_tokens);

    /* Normalize mod_filter '/' -> '::' */
    char mf_norm[128];
    size_t mi = 0, mo = 0;
    while (mf_raw[mi] && mo + 2 < sizeof(mf_norm)) {
        if (mf_raw[mi] == '/') {
            mf_norm[mo++] = ':';
            mf_norm[mo++] = ':';
        } else {
            mf_norm[mo++] = won_ascii_lower(mf_raw[mi]);
        }
        mi++;
    }
    mf_norm[mo] = '\0';
    snprintf(col.mod_filter_lower, sizeof(col.mod_filter_lower), "%s", mf_norm);

    won_stdlib_walk_dir_ex(&col, base_dir, "", 0);
    if (col.len > 1) {
        qsort(col.items, col.len, sizeof(WonStdlibEntry), won_stdlib_cmp);
    }

    char *ob = (char *)out_buf;
    size_t cap = (size_t)out_cap;
    size_t pos = 0;
    char numbuf[128];

    pos = won_json_append_raw(ob, cap, pos, "{\"query\":\"");
    pos = won_json_append_escaped(ob, cap, pos, q_raw);
    snprintf(numbuf, sizeof(numbuf), "\",\"total\":%zu,\"offset\":%d,\"limit\":%d,\"matches\":[", col.len, offset, limit);
    pos = won_json_append_raw(ob, cap, pos, numbuf);

    size_t start = (size_t)offset;
    int emitted = 0;
    for (size_t i = start; i < col.len && emitted < limit; i++) {
        const WonStdlibEntry *e = &col.items[i];
        if (pos + 1024 >= cap) break;
        if (emitted > 0) pos = won_json_append_raw(ob, cap, pos, ",");
        pos = won_json_append_raw(ob, cap, pos, "{\"module\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->module);
        pos = won_json_append_raw(ob, cap, pos, "\",\"kind\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->kind);
        pos = won_json_append_raw(ob, cap, pos, "\",\"name\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->name);
        pos = won_json_append_raw(ob, cap, pos, "\",\"qualified\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->qualified);
        pos = won_json_append_raw(ob, cap, pos, "\",\"signature\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->signature);
        pos = won_json_append_raw(ob, cap, pos, "\",\"doc\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->doc);
        pos = won_json_append_raw(ob, cap, pos, "\",\"file\":\"");
        pos = won_json_append_escaped(ob, cap, pos, e->file);
        snprintf(numbuf, sizeof(numbuf), "\",\"line\":%d}", e->line);
        pos = won_json_append_raw(ob, cap, pos, numbuf);
        emitted++;
    }
    pos = won_json_append_raw(ob, cap, pos, "]}");

    int64_t total = (int64_t)col.len;
    free(col.items);
    if (out_len) *out_len = (uint64_t)pos;
    return total;
}

/* ============================================================================
 * WON 4.7.B Hardening Helpers:
 *   - won_rt_is_in_trusted_std: canonical realpath containment inside $WON_HOME/std
 *   - won_rt_read_stdin_line_max: bounded stdin reader preventing >max_bytes alloc
 * ============================================================================ */

static int won_rt_path_within_dir(const char *canon_file, const char *dir_cand) {
#if !defined(_WIN32)
    if (!canon_file || !dir_cand || !dir_cand[0]) return 0;
    char canon_dir[PATH_MAX];
    if (!realpath(dir_cand, canon_dir)) return 0;
    size_t dlen = strlen(canon_dir);
    if (dlen == 0) return 0;
    if (strncmp(canon_file, canon_dir, dlen) != 0) return 0;
    if (canon_file[dlen] != '/' && canon_file[dlen] != '\0') return 0;
    return 1;
#else
    (void)canon_file; (void)dir_cand;
    return 0;
#endif
}

WON_RT_API int32_t won_rt_is_in_trusted_std(const uint8_t *path, uint64_t len) {
#if !defined(_WIN32)
    if (!path || len == 0 || len >= PATH_MAX) return 0;
    char raw[PATH_MAX];
    memcpy(raw, path, (size_t)len);
    raw[len] = '\0';
    char canon[PATH_MAX];
    if (!realpath(raw, canon)) return 0;

    const char *wh = getenv("WON_HOME");
    if (wh && wh[0]) {
        char cand[PATH_MAX];
        int n = snprintf(cand, sizeof(cand), "%s/std", wh);
        if (n > 0 && (size_t)n < sizeof(cand) && won_rt_path_within_dir(canon, cand)) return 1;
    }
    const char *hm = getenv("HOME");
    if (hm && hm[0]) {
        char cand[PATH_MAX];
        int n = snprintf(cand, sizeof(cand), "%s/.won/std", hm);
        if (n > 0 && (size_t)n < sizeof(cand) && won_rt_path_within_dir(canon, cand)) return 1;
    }
    /* Official repository root check: only trust ./std if ./compiler/wonc/main.won exists */
    struct stat st_repo;
    if (stat("compiler/wonc/main.won", &st_repo) == 0 && S_ISREG(st_repo.st_mode)) {
        if (won_rt_path_within_dir(canon, "std")) return 1;
    }
    return 0;
#else
    (void)path; (void)len;
    return 0;
#endif
}

/* Returns: 1 = line ok, 0 = EOF, 2 = line exceeded max_bytes (drained to \n) */
WON_RT_API int32_t won_rt_read_stdin_line_max(uint64_t max_bytes, uint8_t **out_ptr, uint64_t *out_len) {
    if (out_ptr) *out_ptr = NULL;
    if (out_len) *out_len = 0;
    if (max_bytes < 64) max_bytes = 64;
    if (max_bytes > 4194304ULL) max_bytes = 4194304ULL;

    size_t cap = 4096;
    if (cap > (size_t)max_bytes + 1) cap = (size_t)max_bytes + 1;
    uint8_t *buf = (uint8_t *)malloc(cap);
    if (!buf) return 0;
    size_t len = 0;
    int oversized = 0;
    int got_any = 0;

    for (;;) {
        int ch = fgetc(stdin);
        if (ch == EOF) {
            if (!got_any) {
                free(buf);
                return 0;
            }
            break;
        }
        got_any = 1;
        if (ch == '\n') break;
        if (!oversized) {
            if (len >= (size_t)max_bytes) {
                oversized = 1;
            } else {
                if (len + 2 > cap) {
                    size_t ncap = cap * 2;
                    if (ncap > (size_t)max_bytes + 1) ncap = (size_t)max_bytes + 1;
                    uint8_t *nb = (uint8_t *)realloc(buf, ncap);
                    if (!nb) {
                        free(buf);
                        return 0;
                    }
                    buf = nb;
                    cap = ncap;
                }
                buf[len++] = (uint8_t)ch;
            }
        }
    }
    if (oversized) {
        free(buf);
        return 2;
    }
    buf[len] = '\0';
    if (out_ptr) *out_ptr = buf;
    if (out_len) *out_len = (uint64_t)len;
    return 1;
}

#endif

