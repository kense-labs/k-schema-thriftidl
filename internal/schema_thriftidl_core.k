namespace schema_thriftidl_core;

import std;

fn is_thrift_type(t: const u8[:]) -> bool {
    return t == "bool" || t == "i16" || t == "i32" || t == "i64" || t == "double" || t == "string" || t == "binary";
}

fn parse_field_id(s: const u8[:]) -> i64, bool {
    if s.len == 0 || s.len > 6 { return 0, false; }
    var acc: i64 = 0;
    for i in s.len {
        if s[i] < 48 || s[i] > 57 { return 0, false; }
        acc = acc * 10 + (s[i] as i64 - 48);
    }
    return acc, acc > 0;
}
