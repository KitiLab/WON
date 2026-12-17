#ifndef WON_CURL_RT_H
#define WON_CURL_RT_H

#ifndef WON_RT_API
#define WON_RT_API static inline
#endif

/*
 * WON v1.3 Official libcurl C-API Runtime Binding
 */

#include <limits.h>
#include <pthread.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

#ifdef WON_CURL_DIRECT
#include <curl/curl.h>
#else
#include <dlfcn.h>
#endif

WON_RT_API char *won_curl_dup_cstr(const uint8_t *s, uint64_t len) {
    if (len > (uint64_t)(SIZE_MAX - 1u)) return NULL;
    if (len > 0 && !s) return NULL;
    if (len > 0 && memchr(s, '\0', (size_t)len) != NULL) return NULL;
    char *out = (char *)malloc((size_t)len + 1u);
    if (!out) return NULL;
    if (len > 0) memcpy(out, s, (size_t)len);
    out[len] = '\0';
    return out;
}

typedef struct {
    uint8_t *data;
    size_t len;
    size_t cap;
} won_curl_buf_t;

WON_RT_API size_t won_curl_write_cb(char *ptr, size_t size, size_t nmemb, void *userdata) {
    if (size != 0 && nmemb > SIZE_MAX / size) return 0;
    size_t total = size * nmemb;
    won_curl_buf_t *b = (won_curl_buf_t *)userdata;
    if (!b || total == 0) return total;
    const size_t max_resp = 64u * 1024u * 1024u;
    if (total > max_resp || b->len > max_resp - total) return 0;
    size_t needed = b->len + total + 1u;
    if (needed > b->cap) {
        size_t ncap = b->cap == 0 ? 4096u : b->cap;
        while (ncap < needed) {
            if (ncap > max_resp / 2u) { ncap = needed; break; }
            ncap *= 2u;
        }
        uint8_t *nd = (uint8_t *)realloc(b->data, ncap);
        if (!nd) return 0;
        b->data = nd;
        b->cap = ncap;
    }
    memcpy(b->data + b->len, ptr, total);
    b->len += total;
    b->data[b->len] = '\0';
    return total;
}

#ifndef WON_CURL_DIRECT
typedef void won_curl_t;
typedef void won_curl_slist_t;

#define WON_CURLOPT_WRITEDATA 10001
#define WON_CURLOPT_PROTOCOLS 181
#define WON_CURLOPT_REDIR_PROTOCOLS 182
#define WON_CURLPROTO_HTTP_HTTPS 3L
#define WON_CURLOPT_URL 10002
#define WON_CURLOPT_POSTFIELDS 10015
#define WON_CURLOPT_HTTPHEADER 10023
#define WON_CURLOPT_CUSTOMREQUEST 10036
#define WON_CURLOPT_WRITEFUNCTION 20011
#define WON_CURLOPT_FOLLOWLOCATION 52
#define WON_CURLOPT_POSTFIELDSIZE 60
#define WON_CURLOPT_TIMEOUT_MS 155
#define WON_CURLOPT_NOSIGNAL 99
#define WON_CURLINFO_RESPONSE_CODE 0x200002

typedef struct {
    int loaded;
    void *dl;
    const char *(*version)(void);
    int (*global_init)(long);
    won_curl_t *(*easy_init)(void);
    void (*easy_cleanup)(won_curl_t *);
    void (*easy_reset)(won_curl_t *);
    int (*easy_setopt)(won_curl_t *, int, ...);
    int (*easy_perform)(won_curl_t *);
    int (*easy_getinfo)(won_curl_t *, int, ...);
    won_curl_slist_t *(*slist_append)(won_curl_slist_t *, const char *);
    void (*slist_free_all)(won_curl_slist_t *);
} won_curl_api_t;

