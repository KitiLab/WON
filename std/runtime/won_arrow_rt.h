#ifndef WON_ARROW_RT_H
#define WON_ARROW_RT_H

/*
 * WON v2.0 Embedded Python v2: Official Apache Arrow C Data Interface (ABI-compliant)
 * Zero-copy ArrowSchema + ArrowArray exchange between WON native buffers and PyArrow/Polars/DuckDB.
 */

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#ifndef ARROW_C_DATA_INTERFACE
#define ARROW_C_DATA_INTERFACE

struct ArrowSchema {
    const char *format;
    const char *name;
    const char *metadata;
    int64_t flags;
    int64_t n_children;
    struct ArrowSchema **children;
    struct ArrowSchema *dictionary;
    void (*release)(struct ArrowSchema *);
    void *private_data;
};

struct ArrowArray {
    int64_t length;
    int64_t null_count;
    int64_t offset;
    int64_t n_buffers;
    int64_t n_children;
    const void **buffers;
    struct ArrowArray **children;
    struct ArrowArray *dictionary;
    void (*release)(struct ArrowArray *);
    void *private_data;
};

#endif /* ARROW_C_DATA_INTERFACE */

typedef struct WonArrowBatch {
    struct ArrowSchema schema;
    struct ArrowArray array;
    const void *buf_ptrs[2];
    int64_t *owned_data;
    int64_t len;
} WonArrowBatch;

static void won_arrow_schema_release(struct ArrowSchema *s) {
    if (!s || !s->release) return;
    s->release = NULL;
}

static void won_arrow_array_release(struct ArrowArray *a) {
    if (!a || !a->release) return;
    a->release = NULL;
}

static inline void *won_arrow_export_i64(const int64_t *src_ptr, int64_t len) {
    if (!src_ptr || len < 0) return NULL;
    WonArrowBatch *b = (WonArrowBatch *)calloc(1, sizeof(WonArrowBatch));
    if (!b) return NULL;
    /* 零拷贝视图：直接引用调用方 i64 缓冲区，不执行数据复制 */
    b->buf_ptrs[0] = NULL; /* no null bitmap (0 nulls) */
    b->buf_ptrs[1] = (const void *)src_ptr;
    b->len = len;

    b->schema.format = "l"; /* Arrow C Data Interface format for int64 */
    b->schema.name = "won_i64_col";
    b->schema.metadata = NULL;
    b->schema.flags = 0;
    b->schema.n_children = 0;
    b->schema.children = NULL;
    b->schema.dictionary = NULL;
    b->schema.release = won_arrow_schema_release;
    b->schema.private_data = b;

    b->array.length = len;
    b->array.null_count = 0;
    b->array.offset = 0;
    b->array.n_buffers = 2;
    b->array.n_children = 0;
    b->array.buffers = b->buf_ptrs;
    b->array.children = NULL;
    b->array.dictionary = NULL;
    b->array.release = won_arrow_array_release;
    b->array.private_data = b;
    return (void *)b;
}

static inline int64_t won_arrow_batch_len(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return b->array.length;
}

static inline int64_t won_arrow_batch_schema_addr(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return (int64_t)(uintptr_t)&b->schema;
}

static inline int64_t won_arrow_batch_array_addr(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return (int64_t)(uintptr_t)&b->array;
}

static inline int64_t won_arrow_import_i64_sum(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    if (b->array.n_buffers < 2 || !b->array.buffers || !b->array.buffers[1]) return 0;
    const int64_t *vals = (const int64_t *)b->array.buffers[1];
    int64_t total = 0;
    for (int64_t i = 0; i < b->array.length; i++) {
        total += vals[i];
    }
    return total;
}

static inline void won_arrow_release_batch(void *handle) {
    if (!handle) return;
    WonArrowBatch *b = (WonArrowBatch *)handle;
    if (b->array.release) b->array.release(&b->array);
    if (b->schema.release) b->schema.release(&b->schema);
    free(b);
}

#define won_arrow_rt__won_arrow_export_i64 won_arrow_export_i64
#define won_arrow_rt__won_arrow_batch_len won_arrow_batch_len
#define won_arrow_rt__won_arrow_batch_schema_addr won_arrow_batch_schema_addr
#define won_arrow_rt__won_arrow_batch_array_addr won_arrow_batch_array_addr
#define won_arrow_rt__won_arrow_import_i64_sum won_arrow_import_i64_sum
#define won_arrow_rt__won_arrow_release_batch won_arrow_release_batch

#endif /* WON_ARROW_RT_H */
