//! Bind checked module and rule views to the exact immutable Lean export.
//! A complete index is available before cross-module references are checked.
use super::{
    expression, judgments::conclusions, links::Views, nonblank, obligations,
    occurrences::Occurrences, references,
};
use crate::{array, text, V};
use anyhow::{bail, ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Debug)]
pub(crate) struct Registry<'a> {
    raw: &'a V,
    modules: Vec<Module<'a>>,
}

impl<'a> Registry<'a> {
    pub(crate) fn raw(&self) -> &'a V {
        self.raw
    }
    pub(crate) fn modules(&self) -> &[Module<'a>] {
        &self.modules
    }
}

#[derive(Debug)]
pub(crate) struct Module<'a> {
    pub(super) raw: &'a V,
    path: &'a str,
    slug: &'a str,
    pub(super) rules: Vec<Rule<'a>>,
}

impl<'a> Module<'a> {
    pub(crate) fn raw(&self) -> &'a V {
        self.raw
    }
    pub(crate) fn path(&self) -> &'a str {
        self.path
    }
    pub(crate) fn slug(&self) -> &'a str {
        self.slug
    }
    pub(crate) fn rules(&self) -> &[Rule<'a>] {
        &self.rules
    }

    fn parse(m: &'a V) -> Result<Self> {
        nonblank(&m["title"])?;
        nonblank(&m["statuteId"])?;
        let path = text(&m["path"])?;
        let (tier, slug) = path.split_once('/').context("law path")?;
        ensure!(
            slug.split('_').all(|s| !s.is_empty())
                && slug
                    .chars()
                    .all(|c| c.is_ascii_lowercase() || c == '_' || c.is_ascii_digit()),
            "bad slug"
        );
        let (rank, level) = match tier {
            "statutes" => ("statute", 5),
            "decrees" => ("presidentialDecree", 4),
            "constitution" => ("constitution", 6),
            "ministerial_rules" => ("ministerialRule", 3),
            _ => bail!("tier"),
        };
        let rules = array(&m["rules"])?
            .iter()
            .map(|r| Rule::parse(r, rank, level))
            .collect::<Result<Vec<_>>>()?;
        ensure!(!rules.is_empty(), "empty or duplicate module");
        check_language(m, path)?;
        Ok(Self {
            raw: m,
            path,
            slug,
            rules,
        })
    }
}

#[derive(Debug)]
pub(crate) struct Rule<'a> {
    pub(super) raw: &'a V,
    pub(super) id: &'a str,
    pub(super) labels: Vec<String>,
    pub(super) uses: Occurrences<'a>,
}

impl<'a> Rule<'a> {
    pub(crate) fn raw(&self) -> &'a V {
        self.raw
    }
    pub(crate) fn labels(&self) -> &[String] {
        &self.labels
    }
    pub(crate) fn dependencies(&self) -> Vec<(&str, V)> {
        self.uses.edges()
    }

    fn parse(r: &'a V, rank: &str, level: u64) -> Result<Self> {
        let id = nonblank(&r["id"])?;
        nonblank(&r["anchor"])?;
        nonblank(&r["title"])?;
        ensure!(
            r["rank"] == rank && r["level"] == level,
            "wrong tier or level {id}"
        );
        let article = nonblank(&r["article"])?;
        ensure!(
            !multiple_provisions(article) || !text(&r["coupled"])?.trim().is_empty(),
            "atomicity {id}"
        );
        array(&r["overrides"])?;
        Ok(Self {
            raw: r,
            id,
            labels: conclusions(r)?,
            uses: Occurrences::parse(r)?,
        })
    }
}

pub(crate) fn validate(ir: &V) -> Result<Registry<'_>> {
    ensure!(ir["schema"] == "lexkernel/1", "IR version");
    let mut rules = BTreeMap::new();
    let mut paths = BTreeSet::new();
    let mut tables = BTreeMap::new();
    let mut derived = BTreeSet::new();
    let modules = array(&ir["modules"])?
        .iter()
        .map(Module::parse)
        .collect::<Result<Vec<_>>>()?;
    ensure!(!modules.is_empty(), "empty registry");
    for module in &modules {
        ensure!(paths.insert(module.path), "empty or duplicate module");
        let m = module.raw;
        for table in array(&m["tables"])? {
            ensure!(
                tables.insert(nonblank(&table["id"])?, table).is_none()
                    && !array(&table["rows"])?.is_empty(),
                "duplicate or empty table"
            );
        }
        for rule in &module.rules {
            let id = rule.id;
            let r = rule.raw;
            ensure!(rules.insert(id, r).is_none(), "duplicate {id}");
            if !r["mutatis"].is_null() {
                ensure!(
                    derived.insert(nonblank(&r["mutatis"]["derivedRuleId"])?),
                    "duplicate derivation {id}"
                );
            }
        }
    }
    let views = Views::parse(&ir["positionViews"])?;
    expression::check_nodes(&ir["modules"], &rules, &tables, &views)?;
    views.check(&modules)?;
    obligations::check_payments(&rules)?;
    references::check_norms(&rules, &views)?;
    for module in &modules {
        references::check_inputs(module.raw, &rules, &tables)?;
        for rule in &module.rules {
            references::check_required_clauses(rule.raw, &views)?;
            references::check_rule(rule, &rules, derived.contains(rule.id))?;
        }
    }
    Ok(Registry { raw: ir, modules })
}

// Standalone comparisons in mutation tests deliberately omit other modules.
// Production comparison construction requires a module from a validated registry.
#[cfg(test)]
pub(crate) fn report<'a>(module: &'a V, sources: &V, links: &V) -> Result<super::Comparison<'a>> {
    Module::parse(module)?.report(sources, links)
}

fn check_language(m: &V, path: &str) -> Result<()> {
    // The enacted office title is not a reference to a court decision.
    let all = m.to_string().replace("대법원장", " ");
    for forbidden in [
        "대법원",
        "전원합의체",
        "헌재",
        "판례",
        "다수설",
        "소수설",
        "통설",
        "학설",
    ] {
        ensure!(!all.contains(forbidden), "interpretive leakage in {path}");
    }
    ensure!(
        !all.split(|c: char| !c.is_ascii_digit() && !('가'..='힣').contains(&c))
            .any(case_number),
        "case citation {path}"
    );
    Ok(())
}

fn multiple_provisions(article: &str) -> bool {
    let mut previous_is_digit = false;
    let mut counts = [0; 2];
    for c in article.chars() {
        if previous_is_digit && matches!(c, '조' | '항') {
            counts[usize::from(c == '항')] += 1;
        }
        previous_is_digit = c.is_ascii_digit();
    }
    article.contains('·') || counts.iter().any(|n| *n > 1)
}

fn case_number(token: &str) -> bool {
    let tail = token.trim_start_matches(|c: char| c.is_ascii_digit());
    let digits = token.len() - tail.len();
    let part = tail.trim_end_matches(|c: char| c.is_ascii_digit());
    matches!(digits, 2 | 4)
        && part.len() < tail.len()
        && matches!(
            part,
            "다" | "카" | "두" | "도" | "헌바" | "헌마" | "헌라" | "마" | "가합"
        )
}
