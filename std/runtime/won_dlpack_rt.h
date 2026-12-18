#ifndef WON_DLPACK_RT_H
#define WON_DLPACK_RT_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

/*
 * WON v3.3 DLPack v1.0 Zero-Copy Tensor ABI Runtime (std/runtime/won_dlpack_rt.h)
 * Supports both DLManagedTensor (v0.8 compat) and DLManagedTensorVersioned (v1.0).
 */

typedef struct {
    uint32_t major;
    uint32_t minor;
} won_dl_pack_version_t;

typedef struct {
    int32_t device_type; /* 1 = kDLCPU, 8 = kDLMetal, 7 = kDLVulkan */
    int32_t device_id;
} won_dl_device_t;

typedef struct {
    uint8_t code;  /* 0 = kDLInt, 1 = kDLUInt, 2 = kDLFloat, 4 = kDLBfloat */
    uint8_t bits;
    uint16_t lanes;
} won_dl_dtype_t;

typedef struct {
    void *data;
    won_dl_device_t device;
    int32_t ndim;
    won_dl_dtype_t dtype;
    int64_t *shape;
    int64_t *strides;
    uint64_t byte_offset;
} won_dl_tensor_t;

typedef struct won_dl_managed_tensor_s {
    won_dl_tensor_t dl_tensor;
    void *manager_ctx;
    void (*deleter)(struct won_dl_managed_tensor_s *self);
} won_dl_managed_tensor_t;

typedef struct won_dl_managed_tensor_versioned_s {
    won_dl_pack_version_t version;
    void *manager_ctx;
    void (*deleter)(struct won_dl_managed_tensor_versioned_s *self);
    uint64_t flags;
    won_dl_tensor_t dl_tensor;
} won_dl_managed_tensor_versioned_t;

typedef struct {
    void *owned_buf; /* NULL for zero-copy borrowed views */
    int64_t shape[2];
    int64_t strides[2];
} won_dl_ctx_t;

WON_RT_API void won_dl_default_deleter(won_dl_managed_tensor_t *self) {
    if (!self) return;
    won_dl_ctx_t *ctx = (won_dl_ctx_t *)self->manager_ctx;
    if (ctx) {
        if (ctx->owned_buf) free(ctx->owned_buf);
        free(ctx);
    }
    free(self);
}

WON_RT_API void won_dl_versioned_deleter(won_dl_managed_tensor_versioned_t *self) {
    if (!self) return;
    won_dl_ctx_t *ctx = (won_dl_ctx_t *)self->manager_ctx;
    if (ctx) {
        if (ctx->owned_buf) free(ctx->owned_buf);
        free(ctx);
    }
    free(self);
}

WON_RT_API void *won_dlpack_export_1d(const void *src_data, uint64_t len, uint8_t dtype_code, uint8_t bits) {
    if (bits == 0 || (bits % 8) != 0) return NULL;
    uint64_t elem_bytes = (uint64_t)(bits / 8);
    if (len > 0 && len > (UINT64_MAX / elem_bytes)) return NULL;
    uint64_t total_bytes = len * elem_bytes;
    won_dl_managed_tensor_t *mt = (won_dl_managed_tensor_t *)calloc(1, sizeof(won_dl_managed_tensor_t));
    won_dl_ctx_t *ctx = (won_dl_ctx_t *)calloc(1, sizeof(won_dl_ctx_t));
    if (!mt || !ctx) {
        free(mt);
        free(ctx);
        return NULL;
    }
    if (total_bytes > 0) {
        ctx->owned_buf = malloc((size_t)total_bytes);
        if (!ctx->owned_buf) {
            free(ctx);
            free(mt);
            return NULL;
        }
        if (src_data) {
            memcpy(ctx->owned_buf, src_data, (size_t)total_bytes);
        } else {
            memset(ctx->owned_buf, 0, (size_t)total_bytes);
        }
    }
    if (len > (uint64_t)INT64_MAX) {
        free(ctx->owned_buf);
        free(ctx);
        free(mt);
        return NULL;
    }
    ctx->shape[0] = (int64_t)len;
    ctx->strides[0] = 1;
    mt->dl_tensor.data = ctx->owned_buf;
    mt->dl_tensor.device.device_type = 1; /* kDLCPU */
    mt->dl_tensor.device.device_id = 0;
    mt->dl_tensor.ndim = 1;
    mt->dl_tensor.dtype.code = dtype_code;
    mt->dl_tensor.dtype.bits = bits;
    mt->dl_tensor.dtype.lanes = 1;
    mt->dl_tensor.shape = ctx->shape;
    mt->dl_tensor.strides = ctx->strides;
    mt->dl_tensor.byte_offset = 0;
    mt->manager_ctx = ctx;
    mt->deleter = won_dl_default_deleter;
    return (void *)mt;
}

