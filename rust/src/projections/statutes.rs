//! Deterministic graph and conflict model from the same checked rule views.
use super::Files;
use crate::{array, audit::Rule, text, V};
use anyhow::{Context, Result};
use serde_json::json;
use std::collections::BTreeSet;

pub(super) fn graph(
    files: &mut Files,
    slug: &str,
    rules: &[&Rule],
    audit: String,
    module: Option<&V>,
) -> Result<()> {
    let mut edges = Vec::new();
    let mut md = String::from("# 규범 관계\n\n| 규칙 | 근거 | 효과 |\n|---|---|---|\n");
    for rule in rules {
        let r = rule.raw();
        md += &format!(
            "| {} | {} | {} |\n",
            text(&r["id"])?,
            text(&r["article"])?,
            rule.labels().join("<br>").replace('|', "\\|")
        );
        for t in array(&r["references"])? {
            edges.push(json!([r["id"], "references", t]));
        }
        for (kind, target) in rule.dependencies() {
            edges.push(json!([r["id"], kind, target]));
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
    let rules = rules.iter().map(|rule| rule.raw()).collect::<Vec<_>>();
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

pub(super) fn norms(name: &str, rules: &[Rule]) -> Result<(String, String)> {
    let all: BTreeSet<_> = rules.iter().map(|r| r.raw()["id"].to_string()).collect();
    let mut ids = BTreeSet::new();
    let mut edges = Vec::new();
    let mut conflicts = Vec::new();
    for rule in rules {
        let r = rule.raw();
        for target in rules {
            let s = target.raw();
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
    let body = include_str!("../../../tla/NormsBody.tla.in").replace("\r\n", "\n");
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