static won_curl_api_t won_curl_g_api;
static pthread_once_t won_curl_g_once = PTHREAD_ONCE_INIT;
static void won_curl_init_once(void) {
    won_curl_api_t *apip = &won_curl_g_api;
    const char *candidates[] = {
#if defined(__APPLE__)
        "libcurl.dylib",
        "/usr/lib/libcurl.dylib",
#else
        "libcurl.so.4",
        "libcurl.so",
#endif
        NULL
    };
    for (int i = 0; candidates[i] != NULL; i++) {
        apip->dl = dlopen(candidates[i], RTLD_LAZY | RTLD_LOCAL);
        if (apip->dl) break;
    }
    if (!apip->dl) return;
    apip->version = (const char *(*)(void))dlsym(apip->dl, "curl_version");
    apip->global_init = (int (*)(long))dlsym(apip->dl, "curl_global_init");
    apip->easy_init = (won_curl_t *(*)(void))dlsym(apip->dl, "curl_easy_init");
    apip->easy_cleanup = (void (*)(won_curl_t *))dlsym(apip->dl, "curl_easy_cleanup");
    apip->easy_reset = (void (*)(won_curl_t *))dlsym(apip->dl, "curl_easy_reset");
    apip->easy_setopt = (int (*)(won_curl_t *, int, ...))dlsym(apip->dl, "curl_easy_setopt");
    apip->easy_perform = (int (*)(won_curl_t *))dlsym(apip->dl, "curl_easy_perform");
    apip->easy_getinfo = (int (*)(won_curl_t *, int, ...))dlsym(apip->dl, "curl_easy_getinfo");
    apip->slist_append = (won_curl_slist_t *(*)(won_curl_slist_t *, const char *))dlsym(apip->dl, "curl_slist_append");
    apip->slist_free_all = (void (*)(won_curl_slist_t *))dlsym(apip->dl, "curl_slist_free_all");
    if (apip->global_init) apip->global_init(3L); /* CURL_GLOBAL_DEFAULT */
    apip->loaded = 1;
}
WON_RT_API won_curl_api_t *won_curl_api(void) {
    pthread_once(&won_curl_g_once, won_curl_init_once);
    return &won_curl_g_api;
}
#endif

WON_RT_API bool won_curl_available(void) {
#ifdef WON_CURL_DIRECT
    return true;
#else
    won_curl_api_t *api = won_curl_api();
    return api->dl != NULL && api->easy_init != NULL && api->easy_perform != NULL;
#endif
}

WON_RT_API uint8_t *won_curl_version(uint64_t *out_len) {
    if (out_len) *out_len = 0;
#ifdef WON_CURL_DIRECT
    const char *v = curl_version();
#else
    won_curl_api_t *api = won_curl_api();
    if (!api->version) return NULL;
    const char *v = api->version();
#endif
    if (!v) return NULL;
    size_t n = strlen(v);
    uint8_t *buf = (uint8_t *)malloc(n + 1);
    if (!buf) return NULL;
    memcpy(buf, v, n + 1);
    if (out_len) *out_len = (uint64_t)n;
    return buf;
}

WON_RT_API void *won_curl_easy_init(void) {
#ifdef WON_CURL_DIRECT
    return (void *)curl_easy_init();
#else
    won_curl_api_t *api = won_curl_api();
    if (!api->easy_init) return NULL;
    return (void *)api->easy_init();
#endif
}

WON_RT_API void won_curl_easy_cleanup(void *handle) {
    if (!handle) return;
#ifdef WON_CURL_DIRECT
    curl_easy_cleanup((CURL *)handle);
#else
    won_curl_api_t *api = won_curl_api();
    if (api->easy_cleanup) api->easy_cleanup((won_curl_t *)handle);
#endif
}

