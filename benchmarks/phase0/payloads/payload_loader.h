#ifndef PAYLOAD_LOADER_H
#define PAYLOAD_LOADER_H

#include <stdio.h>
#include <stdlib.h>

static inline void load_benchmark_payload(const char* path, unsigned char* dest, unsigned long size) {
    FILE* f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "[BENCHMARK ERROR] Failed to open benchmark payload file: %s\n", path);
        exit(1);
    }
    size_t n = fread(dest, 1, size, f);
    if (n != size) {
        fprintf(stderr, "[BENCHMARK ERROR] Incomplete payload read: got %zu / expected %lu bytes\n", n, size);
        exit(1);
    }
    fclose(f);
}

#endif // PAYLOAD_LOADER_H
