#[no_mangle]
pub extern "C" fn won_rust_fnv1a64(ptr: *const u8, len: u64) -> u64 {
    if ptr.is_null() {
        return 0;
    }
    let slice = unsafe { core::slice::from_raw_parts(ptr, len as usize) };
    let mut h: u64 = 14695981039346656037;
    for &b in slice {
        h ^= b as u64;
        h = h.wrapping_mul(1099511628211);
    }
    h
}
