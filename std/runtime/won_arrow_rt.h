#ifndef WON_ARROW_RT_H
#define WON_ARROW_RT_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

/*
 * WON v2.2 Embedded Python v2: Official Apache Arrow C Data Interface (ABI-compliant)
 * Memory-safe, reference-counted ArrowSchema + ArrowArray exchange between WON and PyArrow/Polars/DuckDB.
 */

#include <limits.h>
#include <stdatomic.h>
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
    atomic_int refcount;
} WonArrowBatch;

static void won_arrow_batch_decref(WonArrowBatch *b) {
    if (!b) return;
    if (atomic_fetch_sub(&b->refcount, 1) == 1) {
        free(b->owned_data);
        b->owned_data = NULL;
        free(b);
    }
}

static void won_arrow_schema_release(struct ArrowSchema *s) {
    if (!s) return;
    void (*prev)(struct ArrowSchema *) = __atomic_exchange_n(&s->release, NULL, __ATOMIC_ACQ_REL);
    if (!prev) return;
    WonArrowBatch *b = (WonArrowBatch *)__atomic_exchange_n(&s->private_data, NULL, __ATOMIC_ACQ_REL);
    won_arrow_batch_decref(b);
}

static void won_arrow_array_release(struct ArrowArray *a) {
    if (!a) return;
    void (*prev)(struct ArrowArray *) = __atomic_exchange_n(&a->release, NULL, __ATOMIC_ACQ_REL);
    if (!prev) return;
    WonArrowBatch *b = (WonArrowBatch *)__atomic_exchange_n(&a->private_data, NULL, __ATOMIC_ACQ_REL);
    won_arrow_batch_decref(b);
}

WON_RT_API void *won_arrow_export_i64(const int64_t *src_ptr, int64_t len) {
    if (!src_ptr || len < 0) return NULL;
    if ((uint64_t)len > (uint64_t)(SIZE_MAX / sizeof(int64_t))) return NULL;
    WonArrowBatch *b = (WonArrowBatch *)calloc(1, sizeof(WonArrowBatch));
    if (!b) return NULL;
    size_t nbytes = (size_t)len * sizeof(int64_t);
    if (nbytes > 0) {
        b->owned_data = (int64_t *)malloc(nbytes);
        if (!b->owned_data) {
            free(b);
            return NULL;
        }
        memcpy(b->owned_data, src_ptr, nbytes);
    }
    atomic_init(&b->refcount, 2);
    b->buf_ptrs[0] = NULL;
    b->buf_ptrs[1] = (const void *)b->owned_data;
    b->len = len;

    b->schema.format = "l";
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

WON_RT_API void *won_arrow_export_i64_view(const int64_t *borrowed_ptr, int64_t len) {
    if (!borrowed_ptr || len < 0) return NULL;
    WonArrowBatch *b = (WonArrowBatch *)calloc(1, sizeof(WonArrowBatch));
    if (!b) return NULL;
    b->owned_data = NULL; /* True zero-copy view: caller owns backing buffer */
    atomic_init(&b->refcount, 2);
    b->buf_ptrs[0] = NULL;
    b->buf_ptrs[1] = (const void *)borrowed_ptr;
    b->len = len;

    b->schema.format = "l";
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

WON_RT_API int64_t won_arrow_batch_data_addr(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return (int64_t)(uintptr_t)b->buf_ptrs[1];
}

WON_RT_API int64_t won_arrow_batch_len(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return b->array.length;
}

WON_RT_API int64_t won_arrow_batch_schema_addr(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return (int64_t)(uintptr_t)&b->schema;
}

WON_RT_API int64_t won_arrow_batch_array_addr(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    return (int64_t)(uintptr_t)&b->array;
}

WON_RT_API int64_t won_arrow_import_i64_sum(const void *handle) {
    if (!handle) return 0;
    const WonArrowBatch *b = (const WonArrowBatch *)handle;
    if (b->array.n_buffers < 2 || !b->array.buffers || !b->array.buffers[1]) return 0;
    if (b->array.length <= 0 || b->array.offset < 0) return 0;
    if (b->array.offset > INT64_MAX - b->array.length) return 0;
    const int64_t *vals = (const int64_t *)b->array.buffers[1];
    uint64_t total = 0;
    int64_t off = b->array.offset;
    for (int64_t i = 0; i < b->array.length; i++) {
        total += (uint64_t)vals[off + i];
    }
    return (int64_t)total;
}

WON_RT_API void won_arrow_release_batch(void *handle) {
    if (!handle) return;
    WonArrowBatch *b = (WonArrowBatch *)handle;
    atomic_fetch_add(&b->refcount, 1);
    void (*arr_rel)(struct ArrowArray *) = __atomic_load_n(&b->array.release, __ATOMIC_ACQUIRE);
    if (arr_rel) arr_rel(&b->array);
    void (*sch_rel)(struct ArrowSchema *) = __atomic_load_n(&b->schema.release, __ATOMIC_ACQUIRE);
    if (sch_rel) sch_rel(&b->schema);
    won_arrow_batch_decref(b);
}

#define won_arrow_rt__won_arrow_export_i64 won_arrow_export_i64
#define won_arrow_rt__won_arrow_batch_len won_arrow_batch_len
#define won_arrow_rt__won_arrow_batch_schema_addr won_arrow_batch_schema_addr
#define won_arrow_rt__won_arrow_batch_array_addr won_arrow_batch_array_addr
#define won_arrow_rt__won_arrow_import_i64_sum won_arrow_import_i64_sum
#define won_arrow_rt__won_arrow_release_batch won_arrow_release_batch


#define won_arrow_rt__won_arrow_export_i64_view won_arrow_export_i64_view
#define won_arrow_rt__won_arrow_batch_data_addr won_arrow_batch_data_addr
#endif /* WON_ARROW_RT_H */
