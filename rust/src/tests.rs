use super::*;

fn registry() -> V {
    let mut kernel = Command::new(format!(
        "../lean/.lake/build/bin/lexkernel{}",
        std::env::consts::EXE_SUFFIX
    ));
    let output = kernel.arg("export").output().unwrap();
    assert!(output.status.success());
    strict_json::parse(std::str::from_utf8(&output.stdout).unwrap()).unwrap()
}

#[test]
fn chief_justice_title_does_not_admit_citations() {
    let mut ir = registry();
    ir["modules"][0]["title"] = json!("대법원장이 지명하는 자");
    audit::validate(&ir).unwrap();
    for title in [
        "대법원 결정",
        "대법원장이 언급한 판례",
        "대법원장 2020다12345",
        "2025헌라1",
    ] {
        ir["modules"][0]["title"] = json!(title);
        assert!(audit::validate(&ir).is_err());
    }
}

#[test]
fn aggregate_entitlements_reference_exported_rules() {
    let original = registry();
    let i = original["modules"]
        .as_array()
        .unwrap()
        .iter()
        .position(|m| !m["aggregateCaps"].as_array().unwrap().is_empty())
        .unwrap();
    let mut independent = original.clone();
    independent["modules"][i]["aggregateCaps"][0]["entitlementId"] = V::Null;
    audit::validate(&independent).unwrap();
    for value in [json!("missing"), json!(" "), json!(false)] {
        let mut ir = original.clone();
        ir["modules"][i]["aggregateCaps"][0]["entitlementId"] = value;
        assert!(audit::validate(&ir).is_err());
    }
    let mut ir = original;
    ir["modules"][i]["aggregateCaps"][0]
        .as_object_mut()
        .unwrap()
        .remove("entitlementId");
    assert!(audit::validate(&ir).is_err());
}

#[test]
fn wrong_tier_or_authorization_is_rejected() {
    let mut ir = registry();
    audit::validate(&ir).unwrap();
    let decree = ir["modules"]
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|m| m["path"].as_str().unwrap().starts_with("decrees/"))
        .unwrap();
    decree["rules"][0]["delegation"]["subject"] = json!("unrelated");
    assert!(audit::validate(&ir).is_err());
    let mut ir = registry();
    ir["modules"][0]["rules"][0]["rank"] = json!("constitution");
    assert!(audit::validate(&ir).is_err());
}

#[test]
fn rejects_unresolved_oppositions() {
    let mut ir = registry();
    for m in ir["modules"].as_array_mut().unwrap() {
        for r in m["rules"].as_array_mut().unwrap() {
            r["overrides"] = json!([]);
        }
    }
    assert!(audit::validate(&ir)
        .unwrap_err()
        .to_string()
        .contains("conflict"));
}

#[test]
fn rejects_unreviewed_changes_to_source_or_ast() {
    let ir = registry();
    let m = &ir["modules"][0];
    let mut src = read(&format!(
        "../src/laws/{}/source_texts.json",
        m["path"].as_str().unwrap()
    ))
    .unwrap();
    let mut links = read("../tests/trace.json").unwrap();
    audit::report(m, &src, &links).unwrap();
    let original = src[0].clone();
    src[0]["verbatimText"] = json!("modified");
    assert!(audit::report(m, &src, &links).is_err());
    src[0] = original;
    let id = m["rules"][0]["id"].as_str().unwrap();
    links[id][0]["expected"] = json!("modified");
    assert!(audit::report(m, &src, &links).is_err());
    links[id] = json!([]);
    assert!(audit::report(m, &src, &links).is_err());
}

