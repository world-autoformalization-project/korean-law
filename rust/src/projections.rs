use crate::{array, audit, protocol, read, review, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::{
    collections::{BTreeMap, BTreeSet},
    fs,
    path::Path,
};

type Files = BTreeMap<String, String>;

fn graph(
    files: &mut Files,
    slug: &str,
    rules: &[V],
    audit: String,
    module: Option<&V>,
) -> Result<()> {
    let mut edges = Vec::new();
    let mut md = String::from("# 규범 관계\n\n| 규칙 | 근거 | 효과 |\n|---|---|---|\n");
    for r in rules {
        md += &format!(
            "| {} | {} | {} |\n",
            text(&r["id"])?,
            text(&r["article"])?,
            audit::conclusions(r)?.join("<br>").replace('|', "\\|")
        );
        for t in array(&r["references"])? {
            edges.push(json!([r["id"], "references", t]));
        }
        for (kind, target) in audit::condition_dependencies(r) {
            edges.push(json!([r["id"], kind, target]));
        }
        // Lean supplies canonical keys and all edition candidates. Keep the
        // precise occurrence in judgmentLinks and a compact adjacency list here.
        if let Some(links) = r.get("judgmentLinks") {
            let mut emitted = BTreeSet::new();
            for link in array(links)? {
                let kind = text(&link["kind"])?;
                if kind == "supportedBy" {
                    continue;
                }
                let producers = array(&link["producers"])?;
                if producers.is_empty() {
                    let source = if link["stipulable"] == true {
                        "externalPremise"
                    } else {
                        "unresolvedJudgment"
                    };
                    edges.push(json!([r["id"], source, {"key": link["key"], "use": kind}]));
                }
                for producer in producers {
                    if emitted.insert((kind, text(producer)?)) {
                        edges.push(json!([r["id"], kind, producer]));
                    }
                }
            }
        }
        for (field, kind) in [("norms", "supportsNorm"), ("normPremises", "requiresNorm")] {
            if let Some(items) = r.get(field) {
                for n in array(items)? {
                    edges.push(json!([r["id"], kind, {"norm": n["id"]}]));
                }
            }
        }
        for e in array(&r["overrides"])? {
            edges.push(json!([r["id"], e["kind"], e["target"]]));
        }
        if let Some(t) = r["delegation"].get("parentId") {
            edges.push(json!([t, "delegates", r["id"]]));
        }
    }
    if !edges.is_empty() {
        md.push_str("\n문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.\n");
        md.push('\n');
    }
    for e in &edges {
        md += &format!("- {} → {} ({})\n", e[0], e[2], e[1]);
    }
    let path = format!("reports/{slug}");
    files.insert(format!("{path}/statute_graph.md"), md);
    let mut graph = json!({"rules":rules,"edges":edges});
    if let Some(m) = module {
        // Preserve non-rule inputs, including numeric tables and aggregate caps.
        let mut metadata = m.as_object().context("module")?.clone();
        metadata.remove("rules");
        graph["module"] = V::Object(metadata);
    }
    files.insert(
        format!("{path}/statute_graph.json"),
        serde_json::to_string_pretty(&graph)? + "\n",
    );
    files.insert(format!("{path}/backtranslation_audit.md"), audit);
    Ok(())
}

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

fn norms(name: &str, rules: &[V]) -> Result<(String, String)> {
    let all: BTreeSet<_> = rules.iter().map(|r| r["id"].to_string()).collect();
    ensure!(
        !all.is_empty() && all.len() == rules.len(),
        "empty or duplicate rules in {name}"
    );
    let mut ids = BTreeSet::new();
    let mut edges = Vec::new();
    let mut conflicts = Vec::new();
    for r in rules {
        for s in rules {
            let edge = array(&r["overrides"])?
                .iter()
                .any(|e| e["target"] == s["id"]);
            let pair = format!("<<{}, {}>>", r["id"], s["id"]);
            let conflict = array(&r["conflicts"])?.contains(&s["id"]);
            if edge || conflict {
                ids.insert(r["id"].to_string());
                ids.insert(s["id"].to_string());
                if edge {
                    edges.push(pair.clone())
                }
                if conflict {
                    conflicts.push(pair)
                }
            }
        }
    }
    let body = include_str!("../../tla/NormsBody.tla.in").replace("\r\n", "\n");
    let all = all.into_iter().collect::<Vec<_>>().join(", ");
    let interacting = ids.into_iter().collect::<Vec<_>>().join(", ");
    let edges = edges.join(", ");
    let conflicts = conflicts.join(", ");
    let spec = format!(
        "---- MODULE {name} ----\nEXTENDS FiniteSets, Integers\n\
         Rules == {{{all}}}\nInteractingRules == {{{interacting}}}\n\
         OverrideEdges == {{{edges}}}\nConflictPairs == {{{conflicts}}}\n{body}"
    );
    let config = "SPECIFICATION Spec\nINVARIANT TypeOK\nINVARIANT IsolatedEffective\nINVARIANT NoUnresolvedNormConflict\n";
    Ok((spec, config.into()))
}

pub fn run(ir: &V, sync: bool) -> Result<()> {
    let materials = review::Materials::load(ir)?;
    let links = &materials.links;
    let ledger = materials.recorded()?;
    let labels = ledger.labels();
    let mut files = Files::new();
    let mut all = Vec::new();
    let mut report = String::new();
    for m in array(&ir["modules"])? {
        let path = text(&m["path"])?;
        let slug = path.split_once('/').context("path")?.1;
        let audit = audit::report_with_reviews(m, &materials.sources[path], links, &labels)?;
        if !report.is_empty() {
            report.push('\n');
        }
        report += &audit;
        let rules = array(&m["rules"])?;
        all.extend_from_slice(rules);
        graph(&mut files, slug, rules, audit, Some(m))?;
        let name = slug
            .split('_')
            .map(|s| {
                let mut cs = s.chars();
                cs.next().unwrap().to_ascii_uppercase().to_string() + cs.as_str()
            })
            .collect::<String>()
            + "Norms";
        model(&mut files, &name, norms(&name, rules)?)?;
    }
    graph(&mut files, "_legal_system", &all, report, None)?;
    let mut results = Vec::new();
    for p in array(&read("tla/protocols.json")?)? {
        for id in array(&p["sourceRuleIds"])? {
            ensure!(all.iter().any(|r| r["id"] == *id), "unbound protocol {id}");
        }
        let mut result = protocol::bfs(p)?;
        result["sourceRuleIds"] = p["sourceRuleIds"].clone();
        result["expectedOutcome"] = p["expectedOutcome"].clone();
        result["expectedViolatedInvariant"] = p["expectedViolatedInvariant"].clone();
        results.push(result);
        model(&mut files, text(&p["moduleName"])?, protocol::project(p)?)?;
    }
    let (status, counts) = ledger.summary(all.len());
    let summary = json!({"schema":ir["schema"],"rules":all.len(),"traceLinks":links.as_object().unwrap().values().filter_map(V::as_array).map(Vec::len).sum::<usize>(),"humanReview":status,"humanReviewCounts":counts,"protocols":results});
    let mut queue=String::from("# 법률 검토가 필요한 규칙\n\n저장소 루트에서 아래 명령으로 원문·실행식·대조 항목·사례를 내보냅니다. [검토와 서명 절차](../rust/README.md#독립-검토용-비교표)를 참고하세요.\n\n| 법령 | 조문 및 규칙 | 상태 | 비교표 내보내기 |\n|---|---|---|---|\n");
    for item in ledger.queue(&materials.sheets) {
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
