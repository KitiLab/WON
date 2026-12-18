#include "won_rt.h"
#include "won_gpu_rt.h"
#include "won_dlpack_rt.h"
#include <assert.h>

int main(void) {
    /* WON-AUD-001: hugepage realloc wraparound returns NULL and preserves allocation */
    void *p = won_rt_alloc(2u * 1024u * 1024u);
    assert(p != NULL);
    volatile uint64_t huge_sz = (uint64_t)SIZE_MAX - 16u;
    void *bad = won_rt_realloc(p, huge_sz);
    assert(bad == NULL);
    won_rt_free(p);

    /* WON-AUD-003: embedded NUL paths rejected in all Wave 1 helpers */
    const uint8_t nul_path[] = "/tmp/won_ok\0.txt";
    uint64_t nul_len = sizeof(nul_path) - 1;
    assert(won_rt_fs_chmod_0600(nul_path, nul_len) == -1);
    assert(won_rt_is_safe_owned_file(nul_path, nul_len) == false);
    uint64_t rlen = 99;
    assert(won_rt_secure_file_read(nul_path, nul_len, &rlen) == NULL);
    const uint8_t payload[] = "hi";
    assert(won_rt_secure_file_write(nul_path, nul_len, payload, 2) == -1);

    /* WON-AUD-003: symlink chmod rejected without altering target mode */
    char dir[] = "/tmp/won_rt_test_XXXXXX";
    assert(mkdtemp(dir) != NULL);
    char target[512], linkp[512];
    snprintf(target, sizeof(target), "%s/target.txt", dir);
    snprintf(linkp, sizeof(linkp), "%s/link.txt", dir);
    FILE *f = fopen(target, "wb");
    assert(f != NULL);
    assert(fwrite("ok", 1, 2, f) == 2);
    fclose(f);
    assert(chmod(target, 0644) == 0);
    assert(symlink(target, linkp) == 0);
    assert(won_rt_fs_chmod_0600((const uint8_t *)linkp, strlen(linkp)) == -1);
    struct stat st;
    assert(stat(target, &st) == 0);
    assert((st.st_mode & 0777) == 0644);
    assert(won_rt_fs_chmod_0600((const uint8_t *)target, strlen(target)) == 0);
    assert(stat(target, &st) == 0);
    assert((st.st_mode & 0777) == 0600);
    unlink(linkp);
    unlink(target);
    rmdir(dir);

    /* WON-AUD-012 & 013: NULL & overflow guards */
    assert(won_rt_parse_f64_bits(NULL, 10) == 0);
    assert(won_rt_file_read((const uint8_t *)"/nonexistent_won_file_xyz", 25, NULL) == NULL);
    assert(won_rt_memcmp(NULL, NULL, 4) == 0);
    double dummy_d = 1.0;
    won_rt_f64_matmul(&dummy_d, &dummy_d, &dummy_d, 1, (uint64_t)SIZE_MAX, 1);
    float dummy_f = 1.0f;
    won_gpu_dispatch_matmul_f32(&dummy_f, &dummy_f, &dummy_f, 1, (uint64_t)SIZE_MAX, 1);
    assert(won_dlpack_export_1d_view_v1(&dummy_f, (uint64_t)INT64_MAX + 1u, 2, 32) == NULL);

    printf("TEST_WON_RT_PASS\n");
    return 0;
}