#[test]
fn review_boundaries_come_from_rule_identity_even_when_prose_contains_headings() {
    let mut ir = registry();
    let m = &mut ir["modules"][0];
    let mut sources = read(&format!(
        "../src/laws/{}/source_texts.json",
        m["path"].as_str().unwrap()
    ))
    .unwrap();
    let links = read("../tests/trace.json").unwrap();
    let id = m["rules"][0]["source"].clone();
    let source = sources
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|s| s["id"] == id)
        .unwrap();
    let body = format!(
        "{}\n## Other · heading\nMore text",
        source["verbatimText"].as_str().unwrap()
    );
    let hash = digest::digest(&body);
    source["verbatimText"] = json!(body);
    source["verbatimHash"] = json!(hash);
    for rule in m["rules"].as_array_mut().unwrap() {
        if rule["source"] == id {
            rule["sha256"] = json!(hash);
        }
    }
    let registry = audit::validate(&ir).unwrap();
    assert!(std::ptr::eq(registry.raw(), &ir));
    let module = &registry.modules()[0];
    assert!(std::ptr::eq(module.raw(), &ir["modules"][0]));
    let checked = module.report(&sources, &links).unwrap();
    let (first, sheet) = checked.reviews().next().unwrap();
    let rule = &module.rules()[0];
    assert!(std::ptr::eq(first.rule, rule.raw()));
    assert!(std::ptr::eq(rule.raw(), &ir["modules"][0]["rules"][0]));
    for label in rule.labels() {
        assert!(sheet.contains(&format!("- 도출 {label}\n")));
    }
    let original = first.render(None);
    assert!(sheet.contains(&original));
    assert!(sheet.contains("법령 "));
    assert!(original.contains("## Other · heading\nMore text"));
    assert!(original.contains("대조 항목"));
    assert_eq!(first.source["id"], id);
    assert_eq!(first.rule["id"], first.id);
    let labeled = checked.render(&std::collections::BTreeMap::from([(
        first.id.to_owned(),
        "재검토",
    )]));
    assert!(labeled.contains(&first.render(Some("재검토"))));
    assert_eq!(original, first.render(None));
}

#[test]
fn edition_policies_are_visible_and_traceable() {
    let mut ir = registry();
    let module = ir["modules"]
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|m| {
            array(&m["rules"])
                .unwrap()
                .iter()
                .any(|r| r.get("transition").is_some())
        })
        .unwrap();
    let i = array(&module["rules"])
        .unwrap()
        .iter()
        .position(|r| r.get("transition").is_some())
        .unwrap();
    let id = text(&module["rules"][i]["id"]).unwrap().to_owned();
    let source = read(&format!(
        "../src/laws/{}/source_texts.json",
        text(&module["path"]).unwrap()
    ))
    .unwrap();
    let mut links = read("../tests/trace.json").unwrap();
    let phrase = links[&id][0]["phrase"].clone();
    let fields = [
        (
            "closedHistory",
            json!(true),
            "이 규칙에 따른 도출 경로가 없다고 명시함",
        ),
        (
            "terminatesState",
            json!(true),
            "전이 방향은 기존 상태의 종료",
        ),
        ("transitionExpiry", json!("survives"), "존속 (survives)"),
    ];
    for (key, value, _) in &fields {
        module["rules"][i][*key] = value.clone();
    }
    let report = audit::report(module, &source, &links)
        .unwrap()
        .render(&Default::default());
    for (key, value, label) in &fields {
        assert!(report.contains(label));
        module["rules"][i][*key] = json!("typo");
        assert!(audit::report(module, &source, &links).is_err());
        module["rules"][i][*key] = value.clone();
    }
    for (policy, label) in [
        ("terminates", "종료 (terminates)"),
        ("unresolved", "존속 여부 미정 (unresolved)"),
    ] {
        module["rules"][i]["transitionExpiry"] = json!(policy);
        assert!(audit::report(module, &source, &links)
            .unwrap()
            .render(&Default::default())
            .contains(label));
    }
    module["rules"][i]["transitionExpiry"] = json!("survives");
    for (key, value, _) in fields {
        links[&id].as_array_mut().unwrap().push(json!({
            "phrase":phrase, "path":format!("/{key}"), "expected":value
        }));
        audit::report(module, &source, &links).unwrap();
        let changed = if value.is_boolean() {
            json!(false)
        } else {
            json!("terminates")
        };
        module["rules"][i][key] = changed;
        assert!(audit::report(module, &source, &links).is_err());
        module["rules"][i][key] = value;
    }
}

