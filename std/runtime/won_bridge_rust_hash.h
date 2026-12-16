#ifndef WON_BRIDGE_RUST_HASH_H
#define WON_BRIDGE_RUST_HASH_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

#include <dlfcn.h>
#include <stdint.h>
#include <stdlib.h>

typedef uint64_t (*won_rust_fnv_fn)(const uint8_t *, uint64_t);

WON_RT_API uint64_t won_bridge_rust_fnv1a64(const uint8_t *ptr, uint64_t len) {
    static void *handle = NULL;
    if (!handle) {
        const char *p = getenv("WON_BRIDGE_RUST_LIB");
        if (p && p[0]) {
            handle = dlopen(p, RTLD_NOW);
        }
    }
    if (!handle) return 0;
    won_rust_fnv_fn fn = (won_rust_fnv_fn)dlsym(handle, "won_rust_fnv1a64");
    if (!fn) return 0;
    return fn(ptr, len);
}

#define won_bridge_rust_hash__won_bridge_rust_fnv1a64 won_bridge_rust_fnv1a64

#endif /* WON_BRIDGE_RUST_HASH_H */
