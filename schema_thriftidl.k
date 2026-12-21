namespace schema_thriftidl;

import std;
import .internal.schema_thriftidl_core;

struct ThriftField {
    fid:      i64      = 0,
    required: bool     = false,
    ftype:    u8[..15] = "",
    name:     u8[..23] = "",
}

struct ThriftStruct {
    name:   u8[..23]        = "",
    fields: ThriftField[16] = [ThriftField { .. }; 16],
    count:  i64             = 0,
}

inline fn thriftidl_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "syntax_error"; }
    if rc == 2 { return "invalid_field_id"; }
    if rc == 3 { return "duplicate_field_id"; }
    return "unknown_thrift_type";
}

fn parse_service(idl: const u8[:], out: ThriftStruct&) -> i64 {
    var next = ThriftStruct { .. };
    var in_s = false;
    var closed = false;
    for raw in split(idl, '\n') {
        let line = trim(raw);
        if line.len == 0 || starts_with(line, "//") { continue; }
        if !in_s {
            if !schema_thriftidl_core::_k_sw(line, "struct ") || !schema_thriftidl_core::_k_ew(line, "{") { return 1; }
            let sn = trim(schema_thriftidl_core::_k_sub(line, 7, line.len - 1));
            if sn.len == 0 || sn.len > 23 { return 1; }
            next.name = sn;
            in_s = true;
        } else if line == "}" {
            in_s = false;
            closed = true;
            break;
        } else {
            let id_s, rest, ok_c = split_once(line, ':');
            if !ok_c { return 1; }
            let fid, ok_id = schema_thriftidl_core::parse_field_id(trim(id_s));
            if !ok_id { return 2; }
            var dup_id = false;
            for i in next.count {
                if next.fields[(i) & 15].fid == fid {
                    dup_id = true;
                    break;
                }
            }
            if dup_id {
                return 3;
            }
            var r = trim(rest);
            var req = false;
            if starts_with(r, "required ") {
                req = true;
                r = trim(schema_thriftidl_core::_k_sub(r, 9, r.len));
            } else if starts_with(r, "optional ") {
                r = trim(schema_thriftidl_core::_k_sub(r, 9, r.len));
            }
            let ft, fn_raw, ok_sp = split_once(r, ' ');
            if !ok_sp { return 1; }
            if !schema_thriftidl_core::is_thrift_type(ft) { return 4; }
            let fname = trim(fn_raw);
            if fname.len == 0 || fname.len > 23 || next.count >= 16 { return 1; }
            next.fields[(next.count) & 15] = ThriftField { fid: fid, required: req, ftype: ft, name: fname };
            next.count += 1;
        }
    }
    if !closed { return 1; }
    out = next;
    return 0;
}
