#include <cstddef>
#include <cstdint>
#include <numeric>
#include <vector>

extern "C" {

int64_t won_cpp_dot_product(const int64_t *a, const int64_t *b, int64_t len) noexcept {
    if (!a || !b || len <= 0) return 0;
    int64_t acc = 0;
    for (int64_t i = 0; i < len; ++i) {
        acc += a[i] * b[i];
    }
    return acc;
}

int64_t won_cpp_weighted_sum(int64_t n) noexcept {
    if (n <= 0 || n > 10000000) return 0;
    try {
        std::vector<int64_t> v;
        v.reserve(static_cast<size_t>(n));
        for (int64_t i = 1; i <= n; ++i) v.push_back(i * i);
        return std::accumulate(v.begin(), v.end(), int64_t{0});
    } catch (...) {
        return -1;
    }
}

}
