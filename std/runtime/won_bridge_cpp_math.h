#ifndef WON_BRIDGE_CPP_MATH_H
#define WON_BRIDGE_CPP_MATH_H

#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>

typedef int64_t (*won_cpp_dot_fn)(const int64_t *, const int64_t *, int64_t);
typedef int64_t (*won_cpp_wsum_fn)(int64_t);

static inline void *won_cpp_math_dl(void) {
    static void *handle = NULL;
    if (!handle) {
        const char *p = getenv("WON_BRIDGE_CPP_LIB");
        if (p && p[0]) {
            handle = dlopen(p, RTLD_NOW);
        }
    }
    return handle;
}

static inline int64_t won_bridge_cpp_weighted_sum(int64_t n) {
    void *h = won_cpp_math_dl();
    if (!h) return -1;
    won_cpp_wsum_fn fn = (won_cpp_wsum_fn)dlsym(h, "won_cpp_weighted_sum");
    if (!fn) return -2;
    return fn(n);
}

static inline int64_t won_bridge_cpp_dot_product(const int64_t *a, const int64_t *b, int64_t len) {
    void *h = won_cpp_math_dl();
    if (!h) return -1;
    won_cpp_dot_fn fn = (won_cpp_dot_fn)dlsym(h, "won_cpp_dot_product");
    if (!fn) return -2;
    return fn(a, b, len);
}

#define won_bridge_cpp_math__won_bridge_cpp_weighted_sum won_bridge_cpp_weighted_sum
#define won_bridge_cpp_math__won_bridge_cpp_dot_product won_bridge_cpp_dot_product

#endif /* WON_BRIDGE_CPP_MATH_H */
