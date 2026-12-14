#ifndef WON_PY_RT_H
#define WON_PY_RT_H

/*
 * WON Phase 6 Embedded CPython C-API Runtime (Zero-IPC, Zero-Copy Buffer Protocol)
 * 支持两种模式：
 *   1. 默认模式：同进程 dlopen 加载宿主 libpython3（零 IPC，零额外链接参数，跨 Linux / macOS）；
 *   2. 直接头文件模式 (-DWON_EMBED_PYTHON_DIRECT)：直接 #include <Python.h> 静态/动态链接 libpython3。
 */

#ifdef __APPLE__
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE
#endif
#endif

#include <limits.h>
#include <stdint.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>

#ifdef WON_EMBED_PYTHON_DIRECT
#include <Python.h>
#else
#include <dlfcn.h>
#endif

#ifndef WON_PY_BUF_READ
#define WON_PY_BUF_READ 0x100
#endif
#ifndef WON_PY_BUF_WRITE
#define WON_PY_BUF_WRITE 0x200
#endif
#ifndef WON_PY_EVAL_INPUT
#define WON_PY_EVAL_INPUT 258
#endif

static inline char* won_py_dup_cstr(const uint8_t* s, uint64_t len) {
    if (len > (uint64_t)(SIZE_MAX - 1u)) return NULL;
    char* out = (char*)malloc((size_t)len + 1u);
    if (!out) return NULL;
    if (len > 0 && s) {
        memcpy(out, s, (size_t)len);
    }
    out[len] = '\0';
    return out;
}

#ifdef WON_EMBED_PYTHON_DIRECT

static inline int32_t won_py_mode_code(void) {
    return 1;
}

static inline int32_t won_py_init(void) {
    if (!Py_IsInitialized()) {
        Py_InitializeEx(0);
    }
    return Py_IsInitialized() ? 0 : -1;
}

static inline int32_t won_py_is_initialized(void) {
    return Py_IsInitialized() ? 1 : 0;
}

static inline int32_t won_py_finalize(void) {
    if (!Py_IsInitialized()) {
        return 0;
    }
    return (int32_t)Py_FinalizeEx();
}

static inline int32_t won_py_run_simple(const uint8_t* code, uint64_t code_len) {
    if (!Py_IsInitialized()) return -1;
    char* cstr = won_py_dup_cstr(code, code_len);
    if (!cstr) return -1;
    int rc = PyRun_SimpleString(cstr);
    free(cstr);
    return (int32_t)rc;
}

static inline void* won_py_from_i64(int64_t v) {
    if (!Py_IsInitialized()) return NULL;
    return (void*)PyLong_FromLongLong((long long)v);
}

static inline int64_t won_py_to_i64(void* obj, int64_t fallback) {
    if (!Py_IsInitialized() || !obj) return fallback;
    long long v = PyLong_AsLongLong((PyObject*)obj);
    if (v == -1 && PyErr_Occurred()) {
        PyErr_Clear();
        return fallback;
    }
    return (int64_t)v;
}

static inline void* won_py_from_f64(double v) {
    if (!Py_IsInitialized()) return NULL;
    return (void*)PyFloat_FromDouble(v);
}

static inline double won_py_to_f64(void* obj, double fallback) {
    if (!Py_IsInitialized() || !obj) return fallback;
    double v = PyFloat_AsDouble((PyObject*)obj);
    if (v == -1.0 && PyErr_Occurred()) {
        PyErr_Clear();
        return fallback;
    }
    return v;
}

static inline void* won_py_from_str(const uint8_t* s, uint64_t len) {
    if (!Py_IsInitialized()) return NULL;
    return (void*)PyUnicode_FromStringAndSize((const char*)s, (Py_ssize_t)len);
}

static inline void won_py_decref(void* obj) {
    if (Py_IsInitialized() && obj) {
        Py_DecRef((PyObject*)obj);
    }
}

