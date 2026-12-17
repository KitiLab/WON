#ifndef WON_SQLITE_RT_H
#define WON_SQLITE_RT_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

/*
 * WON v1.3 Official SQLite3 C-API Runtime Binding
 */

#include <stdbool.h>
#include <limits.h>
#include <pthread.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

#ifdef WON_SQLITE_DIRECT
#include <sqlite3.h>
#else
#include <dlfcn.h>
#endif

typedef int (*won_sqlite_exec_cb_fn)(void *, int, char **, char **);

WON_RT_API char *won_sqlite_dup_cstr(const uint8_t *s, uint64_t len) {
    if (len > (uint64_t)(SIZE_MAX - 1u)) return NULL;
    if (len > 0 && !s) return NULL;
    if (len > 0 && memchr(s, '\0', (size_t)len) != NULL) return NULL;
    char *out = (char *)malloc((size_t)len + 1u);
    if (!out) return NULL;
    if (len > 0) memcpy(out, s, (size_t)len);
    out[len] = '\0';
    return out;
}

#ifndef WON_SQLITE_DIRECT
typedef void won_sqlite3_t;
typedef void won_sqlite3_stmt_t;
typedef void (*won_sqlite_destructor_t)(void *);
#define WON_SQLITE_TRANSIENT ((won_sqlite_destructor_t)-1)

typedef struct {
    int loaded;
    void *dl;
    const char *(*libversion)(void);
    int (*open_v2)(const char *, won_sqlite3_t **, int, const char *);
    int (*close_v2)(won_sqlite3_t *);
    int (*exec)(won_sqlite3_t *, const char *, won_sqlite_exec_cb_fn, void *, char **);
    void (*free_fn)(void *);
    int (*prepare_v2)(won_sqlite3_t *, const char *, int, won_sqlite3_stmt_t **, const char **);
    int (*bind_int64)(won_sqlite3_stmt_t *, int, int64_t);
    int (*bind_text)(won_sqlite3_stmt_t *, int, const char *, int, won_sqlite_destructor_t);
    int (*step)(won_sqlite3_stmt_t *);
    int64_t (*column_int64)(won_sqlite3_stmt_t *, int);
    const unsigned char *(*column_text)(won_sqlite3_stmt_t *, int);
    int (*column_bytes)(won_sqlite3_stmt_t *, int);
    int (*finalize)(won_sqlite3_stmt_t *);
    int (*changes)(won_sqlite3_t *);
    int64_t (*last_insert_rowid)(won_sqlite3_t *);
} won_sqlite_api_t;

static won_sqlite_api_t won_sqlite_g_api;
static pthread_once_t won_sqlite_g_once = PTHREAD_ONCE_INIT;
static void won_sqlite_init_once(void) {
    won_sqlite_api_t *apip = &won_sqlite_g_api;
    const char *candidates[] = {
#if defined(__APPLE__)
        "libsqlite3.dylib",
        "/usr/lib/libsqlite3.dylib",
#else
        "libsqlite3.so.0",
        "libsqlite3.so",
#endif
        NULL
    };
    for (int i = 0; candidates[i] != NULL; i++) {
        apip->dl = dlopen(candidates[i], RTLD_LAZY | RTLD_LOCAL);
        if (apip->dl) break;
    }
    if (!apip->dl) return;
    apip->libversion = (const char *(*)(void))dlsym(apip->dl, "sqlite3_libversion");
    apip->open_v2 = (int (*)(const char *, won_sqlite3_t **, int, const char *))dlsym(apip->dl, "sqlite3_open_v2");
    apip->close_v2 = (int (*)(won_sqlite3_t *))dlsym(apip->dl, "sqlite3_close_v2");
    apip->exec = (int (*)(won_sqlite3_t *, const char *, won_sqlite_exec_cb_fn, void *, char **))dlsym(apip->dl, "sqlite3_exec");
    apip->free_fn = (void (*)(void *))dlsym(apip->dl, "sqlite3_free");
    apip->prepare_v2 = (int (*)(won_sqlite3_t *, const char *, int, won_sqlite3_stmt_t **, const char **))dlsym(apip->dl, "sqlite3_prepare_v2");
    apip->bind_int64 = (int (*)(won_sqlite3_stmt_t *, int, int64_t))dlsym(apip->dl, "sqlite3_bind_int64");
    apip->bind_text = (int (*)(won_sqlite3_stmt_t *, int, const char *, int, won_sqlite_destructor_t))dlsym(apip->dl, "sqlite3_bind_text");
    apip->step = (int (*)(won_sqlite3_stmt_t *))dlsym(apip->dl, "sqlite3_step");
    apip->column_int64 = (int64_t (*)(won_sqlite3_stmt_t *, int))dlsym(apip->dl, "sqlite3_column_int64");
    apip->column_text = (const unsigned char *(*)(won_sqlite3_stmt_t *, int))dlsym(apip->dl, "sqlite3_column_text");
    apip->column_bytes = (int (*)(won_sqlite3_stmt_t *, int))dlsym(apip->dl, "sqlite3_column_bytes");
    apip->finalize = (int (*)(won_sqlite3_stmt_t *))dlsym(apip->dl, "sqlite3_finalize");
    apip->changes = (int (*)(won_sqlite3_t *))dlsym(apip->dl, "sqlite3_changes");
    apip->last_insert_rowid = (int64_t (*)(won_sqlite3_t *))dlsym(apip->dl, "sqlite3_last_insert_rowid");
    apip->loaded = 1;
}
WON_RT_API won_sqlite_api_t *won_sqlite_api(void) {
    pthread_once(&won_sqlite_g_once, won_sqlite_init_once);
    return &won_sqlite_g_api;
}
#endif

