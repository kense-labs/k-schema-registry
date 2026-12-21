namespace schema_registry_core;

import std;

inline fn schema_fp(body: const u8[:]) -> u64 {
    var h: u64 = 14695981039346656037;
    for i in body.len {
        h ^= body[i];
        h *= 1099511628211;
    }
    return if h == 0 { 1 } else { h };
}
