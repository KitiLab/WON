use std::time::Instant;

fn fib(n: i64) -> i64 {
    if n <= 1 { return n; }
    fib(n - 1) + fib(n - 2)
}

fn fnv1a_5m() -> u64 {
    let mut h: u64 = 14695981039346656037;
    for i in 0u64..5_000_000 {
        h ^= i & 255;
        h = h.wrapping_mul(1099511628211);
    }
    h
}

fn array_sum_2m() -> i64 {
    let mut a: Vec<i64> = Vec::with_capacity(2_000_000);
    for i in 0i64..2_000_000 { a.push(i); }
    a.iter().copied().sum()
}

fn main() {
    let t0 = Instant::now();
    let f = fib(30);
    let d1 = t0.elapsed().as_micros();
    let t1 = Instant::now();
    let h = fnv1a_5m();
    let d2 = t1.elapsed().as_micros();
    let t2 = Instant::now();
    let s = array_sum_2m();
    let d3 = t2.elapsed().as_micros();
    assert!(f == 832040 && s == 1999999000000);
    println!("fib_us={} fnv_us={} arr_us={} fib={} fnv={} arr={}", d1, d2, d3, f, h, s);
}
