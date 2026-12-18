#!/usr/bin/env bash
set -euo pipefail

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/won_silicon_seal.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

BOLD="\033[1m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
CYAN="\033[36m"
RESET="\033[0m"

echo -e "${BOLD}${CYAN}============================================================${RESET}"
echo -e "${BOLD}${CYAN}  WON Silicon + Kernel Seal — Hardware & Live Attack Probe  ${RESET}"
echo -e "${BOLD}${CYAN}============================================================${RESET}"

ARCH="$(uname -m)"
OS="$(uname -s)"
KERNEL="$(uname -r)"
echo "Host OS      : ${OS} ${KERNEL} (${ARCH})"

if [ "$OS" != "Linux" ]; then
  echo -e "${YELLOW}Note: Non-Linux host detected (${OS}). Linux-specific seccomp/mseal/PKU/Landlock tests require Linux.${RESET}"
  exit 0
fi

if [ -r /proc/cpuinfo ]; then
  CPU_MODEL="$(grep -m1 -E 'model name|Hardware|Model' /proc/cpuinfo | cut -d: -f2- | sed 's/^ *//' || true)"
  [ -n "$CPU_MODEL" ] && echo "CPU Model    : ${CPU_MODEL}"
  FLAGS="$(grep -m1 -E '^flags|^Features' /proc/cpuinfo | cut -d: -f2- || true)"
  has_flag() { echo " $FLAGS " | grep -qw "$1" && echo "YES" || echo "no"; }
  if [ "$ARCH" = "x86_64" ]; then
    echo "Silicon Flags: pku=$(has_flag pku) ospke=$(has_flag ospke) nx=$(has_flag nx) smep=$(has_flag smep) smap=$(has_flag smap) umip=$(has_flag umip) ibt=$(has_flag ibt) shstk=$(has_flag shstk)"
  else
    echo "Silicon Flags: $(echo "$FLAGS" | tr ' ' '\n' | grep -E '^(paca|pacg|bti|mte|mte3)$' | tr '\n' ' ' || echo 'arm64-base')"
  fi
fi

CC_BIN=""
for cand in cc gcc clang; do
  if command -v "$cand" >/dev/null 2>&1; then
    CC_BIN="$cand"
    break
  fi
done
if [ -z "$CC_BIN" ]; then
  echo -e "${RED}ERROR: No C compiler (cc/gcc/clang) found in PATH.${RESET}"
  exit 1
fi
echo "C Compiler   : $("$CC_BIN" --version | head -n 1)"
echo ""

cat << 'EOF' > "${TMP_DIR}/won_seal_probe.c"
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <linux/audit.h>
#include <linux/filter.h>
#include <linux/seccomp.h>
#include <signal.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <sys/ptrace.h>
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#if defined(__has_include)
#if __has_include(<linux/landlock.h>)
#include <linux/landlock.h>
#define HAS_LANDLOCK_H 1
#endif
#endif

#ifndef SYS_mseal
#define SYS_mseal 462
#endif
#ifndef SECCOMP_RET_KILL_PROCESS
#define SECCOMP_RET_KILL_PROCESS 0x80000000U
#endif
#ifndef MADV_DONTDUMP
#define MADV_DONTDUMP 16
#endif
#ifndef PR_SET_NO_NEW_PRIVS
#define PR_SET_NO_NEW_PRIVS 38
#endif
#ifndef PR_SET_DUMPABLE
#define PR_SET_DUMPABLE 4
#endif
#ifndef PR_GET_DUMPABLE
#define PR_GET_DUMPABLE 3
#endif
#ifndef PR_GET_SECCOMP
#define PR_GET_SECCOMP 21
#endif
#ifndef PR_SET_SECCOMP
#define PR_SET_SECCOMP 22
#endif