/* True zero-copy DLPack v1.0 view export (wraps caller pointer with zero malloc/memcpy) */
WON_RT_API void *won_dlpack_export_1d_view_v1(void *data_ptr, uint64_t len, uint8_t dtype_code, uint8_t bits) {
    if (!data_ptr || bits == 0 || (bits % 8) != 0 || len > (uint64_t)INT64_MAX) return NULL;
    won_dl_managed_tensor_versioned_t *mt =
        (won_dl_managed_tensor_versioned_t *)calloc(1, sizeof(won_dl_managed_tensor_versioned_t));
    won_dl_ctx_t *ctx = (won_dl_ctx_t *)calloc(1, sizeof(won_dl_ctx_t));
    if (!mt || !ctx) {
        free(mt);
        free(ctx);
        return NULL;
    }
    ctx->owned_buf = NULL; /* Borrowed zero-copy view */
    ctx->shape[0] = (int64_t)len;
    ctx->strides[0] = 1;
    mt->version.major = 1;
    mt->version.minor = 0;
    mt->flags = 0;
    mt->dl_tensor.data = data_ptr;
    mt->dl_tensor.device.device_type = 1; /* kDLCPU */
    mt->dl_tensor.device.device_id = 0;
    mt->dl_tensor.ndim = 1;
    mt->dl_tensor.dtype.code = dtype_code;
    mt->dl_tensor.dtype.bits = bits;
    mt->dl_tensor.dtype.lanes = 1;
    mt->dl_tensor.shape = ctx->shape;
    mt->dl_tensor.strides = ctx->strides;
    mt->dl_tensor.byte_offset = 0;
    mt->manager_ctx = ctx;
    mt->deleter = won_dl_versioned_deleter;
    return (void *)mt;
}

WON_RT_API int64_t won_dlpack_shape0(void *mt_ptr) {
    if (!mt_ptr) return 0;
    won_dl_managed_tensor_t *mt = (won_dl_managed_tensor_t *)mt_ptr;
    if (!mt->dl_tensor.shape || mt->dl_tensor.ndim < 1) return 0;
    return mt->dl_tensor.shape[0];
}

WON_RT_API int32_t won_dlpack_dtype_code(void *mt_ptr) {
    if (!mt_ptr) return -1;
    return (int32_t)((won_dl_managed_tensor_t *)mt_ptr)->dl_tensor.dtype.code;
}

WON_RT_API int32_t won_dlpack_dtype_bits(void *mt_ptr) {
    if (!mt_ptr) return 0;
    return (int32_t)((won_dl_managed_tensor_t *)mt_ptr)->dl_tensor.dtype.bits;
}

WON_RT_API void *won_dlpack_data_ptr(void *mt_ptr) {
    if (!mt_ptr) return NULL;
    return ((won_dl_managed_tensor_t *)mt_ptr)->dl_tensor.data;
}

WON_RT_API int32_t won_dlpack_v1_major(void *mt_ptr) {
    if (!mt_ptr) return 0;
    return (int32_t)((won_dl_managed_tensor_versioned_t *)mt_ptr)->version.major;
}

WON_RT_API int64_t won_dlpack_v1_shape0(void *mt_ptr) {
    if (!mt_ptr) return 0;
    won_dl_managed_tensor_versioned_t *mt = (won_dl_managed_tensor_versioned_t *)mt_ptr;
    if (!mt->dl_tensor.shape || mt->dl_tensor.ndim < 1) return 0;
    return mt->dl_tensor.shape[0];
}

WON_RT_API int32_t won_dlpack_v1_dtype_code(void *mt_ptr) {
    if (!mt_ptr) return -1;
    return (int32_t)((won_dl_managed_tensor_versioned_t *)mt_ptr)->dl_tensor.dtype.code;
}

WON_RT_API int32_t won_dlpack_v1_dtype_bits(void *mt_ptr) {
    if (!mt_ptr) return 0;
    return (int32_t)((won_dl_managed_tensor_versioned_t *)mt_ptr)->dl_tensor.dtype.bits;
}

WON_RT_API void *won_dlpack_v1_data_ptr(void *mt_ptr) {
    if (!mt_ptr) return NULL;
    return ((won_dl_managed_tensor_versioned_t *)mt_ptr)->dl_tensor.data;
}

WON_RT_API void won_dlpack_release(void *mt_ptr) {
    if (!mt_ptr) return;
    won_dl_managed_tensor_t *mt = (won_dl_managed_tensor_t *)mt_ptr;
    if (mt->deleter) mt->deleter(mt);
}

WON_RT_API void won_dlpack_v1_release(void *mt_ptr) {
    if (!mt_ptr) return;
    won_dl_managed_tensor_versioned_t *mt = (won_dl_managed_tensor_versioned_t *)mt_ptr;
    if (mt->deleter) mt->deleter(mt);
}


#define won_dlpack_rt__won_dl_default_deleter won_dl_default_deleter
#define won_dlpack_rt__won_dl_versioned_deleter won_dl_versioned_deleter
#define won_dlpack_rt__won_dlpack_export_1d won_dlpack_export_1d
#define won_dlpack_rt__won_dlpack_export_1d_view_v1 won_dlpack_export_1d_view_v1
#define won_dlpack_rt__won_dlpack_shape0 won_dlpack_shape0
#define won_dlpack_rt__won_dlpack_dtype_code won_dlpack_dtype_code
#define won_dlpack_rt__won_dlpack_dtype_bits won_dlpack_dtype_bits
#define won_dlpack_rt__won_dlpack_data_ptr won_dlpack_data_ptr
#define won_dlpack_rt__won_dlpack_v1_major won_dlpack_v1_major
#define won_dlpack_rt__won_dlpack_v1_shape0 won_dlpack_v1_shape0
#define won_dlpack_rt__won_dlpack_v1_dtype_code won_dlpack_v1_dtype_code
#define won_dlpack_rt__won_dlpack_v1_dtype_bits won_dlpack_v1_dtype_bits
#define won_dlpack_rt__won_dlpack_v1_data_ptr won_dlpack_v1_data_ptr
#define won_dlpack_rt__won_dlpack_release won_dlpack_release
#define won_dlpack_rt__won_dlpack_v1_release won_dlpack_v1_release
#endif
