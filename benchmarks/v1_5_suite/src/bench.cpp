#include <chrono>
#include <cstdint>
#include <iostream>
#include <vector>

static int64_t fib(int64_t n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

static uint64_t fnv1a_5m() {
    uint64_t h = 14695981039346656037ULL;
    for (uint64_t i = 0; i < 5000000ULL; i++) {
        h ^= (i & 255ULL);
        h *= 1099511628211ULL;
    }
    return h;
}

static int64_t array_sum_2m() {
    std::vector<int64_t> a;
    a.reserve(2000000);
    for (int64_t i = 0; i < 2000000; i++) a.push_back(i);
    int64_t sum = 0;
    for (int64_t v : a) sum += v;
    return sum;
}

int main() {
    using clk = std::chrono::steady_clock;
    auto t0 = clk::now();
    volatile int64_t fib_n = 30;
    int64_t f = fib(fib_n);
    auto t1 = clk::now();
    uint64_t h = fnv1a_5m();
    auto t2 = clk::now();
    int64_t s = array_sum_2m();
    auto t3 = clk::now();
    if (f != 832040 || s != 1999999000000LL) return 1;
    auto us = [](auto d) { return std::chrono::duration_cast<std::chrono::microseconds>(d).count(); };
    std::cout << "fib_us=" << us(t1 - t0) << " fnv_us=" << us(t2 - t1)
              << " arr_us=" << us(t3 - t2) << " fib=" << f << " fnv=" << h << " arr=" << s << "\n";
    return 0;
}