#[test]
fn bfs_does_not_accept_arbitrary_failure_as_counterexample() {
    let mut models = read("../tla/protocols.json").unwrap();
    let p = models
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|p| p["expectedOutcome"] == "MUST_VIOLATE_INVARIANT")
        .unwrap();
    assert!(protocol::Model::parse(p).and_then(|m| m.bfs()).is_ok());
    let expected = p["expectedViolatedInvariant"].clone();
    p["expectedViolatedInvariant"] = json!("WrongInvariant");
    assert!(protocol::Model::parse(p).and_then(|m| m.bfs()).is_err());
    p["expectedViolatedInvariant"] = expected;
    p["transitions"] = json!([]);
    p["terminalCondition"] = json!({"op":"const","value":false});
    assert!(protocol::Model::parse(p)
        .and_then(|m| m.bfs())
        .unwrap_err()
        .to_string()
        .contains("deadlock"));
}

#[test]
fn rejects_dangling_edges_and_forged_hierarchy() {
    let original = registry();
    for (key, value) in [
        ("level", V::Null),
        ("level", json!(6)),
        ("anchor", json!(" ")),
        ("conflicts", json!(["missing"])),
        ("derivedFrom", json!("missing")),
        (
            "pre",
            json!({"op":"judgment","args":[{"op":"normValid","args":["missing"]}]}),
        ),
    ] {
        let mut ir = original.clone();
        ir["modules"][0]["rules"][0][key] = value;
        assert!(audit::validate(&ir).is_err(), "{key}");
    }
    let mut ir = original.clone();
    let m = ir["modules"]
        .as_array_mut()
        .unwrap()
        .iter_mut()
        .find(|m| !m["tables"].as_array().unwrap().is_empty())
        .unwrap();
    m["tables"][0]["rows"][0]["values"] = json!({});
    assert!(audit::validate(&ir).is_err());
}

#[test]
fn relocking_a_source_does_not_approve_it() {
    let ir = registry();
    let links = read("../tests/trace.json").unwrap();
    for m in array(&ir["modules"]).unwrap() {
        let records = read(&format!(
            "../src/laws/{}/source_texts.json",
            text(&m["path"]).unwrap()
        ))
        .unwrap();
        audit::report(m, &records, &links).unwrap();
        for (key, value) in [
            ("statuteTitle", json!("unrelated")),
            ("effectiveTo", json!("2025-02-29")),
            ("extra", json!("unexpected")),
        ] {
            let mut altered = records.clone();
            altered[0][key] = value;
            assert!(audit::report(m, &altered, &links).is_err(), "{key}");
        }
        let mut altered = records.clone();
        altered[0]["verbatimText"] = json!("modified");
        altered[0]["verbatimHash"] = json!(digest::digest("modified"));
        assert!(audit::report(m, &altered, &links).is_err());
        let mut trivial = links.clone();
        let id = text(&m["rules"][0]["id"]).unwrap();
        trivial[id][0]["path"] = json!("/id");
        trivial[id][0]["expected"] = json!(id);
        assert!(audit::report(m, &records, &trivial).is_err());
    }
}

#[test]
fn protocol_checks_even_unreachable_updates_and_short_circuits() {
    let models = read("../tla/protocols.json").unwrap();
    for p in array(&models).unwrap() {
        let checked = protocol::Model::parse(p).unwrap();
        checked.bfs().unwrap();
        let _ = checked.project();
    }
    let pass = array(&models)
        .unwrap()
        .iter()
        .find(|p| p["expectedOutcome"] == "MUST_PASS")
        .unwrap();
    let mut unknown = pass.clone();
    unknown["expectedOutcome"] = json!("TYPO");
    let mut empty = pass.clone();
    empty["invariants"] = json!([]);
    let mut shadow = pass.clone();
    shadow["variables"][0]["name"] = json!("Spec");
    let mut hidden = pass.clone();
    hidden["transitions"].as_array_mut().unwrap().push(json!({"name":"Never","guard":{"op":"const","value":false},"updates":{"ghost":{"op":"const","value":true}}}));
    let mut short = pass.clone();
    short["invariants"][0]["expr"] =
        json!({"op":"or","args":[{"op":"const","value":true},{"op":"var","name":"absent"}]});
    for invalid in [unknown, empty, shadow, hidden, short] {
        assert!(protocol::Model::parse(&invalid).is_err());
    }
}

