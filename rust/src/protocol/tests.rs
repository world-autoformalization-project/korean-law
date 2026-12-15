use super::Model;
use crate::V;
use serde_json::json;

fn swap() -> V {
    json!({
        "moduleName":"SwapExample","sourceRuleIds":["reference"],"expectedOutcome":"MUST_PASS",
        "variables":[
            {"name":"left","kind":"bool","initial":true},
            {"name":"right","kind":"bool","initial":false}],
        "terminalCondition":{"op":"or","args":[]},
        "transitions":[{"name":"Swap","guard":{"op":"and","args":[]},"updates":{
            "left":{"op":"var","name":"right"},"right":{"op":"var","name":"left"}}}],
        "invariants":[{"name":"Distinct","expr":{"op":"cmp","comparator":"#",
            "left":{"op":"var","name":"left"},"right":{"op":"var","name":"right"}}}]
    })
}

#[test]
fn one_order_and_one_pre_state_for_all_assignments() {
    let raw = swap();
    let m = Model::parse(&raw).unwrap();
    assert_eq!(m.bfs().unwrap()["states"], 2);
    let (tla, cfg) = m.project();
    assert!(tla.contains("left' = right\n    /\\ right' = left"));
    assert!(tla.contains("Swap ==\n    /\\ TRUE"));
    assert!(tla.contains("FALSE /\\ UNCHANGED vars"));
    assert!(cfg.contains("INVARIANT Distinct"));
}

#[test]
fn refuse_ignored_channels_and_unprojectable_names() {
    for path in [
        "",
        "/variables/0",
        "/terminalCondition",
        "/transitions/0",
        "/transitions/0/updates/left",
        "/invariants/0",
        "/invariants/0/expr/left",
    ] {
        let mut v = swap();
        v.pointer_mut(path).unwrap()["extra"] = json!(false);
        assert!(Model::parse(&v).is_err(), "ignored extra field at {path}");
    }
    for word in ["IF", "ELSE", "VARIABLE", "Nat", "vars", "TRUE", "ENABLED"] {
        let mut v = swap();
        v["transitions"][0]["name"] = json!(word);
        assert!(Model::parse(&v).is_err(), "{word}");
    }
    let mut v = swap();
    v["variables"][0]["min"] = json!(0);
    assert!(Model::parse(&v).is_err());
    let mut v = swap();
    v["terminalCondition"] = json!({"op":"if","cond":{"op":"const","value":true},
        "thenExpr":{"op":"const","value":true},
        "elseExpr":{"op":"const","value":false,"arg":{"op":"const","value":true}}});
    assert!(Model::parse(&v).is_err());
}

#[test]
fn align_tlc_integer_literals_domains_and_reachable_arithmetic() {
    let mut v = swap();
    v["variables"].as_array_mut().unwrap().push(
        json!({"name":"limit","kind":"intRange","min":i32::MIN,"max":i32::MAX,"initial":i32::MIN}),
    );
    let m = Model::parse(&v).unwrap();
    assert_eq!(m.bfs().unwrap()["states"], 2);
    assert!(m.project().0.contains("limit = (-2147483647 - 1)"));
    v["variables"][2]["min"] = json!(0);
    assert!(Model::parse(&v).is_err());
    v["variables"][2]["initial"] = json!(i32::MAX);
    v["transitions"][0]["updates"]["limit"] = json!({"op":"add",
        "left":{"op":"var","name":"limit"},"right":{"op":"const","value":1}});
    assert!(Model::parse(&v)
        .unwrap()
        .bfs()
        .unwrap_err()
        .to_string()
        .contains("overflow"));
    v["variables"][2]["max"] = json!(2147483648_i64);
    assert!(Model::parse(&v).is_err());
}

#[test]
fn stuttering_is_allowed_but_does_not_hide_reachable_violations() {
    let mut v = swap();
    v["expectedOutcome"] = json!("MUST_VIOLATE_INVARIANT");
    v["expectedViolatedInvariant"] = json!("Distinct");
    v["terminalCondition"] = json!({"op":"const","value":true});
    v["transitions"][0]["updates"]["left"] = json!({"op":"const","value":true});
    let m = Model::parse(&v).unwrap();
    let out = m.bfs().unwrap();
    assert_eq!(out["counterexample"], json!(["Swap"]));
    assert_eq!(out["states"], 2);
    assert!(m.project().0.contains("TRUE /\\ UNCHANGED vars"));
}
