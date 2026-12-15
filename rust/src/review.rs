//! Rebuild the material a reviewer saw, independently of the recorded decision.
mod records;
use crate::{array, audit, port, strict_json, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::{collections::BTreeMap, fs, io::Write, path::Path};

fn read(path: &str) -> Result<V> {
    strict_json::parse(&fs::read_to_string(path)?).with_context(|| path.to_owned())
}

fn vectors() -> Result<BTreeMap<String, V>> {
    let mut rows = BTreeMap::new();
    for entry in fs::read_dir("tests/vectors")? {
        let path = entry?.path();
        if path.extension().and_then(|ext| ext.to_str()) == Some("json") {
            let path = path.to_str().context("vector path")?.replace('\\', "/");
            rows.insert(path.clone(), read(&path)?);
        }
    }
    Ok(rows)
}

// The same exported rule can acquire different semantics in a changed evaluator.
fn lean_sources(dir: &Path, files: &mut BTreeMap<String, String>) -> Result<()> {
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let path = entry.path();
        if entry.file_type()?.is_dir() {
            lean_sources(&path, files)?;
        } else if path.extension().is_some_and(|ext| ext == "lean") {
            let name = path.to_str().context("Lean path")?.replace('\\', "/");
            files.insert(name, port::digest(&fs::read_to_string(path)?));
        }
    }
    Ok(())
}

fn kernel_digest() -> Result<String> {
    let mut files = BTreeMap::new();
    lean_sources(Path::new("lean/LexKernel"), &mut files)?;
    for path in [
        "lean/Main.lean",
        "lean/lean-toolchain",
        "lean/lakefile.toml",
        "rust/src/audit.rs",
        "rust/src/review.rs",
        "rust/src/review/records.rs",
    ] {
        files.insert(path.to_owned(), port::digest(&fs::read_to_string(path)?));
    }
    Ok(port::digest(&serde_json::to_string(&files)?))
}

fn fingerprint(
    ir: &V,
    sources: &BTreeMap<String, V>,
    links: &V,
    tests: &BTreeMap<String, V>,
    kernel: &str,
) -> Result<String> {
    Ok(port::digest(&serde_json::to_string(&(
        ir, sources, links, tests, kernel,
    ))?))
}

pub struct Materials {
    pub links: V,
    pub sources: BTreeMap<String, V>,
    pub sheets: BTreeMap<String, V>,
}

impl Materials {
    pub fn load(ir: &V) -> Result<Self> {
        let links = read("tests/trace.json")?;
        let tests = vectors()?;
        let mut sources = BTreeMap::new();
        for module in array(&ir["modules"])? {
            let path = text(&module["path"])?;
            sources.insert(
                path.to_owned(),
                read(&format!("src/laws/{path}/source_texts.json"))?,
            );
        }
        let context = fingerprint(ir, &sources, &links, &tests, &kernel_digest()?)?;
        let mut examples: BTreeMap<&str, Vec<&V>> = BTreeMap::new();
        for suite in tests.values() {
            for row in array(suite)? {
                if let Some(id) = row["ruleId"].as_str() {
                    examples.entry(id).or_default().push(row);
                }
            }
        }
        let mut sheets = BTreeMap::new();
        for module in array(&ir["modules"])? {
            let path = text(&module["path"])?;
            let records = &sources[path];
            let report = audit::report(module, records, &links)?;
            for rule in array(&module["rules"])? {
                let id = text(&rule["id"])?;
                ensure!(
                    id.starts_with(|c: char| c.is_ascii_alphanumeric())
                        && id
                            .bytes()
                            .all(|b| b.is_ascii_alphanumeric() || b"_-".contains(&b)),
                    "invalid review file identifier {id}"
                );
                let source = array(records)?
                    .iter()
                    .find(|s| s["id"] == rule["source"])
                    .context("missing source")?;
                let heading = format!("\n## {id} · ");
                let section = report.split_once(&heading).context("missing comparison")?.1;
                let comparison = section.split("\n## ").next().context("comparison")?;
                let sheet = json!({
                    "schema":"review/2","contextSha256":context,
                    "focus":{"rule":rule,"source":source,"trace":links[id],
                       "comparison":format!("## {id} · {comparison}"),"module":path},
                    "directExamples":examples.remove(id).unwrap_or_default(),
                    "annotation":{"reviewer":"","reviewedOn":"","decision":"pending","rationale":"","evidence":""}
                });
                ensure!(
                    sheets.insert(id.to_owned(), sheet).is_none(),
                    "ambiguous rule {id}"
                );
            }
        }
        ensure!(
            links.as_object().context("trace")?.len() == sheets.len(),
            "stale trace"
        );
        Ok(Self {
            links,
            sources,
            sheets,
        })
    }