#[test]
fn source_normalization_preserves_internal_whitespace() {
    assert_eq!(
        digest::digest("\r\nabc\r\nxyz "),
        digest::digest("abc\nxyz")
    );
    assert_ne!(digest::digest("a b"), digest::digest("ab"));
}

#[test]
fn rejected_evidence_is_never_annotated() {
    let req = json!({"facts":{},"slotInputs":{"x":{"sourceTier":"judicial","kind":"proved","std":"highProbability"}}});
    // A port rejection must never be reinterpreted as permission to
    // consider proposals or annotate evidence, even in exploratory mode.
    let rejected = json!({"error":"unsupported evidence field: sourceTier"});
    let mut calls = 0;
    let out = interpretive::evaluate(req.clone(), Mode::Exploratory, &mut |case| {
        calls += 1;
        assert_eq!(case, &req);
        Ok(rejected.clone())
    })
    .unwrap();
    assert_eq!(calls, 1);
    assert_eq!(out, rejected);
}

#[test]
fn rejects_detached_adaptation_contexts() {
    let ir = registry();
    audit::validate(&ir).unwrap();
    for key in [
        "source",
        "regime",
        "commitments",
        "missing",
        "invoking",
        "anchor",
        "selection",
    ] {
        let mut copy = ir.clone();
        let child = copy["modules"]
            .as_array_mut()
            .unwrap()
            .iter_mut()
            .flat_map(|m| m["rules"].as_array_mut().unwrap())
            .find(|r| r.get("adaptationContext").is_some())
            .unwrap();
        match key {
            "missing" => {
                child.as_object_mut().unwrap().remove("adaptationContext");
            }
            "invoking" => child["adaptationContext"]["invoking"]["id"] = json!("unrelated"),
            "selection" => child["anchor"] = json!("unrelated"),
            _ => child["adaptationContext"]["model"][key] = json!("unrelated"),
        }
        assert!(audit::validate(&copy).is_err());
    }
}

#[test]
fn graph_use_sites_are_audited_independently_of_rendering() {
    let ir = registry();
    audit::validate(&ir).unwrap();
    let mut classes = ir.clone();
    classes["positionViews"][0][1] = classes["positionViews"][0][0].clone();
    assert!(audit::validate(&classes).is_err());
    let (mi, ri) = array(&ir["modules"])
        .unwrap()
        .iter()
        .enumerate()
        .find_map(|(mi, m)| {
            array(&m["rules"])
                .unwrap()
                .iter()
                .position(|r| r.get("judgmentLinks").is_some())
                .map(|ri| (mi, ri))
        })
        .unwrap();
    let bad = |edit: fn(&mut V)| {
        let mut altered = ir.clone();
        edit(&mut altered["modules"][mi]["rules"][ri]["judgmentLinks"]);
        assert!(audit::validate(&altered).is_err());
    };
    bad(|links| {
        links.as_array_mut().unwrap().remove(0);
    });
    bad(|links| {
        let link = links[0].clone();
        links.as_array_mut().unwrap().push(link);
    });
    bad(|links| links[0]["negative"] = json!(!links[0]["negative"].as_bool().unwrap()));
    bad(|links| links[0]["kind"] = json!("unknown"));
    bad(|links| links[0]["negative"] = json!("false"));
    bad(|links| links[0]["key"] = json!({"op":"institution","args":["different",[]]}));
    bad(|links| links[0]["site"] = json!("/missing"));
    bad(|links| links[0]["producers"] = json!(["different"]));
    bad(|links| links[0]["stipulable"] = json!(!links[0]["stipulable"].as_bool().unwrap()));
}

