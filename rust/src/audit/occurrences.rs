//! One wire reader for a rule's exported external, public and named uses.
//! The graph collapses repeated neighbors. Comparisons retain every site.
use super::{judgments::judgment, names, nonblank};
use crate::{array, text, V};
use anyhow::{ensure, Context, Result};
use serde_json::json;
use std::collections::BTreeSet;

#[derive(Debug)]
pub(super) struct Occurrences<'a> {
    pub(super) validity: Option<Vec<&'a str>>,
    pub(super) links: Vec<Link<'a>>,
}

#[derive(Debug, Copy, Clone, PartialEq, Eq)]
pub(super) enum Kind {
    Read,
    Support,
    Rebuttal,
}

impl Kind {
    fn tag(self) -> &'static str {
        match self {
            Self::Read => "readsJudgment",
            Self::Support => "supportedBy",
            Self::Rebuttal => "rebuts",
        }
    }

    fn parse(value: &V) -> Result<Self> {
        let name = text(value)?;
        [Self::Read, Self::Support, Self::Rebuttal]
            .into_iter()
            .find(|kind| kind.tag() == name)
            .context("unknown judgment link")
    }
}

#[derive(Debug)]
pub(super) struct Link<'a> {
    pub(super) kind: Kind,
    pub(super) site: &'a str,
    pub(super) key: &'a V,
    pub(super) negative: bool,
    pub(super) stipulable: bool,
    pub(super) producers: Vec<&'a str>,
    label: String,
}

impl<'a> Link<'a> {
    fn parse(link: &'a V) -> Result<Self> {
        let kind = Kind::parse(&link["kind"])?;
        let producers = names(&link["producers"])?;
        if kind == Kind::Support {
            ensure!(producers.len() == 1, "missing named producer");
        }
        Ok(Self {
            kind,
            site: nonblank(&link["site"])?,
            key: &link["key"],
            negative: link["negative"].as_bool().context("link polarity")?,
            stipulable: link["stipulable"].as_bool().context("link premise")?,
            producers,
            label: judgment(&link["key"])?,
        })
    }

    fn describe(&self) -> String {
        let kind = match self.kind {
            Kind::Read => "판단 참조",
            Kind::Support => "지지 경로 참조",
            Kind::Rebuttal => "반박 대상",
        };
        let sign = if self.negative { "부정" } else { "긍정" };
        let external = if self.stipulable { "허용" } else { "불허" };
        let producers = self.producers.join(", ");
        format!(
            "- {kind} {} ({sign}) · {} · 도출 후보 {} · 외부 전제 {external}\n",
            self.site,
            self.label,
            if producers.is_empty() {
                "없음"
            } else {
                &producers
            }
        )
    }
}

impl<'a> Occurrences<'a> {
    pub(super) fn parse(rule: &'a V) -> Result<Self> {
        let validity = rule.get("validityUses").map(names).transpose()?;
        let links = match rule.get("judgmentLinks") {
            Some(items) => array(items)?
                .iter()
                .map(Link::parse)
                .collect::<Result<_>>()?,
            None => Vec::new(),
        };
        Ok(Self { validity, links })
    }

    pub(super) fn describe(&self) -> String {
        let mut out = String::new();
        if let Some(targets) = &self.validity {
            out += &format!("- 규범 효력 참조 {}\n", targets.join(", "));
        }
        for link in &self.links {
            out += &link.describe();
        }
        out
    }

    pub(super) fn named_support(&self) -> impl Iterator<Item = &'a str> + '_ {
        self.links
            .iter()
            .filter(|link| link.kind == Kind::Support)
            .flat_map(|link| link.producers.iter().copied())
    }

    pub(super) fn edges(&self) -> Vec<(&str, V)> {
        let targets = self
            .validity
            .iter()
            .flatten()
            .map(|id| ("normValid", *id))
            .chain(self.named_support().map(|id| (Kind::Support.tag(), id)))
            .collect::<BTreeSet<_>>();
        let mut edges: Vec<_> = targets
            .into_iter()
            .map(|(kind, id)| (kind, json!(id)))
            .collect();
        let mut emitted = BTreeSet::new();
        for link in &self.links {
            if link.kind == Kind::Support {
                continue;
            }
            if link.producers.is_empty() {
                let source = if link.stipulable {
                    "externalPremise"
                } else {
                    "unresolvedJudgment"
                };
                edges.push((source, json!({"key":link.key,"use":link.kind.tag()})));
            }
            for &producer in &link.producers {
                if emitted.insert((link.kind.tag(), producer)) {
                    edges.push((link.kind.tag(), json!(producer)));
                }
            }
        }
        edges
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn repeated_reads_keep_their_sites_and_share_a_neighbor() {
        let key = json!({"op":"institution","args":["existing",["person"]]});
        let node = json!({"kind":"readsJudgment","site":"/pre","key":key,
            "producers":["base"],"negative":false,"stipulable":false});
        let mut opposite = node.clone();
        opposite["site"] = json!("/exc");
        opposite["negative"] = json!(true);
        let rule = json!({"judgmentLinks":[node,opposite],"validityUses":["validity"]});
        let uses = Occurrences::parse(&rule).unwrap();
        let labels = uses.describe();
        for expected in [
            "판단 참조 /pre (긍정)",
            "판단 참조 /exc (부정)",
            "규범 효력 참조 validity",
        ] {
            assert!(labels.contains(expected));
        }
        assert_eq!(
            uses.edges(),
            vec![
                ("normValid", json!("validity")),
                ("readsJudgment", json!("base"))
            ]
        );
    }

    #[test]
    fn unresolved_judgments_do_not_become_external_premises() {
        let key = json!({"op":"institution","args":["existing",["person"]]});
        for (allowed, kind) in [(false, "unresolvedJudgment"), (true, "externalPremise")] {
            let rule = json!({"judgmentLinks":[{"kind":"readsJudgment","site":"/pre","key":key,
                "producers":[],"negative":false,"stipulable":allowed}]});
            let uses = Occurrences::parse(&rule).unwrap();
            assert_eq!(
                uses.edges(),
                vec![(kind, json!({"key":key,"use":"readsJudgment"}))]
            );
        }
    }
}
