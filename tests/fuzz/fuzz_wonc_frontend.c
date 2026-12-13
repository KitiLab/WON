/*
 * WON Phase 4 libFuzzer / AFL++ 前端模糊测试驱动
 *
 * 构建方式 (libFuzzer + ASan + UBSan):
 *   clang -DWON_LIBFUZZER -fsanitize=fuzzer,address,undefined -O1 -g \
 *     tests/fuzz/fuzz_wonc_frontend.c -o fuzz_wonc_frontend
 *
 * 构建方式 (AFL++ / 独立模式):
 *   afl-clang-fast -fsanitize=address,undefined -O1 -g \
 *     tests/fuzz/fuzz_wonc_frontend.c -o fuzz_wonc_afl
 */
#ifdef __APPLE__
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE
#endif
#endif
#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L
#endif

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static int run_wonc_on_bytes(const uint8_t *data, size_t size) {
    const char *wonc = getenv("WONC_FUZZ_BIN");
    if (!wonc || wonc[0] == '\0') {
        return 0;
    }
    char tmpl[] = "/tmp/won_fuzz_XXXXXX";
    int fd = mkstemp(tmpl);
    if (fd < 0) {
        return 0;
    }
    size_t off = 0;
    while (off < size) {
        ssize_t w = write(fd, data + off, size - off);
        if (w <= 0) break;
        off += (size_t)w;
    }
    close(fd);

    pid_t pid = fork();
    if (pid == 0) {
        freopen("/dev/null", "w", stdout);
        freopen("/dev/null", "w", stderr);
        execl(wonc, wonc, "check", tmpl, (char *)NULL);
        _exit(127);
    }
    int status = 0;
    if (pid > 0) {
        waitpid(pid, &status, 0);
    }
    unlink(tmpl);
    if (WIFSIGNALED(status)) {
        /* 编译器进程收到崩溃信号 (SIGSEGV/SIGABRT/SIGBUS)，立即暴露给模糊测试器 */
        abort();
    }
    return 0;
}

#ifdef WON_LIBFUZZER
int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    if (size > 65536) {
        return 0;
    }
    return run_wonc_on_bytes(data, size);
}
#else
int main(int argc, char **argv) {
    FILE *f = stdin;
    if (argc > 1) {
        f = fopen(argv[1], "rb");
        if (!f) return 1;
    }
    uint8_t buf[65536];
    size_t n = fread(buf, 1, sizeof(buf), f);
    if (f != stdin) fclose(f);
    return run_wonc_on_bytes(buf, n);
}
#endif