#if defined(__x86_64__)
static inline uint32_t rdpkru(void) {
    uint32_t eax, edx;
    __asm__ volatile("xor %%ecx, %%ecx\n\trdpkru" : "=a"(eax), "=d"(edx) :: "ecx");
    return eax;
}
static inline void wrpkru(uint32_t val) {
    __asm__ volatile("xor %%ecx, %%ecx\n\txor %%edx, %%edx\n\twrpkru" :: "a"(val) : "ecx", "edx", "memory");
}
static inline void pku_lock(int pkey) {
    uint32_t v = rdpkru();
    v |= (3u << (2 * pkey));
    wrpkru(v);
}
static inline void pku_unlock(int pkey) {
    uint32_t v = rdpkru();
    v &= ~(3u << (2 * pkey));
    wrpkru(v);
}
#endif

typedef struct {
    uint8_t *ptr;
    size_t   alloc_len;
    size_t   user_len;
    int      pkey;
    int      locked;
} Vault;

static Vault *vault_alloc(size_t size) {
    size_t alen = (size + 4095) & ~(size_t)4095;
    Vault *v = (Vault *)calloc(1, sizeof(Vault));
    if (!v) return NULL;
    void *m = mmap(NULL, alen, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (m == MAP_FAILED) { free(v); return NULL; }
    (void)madvise(m, alen, MADV_DONTDUMP);
    (void)mlock(m, alen);
    v->ptr = (uint8_t *)m;
    v->alloc_len = alen;
    v->user_len = size;
    v->pkey = -1;
#if defined(__x86_64__) && defined(SYS_pkey_alloc)
    long pk = syscall(SYS_pkey_alloc, 0, 0);
    if (pk >= 0) {
        if (syscall(SYS_pkey_mprotect, m, alen, PROT_READ | PROT_WRITE, pk) == 0) {
            v->pkey = (int)pk;
            pku_lock(v->pkey);
            v->locked = 1;
            return v;
        }
        syscall(SYS_pkey_free, pk);
    }
#endif
    (void)mprotect(m, alen, PROT_NONE);
    v->locked = 1;
    return v;
}

static void vault_unlock(Vault *v) {
    if (!v || !v->locked) return;
#if defined(__x86_64__)
    if (v->pkey >= 0) pku_unlock(v->pkey);
    else (void)mprotect(v->ptr, v->alloc_len, PROT_READ | PROT_WRITE);
#else
    (void)mprotect(v->ptr, v->alloc_len, PROT_READ | PROT_WRITE);
#endif
    v->locked = 0;
}

static void vault_lock(Vault *v) {
    if (!v || v->locked) return;
#if defined(__x86_64__)
    if (v->pkey >= 0) pku_lock(v->pkey);
    else (void)mprotect(v->ptr, v->alloc_len, PROT_NONE);
#else
    (void)mprotect(v->ptr, v->alloc_len, PROT_NONE);
#endif
    v->locked = 1;
}

static int vault_write(Vault *v, size_t off, const void *src, size_t len) {
    if (!v || off > v->user_len || len > v->user_len - off) return -1;
    vault_unlock(v);
    memcpy(v->ptr + off, src, len);
    vault_lock(v);
    return 0;
}

static int vault_read(Vault *v, size_t off, void *dst, size_t len) {
    if (!v || off > v->user_len || len > v->user_len - off) return -1;
    if (v->locked) {
#if defined(__x86_64__)
        if (v->pkey >= 0) pku_unlock(v->pkey);
        else (void)mprotect(v->ptr, v->alloc_len, PROT_READ);
#else
        (void)mprotect(v->ptr, v->alloc_len, PROT_READ);
#endif
        v->locked = 0;
    }
    memcpy(dst, v->ptr + off, len);
    vault_lock(v);
    return 0;
}

static void vault_free(Vault *v) {
    if (!v) return;
    vault_unlock(v);
    volatile uint8_t *p = (volatile uint8_t *)v->ptr;
    for (size_t i = 0; i < v->alloc_len; i++) p[i] = 0;
    (void)munlock(v->ptr, v->alloc_len);
    (void)munmap(v->ptr, v->alloc_len);
#if defined(__x86_64__) && defined(SYS_pkey_free)
    if (v->pkey >= 0) (void)syscall(SYS_pkey_free, v->pkey);
#endif
    free(v);
}

static int install_lockdown(void) {
    (void)prctl(PR_SET_DUMPABLE, 0, 0, 0, 0);
    struct sock_filter f[64];
    int n = 0;
#if defined(__x86_64__)
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, arch));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, AUDIT_ARCH_X86_64, 1, 0);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#elif defined(__aarch64__)
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, arch));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, AUDIT_ARCH_AARCH64, 1, 0);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, nr));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_execve, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#ifdef SYS_execveat
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_execveat, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_socket, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#ifdef SYS_open
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_open, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_openat, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_ptrace, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#ifdef SYS_pkey_mprotect
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_pkey_mprotect, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
#endif
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_mmap, 0, 3);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, nr));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JEQ | BPF_K, SYS_mprotect, 0, 3);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_LD | BPF_W | BPF_ABS, (uint32_t)offsetof(struct seccomp_data, args[2]));
    f[n++] = (struct sock_filter)BPF_JUMP(BPF_JMP | BPF_JSET | BPF_K, PROT_EXEC, 0, 1);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_KILL_PROCESS);
    f[n++] = (struct sock_filter)BPF_STMT(BPF_RET | BPF_K, SECCOMP_RET_ALLOW);

    struct sock_fprog prog = { .len = (unsigned short)n, .filter = f };
    if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) != 0) return -errno;
    if (prctl(PR_SET_SECCOMP, SECCOMP_MODE_FILTER, &prog) != 0) return -errno;
    return 0;
}