WON_RT_API bool won_sqlite_available(void) {
#ifdef WON_SQLITE_DIRECT
    return true;
#else
    won_sqlite_api_t *api = won_sqlite_api();
    return api->dl != NULL && api->open_v2 != NULL && api->prepare_v2 != NULL;
#endif
}

WON_RT_API uint8_t *won_sqlite_version(uint64_t *out_len) {
    if (out_len) *out_len = 0;
#ifdef WON_SQLITE_DIRECT
    const char *v = sqlite3_libversion();
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->libversion) return NULL;
    const char *v = api->libversion();
#endif
    if (!v) return NULL;
    size_t n = strlen(v);
    uint8_t *buf = (uint8_t *)malloc(n + 1);
    if (!buf) return NULL;
    memcpy(buf, v, n + 1);
    if (out_len) *out_len = (uint64_t)n;
    return buf;
}

WON_RT_API void *won_sqlite_open(const uint8_t *path, uint64_t plen) {
    char *cp = won_sqlite_dup_cstr(path, plen);
    if (!cp) return NULL;
#ifdef WON_SQLITE_DIRECT
    sqlite3 *db = NULL;
    int rc = sqlite3_open_v2(cp, &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX, NULL);
    free(cp);
    if (rc != SQLITE_OK) {
        if (db) sqlite3_close_v2(db);
        return NULL;
    }
    return (void *)db;
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->open_v2 || !api->close_v2) { free(cp); return NULL; }
    won_sqlite3_t *db = NULL;
    /* SQLITE_OPEN_READWRITE(2) | SQLITE_OPEN_CREATE(4) | SQLITE_OPEN_FULLMUTEX(0x10000) */
    int rc = api->open_v2(cp, &db, 0x00010006, NULL);
    free(cp);
    if (rc != 0) {
        if (db) api->close_v2(db);
        return NULL;
    }
    return (void *)db;
#endif
}

WON_RT_API int32_t won_sqlite_close(void *db) {
    if (!db) return 0;
#ifdef WON_SQLITE_DIRECT
    return (int32_t)sqlite3_close_v2((sqlite3 *)db);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->close_v2) return -1;
    return (int32_t)api->close_v2((won_sqlite3_t *)db);
#endif
}

WON_RT_API int32_t won_sqlite_exec(void *db, const uint8_t *sql, uint64_t slen) {
    if (!db) return -1;
    char *cs = won_sqlite_dup_cstr(sql, slen);
    if (!cs) return -1;
    char *errmsg = NULL;
#ifdef WON_SQLITE_DIRECT
    int rc = sqlite3_exec((sqlite3 *)db, cs, NULL, NULL, &errmsg);
    if (errmsg) sqlite3_free(errmsg);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->exec) { free(cs); return -1; }
    int rc = api->exec((won_sqlite3_t *)db, cs, NULL, NULL, &errmsg);
    if (errmsg && api->free_fn) api->free_fn(errmsg);
#endif
    free(cs);
    return (int32_t)rc;
}

