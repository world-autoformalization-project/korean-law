//! Collect and compare or write the complete projection inventory.
mod statutes;
use crate::{array, audit, protocol, read, review, text};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use statutes::{graph, norms};
use std::{collections::BTreeMap, fs, path::Path};

type Files = BTreeMap<String, String>;

fn model(files: &mut Files, name: &str, pair: (String, String)) -> Result<()> {
    ensure!(protocol::identifier(name), "invalid model name");
    for (ext, data) in [("tla", pair.0), ("cfg", pair.1)] {
        ensure!(
            files
                .insert(format!("tla/generated/{name}.{ext}"), data)
                .is_none(),
            "duplicate model"
        );
    }
    Ok(())
}

pub(crate) fn run(registry: &audit::Registry, sync: bool) -> Result<()> {
    let materials = review::Materials::load(registry)?;
    let ledger = materials.recorded()?;
    let labels = ledger.labels();
    let mut files = Files::new();
    let mut all = Vec::new();
    let mut report = String::new();
    for module in registry.modules() {
        let path = module.path();
        let slug = module.slug();
        let audit = materials.report(path, &labels)?;
        if !report.is_empty() {
            report.push('\n');
        }
        report += &audit;
        let rules = module.rules().iter().collect::<Vec<_>>();
        all.extend_from_slice(&rules);
        graph(&mut files, slug, &rules, audit, Some(module.raw()))?;
        let name = slug
            .split('_')
            .map(|s| {
                let mut cs = s.chars();
                cs.next().unwrap().to_ascii_uppercase().to_string() + cs.as_str()
            })
            .collect::<String>()
            + "Norms";
        model(&mut files, &name, norms(&name, module.rules())?)?;
    }
    graph(&mut files, "_legal_system", &all, report, None)?;
    let mut results = Vec::new();
    for p in array(&read("tla/protocols.json")?)? {
        let parsed = protocol::Model::parse(p)?;
        for &id in parsed.sources() {
            ensure!(
                all.iter().any(|r| r.raw()["id"] == id),
                "unbound protocol {id}"
            );
        }
        results.push(parsed.bfs()?);
        model(&mut files, parsed.name(), parsed.project())?;
    }
    let (status, counts) = ledger.summary(all.len());
    let summary = json!({"schema":registry.raw()["schema"],"rules":all.len(),"traceLinks":materials.trace_count(),"humanReview":status,"humanReviewCounts":counts,"protocols":results});
    let mut queue=String::from("# 법률 검토가 필요한 규칙\n\n저장소 루트에서 아래 명령으로 원문·실행식·대조 항목·사례를 내보냅니다. [검토와 서명 절차](../rust/README.md#독립-검토용-비교표)를 참고하세요.\n\n| 법령 | 조문 및 규칙 | 상태 | 비교표 내보내기 |\n|---|---|---|---|\n");
    for item in materials.queue(&ledger) {
        let slug = text(&item["module"])?
            .split_once('/')
            .context("law path")?
            .1;
        queue += &format!(
            "| [{}]({slug}/backtranslation_audit.md) | {} {} | {} | `{}` |\n",
            text(&item["statute"])?.replace('|', "\\|"),
            text(&item["article"])?,
            text(&item["title"])?.replace('|', "\\|"),
            text(&item["status"])?,
            text(&item["export"])?
        );
    }
    files.insert("reports/review_queue.md".into(), queue);
    files.insert(
        "reports/harness_report.json".into(),
        serde_json::to_string_pretty(&summary)? + "\n",
    );
    for dir in ["tla/generated", "reports"] {
        if Path::new(dir).exists() {
            check_inventory(Path::new(dir), &files)?;
        }
    }
    for (path, data) in files {
        if sync {
            fs::create_dir_all(Path::new(&path).parent().unwrap())?;
            fs::write(path, data)?;
        } else {
            ensure!(
                fs::read_to_string(&path)?.replace("\r\n", "\n") == data,
                "projection drift: {path}"
            );
        }
    }
    println!("{summary}");
    Ok(())
}

fn check_inventory(dir: &Path, files: &Files) -> Result<()> {
    for entry in fs::read_dir(dir)? {
        let entry = entry?;
        let path = entry.path();
        if entry.file_type()?.is_dir() {
            check_inventory(&path, files)?;
        } else {
            ensure!(
                entry.file_type()?.is_file()
                    && files.contains_key(&path.to_string_lossy().replace('\\', "/")),
                "stale projection {path:?}"
            );
        }
    }
    Ok(())
}