WON_RT_API uint8_t *won_curl_perform(
    void *handle,
    const uint8_t *method, uint64_t mlen,
    const uint8_t *url, uint64_t ulen,
    const uint8_t *body, uint64_t blen,
    const uint8_t *ctype, uint64_t clen,
    int32_t timeout_ms,
    int32_t *out_status,
    uint64_t *out_len
) {
    if (out_status) *out_status = 0;
    if (out_len) *out_len = 0;
    if (!handle || !url || ulen == 0) return NULL;
    if (blen > (uint64_t)LONG_MAX) return NULL;
    char *cmethod = won_curl_dup_cstr(method, mlen);
    char *curl_url = won_curl_dup_cstr(url, ulen);
    char *cbody = blen > 0 ? won_curl_dup_cstr(body, blen) : NULL;
    char *cctype = clen > 0 ? won_curl_dup_cstr(ctype, clen) : NULL;
    if (!cmethod || !curl_url || (blen > 0 && !cbody) || (clen > 0 && !cctype)) {
        free(cmethod); free(curl_url); free(cbody); free(cctype);
        return NULL;
    }
    if (strncmp(curl_url, "http://", 7) != 0 && strncmp(curl_url, "https://", 8) != 0) {
        free(cmethod); free(curl_url); free(cbody); free(cctype);
        return NULL;
    }
    if (strpbrk(cmethod, "\r\n") != NULL || (cctype && strpbrk(cctype, "\r\n") != NULL)) {
        free(cmethod); free(curl_url); free(cbody); free(cctype);
        return NULL;
    }
    won_curl_buf_t rbuf;
    rbuf.data = NULL;
    rbuf.len = 0;
    rbuf.cap = 0;
    long code = 0;
    int rc = -1;
#ifdef WON_CURL_DIRECT
    CURL *c = (CURL *)handle;
    curl_easy_reset(c);
    curl_easy_setopt(c, CURLOPT_URL, curl_url);
    curl_easy_setopt(c, CURLOPT_CUSTOMREQUEST, cmethod);
    curl_easy_setopt(c, CURLOPT_WRITEFUNCTION, won_curl_write_cb);
    curl_easy_setopt(c, CURLOPT_WRITEDATA, &rbuf);
    int set_ok = 1;
    if (curl_easy_setopt(c, CURLOPT_FOLLOWLOCATION, 1L) != CURLE_OK) set_ok = 0;
    if (curl_easy_setopt(c, CURLOPT_MAXREDIRS, 10L) != CURLE_OK) set_ok = 0;
    if (curl_easy_setopt(c, CURLOPT_PROTOCOLS, (long)(CURLPROTO_HTTP | CURLPROTO_HTTPS)) != CURLE_OK) set_ok = 0;
    if (curl_easy_setopt(c, CURLOPT_REDIR_PROTOCOLS, (long)(CURLPROTO_HTTP | CURLPROTO_HTTPS)) != CURLE_OK) set_ok = 0;
    curl_easy_setopt(c, CURLOPT_NOSIGNAL, 1L);
    if (timeout_ms > 0) curl_easy_setopt(c, CURLOPT_TIMEOUT_MS, (long)timeout_ms);
    struct curl_slist *hdrs = NULL;
    if (cctype) {
        size_t hlen = strlen(cctype) + 16u;
        char *hbuf = (char *)malloc(hlen);
        if (hbuf) {
            snprintf(hbuf, hlen, "Content-Type: %s", cctype);
            hdrs = curl_slist_append(hdrs, hbuf);
            free(hbuf);
            curl_easy_setopt(c, CURLOPT_HTTPHEADER, hdrs);
        }
    }
    if (cbody && blen > 0) {
        curl_easy_setopt(c, CURLOPT_POSTFIELDS, cbody);
        curl_easy_setopt(c, CURLOPT_POSTFIELDSIZE, (long)blen);
    }
    rc = set_ok ? (int)curl_easy_perform(c) : -1;
    if (rc == 0) curl_easy_getinfo(c, CURLINFO_RESPONSE_CODE, &code);
    if (hdrs) curl_slist_free_all(hdrs);
#else
    won_curl_api_t *api = won_curl_api();
    if (!api->easy_setopt || !api->easy_perform || !api->easy_getinfo) {
        free(cmethod); free(curl_url); free(cbody); free(cctype);
        return NULL;
    }
    if (api->easy_reset) api->easy_reset((won_curl_t *)handle);
    api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_URL, curl_url);
    api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_CUSTOMREQUEST, cmethod);
    api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_WRITEFUNCTION, won_curl_write_cb);
    api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_WRITEDATA, &rbuf);
    int set_ok = 1;
    if (api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_FOLLOWLOCATION, 1L) != 0) set_ok = 0;
    if (api->easy_setopt((won_curl_t *)handle, 68 /* CURLOPT_MAXREDIRS */, 10L) != 0) set_ok = 0;
    if (api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_PROTOCOLS, WON_CURLPROTO_HTTP_HTTPS) != 0) set_ok = 0;
    if (api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_REDIR_PROTOCOLS, WON_CURLPROTO_HTTP_HTTPS) != 0) set_ok = 0;
    api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_NOSIGNAL, 1L);
    if (timeout_ms > 0) api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_TIMEOUT_MS, (long)timeout_ms);
    won_curl_slist_t *hdrs = NULL;
    if (cctype && api->slist_append) {
        size_t hlen = strlen(cctype) + 16u;
        char *hbuf = (char *)malloc(hlen);
        if (hbuf) {
            snprintf(hbuf, hlen, "Content-Type: %s", cctype);
            hdrs = api->slist_append(hdrs, hbuf);
            free(hbuf);
            api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_HTTPHEADER, hdrs);
        }
    }
    if (cbody && blen > 0) {
        api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_POSTFIELDS, cbody);
        api->easy_setopt((won_curl_t *)handle, WON_CURLOPT_POSTFIELDSIZE, (long)blen);
    }
    rc = set_ok ? api->easy_perform((won_curl_t *)handle) : -1;
    if (rc == 0) api->easy_getinfo((won_curl_t *)handle, WON_CURLINFO_RESPONSE_CODE, &code);
    if (hdrs && api->slist_free_all) api->slist_free_all(hdrs);
#endif
    free(cmethod);
    free(curl_url);
    free(cbody);
    free(cctype);
    if (rc != 0) {
        free(rbuf.data);
        return NULL;
    }
    if (out_status) *out_status = (int32_t)code;
    if (out_len) *out_len = (uint64_t)rbuf.len;
    if (!rbuf.data) {
        rbuf.data = (uint8_t *)calloc(1, 1);
    }
    return rbuf.data;
}

#endif