static inline int32_t won_py_set_main_obj(const uint8_t* name, uint64_t name_len, void* obj) {
    if (!Py_IsInitialized() || !obj) return -1;
    PyObject* main_mod = PyImport_AddModule("__main__");
    if (!main_mod) return -1;
    PyObject* globals = PyModule_GetDict(main_mod);
    if (!globals) return -1;
    char* cname = won_py_dup_cstr(name, name_len);
    if (!cname) return -1;
    int rc = PyDict_SetItemString(globals, cname, (PyObject*)obj);
    free(cname);
    return (int32_t)rc;
}

static inline int64_t won_py_eval_i64(const uint8_t* expr, uint64_t expr_len, int64_t fallback) {
    if (!Py_IsInitialized()) return fallback;
    PyObject* main_mod = PyImport_AddModule("__main__");
    if (!main_mod) return fallback;
    PyObject* globals = PyModule_GetDict(main_mod);
    if (!globals) return fallback;
    char* cexpr = won_py_dup_cstr(expr, expr_len);
    if (!cexpr) return fallback;
    PyObject* res = PyRun_String(cexpr, Py_eval_input, globals, globals);
    free(cexpr);
    if (!res) {
        PyErr_Clear();
        return fallback;
    }
    int64_t out = won_py_to_i64((void*)res, fallback);
    Py_DecRef(res);
    return out;
}

static inline double won_py_eval_f64(const uint8_t* expr, uint64_t expr_len, double fallback) {
    if (!Py_IsInitialized()) return fallback;
    PyObject* main_mod = PyImport_AddModule("__main__");
    if (!main_mod) return fallback;
    PyObject* globals = PyModule_GetDict(main_mod);
    if (!globals) return fallback;
    char* cexpr = won_py_dup_cstr(expr, expr_len);
    if (!cexpr) return fallback;
    PyObject* res = PyRun_String(cexpr, Py_eval_input, globals, globals);
    free(cexpr);
    if (!res) {
        PyErr_Clear();
        return fallback;
    }
    double out = won_py_to_f64((void*)res, fallback);
    Py_DecRef(res);
    return out;
}

static inline int32_t won_py_bind_i64_buffer_zerocopy(
    const uint8_t* name, uint64_t name_len,
    int64_t* data, uint64_t elem_count, int32_t writable
) {
    if (!Py_IsInitialized() || !data) return -1;
    if (elem_count > (uint64_t)(PTRDIFF_MAX / sizeof(int64_t))) return -1;
    PyGILState_STATE gstate = PyGILState_Ensure();
    Py_ssize_t nbytes = (Py_ssize_t)(elem_count * sizeof(int64_t));
    int flags = writable ? PyBUF_WRITE : PyBUF_READ;
    PyObject* mv = PyMemoryView_FromMemory((char*)data, nbytes, flags);
    if (!mv) {
        PyErr_Clear();
        PyGILState_Release(gstate);
        return -1;
    }
    int32_t rc = won_py_set_main_obj(name, name_len, (void*)mv);
    Py_DecRef(mv);
    PyGILState_Release(gstate);
    return rc;
}

static inline int32_t won_py_bind_f64_buffer_zerocopy(
    const uint8_t* name, uint64_t name_len,
    double* data, uint64_t elem_count, int32_t writable
) {
    if (!Py_IsInitialized() || !data) return -1;
    if (elem_count > (uint64_t)(PTRDIFF_MAX / sizeof(double))) return -1;
    PyGILState_STATE gstate = PyGILState_Ensure();
    Py_ssize_t nbytes = (Py_ssize_t)(elem_count * sizeof(double));
    int flags = writable ? PyBUF_WRITE : PyBUF_READ;
    PyObject* mv = PyMemoryView_FromMemory((char*)data, nbytes, flags);
    if (!mv) {
        PyErr_Clear();
        PyGILState_Release(gstate);
        return -1;
    }
    int32_t rc = won_py_set_main_obj(name, name_len, (void*)mv);
    Py_DecRef(mv);
    PyGILState_Release(gstate);
    return rc;
}

