//! Check the public identities emitted by Lean, then let every adapter read
//! the same declared occurrences. Pairing a claim with a duty, including
//! the correct action polarity, belongs to Judgment.views in the kernel.
use super::{judgments::judgment, occurrences::Kind, registry::Module};
use crate::{array, V};
use anyhow::{ensure, Context, Result};
use std::collections::{BTreeMap, BTreeSet, HashMap, HashSet};

#[derive(Default)]
pub(super) struct Views<'a>(HashMap<&'a V, &'a V>);

impl<'a> Views<'a> {
    pub(super) fn parse(rows: &'a V) -> Result<Self> {
        let mut index = HashMap::new();
        for row in array(rows)? {
            let pair = array(row)?;
            ensure!(pair.len() == 2, "invalid position class");
            for k in pair {
                judgment(k)?;
                ensure!(
                    k["op"] == "position" && index.insert(k, &pair[0]).is_none(),
                    "ambiguous position class"
                );
            }
        }
        Ok(Self(index))
    }

    fn key<'b>(&'b self, value: &'b V) -> Option<&'b V> {
        if value["op"] == "position" {
            self.0.get(value).copied()
        } else {
            Some(value)
        }
    }

    pub(super) fn claims(&self, claims: &[V], query: &V) -> bool {
        self.key(query)
            .is_some_and(|k| claims.iter().any(|c| self.key(c) == Some(k)))
    }

    pub(super) fn check(&self, modules: &[Module]) -> Result<()> {
        let mut producers: HashMap<&V, BTreeSet<&str>> = HashMap::new();
        let mut allowed = HashSet::new();
        let mut rebutted = HashSet::new();
        for m in modules {
            for k in array(&m.raw["stipulable"])? {
                allowed.insert(self.key(k).context("unknown stipulable position")?);
            }
        }
        let rules = || modules.iter().flat_map(|module| &module.rules);
        for rule in rules() {
            let id = rule.id;
            let r = rule.raw;
            for c in array(&r["conclusions"])? {
                let key = self.key(c).context("position outside declared classes")?;
                producers.entry(key).or_default().insert(id);
            }
            for k in array(&r["rebuts"])? {
                rebutted.insert(self.key(k).context("unknown rebuttal position")?);
            }
        }
        ensure!(
            self.0
                .values()
                .all(|k| producers.contains_key(k) || allowed.contains(k) || rebutted.contains(k)),
            "orphan position class"
        );
        for rule in rules() {
            let id = rule.id;
            let r = rule.raw;
            let mut sites = Sites::default();
            sites.visit(&r["pre"], "/pre".into(), false);
            sites.visit(&r["exc"], "/exc".into(), true);
            for (i, key) in array(&r["rebuts"])?.iter().enumerate() {
                sites
                    .reads
                    .insert(format!("/rebuts/{i}"), (Kind::Rebuttal, key, true));
            }
            let declared = rule.uses.validity.as_deref().unwrap_or_default();
            ensure!(
                declared.len() == sites.validity.len()
                    && declared.iter().copied().collect::<BTreeSet<_>>() == sites.validity,
                "mismatched validity uses at {id}"
            );
            for link in &rule.uses.links {
                let path = link.site;
                let (kind, raw, negative) = sites
                    .reads
                    .remove(path)
                    .with_context(|| format!("unbound or duplicate judgment site {id}{path}"))?;
                let key = self.key(raw).context("unbound position use")?;
                let private = kind == Kind::Support;
                let stipulable = !private && allowed.contains(key);
                ensure!(
                    link.kind == kind
                        && link.key == key
                        && link.negative == negative
                        && link.stipulable == stipulable,
                    "judgment occurrence drift at {id}{path}"
                );
                let candidates = &link.producers;
                if private {
                    let target = &r.pointer(path).context("site")?["args"][0];
                    ensure!(
                        candidates.as_slice() == [target.as_str().context("named producer")?],
                        "wrong named producer at {id}{path}"
                    );
                } else {
                    let given = candidates.iter().copied().collect::<BTreeSet<_>>();
                    let expected = producers.get(key);
                    ensure!(
                        kind == Kind::Rebuttal || stipulable || expected.is_some(),
                        "unbound judgment read at {id}{path}"
                    );
                    ensure!(
                        given.len() == candidates.len()
                            && expected.map_or_else(|| given.is_empty(), |s| s == &given),
                        "producer drift at {id}{path}"
                    );
                }
            }
            ensure!(
                sites.reads.is_empty(),
                "omitted judgment occurrence at {id}"
            );
        }
        Ok(())
    }
}

/// Independent cross-check of sites in the exported AST. This walker
/// validates the data. It never supplies edges to the graph.
#[derive(Default)]
struct Sites<'a> {
    reads: BTreeMap<String, (Kind, &'a V, bool)>,
    validity: BTreeSet<&'a str>,
}

impl<'a> Sites<'a> {
    fn visit(&mut self, node: &'a V, path: String, negative: bool) {
        match node["op"].as_str() {
            Some("supportedBy") => {
                self.reads
                    .insert(path, (Kind::Support, &node["args"][1], negative));
            }
            Some("judgment") => {
                self.reads
                    .insert(path, (Kind::Read, &node["args"][0], negative));
            }
            Some("normValid") => {
                if let Some(id) = node["args"][0].as_str() {
                    self.validity.insert(id);
                }
            }
            _ => {
                if let Some(args) = node["args"].as_array() {
                    for (i, arg) in args
                        .iter()
                        .enumerate()
                        .filter(|(_, a)| a.get("op").is_some())
                    {
                        self.visit(
                            arg,
                            format!("{path}/args/{i}"),
                            negative ^ (node["op"] == "not"),
                        );
                    }
                }
            }
        }
    }
}
