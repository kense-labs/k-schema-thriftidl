namespace schema_thriftidl_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn _k_sw(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    let w = s[0..p.len];
    for i in w.len { if w[i] != p[i] { return false; } }
    return true;
}

inline fn _k_ew(s: const u8[:], p: const u8[:]) -> bool {
    if p.len > s.len { return false; }
    let w = s[s.len - p.len..s.len];
    for i in w.len { if w[i] != p[i] { return false; } }
    return true;
}
inline fn is_thrift_type(t: const u8[:]) -> bool {
    return t == "bool" || t == "i16" || t == "i32" || t == "i64" || t == "double" || t == "string" || t == "binary";
}

inline fn parse_field_id(s: const u8[:]) -> i64, bool {
    if s.len == 0 || s.len > 6 { return 0, false; }
    var acc: i64 = 0;
    for i in s.len {
        if s[i] < 48 || s[i] > 57 { return 0, false; }
        acc = acc * 10 + (s[i] as i64 - 48);
    }
    return acc, acc > 0;
}