static int g_pass = 0, g_fail = 0, g_skip = 0;
static Vault *g_vault = NULL;
static void *g_sealed = NULL;

static void ok_check(int cond, const char *label) {
    if (cond) { g_pass++; printf("  [PASS] %s\n", label); }
    else      { g_fail++; printf("  [FAIL] %s\n", label); }
}

static void expect_kill(const char *label, int sig, void (*fn)(void)) {
    fflush(stdout);
    pid_t pid = fork();
    if (pid == 0) {
        prctl(PR_SET_DUMPABLE, 0, 0, 0, 0);
        fn();
        _exit(0);
    }
    int st = 0;
    waitpid(pid, &st, 0);
    if (WIFSIGNALED(st) && WTERMSIG(st) == sig) {
        g_pass++;
        printf("  [PASS] %s -> killed by signal %d\n", label, WTERMSIG(st));
    } else {
        g_fail++;
        printf("  [FAIL] %s -> expected signal %d, got status=0x%x\n", label, sig, st);
    }
}

static void atk_vault_read(void) { volatile uint8_t x = g_vault->ptr[0]; (void)x; }
static void atk_vault_write(void) { g_vault->ptr[0] = 0x42; }
static void atk_sealed_write(void) { ((volatile uint8_t *)g_sealed)[0] = 0x99; }
static void atk_execve(void) { if (install_lockdown() != 0) _exit(99); char *a[] = {"/bin/sh", NULL}; char *e[] = {NULL}; execve("/bin/sh", a, e); _exit(98); }
static void atk_mmap_rwx(void) { if (install_lockdown() != 0) _exit(99); (void)mmap(NULL, 4096, PROT_READ|PROT_WRITE|PROT_EXEC, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0); _exit(98); }
static void atk_mprotect_x(void) { void *p = mmap(NULL, 4096, PROT_READ|PROT_WRITE, MAP_PRIVATE|MAP_ANONYMOUS, -1, 0); if (install_lockdown() != 0) _exit(99); (void)mprotect(p, 4096, PROT_READ|PROT_EXEC); _exit(98); }
static void atk_socket(void) { if (install_lockdown() != 0) _exit(99); (void)socket(AF_INET, SOCK_STREAM, 0); _exit(98); }
static void atk_openat(void) { if (install_lockdown() != 0) _exit(99); (void)openat(AT_FDCWD, "/etc/passwd", O_RDONLY); _exit(98); }
static void atk_ptrace(void) { if (install_lockdown() != 0) _exit(99); (void)ptrace(PTRACE_TRACEME, 0, NULL, NULL); _exit(98); }
static void atk_pkey_tamper(void) {
    if (install_lockdown() != 0) _exit(99);
#ifdef SYS_pkey_mprotect
    (void)syscall(SYS_pkey_mprotect, g_vault->ptr, 4096, PROT_READ|PROT_WRITE, 0);
#endif
    _exit(98);
}

