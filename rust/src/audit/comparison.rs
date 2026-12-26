//! Compose the module report and individual reviews from the same rule sections.
use super::{
    declarations,
    expression::render,
    judgments::judgment,
    nonblank, obligations,
    registry::{Module, Rule},
    show,
    source::{Source, Sources, Trace},
    time,
};
use crate::{array, text, V};
use anyhow::{Context, Result};
use std::collections::BTreeMap;

/// Verified comparison material is retained by rule identity. Presentation
/// headings and the reviewer's decision never delimit the source of a review.
pub(crate) struct RuleComparison<'a> {
    pub(crate) id: &'a str,
    pub(crate) rule: &'a V,
    pub(crate) source: V,
    body: String,
    trace: Vec<String>,
}

impl RuleComparison<'_> {
    pub(crate) fn render(&self, label: Option<&str>) -> String {
        let mut rendered = self.body.clone();
        for line in &self.trace {
            rendered += &format!("{line} · {}\n", label.unwrap_or("검토 대기"));
        }
        rendered
    }
}

pub(crate) struct Comparison<'a> {
    title: &'a str,
    declarations: String,
    rules: Vec<RuleComparison<'a>>,
    tables: String,
}

impl Comparison<'_> {
    /// Include shared policies and tables in each standalone review. Neither
    /// a Markdown heading nor a caller-provided ID selects its subject.
    pub(crate) fn reviews(&self) -> impl Iterator<Item = (&RuleComparison<'_>, String)> {
        self.rules.iter().map(|rule| {
            let text = format!(
                "{}\n{}{}",
                self.declarations,
                rule.render(None),
                self.tables
            );
            (rule, text)
        })
    }

    pub(crate) fn render(&self, labels: &BTreeMap<String, &str>) -> String {
        let summary = if self.rules.iter().any(|r| labels.contains_key(r.id)) {
            "법률적 의미에 대한 검토 상태는 규칙별 대조 항목에 표시합니다."
        } else {
            "법률적 의미 일치는 검토 대기 중입니다."
        };
        let mut out = format!(
            "# {} 원문 대조\n\n기계 검사는 원문 해시와 표현식 연결을 확인합니다. {summary}\n",
            self.title
        );
        out += &self.declarations;
        for rule in &self.rules {
            out.push('\n');
            out += &rule.render(labels.get(rule.id).copied());
        }
        out + &self.tables
    }
}

impl<'a> Module<'a> {
    pub(crate) fn report(&self, sources: &V, links: &V) -> Result<Comparison<'a>> {
        let m = self.raw;
        let title = text(&m["title"])?;
        let declarations = declarations::module(m)?;
        let mut records = Sources::parse(m, sources)?;
        let mut rules = Vec::new();
        for rule in &self.rules {
            let source = records.bind(rule)?;
            rules.push(RuleComparison {
                id: rule.id,
                rule: rule.raw,
                source: source.record.clone(),
                body: rule_body(rule, source)?,
                trace: source
                    .trace(rule, links)?
                    .into_iter()
                    .map(trace_line)
                    .collect(),
            });
        }
        records.finish(&m["tables"])?;
        Ok(Comparison {
            title,
            declarations,
            rules,
            tables: tables(&m["tables"])?,
        })
    }
}

fn trace_line(
    Trace {
        phrase,
        path,
        target,
    }: Trace,
) -> String {
    format!("- 대조 항목 ‘{phrase}’ → `{path}` = `{}`", show(target))
}

fn tables(items: &V) -> Result<String> {
    let mut out = String::new();
    for t in array(items)? {
        out += &format!("\n## 기준표 {}\n\n", nonblank(&t["id"])?);
        for row in array(&t["rows"])? {
            out += &declarations::table_row(row)?;
        }
    }
    Ok(out)
}

