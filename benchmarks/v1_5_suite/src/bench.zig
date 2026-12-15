const std = @import("std");

fn fib(n: i64) i64 {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

fn fnv1a5m() u64 {
    var h: u64 = 14695981039346656037;
    var i: u64 = 0;
    while (i < 5_000_000) : (i += 1) {
        h ^= (i & 255);
        h *%= 1099511628211;
    }
    return h;
}

fn hashmap100k(alloc: std.mem.Allocator) !i64 {
    var m = std.AutoHashMap(i64, i64).init(alloc);
    defer m.deinit();
    var i: i64 = 0;
    while (i < 100_000) : (i += 1) try m.put(i, i * 3 + 1);
    var total: i64 = 0;
    i = 0;
    while (i < 100_000) : (i += 1) total += m.get(i) orelse 0;
    return total;
}

pub fn main() !void {
    const alloc = std.heap.c_allocator;
    const t0 = std.time.nanoTimestamp();
    const f = fib(30);
    const t1 = std.time.nanoTimestamp();
    const h = fnv1a5m();
    const t2 = std.time.nanoTimestamp();
    var arr = std.ArrayList(i64).init(alloc);
    defer arr.deinit();
    var i: i64 = 0;
    while (i < 2_000_000) : (i += 1) try arr.append(i);
    var sum: i64 = 0;
    for (arr.items) |v| sum += v;
    const t3 = std.time.nanoTimestamp();
    const hm = try hashmap100k(alloc);
    const t4 = std.time.nanoTimestamp();
    if (f != 832040 or sum != 1999999000000 or hm != 14999950000) return error.ChecksumMismatch;
    const out = std.io.getStdOut().writer();
    try out.print("fib_us={d} fnv_us={d} arr_us={d} map_us={d} fib={d} fnv={d} arr={d} map={d}\n", .{
        @divTrunc(t1 - t0, 1000), @divTrunc(t2 - t1, 1000), @divTrunc(t3 - t2, 1000), @divTrunc(t4 - t3, 1000), f, h, sum, hm,
    });
}
