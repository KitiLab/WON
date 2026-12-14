#ifndef WON_RUNTIME_RT_H
#define WON_RUNTIME_RT_H

#ifdef __APPLE__
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE
#endif
#endif

#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L
#endif

#include <errno.h>
#include <fcntl.h>
#include <spawn.h>
#include <stdbool.h>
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
#include <sys/resource.h>
#ifdef __linux__
#include <sys/prctl.h>
#endif
#ifdef __APPLE__
#include <crt_externs.h>
#endif

extern char **environ;

static inline void *won_rt_alloc(uint64_t bytes) {
    if (bytes == 0) {
        return NULL;
    }
    return calloc(1, (size_t)bytes);
}

static inline void *won_rt_realloc(void *ptr, uint64_t new_bytes) {
    if (new_bytes == 0) {
        free(ptr);
        return NULL;
    }
    return realloc(ptr, (size_t)new_bytes);
}

static inline void won_rt_free(void *ptr) {
    free(ptr);
}

static inline void won_rt_memcpy(void *dst, const void *src, uint64_t n) {
    if (n > 0 && dst != NULL && src != NULL) {
        memcpy(dst, src, (size_t)n);
    }
}

static inline int32_t won_rt_memcmp(const void *a, const void *b, uint64_t n) {
    if (n == 0) {
        return 0;
    }
    int r = memcmp(a, b, (size_t)n);
    return r < 0 ? -1 : (r > 0 ? 1 : 0);
}

static inline uint8_t won_rt_byte_at(const uint8_t *p, uint64_t idx) {
    return p[idx];
}

static inline void won_rt_set_byte(uint8_t *p, uint64_t idx, uint8_t v) {
    p[idx] = v;
}

static inline int64_t won_rt_load_i64(const uint8_t *p, uint64_t idx) {
    int64_t v = 0;
    memcpy(&v, p + (idx * 8u), sizeof(int64_t));
    return v;
}

static inline void won_rt_store_i64(uint8_t *p, uint64_t idx, int64_t v) {
    memcpy(p + (idx * 8u), &v, sizeof(int64_t));
}

static inline void *won_rt_ptr_add(void *p, uint64_t offset_bytes) {
    return (void *)(((uint8_t *)p) + offset_bytes);
}

static inline bool won_rt_ptr_is_null(const void *p) {
    return p == NULL;
}

static inline char *won_rt_cstr_dup(const uint8_t *s, uint64_t len) {
    char *buf = (char *)malloc((size_t)len + 1);
    if (!buf) {
        return NULL;
    }
    if (len > 0 && s != NULL) {
        memcpy(buf, s, (size_t)len);
    }
    buf[len] = '\0';
    return buf;
}

static inline bool won_rt_file_exists(const uint8_t *path, uint64_t path_len) {
    char *cpath = won_rt_cstr_dup(path, path_len);
    if (!cpath) {
        return false;
    }
    struct stat st;
    int rc = stat(cpath, &st);
    free(cpath);
    return rc == 0;
}

