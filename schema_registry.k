namespace schema_registry;

import std;
import .internal.schema_registry_core;

struct SchemaEntry {
    subject:     u8[..31] = "",
    version:     i64      = 0,
    body:        u8[..63] = "",
    fingerprint: u64      = 0,
}

struct Registry {
    entries: SchemaEntry[16] = [SchemaEntry { .. }; 16],
    count:   i64             = 0,
}

fn registry_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_version"; }
    return "schema_not_found";
}

fn register_schema(reg: Registry&, subject: const u8[:], body: const u8[:]) -> i64 {
    if reg.count >= 16 || subject.len == 0 || subject.len > 31 || body.len == 0 || body.len > 63 {
        return 0;
    }
    var max_ver: i64 = 0;
    for i in reg.count {
        if reg.entries[i].subject[..] == subject && reg.entries[i].version > max_ver {
            max_ver = reg.entries[i].version;
        }
    }
    let next_ver = max_ver + 1;
    let fp = schema_registry_core::schema_fp(body);
    reg.entries[reg.count] = SchemaEntry { subject: subject, version: next_ver, body: body, fingerprint: fp };
    reg.count += 1;
    return next_ver;
}

// version == 0 fetches latest version for subject
fn fetch_schema(reg: Registry&, subject: const u8[:], version: i64, out: SchemaEntry&) -> i64 {
    out = SchemaEntry { .. };
    if version < 0 || subject.len == 0 {
        return 1;
    }
    if version == 0 {
        var best: i64 = -1;
        for i in reg.count {
            if reg.entries[i].subject[..] == subject {
                if best < 0 || reg.entries[i].version > reg.entries[best].version {
                    best = i;
                }
            }
        }
        if best < 0 {
            return 2;
        }
        out = reg.entries[best];
        return 0;
    }
    for i in reg.count {
        if reg.entries[i].subject[..] == subject && reg.entries[i].version == version {
            out = reg.entries[i];
            return 0;
        }
    }
    return 2;
}
