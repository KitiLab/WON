#ifndef WON_RUNTIME_RT_H
#define WON_RUNTIME_RT_H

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

#endif