// Drive the real Lean exporter with a law-free synthetic package. The adapter
// never computes a correlative, including for a position with no producer.
#[test]
fn external_positions_share_views_but_never_supply_named_support() {
    let output = Command::new("lake")
        .current_dir("../lean")
        .args(["env", "lean", "--run", "../tests/position_views.lean"])
        .output()
        .unwrap();
    assert!(
        output.status.success(),
        "{}{}",
        String::from_utf8_lossy(&output.stdout),
        String::from_utf8_lossy(&output.stderr)
    );
    let ir = strict_json::parse(std::str::from_utf8(&output.stdout).unwrap()).unwrap();
    let registry = audit::validate(&ir).unwrap();
    let module = &registry.modules()[0];
    let reader = &module.rules()[1];
    let links = array(&reader.raw()["judgmentLinks"]).unwrap();
    assert_eq!(links.len(), 5);
    let classes = array(&ir["positionViews"]).unwrap();
    assert_eq!(classes.len(), 3);
    for pair in classes {
        assert_eq!(pair[0]["args"][0]["kind"], "claim");
        assert_eq!(pair[1]["args"][0]["kind"], "duty");
    }
    let external = &links[0]["key"];
    let shared = &links[1]["key"];
    let challenged = &links[4]["key"];
    assert_eq!(external["args"][0]["action"], "external");
    assert_eq!(links[3]["key"], *external);
    assert_eq!(links[2]["key"], *shared);
    assert_eq!(challenged["args"][0]["action"], "challenged");
    assert_eq!(
        links
            .iter()
            .map(|l| l["stipulable"].as_bool().unwrap())
            .collect::<Vec<_>>(),
        [true, true, false, true, false]
    );
    assert_eq!(
        reader.dependencies(),
        vec![
            ("supportedBy", json!("producer")),
            (
                "externalPremise",
                json!({"key":external,"use":"readsJudgment"})
            ),
            ("readsJudgment", json!("producer")),
            ("externalPremise", json!({"key":external,"use":"rebuts"})),
            (
                "unresolvedJudgment",
                json!({"key":challenged,"use":"rebuts"})
            ),
        ]
    );

    let sources = json!([{"id":"SOURCE","statuteTitle":"fixture","statuteId":"FIX",
        "rank":"statute","articlePath":"1","effectiveFrom":"2026-01-01","effectiveTo":null,
        "verbatimText":"fixture","verbatimHash":digest::digest("fixture")}]);
    let trace = json!([{"phrase":"fixture","path":"/proponent","expected":"A"}]);
    let traces = json!({"consumer":trace,"producer":trace});
    let report = module.report(&sources, &traces).unwrap();
    let (_, sheet) = report.reviews().nth(1).unwrap();
    assert!(sheet.contains("external · 도출 후보 없음 · 외부 전제 허용"));
    assert!(sheet.contains("shared · 도출 후보 producer · 외부 전제 허용"));
    assert!(sheet.contains("shared · 도출 후보 producer · 외부 전제 불허"));

    let bad = |edit: &dyn Fn(&mut V)| {
        let mut copy = ir.clone();
        edit(&mut copy);
        assert!(audit::validate(&copy).is_err());
    };
    for index in 0..classes.len() {
        bad(&|copy| {
            copy["positionViews"].as_array_mut().unwrap().remove(index);
        });
    }
    bad(&|copy| {
        let consumer = &mut copy["modules"][0]["rules"][1];
        consumer["pre"]["args"][1]["args"][1]["args"][1] = external.clone();
        consumer["judgmentLinks"][2]["key"] = external.clone();
    });
    bad(&|copy| {
        let consumer = &mut copy["modules"][0]["rules"][1];
        consumer["pre"]["args"][0]["args"][0] = challenged.clone();
        consumer["judgmentLinks"][0]["key"] = challenged.clone();
        consumer["judgmentLinks"][0]["stipulable"] = json!(false);
    });
    bad(&|copy| {
        let consumer = &mut copy["modules"][0]["rules"][1];
        consumer["rebuts"].as_array_mut().unwrap().pop();
        consumer["judgmentLinks"].as_array_mut().unwrap().pop();
    });
}
