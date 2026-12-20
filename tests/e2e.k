import std;
import schema_registry from "..";

fn main() {
    var reg = schema_registry::Registry { .. };
    assert(schema_registry::register_schema(reg, "orders-value", "{v1}") == 1);
    assert(schema_registry::register_schema(reg, "orders-value", "{v2}") == 2);

    var e = schema_registry::SchemaEntry { .. };
    assert(schema_registry::fetch_schema(reg, "orders-value", 1, e) == 0 && e.body[..] == "{v1}");
    assert(schema_registry::fetch_schema(reg, "orders-value", 0, e) == 0 && e.version == 2 && e.body[..] == "{v2}");

    let rc_m = schema_registry::fetch_schema(reg, "orders-value", 3, e);
    assert(rc_m == 2 && schema_registry::registry_diagnostic(rc_m) == "schema_not_found");
    assert(schema_registry::register_schema(reg, "", "{bad}") == 0);
    assert(schema_registry::fetch_schema(reg, "orders-value", -1, e) == 1);
    assert(schema_registry::fetch_schema(reg, "missing-subject", 0, e) == 2);
    print("E2E OK");
}
