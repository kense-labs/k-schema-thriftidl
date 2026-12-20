import std;
import schema_thriftidl from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for id1_ok in 2 {
        for dup in 2 {
            for type_ok in 2 {
                for closed in 2 {
                    var s = str("struct S {\n  ");
                    s.append(if id1_ok == 1 { "1" } else { "0" });
                    s.append(": required ");
                    s.append(if type_ok == 1 { "i64" } else { "float128" });
                    s.append(" a\n  ");
                    s.append(if dup == 1 { "1" } else { "2" });
                    s.append(": optional string b\n");
                    if closed == 1 { s.append("}"); }
                    let expected = id1_ok == 1 && dup == 0 && type_ok == 1 && closed == 1;
                    var st = schema_thriftidl::ThriftStruct { .. };
                    let rc = schema_thriftidl::parse_service(s[..], st);
                    let actual = rc == 0;
                    let post = if expected { st.count == 2 && st.fields[0].fid == 1 && st.fields[1].fid == 2 } else { st.count == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