static inline int32_t won_py_has_module(const uint8_t* name, uint64_t name_len) {
    if (!Py_IsInitialized()) return 0;
    char* cname = won_py_dup_cstr(name, name_len);
    if (!cname) return 0;
    PyObject* mod = PyImport_ImportModule(cname);
    free(cname);
    if (!mod) {
        PyErr_Clear();
        return 0;
    }
    Py_DecRef(mod);
    return 1;
}

#else

/* 同进程动态符号绑定表 (Zero-IPC CPython C-API) */
typedef struct {
    void* handle;
    void (*Py_InitializeEx)(int);
    int (*Py_IsInitialized)(void);
    int (*Py_FinalizeEx)(void);
    int (*PyRun_SimpleString)(const char*);
    void* (*PyRun_String)(const char*, int, void*, void*);
    void* (*PyLong_FromLongLong)(long long);
    long long (*PyLong_AsLongLong)(void*);
    void* (*PyFloat_FromDouble)(double);
    double (*PyFloat_AsDouble)(void*);
    void* (*PyUnicode_FromStringAndSize)(const char*, intptr_t);
    void (*Py_DecRef)(void*);
    void* (*PyImport_AddModule)(const char*);
    void* (*PyImport_ImportModule)(const char*);
    void* (*PyModule_GetDict)(void*);
    int (*PyDict_SetItemString)(void*, const char*, void*);
    void* (*PyMemoryView_FromMemory)(char*, intptr_t, int);
    void* (*PyErr_Occurred)(void);
    void (*PyErr_Clear)(void);
} won_py_api_t;

static inline won_py_api_t* won_py_api_state(void) {
    static won_py_api_t api;
    return &api;
}

static inline int won_py_load_sym(void* handle, const char* sym_name, void* fn_ptr_out) {
    void* sym = dlsym(handle, sym_name);
    if (!sym) return -1;
    memcpy(fn_ptr_out, &sym, sizeof(void*));
    return 0;
}

static inline int32_t won_py_mode_code(void) {
    return 0;
}

static inline int32_t won_py_ensure_loaded(void) {
    won_py_api_t* api = won_py_api_state();
    if (api->handle != NULL) {
        return 0;
    }

    void* h = NULL;
    const char* env_path = getenv("WON_LIBPYTHON");
    if (env_path && env_path[0] != '\0') {
        h = dlopen(env_path, RTLD_NOW | RTLD_GLOBAL);
    }

#ifdef __APPLE__
    static const char* const candidates[] = {
        "@rpath/Python3.framework/Python3",
        "/Library/Developer/CommandLineTools/Library/Frameworks/Python3.framework/Python3",
        "/opt/homebrew/Frameworks/Python.framework/Python",
        "/usr/local/Frameworks/Python.framework/Python",
        "libpython3.13.dylib",
        "libpython3.12.dylib",
        "libpython3.11.dylib",
        "libpython3.10.dylib",
        "libpython3.9.dylib",
        "libpython3.dylib",
        NULL
    };
#else
    static const char* const candidates[] = {
        "libpython3.13.so",
        "libpython3.12.so",
        "libpython3.11.so",
        "libpython3.10.so",
        "libpython3.so",
        "libpython3.12.so.1.0",
        "libpython3.11.so.1.0",
        NULL
    };
#endif

    for (size_t i = 0; !h && candidates[i] != NULL; ++i) {
        h = dlopen(candidates[i], RTLD_NOW | RTLD_GLOBAL);
    }
    if (!h) {
        return -1;
    }

    if (won_py_load_sym(h, "Py_InitializeEx", &api->Py_InitializeEx) != 0 ||
        won_py_load_sym(h, "Py_IsInitialized", &api->Py_IsInitialized) != 0 ||
        won_py_load_sym(h, "Py_FinalizeEx", &api->Py_FinalizeEx) != 0 ||
        won_py_load_sym(h, "PyRun_SimpleString", &api->PyRun_SimpleString) != 0 ||
        won_py_load_sym(h, "PyRun_String", &api->PyRun_String) != 0 ||
        won_py_load_sym(h, "PyLong_FromLongLong", &api->PyLong_FromLongLong) != 0 ||
        won_py_load_sym(h, "PyLong_AsLongLong", &api->PyLong_AsLongLong) != 0 ||
        won_py_load_sym(h, "PyFloat_FromDouble", &api->PyFloat_FromDouble) != 0 ||
        won_py_load_sym(h, "PyFloat_AsDouble", &api->PyFloat_AsDouble) != 0 ||
        won_py_load_sym(h, "PyUnicode_FromStringAndSize", &api->PyUnicode_FromStringAndSize) != 0 ||
        won_py_load_sym(h, "Py_DecRef", &api->Py_DecRef) != 0 ||
        won_py_load_sym(h, "PyImport_AddModule", &api->PyImport_AddModule) != 0 ||
        won_py_load_sym(h, "PyImport_ImportModule", &api->PyImport_ImportModule) != 0 ||
        won_py_load_sym(h, "PyModule_GetDict", &api->PyModule_GetDict) != 0 ||
        won_py_load_sym(h, "PyDict_SetItemString", &api->PyDict_SetItemString) != 0 ||
        won_py_load_sym(h, "PyMemoryView_FromMemory", &api->PyMemoryView_FromMemory) != 0 ||
        won_py_load_sym(h, "PyErr_Occurred", &api->PyErr_Occurred) != 0 ||
        won_py_load_sym(h, "PyErr_Clear", &api->PyErr_Clear) != 0) {
        dlclose(h);
        memset(api, 0, sizeof(*api));
        return -2;
    }

    api->handle = h;
    return 0;
}