static inline int32_t won_rt_mkdir_p(const uint8_t *path, uint64_t path_len) {
    char *cpath = won_rt_cstr_dup(path, path_len);
    if (!cpath) {
        return ENOMEM;
    }
    size_t n = strlen(cpath);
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

static inline uint8_t *won_rt_file_read(const uint8_t *path, uint64_t path_len, uint64_t *out_len) {
    *out_len = 0;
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
    if (sz < 0) {
        fclose(f);
        return NULL;
    }
    rewind(f);
    uint8_t *buf = (uint8_t *)malloc((size_t)sz + 1);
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

static inline int32_t won_rt_file_write(const uint8_t *path, uint64_t path_len, const uint8_t *data, uint64_t data_len) {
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
static inline uint8_t *won_rt_exec(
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
        arg_copy = (char *)malloc((size_t)args_len + 1);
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
    for (;;) {
        if (total + 1024 > cap) {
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
        if (n <= 0) {
            break;
        }
        total += (size_t)n;
    }
    close(pipefd[0]);
    if (buf) {
        buf[total] = '\0';
    }
    *out_len = (uint64_t)total;

    int status = 0;
    if (waitpid(pid, &status, 0) < 0) {
        *out_exit = UINT64_C(1);
    } else if (WIFEXITED(status)) {
        *out_exit = (uint64_t)WEXITSTATUS(status);
    } else {
        *out_exit = UINT64_C(1);
    }
    return buf;
}

static inline uint64_t won_rt_now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * UINT64_C(1000000000) + (uint64_t)ts.tv_nsec;
}

static inline int32_t won_rt_argc(void) {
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

static inline const uint8_t *won_rt_argv_ptr(int32_t idx) {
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
    static int loaded = 0;
    static size_t total = 0;
    if (!loaded) {
        FILE *f = fopen("/proc/self/cmdline", "rb");
        if (f) {
            total = fread(buf, 1, sizeof(buf) - 1, f);
            fclose(f);
            buf[total] = '\0';
        }
        loaded = 1;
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

static inline uint64_t won_rt_argv_len(int32_t idx) {
    const char *s = (const char *)won_rt_argv_ptr(idx);
    return (uint64_t)strlen(s);
}

static inline int32_t won_rt_host_target_code(void) {
#if defined(__APPLE__) && defined(__aarch64__)
    return 3; /* macos-arm64 */
#elif defined(__APPLE__) && defined(__x86_64__)
    return 2; /* macos-x86_64 */
#else
    return 1; /* linux-x86_64-gnu */
#endif
}

static inline void won_rt_write_stdout(const uint8_t *buf, uint64_t len) {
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

static inline void *won_rt_atomic_new(int64_t init) {
    won_rt_atomic_i64_t *a = (won_rt_atomic_i64_t *)calloc(1, sizeof(won_rt_atomic_i64_t));
    if (a) {
        __atomic_store_n(&a->val, init, __ATOMIC_SEQ_CST);
    }
    return (void *)a;
}

static inline int64_t won_rt_atomic_load(void *p) {
    if (!p) return 0;
    return __atomic_load_n(&((won_rt_atomic_i64_t *)p)->val, __ATOMIC_SEQ_CST);
}

static inline void won_rt_atomic_store(void *p, int64_t v) {
    if (!p) return;
    __atomic_store_n(&((won_rt_atomic_i64_t *)p)->val, v, __ATOMIC_SEQ_CST);
}

static inline int64_t won_rt_atomic_fetch_add(void *p, int64_t delta) {
    if (!p) return 0;
    return __atomic_fetch_add(&((won_rt_atomic_i64_t *)p)->val, delta, __ATOMIC_SEQ_CST);
}

static inline void won_rt_atomic_free(void *p) {
    free(p);
}

typedef struct {
    pthread_mutex_t mu;
    int64_t val;
} won_rt_mutex_i64_t;

static inline void *won_rt_mutex_new(int64_t init) {
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)calloc(1, sizeof(won_rt_mutex_i64_t));
    if (m) {
        pthread_mutex_init(&m->mu, NULL);
        m->val = init;
    }
    return (void *)m;
}

static inline int64_t won_rt_mutex_get(void *p) {
    if (!p) return 0;
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)p;
    pthread_mutex_lock(&m->mu);
    int64_t v = m->val;
    pthread_mutex_unlock(&m->mu);
    return v;
}

static inline int64_t won_rt_mutex_add(void *p, int64_t delta) {
    if (!p) return 0;
    won_rt_mutex_i64_t *m = (won_rt_mutex_i64_t *)p;
    pthread_mutex_lock(&m->mu);
    m->val += delta;
    int64_t v = m->val;
    pthread_mutex_unlock(&m->mu);
    return v;
}

static inline void won_rt_mutex_free(void *p) {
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

static inline void *won_rt_chan_new(uint64_t cap) {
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

static inline bool won_rt_chan_send(void *p, int64_t v) {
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

static inline bool won_rt_chan_recv(void *p, int64_t *out) {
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

static inline void won_rt_chan_close(void *p) {
    if (!p) return;
    won_rt_chan_i64_t *c = (won_rt_chan_i64_t *)p;
    pthread_mutex_lock(&c->mu);
    c->closed = true;
    pthread_cond_broadcast(&c->not_empty);
    pthread_cond_broadcast(&c->not_full);
    pthread_mutex_unlock(&c->mu);
}

static inline void won_rt_chan_free(void *p) {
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

static inline void *won_rt_task_trampoline(void *raw) {
    won_rt_task_t *t = (won_rt_task_t *)raw;
    if (t->ptr_fn) {
        t->ptr_fn(t->ptr_arg);
        t->result = 0;
    } else {
        t->result = t->fn(t->arg);
    }
    return NULL;
}

static inline void *won_rt_spawn_ptr(won_rt_ptr_worker_fn fn, void *arg) {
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

static inline void *won_rt_spawn(won_rt_worker_fn fn, int64_t arg) {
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

static inline int64_t won_rt_join(void *raw) {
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

static inline void *won_rt_scope_new(void) {
    return calloc(1, sizeof(won_rt_scope_t));
}

static inline bool won_rt_scope_spawn(void *raw, won_rt_worker_fn fn, int64_t arg) {
    if (!raw) return false;
    won_rt_scope_t *s = (won_rt_scope_t *)raw;
    won_rt_task_t *t = (won_rt_task_t *)won_rt_spawn(fn, arg);
    if (!t) return false;
    if (s->len == s->cap) {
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

static inline bool won_rt_scope_spawn_ptr(void *raw, won_rt_ptr_worker_fn fn, void *arg) {
    if (!raw) return false;
    won_rt_scope_t *s = (won_rt_scope_t *)raw;
    won_rt_task_t *t = (won_rt_task_t *)won_rt_spawn_ptr(fn, arg);
    if (!t) return false;
    if (s->len == s->cap) {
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

static inline int64_t won_rt_scope_join_all(void *raw) {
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

static inline uint8_t *won_rt_getenv(const uint8_t *name, uint64_t name_len, uint64_t *out_len) {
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

static inline uint8_t *won_rt_getcwd(uint64_t *out_len) {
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

static inline int32_t won_rt_tcp_listen(int32_t port, int32_t *out_port) {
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

static inline int32_t won_rt_tcp_accept(int32_t listen_fd) {
    if (listen_fd < 0) return -1;
    return accept(listen_fd, NULL, NULL);
}

static inline int32_t won_rt_tcp_connect(int32_t port) {
    int fd = socket(AF_INET, SOCK_STREAM, 0);
    if (fd < 0) return -1;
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

static inline int64_t won_rt_tcp_send(int32_t fd, const uint8_t *buf, uint64_t len) {
    if (fd < 0 || !buf) return -1;
    return (int64_t)send(fd, buf, (size_t)len, 0);
}

static inline int64_t won_rt_tcp_recv(int32_t fd, uint8_t *buf, uint64_t cap) {
    if (fd < 0 || !buf || cap == 0) return -1;
    return (int64_t)recv(fd, buf, (size_t)cap, 0);
}

static inline void won_rt_tcp_close(int32_t fd) {
    if (fd >= 0) close(fd);
}


/* ============================================================================
 * Phase 4 Runtime: OS Process Hardening & Sandboxing (Linux prctl/rlimit, macOS rlimit)
 * ============================================================================ */

static inline int *won_rt_sandbox_state_ptr(void) {
    static int hardened = 0;
    return &hardened;
}

static inline bool won_rt_sandbox_no_new_privs(void) {
#if defined(__linux__) && defined(PR_SET_NO_NEW_PRIVS)
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) == 0) {
        *won_rt_sandbox_state_ptr() = 1;
        return true;
    }
    return false;
#else
    *won_rt_sandbox_state_ptr() = 1;
    return true;
#endif
}

static inline bool won_rt_sandbox_harden_process(void) {
    bool ok = won_rt_sandbox_no_new_privs();
    struct rlimit rl;
    rl.rlim_cur = 0;
    rl.rlim_max = 0;
    if (setrlimit(RLIMIT_CORE, &rl) == 0) {
        *won_rt_sandbox_state_ptr() = 1;
    } else {
        ok = false;
    }
    return ok;
}

static inline bool won_rt_sandbox_is_hardened(void) {
    return (*won_rt_sandbox_state_ptr()) != 0;
}

static inline int32_t won_rt_sandbox_backend_code(void) {
#if defined(__linux__) && defined(PR_SET_NO_NEW_PRIVS)
    return 1; /* linux-prctl-rlimit */
#elif defined(__APPLE__)
    return 2; /* macos-rlimit */
#else
    return 0; /* posix-rlimit */
#endif
}

/* v1.1 Ergonomics: stdin line reader & numeric string formatting/parsing */
static inline uint8_t *won_rt_read_stdin_line(uint64_t *out_len) {
    if (out_len) *out_len = 0;
    size_t cap = 128;
    size_t len = 0;
    uint8_t *buf = (uint8_t *)malloc(cap);
    if (!buf) return NULL;
    int ch = 0;
    while ((ch = fgetc(stdin)) != EOF) {
        if (ch == '\n') break;
        if (len + 1 >= cap) {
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

static inline uint64_t won_rt_i64_to_str(int64_t v, uint8_t *buf, uint64_t cap) {
    if (!buf || cap == 0) return 0;
    int n = snprintf((char *)buf, (size_t)cap, "%lld", (long long)v);
    if (n < 0) return 0;
    if ((uint64_t)n >= cap) return cap - 1;
    return (uint64_t)n;
}

static inline uint64_t won_rt_f64_to_str(double v, uint8_t *buf, uint64_t cap) {
    if (!buf || cap == 0) return 0;
    int n = snprintf((char *)buf, (size_t)cap, "%g", v);
    if (n < 0) return 0;
    if ((uint64_t)n >= cap) return cap - 1;
    return (uint64_t)n;
}

static inline bool won_rt_parse_i64(const uint8_t *p, uint64_t len, int64_t *out) {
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

static inline bool won_rt_parse_f64(const uint8_t *p, uint64_t len, double *out) {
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
static inline uint64_t won_rt_hash_u64(uint64_t x) {
    x = (x ^ (x >> 30)) * UINT64_C(0xbf58476d1ce4e5b9);
    x = (x ^ (x >> 27)) * UINT64_C(0x94d049bb133111eb);
    return x ^ (x >> 31);
}

static inline uint64_t won_rt_hash_bytes(const uint8_t *p, uint64_t len) {
    uint64_t h = UINT64_C(14695981039346656037);
    for (uint64_t i = 0; i < len; i++) {
        h ^= (uint64_t)p[i];
        h *= UINT64_C(1099511628211);
    }
    return h;
}

static inline void *won_rt_raw_mutex_new(void) {
    pthread_mutex_t *m = (pthread_mutex_t *)calloc(1, sizeof(pthread_mutex_t));
    if (!m) return NULL;
    pthread_mutex_init(m, NULL);
    return (void *)m;
}

static inline void won_rt_raw_mutex_lock(void *raw) {
    if (raw) pthread_mutex_lock((pthread_mutex_t *)raw);
}

static inline void won_rt_raw_mutex_unlock(void *raw) {
    if (raw) pthread_mutex_unlock((pthread_mutex_t *)raw);
}

static inline void won_rt_raw_mutex_free(void *raw) {
    if (!raw) return;
    pthread_mutex_destroy((pthread_mutex_t *)raw);
    free(raw);
}

static inline void *won_rt_raw_cond_new(void) {
    pthread_cond_t *c = (pthread_cond_t *)calloc(1, sizeof(pthread_cond_t));
    if (!c) return NULL;
    pthread_cond_init(c, NULL);
    return (void *)c;
}

static inline void won_rt_raw_cond_wait(void *c, void *m) {
    if (c && m) pthread_cond_wait((pthread_cond_t *)c, (pthread_mutex_t *)m);
}

static inline void won_rt_raw_cond_signal(void *c) {
    if (c) pthread_cond_signal((pthread_cond_t *)c);
}

static inline void won_rt_raw_cond_broadcast(void *c) {
    if (c) pthread_cond_broadcast((pthread_cond_t *)c);
}

static inline void won_rt_raw_cond_free(void *c) {
    if (!c) return;
    pthread_cond_destroy((pthread_cond_t *)c);
    free(c);
}

static inline uint64_t won_rt_arc_inc(uint64_t *rc) {
    return __atomic_fetch_add(rc, UINT64_C(1), __ATOMIC_RELAXED);
}

static inline uint64_t won_rt_arc_dec(uint64_t *rc) {
    return __atomic_fetch_sub(rc, UINT64_C(1), __ATOMIC_ACQ_REL);
}

static inline uint64_t won_rt_arc_load(const uint64_t *rc) {
    return __atomic_load_n(rc, __ATOMIC_ACQUIRE);
}

#endif
