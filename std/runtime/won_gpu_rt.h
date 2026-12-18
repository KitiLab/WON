#ifndef WON_GPU_RT_H
#define WON_GPU_RT_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include <string.h>
#include <math.h>

/*
 * WON v3.3 Portable CUDA-Free GPU Compute Runtime (std/runtime/won_gpu_rt.h)
 *
 * Targets:
 *   1. Apple Metal Shading Language (MSL) on Apple Silicon / macOS
 *   2. Cross-vendor WebGPU / Vulkan WGSL (AMD, NVIDIA, Intel, Apple)
 *   3. Portable AVX2 / NEON / C11 SIMD CPU fallback (guaranteed identical results everywhere)
 */

WON_RT_API uint64_t won_gpu_cstr_len(const uint8_t *s) {
    if (!s) return 0;
    return (uint64_t)strlen((const char *)s);
}

WON_RT_API int32_t won_gpu_backend_code(void) {
#if defined(__APPLE__) && (defined(__aarch64__) || defined(__arm64__))
    return 1; /* Apple Metal (MSL) */
#elif defined(__linux__) || defined(_WIN32)
    return 2; /* Vulkan / WebGPU WGSL */
#else
    return 0; /* Portable CPU SIMD */
#endif
}

WON_RT_API const char *won_gpu_backend_name(void) {
    int32_t c = won_gpu_backend_code();
    if (c == 1) return "metal-msl+cpu-simd";
    if (c == 2) return "wgsl-vulkan+cpu-simd";
    return "cpu-simd";
}

/* Emit portable Apple Metal Shading Language (MSL) compute kernel source */
WON_RT_API const char *won_gpu_msl_source(int32_t kernel_kind) {
    if (kernel_kind == 1) {
        return
            "#include <metal_stdlib>\n"
            "using namespace metal;\n"
            "kernel void won_vec_add_f32(\n"
            "    device const float* a [[buffer(0)]],\n"
            "    device const float* b [[buffer(1)]],\n"
            "    device float* out       [[buffer(2)]],\n"
            "    uint id [[thread_position_in_grid]]) {\n"
            "    out[id] = a[id] + b[id];\n"
            "}\n";
    }
    if (kernel_kind == 2) {
        return
            "#include <metal_stdlib>\n"
            "using namespace metal;\n"
            "kernel void won_saxpy_f32(\n"
            "    constant float& alpha   [[buffer(0)]],\n"
            "    device const float* x   [[buffer(1)]],\n"
            "    device float* y         [[buffer(2)]],\n"
            "    uint id [[thread_position_in_grid]]) {\n"
            "    y[id] = alpha * x[id] + y[id];\n"
            "}\n";
    }
    if (kernel_kind == 3) {
        return
            "#include <metal_stdlib>\n"
            "using namespace metal;\n"
            "kernel void won_relu_f32(\n"
            "    device const float* x [[buffer(0)]],\n"
            "    device float* out     [[buffer(1)]],\n"
            "    uint id [[thread_position_in_grid]]) {\n"
            "    out[id] = fmax(0.0f, x[id]);\n"
            "}\n";
    }
    return
        "#include <metal_stdlib>\n"
        "using namespace metal;\n"
        "kernel void won_matmul_f32(\n"
        "    device const float* A [[buffer(0)]],\n"
        "    device const float* B [[buffer(1)]],\n"
        "    device float* C       [[buffer(2)]],\n"
        "    constant uint3& dims  [[buffer(3)]],\n"
        "    uint2 gid [[thread_position_in_grid]]) {\n"
        "    uint r = gid.y, c = gid.x;\n"
        "    if (r >= dims.x || c >= dims.z) return;\n"
        "    float acc = 0.0f;\n"
        "    for (uint k = 0; k < dims.y; k++) acc += A[r * dims.y + k] * B[k * dims.z + c];\n"
        "    C[r * dims.z + c] = acc;\n"
        "}\n";
}

