//! Assemble a reproducible comparison for an external reader. Never issues approvals.
use crate::{array, audit, port, read, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::collections::BTreeMap;

fn vectors() -> Result<BTreeMap<String, V>> {
    let mut rows = BTreeMap::new();
    for entry in std::fs::read_dir("tests/vectors")? {
        let path = entry?.path();
        if path.extension().and_then(|ext| ext.to_str()) == Some("json") {
            let path = path.to_str().context("vector path")?.replace('\\', "/");
            rows.insert(path.clone(), read(&path)?);
        }
    }
    Ok(rows)
}

fn fingerprint(ir: &V, links: &V, tests: &BTreeMap<String, V>) -> Result<String> {
    Ok(port::digest(&serde_json::to_string(&(ir, links, tests))?))
}

fn worksheet(ir: &V, id: &str) -> Result<V> {
    let links = read("tests/trace.json")?;
    let tests = vectors()?;
    let mut focus = None;
    for module in array(&ir["modules"])? {
        let path = text(&module["path"])?;
        let sources = read(&format!("src/laws/{path}/source_texts.json"))?;
        let report = audit::report(module, &sources, &links)?;
        if let Some(rule) = array(&module["rules"])?.iter().find(|r| r["id"] == id) {
            ensure!(focus.is_none(), "ambiguous rule");
            let source = array(&sources)?
                .iter()
                .find(|s| s["id"] == rule["source"])
                .context("missing source")?;
            let heading = format!("\n## {id} · ");
            let section = report.split_once(&heading).context("missing comparison")?.1;
            let comparison = section.split("\n## ").next().context("comparison")?;
            focus = Some(json!({"rule":rule,"source":source,"trace":links[id],
                "comparison":format!("## {id} · {comparison}"),"module":path}));
        }
    }
    let mut examples = Vec::new();
    for suite in tests.values() {
        examples.extend(array(suite)?.iter().filter(|v| v["ruleId"] == id));
    }
    Ok(
        json!({"schema":"review/1","contextSha256":fingerprint(ir,&links,&tests)?,
        "focus":focus.context("unknown rule")?, "directExamples":examples,
        "annotation":{"reviewer":"","decision":"pending","rationale":""}}),
    )
}

fn check(mut sheet: V, mut annotated: V) -> Result<V> {
    let annotation = annotated
        .as_object_mut()
        .context("review object")?
        .remove("annotation")
        .context("missing annotation")?;
    sheet
        .as_object_mut()
        .context("worksheet")?
        .remove("annotation");
    ensure!(sheet == annotated, "stale or altered review context");
    ensure!(
        annotation.as_object().context("annotation")?.len() == 3,
        "unexpected annotation fields"
    );
    for name in ["reviewer", "rationale"] {
        ensure!(
            !text(&annotation[name])?.trim().is_empty(),
            "missing {name}"
        );
    }
    ensure!(
        matches!(
            text(&annotation["decision"])?,
            "consistent" | "needsChanges" | "uncertain"
        ),
        "invalid review decision"
    );
    Ok(
        json!({"ruleId":sheet["focus"]["rule"]["id"],"contextSha256":sheet["contextSha256"],
        "annotation":annotation,"contextMatches":true,"identityVerified":false,"humanReview":"pending"}),
    )
}

pub fn run(ir: &V, id: &str, submitted: Option<V>) -> Result<()> {
    let current = worksheet(ir, id)?;
    let output = match submitted {
        Some(v) => check(current, v)?,
        None => current,
    };
    println!("{}", serde_json::to_string_pretty(&output)?);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn context_includes_other_producers_and_annotations_from_the_model() {
        let links = json!({});
        let tests = BTreeMap::new();
        let base = json!([{"id":"a"},{"id":"b","choice":1}]);
        let digest = fingerprint(&base, &links, &tests).unwrap();
        let mut changed = base.clone();
        changed[1]["choice"] = json!(2);
        assert_ne!(digest, fingerprint(&changed, &links, &tests).unwrap());
        assert_ne!(
            digest,
            fingerprint(&base, &json!({"b":[]}), &tests).unwrap()
        );
    }
}