fn rule_body(rule: &Rule, src: &Source) -> Result<String> {
    let r = rule.raw;
    let id = rule.id;
    let body = src.body;
    let mut out = format!(
        "## {id} · {} — {}\n\n> {body}\n\n원문 {} · SHA-256 {}\n\n",
        show(&r["article"]),
        show(&r["title"]),
        src.id,
        show(&r["sha256"])
    );
    out += &declarations::rule(r)?;
    out += &format!(
        "- 적용 기준 {} · {}\n- 요건 {}\n- 예외 {}\n",
        show(&r["anchor"]),
        time::interval(r)?,
        render(&r["pre"])?,
        render(&r["exc"])?
    );
    out += &effects(r)?;
    for label in &rule.labels {
        out += &format!("- 도출 {label}\n");
    }
    out += &declarations::comparisons(r, &rule.uses)?;
    for (k, v) in r["outputs"].as_object().context("outputs")? {
        out += &format!("- 산식 {k} = {}\n", render(v)?);
    }
    for (key, label) in [
        ("fiction", "간주"),
        ("derivedFrom", "원규칙"),
        ("coupled", "공통 원문 사유"),
    ] {
        if !r[key].is_null() {
            out += &format!(
                "- {label} {}\n",
                show(&r[key]).replace("LexKernel.LegalValidity.", "")
            );
        }
    }
    out += &grounds(r)?;
    Ok(out)
}

fn effects(r: &V) -> Result<String> {
    let mut out = String::new();
    if let Some(items) = r.get("requiredClauses") {
        for requirement in array(items)? {
            out += &format!(
                "- 결론별 필수 요건 {} · 본문 표지 [{}]\n",
                judgment(&requirement["key"])?,
                nonblank(&requirement["clause"])?
            );
        }
    }
    for (field, label) in [
        ("norms", "지지 규범"),
        ("normPremises", "추가 요건으로 지지를 요구하는 규범"),
        ("adaptedNorms", "준용 전개 경로가 지지하는 규범"),
    ] {
        if let Some(items) = r.get(field) {
            for n in array(items)? {
                out += &format!(
                    "- {label} {} · {}\n",
                    nonblank(&n["id"])?,
                    judgment(&n["key"])?
                );
            }
        }
    }
    if time::declared_flag(r, "closedHistory")? {
        out += "- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함\n";
    }
    if !r["temporal"].is_null() {
        out += &format!("- 시간 효과 {}\n", time::temporal(&r["temporal"])?);
    }
    if let Some(k) = r.get("adaptedGrantEvent") {
        out += &format!("- 준용 권능 취득 사건 {}\n", nonblank(k)?);
    }
    if let Some(spec) = r.get("roster") {
        out += &format!(
            "- 명단 {} · 분류 {} · 단일 구성원 분류 {} · 지분 가중치 {}\n",
            nonblank(&spec["id"])?,
            spec["classes"],
            spec["unique"],
            spec["weights"]
        );
    }
    if let Some(g) = r.get("grouping") {
        out += &format!(
            "- 배분 단위 동일 {} 또는 동일 {} · 합산 {} · 공통 사실 {} · 공통 사건 {}\n",
            nonblank(&g["identityRole"])?,
            nonblank(&g["groupRole"])?,
            nonblank(&g["sumKey"])?,
            g["uniformFacts"],
            g["uniformEvents"]
        );
    }
    if let Some(spec) = r.get("scopedEffect") {
        out += &format!(
            "- 주결론의 효력 범위 {} · 대상 {} · 관할 {} · 효력 기산 사건 {} · 발생 사건 {}\n",
            spec["persons"],
            nonblank(&spec["objectId"])?,
            nonblank(&spec["jurisdiction"])?,
            nonblank(&spec["beginsEvent"])?,
            nonblank(&spec["occursEvent"])?
        );
    }
    if let Some(spec) = r.get("obligation") {
        out += &obligations::describe(spec)?;
    }
    out += &time::state_changes(r)?;
    Ok(out)
}

fn grounds(r: &V) -> Result<String> {
    let mut out = String::new();
    for j in array(&r["rebuts"])? {
        out += &format!("- 반박 {}\n", judgment(j)?);
    }
    for edge in array(&r["overrides"])? {
        out += &format!(
            "- {} {} · {}\n",
            if edge["kind"] == "exclude" {
                "적용 배제"
            } else {
                "무효화"
            },
            show(&edge["target"]),
            show(&edge["reason"])
        );
    }
    out += &declarations::interpretations(r)?;
    Ok(out)
}