    pub fn recorded(&self) -> Result<records::Ledger> {
        records::load(Path::new("."), &self.sheets)
    }
}

fn check(sheet: &V, annotated: &V, signed: bool) -> Result<bool> {
    let annotation = &annotated["annotation"];
    ensure!(
        annotation.as_object().context("annotation")?.len() == 5,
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
            "consistent" | "needsChanges" | "uncertain" | "withdrawn"
        ),
        "invalid review decision"
    );
    // An unsigned draft may still lack a review date and supporting evidence.
    if signed || annotation["reviewedOn"] != "" || annotation["evidence"] != "" {
        audit::date(&annotation["reviewedOn"])?;
        ensure!(
            !text(&annotation["evidence"])?.trim().is_empty(),
            "missing review evidence"
        );
    }
    ensure!(
        annotated["schema"] == sheet["schema"]
            && annotated["focus"]["rule"]["id"] == sheet["focus"]["rule"]["id"]
            && annotated["focus"]["module"] == sheet["focus"]["module"]
            && annotated
                .as_object()
                .context("review")?
                .keys()
                .eq(sheet.as_object().context("sheet")?.keys()),
        "wrong review scope"
    );
    let digest = text(&annotated["contextSha256"])?;
    ensure!(
        digest.len() == 64 && digest.bytes().all(|b| b.is_ascii_hexdigit()),
        "invalid review fingerprint"
    );
    if digest != sheet["contextSha256"] {
        return Ok(false);
    }
    let mut expected = sheet.clone();
    expected["annotation"] = annotation.clone();
    ensure!(expected == *annotated, "altered review comparison");
    Ok(true)
}

pub fn run(ir: &V, id: &str, submitted: Option<V>, export: Option<&str>) -> Result<()> {
    let materials = Materials::load(ir)?;
    if id == "--queue" {
        ensure!(
            submitted.is_none() && export.is_none(),
            "usage: review --queue"
        );
        let ledger = materials.recorded()?;
        println!(
            "{}",
            serde_json::to_string_pretty(&ledger.queue(&materials.sheets))?
        );
        return Ok(());
    }
    let current = materials.sheets.get(id).context("unknown rule")?;
    if let Some(path) = export {
        let mut file = fs::File::create_new(path)?;
        writeln!(file, "{}", serde_json::to_string_pretty(current)?)?;
        return Ok(());
    }
    if let Some(v) = submitted {
        ensure!(
            check(current, &v, false)?,
            "stale or altered review context"
        );
        let ledger = materials.recorded()?;
        let output = json!({"ruleId":id,"contextSha256":current["contextSha256"],
            "annotation":v["annotation"],"contextMatches":true,"identityVerified":false,
            "signatureVerified":false,"recorded":false,"humanReview":ledger.status(id)});
        println!("{}", serde_json::to_string_pretty(&output)?);
    } else {
        println!("{}", serde_json::to_string_pretty(current)?);
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn context_includes_other_producers_sources_traces_examples_and_evaluator() {
        let empty = BTreeMap::new();
        let added = BTreeMap::from([("b".into(), json!("updated"))]);
        let links = json!({});
        let ir = json!([{"id":"a"},{"id":"b","choice":1}]);
        let base = fingerprint(&ir, &empty, &links, &empty, "kernel").unwrap();
        let mut changed = ir.clone();
        changed[1]["choice"] = json!(2);
        for digest in [
            fingerprint(&changed, &empty, &links, &empty, "kernel"),
            fingerprint(&ir, &added, &links, &empty, "kernel"),
            fingerprint(&ir, &empty, &json!({"b":[]}), &empty, "kernel"),
            fingerprint(&ir, &empty, &links, &added, "kernel"),
            fingerprint(&ir, &empty, &links, &empty, "updated"),
        ] {
            assert_ne!(base, digest.unwrap());
        }
    }
}