static inline int32_t won_py_init(void) {
    if (won_py_ensure_loaded() != 0) {
        return -1;
    }
    won_py_api_t* api = won_py_api_state();
    if (!api->Py_IsInitialized()) {
        api->Py_InitializeEx(0);
    }
    return api->Py_IsInitialized() ? 0 : -1;
}

static inline int32_t won_py_is_initialized(void) {
    won_py_api_t* api = won_py_api_state();
    if (!api->handle || !api->Py_IsInitialized) return 0;
    return api->Py_IsInitialized() ? 1 : 0;
}

static inline int32_t won_py_finalize(void) {
    won_py_api_t* api = won_py_api_state();
    if (!api->handle || !api->Py_IsInitialized || !api->Py_IsInitialized()) {
        return 0;
    }
    return (int32_t)api->Py_FinalizeEx();
}

static inline int32_t won_py_run_simple(const uint8_t* code, uint64_t code_len) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return -1;
    char* cstr = won_py_dup_cstr(code, code_len);
    if (!cstr) return -1;
    int rc = api->PyRun_SimpleString(cstr);
    free(cstr);
    return (int32_t)rc;
}

static inline void* won_py_from_i64(int64_t v) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return NULL;
    return api->PyLong_FromLongLong((long long)v);
}

static inline int64_t won_py_to_i64(void* obj, int64_t fallback) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized() || !obj) return fallback;
    long long v = api->PyLong_AsLongLong(obj);
    if (v == -1 && api->PyErr_Occurred()) {
        api->PyErr_Clear();
        return fallback;
    }
    return (int64_t)v;
}

static inline void* won_py_from_f64(double v) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return NULL;
    return api->PyFloat_FromDouble(v);
}

static inline double won_py_to_f64(void* obj, double fallback) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized() || !obj) return fallback;
    double v = api->PyFloat_AsDouble(obj);
    if (v == -1.0 && api->PyErr_Occurred()) {
        api->PyErr_Clear();
        return fallback;
    }
    return v;
}

static inline void* won_py_from_str(const uint8_t* s, uint64_t len) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return NULL;
    return api->PyUnicode_FromStringAndSize((const char*)s, (intptr_t)len);
}

static inline void won_py_decref(void* obj) {
    won_py_api_t* api = won_py_api_state();
    if (won_py_is_initialized() && obj) {
        api->Py_DecRef(obj);
    }
}