static uint64_t now_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ULL + (uint64_t)ts.tv_nsec;
}

int main(int argc, char **argv) {
    const char *jail_dir = (argc > 1) ? argv[1] : "/tmp";

    printf("[1/5] Probing Kernel & Silicon Seal Capabilities...\n");
    int has_pku = 0, has_mseal = 0, has_seccomp = 0;
    long landlock_abi = -1;

#if defined(__x86_64__) && defined(SYS_pkey_alloc)
    long pk = syscall(SYS_pkey_alloc, 0, 0);
    if (pk >= 0) { has_pku = 1; syscall(SYS_pkey_free, pk); }
#endif
    void *tp = mmap(NULL, 4096, PROT_READ, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (tp != MAP_FAILED) {
        if (syscall(SYS_mseal, tp, 4096, 0) == 0) has_mseal = 1;
        else munmap(tp, 4096);
    }
    if (prctl(PR_GET_SECCOMP, 0, 0, 0, 0) >= 0) has_seccomp = 1;
#if defined(HAS_LANDLOCK_H) && defined(SYS_landlock_create_ruleset)
    landlock_abi = syscall(SYS_landlock_create_ruleset, NULL, 0, LANDLOCK_CREATE_RULESET_VERSION);
#endif

    printf("  MPK/PKU (WRPKRU silicon keys) : %s\n", has_pku ? "SUPPORTED" : "not present (uses PROT_NONE fallback)");
    printf("  mseal() (immutable VMA seal)  : %s\n", has_mseal ? "SUPPORTED (Linux 6.10+)" : "not supported on this kernel");
    printf("  seccomp-bpf (syscall filter)  : %s\n", has_seccomp ? "SUPPORTED" : "not supported");
    if (landlock_abi > 0)
        printf("  Landlock LSM (FS dir jail)    : SUPPORTED (ABI v%ld)\n", landlock_abi);
    else
        printf("  Landlock LSM (FS dir jail)    : disabled on this kernel (uses seccomp LOCK_NO_FS)\n");
    printf("\n");

    printf("[2/5] Testing SecretVault (Silicon MPK/PKU or PROT_NONE)...\n");
    g_vault = vault_alloc(4096);
    ok_check(g_vault != NULL, "SecretVault allocated (mlock + MADV_DONTDUMP)");
    const char *secret = "WON_SILICON_SECRET_KEY_2026";
    size_t slen = strlen(secret);
    char out[64] = {0};
    ok_check(vault_write(g_vault, 0, secret, slen) == 0, "vault_write stores secret and re-locks");
    ok_check(vault_read(g_vault, 0, out, slen) == 0 && memcmp(out, secret, slen) == 0, "vault_read unlocks, copies, and re-locks");
    expect_kill("Direct memory READ of locked vault", SIGSEGV, atk_vault_read);
    expect_kill("Direct memory WRITE to locked vault", SIGSEGV, atk_vault_write);
    printf("\n");

    printf("[3/5] Testing mseal() Immutable Memory Pages...\n");
    if (has_mseal) {
        g_sealed = mmap(NULL, 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        memcpy(g_sealed, "SEALED_POLICY", 13);
        mprotect(g_sealed, 4096, PROT_READ);
        ok_check(syscall(SYS_mseal, g_sealed, 4096, 0) == 0, "mseal() seals read-only page permanently");
        errno = 0;
        ok_check(mprotect(g_sealed, 4096, PROT_READ | PROT_WRITE) == -1 && errno == EPERM, "mprotect(RW) on sealed page rejected (EPERM)");
        errno = 0;
        ok_check(munmap(g_sealed, 4096) == -1 && errno == EPERM, "munmap() on sealed page rejected (EPERM)");
        expect_kill("Direct WRITE to sealed RO page", SIGSEGV, atk_sealed_write);
    } else {
        g_skip++;
        printf("  [SKIP] Kernel < 6.10 (mseal syscall unavailable)\n");
    }
    printf("\n");

    printf("[4/5] Testing Kernel Lockdown (seccomp-bpf + Landlock LSM)...\n");
    if (has_seccomp) {
        expect_kill("Attack: execve(\"/bin/sh\")", SIGSYS, atk_execve);
        expect_kill("Attack: mmap(PROT_READ|PROT_WRITE|PROT_EXEC)", SIGSYS, atk_mmap_rwx);
        expect_kill("Attack: mprotect(PROT_READ|PROT_EXEC)", SIGSYS, atk_mprotect_x);
        expect_kill("Attack: socket(AF_INET, SOCK_STREAM)", SIGSYS, atk_socket);
        expect_kill("Attack: openat(\"/etc/passwd\")", SIGSYS, atk_openat);
        expect_kill("Attack: ptrace(PTRACE_TRACEME)", SIGSYS, atk_ptrace);
#ifdef SYS_pkey_mprotect
        expect_kill("Attack: pkey_mprotect() tamper", SIGSYS, atk_pkey_tamper);
#endif
        fflush(stdout);
        pid_t pid = fork();
        if (pid == 0) {
            if (install_lockdown() != 0) _exit(10);
            if (prctl(PR_GET_DUMPABLE, 0, 0, 0, 0) != 0) _exit(11);
            char vbuf[64] = {0};
            if (vault_read(g_vault, 0, vbuf, slen) != 0) _exit(12);
            if (memcmp(vbuf, secret, slen) != 0) _exit(13);
            _exit(0);
        }
        int st = 0;
        waitpid(pid, &st, 0);
        ok_check(WIFEXITED(st) && WEXITSTATUS(st) == 0,
                 has_pku ? "Post-lockdown: PR_SET_DUMPABLE=0 AND 0-syscall WRPKRU vault read still work"
                         : "Post-lockdown: PR_SET_DUMPABLE=0 AND vault read still work");
    } else {
        g_skip++;
        printf("  [SKIP] seccomp-bpf unavailable\n");
    }

#if defined(HAS_LANDLOCK_H) && defined(SYS_landlock_create_ruleset)
    if (landlock_abi > 0) {
        fflush(stdout);
        pid_t pid = fork();
        if (pid == 0) {
            struct landlock_ruleset_attr attr;
            memset(&attr, 0, sizeof(attr));
            attr.handled_access_fs = LANDLOCK_ACCESS_FS_READ_FILE | LANDLOCK_ACCESS_FS_READ_DIR | LANDLOCK_ACCESS_FS_WRITE_FILE;
            int rfd = (int)syscall(SYS_landlock_create_ruleset, &attr, sizeof(attr), 0);
            if (rfd < 0) _exit(20);
            int dfd = open(jail_dir, O_PATH | O_CLOEXEC);
            if (dfd < 0) _exit(21);
            struct landlock_path_beneath_attr pa = { .allowed_access = LANDLOCK_ACCESS_FS_READ_FILE | LANDLOCK_ACCESS_FS_READ_DIR, .parent_fd = dfd };
            if (syscall(SYS_landlock_add_rule, rfd, LANDLOCK_RULE_PATH_BENEATH, &pa, 0) < 0) _exit(22);
            close(dfd);
            if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) < 0) _exit(23);
            if (syscall(SYS_landlock_restrict_self, rfd, 0) < 0) _exit(24);
            close(rfd);
            /* Allowed: open inside jail_dir */
            int ok_fd = open(jail_dir, O_RDONLY | O_DIRECTORY);
            if (ok_fd < 0) _exit(25);
            close(ok_fd);
            /* Denied: open /etc/passwd outside jail_dir */
            errno = 0;
            int bad_fd = open("/etc/passwd", O_RDONLY);
            if (bad_fd >= 0 || errno != EACCES) _exit(26);
            _exit(0);
        }
        int st = 0;
        waitpid(pid, &st, 0);
        ok_check(WIFEXITED(st) && WEXITSTATUS(st) == 0, "Landlock LSM jail allows temp dir and blocks /etc/passwd (EACCES)");
#if defined(LANDLOCK_RULE_NET_PORT) && defined(LANDLOCK_ACCESS_NET_BIND_TCP) && defined(LANDLOCK_ACCESS_NET_CONNECT_TCP)
        if (landlock_abi >= 4) {
            fflush(stdout);
            pid_t npid = fork();
            if (npid == 0) {
                struct landlock_ruleset_attr nattr;
                memset(&nattr, 0, sizeof(nattr));
                nattr.handled_access_net = LANDLOCK_ACCESS_NET_BIND_TCP | LANDLOCK_ACCESS_NET_CONNECT_TCP;
                int nrfd = (int)syscall(SYS_landlock_create_ruleset, &nattr, sizeof(nattr), 0);
                if (nrfd < 0) _exit(30);
                struct landlock_net_port_attr np = { .allowed_access = LANDLOCK_ACCESS_NET_BIND_TCP, .port = 18443 };
                if (syscall(SYS_landlock_add_rule, nrfd, LANDLOCK_RULE_NET_PORT, &np, 0) < 0) _exit(31);
                if (prctl(PR_SET_NO_NEW_PRIVS, 1, 0, 0, 0) < 0) _exit(32);
                if (syscall(SYS_landlock_restrict_self, nrfd, 0) < 0) _exit(33);
                close(nrfd);
                int s1 = socket(AF_INET, SOCK_STREAM, 0);
                if (s1 < 0) _exit(34);
                int one = 1;
                setsockopt(s1, SOL_SOCKET, SO_REUSEADDR, &one, sizeof(one));
                struct sockaddr_in a1;
                memset(&a1, 0, sizeof(a1));
                a1.sin_family = AF_INET;
                a1.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
                a1.sin_port = htons(18443);
                if (bind(s1, (struct sockaddr *)&a1, sizeof(a1)) != 0) _exit(35);
                close(s1);
                int s2 = socket(AF_INET, SOCK_STREAM, 0);
                if (s2 < 0) _exit(36);
                struct sockaddr_in a2 = a1;
                a2.sin_port = htons(18444);
                errno = 0;
                int b2 = bind(s2, (struct sockaddr *)&a2, sizeof(a2));
                close(s2);
                if (b2 == 0 || errno != EACCES) _exit(37);
                _exit(0);
            }
            int nst = 0;
            waitpid(npid, &nst, 0);
            ok_check(WIFEXITED(nst) && WEXITSTATUS(nst) == 0, "Landlock LSM TCP port jail (ABI v4+) allows port 18443 and blocks 18444 (EACCES)");
        }
#endif
    } else {
        g_skip++;
        printf("  [SKIP] Landlock LSM disabled on this kernel\n");
    }
#endif
    printf("\n");

    printf("[5/5] Latency Benchmark: SecretVault vs mprotect(RO->NONE)...\n");
    const int V_ITERS = has_pku ? 200000 : 10000;
    uint64_t t0 = now_ns();
    for (int i = 0; i < V_ITERS; i++) vault_read(g_vault, 0, out, 16);
    uint64_t t1 = now_ns();
    double v_ns = (double)(t1 - t0) / (double)V_ITERS;

    void *mp = mmap(NULL, 4096, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    const int M_ITERS = 10000;
    uint64_t t2 = now_ns();
    for (int i = 0; i < M_ITERS; i++) {
        mprotect(mp, 4096, PROT_READ);
        memcpy(out, mp, 16);
        mprotect(mp, 4096, PROT_NONE);
    }
    uint64_t t3 = now_ns();
    double m_ns = (double)(t3 - t2) / (double)M_ITERS;
    munmap(mp, 4096);

    printf("  SecretVault (%s): %.1f ns/op\n", has_pku ? "WRPKRU hardware" : "PROT_NONE fallback", v_ns);
    printf("  mprotect(RO->NONE)        : %.1f ns/op (%.1fx ratio)\n", m_ns, m_ns / (v_ns > 0.1 ? v_ns : 0.1));
    printf("\n");

    vault_free(g_vault);
    printf("RESULT: %d passed, %d failed, %d skipped\n", g_pass, g_fail, g_skip);
    return g_fail == 0 ? 0 : 1;
}
EOF

"$CC_BIN" -std=c11 -O2 -fPIE -pie -Wl,-z,relro,-z,now -Wl,-z,noexecstack \
  "${TMP_DIR}/won_seal_probe.c" -o "${TMP_DIR}/won_seal_probe"

"${TMP_DIR}/won_seal_probe" "${TMP_DIR}"

if command -v readelf >/dev/null 2>&1; then
  echo -e "${BOLD}[ELF Binary Hardening Check]${RESET}"
  STACK_LINE="$(readelf -lW "${TMP_DIR}/won_seal_probe" 2>/dev/null | grep GNU_STACK || true)"
  RELRO_LINE="$(readelf -lW "${TMP_DIR}/won_seal_probe" 2>/dev/null | grep GNU_RELRO || true)"
  BIND_NOW="$(readelf -dW "${TMP_DIR}/won_seal_probe" 2>/dev/null | grep -E 'BIND_NOW|NOW' | head -n 1 || true)"
  echo "  GNU_STACK : ${STACK_LINE:-not found}"
  echo "  GNU_RELRO : ${RELRO_LINE:-not found}"
  echo "  BIND_NOW  : ${BIND_NOW:-not found}"
  if command -v objdump >/dev/null 2>&1 && [ "$ARCH" = "x86_64" ]; then
    ENDBR_CNT="$(objdump -d "${TMP_DIR}/won_seal_probe" 2>/dev/null | grep -c 'endbr64' || true)"
    echo "  CET IBT   : ${ENDBR_CNT} endbr64 landing pads emitted"
  fi
  echo ""
fi

# Optional: if running inside a WON repo with a built wonc binary, also test pure-WON std::security::seal!
WONC_BIN=""
for cand in ./build/wonc ./wonc /tmp/wonc_f2; do
  if [ -x "$cand" ]; then
    WONC_BIN="$cand"
    break
  fi
done
if [ -n "$WONC_BIN" ] && [ -f "./tests/runtime/test_silicon_seal.won" ]; then
  echo -e "${BOLD}[WON Compiler End-to-End Test: std::security::seal]${RESET}"
  export WON_HOME="$PWD"
  "$WONC_BIN" build tests/runtime/test_silicon_seal.won -o "${TMP_DIR}/won_seal_kats" >/dev/null
  echo -n "  KATS native : "
  "${TMP_DIR}/won_seal_kats" | tr '\n' ' '
  echo ""
  "$WONC_BIN" build --backend-c tests/runtime/test_silicon_seal.won -o "${TMP_DIR}/won_seal_c11" >/dev/null
  echo -n "  C11 backend : "
  "${TMP_DIR}/won_seal_c11" | tr '\n' ' '
  echo ""
  cat << 'WEOF' > "${TMP_DIR}/autoseal.won"
fn main() -> i32:
    println("AUTO_SEALED_OK", 42)
    return 0
WEOF
  "$WONC_BIN" build --seal-caps "${TMP_DIR}/autoseal.won" -o "${TMP_DIR}/autoseal_kats" >/dev/null
  echo -n "  --seal-caps (KATS): "
  "${TMP_DIR}/autoseal_kats"
  "$WONC_BIN" build --backend-c --seal-caps "${TMP_DIR}/autoseal.won" -o "${TMP_DIR}/autoseal_c11" >/dev/null
  echo -n "  --seal-caps (C11) : "
  "${TMP_DIR}/autoseal_c11"
fi

echo -e "${BOLD}${GREEN}ALL SILICON + KERNEL SEAL CHECKS COMPLETED SUCCESSFULLY.${RESET}"
