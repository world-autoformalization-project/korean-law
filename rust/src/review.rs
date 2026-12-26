//! Rebuild the material a reviewer saw, independently of the recorded decision.
mod records;
use crate::{array, audit, digest::digest, read, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::{collections::BTreeMap, fs, io::Write, path::Path};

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
fn source_files(dir: &Path, extension: &str, files: &mut BTreeMap<String, String>) -> Result<()> {
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let path = entry.path();
        if entry.file_type()?.is_dir() {
            source_files(&path, extension, files)?;
        } else if path.extension().is_some_and(|ext| ext == extension) {
            let name = path.to_str().context("source path")?.replace('\\', "/");
            files.insert(name, digest(&fs::read_to_string(path)?));
        }
    }
    Ok(())
}

fn kernel_digest() -> Result<String> {
    let mut files = BTreeMap::new();
    source_files(Path::new("lean/LexKernel"), "lean", &mut files)?;
    source_files(Path::new("rust/src"), "rs", &mut files)?;
    for path in [
        "lean/Main.lean",
        "lean/lean-toolchain",
        "lean/lakefile.toml",
        "rust/Cargo.toml",
        "rust/Cargo.lock",
    ] {
        files.insert(path.to_owned(), digest(&fs::read_to_string(path)?));
    }
    Ok(digest(&serde_json::to_string(&files)?))
}

fn fingerprint(
    ir: &V,
    sources: &BTreeMap<String, V>,
    links: &V,
    tests: &BTreeMap<String, V>,
    kernel: &str,
) -> Result<String> {
    Ok(digest(&serde_json::to_string(&(
        ir, sources, links, tests, kernel,
    ))?))
}

pub(crate) struct Materials<'a> {
    trace_count: usize,
    reports: BTreeMap<&'a str, audit::Comparison<'a>>,
    sheets: BTreeMap<String, V>,
}

impl<'a> Materials<'a> {
    pub(crate) fn load(registry: &audit::Registry<'a>) -> Result<Self> {
        let links = read("tests/trace.json")?;
        let tests = vectors()?;
        let mut sources = BTreeMap::new();
        for module in registry.modules() {
            let path = module.path();
            sources.insert(
                path.to_owned(),
                read(&format!("src/laws/{path}/source_texts.json"))?,
            );
        }
        let context = fingerprint(registry.raw(), &sources, &links, &tests, &kernel_digest()?)?;
        let mut examples: BTreeMap<&str, Vec<&V>> = BTreeMap::new();
        for suite in tests.values() {
            for row in array(suite)? {
                if let Some(id) = row["ruleId"].as_str() {
                    examples.entry(id).or_default().push(row);
                }
            }
        }
        let mut sheets = BTreeMap::new();
        let mut reports = BTreeMap::new();
        for module in registry.modules() {
            let path = module.path();
            let records = &sources[path];
            let report = module.report(records, &links)?;
            for (section, comparison) in report.reviews() {
                let id = section.id;
                ensure!(
                    id.starts_with(|c: char| c.is_ascii_alphanumeric())
                        && id
                            .bytes()
                            .all(|b| b.is_ascii_alphanumeric() || b"_-".contains(&b)),
                    "invalid review file identifier {id}"
                );
                let sheet = json!({
                    "schema":"review/2","contextSha256":context,
                    "focus":{"rule":section.rule,"source":section.source,"trace":links[id],
                       "comparison":comparison,"module":path},
                    "directExamples":examples.remove(id).unwrap_or_default(),
                    "annotation":{"reviewer":"","reviewedOn":"","decision":"pending","rationale":"","evidence":""}
                });
                ensure!(
                    sheets.insert(id.to_owned(), sheet).is_none(),
                    "ambiguous rule {id}"
                );
            }
            ensure!(
                reports.insert(path, report).is_none(),
                "ambiguous module {path}"
            );
        }
        ensure!(
            links.as_object().context("trace")?.len() == sheets.len(),
            "stale trace"
        );
        let trace_count = links
            .as_object()
            .context("trace")?
            .values()
            .map(|v| array(v).map(Vec::len))
            .sum::<Result<usize>>()?;
        Ok(Self {
            trace_count,
            reports,
            sheets,
        })
    }

    pub(crate) fn trace_count(&self) -> usize {
        self.trace_count
    }

    pub(crate) fn report(&self, path: &str, labels: &BTreeMap<String, &str>) -> Result<String> {
        Ok(self
            .reports
            .get(path)
            .context("missing comparison")?
            .render(labels))
    }

    pub(crate) fn queue(&self, ledger: &records::Ledger) -> Vec<V> {
        ledger.queue(&self.sheets)
    }

    pub(crate) fn recorded(&self) -> Result<records::Ledger> {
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

pub(crate) fn run(
    registry: &audit::Registry,
    id: &str,
    submitted: Option<V>,
    export: Option<&str>,
) -> Result<()> {
    let materials = Materials::load(registry)?;
    if id == "--queue" {
        ensure!(
            submitted.is_none() && export.is_none(),
            "usage: review --queue"
        );
        let ledger = materials.recorded()?;
        println!(
            "{}",
            serde_json::to_string_pretty(&materials.queue(&ledger))?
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