static inline int32_t won_py_set_main_obj(const uint8_t* name, uint64_t name_len, void* obj) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized() || !obj) return -1;
    void* main_mod = api->PyImport_AddModule("__main__");
    if (!main_mod) return -1;
    void* globals = api->PyModule_GetDict(main_mod);
    if (!globals) return -1;
    char* cname = won_py_dup_cstr(name, name_len);
    if (!cname) return -1;
    int rc = api->PyDict_SetItemString(globals, cname, obj);
    free(cname);
    return (int32_t)rc;
}

static inline int64_t won_py_eval_i64(const uint8_t* expr, uint64_t expr_len, int64_t fallback) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return fallback;
    void* main_mod = api->PyImport_AddModule("__main__");
    if (!main_mod) return fallback;
    void* globals = api->PyModule_GetDict(main_mod);
    if (!globals) return fallback;
    char* cexpr = won_py_dup_cstr(expr, expr_len);
    if (!cexpr) return fallback;
    void* res = api->PyRun_String(cexpr, WON_PY_EVAL_INPUT, globals, globals);
    free(cexpr);
    if (!res) {
        api->PyErr_Clear();
        return fallback;
    }
    int64_t out = won_py_to_i64(res, fallback);
    api->Py_DecRef(res);
    return out;
}

static inline double won_py_eval_f64(const uint8_t* expr, uint64_t expr_len, double fallback) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return fallback;
    void* main_mod = api->PyImport_AddModule("__main__");
    if (!main_mod) return fallback;
    void* globals = api->PyModule_GetDict(main_mod);
    if (!globals) return fallback;
    char* cexpr = won_py_dup_cstr(expr, expr_len);
    if (!cexpr) return fallback;
    void* res = api->PyRun_String(cexpr, WON_PY_EVAL_INPUT, globals, globals);
    free(cexpr);
    if (!res) {
        api->PyErr_Clear();
        return fallback;
    }
    double out = won_py_to_f64(res, fallback);
    api->Py_DecRef(res);
    return out;
}

static inline int32_t won_py_bind_i64_buffer_zerocopy(
    const uint8_t* name, uint64_t name_len,
    int64_t* data, uint64_t elem_count, int32_t writable
) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized() || !data) return -1;
    if (elem_count > (uint64_t)(PTRDIFF_MAX / sizeof(int64_t))) return -1;
    intptr_t nbytes = (intptr_t)(elem_count * sizeof(int64_t));
    int flags = writable ? WON_PY_BUF_WRITE : WON_PY_BUF_READ;
    void* mv = api->PyMemoryView_FromMemory((char*)data, nbytes, flags);
    if (!mv) {
        api->PyErr_Clear();
        return -1;
    }
    int32_t rc = won_py_set_main_obj(name, name_len, mv);
    api->Py_DecRef(mv);
    return rc;
}

static inline int32_t won_py_bind_f64_buffer_zerocopy(
    const uint8_t* name, uint64_t name_len,
    double* data, uint64_t elem_count, int32_t writable
) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized() || !data) return -1;
    if (elem_count > (uint64_t)(PTRDIFF_MAX / sizeof(double))) return -1;
    intptr_t nbytes = (intptr_t)(elem_count * sizeof(double));
    int flags = writable ? WON_PY_BUF_WRITE : WON_PY_BUF_READ;
    void* mv = api->PyMemoryView_FromMemory((char*)data, nbytes, flags);
    if (!mv) {
        api->PyErr_Clear();
        return -1;
    }
    int32_t rc = won_py_set_main_obj(name, name_len, mv);
    api->Py_DecRef(mv);
    return rc;
}

static inline int32_t won_py_has_module(const uint8_t* name, uint64_t name_len) {
    won_py_api_t* api = won_py_api_state();
    if (!won_py_is_initialized()) return 0;
    char* cname = won_py_dup_cstr(name, name_len);
    if (!cname) return 0;
    void* mod = api->PyImport_ImportModule(cname);
    free(cname);
    if (!mod) {
        api->PyErr_Clear();
        return 0;
    }
    api->Py_DecRef(mod);
    return 1;
}

#endif /* WON_EMBED_PYTHON_DIRECT */

#endif /* WON_PY_RT_H */
