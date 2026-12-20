import std;
import schema_registry from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var reg = schema_registry::Registry { .. };
    assert(schema_registry::register_schema(reg, "user", "s1") == 1);
    assert(schema_registry::register_schema(reg, "user", "s2") == 2);

    var idx: i64 = 0;
    for subj_i in 3 {
        for raw_v in 0..6 {
            let ver = raw_v - 1; // -1, 0, 1, 2, 3, 4
            let subj = if subj_i == 0 { "user" } else if subj_i == 1 { "other" } else { "" };
            let expected = subj_i == 0 && ver >= 0 && ver <= 2;
            var out = schema_registry::SchemaEntry { .. };
            let rc = schema_registry::fetch_schema(reg, subj, ver, out);
            let actual = rc == 0;
            let want_v = if ver == 0 { 2 } else { ver };
            let post = if expected {
                out.version == want_v && out.fingerprint != 0
            } else {
                out.version == 0 && rc != 0
            };
            law(idx, expected, actual, post);
            idx += 1;
        }
    }
}
