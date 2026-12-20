import std;
import schema_thriftidl from "..";

fn main() {
    var st = schema_thriftidl::ThriftStruct { .. };
    let idl = "struct User {\n  1: required i64 id\n  2: optional string name\n}";
    assert(schema_thriftidl::parse_service(idl, st) == 0 && st.count == 2);
    assert(st.fields[0].fid == 1 && st.fields[0].required && st.fields[1].fid == 2);

    // Duplicate field ID rejected
    let dup = "struct User {\n  1: i64 id\n  1: string name\n}";
    let rc_d = schema_thriftidl::parse_service(dup, st);
    assert(rc_d == 3 && schema_thriftidl::thriftidl_diagnostic(rc_d) == "duplicate_field_id");
    assert(schema_thriftidl::parse_service("struct S {\n  1: bogus x\n}", st) == 4);
    assert(schema_thriftidl::thriftidl_diagnostic(4) == "unknown_thrift_type");
    print("E2E OK");
}