WON_RT_API void *won_sqlite_prepare(void *db, const uint8_t *sql, uint64_t slen) {
    if (!db || (slen > 0 && !sql) || slen > (uint64_t)INT_MAX) return NULL;
#ifdef WON_SQLITE_DIRECT
    sqlite3_stmt *stmt = NULL;
    int rc = sqlite3_prepare_v2((sqlite3 *)db, (const char *)sql, (int)slen, &stmt, NULL);
    return rc == SQLITE_OK ? (void *)stmt : NULL;
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->prepare_v2) return NULL;
    won_sqlite3_stmt_t *stmt = NULL;
    int rc = api->prepare_v2((won_sqlite3_t *)db, (const char *)sql, (int)slen, &stmt, NULL);
    return rc == 0 ? (void *)stmt : NULL;
#endif
}

WON_RT_API int32_t won_sqlite_bind_i64(void *stmt, int32_t idx, int64_t val) {
    if (!stmt) return -1;
#ifdef WON_SQLITE_DIRECT
    return (int32_t)sqlite3_bind_int64((sqlite3_stmt *)stmt, idx, val);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->bind_int64) return -1;
    return (int32_t)api->bind_int64((won_sqlite3_stmt_t *)stmt, idx, val);
#endif
}

WON_RT_API int32_t won_sqlite_bind_text(void *stmt, int32_t idx, const uint8_t *txt, uint64_t len) {
    if (!stmt || (len > 0 && !txt) || len > (uint64_t)INT_MAX) return -1;
    const char *p = txt ? (const char *)txt : "";
#ifdef WON_SQLITE_DIRECT
    return (int32_t)sqlite3_bind_text((sqlite3_stmt *)stmt, idx, p, (int)len, SQLITE_TRANSIENT);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->bind_text) return -1;
    return (int32_t)api->bind_text((won_sqlite3_stmt_t *)stmt, idx, p, (int)len, WON_SQLITE_TRANSIENT);
#endif
}

WON_RT_API int32_t won_sqlite_step(void *stmt) {
    if (!stmt) return -1;
#ifdef WON_SQLITE_DIRECT
    return (int32_t)sqlite3_step((sqlite3_stmt *)stmt);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->step) return -1;
    return (int32_t)api->step((won_sqlite3_stmt_t *)stmt);
#endif
}

WON_RT_API int64_t won_sqlite_column_i64(void *stmt, int32_t col) {
    if (!stmt) return 0;
#ifdef WON_SQLITE_DIRECT
    return (int64_t)sqlite3_column_int64((sqlite3_stmt *)stmt, col);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->column_int64) return 0;
    return api->column_int64((won_sqlite3_stmt_t *)stmt, col);
#endif
}

WON_RT_API uint8_t *won_sqlite_column_text(void *stmt, int32_t col, uint64_t *out_len) {
    if (out_len) *out_len = 0;
    if (!stmt) return NULL;
#ifdef WON_SQLITE_DIRECT
    const unsigned char *txt = sqlite3_column_text((sqlite3_stmt *)stmt, col);
    int n = sqlite3_column_bytes((sqlite3_stmt *)stmt, col);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->column_text || !api->column_bytes) return NULL;
    const unsigned char *txt = api->column_text((won_sqlite3_stmt_t *)stmt, col);
    int n = api->column_bytes((won_sqlite3_stmt_t *)stmt, col);
#endif
    if (!txt || n < 0) return NULL;
    uint8_t *buf = (uint8_t *)malloc((size_t)n + 1);
    if (!buf) return NULL;
    if (n > 0) memcpy(buf, txt, (size_t)n);
    buf[n] = '\0';
    if (out_len) *out_len = (uint64_t)n;
    return buf;
}

WON_RT_API int32_t won_sqlite_finalize(void *stmt) {
    if (!stmt) return 0;
#ifdef WON_SQLITE_DIRECT
    return (int32_t)sqlite3_finalize((sqlite3_stmt *)stmt);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->finalize) return -1;
    return (int32_t)api->finalize((won_sqlite3_stmt_t *)stmt);
#endif
}

WON_RT_API int32_t won_sqlite_changes(void *db) {
    if (!db) return 0;
#ifdef WON_SQLITE_DIRECT
    return (int32_t)sqlite3_changes((sqlite3 *)db);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->changes) return 0;
    return (int32_t)api->changes((won_sqlite3_t *)db);
#endif
}

WON_RT_API int64_t won_sqlite_last_insert_rowid(void *db) {
    if (!db) return 0;
#ifdef WON_SQLITE_DIRECT
    return (int64_t)sqlite3_last_insert_rowid((sqlite3 *)db);
#else
    won_sqlite_api_t *api = won_sqlite_api();
    if (!api->last_insert_rowid) return 0;
    return api->last_insert_rowid((won_sqlite3_t *)db);
#endif
}

#endif