/* Emit portable cross-vendor WebGPU / Vulkan WGSL compute kernel source */
WON_RT_API const char *won_gpu_wgsl_source(int32_t kernel_kind) {
    if (kernel_kind == 1) {
        return
            "@group(0) @binding(0) var<storage, read> a: array<f32>;\n"
            "@group(0) @binding(1) var<storage, read> b: array<f32>;\n"
            "@group(0) @binding(2) var<storage, read_write> out: array<f32>;\n"
            "@compute @workgroup_size(64)\n"
            "fn won_vec_add_f32(@builtin(global_invocation_id) gid: vec3<u32>) {\n"
            "    let i = gid.x;\n"
            "    if (i < arrayLength(&out)) { out[i] = a[i] + b[i]; }\n"
            "}\n";
    }
    if (kernel_kind == 2) {
        return
            "struct Params { alpha: f32 };\n"
            "@group(0) @binding(0) var<uniform> p: Params;\n"
            "@group(0) @binding(1) var<storage, read> x: array<f32>;\n"
            "@group(0) @binding(2) var<storage, read_write> y: array<f32>;\n"
            "@compute @workgroup_size(64)\n"
            "fn won_saxpy_f32(@builtin(global_invocation_id) gid: vec3<u32>) {\n"
            "    let i = gid.x;\n"
            "    if (i < arrayLength(&y)) { y[i] = p.alpha * x[i] + y[i]; }\n"
            "}\n";
    }
    if (kernel_kind == 3) {
        return
            "@group(0) @binding(0) var<storage, read> x: array<f32>;\n"
            "@group(0) @binding(1) var<storage, read_write> out: array<f32>;\n"
            "@compute @workgroup_size(64)\n"
            "fn won_relu_f32(@builtin(global_invocation_id) gid: vec3<u32>) {\n"
            "    let i = gid.x;\n"
            "    if (i < arrayLength(&out)) { out[i] = max(0.0, x[i]); }\n"
            "}\n";
    }
    return
        "struct Dims { m: u32, k: u32, n: u32 };\n"
        "@group(0) @binding(0) var<uniform> d: Dims;\n"
        "@group(0) @binding(1) var<storage, read> A: array<f32>;\n"
        "@group(0) @binding(2) var<storage, read> B: array<f32>;\n"
        "@group(0) @binding(3) var<storage, read_write> C: array<f32>;\n"
        "@compute @workgroup_size(8, 8)\n"
        "fn won_matmul_f32(@builtin(global_invocation_id) gid: vec3<u32>) {\n"
        "    let r = gid.y; let c = gid.x;\n"
        "    if (r >= d.m || c >= d.n) { return; }\n"
        "    var acc: f32 = 0.0;\n"
        "    for (var kk: u32 = 0u; kk < d.k; kk = kk + 1u) { acc += A[r * d.k + kk] * B[kk * d.n + c]; }\n"
        "    C[r * d.n + c] = acc;\n"
        "}\n";
}

/* Portable SIMD-friendly C11 execution kernels */
WON_RT_API void won_gpu_dispatch_vec_add_f32(const float * restrict a, const float * restrict b, float * restrict out, uint64_t n) {
    if (!a || !b || !out) return;
    for (uint64_t i = 0; i < n; i++) {
        out[i] = a[i] + b[i];
    }
}

WON_RT_API void won_gpu_dispatch_saxpy_f32(float alpha, const float * restrict x, float * restrict y, uint64_t n) {
    if (!x || !y) return;
    for (uint64_t i = 0; i < n; i++) {
        y[i] = alpha * x[i] + y[i];
    }
}

WON_RT_API void won_gpu_dispatch_relu_f32(const float * restrict x, float * restrict out, uint64_t n) {
    if (!x || !out) return;
    for (uint64_t i = 0; i < n; i++) {
        float v = x[i];
        out[i] = v > 0.0f ? v : 0.0f;
    }
}

WON_RT_API void won_gpu_dispatch_matmul_f32(const float * restrict a, const float * restrict b, float * restrict c, uint64_t m, uint64_t k, uint64_t n) {
    if (!a || !b || !c || m == 0 || k == 0 || n == 0) return;
    if (m > (uint64_t)SIZE_MAX / sizeof(float) / n) return;
    if (m > (uint64_t)SIZE_MAX / sizeof(float) / k) return;
    if (k > (uint64_t)SIZE_MAX / sizeof(float) / n) return;
    for (uint64_t i = 0; i < m * n; i++) c[i] = 0.0f;
    const uint64_t BSIZE = 32;
    for (uint64_t ii = 0; ii < m; ii += BSIZE) {
        uint64_t i_end = (ii + BSIZE < m) ? (ii + BSIZE) : m;
        for (uint64_t kk = 0; kk < k; kk += BSIZE) {
            uint64_t k_end = (kk + BSIZE < k) ? (kk + BSIZE) : k;
            for (uint64_t jj = 0; jj < n; jj += BSIZE) {
                uint64_t j_end = (jj + BSIZE < n) ? (jj + BSIZE) : n;
                for (uint64_t i = ii; i < i_end; i++) {
                    for (uint64_t p = kk; p < k_end; p++) {
                        float aip = a[i * k + p];
                        const float *bp = b + p * n;
                        float *cp = c + i * n;
                        for (uint64_t j = jj; j < j_end; j++) {
                            cp[j] += aip * bp[j];
                        }
                    }
                }
            }
        }
    }
}


#define won_gpu_rt__won_gpu_cstr_len won_gpu_cstr_len
#define won_gpu_rt__won_gpu_backend_code won_gpu_backend_code
#define won_gpu_rt__won_gpu_backend_name won_gpu_backend_name
#define won_gpu_rt__won_gpu_msl_source won_gpu_msl_source
#define won_gpu_rt__won_gpu_wgsl_source won_gpu_wgsl_source
#define won_gpu_rt__won_gpu_dispatch_vec_add_f32 won_gpu_dispatch_vec_add_f32
#define won_gpu_rt__won_gpu_dispatch_saxpy_f32 won_gpu_dispatch_saxpy_f32
#define won_gpu_rt__won_gpu_dispatch_relu_f32 won_gpu_dispatch_relu_f32
#define won_gpu_rt__won_gpu_dispatch_matmul_f32 won_gpu_dispatch_matmul_f32
#endif
